#!/bin/zsh

set -euo pipefail

REPO_URL="${1:-https://github.com/Tina-miao/popclip-wordbook-anki.git}"
TARGET_DIR="${2:-$HOME/.local/src/popclip-wordbook-anki}"

mkdir -p "${TARGET_DIR:h}"

if [[ -d "$TARGET_DIR/.git" ]]; then
  git -C "$TARGET_DIR" pull --ff-only
else
  git clone "$REPO_URL" "$TARGET_DIR"
fi

echo "$TARGET_DIR"
