import { getBlockFxClasses, SETTLE_KEEP, settleOldMessages, SPEECH_STATE_CLASSES, SPEECH_STATE_EFFECTS } from './messageFx';

const makeNode = html => {
  const node = document.createElement('div');
  node.className = 'ChatMessage';
  node.innerHTML = html;
  return node;
};

describe('getBlockFxClasses', () => {
  test('yell gives shake', () => {
    expect(getBlockFxClasses(makeNode('<span class="yell">A!</span>')))
      .toEqual(['ChatMessage--fx-shake']);
  });
  test('dizzy listener gives sway', () => {
    expect(getBlockFxClasses(makeNode('<span class="hear_dizzy">a</span>')))
      .toEqual(['ChatMessage--fx-sway']);
  });
  test('cheerful speech gives hop, cheerful yell also shakes', () => {
    expect(getBlockFxClasses(makeNode(
      '<span class="cheerful_speech">a</span>')))
      .toEqual(['ChatMessage--fx-hop']);
    expect(getBlockFxClasses(makeNode(
      '<span class="yell"><span class="cheerful_speech">A!</span></span>')))
      .toEqual(['ChatMessage--fx-hop', 'ChatMessage--fx-shake']);
  });
  test.each(SPEECH_STATE_CLASSES)('real %s on the same span stops the hop', state => {
    expect(getBlockFxClasses(makeNode(
      '<span class="' + state + ' cheerful_speech">a</span>'))).toEqual([]);
    expect(getBlockFxClasses(makeNode('<span class="' + state
      + '">a</span> <span class="cheerful_speech">b</span>')))
      .toEqual(['ChatMessage--fx-hop']);
  });
  test.each(SPEECH_STATE_CLASSES)('switched off %s keeps the hop', state => {
    const root = document.createElement('div');
    root.className = 'Chat Chat--fxOff-' + SPEECH_STATE_EFFECTS[state];
    expect(getBlockFxClasses(makeNode(
      '<span class="' + state + ' cheerful_speech">a</span>'), root))
      .toEqual(['ChatMessage--fx-hop']);
    const other = SPEECH_STATE_CLASSES.find(cls => cls !== state);
    expect(getBlockFxClasses(makeNode('<span class="' + state + ' ' + other
      + ' cheerful_speech">a</span>'), root)).toEqual([]);
  });
  test('plain text gives nothing', () => {
    expect(getBlockFxClasses(makeNode('<span class="say">a</span>')))
      .toEqual([]);
  });
});

describe('settleOldMessages', () => {
  const makeMessages = n => Array.from({ length: n }, () => ({
    node: makeNode('x'),
  }));
  test('keeps last SETTLE_KEEP unsettled', () => {
    const messages = makeMessages(SETTLE_KEEP + 5);
    settleOldMessages(messages, false);
    const settled = messages.filter(m =>
      m.node.classList.contains('ChatMessage--settled'));
    expect(settled.length).toBe(5);
    expect(messages[4].node.classList.contains('ChatMessage--settled'))
      .toBe(true);
    expect(messages[5].node.classList.contains('ChatMessage--settled'))
      .toBe(false);
  });
  test('incremental pass stops at first settled', () => {
    const messages = makeMessages(SETTLE_KEEP + 2);
    settleOldMessages(messages, false);
    messages.push(...makeMessages(1));
    settleOldMessages(messages, false);
    expect(messages[2].node.classList.contains('ChatMessage--settled'))
      .toBe(true);
  });
  test('full pass settles gaps', () => {
    const messages = makeMessages(SETTLE_KEEP + 3);
    messages[SETTLE_KEEP + 2 - SETTLE_KEEP].node.classList
      .add('ChatMessage--settled');
    settleOldMessages(messages, true);
    expect(messages[0].node.classList.contains('ChatMessage--settled'))
      .toBe(true);
  });
  test('incremental pass leaves messages before a settled one alone', () => {
    const messages = makeMessages(SETTLE_KEEP + 3);
    messages[2].node.classList.add('ChatMessage--settled');
    settleOldMessages(messages, false);
    expect(messages[0].node.classList.contains('ChatMessage--settled'))
      .toBe(false);
    expect(messages[1].node.classList.contains('ChatMessage--settled'))
      .toBe(false);
  });
  test('full pass wakes the fresh window', () => {
    const messages = makeMessages(SETTLE_KEEP + 2);
    for (const message of messages) {
      message.node.classList.add('ChatMessage--settled');
    }
    settleOldMessages(messages, true);
    const settled = messages.map(m =>
      m.node.classList.contains('ChatMessage--settled'));
    expect(settled.slice(0, 2)).toEqual([true, true]);
    expect(settled.slice(2).some(Boolean)).toBe(false);
  });
  test('skips pruned nodes', () => {
    const messages = makeMessages(SETTLE_KEEP + 1);
    messages[0].node = 'pruned';
    expect(() => settleOldMessages(messages, true)).not.toThrow();
  });
});
