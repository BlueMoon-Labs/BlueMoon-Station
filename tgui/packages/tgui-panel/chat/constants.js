/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

export const MAX_VISIBLE_MESSAGES = 750;
// Сколько сообщений держим в памяти и поднимаем из истории при входе.
// Больше - дороже вход и пересборка чата, остальное подгружается по кнопке.
export const MAX_PERSISTED_MESSAGES = 1000;
// Сколько хранится в истории между заходами. BYOND держит serverStorage одним
// файлом и переписывает его целиком на каждый setItem: 5000 обычных сообщений -
// около 1.5 МБ без сжатия и 220 КБ со сжатием.
export const HISTORY_MAX_MESSAGES = 5000;
// Предел истории в символах JSON (UTF-16) до сжатия, для чата из одних длинных строк.
export const HISTORY_MAX_CHARS = 1536 * 1024;
// Размер куска истории прежнего формата.
export const HISTORY_SEGMENT_SIZE = 200;
export const HISTORY_LOAD_STEP = 500;
// Историю пишет сигнал сервера, пока игрок без ввода (раз в минуту); это - запас без сигнала.
export const MESSAGE_SAVE_INTERVAL = 300000;
export const MESSAGE_PRUNE_INTERVAL = 60000;
export const COMBINE_MAX_MESSAGES = 5;
export const COMBINE_MAX_TIME_WINDOW = 5000;
// Склейка повторов: depth - сколько последних сообщений вкладки смотреть,
// window - сколько мс после первого такого сообщения (0 - без ограничения).
export const COMBINE_SCOPES = [
  { id: 'adjacent', name: 'Только подряд', depth: 1 },
  { id: 'recent5', name: 'Последние 5', depth: COMBINE_MAX_MESSAGES },
  { id: 'recent20', name: 'Последние 20', depth: 20 },
];
export const COMBINE_WINDOWS = [
  { id: COMBINE_MAX_TIME_WINDOW, name: '5 секунд' },
  { id: 30000, name: '30 секунд' },
  { id: 60000, name: 'Минута' },
  { id: 0, name: 'Без ограничения' },
];
export const COMBINE_DEFAULT_SCOPE = 'recent5';
export const IMAGE_RETRY_DELAY = 250;
export const IMAGE_RETRY_MAX_DELAY = 4000;
export const IMAGE_RETRY_LIMIT = 10;
export const IMAGE_RETRY_MESSAGE_AGE = 60000;

// Default message type
export const MESSAGE_TYPE_UNKNOWN = 'unknown';

// Internal message type
export const MESSAGE_TYPE_INTERNAL = 'internal';

// Must match the set of defines in code/__DEFINES/chat.dm
export const MESSAGE_TYPE_SYSTEM = 'system';
export const MESSAGE_TYPE_LOCALCHAT = 'localchat';
export const MESSAGE_TYPE_RADIO = 'radio';
export const MESSAGE_TYPE_INFO = 'info';
export const MESSAGE_TYPE_WARNING = 'warning';
export const MESSAGE_TYPE_DEADCHAT = 'deadchat';
export const MESSAGE_TYPE_OOC = 'ooc';
export const MESSAGE_TYPE_ADMINPM = 'adminpm';
export const MESSAGE_TYPE_COMBAT = 'combat';
export const MESSAGE_TYPE_LEWD = 'lewd';
export const MESSAGE_TYPE_ADMINCHAT = 'adminchat';
export const MESSAGE_TYPE_ADMINLOOC = 'adminlooc';
export const MESSAGE_TYPE_MODCHAT = 'modchat';
export const MESSAGE_TYPE_EVENTCHAT = 'eventchat';
export const MESSAGE_TYPE_ADMINLOG = 'adminlog';
export const MESSAGE_TYPE_ATTACKLOG = 'attacklog';
export const MESSAGE_TYPE_DEBUG = 'debug';
export const MESSAGE_TYPE_MENTORPM = 'mentorpm';
export const MESSAGE_TYPE_MENTORSAY = 'mentorsay';
// Metadata for each message type
export const MESSAGE_TYPES = [
  // Always-on types
  {
    type: MESSAGE_TYPE_SYSTEM,
    name: 'System Messages',
    description: 'Messages from your client, always enabled',
    selector: '.boldannounce',
    important: true,
  },
  // Basic types
  {
    type: MESSAGE_TYPE_LOCALCHAT,
    name: 'Local',
    description: 'In-character local messages (say, emote, etc)',
    selector: '.say, .emote',
  },
  {
    type: MESSAGE_TYPE_RADIO,
    name: 'Radio',
    description: 'All departments of radio messages',
    selector: '.alert, .minorannounce, .priority_announcement, .system_notice, .syndradio, .inteqradio, .pirateradio, .centcomradio, .aiprivradio, .comradio, .secradio, .lawradio, .gangradio, .engradio, .medradio, .sciradio, .suppradio, .servradio, .radio, .deptradio, .binarysay, .newscaster, .resonate, .changeling_hivemind, .terror, .supermatter_delam, .broadcast_static',
  },
  {
    type: MESSAGE_TYPE_INFO,
    name: 'Info',
    description: 'Non-urgent messages from the game and items',
    selector:
      '.notice:not(.pm), .info, .sinister, .cult, .infoplain, .announce, .hear, .smallnotice, .holoparasite, .boldnotice, .votepanel, .eldritch, .eldritch_big, .syndicate, .syndicate_big, .telepathy, .telepathybold, .dream, .thought, .hk47',
  },
  {
    type: MESSAGE_TYPE_WARNING,
    name: 'Warnings',
    description: 'Urgent messages from the game and items',
    selector: '.warning:not(.pm), .critical, .userdanger, .italics, .alertsyndie, .warningplain, .infernal, .infernal_ascension, .arcane, .revolution, .revolution_big, .mesmerize, .nightmare',
  },
  {
    type: MESSAGE_TYPE_DEADCHAT,
    name: 'Deadchat',
    description: 'All of deadchat',
    selector: '.deadsay, .ghostalert',
  },
  {
    type: MESSAGE_TYPE_OOC,
    name: 'OOC',
    description: 'The bluewall of global OOC messages',
    selector: '.ooc, .adminooc, .oocplain',
  },
  {
    type: 'looc',
    name: 'LOOC',
    description: 'Local OOC Chat. Less of a bluewall',
    selector: '.filter_looc, .looc',
  },
  {
    type: 'antagooc',
    name: 'AOOC',
    description: 'Antag OOC Chat.',
    selector: '.filter_aooc, .antagooc, .adminantagooc',
  },
  {
    type: MESSAGE_TYPE_ADMINPM,
    name: 'Admin PMs',
    description: 'Messages to/from admins (adminhelp)',
    selector: '.pm, .adminhelp',
  },
  {
    type: MESSAGE_TYPE_COMBAT,
    name: 'Combat Log',
    description: 'Urist McTraitor has stabbed you with a knife!',
    selector: '.danger',
  },
  {
    type: MESSAGE_TYPE_LEWD,
    name: 'Lewd messages',
    description: 'You came!',
    selector: '.userlove, .love, .lewd, .purr, .croon',
  },
  {
    type: MESSAGE_TYPE_UNKNOWN,
    name: 'Unsorted',
    description: 'Everything we could not sort, always enabled',
  },
  // Admin stuff
  {
    type: MESSAGE_TYPE_ADMINCHAT,
    name: 'Admin Chat',
    description: 'ASAY messages',
    selector: '.admin_channel, .adminsay, .message_to_admin',
    admin: true,
  },
  /* Такого типа у нас нету
  {
    type: MESSAGE_TYPE_MODCHAT,
    name: 'Mod Chat',
    description: 'MSAY messages',
    selector: '.mod_channel',
    admin: true,
  },
  */
  {
    type: MESSAGE_TYPE_ADMINLOOC,
    name: '(R)LOOC',
    description: 'Global LOOC',
    selector: '.adminlooc',
    admin: true,
  },
  {
    type: MESSAGE_TYPE_ADMINLOG,
    name: 'Admin Log',
    description: 'ADMIN LOG: Urist McAdmin has jumped to coordinates X, Y, Z',
    selector: '.log_message, .filter_adminlog, .antigrif, .adminnotice',
    admin: true,
  },
  /* Такого типа у нас нету
  {
    type: MESSAGE_TYPE_ATTACKLOG,
    name: 'Attack Log',
    description: 'Urist McTraitor has shot John Doe',
    admin: true,
  },
  */
 /* Такого типа у нас нету
  {
    type: MESSAGE_TYPE_DEBUG,
    name: 'Debug Log',
    description: 'DEBUG: SSPlanets subsystem Recover().',
    selector: '.admindebug',
    admin: true,
  },
  */
  // Mentor
  {
    type: MESSAGE_TYPE_MENTORSAY,
    name: 'Mentor Say',
    description: 'Msay и mentorhelp (тикеты)',
    selector: '.mentorsay, .mentorsay_admin, .mentornotice',
    mentor: true,
  },
];
