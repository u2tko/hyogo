# GEMINI.md — hyogo リポジトリ運用リファレンス

このプロジェクトは、信頼できるエージェント設計の原則（決定論的処理と推論の分離・段階的読み込み・根拠に基づく検証）に沿って運用します。

## 1. リポジトリマップ（Repository Map）

巨大なマニュアルを常時読み込まず、タスクに応じて必要なファイルだけを参照してください。

- **ネタ候補の正本**: `stock.md`（台本化前に状態を確認し、台本PRと合わせて更新する）
- **配信原稿**: `2026-09/`, `2026-10/`, `2026-11/`, `2026-12/`
- **初期設計・テンプレート**: `outline/`（現行標準は `2026-11/` 完成形）
- **分析・年表**: `analysis/`（`2024-2026_timeline_and_incidents.md`, `202609-11_inventory_and_evolution.md`）
- **一次資料（会見議事録）**: `kaiken/`（`2026/README.md`, `analysis/2026_rhetoric_shift.md`）
- **ルール・スキル（段階的読み込み）**: `.agents/rules/`, `.agents/skills/`
- **ネタ投函テンプレート**: `.github/ISSUE_TEMPLATE/`（`x-clip.yml`, `event-watch.yml`）

詳細な入口・運用フローは [README.md](./README.md) を参照してください。

---

## 2. 基本原則（Reliable Agent Operating Rules）

1. **一次資料と事実を優先する（Never invent facts）**
   - 台本・分析・裏取りでは、`kaiken/` 等の一次資料や確認済みソースを根拠とし、推測や未確認情報を事実として書かない。
   - 事実・推論・前提が混在する場合は明確に分離する。
2. **段階的読み込み（Progressive Disclosure）**
   - すべてのルールや過去原稿を一度に読み込まず、タスクに合致する `.agents/skills/*/SKILL.md` と関連ファイルのみをオンデマンドで読む。
3. **生成とレビューの分離（Separate Generation from Review）**
   - 台本作成や分析の完了後は、自己評価だけで完結させず、`.agents/rules/pr-review.md` 等の基準に沿って独立した観点（ファクト・重複・フォーマット）で検証する。
4. **定型処理・整合性チェックの自動化**
   - 目次更新・リンク整合・重複チェックなどコードや手順で確定できる作業は、モデル任せにせず既存のルール・スクリプトやチェック手順に従う。
5. **不可逆な操作・外部公開の保護**
   - Issueのクローズ、PRのマージ、正本（`stock.md`）の確定更新など影響範囲の大きい変更は、根拠を明示したうえで人間の確認を挟む。
6. **IssueとPRの紐付け（自動クローズ運用）**
   - GitHub Issue から PR を作成する場合は、マージ時に該当 Issue が自動でクローズされるよう、PR 本文に `Closes #<issue番号>` を必ず含める（詳細は `.agents/rules/github-pr-issue.md` 参照）。
