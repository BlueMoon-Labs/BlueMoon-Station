import json
import os
import tempfile
import unittest

try:
    from tools.jukebox_metadata import analyzer
except ModuleNotFoundError:  # tools/bootstrap/python puts tools/ on PYTHONPATH
    from jukebox_metadata import analyzer


class MetadataAnalyzerTest(unittest.TestCase):
    def setUp(self):
        self.tempdir = tempfile.TemporaryDirectory()
        self.sounds = os.path.join(self.tempdir.name, "sounds")
        os.makedirs(self.sounds)
        self.path = os.path.join(self.sounds, "track+100+5.ogg")
        with open(self.path, "wb") as handle:
            handle.write(b"not really audio, but hashable")
        self.current = analyzer.scan_tracks(self.sounds)
        self.info = self.current["track+100+5.ogg"]
        self.entry = {
            "analyzer": analyzer.ANALYZER_VERSION,
            "size": self.info["size"],
            "mtime_ns": self.info["mtime_ns"],
            "sha256": analyzer.sha256_file(self.path),
            "duration_ds": 100,
            "bpm": 120.0,
        }

    def tearDown(self):
        self.tempdir.cleanup()

    def test_plan_reuses_unchanged_file(self):
        reused, to_analyze, removed, refreshed = analyzer.plan_update(
            {"track+100+5.ogg": self.entry}, self.current, force=False
        )
        self.assertIn("track+100+5.ogg", reused)
        self.assertEqual(to_analyze, [])
        self.assertEqual(removed, [])
        self.assertEqual(refreshed, 0)

    def test_plan_retries_failed_analysis(self):
        failed = dict(
            self.entry,
            analyzer=analyzer.ANALYZER_VERSION,
            error="decoder unavailable",
        )
        failed.pop("duration_ds", None)
        reused, to_analyze, removed, refreshed = analyzer.plan_update(
            {"track+100+5.ogg": failed}, self.current, force=False
        )
        self.assertEqual(reused, {})
        self.assertEqual([name for name, _ in to_analyze], ["track+100+5.ogg"])
        self.assertEqual(removed, [])
        self.assertEqual(refreshed, 0)

    def test_plan_ignores_non_dict_old_entry(self):
        reused, to_analyze, removed, refreshed = analyzer.plan_update(
            {"track+100+5.ogg": []}, self.current, force=False
        )
        self.assertEqual(reused, {})
        self.assertEqual([name for name, _ in to_analyze], ["track+100+5.ogg"])
        self.assertEqual(removed, [])
        self.assertEqual(refreshed, 0)

    def test_plan_reuses_renamed_file_by_hash(self):
        old = {"old-name.ogg": dict(self.entry)}
        os.rename(self.path, os.path.join(self.sounds, "new-name.ogg"))
        current = analyzer.scan_tracks(self.sounds)
        reused, to_analyze, removed, refreshed = analyzer.plan_update(
            old, current, force=False
        )
        self.assertIn("new-name.ogg", reused)
        self.assertEqual(reused["new-name.ogg"]["duration_ds"], 100)
        self.assertEqual(to_analyze, [])
        self.assertEqual(removed, ["old-name.ogg"])
        self.assertEqual(refreshed, 1)

    def test_plan_reanalyses_changed_file(self):
        with open(self.path, "ab") as handle:
            handle.write(b" changed")
        current = analyzer.scan_tracks(self.sounds)
        reused, to_analyze, removed, refreshed = analyzer.plan_update(
            {"track+100+5.ogg": self.entry}, current, force=False
        )
        self.assertEqual(reused, {})
        self.assertEqual([name for name, _ in to_analyze], ["track+100+5.ogg"])
        self.assertEqual(removed, [])
        self.assertEqual(refreshed, 0)

    def test_plan_drops_removed_file(self):
        os.remove(self.path)
        current = analyzer.scan_tracks(self.sounds)
        reused, to_analyze, removed, refreshed = analyzer.plan_update(
            {"track+100+5.ogg": self.entry}, current, force=False
        )
        self.assertEqual(reused, {})
        self.assertEqual(to_analyze, [])
        self.assertEqual(removed, ["track+100+5.ogg"])

    def test_check_reports_missing_stale_and_removed(self):
        missing, changed, removed = analyzer.check_metadata({}, self.current)
        self.assertEqual(missing, ["track+100+5.ogg"])
        self.assertEqual(changed, [])
        self.assertEqual(removed, [])

        stale = {"track+100+5.ogg": dict(self.entry, sha256="0" * 64, mtime_ns=self.entry["mtime_ns"] - 1)}
        missing, changed, removed = analyzer.check_metadata(stale, self.current)
        self.assertEqual(missing, [])
        self.assertEqual(changed, ["track+100+5.ogg"])
        self.assertEqual(removed, [])

        missing, changed, removed = analyzer.check_metadata(
            {"gone.ogg": self.entry}, self.current
        )
        self.assertEqual(missing, ["track+100+5.ogg"])
        self.assertEqual(removed, ["gone.ogg"])

    def test_check_rejects_invalid_duration_even_with_matching_stat(self):
        entry = dict(self.entry, duration_ds=0)
        missing, changed, removed = analyzer.check_metadata(
            {"track+100+5.ogg": entry}, self.current
        )
        self.assertEqual(missing, ["track+100+5.ogg"])
        self.assertEqual(changed, [])
        self.assertEqual(removed, [])

    def test_check_accepts_metadata_with_new_mtime_but_same_hash(self):
        entry = dict(self.entry, mtime_ns=self.entry["mtime_ns"] - 1)
        missing, changed, removed = analyzer.check_metadata(
            {"track+100+5.ogg": entry}, self.current
        )
        self.assertEqual(missing, [])
        self.assertEqual(changed, [])
        self.assertEqual(removed, [])

    def test_metadata_roundtrip_and_validation(self):
        path = os.path.join(self.tempdir.name, "metadata.json")
        self.assertTrue(analyzer.save_metadata(path, {"track+100+5.ogg": self.entry}))
        self.assertFalse(analyzer.save_metadata(path, {"track+100+5.ogg": self.entry}))
        self.assertTrue(analyzer.save_metadata(path, {"track+100+5.ogg": self.entry, "extra.ogg": self.entry}))
        loaded = analyzer.load_metadata(path)
        self.assertEqual(len(loaded["tracks"]), 2)
        self.assertEqual(analyzer.validate_metadata(loaded), [])
        with open(path, "r", encoding="utf-8") as handle:
            raw = json.load(handle)
        self.assertEqual(raw["schema"], analyzer.SCHEMA_VERSION)

    def test_load_metadata_keeps_invalid_tracks_type(self):
        path = os.path.join(self.tempdir.name, "invalid-tracks.json")
        with open(path, "w", encoding="utf-8") as handle:
            json.dump({"schema": analyzer.SCHEMA_VERSION, "tracks": []}, handle)
        loaded = analyzer.load_metadata(path)
        self.assertEqual(loaded["tracks"], [])
        self.assertTrue(analyzer.validate_metadata(loaded))

    def test_validation_rejects_bad_duration(self):
        data = {
            "schema": analyzer.SCHEMA_VERSION,
            "tracks": {"bad.ogg": {"duration_ds": 0}},
        }
        errors = analyzer.validate_metadata(data)
        self.assertTrue(errors)


if __name__ == "__main__":
    unittest.main()
