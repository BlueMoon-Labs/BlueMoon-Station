import { fireEvent, render, screen, within } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { FoodCart } from './FoodCart';

test('ingredients and mixer use their own reagent ids and serving respects glasses and portion', () => {
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'FoodCart' },
    data: {
      glasses: 0,
      portion: 10,
      max_portion: 50,
      ingredients: [{ id: 'stored-milk', name: 'Milk', volume: 40 }],
      volume: 40,
      capacity: 200,
      mixer_contents: [{ id: 'mixed-milk', name: 'Milk', volume: 20 }],
      mixer_volume: 20,
      mixer_capacity: 100,
      food: [{ id: 'hotdog', name: 'Hot dog', amount: 2 }],
    },
  }));
  const { rerender } = render(<FoodCart />);
  screen.getAllByRole('button', { name: 'Налить в стакан' }).forEach((button) => fireEvent.click(button));
  expect(topic).not.toHaveBeenCalled();
  fireEvent.click(screen.getByRole('button', { name: 'В миксер' }));
  expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/mix', payload: JSON.stringify({ id: 'stored-milk' }),
  }));
  fireEvent.click(screen.getByRole('button', { name: 'Вернуть' }));
  expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/transfer', payload: JSON.stringify({ id: 'mixed-milk' }),
  }));

  store.dispatch(backendUpdate({ data: { glasses: 2 } }));
  rerender(<FoodCart />);
  const milkRows = screen.getAllByText('Молоко').map((label) => within(label.closest('tr')));
  fireEvent.click(milkRows[0].getByRole('button', { name: 'Налить в стакан' }));
  expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/pour', payload: JSON.stringify({ id: 'stored-milk' }),
  }));
  fireEvent.click(milkRows[1].getByRole('button', { name: 'Налить в стакан' }));
  expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/m_pour', payload: JSON.stringify({ id: 'mixed-milk' }),
  }));
  fireEvent.click(screen.getByRole('button', { name: 'Выдать' }));
  expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/dispense', payload: JSON.stringify({ id: 'hotdog' }),
  }));

  store.dispatch(backendUpdate({ data: { portion: 0, food: [] } }));
  rerender(<FoodCart />);
  topic.mockClear();
  screen.getAllByRole('button', { name: 'Налить в стакан' }).forEach((button) => fireEvent.click(button));
  fireEvent.click(screen.getByRole('button', { name: 'В миксер' }));
  expect(topic).not.toHaveBeenCalled();
  expect(screen.getByText('Еды нет.')).toBeTruthy();
});
