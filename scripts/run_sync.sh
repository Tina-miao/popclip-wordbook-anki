#!/bin/zsh

set -euo pipefail

SCRIPT_DIR="${0:A:h}"
/usr/bin/python3 "$SCRIPT_DIR/sync_wordbook_to_anki.py" >/dev/null 2>&1
