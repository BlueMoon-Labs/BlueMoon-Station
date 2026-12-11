/// Green eye; fully interactive
#define UI_INTERACTIVE 2
/// Orange eye; updates but is not interactive
#define UI_UPDATE 1
/// Red eye; disabled, does not update
#define UI_DISABLED 0
/// UI Should close
#define UI_CLOSE -1

/// Maximum number of windows that can be suspended/reused
#define TGUI_WINDOW_SOFT_LIMIT 5
/// Maximum number of open windows
#define TGUI_WINDOW_HARD_LIMIT 9

/// Maximum ping timeout allowed to detect zombie windows
/// Сколько ждём от клиента ready/pingReply, прежде чем счесть окно зомби и убить.
/// Клиент ретраит ready 30 секунд (tgui/public/tgui.html), а измеренный на проде
/// худший round-trip доходил до 10 секунд - с прежними 4 секундами сервер убивал
/// окна, которые просто не успели догрузить бандл.
/// Отсчёт идёт от opened_at, то есть ещё до загрузки страницы, поэтому берём запас на
/// последний клиентский ретрай плюс round-trip: на 20 секундах сервер успевал убить окно
/// раньше, чем клиент исчерпает свои же 30 секунд попыток.
#define TGUI_PING_TIMEOUT 35 SECONDS
/// Used for rate-limiting to prevent DoS by excessively refreshing a TGUI window
#define TGUI_REFRESH_FULL_UPDATE_COOLDOWN 5 SECONDS

/**
 * Message types worth writing to tgui.log under EMERGENCY_TGUI_LOGGING: the window handshake and
 * client-side error reports, which is what the flag exists to diagnose.
 *
 * The ping/pingReply heartbeat is deliberately excluded. At one beat per client every couple of
 * seconds, times six log lines per beat, it buries the handshake lines it is supposed to surface -
 * in round 22.10.05 a single client produced 3838 of the log's 3844 lines that way, and a full
 * server would be writing hundreds of lines a second.
 */
#define TGUI_LOGGED_MESSAGE_TYPE(message_type) ((message_type) == "ready" || (message_type) == "log")

/// Window does not exist
#define TGUI_WINDOW_CLOSED 0
/// Window was just opened, but is still not ready to be sent data
#define TGUI_WINDOW_LOADING 1
/// Window is free and ready to receive data
#define TGUI_WINDOW_READY 2

/// Панель чата пингует раз в 2.5 с: дольше молчит - похоже, она мертва, и чат снова дублируется в старый output.
#define TGUI_PANEL_SILENT_LIMIT (30 SECONDS)
/// Сколько игрок без ввода, чтобы панель чата записала историю: запись хранилища BYOND может подвесить клиент.
#define CHAT_HISTORY_SAVE_IDLE (5 SECONDS)
/// Не чаще этого сервер зовёт панель записать историю чата.
#define CHAT_HISTORY_SAVE_EVERY (1 MINUTES)
/// Сколько последних сообщений, ушедших только в панель, проигрывается в старый output при переходе на него.
#define CHAT_LEGACY_REPLAY_LIMIT 200

/// Get a window id based on the provided pool index
#define TGUI_WINDOW_ID(index) "tgui-window-[index]"
/// Get a pool index of the provided window id
#define TGUI_WINDOW_INDEX(window_id) text2num(copytext(window_id, 13))

// Though not the maximum renderable ByondUis within tgui, this is the maximum that the server will manage per-UI
#define TGUI_MANAGED_BYONDUI_LIMIT 10

/// Creates a message packet for sending via output()
// This is {"type":type,"payload":payload}, but pre-encoded. This is much faster
// than doing it the normal way.
// To ensure this is correct, this is unit tested in tgui_create_message.
#define TGUI_CREATE_MESSAGE(type, payload) ( \
	"%7b%22type%22%3a%22[type]%22%2c%22payload%22%3a[url_encode(json_encode(payload))]%7d" \
)

/// С какого размера собранное сообщение tgui считается опасно тяжёлым.
/// Обычная нагрузка интерфейса - единицы килобайт. Порог стоит выше самого толстого
/// из нынешних интерфейсов (меню крафта, 0.6 МБ после url_encode), чтобы срабатывал
/// не на текущем положении дел, а на возврате в него: мегабайтная нагрузка - это уже
/// запрос непрерывного куска памяти, на котором 32-битный процесс умирает.
#define TGUI_PAYLOAD_WARNING_SIZE (1024 * 1024)

/// Потолок одного чанка большой нагрузки от клиента. Клиент режет по 900 символов URL-кодировки.
#define TGUI_PAYLOAD_CHUNK_MAX_BYTES 1024

/// Direct messages stay small; larger action payloads use the bounded chunk protocol.
#define TGUI_MESSAGE_MAX_BYTES (32 * 1024)
#define TGUI_MESSAGE_MAX_FIELDS 32
#define TGUI_MESSAGE_TYPE_MAX_LENGTH 128
#define TGUI_MESSAGE_KEY_MAX_LENGTH 128
#define TGUI_LOG_MAX_LENGTH 4096
#define TGUI_SHARED_STATE_MAX_KEYS 64
#define TGUI_SHARED_STATE_KEY_MAX_LENGTH 64
#define TGUI_SHARED_STATE_MAX_VALUE_BYTES (16 * 1024)
#define TGUI_SHARED_STATE_MAX_BYTES (64 * 1024)

/// Each client's independent token buckets: capacity and tokens per second.
#define TGUI_ACTION_CAPACITY 60
#define TGUI_ACTION_RATE 30
#define TGUI_CONTROL_CAPACITY 32
#define TGUI_CONTROL_RATE 10
#define TGUI_CHUNK_CAPACITY 128
#define TGUI_CHUNK_RATE 64
#define TGUI_LOG_CAPACITY 10
#define TGUI_LOG_RATE 1

// TGUI defines
#define UI_MODAL_INPUT_MAX_LENGTH 1024
#define UI_MODAL_INPUT_MAX_LENGTH_NAME 64 // Names for generally anything don't go past 32, let alone 64.

#define UI_MODAL_OPEN 1
#define UI_MODAL_DELEGATE 2
#define UI_MODAL_ANSWER 3
#define UI_MODAL_CLOSE 4
