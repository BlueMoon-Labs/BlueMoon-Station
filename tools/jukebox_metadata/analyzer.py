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
import hashlib
import json
import os
import shutil
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor, as_completed

SCHEMA_VERSION = 1
ANALYZER_VERSION = 2
TARGET_SR = 22050
AUDIO_EXTENSION = ".ogg"
DEFAULT_SOUNDS = os.path.join("config", "jukebox_music", "sounds")
DEFAULT_METADATA = os.path.join("config", "jukebox_music", "metadata.json")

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


def save_metadata(path: str, tracks: dict) -> bool:
    payload = {"schema": SCHEMA_VERSION, "tracks": tracks}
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
    return errors


def scan_tracks(sounds_dir: str) -> dict:
    tracks = {}
    if not os.path.isdir(sounds_dir):
        return tracks
    with os.scandir(sounds_dir) as entries:
        for entry in entries:
            if not entry.is_file():
                continue
            if not entry.name.lower().endswith(AUDIO_EXTENSION):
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

    return {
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


def _entry_for(info: dict, analysis: dict) -> dict:
    entry = {
        "size": info["size"],
        "mtime_ns": info["mtime_ns"],
        "sha256": info["sha256"],
    }
    entry.update(analysis)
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


def analyze_many(tasks, jobs: int, quiet: bool) -> dict:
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
            results[name] = _entry_for(info, analysis)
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
            results[name] = _entry_for(info, analysis)
            report(index, name, analysis)
    return results


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sounds", default=DEFAULT_SOUNDS)
    parser.add_argument("--metadata", default=DEFAULT_METADATA)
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

    try:
        old = load_metadata(args.metadata)
    except Exception as exc:  # noqa: BLE001 - user-facing error
        print(f"ERROR: cannot read metadata: {exc}", file=sys.stderr)
        return 2

    if not os.path.isdir(args.sounds):
        errors = validate_metadata(old)
        if errors:
            for error in errors:
                print(f"ERROR: {error}", file=sys.stderr)
            return 1
        print(
            f"Tracks directory not found ({args.sounds}); "
            f"validated {len(old['tracks'])} metadata entries only."
        )
        return 0

    current = scan_tracks(args.sounds)
    old_tracks = old.get("tracks")
    if not isinstance(old_tracks, dict):
        print("ERROR: tracks must be an object", file=sys.stderr)
        return 1

    if args.check:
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

    try:
        import numpy  # noqa: F401
    except ImportError:
        print(
            "ERROR: numpy is required. Install tools/jukebox_metadata/requirements.txt.",
            file=sys.stderr,
        )
        return 2

    reused, to_analyze, removed, refreshed = plan_update(old_tracks, current, args.force)

    if not args.quiet:
        print(
            f"Tracks: {len(current)} total, {len(to_analyze)} to analyse, "
            f"{len(reused)} reused, {refreshed} refreshed fingerprints, "
            f"{len(removed)} removed."
        )

    analyzed = analyze_many(to_analyze, max(1, args.jobs), args.quiet)
    tracks = {}
    tracks.update(reused)
    tracks.update(analyzed)

    changed = save_metadata(args.metadata, tracks)
    if changed:
        print(f"Wrote {args.metadata}: {len(tracks)} tracks.")
    else:
        print(f"Metadata unchanged: {args.metadata}")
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


if __name__ == "__main__":
    raise SystemExit(main())
