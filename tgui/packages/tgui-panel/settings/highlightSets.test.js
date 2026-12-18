import { loadSettings, updateSettings } from './actions';
import { FILTER_TEXT_MAX, HIGHLIGHT_SET_LIMIT, HIGHLIGHT_TEXT_MAX, LEGACY_HIGHLIGHT_KEYS } from './highlightSets';
import { settingsReducer } from './reducer';

const load = (payload, state) => settingsReducer(state, loadSettings(payload));

describe('highlight sets migration', () => {
  test('old single highlight becomes the first set', () => {
    const state = load({
      version: 7,
      highlightText: 'Боб, капитан',
      highlightColor: '#ff0000',
      highlightSoundEnabled: true,
      matchWord: true,
      matchCase: false,
    });
    expect(state.version).toBe(8);
    expect(state.highlightSets).toEqual([{
      id: 1,
      enabled: true,
      text: 'Боб, капитан',
      color: '#ff0000',
      sound: true,
      speechOnly: false,
      messageOnly: false,
      matchWord: true,
      matchStart: false,
      matchEnd: false,
      matchCase: false,
    }]);
    for (const key of LEGACY_HIGHLIGHT_KEYS) {
      expect(state).not.toHaveProperty(key);
    }
  });

  test('server state of an old client migrates too', () => {
    // panel/state всегда приходит с version 1
    const state = load({ version: 1, highlightText: 'медбей' });
    expect(state.highlightSets[0].text).toBe('медбей');
    expect(state.highlightSets[0].color).toBe('#ffdd44');
  });

  test('настройки речи и границ сохраняются отдельно для каждого набора', () => {
    const state = load({ version: 8, highlightSets: [
      { id: 1, text: 'кот', speechOnly: 1, matchStart: 1, matchEnd: 0 },
      { id: 2, text: 'кот', speechOnly: 0, matchStart: 0, matchEnd: 1 },
    ] });
    expect(state.highlightSets).toMatchObject([
      { speechOnly: true, matchStart: true, matchEnd: false },
      { speechOnly: false, matchStart: false, matchEnd: true },
    ]);
  });

  test('a load without highlight keys keeps the sets', () => {
    const sets = [{ id: 3, enabled: true, text: 'кот', color: '#00ff00',
      sound: false, matchWord: false, matchCase: false }];
    const before = settingsReducer(undefined,
      updateSettings({ highlightSets: sets }));
    const state = load({ version: 1, theme: 'dark' }, before);
    expect(state.highlightSets).toBe(sets);
  });

  test('broken stored sets are cleaned and capped', () => {
    const state = load({
      version: 8,
      highlightSets: [
        null,
        { id: 2, text: 5, color: 'red', sound: 'yes' },
        { id: 2, text: 'дубль' },
        ...Array.from({ length: 20 }, (_, i) => ({ id: 10 + i, text: 'x' })),
      ],
      filterMode: 'explode',
      filterWords: 7,
    });
    expect(state.highlightSets).toHaveLength(HIGHLIGHT_SET_LIMIT);
    expect(state.highlightSets[0]).toMatchObject({
      id: 2, text: '', color: '#ffdd44', sound: true, enabled: true });
    expect(state.highlightSets[1]).toMatchObject({ id: 3, text: 'дубль' });
    expect(new Set(state.highlightSets.map(set => set.id)).size)
      .toBe(HIGHLIGHT_SET_LIMIT);
    expect(state.filterMode).toBe('collapse');
    expect(state.filterWords).toBe('');
  });

  test('overlong texts are cut to the limits', () => {
    const state = load({
      version: 8,
      highlightSets: [{ id: 1, text: 'к'.repeat(500) }],
      filterWords: 'с'.repeat(900),
      filterNames: 'б'.repeat(900),
    });
    expect(state.highlightSets[0].text).toHaveLength(HIGHLIGHT_TEXT_MAX);
    expect(state.filterWords).toHaveLength(FILTER_TEXT_MAX);
    expect(state.filterNames).toHaveLength(FILTER_TEXT_MAX);
    const legacy = load({ version: 7, highlightText: 'к'.repeat(500) });
    expect(legacy.highlightSets[0].text).toHaveLength(HIGHLIGHT_TEXT_MAX);
  });

  test('defaults keep today behaviour: one empty set, nothing hidden', () => {
    const state = settingsReducer(undefined, { type: 'init' });
    expect(state.highlightSets).toHaveLength(1);
    expect(state.highlightSets[0].text).toBe('');
    expect(state.filterWords).toBe('');
    expect(state.filterNames).toBe('');
  });
});
