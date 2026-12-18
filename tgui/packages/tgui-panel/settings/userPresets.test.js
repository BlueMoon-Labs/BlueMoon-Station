import { updateSettings } from './actions';
import { APPEARANCE_KEYS, decodeAppearance, encodeAppearance } from './appearanceCode';
import { settingsReducer } from './reducer';
import { addPreset, addPresetFromCode, matchesPreset, MAX_USER_PRESETS, overwritePreset, presetCode, PRESETS_MAX_BYTES, presetSettings, readPresets, removePreset, renamePreset, snapshotAppearance } from './userPresets';

const DEFAULTS = settingsReducer(undefined, { type: 'init' });

const LOOK = {
  chatStyle: 'pda', chatBgColor: '#101010', fontSize: 16,
  styleOverrides: { emote: { color: '#112233' } },
  typeOverrides: { radio: { border: '#111111' } },
  radioJobColors: { med: '#00ff00' },
};

// Не оформление: подсветка, звук, время, вкладки, склейка - должны пережить
// применение пресета.
const FOREIGN = {
  highlightText: 'капитан', highlightColor: '#ff0000',
  highlightSoundEnabled: true, matchWord: true, enableTimestamps: true,
  visibleMessageLimit: 250, newMessagesMarker: false, theme: 'dark',
  combineMessages: false, combineScope: 'adjacent', combineWindow: 0,
};

const stateWith = settings => settingsReducer(undefined,
  updateSettings(settings));

test('snapshot keeps only what differs from the defaults', () => {
  expect(snapshotAppearance(DEFAULTS)).toEqual({});
  expect(snapshotAppearance({ ...DEFAULTS, ...LOOK, ...FOREIGN }))
    .toEqual(LOOK);
});

test('applying a preset restores the look and leaves other keys alone', () => {
  const { presets } = addPreset([], 'Ночь', snapshotAppearance(
    { ...DEFAULTS, ...LOOK }));
  const payload = presetSettings(presets[0]);
  expect(Object.keys(payload).sort()).toEqual([...APPEARANCE_KEYS].sort());

  const before = stateWith({ ...FOREIGN, chatStyle: 'neon',
    chatAnimation: 'scanner', fontWeight: 700, appearancePresets: presets });
  const after = settingsReducer(before, updateSettings(payload));
  for (const key of Object.keys(DEFAULTS)) {
    if (!APPEARANCE_KEYS.includes(key)) {
      expect([key, after[key]]).toEqual([key, before[key]]);
    }
  }
  // Чего нет в пресете - по умолчанию, а не прежнее значение игрока.
  expect(after.chatAnimation).toBe(DEFAULTS.chatAnimation);
  expect(after.fontWeight).toBe(DEFAULTS.fontWeight);
  for (const [key, value] of Object.entries(LOOK)) {
    expect(after[key]).toEqual(value);
  }
  expect(matchesPreset(after, presets[0])).toBe(true);
  expect(matchesPreset(before, presets[0])).toBe(false);
});

test('save, rename, overwrite and remove touch only the preset list', () => {
  let list = addPreset([], '  Мой   чат ', { chatStyle: 'pda' }).presets;
  list = addPreset(list, '', {}).presets;
  expect(list.map(p => [p.id, p.name])).toEqual([[1, 'Мой чат'],
    [2, 'Пресет 2']]);

  list = renamePreset(list, 2, 'Светлый').presets;
  expect(list[1].name).toBe('Светлый');
  expect(renamePreset(list, 2, '   ').presets[1].name).toBe('Светлый');

  list = overwritePreset(list, 1, { chatStyle: 'neon' }).presets;
  expect(list[0]).toEqual({ id: 1, name: 'Мой чат',
    data: { chatStyle: 'neon' } });

  list = removePreset(list, 1).presets;
  expect(list.map(p => p.id)).toEqual([2]);
  // Новый id не повторяет удалённый у оставшихся.
  expect(addPreset(list, 'x', {}).preset.id).toBe(3);
});

test('no more than the limit of presets', () => {
  let list = [];
  for (let i = 0; i < MAX_USER_PRESETS; i++) {
    list = addPreset(list, 'p' + i, { chatStyle: 'pda' }).presets;
  }
  expect(list).toHaveLength(MAX_USER_PRESETS);
  const result = addPreset(list, 'extra', {});
  expect(result.presets).toBeUndefined();
  expect(result.error).toMatch(String(MAX_USER_PRESETS));
});

test('presets stay within the server save budget', () => {
  const heavy = { styleOverrides: {} };
  for (let i = 0; i < 30; i++) {
    heavy.styleOverrides['style' + i] = { color: '#123456' };
  }
  let list = [];
  let error;
  while (!error) {
    const result = addPreset(list, 'Ш'.repeat(32), heavy);
    error = result.error;
    list = result.presets || list;
  }
  expect(error).toBe('Место под пресеты кончилось: удалите старый пресет.');
  expect(list.length).toBeLessThan(MAX_USER_PRESETS);
  const bytes = Buffer.byteLength(JSON.stringify(list), 'utf8');
  expect(bytes).toBeLessThanOrEqual(PRESETS_MAX_BYTES);
  expect(overwritePreset(list, list[0].id,
    { ...heavy, fontFamily: 'x'.repeat(2000) }).error).toBe(error);
});

test('a full look of every key fits twelve times', () => {
  const look = snapshotAppearance({ ...DEFAULTS, ...LOOK,
    chatAnimation: 'scanner', chatTextColor: '#eeeeee',
    chatAccentColor: '#00ff00', textGlow: 'subtle', textGlowColor: '#ff0000',
    gameEffects: { tremble: false }, radioJobColorMode: 'none' });
  let list = [];
  for (let i = 0; i < MAX_USER_PRESETS; i++) {
    const result = addPreset(list, 'Пресет номер ' + i, look);
    expect(result.error).toBeUndefined();
    list = result.presets;
  }
});

test('the copy code of a preset decodes to the preset', () => {
  const { preset } = addPreset([], 'Код', snapshotAppearance(
    { ...DEFAULTS, ...LOOK }));
  const decoded = decodeAppearance(presetCode(preset));
  expect(decoded.ok).toBe(true);
  expect(decoded.settings).toEqual(presetSettings(preset));
});

test('an imported code is saved as a preset without applying it', () => {
  const code = encodeAppearance({ ...DEFAULTS, ...LOOK });
  const result = addPresetFromCode([], code, 'Из кода');
  expect(result.preset.name).toBe('Из кода');
  expect(result.preset.data).toEqual(LOOK);
  expect(addPresetFromCode([], 'мусор', 'x').error)
    .toBe('Это не код оформления чата.');
});

test('stored garbage is dropped, broken values fall back on apply', () => {
  const list = readPresets({ appearancePresets: [
    null, 'x', { id: 'a', name: 'n', data: {} },
    { id: 1, name: 'ok', data: { chatStyle: 'nope', fontSize: 999 } },
    { id: 1, name: 'dup', data: {} },
    { id: 2, name: 5, data: {} },
    { id: 3, name: 'no data' },
  ] });
  expect(list.map(p => p.name)).toEqual(['ok']);
  const payload = presetSettings(list[0]);
  expect(payload.chatStyle).toBe('classic');
  expect(payload.fontSize).toBe(DEFAULTS.fontSize);
  expect(readPresets({ appearancePresets: 'oops' })).toEqual([]);
  expect(readPresets({})).toEqual([]);
});
