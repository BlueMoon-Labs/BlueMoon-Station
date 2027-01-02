import { fireEvent, render } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { NtosSyndimatic, type SyndimaticData } from './NtosSyndimatic';

const base: SyndimaticData = {
  view: 'compose',
  canWrite: 1,
  canComment: 1,
  canSetNotifications: 1,
  notifications: 1,
  hideNsfw: 0,
  isAdmin: 0,
  hasAdminAccess: 0,
  publishBlocked: 0,
  commentBlocked: 0,
  myProfile: 1,
  captionLimit: 512,
  descriptionLimit: 512,
  reasonLimit: 512,
  feedLimit: 6,
  feedHasMore: 0,
  commentSerial: 0,
  commentSort: 'oldest',
  draftId: 'draft-1',
  page: 1,
  pages: 1,
};

const setup = (data: Partial<SyndimaticData> = {}) => {
  let now = Date.now();
  jest.spyOn(Date, 'now').mockImplementation(() => (now += 100));
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({ config: { interface: 'NtosSyndimatic' }, data: { ...base, ...data } }));
  return { ...render(<NtosSyndimatic />), topic };
};

const sent = (topic: jest.Mock, action: string) => topic.mock.calls
  .map(([message]) => message)
  .filter(message => message.type === `act/${action}`)
  .map(message => JSON.parse(message.payload));

test.each([0, 1])('публикация отправляет числовую отметку NSFW: %s', (nsfw) => {
  const { getByRole, getByText, topic } = setup();
  const checkbox = getByRole('checkbox', { name: 'Контент для взрослых (NSFW)' });
  expect(checkbox.getAttribute('aria-checked')).toBe('false');
  if (nsfw) {
    fireEvent.click(checkbox);
  }
  fireEvent.click(getByText('Опубликовать'));
  expect(sent(topic, 'publish')).toEqual([{ id: 'draft-1', caption: '', nsfw }]);
});

test('у фото профиля нет отметки NSFW и сохранение не публикует пост', () => {
  const { queryByRole, getByText, topic } = setup({ view: 'avatar' });
  expect(queryByRole('checkbox', { name: 'Контент для взрослых (NSFW)' })).toBeNull();
  fireEvent.click(getByText('Сохранить фото'));
  expect(sent(topic, 'save_avatar')).toEqual([{ id: 'draft-1' }]);
  expect(sent(topic, 'publish')).toEqual([]);
});

test.each([0, 1] as const)('фильтр отражает серверное значение %s и запрашивает переключение', (hideNsfw) => {
  const { getByRole, topic } = setup({ view: 'gallery', hideNsfw, posts: [] });
  const checkbox = getByRole('checkbox', { name: 'Скрывать NSFW' });
  expect(checkbox.getAttribute('aria-checked')).toBe(String(!!hideNsfw));
  fireEvent.click(checkbox);
  expect(sent(topic, 'toggle_nsfw')).toEqual([{}]);
});

test.each([0, 1] as const)('галерея показывает метку только для NSFW = %s', (nsfw) => {
  const { queryByText, getByRole } = setup({
    view: 'gallery',
    posts: [{ id: 'post-1', authorId: 'author-1', author: 'Автор', caption: 'Снимок', likes: 0, comments: 0, nsfw }],
  });
  expect(!!queryByText('NSFW')).toBe(!!nsfw);
  const label = `${nsfw ? 'NSFW · ' : ''}Автор · Снимок · Нравится: 0, комментарии: 0`;
  expect(getByRole('button', { name: label })).toBeTruthy();
});
