import { fireEvent, render, screen } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { AuxiliaryBase } from './AuxiliaryBase';

const fixture = {
  has_access: true,
  on_station: true,
  mining_mode: false,
  shuttle_available: true,
  shuttle_status: 'Док станции',
  timer: '00:00',
  can_blind_drop: true,
  destinations: [],
  turrets: [],
};

const setup = (overrides = {}) => {
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(
    combineReducers({ backend: backendReducer, debug: debugReducer })
  );
  setGlobalStore(store);
  store.dispatch(
    backendUpdate({
      config: { interface: 'AuxiliaryBase' },
      data: { ...fixture, ...overrides },
    })
  );
  const ui = render(<AuxiliaryBase />);
  return { ...ui, topic, store };
};

const sent = (topic: jest.Mock, action: string) =>
  topic.mock.calls
    .filter(([message]) => message.type === `act/${action}`)
    .map(([message]) => JSON.parse(message.payload));

test('подготовка сброса требует отдельной команды запуска после выбора зоны', () => {
  const { topic, store, rerender } = setup();
  fireEvent.click(screen.getByRole('button', { name: /Подготовить сброс/ }));
  expect(sent(topic, 'random')).toEqual([{}]);
  expect(sent(topic, 'move')).toEqual([]);

  store.dispatch(
    backendUpdate({
      data: {
        can_blind_drop: false,
        destinations: [{ id: 'colony_drop(test)', name: 'Зона посадки (10, 20)' }],
      },
    })
  );
  rerender(<AuxiliaryBase />);
  expect(screen.queryByRole('button', { name: /Подготовить сброс/ })).toBeNull();
  fireEvent.click(screen.getByRole('button', { name: /Отправить: Зона посадки/ }));
  expect(sent(topic, 'move')).toEqual([{ destination: 'colony_drop(test)' }]);
});

test('без доступа команды сброса и управления турелями заблокированы', () => {
  const { topic } = setup({
    has_access: false,
    turrets: [{
      ref: 'turret-1',
      name: 'Турель защиты периметра',
      integrity: 100,
      status: 'clear',
      on: true,
      direction: 'север',
      distance: 3,
    }],
  });
  for (const button of screen.getAllByRole('button')) {
    expect(button.getAttribute('aria-disabled')).toBe('true');
    fireEvent.click(button);
  }
  expect(topic).not.toHaveBeenCalled();
});

test('после посадки можно отправить шахтёрский шаттл к базе', () => {
  const { topic } = setup({
    on_station: false,
    mining_mode: true,
    can_blind_drop: false,
    destinations: [{ id: 'landing_zone_dock', name: 'auxillary base landing site' }],
  });
  fireEvent.click(screen.getByRole('button', { name: /Отправить: Посадочная/ }));
  expect(sent(topic, 'move')).toEqual([{ destination: 'landing_zone_dock' }]);
  expect(screen.queryByText(/auxillary base/)).toBeNull();
});

test('управление отдельной турелью передаёт ссылку подключённой турели', () => {
  const { topic } = setup({
    turrets: [{
      ref: 'turret-1',
      name: 'Турель защиты периметра',
      integrity: 60,
      status: 'firing',
      on: true,
      direction: 'северо-восток',
      distance: 4,
    }],
  });
  expect(screen.getByText('Ведёт огонь')).toBeTruthy();
  expect(screen.getByText('60%')).toBeTruthy();
  fireEvent.click(screen.getByRole('button', { name: 'Выключить' }));
  expect(sent(topic, 'single_turret_power')).toEqual([{ ref: 'turret-1' }]);
  fireEvent.click(screen.getByRole('button', { name: 'Включить все' }));
  fireEvent.click(screen.getByRole('button', { name: 'Выключить все' }));
  expect(sent(topic, 'turrets_power')).toEqual([{ power: 'on' }, { power: 'off' }]);
});
