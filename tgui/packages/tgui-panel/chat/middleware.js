/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { storage } from 'common/storage';
import DOMPurify from 'dompurify';

import { flushSaveToServer, getLastSavedAt, scheduleSaveToServer } from '../serverState';
import { loadSettings, updateSettings } from '../settings/actions';
import { MESSAGE_STYLES } from '../settings/constants';
import { RADIO_JOB_DEFAULTS } from '../settings/radioJobs';
import { selectSettings } from '../settings/selectors';
import { addChatPage, changeChatPage, changeScrollTracking, clearChat, loadChat, rebuildChat, removeChatPage, saveChatToDisk, toggleAcceptedType, updateChatPage, updateMessageCount } from './actions';
import { createCodec } from './codec';
import { HISTORY_LOAD_STEP, HISTORY_MAX_CHARS, HISTORY_MAX_MESSAGES, HISTORY_SEGMENT_SIZE, MAX_PERSISTED_MESSAGES, MESSAGE_SAVE_INTERVAL } from './constants';
import { ChatHistory } from './history';
import { createMessage } from './model';
import { chatRenderer } from './renderer';
import { getChatCustomProps } from './rootAppearance';
import { selectChat, selectCurrentChatPage } from './selectors';

const ANNOUNCEMENT_HTML_OPTIONS = {
  USE_PROFILES: { html: true },
  FORBID_TAGS: ['iframe', 'link', 'style'],
};
const CHAT_HTML_OPTIONS = {
  ...ANNOUNCEMENT_HTML_OPTIONS,
  FORBID_TAGS: [...ANNOUNCEMENT_HTML_OPTIONS.FORBID_TAGS, 'video'],
};
const ANNOUNCEMENT_HISTORY_HTML_OPTIONS = {
  ...ANNOUNCEMENT_HTML_OPTIONS,
  FORBID_ATTR: ['autoplay'],
};
const chatSanitizer = DOMPurify(window);
if (chatSanitizer.isSupported) {
  chatSanitizer.addHook('uponSanitizeAttribute', (node, data) => {
    // Сохраняем протокол BYOND только у ссылок, по которым кликает игрок.
    if (node.localName === 'a' && data.attrName === 'href'
      && /^byond:\/\/\S+$/i.test(data.attrValue)) {
      data.forceKeepAttr = true;
    }
  });
}

export const chatHistory = new ChatHistory(storage, {
  segmentSize: HISTORY_SEGMENT_SIZE,
  maxMessages: HISTORY_MAX_MESSAGES,
  maxChars: HISTORY_MAX_CHARS,
  codec: createCodec(),
});

// Пока история не поднята, свежим сообщениям не раздаём номера: иначе
// разделитель переподключения получил бы номер позже них и при следующем
// входе встал бы не на своё место.
let historyRestored = false;

// До восстановления сохранять нечего, а запись затёрла бы сохранённые вкладки
// пустыми: уход со страницы бывает и в первую секунду после входа.
const saveChatToStorage = async (state, savedAt) => {
  if (historyRestored) {
    await chatHistory.save(chatRenderer.messages,
      { state: { ...state, savedAt } });
  }
};

// Фильтруем разметку до передачи сообщений рендереру и записи в историю.
const sanitizeChatMessages = (messages, fromHistory = false) => {
  for (const message of messages) {
    const html = message?.html;
    if (typeof html !== 'string' || !html.includes('<')) {
      continue;
    }
    if (!chatSanitizer.isSupported) {
      message.text ||= html;
      delete message.html;
      continue;
    }
    // Сервер помечает только объявления, прошедшие отдельную фильтрацию.
    let options = CHAT_HTML_OPTIONS;
    if (message.allowAnnouncementMedia) {
      options = fromHistory
        ? ANNOUNCEMENT_HISTORY_HTML_OPTIONS
        : ANNOUNCEMENT_HTML_OPTIONS;
    }
    message.html = chatSanitizer.sanitize(html, options);
  }
  return messages;
};

const getOldestLogId = () => {
  let oldest;
  for (const message of chatRenderer.messages) {
    if (Number.isInteger(message.logId)
      && (oldest === undefined || message.logId < oldest)) {
      oldest = message.logId;
    }
  }
  return oldest;
};

export const hasOlderChatHistory = () => (
  historyRestored && chatHistory.hasOlder(getOldestLogId())
);

let loadingOlder = null;

/**
 * Подгружает из истории HISTORY_LOAD_STEP сообщений старше самого старого
 * в чате. Повторный клик, пока идёт загрузка, ждёт ту же загрузку.
 */
export const loadOlderChatHistory = () => {
  if (!loadingOlder) {
    loadingOlder = (async () => {
      try {
        const messages = await chatHistory.load(HISTORY_LOAD_STEP,
          getOldestLogId());
        if (messages.length) {
          chatRenderer.prependHistory(sanitizeChatMessages(messages, true));
        }
        return messages.length;
      }
      catch (err) {
        console.error('Failed to load chat history:', err);
        return 0;
      }
      finally {
        loadingOlder = null;
      }
    })();
  }
  return loadingOlder;
};

// Слежение за низом и счётчики непрочитанного при входе не восстанавливаются:
// прокрутка не повод переписывать файл.
const persistedChatState = state => {
  const { scrollTracking, ...rest } = state;
  const pageById = {};
  for (const [id, page] of Object.entries(state.pageById || {})) {
    const { unreadCount, ...kept } = page;
    pageById[id] = kept;
  }
  return { ...rest, pageById };
};

// Сохранение по сигналу сервера, раз в MESSAGE_SAVE_INTERVAL, при уходе со
// страницы и скрытии окна пишет состояние вкладок и новые сообщения; если
// с прошлого раза ничего не поменялось, не пишем.
const createChatSaver = () => {
  let last = null;
  return async (store, force = false) => {
    const state = persistedChatState(selectChat(store.getState()));
    const stateJson = JSON.stringify(state);
    const savedAt = getLastSavedAt();
    const version = chatRenderer.messagesVersion;
    if (!force && last && last.stateJson === stateJson
      && last.savedAt === savedAt && last.version === version) {
      return;
    }
    try {
      await saveChatToStorage(state, savedAt);
      last = { stateJson, savedAt, version };
    }
    catch (err) {
      // Запомненное не обновляем: следующий тик повторит запись.
      console.error('Failed to save chat history:', err);
    }
  };
};

// Server state tracking for smart merge with browser storage
let serverChatLoaded = false;
let serverSavedAt = 0;

const restoreHistory = async () => {
  try {
    return await chatHistory.load(MAX_PERSISTED_MESSAGES);
  }
  catch (err) {
    console.error('Failed to restore chat history:', err);
    return [];
  }
};

const loadChatFromStorage = async store => {
  const [state, messages] = await Promise.all([
    chatHistory.loadState().catch(err => {
      console.error('Failed to restore chat state:', err);
    }),
    restoreHistory(),
  ]);
  // Discard incompatible versions
  if (state && state.version <= 4) {
    historyRestored = true;
    chatHistory.record(chatRenderer.messages);
    store.dispatch(loadChat());
    return;
  }
  // Always try to restore messages from browser storage (not server-persisted)
  if (messages.length) {
    sanitizeChatMessages(messages, true);
    const batch = [
      ...messages,
      createMessage({
        type: 'internal/reconnected',
      }),
    ];
    chatRenderer.processBatch(batch, {
      prepend: true,
    });
    chatRenderer.pruneSoon();
  }
  historyRestored = true;
  chatHistory.record(chatRenderer.messages);
  // Compare server vs browser storage by savedAt counter.
  // Use the fresher copy; if equal or both missing, server wins (backward compat).
  const browserSavedAt = (state && typeof state.savedAt === 'number')
    ? state.savedAt
    : 0;
  if (serverChatLoaded && serverSavedAt >= browserSavedAt) {
    return;
  }
  store.dispatch(loadChat(state));
};

const RADIO_JOB_KEYS = Object.keys(RADIO_JOB_DEFAULTS);

const anyChanged = (prev, next, keys) => {
  if (!prev) {
    return true;
  }
  for (const key of keys) {
    if (prev[key] !== next[key]) {
      return true;
    }
  }
  return false;
};

/**
 * Returns an applySettings function that maintains its own diff state.
 *
 * Each renderer call is guarded by a per-feature diff against the previous
 * applied settings so unrelated settings (e.g. typing in highlight text)
 * do not redundantly invalidate styles or rebuild regexes. Setting CSS
 * custom properties on the chat root invalidates styles for every message
 * subtree, so re-applying them on every keystroke causes major input lag
 * once the chat has many messages.
 */
const createApplySettings = () => {
  let lastAppliedSettings = null;
  let lastAppliedCustomProps = null;

  return (settings) => {
    const prev = lastAppliedSettings;

    if (anyChanged(prev, settings,
      ['highlightText', 'highlightColor', 'matchWord', 'matchCase'])) {
      chatRenderer.setHighlight(
        settings.highlightText,
        settings.highlightColor,
        settings.matchWord,
        settings.matchCase);
    }
    if (anyChanged(prev, settings, ['highlightSoundEnabled'])) {
      chatRenderer.setHighlightSound(settings.highlightSoundEnabled);
    }

    if (anyChanged(prev, settings,
      ['chatStyle', 'chatAnimation', 'hoverEffect', 'smoothScroll'])) {
      chatRenderer.setChatClasses(
        settings.chatStyle,
        settings.chatAnimation,
        settings.hoverEffect,
        settings.smoothScroll);
    }
    if (anyChanged(prev, settings, ['chatBgAnimation', 'chatBgAnimOpacity'])) {
      chatRenderer.setBgAnimation(
        settings.chatBgAnimation,
        settings.chatBgAnimOpacity);
    }
    if (anyChanged(prev, settings,
      ['chatBgColor', 'chatTextColor', 'chatAccentColor'])) {
      chatRenderer.setCustomColors(
        settings.chatBgColor,
        settings.chatTextColor,
        settings.chatAccentColor);
    }
    if (anyChanged(prev, settings, ['showRadioJobs'])) {
      chatRenderer.setRadioJobsVisible(settings.showRadioJobs !== false);
    }
    if (anyChanged(prev, settings, ['visibleMessageLimit'])) {
      chatRenderer.setVisibleLimit(settings.visibleMessageLimit);
    }
    if (anyChanged(prev, settings, ['newMessagesMarker'])) {
      chatRenderer.setNewMessagesMarker(settings.newMessagesMarker !== false);
    }
    if (anyChanged(prev, settings, RADIO_JOB_KEYS)) {
      chatRenderer.setRadioJobStyle({
        radioJobColorMode: settings.radioJobColorMode,
        radioJobHeadMark: settings.radioJobHeadMark,
        radioJobColorNames: settings.radioJobColorNames,
        radioJobIcons: settings.radioJobIcons,
        radioJobColors: settings.radioJobColors,
      });
    }
    if (anyChanged(prev, settings, ['styleOverrides', 'spanAnimations'])) {
      // Normalize so the renderer always sees every known style id and
      // clears stale properties for styles that lost their override.
      const normalized = {};
      for (const style of MESSAGE_STYLES) {
        normalized[style.id] = settings.styleOverrides?.[style.id] || {};
      }
      chatRenderer.setStyleOverrides(
        normalized,
        settings.spanAnimations !== false);
    }
    if (anyChanged(prev, settings, ['typeOverrides'])) {
      chatRenderer.setTypeOverrides(settings.typeOverrides || {});
    }
    if (anyChanged(prev, settings, ['gameEffects', 'gameEffectsEnabled'])) {
      chatRenderer.setGameEffects(
        settings.gameEffects || {},
        settings.gameEffectsEnabled !== false);
    }
    if (anyChanged(prev, settings, ['settleOldAnimations'])) {
      chatRenderer.setSettleOld(settings.settleOldAnimations !== false);
    }
    if (anyChanged(prev, settings,
      ['combineMessages', 'combineScope', 'combineWindow'])) {
      chatRenderer.setCombine(
        settings.combineMessages,
        settings.combineScope,
        settings.combineWindow);
    }

    const nextCustomProps = getChatCustomProps(settings);
    // Only push CSS custom properties that actually changed value.
    let changedProps = null;
    for (const [key, value] of Object.entries(nextCustomProps)) {
      if (!lastAppliedCustomProps || lastAppliedCustomProps[key] !== value) {
        if (!changedProps) {
          changedProps = {};
        }
        changedProps[key] = value;
      }
    }
    if (changedProps) {
      chatRenderer.setCustomProperties(changedProps);
      lastAppliedCustomProps = nextCustomProps;
    }

    if (anyChanged(prev, settings, ['enableTimestamps', 'timestampFormat'])) {
      chatRenderer.setTimestamps(
        settings.enableTimestamps,
        settings.timestampFormat);
    }
    if (anyChanged(prev, settings,
      ['enableTimeDividers', 'timeDividerInterval'])) {
      chatRenderer.setTimeDividers(
        settings.enableTimeDividers,
        settings.timeDividerInterval);
    }

    lastAppliedSettings = settings;
  };
};

export const chatMiddleware = store => {
  let initialized = false;
  let loaded = false;
  const applySettings = createApplySettings();
  const saveChat = createChatSaver();
  chatRenderer.events.on('batchProcessed', countByType => {
    // Use this flag to workaround unread messages caused by
    // loading them from storage. Side effect of that, is that
    // message count can not be trusted, only unread count.
    if (loaded) {
      store.dispatch(updateMessageCount(countByType));
    }
    // Номер и место в истории - сразу: обрезка рендерера может выкинуть
    // сообщение раньше, чем до него дойдёт сохранение.
    if (historyRestored) {
      chatHistory.record(chatRenderer.messages);
    }
  });
  chatRenderer.events.on('scrollTrackingChanged', scrollTracking => {
    store.dispatch(changeScrollTracking(scrollTracking));
  });
  setInterval(() => saveChat(store), MESSAGE_SAVE_INTERVAL);
  window.addEventListener('pagehide', () => saveChat(store));
  document.addEventListener('visibilitychange', () => {
    if (document.hidden) {
      saveChat(store);
    }
  });
  return next => action => {
    const { type, payload } = action;
    if (!initialized) {
      initialized = true;
      loadChatFromStorage(store);
    }
    // Restore chat pages from server-side persistence
    if (type === 'panel/state') {
      const stateJson = payload?.state;
      if (typeof stateJson === 'string') {
        try {
          const state = JSON.parse(stateJson);
          if (state?.chat && state?.v === 1) {
            serverChatLoaded = true;
            serverSavedAt = typeof state.savedAt === 'number'
              ? state.savedAt
              : 0;
            // Decompact: restore id fields and acceptedTypes format
            const chat = state.chat;
            if (chat.pageById) {
              for (const [id, page] of Object.entries(chat.pageById)) {
                page.id = id;
                if (Array.isArray(page.acceptedTypes)) {
                  const obj = {};
                  for (const t of page.acceptedTypes) {
                    obj[t] = true;
                  }
                  page.acceptedTypes = obj;
                }
              }
            }
            store.dispatch(loadChat(chat));
          }
        }
        catch (err) {
          console.error('Failed to parse chat state from server:', err);
        }
      }
      return next(action);
    }
    if (type === 'panel/state_error') {
      // eslint-disable-next-line no-console
      console.error(
        '[tgui-panel] Server rejected state save:',
        payload?.reason,
        'size:',
        payload?.size);
      return next(action);
    }
    if (type === 'chat/message') {
      // Normalize the payload
      const batch = Array.isArray(payload) ? payload : [payload];
      chatRenderer.processBatch(sanitizeChatMessages(batch));
      return;
    }
    if (type === loadChat.type) {
      next(action);
      const page = selectCurrentChatPage(store.getState());
      chatRenderer.changePage(page);
      chatRenderer.onStateLoaded();
      loaded = true;
      return;
    }
    if (type === changeChatPage.type
        || type === addChatPage.type
        || type === removeChatPage.type
        || type === toggleAcceptedType.type) {
      next(action);
      const page = selectCurrentChatPage(store.getState());
      chatRenderer.changePage(page);
      // Flush immediately for structural changes (add/remove tab),
      // debounce for less critical ones (switch tab, toggle filter)
      if (type === addChatPage.type || type === removeChatPage.type) {
        flushSaveToServer(store);
      } else {
        scheduleSaveToServer(store);
      }
      return;
    }
    if (type === updateChatPage.type) {
      next(action);
      scheduleSaveToServer(store);
      return;
    }
    if (type === rebuildChat.type) {
      chatRenderer.rebuildChat();
      return next(action);
    }
    if (type === clearChat.type) {
      chatRenderer.clearChat();
      chatHistory.clear().catch(err => {
        console.error('Failed to clear chat history:', err);
      });
      return next(action);
    }
    if (type === updateSettings.type || type === loadSettings.type) {
      next(action);
      const settings = selectSettings(store.getState());
      applySettings(settings);
      return;
    }
    if (type === 'roundrestart') {
      // Сначала сервер: он поднимает savedAt, и уход со страницы после
      // рестарта не перепишет историю второй раз.
      flushSaveToServer(store);
      saveChat(store, true);
      return next(action);
    }
    if (type === 'chat/saveIdle') {
      saveChat(store);
      return;
    }
    if (type === saveChatToDisk.type) {
      chatRenderer.saveToDisk();
      return;
    }
    return next(action);
  };
};
