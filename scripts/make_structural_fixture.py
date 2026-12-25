#!/usr/bin/env python3
"""Create a clearly marked structural SQLite fixture for pipeline tests.

The fixture contains NO Quranic Arabic. Word text values are
FIXTURE_WORD_NOT_QURAN#<id> and must never be shown as Mushaf text.
"""

from __future__ import annotations

import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "data" / "fixtures" / "structural-layout.sqlite"
PAGES = 548
LINES = 16
MARKER = "FIXTURE_WORD_NOT_QURAN"


def main() -> None:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    if OUT.exists():
        OUT.unlink()
    conn = sqlite3.connect(OUT)
    conn.executescript(
        """
        CREATE TABLE info (name TEXT, number_of_pages INTEGER, lines_per_page INTEGER, font_name TEXT);
        CREATE TABLE words (id INTEGER PRIMARY KEY, word_key TEXT, surah INTEGER, ayah INTEGER, position INTEGER, text TEXT NOT NULL);
        CREATE TABLE pages (
          page_number INTEGER, line_number INTEGER, line_type TEXT, is_centered INTEGER,
          first_word_id INTEGER, last_word_id INTEGER, surah_number INTEGER,
          PRIMARY KEY (page_number, line_number)
        );
        CREATE TABLE tajweed_spans (
          surah INTEGER, ayah INTEGER, word_id INTEGER, start_scalar INTEGER, end_scalar INTEGER,
          rule TEXT, script_family TEXT, source TEXT, review_status TEXT
        );
        """
    )
    conn.execute(
        "INSERT INTO info VALUES (?, ?, ?, ?)",
        ("STRUCTURAL FIXTURE — NOT QURAN TEXT", PAGES, LINES, "none"),
    )
    next_id = 1
    for page in range(1, PAGES + 1):
        for line in range(1, LINES + 1):
            if page == 1 and line == 1:
                conn.execute(
                    "INSERT INTO pages VALUES (?, ?, 'surah_name', 1, NULL, NULL, 1)",
                    (page, line),
                )
                continue
            if page == 1 and line == 2:
                conn.execute(
                    "INSERT INTO pages VALUES (?, ?, 'basmallah', 1, NULL, NULL, NULL)",
                    (page, line),
                )
                continue
            first = next_id
            last = next_id + 3
            for word_id in range(first, last + 1):
                conn.execute(
                    "INSERT INTO words VALUES (?, ?, 1, 1, ?, ?)",
                    (word_id, f"fixture:{word_id}", word_id, f"{MARKER}#{word_id}"),
                )
            conn.execute(
                "INSERT INTO pages VALUES (?, ?, 'ayah', 0, ?, ?, NULL)",
                (page, line, first, last),
            )
            next_id = last + 1
    conn.commit()
    conn.close()
    print(f"Wrote structural fixture {OUT}")


if __name__ == "__main__":
    main()
