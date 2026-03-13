#!/bin/zsh

set -euo pipefail

SCRIPT_DIR="${0:A:h}"
WORD_DIR="$HOME/Nutstore Files/wordbook"
WORD_FILE="$WORD_DIR/words.csv"

mkdir -p "$WORD_DIR"

if [[ ! -f "$WORD_FILE" ]]; then
  printf 'word,meaning,count,note,anki_synced,anki_note_id\n' > "$WORD_FILE"
elif [[ "$(head -n 1 "$WORD_FILE")" != 'word,meaning,count,note,anki_synced,anki_note_id' ]]; then
  "$SCRIPT_DIR/migrate_wordbook.sh" >/dev/null 2>&1 || true
fi

TEXT_RAW="${1:-}"
TEXT="$(printf '%s' "$TEXT_RAW" | tr '\n' ' ' | sed -E 's/[[:space:]]+/ /g; s/^ //; s/ $//')"
[[ -z "$TEXT" ]] && exit 1

LOOKUP_RESULT="$(/usr/bin/swift "$SCRIPT_DIR/dict_lookup.swift" "$TEXT" 2>/dev/null || true)"
POS="${LOOKUP_RESULT%%$'\t'*}"
DEFINITION="${LOOKUP_RESULT#*$'\t'}"
if [[ "$LOOKUP_RESULT" == "$POS" ]]; then
  DEFINITION=""
fi

MEANING="$DEFINITION"
if [[ -n "$POS" && -n "$DEFINITION" ]]; then
  MEANING="$POS $DEFINITION"
elif [[ -n "$POS" ]]; then
  MEANING="$POS"
fi

/usr/bin/ruby "$SCRIPT_DIR/save_word.rb" "$WORD_FILE" "$TEXT" "$MEANING"

NOTE_ID="$(/usr/bin/python3 "$SCRIPT_DIR/push_to_anki.py" "$TEXT" "$MEANING" 2>/dev/null || true)"
if [[ -n "$NOTE_ID" ]]; then
  /usr/bin/ruby "$SCRIPT_DIR/update_sync_status.rb" "$WORD_FILE" "$TEXT" "1" "$NOTE_ID" >/dev/null 2>&1 || true
fi
