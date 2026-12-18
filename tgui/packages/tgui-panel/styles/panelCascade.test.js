import { SPEECH_STATE_CLASSES, SPEECH_STATE_EFFECTS } from '../chat/messageFx';
import { buildTypeOverrideCss } from '../chat/typeOverrides';
import { CHAT_STYLES, GAME_EFFECTS, TYPE_ANIM_KEYFRAMES } from '../settings/constants';
import { compilePanelCss, contrast, over, parseColor, parseRules, resolveVars, winningDeclaration } from './cssCascade';

// Собранный бандл и стиль вкладки "Каналы" после него, как в панели.
let bundle;
const rulesWith = (typeOverrides, extra = '') => parseRules(bundle + '\n'
  + buildTypeOverrideCss(typeOverrides || {}) + extra);

beforeAll(() => {
  bundle = compilePanelCss();
});

afterEach(() => {
  document.body.innerHTML = '';
});

// Правила чат-листа, как их пишет generate_css() в batched_spritesheet.dm.
const SPRITESHEET_CSS = '\n.chat16x16{display:inline-block;width:16px;'
  + 'height:16px;background-repeat:no-repeat;}'
  + '\n.chat16x16.job-syndicate{background-position:-16px 0;}';

// Подложка панели вокруг чата: base.scss тёмной темы и светлой.
const PANEL_BG = { dark: '#202020', light: '#eeeeee' };

const mount = (theme, rootClasses, messageClasses) => {
  const wrap = document.createElement('div');
  wrap.className = theme === 'light' ? 'theme-light' : '';
  wrap.innerHTML = '<div class="Chat ' + rootClasses + '">'
    + '<div class="ChatMessage ' + messageClasses + '">text'
    + '<span class="Chat__badge"></span></div></div>';
  document.body.appendChild(wrap);
  const root = wrap.firstChild;
  return { root, message: root.firstChild, badge: root.querySelector('.Chat__badge') };
};

const resolved = (rules, node, property, pseudo) => {
  const decl = winningDeclaration(rules, node, property, pseudo);
  return decl ? resolveVars(rules, node, decl.value) : null;
};

describe.each(['dark', 'light'])('%s examine layout', theme => {
  test('portrait placeholder follows the chat theme', () => {
    const { message } = mount(theme, '', '');
    message.innerHTML = '<div class="examine_block">'
      + '<img class="examine_placeholder examine_placeholder_dark">'
      + '<img class="examine_placeholder examine_placeholder_light"></div>';
    const rules = rulesWith({});
    for (const variant of ['dark', 'light']) {
      const placeholder = message.querySelector('.examine_placeholder_' + variant);
      expect(resolved(rules, placeholder, 'display'))
        .toBe(theme === variant ? 'inline-block' : 'none');
      expect(resolved(rules, placeholder, 'width')).toBe('128px');
      expect(resolved(rules, placeholder, 'height')).toBe('128px');
    }
  });

  test('portraits override sprite rendering without affecting item icons', () => {
    const { message } = mount(theme, '', '');
    message.innerHTML = '<div class="examine_block">'
      + '<img class="examine_portrait"><img class="examine_thumb">'
      + '<img class="icon"></div>';
    const rules = rulesWith({});
    const portrait = message.querySelector('.examine_portrait');
    const thumb = message.querySelector('.examine_thumb');
    const icon = message.querySelector('.icon');
    expect(resolved(rules, portrait, 'image-rendering')).toBe('auto');
    expect(resolved(rules, thumb, 'image-rendering')).toBe('auto');
    expect(resolved(rules, portrait, 'width')).toBe('128px');
    expect(resolved(rules, thumb, 'width')).toBe('40px');
    expect(resolved(rules, icon, 'image-rendering')).toBe('pixelated');
  });

  test('record values wrap and equipment labels stay on one line', () => {
    const { message } = mount(theme, '', '');
    message.innerHTML = '<table class="examine_table examine_records">'
      + '<tr><td>DNA</td><td>long-value</td></tr></table>'
      + '<table class="examine_table examine_equipment">'
      + '<tr><td>Equipment</td><td>Item</td></tr></table>';
    const rules = rulesWith({});
    const record = message.querySelector('.examine_records');
    const label = message.querySelector('.examine_equipment td');
    expect(resolved(rules, record, 'table-layout')).toBe('fixed');
    expect(resolved(rules, record.querySelector('td + td'), 'overflow-wrap'))
      .toBe('anywhere');
    expect(resolved(rules, label, 'white-space')).toBe('nowrap');
  });
});

describe('scanner bar', () => {
  const SCANNER = 'ChatMessage--anim-scanner ChatMessage--type-radio';
  const barRuns = (rules, message) => {
    const content = resolved(rules, message, 'content', '::after');
    const animation = resolved(rules, message, 'animation-name', '::after');
    return !!content && content !== 'none'
      && !!animation && animation.startsWith('chatScannerBar');
  };
  test('chat-wide scanner runs the bar', () => {
    const { message } = mount('dark', '', SCANNER);
    expect(barRuns(rulesWith({}), message)).toBe(true);
  });
  test.each(['none', 'fadein', 'teletype'])(
    'channel animation %s stops the chat-wide bar', anim => {
      const { message } = mount('dark', '', SCANNER);
      expect(barRuns(rulesWith({ radio: { anim } }), message)).toBe(false);
    });
  test('channel scanner runs the bar under another chat animation', () => {
    const { message } = mount('dark', '',
      'ChatMessage--anim-fadein ChatMessage--type-radio');
    expect(barRuns(rulesWith({}), message)).toBe(false);
    expect(barRuns(rulesWith({ radio: { anim: 'scanner' } }), message))
      .toBe(true);
  });
  test('settled and highlighted messages keep still', () => {
    const settled = mount('dark', '', SCANNER + ' ChatMessage--settled');
    expect(barRuns(rulesWith({}), settled.message)).toBe(false);
    const awake = mount('dark', 'Chat--noSettle',
      SCANNER + ' ChatMessage--settled');
    expect(barRuns(rulesWith({}), awake.message)).toBe(true);
    const highlighted = mount('dark', '',
      SCANNER + ' ChatMessage--highlighted');
    expect(barRuns(rulesWith({}), highlighted.message)).toBe(false);
  });
});

describe.each(['dark', 'light'])('%s theme', theme => {
  const ACCENT = '#00ff00';
  const accented = '\n.Chat { --chat-accent: ' + ACCENT + '; }';

  // Цвет текста стиля читается на его фоне (или на подложке панели).
  test.each(CHAT_STYLES.map(style => style.id))('style %s text is readable',
    id => {
      const rules = rulesWith({});
      const { root } = mount(theme, 'Chat--style-' + id, '');
      const panel = parseColor(PANEL_BG[theme]);
      const bgValue = resolved(rules, root, 'background-color');
      const bg = bgValue ? over(parseColor(bgValue), panel) : panel;
      const text = resolved(rules, root, 'color');
      expect([id, text]).toEqual([id, expect.any(String)]);
      const ratio = contrast(over(parseColor(text), bg), bg);
      expect([id, text, bgValue, ratio >= 4.5])
        .toEqual([id, text, bgValue, true]);
    });

  // Полоса канала перекрывает полосу стиля, подсветка - их обе. У неона
  // полоса и есть цвет акцента, подсветка там видна по заливке.
  test.each(CHAT_STYLES.map(style => style.id))('style %s: stripes and highlight',
    id => {
      const rules = rulesWith({ radio: { border: '#123456' } }, accented);
      const plain = mount(theme, 'Chat--style-' + id,
        'ChatMessage--type-radio');
      expect([id, resolved(rules, plain.message, 'border-left-color')])
        .toEqual([id, expect.stringContaining('#123456')]);
      const lit = mount(theme, 'Chat--style-' + id,
        'ChatMessage--type-radio ChatMessage--highlighted');
      const stripe = winningDeclaration(rules, lit.message,
        'border-left-color');
      expect([id, stripe.selector]).toEqual([id,
        expect.not.stringContaining('ChatMessage--type-')]);
      if (id === 'neon') {
        return;
      }
      const property = id === 'vaporwave' ? 'border-image' : 'border-left-color';
      const winner = winningDeclaration(rules, lit.message, property);
      expect([id, winner.selector]).toEqual([id,
        expect.stringMatching(/ChatMessage--highlighted(?!\))/)]);
      expect([id, resolveVars(rules, lit.message, winner.value)])
        .toEqual([id, expect.stringContaining(ACCENT)]);
    });

  test.each(['darkpro', 'cyberpunk', 'sakura', 'space'])(
    'style %s stripe follows the accent', id => {
      const rules = rulesWith({}, accented);
      const { message } = mount(theme, 'Chat--style-' + id, '');
      expect([id, resolved(rules, message, 'border-left-color')])
        .toEqual([id, expect.stringContaining(ACCENT)]);
      const second = message.cloneNode(true);
      message.parentNode.appendChild(second);
      expect([id, resolved(rules, second, 'border-left-color')])
        .toEqual([id, expect.stringContaining(ACCENT)]);
    });

  // Подложка берёт фон стиля, без него - фон темы.
  test.each([
    ['holo', { dark: '#07141c', light: '#e4f2f6' }],
    ['blackbox', { dark: '#060504', light: '#060504' }],
    ['ntfax', { dark: '#f3efe4', light: '#f3efe4' }],
    ['classic', { dark: '#000', light: '#fff' }],
    ['terminal', { dark: '#161c16', light: '#e2e4e2' }],
    ['retro', { dark: '#030303', light: '#fefef0' }],
    ['cyberpunk', { dark: '#0b0215', light: '#f0ebf9' }],
    ['sakura', { dark: '#27151a', light: '#fef5f7' }],
    ['space', { dark: '#09061e', light: '#ebebfe' }],
    ['vaporwave', { dark: '#150228', light: '#f9f0fe' }],
  ])('message backing of %s takes the style background', (id, colors) => {
    const backing = '\n.Chat { --chat-msg-backing: 40%; }';
    const { message } = mount(theme, 'Chat--style-' + id, '');
    expect(resolved(rulesWith({}, backing), message, 'box-shadow')
      .replace(/\s+/g, ' '))
      .toBe('inset 0 0 0 100vmax transparent, inset 0 0 0 100vmax color-mix('
        + 'in srgb, ' + colors[theme] + ' 40%, transparent)');
  });

  // Тень подложки ложится поверх фона: оттенок канала и наведение - над ней.
  const BACKING = '\n.Chat { --chat-msg-backing: 40%; }';
  const RADIO_TINT = { radio: { border: '#336699', tint: true } };
  test('channel tint stays above the message backing', () => {
    const { message } = mount(theme, '', 'ChatMessage--type-radio');
    const shadow = resolved(rulesWith(RADIO_TINT, BACKING), message, 'box-shadow');
    expect(shadow.startsWith('inset 0 0 0 100vmax rgba(51, 102, 153, 0.08), '
      + 'inset 0 0 0 100vmax color-mix(')).toBe(true);
    // Без подложки оттенок - обычный фон, тени нет.
    expect(resolved(rulesWith(RADIO_TINT), message, 'background-color'))
      .toBe('rgba(51, 102, 153, 0.08)');
    expect(resolved(rulesWith(RADIO_TINT), message, 'box-shadow')).toBeNull();
  });

  // jsdom не знает :hover - подменяем его классом.
  test('hover stays above the message backing', () => {
    const rules = rulesWith({}, BACKING).map(rule => ({ ...rule,
      selectors: rule.selectors.map(sel => sel.replaceAll(':hover', '.is-hover')) }));
    const { message } = mount(theme, 'Chat--hover', 'is-hover');
    const tint = resolved(rules, message, 'background-color');
    expect(tint.startsWith('rgba(')).toBe(true);
    expect(resolved(rules, message, 'box-shadow').startsWith(
      'inset 0 0 0 100vmax ' + tint + ', ')).toBe(true);
  });

  test('vaporwave stripe and cyberpunk badge follow the accent', () => {
    const rules = rulesWith({}, accented);
    const vapor = mount(theme, 'Chat--style-vaporwave', '');
    expect(resolved(rules, vapor.message, 'border-image'))
      .toContain(ACCENT);
    const cyber = mount(theme, 'Chat--style-cyberpunk', '');
    expect(resolved(rules, cyber.badge, 'background-color')).toBe(ACCENT);
  });
});

describe.each(['dark', 'light'])('radio job tags, %s theme', theme => {
  const tag = mode => {
    const rules = rulesWith({});
    const { message } = mount(theme, mode, '');
    message.innerHTML = '<span class="radiojob radiojob-synd radiojob-f-synd'
      + ' radiojob-legacy-synd">[Syndicate Operative]</span>';
    return resolved(rules, message.firstChild, 'color');
  };
  test('"as before" mode keeps the old faction color', () => {
    expect(tag('Chat--rjLegacy')).toBe('#8f4a4b');
    expect(tag('')).not.toBe('#8f4a4b');
  });
  // Разметка say.dm: значок, класс старого вывода первым, у имени свой класс.
  const line = rootClasses => {
    const rules = rulesWith({}, SPRITESHEET_CSS);
    const { message } = mount(theme, rootClasses, '');
    message.innerHTML = '<span class="radiojob-icon chat16x16 job-syndicate">'
      + '</span><span class="radiojob-legacy-synd radiojob radiojob-synd'
      + ' radiojob-f-synd">[Syndicate Operative]</span> <span class='
      + '"radiojob-name radiojob-synd radiojob-f-synd'
      + ' radiojob-name-legacy-synd">Ivan</span>';
    const [icon, tagNode, name] = message.children;
    return {
      icon: winningDeclaration(rules, icon, 'display').value,
      tag: resolved(rules, tagNode, 'color'),
      name: resolved(rules, name, 'color'),
    };
  };
  test('names follow the tag in "as before" mode', () => {
    const legacy = line('Chat--rjLegacy Chat--rjNames');
    expect(legacy.name).toBe('#8f4a4b');
    expect(legacy.name).toBe(legacy.tag);
    const department = line('Chat--rjNames');
    expect(department.name).toBe(department.tag);
    expect(department.name).not.toBe('#8f4a4b');
  });
  test('job icon shows unless turned off', () => {
    expect(line('').icon).toBe('inline-block');
    expect(line('Chat--hideRadioJobs').icon).toBe('inline-block');
    expect(line('Chat--rjNoIcon').icon).toBe('none');
  });
});

// Встряска крика и качка головокружения не отменяют анимацию появления.
describe('block effects keep the entrance', () => {
  const animation = (rootClasses, messageClasses, typeOverrides) => {
    const rules = rulesWith(typeOverrides);
    const { message } = mount('dark', rootClasses, messageClasses);
    return resolved(rules, message, 'animation');
  };
  test.each(Object.keys(TYPE_ANIM_KEYFRAMES))('chat-wide %s', anim => {
    for (const fx of ['hop', 'shake', 'sway']) {
      const value = animation('', 'ChatMessage--anim-' + anim
        + ' ChatMessage--fx-' + fx);
      expect([anim, fx, value]).toEqual([anim, fx,
        expect.stringMatching(new RegExp('^' + TYPE_ANIM_KEYFRAMES[anim]
          + ' .*, fx-' + fx + ' '))]);
    }
  });
  test('channel animation and no animation', () => {
    expect(animation('', 'ChatMessage--anim-fadein ChatMessage--type-radio'
      + ' ChatMessage--fx-shake', { radio: { anim: 'teletype' } }))
      .toMatch(/^chatTeletype .*, fx-shake /);
    expect(animation('', 'ChatMessage--anim-fadein ChatMessage--type-radio'
      + ' ChatMessage--fx-shake', { radio: { anim: 'none' } }))
      .toMatch(/^none, fx-shake /);
    expect(animation('', 'ChatMessage--fx-shake')).toMatch(/^none, fx-shake /);
  });
  test('switched off effect leaves the entrance alone', () => {
    const value = animation('Chat--fxOff-yell',
      'ChatMessage--anim-fadein ChatMessage--fx-shake');
    expect(value).toMatch(/^chatFadeIn /);
    expect(value).not.toContain('fx-shake');
    const hop = animation('Chat--fxOff-cheerful',
      'ChatMessage--anim-fadein ChatMessage--fx-hop');
    expect(hop).toMatch(/^chatFadeIn /);
    expect(hop).not.toContain('fx-hop');
  });
});

// Настоящее состояние на том же спане отменяет манеру отыгрыша целиком.
const MANNER_CLASSES = GAME_EFFECTS.filter(effect => effect.manner)
  .map(effect => effect.sample.match(/class="([a-z_]+)"/)[1]);
const SPAN_PROPS = ['color', 'text-shadow', 'animation', 'opacity',
  'font-family', 'mask', '-webkit-mask'];

describe.each(['dark', 'light'])('%s theme: real state over manner', theme => {
  test.each(SPEECH_STATE_CLASSES)('%s cancels every manner', state => {
    const rules = rulesWith({});
    for (const manner of MANNER_CLASSES) {
      const { message } = mount(theme, '', '');
      message.innerHTML = '<span class="' + state + ' ' + manner + '">a</span>'
        + '<span class="' + state + '">b</span>';
      const [both, only] = message.children;
      for (const prop of SPAN_PROPS) {
        expect([manner, prop, winningDeclaration(rules, both, prop)?.selector])
          .toEqual([manner, prop, winningDeclaration(rules, only, prop)?.selector]);
      }
    }
  });
  test.each(SPEECH_STATE_CLASSES)('switched off %s lets every manner through', state => {
    const rules = rulesWith({});
    for (const manner of MANNER_CLASSES) {
      const { message } = mount(theme,
        'Chat--fxOff-' + SPEECH_STATE_EFFECTS[state], '');
      message.innerHTML = '<span class="' + state + ' ' + manner + '">a</span>'
        + '<span class="' + manner + '">b</span>';
      const [both, only] = message.children;
      for (const prop of SPAN_PROPS) {
        expect([manner, prop, winningDeclaration(rules, both, prop)?.selector])
          .toEqual([manner, prop, winningDeclaration(rules, only, prop)?.selector]);
      }
    }
  });
  test('a live state still cancels the manner when another is off', () => {
    const rules = rulesWith({});
    const twoStates = (rootClasses, spanClasses) => {
      const { message } = mount(theme, rootClasses, '');
      message.innerHTML = '<span class="' + spanClasses + '">a</span>';
      return winningDeclaration(rules, message.firstChild, 'color')?.selector
        || '';
    };
    expect(twoStates('Chat--fxOff-tremble', 'tremble shiver angry_speech'))
      .not.toMatch(/\.angry_speech$/);
    expect(twoStates('Chat--fxOff-tremble Chat--fxOff-shiver',
      'tremble shiver angry_speech')).toMatch(/\.angry_speech$/);
  });
  test.each(MANNER_CLASSES)('%s alone keeps its look', manner => {
    const rules = rulesWith({});
    const { message } = mount(theme, '', '');
    message.innerHTML = '<span class="' + manner + '">a</span>';
    const owners = SPAN_PROPS.map(prop =>
      winningDeclaration(rules, message.firstChild, prop)?.selector || '');
    expect(owners.some(sel => sel.endsWith('.' + manner))).toBe(true);
  });
});

// Без движения (reduced motion) слой стоит на первом кадре, а не на пике.
test.each([
  ['holo', 2, 'bgHoloScan'],
  ['pulse', 1, 'bgPulseCore'],
  ['bluespace', 3, 'bgPulseCore'],
  ['orbit', 3, 'bgBreathe'],
])('background %s layer %i rests on its first frame', (id, layer, name) => {
  const head = '@keyframes ' + name + ' {';
  const body = bundle.slice(bundle.indexOf(head) + head.length);
  const first = body.slice(body.indexOf('{') + 1, body.indexOf('}'));
  const frame = [...first.matchAll(/([a-z-]+):\s*([^;]+);/g)];
  expect(frame.length).toBeGreaterThan(0);
  const wrap = document.createElement('div');
  wrap.innerHTML = '<div class="Chat Chat--bgAnim-' + id + '"><div class="ChatBg">'
    + [1, 2, 3].map(n => '<div class="ChatBg__layer ChatBg__layer--' + n
      + '"></div>').join('') + '</div></div>';
  document.body.appendChild(wrap);
  const node = wrap.querySelector('.ChatBg__layer--' + layer);
  const rules = rulesWith({});
  for (const [, prop, value] of frame) {
    expect([prop, resolved(rules, node, prop)]).toEqual([prop, value.trim()]);
  }
});

// Цветные эффекты речи читаются на подложке панели в обеих темах.
const COLORED_SPEECH = ['shiver', 'pained_speech', 'sultry_speech',
  'angry_speech', 'sad_speech', 'cold_speech', 'cheerful_speech',
  'eerie_speech', 'monotone_speech'];

const mixColor = (value, current) => {
  const mix = value.match(/^color-mix\(in srgb, currentColor (\d+)%, (#[0-9a-f]+)\)$/i);
  expect([value, mix]).toEqual([value, expect.anything()]);
  const share = parseInt(mix[1], 10) / 100;
  const tint = parseColor(mix[2]);
  return [0, 1, 2].map(k => current[k] * share + tint[k] * (1 - share))
    .concat(current[3] * share + tint[3] * (1 - share));
};

describe.each(['dark', 'light'])('%s theme speech colors', theme => {
  test.each(COLORED_SPEECH)('%s is readable', cls => {
    const rules = rulesWith({});
    const { root, message } = mount(theme, '', '');
    message.innerHTML = '<span class="' + cls + '">text</span>';
    const span = message.firstChild;
    const panel = parseColor(PANEL_BG[theme]);
    const base = over(parseColor(resolved(rules, root, 'color')), panel);
    const own = resolved(rules, span, 'color');
    const opacity = parseFloat(resolved(rules, span, 'opacity') ?? '1');
    const text = mixColor(own, base);
    text[3] *= opacity;
    const ratio = contrast(over(text, panel), panel);
    expect([cls, own, ratio >= 4.5]).toEqual([cls, own, true]);
  });
  test.each(COLORED_SPEECH)('%s switches off with its toggle', cls => {
    const rules = rulesWith({});
    const id = GAME_EFFECTS.find(effect => effect.sample
      .includes('class="' + cls + '"')).id;
    const { message } = mount(theme, 'Chat--fxOff-' + id, '');
    message.innerHTML = '<span class="' + cls + '">text</span>';
    expect(winningDeclaration(rules, message.firstChild, 'color')).toBeFalsy();
  });
});

// Светлые частицы и линии на светлой теме темнеют и глушатся.
test.each(['snow', 'hyperspace', 'crtnoise', 'dust', 'radiation', 'meteors',
  'beacon', 'vents'])('background %s has a light theme variant', id => {
  const rules = rulesWith({});
  const layerOpacity = theme => {
    const wrap = document.createElement('div');
    wrap.className = theme === 'light' ? 'theme-light' : '';
    wrap.innerHTML = '<div class="Chat Chat--bgAnim-' + id + '">'
      + '<div class="ChatBg"></div></div>';
    document.body.appendChild(wrap);
    return winningDeclaration(rules, wrap.querySelector('.ChatBg'), 'opacity');
  };
  expect(layerOpacity('light').selector).toContain('.theme-light');
  expect(layerOpacity('dark').selector).not.toContain('.theme-light');
});
