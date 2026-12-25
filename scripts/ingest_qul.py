#!/usr/bin/env python3
"""Ingest QUL IndoPak 16-line Taj Company layout + word-by-word script.

This script never invents Quranic Arabic. It copies source strings verbatim
into a read-only application database after structural and Unicode checks.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sqlite3
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"
PROCESSED = ROOT / "data" / "processed"
EXPECTED_PAGES = 548
EXPECTED_LINES = 16
FIXTURE_MARKER = "FIXTURE_WORD_NOT_QURAN"


def md5_file(path: Path) -> str:
    digest = hashlib.md5()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def unzip_if_needed(path: Path, dest: Path) -> Path:
    dest.mkdir(parents=True, exist_ok=True)
    if path.suffix == ".zip" or zipfile.is_zipfile(path):
        with zipfile.ZipFile(path) as archive:
            archive.extractall(dest)
        files = [p for p in dest.rglob("*") if p.is_file() and p.suffix.lower() in {".db", ".sqlite", ".json"}]
        if not files:
            raise SystemExit(f"No .db/.sqlite/.json found after extracting {path}")
        return files[0]
    return path


def find_raw(raw: Path, candidates: list[str]) -> Path | None:
    for name in candidates:
        direct = raw / name
        if direct.exists():
            return direct
        matches = list(raw.rglob(name))
        if matches:
            return matches[0]
    return None


def table_columns(conn: sqlite3.Connection, table: str) -> set[str]:
    rows = conn.execute(f"PRAGMA table_info({table})").fetchall()
    return {row[1] for row in rows}


def list_tables(conn: sqlite3.Connection) -> set[str]:
    rows = conn.execute("SELECT name FROM sqlite_master WHERE type='table'").fetchall()
    return {row[0] for row in rows}


def pick(columns: set[str], options: list[str]) -> str | None:
    for option in options:
        if option in columns:
            return option
    return None


def validate_unicode(word_id: int, text: str) -> None:
    if text is None or text == "":
        raise SystemExit(f"Word {word_id} has empty text")
    if "\x00" in text:
        raise SystemExit(f"Word {word_id} contains a NUL character")
    if "\ufffd" in text:
        raise SystemExit(f"Word {word_id} contains U+FFFD replacement character")
    if FIXTURE_MARKER in text:
        raise SystemExit(f"Word {word_id} contains fixture marker; refusing to ingest as Quran text")


def load_layout(path: Path) -> tuple[dict, list[tuple]]:
    conn = sqlite3.connect(f"file:{path}?mode=ro", uri=True)
    tables = list_tables(conn)
    if "pages" not in tables or "info" not in tables:
        raise SystemExit(f"Layout DB {path} must contain pages and info tables; found {sorted(tables)}")

    info_cols = table_columns(conn, "info")
    info_row = conn.execute("SELECT * FROM info LIMIT 1").fetchone()
    info_map = dict(zip([d[0] for d in conn.execute("SELECT * FROM info LIMIT 1").description], info_row))
    pages = int(info_map.get("number_of_pages") or 0)
    lines = int(info_map.get("lines_per_page") or 0)
    if pages != EXPECTED_PAGES or lines != EXPECTED_LINES:
        raise SystemExit(
            f"Layout info reports {pages} pages / {lines} lines; expected {EXPECTED_PAGES}/{EXPECTED_LINES}"
        )

    page_cols = table_columns(conn, "pages")
    required = {"page_number", "line_number", "line_type"}
    if not required.issubset(page_cols):
        raise SystemExit(f"pages table missing columns; have {sorted(page_cols)}")

    rows = conn.execute(
        """
        SELECT page_number, line_number, line_type, is_centered, first_word_id, last_word_id, surah_number
        FROM pages
        ORDER BY page_number, line_number
        """
    ).fetchall()
    conn.close()

    if len(rows) != EXPECTED_PAGES * EXPECTED_LINES:
        raise SystemExit(f"Layout has {len(rows)} lines; expected {EXPECTED_PAGES * EXPECTED_LINES}")

    seen = {(int(r[0]), int(r[1])) for r in rows}
    for page in range(1, EXPECTED_PAGES + 1):
        for line in range(1, EXPECTED_LINES + 1):
            if (page, line) not in seen:
                raise SystemExit(f"Missing layout line {page}:{line}")

    info = {
        "name": info_map.get("name") or "Indopak 16 lines layout (Taj Company)",
        "number_of_pages": pages,
        "lines_per_page": lines,
        "font_name": info_map.get("font_name") or "Indopak Nastaleeq",
    }
    return info, rows


def load_words_from_sqlite(path: Path) -> list[dict]:
    conn = sqlite3.connect(f"file:{path}?mode=ro", uri=True)
    tables = list_tables(conn)
    table = "words" if "words" in tables else None
    if table is None:
        raise SystemExit(f"Script DB {path} has no words table; found {sorted(tables)}")
    cols = table_columns(conn, table)
    id_col = pick(cols, ["id", "word_index", "word_id"])
    text_col = pick(cols, ["text", "text_indopak", "indopak"])
    surah_col = pick(cols, ["surah", "surah_number", "chapter"])
    ayah_col = pick(cols, ["ayah", "ayah_number", "verse", "verse_number"])
    position_col = pick(cols, ["position", "word", "word_number", "word_position"])
    key_col = pick(cols, ["word_key", "location", "word_location"])
    if not id_col or not text_col:
        raise SystemExit(f"Cannot map word id/text columns from {sorted(cols)}")

    words = []
    for row in conn.execute(f"SELECT * FROM {table} ORDER BY {id_col} ASC"):
        mapping = dict(zip([d[0] for d in conn.execute(f"SELECT * FROM {table} LIMIT 1").description], row))
        word_id = int(mapping[id_col])
        text = str(mapping[text_col])
        validate_unicode(word_id, text)
        location = mapping.get(key_col) if key_col else None
        surah = int(mapping[surah_col]) if surah_col and mapping.get(surah_col) is not None else None
        ayah = int(mapping[ayah_col]) if ayah_col and mapping.get(ayah_col) is not None else None
        position = int(mapping[position_col]) if position_col and mapping.get(position_col) is not None else None
        if location and (surah is None or ayah is None or position is None):
            parts = str(location).split(":")
            if len(parts) >= 3:
                surah, ayah, position = int(parts[0]), int(parts[1]), int(parts[2])
            elif len(parts) == 2 and position is None:
                surah, ayah = int(parts[0]), int(parts[1])
        if surah is None or ayah is None:
            raise SystemExit(f"Word {word_id} is missing surah/ayah metadata")
        if position is None:
            position = 0
        words.append(
            {
                "id": word_id,
                "word_key": location or f"{surah}:{ayah}:{position}",
                "surah": surah,
                "ayah": ayah,
                "position": position,
                "text": text,
            }
        )
    conn.close()
    return words


def load_words_from_json(path: Path) -> list[dict]:
    payload = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(payload, dict):
        raise SystemExit("Word-by-word JSON must be an object keyed by verse_key")

    words: list[dict] = []
    next_id = 1
    verse_keys = sorted(payload.keys(), key=lambda key: tuple(int(p) for p in key.split(":")[:2]))
    for verse_key in verse_keys:
        record = payload[verse_key]
        verse_words = record.get("words") or []
        for item in verse_words:
            text = item.get("text")
            location = item.get("location") or f"{verse_key}:{item.get('position')}"
            validate_unicode(next_id, text)
            parts = str(location).split(":")
            surah, ayah, position = int(parts[0]), int(parts[1]), int(parts[2]) if len(parts) > 2 else int(item.get("position") or 0)
            words.append(
                {
                    "id": next_id,
                    "word_key": location,
                    "surah": surah,
                    "ayah": ayah,
                    "position": position,
                    "text": text,  # verbatim
                }
            )
            next_id += 1
    return words


def write_app_db(info: dict, layout_rows: list[tuple], words: list[dict], dest: Path) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.exists():
        dest.unlink()
    conn = sqlite3.connect(dest)
    conn.executescript(
        """
        CREATE TABLE info (
          name TEXT, number_of_pages INTEGER, lines_per_page INTEGER, font_name TEXT, source TEXT
        );
        CREATE TABLE words (
          id INTEGER PRIMARY KEY, word_key TEXT, surah INTEGER, ayah INTEGER, position INTEGER, text TEXT NOT NULL
        );
        CREATE TABLE pages (
          page_number INTEGER, line_number INTEGER, line_type TEXT, is_centered INTEGER,
          first_word_id INTEGER, last_word_id INTEGER, surah_number INTEGER,
          PRIMARY KEY (page_number, line_number)
        );
        CREATE TABLE tajweed_spans (
          surah INTEGER, ayah INTEGER, word_id INTEGER, start_scalar INTEGER, end_scalar INTEGER,
          rule TEXT, script_family TEXT, source TEXT, review_status TEXT
        );
        CREATE INDEX words_surah_ayah ON words (surah, ayah, position);
        CREATE INDEX pages_page ON pages (page_number, line_number);
        """
    )
    conn.execute(
        "INSERT INTO info VALUES (?, ?, ?, ?, ?)",
        (info["name"], info["number_of_pages"], info["lines_per_page"], info["font_name"], "QUL"),
    )
    conn.executemany(
        "INSERT INTO words (id, word_key, surah, ayah, position, text) VALUES (:id, :word_key, :surah, :ayah, :position, :text)",
        words,
    )
    conn.executemany(
        """
        INSERT INTO pages (page_number, line_number, line_type, is_centered, first_word_id, last_word_id, surah_number)
        VALUES (?, ?, ?, ?, ?, ?, ?)
        """,
        layout_rows,
    )
    conn.commit()

    word_ids = {row[0] for row in conn.execute("SELECT id FROM words")}
    missing = []
    for page, line, line_type, _centered, first_id, last_id, _surah in layout_rows:
        if line_type != "ayah":
            continue
        if first_id is None or last_id is None:
            raise SystemExit(f"Ayah line {page}:{line} is missing a word range")
        for word_id in range(int(first_id), int(last_id) + 1):
            if word_id not in word_ids:
                missing.append(word_id)
                if len(missing) > 8:
                    break
        if missing:
            break
    if missing:
        raise SystemExit(f"Layout references word ids that are absent from the script, e.g. {missing[:8]}")

    ayah_count = conn.execute("SELECT COUNT(DISTINCT surah || ':' || ayah) FROM words").fetchone()[0]
    conn.close()
    print(f"Wrote {dest} ({len(words)} words, {ayah_count} ayah keys, {len(layout_rows)} lines)")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--raw", type=Path, default=RAW)
    parser.add_argument("--out", type=Path, default=PROCESSED / "quran-indopak.sqlite")
    args = parser.parse_args()

    raw = args.raw
    if not raw.exists():
        raise SystemExit(f"Raw directory {raw} does not exist. See docs/DATA_SOURCES.md for the manual QUL fetch.")

    layout_src = find_raw(
        raw,
        [
            "taj-indopak-16-lines.db",
            "taj-indopak-16-lines.db.zip",
            "indopak-16-lines.db",
        ],
    )
    script_sqlite = find_raw(
        raw,
        [
            "indopak-nastaleeq.db",
            "indopak-nastaleeq.db.zip",
            "indopak-nastaleeq.sqlite",
        ],
    )
    script_json = find_raw(
        raw,
        [
            "indopak-nastaleeq.json",
            "indopak-nastaleeq.json.zip",
        ],
    )
    if layout_src is None:
        raise SystemExit(
            "Missing layout export. After signing in to QUL, download taj-indopak-16-lines.db.zip into data/raw/."
        )
    if script_sqlite is None and script_json is None:
        raise SystemExit(
            "Missing IndoPak word-by-word script. Download indopak-nastaleeq.db.zip or .json.zip into data/raw/."
        )

    work = PROCESSED / "_extract"
    layout_db = unzip_if_needed(layout_src, work / "layout")
    info, layout_rows = load_layout(layout_db)

    if script_sqlite is not None:
        script_db = unzip_if_needed(script_sqlite, work / "script")
        words = load_words_from_sqlite(script_db)
        print(f"Loaded {len(words)} words from SQLite script {script_db}")
    else:
        json_path = unzip_if_needed(script_json, work / "script")
        words = load_words_from_json(json_path)
        print(
            f"Loaded {len(words)} words from JSON script {json_path}. "
            "Sequential ids were assigned in verse order; confirm they match layout first_word_id/last_word_id."
        )

    write_app_db(info, layout_rows, words, args.out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
