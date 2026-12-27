import { fireEvent, render, within } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { StationNavigation } from './StationNavigation';

let mockNow = Date.now();

const setup = () => {
  jest.spyOn(Date, 'now').mockImplementation(() => (mockNow += 100));
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'StationNavigation' },
    data: {
      title: 'Навигатор станции',
      locations: [
        { entry: 'Bridge', name: 'Bridge', floor: 'same' },
        { entry: 'Bridge (выше)', name: 'Bridge', floor: 'up' },
        { entry: 'Nearest Way Up', name: 'Nearest Way Up', floor: 'up', stairway: 1 },
        { entry: 'Custom area', name: 'Custom area', floor: 'down' },
      ],
    },
  }));
  return { ...render(<StationNavigation />), topic };
};

afterEach(() => jest.restoreAllMocks());

test('одинаковые названия на разных этажах сохраняют разные цели маршрута', () => {
  const { getByRole, topic } = setup();
  const upperFloor = within(getByRole('group', { name: 'На этажах выше' }));
  const stairs = within(getByRole('group', { name: 'Переходы между этажами' }));
  expect(stairs.getByRole('option', { name: /Ближайшая лестница наверх/ })).toBeTruthy();
  expect(getByRole('option', { name: 'Custom area' })).toBeTruthy();

  fireEvent.doubleClick(upperFloor.getByRole('option', { name: /Мостик/ }));
  expect(topic).toHaveBeenCalledWith(expect.objectContaining({
    type: 'act/submit', payload: JSON.stringify({ entry: 'Bridge (выше)' }),
  }));
});

test('Enter и стрелки работают с результатами поиска на обоих языках', () => {
  const { getByRole, getAllByRole, getByText, topic } = setup();
  const search = getByRole('textbox');
  fireEvent.input(search, { target: { value: 'bridge' } });
  expect(getAllByRole('option')).toHaveLength(2);

  fireEvent.input(search, { target: { value: 'Мостик' } });
  expect(getAllByRole('option')).toHaveLength(2);
  fireEvent.keyDown(search, { key: 'ArrowDown' });
  fireEvent.keyDown(search, { key: 'Enter' });
  expect(topic).toHaveBeenCalledWith(expect.objectContaining({
    type: 'act/submit', payload: JSON.stringify({ entry: 'Bridge (выше)' }),
  }));

  topic.mockClear();
  fireEvent.input(search, { target: { value: 'неизвестное место' } });
  expect(getByText('Ничего не найдено.')).toBeTruthy();
  fireEvent.keyDown(search, { key: 'Enter' });
  expect(topic).not.toHaveBeenCalled();
});
