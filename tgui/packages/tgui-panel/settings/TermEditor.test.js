import { act } from 'react';
import { createRoot } from 'react-dom/client';

import { TermEditor } from './TermEditor';

const mounted = [];

beforeAll(() => {
  globalThis.IS_REACT_ACT_ENVIRONMENT = true;
});

afterEach(() => {
  for (const { root, container } of mounted.splice(0)) {
    act(() => root.unmount());
    container.remove();
  }
});

const render = (value, max = 120) => {
  const changes = [];
  const container = document.createElement('div');
  document.body.appendChild(container);
  const root = createRoot(container);
  const draw = next => act(() => root.render(
    <TermEditor
      value={next}
      max={max}
      onChange={text => {
        changes.push(text);
        draw(text);
      }} />));
  draw(value);
  mounted.push({ root, container });
  const input = () => container.querySelector('.TermEditor__input');
  const type = text => {
    const node = input();
    const setter = Object.getOwnPropertyDescriptor(
      HTMLInputElement.prototype, 'value').set;
    act(() => {
      setter.call(node, text);
      node.dispatchEvent(new Event('input', { bubbles: true }));
    });
  };
  const key = name => act(() => input().dispatchEvent(
    new KeyboardEvent('keydown', { key: name, bubbles: true })));
  const terms = () => [...container.querySelectorAll('.TermEditor__text')]
    .map(node => node.textContent);
  const click = node => act(() => node.dispatchEvent(
    new MouseEvent('click', { bubbles: true })));
  return { container, changes, input, type, key, terms, click };
};

test('a long list wraps as one tag per word', () => {
  const { terms } = render('Геразь, Светлана, Lucius,  , Свет');
  expect(terms()).toEqual(['Геразь', 'Светлана', 'Lucius', 'Свет']);
});

test('enter adds a word, a comma splits a pasted list, repeats are skipped', () => {
  const { type, key, changes, terms, input } = render('кот');
  type('пёс');
  key('Enter');
  expect(changes.at(-1)).toBe('кот,пёс');
  type('Кот, мышь, сыр,');
  expect(changes.at(-1)).toBe('кот,пёс,мышь,сыр');
  expect(terms()).toEqual(['кот', 'пёс', 'мышь', 'сыр']);
  expect(input().value).toBe('');
});

test('a word past the limit is refused and stays in the field', () => {
  const { type, key, changes, container, input } = render('абвгд', 10);
  type('ёжикиии');
  key('Enter');
  expect(changes).toEqual([]);
  expect(input().value).toBe('ёжикиии');
  expect(container.querySelector('.TermEditor__count').textContent)
    .toContain('Не влезает');
});

test('backspace on an empty field and a click on a tag bring the word back to edit', () => {
  const { key, changes, input, terms, container, click } = render('кот,пёс,мышь');
  key('Backspace');
  expect(changes.at(-1)).toBe('кот,пёс');
  expect(input().value).toBe('мышь');
  click(container.querySelectorAll('.TermEditor__text')[0]);
  expect(changes.at(-1)).toBe('пёс,мышь');
  expect(input().value).toBe('кот');
  expect(terms()).toEqual(['пёс', 'мышь']);
});

test('the cross removes a word and one-letter words are marked', () => {
  const { container, changes, click } = render('кот,м,пёс');
  expect(container.querySelectorAll('.TermEditor__term--short').length)
    .toBe(1);
  click(container.querySelectorAll('.TermEditor__remove')[2]);
  expect(changes.at(-1)).toBe('кот,м');
});
