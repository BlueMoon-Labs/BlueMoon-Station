"""Exercise the real PHP entry point using only local HTTP servers and test keys."""

import hashlib
import hmac
import http.client
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import os
from pathlib import Path
import shutil
import socket
import subprocess
import tempfile
import threading
import time
import unittest


SECRET = b"webhook-test-secret"


class RedirectSink(BaseHTTPRequestHandler):
    paths = []

    def do_GET(self):
        self.paths.append(self.path)
        self.send_response(302 if self.path == "/redirect" else 200)
        if self.path == "/redirect":
            self.send_header("Location", "/destination")
        self.end_headers()
        self.wfile.write(b"local transport response")

    def log_message(self, *args):
        pass


class WebhookSecurityTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        php = os.environ.get("PHP_EXE") or shutil.which("php")
        if not php:
            raise unittest.SkipTest("PHP is required for webhook integration tests")
        cls.directory = tempfile.TemporaryDirectory(prefix="webhook-security-")
        cls.addClassCleanup(cls.directory.cleanup)
        root = Path(cls.directory.name)
        # Match the legacy updater, which installs only the entry-point file.
        shutil.copyfile(Path(__file__).with_name("github_webhook_processor.php"),
                        root / "github_webhook_processor.php")
        (root / "secret.php").write_text(
            "<?php $hookSecret = 'webhook-test-secret'; $apiKey = 'test-only-token';"
            "$validation = 'disable'; $enable_live_tracking = false; $trackPRBalance = false;",
            encoding="utf-8",
        )
        cls.sink = ThreadingHTTPServer(("127.0.0.1", 0), RedirectSink)
        thread = threading.Thread(target=cls.sink.serve_forever, daemon=True)
        thread.start()
        cls.addClassCleanup(cls.sink.server_close)
        cls.addClassCleanup(cls.sink.shutdown)
        (root / "transport.php").write_text(
            "<?php require __DIR__ . '/github_webhook_processor.php';"
            f"apisend('http://127.0.0.1:{cls.sink.server_port}/redirect', 'GET', null, 'token test-only-token');",
            encoding="utf-8",
        )
        with socket.socket() as listener:
            listener.bind(("127.0.0.1", 0))
            cls.port = listener.getsockname()[1]
        cls.log = tempfile.TemporaryFile()
        cls.addClassCleanup(cls.log.close)
        cls.process = subprocess.Popen(
            [php, "-d", "post_max_size=32M", "-S", f"127.0.0.1:{cls.port}", "-t", str(root)],
            cwd=root, stdout=cls.log, stderr=cls.log,
        )
        cls.addClassCleanup(cls.stop_php)
        deadline = time.monotonic() + 10
        while time.monotonic() < deadline:
            if cls.process.poll() is not None:
                raise RuntimeError("PHP test server exited before accepting requests")
            try:
                with socket.create_connection(("127.0.0.1", cls.port), timeout=0.2):
                    return
            except OSError:
                time.sleep(0.05)
        raise RuntimeError("PHP test server did not start")

    @classmethod
    def stop_php(cls):
        cls.process.terminate()
        try:
            cls.process.wait(timeout=5)
        except subprocess.TimeoutExpired:
            cls.process.kill()
            cls.process.wait(timeout=5)

    def request(self, body=b"{}", headers=None, method="POST", path="/github_webhook_processor.php"):
        signature = hmac.new(SECRET, body, hashlib.sha256).hexdigest()
        request_headers = {
            "Content-Type": "application/json",
            "X-Github-Event": "ping",
            "X-Hub-Signature-256": "sha256=" + signature,
        }
        request_headers.update(headers or {})
        request_headers = {key: value for key, value in request_headers.items() if value is not None}
        connection = http.client.HTTPConnection("127.0.0.1", self.port, timeout=10)
        try:
            connection.request(method, path, body=body, headers=request_headers)
            response = connection.getresponse()
            return response.status, response.read().decode("utf-8")
        finally:
            connection.close()

    def test_signed_json_ping(self):
        self.assertEqual(self.request(), (200, "pong"))
        self.assertEqual(self.request(headers={"Content-Type": "application/json; charset=utf-8"}), (200, "pong"))

    def test_legacy_signature(self):
        signature = hmac.new(SECRET, b"{}", hashlib.sha1).hexdigest()
        self.assertEqual(self.request(headers={
            "X-Hub-Signature-256": None,
            "X-Hub-Signature": "sha1=" + signature,
        }), (200, "pong"))

    def test_invalid_signature_cannot_downgrade(self):
        signature = hmac.new(SECRET, b"{}", hashlib.sha1).hexdigest()
        self.assertEqual(self.request(headers={
            "X-Hub-Signature-256": "sha256=" + "0" * 64,
            "X-Hub-Signature": "sha1=" + signature,
        })[0], 403)

    def test_invalid_json_structures(self):
        for body in (b"null", b"[]", b'"text"', b"1", b"{broken"):
            with self.subTest(body=body):
                self.assertEqual(self.request(body)[0], 400)

    def test_form_payload_uses_signed_bytes(self):
        self.assertEqual(self.request(b"payload=%7B%7D", {"Content-Type": "application/x-www-form-urlencoded"}), (200, "pong"))
        self.assertEqual(self.request(b"payload%5B%5D=value", {"Content-Type": "application/x-www-form-urlencoded"})[0], 400)

    def test_requires_post(self):
        self.assertEqual(self.request(method="GET")[0], 405)

    def test_payload_limit(self):
        self.assertEqual(self.request(b" " * (25 * 1024 * 1024 + 1))[0], 413)

    def test_payload_url_cannot_receive_api_token(self):
        RedirectSink.paths.clear()
        payload = {"action": "opened", "pull_request": {
            "url": f"http://127.0.0.1:{self.sink.server_port}/steal",
        }}
        status, body = self.request(json.dumps(payload).encode(), {"X-Github-Event": "pull_request"})
        self.assertEqual(status, 500)
        self.assertNotIn("test-only-token", body)
        self.assertEqual(RedirectSink.paths, [])

    def test_transport_does_not_follow_redirects(self):
        RedirectSink.paths.clear()
        self.assertEqual(self.request(path="/transport.php")[0], 200)
        self.assertEqual(RedirectSink.paths, ["/redirect"])


if __name__ == "__main__":
    unittest.main()
