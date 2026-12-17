import { act, fireEvent, render, waitFor } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { NtosDoom } from './NtosDoom';
import { readSaves, readWad, writeSaves } from './NtosDoom/storage';

jest.mock('./NtosDoom/storage', () => ({
  ...jest.requireActual('./NtosDoom/storage'),
  readWad: jest.fn(),
  readSaves: jest.fn(),
  writeSaves: jest.fn(),
}));

beforeEach(() => {
  jest.mocked(readWad).mockResolvedValue(undefined);
  jest.mocked(readSaves).mockResolvedValue([]);
  jest.mocked(writeSaves).mockResolvedValue([]);
  (global as any).Byond = {
    winset: jest.fn(),
    winget: jest.fn().mockResolvedValue(undefined),
    topic: jest.fn(),
  };
});

const setup = (arcade = false) => {
  const store = createStore(
    combineReducers({ backend: backendReducer, debug: debugReducer })
  );
  setGlobalStore(store);
  store.dispatch(
    backendUpdate({ config: { interface: 'NtosDoom' }, data: { arcade } })
  );
  return render(<NtosDoom />);
};

test('shareware starts without a WAD and destroys the engine frame when leaving the game', async () => {
  const ui = setup();
  const play = ui.getByRole('button', { name: 'Играть в DOOM Shareware' });
  await waitFor(() => expect(play.getAttribute('aria-disabled')).toBeNull());
  fireEvent.click(play);
  await waitFor(() =>
    expect(ui.container.querySelector('iframe')).not.toBeNull()
  );
  const source = ui.container.querySelector('iframe')!.contentWindow!;
  fireEvent.click(ui.getByRole('button', { name: 'В меню' }));
  act(() =>
    window.dispatchEvent(
      new MessageEvent('message', { source, data: { doom: 'flushed' } })
    )
  );
  await waitFor(() => expect(ui.container.querySelector('iframe')).toBeNull());
});

test('arcade cabinet uses a standalone window without PDA controls', async () => {
  const ui = setup(true);
  await waitFor(() => expect(readWad).toHaveBeenCalledWith());
  expect(ui.container.querySelector('.Window')).not.toBeNull();
  expect(ui.container.querySelector('.NtosWindow')).toBeNull();
  expect(ui.queryByRole('button', { name: 'Power off' })).toBeNull();
  const play = ui.getByRole('button', { name: 'Играть в DOOM Shareware' });
  await waitFor(() => expect(play.getAttribute('aria-disabled')).toBeNull());
  fireEvent.click(play);
  await waitFor(() =>
    expect(ui.container.querySelector('iframe')).not.toBeNull()
  );
});

test('only the current engine frame can persist bounded native save slots', async () => {
  const ui = setup();
  const play = ui.getByRole('button', { name: 'Играть в DOOM Shareware' });
  await waitFor(() => expect(play.getAttribute('aria-disabled')).toBeNull());
  fireEvent.click(play);
  await waitFor(() =>
    expect(ui.container.querySelector('iframe')).not.toBeNull()
  );
  const source = ui.container.querySelector('iframe')!.contentWindow!;
  const save = {
    doom: 'save',
    name: 'doomsav0.dsg',
    bytes: new Uint8Array([1, 2, 3]),
  };
  act(() =>
    window.dispatchEvent(
      new MessageEvent('message', { source: window, data: save })
    )
  );
  act(() =>
    window.dispatchEvent(
      new MessageEvent('message', {
        source,
        data: { ...save, name: '../escape.dsg' },
      })
    )
  );
  expect(writeSaves).not.toHaveBeenCalled();
  act(() =>
    window.dispatchEvent(new MessageEvent('message', { source, data: save }))
  );
  expect(writeSaves).toHaveBeenCalledWith('doom-shareware-1.9', [
    { name: 'doomsav0.dsg', bytes: save.bytes },
  ]);
});

test.each([false, true])('cabinet playtime respects pauses with arcade=%s', async (arcade) => {
  const ui = setup(arcade);
  const topic = (global as any).Byond.topic;
  const playingCalls = () =>
    topic.mock.calls.filter(([message]) => message.type === 'act/playing').length;
  const play = ui.getByRole('button', { name: 'Играть в DOOM Shareware' });
  await waitFor(() => expect(play.getAttribute('aria-disabled')).toBeNull());
  fireEvent.click(play);
  await waitFor(() =>
    expect(ui.container.querySelector('iframe')).not.toBeNull()
  );
  expect(playingCalls()).toBe(0);
  const source = ui.container.querySelector('iframe')!.contentWindow!;
  const send = (data: object) =>
    act(() => {
      window.dispatchEvent(new MessageEvent('message', { source, data }));
    });
  jest.useFakeTimers();
  try {
    send({ doom: 'running' });
    expect(playingCalls()).toBe(arcade ? 1 : 0);
    act(() => jest.advanceTimersByTime(10000));
    expect(playingCalls()).toBe(arcade ? 2 : 0);
    send({ doom: 'paused', value: true });
    if (arcade) {
      expect(topic).toHaveBeenLastCalledWith(
        expect.objectContaining({ type: 'act/stop_playing' })
      );
    }
    act(() => jest.advanceTimersByTime(30000));
    expect(playingCalls()).toBe(arcade ? 2 : 0);
    send({ doom: 'paused', value: false });
    expect(playingCalls()).toBe(arcade ? 3 : 0);
    ui.unmount();
    act(() => jest.advanceTimersByTime(30000));
    expect(playingCalls()).toBe(arcade ? 3 : 0);
  } finally {
    jest.useRealTimers();
  }
});
