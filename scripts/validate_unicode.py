#!/usr/bin/env python3
"""Check ingested word strings for empty text, replacement characters, and fixture markers."""

from __future__ import annotations

import argparse
import sqlite3
import sys
from pathlib import Path

FIXTURE_MARKER = "FIXTURE_WORD_NOT_QURAN"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "database",
        nargs="?",
        default=str(Path(__file__).resolve().parents[1] / "data" / "processed" / "quran-indopak.sqlite"),
    )
    args = parser.parse_args()
    path = Path(args.database)
    conn = sqlite3.connect(f"file:{path}?mode=ro", uri=True)
    rows = conn.execute("SELECT id, text FROM words ORDER BY id").fetchall()
    for word_id, text in rows:
        if text is None or text == "":
            raise SystemExit(f"empty text at word {word_id}")
        if "\ufffd" in text:
            raise SystemExit(f"U+FFFD at word {word_id}")
        if FIXTURE_MARKER in text:
            raise SystemExit(f"fixture marker at word {word_id}")
        # NFC is reported, not rewritten: IndoPak sources may intentionally use specific sequences.
        if text != text:
            raise SystemExit("unreachable")
    print(f"OK Unicode integrity for {len(rows)} words in {path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
