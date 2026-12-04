# `#兵庫クリーンラジオ` アーカイブ（`hyogo/`）

兵庫県政に関するラジオ配信 `#兵庫クリーンラジオ` の配信台本、分析・年表ノート、および一次資料（兵庫県知事記者会見議事録）を管理するディレクトリです。

## ディレクトリ構成

| パス | 内容 | 入口・詳細 |
|---|---|---|
| `analysis/` | アーカイブ横断棚卸し・通史年表・周辺事件整理ノート | [analysis/README.md](./analysis/README.md) |
| `kaiken/` | 2026年兵庫県知事記者会見の公式議事録アーカイブ・発言分析・外部書き起こし突合 | [kaiken/README.md](./kaiken/README.md) |
| `2026-09/` | 2026年9月期の配信原稿（12本） | — |
| `2026-10/` | 2026年10月期の配信原稿（13本） | — |
| `2026-11/` | 2026年11月期の配信原稿（28本） | — |
| `2026-12/` | 2026年12月期の配信原稿 | — |
| `outline/` | 初期設計・テンプレート資料（4本 ※現行標準は2026年11月完成形） | — |
| `stock.md` | 手持ちネタ（候補）の管理正本。状態・芯・裏取り状況・見送り理由を保持 | — |
| `.github/ISSUE_TEMPLATE/` | スマホ・PCからXポストやイベント予定を投函するGitHub Issueフォーム（`x-clip` / `event-watch`） | [x-clip.yml](./.github/ISSUE_TEMPLATE/x-clip.yml) / [event-watch.yml](./.github/ISSUE_TEMPLATE/event-watch.yml) |

## AI・執筆時の主な参照先

1. **全体像・過去回・周辺事件の把握**
   - [統合時系列年表＆周辺事件整理ノート（2024年3月〜2026年11月）](./analysis/2024-2026_timeline_and_incidents.md)
   - [原稿アーカイブ棚卸し＆変遷分析レポート（2026年9月〜11月・全53本）](./analysis/202609-11_inventory_and_evolution.md)
2. **公式発言の一次資料確認**
   - [2026年 知事記者会見 議事録一覧](./kaiken/2026/README.md)
   - [2026年 知事発言キーワード・アピール軸の推移分析](./kaiken/analysis/2026_rhetoric_shift.md)
3. **適用ルール・ワークフロー**
   - 全体ルール（README同期）：[repo-readme-sync.md](../.agents/rules/repo-readme-sync.md)
   - PRレビュー運用ルール：[pr-review.md](./.agents/rules/pr-review.md)
   - Issue起点PR運用ルール：[github-pr-issue.md](./.agents/rules/github-pr-issue.md)
   - 編集方針・最新フォーマット・検証規律：[hyogo-clean-radio.md](../.agents/rules/hyogo-clean-radio.md) / [hyogo-radio-core.md](../.agents/rules/hyogo-radio-core.md)
   - スキル：[hyogo-script-draft](../.agents/skills/hyogo-script-draft/SKILL.md) / [hyogo-archive-analysis](../.agents/skills/hyogo-archive-analysis/SKILL.md) / [x-clip-triage](./.agents/skills/x-clip-triage/SKILL.md)
   - X（Twitter）収集・Grok定型プロンプト：[grok-prompts.md](./.agents/skills/x-clip-triage/resources/grok-prompts.md)
   - ネタ候補の正本：[stock.md](./stock.md)（台本化前に「準備済み／見送り」を確認し、台本PRに状態更新を含める）

## X（Twitter）ネタ収集・イベント追跡の使い方

スマホやPCで見つけたXのポストや今後の予定は、GitHub Issues を投函箱にして回収・裏取り・台本化につなぎます（詳細は [grok-prompts.md](./.agents/skills/x-clip-triage/resources/grok-prompts.md) および [x-clip-triage/SKILL.md](./.agents/skills/x-clip-triage/SKILL.md)）。

1. **投函する（スマホ／PC）**
   - Xポスト・話題の投函：[X Clip フォーム](https://github.com/u2tko/hyogo/issues/new?template=x-clip.yml)（URLとあわせて**スクショ画像や本文コピペ**を貼ると確実です）
   - 議会・裁判・会見などの予定登録：[Event Watch フォーム](https://github.com/u2tko/hyogo/issues/new?template=event-watch.yml)
2. **AIで回収・裏取りする（途中経過は Issue で管理）**
   - チャットで「未処理の `x-clip` を確認して」「`event-watch` の直近予定を見て」と指示すると、AIが発信者属性・元の日付・報道や [kaiken/2026/](./kaiken/2026/README.md) との照合・[stock.md](./stock.md) や [年表](./analysis/2024-2026_timeline_and_incidents.md) との重複点検を行い、結果を Issue コメントとラベル（`verified` / `pending-source` / `dropped`）へ記録します。
3. **台本PRにあわせて `stock.md` を更新する**
   - 途中の裏取りは Issue 上で完結させ、[stock.md](./stock.md) の更新は原則として台本（[hyogo-script-draft](./.agents/skills/hyogo-script-draft/SKILL.md)）を作成するPRに含めて行います（不採用・見送りは `dropped` を付けてクローズし、残すべき見送り例は区切りの良いタイミングで反映）。
