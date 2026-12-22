/// Максимальная глубина вложенности JSON-сейва игрока.
#define PLAYER_SAVE_JSON_DEPTH 64
/// Поля анкеты, которые корень сейва хранит по каждому слоту для меню.
#define PLAYER_SAVE_SLOT_INDEX_FIELDS list("real_name", "character_slot_name")
/// Очередь переноса старых сейвов в JSON работает раз в этот промежуток...
#define PLAYER_SAVE_MIGRATION_INTERVAL (2 DECISECONDS)
/// ...и тратит за раз не больше стольких мс (раздел анкеты переносится целиком, даже если дороже).
#define PLAYER_SAVE_MIGRATION_BUDGET 20
/// Метка частичной копии старого .sav, которую нельзя записывать.
#define PLAYER_SAVE_LEGACY_VIEW_KEY "__legacy_view"

// Ограничение и значения по умолчанию для донатерского профиля OOC.
#define OOC_PROFILE_NICKNAME_MAX_LENGTH 32
#define OOC_PROFILE_DEFAULT_ICON "plushie_nuke"

/// Рост без изменения пропорций спрайта.
#define CHARACTER_HEIGHT_AVERAGE "Average"

//Preference toggles
#define SOUND_ADMINHELP		        (1<<0)
#define SOUND_MIDI				    (1<<1)
#define SOUND_AMBIENCE		    	(1<<2)
#define SOUND_LOBBY				    (1<<3)
#define MEMBER_PUBLIC			    (1<<4)
#define INTENT_STYLE		    	(1<<5)
#define MIDROUND_ANTAG			    (1<<6)
#define SOUND_INSTRUMENTS	    	(1<<7)
#define SOUND_SHIP_AMBIENCE	    	(1<<8)
#define SOUND_PRAYERS			    (1<<9)
#define ANNOUNCE_LOGIN			    (1<<10)
#define SOUND_ANNOUNCEMENTS		    (1<<11)
#define DISABLE_DEATHRATTLE		    (1<<12)
#define DISABLE_ARRIVALRATTLE	    (1<<13)
#define COMBOHUD_LIGHTING		    (1<<14)
#define SOUND_BARK				    (1<<15)
#define NO_ANTAG				    (1<<16)
#define VERB_CONSENT			    (1<<17) // Sandstorm - ERP Mechanic Addition
#define LEWD_VERB_SOUNDS		    (1<<18) // Sandstorm - ERP Mechanic Addition
#define SOUND_FAX				    (1<<19)	// toggles
#define SOUND_JUKEBOXES			    (1<<20)
#define RANGED_VERBS_CONSENT	    (1<<21) // BLUEMOON ADD интеракты с расстояния
#define SOUND_PERSONAL_JUKEBOXES	(1<<22)
#define SOUND_EMOTE					(1<<23) // maximum

// sound_toggles
#define SOUND_BUTTONS               (1<<0)
// Не переносить в toggles: DM хранит числа в 32-битном float, бит 24 срезает младшие флаги.
#define SOUND_TTS					(1<<1) // синтез речи (TTS), например голос Поли

// mentor_toggles
#define SOUND_MENTORHELP			(1<<0)
#define DEMENTOR_ON_LOGIN			(1<<1)

#define DEADMIN_ONSPAWN				(1<<0)
#define DEADMIN_ANTAGONIST			(1<<1)
#define DEADMIN_POSITION_HEAD		(1<<2)
#define DEADMIN_POSITION_SECURITY	(1<<3)
#define DEADMIN_POSITION_SILICON	(1<<4)
#define DEADMIN_ONLOGIN				(1<<5)
#define DEADMIN_AUTODMENTOR			(1<<6)

#define TOGGLES_DEFAULT (SOUND_ADMINHELP|SOUND_MIDI|SOUND_AMBIENCE|SOUND_LOBBY|MEMBER_PUBLIC|INTENT_STYLE|MIDROUND_ANTAG|SOUND_INSTRUMENTS|SOUND_JUKEBOXES|SOUND_PERSONAL_JUKEBOXES|SOUND_SHIP_AMBIENCE|SOUND_PRAYERS|SOUND_ANNOUNCEMENTS|SOUND_BARK|SOUND_EMOTE|SOUND_FAX)

//Chat toggles
#define CHAT_OOC			(1<<0)
#define CHAT_DEAD			(1<<1)
#define CHAT_GHOSTEARS		(1<<2)
#define CHAT_GHOSTSIGHT		(1<<3)
#define CHAT_PRAYER			(1<<4)
#define CHAT_RADIO			(1<<5)
#define CHAT_PULLR			(1<<6)
#define CHAT_GHOSTWHISPER	(1<<7)
#define CHAT_GHOSTPDA		(1<<8)
#define CHAT_GHOSTRADIO 	(1<<9)
#define CHAT_LOOC			(1<<10)
#define CHAT_BANKCARD		(1<<11)
/// Мед/СБ/диаг-худы у призрака. По умолчанию выключены: сервер каждый тик сверяет картинки худов с обзором каждого призрака
#define CHAT_GHOSTHUDS		(1<<12)
/// Инвертирован: у старых сейвов бит 0, и подсказка о плохой связи включена без миграции.
#define CHAT_NO_PING_HINT	(1<<13)

#define TOGGLES_DEFAULT_CHAT (CHAT_OOC|CHAT_DEAD|CHAT_GHOSTEARS|CHAT_GHOSTSIGHT|CHAT_PRAYER|CHAT_RADIO|CHAT_PULLR|CHAT_GHOSTWHISPER|CHAT_GHOSTPDA|CHAT_GHOSTRADIO|CHAT_LOOC|CHAT_BANKCARD)

// Chat custom colors
#define CUSTOM_OOC			(1<<0)
#define CUSTOM_AOOC			(1<<1)

#define TOGGLES_DEFAULT_CUSTOM_COLORS (CUSTOM_OOC|CUSTOM_AOOC)

//randomised elements
#define RANDOM_ANTAG_ONLY 1
#define RANDOM_DISABLED 2
#define RANDOM_ENABLED 3

#define PIXEL_SCALING_AUTO 0
#define PIXEL_SCALING_1X 1
#define PIXEL_SCALING_1_2X 1.5
#define PIXEL_SCALING_2X 2
#define PIXEL_SCALING_3X 3

#define ALT_CLICK_TURF_ALWAYS 0
#define ALT_CLICK_TURF_ONLY 1
#define ALT_CLICK_TURF_NEVER 2

#define SCALING_METHOD_NORMAL "normal"
#define SCALING_METHOD_DISTORT "distort"
#define SCALING_METHOD_BLUR "blur"

#define SEC_DEPT_NONE "None"
#define SEC_DEPT_RANDOM "Random"
#define SEC_DEPT_ENGINEERING "Engineering"
#define SEC_DEPT_MEDICAL "Medical"
#define SEC_DEPT_SCIENCE "Science"
#define SEC_DEPT_SUPPLY "Supply"

// Playtime tracking system, see jobs_exp.dm
#define EXP_TYPE_LIVING			"Living"
#define EXP_TYPE_CREW			"Crew"
#define EXP_TYPE_COMMAND		"Command"
#define EXP_TYPE_ENGINEERING	"Engineering"
#define EXP_TYPE_LAW	     	"Law"
#define EXP_TYPE_MEDICAL		"Medical"
#define EXP_TYPE_SCIENCE		"Science"
#define EXP_TYPE_SUPPLY			"Supply"
#define EXP_TYPE_SECURITY		"Security"
#define EXP_TYPE_SILICON		"Silicon"
#define EXP_TYPE_SERVICE		"Service"
#define EXP_TYPE_ANTAG			"Antag"
#define EXP_TYPE_SPECIAL		"Special"
#define EXP_TYPE_GHOST			"Ghost"
#define EXP_TYPE_ADMIN			"Admin"

//Flags in the players table in the db
#define DB_FLAG_EXEMPT 							(1<<0)
#define DB_FLAG_AGE_CONFIRMATION_INCOMPLETE		(1<<1)
#define DB_FLAG_AGE_CONFIRMATION_COMPLETE		(1<<2)

#define DEFAULT_CYBORG_NAME "Default Cyborg Name"

//Job preferences levels
#define JP_LOW 1
#define JP_MEDIUM 2
#define JP_HIGH 3

// Values for /datum/preference/savefile_identifier
/// This preference is character specific.
#define PREFERENCE_CHARACTER "character"
/// This preference is account specific.
#define PREFERENCE_PLAYER "player"

// Кол-во хедшотов, не ставить меньше 1
#define MAX_HEADSHOTS 6
#define MAX_HEADSHOTS_NAKED MAX_HEADSHOTS

/// Ограничивает перебор старых слотов при миграции, включая слоты вне текущего лимита игрока.
#define SAVEFILE_MIGRATION_MAX_CHARACTER_SLOT 128
/// Чтение текущего JSON без промежуточного savefile; старые версии и импорт используют адаптер.
#define PLAYER_SAVE_VALUE(source, document, key) (document ? document.read(key) : source[key])
#define READ_PLAYER_SAVE(source, document, key, target) if(document) { target = document.read(key); } else { source[key] >> target; }
/// Запись в текущий JSON-документ; старые версии и экспорт пишут в savefile.
#define WRITE_PLAYER_SAVE(target, document, key, value) if(document) { document.write(key, value); } else { WRITE_FILE(target[key], value); }

// Максимум вариантов профессий, квирков и экипировки у одного персонажа.
#define MAX_CHARACTER_PRESETS 20
