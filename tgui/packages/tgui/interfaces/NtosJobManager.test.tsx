import { act, fireEvent, render } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { NtosJobManagerContent } from './NtosJobManager';

const employee = {
  ref: '[0x200abc]',
  name: 'Анна Смирнова',
  job: 'Scientist',
  assigned_role: 'Scientist',
  employment_version: 0,
  can_fire: 1,
  can_restore: 0,
};

const self = {
  name: 'Иван Петров',
  job: 'Scientist',
  assigned_role: 'Scientist',
  employment_version: 0,
  is_head: 0,
  can_leave: 1,
  can_return: 0,
};

const base = { authed: 1, self, employees: [employee], slots: [], prioritized: [] };
let now = Date.now();

const setup = (data = base) => {
  jest.spyOn(Date, 'now').mockImplementation(() => (now += 100));
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  const dispatch = (nextData: typeof base) => store.dispatch(backendUpdate({
    config: { interface: 'NtosJobManager' }, data: nextData,
  }));
  dispatch(data);
  const view = render(<NtosJobManagerContent />);
  const update = (nextData: typeof base) => act(() => {
    dispatch(nextData);
    view.rerender(<NtosJobManagerContent />);
  });
  return { ...view, topic, update };
};

const sent = (topic: jest.Mock, action: string) => topic.mock.calls
  .map(([message]) => message)
  .filter((message) => message.type === `act/${action}`)
  .map((message) => JSON.parse(message.payload));

afterEach(() => jest.restoreAllMocks());

test.each([
  ['Уйти в отпуск', 'PRG_self_leave', 0],
  ['Уволиться окончательно', 'PRG_self_resign', 0],
  ['Уволиться с поста', 'PRG_self_resign', 1],
])('самообслуживание: %s передаёт версию и показанную должность', (label, action, isHead) => {
  const { getByText, topic } = setup({ ...base, self: { ...self, is_head: isHead } });
  fireEvent.click(getByText(label));
  expect(sent(topic, action)).toEqual([]);
  fireEvent.click(getByText('Подтвердить'));
  expect(sent(topic, action)).toEqual([{ assigned_role: 'Scientist', employment_version: 0 }]);
});

test('снятие сотрудника передаёт версию, должность и ссылку', () => {
  const { getByText, topic } = setup();
  fireEvent.click(getByText('Уволить'));
  fireEvent.click(getByText('Подтвердить'));
  expect(sent(topic, 'PRG_fire')).toEqual([{
    target: employee.ref, assigned_role: 'Scientist', employment_version: 0,
  }]);
});

test('возврат себя и сотрудника передаёт актуальное состояние отпуска', () => {
  const { getByText, topic } = setup({
    ...base,
    self: { ...self, assigned_role: 'Assistant', can_leave: 0, can_return: 1, employment_version: 3 },
    employees: [{ ...employee, assigned_role: 'Assistant', can_fire: 0, can_restore: 1, employment_version: 5 }],
  });
  fireEvent.click(getByText('Вернуться в должность'));
  fireEvent.click(getByText('Восстановить'));
  expect(sent(topic, 'PRG_self_return')).toEqual([{ assigned_role: 'Assistant', employment_version: 3 }]);
  expect(sent(topic, 'PRG_restore')).toEqual([{
    target: employee.ref, assigned_role: 'Assistant', employment_version: 5,
  }]);
});

test('нулевые серверные флаги скрывают недоступные действия', () => {
  const { queryByText } = setup({
    ...base,
    self: { ...self, can_leave: 0 },
    employees: [{ ...employee, can_fire: 0 }],
  });
  for (const label of ['Уйти в отпуск', 'Уволить', 'Вернуться в должность', 'Восстановить']) {
    expect(queryByText(label)).toBeNull();
  }
});

test.each([
  { employment_version: 2 },
  { assigned_role: 'Medical Doctor' },
])('изменение кадрового состояния %j сбрасывает подтверждение руководителя', (change) => {
  const { getByText, queryByText, update, topic } = setup();
  fireEvent.click(getByText('Уволить'));
  expect(getByText('Подтвердить')).toBeTruthy();
  update({ ...base, employees: [{ ...employee, ...change }] });
  expect(queryByText('Подтвердить')).toBeNull();
  fireEvent.click(getByText('Уволить'));
  expect(sent(topic, 'PRG_fire')).toEqual([]);
});

test('новая версия состояния сбрасывает подтверждение самоувольнения', () => {
  const { getByText, queryByText, update, topic } = setup();
  fireEvent.click(getByText('Уволиться окончательно'));
  update({ ...base, self: { ...self, employment_version: 2 } });
  expect(queryByText('Подтвердить')).toBeNull();
  fireEvent.click(getByText('Уволиться окончательно'));
  expect(sent(topic, 'PRG_self_resign')).toEqual([]);
});
