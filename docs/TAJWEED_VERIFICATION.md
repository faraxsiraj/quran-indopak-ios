# Tajweed annotation and verification

Colour-coded Tajweed in this app is a reading aid. It is not a substitute for a qualified teacher. No derived highlight may ship as “verified” without Hafiz/Qari sign-off.

## Why Uthmani offsets cannot be applied to IndoPak text

[`cpfair/quran-tajweed`](https://github.com/cpfair/quran-tajweed) publishes Hafs rule spans as Unicode **codepoint** offsets into a **Tanzil Uthmani** snapshot downloaded around 6 April 2017. That project states:

- indices are tied to that 2017 file;
- later Tanzil encodings drifted, so even a newer Uthmani file misaligns;
- the classifier trees assume Madani/Uthmani pronunciation marks.

The IndoPak Nastaleeq script used here differs from Tanzil Uthmani in letter forms, mark sets, word segmentation, pause symbols, and ayah-end markers. A numeric offset that is correct on Uthmani 2017 will land on the wrong IndoPak scalar, or in the middle of a different grapheme cluster.

**Rule:** `TajweedSpan.scriptFamily` must be `indopakNastaleeq` before a span is applied to this Mushaf. `QuranCore` rejects Uthmani-family spans when the expected script is IndoPak (`TajweedValidationError.uthmaniOffsetsAppliedToIndoPak`).

Any future mapping layer from Uthmani rules to IndoPak words is **derived/algorithmic**. Those spans must be stored with:

- `source = derivedAlgorithmic`
- `reviewStatus = pendingHafizReview`

The validator refuses `derivedAlgorithmic` + `approved`. Release rendering uses only `TajweedSpan.isReleaseReady` (approved and not derived).

## Annotation schema

Each span records:

| Field | Meaning |
| --- | --- |
| `verseKey` | `surah:ayah` |
| `wordID` | Optional global IndoPak word id (preferred) |
| `startScalar` / `endScalar` | Inclusive/exclusive Unicode **scalar** offsets in the annotated word (or ayah) string |
| `rule` | `TajweedRule` identifier |
| `scriptFamily` | `indopakNastaleeq` or `tanzilUthmani` |
| `source` | `indopakNative`, `derivedAlgorithmic`, or `licensedMushafPack` |
| `reviewStatus` | `pendingHafizReview`, `approved`, or `rejected` |

Offsets are never UTF-16 indices and never Uthmani codepoint indices reused on IndoPak text. The CoreText renderer converts scalar offsets to UTF-16 only at draw time.

Invariants enforced in `TajweedSpanValidator`:

- `0 <= start < end <= scalarCount`
- script family matches the rendered text
- `wordID`, when present, belongs to `verseKey`
- derived spans cannot be marked approved
- duplicate identical spans are rejected

The ingested SQLite bundle includes an empty `tajweed_spans` table so a reviewed annotation set can be loaded later without changing the schema.

## IndoPak colour categories

Taj Company colour-coded editions commonly publish a page legend. Product listings for Taj colour-coded Qurans describe at least:

| Colour | Rule family |
| --- | --- |
| Brown | Tafkhim (heavy letters) |
| Red | Qalqalah |
| Orange | Ghunnah |
| Green | Idgham |
| Blue | Ikhfa |
| Pink | Ikhfa with meem sakinah (Ikhfa Shafawi) |

Some IndoPak colour-coded prints also mark madd lengths and silent letters. Exact hues and whether natural madd is coloured vary by edition. The in-app legend (`IndoPakTajweedLegend`) follows the published Taj Company categories above and must be reconciled against the **licensed** 16-line colour-coded print before release.

Madani/Dar al-Maarifah palettes (often green ghunnah, blue qalqalah, grey silent, red/orange madd) are a **different** scheme. Do not mix the two legends.

## Mapping gap versus Uthmani rule sets

| Topic | Uthmani machine sets (e.g. cpfair) | This IndoPak app |
| --- | --- | --- |
| Base text | Tanzil Uthmani 2017 | QUL Indopak Nastaleeq word-by-word |
| Index unit | Codepoints in a concatenated Uthmani ayah | Scalars in an IndoPak word (preferred) or ayah |
| Pause / sajdah marks | Present in the 2017 Uthmani file | IndoPak waqf marks and rounded ayah markers |
| Word splits | Uthmani tokenisation | Layout word ids from the 16-line Taj Company layout |
| Colour legend | Often Dar al-Maarifah | Taj Company / IndoPak legend |
| Review | Community dataset, unmaintained | Pending qualified Hafiz/Qari review |

A responsible future pipeline is:

1. Keep Uthmani rule detection on the Uthmani text it was built for.
2. Align Uthmani words to IndoPak words with an explicit, tested map (never raw offsets).
3. Re-project highlights onto IndoPak scalars.
4. Mark every projected span `derivedAlgorithmic` / `pendingHafizReview`.
5. Have a Qari inspect the typography harness (Al-Fatihah 1:1–1:7 and 2:282) and a page sample from each juz.
6. Only then flip reviewed spans to `approved` with `source = indopakNative` or `licensedMushafPack`.

Until step 6, the Tajweed toggle may be on, but unapproved spans are not painted.

## Qari / Hafiz sign-off checklist

Complete this checklist on a physical or licensed digital copy of the same 16-line Taj Company colour-coded Mushaf, using the typography harness and Mushaf pager.

### Before review

- [ ] IndoPak Nastaleeq font is the unmodified licensed file, not a fallback face.
- [ ] SHA-256 manifest matches the ingested QUL layout and script.
- [ ] Tajweed spans are IndoPak-native or from a licensed pack; no raw Uthmani offsets.
- [ ] Derived spans are labelled pending review in the database and UI.

### Al-Fatihah (1:1–1:7)

- [ ] Letter joining and Nastaleeq baseline match the printed line.
- [ ] Combining marks sit on the correct base letters.
- [ ] Ayah-end markers and waqf signs match the IndoPak print.
- [ ] Each coloured letter matches the page legend (rule and colour).
- [ ] No highlight splits a combining mark from its base unless the licensed print does so.

### Al-Baqarah 2:282 (dense line / long ayah)

- [ ] The ayah is complete and in source order; no dropped words.
- [ ] Line breaks follow the 16-line layout, not an automatic wrap that invents a new Mushaf.
- [ ] Madd, ghunnah, ikhfa, and qalqalah colours remain aligned after justification.
- [ ] Diacritics do not collide at the chosen font sizes (18–48 pt).

### Mushaf sample

- [ ] Page 1 header, basmallah, and first ayah lines match the 16-line layout.
- [ ] At least one page from each juz: line count is 16, word ranges are complete.
- [ ] Surah-name and basmallah lines are centred where the layout says so.
- [ ] Page-image mode, once a licensed pack exists, is compared against the same pages.

### Release gate

- [ ] Reviewer name, qualification, date, and Mushaf edition recorded.
- [ ] Rejected spans stored as `reviewStatus = rejected` and excluded from rendering.
- [ ] Legend colours confirmed against the licensed edition.
- [ ] Product owner confirms the shipped app remains within the script/font licence (free, no ads, no paywall, credits intact) or written permission is on file.

**Sign-off**

| Role | Name | Date | Edition checked | Result |
| --- | --- | --- | --- | --- |
| Hafiz / Qari |  |  | Taj Company 16-line colour-coded | pending |
| Layout reviewer |  |  | QUL IndoPak 16-line layout | pending |
