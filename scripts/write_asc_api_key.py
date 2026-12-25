#!/usr/bin/env python3
"""Write an App Store Connect .p8 key from ASC_KEY_P8 without printing the secret.

Accepts a raw PEM (.p8) or a base64-encoded .p8. Never logs key material.
"""

from __future__ import annotations

import base64
import os
import stat
import sys
from pathlib import Path


def fail(message: str) -> None:
    print(f"::error::{message}", file=sys.stderr)
    raise SystemExit(1)


def decode_key(raw: str) -> bytes:
    text = raw.strip().replace("\r\n", "\n")
    if "\\n" in text and "BEGIN" in text:
        text = text.replace("\\n", "\n")
    if "BEGIN PRIVATE KEY" in text or "BEGIN EC PRIVATE KEY" in text:
        if not text.endswith("\n"):
            text += "\n"
        return text.encode("utf-8")
    try:
        decoded = base64.b64decode(text, validate=False)
    except Exception:
        fail("ASC_KEY_P8 is neither a PEM private key nor valid base64.")
    try:
        decoded_text = decoded.decode("utf-8")
    except UnicodeDecodeError:
        fail("ASC_KEY_P8 base64 payload is not a UTF-8 .p8 key.")
    if "BEGIN PRIVATE KEY" not in decoded_text and "BEGIN EC PRIVATE KEY" not in decoded_text:
        fail("ASC_KEY_P8 decoded, but the result is not a PEM private key.")
    if not decoded_text.endswith("\n"):
        decoded_text += "\n"
    return decoded_text.encode("utf-8")


def main() -> int:
    key_id = os.environ.get("ASC_KEY_ID", "").strip()
    raw = os.environ.get("ASC_KEY_P8", "")
    dest_dir = os.environ.get("ASC_KEYS_DIR", "").strip()
    if not key_id:
        fail("ASC_KEY_ID is missing.")
    if not raw.strip():
        fail("ASC_KEY_P8 is missing.")
    if not dest_dir:
        fail("ASC_KEYS_DIR is missing.")

    directory = Path(dest_dir)
    directory.mkdir(parents=True, exist_ok=True)
    os.chmod(directory, stat.S_IRWXU)

    path = directory / f"AuthKey_{key_id}.p8"
    path.write_bytes(decode_key(raw))
    os.chmod(path, stat.S_IRUSR | stat.S_IWUSR)
    print(f"Wrote App Store Connect API key file for key id length {len(key_id)}.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
