

//Values for antag preferences, event roles, etc. unified here



//These are synced with the Database, if you change the values of the defines
//then you MUST update the database!
#define ROLE_INTEQ					"InteQ"
#define ROLE_TRAITOR				"traitor"
#define ROLE_RENEGADE				"renegade"
#define ROLE_OPERATIVE				"operative"
#define ROLE_CHANGELING				"changeling"
#define ROLE_CHANGELING_MIDROUND	"Changeling (Meteor)"
#define ROLE_WIZARD					"wizard"
#define ROLE_MALF					"malf AI"
#define ROLE_REV					"revolutionary"
#define ROLE_REV_HEAD				"Head Revolutionary"
#define ROLE_REV_SUCCESSFUL			"Victorious Revolutionary"
#define ROLE_ALIEN					"xenomorph"
#define ROLE_NIGHTMARE				"Nightmare"
#define ROLE_FUGITIVE				"Fugitive"
#define ROLE_SWARMER				"swarmer"
#define ROLE_PAI					"pAI"
#define ROLE_CULTIST				"cultist"
#define ROLE_HERETIC				"Heretic"
#define ROLE_BLOB					"blob"
#define ROLE_NINJA					"space ninja"
#define ROLE_HK47					"hk-47 assassin droid"
#define ROLE_MONKEY					"monkey"
#define ROLE_ABDUCTOR				"abductor"
#define ROLE_REVENANT				"revenant"
#define ROLE_VOIDWALKER				"Voidwalker"
#define ROLE_QAREEN					"qareen"
#define ROLE_RAT_KING				"rat king"
#define ROLE_DEVIL					"devil"
#define ROLE_SERVANT_OF_RATVAR		"servant of Ratvar"
#define ROLE_BROTHER				"blood brother"
#define ROLE_BRAINWASHED			"brainwashed victim"
#define ROLE_OVERTHROW				"syndicate mutineer"
#define ROLE_SENTIENCE          	"sentience potion spawn"
#define ROLE_SYNDICATE_MONKEY		"syndicate monkey agent"
#define ROLE_MONKEY_HELMET			"monkey mind magnification helmet"
#define ROLE_ANOMALY_GHOST 			"Ectoplasmic Anomaly Ghost"
#define ROLE_MIND_TRANSFER          "mind transfer potion"
#define ROLE_POSIBRAIN              "posibrain"
#define ROLE_DRONE                  "drone"
#define ROLE_DEATHSQUAD             "deathsquad"
#define ROLE_LAVALAND               "lavaland"
#define ROLE_INTERNAL_AFFAIRS		"internal affairs agent"
#define ROLE_FAMILIES 				"family boss"
#define ROLE_FAMILY_HEAD_ASPIRANT 	"family head aspirant"
#define ROLE_BLOODSUCKER			"bloodsucker"
#define ROLE_SPACE_DRAGON			"Space Dragon"
#define ROLE_SLAVER					"Slaver"
#define ROLE_SLAVER_LEADER			"Slave Master"
#define ROLE_TERROR_SPIDER			"Terror Spider"
#define ROLE_MASS_SHOOTER			"Mass Shooter"
//#define ROLE_MONSTERHUNTER			"monster hunter" Disabled for now
#define ROLE_GHOSTCAFE				"ghostcafe"
#define ROLE_GHOSTROLE				"ghostrole"
#define ROLE_MINOR_ANTAG			"minorantag"
#define ROLE_RESPAWN				"respawnsystem"
#define ROLE_APPEARANCE_PAINT		"Appearance Paint"
#define ROLE_SYNDICATE				"Syndicate"
#define ROLE_GHOSTROLE_INTEQ		"Space InteQ"
//Define for disabling individual antagonists for dynamic
#define HAS_ANTAG_PREF(C,ROLE) (!(NO_ANTAG & C.prefs.toggles) && (ROLE in C.prefs.be_special))
//Missing assignment means it's not a gamemode specific role, IT'S NOT A BUG OR ERROR.
//The gamemode specific ones are just so the gamemodes can query whether a player is old enough
//(in game days played) to play that role
GLOBAL_LIST_INIT(special_roles, list(
	ROLE_TRAITOR = /datum/game_mode/traitor,
	ROLE_RENEGADE,
	ROLE_BROTHER,
	ROLE_OPERATIVE = /datum/game_mode/nuclear,
	ROLE_SLAVER,
	ROLE_CHANGELING = /datum/game_mode/changeling,
	ROLE_CHANGELING_MIDROUND,
	ROLE_WIZARD = /datum/game_mode/wizard,
	ROLE_MALF,
	ROLE_REV = /datum/game_mode/revolution,
	ROLE_ALIEN,
	ROLE_NIGHTMARE,
	ROLE_FUGITIVE,
	ROLE_SWARMER,
	ROLE_GLITCH,
	ROLE_CULTIST = /datum/game_mode/cult,
	ROLE_BLOB,
	ROLE_NINJA,
	ROLE_HK47,
	ROLE_MONKEY = /datum/game_mode/monkey,
	ROLE_REVENANT,
	ROLE_VOIDWALKER,
	ROLE_RAT_KING,
	ROLE_ABDUCTOR,
	ROLE_DEVIL = /datum/game_mode/devil,
	ROLE_SERVANT_OF_RATVAR = /datum/game_mode/clockwork_cult,
	ROLE_OVERTHROW = /datum/game_mode/overthrow,
	ROLE_INTERNAL_AFFAIRS = /datum/game_mode/traitor/internal_affairs,
	ROLE_SENTIENCE,
	ROLE_SYNDICATE_MONKEY,
	ROLE_HERETIC = /datum/game_mode/heretics,
	ROLE_BLOODSUCKER = /datum/game_mode/bloodsucker,
	ROLE_FAMILIES = /datum/game_mode/gang,
	ROLE_SPACE_DRAGON,
	ROLE_TERROR_SPIDER,
	ROLE_SYNDICATE,
	ROLE_MASS_SHOOTER
	//ROLE_MONSTERHUNTER Disabled for now
))

// Приоритеты ролей антагониста в prefs.be_special. Выключенной роли в списке
// просто нет, поэтому ANTAG_PRIORITY_DISABLED - это чисто транспортное значение
// между UI и set_antag_preference(), в сам be_special оно никогда не попадает.
#define ANTAG_PRIORITY_DISABLED	-1
#define ANTAG_PRIORITY_HIGH		0
#define ANTAG_PRIORITY_LOW		1

// Этапы выдачи роли: одна и та же роль может быть выбрана на старте раунда,
// в его ходе или при позднем прибытии. Карточки в разных группах меню
// независимы: выключение роли на одном этапе не трогает остальные (см.
// prefs.be_special_stage_disabled), be_special при этом остаётся общим
// списком включённых ролей и их приоритета.
#define ANTAG_STAGE_ROUNDSTART	"roundstart"
#define ANTAG_STAGE_MIDROUND	"midround"
#define ANTAG_STAGE_LATEJOIN	"latejoin"

//Job defines for what happens when you fail to qualify for any job during job selection
#define BEOVERFLOW 	1
#define BERANDOMJOB 	2
#define RETURNTOLOBBY 	3
