#!/usr/bin/env python3
import sys
import json
import re
import socket
import time

MAX_NUDGE_BYTES = 4096
NUDGE_TIMEOUT = 2


def validate_nudge(data):
	ip = data.get("ip") if isinstance(data, dict) else None
	parts = data.get("data") if isinstance(data, dict) else None
	if not isinstance(ip, str) or not re.fullmatch(r"[a-zA-Z0-9#_.-]{1,128}", ip):
		raise ValueError("Invalid nudge destination")
	if not isinstance(parts, list) or len(parts) > 64:
		raise ValueError("Invalid nudge message")
	if any(not isinstance(part, str) or any(ord(c) < 32 or ord(c) == 127 for c in part) for part in parts):
		raise ValueError("Invalid nudge message text")
	return {"ip": ip, "data": parts}


def encode_nudge(data):
	raw = json.dumps(validate_nudge(data), ensure_ascii=False).encode("utf-8") + b"\n"
	if len(raw) > MAX_NUDGE_BYTES:
		raise ValueError("Nudge message too large")
	return raw


def receive_nudge(connection):
	deadline = time.monotonic() + NUDGE_TIMEOUT
	raw = bytearray()
	while b"\n" not in raw:
		remaining = deadline - time.monotonic()
		if remaining <= 0:
			raise TimeoutError("Nudge timed out")
		connection.settimeout(remaining)
		chunk = connection.recv(MAX_NUDGE_BYTES + 1 - len(raw))
		if not chunk:
			raise ValueError("Incomplete nudge message")
		raw.extend(chunk)
		if len(raw) > MAX_NUDGE_BYTES:
			raise ValueError("Nudge message too large")
	if not raw.endswith(b"\n") or raw.count(b"\n") != 1:
		raise ValueError("Invalid nudge framing")
	return validate_nudge(json.loads(raw.decode("utf-8")))


def pack():
	ip = sys.argv[1]
	nudge(encode_nudge({"ip": ip, "data": sys.argv[2:]}))


def nudge(data):
	with socket.create_connection(("127.0.0.1", 45678), timeout=NUDGE_TIMEOUT) as connection:
		connection.sendall(data)

if __name__ == "__main__" and len(sys.argv) > 1:
	pack()
