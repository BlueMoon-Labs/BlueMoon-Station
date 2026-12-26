(function () {
  'use strict';

  const FADE_MS = 700;
  const MUSIC_VOLUME = 0.5;
  let screenMode = false;
  let disposed = false;
  let config;
  let pageTimer;
  let closeTimer;
  let musicTimer;
  let audio;
  let master;
  let nextNoteTime = 0;
  let noteIndex = 0;
  let musicEnabled = true;
  let closing = false;
  let transitioning = false;
  let pageIndex = 0;
  let pages = [];
  let started = false;
  let revealTimer;
  let reading = false;
  let playerStats = null;
  let roundCount = null;
  let statsPending = false;
  let statsTimer;
  let readySent = false;

  function element(tag, className, parent, text) {
    const node = document.createElement(tag);
    if (className) node.className = className;
    if (text !== undefined) node.textContent = text;
    if (parent) parent.appendChild(node);
    return node;
  }

  function sprite(name) {
    return config.sprites['bm_ny_' + name + '.png'];
  }

  function pluralRu(value, one, few, many) {
    const mod10 = value % 10;
    const mod100 = value % 100;
    if (mod10 === 1 && mod100 !== 11) return one;
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return few;
    return many;
  }

  function formatNumber(value) {
    return String(Math.max(0, Math.round(value))).replace(/\B(?=(\d{3})+(?!\d))/g, '\u00a0');
  }

  function formatDuration(value) {
    const totalMinutes = Math.max(0, Math.round(Number(value) || 0));
    const hours = Math.floor(totalMinutes / 60);
    const minutes = totalMinutes % 60;
    if (!hours) return formatNumber(minutes) + ' мин';
    if (!minutes) return formatNumber(hours) + ' ч';
    return formatNumber(hours) + ' ч ' + minutes + ' мин';
  }

  function parseRoundCount(value) {
    if (value === null || value === undefined || value === '') return null;
    const parsed = Number(value);
    return Number.isFinite(parsed) && parsed >= 0 ? parsed : null;
  }

  function roundCountText() {
    if (!Number.isFinite(roundCount) || roundCount <= 0) return '';
    return 'Вместе мы провели ' + formatNumber(roundCount) + ' ' + pluralRu(roundCount, 'смену', 'смены', 'смен') + '.';
  }

  function formatIntroText(raw) {
    if (typeof raw !== 'string' || !raw.includes('{rounds_text}')) return raw;
    const rounds = roundCountText();
    return raw.replace(' {rounds_text}', rounds ? ' ' + rounds : '').replace('{rounds_text}', rounds);
  }

  function renderStats() {
    const container = document.getElementById('bm-ny-stats');
    if (!container) return;
    container.textContent = '';
    if (statsPending) {
      element('p', 'bm-ny-stat-note', container, 'Считаем твои часы на сервере…');
      return;
    }
    if (!playerStats || playerStats.available !== true) {
      element('p', 'bm-ny-stat-note', container, 'Статистика наигранного времени сейчас недоступна.');
      return;
    }
    const living = Math.max(0, Math.round(Number(playerStats.living_minutes) || 0));
    const ghost = Math.max(0, Math.round(Number(playerStats.ghost_minutes) || 0));
    const total = Math.max(0, Math.round(Number(playerStats.total_minutes) || (living + ghost)));
    const summary = element('div', 'bm-ny-stat-total', container);
    element('span', 'bm-ny-stat-total-value', summary, formatDuration(total));
    element('span', 'bm-ny-stat-total-label', summary, 'наиграно на BlueMoon');
    const breakdown = element('div', 'bm-ny-stat-breakdown', container);
    element('span', '', breakdown, 'Живым персонажем: ' + formatDuration(living));
    element('span', '', breakdown, 'Призраком: ' + formatDuration(ghost));
    const rolesBlock = element('div', 'bm-ny-stat-roles', container);
    element('div', 'bm-ny-stat-heading', rolesBlock, 'Любимые роли');
    const roles = Array.isArray(playerStats.jobs) ? playerStats.jobs : [];
    let renderedRoles = 0;
    for (const role of roles) {
      if (!role || typeof role.title !== 'string') continue;
      const row = element('div', 'bm-ny-stat-role', rolesBlock);
      element('span', 'bm-ny-stat-role-name', row, role.title);
      element('span', 'bm-ny-stat-role-time', row, formatDuration(role.minutes));
      renderedRoles++;
    }
    if (!renderedRoles) {
      element('p', 'bm-ny-stat-note', rolesBlock, 'Пока ни одной роли — всё ещё впереди.');
    }
  }

  function refreshIntroContent() {
    if (!pages.length) return;
    const entry = pages[pageIndex];
    if (!entry || entry.kind !== 'intro') return;
    document.getElementById('bm-ny-text').textContent = formatIntroText(entry.data.text);
    const stats = document.getElementById('bm-ny-stats');
    stats.hidden = entry.data.stats !== true;
    if (entry.data.stats === true) renderStats();
  }

  function setNewYearStats(encoded) {
    let parsed = encoded;
    if (typeof encoded === 'string') {
      try {
        parsed = JSON.parse(encoded);
      } catch (_) {
        try {
          parsed = JSON.parse(decodeURIComponent(encoded));
        } catch (_) {
          parsed = null;
        }
      }
    }
    if (!parsed || typeof parsed !== 'object') return;
    clearTimeout(statsTimer);
    statsTimer = null;
    playerStats = parsed;
    statsPending = false;
    refreshIntroContent();
  }

  function setNewYearRounds(value) {
    const count = parseRoundCount(value);
    if (count === null) return;
    roundCount = count;
    refreshIntroContent();
  }

  function notifyReady() {
    if (readySent || disposed || !config) return;
    readySent = true;
    window.location.href = '?src=' + encodeURIComponent(config.src) + ';ready=1';
  }

  function garland(parent) {
    const ivy = element('div', 'bm-ny-ivy', parent);
    ivy.style.backgroundImage = 'url("' + sprite('ivy') + '")';
    const lights = element('div', 'bm-ny-fairylights', parent);
    lights.style.backgroundImage = 'url("' + sprite('garland') + '")';
  }

  function buildTree() {
    const tree = element('img', 'bm-ny-tree-sprite', document.getElementById('bm-ny-tree'));
    tree.src = sprite('tree');
    tree.alt = '';
    document.getElementById('bm-ny-bulb').src = sprite('bulb');
    document.getElementById('bm-ny-beam').src = sprite('beam');
    document.getElementById('bm-ny-tree-toy').src = sprite('toy');
  }

  function buildGifts() {
    const parent = document.getElementById('bm-ny-gifts');
    for (let i = 0; i < 15; i++) {
      const gift = element('img', 'bm-ny-gift', parent);
      gift.src = sprite('gift_' + (i % 5 + 1));
      gift.alt = '';
      gift.style.left = (i * 7 - 1) + '%';
      gift.style.width = gift.style.height = (64 + i % 3 * 32) + 'px';
      gift.style.bottom = (i % 3 * 0.9) + 'vh';
    }
  }

  function buildSnow() {
    const parent = document.getElementById('bm-ny-snow');
    for (let i = 0; i < 52; i++) {
      const flake = element('img', 'bm-ny-flake', parent);
      flake.src = sprite('snow');
      flake.alt = '';
      flake.style.left = ((i * 37) % 101) + '%';
      flake.style.width = flake.style.height = (6 + i % 3 * 3) + 'px';
      flake.style.opacity = (0.22 + (i % 6) / 10).toString();
      flake.style.animationDuration = (12 + i % 17) + 's';
      flake.style.animationDelay = (-i * 1.7) + 's';
      flake.style.setProperty('--drift', ((i % 2 ? -1 : 1) * (20 + i % 60)) + 'px');
    }
  }

  // Небольшая оригинальная мелодия колокольчиков, без сторонних записей и сетевых запросов.
  const melody = [
    [76, 1], [79, 1], [83, 2], [81, 1], [79, 1], [74, 2],
    [76, 1], [72, 1], [74, 2], [79, 2], [0, 2],
    [76, 1], [79, 1], [84, 2], [83, 1], [79, 1], [81, 2],
    [77, 1], [74, 1], [76, 2], [72, 2], [0, 3],
  ];

  function scheduleMusic() {
    if (!audio || audio.state !== 'running') return;
    if (nextNoteTime < audio.currentTime) nextNoteTime = audio.currentTime + 0.08;
    while (nextNoteTime < audio.currentTime + 4) {
      const note = melody[noteIndex++ % melody.length];
      const duration = note[1] * 0.48;
      if (note[0]) {
        const frequency = 440 * Math.pow(2, (note[0] - 69) / 12);
        [1, 2.002].forEach((harmonic, index) => {
          const oscillator = audio.createOscillator();
          const gain = audio.createGain();
          oscillator.type = 'sine';
          oscillator.frequency.value = frequency * harmonic;
          gain.gain.setValueAtTime(0, nextNoteTime);
          gain.gain.linearRampToValueAtTime(index ? 0.055 : 0.22, nextNoteTime + 0.012);
          gain.gain.exponentialRampToValueAtTime(0.0001, nextNoteTime + 1.9);
          oscillator.connect(gain);
          gain.connect(master);
          oscillator.start(nextNoteTime);
          oscillator.stop(nextNoteTime + 2);
          oscillator.onended = () => { oscillator.disconnect(); gain.disconnect(); };
        });
      }
      nextNoteTime += duration;
    }
  }

  function isMusicActive() {
    return !!audio && audio.state === 'running' && screenMode && started && !closing && !document.hidden && musicEnabled;
  }

  function applyMusic() {
    const wanted = screenMode && started && !disposed && !closing && !document.hidden && musicEnabled;
    if (!wanted) {
      clearInterval(musicTimer);
      musicTimer = null;
      if (audio) {
        const oldAudio = audio;
        audio = null;
        oldAudio.close().catch(() => {});
      }
      return;
    }
    if (!audio) {
      const AudioContext = window.AudioContext || window.webkitAudioContext;
      if (!AudioContext) return;
      try {
        audio = new AudioContext();
        master = audio.createGain();
        master.connect(audio.destination);
        nextNoteTime = audio.currentTime + 0.08;
        noteIndex = 0;
      } catch (_) { audio = null; return; }
    }
    const currentAudio = audio;
    master.gain.setTargetAtTime(MUSIC_VOLUME, audio.currentTime, 0.15);
    // Браузер может потребовать первый клик для звука; не выдаём блокировку за воспроизведение.
    currentAudio.resume().then(() => {
      if (audio !== currentAudio || disposed || closing) return;
      scheduleMusic();
      if (!musicTimer) musicTimer = setInterval(scheduleMusic, 1500);
    }).catch(() => {});
  }

  function showPage() {
    const entry = pages[pageIndex];
    const page = entry.data;
    const greeting = entry.kind === 'greeting';
    const copy = document.querySelector('.bm-ny-copy');
    const scene = document.getElementById('bm-ny-admin-scene');
    copy.hidden = !reading || greeting;
    scene.hidden = !reading || !greeting;
    document.body.classList.toggle('bm-ny-admin-mode', greeting);
    if (greeting) {
      const item = document.getElementById('bm-ny-item');
      item.src = page.image;
      item.alt = 'Предмет, от лица которого звучит поздравление';
      document.getElementById('bm-ny-admin').textContent = page.admin;
      document.getElementById('bm-ny-greeting-text').textContent = page.text;
      scene.dataset.style = ['postcard', 'broadcast', 'starlight'].includes(page.style) ? page.style : 'postcard';
      scene.scrollTop = 0;
      return;
    }
    document.getElementById('bm-ny-item').removeAttribute('src');
    document.getElementById('bm-ny-title').textContent = page.title || 'С Новым годом!';
    document.getElementById('bm-ny-text').textContent = formatIntroText(page.text);
    const stats = document.getElementById('bm-ny-stats');
    stats.hidden = page.stats !== true;
    if (page.stats === true) renderStats();
    const last = pageIndex === pages.length - 1;
    document.getElementById('bm-ny-card').setAttribute('aria-label', last ? 'Закрыть заставку' : 'Следующее поздравление');
    document.getElementById('bm-ny-page').textContent = last ? 'С НОВЫМ ГОДОМ' : (pageIndex + 1) + ' / ' + config.content.intro.length;
    copy.querySelector('.bm-ny-hint').textContent = last ? 'Спасибо, что встречаете этот год с нами · нажмите, чтобы вернуться' : 'Нажмите на текст · Enter / пробел';
    copy.scrollTop = 0;
  }

  function activeCard() {
    return document.getElementById(pages[pageIndex].kind === 'greeting' ? 'bm-ny-greeting' : 'bm-ny-card');
  }

  function advance() {
    if (!reading || closing || transitioning) return;
    if (pageIndex === pages.length - 1) { closeScreen(); return; }
    transitioning = true;
    const card = activeCard();
    card.classList.add('bm-ny-card-out');
    pageTimer = setTimeout(() => {
      pageIndex++;
      showPage();
      card.classList.remove('bm-ny-card-out');
      activeCard().focus({ preventScroll: true });
      transitioning = false;
    }, 240);
  }

  function closeScreen() {
    if (closing || disposed) return;
    closing = true;
    clearTimeout(pageTimer);
    clearTimeout(revealTimer);
    clearInterval(musicTimer);
    document.body.classList.add('bm-ny-leaving');
    if (audio) master.gain.setTargetAtTime(0, audio.currentTime, 0.15);
    closeTimer = setTimeout(() => {
      dispose();
      window.location.href = '?src=' + encodeURIComponent(config.src) + ';close=1';
    }, FADE_MS);
  }

  function initScreen() {
    screenMode = true;
    const greetings = config.content.greetings;
    const demos = config.preview && !greetings.length;
    playerStats = config.stats || null;
    roundCount = parseRoundCount(config.round_count);
    statsPending = !(playerStats && playerStats.available === true);
    pages = config.content.intro.map(data => ({ kind: 'intro', data }));
    pages.push(...(demos ? config.content.preview_greetings || [] : greetings).map(data => ({ kind: 'greeting', data })));
    pages.push({ kind: 'closing', data: config.content.closing });
    buildTree();
    buildSnow();
    buildGifts();
    garland(document.getElementById('bm-ny-garland'));
    for (const id of ['bm-ny-card', 'bm-ny-greeting']) {
      const card = document.getElementById(id);
      card.addEventListener('click', advance);
      card.addEventListener('keydown', (event) => {
        if (event.key === 'Enter' || event.key === ' ') {
          event.preventDefault();
          if (!event.repeat) advance();
        }
      });
    }
    document.getElementById('bm-ny-skip').addEventListener('click', (event) => { event.preventDefault(); closeScreen(); });
    document.addEventListener('keydown', (event) => { if (event.key === 'Escape') closeScreen(); });
    showPage();
    document.getElementById('bm-ny-start').addEventListener('click', () => {
      if (started || closing) return;
      started = true;
      document.getElementById('bm-ny-start').disabled = true;
      document.body.classList.add('bm-ny-started');
      applyMusic();
      revealTimer = setTimeout(() => {
        document.getElementById('bm-ny-start-gate').hidden = true;
        reading = true;
        showPage();
        document.body.classList.add('bm-ny-reading');
        activeCard().focus({ preventScroll: true });
      }, 1800);
    });
    requestAnimationFrame(() => document.body.classList.add('bm-ny-entered'));
    document.getElementById('bm-ny-start').focus();
    if (statsPending) {
      statsTimer = setTimeout(() => {
        statsPending = false;
        statsTimer = null;
        refreshIntroContent();
      }, 8000);
    }
    notifyReady();
  }

  function dispose() {
    if (disposed) return;
    disposed = true;
    clearInterval(musicTimer);
    clearTimeout(pageTimer);
    clearTimeout(closeTimer);
    clearTimeout(revealTimer);
    clearTimeout(statsTimer);
    document.removeEventListener('visibilitychange', applyMusic);
    if (audio) { audio.close().catch(() => {}); audio = null; }
  }

  function init() {
    const data = document.getElementById('bm-new-year-screen-data');
    if (!data) return;
    config = JSON.parse(data.textContent);
    musicEnabled = !!config.music_allowed;
    initScreen();
  }

  window.BMNewYear = { isMusicActive };
  window.bm_set_new_year_stats = setNewYearStats;
  window.bm_set_new_year_rounds = setNewYearRounds;
  document.addEventListener('visibilitychange', applyMusic);
  window.addEventListener('pagehide', dispose);
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init, { once: true });
  else init();
})();
