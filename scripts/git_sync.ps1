<#
.SYNOPSIS
    hyogo リポジトリ用の簡易 Git 同期・ブランチ整理スクリプト

.DESCRIPTION
    Windows PowerShell 5.1 対応の Git ヘルパーです。
    - pull    : リモートから最新を取得（PRマージ等でリモートブランチが削除済みの場合は自動で main へ切替）
    - push    : 変更をすべてステージングしてコミット＆プッシュ
    - cleanup : リモートで削除済み（: gone]）または main にマージ済みの不要なローカルブランチを削除
    - status  : 現在のブランチと作業ツリーの状態を表示

.EXAMPLE
    .\scripts\git_sync.ps1 pull
    .\scripts\git_sync.ps1 push "Update stock.md"
    .\scripts\git_sync.ps1 push
    .\scripts\git_sync.ps1 cleanup
    .\scripts\git_sync.ps1 cleanup -DryRun
    .\scripts\git_sync.ps1 status
#>

param(
    [Parameter(Position = 0)]
    [ValidateSet("pull", "push", "cleanup", "status")]
    [string]$Action = "status",

    [Parameter(Position = 1)]
    [string]$Message = "",

    [switch]$DryRun,
    [switch]$Force
)

$ErrorActionPreference = "Stop"

# リポジトリルートへ移動
$repoRoot = git rev-parse --show-toplevel 2>$null
if (-not $repoRoot) {
    Write-Error "Git リポジトリ内で実行してください。"
    exit 1
}
Set-Location $repoRoot

$DefaultUserName = "u2tko"
$DefaultUserEmail = "t.kazuomi@gmail.com"

function Get-CurrentBranch {
    return (git branch --show-current).Trim()
}

function Invoke-Pull {
    Write-Host ">> git fetch --prune" -ForegroundColor Cyan
    git fetch --prune

    $current = Get-CurrentBranch
    if ($current -and $current -ne "main") {
        # リモートに同名ブランチが存在するか確認
        git rev-parse --verify "origin/$current" 2>$null | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host ">> リモートブランチ origin/$current は削除済みです。main に切り替えます..." -ForegroundColor Yellow
            $dirty = git status --porcelain
            if ($dirty) {
                Write-Error "未コミットの変更があるため main に切り替えられません。先にコミットまたは退避してください。"
                exit 1
            }
            git checkout main
            if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        }
    }

    Write-Host ">> git pull" -ForegroundColor Cyan
    git pull
}

function Invoke-Push {
    param([string]$CommitMessage)

    $dirty = git status --porcelain
    if (-not $dirty) {
        Write-Host ">> コミットする変更はありません。プッシュのみ確認します..." -ForegroundColor Yellow
        git push
        return
    }

    if ([string]::IsNullOrWhiteSpace($CommitMessage)) {
        $CommitMessage = "Update $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
    }

    Write-Host ">> git add -A" -ForegroundColor Cyan
    git add -A

    Write-Host ">> git commit -m `"$CommitMessage`"" -ForegroundColor Cyan
    git -c user.name="$DefaultUserName" -c user.email="$DefaultUserEmail" commit -m "$CommitMessage"
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    Write-Host ">> git push" -ForegroundColor Cyan
    git push
}

function Invoke-Cleanup {
    Write-Host ">> git fetch --prune" -ForegroundColor Cyan
    git fetch --prune

    $current = Get-CurrentBranch
    $goneBranches = @()
    $mergedBranches = @()

    # 1. リモート追跡先が削除済み (: gone]) のローカルブランチを検出
    $branchLines = git branch -vv
    foreach ($line in $branchLines) {
        if ($line -match '^\*?\s+(\S+)\s+[0-9a-f]+\s+\[origin/[^\]]+:\s*gone\]') {
            $b = $Matches[1]
            if ($b -ne "main" -and $b -ne $current) {
                $goneBranches += $b
            }
        }
    }

    # 2. main にマージ済みのローカルブランチを検出
    $mergedLines = git branch --merged main
    foreach ($line in $mergedLines) {
        $b = $line.Trim().TrimStart('*').Trim()
        if ($b -and $b -ne "main" -and $b -ne $current -and ($goneBranches -notcontains $b)) {
            $mergedBranches += $b
        }
    }

    $targets = @($goneBranches) + @($mergedBranches)
    if ($targets.Count -eq 0) {
        Write-Host ">> 削除対象の不要なブランチはありません。" -ForegroundColor Green
        return
    }

    Write-Host ">> 削除候補のローカルブランチ:" -ForegroundColor Yellow
    foreach ($b in $goneBranches) {
        Write-Host "   - $b (リモート削除済み)"
    }
    foreach ($b in $mergedBranches) {
        Write-Host "   - $b (main にマージ済み)"
    }

    if ($DryRun) {
        Write-Host ">> [DryRun] 実際の削除は行いませんでした。" -ForegroundColor Cyan
        return
    }

    if (-not $Force) {
        $ans = Read-Host "これらを削除しますか？ (y/N)"
        if ($ans -notin @("y", "Y", "yes", "YES")) {
            Write-Host ">> キャンセルしました。" -ForegroundColor Yellow
            return
        }
    }

    foreach ($b in $goneBranches) {
        Write-Host ">> git branch -D $b" -ForegroundColor Cyan
        git branch -D $b
    }
    foreach ($b in $mergedBranches) {
        Write-Host ">> git branch -d $b" -ForegroundColor Cyan
        git branch -d $b
    }
}

function Invoke-Status {
    Write-Host ">> git status" -ForegroundColor Cyan
    git status
    Write-Host "`n>> git branch -vv" -ForegroundColor Cyan
    git branch -vv
}

switch ($Action) {
    "pull"    { Invoke-Pull }
    "push"    { Invoke-Push -CommitMessage $Message }
    "cleanup" { Invoke-Cleanup }
    "status"  { Invoke-Status }
}
