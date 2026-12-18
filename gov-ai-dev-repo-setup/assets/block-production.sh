#!/bin/bash
# 目的：AI がシェルコマンドを実行する前に内容を確かめ、本番環境への接続を含むものを止める。
# 位置付け：補助的な対策。文字列一致は回避され得るので、主な対策は本番の認証情報を
#           エージェントから参照できない状態にすること（DS-930 2.3.1、2.3.2）。
# 使い方：.claude/settings.json の PreToolUse フック（matcher: Bash）から呼ぶ。jq が必要。
#         jq がない、または入力を読み取れないときは、内容を確かめられないので実行を止める
#         （確かめられないまま通すことはしない）。
# 調整：PATTERN は例。自組織の本番ホスト名・コンテキスト名・プロファイル名に置き換える。
#
# 既定の PATTERN で止まる例：
#   psql -h db.prod.example.lg.jp ／ curl https://prod-api.example.lg.jp/
#   kubectl --context=prod get pods ／ aws --profile prod s3 ls
# 止まらない例（ビルドやテストでよく使うもの）：
#   npm ci --production ／ NODE_ENV=production npm run build ／ cat docs/reprod.md
# 拾えないもの（この方式の限界）：
#   名前に prod を含まない本番ホスト、変数や別名で組み立てた接続先、スクリプトの中に書かれた接続先
# 誤って止まり得るもの：
#   名前に .prod. や .production. を含むファイル（例：appsettings.Production.json）の操作

# 拡張正規表現。大文字と小文字は区別しない。
#   1 行目：prod または production で始まるホスト名（prod.example.lg.jp、prod-api.example.lg.jp）
#   2 行目：途中に prod または production の区切りを持つ名前（db.prod.example.lg.jp、db.prod.internal）
#   3 行目：本番を指すコンテキスト・プロファイル・プロジェクトの指定
PATTERN='(^|[^[:alnum:]_-])prod(uction)?[.-][[:alnum:]-]+\.[[:alpha:]]'
PATTERN="$PATTERN"'|[[:alnum:]]\.prod(uction)?\.[[:alpha:]]'
PATTERN="$PATTERN"'|--(context|profile|project)[= ][^[:space:]]*prod(uction)?([^[:alnum:]]|$)'

block() {
  echo "$1" >&2
  exit 2   # 終了コード 2 で実行を止め、理由を AI に返す
}

if ! command -v jq >/dev/null 2>&1; then
  block "jq が見つからないため、コマンドの内容を確かめられません。jq を導入してから再実行してください。"
fi

# 入力は 1 件だけ。欠落、型違い、空白のみ、シェル変数に保持できない NUL は拒否する。
if ! COMMAND=$(jq -ers '
  select(length == 1) | .[0].tool_input.command
  | select(type == "string") | select(test("\\S") and (index("\u0000") == null))
' 2>/dev/null); then
  block "フックへの入力を読み取れないため、コマンドの内容を確かめられません。"
fi

status=0
grep -Ei -- "$PATTERN" <<< "$COMMAND" >/dev/null || status=$?
case "$status" in
  0) block "本番環境への接続を含むコマンドは実行できません。人間に確認してください。" ;;
  1) ;;
  *) block "本番環境への接続の判定に失敗したため、実行を止めます。" ;;
esac

exit 0
