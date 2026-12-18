/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { COMBINE_DEFAULT_SCOPE, COMBINE_MAX_TIME_WINDOW } from '../chat/constants';
import { changeSettingsTab, loadSettings, openChatSettings, setServerSaveError, toggleSettings, updateSettings } from './actions';
import { FONTS, SETTINGS_TABS } from './constants';
import { DEFAULT_HIGHLIGHT_SETS, FILTER_MODE_COLLAPSE, migrateHighlightSettings } from './highlightSets';
import { RADIO_JOB_DEFAULTS } from './radioJobs';

const initialState = {
  version: 8,
  fontSize: 13,
  fontFamily: FONTS[0],
  lineHeight: 1.2,
  theme: 'default',
  adminMusicVolume: 0.5,
  // Наборы подсветки (первый важнее) и скрытие сообщений по словам и игрокам
  highlightSets: DEFAULT_HIGHLIGHT_SETS,
  filterWords: '',
  filterNames: '',
  filterMode: FILTER_MODE_COLLAPSE,
  chatStyle: 'classic',
  chatAnimation: 'none',
  chatBgColor: '',
  chatTextColor: '',
  chatAccentColor: '',
  smoothScroll: false,
  hoverEffect: false,
  chatAnimSpeed: 'normal',
  chatBgAnimation: 'none',
  chatBgAnimOpacity: 0.5,
  textGlow: 'none',
  textGlowColor: '',
  messageSpacing: 2,
  fontWeight: 400,
  letterSpacing: 0,
  borderRadius: 8,
  // Подложка под сообщениями, % плотности; 0 - нет
  messageBacking: 0,
  // Кастомизация стилей сообщений: { [styleId]: { color, disabled } }
  styleOverrides: {},
  spanAnimations: true,
  // Оформление по типу сообщения: { [type]: { border, tint, anim, flash } }
  typeOverrides: {},
  // Игровые эффекты текста: общий тумблер и { [effectId]: false } выключенных
  gameEffectsEnabled: true,
  gameEffects: {},
  // Гасить анимации сообщений вне окна свежих
  settleOldAnimations: true,
  // Timestamps & time dividers
  enableTimestamps: false,
  timestampFormat: 'hm',
  enableTimeDividers: false,
  timeDividerInterval: 300000,
  showRadioJobs: true,
  // Линия "Новые сообщения" и счётчик на кнопке прокрутки вниз
  newMessagesMarker: true,
  // Сообщений на экране: меньше - легче чат на слабом компьютере
  visibleMessageLimit: 750,
  // Склейка одинаковых сообщений: где искать повтор и окно в мс (0 - без
  // ограничения); свои пресеты оформления [{ id, name, data }]
  combineMessages: true,
  combineScope: COMBINE_DEFAULT_SCOPE,
  combineWindow: COMBINE_MAX_TIME_WINDOW,
  appearancePresets: [],
  emoteSortAlphabetical: false,
  // Теги должностей в рации: режим цвета, метка глав, имя в цвет отдела,
  // свои цвета { [id из radioJobs.js]: '#hex' }
  ...RADIO_JOB_DEFAULTS,
  view: {
    visible: false,
    activeTab: SETTINGS_TABS[0].id,
  },
};

export const settingsReducer = (state = initialState, action) => {
  const { type, payload } = action;
  if (type === updateSettings.type) {
    return {
      ...state,
      ...payload,
    };
  }
  if (type === loadSettings.type) {
    // Validate version and/or migrate state
    if (!payload?.version) {
      return state;
    }
    const { view, ...loaded } = payload;
    const settings = migrateHighlightSettings(loaded);
    return {
      ...state,
      ...settings,
      version: state.version,
    };
  }
  if (type === setServerSaveError.type) {
    const size = payload || 0;
    if ((state.view.serverSaveError || 0) === size) {
      return state;
    }
    return {
      ...state,
      view: {
        ...state.view,
        serverSaveError: size,
      },
    };
  }
  if (type === toggleSettings.type) {
    return {
      ...state,
      view: {
        ...state.view,
        visible: !state.view.visible,
      },
    };
  }
  if (type === openChatSettings.type) {
    return {
      ...state,
      view: {
        ...state.view,
        visible: true,
        activeTab: 'chatPage',
      },
    };
  }
  if (type === changeSettingsTab.type) {
    const { tabId } = payload;
    return {
      ...state,
      view: {
        ...state.view,
        activeTab: tabId,
      },
    };
  }
  return state;
};
