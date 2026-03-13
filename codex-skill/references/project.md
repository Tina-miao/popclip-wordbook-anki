# Project Reference

## Repo

- GitHub: `https://github.com/Tina-miao/popclip-wordbook-anki`

## Purpose

Install a macOS workflow that:

- adds a PopClip `收词` action
- writes words into `~/Nutstore Files/wordbook/words.csv`
- pushes words into the Anki deck `Wordbook`
- retries syncing in the background through `launchd`

## Prerequisites

- macOS
- `PopClip`
- `Anki`
- Anki add-on `AnkiConnect` with code `2055492159`

## Installed Outputs

- Repo clone location chosen at install time
- `~/Nutstore Files/wordbook/words.csv`
- `~/.local/share/popclip-wordbook-anki/`
- `~/Library/LaunchAgents/com.maoxx.wordbook-anki-sync.plist`
