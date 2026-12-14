/**
 * @file
 * Подсветка наборами и скрытие сообщений по словам и игрокам.
 * Каждый набор и фильтр компилируется в один регэксп при смене настроек.
 */

import { FILTER_MODE_HIDE } from '../settings/highlightSets';
import { MESSAGE_TYPE_ADMINCHAT, MESSAGE_TYPE_ADMINLOG, MESSAGE_TYPE_ADMINLOOC, MESSAGE_TYPE_ADMINPM, MESSAGE_TYPE_ATTACKLOG, MESSAGE_TYPE_DEBUG, MESSAGE_TYPE_EVENTCHAT, MESSAGE_TYPE_INTERNAL, MESSAGE_TYPE_MENTORPM, MESSAGE_TYPE_MENTORSAY, MESSAGE_TYPE_MODCHAT, MESSAGE_TYPE_SYSTEM } from './constants';

// Без '-': во флаге u экранированный дефис вне класса - ошибка.
const escapeRegex = str => str.replace(/[\\^$*+?.()|[\]{}/]/g, '\\$&');

// \b не считает кириллицу буквами, границы слова - по Unicode.
const WORD_START = '(?<![\\p{L}\\p{N}_])';
const WORD_END = '(?![\\p{L}\\p{N}_])';

export const splitTerms = text => String(text || '')
  .split(',')
  .map(term => term.trim())
  .filter(term => term.length > 1);

export const buildTermsRegex = (terms, options) => {
  const { matchWord, matchStart, matchEnd, matchCase, global } = options;
  if (!terms.length) {
    return null;
  }
  // Длинные первыми: «Bob Smith» выигрывает у «Bob» в той же позиции.
  const body = [...terms]
    .sort((a, b) => b.length - a.length)
    .map(escapeRegex)
    .join('|');
  const pattern = (matchWord || matchStart ? WORD_START : '')
    + '(?:' + body + ')' + (matchWord || matchEnd ? WORD_END : '');
  return new RegExp(pattern,
    (global ? 'g' : '') + 'u' + (matchCase ? '' : 'i'));
};

/** Включённые наборы со словами, в порядке приоритета. */
export const compileHighlightSets = sets => {
  const compiled = [];
  for (const set of Array.isArray(sets) ? sets : []) {
    if (!set || set.enabled === false || !set.color) {
      continue;
    }
    const terms = splitTerms(String(set.text || '').replace(/\u200b/g, ''));
    const regex = buildTermsRegex(terms, { ...set, global: true });
    if (!regex) {
      continue;
    }
    compiled.push({
      regex,
      test: new RegExp(regex.source, regex.flags.replace('g', '')),
      speechOnly: !!set.speechOnly,
      messageOnly: !!set.messageOnly,
      color: set.color,
      sound: !!set.sound,
    });
  }
  return compiled;
};

export const compileMessageFilter = ({ filterWords, filterNames, filterMode }) => {
  const words = splitTerms(filterWords);
  const names = splitTerms(filterNames);
  if (!words.length && !names.length) {
    return null;
  }
  return {
    hide: filterMode === FILTER_MODE_HIDE,
    wordRegex: buildTermsRegex(words, { matchWord: true }),
    nameRegex: buildTermsRegex(names, { matchWord: true }),
  };
};

// Тикеты, ПМ, админские и служебные каналы, объявления: не скрываются никогда.
const PROTECTED_TYPES = new Set([
  MESSAGE_TYPE_SYSTEM, MESSAGE_TYPE_ADMINPM, MESSAGE_TYPE_ADMINCHAT,
  MESSAGE_TYPE_ADMINLOOC, MESSAGE_TYPE_MODCHAT, MESSAGE_TYPE_EVENTCHAT,
  MESSAGE_TYPE_ADMINLOG, MESSAGE_TYPE_ATTACKLOG, MESSAGE_TYPE_DEBUG,
  MESSAGE_TYPE_MENTORPM, MESSAGE_TYPE_MENTORSAY,
]);
const PROTECTED_SELECTOR = '.boldannounce, .priority_announcement,'
  + ' .minorannounce, .ooc_announcement, .adminooc, .adminhelp, .pm,'
  + ' .admin_channel, .adminsay, .adminnotice, .mentorsay, .mentornotice';

export const isProtectedMessage = (message, node) => (
  !message.type
  || message.type.startsWith(MESSAGE_TYPE_INTERNAL)
  || PROTECTED_TYPES.has(message.type)
  || !!message.allowAnnouncementMedia
  || !!node.querySelector(PROTECTED_SELECTOR)
);

const TIMESTAMP_CLASS = 'ChatMessage__timestamp';
const BADGE_CLASS = 'Chat__badge';
const LABEL_CLASS = 'ChatMessage__filteredLabel';
const BODY_CLASS = 'ChatMessage__filteredBody';
const HIGHLIGHT_CLASS = 'Chat__highlight';

// Служебные узлы сообщения: время, счётчик повторов, строка «скрыто».
const isServiceNode = node => node.nodeType === 1 && (
  node.classList.contains(TIMESTAMP_CLASS)
  || node.classList.contains(BADGE_CLASS)
  || node.classList.contains(LABEL_CLASS));

export const getMessageText = node => {
  let text = '';
  for (const child of node.childNodes) {
    if (!isServiceNode(child)) {
      text += child.textContent;
    }
  }
  return text;
};

const getCharacterName = node => {
  const author = node.querySelector('.name, .emote > b');
  return author ? author.textContent.replace(/:\s*$/, '').trim() : '';
};

const cacheOocFilterFacts = (facts, node) => {
  // Эта разметка общая для OOC, AOOC и LOOC, в том числе с особым цветом.
  const body = node.querySelector('.prefix + em + .message');
  facts.wordText = facts.text;
  if (!body) {
    return;
  }
  const author = body.previousElementSibling;
  const prefix = author.previousElementSibling;
  const channel = prefix.textContent;
  if (!channel.endsWith('OOC:')) {
    return;
  }
  facts.author = '';
  facts.wordText = body.textContent;
  if (channel !== 'LOOC:') {
    return;
  }
  const name = author.textContent.replace(/:\s*$/, '').trim();
  // В LOOC со ссылкой наблюдения перед именем персонажа указан ключ BYOND.
  if (prefix.previousElementSibling?.matches('a[href*="adminplayerobservefollow="]')) {
    facts.author = name.slice(name.indexOf('/') + 1);
    facts.wordText = `${facts.author}: ${body.textContent}`;
  }
  else {
    facts.author = name;
    facts.wordText = facts.text;
  }
};

/**
 * Текст, автор и защита сообщения не меняются: считаем их один раз,
 * смена фильтра на длинной истории только гоняет регэкспы.
 */
export const getMessageFacts = (message, node) => {
  if (!message.filterFacts) {
    message.filterFacts = { text: getMessageText(node) };
  }
  return message.filterFacts;
};

/** Почему сообщение скрыто, или null. */
export const getFilterReason = (filter, message, node) => {
  if (!filter) {
    return null;
  }
  const facts = getMessageFacts(message, node);
  if (facts.isProtected === undefined) {
    facts.isProtected = isProtectedMessage(message, node);
  }
  if (facts.isProtected) {
    return null;
  }
  if (facts.wordText === undefined) {
    cacheOocFilterFacts(facts, node);
  }
  if (filter.nameRegex) {
    if (facts.author === undefined) {
      facts.author = getCharacterName(node);
    }
    const { author } = facts;
    const byName = author && filter.nameRegex.exec(author);
    if (byName) {
      return 'игрок ' + byName[0];
    }
  }
  const byWord = filter.wordRegex?.exec(facts.wordText);
  if (byWord) {
    return 'слово «' + byWord[0] + '»';
  }
  return null;
};

const toggleFiltered = event => {
  event.currentTarget.parentNode?.classList.toggle('ChatMessage--filteredOpen');
};

/** Сворачивает сообщение в серую строку или прячет целиком. */
export const applyFilter = (node, reason, hide) => {
  if (hide) {
    node.classList.add('ChatMessage--filteredHidden');
    return;
  }
  const label = document.createElement('span');
  label.className = LABEL_CLASS;
  label.textContent = 'скрыто (' + reason + ')';
  label.title = 'Нажмите, чтобы показать или свернуть';
  label.addEventListener('click', toggleFiltered);
  const body = document.createElement('span');
  body.className = BODY_CLASS;
  for (const child of [...node.childNodes]) {
    if (!isServiceNode(child)) {
      body.appendChild(child);
    }
  }
  const badge = node.querySelector(':scope > .' + BADGE_CLASS);
  node.insertBefore(label, badge);
  node.insertBefore(body, badge);
  node.classList.add('ChatMessage--filtered');
};

export const removeFilter = node => {
  node.classList.remove('ChatMessage--filtered', 'ChatMessage--filteredOpen',
    'ChatMessage--filteredHidden');
  node.querySelector(':scope > .' + LABEL_CLASS)?.remove();
  const body = node.querySelector(':scope > .' + BODY_CLASS);
  if (body) {
    body.replaceWith(...body.childNodes);
  }
};

const createHighlightNode = (text, color) => {
  const node = document.createElement('span');
  node.className = HIGHLIGHT_CLASS;
  node.setAttribute('style', 'background-color:' + color);
  node.textContent = text;
  return node;
};

// В старой истории say_quote заключал реплику в кавычки и отдельный span
// без метки speech. Глагол и действие через ! лежат в .message вне кавычек.
const legacySpeech = node => {
  if (node.tagName !== 'SPAN') {
    return false;
  }
  const quoted = node.previousSibling?.nodeValue?.endsWith('"')
    && node.nextSibling?.nodeValue?.startsWith('"');
  if (!quoted && !(node.classList.contains('message')
    && /^\s*".*"\s*$/s.test(node.textContent))) {
    return false;
  }
  const body = node.closest('.message, .binarysay .command');
  const channel = body?.parentElement?.closest(
    '.say, .binarysay, .alien, .terror, .game, [class*="radio"]');
  return !!channel && !channel.firstChild?.nodeValue?.startsWith('Relayed Emote:');
};

// Собираем позиции до окраски. Ни разметка внутри слова, ни уже найденное
// совпадение верхнего набора не должны создавать новую границу слова.
const collectParts = (root, checkSpeech, checkMessage) => {
  const parts = [];
  const speechRanges = [];
  const messageRanges = [];
  let speaker;
  let offset = 0;
  const walk = (node, blocked) => {
    for (let child = node.firstChild; child; child = child.nextSibling) {
      if (child.nodeType === Node.TEXT_NODE && child.length) {
        const end = offset + child.length;
        parts.push({ node: child, start: offset, end });
        offset = end;
      }
      else if (child.nodeType === Node.ELEMENT_NODE && !isServiceNode(child)) {
        const start = offset;
        const messageCount = messageRanges.length;
        if (blocked || child.matches(
          '.emote, .relayed_emote, .device_speech, .ooc, .looc, .filter_looc')) {
          walk(child, true);
        }
        else if (child.matches('.name, .radiojob-name, .speech_name')) {
          // В рации .name включает частоту и должность. Вложенное имя
          // уточняет диапазон, а без тега должности убираем только частоту.
          const prefix = child.classList.contains('name')
            && node.matches('[class*="radio"]')
            && child.firstChild?.nodeValue?.match(/^\[[^\]]+\]\s*/);
          const name = { start: start + (prefix ? prefix[0].length : 0) };
          speaker = name;
          walk(child, false);
          name.end = offset;
        }
        else if (child.classList.contains('speech') || legacySpeech(child)) {
          walk(child, true);
          // Имя встречается и у действий через !, и у устройств. Учитываем
          // его только при наличии следующей за ним реплики персонажа.
          if (offset > start) {
            if (speaker) {
              speechRanges.push(speaker);
              speaker = null;
            }
            const speech = { start, end: offset };
            speechRanges.push(speech);
            messageRanges.push(speech);
          }
        }
        else {
          walk(child, false);
        }
        // В речи берём вложенную реплику без глагола, в OOC и других
        // сообщениях без отдельной реплики — весь текст .message.
        if (checkMessage && messageRanges.length === messageCount
          && child.classList.contains('message')) {
          messageRanges.push({ start, end: offset });
        }
      }
    }
  };
  walk(root, !checkSpeech && !checkMessage);
  return { parts, speechRanges, messageRanges };
};

const paintMatches = (parts, matches) => {
  let first = 0;
  for (const { node, start, end } of parts) {
    while (first < matches.length && matches[first].end <= start) {
      first++;
    }
    if (first === matches.length) {
      break;
    }
    if (matches[first].start >= end) {
      continue;
    }
    const fragment = document.createDocumentFragment();
    let pos = 0;
    for (let i = first; i < matches.length && matches[i].start < end; i++) {
      const match = matches[i];
      const from = Math.max(0, match.start - start);
      if (from > pos) {
        fragment.append(node.data.slice(pos, from));
      }
      pos = Math.min(end, match.end) - start;
      fragment.append(createHighlightNode(node.data.slice(from, pos), match.color));
    }
    if (pos < node.length) {
      fragment.append(node.data.slice(pos));
    }
    node.replaceWith(fragment);
  }
};

export const applyHighlights = (node, sets, text, paint = true) => {
  const result = { matched: false, sound: false };
  if (!sets.length) {
    return result;
  }
  text = text ?? getMessageText(node);
  // say_emphasis вставляет невидимый разделитель сразу после выделения.
  let offsets;
  if (text.includes('\u200b')) {
    offsets = [];
    for (let i = 0; i < text.length; i++) {
      if (text[i] !== '\u200b') {
        offsets.push(i);
      }
    }
    text = text.replace(/\u200b/g, '');
  }
  let content;
  const matches = [];
  for (const set of sets) {
    if (!set.test.test(text)) {
      continue;
    }
    content = content || collectParts(node, sets.some(item => item.speechOnly),
      sets.some(item => item.messageOnly));
    const higher = matches.length;
    let previous = 0;
    for (const match of text.matchAll(set.regex)) {
      const start = offsets ? offsets[match.index] : match.index;
      const last = match.index + match[0].length - 1;
      const end = (offsets ? offsets[last] : last) + 1;
      if (set.speechOnly && !content.speechRanges.some(range =>
        range.start <= start && range.end >= end)) {
        continue;
      }
      if (set.messageOnly && !content.messageRanges.some(range =>
        range.start <= start && range.end >= end)) {
        continue;
      }
      if (higher) {
        while (previous < higher && matches[previous].end <= start) {
          previous++;
        }
        if (previous < higher && matches[previous].start < end) {
          continue;
        }
      }
      matches.push({ start, end, color: set.color });
      result.matched = true;
      result.sound = result.sound || set.sound;
    }
    if (higher && matches.length > higher) {
      matches.sort((a, b) => a.start - b.start);
    }
  }
  if (paint && result.matched) {
    paintMatches(content.parts, matches);
  }
  return result;
};

export const removeHighlights = node => {
  if (!node.classList.contains('ChatMessage--highlighted')) {
    return;
  }
  const spans = node.querySelectorAll('.' + HIGHLIGHT_CLASS);
  const parents = new Set();
  for (const span of spans) {
    parents.add(span.parentNode);
    span.replaceWith(document.createTextNode(span.textContent));
  }
  for (const parent of parents) {
    parent.normalize();
  }
  node.classList.remove('ChatMessage--highlighted');
};
