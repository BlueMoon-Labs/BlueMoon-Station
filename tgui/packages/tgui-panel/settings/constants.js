/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

export const SETTINGS_TABS = [
  {
    id: 'general',
    name: 'Основные',
  },
  {
    id: 'filters',
    name: 'Подсветка и фильтры',
  },
  {
    id: 'appearance',
    name: 'Оформление',
  },
  {
    id: 'textStyles',
    name: 'Стили текста',
  },
  {
    id: 'channels',
    name: 'Каналы',
  },
  {
    id: 'effects',
    name: 'Игровые эффекты',
  },
  {
    id: 'chatPage',
    name: 'Вкладки чата',
  },
];

// Стили сообщений, доступные для кастомизации игроком.
// id совпадает с CSS-классом спана и именем переменной --cs-<id>-color.
// extraClasses - дополнительные спаны, которые красятся той же переменной
// и сбрасываются тем же plain-классом.
export const MESSAGE_STYLES = [
  { id: 'emote', name: 'Эмоции', example: '* Пример эмоции персонажа' },
  { id: 'whisper', name: 'Шёпот', example: 'Пример шёпота' },
  { id: 'singing', name: 'Пение', example: 'Пример песни ~' },
  { id: 'lewd', name: 'НСФВ', example: 'Пример непристойной фразы' },
  { id: 'purr', name: 'Мурчание', example: 'Пример мурчания' },
  { id: 'croon', name: 'Воркование', example: 'Пример воркования' },
  { id: 'deadsay', name: 'Мёртвые', example: 'Пример речи призрака' },
  {
    id: 'telepathy',
    name: 'Телепатия',
    example: 'Пример телепатии',
    extraClasses: ['telepathybold'],
  },
  { id: 'signlang', name: 'Жесты', example: 'Пример жестовой речи' },
  { id: 'thought', name: 'Мысли', example: 'Пример мысли' },
  { id: 'dream', name: 'Сны', example: 'Пример сна' },
];

// Начертание текста стиля: пусто = как в теме.
export const MESSAGE_STYLE_FONTS = [
  { id: '', name: 'Тема' },
  { id: 'normal', name: 'Обычный' },
  { id: 'italic', name: 'Курсив' },
  { id: 'bold', name: 'Жирный' },
  { id: 'bolditalic', name: 'Жирный курсив' },
];

// Декоративные анимации стиля: пусто = как в теме.
// css - значение свойства animation; кейфреймы cs-* лежат в Chat.scss.
// Свечение перерисовывает text-shadow всего чата, поэтому идёт 15 шагами в секунду.
export const MESSAGE_STYLE_ANIMATIONS = [
  { id: '', name: 'Тема', css: null },
  { id: 'none', name: 'Нет', css: 'none' },
  {
    id: 'pulse',
    name: 'Пульс',
    css: 'cs-pulse 2000ms ease-in-out infinite alternate',
  },
  {
    id: 'glow',
    name: 'Свечение',
    css: 'cs-glow 2400ms steps(36) infinite alternate',
  },
  {
    id: 'flicker',
    name: 'Мерцание',
    css: 'cs-flicker 1600ms steps(4) infinite',
  },
  {
    id: 'rainbow',
    name: 'Радуга',
    css: 'cs-rainbow 6000ms linear infinite',
  },
];

// Игровые эффекты текста. Каждый выключается отдельно.
// manner - манера речи, которую игрок выбирает сам для отыгрыша.
// Состояния тоже можно выбрать манерой (опьянение, дрожь...).
const MANNER_NOTE = ' Так же звучит манера речи, выбранная в окне «Манера речи».';

export const GAME_EFFECTS = [
  { id: 'tremble', name: 'Дрожь', tooltip: 'Заикание и сильный тремор говорящего.' + MANNER_NOTE, sample: '<span class="tremble">Я н-не боюсь</span>' },
  { id: 'yell', name: 'Встряска при крике', tooltip: 'Строка с криком один раз вздрагивает', sample: '<span class="yell">Стоять!</span>' },
  { id: 'drunk', name: 'Опьянение', tooltip: 'Речь пьяного плывёт.' + MANNER_NOTE, sample: '<span class="drunk_speech">Ещё по одной</span>' },
  { id: 'gasp', name: 'Удушье', tooltip: 'Речь задыхающегося бледнеет к концу.' + MANNER_NOTE, sample: '<span class="gasp_speech">Воздуха...</span>' },
  { id: 'pant', name: 'Одышка', tooltip: 'Запыхавшийся говорит рывками, между вдохами.' + MANNER_NOTE, sample: '<span class="pant_speech">Сейчас... отдышусь</span>' },
  { id: 'pained', name: 'Сквозь боль', tooltip: 'Речь раненого вспыхивает красным от боли.' + MANNER_NOTE, sample: '<span class="pained_speech">Мне... больно</span>' },
  { id: 'sleepy', name: 'Сонливость', tooltip: 'Речь засыпающего тускнеет и плывёт.' + MANNER_NOTE, sample: '<span class="sleepy_speech">Ещё пять минуточек</span>' },
  { id: 'shiver', name: 'Озноб', tooltip: 'Речь замёрзшего дрожит от холода.' + MANNER_NOTE, sample: '<span class="shiver">Х-холодно</span>' },
  { id: 'muffled', name: 'Приглушённость', tooltip: 'Речь сквозь кляп и при повреждённых ушах.' + MANNER_NOTE, sample: '<span class="muffled_speech">Ммф, помогите</span>' },
  { id: 'radio_static', name: 'Помехи рации', tooltip: 'Сообщения по рации при плохом сигнале', sample: '<span class="radio_static">[Общий] ...приём...</span>' },
  { id: 'hallucination', name: 'Галлюцинации', tooltip: 'Иногда чужая речь искажается, пока вы галлюцинируете', sample: '<span class="hear_hallucination">Они за тобой</span>' },
  { id: 'druggy', name: 'Вещества', tooltip: 'Под веществами цвет речи плывёт', sample: '<span class="hear_druggy">Как красиво</span>' },
  { id: 'dizzy', name: 'Головокружение', tooltip: 'При головокружении строки покачиваются', sample: '<span class="hear_dizzy">Всё кружится</span>' },
  { id: 'sultry', manner: true, name: 'Томно', tooltip: 'Мягкое розовое свечение. Манеру речи игрок выбрал сам для отыгрыша.', sample: '<span class="sultry_speech">Останься ещё ненадолго</span>' },
  { id: 'angry', manner: true, name: 'Злобно', tooltip: 'Раскалённый текст с красной кромкой. Манеру речи игрок выбрал сам для отыгрыша.', sample: '<span class="angry_speech">Убирайся отсюда</span>' },
  { id: 'sad', manner: true, name: 'Грустно', tooltip: 'Приглушённый серо-синий текст. Манеру речи игрок выбрал сам для отыгрыша.', sample: '<span class="sad_speech">Всё равно никто не придёт</span>' },
  { id: 'cold', manner: true, name: 'Холодно', tooltip: 'Ровный ледяной текст, надменно. Манеру речи игрок выбрал сам для отыгрыша.', sample: '<span class="cold_speech">Вы свободны</span>' },
  { id: 'cheerful', manner: true, name: 'Весело', tooltip: 'Тёплый яркий текст, строка подпрыгивает. Манеру речи игрок выбрал сам для отыгрыша.', sample: '<span class="cheerful_speech">Отличный денёк!</span>' },
  { id: 'eerie', manner: true, name: 'Зловеще', tooltip: 'Под буквами расползается тёмная аура. Манеру речи игрок выбрал сам для отыгрыша.', sample: '<span class="eerie_speech">Мы ещё встретимся</span>' },
  { id: 'hoarse', manner: true, name: 'Хрипло', tooltip: 'Рваный зернистый контур, как сорванный голос. Манеру речи игрок выбрал сам для отыгрыша.', sample: '<span class="hoarse_speech">Воды бы глоток</span>' },
  { id: 'monotone', manner: true, name: 'Монотонно', tooltip: 'Серо-стальной моноширинный текст, механически. Манеру речи игрок выбрал сам для отыгрыша.', sample: '<span class="monotone_speech">Запрос принят. Ожидайте</span>' },
];

export const CHAT_STYLES = [
  { id: 'classic', name: 'Классический' },
  { id: 'bubbles', name: 'Пузырьки' },
  { id: 'compact', name: 'Компактный' },
  { id: 'terminal', name: 'Терминал' },
  { id: 'cozy', name: 'Уютный' },
  { id: 'glass', name: 'Стекло' },
  { id: 'neon', name: 'Неон' },
  { id: 'retro', name: 'Ретро' },
  { id: 'darkpro', name: 'Тёмный Про' },
  { id: 'cyberpunk', name: 'Киберпанк' },
  { id: 'sakura', name: 'Сакура' },
  { id: 'space', name: 'Космос' },
  { id: 'vaporwave', name: 'Вейпорвейв' },
  { id: 'ntfax', name: 'Факс НТ (светлая тема)' },
  { id: 'seccon', name: 'Консоль СБ' },
  { id: 'pda', name: 'КПК' },
  { id: 'logbook', name: 'Бортжурнал' },
  { id: 'syndicate', name: 'Шифровка Синдиката' },
  { id: 'bridge', name: 'Мостик' },
  { id: 'medbay', name: 'Медотсек' },
  { id: 'engineering', name: 'Инженерия' },
  { id: 'cargo', name: 'Снабжение' },
  { id: 'centcom', name: 'ЦентКом' },
  { id: 'blackbox', name: 'Чёрный ящик (тёмная тема)' },
  { id: 'holo', name: 'Голопроектор' },
  { id: 'emergency', name: 'Аварийный свет' },
  { id: 'nightshift', name: 'Ночная смена' },
  { id: 'chapel', name: 'Капелла' },
  { id: 'bar', name: 'Бар' },
];

export const CHAT_ANIMATIONS = [
  { id: 'none', name: 'Нет' },
  { id: 'fadein', name: 'Появление' },
  { id: 'slidein', name: 'Выезд' },
  { id: 'bounce', name: 'Прыжок' },
  { id: 'drop', name: 'Сверху' },
  { id: 'zoomin', name: 'Масштаб' },
  { id: 'pop', name: 'Хлопок' },
  { id: 'glowin', name: 'Свечение' },
  { id: 'teletype', name: 'Телетайп' },
  { id: 'faxfeed', name: 'Печать факса' },
  { id: 'interference', name: 'Помеха' },
  { id: 'crtscan', name: 'Развёртка ЭЛТ' },
  { id: 'airlock', name: 'Шлюз' },
  { id: 'develop', name: 'Проявка' },
  { id: 'scanner', name: 'Сканер' },
  { id: 'lamp', name: 'Лампа' },
  { id: 'pneumo', name: 'Пневмопочта' },
  { id: 'shutter', name: 'Гермозатвор' },
  { id: 'stamp', name: 'Штамп' },
  { id: 'hologram', name: 'Голограмма' },
  { id: 'swing', name: 'Качели' },
  { id: 'flap', name: 'Табло' },
  { id: 'heartbeat', name: 'Сердцебиение' },
];

// Типы сообщений для вкладки "Каналы". type - id из chat/constants.js.
export const CHANNEL_TYPES = [
  { type: 'radio', name: 'Рация', example: '[Общий] Инженер говорит, "Приём."' },
  { type: 'ooc', name: 'OOC', example: 'OOC: Игрок: всем привет' },
  { type: 'looc', name: 'LOOC', example: 'LOOC: Игрок: я отойду' },
  { type: 'antagooc', name: 'Антаг-OOC', example: 'AOOC: Игрок: план готов' },
  { type: 'adminpm', name: 'ПМ админа', example: 'ПМ от Админ: что случилось?' },
  { type: 'mentorsay', name: 'Менторы', example: 'Ментор PM от Ментор: держи подсказку' },
  { type: 'combat', name: 'Бой', example: 'Ассистент бьёт вас ящиком!' },
  { type: 'deadchat', name: 'Мёртвые', example: 'МЁРТВ: Призрак: скучно' },
  { type: 'warning', name: 'Предупреждения', example: 'Вы чувствуете слабость.' },
  { type: 'system', name: 'Системные', example: 'Раунд начнётся через 30 секунд.' },
  { type: 'lewd', name: 'НСФВ', example: 'Пример непристойного сообщения' },
  { type: 'adminchat', name: 'Админ-чат', example: 'ADMIN: Админ: проверьте тикет' },
];

// Анимация появления по типу: '' = как у чата.
export const TYPE_ANIM_KEYFRAMES = {
  fadein: 'chatFadeIn',
  slidein: 'chatSlideIn',
  bounce: 'chatBounce',
  drop: 'chatDrop',
  zoomin: 'chatZoomIn',
  pop: 'chatPop',
  glowin: 'chatGlowIn',
  teletype: 'chatTeletype',
  faxfeed: 'chatFaxFeed',
  interference: 'chatInterference',
  crtscan: 'chatCrtScan',
  airlock: 'chatAirlock',
  develop: 'chatDevelop',
  scanner: 'chatScanner',
  lamp: 'chatLamp',
  pneumo: 'chatPneumo',
  shutter: 'chatShutter',
  stamp: 'chatStamp',
  hologram: 'chatHologram',
  swing: 'chatSwing',
  flap: 'chatFlap',
  heartbeat: 'chatHeartbeat',
};

export const RECOMMENDED_TYPE_OVERRIDES = {
  adminpm: { border: '#c0392b', flash: true },
  mentorsay: { border: '#3d7cc9', flash: true },
  radio: { border: '#6b7a8f' },
  combat: { border: '#7a1f1f' },
  deadchat: { border: '#5b4b8a', tint: true },
};

export const CHAT_ANIM_SPEEDS = [
  { id: 'fast', name: 'Быстро', value: '180ms' },
  { id: 'normal', name: 'Нормально', value: '320ms' },
  { id: 'slow', name: 'Медленно', value: '550ms' },
];

export const TEXT_GLOW_OPTIONS = [
  { id: 'none', name: 'Нет' },
  { id: 'subtle', name: 'Тонкое' },
  { id: 'strong', name: 'Сильное' },
];

export const TIMESTAMP_FORMATS = [
  { id: 'hm', name: 'ЧЧ:ММ' },
  { id: 'hms', name: 'ЧЧ:ММ:СС' },
];

// Сколько сообщений держать на экране чата
export const MESSAGE_LIMITS = [
  { id: 300, name: '300' },
  { id: 500, name: '500' },
  { id: 750, name: '750 (обычно)' },
  { id: 1000, name: '1000' },
  { id: 2500, name: '2500' },
];

export const TIME_DIVIDER_INTERVALS = [
  { id: 60000, name: '1 мин' },
  { id: 300000, name: '5 мин' },
  { id: 600000, name: '10 мин' },
];

export const CHAT_BG_ANIMATIONS = [
  { id: 'none', name: 'Нет' },
  { id: 'cosmos', name: 'Космос' },
  { id: 'nebula', name: 'Туманность' },
  { id: 'matrix', name: 'Матрица' },
  { id: 'aurora', name: 'Аврора' },
  { id: 'pulse', name: 'Пульс' },
  { id: 'waves', name: 'Волны' },
  { id: 'fireflies', name: 'Светлячки' },
  { id: 'sakura', name: 'Лепестки' },
  { id: 'gradient', name: 'Градиент' },
  { id: 'rain', name: 'Дождь' },
  { id: 'embers', name: 'Угольки' },
  { id: 'snow', name: 'Снег' },
  { id: 'ash', name: 'Пепел' },
  { id: 'hyperspace', name: 'Гиперпространство' },
  { id: 'crtnoise', name: 'Помехи ЭЛТ' },
  { id: 'meteors', name: 'Метеоры' },
  { id: 'beacon', name: 'Аварийный маячок' },
  { id: 'vents', name: 'Вентиляция' },
  { id: 'dust', name: 'Пыль астероидов' },
  { id: 'radiation', name: 'Радиация' },
  { id: 'holo', name: 'Голосетка' },
  { id: 'cryo', name: 'Криокапсула' },
  { id: 'orbit', name: 'Орбита' },
  { id: 'bluespace', name: 'Блюспейс' },
];

export const FONTS_DISABLED = "Default";

export const FONTS = [
  FONTS_DISABLED,
  'Verdana',
  'Arial',
  'Arial Black',
  'Comic Sans MS',
  'Impact',
  'Lucida Sans Unicode',
  'Tahoma',
  'Trebuchet MS',
  'Courier New',
  'Lucida Console',
];
