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

export const buildTermsRegex = (terms, { matchWord, matchCase, global }) => {
  if (!terms.length) {
    return null;
  }
  // Длинные первыми: «Bob Smith» выигрывает у «Bob» в той же позиции.
  const body = [...terms]
    .sort((a, b) => b.length - a.length)
    .map(escapeRegex)
    .join('|');
  const pattern = matchWord
    ? WORD_START + '(?:' + body + ')' + WORD_END
    : '(?:' + body + ')';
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
    const terms = splitTerms(set.text);
    const options = { matchWord: set.matchWord, matchCase: set.matchCase };
    const regex = buildTermsRegex(terms, { ...options, global: true });
    if (!regex) {
      continue;
    }
    compiled.push({
      regex,
      test: buildTermsRegex(terms, options),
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

const highlightTextNode = (textNode, regex, color) => {
  const text = textNode.textContent;
  regex.lastIndex = 0;
  let match;
  let lastIndex = 0;
  let fragment = null;
  let count = 0;
  // eslint-disable-next-line no-cond-assign
  while (match = regex.exec(text)) {
    if (!match[0]) {
      regex.lastIndex++;
      continue;
    }
    fragment = fragment || document.createDocumentFragment();
    if (match.index > lastIndex) {
      fragment.appendChild(document.createTextNode(
        text.substring(lastIndex, match.index)));
    }
    fragment.appendChild(createHighlightNode(match[0], color));
    lastIndex = match.index + match[0].length;
    count++;
  }
  if (fragment) {
    if (lastIndex < text.length) {
      fragment.appendChild(document.createTextNode(text.substring(lastIndex)));
    }
    textNode.parentNode.replaceChild(fragment, textNode);
  }
  return count;
};

// Обходит текст, кроме служебных узлов и уже подсвеченного набором выше.
const highlightIn = (node, regex, color) => {
  let count = 0;
  for (const child of [...node.childNodes]) {
    if (child.nodeType === 3) {
      count += highlightTextNode(child, regex, color);
    }
    else if (child.nodeType === 1 && !isServiceNode(child)
      && !child.classList.contains(HIGHLIGHT_CLASS)) {
      count += highlightIn(child, regex, color);
    }
  }
  return count;
};

/**
 * Подсвечивает наборами по порядку: совпадение верхнего набора уже
 * обёрнуто, нижние его не перекрашивают.
 * @returns {{ matched: boolean, sound: boolean }}
 */
export const applyHighlights = (node, sets, text) => {
  const result = { matched: false, sound: false };
  if (!sets.length) {
    return result;
  }
  text = text ?? getMessageText(node);
  for (const set of sets) {
    if (!set.test.test(text)) {
      continue;
    }
    if (highlightIn(node, set.regex, set.color) > 0) {
      result.matched = true;
      result.sound = result.sound || set.sound;
    }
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
