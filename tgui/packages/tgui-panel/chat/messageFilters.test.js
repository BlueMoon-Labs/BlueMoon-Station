import { compileHighlightSets, compileMessageFilter } from './messageFilters';
import { createMainPage } from './model';
import { ChatRenderer } from './renderer';

if (typeof window.Byond === 'undefined') {
  window.Byond = { topic: jest.fn() };
}
if (typeof HTMLElement.prototype.scrollIntoView === 'undefined') {
  HTMLElement.prototype.scrollIntoView = jest.fn();
}

const createReadyRenderer = () => {
  const renderer = new ChatRenderer();
  renderer.rootNode = document.createElement('div');
  renderer.scrollNode = document.createElement('div');
  renderer.loaded = true;
  renderer.page = createMainPage();
  renderer.scrollTracking = true;
  return renderer;
};

const set = (text, patch = {}) => ({
  enabled: true, text, color: '#ff0000', sound: false,
  matchWord: false, matchCase: false, ...patch,
});

const say = (name, text) => ({
  html: `<span class="game say"><span class="name">${name}</span>`
    + ` говорит, <span class="message">"${text}"</span></span>`,
});

const ooc = (key, text) => ({
  html: `<span class="ooc"><span class="prefix">OOC:</span> <EM>${key}:</EM>`
    + ` <span class="message linkify">${text}</span></span>`,
});

const filter = (patch) => ({
  filterWords: '', filterNames: '', filterMode: 'collapse', ...patch,
});

const nodeOf = renderer => renderer.messages.at(-1).node;

beforeEach(() => {
  jest.spyOn(global, 'setInterval').mockImplementation(() => 0);
});

afterEach(() => {
  jest.restoreAllMocks();
});

describe('highlight set matching', () => {
  const firstTest = (sets, text) => {
    const [compiled] = compileHighlightSets(sets);
    return compiled ? compiled.test.test(text) : false;
  };

  test('terms are escaped, short ones dropped, disabled sets skipped', () => {
    expect(firstTest([set('hello.world')], 'hello.world')).toBe(true);
    expect(firstTest([set('hello.world')], 'helloXworld')).toBe(false);
    expect(compileHighlightSets([set('a, b')])).toEqual([]);
    expect(compileHighlightSets([set('кот', { enabled: false })])).toEqual([]);
    expect(firstTest([set('a-b')], 'a-b')).toBe(true);
  });

  test('whole word works for Cyrillic', () => {
    const word = [set('кот', { matchWord: true })];
    expect(firstTest(word, 'Это кот, да')).toBe(true);
    expect(firstTest(word, 'который час')).toBe(false);
    expect(firstTest(word, 'котёнок')).toBe(false);
  });

  test.each([
    [{ matchStart: true }, [true, true, false, false]],
    [{ matchEnd: true }, [true, false, true, false]],
    [{ matchStart: true, matchEnd: true }, [true, false, false, false]],
  ])('границы слова для %o', (options, expected) => {
    const sets = [set('кот', options)];
    expect(['«Кот!»', 'котёнок', 'бойкот', 'бойкотировать']
      .map(text => firstTest(sets, text))).toEqual(expected);
  });

  test('case is ignored unless asked', () => {
    expect(firstTest([set('Боб')], 'БОБ')).toBe(true);
    expect(firstTest([set('Боб', { matchCase: true })], 'боб')).toBe(false);
  });
});

describe('highlight sets in chat', () => {
  test('только речь учитывает имя говорящего, даже если в реплике нет совпадения', () => {
    const renderer = createReadyRenderer();
    const play = jest.spyOn(renderer, 'playHighlightSound').mockImplementation(() => {});
    renderer.setHighlightSets([set('Тест', { speechOnly: true, sound: true })]);
    renderer.processBatch([{
      html: '<span class="game say"><span class="name">Тестовый Образец</span> '
        + '<span class="message">говорит, "<span class="speech">Мяу</span>"</span></span>',
    }]);
    const node = nodeOf(renderer);
    expect(node.querySelector('.name .Chat__highlight').textContent).toBe('Тест');
    expect(node.textContent).toBe('Тестовый Образец говорит, "Мяу"');
    expect(play).toHaveBeenCalledTimes(1);
    renderer.setHighlightSets([set('Тест', { speechOnly: true, matchEnd: true })]);
    expect(node.querySelector('.Chat__highlight')).toBeNull();
  });

  test('по рации учитывается имя, без должности и названия канала', () => {
    const renderer = createReadyRenderer();
    renderer.setHighlightSets([set('Тест, Охрана, Офицер', { speechOnly: true })]);
    for (const author of ['Тестовый Образец',
      '<span class="radiojob">[Офицер] </span><a href="#">'
        + '<span class="radiojob-name">Тестовый Образец</span></a>']) {
      renderer.processBatch([{
        html: `<span class="secradio"><span class="name">[Охрана] ${author}</span> `
          + '<span class="message">говорит, "<span class="speech">Мяу</span>"</span></span>',
      }]);
      expect([...nodeOf(renderer).querySelectorAll('.Chat__highlight')]
        .map(mark => mark.textContent)).toEqual(['Тест']);
    }
  });

  test('только имена говорящих и реплики, без действий, эмоций и оповещений', () => {
    const renderer = createReadyRenderer();
    const play = jest.spyOn(renderer, 'playHighlightSound').mockImplementation(() => {});
    renderer.setHighlightSets([set('Боб, машет', { speechOnly: true, sound: true })]);
    renderer.processBatch([
      ooc('Боб', 'Боб'),
      { html: '<span class="emote"><span class="name">Боб</span> машет.</span>' },
      { html: '<span class="notice"><span class="name">Боб</span> хлопает вас по плечу.</span>' },
      { html: '<span class="radio">Боб подключился.</span>' },
      { html: '<span class="comradio"><span class="name">Боб</span> <span class="message">сообщает, '
        + '"<span class="robot device_speech">Боб</span>"</span></span>' },
      { html: '<span class="game say"><span class="name">Боб</span> <span class="message">машет.</span></span>' },
    ]);
    expect(play).not.toHaveBeenCalled();
    expect(renderer.messages.some(m => m.node.querySelector('.Chat__highlight')))
      .toBe(false);
    for (const channel of ['game say', 'secradio radio_loudspeaker', 'binarysay', 'alien']) {
      renderer.processBatch([{
        html: `<span class="${channel}"><span class="name">Боб</span> `
          + '<span class="message">машет, "<span class="speech">Привет, Боб!</span>"</span></span>',
      }]);
      expect(nodeOf(renderer).querySelectorAll('.Chat__highlight')).toHaveLength(2);
      expect(nodeOf(renderer).querySelector('.name .Chat__highlight').textContent)
        .toBe('Боб');
      expect(nodeOf(renderer).querySelector('.speech .Chat__highlight').textContent)
        .toBe('Боб');
    }
    expect(play).toHaveBeenCalledTimes(4);
  });

  test('переключение режима речи перекрашивает историю без звука', () => {
    const renderer = createReadyRenderer();
    const play = jest.spyOn(renderer, 'playHighlightSound').mockImplementation(() => {});
    renderer.processBatch([say('Боб', 'Боб, привет!')]);
    renderer.setHighlightSets([set('Боб, говорит', { sound: true })]);
    const marks = () => nodeOf(renderer).querySelectorAll('.Chat__highlight');
    expect(marks()).toHaveLength(3);
    renderer.setHighlightSets([set('Боб, говорит', { sound: true, speechOnly: true })]);
    expect(marks()).toHaveLength(2);
    expect(marks()[0].closest('.name')).not.toBeNull();
    expect(marks()[1].closest('.message')).not.toBeNull();
    expect(play).not.toHaveBeenCalled();
  });

  test('форматирование и верхний набор не создают ложную границу', () => {
    const renderer = createReadyRenderer();
    renderer.setHighlightSets([set('бой'), set('кот', { matchStart: true })]);
    renderer.processBatch([say('Анна', 'бойкот, <b>бой</b>&#8203;кот, котёнок')]);
    expect([...nodeOf(renderer).querySelectorAll('.Chat__highlight')]
      .map(mark => mark.textContent)).toEqual(['бой', 'бой', 'кот']);
  });

  test('склейка повторов учитывает приоритет тихого набора', () => {
    const renderer = createReadyRenderer();
    const play = jest.spyOn(renderer, 'playHighlightSound').mockImplementation(() => {});
    renderer.setHighlightSets([set('кот', { speechOnly: true }),
      set('кот', { sound: true })]);
    renderer.processBatch([say('Анна', 'кот'), say('Анна', 'кот')]);
    expect(renderer.messages[0].times).toBe(2);
    expect(play).not.toHaveBeenCalled();
  });

  test('the first set in the list wins a shared word', () => {
    const renderer = createReadyRenderer();
    renderer.setHighlightSets([
      set('Боб', { color: '#111111' }),
      set('Боб, капитан', { color: '#222222' }),
    ]);
    renderer.processBatch([say('Боб', 'где капитан')]);
    const spans = [...nodeOf(renderer).querySelectorAll('.Chat__highlight')];
    expect(spans.map(span => [span.textContent, span.style.backgroundColor]))
      .toEqual([['Боб', 'rgb(17, 17, 17)'], ['капитан', 'rgb(34, 34, 34)']]);
  });

  test('sound plays when any matched set has sound', () => {
    const renderer = createReadyRenderer();
    const play = jest.spyOn(renderer, 'playHighlightSound')
      .mockImplementation(() => {});
    renderer.setHighlightSets([set('кот'), set('пёс', { sound: true })]);
    renderer.processBatch([say('Боб', 'кот')]);
    expect(play).not.toHaveBeenCalled();
    renderer.processBatch([say('Боб', 'кот и пёс')]);
    expect(play).toHaveBeenCalledTimes(1);
  });

  test('a repeat folded into the badge plays only a sound set', () => {
    const renderer = createReadyRenderer();
    const play = jest.spyOn(renderer, 'playHighlightSound')
      .mockImplementation(() => {});
    jest.spyOn(Date, 'now').mockReturnValue(1000000);
    renderer.setHighlightSets([set('кот'), set('пёс', { sound: true })]);
    renderer.processBatch([{ text: 'кот' }]);
    renderer.processBatch([{ text: 'кот' }]);
    expect(play).not.toHaveBeenCalled();
    renderer.processBatch([{ text: 'пёс' }]);
    play.mockClear();
    renderer.processBatch([{ text: 'пёс' }]);
    expect(play).toHaveBeenCalledTimes(1);
    expect(renderer.messages.at(-1).times).toBe(2);
  });

  test('changing sets repaints the history', () => {
    const renderer = createReadyRenderer();
    renderer.setHighlightSets([set('кот', { color: '#111111' })]);
    renderer.processBatch([say('Боб', 'кот'), say('Боб', 'пёс')]);
    const [cat, dog] = renderer.messages.map(message => message.node);
    renderer.setHighlightSets([set('пёс', { color: '#222222' })]);
    expect(cat.querySelector('.Chat__highlight')).toBeNull();
    expect(cat.classList.contains('ChatMessage--highlighted')).toBe(false);
    expect(cat.textContent).toBe('Боб говорит, "кот"');
    expect(dog.querySelector('.Chat__highlight').style.backgroundColor)
      .toBe('rgb(34, 34, 34)');
    expect(dog.classList.contains('ChatMessage--highlighted')).toBe(true);
  });

  test('a sound toggle alone does not touch the history', () => {
    const renderer = createReadyRenderer();
    renderer.setHighlightSets([set('кот')]);
    renderer.processBatch([say('Боб', 'кот')]);
    const span = nodeOf(renderer).querySelector('.Chat__highlight');
    renderer.setHighlightSets([set('кот', { sound: true })]);
    expect(nodeOf(renderer).querySelector('.Chat__highlight')).toBe(span);
    expect(renderer.highlightSoundEnabled).toBe(true);
  });
});

describe('message filter', () => {
  test('a word collapses the message into a grey line that opens on click', () => {
    const renderer = createReadyRenderer();
    renderer.setMessageFilter(filter({ filterWords: 'спойлер' }));
    renderer.processBatch([say('Боб', 'тут спойлер')]);
    const node = nodeOf(renderer);
    const label = node.querySelector('.ChatMessage__filteredLabel');
    expect(label.textContent).toBe('скрыто (слово «спойлер»)');
    expect(node.classList.contains('ChatMessage--filtered')).toBe(true);
    expect(node.querySelector('.ChatMessage__filteredBody').textContent)
      .toBe('Боб говорит, "тут спойлер"');
    label.dispatchEvent(new MouseEvent('click', { bubbles: true }));
    expect(node.classList.contains('ChatMessage--filteredOpen')).toBe(true);
    label.dispatchEvent(new MouseEvent('click', { bubbles: true }));
    expect(node.classList.contains('ChatMessage--filteredOpen')).toBe(false);
  });

  test('words match whole words only', () => {
    const renderer = createReadyRenderer();
    renderer.setMessageFilter(filter({ filterWords: 'кот' }));
    renderer.processBatch([say('Боб', 'который час')]);
    expect(renderer.messages[0].filterReason).toBeNull();
  });

  test('character names match in speech, emotes and LOOC, BYOND keys are ignored', () => {
    const renderer = createReadyRenderer();
    renderer.setMessageFilter(filter({
      filterNames: 'Боб, foobar', filterWords: 'foobar, спойлер',
    }));
    renderer.processBatch([
      say('[Общий] Боб Смит', 'привет'),
      say('Бобби', 'привет'),
      { html: '<span class="emote"><b>Боб Смит</b> кивает.</span>' },
      { html: '<span class="looc"><span class="prefix">LOOC:</span> '
        + '<em>Боб Смит:</em> <span class="message">привет</span></span>' },
      { html: '<font color="#6699cc"><b>'
        + '(<a href="?_src_=holder;adminplayerobservefollow=1">FLW</a>) '
        + '<span class="prefix">LOOC:</span> <em>foobar/Боб Смит:</em> '
        + '<span class="message">привет</span></b></font>' },
      { html: '<span class="looc">'
        + '(<a href="?_src_=holder;adminplayerobservefollow=1">FLW</a>) '
        + '<span class="prefix">LOOC:</span> <em>foobar/Ева:</em> '
        + '<span class="message">привет</span></span>' },
      ooc('Foo Bar', 'привет'),
      ooc('foobar', 'привет'),
      { html: '<font color="#002eb8"><b><span class="prefix">Antag OOC:</span> '
        + '<em>foobar:</em> <span class="message">привет</span></b></font>' },
      ooc('foobar', 'тут спойлер'),
    ]);
    expect(renderer.messages.map(message => message.filterReason)).toEqual([
      'игрок Боб', null, 'игрок Боб', 'игрок Боб', 'игрок Боб', null,
      null, null, null, 'слово «спойлер»',
    ]);
  });

  test('hide mode removes the message without a line', () => {
    const renderer = createReadyRenderer();
    renderer.setMessageFilter(filter({ filterWords: 'спам', filterMode: 'hide' }));
    renderer.processBatch([say('Боб', 'спам')]);
    const node = nodeOf(renderer);
    expect(node.classList.contains('ChatMessage--filteredHidden')).toBe(true);
    expect(node.querySelector('.ChatMessage__filteredLabel')).toBeNull();
  });

  test.each([
    ['admin PM', '<span class="pm"><span class="prefix">ПМ:</span> спам</span>'],
    ['ticket', '<span class="adminhelp">Тикет: спам</span>'],
    ['admin OOC', '<span class="adminooc"><EM>Админ:</EM> спам</span>'],
    ['announcement', '<span class="priority_announcement">спам</span>'],
    ['minor announcement', '<span class="minorannounce">спам</span>'],
    ['system', '<span class="boldannounce">спам</span>'],
    ['admin chat', '<span class="adminsay">спам</span>'],
  ])('%s is never hidden', (_, html) => {
    const renderer = createReadyRenderer();
    renderer.setMessageFilter(filter({ filterWords: 'спам', filterNames: 'Админ' }));
    renderer.processBatch([{ html }]);
    expect(renderer.messages[0].filterReason).toBeNull();
    expect(nodeOf(renderer).querySelector('.ChatMessage__filteredLabel'))
      .toBeNull();
  });

  test('hidden messages neither highlight, nor ring, nor count as unread', () => {
    const renderer = createReadyRenderer();
    const play = jest.spyOn(renderer, 'playHighlightSound')
      .mockImplementation(() => {});
    const emit = jest.spyOn(renderer.events, 'emit');
    renderer.setHighlightSets([set('Боб', { sound: true })]);
    renderer.setMessageFilter(filter({ filterNames: 'Боб' }));
    renderer.processBatch([say('Боб', 'привет'), say('Ева', 'пока')]);
    expect(play).not.toHaveBeenCalled();
    expect(renderer.messages[0].node.querySelector('.Chat__highlight'))
      .toBeNull();
    expect(emit).toHaveBeenCalledWith('batchProcessed', { localchat: 1 });
  });

  test('a folded repeat of a hidden message stays silent', () => {
    const renderer = createReadyRenderer();
    const play = jest.spyOn(renderer, 'playHighlightSound')
      .mockImplementation(() => {});
    jest.spyOn(Date, 'now').mockReturnValue(1000000);
    renderer.setHighlightSets([set('пёс', { sound: true })]);
    renderer.setMessageFilter(filter({ filterWords: 'спам' }));
    renderer.processBatch([{ text: 'спам пёс' }]);
    renderer.processBatch([{ text: 'спам пёс' }]);
    expect(renderer.messages).toHaveLength(1);
    expect(play).not.toHaveBeenCalled();
  });

  test('changing the filter re-applies it to the history and back', () => {
    const renderer = createReadyRenderer();
    renderer.setHighlightSets([set('кот')]);
    renderer.processBatch([say('Боб', 'кот'), say('Ева', 'кот')]);
    const bob = renderer.messages[0].node;
    renderer.setMessageFilter(filter({ filterNames: 'Боб' }));
    expect(renderer.messages.map(message => !!message.filterReason))
      .toEqual([true, false]);
    expect(bob.querySelector('.Chat__highlight')).toBeNull();
    renderer.setMessageFilter(filter());
    expect(renderer.messages[0].filterReason).toBeNull();
    expect(bob.querySelector('.ChatMessage__filteredLabel')).toBeNull();
    expect(bob.textContent).toBe('Боб говорит, "кот"');
    expect(bob.querySelector('.Chat__highlight').textContent).toBe('кот');
  });

  test('search skips hidden messages', () => {
    const renderer = createReadyRenderer();
    renderer.setMessageFilter(filter({ filterNames: 'Боб' }));
    renderer.processBatch([say('Боб', 'ключ'), say('Ева', 'ключ')]);
    expect(renderer.searchMessages('ключ').total).toBe(1);
  });

  test('empty lists switch the filter off', () => {
    expect(compileMessageFilter(filter({ filterWords: ' , a ' }))).toBeNull();
  });
});
