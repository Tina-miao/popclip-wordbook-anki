# PopClip Wordbook Anki + Codex Skill

Collect words from PopClip, save them to a local CSV wordbook, sync them into Anki via AnkiConnect, and reuse the same setup through a bundled Codex skill.

## What This Repo Contains

- A macOS project for:
  - PopClip button: `收词`
  - local CSV wordbook
  - Anki sync through AnkiConnect
  - background retry through `launchd`
- A Codex skill under [`codex-skill/`](codex-skill/) for installing, updating, repairing, and verifying this workflow on another Mac

## Features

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
- Codex skill for redeploying the same workflow elsewhere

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

## Project Install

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

## Codex Skill

The bundled skill is in [`codex-skill/`](codex-skill/).

Use it when another Codex instance should:

- install this workflow on a new Mac
- update an existing install
- verify AnkiConnect, PopClip, `launchd`, and `words.csv`
- repair a broken setup

Main files:

- [`codex-skill/SKILL.md`](codex-skill/SKILL.md)
- [`codex-skill/references/project.md`](codex-skill/references/project.md)
- [`codex-skill/scripts/install_or_update.sh`](codex-skill/scripts/install_or_update.sh)

## Repo Layout

- `scripts/`: core app logic
- `templates/`: PopClip and LaunchAgent templates
- `codex-skill/`: Codex skill for this project
- `install.sh`: install/update everything
- `uninstall.sh`: remove installed files

## Notes

- The Anki note type is auto-detected. It prefers:
  - `问答题`
  - `Basic`
- Existing note IDs are written back to `anki_note_id` for newly synced rows.

## License

MIT
