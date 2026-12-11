import { fireEvent, render } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../../backend';
import { debugReducer } from '../../debug';
import { ArcadeMinesweeper } from '../ArcadeMinesweeper';
import { NtosMinesweeper } from '../NtosMinesweeper';

const setup = (Interface, data = {}) => {
  const topic = jest.fn();
  global.Byond = { winset: () => {}, topic };
  const store = createStore(
    combineReducers({ backend: backendReducer, debug: debugReducer })
  );
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'Minesweeper' },
    data: {
      game_active: true,
      game_id: 7,
      grid: [['H', 'F', 1]],
      grid_w: 3,
      grid_h: 1,
      ...data,
    },
  }));
  return { ...render(<Interface />), topic };
};

const sent = (topic, action) => topic.mock.calls
  .map(([message]) => message)
  .filter((message) => message.type === `act/${action}`)
  .map((message) => JSON.parse(message.payload));

test.each([NtosMinesweeper, ArcadeMinesweeper])(
  'both devices support reveal, right-click flags and chording',
  (Interface) => {
    const { getByRole, topic } = setup(Interface);
    const hidden = getByRole('button', { name: 'Открыть клетку 1, 1' });
    fireEvent.click(hidden);
    fireEvent.contextMenu(hidden);
    fireEvent.click(getByRole('button', { name: 'Снять флажок 2, 1' }));
    fireEvent.click(getByRole('button', { name: 'Клетка 3, 1: 1 мин рядом' }));
    expect(sent(topic, 'reveal')).toEqual([{ x: 1, y: 1, game_id: 7 }]);
    expect(sent(topic, 'flag')).toEqual([
      { x: 1, y: 1, game_id: 7 }, { x: 2, y: 1, game_id: 7 },
    ]);
    expect(sent(topic, 'chord')).toEqual([{ x: 3, y: 1, game_id: 7 }]);
  }
);

test('players can change grids during a game and restart in reveal mode', () => {
  const { getByText, getByRole, topic } = setup(NtosMinesweeper);
  fireEvent.click(getByText(/Режим: КОПАНИЕ/));
  fireEvent.click(getByRole('button', { name: 'Поставить флажок 1, 1' }));
  expect(sent(topic, 'flag')).toEqual([{ x: 1, y: 1, game_id: 7 }]);
  for (const [label, difficulty] of [
    ['Лёгкий: 9×9, 10 мин', 'easy'],
    ['Средний: 16×16, 40 мин', 'medium'],
    ['Сложный: 20×14, 60 мин', 'hard'],
  ]) {
    fireEvent.click(getByText(label));
    expect(sent(topic, 'start').at(-1)).toEqual({ difficulty });
  }
  fireEvent.click(getByRole('button', { name: 'Открыть клетку 1, 1' }));
  expect(sent(topic, 'reveal')).toEqual([{ x: 1, y: 1, game_id: 7 }]);
});

test('finished boards disable actions while keeping a new game available', () => {
  const { getByRole, getByText, topic } = setup(ArcadeMinesweeper, {
    game_active: false,
    game_won: true,
    elapsed: 65,
  });
  expect(getByText('🎉 Победа! Время: 01:05')).toBeTruthy();
  const hidden = getByRole('button', { name: 'Открыть клетку 1, 1' });
  expect(hidden.disabled).toBe(true);
  fireEvent.click(hidden);
  fireEvent.contextMenu(hidden);
  expect(sent(topic, 'reveal')).toEqual([]);
  expect(sent(topic, 'flag')).toEqual([]);
  fireEvent.click(getByText('Новая игра'));
  expect(sent(topic, 'start')).toEqual([{ difficulty: 'easy' }]);
});
