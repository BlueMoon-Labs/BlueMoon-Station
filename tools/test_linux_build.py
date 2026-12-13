import importlib.util
from pathlib import Path
import unittest
from unittest.mock import Mock, patch


spec = importlib.util.spec_from_file_location("legacy_linux_build", Path(__file__).with_name("linux_build.py"))
build = importlib.util.module_from_spec(spec)
spec.loader.exec_module(build)


class LinuxBuildSecurityTests(unittest.TestCase):
    def test_map_argument_is_not_interpreted_by_a_shell(self):
        payload = "test; touch unexpected # $(id) `id` &"
        with patch.object(build.subprocess, "Popen") as popen, patch.object(build, "wait"):
            build.stage2(payload)
        popen.assert_called_once_with(["bash", "tools/travis/dm.sh", "-M" + payload, "tgstation.dme"])

    def test_no_map_does_not_add_an_empty_argument(self):
        with patch.object(build.subprocess, "Popen") as popen, patch.object(build, "wait"):
            build.stage2(None)
        popen.assert_called_once_with(["bash", "tools/travis/dm.sh", "tgstation.dme"])

    def test_stage_one_does_not_need_a_shell_for_chdir(self):
        with patch.object(build.subprocess, "Popen") as popen, patch.object(build, "wait"), patch.object(build, "play"):
            build.stage1()
        popen.assert_called_once_with(["/bin/bash", "./build.sh"], cwd="tgui")

    def test_daemon_is_spawned_directly_and_stops_reading_at_eof(self):
        process = Mock()
        process.stdout = iter(["server stopped\n"])
        process.wait.return_value = 0
        with patch.object(build.subprocess, "Popen", return_value=process) as popen, \
                patch.object(build, "play"), patch("builtins.open"), \
                patch.object(build.os, "fsync"), patch.object(build.sys, "stdout"):
            build.stage3()
        popen.assert_called_once_with(
            ["DreamDaemon", "tgstation.dmb", "25001", "-trusted"],
            stdout=build.PIPE, stderr=build.STDOUT, text=True,
        )
        process.kill.assert_called_once()
        process.wait.assert_called_once()

    def test_daemon_failure_at_eof_is_propagated(self):
        process = Mock()
        process.stdout = iter(["server failed\n"])
        process.wait.return_value = 7
        with patch.object(build.subprocess, "Popen", return_value=process), \
                patch.object(build, "play"), patch("builtins.open"), \
                patch.object(build.os, "fsync"), patch.object(build.sys, "stdout"):
            with self.assertRaises(SystemExit) as raised:
                build.stage3()
        self.assertEqual(raised.exception.code, 7)
        process.kill.assert_called_once()

    def test_profile_mode_returns_before_waiting_for_daemon_exit(self):
        process = Mock()
        process.stdout = iter(["Map is ready.\n"])
        with patch.object(build.subprocess, "Popen", return_value=process), \
                patch.object(build, "play"), patch("builtins.open"), \
                patch.object(build.os, "fsync"), patch.object(build.time, "time", side_effect=[10, 12]):
            self.assertEqual(build.stage3(profile_mode=True), 2)
        process.wait.assert_not_called()
        process.kill.assert_called_once()


if __name__ == "__main__":
    unittest.main()
