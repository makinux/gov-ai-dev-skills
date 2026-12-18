# gov-ai-dev-skills

行政機関向けの情報システム開発で AI を使うときの Agent Skills 集です。デジタル庁の DS-930「AI 駆動開発実践ガイドブック」（2026年12月17日 初版）をもとに、作業手順・点検表・文書のひな形として再構成しました。

> **非公式の資料です。** デジタル庁が作成・監修・承認したものではありません。内容は原文を要約・再構成したもので、原文の転載ではありません。正式な内容は必ず原文で確認してください。

## スキル一覧

| スキル | 使う場面 | 同梱物 |
|---|---|---|
| [`gov-ai-dev-workflow`](gov-ai-dev-workflow/SKILL.md) | 日々の調査・設計・実装・テスト・レビュー・不具合修正 | レビュー 9 観点、工程別の要点、AI 利用ログの書式 |
| [`gov-ai-dev-repo-setup`](gov-ai-dev-repo-setup/SKILL.md) | リポジトリとエージェント環境の立ち上げ・見直し | AGENTS.md／CLAUDE.md／ADR のひな形、権限設定例、本番接続を止めるフック、MCP・RAG の確認観点、CI/CD 構成 |
| [`gov-ai-dev-checklist`](gov-ai-dev-checklist/SKILL.md) | ガイドブックのチェックリスト A〜E による点検、インシデントの初動 | A〜E の項目表（A・B には確かめ方の目安つき）、点検結果の書式 |
| [`gov-ai-dev-outsourcing-docs`](gov-ai-dev-outsourcing-docs/SKILL.md) | 調達仕様書の AI 利用条項、利用申請、変更届、各種報告、納品物 | 仕様書の項目表、申請書・変更届・報告書のひな形 |

4 つは独立して使えます。必要なものだけ入れてください。

## 使い方

各フォルダが 1 つのスキルです（入口は `SKILL.md`）。権限設定やフックなど環境に効くファイルを含むので、入れる前に中身を一度読んでください。

### 頼んで入れる

**Codex**：標準で入っている `skill-installer` に頼みます。

```text
$skill-installer https://github.com/makinux/gov-ai-dev-skills から、gov-ai-dev- で始まる 4 つのスキルをインストールしてください。
```

終わったら `/skills` を実行し、4 つが一覧に出れば完了です。出ないときは Codex を再起動してください。

**Claude Code**：取得とコピーを頼みます。途中でコマンド実行の許可を求められます。

```text
https://github.com/makinux/gov-ai-dev-skills を取得して、gov-ai-dev- で始まる 4 つのフォルダを ~/.claude/skills/ にコピーしてください。
```

どちらの頼み方も、2026 年 12 月 18 日に利用者の環境で通ることを確かめました。

### 手で入れる

リポジトリを取得し、使いたいスキルのフォルダを次の場所に置きます。

| ツール | 個人用（全プロジェクト） | そのリポジトリだけ |
|---|---|---|
| Claude Code | `~/.claude/skills/` | `.claude/skills/` |
| Codex | `~/.agents/skills/` | `.agents/skills/` |

```bash
git clone https://github.com/makinux/gov-ai-dev-skills.git
mkdir -p ~/.agents/skills
cp -r gov-ai-dev-skills/gov-ai-dev-* ~/.agents/skills/   # Claude Code なら ~/.claude/skills/
```

**Claude アプリ**では、スキルのフォルダを zip にまとめ、スキルの管理画面からアップロードします。

### Codex で使うとき

`gov-ai-dev-repo-setup` の設定例（`.claude/settings.json`、フック）は Claude Code 向けです。Codex では、考え方と AGENTS.md の部分を使ってください。スキルあり・なしの比較試験は Claude でしか行っていません。

## 使用例

ふつうの言葉で頼めば、内容に合うスキルが使われます。ガイドブックの名前を言う必要はありません。Claude Code では `/gov-ai-dev-checklist` のようにスキル名で呼び出すこともできます。Codex では `$gov-ai-dev-checklist` のように `$` で指定します。

| スキル | 頼み方の例 |
|---|---|
| `gov-ai-dev-workflow` | 「申請一覧 API に受付日での絞り込みを追加したい。まず影響範囲を調べて。まだ変更はしないで」 |
| `gov-ai-dev-repo-setup` | 「このリポジトリ用の AGENTS.md を作って。扱う情報は機密性２、使うツールは Claude Code だけ」 |
| `gov-ai-dev-checklist` | 「来週リリースなので、リリース前チェックをして。カバレッジ目標は分岐 80%」 |
| `gov-ai-dev-outsourcing-docs` | 「受託者として AI 利用申請書を作りたい。わからない項目は【要確認】で残して」 |

場面ごとの進め方、段階に分けたプロンプト、返ってくる報告の形は [EXAMPLES.md](EXAMPLES.md) にまとめています。

## 使う前に知っておくこと

- **もとの文書は参考（Informative）文書です。** 統一基準群、DS-100、DS-920、各組織の情報セキュリティポリシー、契約（調達仕様書）と食い違う場合は、そちらが優先します。
- **数値は設定例です。** カバレッジ 80%、10 ファイル／300 行などは、プロジェクトで定めた値に読み替えてください。
- **設定例は公式ドキュメントで確かめてから使ってください。** `gov-ai-dev-repo-setup/assets/` の設定例はガイドブックの記載（2026 年 12 月時点）に基づきます。項目名は 2026 年 12 月 18 日に Claude Code の公式リファレンスにあることを確かめましたが、項目名や既定値はツールの版で変わります。
- **本番接続を止めるフックは jq が必要です。** jq がない環境では、内容を確かめられないので全コマンドを止めます。判定パターンは例なので、自組織の本番ホスト名・コンテキスト名に置き換えてください。文字列の一致は回避され得るため、本番の認証情報に届かないようにすることが主な対策です。
- **条項案・申請書のひな形は下書きです。** 法務・契約担当の確認を経て使ってください。
- **ガイドブックが改定されると内容が古くなります。** 最新版は原文を確認してください。
- 最終的な判断と責任は人間が負います。スキルに従った AI の出力も、検証の対象です。

## 出典

「DS-930 AI 駆動開発実践ガイドブック」（デジタル庁）（<https://www.digital.go.jp/assets/contents/node/basic_page/field_ref_resources/e2a06143-ed29-4f1d-9c31-0f06fca67afc/d6556305/20261217_resources_standard_guidelines_guideline_01.pdf>）をもとに makinux 作成。

要約・再構成・ひな形の作成といった編集・加工は、生成 AI（Claude）を用いて行いました。もとの文書には、デジタル庁の[コピーライトポリシー](https://www.digital.go.jp/copyright-policy)にあるとおり「[公共データ利用規約（第1.0版）](https://www.digital.go.jp/resources/open_data/public_data_license_v1.0)」（PDL1.0）が適用されています。

## ライセンス

このリポジトリの内容は [MIT License](LICENSE) で公開しています。もとのデジタル庁の文書そのものには適用されません（そちらは「公共データ利用規約（第1.0版）」によります）。
