import { fireEvent, render } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { SpeechManner } from './SpeechManner';

const base = {
  groups: ['Состояние', 'Голос'],
  manners: [
    {
      id: 'drunk',
      name: 'Пьяно',
      desc: 'Язык заплетается.',
      group: 'Состояние',
      has_filter: 1,
      has_spans: 1,
      example: 'Слушай, правда.',
      example_distorted: 'Слуушай, правда.',
    },
    {
      id: 'hoarse',
      name: 'Хрипло',
      desc: 'Сорванный голос.',
      group: 'Голос',
      has_filter: 0,
      has_spans: 1,
      example: 'Слушай, правда.',
      example_distorted: 'Слушай, правда.',
    },
    {
      id: 'lisp',
      name: 'Шепеляво',
      desc: 'Шпашибо.',
      group: 'Голос',
      has_filter: 1,
      has_spans: 0,
      example: 'Спасибо.',
      example_distorted: 'Шпашибо.',
    },
  ],
  selected: null,
  distort: 1,
  once: 0,
};

const setup = (data = {}) => {
  let now = Date.now();
  jest.spyOn(Date, 'now').mockImplementation(() => (now += 100));
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({ config: { interface: 'SpeechManner' }, data: { ...base, ...data } }));
  return { ...render(<SpeechManner />), topic };
};

const sent = (topic: jest.Mock) =>
  topic.mock.calls
    .map(([message]) => message)
    .filter((message) => message.type?.startsWith('act/'))
    .map((message) => [message.type, message.payload ? JSON.parse(message.payload) : {}]);

describe('SpeechManner', () => {
  test('манеры по группам, пример искажения только у манер с фильтром', () => {
    const { container } = setup();
    const content = container.textContent || '';
    expect(content).toContain('Состояние');
    expect(content).toContain('Голос');
    expect(content).toContain('Как обычно');
    expect(content).toContain('«Слуушай, правда.»');
    expect(content.match(/«Слушай, правда\.»/g)).toHaveLength(1);
  });

  test('без искажения пример не показывается, выбранная манера в шапке', () => {
    const { container } = setup({ distort: 0, selected: 'hoarse', once: 1 });
    const content = container.textContent || '';
    expect(content).not.toContain('«Слуушай, правда.»');
    expect(content).toContain('Следующую реплику вы скажете');
  });

  test('манера без оформления при выключенном искажении помечена как неслышная', () => {
    const note = 'Без «Искажать слова» эту манеру не слышно.';
    const silent = setup({ distort: 0, selected: 'lisp' }).container.textContent || '';
    expect(silent.split(note)).toHaveLength(3);
    const audible = setup({ distort: 1, selected: 'lisp' }).container.textContent || '';
    expect(audible).not.toContain(note);
  });

  test('кнопки шлют select с id, clear и переключатели', () => {
    const { getByText, topic } = setup();
    fireEvent.click(getByText('Пьяно'));
    fireEvent.click(getByText('Обычная речь'));
    fireEvent.click(getByText('Искажать слова'));
    fireEvent.click(getByText('Только следующая реплика'));
    expect(sent(topic)).toEqual([
      ['act/select', { id: 'drunk' }],
      ['act/clear', {}],
      ['act/toggle_distort', {}],
      ['act/toggle_once', {}],
    ]);
  });
});
