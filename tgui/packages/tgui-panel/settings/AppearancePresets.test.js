import { setGlobalStore } from 'common/redux';
import { act } from 'react';
import { createRoot } from 'react-dom/client';

import { APPEARANCE_KEYS, decodeAppearance } from './appearanceCode';
import { AppearancePresets } from './AppearancePresets';
import { settingsReducer } from './reducer';
import { SettingsCombine } from './SettingsCombine';
import { MAX_USER_PRESETS } from './userPresets';

const DEFAULTS = settingsReducer(undefined, { type: 'init' });
const NIGHT = { id: 1, name: 'Ночь', data: { chatStyle: 'pda', fontSize: 16 } };
const DAY = { id: 2, name: 'День', data: {} };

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

const render = (Component, settings) => {
  const dispatched = [];
  setGlobalStore({
    getState: () => ({ settings: { ...DEFAULTS, ...settings } }),
    dispatch: action => dispatched.push(action),
  });
  const container = document.createElement('div');
  document.body.appendChild(container);
  const root = createRoot(container);
  act(() => root.render(<Component />));
  mounted.push({ root, container });
  return { container, dispatched };
};

const click = node => act(() => node.dispatchEvent(
  new MouseEvent('click', { bubbles: true })));

const buttonOf = (container, text) => [...container
  .querySelectorAll('.Button')].find(node => node.textContent.trim() === text);

const iconButtons = (container, icon) => [...container
  .querySelectorAll('.Button')].filter(node => node.querySelector('.fa-' + icon));

test('saving the current look adds a preset and nothing else', () => {
  const { container, dispatched } = render(AppearancePresets,
    { chatStyle: 'neon', highlightText: 'капитан', appearancePresets: [NIGHT] });
  expect(container.textContent).toContain('Мои пресеты');
  expect(container.textContent).toContain('1 из ' + MAX_USER_PRESETS);
  click(buttonOf(container, 'Сохранить текущее'));
  expect(dispatched).toHaveLength(1);
  expect(dispatched[0].payload).toEqual({ appearancePresets: [NIGHT,
    { id: 2, name: 'Пресет 2', data: { chatStyle: 'neon' } }] });
});

test('applying a preset sends only appearance keys', () => {
  const { container, dispatched } = render(AppearancePresets,
    { appearancePresets: [NIGHT, DAY] });
  click(buttonOf(container, 'Ночь'));
  const payload = dispatched.at(-1).payload;
  expect(Object.keys(payload).sort()).toEqual([...APPEARANCE_KEYS].sort());
  expect(payload.chatStyle).toBe('pda');
  expect(payload.fontSize).toBe(16);
  expect(container.textContent).toContain('Применено: Ночь.');
});

test('the preset matching the current look is marked', () => {
  const { container } = render(AppearancePresets,
    { chatStyle: 'pda', fontSize: 16, appearancePresets: [NIGHT, DAY] });
  expect(buttonOf(container, 'Ночь').className).toContain('Button--selected');
  expect(buttonOf(container, 'День').className)
    .not.toContain('Button--selected');
});

test('removing and overwriting ask first', () => {
  const { container, dispatched } = render(AppearancePresets,
    { chatStyle: 'neon', appearancePresets: [NIGHT, DAY] });
  const trash = iconButtons(container, 'trash')[0];
  click(trash);
  expect(dispatched).toHaveLength(0);
  click(iconButtons(container, 'trash')[0]);
  expect(dispatched.at(-1).payload).toEqual({ appearancePresets: [DAY] });

  click(iconButtons(container, 'save')[1]);
  click(iconButtons(container, 'save')[1]);
  expect(dispatched.at(-1).payload).toEqual({ appearancePresets: [NIGHT,
    { ...DAY, data: { chatStyle: 'neon' } }] });
});

test('copy shows the code of that preset', () => {
  const { container } = render(AppearancePresets,
    { appearancePresets: [NIGHT] });
  click(iconButtons(container, 'copy')[0]);
  const field = container.querySelector('textarea[readonly]');
  const decoded = decodeAppearance(field.value);
  expect(decoded.ok).toBe(true);
  expect(decoded.settings.chatStyle).toBe('pda');
  expect(decoded.settings.fontSize).toBe(16);
});

test('at the limit saving is off', () => {
  const full = Array.from({ length: MAX_USER_PRESETS },
    (_, i) => ({ id: i + 1, name: 'p' + i, data: {} }));
  const { container, dispatched } = render(AppearancePresets,
    { appearancePresets: full });
  const save = buttonOf(container, 'Сохранить текущее');
  expect(save.className).toContain('Button--disabled');
  click(save);
  expect(dispatched).toHaveLength(0);
});

test('combine switch toggles and hides its options', () => {
  const on = render(SettingsCombine, {});
  expect(on.container.textContent).toContain('Последние 5');
  expect(on.container.textContent).toContain('5 секунд');
  click(buttonOf(on.container, 'Склеивать повторы'));
  expect(on.dispatched.at(-1).payload).toEqual({ combineMessages: false });

  const off = render(SettingsCombine, { combineMessages: false });
  expect(off.container.textContent).not.toContain('Где искать');
  click(buttonOf(off.container, 'Склеивать повторы'));
  expect(off.dispatched.at(-1).payload).toEqual({ combineMessages: true });
});
