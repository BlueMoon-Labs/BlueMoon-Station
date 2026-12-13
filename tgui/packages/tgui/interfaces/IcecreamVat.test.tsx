import { fireEvent, render, screen, within } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { IcecreamVat } from './IcecreamVat';

test('ice cream selection, cone dispensing and ingredient availability stay separate', () => {
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  const products = [
    { id: 1, name: 'Ванильное', is_cone: false, amount: 5, ingredients: 'Milk, Ice, Vanilla Powder', available_batches: 2 },
    { id: 8, name: 'Вафельный', is_cone: true, amount: 1, ingredients: 'Flour, Sugar', available_batches: 5 },
  ];
  store.dispatch(backendUpdate({
    config: { interface: 'IcecreamVat' },
    data: {
      products,
      selected: 1,
      flavour: 'Ванильное',
      max_batch: 5,
      vat_contents: [],
      vat_volume: 0,
      vat_capacity: 100,
      beaker_loaded: false,
      beaker_contents: [],
    },
  }));
  const { rerender } = render(<IcecreamVat />);
  const vanilla = within(screen.getByText('Ванильное').closest('tr'));
  fireEvent.click(vanilla.getByRole('button', { name: 'Выбрать' }));
  expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/select', payload: JSON.stringify({ id: 1 }),
  }));
  fireEvent.click(vanilla.getByRole('button', { name: 'Сделать' }));
  expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/make', payload: JSON.stringify({ id: 1, amount: 1 }),
  }));
  topic.mockClear();
  fireEvent.click(vanilla.getByRole('button', { name: 'x5' }));
  expect(topic).not.toHaveBeenCalled();

  const waffle = within(screen.getByText('Вафельный').closest('tr'));
  fireEvent.click(waffle.getByRole('button', { name: 'Выдать' }));
  expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/cone', payload: JSON.stringify({ id: 8 }),
  }));
  fireEvent.click(waffle.getByRole('button', { name: 'x5' }));
  expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/make', payload: JSON.stringify({ id: 8, amount: 5 }),
  }));

  store.dispatch(backendUpdate({ data: {
    products: products.map((product) => ({ ...product, amount: 0, available_batches: 0 })),
  } }));
  rerender(<IcecreamVat />);
  topic.mockClear();
  fireEvent.click(screen.getByRole('button', { name: 'Выдать' }));
  fireEvent.click(screen.getAllByRole('button', { name: 'Сделать' })[0]);
  expect(topic).not.toHaveBeenCalled();
  expect(screen.getAllByText('Осталось: 0')).toHaveLength(2);
});
