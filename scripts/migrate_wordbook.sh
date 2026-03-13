#!/bin/zsh

set -euo pipefail

SCRIPT_DIR="${0:A:h}"
WORD_FILE="$HOME/Nutstore Files/wordbook/words.csv"
TMP_FILE="$WORD_FILE.tmp"

/usr/bin/ruby "$SCRIPT_DIR/migrate_wordbook.rb" "$WORD_FILE" "$TMP_FILE" "$SCRIPT_DIR/dict_lookup.swift"
mv "$TMP_FILE" "$WORD_FILE"
