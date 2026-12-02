// Спаны настоящих состояний: на том же спане они отменяют манеру отыгрыша.
// Тот же список - $fx-real-states в ChatGameEffects.scss.
export const SPEECH_STATE_CLASSES = ['tremble', 'drunk_speech', 'gasp_speech',
  'shiver', 'muffled_speech', 'pant_speech', 'pained_speech', 'sleepy_speech'];

const MANNER_NOT = ':not(' + SPEECH_STATE_CLASSES
  .map(cls => '.' + cls).join(', ') + ')';

/**
 * Блочные эффекты сообщения: transform допустим только на блоке
 * .ChatMessage, на инлайн-спане он ломает перенос строк.
 * manner - эффект манеры, его тоже гасит состояние на том же спане.
 */
export const BLOCK_FX = [
  { selector: '.cheerful_speech', fx: 'hop', manner: true },
  { selector: '.yell', fx: 'shake' },
  { selector: '.hear_dizzy', fx: 'sway' },
];

export const getBlockFxClasses = node => {
  const result = [];
  for (const { selector, fx, manner } of BLOCK_FX) {
    if (node.querySelector(manner ? MANNER_NOT + selector : selector)) {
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
