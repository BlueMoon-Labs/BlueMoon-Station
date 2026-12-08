// Run with DOOM_PLAYWRIGHT pointing to an installed playwright module.
const assert = require("node:assert/strict");
const fs = require("node:fs/promises");
const http = require("node:http");
const path = require("node:path");
const { pathToFileURL } = require("node:url");
const { chromium } = require(process.env.DOOM_PLAYWRIGHT || "playwright");

const directory = path.resolve(__dirname, "../../html/doom");
const localHarness = process.env.DOOM_LOCAL_HARNESS;
const harness = `<!doctype html><html><body>
  <button id="outside">Outside game</button>
  <iframe title="DOOM" sandbox="allow-scripts allow-same-origin" allow="autoplay"
    src="${localHarness ? pathToFileURL(path.join(directory, "player.html")).href : "/player.html"}" style="width:640px;height:480px"></iframe>
  <script>
    window.messages = [];
    window.saved = [];
    window.addEventListener('message', async (event) => {
      if (event.source !== document.querySelector('iframe').contentWindow) return;
      messages.push(event.data);
      if (event.data.doom === 'save') saved.push(event.data);
      if (event.data.doom === 'ready') {
        event.source.postMessage({doom:'start', filename: 'doom1.wad',
          engine: ${localHarness ? JSON.stringify(pathToFileURL(path.join(directory, "engine.js")).href) : "location.origin + '/engine.js'"},
          shareware: ${localHarness ? JSON.stringify(pathToFileURL(path.join(directory, "shareware.js")).href) : "location.origin + '/shareware.js'"},
          saves: window.restore || []}, '*');
      }
    });
  </script></body></html>`;

async function main() {
	const server = http.createServer(async (request, response) => {
		try {
			const name = request.url.split("?")[0];
			if (name === "/") {
				response.setHeader("Content-Type", "text/html");
				response.end(harness);
				return;
			}
			if (!["/player.html", "/engine.js", "/shareware.js"].includes(name)) {
				response.writeHead(404).end();
				return;
			}
			response.setHeader(
				"Content-Type",
				name.endsWith(".js")
					? "text/javascript"
					: name.endsWith(".html")
						? "text/html"
						: "application/octet-stream",
			);
			response.end(await fs.readFile(path.join(directory, name.slice(1))));
		} catch (error) {
			response.writeHead(500).end(error.message);
		}
	});
	await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
	let browser;
	let page;
	try {
		browser = await chromium.launch({
			args: ["--use-angle=swiftshader", "--enable-unsafe-swiftshader"],
		});
		page = await browser.newPage();
		page.on("pageerror", (error) => console.error("Browser:", error.message));
		page.on("console", (message) => {
			if (message.type() === "error") console.error("Console:", message.text());
		});
		page.on("requestfailed", (request) =>
			console.error("Request:", request.url(), request.failure()),
		);
		await page.exposeFunction("reportDoom", (message) =>
			console.log("Engine:", message),
		);
		await page.addInitScript(() =>
			window.addEventListener("message", (event) => {
				if (event.data && event.data.doom !== "start")
					window.reportDoom({ ...event.data, bytes: event.data.bytes?.length });
			}),
		);
		if (localHarness) await fs.writeFile(localHarness, harness);
		await page.goto(
			localHarness
				? pathToFileURL(localHarness).href
				: `http://127.0.0.1:${server.address().port}`,
		);
		await page.waitForFunction(
			() =>
				window.messages.some((message) =>
					["running", "error"].includes(message.doom),
				),
			null,
			{ timeout: 20000 },
		);
		const messages = await page.evaluate(() => window.messages);
		assert.ok(
			messages.some((message) => message.doom === "running"),
			JSON.stringify(messages),
		);
		const game = page.frameLocator("iframe").locator("canvas");
		await game.click();
		await game.press("Escape", { delay: 150 });
		await game.press("Enter", { delay: 150 });
		await game.press("Enter", { delay: 150 });
		await game.press("Enter", { delay: 150 });
		await game.press("Enter", { delay: 150 });
		await page.waitForTimeout(1500);
		await game.press("w", { delay: 200 });
		await game.press("F2", { delay: 150 });
		await game.press("Enter", { delay: 150 });
		await game.pressSequentially("SMOKE", { delay: 100 });
		await game.press("Enter", { delay: 150 });
		await page.waitForFunction(() => window.saved.length > 0, null, {
			timeout: 10000,
		});
		const save = await page.evaluate(() => ({
			name: saved[0].name,
			size: saved[0].bytes.length,
			description: new TextDecoder()
				.decode(saved[0].bytes.slice(0, 24))
				.replace(/\0.*$/, ""),
		}));
		assert.equal(save.name, "doomsav0.dsg");
		assert.equal(save.description, "SMOKE");
		assert.ok(save.size > 1000);
		await page.locator("#outside").click();
		await page.waitForFunction(() =>
			messages.some((message) => message.doom === "paused" && message.value),
		);
		// Restore the save into a fresh engine, as when reopening the installed app.
		await page.evaluate(() => {
			window.restore = saved.map(({ name, bytes }) => ({ name, bytes }));
			window.messages = [];
			const old = document.querySelector("iframe");
			const fresh = old.cloneNode();
			old.replaceWith(fresh);
		});
		await page.waitForFunction(
			() =>
				messages.some((message) => ["running", "error"].includes(message.doom)),
			null,
			{ timeout: 20000 },
		);
		assert.ok(
			(await page.evaluate(() => messages)).some(
				(message) => message.doom === "running",
			),
		);
		await page.frameLocator("iframe").locator("canvas").click();
		const restored = page.frameLocator("iframe").locator("canvas");
		await restored.press("Escape", { delay: 150 });
		await restored.press("F3", { delay: 150 });
		await restored.press("Enter", { delay: 150 });
		await page.waitForTimeout(1500);
		await restored.press("F2", { delay: 150 });
		await restored.press("Enter", { delay: 150 });
		await restored.press("Enter", { delay: 150 });
		await page.waitForFunction(() => saved.length > 1);
		await page.locator("#outside").click();
		await page.waitForFunction(() =>
			messages.some((message) => message.doom === "paused" && message.value),
		);
		console.log(
			`DOOM shareware: engine startup, keyboard input, native save, restore, and blur pause passed (${save.size} save bytes).`,
		);
	} catch (error) {
		if (process.env.DOOM_SCREENSHOT && page)
			await page.screenshot({ path: process.env.DOOM_SCREENSHOT });
		throw error;
	} finally {
		try {
			if (browser) await browser.close();
		} finally {
			await new Promise((resolve) => server.close(() => resolve()));
		}
	}
}

main().catch((error) => {
	console.error(error);
	process.exitCode = 1;
});
