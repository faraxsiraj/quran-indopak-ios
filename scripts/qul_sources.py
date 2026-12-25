"""Canonical QUL resource locations for the IndoPak 16-line Taj Company stack.

Downloads currently redirect to https://qul.tarteel.ai/users/sign_in.
These constants document the signed-in fetch; they are not an unauthenticated API.
"""

QUL_SIGN_IN = "https://qul.tarteel.ai/users/sign_in"

LAYOUT = {
    "name": "Indopak 16 lines layout (Taj company)",
    "page": "https://qul.tarteel.ai/resources/mushaf-layout/indopak-16-lines-layout-taj-company",
    "sqlite_download": "https://qul.tarteel.ai/resources/mushaf-layout/indopak-16-lines-layout-taj-company/download/19",
    "sqlite_filename": "taj-indopak-16-lines.db.zip",
    "sqlite_md5": "cc0e15e88e5cc36946b81ead3c0fd145",
    "licence": "CC BY 4.0",
    "pages": 548,
    "lines_per_page": 16,
}

SCRIPT_WBW = {
    "name": "Indopak Nastaleeq script - Word by Word",
    "page": "https://qul.tarteel.ai/resources/quran-script/indopak-nastaleeq-script-word-by-word",
    "json_download": "https://qul.tarteel.ai/resources/quran-script/indopak-nastaleeq-script-word-by-word/download/99",
    "sqlite_download": "https://qul.tarteel.ai/resources/quran-script/indopak-nastaleeq-script-word-by-word/download/100",
    "json_filename": "indopak-nastaleeq.json.zip",
    "sqlite_filename": "indopak-nastaleeq.db.zip",
    "json_md5": "f524b12a377a7260a96f725e590c97ce",
    "sqlite_md5": "0a6c559f45d307513c9f52e3747a3612",
    "licence": "Sadaqa-e-Jaria",
}

FONT = {
    "name": "Indopak Nastaleeq font",
    "page": "https://qul.tarteel.ai/resources/font/indopak-nastaleeq-font",
    "ttf_download": "https://qul.tarteel.ai/resources/font/indopak-nastaleeq-font/download/1026",
    "ttf_filename": "font.ttf.zip",
    "ttf_md5": "8c4403047e8adabcb6e1898407678942",
    "licence": "Sadaqa-e-Jaria",
}

SURAH_NAMES = {
    "page": "https://qul.tarteel.ai/resources/quran-metadata/surah-names",
    "json_download": "https://qul.tarteel.ai/resources/quran-metadata/surah-names/download/117",
    "sqlite_download": "https://qul.tarteel.ai/resources/quran-metadata/surah-names/download/118",
    "licence": "CC BY 4.0",
}

JUZ = {
    "page": "https://qul.tarteel.ai/resources/quran-metadata/juz",
    "json_download": "https://qul.tarteel.ai/resources/quran-metadata/juz/download/113",
    "sqlite_download": "https://qul.tarteel.ai/resources/quran-metadata/juz/download/114",
    "licence": "CC BY 4.0",
}
