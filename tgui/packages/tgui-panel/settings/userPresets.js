import { APPEARANCE_KEYS, decodeAppearance, encodeAppearance, sanitizeAppearance } from './appearanceCode';
import { settingsReducer } from './reducer';

export const MAX_USER_PRESETS = 12;
export const MAX_PRESET_NAME = 32;
// Пресеты едут в серверном сохранении панели, а у него предел 16 КБ на всё.
export const PRESETS_MAX_BYTES = 6000;

const FULL = `Не больше ${MAX_USER_PRESETS} пресетов: удалите лишний.`;
const TOO_BIG = 'Место под пресеты кончилось: удалите старый пресет.';

const DEFAULTS = settingsReducer(undefined, { type: 'settings/presetDefaults' });

const isPlainObject = value => !!value && typeof value === 'object'
  && !Array.isArray(value);

const same = (a, b) => a === b || JSON.stringify(a) === JSON.stringify(b);

const utf8Length = text => encodeURIComponent(text)
  .replace(/%[0-9A-F]{2}/g, '_').length;

const fits = list => utf8Length(JSON.stringify(list)) <= PRESETS_MAX_BYTES;

export const cleanPresetName = name => (typeof name === 'string'
  ? name.replace(/\s+/g, ' ').trim().slice(0, MAX_PRESET_NAME) : '');

// Хранятся только отличия от умолчаний: снимок целиком в 12 копиях не влезает
// в серверное сохранение.
export const snapshotAppearance = settings => {
  const clean = isPlainObject(settings) ? sanitizeAppearance(settings) : {};
  const data = {};
  for (const key of APPEARANCE_KEYS) {
    if (clean[key] !== undefined && !same(clean[key], DEFAULTS[key])) {
      data[key] = clean[key];
    }
  }
  return data;
};

// Все ключи оформления: чего нет в пресете, то по умолчанию.
export const presetSettings = preset => {
  const data = isPlainObject(preset?.data)
    ? sanitizeAppearance(preset.data) : {};
  const settings = {};
  for (const key of APPEARANCE_KEYS) {
    settings[key] = data[key] !== undefined ? data[key] : DEFAULTS[key];
  }
  return settings;
};

export const presetCode = preset => encodeAppearance(presetSettings(preset));

// Сравнимый отпечаток оформления: совпадает у настроек и пресета с одним видом.
export const appearanceKey = settings => JSON.stringify(
  snapshotAppearance(settings));

export const matchesPreset = (settings, preset) => appearanceKey(settings)
  === appearanceKey(presetSettings(preset));

export const readPresets = settings => {
  const list = settings?.appearancePresets;
  if (!Array.isArray(list)) {
    return [];
  }
  const seen = new Set();
  const presets = [];
  for (const preset of list) {
    if (presets.length >= MAX_USER_PRESETS) {
      break;
    }
    if (!isPlainObject(preset) || !Number.isInteger(preset.id)
      || seen.has(preset.id) || typeof preset.name !== 'string'
      || !isPlainObject(preset.data)) {
      continue;
    }
    seen.add(preset.id);
    presets.push(preset);
  }
  return presets;
};

export const addPreset = (list, name, data) => {
  if (list.length >= MAX_USER_PRESETS) {
    return { error: FULL };
  }
  const id = list.reduce((max, preset) => Math.max(max, preset.id), 0) + 1;
  const preset = {
    id,
    name: cleanPresetName(name) || `Пресет ${list.length + 1}`,
    data,
  };
  const presets = [...list, preset];
  return fits(presets) ? { presets, preset } : { error: TOO_BIG };
};

export const addPresetFromCode = (list, code, name) => {
  const result = decodeAppearance(code);
  if (!result.ok) {
    return { error: result.error };
  }
  return addPreset(list, name, snapshotAppearance(result.settings));
};

export const renamePreset = (list, id, name) => {
  const clean = cleanPresetName(name);
  if (!clean) {
    return { presets: list };
  }
  return { presets: list.map(preset => (preset.id === id
    ? { ...preset, name: clean } : preset)) };
};

export const overwritePreset = (list, id, data) => {
  const presets = list.map(preset => (preset.id === id
    ? { ...preset, data } : preset));
  return fits(presets) ? { presets } : { error: TOO_BIG };
};

export const removePreset = (list, id) => ({
  presets: list.filter(preset => preset.id !== id),
});
