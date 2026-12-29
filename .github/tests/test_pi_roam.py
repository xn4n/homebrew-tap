import hashlib
import importlib.util
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

spec = importlib.util.spec_from_file_location(
    "pi_roam", Path(__file__).parents[1] / "updaters/pi-roam.py"
)
updater = importlib.util.module_from_spec(spec)
spec.loader.exec_module(updater)

OLD = "202612211633"
NEW = "202612251826"
DMG = b"header" + b"koly" + bytes(508)


def appcast(version=NEW, url=None, arch="arm64", length=len(DMG)):
    return f"""<rss xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
    <channel><item>
    <sparkle:version>{version}</sparkle:version>
    <sparkle:hardwareRequirements>{arch}</sparkle:hardwareRequirements>
    <enclosure url="{url or updater.FILES.format(version)}" length="{length}"/>
    <sparkle:deltas><enclosure url="https://example.com/delta"/></sparkle:deltas>
    </item></channel></rss>""".encode()


class Tests(unittest.TestCase):
    def test_release(self):
        self.assertEqual(updater.release(appcast()), (NEW, len(DMG)))

    def test_bad_url(self):
        with self.assertRaises(ValueError):
            updater.release(appcast(url="https://example.com/unknown.dmg"))

    def test_bad_arch(self):
        with self.assertRaises(ValueError):
            updater.release(appcast(arch="x86_64"))

    def test_bad_version(self):
        with self.assertRaises(ValueError):
            updater.release(appcast(version="invalid"))

    def update(self, feed, dmg=DMG):
        with tempfile.TemporaryDirectory() as directory:
            cask = Path(directory) / "pi-roam.rb"
            original = f'  version "{OLD}"\n  sha256 "{"0" * 64}"\n  auto_updates true\n'
            cask.write_text(original)

            def download(url, path):
                data = feed if url == updater.FEED else dmg
                path.write_bytes(data)

            with patch.object(updater, "download", side_effect=download) as fetch:
                result = updater.refresh(cask)
                return result, cask.read_text(), fetch.call_count

    def test_bump(self):
        version, content, calls = self.update(appcast())
        self.assertEqual(version, NEW)
        self.assertIn(f'version "{NEW}"', content)
        self.assertIn(hashlib.sha256(DMG).hexdigest(), content)
        self.assertIn("auto_updates true", content)
        self.assertEqual(calls, 2)

    def test_no_downgrade(self):
        result, content, calls = self.update(appcast(version="202612201000"))
        self.assertIsNone(result)
        self.assertIn(OLD, content)
        self.assertEqual(calls, 1)

    def test_already_current(self):
        result, content, calls = self.update(appcast(version=OLD))
        self.assertIsNone(result)
        self.assertIn(OLD, content)
        self.assertEqual(calls, 1)

    def test_truncated_download(self):
        with self.assertRaises(ValueError):
            self.update(appcast(), dmg=b"partial")

    def test_wrong_file_type(self):
        with self.assertRaises(ValueError):
            self.update(appcast(), dmg=bytes(len(DMG)))

    def test_missing_release(self):
        with self.assertRaises(ValueError):
            updater.release(b"<rss><channel/></rss>")


if __name__ == "__main__":
    unittest.main()
