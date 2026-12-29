"""Refresh the Pi Roam cask from the official macOS Sparkle feed."""
import hashlib
import re
import subprocess
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

BASE = "https://dl.earendil.com/pi-roam-mac/stable/"
FEED = BASE + "appcast.xml"
FILES = BASE + "files/Pi-Roam-{}.dmg"
SPARKLE = "{http://www.andymatuschak.org/xml-namespaces/sparkle}"
VERSION = re.compile(r"[0-9]{12}")
PIN = re.compile(r'^  version "([0-9]{12})"$', re.M)
HASH = re.compile(r'^  sha256 "[a-f0-9]{64}"$', re.M)


def release(feed):
    """Return the newest full macOS arm64 release, not a delta."""
    entries = []
    for item in ET.fromstring(feed).findall("./channel/item"):
        version = item.findtext(SPARKLE + "version")
        enclosure = item.find("enclosure")
        if not version or not VERSION.fullmatch(version) or enclosure is None:
            raise ValueError("Malformed appcast item")
        if enclosure.get("url") != FILES.format(version):
            raise ValueError("Unexpected macOS download URL")
        if item.findtext(SPARKLE + "hardwareRequirements") != "arm64":
            raise ValueError("Unexpected architecture")
        length = int(enclosure.attrib["length"])
        if length <= 0:
            raise ValueError("Invalid download length")
        entries.append((version, length))
    if not entries:
        raise ValueError("No releases in appcast")
    return max(entries)


def download(url, destination):
    subprocess.run(
        ["curl", "--fail", "--silent", "--show-error", "--location",
         "--proto", "=https", "--proto-redir", "=https",
         "--retry", "3", "--connect-timeout", "15", "--max-time", "300",
         "--output", str(destination), url],
        check=True,
    )


def refresh(cask):
    content = cask.read_text()
    pins = PIN.findall(content)
    if len(pins) != 1 or len(HASH.findall(content)) != 1:
        raise ValueError("Expected exactly one version and SHA256 pin")
    with tempfile.TemporaryDirectory() as directory:
        root = Path(directory)
        feed = root / "appcast.xml"
        download(FEED, feed)
        version, length = release(feed.read_bytes())
        if version <= pins[0]:
            return None
        dmg = root / "release.dmg"
        download(FILES.format(version), dmg)
        if dmg.stat().st_size != length or length < 512:
            raise ValueError("Download length does not match appcast")
        with dmg.open("rb") as file:
            # UDIF disk images have a 512-byte trailer beginning with 'koly'.
            file.seek(-512, 2)
            if file.read(4) != b"koly":
                raise ValueError("Download is not a UDIF disk image")
            file.seek(0)
            digest = hashlib.sha256()
            for block in iter(lambda: file.read(1024 * 1024), b""):
                digest.update(block)
            checksum = digest.hexdigest()
        updated = PIN.sub(f'  version "{version}"', content)
        updated = HASH.sub(f'  sha256 "{checksum}"', updated)
        cask.write_text(updated)
        return version


if __name__ == "__main__":
    version = refresh(Path("Casks/pi-roam.rb"))
    if version is not None:
        print(version)
