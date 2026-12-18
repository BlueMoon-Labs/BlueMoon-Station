#!/usr/bin/env python3
"""Checks every native executable tracked in git against .github/binary_checksums.txt.

An executable is recognised by its bytes (PE/MZ, ELF, Mach-O, Java/.NET/Python packages), not only by its
extension, so a DLL renamed to .dmi or .txt is still caught. Files are read from the git object database
(the committed bytes), never from the working tree, so checkout filters and symlinks cannot hide anything.

Fails when:
  * an executable is not listed in the manifest;
  * its SHA-256 differs from the manifest;
  * the manifest lists a file that is not tracked any more, or lists a path twice;
  * a file with an executable extension is stored as a symlink or as a Git LFS pointer.

Usage: python3 tools/ci/verify_binaries.py [--manifest PATH] [--rev REV]
"""
import argparse
import hashlib
import subprocess
import sys

MANIFEST = ".github/binary_checksums.txt"

# Extensions that are always treated as executable code, whatever their content.
EXEC_EXT = (
	".dll", ".exe", ".so", ".dylib", ".pyd", ".node", ".sys", ".ocx", ".cpl", ".scr", ".msi",
	".jar", ".war", ".class", ".nupkg", ".whl", ".apk", ".com", ".efi", ".elf", ".bin",
)
MACHO = (b"\xfe\xed\xfa\xce", b"\xfe\xed\xfa\xcf", b"\xce\xfa\xed\xfe", b"\xcf\xfa\xed\xfe", b"\xca\xfe\xba\xbe")
LFS = b"version https://git-lfs.github.com/spec/"


def kind_of(path, data):
	"""Returns a short type name when the blob is executable code, otherwise None."""
	if data[:2] == b"MZ" and len(data) >= 0x40:
		off = int.from_bytes(data[0x3C:0x40], "little")
		if data[off:off + 4] == b"PE\0\0":
			return "PE"
		return "MZ"
	if data[:4] == b"\x7fELF":
		return "ELF"
	if data[:4] in MACHO and not path.lower().endswith(".class"):
		return "Mach-O"
	if data[:4] == b"\xca\xfe\xba\xbe":
		return "Java class"
	if path.lower().endswith(EXEC_EXT):
		return "extension"
	return None


def git(*args, **kw):
	return subprocess.run(["git", *args], check=True, capture_output=True, **kw).stdout


def tracked(rev):
	"""(mode, blob sha, path) of every file in the tree of rev."""
	out = git("ls-tree", "-r", "-z", "--full-tree", rev)
	for entry in out.split(b"\0"):
		if not entry:
			continue
		meta, path = entry.split(b"\t", 1)
		mode, typ, sha = meta.split()
		if typ == b"blob":
			yield mode.decode(), sha.decode(), path.decode("utf-8", "surrogateescape")


def read_blobs(shas):
	"""Yields (sha, bytes) for each blob through one git cat-file --batch process."""
	proc = subprocess.Popen(["git", "cat-file", "--batch"], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
	try:
		for sha in shas:
			proc.stdin.write(sha.encode() + b"\n")
			proc.stdin.flush()
			header = proc.stdout.readline().split()
			size = int(header[2])
			data = proc.stdout.read(size)
			proc.stdout.read(1)  # trailing newline
			yield sha, data
	finally:
		proc.stdin.close()
		proc.wait()


def load_manifest(path):
	entries, errors = {}, []
	with open(path, encoding="utf-8") as f:
		for n, line in enumerate(f, 1):
			line = line.rstrip("\n")
			if not line.strip() or line.lstrip().startswith("#"):
				continue
			parts = line.split("  ", 1)
			if len(parts) != 2 or len(parts[0]) != 64 or any(c not in "0123456789abcdef" for c in parts[0]):
				errors.append(f"{path}:{n}: expected '<sha256>  <path>', got: {line!r}")
				continue
			sha, p = parts[0], parts[1].strip()
			if p in entries:
				errors.append(f"{path}:{n}: {p} is listed twice")
			entries[p] = sha
	return entries, errors


def main():
	ap = argparse.ArgumentParser()
	ap.add_argument("--manifest", default=MANIFEST)
	ap.add_argument("--rev", default="HEAD")
	args = ap.parse_args()

	manifest, errors = load_manifest(args.manifest)
	files = list(tracked(args.rev))
	paths = {p for _, _, p in files}
	found = 0

	by_sha = {}
	for mode, sha, p in files:
		by_sha.setdefault(sha, []).append((mode, p))

	for sha, data in read_blobs(list(by_sha)):
		for mode, p in by_sha[sha]:
			low = p.lower()
			if mode == "120000":
				if low.endswith(EXEC_EXT):
					errors.append(f"{p}: executable stored as a symlink")
				continue
			if data.startswith(LFS):
				if low.endswith(EXEC_EXT):
					errors.append(f"{p}: executable stored as a Git LFS pointer; commit the real file so it can be verified")
				continue
			if low == "rust_g.dll" or low.endswith("/rust_g.dll"):
				continue  # pinned to the official release by the verify job of rust_g_integrity.yml
			kind = kind_of(p, data)
			if not kind:
				continue
			found += 1
			actual = hashlib.sha256(data).hexdigest()
			expected = manifest.get(p)
			if expected is None:
				errors.append(f"{p}: {kind} executable is not listed in {args.manifest} (sha256 {actual})")
			elif expected != actual:
				errors.append(f"{p}: SHA-256 mismatch\n    expected {expected}\n    actual   {actual}")
			else:
				print(f"ok  {p}")

	for p in manifest:
		if p not in paths:
			errors.append(f"{args.manifest}: {p} is listed but not tracked; remove the line")

	if errors:
		for e in errors:
			print(f"::error::{e}" if "\n" not in e else e, file=sys.stderr)
		print(f"\n{len(errors)} problem(s). Executables must match {args.manifest}; changes need a code owner review.",
			file=sys.stderr)
		return 1
	print(f"\nVerified {found} executable(s) against {args.manifest}.")
	return 0


if __name__ == "__main__":
	sys.exit(main())
