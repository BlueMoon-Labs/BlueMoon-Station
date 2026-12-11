import json
from pathlib import Path
import pickle
import tempfile
import unittest

from tools.midi2piano.easygui import EgStore


class Settings(EgStore):
    def __init__(self, filename):
        self.filename = str(filename)
        self.name = "default"
        self.notes = []
        self.restore()


class SettingsSecurityTests(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.addCleanup(self.directory.cleanup)
        self.path = Path(self.directory.name) / "settings.json"

    def test_unicode_settings_round_trip(self):
        settings = Settings(self.path)
        settings.name = "Настройки"
        settings.notes = [1, "До", {"enabled": True}]
        settings.store()
        restored = Settings(self.path)
        self.assertEqual((restored.name, restored.notes), (settings.name, settings.notes))
        self.assertNotIn("filename", json.loads(self.path.read_text(encoding="utf-8")))

    def test_input_cannot_redirect_future_writes(self):
        self.path.write_text(json.dumps({"name": "saved", "filename": "other-file", "unexpected": True}))
        settings = Settings(self.path)
        self.assertEqual(settings.filename, str(self.path))
        self.assertEqual(settings.name, "saved")
        self.assertFalse(hasattr(settings, "unexpected"))

    def test_restored_unpaired_surrogates_can_be_saved_again(self):
        self.path.write_text('{"name":"\\ud800","notes":[{"\\udfff":"\\udcff"}]}')
        settings = Settings(self.path)
        self.assertEqual(settings.name, "\ud800")
        settings.store()
        restored = Settings(self.path)
        self.assertEqual((restored.name, restored.notes), (settings.name, settings.notes))
        self.path.read_text(encoding="utf-8")

    def test_malicious_pickle_is_not_executed(self):
        marker = Path(self.directory.name) / "executed"

        class Payload:
            def __reduce__(self):
                return exec, (f"open({str(marker)!r}, 'w').close()",)

        self.path.write_bytes(pickle.dumps(Payload()))
        self.assertEqual(Settings(self.path).name, "default")
        self.assertFalse(marker.exists())

    def test_bad_or_deep_json_keeps_defaults(self):
        for raw in (b"{broken", b"[]", b"null", b"\xff", b"[" * 10000):
            with self.subTest(raw=raw[:20]):
                self.path.write_bytes(raw)
                self.assertEqual(Settings(self.path).name, "default")

    def test_oversized_settings_are_rejected_before_writing(self):
        self.path.write_text('{"name":"preserved"}')
        settings = Settings(self.path)
        settings.name = "x" * (1024 * 1024)
        with self.assertRaises(ValueError):
            settings.store()
        self.assertEqual(Settings(self.path).name, "preserved")
        self.path.write_bytes(b" " * (1024 * 1024 + 1))
        self.assertEqual(Settings(self.path).name, "default")


if __name__ == "__main__":
    unittest.main()
