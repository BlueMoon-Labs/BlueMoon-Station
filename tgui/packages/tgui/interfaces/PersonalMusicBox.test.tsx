import { fireEvent, render } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { PersonalMusicBox } from './PersonalMusicBox';

const lyrics = [
  { time: 1, text: 'Начало' },
  { time: 4.5, text: 'Куплет' },
  { time: 10, text: 'Финал' },
];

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
      has_track: 1,
      track_name: 'Песня',
      track_seconds: 60,
      elapsed_seconds: 0,
      volume: 80,
      playing: 0,
      repeat: 1,
      in_hand: 1,
      singing: 0,
      play_ready: 1,
      upload_ready: 1,
      library: [{ index: 2, name: 'Второй трек', duration: 'Минута' }],
      uploads_max: 10,
      lyrics_revision: 3,
      lyrics_max: 300,
      lyric_max_length: 300,
      spacing_max: 120,
      spacing: 2,
      lyrics,
      ...overrides,
    },
  }));
  const view = render(<PersonalMusicBox />);
  const update = (data: object) => {
    store.dispatch(backendUpdate({ data }));
    view.rerender(<PersonalMusicBox />);
  };
  const messages = (type: string) => topic.mock.calls
    .map(([message]) => message)
    .filter((message) => message.type === type)
    .map((message) => JSON.parse(message.payload));
  const sent = (action: string) => messages(`act/${action}`);
  const changeNumber = (index: number, value: string) => {
    const input = view.container.querySelectorAll('.NumberInput .NumberInput__input')[index];
    fireEvent.keyDown(input, { key: 'Enter', target: { value } });
  };
  return { ...view, update, sent, messages, changeNumber };
};

it('размечает вставленный текст целиком, пропуская пустые строки и названия куплетов', () => {
  const { getByPlaceholderText, getByText, changeNumber, sent, update } = setup({ lyrics: [] });
  const text = getByPlaceholderText('Вставьте текст песни целиком');
  fireEvent.paste(text, {
    clipboardData: { getData: () => '[Куплет]\r\n  Раз  \r\n\r\nДва\n[Припев] Три' },
  });
  changeNumber(0, '2.5');
  update({ volume: 55 });
  fireEvent.click(getByText('Второй трек'));
  fireEvent.click(getByText('Играть'));
  expect(sent('select_track')).toEqual([]);
  expect(sent('toggle')).toEqual([]);
  fireEvent.click(getByText('Сохранить'));
  expect(sent('save_lyrics')).toEqual([{
    revision: 3,
    spacing: 2.5,
    lines: [{ time: 0, text: 'Раз' }, { time: 2.5, text: 'Два' }, { time: 5, text: 'Три' }],
  }]);
});

it('сдвигает остаток песни, позволяет править одну отметку и сохраняет ручную разметку при правке текста', () => {
  const { getByText, getByPlaceholderText, changeNumber, sent } = setup();
  changeNumber(1, '6.2');
  fireEvent.click(getByText('Сдвигать следующие строки'));
  changeNumber(0, '2');
  fireEvent.click(getByText('Текст'));
  fireEvent.input(getByPlaceholderText('Вставьте текст песни целиком'), {
    target: { value: 'Вступление\nКуплет\nФинал' },
  });
  fireEvent.click(getByText('Сохранить'));
  expect(sent('save_lyrics')[0].lines).toEqual([
    { time: 2, text: 'Вступление' },
    { time: 6.2, text: 'Куплет' },
    { time: 11.7, text: 'Финал' },
  ]);
});

it('показывает номер строки за концом трека и позволяет исправить разметку без потери остальных строк', () => {
  const { getByText, getByLabelText, changeNumber, sent } = setup();
  changeNumber(1, '55');
  expect(getByText(/Строка 3 выходит за границы/)).toBeTruthy();
  fireEvent.click(getByText('Сохранить'));
  expect(sent('save_lyrics')).toEqual([]);
  fireEvent.click(getByLabelText('Удалить строку 3'));
  fireEvent.click(getByText('Сохранить'));
  expect(sent('save_lyrics')[0].lines).toEqual([lyrics[0], { time: 55, text: 'Куплет' }]);
});

it('связывает JSON и пение с выбранной версией текста, сбрасывает черновик при смене трека', () => {
  const { getByText, getByPlaceholderText, queryByPlaceholderText, sent, update } = setup();
  fireEvent.click(getByText('Импорт JSON'));
  fireEvent.click(getByText('Экспорт JSON'));
  fireEvent.click(getByText('Петь'));
  for (const action of ['import_lyrics', 'export_lyrics', 'toggle_singing']) {
    expect(sent(action)).toEqual([{ revision: 3 }]);
  }
  fireEvent.input(getByPlaceholderText('Строка 1'), { target: { value: 'Черновик' } });
  update({ lyrics_revision: 4, lyrics: [] });
  expect(queryByPlaceholderText('Строка 1')).toBeNull();
  expect((getByPlaceholderText('Вставьте текст песни целиком') as HTMLTextAreaElement).value).toBe('');
  fireEvent.click(getByText('Петь'));
  expect(sent('toggle_singing')).toHaveLength(1);
});

it('во время музыки позволяет вступить и замолчать, не останавливая трек', () => {
  const { getByText, queryByText, sent, update } = setup({ playing: 1, elapsed_seconds: 5, lyrics_revision: 7 });
  expect(queryByText('Сохранить')).toBeNull();
  expect(getByText('00:05 / 01:00')).toBeTruthy();
  expect(getByText('Куплет').closest('.color-good')).toBeTruthy();
  fireEvent.click(getByText('Петь'));
  expect(sent('toggle_singing')).toEqual([{ revision: 7 }]);
  update({ singing: 1, elapsed_seconds: 0 });
  expect(getByText('Вы поёте')).toBeTruthy();
  expect(getByText('Куплет').closest('.color-good')).toBeNull();
  fireEvent.click(getByText('Повтор'));
  fireEvent.click(getByText('Не петь'));
  expect(sent('toggle_singing')).toHaveLength(2);
  expect(sent('toggle')).toEqual([]);
});

it('без шкатулки в руке скрывает редактор и блокирует пение', () => {
  const { getByText, queryByText, sent } = setup({ in_hand: 0 });
  expect(queryByText('Импорт JSON')).toBeNull();
  fireEvent.click(getByText('Петь'));
  expect(sent('toggle_singing')).toEqual([]);
});

it('отменяет вставку вместе с новой разметкой и не возвращает отменённый текст при смене интервала', () => {
  const { getByText, getByPlaceholderText, changeNumber, sent } = setup();
  fireEvent.click(getByText('Текст'));
  const field = getByPlaceholderText('Вставьте текст песни целиком') as HTMLTextAreaElement;
  fireEvent.focus(field);
  fireEvent.input(field, { target: { value: 'Отменённый черновик' } });
  fireEvent.blur(field);
  fireEvent.click(getByText('Отменить'));
  changeNumber(0, '3');
  expect(field.value).toBe('Начало\nКуплет\nФинал');
  fireEvent.click(getByText('Сохранить'));
  expect(sent('save_lyrics')[0].lines.map((line: { time: number }) => line.time)).toEqual([1, 4, 7]);
});

it('передаёт длинный русский текст штатными частями и не запускает музыку при отправке', () => {
  const { getByText, getByPlaceholderText, sent, messages } = setup({ lyrics: [], track_seconds: 300 });
  const text = Array.from({ length: 100 }, (_, i) => `Строка песни ${i}`).join('\n');
  fireEvent.input(getByPlaceholderText('Вставьте текст песни целиком'), { target: { value: text } });
  fireEvent.click(getByText('Сохранить'));
  expect(sent('save_lyrics')).toEqual([]);
  const [request] = messages('oversizedPayloadRequest');
  expect(request.type).toBe('act/save_lyrics');
  expect(request.chunkCount).toBeGreaterThan(1);
  fireEvent.click(getByText('Играть'));
  expect(sent('toggle')).toEqual([]);
});
