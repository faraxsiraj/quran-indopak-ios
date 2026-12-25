#!/usr/bin/env python3
"""Write a SHA-256 manifest for the ingested read-only Quran bundle."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROCESSED = ROOT / "data" / "processed"


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dir", type=Path, default=PROCESSED)
    parser.add_argument("--out", type=Path, default=PROCESSED / "integrity-manifest.json")
    args = parser.parse_args()

    files = []
    for path in sorted(args.dir.glob("*")):
        if path.name.startswith(".") or path.name == args.out.name or path.is_dir():
            continue
        files.append(
            {
                "path": path.name,
                "sha256": sha256_file(path),
                "byteCount": path.stat().st_size,
            }
        )
    if not files:
        raise SystemExit(f"No processed files found in {args.dir}")

    manifest = {
        "algorithm": "SHA-256",
        "generatedAt": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "mushaf": "Indopak 16 lines layout (Taj Company)",
        "files": files,
    }
    args.out.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {args.out} covering {len(files)} file(s)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
