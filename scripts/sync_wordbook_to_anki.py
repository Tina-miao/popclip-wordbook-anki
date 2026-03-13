#!/usr/bin/env python3

import csv
import os
import tempfile

from push_to_anki import find_existing_note_id, invoke, push_note

WORD_FILE = os.path.expanduser("~/Nutstore Files/wordbook/words.csv")


def anki_available():
    try:
        invoke("version")
        return True
    except Exception:
        return False


def normalize_synced(value: str) -> str:
    return "1" if str(value).strip() == "1" else "0"


def sync_rows():
    if not os.path.exists(WORD_FILE):
        return 0

    expected = ["word", "meaning", "count", "note", "anki_synced", "anki_note_id"]
    with open(WORD_FILE, newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        rows = list(reader)
        fieldnames = reader.fieldnames or []

    if fieldnames != expected:
        for row in rows:
            for key in expected:
                row.setdefault(key, "")

    synced = 0
    for row in rows:
        word = (row.get("word") or "").strip()
        meaning = (row.get("meaning") or "").strip()
        synced_flag = normalize_synced(row.get("anki_synced", "0"))
        note_id = (row.get("anki_note_id") or "").strip()

        if not word:
            row["anki_synced"] = "0"
            row["anki_note_id"] = ""
            continue
        if synced_flag == "1" and note_id:
            row["anki_synced"] = "1"
            continue
        if synced_flag == "1" and not note_id:
            existing_id = find_existing_note_id(word)
            row["anki_synced"] = "1"
            row["anki_note_id"] = "" if existing_id is None else str(existing_id)
            continue
        try:
            new_note_id = push_note(word, meaning)
            row["anki_synced"] = "1"
            row["anki_note_id"] = "" if new_note_id is None else str(new_note_id)
            synced += 1
        except Exception:
            row["anki_synced"] = "0"

    fd, tmp_path = tempfile.mkstemp(prefix="wordbook_sync_", suffix=".csv")
    os.close(fd)
    try:
        with open(tmp_path, "w", newline="", encoding="utf-8") as f:
            writer = csv.DictWriter(f, fieldnames=expected)
            writer.writeheader()
            for row in rows:
                out = {key: row.get(key, "") for key in expected}
                out["anki_synced"] = normalize_synced(out.get("anki_synced", "0"))
                writer.writerow(out)
        os.replace(tmp_path, WORD_FILE)
    finally:
        if os.path.exists(tmp_path):
            os.unlink(tmp_path)
    return synced


def main():
    if anki_available():
        sync_rows()


if __name__ == "__main__":
    main()
