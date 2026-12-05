import { setGlobalStore } from 'common/redux';
import { act } from 'react';
import { createRoot } from 'react-dom/client';

import { GAME_EFFECTS } from './constants';
import { settingsReducer } from './reducer';
import { SettingsEffects } from './SettingsEffects';

const mounted = [];

const renderWith = settings => {
  const dispatched = [];
  setGlobalStore({
    getState: () => ({ settings: { theme: 'dark', ...settings } }),
    dispatch: action => dispatched.push(action),
  });
  const container = document.createElement('div');
  document.body.appendChild(container);
  const root = createRoot(container);
  act(() => root.render(<SettingsEffects />));
  mounted.push({ root, container });
  return { container, dispatched };
};

const buttonOf = (container, text) => [...container.querySelectorAll('.Button')]
  .find(button => button.textContent.trim() === text);

const click = node => act(() => node.dispatchEvent(
  new MouseEvent('click', { bubbles: true })));

const sampleRoot = container => container.querySelector('.SettingsEffects__samples');

beforeAll(() => {
  globalThis.IS_REACT_ACT_ENVIRONMENT = true;
});

afterEach(() => {
  for (const { root, container } of mounted.splice(0)) {
    act(() => root.unmount());
    container.remove();
  }
});

test('effect checkbox turns only its effect off', () => {
  const { container, dispatched } = renderWith({
    gameEffects: { drunk: false },
  });
  click(buttonOf(container, 'Дрожь'));
  expect(dispatched).toHaveLength(1);
  expect(dispatched[0].payload)
    .toEqual({ gameEffects: { drunk: false, tremble: false } });
});

test('turning an effect back on drops its entry', () => {
  const { container, dispatched } = renderWith({
    gameEffects: { drunk: false, tremble: false },
  });
  click(buttonOf(container, 'Опьянение'));
  expect(dispatched[0].payload).toEqual({ gameEffects: { tremble: false } });
});

test('every effect has a checkbox and a sample', () => {
  const { container } = renderWith({ gameEffects: {} });
  for (const effect of GAME_EFFECTS) {
    expect(buttonOf(container, effect.name)).toBeTruthy();
  }
  expect(sampleRoot(container).querySelectorAll('.ChatMessage'))
    .toHaveLength(GAME_EFFECTS.length);
});

test('samples carry the root and block classes of the real chat', () => {
  const { container } = renderWith({ gameEffects: { gasp: false } });
  const root = sampleRoot(container);
  expect(root.classList.contains('Chat')).toBe(true);
  expect(root.classList.contains('Chat--fxOff-gasp')).toBe(true);
  expect(root.classList.contains('Chat--fxOff-drunk')).toBe(false);
  expect(root.querySelector('.ChatMessage--fx-shake .yell')).toBeTruthy();
  expect(root.querySelector('.ChatMessage--fx-sway .hear_dizzy')).toBeTruthy();
});

test('states and roleplay manners are listed in their own groups', () => {
  const { container } = renderWith({ gameEffects: {} });
  const text = sampleRoot(container).textContent;
  const states = text.indexOf('Состояния');
  const manners = text.indexOf('Манеры отыгрыша');
  expect(states).toBeGreaterThan(-1);
  expect(manners).toBeGreaterThan(states);
  for (const effect of GAME_EFFECTS) {
    const at = text.indexOf(effect.name);
    expect([effect.id, at > manners]).toEqual([effect.id, !!effect.manner]);
  }
  expect(sampleRoot(container).querySelector(
    '.ChatMessage--fx-hop .cheerful_speech')).toBeTruthy();
});

test('master toggle turns all effects off and locks their checkboxes', () => {
  const on = renderWith({ gameEffectsEnabled: true, gameEffects: {} });
  click(buttonOf(on.container, 'Игровые эффекты текста'));
  expect(on.dispatched[0].payload).toEqual({ gameEffectsEnabled: false });

  const off = renderWith({ gameEffectsEnabled: false, gameEffects: {} });
  expect(sampleRoot(off.container).classList.contains('Chat--gameFxOff'))
    .toBe(true);
  const tremble = buttonOf(off.container, 'Дрожь');
  expect(tremble.classList.contains('Button--disabled')).toBe(true);
  click(tremble);
  expect(off.dispatched).toHaveLength(0);
  click(buttonOf(off.container, 'Игровые эффекты текста'));
  expect(off.dispatched[0].payload).toEqual({ gameEffectsEnabled: true });
});

test('settle checkbox flips settleOldAnimations', () => {
  const on = renderWith({ settleOldAnimations: true });
  const settle = buttonOf(on.container, 'Гасить анимации старых сообщений');
  expect(settle).toBeTruthy();
  click(settle);
  expect(on.dispatched[0].payload).toEqual({ settleOldAnimations: false });

  const off = renderWith({ settleOldAnimations: false, gameEffectsEnabled: false });
  const settleOff = buttonOf(off.container, 'Гасить анимации старых сообщений');
  expect(settleOff.classList.contains('Button--disabled')).toBe(false);
  click(settleOff);
  expect(off.dispatched[0].payload).toEqual({ settleOldAnimations: true });
});

test('reset restores the defaults', () => {
  const { container, dispatched } = renderWith({
    gameEffects: { tremble: false, yell: false },
    gameEffectsEnabled: false,
    settleOldAnimations: false,
  });
  click(buttonOf(container, 'Сбросить эффекты'));
  const defaults = settingsReducer(undefined, { type: 'init' });
  expect(dispatched[0].payload).toEqual({
    gameEffects: defaults.gameEffects,
    gameEffectsEnabled: defaults.gameEffectsEnabled,
    settleOldAnimations: defaults.settleOldAnimations,
  });
  expect(dispatched[0].payload.settleOldAnimations).toBe(true);
});

test('clicking a sample plays it again', () => {
  const { container, dispatched } = renderWith({ gameEffects: {} });
  const samples = () => sampleRoot(container).querySelectorAll('.ChatMessage');
  const index = GAME_EFFECTS.findIndex(effect => effect.id === 'pained');
  const before = samples()[index];
  const neighbour = samples()[index + 1];
  click(before);
  expect(samples()[index]).not.toBe(before);
  expect(samples()[index].innerHTML).toBe(before.innerHTML);
  expect(samples()[index + 1]).toBe(neighbour);
  expect(dispatched).toHaveLength(0);
});

describe('manners group checkbox', () => {
  const MANNERS = GAME_EFFECTS.filter(effect => effect.manner)
    .map(effect => effect.id);
  const allOff = Object.fromEntries(MANNERS.map(id => [id, false]));
  test('turns every manner off and keeps the states', () => {
    const { container, dispatched } = renderWith({
      gameEffects: { tremble: false },
    });
    const group = buttonOf(container, 'Манеры отыгрыша');
    expect(group.querySelector('.fa-check-square')).toBeTruthy();
    click(group);
    expect(dispatched[0].payload)
      .toEqual({ gameEffects: { tremble: false, ...allOff } });
  });
  test('turns them all back on when any is off', () => {
    for (const gameEffects of [{ tremble: false, ...allOff },
      { tremble: false, sad: false }]) {
      const { container, dispatched } = renderWith({ gameEffects });
      click(buttonOf(container, 'Манеры отыгрыша'));
      expect(dispatched[0].payload).toEqual({ gameEffects: { tremble: false } });
    }
  });
  test('locks with the master toggle', () => {
    const { container, dispatched } = renderWith({
      gameEffectsEnabled: false, gameEffects: {},
    });
    const group = buttonOf(container, 'Манеры отыгрыша');
    expect(group.classList.contains('Button--disabled')).toBe(true);
    click(group);
    expect(dispatched).toHaveLength(0);
  });
});

test('sample is a native button that replays its animation', () => {
  const { container, dispatched } = renderWith({ gameEffects: {} });
  const sample = sampleRoot(container).querySelector('.ChatMessage');
  expect(sample.tagName).toBe('BUTTON');
  expect(sample.getAttribute('type')).toBe('button');
  click(sample);
  const replayed = sampleRoot(container).querySelector('.ChatMessage');
  expect(replayed).not.toBe(sample);
  expect(replayed.innerHTML).toBe(sample.innerHTML);
  expect(dispatched).toHaveLength(0);
});
