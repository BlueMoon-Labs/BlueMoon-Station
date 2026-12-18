/**
 * @file
 * Наборы подсветки и скрытие сообщений: форма настроек и перенос
 * старой единственной подсветки.
 */

export const HIGHLIGHT_SET_LIMIT = 10;
// Всё едет в серверном сохранении панели (предел 16 КБ вместе с пресетами
// и вкладками), кириллица в нём весит вдвое: потолки на длину текста.
export const HIGHLIGHT_TEXT_MAX = 120;
export const FILTER_TEXT_MAX = 250;
export const DEFAULT_HIGHLIGHT_COLOR = '#ffdd44';

export const FILTER_MODE_COLLAPSE = 'collapse';
export const FILTER_MODE_HIDE = 'hide';
export const FILTER_MODES = [FILTER_MODE_COLLAPSE, FILTER_MODE_HIDE];

// Ключи прежней единственной подсветки (настройки до version 8).
export const LEGACY_HIGHLIGHT_KEYS = ['highlightText', 'highlightColor',
  'highlightSoundEnabled', 'matchWord', 'matchCase'];

const HEX_COLOR = /^#[0-9a-fA-F]{6}$/;

export const clampText = (value, max) => (typeof value === 'string'
  ? value.slice(0, max) : '');

export const createHighlightSet = (id, patch = {}) => ({
  id,
  enabled: true,
  text: '',
  color: DEFAULT_HIGHLIGHT_COLOR,
  sound: false,
  speechOnly: false,
  messageOnly: false,
  matchWord: false,
  matchStart: false,
  matchEnd: false,
  matchCase: false,
  ...patch,
});

export const DEFAULT_HIGHLIGHT_SETS = [createHighlightSet(1)];

const sanitizeSet = (set, id) => createHighlightSet(id, {
  enabled: set.enabled !== false,
  text: clampText(set.text, HIGHLIGHT_TEXT_MAX),
  color: HEX_COLOR.test(set.color) ? set.color : DEFAULT_HIGHLIGHT_COLOR,
  sound: !!set.sound,
  speechOnly: !!set.speechOnly,
  messageOnly: !!set.messageOnly,
  matchWord: !!set.matchWord,
  matchStart: !!set.matchStart,
  matchEnd: !!set.matchEnd,
  matchCase: !!set.matchCase,
});

/** Битые записи выбрасывает, лишние сверх лимита отрезает, id делает уникальными. */
export const sanitizeHighlightSets = sets => {
  if (!Array.isArray(sets)) {
    return DEFAULT_HIGHLIGHT_SETS;
  }
  const used = new Set();
  const result = [];
  for (const set of sets) {
    if (!set || typeof set !== 'object') {
      continue;
    }
    let id = Number.isInteger(set.id) && set.id > 0 ? set.id : 1;
    while (used.has(id)) {
      id++;
    }
    used.add(id);
    result.push(sanitizeSet(set, id));
    if (result.length >= HIGHLIGHT_SET_LIMIT) {
      break;
    }
  }
  return result;
};

export const nextHighlightSetId = sets => sets.reduce(
  (max, set) => Math.max(max, set.id), 0) + 1;

/**
 * Приводит загруженные настройки к наборам. Старая подсветка становится
 * первым набором; загрузка без ключей подсветки (например, смена темы
 * сервером) наборы не трогает.
 */
export const migrateHighlightSettings = settings => {
  const result = { ...settings };
  const hasLegacy = LEGACY_HIGHLIGHT_KEYS.some(key => key in settings);
  if (Array.isArray(settings.highlightSets)) {
    const clean = sanitizeHighlightSets(settings.highlightSets);
    // Тот же массив, если чинить нечего: иначе чат перекрашивает историю.
    if (JSON.stringify(clean) !== JSON.stringify(settings.highlightSets)) {
      result.highlightSets = clean;
    }
  }
  else if (hasLegacy) {
    result.highlightSets = [sanitizeSet({
      text: settings.highlightText,
      color: settings.highlightColor,
      sound: settings.highlightSoundEnabled,
      matchWord: settings.matchWord,
      matchCase: settings.matchCase,
    }, 1)];
  }
  else if ('highlightSets' in settings) {
    result.highlightSets = DEFAULT_HIGHLIGHT_SETS;
  }
  for (const key of LEGACY_HIGHLIGHT_KEYS) {
    delete result[key];
  }
  if ('filterMode' in result && !FILTER_MODES.includes(result.filterMode)) {
    result.filterMode = FILTER_MODE_COLLAPSE;
  }
  for (const key of ['filterWords', 'filterNames']) {
    if (key in result) {
      result[key] = clampText(result[key], FILTER_TEXT_MAX);
    }
  }
  return result;
};
