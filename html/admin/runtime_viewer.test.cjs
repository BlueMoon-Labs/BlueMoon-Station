const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { createRequire } = require('node:module');
const path = require('node:path');
const { test } = require('node:test');
const { JSDOM } = createRequire(path.resolve(__dirname, '../../tgui/package.json'))('jsdom');
const { selectRows, buildExport, exportText, EXPORT_PROFILES, PAGE_SIZE } = require('./runtime_viewer.js');

const state = { query: '', kind: 'all', sort: 'newest', mode: 'grouped' };
const token = 'SYNTHETIC_TOKEN_NOT_A_SECRET';
const href = `?_src_=holder;admin_token=${token};viewruntime=source`;

function fixture() {
	return {
		format: 'bluemoon-runtimes', version: 1, scope: 'all', round_id: 42,
		commit: 'fixture-commit', created: '2026-12-20 12:00:00', total_runtimes: 12, total_skipped: 9,
		byond_version: '516.1689',
		cache_note: 'Ограниченный кэш. Счётчики накопительные.',
		download_txt: `${href};viewruntime_export=txt`,
		sources: [
			{ file: 'code/a.dm', line: 7, message: 'Cannot read null.name', first_seen: '23:59:58', last_seen: '00:00:01', last_tick: 110, logged_count: 2, skipped_count: 9, cached_count: 3, href },
			{ file: 'code/b.dm', line: 2, message: 'Другая ошибка', first_seen: '23:59:59', last_seen: '23:59:59', last_tick: 100, logged_count: 1, skipped_count: 0, cached_count: 1, href },
		],
		entries: [
			{ file: 'code/a.dm', line: 7, message: 'Первое сообщение', time: '23:59:58', tick: 90, skipped_count: 0, details: '  proc name: Обновить (/datum/update)\n  аргумент: <img src=x onerror=alert(1)>\n  path: "a&b"', actions: [{ label: 'Панель игрока', href }] },
			{ file: 'code/b.dm', line: 2, message: 'Другая ошибка', time: '23:59:59', tick: 100, skipped_count: 0, details: '  Вложенный вызов', actions: [] },
			{ file: 'code/a.dm', line: 7, message: 'Cannot read null.name', time: '00:00:00', tick: 105, skipped_count: 0, details: '  proc name: Life (/mob/Life)', actions: [{ label: 'Источник', href }] },
			{ file: 'code/a.dm', line: 7, message: 'Cannot read null.name', time: '00:00:01', tick: 110, skipped_count: 9, details: '', actions: [{ label: 'Источник', href }] },
		],
	};
}

async function browser(snapshot = fixture(), saved) {
	const layout = readFileSync(path.join(__dirname, 'runtime_viewer.html'), 'utf8');
	const script = readFileSync(path.join(__dirname, 'runtime_viewer.js'), 'utf8');
	const dom = new JSDOM(`<main class="runtime-viewer">${layout}<div id="runtime-data" hidden></div></main>`, { runScripts: 'outside-only', url: 'https://runtime-viewer.invalid/' });
	const { window } = dom;
	window.document.getElementById('runtime-data').textContent = JSON.stringify(snapshot);
	if (saved) window.sessionStorage.setItem(`runtime-viewer:${snapshot.round_id}:all:`, saved);
	window.HTMLDialogElement.prototype.showModal = function () { this.open = true; };
	window.eval(script);
	await new Promise((resolve) => window.document.addEventListener('DOMContentLoaded', resolve, { once: true }));
	return { dom, window, document: window.document, get: (id) => window.document.getElementById(`runtime-${id}`) };
}

test('empty cache produces empty rows and a usable export', () => {
	const snapshot = { ...fixture(), entries: [], sources: [] };
	assert.deepEqual(selectRows(snapshot, state), { rows: [], entries: [], sources: [] });
	const data = buildExport(snapshot, state, true);
	assert.equal(data.entries.length, 0);
	for (const profile of Object.keys(EXPORT_PROFILES)) assert.match(exportText(data, profile), /В выборке нет источников/);
});

test('search finds older messages and full Unicode stacks, without changing the source', () => {
	const snapshot = fixture();
	const original = structuredClone(snapshot);
	for (const query of ['ПЕРВОЕ СООБЩЕНИЕ', 'оБнОвИтЬ', 'onerror=alert(1)', '"a&b"']) {
		const selected = selectRows(snapshot, { ...state, query });
		assert.equal(selected.sources.length, 1);
		assert.equal(selected.entries.length, 1);
		assert.equal(selected.sources[0].line, 7);
	}
	assert.deepEqual(snapshot, original);
});

test('logged and skipped filters keep reports distinct from individual stacks', () => {
	assert.equal(selectRows(fixture(), { ...state, kind: 'logged' }).entries.length, 3);
	const skipped = selectRows(fixture(), { ...state, kind: 'skipped', query: 'NULL' });
	assert.equal(skipped.sources.length, 1);
	assert.equal(skipped.entries.length, 1);
	assert.equal(skipped.entries[0].skipped_count, 9);
});

test('source summaries remain searchable when their events left the global cache', () => {
	const snapshot = fixture();
	snapshot.entries = [];
	assert.equal(selectRows(snapshot, { ...state, query: 'null' }).sources.length, 1);
	assert.equal(selectRows(snapshot, { ...state, kind: 'skipped' }).sources.length, 1);
	assert.equal(selectRows(snapshot, { ...state, query: 'missing' }).sources.length, 0);
});

test('sorting uses monotonic ticks across midnight and resolves equal ticks by event order', () => {
	const snapshot = fixture();
	snapshot.entries[3].tick = snapshot.entries[2].tick;
	const newest = selectRows(snapshot, { ...state, mode: 'timeline' }).rows;
	assert.equal(newest[0].time, '00:00:01');
	assert.equal(newest[1].time, '00:00:00');
	assert.equal(selectRows(snapshot, { ...state, mode: 'timeline', sort: 'oldest' }).rows[0].time, '23:59:58');
	assert.equal(selectRows(snapshot, { ...state, sort: 'count' }).rows[0].logged_count, 2);
	assert.equal(selectRows(snapshot, { ...state, sort: 'file' }).rows[0].file, 'code/a.dm');
});

test('file sort compares line numbers numerically', () => {
	const snapshot = fixture();
	snapshot.sources = [10, 2, 100].map((line) => ({ ...snapshot.sources[0], line }));
	assert.deepEqual(selectRows(snapshot, { ...state, sort: 'file' }).rows.map((row) => row.line), [2, 10, 100]);
});

test('all TXT profiles strip UI tokens and links while preserving counts', () => {
	const snapshot = fixture();
	for (const filtered of [true, false]) {
		const data = buildExport(snapshot, state, filtered);
		assert.equal(data.total_skipped, 9);
		assert.equal(data.sources[0].logged_count, 2);
		assert.equal(data.entries[0].details, snapshot.entries[0].details);
		assert.doesNotMatch(JSON.stringify(data), /SYNTHETIC_TOKEN|href|actions|download_txt|admin_token/);
		for (const profile of Object.keys(EXPORT_PROFILES)) {
			const text = exportText(data, profile);
			assert.doesNotMatch(text, /SYNTHETIC_TOKEN|admin_token/);
			assert.match(text, /подавлено: 9/);
			assert.match(text, /\(TXT\)/);
		}
	}
});

test('simple export omits stacks while detailed export preserves every event', () => {
	const data = buildExport(fixture(), state, false);
	const simple = exportText(data, 'simple');
	assert.match(simple, /code\/a.dm:7/);
	assert.match(simple, /Записано за раунд: 2/);
	assert.doesNotMatch(simple, /proc name:|аргумент:|\[R1-E/);
	const detailed = exportText(data, 'detailed');
	assert.equal((detailed.match(/\[R\d+-E\d+\]/g) || []).length, 4);
	assert.match(detailed, /Подавлено повторов: 9 \(без стека\)/);
	assert.ok(detailed.includes(data.entries[0].details));
});

test('reports rank sources by accumulated counts without mutating the snapshot', () => {
	const snapshot = fixture();
	snapshot.sources[1].skipped_count = 100;
	const original = structuredClone(snapshot);
	for (const profile of Object.keys(EXPORT_PROFILES)) {
		assert.match(exportText(buildExport(snapshot, state, false), profile), /\[R1\] code\/b.dm:2/);
	}
	assert.deepEqual(snapshot, original);
	assert.throws(() => exportText(buildExport(snapshot, state, false), 'json'), /Unknown export profile/);
});

test('filtered export includes the entire matching set rather than just a page', () => {
	const snapshot = fixture();
	snapshot.entries = Array.from({ length: PAGE_SIZE * 3 + 1 }, (_, tick) => ({ ...snapshot.entries[0], tick }));
	const data = buildExport(snapshot, { ...state, query: 'Обновить', page: 2 }, true);
	assert.equal(data.entries.length, PAGE_SIZE * 3 + 1);
	assert.equal(data.sources.length, 1);
	assert.equal(buildExport(snapshot, { ...state, query: 'not found' }, true).entries.length, 0);
	assert.equal(buildExport(snapshot, { ...state, query: 'not found' }, false).entries.length, snapshot.entries.length);
});

test('DOM renders grouped rows and literal diagnostic text without executing HTML', async (t) => {
	const snapshot = fixture();
	snapshot.sources[0].message = '</div><script>window.injected = true</script>';
	const ui = await browser(snapshot);
	t.after(() => ui.dom.window.close());
	assert.equal(ui.get('results').querySelectorAll('tbody tr').length, 2);
	assert.match(ui.get('results').textContent, /<script>/);
	assert.equal(ui.document.querySelectorAll('script').length, 0);
	assert.equal(ui.window.injected, undefined);
	assert.equal(ui.get('results').querySelector('a').getAttribute('href'), href);
	ui.get('timeline').click();
	const cards = ui.get('results').querySelectorAll('details');
	assert.equal(cards.length, 4);
	assert.equal(cards[3].querySelector('pre'), null);
	cards[3].open = true;
	cards[3].dispatchEvent(new ui.window.Event('toggle'));
	assert.match(cards[3].querySelector('pre').textContent, /<img src=x onerror=alert\(1\)>/);
	assert.equal(ui.document.querySelectorAll('img').length, 0);
});

test('DOM paginates large caches, exports all pages and supports manual clipboard fallback', async (t) => {
	const snapshot = fixture();
	snapshot.entries = Array.from({ length: 123 }, (_, tick) => ({ ...snapshot.entries[0], tick }));
	const ui = await browser(snapshot);
	t.after(() => ui.dom.window.close());
	ui.get('timeline').click();
	assert.equal(ui.get('results').querySelectorAll('details').length, PAGE_SIZE);
	ui.get('next').click(); ui.get('next').click();
	assert.equal(ui.get('results').querySelectorAll('details').length, 23);
	assert.equal(ui.get('next').disabled, true);
	ui.get('export').click();
	assert.equal(ui.get('export-dialog').open, true);
	assert.match(ui.get('export-text').value, /сохранённых записей: 123/);
	assert.equal((ui.get('export-text').value.match(/\[R\d+-E\d+\]/g) || []).length, 123);
	assert.doesNotMatch(ui.get('export-text').value, /SYNTHETIC_TOKEN/);
	assert.match(ui.get('download-txt').getAttribute('href'), /viewruntime_export=txt;viewruntime_export_mode=detailed/);
	ui.document.execCommand = () => false;
	Object.defineProperty(ui.window.navigator, 'clipboard', { value: undefined, configurable: true });
	ui.get('copy').click();
	assert.match(ui.get('copy-status').textContent, /Ctrl\+C/);
	assert.equal(ui.get('export-text').selectionEnd, ui.get('export-text').value.length);
	ui.get('save').click();
	assert.match(ui.get('copy-status').textContent, /Используйте копирование или ссылки BYOND/);
});

test('DOM offers exactly two TXT profiles and matches native download mode to the preview', async (t) => {
	const ui = await browser();
	t.after(() => ui.dom.window.close());
	ui.get('export').click();
	assert.equal(ui.get('export-profile').options.length, 2);
	for (const [profile, config] of Object.entries(EXPORT_PROFILES)) {
		ui.get('export-profile').value = profile;
		ui.get('export-profile').dispatchEvent(new ui.window.Event('change'));
		assert.ok(ui.get('export-text').value.includes(`Вариант: ${config.title} (TXT)`));
		assert.equal(ui.get('export-description').textContent, config.description);
		assert.ok(ui.get('download-txt').getAttribute('href').endsWith(`viewruntime_export_mode=${profile}`));
	}
});

test('browser downloads use TXT filename and MIME type for every profile', async (t) => {
	const ui = await browser();
	t.after(() => ui.dom.window.close());
	let blob;
	let filename;
	ui.window.Blob = Blob;
	ui.window.URL.createObjectURL = (value) => { blob = value; return 'blob:fixture'; };
	ui.window.URL.revokeObjectURL = () => {};
	ui.window.HTMLAnchorElement.prototype.click = function () { filename = this.download; };
	ui.get('export').click();
	for (const profile of Object.keys(EXPORT_PROFILES)) {
		ui.get('export-profile').value = profile;
		ui.get('export-profile').dispatchEvent(new ui.window.Event('change'));
		ui.get('save').click();
		assert.equal(filename, `runtimes-round-42-${profile}.txt`);
		assert.equal(blob.type, 'text/plain;charset=utf-8');
		assert.equal(await blob.text(), ui.get('export-text').value);
	}
});

test('DOM survives corrupt preferences and displays empty results', async (t) => {
	const ui = await browser({ ...fixture(), entries: [], sources: [] }, '{broken');
	t.after(() => ui.dom.window.close());
	assert.match(ui.get('results').textContent, /пока нет рантаймов/);
	assert.equal(ui.get('prev').disabled, true);
	assert.equal(ui.get('next').disabled, true);
	ui.get('export').click();
	assert.match(ui.get('export-count').textContent, /Записей: 0/);
});

test('single-entry scope opens the stack and exports exactly that entry', async (t) => {
	const snapshot = fixture();
	snapshot.scope = 'entry'; snapshot.entries = [snapshot.entries[0]];
	const ui = await browser(snapshot);
	t.after(() => ui.dom.window.close());
	const card = ui.get('results').querySelector('details');
	assert.equal(card.open, true);
	card.dispatchEvent(new ui.window.Event('toggle'));
	card.querySelector('button').click();
	assert.equal(ui.get('export-scope').disabled, true);
	assert.equal(ui.get('export-scope').value, 'entry');
	assert.match(ui.get('export-text').value, /сохранённых записей: 1/);
	assert.match(ui.get('export-text').value, /Область: отдельная запись/);
	assert.ok(ui.get('export-text').value.includes(snapshot.entries[0].details));
});
