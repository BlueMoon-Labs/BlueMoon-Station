import { fireEvent, render } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { NtosSnake } from './NtosSnake';

test.each([false, true])('Snake controls work with arcade=%s', (arcade) => {
  const topic = jest.fn();
  global.Byond = { winset: () => {}, topic };
  const store = createStore(
    combineReducers({ backend: backendReducer, debug: debugReducer })
  );
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'NtosSnake' },
    data: { arcade, game_active: true, score: 3, body: [], food: {} },
  }));
  const { container, getByText, unmount } = render(<NtosSnake />);
  expect(!!container.querySelector('.NtosWindow')).toBe(!arcade);
  expect(container.textContent).toContain('Счёт: 3');
  fireEvent.keyDown(document, { key: 'ArrowUp' });
  expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/dir',
    payload: JSON.stringify({ dir: 1 }),
  }));
  fireEvent.click(getByText('⏸ Пауза'));
  expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/pause',
  }));
  unmount();
  const callCount = topic.mock.calls.length;
  fireEvent.keyDown(document, { key: 'ArrowDown' });
  expect(topic).toHaveBeenCalledTimes(callCount);
});

test.each([false, true])('Only the arcade offers earned prizes with arcade=%s', (arcade) => {
  const topic = jest.fn();
  global.Byond = { winset: () => {}, topic };
  const store = createStore(
    combineReducers({ backend: backendReducer, debug: debugReducer })
  );
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'NtosSnake' },
    data: {
      arcade,
      game_active: false,
      score: 20,
      prize_count: 2,
      points_per_prize: 10,
      max_prizes: 3,
    },
  }));
  const ui = render(<NtosSnake />);
  const claim = ui.queryByRole('button', { name: 'Забрать призы: 2' });
  expect(!!claim).toBe(arcade);
  if (arcade) {
    fireEvent.keyDown(claim, { key: 'Enter', keyCode: 13 });
    expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
      type: 'act/claim_prize',
    }));
    const actions = topic.mock.calls.map(([message]) => message.type);
    expect(actions).toContain('act/claim_prize');
    expect(actions).not.toContain('act/start');
  }
  topic.mockClear();
  fireEvent.keyDown(document, { key: 'Enter', keyCode: 13 });
  expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/start',
  }));
});
