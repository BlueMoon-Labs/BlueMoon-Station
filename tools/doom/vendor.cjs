// Reproduce the browser assets without requiring Emscripten on game servers.
// The upstream engine is unmodified; the wrapper defers startup until requested.
const { createHash } = require("node:crypto");
const fs = require("node:fs/promises");
const path = require("node:path");

const destination = path.resolve(__dirname, "../../html/doom");
const upstream = "https://silentspacemarine.com/";
const sourceCommit = "65e0d3ae2ffa604155eebd96ed40da6567bd08f4";

async function download(name) {
	const response = await fetch(
		name.startsWith("https://") ? name : `${upstream}${name}`,
	);
	if (!response.ok) {
		throw new Error(`${name}: HTTP ${response.status}`);
	}
	return Buffer.from(await response.arrayBuffer());
}

async function main() {
	const [javascript, wasm, wad, source, license, sharewareLicense] =
		await Promise.all([
			download("websockets-doom.js"),
			download("websockets-doom.wasm"),
			download("doom1.wad"),
			download(
				`https://codeload.github.com/cloudflare/doom-wasm/tar.gz/${sourceCommit}`,
			),
			download(
				`https://raw.githubusercontent.com/cloudflare/doom-wasm/${sourceCommit}/COPYING.md`,
			),
			download(
				"https://raw.githubusercontent.com/rpmfusion/doom-shareware/d26c086787fac23811bde7032e96dccb3906ae69/doom-shareware-wad-license.txt",
			),
		]);
	if (
		wasm.readUInt32LE(0) !== 0x6d736100 ||
		wad.toString("ascii", 0, 4) !== "IWAD"
	) {
		throw new Error("Invalid upstream WASM or IWAD");
	}
	const hashes = Object.fromEntries(
		[
			["websockets-doom.js", javascript],
			["websockets-doom.wasm", wasm],
			["doom1.wad", wad],
			["doom-wasm-source.tar.gz", source],
			["COPYING.md", license],
			["SHAREWARE-LICENSE.txt", sharewareLicense],
		].map(([name, bytes]) => [
			name,
			createHash("sha256").update(bytes).digest("hex"),
		]),
	);
	const lockPath = path.join(__dirname, "vendor-lock.json");
	try {
		const expected = JSON.parse(await fs.readFile(lockPath, "utf8"));
		if (
			Object.entries(expected).some(([name, hash]) => hashes[name] !== hash)
		) {
			throw new Error(
				"Upstream files changed; review them before updating vendor-lock.json.",
			);
		}
	} catch (error) {
		if (error.code !== "ENOENT") {
			throw error;
		}
	}
	await fs.writeFile(lockPath, `${JSON.stringify(hashes, null, 2)}\n`);
	const decode = (bytes) =>
		`Uint8Array.from(atob('${bytes.toString("base64")}'), c => c.charCodeAt(0))`;
	await fs.mkdir(destination, { recursive: true });
	await fs.writeFile(path.join(destination, "doom-wasm-source.tar.gz"), source);
	await fs.writeFile(path.join(destination, "COPYING.md"), license);
	await fs.writeFile(
		path.join(destination, "SHAREWARE-LICENSE.txt"),
		sharewareLicense,
	);
	await fs.writeFile(
		path.join(destination, "engine.js"),
		"// Chocolate Doom / Cloudflare doom-wasm. GPL-2.0-or-later; see README.md.\n" +
			"window.BlueMoonDoom = function(Module) {\n" +
			`Module.wasmBinary = ${decode(wasm)};\n` +
			javascript.toString("utf8") +
			"\nModule.callMain = callMain;\n" +
			"Module.doomAudio = function() { return Module.SDL2 && Module.SDL2.audioContext; };\n" +
			"return Module;\n};\n",
	);
	await fs.writeFile(
		path.join(destination, "shareware.js"),
		"// Original DOOM v1.9 shareware IWAD, unmodified. See README.md.\n" +
			`window.BlueMoonDoomShareware = function() { return ${decode(wad)}; };\n`,
	);
	console.log("DOOM browser assets generated and SHA-256 verified.");
}

main().catch((error) => {
	console.error(error);
	process.exitCode = 1;
});
