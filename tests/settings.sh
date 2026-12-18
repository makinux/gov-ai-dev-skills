#!/usr/bin/env bash
# bash tests/settings.sh で設定例の保護対象を照合する。実ファイルは開かない。
set -eu
jq -e '
  .permissions.deny as $rules
  | .sandbox.filesystem.denyRead as $read_paths
  | .sandbox.filesystem.denyWrite as $write_paths
  | ([
      "./.env", "./.env.local", "./secrets/**", "~/.aws/**", "~/.ssh/**",
      "~/.config/gcloud/**", "~/.azure/**", "~/.kube/config", "~/.gnupg/**"
    ] | all(.[];
      (if . == "./.env.local" then ".env.*" else ltrimstr("./") end) as $read
      | rtrimstr("/**") as $path
      | ($rules | index("Read(\($read))") != null)
        and ($read_paths | index($path) != null)))
    and ([
      "./.claude/settings.json", "./.claude/settings.local.json",
      "./.claude/hooks/**", "./.git/hooks/**"
    ] | all(.[];
      ltrimstr("./") as $edit
      | rtrimstr("/**") as $path
      | ($rules | index("Edit(\($edit))") != null)
        and ($write_paths | index($path) != null)))
' gov-ai-dev-repo-setup/assets/claude-settings.example.json

jq -e '
  .permissions.deny as $rules
  | .sandbox.filesystem.denyRead as $read_paths
  | [
      "~/.aws/**", "~/.ssh/**", "~/.config/gcloud/**",
      "~/.azure/**", "~/.kube/config", "~/.gnupg/**"
    ]
  | all(.[];
      . as $read
      | rtrimstr("/**") as $path
      | ($rules | index("Read(\($read))") != null)
        and ($read_paths | index($path) != null))
' gov-ai-dev-repo-setup/assets/managed-settings.example.json
