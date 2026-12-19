#!/usr/bin/env python3
"""Incremental metadata generator for jukebox tracks.

The server can have hundreds of tracks, so re-analysing the whole library on
every run is unacceptable. This tool keeps a metadata cache keyed by filename:

* unchanged files (same size + mtime, or same sha256) are reused as-is;
* renamed files are matched by sha256 and reused without re-analysis;
* only new or actually changed files are decoded and analysed;
* files removed from the sounds directory are reported and dropped.

Usage:
    python tools/jukebox_metadata/analyzer.py --update
    python tools/jukebox_metadata/analyzer.py --check
    python tools/jukebox_metadata/analyzer.py --update --force
    python tools/jukebox_metadata/analyzer.py --update --jobs 8

`--check` never analyses audio. It verifies that every track on disk has fresh
metadata and that metadata does not contain tracks that are already gone. When
the sounds directory is absent (for example on a GitHub-hosted runner without
the server library), it only validates the committed metadata schema.
"""

from __future__ import annotations

import argparse
import base64
import hashlib
import io
import json
import os
import shutil
import struct
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor, as_completed

SCHEMA_VERSION = 1
ANALYZER_VERSION = 2
EMBEDDED_ANALYZER_VERSION = 1
TARGET_SR = 22050
AUDIO_EXTENSION = ".ogg"
DEFAULT_SOUNDS = os.path.join("config", "jukebox_music", "sounds")
DEFAULT_METADATA = os.path.join("config", "jukebox_music", "metadata.json")
DEFAULT_COVERS = os.path.join("config", "jukebox_music", "covers")
TITLE_SCHEMA_VERSION = 1
TITLE_ANALYZER_VERSION = 1
TITLE_AUDIO_EXTENSIONS = (".ogg", ".oga", ".opus", ".mp3", ".flac", ".wav")
DEFAULT_TITLE_SOUNDS = os.path.join("config", "title_music", "sounds")
DEFAULT_TITLE_METADATA = os.path.join("config", "title_music", "metadata.json")
DEFAULT_TITLE_COVERS = os.path.join("config", "title_music", "covers")
GENERATED_COVER_PREFIX = "auto_"
MAX_COVER_SIDE = 512

# Темп в музыке обычно целый и часто попадает в привычные значения.
# Дробные результаты автокорреляции округляем и слегка притягиваем к ним.
COMMON_BPMS = (
    60, 65, 70, 75, 80, 85, 90, 95, 100, 105, 110, 115, 120, 125, 128,
    130, 135, 140, 145, 150, 155, 160, 165, 170, 175, 180,
)


def sha256_file(path: str) -> str:
    digest = hashlib.sha256()
    with open(path, "rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def _syncsafe(data: bytes) -> int:
    value = 0
    for byte in data:
        value = (value << 7) | (byte & 0x7F)
    return value


def _decode_id3_text(data: bytes, encoding: int) -> str:
    if not data:
        return ""
    if encoding == 0:
        text = data.decode("latin-1", "replace")
    elif encoding == 1:
        if data.startswith(b"\xff\xfe") or data.startswith(b"\xfe\xff"):
            text = data.decode("utf-16", "replace")
        else:
            text = data.decode("utf-16-le", "replace")
    elif encoding == 2:
        text = data.decode("utf-16-be", "replace")
    elif encoding == 3:
        text = data.decode("utf-8", "replace")
    else:
        text = data.decode("latin-1", "replace")
    return text.split("\x00", 1)[0].strip()


def _read_id3_string(data: bytes, offset: int, encoding: int) -> tuple[str, int]:
    if offset >= len(data):
        return "", len(data)
    if encoding in (1, 2):
        end = offset
        while end + 1 < len(data):
            if data[end:end + 2] == b"\x00\x00":
                break
            end += 2
        return _decode_id3_text(data[offset:end], encoding), min(end + 2, len(data))
    end = data.find(b"\x00", offset)
    if end < 0:
        return _decode_id3_text(data[offset:], encoding), len(data)
    return _decode_id3_text(data[offset:end], encoding), end + 1


def _select_cover(result: dict, covers: list) -> None:
    if not covers:
        return
    for pic_type, mime, image in covers:
        if pic_type == 3 and image:
            result["cover_data"] = image
            result["cover_mime"] = mime
            return
    pic_type, mime, image = covers[0]
    if image:
        result["cover_data"] = image
        result["cover_mime"] = mime


def _parse_id3v2(data: bytes) -> dict:
    result = {"title": "", "artist": "", "cover_data": None, "cover_mime": ""}
    if len(data) < 10 or data[:3] != b"ID3":
        return result
    version = data[3]
    flags = data[5]
    tag_size = _syncsafe(data[6:10])
    tag = data[10:10 + tag_size]
    if flags & 0x80:
        tag = tag.replace(b"\xff\x00", b"\xff")
    offset = 0
    if flags & 0x40:
        if version == 4 and len(tag) >= 4:
            offset = _syncsafe(tag[:4])
        elif len(tag) >= 4:
            offset = 4 + struct.unpack_from(">I", tag, 0)[0]
    covers = []
    while offset < len(tag):
        if version == 2:
            if offset + 6 > len(tag):
                break
            frame_id = tag[offset:offset + 3]
            if frame_id == b"\x00\x00\x00" or not frame_id.isalnum():
                break
            frame_size = int.from_bytes(tag[offset + 3:offset + 6], "big")
            header_size = 6
        else:
            if offset + 10 > len(tag):
                break
            frame_id = tag[offset:offset + 4]
            if frame_id == b"\x00\x00\x00\x00" or not frame_id.isalnum():
                break
            size_bytes = tag[offset + 4:offset + 8]
            frame_size = _syncsafe(size_bytes) if version == 4 else struct.unpack(">I", size_bytes)[0]
            header_size = 10
        offset += header_size
        if frame_size <= 0 or offset + frame_size > len(tag):
            break
        frame = tag[offset:offset + frame_size]
        offset += frame_size
        if frame_id in (b"TIT2", b"TT2") and not result["title"]:
            result["title"] = _decode_id3_text(frame[1:], frame[0]) if frame else ""
        elif frame_id in (b"TPE1", b"TP1") and not result["artist"]:
            result["artist"] = _decode_id3_text(frame[1:], frame[0]) if frame else ""
        elif frame_id == b"APIC" and frame:
            try:
                encoding = frame[0]
                pos = 1
                mime_end = frame.find(b"\x00", pos)
                if mime_end < 0:
                    continue
                mime = frame[pos:mime_end].decode("latin-1", "replace")
                pos = mime_end + 1
                if pos >= len(frame):
                    continue
                pic_type = frame[pos]
                pos += 1
                _, pos = _read_id3_string(frame, pos, encoding)
                image = frame[pos:]
                if image:
                    covers.append((pic_type, mime, image))
            except Exception:
                continue
        elif frame_id == b"PIC" and frame:
            try:
                encoding = frame[0]
                pos = 1
                if pos + 4 > len(frame):
                    continue
                fmt = frame[pos:pos + 3].upper()
                pos += 3
                pic_type = frame[pos]
                pos += 1
                _, pos = _read_id3_string(frame, pos, encoding)
                image = frame[pos:]
                if image:
                    mime = "image/png" if fmt == b"PNG" else "image/jpeg"
                    covers.append((pic_type, mime, image))
            except Exception:
                continue
    _select_cover(result, covers)
    return result


def _parse_flac_picture(blob: bytes) -> tuple[int, str, bytes] | None:
    try:
        pos = 0
        pic_type = struct.unpack_from(">I", blob, pos)[0]
        pos += 4
        mime_len = struct.unpack_from(">I", blob, pos)[0]
        pos += 4
        mime = blob[pos:pos + mime_len].decode("utf-8", "replace")
        pos += mime_len
        desc_len = struct.unpack_from(">I", blob, pos)[0]
        pos += 4 + desc_len
        pos += 16
        data_len = struct.unpack_from(">I", blob, pos)[0]
        pos += 4
        image = blob[pos:pos + data_len]
        if image and len(image) == data_len:
            return pic_type, mime, image
    except (struct.error, IndexError):
        pass
    return None


def _parse_vorbis_comments(data: bytes, offset: int) -> dict:
    result = {"title": "", "artist": "", "cover_data": None, "cover_mime": ""}
    covers = []
    coverart_b64 = None
    coverart_mime = ""
    try:
        vendor_len = struct.unpack_from("<I", data, offset)[0]
        offset += 4 + vendor_len
        count = struct.unpack_from("<I", data, offset)[0]
        offset += 4
        comments = []
        for _ in range(count):
            length = struct.unpack_from("<I", data, offset)[0]
            offset += 4
            raw = data[offset:offset + length]
            offset += length
            if b"=" not in raw:
                continue
            key, value = raw.split(b"=", 1)
            comments.append((key.decode("utf-8", "replace").upper(), value))
        for key, value in comments:
            if key == "TITLE" and not result["title"]:
                result["title"] = value.decode("utf-8", "replace").strip()
            elif key == "ARTIST" and not result["artist"]:
                result["artist"] = value.decode("utf-8", "replace").strip()
            elif key == "COVERARTMIME":
                coverart_mime = value.decode("utf-8", "replace").strip()
        for key, value in comments:
            if key == "METADATA_BLOCK_PICTURE":
                try:
                    picture = _parse_flac_picture(base64.b64decode(value))
                except Exception:
                    picture = None
                if picture:
                    covers.append(picture)
            elif key == "COVERART" and coverart_b64 is None:
                coverart_b64 = value
    except (struct.error, IndexError, ValueError):
        pass
    if not covers and coverart_b64 is not None:
        try:
            image = base64.b64decode(coverart_b64)
            if image:
                covers.append((3, coverart_mime or "image/jpeg", image))
        except Exception:
            pass
    _select_cover(result, covers)
    return result


def _parse_ogg(data: bytes) -> dict:
    result = {"title": "", "artist": "", "cover_data": None, "cover_mime": ""}
    streams = {}
    pos = 0
    while pos + 27 <= len(data):
        start = data.find(b"OggS", pos)
        if start < 0 or start + 27 > len(data):
            break
        pos = start
        header_type = data[pos + 5]
        serial = struct.unpack_from("<I", data, pos + 14)[0]
        segment_count = data[pos + 26]
        if pos + 27 + segment_count > len(data):
            break
        segments = data[pos + 27:pos + 27 + segment_count]
        body_start = pos + 27 + segment_count
        body_len = sum(segments)
        body_end = body_start + body_len
        if body_end > len(data):
            break
        body = data[body_start:body_end]
        state = streams.setdefault(serial, {"pending": bytearray(), "packets": 0, "kind": ""})
        if not (header_type & 0x01):
            state["pending"].clear()
        body_pos = 0
        for segment in segments:
            state["pending"].extend(body[body_pos:body_pos + segment])
            body_pos += segment
            if segment == 255:
                continue
            packet = bytes(state["pending"])
            state["pending"].clear()
            packet_index = state["packets"]
            state["packets"] += 1
            if packet_index == 0:
                if packet.startswith(b"\x01vorbis"):
                    state["kind"] = "vorbis"
                elif packet.startswith(b"OpusHead"):
                    state["kind"] = "opus"
                continue
            if packet_index == 1:
                if state["kind"] == "vorbis" and packet.startswith(b"\x03vorbis"):
                    return _parse_vorbis_comments(packet, 7)
                if state["kind"] == "opus" and packet.startswith(b"OpusTags"):
                    return _parse_vorbis_comments(packet, 8)
        pos = body_end
    return result


def _parse_flac(data: bytes) -> dict:
    result = {"title": "", "artist": "", "cover_data": None, "cover_mime": ""}
    if data[:4] != b"fLaC":
        return result
    covers = []
    offset = 4
    while offset + 4 <= len(data):
        header = data[offset]
        block_type = header & 0x7F
        last = bool(header & 0x80)
        length = int.from_bytes(data[offset + 1:offset + 4], "big")
        offset += 4
        block = data[offset:offset + length]
        offset += length
        if block_type == 4:
            comments = _parse_vorbis_comments(block, 0)
            if comments.get("cover_data") is not None:
                covers.append((3, comments.get("cover_mime", ""), comments["cover_data"]))
            if not result["title"]:
                result["title"] = comments.get("title", "")
            if not result["artist"]:
                result["artist"] = comments.get("artist", "")
        elif block_type == 6:
            picture = _parse_flac_picture(block)
            if picture:
                covers.append(picture)
        if last:
            break
    _select_cover(result, covers)
    return result


def _parse_wav(data: bytes) -> dict:
    result = {"title": "", "artist": "", "cover_data": None, "cover_mime": ""}
    if len(data) < 12 or data[:4] != b"RIFF" or data[8:12] != b"WAVE":
        return result
    offset = 12
    while offset + 8 <= len(data):
        chunk_id = data[offset:offset + 4]
        chunk_size = struct.unpack_from("<I", data, offset + 4)[0]
        offset += 8
        chunk = data[offset:offset + chunk_size]
        offset += chunk_size + (chunk_size & 1)
        if chunk_id in (b"id3 ", b"ID3 "):
            parsed = _parse_id3v2(chunk)
            if parsed.get("title"):
                result["title"] = parsed["title"]
            if parsed.get("artist"):
                result["artist"] = parsed["artist"]
            if parsed.get("cover_data"):
                result["cover_data"] = parsed["cover_data"]
                result["cover_mime"] = parsed.get("cover_mime", "")
    return result


def extract_track_metadata(path: str) -> dict:
    with open(path, "rb") as handle:
        data = handle.read()
    ext = os.path.splitext(path)[1].lower()
    if ext == ".mp3":
        return _parse_id3v2(data)
    if ext in (".ogg", ".oga", ".opus"):
        return _parse_ogg(data)
    if ext == ".flac":
        return _parse_flac(data)
    if ext == ".wav":
        return _parse_wav(data)
    return {"title": "", "artist": "", "cover_data": None, "cover_mime": ""}


def store_cover(image_bytes: bytes, covers_dir: str) -> str | None:
    if not image_bytes:
        return None
    image_ext = ".jpg"
    saved = None
    try:
        from PIL import Image

        with Image.open(io.BytesIO(image_bytes)) as image:
            image.load()
            image = image.convert("RGB")
            image.thumbnail((MAX_COVER_SIDE, MAX_COVER_SIDE), Image.LANCZOS)
            output = io.BytesIO()
            image.save(output, "JPEG", quality=88, optimize=True, progressive=True)
            saved = output.getvalue()
    except Exception:
        if image_bytes.startswith(b"\xff\xd8\xff"):
            saved = image_bytes
        elif image_bytes.startswith(b"\x89PNG\r\n\x1a\n"):
            saved = image_bytes
            image_ext = ".png"
        else:
            return None
    digest = hashlib.sha256(saved).hexdigest()[:16]
    name = f"{GENERATED_COVER_PREFIX}{digest}{image_ext}"
    os.makedirs(covers_dir, exist_ok=True)
    target = os.path.join(covers_dir, name)
    if not os.path.exists(target):
        tmp = f"{target}.{os.getpid()}.tmp"
        with open(tmp, "wb") as handle:
            handle.write(saved)
        os.replace(tmp, target)
    return name


def cleanup_covers(covers_dir: str, tracks: dict) -> int:
    if not os.path.isdir(covers_dir):
        return 0
    referenced = {
        entry.get("cover")
        for entry in tracks.values()
        if isinstance(entry, dict) and isinstance(entry.get("cover"), str)
    }
    removed = 0
    for name in os.listdir(covers_dir):
        if not name.startswith(GENERATED_COVER_PREFIX):
            continue
        if name in referenced:
            continue
        path = os.path.join(covers_dir, name)
        if os.path.isfile(path):
            try:
                os.remove(path)
                removed += 1
            except OSError:
                pass
    return removed


def load_metadata(path: str) -> dict:
    if not os.path.exists(path):
        return {"schema": SCHEMA_VERSION, "tracks": {}}
    with open(path, "r", encoding="utf-8") as handle:
        data = json.load(handle)
    if not isinstance(data, dict):
        raise ValueError(f"{path}: metadata root must be an object")
    # Не подменяем неверный тип на пустой объект: validate_metadata() должен
    # увидеть исходное значение и сообщить об ошибке.
    tracks = data.get("tracks", {})
    return {"schema": int(data.get("schema", SCHEMA_VERSION)), "tracks": tracks}


def save_metadata(path: str, tracks: dict, schema: int = SCHEMA_VERSION) -> bool:
    payload = {"schema": schema, "tracks": tracks}
    # Raw UTF-8, not \uXXXX: BYOND's json_decode does not translate Cyrillic
    # escapes, while raw bytes match the filenames returned by flist().
    serialized = json.dumps(payload, ensure_ascii=False, indent=2, sort_keys=True) + "\n"
    old = None
    if os.path.exists(path):
        with open(path, "r", encoding="utf-8") as handle:
            old = handle.read()
    if old == serialized:
        return False
    tmp = f"{path}.tmp"
    with open(tmp, "w", encoding="utf-8", newline="\n") as handle:
        handle.write(serialized)
    os.replace(tmp, path)
    return True


def validate_metadata(data: dict) -> list:
    errors = []
    if not isinstance(data.get("schema"), int):
        errors.append("schema must be an integer")
    tracks = data.get("tracks")
    if not isinstance(tracks, dict):
        errors.append("tracks must be an object")
        return errors
    for name, entry in tracks.items():
        if not isinstance(entry, dict):
            errors.append(f"{name}: entry must be an object")
            continue
        if "error" in entry:
            continue
        duration = entry.get("duration_ds")
        if not isinstance(duration, int) or duration <= 0:
            errors.append(f"{name}: duration_ds must be a positive integer")
        cover = entry.get("cover")
        if cover is not None and not isinstance(cover, str):
            errors.append(f"{name}: cover must be a string")
    return errors


def scan_tracks(sounds_dir: str, extensions: tuple[str, ...] = (AUDIO_EXTENSION,)) -> dict:
    tracks = {}
    if not os.path.isdir(sounds_dir):
        return tracks
    with os.scandir(sounds_dir) as entries:
        for entry in entries:
            if not entry.is_file():
                continue
            if os.path.splitext(entry.name)[1].lower() not in extensions:
                continue
            stat = entry.stat()
            tracks[entry.name] = {
                "path": entry.path,
                "size": stat.st_size,
                "mtime_ns": stat.st_mtime_ns,
            }
    return dict(sorted(tracks.items()))


def has_analysis(entry: dict) -> bool:
    """Return True only for a successfully analysed, schema-valid entry.

    Failed analyses keep their diagnostic in the metadata, but must not be
    treated as reusable: the next update retries them.
    """
    return (
        isinstance(entry, dict)
        and entry.get("analyzer") == ANALYZER_VERSION
        and "error" not in entry
        and isinstance(entry.get("duration_ds"), int)
        and entry["duration_ds"] > 0
    )


def _decode_audio(path: str):
    import numpy as np

    ffmpeg = shutil.which("ffmpeg")
    if ffmpeg:
        command = [
            ffmpeg, "-v", "error", "-nostdin", "-i", path,
            "-vn", "-ac", "1", "-ar", str(TARGET_SR), "-f", "f32le", "pipe:1",
        ]
        try:
            result = subprocess.run(
                command, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, check=True
            )
            audio = np.frombuffer(result.stdout, dtype=np.float32)
            if audio.size:
                return audio, TARGET_SR
        except Exception:
            pass

    import soundfile as sf

    samples, sample_rate = sf.read(path, always_2d=True, dtype="float32")
    samples = samples.mean(axis=1)
    return samples, int(sample_rate)


def _onset_flux(audio, sample_rate: int):
    import numpy as np

    frame = max(256, int(sample_rate * 0.046))
    hop = max(64, frame // 2)
    if len(audio) < frame + hop:
        return np.zeros(0, dtype=np.float32), float(sample_rate) / hop

    frame_count = 1 + (len(audio) - frame) // hop
    window = np.hanning(frame).astype(np.float32)
    flux = np.zeros(max(0, frame_count - 1), dtype=np.float32)
    previous = None
    batch = 1024

    for start in range(0, frame_count, batch):
        end = min(start + batch, frame_count)
        indices = (
            np.arange(start, end)[:, None] * hop
            + np.arange(frame)[None, :]
        )
        frames = audio[indices] * window
        magnitude = np.abs(np.fft.rfft(frames, axis=1)).astype(np.float32)

        if previous is not None:
            flux[start - 1] = float(np.maximum(0.0, magnitude[0] - previous).sum())
        if end - start > 1:
            difference = np.maximum(0.0, magnitude[1:] - magnitude[:-1]).sum(axis=1)
            flux[start:start + len(difference)] = difference
        previous = magnitude[-1]

    return flux, float(sample_rate) / hop


def _estimate_tempo(flux, frames_per_second: float):
    import numpy as np

    if flux.size < 8:
        return None, 0.0, None

    envelope = flux.astype(np.float64)
    envelope -= envelope.mean()
    length = len(envelope)
    size = 1
    while size < 2 * length:
        size <<= 1
    spectrum = np.fft.rfft(envelope, n=size)
    autocorrelation = np.fft.irfft(spectrum * np.conj(spectrum), n=size)[:length]
    if autocorrelation[0] <= 0:
        return None, 0.0, None
    autocorrelation /= autocorrelation[0]

    min_lag = max(1, int(round(frames_per_second * 60.0 / 200.0)))
    max_lag = min(length - 1, int(round(frames_per_second * 60.0 / 60.0)))
    if max_lag <= min_lag:
        return None, 0.0, None

    window = autocorrelation[min_lag:max_lag + 1]
    best_lag = int(np.argmax(window)) + min_lag
    confidence = float(autocorrelation[best_lag])

    # Параболическая интерполяция вокруг дискретного пика: истинный период
    # часто лежит между двумя бинами, и без этого BPM выглядит как 100.36
    # вместо 100.
    refined_lag = float(best_lag)
    if 0 < best_lag < length - 1:
        y0 = float(autocorrelation[best_lag - 1])
        y1 = float(autocorrelation[best_lag])
        y2 = float(autocorrelation[best_lag + 1])
        denominator = y0 - 2.0 * y1 + y2
        if abs(denominator) > 1e-12:
            delta = 0.5 * (y0 - y2) / denominator
            if -0.5 <= delta <= 0.5:
                refined_lag += delta

    bpm = 60.0 * frames_per_second / refined_lag
    while bpm < 60.0:
        bpm *= 2.0
    while bpm > 180.0:
        bpm /= 2.0

    # Темп в музыке целый; ±1 BPM притягиваем к привычным значениям.
    bpm_int = int(round(bpm))
    nearest = min(COMMON_BPMS, key=lambda candidate: abs(candidate - bpm_int))
    if abs(nearest - bpm_int) <= 1:
        bpm_int = nearest
    bpm_int = max(1, bpm_int)

    # Beat phase: try every offset inside one beat period and take the one
    # where onsets line up best.
    lag = max(1, int(round(frames_per_second * 60.0 / bpm_int)))
    scores = [float(flux[phase::lag].sum()) for phase in range(lag)]
    phase = int(np.argmax(scores)) if scores else 0
    offset = phase / frames_per_second
    return bpm_int, confidence, offset


def _silence_bounds(audio, sample_rate: int):
    import numpy as np

    window = max(1, int(sample_rate * 0.05))
    usable = (len(audio) // window) * window
    if usable == 0:
        return 0.0, 0.0
    frames = audio[:usable].astype(np.float64).reshape(-1, window)
    rms = np.sqrt(np.mean(frames * frames, axis=1))
    peak = float(rms.max()) if rms.size else 0.0
    if peak <= 1e-7:
        return usable / sample_rate, 0.0
    threshold = max(peak * 0.02, 1e-5)
    voiced = np.nonzero(rms > threshold)[0]
    if not voiced.size:
        return usable / sample_rate, 0.0
    lead = voiced[0] * window / sample_rate
    tail = max(0.0, (usable - (voiced[-1] + 1) * window) / sample_rate)
    return lead, tail


def analyze_file(path: str) -> dict:
    """Analyse one track. Heavy imports stay inside the worker function."""
    import numpy as np

    audio, sample_rate = _decode_audio(path)
    if audio.size == 0:
        raise ValueError("decoded audio is empty")

    duration = len(audio) / sample_rate
    lead, tail = _silence_bounds(audio, sample_rate)
    flux, frames_per_second = _onset_flux(audio, sample_rate)
    bpm, confidence, beat_offset = _estimate_tempo(flux, frames_per_second)

    rms = float(np.sqrt(np.mean(audio.astype(np.float64) ** 2)))
    rms_dbfs = 20.0 * np.log10(rms + 1e-12)
    duration_ds = max(1, int(round(duration * 10)))
    lead_ds = max(0, int(round(lead * 10)))
    tail_ds = max(0, int(round(tail * 10)))

    result = {
        "analyzer": ANALYZER_VERSION,
        "duration_ds": duration_ds,
        "bpm": int(bpm) if bpm is not None else None,
        "bpm_confidence": round(confidence, 3),
        "beat_offset_ds": (
            max(0, int(round(beat_offset * 10))) if beat_offset is not None else None
        ),
        "lead_silence_ds": lead_ds,
        "tail_silence_ds": tail_ds,
        "intro_start_ds": min(duration_ds, lead_ds),
        "outro_start_ds": max(0, duration_ds - tail_ds),
        "rms_dbfs": round(float(rms_dbfs), 2),
    }
    metadata = extract_track_metadata(path)
    if metadata.get("title"):
        result["title"] = metadata["title"]
    if metadata.get("artist"):
        result["artist"] = metadata["artist"]
    if metadata.get("cover_data"):
        result["_cover_data"] = metadata["cover_data"]
    return result


def _entry_for(info: dict, analysis: dict, covers_dir: str | None = None) -> dict:
    entry = {
        "size": info["size"],
        "mtime_ns": info["mtime_ns"],
        "sha256": info["sha256"],
    }
    for key, value in analysis.items():
        if key.startswith("_"):
            continue
        entry[key] = value
    cover_data = analysis.get("_cover_data")
    if cover_data and covers_dir:
        cover = store_cover(cover_data, covers_dir)
        if cover:
            entry["cover"] = cover
    if "error" not in entry:
        entry["embedded_analyzer"] = EMBEDDED_ANALYZER_VERSION
    return entry


def apply_embedded_metadata(entry: dict, metadata: dict | None, covers_dir: str) -> dict:
    if isinstance(metadata, dict):
        if metadata.get("title"):
            entry["title"] = metadata["title"]
        if metadata.get("artist"):
            entry["artist"] = metadata["artist"]
        cover = store_cover(metadata.get("cover_data") or b"", covers_dir)
        if cover:
            entry["cover"] = cover
    entry["embedded_analyzer"] = EMBEDDED_ANALYZER_VERSION
    return entry


def plan_update(old_tracks: dict, current: dict, force: bool):
    reused = {}
    to_analyze = []
    refreshed = 0

    old_by_hash = {}
    for name, entry in old_tracks.items():
        digest = entry.get("sha256") if isinstance(entry, dict) else None
        if digest and has_analysis(entry):
            old_by_hash.setdefault(digest, entry)

    for name, info in current.items():
        old = old_tracks.get(name)
        same_stat = (
            isinstance(old, dict)
            and old.get("size") == info["size"]
            and old.get("mtime_ns") == info["mtime_ns"]
        )
        if isinstance(old, dict) and same_stat and has_analysis(old) and not force:
            reused[name] = old
            continue

        digest = sha256_file(info["path"])
        info["sha256"] = digest

        if isinstance(old, dict) and old.get("sha256") == digest and has_analysis(old) and not force:
            entry = dict(old)
            entry["size"] = info["size"]
            entry["mtime_ns"] = info["mtime_ns"]
            reused[name] = entry
            refreshed += 1
            continue

        cached = old_by_hash.get(digest)
        if cached and not force:
            entry = dict(cached)
            entry["size"] = info["size"]
            entry["mtime_ns"] = info["mtime_ns"]
            entry["sha256"] = digest
            reused[name] = entry
            refreshed += 1
            continue

        to_analyze.append((name, info))

    removed = sorted(set(old_tracks) - set(current))
    return reused, to_analyze, removed, refreshed


def check_metadata(old_tracks: dict, current: dict):
    missing = []
    changed = []
    for name, info in current.items():
        entry = old_tracks.get(name)
        if not has_analysis(entry):
            missing.append(name)
            continue
        if entry.get("size") != info["size"] or entry.get("mtime_ns") != info["mtime_ns"]:
            digest = sha256_file(info["path"])
            if entry.get("sha256") != digest:
                changed.append(name)
    removed = sorted(set(old_tracks) - set(current))
    return missing, changed, removed


def analyze_many(tasks, jobs: int, quiet: bool, covers_dir: str | None = None) -> dict:
    results = {}
    if not tasks:
        return results

    def report(index, name, analysis):
        if quiet:
            return
        total = len(tasks)
        if "error" in analysis:
            print(f"[{index}/{total}] ERROR {name}: {analysis['error']}", flush=True)
        else:
            print(
                f"[{index}/{total}] {name}: "
                f"{analysis.get('bpm') or '?'} BPM, "
                f"{analysis.get('duration_ds', 0) / 10:.1f} s",
                flush=True,
            )

    if jobs <= 1:
        for index, (name, info) in enumerate(tasks, 1):
            try:
                analysis = analyze_file(info["path"])
            except Exception as exc:  # noqa: BLE001 - report per track
                analysis = {"analyzer": ANALYZER_VERSION, "error": repr(exc)}
            results[name] = _entry_for(info, analysis, covers_dir)
            report(index, name, analysis)
        return results

    with ProcessPoolExecutor(max_workers=jobs) as pool:
        futures = {
            pool.submit(analyze_file, info["path"]): (name, info)
            for name, info in tasks
        }
        for index, future in enumerate(as_completed(futures), 1):
            name, info = futures[future]
            try:
                analysis = future.result()
            except Exception as exc:  # noqa: BLE001 - report per track
                analysis = {"analyzer": ANALYZER_VERSION, "error": repr(exc)}
            results[name] = _entry_for(info, analysis, covers_dir)
            report(index, name, analysis)
    return results


def cover_file_missing(entry, covers_dir: str) -> bool:
    if not isinstance(entry, dict):
        return False
    cover = entry.get("cover")
    return (
        isinstance(cover, str)
        and bool(cover)
        and not os.path.isfile(os.path.join(covers_dir, cover))
    )


def title_has_valid_entry(entry) -> bool:
    return (
        isinstance(entry, dict)
        and entry.get("analyzer") == TITLE_ANALYZER_VERSION
        and "error" not in entry
        and isinstance(entry.get("size"), int)
        and isinstance(entry.get("mtime_ns"), int)
        and isinstance(entry.get("sha256"), str)
    )


def plan_title_update(old_tracks: dict, current: dict, force: bool):
    reused = {}
    to_analyze = []
    old_by_hash = {}
    for name, entry in old_tracks.items():
        if title_has_valid_entry(entry):
            old_by_hash.setdefault(entry["sha256"], entry)
    for name, info in current.items():
        old = old_tracks.get(name)
        if title_has_valid_entry(old) and not force:
            if old["size"] == info["size"] and old["mtime_ns"] == info["mtime_ns"]:
                reused[name] = old
                continue
            digest = sha256_file(info["path"])
            info["sha256"] = digest
            if old["sha256"] == digest:
                entry = dict(old)
                entry["size"] = info["size"]
                entry["mtime_ns"] = info["mtime_ns"]
                reused[name] = entry
                continue
            cached = old_by_hash.get(digest)
            if cached:
                entry = dict(cached)
                entry["size"] = info["size"]
                entry["mtime_ns"] = info["mtime_ns"]
                entry["sha256"] = digest
                reused[name] = entry
                continue
        else:
            digest = sha256_file(info["path"])
            info["sha256"] = digest
            if title_has_valid_entry(old) and old["sha256"] == digest and not force:
                entry = dict(old)
                entry["size"] = info["size"]
                entry["mtime_ns"] = info["mtime_ns"]
                entry["analyzer"] = TITLE_ANALYZER_VERSION
                reused[name] = entry
                continue
            cached = old_by_hash.get(digest)
            if cached and not force:
                entry = dict(cached)
                entry["size"] = info["size"]
                entry["mtime_ns"] = info["mtime_ns"]
                entry["sha256"] = digest
                reused[name] = entry
                continue
        if "sha256" not in info:
            info["sha256"] = sha256_file(info["path"])
        to_analyze.append((name, info))
    removed = sorted(set(old_tracks) - set(current))
    return reused, to_analyze, removed


def _title_entry(info: dict, old_entry: dict | None, metadata: dict | None, covers_dir: str) -> dict:
    entry = {
        "analyzer": TITLE_ANALYZER_VERSION,
        "size": info["size"],
        "mtime_ns": info["mtime_ns"],
        "sha256": info["sha256"],
    }
    old = old_entry if isinstance(old_entry, dict) else {}
    cover_data = metadata.get("cover_data") if isinstance(metadata, dict) else None
    if isinstance(metadata, dict):
        title = metadata.get("title", "")
        artist = metadata.get("artist", "")
    else:
        title = ""
        artist = ""
    if not title:
        title = old.get("title", "") if isinstance(old.get("title"), str) else ""
    if not artist:
        artist = old.get("artist", "") if isinstance(old.get("artist"), str) else ""
    cover = store_cover(cover_data or b"", covers_dir) or ""
    if not cover:
        old_cover = old.get("cover")
        if (
            isinstance(old_cover, str)
            and old_cover
            and os.path.isfile(os.path.join(covers_dir, old_cover))
        ):
            cover = old_cover
    if title:
        entry["title"] = title
    if artist:
        entry["artist"] = artist
    if cover:
        entry["cover"] = cover
    return entry


def update_title_library(sounds_dir: str, metadata_path: str, covers_dir: str, force: bool) -> int:
    try:
        old = load_metadata(metadata_path)
    except Exception as exc:  # noqa: BLE001 - user-facing error
        print(f"ERROR: cannot read title metadata: {exc}", file=sys.stderr)
        return 2
    if not os.path.isdir(sounds_dir):
        print(f"Title music directory not found ({sounds_dir}); skipped.")
        return 0
    old_tracks = old["tracks"]
    current = scan_tracks(sounds_dir, extensions=TITLE_AUDIO_EXTENSIONS)
    reused, to_analyze, removed = plan_title_update(old_tracks, current, force)
    tracks = dict(reused)
    for name, entry in list(reused.items()):
        if not cover_file_missing(entry, covers_dir):
            continue
        info = current.get(name)
        if not info:
            continue
        info = dict(info)
        info["sha256"] = entry.get("sha256") or sha256_file(info["path"])
        try:
            metadata = extract_track_metadata(info["path"])
        except Exception as exc:  # noqa: BLE001 - report per track
            print(f"WARNING title track {name}: {exc}", file=sys.stderr)
            continue
        tracks[name] = _title_entry(info, entry, metadata, covers_dir)
    for name, info in to_analyze:
        try:
            metadata = extract_track_metadata(info["path"])
        except Exception as exc:  # noqa: BLE001 - report per track
            print(f"WARNING title track {name}: {exc}", file=sys.stderr)
            old_entry = old_tracks.get(name)
            if title_has_valid_entry(old_entry):
                tracks[name] = old_entry
            else:
                tracks[name] = {
                    "analyzer": TITLE_ANALYZER_VERSION,
                    "size": info["size"],
                    "mtime_ns": info["mtime_ns"],
                    "sha256": info.get("sha256") or sha256_file(info["path"]),
                    "error": repr(exc),
                }
            continue
        tracks[name] = _title_entry(info, old_tracks.get(name), metadata, covers_dir)
        print(f"Title music: {name}")
    changed = save_metadata(metadata_path, tracks, TITLE_SCHEMA_VERSION)
    stale_covers = cleanup_covers(covers_dir, tracks)
    print(
        f"Title music: {len(tracks)} tracks, analysed: {len(to_analyze)}, "
        f"reused: {len(reused)}, removed: {len(removed)}, "
        f"stale covers: {stale_covers}, metadata {'updated' if changed else 'unchanged'}."
    )
    return 0


def check_title_library(sounds_dir: str, metadata_path: str, covers_dir: str) -> int:
    try:
        data = load_metadata(metadata_path)
    except Exception as exc:  # noqa: BLE001 - user-facing error
        print(f"ERROR: cannot read title metadata: {exc}", file=sys.stderr)
        return 2
    if data["schema"] != TITLE_SCHEMA_VERSION:
        print("ERROR: title metadata schema mismatch", file=sys.stderr)
        return 1
    if not os.path.isdir(sounds_dir):
        print("Title music directory not found; metadata schema accepted.")
        return 0
    current = scan_tracks(sounds_dir, extensions=TITLE_AUDIO_EXTENSIONS)
    tracks = data["tracks"]
    missing = []
    changed = []
    for name, info in current.items():
        entry = tracks.get(name)
        if not title_has_valid_entry(entry):
            missing.append(name)
            continue
        if entry["size"] != info["size"] or entry["mtime_ns"] != info["mtime_ns"]:
            digest = sha256_file(info["path"])
            if entry.get("sha256") != digest:
                changed.append(name)
    removed = sorted(set(tracks) - set(current))
    for name in missing:
        print(f"ERROR: no title metadata for {name}", file=sys.stderr)
    for name in changed:
        print(f"ERROR: title metadata stale for {name}", file=sys.stderr)
    for name in removed:
        print(f"ERROR: title metadata contains removed {name}", file=sys.stderr)
    for name, entry in tracks.items():
        cover = entry.get("cover") if isinstance(entry, dict) else None
        if isinstance(cover, str) and cover and not os.path.isfile(os.path.join(covers_dir, cover)):
            print(f"ERROR: missing title cover {name} -> {cover}", file=sys.stderr)
            return 1
    if missing or changed or removed:
        return 1
    print(f"Title music metadata is up to date: {len(current)} tracks.")
    return 0


def check_jukebox_library(sounds_dir: str, metadata_path: str, covers_dir: str) -> int:
    try:
        old = load_metadata(metadata_path)
    except Exception as exc:  # noqa: BLE001 - user-facing error
        print(f"ERROR: cannot read metadata: {exc}", file=sys.stderr)
        return 2
    if not os.path.isdir(sounds_dir):
        errors = validate_metadata(old)
        if errors:
            for error in errors:
                print(f"ERROR: {error}", file=sys.stderr)
            return 1
        print(
            f"Tracks directory not found ({sounds_dir}); "
            f"validated {len(old['tracks'])} metadata entries only."
        )
        return 0
    current = scan_tracks(sounds_dir)
    old_tracks = old.get("tracks")
    if not isinstance(old_tracks, dict):
        print("ERROR: tracks must be an object", file=sys.stderr)
        return 1
    errors = validate_metadata(old)
    if errors:
        for error in errors:
            print(f"ERROR: {error}", file=sys.stderr)
        return 1
    missing, changed, removed = check_metadata(old_tracks, current)
    if missing:
        print("ERROR: no metadata for tracks:", file=sys.stderr)
        for name in missing:
            print(f"  + {name}", file=sys.stderr)
    if changed:
        print("ERROR: metadata is stale for changed tracks:", file=sys.stderr)
        for name in changed:
            print(f"  ~ {name}", file=sys.stderr)
    if removed:
        print("ERROR: metadata contains missing tracks:", file=sys.stderr)
        for name in removed:
            print(f"  - {name}", file=sys.stderr)
    if missing or changed or removed:
        print("Run the analyzer with --update to refresh metadata.", file=sys.stderr)
        return 1
    print(f"Metadata is up to date: {len(current)} tracks.")
    return 0


def update_jukebox_library(
    sounds_dir: str,
    metadata_path: str,
    covers_dir: str,
    force: bool,
    jobs: int,
    quiet: bool,
) -> int:
    try:
        old = load_metadata(metadata_path)
    except Exception as exc:  # noqa: BLE001 - user-facing error
        print(f"ERROR: cannot read metadata: {exc}", file=sys.stderr)
        return 2
    if not os.path.isdir(sounds_dir):
        errors = validate_metadata(old)
        if errors:
            for error in errors:
                print(f"ERROR: {error}", file=sys.stderr)
            return 1
        print(
            f"Tracks directory not found ({sounds_dir}); "
            f"validated {len(old['tracks'])} metadata entries only."
        )
        return 0
    current = scan_tracks(sounds_dir)
    old_tracks = old.get("tracks")
    if not isinstance(old_tracks, dict):
        print("ERROR: tracks must be an object", file=sys.stderr)
        return 1
    try:
        import numpy  # noqa: F401
    except ImportError:
        print(
            "ERROR: numpy is required. Install tools/jukebox_metadata/requirements.txt.",
            file=sys.stderr,
        )
        return 2
    reused, to_analyze, removed, refreshed = plan_update(old_tracks, current, force)
    if not quiet:
        print(
            f"Tracks: {len(current)} total, {len(to_analyze)} to analyse, "
            f"{len(reused)} reused, {refreshed} refreshed fingerprints, "
            f"{len(removed)} removed."
        )
    refreshed_tags = 0
    for name, entry in list(reused.items()):
        if not isinstance(entry, dict):
            continue
        needs_tags = entry.get("embedded_analyzer") != EMBEDDED_ANALYZER_VERSION
        needs_cover = cover_file_missing(entry, covers_dir)
        if not needs_tags and not needs_cover:
            continue
        info = current.get(name)
        if not info:
            continue
        try:
            metadata = extract_track_metadata(info["path"])
        except Exception as exc:  # noqa: BLE001 - report per track
            print(f"WARNING {name}: {exc}", file=sys.stderr)
            continue
        updated = apply_embedded_metadata(dict(entry), metadata, covers_dir)
        if not updated.get("cover"):
            updated.pop("cover", None)
        reused[name] = updated
        refreshed_tags += 1
    if refreshed_tags and not quiet:
        print(f"Extracted embedded metadata for {refreshed_tags} reused tracks.")
    analyzed = analyze_many(to_analyze, max(1, jobs), quiet, covers_dir=covers_dir)
    for name, entry in analyzed.items():
        if "error" in entry:
            continue
        old = old_tracks.get(name)
        if not isinstance(old, dict):
            continue
        for field in ("title", "artist"):
            if not entry.get(field) and isinstance(old.get(field), str) and old[field]:
                entry[field] = old[field]
        if not entry.get("cover"):
            old_cover = old.get("cover")
            if (
                isinstance(old_cover, str)
                and old_cover
                and os.path.isfile(os.path.join(covers_dir, old_cover))
            ):
                entry["cover"] = old_cover
    tracks = {}
    tracks.update(reused)
    tracks.update(analyzed)
    changed = save_metadata(metadata_path, tracks)
    stale_covers = cleanup_covers(covers_dir, tracks)
    if stale_covers:
        print(f"Removed stale covers: {stale_covers}")
    if changed:
        print(f"Wrote {metadata_path}: {len(tracks)} tracks.")
    else:
        print(f"Metadata unchanged: {metadata_path}")
    if removed:
        print("Removed from metadata: " + ", ".join(removed))
    errors = [name for name, entry in analyzed.items() if "error" in entry]
    if errors:
        print(
            f"ERROR: {len(errors)} track(s) failed to analyse: {', '.join(errors)}",
            file=sys.stderr,
        )
        return 1
    return 0


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sounds", default=None)
    parser.add_argument("--metadata", default=None)
    parser.add_argument("--covers", default=None)
    parser.add_argument("--title-sounds", default=None)
    parser.add_argument("--title-metadata", default=None)
    parser.add_argument("--title-covers", default=None)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument(
        "--update",
        action="store_true",
        help="update metadata (default; accepted explicitly for scripts)",
    )
    mode.add_argument(
        "--check",
        action="store_true",
        help="verify only, never analyse",
    )
    parser.add_argument("--force", action="store_true", help="re-analyse every track")
    parser.add_argument("--jobs", type=int, default=os.cpu_count() or 1)
    parser.add_argument("--quiet", action="store_true")
    args = parser.parse_args(argv)

    jukebox_custom = any(
        value is not None for value in (args.sounds, args.metadata, args.covers)
    )
    title_custom = any(
        value is not None
        for value in (args.title_sounds, args.title_metadata, args.title_covers)
    )
    run_jukebox = not (title_custom and not jukebox_custom)
    run_title = (not jukebox_custom) or title_custom

    sounds = args.sounds or DEFAULT_SOUNDS
    metadata = args.metadata or DEFAULT_METADATA
    covers = args.covers or DEFAULT_COVERS
    title_sounds = args.title_sounds or DEFAULT_TITLE_SOUNDS
    title_metadata = args.title_metadata or DEFAULT_TITLE_METADATA
    title_covers = args.title_covers or DEFAULT_TITLE_COVERS

    codes = []
    if args.check:
        if run_jukebox:
            codes.append(check_jukebox_library(sounds, metadata, covers))
        if run_title:
            codes.append(check_title_library(title_sounds, title_metadata, title_covers))
        return next((code for code in codes if code), 0)

    if run_jukebox:
        codes.append(
            update_jukebox_library(
                sounds,
                metadata,
                covers,
                args.force,
                args.jobs,
                args.quiet,
            )
        )
    if run_title:
        codes.append(
            update_title_library(title_sounds, title_metadata, title_covers, args.force)
        )
    return next((code for code in codes if code), 0)


if __name__ == "__main__":
    raise SystemExit(main())
