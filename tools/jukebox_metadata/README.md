# Jukebox metadata

`analyzer.py` builds `config/jukebox_music/metadata.json` for the jukebox.
The server can have hundreds of tracks, so the whole library is never analysed
twice.

## Incremental cache

For every `.ogg` file the manifest stores `size`, `mtime_ns`, `sha256` and the
analysis: integer BPM, BPM confidence, beat offset, lead/tail silence,
intro/outro points, RMS.

On the next run:

* same size + mtime -> entry is reused without hashing or decoding;
* same sha256 after a rename/re-upload -> analysis is reused;
* new or changed content -> decoded and analysed once;
* missing file -> entry is dropped and reported.

So adding one track to a 1000-track library costs one track of analysis.

## Usage

```bash
python tools/jukebox_metadata/analyzer.py --update
python tools/jukebox_metadata/analyzer.py --update --jobs 8
python tools/jukebox_metadata/analyzer.py --update --force
python tools/jukebox_metadata/analyzer.py --check
```

`--check` never decodes audio. It fails when a track on disk has no metadata,
when a track changed, or when metadata still lists a removed file. With no
sounds directory it validates the committed JSON schema only.

Dependencies: `numpy` and `soundfile` (`requirements.txt`). `ffmpeg` is used
when available for fast decoding; `soundfile` is the fallback.

## Automation

`tgstation-server/Start Server.bat` and `Update Server.bat` run the analyser
automatically through `tools/bootstrap/python.bat`, so Python and
`tools/requirements.txt` are installed on the first run. New tracks are
analysed once; unchanged files are only stat/sha256 checked. If Python or its
deps cannot be installed the script prints a warning and the server still starts
with the existing metadata.

For a manual run use `tgstation-server/Update Jukebox Metadata.bat`; it detects
the live `gamefolder` and falls back to the repo root.

The GitHub workflow `Jukebox metadata` validates the committed manifest. On a
runner that has the music library it can also analyse new tracks and commit
`metadata.json` with `Automatic jukebox metadata [ci skip]`.

## How the game uses it

`SSjukeboxes.load_track_metadata()` reads the manifest at startup and fills
`/datum/track`. Each track gets a playable window:

* playback starts at the first beat after lead silence;
* playback ends at `outro_start_ds`, so trailing silence is not played;
* the crossfade starts on the outgoing track's beat grid and takes whole beats
  near 6 seconds (1-12 seconds), equal-power volume only;
* no metadata or low BPM confidence -> full file and the 6-second fallback;
* crossfade can be disabled per jukebox in its UI.

`metadata.json` is read once in `SSjukeboxes.Initialize`, so restart the game
server after updating it. Deploy it together with `config/jukebox_music/sounds`
(the audio is gitignored, the manifest is not).
