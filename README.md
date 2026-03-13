# PopClip Wordbook Anki

Collect words from PopClip, save them to a local CSV wordbook, and sync them into Anki via AnkiConnect.

## Features

- PopClip button: `收词`
- Local CSV wordbook with:
  - `word`
  - `meaning`
  - `count`
  - `note`
  - `anki_synced`
  - `anki_note_id`
- Case-insensitive dedupe (`code` and `Code` are treated as one word)
- Auto-sync to Anki when Anki is open
- Background retry via `launchd` when Anki was closed at capture time

## Requirements

- macOS
- PopClip
- Anki
- AnkiConnect add-on in Anki: `2055492159`
- Command line tools available on macOS by default:
  - `python3`
  - `ruby`
  - `swift`
  - `zsh`

## Install

1. Clone or download this repo.
2. Run:

```bash
./install.sh
```

3. Open Anki and install AnkiConnect with code `2055492159`.
4. Open the generated PopClip snippet and install it in PopClip.

After that:

- Select an English word
- Click `收词`
- The word is written to `~/Nutstore Files/wordbook/words.csv`
- If Anki is open, it is also pushed to deck `Wordbook`

## Files

- `scripts/`: core logic
- `templates/`: PopClip and LaunchAgent templates
- `install.sh`: install/update everything
- `uninstall.sh`: remove installed files

## Notes

- The Anki note type is auto-detected. It prefers:
  - `问答题`
  - `Basic`
- Existing note IDs are written back to `anki_note_id` for newly synced rows.

## License

MIT
