import { fireEvent, render } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { ReplayAccess } from './ReplayAccess';

const setup = (overrides = {}) => {
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(
    combineReducers({ backend: backendReducer, debug: debugReducer }),
  );
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'ReplayAccess' },
    data: { ckey: 'testadmin', error: null, code: '', ...overrides },
  }));
  const view = render(<ReplayAccess />);
  const update = (data: object) => {
    store.dispatch(backendUpdate({ data }));
    view.rerender(<ReplayAccess />);
  };
  return { ...view, update, topic };
};

it('запрашивает код только по кнопке и не отправляет секрет на сервер', () => {
  const { getByText, queryByLabelText, getByLabelText, update, topic } = setup();
  expect(queryByLabelText('Личный код доступа')).toBeNull();
  expect(topic).not.toHaveBeenCalled();
  fireEvent.click(getByText('Получить код'));
  expect(topic.mock.calls.some(([message]) => message.type === 'act/reveal')).toBe(true);
  const code = '{"secret":"synthetic-secret"}';
  update({ code });
  const field = getByLabelText('Личный код доступа') as HTMLTextAreaElement;
  expect(field.readOnly).toBe(true);
  expect(field.value).toBe(code);
  fireEvent.focus(field);
  expect(field.selectionStart).toBe(0);
  expect(field.selectionEnd).toBe(code.length);
  fireEvent.click(getByText('Скрыть код'));
  expect(topic.mock.calls.some(([message]) => message.type === 'act/hide')).toBe(true);
  expect(JSON.stringify(topic.mock.calls)).not.toContain('synthetic-secret');
  update({ code: '' });
  expect(queryByLabelText('Личный код доступа')).toBeNull();
});

it('показывает причину отказа и блокирует получение кода', () => {
  const error = 'ckey отсутствует в списке доверенных';
  const { getByText, queryByLabelText, topic } = setup({ error });
  expect(getByText(error)).toBeTruthy();
  fireEvent.click(getByText('Получить код'));
  expect(topic).not.toHaveBeenCalled();
  expect(queryByLabelText('Личный код доступа')).toBeNull();
});
