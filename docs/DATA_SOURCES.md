# Data sources, licensing, and authenticity

This app is built around the **IndoPak 16-line Taj Company Mushaf (548 pages)**. Quranic Arabic is never invented, rewritten, or filled in from memory. If a verified source file is missing, the UI shows an empty state.

QUL downloads currently redirect to a sign-in page (`https://qul.tarteel.ai/users/sign_in`). This repository therefore **does not vendor** the layout database, IndoPak script, font files, or any Mushaf scans. Fetch them manually, then run the ingest pipeline.

## Required Unicode-text stack

Rendering a page-accurate Unicode Mushaf needs three matching QUL resources. Mixing a different script or font will break word ranges and IndoPak mark placement.

### 1. Mushaf layout — Indopak 16 lines (Taj Company)

| Field | Value |
| --- | --- |
| Resource | [Indopak 16 lines layout (Taj company)](https://qul.tarteel.ai/resources/mushaf-layout/indopak-16-lines-layout-taj-company) |
| Pages / lines | 548 pages, 16 lines per page |
| Formats | SQLite (`taj-indopak-16-lines.db.zip`, download id 19), DOCX |
| Published MD5 (SQLite zip) | `cc0e15e88e5cc36946b81ead3c0fd145` |
| Licence | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| What the licence covers | QUL layout data: which page, line, and word range each line uses |
| What it does **not** cover | The printed Taj Company Mushaf design, calligraphy, or page scans (those remain Taj Company, Lahore) |

SQLite schema used by the ingest script:

- `info`: `name`, `number_of_pages`, `lines_per_page`, `font_name`
- `pages`: `page_number`, `line_number`, `line_type` (`ayah` / `surah_name` / `basmallah`), `is_centered`, `first_word_id`, `last_word_id`, `surah_number`

### 2. Quran script — Indopak Nastaleeq, word by word

| Field | Value |
| --- | --- |
| Resource | [Indopak Nastaleeq script — Word by Word](https://qul.tarteel.ai/resources/quran-script/indopak-nastaleeq-script-word-by-word) |
| Formats | JSON (`indopak-nastaleeq.json.zip`, download id 99), SQLite (`indopak-nastaleeq.db.zip`, download id 100) |
| Published MD5 | JSON zip `f524b12a377a7260a96f725e590c97ce`; SQLite zip `0a6c559f45d307513c9f52e3747a3612` |
| Licence | Sadaqa-e-Jaria |
| Rights holders | Ayman Siddiqui and R. Siddiqua (QuranWBW / Quran.com IndoPak text) |

QUL’s published terms for this text: use only in free apps with no ads and no paywall, with clear credit. Do not change the Quran text in a way that misrepresents it. Do not remove credits. Commercial use, and free apps with paid premium features, need written permission: `quranwbw@gmail.com`.

The text is prepared for the matching IndoPak Nastaleeq / AlQuranNeo font. Other fonts may place waqf marks and spacing incorrectly.

Prefer the SQLite export: layout `first_word_id` / `last_word_id` join to the script’s global word `id`.

### 3. Font — Indopak Nastaleeq

| Field | Value |
| --- | --- |
| Resource | [Indopak Nastaleeq font](https://qul.tarteel.ai/resources/font/indopak-nastaleeq-font) |
| Formats | TTF (download id 1026), WOFF, WOFF2 |
| Published MD5 (TTF zip) | `8c4403047e8adabcb6e1898407678942` |
| Licence | Sadaqa-e-Jaria |

QUL’s notes: the font is by Ayman Siddiqui. Use only in free apps with no ads and no paywall, with clear credit. Do not sell, modify, or relicense the font files or make derivative fonts. Commercial use needs written permission (`quranwbw@gmail.com`). The embedded font notice also asks for written notice before distribution.

**This repository does not commit the font.** After permission is confirmed, place the unmodified TTF at `App/QuranIndoPak/Resources/Fonts/IndopakNastaleeq.ttf` and add it to `UIAppFonts` if needed. Until then the app falls back to a system Arabic face and labels that fallback as non-authentic for IndoPak inspection.

## Optional metadata (navigation only)

These files contain names and ranges, not verse text:

- [Surah names](https://qul.tarteel.ai/resources/quran-metadata/surah-names) — CC BY 4.0 (JSON id 117, SQLite id 118)
- [Juz](https://qul.tarteel.ai/resources/quran-metadata/juz) — CC BY 4.0 (JSON id 113, SQLite id 114)

The app ships a built-in surah/juz catalog for index UI. Page jumps still require the ingested 548-page layout.

## Tanzil

[Tanzil Quran Text](https://tanzil.net) is a separately verified Uthmani/simple text distributed under **Creative Commons Attribution 3.0**. Verbatim copying is allowed; **changing the text is not**. Any use must credit the Tanzil Project and link to [https://tanzil.net](https://tanzil.net).

Tanzil is **not** the IndoPak Nastaleeq script used by this Mushaf. It is documented here because:

- it is a widely used integrity reference for Hafs text;
- `cpfair/quran-tajweed` offsets are defined against a **Tanzil Uthmani ~2017** snapshot, not IndoPak Unicode.

Do not substitute Tanzil Uthmani strings for QUL IndoPak words. Do not apply Tanzil/Uthmani character offsets to IndoPak text. See `docs/TAJWEED_VERIFICATION.md`.

## Manual QUL fetch (sign-in required)

Unauthenticated requests to the download URLs currently 302 to `/users/sign_in`.

1. Create or sign in to a QUL account at [https://qul.tarteel.ai/users/sign_in](https://qul.tarteel.ai/users/sign_in).
2. Open the layout page and download the SQLite zip:  
   [https://qul.tarteel.ai/resources/mushaf-layout/indopak-16-lines-layout-taj-company](https://qul.tarteel.ai/resources/mushaf-layout/indopak-16-lines-layout-taj-company)  
   Direct download (after sign-in): `/resources/mushaf-layout/indopak-16-lines-layout-taj-company/download/19`
3. Open the word-by-word script page and download SQLite (preferred) or JSON:  
   [https://qul.tarteel.ai/resources/quran-script/indopak-nastaleeq-script-word-by-word](https://qul.tarteel.ai/resources/quran-script/indopak-nastaleeq-script-word-by-word)  
   SQLite: `.../download/100` · JSON: `.../download/99`
4. Optionally download the TTF font **only if** the Sadaqa-e-Jaria / QuranWBW terms are satisfied for this app:  
   [https://qul.tarteel.ai/resources/font/indopak-nastaleeq-font](https://qul.tarteel.ai/resources/font/indopak-nastaleeq-font)  
   TTF: `.../download/1026`
5. Compare downloaded zip MD5 values with the published hashes above.
6. Copy the files into `data/raw/` using the original filenames (`taj-indopak-16-lines.db.zip`, `indopak-nastaleeq.db.zip`, …).
7. Run:

```bash
python3 scripts/ingest_qul.py
python3 scripts/validate_layout.py
python3 scripts/validate_unicode.py
python3 scripts/generate_sha256_manifest.py
```

8. Copy `data/processed/quran-indopak.sqlite` and `data/processed/integrity-manifest.json` into `App/QuranIndoPak/Resources/Data/`.
9. Rebuild the iOS app on macOS. On launch, `QuranCore` verifies the SHA-256 manifest and refuses to render text if any file was altered.

`data/raw/` and processed Quran databases are gitignored so authentic text is added by the developer, not silently committed without a licence review.

## Page-image reader mode

The UI and `PageImageProvider` are ready for **548 authentic, licensed, colour-coded 16-line Taj Company page images**.

Rules:

- Do not commit, scrape, or bundle unlicensed Mushaf scans or photographs.
- A future pack must be licensed from the rights holder (Taj Company or an authorised distributor) for the exact 16-line colour-coded edition.
- Local cache layout: `page-001.png` … `page-548.png` (png/jpg/webp) in the app caches directory `LicensedPagePack/`, or in `App/QuranIndoPak/Resources/PageImages/` for a licensed bundle.
- Until that pack is configured, Page-image mode shows a dedicated empty state.

## What unit tests may contain

Unit tests use **structural fixtures only**: page counts, line types, word ids, and marker strings such as `FIXTURE_WORD_NOT_QURAN#12`. Those markers are rejected by Unicode integrity checks if anyone tries to present them as Quran text.

## Translations and tafsir

No translations or tafsir are bundled. Adding them later requires a named source, a compatible licence, and an update to this file.

## Integrity model

After ingest, the Quran database is opened **read-only**. The app hashes bundled files with SHA-256 and compares them to `integrity-manifest.json`. A mismatch blocks Unicode text mode.
