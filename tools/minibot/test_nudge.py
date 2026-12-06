"""Проверка безопасности обеих копий бота без подключения к IRC."""
import importlib.util
from pathlib import Path
import unittest
from unittest.mock import Mock


ROOT = Path(__file__).resolve().parents[2]


class NudgeSecurityTests(unittest.TestCase):
    def protocols(self):
        for folder in (ROOT / "bot", ROOT / "tools" / "minibot"):
            spec = importlib.util.spec_from_file_location("tested_nudge", folder / "nudge.py")
            module = importlib.util.module_from_spec(spec)
            spec.loader.exec_module(module)
            yield module

    def test_fragmented_unicode_round_trip(self):
        for protocol in self.protocols():
            data = {"ip": "#admin", "data": ["Привет", "world"]}
            raw = protocol.encode_nudge(data)
            connection = Mock()
            connection.recv.side_effect = [raw[:7], raw[7:-1], raw[-1:]]
            self.assertEqual(protocol.receive_nudge(connection), data)

    def test_rejects_pickle_and_invalid_json(self):
        for protocol in self.protocols():
            for raw in (b"cos\nsystem\n(S'echo unsafe'\ntR.\n", b"not json\n", b"\xff\n"):
                connection = Mock()
                connection.recv.return_value = raw
                with self.assertRaises((ValueError, UnicodeError)):
                    protocol.receive_nudge(connection)

    def test_rejects_wrong_schema_and_irc_injection(self):
        for protocol in self.protocols():
            for data in (None, [], {}, {"ip": "#admin\r\nQUIT", "data": []},
                         {"ip": "#admin,#other", "data": []},
                         {"ip": "#admin", "data": "text"},
                         {"ip": "#admin", "data": [1]},
                         {"ip": "#admin", "data": ["text\r\nQUIT"]},
                         {"ip": "#admin", "data": ["\x00"]}):
                with self.assertRaises(ValueError):
                    protocol.validate_nudge(data)

    def test_bounds_incoming_and_outgoing_messages(self):
        for protocol in self.protocols():
            with self.assertRaises(ValueError):
                protocol.encode_nudge({"ip": "#admin", "data": ["x" * 4096]})
            connection = Mock()
            connection.recv.return_value = b"x" * 4097
            with self.assertRaises(ValueError):
                protocol.receive_nudge(connection)

    def test_rejects_truncated_and_multiple_messages(self):
        for protocol in self.protocols():
            for chunks in ([b'{"ip":', b""], [b"{}\n{}\n"]):
                connection = Mock()
                connection.recv.side_effect = chunks
                with self.assertRaises(ValueError):
                    protocol.receive_nudge(connection)

    def test_timeout_is_enforced(self):
        for protocol in self.protocols():
            connection = Mock()
            connection.recv.side_effect = TimeoutError()
            with self.assertRaises(TimeoutError):
                protocol.receive_nudge(connection)
            self.assertGreater(connection.settimeout.call_args.args[0], 0)
            self.assertLessEqual(connection.settimeout.call_args.args[0], protocol.NUDGE_TIMEOUT)


if __name__ == "__main__":
    unittest.main()
