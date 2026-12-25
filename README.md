# quran-indopak-ios

Native Swift / SwiftUI iOS reader for the **IndoPak 16-line Taj Company Mushaf** (548 pages, 16 lines per page) with colour-coded Tajweed.

This first milestone is the foundation: a Linux-testable `QuranCore` package, an XcodeGen iOS app scaffold, a QUL ingest pipeline, and authenticity/licensing docs. Verified Quranic Arabic is **not** bundled yet, because QUL downloads currently require signing in.

## What this milestone includes

- `Packages/QuranCore` — domain models (`Surah`, `Ayah`, `Word`, `MushafPage`, `MushafLine`, `TajweedRule`, `TajweedSpan`, `ReadingMode`), repository protocols, SHA-256 integrity checks, 548×16 layout invariants, and Tajweed span validation.
- iOS SwiftUI app (`project.yml` + `App/QuranIndoPak`) with:
  - RTL 548-page Mushaf pager
  - Text mode vs page-image mode
  - Surah / Juz / page index
  - Tajweed toggle and colour legend
  - Reading settings (font size, display mode)
  - UIKit/CoreText line renderer
  - Tajweed & typography harness for Al-Fatihah (1:1–1:7) and 2:282
  - Empty states when verified text or a licensed scan pack is missing
- `scripts/` ingest, layout/Unicode validation, and SHA-256 manifest generation
- `docs/DATA_SOURCES.md` and `docs/TAJWEED_VERIFICATION.md`

## Authenticity rules

- Quranic Arabic is never invented or rewritten. Missing data produces an empty state.
- Unit tests use structural fixtures marked `FIXTURE_WORD_NOT_QURAN`. Those markers are rejected if presented as Mushaf text.
- Unlicensed Mushaf scans, the IndoPak Nastaleeq font, and QUL script dumps stay out of git until a manual fetch and licence review.
- `cpfair/quran-tajweed` offsets target Tanzil Uthmani 2017. They are not applied to IndoPak text. Derived highlights stay pending Hafiz/Qari review.

## Linux: core tests

```bash
# Swift 6.x toolchain required
cd Packages/QuranCore
swift test
```

The package links system SQLite (`libsqlite3-dev` on Ubuntu).

Pipeline fixture check (no Quran text):

```bash
python3 scripts/make_structural_fixture.py
python3 scripts/validate_layout.py data/fixtures/structural-layout.sqlite --allow-fixture-markers
```

## macOS / Xcode setup

1. Install Xcode 15+ and [XcodeGen](https://github.com/yonaskolb/XcodeGen).
2. From the repo root:

```bash
xcodegen generate
open QuranIndoPak.xcodeproj
```

3. Select an iOS Simulator and run the `QuranIndoPak` scheme.

The Xcode project is generated and gitignored so it can be recreated cleanly.

### Data setup (manual QUL fetch)

QUL download URLs currently redirect to sign-in. Follow `docs/DATA_SOURCES.md`:

1. Sign in at [https://qul.tarteel.ai/users/sign_in](https://qul.tarteel.ai/users/sign_in).
2. Download the IndoPak 16-line Taj Company layout SQLite and the Indopak Nastaleeq word-by-word script.
3. Place the zips in `data/raw/`.
4. Run:

```bash
python3 scripts/ingest_qul.py
python3 scripts/validate_layout.py
python3 scripts/validate_unicode.py
python3 scripts/generate_sha256_manifest.py
```

5. Copy `data/processed/quran-indopak.sqlite` and `data/processed/integrity-manifest.json` to `App/QuranIndoPak/Resources/Data/`.
6. If font permission is confirmed, place the unmodified TTF at `App/QuranIndoPak/Resources/Fonts/IndopakNastaleeq.ttf`.
7. Rebuild on macOS. The app verifies SHA-256 on launch and blocks text mode if the bundle was altered.

### Page-image mode

Ready for a licensed 548-page colour-coded pack named `page-001.png` … `page-548.png`. Until that pack is configured, the app shows an empty state. Do not add unlicensed scans.

## Licensing snapshot

| Resource | Licence | Bundled now? |
| --- | --- | --- |
| QUL IndoPak 16-line Taj Company layout | CC BY 4.0 | No — sign-in required |
| QUL Indopak Nastaleeq word-by-word script | Sadaqa-e-Jaria (QuranWBW terms) | No — sign-in required |
| Indopak Nastaleeq font | Sadaqa-e-Jaria; no modification; permission for commercial use | No |
| Tanzil text | CC BY 3.0, verbatim only | No — Uthmani/simple, not this IndoPak script |
| Taj Company page scans | Taj Company / authorised licence required | No |

Full notes: `docs/DATA_SOURCES.md`.

## Next steps

1. Manually fetch QUL exports, ingest, and verify the 548×16 layout against the published Mushaf.
2. Confirm IndoPak Nastaleeq font permission, then inspect the typography harness on Simulator/device (joining, diacritics, RTL).
3. Compare CoreText shaping with HarfBuzz if the licensed face uses features CoreText skips.
4. Author or license IndoPak-native Tajweed spans; complete the Qari checklist in `docs/TAJWEED_VERIFICATION.md`.
5. Integrate a licensed 548-page colour-coded scan pack for page-image mode.
6. After a licensed data ingest, produce a TestFlight build using `docs/TESTFLIGHT_SETUP.md`.

## CI and TestFlight

- `.github/workflows/ci.yml` runs `swift test` on Linux and an unsigned iOS Simulator build on `macos-latest`.
- `.github/workflows/testflight.yml` archives and uploads to TestFlight when you dispatch the workflow or push a `v*` tag.

Follow the checklist in [`docs/TESTFLIGHT_SETUP.md`](docs/TESTFLIGHT_SETUP.md): merge to `main`, register a unique bundle ID in your own Apple account, add the four Actions secrets, then run **TestFlight**. Without QUL ingest, the TestFlight build opens with empty states.

## Verification status

- `swift test` for `QuranCore` is intended to run on Linux and macOS.
- SwiftUI, CoreText, font registration, and the 548-page pager require Xcode / iOS Simulator on macOS. Those surfaces are scaffolded here and still need that device pass.
- GitHub Actions macOS archive and a live TestFlight upload can only be confirmed on GitHub’s macOS runners with your App Store Connect secrets.
