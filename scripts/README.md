# Data pipeline scripts

QUL downloads currently require a signed-in session. These scripts operate on files you place in `data/raw/` after the manual fetch documented in `docs/DATA_SOURCES.md`.

```bash
python3 scripts/ingest_qul.py
python3 scripts/validate_layout.py
python3 scripts/validate_unicode.py
python3 scripts/generate_sha256_manifest.py
```

Pipeline tests that must not use Quranic text:

```bash
python3 scripts/make_structural_fixture.py
python3 scripts/validate_layout.py data/fixtures/structural-layout.sqlite --allow-fixture-markers
```

The iOS app refuses to render fixture markers as Quran text.
