#!/bin/zsh

set -euo pipefail

REPO_DIR="${0:A:h}"
INSTALL_ROOT="$HOME/.local/share/popclip-wordbook-anki"
POPCLIP_SNIPPET="$INSTALL_ROOT/wordbook.popcliptxt"
LAUNCH_AGENTS_DIR="$HOME/Library/LaunchAgents"
LAUNCH_AGENT="$LAUNCH_AGENTS_DIR/com.maoxx.wordbook-anki-sync.plist"

mkdir -p "$INSTALL_ROOT/scripts" "$INSTALL_ROOT/templates" "$LAUNCH_AGENTS_DIR" "$HOME/Nutstore Files/wordbook"

cp "$REPO_DIR"/scripts/* "$INSTALL_ROOT/scripts/"
chmod +x "$INSTALL_ROOT"/scripts/*.sh "$INSTALL_ROOT"/scripts/*.py

sed "s|__INSTALL_ROOT__|$INSTALL_ROOT|g" "$REPO_DIR/templates/wordbook.popcliptxt.tpl" > "$POPCLIP_SNIPPET"
sed "s|__INSTALL_ROOT__|$INSTALL_ROOT|g" "$REPO_DIR/templates/com.maoxx.wordbook-anki-sync.plist.tpl" > "$LAUNCH_AGENT"

if [[ ! -f "$HOME/Nutstore Files/wordbook/words.csv" ]]; then
  printf 'word,meaning,count,note,anki_synced,anki_note_id\n' > "$HOME/Nutstore Files/wordbook/words.csv"
fi

launchctl unload "$LAUNCH_AGENT" >/dev/null 2>&1 || true
launchctl load "$LAUNCH_AGENT"

echo "Installed scripts to: $INSTALL_ROOT"
echo "PopClip snippet: $POPCLIP_SNIPPET"
echo "LaunchAgent: $LAUNCH_AGENT"
echo "Next:"
echo "1. Install AnkiConnect in Anki with code 2055492159"
echo "2. Open this file and install it in PopClip:"
echo "   $POPCLIP_SNIPPET"
