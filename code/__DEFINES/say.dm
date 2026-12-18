/*
	Defines for use in saycode and text formatting.
	Currently contains speech spans and message modes
*/

// Для нового файла спрайтов пузырьков добавь дефайн и внеси его в список фильтра фотографий.
#define SPEECH_BUBBLE_ICON 'icons/mob/talk.dmi'
#define SPEECH_BUBBLE_ICON_64X64 'icons/mob/talk_64x64.dmi'
#define SPEECH_BUBBLE_ICON_DOGBORG 'modular_sand/icons/mob/talk.dmi'

GLOBAL_LIST_INIT(speech_bubble_icons, list(
	SPEECH_BUBBLE_ICON,
	SPEECH_BUBBLE_ICON_64X64,
	SPEECH_BUBBLE_ICON_DOGBORG,
))
GLOBAL_PROTECT(speech_bubble_icons)

//Message modes. Each one defines a radio channel, more or less.
#define MODE_HEADSET "headset"
#define MODE_ROBOT "robot"

#define MODE_R_HAND "right hand"
#define MODE_KEY_R_HAND "r"

#define MODE_L_HAND "left hand"
#define MODE_KEY_L_HAND "l"

#define MODE_INTERCOM "intercom"
#define MODE_KEY_INTERCOM "i"

#define MODE_BINARY "binary"
#define MODE_KEY_BINARY "b"
#define MODE_TOKEN_BINARY ":b"

#define MODE_WHISPER "whisper"
#define MODE_WHISPER_CRIT "whispercrit"

#define MODE_CUSTOM_SAY "custom_say"

#define MODE_DEPARTMENT "department"
#define MODE_KEY_DEPARTMENT "h"
#define MODE_TOKEN_DEPARTMENT ":h"

#define MODE_ADMIN "admin"
#define MODE_KEY_ADMIN "p"

#define MODE_DEADMIN "deadmin"
#define MODE_KEY_DEADMIN "d"

#define MODE_ALIEN "alientalk"
#define MODE_TERROR "terrortalk"
#define MODE_HOLOPAD "holopad"
#define MODE_STATUSDISPLAY "statusdisplay"

#define MODE_CHANGELING "changeling"
#define MODE_KEY_CHANGELING "g"
#define MODE_TOKEN_CHANGELING ":g"

#define MODE_QAREEN "qareen"
#define MODE_KEY_QAREEN "q"
#define MODE_TOKEN_QAREEN ":q"

#define MODE_VOCALCORDS "cords"
#define MODE_KEY_VOCALCORDS "x"

#define MODE_MONKEY "monkeyhive"

#define MODE_SING "%" // Skyrat edit

//Spans. Robot speech, italics, etc. Applied in compose_message().
#define SPAN_ROBOT "robot"
#define SPAN_YELL "yell"
#define SPAN_ITALICS "italics"
#define SPAN_SANS "sans"
#define SPAN_PAPYRUS "papyrus"
#define SPAN_REALLYBIG "reallybig"
#define SPAN_COMMAND "command_headset"
#define SPAN_CLOWN "clown"
#define SPAN_SINGING "singing" // Skyrat edit
#define SPAN_TAPE_RECORDER "tape_recorder"
#define SPAN_SMALL_VOICE "small"
//BlueMoon add - дополнительные стили речи для чата
#define SPAN_WHISPER "whisper"
#define SPAN_LAST_BREATH "last_breath"
#define SPAN_SLURRING "slurring"
#define SPAN_GLITCH "glitch"
#define SPAN_SUPERMATTER "supermatter_delam"
#define SPAN_BROADCAST_STATIC "broadcast_static"
#define SPAN_TELEMETRY "telemetry"
#define SPAN_SIGNLANG "signlang"
#define SPAN_FELINSPEAK "felinspeak"
#define SPAN_VOXSHRIEK "voxshriek"
#define SPAN_ETHEREALVOICE "etherealvoice"
#define SPAN_PLASMAVOICE "plasmavoice"
#define SPAN_CHITVOICE "chitvoice"
#define SPAN_SHADEKINVOICE "shadekinvoice"

// Игровые эффекты текста в чате (оформление и выключатели - в tgui-panel).
#define SPAN_TREMBLE "tremble"
#define SPAN_DRUNK "drunk_speech"
#define SPAN_GASP "gasp_speech"
#define SPAN_SHIVER "shiver"
#define SPAN_MUFFLED "muffled_speech"
#define SPAN_RADIO_STATIC "radio_static"
// Состояния, которые видны в речи.
#define SPAN_PANT "pant_speech"
#define SPAN_PAINED "pained_speech"
#define SPAN_SLEEPY "sleepy_speech"
// Манеры речи без игрового состояния - их выбирает сам игрок для отыгрыша.
#define SPAN_SULTRY "sultry_speech"
#define SPAN_ANGRY "angry_speech"
#define SPAN_SAD "sad_speech"
#define SPAN_COLD "cold_speech"
#define SPAN_CHEERFUL "cheerful_speech"
#define SPAN_EERIE "eerie_speech"
#define SPAN_HOARSE "hoarse_speech"
#define SPAN_MONOTONE "monotone_speech"

#define SPEECH_FX_JITTER_MIN 100
/// С того же порога, где опьянение начинает шатать персонажа (Dizzy в life.dm); до него речь только заплетается.
#define SPEECH_FX_DRUNK_MIN 41
/// Как у "I can't breathe!" в vocal_cords.dm; при 50 carbon уже без сознания и не говорит.
#define SPEECH_FX_OXY_MIN 25
#define SPEECH_FX_DIZZY_MIN 100
/// Стамина как у замедления от усталости (с 40) с запасом: запыхался, но ещё не валится с ног (140).
#define SPEECH_FX_STAMINA_MIN 80
/// Ушибы и ожоги, при которых больно говорить, если тело чувствует боль в полную силу.
#define SPEECH_FX_PAIN_MIN 50
#define SPEECH_FX_DROWSY_MIN 5
/// Ниже этого давления у говорящего его речь пишется курсивом.
#define SPEECH_THIN_AIR_PRESSURE (ONE_ATMOSPHERE * 0.4)
#define HEARING_FX_HALLUCINATION_CHANCE 25

//bitflag #defines for return value of the radio() proc.
#define ITALICS 1
#define REDUCE_RANGE 2
#define NOPASS 4

//Eavesdropping
#define EAVESDROP_EXTRA_RANGE 1 //how much past the specified message_range does the message get starred, whispering only
#define TESHARI_WHISPER_BONUS 2

// A link given to ghost alice to follow bob
#define FOLLOW_LINK(alice, bob) "<a href=?src=[REF(alice)];[follow_href_params(bob)]>(F)</a>"
#define TURF_LINK(alice, turfy) "<a href=?src=[REF(alice)];x=[turfy.x];y=[turfy.y];z=[turfy.z]>(T)</a>"
#define FOLLOW_OR_TURF_LINK(alice, bob, turfy) "<a href=?src=[REF(alice)];[follow_href_params(bob)];x=[turfy.x];y=[turfy.y];z=[turfy.z]>(F)</a>"

#define LINGHIVE_NONE 0
#define LINGHIVE_OUTSIDER 1
#define LINGHIVE_LING 2
#define LINGHIVE_LINK 3

//whether the emote is visible or audible.
// Requires sight
#define EMOTE_VISIBLE 1
// Requires hearing
#define EMOTE_AUDIBLE 2
// Requires sight or hearing
#define EMOTE_BOTH 3
// Always able to be seen
#define EMOTE_OMNI 4

/// Max chars to process through say_emphasis regex - prevents ReDoS/crash from crafted input (illegal operation in chat)
#define MAX_SAY_EMPHASIS_LEN	4096
/// Max length for filter words - bounds IC chat filter scan cost per entry
#define MAX_FILTER_WORD_LEN	256
//ambition start
#define MAX_AMBITION_LEN		1024
//ambition end
#define MAX_MESSAGE_LEN			8192
#define MAX_FLAVOR_LEN			4096
#define MAX_FLAVOR_PREVIEW_LEN	40
#define MAX_TASTE_LEN			400 //lick... vore... ew... //BLUEMOON EDIT
#define MAX_NAME_LEN			42
#define MAX_BROADCAST_LEN		512
#define MAX_CHARTER_LEN			80
#define MAX_DEATHGASP_LEN		1024 // BLUEMOON ADD - пользовательский эмоут смерти

//Bark defines
#define BARK_DEFAULT_MINPITCH 0.6
#define BARK_DEFAULT_MAXPITCH 1.4
#define BARK_DEFAULT_MINVARY 0.1
#define BARK_DEFAULT_MAXVARY 0.4
#define BARK_DEFAULT_MINSPEED 2
#define BARK_DEFAULT_MAXSPEED 8

#define BARK_SPEED_BASELINE 4 //Used to calculate delay between barks, any bark speeds below this feature higher bark density, any speeds above feature lower bark density. Keeps barking length consistent

#define BARK_MAX_BARKS 128
#define BARK_YELL_RANGE_MULTIPLIER 4
#define BARK_YELL_VOLUME_MULTIPLIER 1.5
#define BARK_MAX_TIME (10 SECONDS) // More or less the amount of time the above takes to process through with a bark speed of 2.

#define BARK_PITCH_RAND(gend) ((gend == MALE ? rand(60, 120) : (gend == FEMALE ? rand(80, 140) : rand(60,140))) / 100) //Macro for determining random pitch based off gender
#define BARK_VARIANCE_RAND (rand(BARK_DEFAULT_MINVARY * 100, BARK_DEFAULT_MAXVARY * 100) / 100) //Macro for randomizing bark variance to reduce the amount of copy-pasta necessary for that

#define BARK_DO_VARY(pitch, variance) (rand(((pitch * 100) - (variance*50)), ((pitch*100) + (variance*50))) / 100)

#define BARK_SOUND_FALLOFF_EXPONENT(distance) (distance/7) //At lower ranges, we want the exponent to be below 1 so that whispers don't sound too awkward. At higher ranges, we want the exponent fairly high to make yelling less obnoxious

// Is something in the IC chat filter? This is config dependent.
#define CHAT_FILTER_CHECK(T) (config.ic_filter_regex && find_any_whole_word(T, config.ic_filter_regex))

// Audio/Visual Flags. Used to determine what sense are required to notice a message.
#define MSG_VISUAL (1<<0)
#define MSG_AUDIBLE (1<<1)
