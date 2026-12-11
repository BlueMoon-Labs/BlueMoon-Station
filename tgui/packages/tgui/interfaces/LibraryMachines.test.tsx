import { fireEvent, render } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { LibraryCheckout } from './LibraryCheckout';
import { LibraryScanner } from './LibraryScanner';

const book = { title: 'Звёздный атлас', author: 'Иван', content: '<b>Орион</b><script>bad()</script>', readable: 1 };
const checkoutData = {
  inventory: [], checkouts: [], book: '', recipient: '', period: 5,
  checkout_date: 10, due_date: 15, connected: 1, archive_loaded: 0, archive_error: null,
  archive_books: [], page: 1, pages: 0, results: 0,
  search_title: '', search_author: '', search_category: 'Any',
  categories: ['Fiction', 'Non-Fiction', 'Adult', 'Reference', 'Religion'], scanner: 1, scan: null,
  upload_category: 'Fiction', preview: null, emagged: 0, printing: 0,
  admin: 0, manuals: [], notice: null,
};

const setup = (name: string, data: Record<string, unknown>) => {
  let now = Date.now();
  jest.spyOn(Date, 'now').mockImplementation(() => (now += 100));
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({ config: { interface: name }, data }));
  return topic;
};

const sent = (topic: jest.Mock, action: string) => topic.mock.calls
  .map(([message]) => message)
  .filter((message) => message.type === `act/${action}`)
  .map((message) => JSON.parse(message.payload));

test('книгу можно извлечь до сканирования', () => {
  const topic = setup('LibraryScanner', { books: [book.title], scan: null });
  const ui = render(<LibraryScanner />);
  fireEvent.click(ui.getByText('Извлечь'));
  expect(sent(topic, 'eject')).toEqual([{}]);
  fireEvent.click(ui.getByText('Сканировать'));
  expect(sent(topic, 'scan')).toEqual([{}]);
});

test('пустой сканер не отправляет действия сканирования или извлечения', () => {
  const topic = setup('LibraryScanner', { books: [], scan: null });
  const ui = render(<LibraryScanner />);
  fireEvent.click(ui.getByText('Извлечь'));
  fireEvent.click(ui.getByText('Сканировать'));
  expect(sent(topic, 'eject')).toEqual([]);
  expect(sent(topic, 'scan')).toEqual([]);
});

test('превью скана сохраняет разметку и удаляет скрипты', () => {
  setup('LibraryScanner', { books: [], scan: book });
  const ui = render(<LibraryScanner />);
  expect(ui.getByText('Орион').tagName).toBe('B');
  expect(ui.container.querySelector('script')).toBeNull();
  expect(ui.container.textContent).toContain('Автор: Иван');
});

test('возврат просроченной книги отправляет ссылку на запись выдачи', () => {
  const topic = setup('LibraryCheckout', { ...checkoutData, checkouts: [
    { ref: 'loan-17', title: book.title, recipient: 'Анна', taken: 8, due: -3, overdue: 1 },
  ] });
  const ui = render(<LibraryCheckout />);
  fireEvent.click(ui.getByText('Выдача'));
  expect(ui.container.textContent).toContain('Просрочена на 3 мин.');
  fireEvent.click(ui.getByText('Принять'));
  expect(sent(topic, 'checkin')).toEqual([{ ref: 'loan-17' }]);
  fireEvent.click(ui.getByText('Зарегистрировать выдачу'));
  expect(sent(topic, 'checkout')).toEqual([]);
});

test('поиск передаёт введённые фильтры архива', () => {
  const topic = setup('LibraryCheckout', checkoutData);
  const ui = render(<LibraryCheckout />);
  fireEvent.click(ui.getByText('Архив'));
  const inputs = ui.container.querySelectorAll('input');
  fireEvent.input(inputs[0], { target: { value: 'Звёздный' } });
  fireEvent.input(inputs[1], { target: { value: 'Иван' } });
  fireEvent.click(ui.getByText('Найти'));
  expect(sent(topic, 'search')).toEqual([{ title: 'Звёздный', author: 'Иван', category: 'Any' }]);
});

test('руководства печатаются без БД, запрещённые скрыты', () => {
  const topic = setup('LibraryCheckout', { ...checkoutData, connected: 0, manuals: [
    { id: 'M3', title: 'Инженерное руководство', forbidden: 0 },
    { id: 'M4', title: 'Секретное руководство', forbidden: 2 },
  ] });
  const ui = render(<LibraryCheckout />);
  fireEvent.click(ui.getByText('Печать'));
  expect(ui.queryByText('Секретное руководство')).toBeNull();
  fireEvent.click(ui.getByText('Инженерное руководство'));
  expect(sent(topic, 'order')).toEqual([{ id: 'M3' }]);
});

test('без связи с архивом превью загрузки доступно, отправка отключена', () => {
  const topic = setup('LibraryCheckout', { ...checkoutData, connected: 0, scan: book });
  const ui = render(<LibraryCheckout />);
  fireEvent.click(ui.getByText('Загрузка'));
  expect(ui.getByText('Орион')).toBeTruthy();
  fireEvent.click(ui.getByText('Загрузить в архив'));
  expect(sent(topic, 'upload')).toEqual([]);
});

test('русские подписи категорий отправляют исходные значения протокола', () => {
  const topic = setup('LibraryCheckout', { ...checkoutData, scan: book });
  const ui = render(<LibraryCheckout />);
  fireEvent.click(ui.getByText('Архив'));
  expect(ui.getByText('Любая')).toBeTruthy();
  fireEvent.click(ui.container.querySelector('.Dropdown__control'));
  fireEvent.click(ui.getByText('Документальная литература'));
  fireEvent.click(ui.getByText('Найти'));
  expect(sent(topic, 'search')).toEqual([{ title: '', author: '', category: 'Non-Fiction' }]);

  fireEvent.click(ui.getByText('Загрузка'));
  expect(ui.getByText('Художественная литература')).toBeTruthy();
  fireEvent.click(ui.container.querySelector('.Dropdown__control'));
  fireEvent.click(ui.getByText('Справочники'));
  expect(sent(topic, 'set_upload_category')).toEqual([{ value: 'Reference' }]);
});

test('таблица архива показывает русскую категорию', () => {
  setup('LibraryCheckout', { ...checkoutData, archive_loaded: 1, results: 1, pages: 1, archive_books: [
    { id: '17', title: book.title, author: book.author, category: 'Religion', ckey: 'writer', flagged: 0 },
  ] });
  const ui = render(<LibraryCheckout />);
  fireEvent.click(ui.getByText('Архив'));
  expect(ui.getByText('Религия')).toBeTruthy();
  expect(ui.queryByText('Religion')).toBeNull();
});

test('ошибка загрузки архива не выглядит пустой выдачей и допускает повторный поиск', () => {
  const topic = setup('LibraryCheckout', { ...checkoutData, archive_error: 'Не удалось загрузить архив. Повторите поиск.' });
  const ui = render(<LibraryCheckout />);
  fireEvent.click(ui.getByText('Архив'));
  expect(ui.getByText('Не удалось загрузить архив. Повторите поиск.')).toBeTruthy();
  expect(ui.queryByText('Книги не найдены.')).toBeNull();
  fireEvent.click(ui.getByText('Найти'));
  expect(sent(topic, 'search')).toHaveLength(1);
});

test('недоступное чтение отличается от пустой книги в сканере', () => {
  setup('LibraryScanner', { books: [], scan: { ...book, content: '', readable: 0 } });
  const ui = render(<LibraryScanner />);
  expect(ui.getByText('Вы не можете прочитать содержимое книги.')).toBeTruthy();
  expect(ui.queryByText('Книга пуста.')).toBeNull();
});
