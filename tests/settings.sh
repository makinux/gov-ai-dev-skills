#!/usr/bin/env bash
# bash tests/settings.sh で設定例の保護対象を照合する。実ファイルは開かない。
set -eu
jq -e '
  .permissions.deny as $rules
  | .sandbox.filesystem.denyRead as $paths
  | [
      "./.env", "./.env.local", "./secrets/**", "~/.aws/**", "~/.ssh/**",
      "~/.config/gcloud/**", "~/.azure/**", "~/.kube/config", "~/.gnupg/**"
    ]
  | all(.[];
      (if . == "./.env.local" then "./.env.*" else . end) as $read
      | rtrimstr("/**") as $path
      | ($rules | index("Read(\($read))") != null)
        and ($paths | index($path) != null))
' gov-ai-dev-repo-setup/assets/claude-settings.example.json
