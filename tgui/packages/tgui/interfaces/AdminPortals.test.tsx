import { fireEvent, render } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { AdminPortals, AdminPortalsData } from './AdminPortals';

const base: AdminPortalsData = {
  points: [],
  mode: 'pair',
  lifetime: 60,
  name: 'Порталы',
  mech_sized: false,
  force_teleport: false,
  single_use: false,
  picking: false,
  message: '',
  networks: [],
  max_points: 16,
  max_lifetime: 3600,
  max_x: 255,
  max_y: 255,
  max_z: 10,
};

const setup = (data: Partial<AdminPortalsData> = {}) => {
  let now = Date.now();
  jest.spyOn(Date, 'now').mockImplementation(() => (now += 100));
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({ config: { interface: 'AdminPortals' }, data: { ...base, ...data } }));
  return { ...render(<AdminPortals />), topic };
};

const sent = (topic: jest.Mock, action: string) => topic.mock.calls
  .map(([message]) => message)
  .filter(message => message.type === `act/${action}`)
  .map(message => JSON.parse(message.payload));

test('создание пары требует две точки; выбор схемы и точек отправляет действия', () => {
  const { getByRole, topic } = setup();
  fireEvent.click(getByRole('button', { name: 'Создать порталы' }));
  expect(sent(topic, 'create')).toEqual([]);
  fireEvent.click(getByRole('button', { name: 'Кольцо' }));
  expect(sent(topic, 'settings')).toEqual([{ mode: 'ring' }]);
  fireEvent.click(getByRole('button', { name: 'Выбирать кликом на карте' }));
  fireEvent.click(getByRole('button', { name: 'Маркированный объект' }));
  expect(sent(topic, 'pick')).toEqual([{}]);
  expect(sent(topic, 'add_marked')).toEqual([{}]);
});

test('готовая пара создаётся, точки можно переставить и убрать', () => {
  const { getByRole, topic } = setup({ points: [
    { x: 1, y: 1, z: 1, area: 'Прибытие' },
    { x: 5, y: 5, z: 1, area: 'Бар' },
  ] });
  fireEvent.click(getByRole('button', { name: 'Создать порталы' }));
  expect(sent(topic, 'create')).toEqual([{}]);
  fireEvent.click(getByRole('button', { name: 'Точка 2: выше' }));
  expect(sent(topic, 'move_point')).toEqual([{ index: 2, direction: -1 }]);
  fireEvent.click(getByRole('button', { name: 'Убрать точку 1' }));
  expect(sent(topic, 'remove_point')).toEqual([{ index: 1 }]);
});

test('закрытие сети требует подтверждения и отправляет её id', () => {
  const { getByRole, topic } = setup({ networks: [
    { id: 'network-1', name: 'Ивент', creator: 'Администратор', mode: 'ring', count: 3, remaining: null },
  ] });
  fireEvent.click(getByRole('button', { name: 'К порталу' }));
  expect(sent(topic, 'jump')).toEqual([{ id: 'network-1' }]);
  fireEvent.click(getByRole('button', { name: 'Закрыть сеть' }));
  expect(sent(topic, 'close_network')).toEqual([]);
  fireEvent.click(getByRole('button', { name: 'Подтвердить?' }));
  expect(sent(topic, 'close_network')).toEqual([{ id: 'network-1' }]);
});
