import { fireEvent, render } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { CheckboxInput } from './CheckboxInput';

let now = Date.now();

const setup = (overrides = {}) => {
  jest.spyOn(Date, 'now').mockImplementation(() => (now += 100));
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'CheckboxInput' },
    data: {
      items: ['Первый', 'Второй', 'Третий'],
      min_checked: 2,
      max_checked: 2,
      large_buttons: 0,
      swapped_buttons: 0,
      message: 'Выберите пункты',
      title: 'Выбор',
      timeout: 0,
      ...overrides,
    },
  }));
  return { ...render(<CheckboxInput />), topic };
};

afterEach(() => jest.restoreAllMocks());

test('отправляет массив выбранных пунктов и соблюдает границы выбора', () => {
  const { getByRole, topic } = setup();
  fireEvent.click(getByRole('button', { name: 'ОК' }));
  expect(topic).not.toHaveBeenCalled();
  fireEvent.click(getByRole('checkbox', { name: 'Первый' }));
  fireEvent.click(getByRole('button', { name: 'ОК' }));
  expect(topic).not.toHaveBeenCalled();
  fireEvent.click(getByRole('checkbox', { name: 'Второй' }));
  fireEvent.click(getByRole('checkbox', { name: 'Третий' }));
  fireEvent.click(getByRole('button', { name: 'ОК' }));
  expect(topic).toHaveBeenCalledWith(expect.objectContaining({
    type: 'act/submit', payload: JSON.stringify({ entry: ['Первый', 'Второй'] }),
  }));
});

test('снятие флажка снова запрещает подтверждение ниже минимума', () => {
  const { getByRole, topic } = setup();
  fireEvent.click(getByRole('checkbox', { name: 'Первый' }));
  fireEvent.click(getByRole('checkbox', { name: 'Второй' }));
  fireEvent.click(getByRole('checkbox', { name: 'Первый' }));
  fireEvent.click(getByRole('button', { name: 'ОК' }));
  expect(topic).not.toHaveBeenCalled();
});

test('пустой выбор при нулевом минимуме отличается от отмены', () => {
  const { getByRole, topic } = setup({ min_checked: 0 });
  fireEvent.click(getByRole('button', { name: 'ОК' }));
  expect(topic).toHaveBeenCalledWith(expect.objectContaining({
    type: 'act/submit', payload: JSON.stringify({ entry: [] }),
  }));
  topic.mockClear();
  fireEvent.click(getByRole('button', { name: 'Отмена' }));
  expect(topic).toHaveBeenCalledWith(expect.objectContaining({ type: 'act/cancel' }));
});

test('Enter на флажке меняет выбор без отправки, Escape отменяет диалог', () => {
  const { getByRole, topic } = setup({ min_checked: 0 });
  const checkbox = getByRole('checkbox', { name: 'Первый' });
  fireEvent.keyDown(checkbox, { key: 'Enter' });
  expect(checkbox.getAttribute('aria-checked')).toBe('true');
  expect(topic).not.toHaveBeenCalled();
  fireEvent.keyDown(getByRole('checkbox', { name: 'Первый' }), { key: 'Escape' });
  expect(topic).toHaveBeenCalledWith(expect.objectContaining({ type: 'act/cancel' }));
});
