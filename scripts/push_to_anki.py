#!/usr/bin/env python3

import json
import sys
import urllib.request

ANKI_URL = "http://127.0.0.1:8765"
DECK_NAME = "Wordbook"

MODEL_CANDIDATES = [
    ("问答题", "正面", "背面"),
    ("Basic", "Front", "Back"),
    ("问答题（附翻转卡片）", "正面", "背面"),
    ("问答题（可选附翻转卡片）", "正面", "背面"),
    ("问答题（输入答案）", "正面", "背面"),
]


def invoke(action, params=None):
    payload = {"action": action, "version": 6}
    if params is not None:
        payload["params"] = params
    req = urllib.request.Request(
        ANKI_URL,
        data=json.dumps(payload).encode(),
        headers={"Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=3) as resp:
        data = json.loads(resp.read().decode())
    if data.get("error"):
        raise RuntimeError(data["error"])
    return data.get("result")


def resolve_model():
    model_names = invoke("modelNames") or []
    for candidate, front, back in MODEL_CANDIDATES:
        if candidate in model_names:
            return candidate, front, back
    raise RuntimeError("no supported note type found")


def find_existing_note_id(word):
    note_ids = invoke("findNotes", {"query": f'deck:"{DECK_NAME}"'})
    if not note_ids:
        return None
    infos = invoke("notesInfo", {"notes": note_ids}) or []
    for info in infos:
        fields = info.get("fields", {})
        for key in ("正面", "Front"):
            value = fields.get(key, {}).get("value", "")
            if value == word:
                return info.get("noteId")
    return None


def push_note(word, meaning):
    if not word:
        return None

    invoke("createDeck", {"deck": DECK_NAME})
    model_name, front_field, back_field = resolve_model()
    note = {
        "deckName": DECK_NAME,
        "modelName": model_name,
        "fields": {
            front_field: word,
            back_field: meaning,
        },
        "options": {
            "allowDuplicate": False,
            "duplicateScope": "deck",
            "duplicateScopeOptions": {
                "deckName": DECK_NAME,
                "checkChildren": False,
                "checkAllModels": False,
            },
        },
        "tags": ["popclip", "wordbook"],
    }
    can_add = invoke("canAddNotes", {"notes": [note]})
    if can_add and can_add[0]:
        return invoke("addNote", {"note": note})
    return find_existing_note_id(word)


def main():
    if len(sys.argv) < 3:
        raise SystemExit("usage: push_to_anki.py WORD MEANING")
    note_id = push_note(sys.argv[1].strip(), sys.argv[2].strip())
    if note_id is not None:
        print(note_id)


if __name__ == "__main__":
    main()
