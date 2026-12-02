import { fireEvent, render, screen } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../../../backend';
import { GraphicsSection } from './GraphicsSection';

const renderWith = (data: Record<string, unknown>) => {
  const topic = jest.fn();
  (global as any).Byond = { topic };
  const store = createStore(combineReducers({ backend: backendReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({ config: { interface: 'GamePreferences' }, data }));
  render(<GraphicsSection />);
  return topic;
};

const sentActs = (topic: jest.Mock, type: string) =>
  topic.mock.calls.map(([message]) => message).filter((message) => message.type === `act/${type}`);

test('пример реплики отправляет действие, когда персонаж на карте', () => {
  const topic = renderWith({ runechat_font: 0, runechat_preview_available: true });
  const button = screen.getByText('Показать пример').closest('.Button');
  expect(button?.className).not.toContain('Button--disabled');
  fireEvent.click(screen.getByText('Показать пример'));
  expect(sentActs(topic, 'runechat_preview').length).toBe(1);
  expect(screen.getByText('Шёпот мельче обычной речи, кроме самого мелкого размера')).toBeTruthy();
});

test('в лобби пример неактивен, а у Tiny5 размер не выбирается', () => {
  const topic = renderWith({ runechat_font: 1, runechat_text_size: 1, runechat_preview_available: false });
  const button = screen.getByText('Показать пример').closest('.Button');
  expect(button?.className).toContain('Button--disabled');
  fireEvent.click(screen.getByText('Показать пример'));
  expect(sentActs(topic, 'runechat_preview').length).toBe(0);
  expect(screen.getByText('Доступно, когда персонаж на карте')).toBeTruthy();
  expect(screen.getByText('Для Tiny5 размер не меняется')).toBeTruthy();
  const sizeControl = screen.getByText('Обычный').closest('.Dropdown__control');
  expect(sizeControl?.className).toContain('Button--disabled');
});
