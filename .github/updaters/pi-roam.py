#!/usr/bin/env python3
"""Rewrite every url and sha256 of Formula/pi-roam.rb from upstream's manifest.

Each download is checked against the manifest's sha256 before it is written.
"""

import hashlib
import json
import re
import urllib.request
from pathlib import Path

BASE = "https://dl.earendil.com/pi-roam/stable"
FORMULA = Path(__file__).resolve().parents[2] / "Formula/pi-roam.rb"


def fetch(url):
    request = urllib.request.Request(url, headers={"User-Agent": "homebrew-tap"})
    return urllib.request.urlopen(request, timeout=300)


def piece_of(pieces, name):
    """The manifest entry that replaces the file name found in the formula."""
    if name.startswith("pi-roam-"):
        return pieces["pi-roam"]
    platform = re.search(r"(darwin|linux)-(arm64|x64)", name).group(0)
    return pieces["node" if name.startswith("node-") else "piEnv"][platform]


def main():
    with fetch(f"{BASE}/manifest.json") as response:
        manifest = json.load(response)
    if manifest["format"] != 2:
        raise SystemExit(f"unexpected manifest format {manifest['format']!r}")

    def replace(match):
        piece = piece_of(manifest["pieces"], match["file"])
        name, expected = piece["file"], piece["sha256"]
        # The manifest ends up in Ruby source: accept only plain values.
        if not re.fullmatch(r"[A-Za-z0-9._-]+\.tar\.gz", name):
            raise SystemExit(f"unexpected file name {name!r}")
        if not re.fullmatch(r"[0-9a-f]{64}", expected):
            raise SystemExit(f"unexpected sha256 {expected!r}")
        digest = hashlib.sha256()
        with fetch(f"{BASE}/files/{name}") as response:
            while chunk := response.read(1 << 20):
                digest.update(chunk)
        if digest.hexdigest() != expected:
            raise SystemExit(f"sha256 mismatch for {name}")
        return f'url "{BASE}/files/{name}"{match["gap"]}sha256 "{expected}"'

    pattern = (
        rf'url "{re.escape(BASE)}/files/(?P<file>[^"]+)"'
        r'(?P<gap>\s+)sha256 "[0-9a-f]{64}"'
    )
    text, count = re.subn(pattern, replace, FORMULA.read_text())
    if count != 9:
        raise SystemExit(f"expected 9 downloads in the formula, found {count}")
    FORMULA.write_text(text)


if __name__ == "__main__":
    main()
