import { fireEvent, render, screen } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { SynthConstructor } from './SynthConstructor';

test('Конструктор считает только обязательные модули, батарея извлекается отдельно', () => {
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(
    backendUpdate({
      config: { interface: 'SynthConstructor' },
      data: {
        issues: ['Загрузите деталь «Гидравлический насос».'],
        organs: [
          { id: 'heart', label: 'Гидравлический насос', optional: 0, occupied: 0 },
          { id: 'cognitive_core', label: 'Когнитивное ядро (грудь)', optional: 1, occupied: 0 },
          { id: 'stomach', label: 'Биогенератор', optional: 1, occupied: 0 },
        ],
        mind_source: 'ММИ с живым мозгом',
        cell_name: 'power cell',
        cell_occupied: 1,
        cell_percent: 47,
        busy: 0,
      },
    }),
  );
  render(<SynthConstructor />);
  const modules = screen.getByRole('button', { name: /Модули/ });
  expect(modules.textContent).toBe('Модули1');
  fireEvent.click(modules);
  expect(screen.getByText(/ММИ с живым мозгом.*ММИ вместе с мозгом/)).toBeTruthy();
  expect(screen.queryByText(/ММИ утилизируется/)).toBeNull();
  expect(screen.getAllByText('Необязательно')).toHaveLength(2);
  expect(screen.getByText('Не установлено')).toBeTruthy();
  expect(screen.getByText('47%')).toBeTruthy();
  fireEvent.click(screen.getByText('Извлечь батарею'));
  expect(topic.mock.calls.some(([message]) => message.type === 'act/eject_cell')).toBe(true);
});

test('Шасси предупреждает об отсутствующих конечностях и выдаёт имплант из лотка', () => {
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(
    backendUpdate({
      config: { interface: 'SynthConstructor' },
      data: {
        busy: 0,
        issues: [],
        missing_optional_parts: ['правая рука', 'левая нога', 'правая нога'],
        implants: [{ id: 'implant1', name: 'flash' }],
      },
    }),
  );
  render(<SynthConstructor />);
  fireEvent.click(screen.getByRole('button', { name: 'Шасси' }));
  expect(screen.getByText(/будет собран без следующих частей тела — правая рука, левая нога, правая нога/)).toBeTruthy();
  expect(screen.getByText(/без подходящего свободного места останутся в лотке/)).toBeTruthy();
  fireEvent.click(screen.getByText('Извлечь'));
  const eject = topic.mock.calls.find(([message]) => message.type === 'act/eject_implant');
  expect(JSON.parse(eject?.[0].payload)).toEqual({ implant: 'implant1' });
});
