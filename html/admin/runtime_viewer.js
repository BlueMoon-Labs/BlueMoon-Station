(function () {
	'use strict';
	const PAGE_SIZE = 50;
	const EXPORT_PROFILES = {
		simple: { title: 'Простой список', description: 'Краткий список источников и накопленных счётчиков, без стеков.' },
		detailed: { title: 'Подробный разбор', description: 'Группировка по источникам, время появления и все сохранённые записи со стеками. Причина ошибки автоматически не определяется.' },
	};
	const sourceKey = (row) => JSON.stringify([row.file, row.line]);
	const searchable = (row) => `${row.file || ''}:${row.line || ''}\n${row.message || ''}\n${row.details || ''}`.toLowerCase();
	const isKind = (row, kind, grouped) => kind === 'all' || (kind === 'skipped'
		? row.skipped_count > 0
		: grouped ? row.logged_count > 0 : !row.skipped_count);

	function selectRows(snapshot, state) {
		const query = state.query.trim().toLowerCase();
		const matches = (row) => !query || searchable(row).includes(query);
		const entries = snapshot.entries.filter((row) => isKind(row, state.kind, false) && matches(row));
		const matchingSources = new Set(entries.map(sourceKey));
		const sources = snapshot.sources.filter((row) => isKind(row, state.kind, true)
			&& (matches(row) || matchingSources.has(sourceKey(row))));
		const rows = (state.mode === 'grouped' ? sources : entries).slice();
		const tick = (row) => row.last_tick ?? row.tick ?? 0;
		const count = (row) => (row.logged_count || 0) + (row.skipped_count || 0);
		const indexed = new Map(rows.map((row, index) => [row, index]));
		rows.sort((a, b) => {
			if (state.sort === 'file') {
				return String(a.file).localeCompare(String(b.file)) || (a.line || 0) - (b.line || 0) || tick(b) - tick(a);
			}
			if (state.sort === 'count' && count(a) !== count(b)) return count(b) - count(a);
			const order = state.sort === 'oldest' ? 1 : -1;
			return order * (tick(a) - tick(b) || indexed.get(a) - indexed.get(b));
		});
		return { rows, sources, entries };
	}

	function buildExport(snapshot, state, filtered) {
		const selected = filtered ? selectRows(snapshot, state) : snapshot;
		// Явный список полей не даёт административным href и токенам попасть в файл.
		const pick = (row, keys) => Object.fromEntries(keys.map((key) => [key, row[key]]));
		return {
			...pick(snapshot, ['format', 'version', 'round_id', 'commit', 'byond_version', 'created', 'scope', 'total_runtimes', 'total_skipped', 'cache_note']),
			selection: filtered ? { query: state.query, kind: state.kind } : { kind: 'all' },
			sources: selected.sources.map((row) => pick(row, ['file', 'line', 'message', 'first_seen', 'last_seen', 'last_tick', 'logged_count', 'skipped_count', 'cached_count'])),
			entries: selected.entries.map((row) => pick(row, ['time', 'tick', 'file', 'line', 'message', 'skipped_count', 'details'])),
		};
	}

	function exportText(data, profile = 'detailed') {
		if (!Object.prototype.hasOwnProperty.call(EXPORT_PROFILES, profile)) throw new Error('Unknown export profile');
		const lines = [
			`Рантаймы BlueMoon | раунд ${data.round_id ?? '—'} | ${data.created}`,
			`Вариант: ${EXPORT_PROFILES[profile].title} (TXT)`,
			`Коммит: ${data.commit || '—'}`,
			`BYOND: ${data.byond_version || '—'}`,
			`Всего ошибок: ${data.total_runtimes}; подавлено: ${data.total_skipped}`,
			`В выборке источников: ${data.sources.length}; сохранённых записей: ${data.entries.length}`,
			data.cache_note,
			`Область: ${data.scope === 'all' ? 'общий кэш' : data.scope === 'source' ? 'история источника' : 'отдельная запись'}. Тип записей: ${({ all: 'все', logged: 'со стеком', skipped: 'подавленные повторы' })[data.selection?.kind] || 'все'}. Поиск: ${data.selection?.query || 'не задан'}`,
			'Счётчики источников накопительные; число записей выборки не равно числу ошибок за раунд.',
		];
		const buckets = new Map();
		data.entries.forEach((entry) => {
			const key = sourceKey(entry);
			if (!buckets.has(key)) buckets.set(key, []);
			buckets.get(key).push(entry);
		});
		const sources = data.sources.slice().sort((a, b) => (b.logged_count + b.skipped_count) - (a.logged_count + a.skipped_count));
		lines.push('', profile === 'simple' ? 'СПИСОК ИСТОЧНИКОВ' : 'ПОДРОБНОСТИ ПО ИСТОЧНИКАМ');
		if (!sources.length) lines.push('В выборке нет источников ошибок.');
		sources.forEach((source, sourceIndex) => {
			const id = `R${sourceIndex + 1}`;
			const entries = buckets.get(sourceKey(source)) || [];
			lines.push('', `[${id}] ${source.file}:${source.line}`, `Последнее сообщение: ${source.message}`,
				`Записано за раунд: ${source.logged_count}; подавлено (завершённые отчёты): ${source.skipped_count}; в кэше источника: ${source.cached_count}`);
			if (profile === 'simple') return;
			lines.push(`Первое появление: ${source.first_seen}; последний отчёт: ${source.last_seen}`, `СОХРАНЁННЫЕ ЗАПИСИ В ВЫБОРКЕ: ${entries.length}`);
			if (!entries.length) lines.push('Записи вытеснены из данного кэша или не попали в выборку. Стек отсутствует.');
			if (profile === 'detailed') {
				entries.forEach((entry, index) => {
					lines.push('', `[${id}-E${index + 1}] [${entry.time}] ${entry.message}`,
						entry.skipped_count ? `Подавлено повторов: ${entry.skipped_count} (без стека)` : entry.details || 'Стек отсутствует.');
				});
				return;
			}
		});
		return lines.join('\n');
	}

	// Чистые функции доступны CI без запуска BYOND и без браузерных зависимостей.
	if (typeof module !== 'undefined' && module.exports) {
		module.exports = { selectRows, buildExport, exportText, EXPORT_PROFILES, PAGE_SIZE };
		return;
	}

	document.addEventListener('DOMContentLoaded', function () {
		const byId = (id) => document.getElementById(`runtime-${id}`);
		const status = (text) => { byId('status').textContent = text; };
		let snapshot;
		try {
			snapshot = JSON.parse(byId('data').textContent);
			if (!Array.isArray(snapshot.sources) || !Array.isArray(snapshot.entries)) throw new Error('schema');
		} catch (_) {
			byId('results').textContent = 'Не удалось прочитать снимок рантаймов. Обновите окно.';
			byId('export').disabled = true;
			return;
		}
		const storageKey = `runtime-viewer:${snapshot.round_id}:${snapshot.scope}:${snapshot.scope === 'all' ? '' : sourceKey(snapshot.sources[0] || {})}`;
		const state = { query: '', kind: 'all', sort: 'newest', mode: snapshot.scope === 'all' && !snapshot.linear ? 'grouped' : 'timeline', page: 0 };
		try {
			const saved = JSON.parse(sessionStorage.getItem(storageKey));
			if (saved) {
				if (typeof saved.query === 'string') state.query = saved.query;
				if (['all', 'logged', 'skipped'].includes(saved.kind)) state.kind = saved.kind;
				if (['newest', 'oldest', 'count', 'file'].includes(saved.sort)) state.sort = saved.sort;
				if (['grouped', 'timeline'].includes(saved.mode)) state.mode = saved.mode;
			}
		} catch (_) {}
		const number = (value) => Number(value || 0).toLocaleString('ru-RU');
		byId('total').textContent = number(snapshot.total_runtimes);
		byId('skipped').textContent = number(snapshot.total_skipped);
		byId('sources').textContent = number(snapshot.sources.length);
		byId('cached').textContent = number(snapshot.entries.length);
		byId('cache-note').textContent = snapshot.cache_note;
		const scopeLabel = snapshot.scope === 'all' ? 'Все источники' : snapshot.scope === 'source' ? 'Записи одного источника' : 'Отдельная запись';
		byId('context').textContent = `Раунд ${snapshot.round_id ?? '—'} · ${scopeLabel} · Снимок от ${snapshot.created}`;
		['search', 'kind', 'sort'].forEach((id) => { byId(id).value = state[id === 'search' ? 'query' : id]; });

		function element(tag, className, text) {
			const node = document.createElement(tag);
			if (className) node.className = className;
			if (text !== undefined) node.textContent = text;
			return node;
		}
		function link(label, href) {
			const node = element('a', '', label);
			// Все переходы остаются на существующем защищённом Topic-маршруте.
			if (typeof href === 'string' && href.startsWith('?_src_=')) node.setAttribute('href', href);
			return node;
		}
		function groupedRows(rows) {
			const wrap = element('div', 'runtime-table-wrap');
			const table = element('table');
			const heading = element('tr');
			['Файл / последнее сообщение', 'Записано', 'Подавлено¹', 'Последний отчёт', 'История'].forEach((label) => {
				const cell = element('th', '', label);
				cell.scope = 'col';
				heading.append(cell);
			});
			const head = element('thead');
			head.append(heading);
			table.append(head);
			const body = element('tbody');
			rows.forEach((row) => {
				const tr = element('tr');
				const source = element('td');
				source.append(element('div', 'runtime-file', `${row.file}:${row.line}`), element('div', 'runtime-message', row.message));
				const history = element('td');
				history.append(link(`Открыть (${number(row.cached_count)})`, row.href));
				tr.append(source, element('td', 'runtime-count', number(row.logged_count)), element('td', 'runtime-count runtime-skip', number(row.skipped_count)), element('td', 'runtime-time', row.last_seen), history);
				body.append(tr);
			});
			table.append(body);
			wrap.append(table);
			return wrap;
		}
		function timelineRows(rows) {
			const fragment = document.createDocumentFragment();
			rows.forEach((row) => {
				const card = element('details', 'runtime-entry');
				const heading = element('summary');
				heading.append(element('span', 'runtime-time', row.time), element('span', 'runtime-file', `${row.file}:${row.line}`), element('span', row.skipped_count ? 'runtime-skip' : '', row.skipped_count ? `Подавлено: ${number(row.skipped_count)}` : 'Стек'), element('span', 'runtime-message', row.message));
				card.append(heading);
				card.addEventListener('toggle', () => {
					if (!card.open || card.childElementCount > 1) return;
					const content = element('div', 'runtime-entry-body');
					const actions = element('div', 'runtime-entry-actions');
					(row.actions || []).forEach((action) => actions.append(link(action.label, action.href)));
					const copy = element('button', '', 'Экспорт записи…');
					copy.type = 'button';
					copy.addEventListener('click', () => {
						byId('export-scope').value = 'filtered';
						openExport(buildExport({ ...snapshot, scope: 'entry', entries: [row], sources: snapshot.sources.filter((source) => sourceKey(source) === sourceKey(row)) }, state, false));
					});
					actions.append(copy);
					content.append(actions, element('pre', '', row.skipped_count ? 'Повторы подавлены обработчиком ошибок; отдельные стеки не сохранялись.' : row.details || 'Стек отсутствует.'));
					card.append(content);
				});
				fragment.append(card);
				if (snapshot.scope === 'entry') card.open = true;
			});
			return fragment;
		}
		function render() {
			const selected = selectRows(snapshot, state);
			const pages = Math.max(1, Math.ceil(selected.rows.length / PAGE_SIZE));
			state.page = Math.max(0, Math.min(state.page, pages - 1));
			const rows = selected.rows.slice(state.page * PAGE_SIZE, (state.page + 1) * PAGE_SIZE);
			byId('results').replaceChildren(rows.length ? (state.mode === 'grouped' ? groupedRows(rows) : timelineRows(rows))
				: element('p', 'runtime-empty', snapshot.entries.length || snapshot.sources.length ? 'По выбранным условиям ничего не найдено.' : 'В кэше пока нет рантаймов.'));
			byId('result-count').textContent = state.mode === 'grouped' ? `Источников: ${number(selected.rows.length)} · ¹ по завершённым периодам подавления` : `Записей: ${number(selected.rows.length)} из ${number(snapshot.entries.length)}`;
			byId('page').textContent = `${state.page + 1} / ${pages}`;
			byId('prev').disabled = state.page === 0;
			byId('next').disabled = state.page === pages - 1;
			byId('grouped').setAttribute('aria-pressed', String(state.mode === 'grouped'));
			byId('timeline').setAttribute('aria-pressed', String(state.mode === 'timeline'));
			try { sessionStorage.setItem(storageKey, JSON.stringify(state)); } catch (_) {}
		}
		let searchTimer;
		byId('search').addEventListener('input', () => {
			clearTimeout(searchTimer);
			searchTimer = setTimeout(() => { state.query = byId('search').value; state.page = 0; render(); }, 150);
		});
		['kind', 'sort'].forEach((id) => byId(id).addEventListener('change', () => { state[id] = byId(id).value; state.page = 0; render(); }));
		['grouped', 'timeline'].forEach((mode) => byId(mode).addEventListener('click', () => { state.mode = mode; state.page = 0; render(); }));
		byId('prev').addEventListener('click', () => { state.page--; render(); });
		byId('next').addEventListener('click', () => { state.page++; render(); });
		byId('reset').addEventListener('click', () => {
			clearTimeout(searchTimer);
			Object.assign(state, { query: '', kind: 'all', sort: 'newest', page: 0 });
			byId('search').value = ''; byId('kind').value = 'all'; byId('sort').value = 'newest'; render();
		});

		let singleExport = null;
		const dialog = byId('export-dialog');
		function updateExport() {
			const data = singleExport || buildExport(snapshot, { ...state, query: byId('search').value }, byId('export-scope').value === 'filtered');
			const profile = byId('export-profile').value;
			byId('export-text').value = exportText(data, profile);
			byId('export-description').textContent = EXPORT_PROFILES[profile].description;
			byId('download-txt').setAttribute('href', `${snapshot.download_txt};viewruntime_export_mode=${profile}`);
			byId('export-count').textContent = `Источников: ${number(data.sources.length)} · Записей: ${number(data.entries.length)}. Счётчики сводки накопительные, не только для выбранных стеков.`;
			byId('copy-status').textContent = '';
		}
		function openExport(single) {
			singleExport = single || null;
			byId('export-scope').disabled = !!single;
			if (single) byId('export-scope').value = 'entry';
			else if (byId('export-scope').value === 'entry') byId('export-scope').value = 'filtered';
			updateExport();
			if (!dialog.open) dialog.showModal();
		}
		byId('export').addEventListener('click', () => openExport());
		byId('export-scope').addEventListener('change', updateExport);
		byId('export-profile').addEventListener('change', updateExport);
		byId('copy').addEventListener('click', async () => {
			const text = byId('export-text');
			text.focus(); text.select();
			try {
				if (navigator.clipboard?.writeText) await navigator.clipboard.writeText(text.value);
				else if (!document.execCommand('copy')) throw new Error('clipboard');
				byId('copy-status').textContent = 'Экспорт скопирован.';
			} catch (_) {
				text.focus(); text.select();
				byId('copy-status').textContent = 'Автоматическое копирование недоступно. Текст выделен — нажмите Ctrl+C.';
			}
		});
		byId('save').addEventListener('click', () => {
			try {
				const profile = byId('export-profile').value;
				const blob = new Blob([byId('export-text').value], { type: 'text/plain;charset=utf-8' });
				const url = URL.createObjectURL(blob);
				const anchor = element('a');
				try {
					anchor.href = url;
					anchor.download = `runtimes-round-${String(snapshot.round_id ?? 'unknown').replace(/[^a-z0-9_-]/gi, '_')}-${profile}.txt`;
					document.body.append(anchor); anchor.click();
				} finally {
					anchor.remove();
					setTimeout(() => URL.revokeObjectURL(url), 1000);
				}
				byId('copy-status').textContent = 'Запрошено скачивание. Если файл не появился, используйте копирование или ссылки BYOND ниже.';
			} catch (_) {
				byId('copy-status').textContent = 'Скачивание в WebView недоступно. Используйте копирование или ссылки BYOND ниже.';
			}
		});
		render();
		status('Поиск выполняется по сохранённым данным. «Обновить снимок» запрашивает новые данные с сервера.');
	});
})();
