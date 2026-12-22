import {
  backendCreatePayloadQueue,
  backendRemovePayloadQueue,
  sendMessage,
} from 'tgui/backend';

import { MESSAGE_TYPES } from './chat/constants';
import {
  flushSaveToServer,
  forgetSentState,
  PANEL_STATE_MAX_BYTES,
  scheduleSaveToServer,
  serverStateMiddleware,
  utf8Length,
} from './serverState';
import { CHANNEL_TYPES, GAME_EFFECTS, MESSAGE_STYLE_ANIMATIONS, MESSAGE_STYLE_FONTS, MESSAGE_STYLES, TYPE_ANIM_KEYFRAMES } from './settings/constants';
import { createHighlightSet, FILTER_TEXT_MAX, HIGHLIGHT_SET_LIMIT, HIGHLIGHT_TEXT_MAX, sanitizeHighlightSets } from './settings/highlightSets';
import { RADIO_JOB_IDS } from './settings/radioJobs';
import { settingsReducer } from './settings/reducer';
import { PRESETS_MAX_BYTES } from './settings/userPresets';

jest.mock('tgui/backend', () => ({
  backendCreatePayloadQueue: jest.fn(payload => ({
    type: 'backend/createPayloadQueue',
    payload,
  })),
  backendRemovePayloadQueue: jest.fn(payload => ({
    type: 'backend/removePayloadQueue',
    payload,
  })),
  selectBackend: state => state.backend,
  sendMessage: jest.fn(),
}));

const createStore = ({
  dispatch = jest.fn(),
  highlightText = '',
  queues = {},
  serverSaveError = 0,
} = {}) => ({
  dispatch,
  getState: () => ({
    backend: {
      outgoingPayloadQueues: queues,
    },
    settings: {
      version: 1,
      theme: 'default',
      view: {
        visible: false,
        serverSaveError,
      },
      highlightText,
      highlightColor: '#ffdd44',
    },
    chat: {
      version: 5,
      currentPageId: 'page-main',
      pages: ['page-main'],
      pageById: {
        'page-main': {
          id: 'page-main',
          name: 'Main',
          acceptedTypes: {
            system: true,
            ooc: false,
          },
          unreadCount: 2,
          createdAt: 123,
        },
      },
    },
  }),
});

describe('tgui panel serverState', () => {
  let dateNowSpy;

  beforeEach(() => {
    jest.clearAllMocks();
    forgetSentState();
    backendCreatePayloadQueue.mockImplementation(payload => ({
      type: 'backend/createPayloadQueue',
      payload,
    }));
    backendRemovePayloadQueue.mockImplementation(payload => ({
      type: 'backend/removePayloadQueue',
      payload,
    }));
    dateNowSpy = jest.spyOn(Date, 'now').mockReturnValue(1234);
    window.__windowId__ = 'browseroutput';
    global.Byond = {
      topic: jest.fn(),
    };
  });

  afterEach(() => {
    dateNowSpy.mockRestore();
  });

  test('sends compact panel state directly when it fits into a BYOND topic URL', () => {
    const store = createStore({
      highlightText: 'foo',
    });

    flushSaveToServer(store);

    expect(global.Byond.topic).toHaveBeenCalledTimes(1);
    expect(sendMessage).not.toHaveBeenCalled();

    const message = global.Byond.topic.mock.calls[0][0];
    expect(message).toEqual(expect.objectContaining({
      tgui: 1,
      window_id: 'browseroutput',
      type: 'panel/state_set',
    }));
    expect(message).not.toHaveProperty('payload');

    const state = JSON.parse(message.panel_state);
    expect(state.settings.highlightText).toBe('foo');
    expect(state.settings).not.toHaveProperty('theme');
    expect(state.settings).not.toHaveProperty('view');
    expect(state.chat.pageById['0'].acceptedTypes).toEqual(['system']);
  });

  // Раунд 10137: 6230 синхронных записей савфайла на 32.8 с полной заморозки процесса,
  // 30-34% всего дрифта тик-спайков. Серверный гард "состояние не изменилось - не пиши"
  // не мог сработать никогда, потому что savedAt рос на каждой сборке payload'а и
  // строка всегда отличалась.
  test('counts bytes like BYOND length()', () => {
    expect(utf8Length('abc')).toBe(3);
    expect(utf8Length('Жук')).toBe(6);
    expect(utf8Length('\u20ac')).toBe(3);
    expect(utf8Length('\ud83d\ude00')).toBe(4);
  });

  test('a state over the server limit is not sent and shows the warning', () => {
    const dispatch = jest.fn();
    const store = createStore({ dispatch, highlightText: 'Ж'.repeat(8200) });

    flushSaveToServer(store);

    expect(global.Byond.topic).not.toHaveBeenCalled();
    expect(backendCreatePayloadQueue).not.toHaveBeenCalled();
    expect(dispatch).toHaveBeenCalledTimes(1);
    const { type, payload } = dispatch.mock.calls[0][0];
    expect(type).toBe('settings/serverSaveError');
    expect(payload).toBeGreaterThan(PANEL_STATE_MAX_BYTES);
  });

  test('a state that fits clears the warning and goes out', () => {
    const dispatch = jest.fn();
    const store = createStore({ dispatch, serverSaveError: 20000 });

    flushSaveToServer(store);

    expect(dispatch).toHaveBeenCalledWith({
      type: 'settings/serverSaveError', payload: 0 });
    expect(global.Byond.topic).toHaveBeenCalledTimes(1);
  });

  test('no clearing dispatch while there is nothing to clear', () => {
    const dispatch = jest.fn();
    flushSaveToServer(createStore({ dispatch }));
    expect(dispatch).not.toHaveBeenCalled();
  });

  test('skips the round trip when the persisted state has not changed', () => {
    const store = createStore({
      highlightText: 'unchanged-marker',
    });

    flushSaveToServer(store);
    expect(global.Byond.topic).toHaveBeenCalledTimes(1);
    const first = JSON.parse(global.Byond.topic.mock.calls[0][0].panel_state);

    flushSaveToServer(store);
    expect(global.Byond.topic).toHaveBeenCalledTimes(1);

    const changed = createStore({
      highlightText: 'changed-marker',
    });
    flushSaveToServer(changed);
    expect(global.Byond.topic).toHaveBeenCalledTimes(2);

    // savedAt обязан остаться монотонным по фактически отправленным состояниям:
    // на нём стоит выбор свежей копии между сервером и браузерным хранилищем.
    const second = JSON.parse(global.Byond.topic.mock.calls[1][0].panel_state);
    expect(second.savedAt).toBe(first.savedAt + 1);
  });

  test('chunks large panel state so long highlight lists avoid HTTP fallback', () => {
    const dispatch = jest.fn();
    const store = createStore({
      dispatch,
      highlightText: 'Ж'.repeat(600),
    });

    flushSaveToServer(store);

    expect(global.Byond.topic).not.toHaveBeenCalled();
    expect(backendCreatePayloadQueue).toHaveBeenCalledTimes(1);
    expect(dispatch).toHaveBeenCalledTimes(1);

    const queuePayload = backendCreatePayloadQueue.mock.calls[0][0];
    expect(queuePayload.id).toMatch(/^panel-state-1234-/);
    expect(queuePayload.chunks.length).toBeGreaterThan(1);
    // Тот же бюджет, что CHUNK_ENCODED_SIZE в serverState.js и CHUNK_BUDGET в tgui/backend.ts.
    expect(queuePayload.chunks.every(
      chunk => encodeURIComponent(chunk).length <= 900,
    )).toBe(true);

    expect(dispatch).toHaveBeenCalledWith({
      type: 'backend/createPayloadQueue',
      payload: queuePayload,
    });
    expect(sendMessage).toHaveBeenCalledWith({
      type: 'oversizedPayloadRequest',
      payload: {
        type: 'panel/state_set',
        id: queuePayload.id,
        chunkCount: queuePayload.chunks.length,
      },
    });

    // Чанки везут само состояние, без обёртки, экранирующей каждую кавычку.
    const state = JSON.parse(queuePayload.chunks.join(''));
    expect(state.settings.highlightText).toBe('Ж'.repeat(600));
  });

  // Раунд 10628: новое сохранение уходило, пока предыдущее ещё ехало по чанкам; передачи
  // копились на сервере, упирались в лимит в три одновременные, и он отвергал все следующие.
  test('waits for the chunked transfer in flight before sending a newer state', () => {
    jest.useFakeTimers();
    const queues = {};
    const dispatch = jest.fn(action => {
      if (action.type === 'backend/createPayloadQueue') {
        queues[action.payload.id] = { chunks: action.payload.chunks, acked: 0 };
      }
    });
    const large = createStore({ dispatch, queues, highlightText: 'Ж'.repeat(600) });
    flushSaveToServer(large);
    expect(sendMessage).toHaveBeenCalledTimes(1);
    const { id } = backendCreatePayloadQueue.mock.calls[0][0];

    const newer = createStore({ dispatch, queues, highlightText: 'newer-marker' });
    flushSaveToServer(newer);
    jest.advanceTimersByTime(3000);
    expect(global.Byond.topic).not.toHaveBeenCalled();

    delete queues[id];
    jest.advanceTimersByTime(3000);
    expect(global.Byond.topic).toHaveBeenCalledTimes(1);
    const state = JSON.parse(global.Byond.topic.mock.calls[0][0].panel_state);
    expect(state.settings.highlightText).toBe('newer-marker');
    jest.useRealTimers();
  });

  test('resends a refused panel state, but gives up after a few refusals', () => {
    jest.useFakeTimers();
    const store = createStore({ highlightText: 'Ж'.repeat(600) });
    const next = jest.fn();
    const refuse = () => {
      const calls = backendCreatePayloadQueue.mock.calls;
      const { id } = calls[calls.length - 1][0];
      serverStateMiddleware(store)(next)({
        type: 'oversizePayloadResponse',
        payload: { allow: 0, id },
      });
    };

    scheduleSaveToServer(store);
    jest.advanceTimersByTime(3000);
    expect(backendCreatePayloadQueue).toHaveBeenCalledTimes(1);
    for (let i = 0; i < 3; i++) {
      refuse();
      jest.advanceTimersByTime(3000);
      expect(backendCreatePayloadQueue).toHaveBeenCalledTimes(i + 2);
    }
    refuse();
    jest.advanceTimersByTime(3000);
    expect(backendCreatePayloadQueue).toHaveBeenCalledTimes(4);
    expect(next).toHaveBeenCalledTimes(4);
    jest.useRealTimers();
  });

  test('ignores refusals of payloads that are not panel state', () => {
    jest.useFakeTimers();
    const store = createStore({ highlightText: 'other-payload-marker' });
    flushSaveToServer(store);
    expect(global.Byond.topic).toHaveBeenCalledTimes(1);
    serverStateMiddleware(store)(jest.fn())({
      type: 'payloadDropped',
      payload: { id: 'some-window-input' },
    });
    jest.advanceTimersByTime(3000);
    expect(global.Byond.topic).toHaveBeenCalledTimes(1);
    jest.useRealTimers();
  });

  const createChunkedStore = () => {
    const queues = {};
    const dispatch = jest.fn(action => {
      if (action.type === 'backend/createPayloadQueue') {
        queues[action.payload.id] = { chunks: action.payload.chunks, acked: 0 };
      }
      if (action.type === 'backend/removePayloadQueue') {
        delete queues[action.payload.id];
      }
    });
    return createStore({ dispatch, queues, highlightText: 'Ж'.repeat(600) });
  };

  test('resends the same state after a stale chunked transfer is dropped', () => {
    const store = createChunkedStore();
    flushSaveToServer(store);
    expect(backendCreatePayloadQueue).toHaveBeenCalledTimes(1);

    dateNowSpy.mockReturnValue(1234 + 36000);
    flushSaveToServer(store);
    expect(backendCreatePayloadQueue).toHaveBeenCalledTimes(2);
    const { chunks } = backendCreatePayloadQueue.mock.calls[1][0];
    expect(JSON.parse(chunks.join('')).settings.highlightText).toBe('Ж'.repeat(600));
  });

  test('counts the stale timeout from the last acknowledged chunk', () => {
    // Фейковые таймеры подменяют Date целиком, шпион на Date.now тут не действует.
    dateNowSpy.mockRestore();
    jest.useFakeTimers({ now: 1234 });
    const store = createChunkedStore();
    flushSaveToServer(store);
    const { id } = backendCreatePayloadQueue.mock.calls[0][0];

    jest.setSystemTime(1234 + 30000);
    serverStateMiddleware(store)(jest.fn())({
      type: 'acknowlegePayloadChunk',
      payload: { id },
    });

    jest.setSystemTime(1234 + 60000);
    flushSaveToServer(store);
    expect(backendCreatePayloadQueue).toHaveBeenCalledTimes(1);
    jest.clearAllTimers();
    jest.useRealTimers();
  });

  // Дедупликация помечает тело отправленным ДО того, как транспорт отработал. Если отправка
  // упала, отметку надо снять: иначе повторный вызов с тем же состоянием будет отброшен как
  // дубликат, и на сервер не уедет ничего до следующей правки настроек.
  test('resends the same state after the server pushed its own panel/state', () => {
    const store = createStore({
      highlightText: 'reconnect-marker',
    });

    flushSaveToServer(store);
    expect(global.Byond.topic).toHaveBeenCalledTimes(1);

    // Сервер прислал состояние (реконнект): что у него на самом деле лежит, клиент не
    // знает, поэтому следующая сборка обязана уйти даже без изменений.
    forgetSentState();
    flushSaveToServer(store);
    expect(global.Byond.topic).toHaveBeenCalledTimes(2);

    flushSaveToServer(store);
    expect(global.Byond.topic).toHaveBeenCalledTimes(2);
  });

  test('resends the same state after a failed transport instead of skipping it as a duplicate', () => {
    const store = createStore({
      highlightText: 'transport-failure-marker',
    });
    const consoleSpy = jest.spyOn(console, 'error').mockImplementation(() => {});

    global.Byond.topic.mockImplementationOnce(() => {
      throw new Error('topic transport failed');
    });

    flushSaveToServer(store);
    expect(global.Byond.topic).toHaveBeenCalledTimes(1);
    expect(consoleSpy).toHaveBeenCalled();

    flushSaveToServer(store);
    expect(global.Byond.topic).toHaveBeenCalledTimes(2);

    const failed = JSON.parse(global.Byond.topic.mock.calls[0][0].panel_state);
    const resent = JSON.parse(global.Byond.topic.mock.calls[1][0].panel_state);
    expect(resent.settings.highlightText).toBe('transport-failure-marker');
    // Счётчик savedAt тоже откатывается: неудачная отправка не должна его тратить.
    expect(resent.savedAt).toBe(failed.savedAt);

    consoleSpy.mockRestore();
  });

  // Худший случай: всё оформление изменено, пресеты под потолок, все наборы
  // и списки скрытия до предела кириллицей, три вкладки со всеми каналами.
  test('the fullest panel state still fits the server limit with room', () => {
    const longest = ids => ids.reduce((a, b) => (b.length > a.length ? b : a));
    const pad = 'x'.repeat(PRESETS_MAX_BYTES);
    const presets = [{ id: 1, name: 'п', data: { pad } }];
    presets[0].data.pad = pad.slice(utf8Length(JSON.stringify(presets))
      - PRESETS_MAX_BYTES);
    expect(utf8Length(JSON.stringify(presets))).toBe(PRESETS_MAX_BYTES);
    const styleEntry = { color: '#123456', disabled: false, size: 150,
      font: longest(MESSAGE_STYLE_FONTS.map(font => font.id)),
      anim: longest(MESSAGE_STYLE_ANIMATIONS.map(anim => anim.id)) };
    const typeEntry = { border: '#123456', tint: true, flash: true,
      anim: longest(Object.keys(TYPE_ANIM_KEYFRAMES)) };
    const settings = {
      ...settingsReducer(undefined, { type: 'init' }),
      fontFamily: 'x'.repeat(64),
      styleOverrides: Object.fromEntries(MESSAGE_STYLES.map(style => (
        [style.id, styleEntry]))),
      typeOverrides: Object.fromEntries(CHANNEL_TYPES.map(channel => (
        [channel.type, typeEntry]))),
      gameEffects: Object.fromEntries(GAME_EFFECTS.map(fx => [fx.id, false])),
      radioJobColors: Object.fromEntries(RADIO_JOB_IDS.map(id => [id, '#123456'])),
      appearancePresets: presets,
      highlightSets: Array.from({ length: HIGHLIGHT_SET_LIMIT }, (_, i) => (
        createHighlightSet(i + 1, {
          text: 'ж'.repeat(HIGHLIGHT_TEXT_MAX), enabled: false,
          sound: true, speechOnly: true, matchWord: true,
          matchStart: true, matchEnd: true, matchCase: true,
        }))),
      filterWords: 'ж'.repeat(FILTER_TEXT_MAX),
      filterNames: 'ж'.repeat(FILTER_TEXT_MAX),
    };
    const page = id => ({ id, name: 'Вкладка ' + id,
      acceptedTypes: Object.fromEntries(MESSAGE_TYPES.map(t => [t.type, true])) });
    const store = {
      dispatch: jest.fn(),
      getState: () => ({
        backend: { outgoingPayloadQueues: {} },
        settings,
        chat: { version: 5, currentPageId: 'a', pages: ['a', 'b', 'c'],
          pageById: { a: page('a'), b: page('b'), c: page('c') } },
      }),
    };

    flushSaveToServer(store);

    expect(store.dispatch).not.toHaveBeenCalledWith(
      expect.objectContaining({ type: 'settings/serverSaveError' }));
    const chunks = backendCreatePayloadQueue.mock.calls[0][0].chunks;
    expect(utf8Length(chunks.join('')))
      .toBeLessThanOrEqual(PANEL_STATE_MAX_BYTES - 1024);
    expect(sanitizeHighlightSets(JSON.parse(chunks.join('')).settings.highlightSets))
      .toEqual(settings.highlightSets);
  });
});
