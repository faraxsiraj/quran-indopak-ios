#!/usr/bin/env python3
"""Write ExportOptions.plist for an App Store Connect / TestFlight export."""

from __future__ import annotations

import argparse
import plistlib
import sys
from pathlib import Path


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--team-id", required=True)
    parser.add_argument("--bundle-id", required=True)
    parser.add_argument("--out", required=True, type=Path)
    args = parser.parse_args()

    team_id = args.team_id.strip()
    bundle_id = args.bundle_id.strip()
    if not team_id:
        print("::error::APPLE_TEAM_ID is empty.", file=sys.stderr)
        return 1
    if not bundle_id:
        print("::error::IOS_BUNDLE_ID is empty.", file=sys.stderr)
        return 1

    # Xcode 15.3+ renamed app-store -> app-store-connect. destination=export writes an IPA
    # so the workflow can retain it as an artifact and upload with altool.
    options = {
        "method": "app-store-connect",
        "destination": "export",
        "signingStyle": "automatic",
        "teamID": team_id,
        "uploadSymbols": True,
        "manageAppVersionAndBuildNumber": False,
        "stripSwiftSymbols": True,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    with args.out.open("wb") as handle:
        plistlib.dump(options, handle)
    print(f"Wrote {args.out} for bundle {bundle_id} (team id length {len(team_id)}).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
