# DOOM for NtOS

`DOOM` is downloadable through NT Software Hub on
PDAs, tablets, laptops and modular computers. The engine runs inside an isolated
browser frame. No gameplay, uploaded WADs or save data is sent to the game server.
After installation the application does not require an NTNet connection or access
to external websites. Its browser assets are shipped with the server.

The standalone arcade cabinet can also be spawned through the admin object
spawner as `/obj/machinery/computer/arcade/doom`.

It uses the regular arcade cabinet sprite and opens the same game in a standalone
window. Its `/obj/item/circuitboard/computer/arcade/doom` board allows reconstruction.
The cabinet requires power; losing power or breaking it closes the game window.

DOOM includes the original, unmodified v1.9 shareware IWAD (episode one).
Registered/Ultimate DOOM requires the player's own `DOOM.WAD`.
Select a file in the application once; it is stored in the client's
IndexedDB. Saves made with F2 are persisted immediately and restored on reopening;
F3 opens the native load menu. Save slots are separated by IWAD contents.
If client storage is unavailable the application displays a warning.

Controls: WASD to move/strafe, arrows to turn, Ctrl or left mouse button to fire,
Space to use, Shift to run, 1–7 to select weapons, Tab for the map, Esc for the
native menu. Click the game to focus it. Losing focus pauses the engine and audio.
Closing/minimizing the application destroys the running frame; save first.

The client needs Chromium/WebView2 with WebAssembly and WebGL. Sound effects are
supported; MIDI music is disabled in this build. This port is single player.

## Third-party code and data

The engine is Cloudflare's [doom-wasm](https://github.com/cloudflare/doom-wasm),
based on Chocolate Doom, copyright id Software, Simon Howard, the Chocolate Doom
contributors and Cloudflare. It is licensed under GPL-2.0-or-later; see
[COPYING.md](COPYING.md). The corresponding upstream source, including build
scripts, is included in [doom-wasm-source.tar.gz](doom-wasm-source.tar.gz), pinned
to commit `65e0d3ae2ffa604155eebd96ed40da6567bd08f4`.

The browser binaries come from Cloudflare's published demo at
<https://silentspacemarine.com/>. `engine.js` wraps its JavaScript and WASM without
modifying them. The wrapper defers initialization and exposes the native startup
and audio functions. WASM and IWAD bytes are base64-encoded in lazy JavaScript
functions so both BYOND's local resource transport and HTTP asset hosting can
load them without binary fetch/CORS requirements. These files are separate from
the main TGUI bundle.

The frame loads only the server's fixed player asset. Its sandbox permits scripts
and the resource origin so that BYOND's `file:` assets can load the adjacent
engine script. Uploaded WADs are binary input to WASM, never HTML or JavaScript.

The shareware IWAD is copyright id Software and has its own license; it is **not**
GPL. See [SHAREWARE-LICENSE.txt](SHAREWARE-LICENSE.txt), including John Carmack's
clarification permitting redistribution of the shareware WAD. Commercial IWADs
are not included.

## Reproducing and checking

From the repository root run `node tools/doom/vendor.cjs` to reproduce the vendor
assets. `tools/doom/vendor-lock.json` pins SHA-256 hashes of the original inputs;
the script refuses changed upstream contents. Normal game builds use the checked
in assets and need no network download.

The WAD validation tests run through the existing TGUI Jest setup. For a real
Chromium engine check, install Playwright separately, set `DOOM_PLAYWRIGHT` to its
module path and run `node tools/doom/smoke.cjs`. This checks native startup, keyboard input,
saving, restoring a save into a fresh engine, and focus-loss pause. Set
`PLAYWRIGHT_BROWSERS_PATH` as needed for your Playwright installation.
