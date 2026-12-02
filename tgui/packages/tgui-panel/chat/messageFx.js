// Спаны настоящих состояний и их выключатели: включённое состояние на том
// же спане отменяет манеру отыгрыша. Тот же список - $fx-real-states
// в ChatGameEffects.scss.
export const SPEECH_STATE_EFFECTS = {
  tremble: 'tremble',
  drunk_speech: 'drunk',
  gasp_speech: 'gasp',
  shiver: 'shiver',
  muffled_speech: 'muffled',
  pant_speech: 'pant',
  pained_speech: 'pained',
  sleepy_speech: 'sleepy',
};

export const SPEECH_STATE_CLASSES = Object.keys(SPEECH_STATE_EFFECTS);

// :not() из состояний, которые не выключены на корне чата.
const mannerNot = root => {
  const live = SPEECH_STATE_CLASSES.filter(cls => !root?.classList
    .contains('Chat--fxOff-' + SPEECH_STATE_EFFECTS[cls]));
  return live.length ? ':not(' + live.map(cls => '.' + cls).join(', ') + ')'
    : '';
};

/**
 * Блочные эффекты сообщения: transform допустим только на блоке
 * .ChatMessage, на инлайн-спане он ломает перенос строк.
 * manner - эффект манеры, его тоже гасит состояние на том же спане,
 * если эффект состояния не выключен на корне root.
 */
export const BLOCK_FX = [
  { selector: '.cheerful_speech', fx: 'hop', manner: true },
  { selector: '.yell', fx: 'shake' },
  { selector: '.hear_dizzy', fx: 'sway' },
];

export const getBlockFxClasses = (node, root) => {
  const result = [];
  const not = mannerNot(root);
  for (const { selector, fx, manner } of BLOCK_FX) {
    if (node.querySelector(manner ? not + selector : selector)) {
      result.push('ChatMessage--fx-' + fx);
    }
  }
  return result;
};

// Сколько последних видимых сообщений держат свои анимации.
export const SETTLE_KEEP = 40;

/**
 * Гасит анимации у сообщений старше SETTLE_KEEP последних.
 * Без fullPass идёт с конца окна назад до первого уже погашенного.
 * Полный проход (смена вкладки) ещё и будит окно свежих.
 */
export const settleOldMessages = (messages, fullPass) => {
  if (fullPass) {
    for (let i = Math.max(0, messages.length - SETTLE_KEEP);
      i < messages.length; i++) {
      const node = messages[i].node;
      if (node && node !== 'pruned') {
        node.classList.remove('ChatMessage--settled');
      }
    }
  }
  for (let i = messages.length - SETTLE_KEEP - 1; i >= 0; i--) {
    const node = messages[i].node;
    if (!node || node === 'pruned') {
      continue;
    }
    if (node.classList.contains('ChatMessage--settled')) {
      if (!fullPass) {
        return;
      }
      continue;
    }
    node.classList.add('ChatMessage--settled');
  }
};
