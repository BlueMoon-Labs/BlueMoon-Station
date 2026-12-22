import { fireEvent, render, screen } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../../../backend';
import { debugReducer } from '../../../debug';
import { GeneralTab } from './General';

const originalResizeObserver = globalThis.ResizeObserver;
const originalByond = (global as any).Byond;

afterEach(() => {
  globalThis.ResizeObserver = originalResizeObserver;
  (global as any).Byond = originalByond;
  jest.restoreAllMocks();
});

test('хвост костюма и голограмма хвоста переключаются независимо', () => {
  globalThis.ResizeObserver = class {
    observe = jest.fn();
    unobserve = jest.fn();
    disconnect = jest.fn();
  };
  let now = Date.now();
  jest.spyOn(Date, 'now').mockImplementation(() => (now += 100));
  const topic = jest.fn();
  (global as any).Byond = { topic, winset: () => {} };
  const store = createStore(
    combineReducers({ backend: backendReducer, debug: debugReducer })
  );
  setGlobalStore(store);
  store.dispatch(
    backendUpdate({
      config: { interface: 'CharacterSetup' },
      data: {
        general: { age: 30, hardsuitWithTail: 1, rigHardlightLayers: ['ears'] },
        options: { rigHardlightOptions: { ears: 'Уши', tail: 'Хвост' } },
      },
    })
  );
  const { container } = render(<GeneralTab />);
  const suitTail = container.querySelector(
    '[data-search-label="Скафандры имеют хвост"] .Button--selected'
  );
  expect(suitTail).toBeTruthy();
  fireEvent.click(screen.getByText('Голограммы Hardlight (1)'));
  expect(screen.getByText('Уши').closest('.Button--selected')).toBeTruthy();
  const tail = screen.getByText('Хвост');
  expect(tail.closest('.Button--selected')).toBeNull();
  fireEvent.click(tail);
  fireEvent.click(suitTail!);
  const actions = topic.mock.calls.map(([message]) => message);
  expect(actions.map(({ type }) => type)).toEqual([
    'act/toggle_rig_hardlight_layer',
    'act/toggle_hardsuit_with_tail',
  ]);
  expect(JSON.parse(actions[0].payload).key).toBe('tail');
});
