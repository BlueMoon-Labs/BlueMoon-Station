import { setGlobalStore } from 'common/redux';
import { act } from 'react';
import { createRoot } from 'react-dom/client';

import { setServerSaveError } from './actions';
import { createHighlightSet, HIGHLIGHT_SET_LIMIT } from './highlightSets';
import { settingsReducer } from './reducer';
import { SettingsFilters } from './SettingsFilters';
import { SettingsPanel } from './SettingsPanel';

const DEFAULTS = settingsReducer(undefined, { type: 'init' });

const mounted = [];

beforeAll(() => {
  globalThis.IS_REACT_ACT_ENVIRONMENT = true;
});

afterEach(() => {
  for (const { root, container } of mounted.splice(0)) {
    act(() => root.unmount());
    container.remove();
  }
});

const render = (settings) => {
  const dispatched = [];
  setGlobalStore({
    getState: () => ({ settings: { ...DEFAULTS, ...settings } }),
    dispatch: action => dispatched.push(action),
  });
  const container = document.createElement('div');
  document.body.appendChild(container);
  const root = createRoot(container);
  act(() => root.render(settings.view ? <SettingsPanel /> : <SettingsFilters />));
  mounted.push({ root, container });
  const click = (node) => act(() => node.dispatchEvent(
    new MouseEvent('click', { bubbles: true })));
  const button = text => [...container.querySelectorAll('.Button')]
    .find(node => node.textContent.trim() === text);
  const last = () => dispatched.at(-1)?.payload;
  return { container, click, button, last };
};

const TWO_SETS = [
  createHighlightSet(1, { text: 'кот' }),
  createHighlightSet(4, { text: 'пёс', color: '#00ff00' }),
];

test('adds a set with a fresh id', () => {
  const { click, button, last } = render({ highlightSets: TWO_SETS });
  click(button('Добавить набор'));
  expect(last().highlightSets.map(set => set.id)).toEqual([1, 4, 5]);
  expect(last().highlightSets[2].text).toBe('');
});

test('cannot add past the limit', () => {
  const sets = Array.from({ length: HIGHLIGHT_SET_LIMIT },
    (_, i) => createHighlightSet(i + 1));
  const { button } = render({ highlightSets: sets });
  expect(button('Добавить набор').className).toContain('Button--disabled');
});

test('toggles, moves up and removes a set', () => {
  const { container, click, button, last } = render({ highlightSets: TWO_SETS });
  const rows = container.querySelectorAll('.HighlightSet');
  click(rows[1].querySelector('.Button'));
  expect(last().highlightSets[1].enabled).toBe(false);
  click([...rows[1].querySelectorAll('.Button')]
    .find(node => node.querySelector('.fa-arrow-up')));
  expect(last().highlightSets.map(set => set.id)).toEqual([4, 1]);
  click([...rows[0].querySelectorAll('.Button')]
    .find(node => node.querySelector('.fa-trash')));
  expect(last().highlightSets.map(set => set.id)).toEqual([4]);
  click(button('Звук'));
  expect(last().highlightSets[0].sound).toBe(true);
});

test('filter mode buttons send the mode', () => {
  const { click, button, last } = render({});
  click(button('Убрать совсем'));
  expect(last()).toEqual({ filterMode: 'hide' });
  click(button('Свернуть'));
  expect(last()).toEqual({ filterMode: 'collapse' });
});

test('условия подсветки меняются только у выбранного набора', () => {
  const { button, click, last } = render({ highlightSets: TWO_SETS });
  for (const [label, key] of [['Только речь', 'speechOnly'],
    ['Начало слова', 'matchStart'], ['Конец слова', 'matchEnd']]) {
    click(button(label));
    expect(last().highlightSets).toEqual([{ ...TWO_SETS[0], [key]: true }, TWO_SETS[1]]);
  }
});

test('the panel warns about a refused server save until it clears', () => {
  const view = { visible: true, activeTab: 'filters', serverSaveError: 20000 };
  const { container } = render({ view });
  expect(container.querySelector('.NoticeBox').textContent)
    .toContain('20000 из 16384 байт');
  const cleared = settingsReducer({ ...DEFAULTS, view },
    setServerSaveError(0));
  expect(cleared.view.serverSaveError).toBe(0);
  const { container: after } = render({ view: cleared.view });
  expect(after.querySelector('.NoticeBox')).toBeNull();
});
