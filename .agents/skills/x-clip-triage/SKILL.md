---
name: x-clip-triage
description: >-
  Use this skill when the user wants to collect, triage, fact-check, or organize
  Twitter/X posts, Grok search summaries, or upcoming political events via GitHub
  Issues (labels: x-clip, event-watch) and connect them to stock.md or
  #兵庫クリーンラジオ scripts.
---

# X（Twitter）ポスト回収・裏取り・イベント追跡ワークフロー

このスキルは、GitHub Issues（`x-clip` / `event-watch`）やチャット経由で投函された X（Twitter）上のポスト・動き・イベント予定を回収・検証し、`stock.md` や `#兵庫クリーンラジオ` の原稿作成（[hyogo-script-draft](../hyogo-script-draft/SKILL.md)）へ接続するための手順を定める。

運用ツール集（Grok定型プロンプト・ブックマークレット・Xリスト目安）は [grok-prompts.md](./resources/grok-prompts.md) を参照する。

---

## 実行上の前提（サンドボックス分離）

1. **GitHub CLI（`gh`）の実行**：設定ファイル参照および GitHub API 通信のため、`gh` コマンドは `BypassSandbox: true` で実行する。
2. **ローカル検索・Web調査**：リポジトリ内の調査（`stock.md`、`analysis/`、`kaiken/`、`2026-*/`）および `search_web` による報道・一次資料の裏取りは通常通り実行する。
3. **X URL の扱い（推測禁止）**：X のポスト URL はエージェントから直接本文取得できない場合がある。Issue 本文のテキスト・引用・添付画像を中心に確認し、URL のみで内容が読めない場合は推測で補完せず、ユーザーへ本文・スクショの補足を求めるか、元となった報道・県公式発表を `search_web` で特定する。

---

## モードA：Xクリップ Issue の回収・裏取り（`x-clip` トリアージ）

ユーザーから「Xのクリップを整理して」「未処理のネタを確認して」等と依頼された場合、以下の順で実行する。

### 1. 未処理 Issue の取得
- `gh issue list --label x-clip --state open --json number,title,createdAt,labels,url` で一覧を取得する。
- 対象（または全件）を `gh issue view <number> --json number,title,body,author,createdAt,comments,labels` で取得する。

### 2. 5段階の裏取り・検証ゲート
[hyogo-radio-core.md](../../rules/hyogo-radio-core.md) および [hyogo-radio-review.md](../../rules/hyogo-radio-review.md) の規律に従い、各クリップを次の5点で点検する。

1. **発信者・情報階層の確定**：
   - 公人・県公式・議会・報道機関の一次発信か、一般・匿名アカウントの投稿か（一般投稿のみを事実の根拠にしない）。
2. **日付・初出の検証（旧事案誤認の防止）**：
   - 投稿日時と「元の出来事・動画・記事の公開日」を切り分ける。過去年の記事や切り抜きが最近の出来事のように再拡散されていないか `search_web` で必ず確認する。
3. **一次資料・複数ソースでの裏取り**：
   - 報道機関の記事、兵庫県公式発表、およびリポジトリ内の [2026年知事記者会見アーカイブ](../../../kaiken/2026/README.md) や [会見横断分析](../../../kaiken/analysis/README.md) と照合する。
   - 対比構造（「過去の会見発言 vs 現在のX発信」「他案件での対応 vs 自案件での対応」など）が作れるかも同時に探す。
4. **重複・既存アーカイブ確認**：
   - [stock.md](../../../stock.md)（「進行中・手持ち」「台本化済み」「見送り」）、[統合時系列年表](../../../analysis/2024-2026_timeline_and_incidents.md)、[原稿アーカイブ棚卸し](../../../analysis/202609-11_inventory_and_evolution.md) を確認し、既出論点や見送り済みネタの蒸し返しでないか点検する。
5. **NGライン・法的リスク点検**：
   - 一般職員・一般支持者・家族の個人特定や晒し、内心の断定、故人の死因断定、裏付けのない断定調が含まれないか確認する。

### 3. 判定とユーザーへの報告
まずチャットで Issue ごとのトリアージ結果を報告し、次のステップの承認を得る（一括反映を指示された場合はそのまま手順4へ進む）。

- **`採用候補（verified）`**：一次資料／複数報道で裏取り済み、または公人本人の明確な公式発信。`stock.md` へ登録する芯と対比軸案を提示する。
- **`保留・条件付き（pending-source）`**：動きとしては注目だが単一ソース／一次確認待ち。**「何が出たら採用に昇格するか（発火条件）」**を明記する。
- **`見送り（dropped）`**：旧記事誤認、単一未確認ソースのまま進展なし、NGライン抵触、既出と重複。見送り理由を明記する。

### 4. GitHub Issue・`stock.md` への反映（1案：Issue中心運用）
承認を得た項目について、原則として**途中の裏取りログは GitHub Issue 上で完結させ、`stock.md` 単体のPRは増やさない**運用とする。

1. **Issue コメント記録**：`gh issue comment <number> --body "..."` で裏取り結果・参照元・未確認点（発火条件）・関連過去回・判定を残す。追加の裏取りや音声確認を進めた場合も、まずは対象 Issue へコメント追記する。
2. **ラベル更新・クローズ**：
   - 採用候補：`triage` / `pending-source` を外し `verified` を付与（Open 維持のまま壁打ち・台本化へ進み、台本PRの本文に `Closes #<number>` を含めてマージ時に自動クローズさせる）。
   - 条件付き保留：`triage` を外し `pending-source` を付与（Open 維持）。
   - 見送り：`triage` を外し `dropped` を付与して `gh issue close <number>` でクローズ。
3. **`stock.md` への反映タイミング**：
   - 候補の追加・状態変更は原則として**台本のPRに含めて更新**する（[stock.md](../../../stock.md) の正本ルール準拠）。
   - 「先物」の長期保管や、掘り返し防止のために残すべき重要な「見送り」例を確定させた場合のみ、台本PRまたは区切りの良いタイミングで [stock.md](../../../stock.md) へ反映する。

---

## モードB：動き・イベント予定の追跡（`event-watch`）

ユーザーから「今後の予定を確認して」「最近のイベントで動きはある？」と依頼された場合、以下を実行する。

1. `gh issue list --label event-watch --state open --json number,title,body,createdAt,labels,url` で登録済みのイベント予定を取得する。
2. [stock.md](../../../stock.md) の「先物」や「タイミング」記載と合わせ、直近（前後1週間程度）の予定を日付順に並べて報告する。
3. 期日を迎えた／通過したイベントについては、`search_web` や `kaiken/2026/`、Open 中の `x-clip` Issue に関連する動きが出ていないか確認し、「Xで続報や反応を拾うべき点」「次期日への更新／クローズ提案」を提示する。

---

## モードC：Grok検索サマリーや一括メモの取り込み

ユーザーが [grok-prompts.md](./resources/grok-prompts.md) 等を使って取得した X 上の動向まとめをチャットや Issue に貼った場合は、そのまま事実扱いせず、必ずモードAの「5段階の裏取り・検証ゲート」を通して以下2群に分離する。

1. **検証の土台にできるもの**：公的アカウント・県公式・報道記事リンク（元の日時と一次資料を確認）
2. **受け止めの紹介にとどめるもの**：一般ユーザーの反応・話題の傾向（事実根拠には使わず、紹介時も留保をつける）
