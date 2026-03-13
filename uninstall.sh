#!/bin/zsh

set -euo pipefail

INSTALL_ROOT="$HOME/.local/share/popclip-wordbook-anki"
LAUNCH_AGENT="$HOME/Library/LaunchAgents/com.maoxx.wordbook-anki-sync.plist"

launchctl unload "$LAUNCH_AGENT" >/dev/null 2>&1 || true
rm -f "$LAUNCH_AGENT"
rm -rf "$INSTALL_ROOT"

echo "Removed PopClip Wordbook Anki install files."
