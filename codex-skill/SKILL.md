---
name: popclip-wordbook-anki
description: Install, update, repair, and verify the PopClip to Anki wordbook workflow on macOS. Use when Codex needs to set up PopClip word collection, local CSV wordbook storage, AnkiConnect syncing, launchd background sync, or troubleshoot this workflow on a new or existing Mac.
---

# PopClip Wordbook Anki

Use this skill to deploy or maintain the PopClip wordbook workflow backed by this repository.

## Workflow

1. Read [references/project.md](references/project.md) for the repo layout and install prerequisites.
2. Use [scripts/install_or_update.sh](scripts/install_or_update.sh) to clone or update the repo into a local working directory.
3. Run the repo's `install.sh`.
4. Verify:
   - `PopClip` is installed and has the `收词` snippet.
   - `Anki` is installed.
   - `AnkiConnect` is available on `http://127.0.0.1:8765`.
   - `~/Nutstore Files/wordbook/words.csv` exists.
   - `~/Library/LaunchAgents/com.maoxx.wordbook-anki-sync.plist` is loaded.
5. If the user reports problems, inspect:
   - the repo scripts under `scripts/`
   - the installed launch agent
   - `words.csv`
   - AnkiConnect reachability

## Verification Commands

```bash
test -f "$HOME/Nutstore Files/wordbook/words.csv"
test -f "$HOME/Library/LaunchAgents/com.maoxx.wordbook-anki-sync.plist"
python3 - <<'PY'
import json, urllib.request
req = urllib.request.Request(
    'http://127.0.0.1:8765',
    data=json.dumps({'action': 'version', 'version': 6}).encode(),
    headers={'Content-Type': 'application/json'},
)
print(urllib.request.urlopen(req, timeout=3).read().decode())
PY
```

If AnkiConnect is unavailable, tell the user to open `Anki` and install add-on `2055492159`.
