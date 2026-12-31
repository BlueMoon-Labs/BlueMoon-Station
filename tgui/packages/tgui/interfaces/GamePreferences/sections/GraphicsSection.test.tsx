import { fireEvent, render, screen, within } from '@testing-library/react';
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

test.each([
  [0, 'Выключено', 'Максимальное', 4],
  [2, 'Среднее', 'Выключено', 0],
])('затемнение границ при уровне %i меняется независимо от качества света', (level, current, next, value) => {
  const topic = renderWith({ visibility_fade: level, lighting_quality: 0 });
  const row = screen.getByText('Затемнение границ видимости').closest<HTMLElement>('.GamePreferences__row')!;
  fireEvent.click(within(row).getByText(current));
  fireEvent.click(within(row).getByText(next));
  expect(sentActs(topic, 'set_gfx_val').map(message => JSON.parse(message.payload))).toEqual([
    { flag: 'visibility_fade', value },
  ]);
});

test.each([
  [0, 'Выключено', '200 мс', 4],
  [2, '100 мс', 'Выключено', 0],
])('время перехода при уровне %i меняется и без размытия границ', (level, current, next, value) => {
  const topic = renderWith({ visibility_transition: level, visibility_fade: 0, lighting_quality: 0 });
  const row = screen.getByText('Плавность изменения видимости').closest<HTMLElement>('.GamePreferences__row')!;
  fireEvent.click(within(row).getByText(current));
  fireEvent.click(within(row).getByText(next));
  expect(sentActs(topic, 'set_gfx_val').map(message => JSON.parse(message.payload))).toEqual([
    { flag: 'visibility_transition', value },
  ]);
});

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

test('переключатели «Что показывать» шлют свои флаги, а старые флаги не задвоены', () => {
  const topic = renderWith({ chat_on_map: true, runechat_show_whisper: true, see_chat_non_mob: true });
  expect(screen.getAllByText('LOOC').length).toBe(1);
  expect(screen.getAllByText('Эмоуты').length).toBe(1);
  expect(screen.getAllByText('Машины и предметы').length).toBe(1);
  for (const label of ['Шёпот', 'Свои реплики', 'Значки языка и рации', 'Машины и предметы']) {
    fireEvent.click(screen.getByText(label).closest('.GamePreferences__row')!.querySelector('.Button')!);
  }
  const flags = sentActs(topic, 'toggle_gfx').map((message) => JSON.parse(message.payload).flag);
  expect(flags).toEqual(['runechat_show_whisper', 'runechat_show_self', 'runechat_show_icons', 'see_chat_non_mob']);
});

test('свой цвет виден только в режиме «Свой цвет», цвет обводки выключен без обводки', () => {
  renderWith({ runechat_color_mode: 0, runechat_outline: 0 });
  expect(screen.queryByText('Курсив и эмоуты чуть темнее этого цвета')).toBeNull();
  expect(screen.getByText('Обводка выключена')).toBeTruthy();
  const outlineColor = screen.getByText('Чёрная').closest('.Dropdown__control');
  expect(outlineColor?.className).toContain('Button--disabled');
});

test('выбор ширины и ухода уходит в set_runechat_val', () => {
  const topic = renderWith({ runechat_color_mode: 1, runechat_custom_color: '#aabbcc', runechat_width: 1, runechat_exit: 0 });
  expect(screen.getByText('Курсив и эмоуты чуть темнее этого цвета')).toBeTruthy();
  fireEvent.click(screen.getByText('Обычная'));
  fireEvent.click(screen.getByText('Широкая'));
  fireEvent.click(screen.getByText('Угасание'));
  fireEvent.click(screen.getByText('Сжимается'));
  const sent = sentActs(topic, 'set_runechat_val').map((message) => JSON.parse(message.payload));
  expect(sent).toEqual([
    { flag: 'runechat_width', value: 2 },
    { flag: 'runechat_exit', value: 2 },
  ]);
});
