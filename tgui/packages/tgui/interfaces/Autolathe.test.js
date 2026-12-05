import { fireEvent, render, screen } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { Autolathe } from './Autolathe';

const setup = () => {
  const topic = jest.fn();
  global.Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'Autolathe' },
    static_data: {
      categories: ['Tools', 'Construction'],
      designs: [
        { id: 'multitool', name: 'Multitool', desc: 'Подаёт диагностические импульсы на провода.', categories: ['Tools'] },
        { id: 'glass', name: 'Glass sheets', categories: ['Construction'], stack: 1 },
      ],
    },
    data: { max_batches: { multitool: 5, glass: 10 } },
  }));
  const { rerender } = render(<Autolathe />);
  return {
    topic,
    update: (data) => {
      store.dispatch(backendUpdate({ data }));
      rerender(<Autolathe />);
    },
  };
};

test('значок справки показывает описание чертежа и скрывается для рецепта без описания', () => {
  setup();
  const info = screen.getByRole('button', { name: 'Описание: Multitool' });
  fireEvent.mouseEnter(info);
  expect(document.querySelector('.Tooltip')?.textContent).toBe('Подаёт диагностические импульсы на провода.');
  fireEvent.mouseLeave(info);

  fireEvent.click(screen.getByText('Строительство (1)'));
  expect(screen.queryByRole('button', { name: 'Описание: Glass sheets' })).toBeNull();
});

test('поиск работает по всему каталогу, а очистка возвращает выбранную категорию', () => {
  const { topic } = setup();
  const search = screen.getByPlaceholderText('Поиск по всем рецептам…');
  expect(screen.getByText('Multitool')).toBeTruthy();
  expect(screen.queryByText('Glass sheets')).toBeNull();

  fireEvent.input(search, { target: { value: ' gla ' } });
  expect(screen.getByText('Glass sheets')).toBeTruthy();
  expect(screen.queryByText('Multitool')).toBeNull();

  fireEvent.input(search, { target: { value: 'missing' } });
  expect(screen.getByText('По этому запросу ничего не найдено.')).toBeTruthy();
  expect(screen.queryByText('Multitool')).toBeNull();

  fireEvent.blur(search);
  fireEvent.click(screen.getByRole('button', { name: 'Очистить поиск' }));
  expect(search.value).toBe('');
  expect(screen.getByText('Multitool')).toBeTruthy();
  expect(topic).not.toHaveBeenCalled();
});

test('точный остаток доступен для печати, а пользовательский тираж проверяется до отправки', () => {
  const { topic, update } = setup();
  fireEvent.click(screen.getByText('Строительство (1)'));
  fireEvent.click(screen.getByRole('button', { name: '×25' }));
  expect(topic).not.toHaveBeenCalled();

  fireEvent.click(screen.getByRole('button', { name: '×10' }));
  expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/make',
    payload: JSON.stringify({ id: 'glass', multiplier: '10' }),
  }));

  fireEvent.click(screen.getByRole('button', { name: 'Свой тираж' }));
  const amount = screen.getByPlaceholderText('1–10');
  fireEvent.input(amount, { target: { value: '11' } });
  fireEvent.keyDown(amount, { key: 'Enter' });
  expect(topic).toHaveBeenCalledTimes(1);

  fireEvent.input(amount, { target: { value: '3' } });
  fireEvent.keyDown(amount, { key: 'Enter' });
  expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/make',
    payload: JSON.stringify({ id: 'glass', multiplier: '3' }),
  }));

  update({ busy: 1 });
  expect(screen.getByText('Glass sheets')).toBeTruthy();
  fireEvent.click(screen.getByRole('button', { name: 'Макс. ×10' }));
  expect(topic).toHaveBeenCalledTimes(2);

  update({ busy: 0, max_batches: { glass: 7 } });
  fireEvent.click(screen.getByRole('button', { name: 'Макс. ×7' }));
  expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/make',
    payload: JSON.stringify({ id: 'glass', multiplier: '7' }),
  }));
});

test('рецепт без доступных тиражей показывает предупреждение вместо кнопок печати', () => {
  const { topic, update } = setup();
  fireEvent.click(screen.getByText('Строительство (1)'));
  expect(screen.getByRole('button', { name: '×10' })).toBeTruthy();

  update({ max_batches: {} }); // у glass не осталось материалов ни на один тираж

  expect(screen.getByText('Недостаточно материалов')).toBeTruthy();
  expect(screen.queryByRole('button', { name: '×10' })).toBeNull();
  expect(screen.queryByRole('button', { name: 'Макс. ×0' })).toBeNull();
  expect(topic).not.toHaveBeenCalled();
});

test('при вводе собственного тиража показывается итоговая стоимость за тираж', () => {
  const topic = jest.fn();
  global.Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'Autolathe' },
    static_data: {
      categories: ['Tools'],
      designs: [
        { id: 'multitool', name: 'Multitool', desc: 'Подаёт импульсы.', categories: ['Tools'], cost: '25 железо 10 стекла' },
      ],
    },
    data: { max_batches: { multitool: 5 } },
  }));
  render(<Autolathe />);

  fireEvent.click(screen.getByRole('button', { name: 'Свой тираж' }));
  const amount = screen.getByPlaceholderText('1–5');
  fireEvent.input(amount, { target: { value: '3' } });

  // итоговая стоимость видна до отправки
  expect(screen.getByText('Итого: 75 железо, 30 стекла')).toBeTruthy();

  fireEvent.keyDown(amount, { key: 'Enter' });
  expect(topic).toHaveBeenLastCalledWith(expect.objectContaining({
    type: 'act/make',
    payload: JSON.stringify({ id: 'multitool', multiplier: '3' }),
  }));
});
