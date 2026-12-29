import { fireEvent, render } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { NtosPong } from './NtosPong';

const renderPong = (data = {}) => {
  const topic = jest.fn();
  global.Byond = { winset: () => {}, topic };
  const store = createStore(
    combineReducers({ backend: backendReducer, debug: debugReducer })
  );
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'NtosPong' },
    data: {
      arcade: 0,
      game_active: 1,
      game_won: 0,
      has_result: 0,
      paused: 0,
      difficulty: 'easy',
      player_score: 2,
      opponent_score: 1,
      win_score: 7,
      field_width: 100,
      field_height: 70,
      paddle_x: 5,
      paddle_width: 2,
      paddle_height: 14,
      ball_radius: 1,
      player_y: 35,
      opponent_y: 35,
      ball_x: 50,
      ball_y: 35,
      is_player: 1,
      can_start: 0,
      ...data,
    },
  }));
  return { ...render(<NtosPong />), topic };
};

test.each([0, 1])('Pong uses the correct window with arcade=%s', (arcade) => {
  const ui = renderPong({ arcade });
  expect(!!ui.container.querySelector('.NtosWindow')).toBe(!arcade);
  expect(ui.getByLabelText('Счёт').textContent).toBe('2 : 1');
  expect(!!ui.queryByText(/Призы выдаются автоматически/)).toBe(!!arcade);
});

test('Keyboard direction is released on keyup, blur and unmount', () => {
  const ui = renderPong();
  fireEvent.keyDown(document, { key: 'ArrowUp', code: 'ArrowUp' });
  expect(ui.topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/direction', payload: JSON.stringify({ direction: -1 }),
  }));
  fireEvent.keyUp(document, { key: 'ArrowUp', code: 'ArrowUp' });
  expect(ui.topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/direction', payload: JSON.stringify({ direction: 0 }),
  }));
  fireEvent.keyDown(document, { key: 'ы', code: 'KeyS' });
  expect(ui.topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/direction', payload: JSON.stringify({ direction: 1 }),
  }));
  fireEvent.blur(window);
  expect(ui.topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/direction', payload: JSON.stringify({ direction: 0 }),
  }));
  ui.unmount();
  const callCount = ui.topic.mock.calls.length;
  fireEvent.keyDown(document, { key: 'ArrowDown', code: 'ArrowDown' });
  expect(ui.topic).toHaveBeenCalledTimes(callCount);
});

test('Keyboard movement works while a game button has focus', () => {
  const ui = renderPong();
  fireEvent.keyDown(ui.getByText('Пауза'), { key: 'w', code: 'KeyW' });
  expect(ui.topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/direction', payload: JSON.stringify({ direction: -1 }),
  }));
});

test.each([{ paused: 1 }, { is_player: 0 }, { game_active: 0 }])(
  'Inactive players cannot send keyboard or pointer moves: %j', (data) => {
    const ui = renderPong(data);
    fireEvent.keyDown(document, { key: 'ArrowUp', code: 'ArrowUp' });
    fireEvent.pointerDown(ui.getByLabelText('Поле для пинг-понга'), { clientY: 40 });
    expect(ui.topic).not.toHaveBeenCalled();
  }
);

test('New matches send only the selected difficulty, never a client score', () => {
  const ui = renderPong({ game_active: 0, can_start: 1 });
  fireEvent.click(ui.getByText('Сложно'));
  fireEvent.click(ui.getByText('Новая партия'));
  expect(ui.topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/start', payload: JSON.stringify({ difficulty: 'hard' }),
  }));
});

test('Pointer input uses the rendered field bounds at any zoom', () => {
  const ui = renderPong();
  const field = ui.getByLabelText('Поле для пинг-понга');
  field.getBoundingClientRect = () => ({ top: 20, height: 140 });
  fireEvent(field, new MouseEvent('pointerdown', { bubbles: true, clientY: 90 }));
  expect(ui.topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/move', payload: JSON.stringify({ target: 35 }),
  }));
  fireEvent(field, new MouseEvent('pointerdown', { bubbles: true, clientY: 500 }));
  expect(ui.topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/move', payload: JSON.stringify({ target: 70 }),
  }));
});

test.each([0, 1])('Match results support numeric BYOND flags: won=%s', (won) => {
  const ui = renderPong({ arcade: 1, game_active: 0, has_result: 1, game_won: won });
  expect(ui.getByText(won ? 'Вы победили!' : 'Партия окончена. Попробуйте ещё раз!'))
    .toBeTruthy();
  expect(ui.container.querySelector('.NoticeBox--type--success') !== null).toBe(!!won);
  expect(ui.queryByText('Забрать призы')).toBeNull();
});
