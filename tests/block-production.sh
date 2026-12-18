#!/usr/bin/env bash
# リポジトリ直下で bash tests/block-production.sh を実行する（jq と grep が必要）。
set -eu
hook=gov-ai-dev-repo-setup/assets/block-production.sh
check() {
  local status=0
  "$BASH" "$hook" <<< "$3" 2>/dev/null || status=$?
  if [[ $status != "$2" ]]; then
    echo "FAIL $1 expected=$2 actual=$status" >&2
    exit 1
  fi
  echo "ok $1"
}
safe='{"tool_input":{"command":"npm ci --production"}}'
check build 0 "$safe"
check host 2 '{"tool_input":{"command":"psql -h db.prod.example.org"}}'
check empty 2 ''
check malformed 2 '{'
check missing 2 '{"tool_input":{}}'
check null 2 '{"tool_input":{"command":null}}'
check number 2 '{"tool_input":{"command":3}}'
check blank 2 '{"tool_input":{"command":" \t"}}'
check nul 2 '{"tool_input":{"command":"a\u0000b"}}'
check multiple 2 "$safe $safe"
PATH=/dev/null check no-jq 2 "$safe"
(
  grep() { return 2; }
  export -f grep
  check grep-error 2 "$safe"
)
