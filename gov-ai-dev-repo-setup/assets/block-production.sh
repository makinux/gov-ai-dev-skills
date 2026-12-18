#!/bin/bash
# 目的：AI がシェルコマンドを実行する前に内容を確かめ、本番環境への接続を含むものを止める。
# 位置付け：補助的な対策。文字列一致は回避され得るので、主な対策は本番の認証情報を
#           エージェントから参照できない状態にすること（DS-930 2.3.1、2.3.2）。
# 使い方：.claude/settings.json の PreToolUse フック（matcher: Bash）から呼ぶ。jq が必要。
# 調整：PATTERN を自組織の本番ホスト名・コンテキスト名に合わせる。

PATTERN='prod\.|production|--context[= ]?prod'

COMMAND=$(jq -r '.tool_input.command // ""')

if printf '%s' "$COMMAND" | grep -Eqi "$PATTERN"; then
  echo "本番環境への接続を含むコマンドは実行できません。人間に確認してください。" >&2
  exit 2   # 終了コード 2 で実行を止め、理由を AI に返す
fi

exit 0
