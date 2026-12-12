import { fireEvent, render } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { PersonalMusicBox } from './PersonalMusicBox';

const setup = (overrides = {}) => {
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(
    combineReducers({ backend: backendReducer, debug: debugReducer }),
  );
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'PersonalMusicBox' },
    data: {
      playing: false,
      repeat: true,
      has_track: true,
      track_id: 'track-one',
      track_name: 'Первая песня',
      track_duration: 'Минута',
      track_seconds: 60,
      volume: 100,
      in_hand: true,
      play_ready: true,
      upload_ready: true,
      library: [],
      uploads_max: 10,
      lyrics: [{ time: 5, text: '%Первая строка' }],
      lyrics_max: 300,
      lyric_max_length: 300,
      singing: false,
      singing_self: false,
      importing_lyrics: false,
      ...overrides,
    },
  }));
  return { ...render(<PersonalMusicBox />), topic };
};

const sent = (topic: jest.Mock, action: string) => topic.mock.calls
  .map(([message]) => message)
  .filter((message) => message.type === `act/${action}`)
  .map((message) => JSON.parse(message.payload));

it('добавляет строку с префиксом пения и привязкой к выбранному треку', () => {
  const { getByPlaceholderText, getByText, topic } = setup();
  const input = getByPlaceholderText('%Текст строки') as HTMLInputElement;
  expect(input.value).toBe('%');
  fireEvent.input(input, { target: { value: '%Новая строка' } });
  fireEvent.click(getByText('Добавить строку'));
  expect(sent(topic, 'save_lyric')).toEqual([
    { track_id: 'track-one', index: 0, time: 0, text: '%Новая строка' },
  ]);
});

it('редактирует время и текст существующей строки и удаляет её', () => {
  const { container, getByPlaceholderText, getByText, topic } = setup();
  const buttons = container.querySelectorAll('.Button');
  const edit = Array.from(buttons).find((button) => button.querySelector('.fa-pen'))!;
  fireEvent.click(edit);
  const input = getByPlaceholderText('%Текст строки') as HTMLInputElement;
  expect(input.value).toBe('%Первая строка');
  fireEvent.input(input, { target: { value: '%Новый припев' } });
  fireEvent.click(getByText('Сохранить строку'));
  expect(sent(topic, 'save_lyric')).toEqual([
    { track_id: 'track-one', index: 1, time: 5, text: '%Новый припев' },
  ]);
  const remove = Array.from(buttons).find((button) => button.querySelector('.fa-trash'))!;
  fireEvent.click(remove);
  expect(sent(topic, 'remove_lyric')).toEqual([{ track_id: 'track-one', index: 1 }]);
});

it('передаёт действия импорта, экспорта и добровольного пения', () => {
  const { getByText, topic } = setup();
  fireEvent.click(getByText('Импорт JSON'));
  fireEvent.click(getByText('Экспорт JSON'));
  fireEvent.click(getByText('Петь'));
  expect(sent(topic, 'import_lyrics')).toEqual([{ track_id: 'track-one' }]);
  expect(sent(topic, 'export_lyrics')).toEqual([{}]);
  expect(sent(topic, 'toggle_singing')).toEqual([{}]);
});

it('во время воспроизведения блокирует редактор и импорт, сохраняя управление пением', () => {
  const { getByText, queryByPlaceholderText, topic } = setup({ playing: true });
  expect(queryByPlaceholderText('%Текст строки')).toBeNull();
  fireEvent.click(getByText('Импорт JSON'));
  expect(sent(topic, 'import_lyrics')).toEqual([]);
  fireEvent.click(getByText('Петь'));
  expect(sent(topic, 'toggle_singing')).toEqual([{}]);
});

it.each([0, 1])('не выводит лишние нули с числовыми флагами DM (in_hand=%s)', (in_hand) => {
  const { container } = setup({ playing: 0, in_hand });
  const walker = document.createTreeWalker(container, NodeFilter.SHOW_TEXT);
  const zeros: string[] = [];
  while (walker.nextNode()) {
    if (walker.currentNode.textContent?.trim() === '0') {
      zeros.push(walker.currentNode.parentElement?.className || '');
    }
  }
  expect(zeros).toEqual([]);
});
