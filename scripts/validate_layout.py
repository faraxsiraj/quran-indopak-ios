#!/usr/bin/env python3
"""Validate an ingested IndoPak 16-line database: 548 pages, 16 lines, Unicode integrity."""

from __future__ import annotations

import argparse
import sqlite3
import sys
from pathlib import Path

EXPECTED_PAGES = 548
EXPECTED_LINES = 16
FIXTURE_MARKER = "FIXTURE_WORD_NOT_QURAN"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "database",
        nargs="?",
        default=str(Path(__file__).resolve().parents[1] / "data" / "processed" / "quran-indopak.sqlite"),
    )
    parser.add_argument("--allow-fixture-markers", action="store_true")
    args = parser.parse_args()
    path = Path(args.database)
    if not path.exists():
        raise SystemExit(f"{path} does not exist")

    conn = sqlite3.connect(f"file:{path}?mode=ro", uri=True)
    info = conn.execute("SELECT name, number_of_pages, lines_per_page, font_name FROM info LIMIT 1").fetchone()
    if not info:
        raise SystemExit("info table is empty")
    name, pages, lines, font = info
    if int(pages) != EXPECTED_PAGES or int(lines) != EXPECTED_LINES:
        raise SystemExit(f"info reports {pages} pages / {lines} lines")

    line_count = conn.execute("SELECT COUNT(*) FROM pages").fetchone()[0]
    if line_count != EXPECTED_PAGES * EXPECTED_LINES:
        raise SystemExit(f"pages table has {line_count} rows")

    for page in range(1, EXPECTED_PAGES + 1):
        count = conn.execute("SELECT COUNT(*) FROM pages WHERE page_number = ?", (page,)).fetchone()[0]
        if count != EXPECTED_LINES:
            raise SystemExit(f"page {page} has {count} lines")

    bad_ayah = conn.execute(
        """
        SELECT page_number, line_number FROM pages
        WHERE line_type = 'ayah' AND (first_word_id IS NULL OR last_word_id IS NULL OR first_word_id > last_word_id)
        """
    ).fetchall()
    if bad_ayah:
        raise SystemExit(f"ayah lines missing word ranges: {bad_ayah[:5]}")

    words = conn.execute("SELECT id, text FROM words").fetchall()
    if not words:
        raise SystemExit("words table is empty")
    for word_id, text in words:
        if not text:
            raise SystemExit(f"word {word_id} is empty")
        if "\ufffd" in text:
            raise SystemExit(f"word {word_id} contains U+FFFD")
        if not args.allow_fixture_markers and FIXTURE_MARKER in text:
            raise SystemExit(f"word {word_id} contains fixture marker")

    missing = conn.execute(
        """
        SELECT p.page_number, p.line_number, p.first_word_id
        FROM pages p
        WHERE p.line_type = 'ayah'
          AND NOT EXISTS (SELECT 1 FROM words w WHERE w.id = p.first_word_id)
        LIMIT 5
        """
    ).fetchall()
    if missing:
        raise SystemExit(f"layout word ids missing from words table: {missing}")

    print(
        f"OK {path}: {name}; {pages} pages; {lines} lines/page; font={font}; {len(words)} words"
    )
    conn.close()
    return 0


if __name__ == "__main__":
    sys.exit(main())
