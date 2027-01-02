/*ALL MOB-RELATED DEFINES THAT DON'T BELONG IN ANOTHER FILE GO HERE*/

// Misc mob defines

// Ready states at roundstart for mob/dead/new_player
#define PLAYER_NOT_READY 0
#define PLAYER_READY_TO_PLAY 1
#define PLAYER_READY_TO_OBSERVE 2

// movement intent defines for the m_intent var
#define MOVE_INTENT_WALK "walk"
#define MOVE_INTENT_RUN  "run"

// Blood levels
#define BLOOD_VOLUME_MAX_LETHAL		2150
#define BLOOD_VOLUME_EXCESS			2100
#define BLOOD_VOLUME_MAXIMUM		2000
#define BLOOD_VOLUME_SLIME_SPLIT	1680
#define BLOOD_VOLUME_NORMAL			840
#define BLOOD_VOLUME_SAFE			712
#define BLOOD_VOLUME_OKAY			504
#define BLOOD_VOLUME_BAD			336
#define BLOOD_VOLUME_SURVIVE		183

/// Leave the blood group to the usual random roll when creating the character.
#define BLOOD_TYPE_RANDOM "Random"
#define BLOOD_TYPE_A_VIRUS_RESISTANCE 2
#define BLOOD_TYPE_B_STAMINA_BONUS 5

// Sizes of mobs, used by mob/living/var/mob_size
#define MOB_SIZE_TINY 0
#define MOB_SIZE_SMALL 1
#define MOB_SIZE_HUMAN 2
#define MOB_SIZE_LARGE 3

// Ventcrawling defines
#define VENTCRAWLER_NONE   0
#define VENTCRAWLER_NUDE   1
#define VENTCRAWLER_ALWAYS 2

// Bloodcrawling defines
#define BLOODCRAWL 1
#define BLOODCRAWL_EAT 2

// Mob bio-types flags
#define MOB_ORGANIC		(1 << 0)
#define MOB_MINERAL		(1 << 1)
#define MOB_ROBOTIC		(1 << 2)
#define MOB_UNDEAD		(1 << 3)
#define MOB_HUMANOID	(1 << 4)
#define MOB_BUG			(1 << 5)
#define MOB_BEAST		(1 << 6)
#define MOB_EPIC		(1 << 7)	// Megafauna
#define MOB_REPTILE		(1 << 8)
#define MOB_SPIRIT		(1 << 9)
/// Mobs that otherwise support nanites
#define MOB_NANITES		(1 << 10)

/// Helper to figure out if an organ is organic
#define IS_ORGANIC_ORGAN(organ) (!IS_ROBOTIC_ORGAN(organ)) // BLUEMOON EDIT - фикс прока (кривое, но и так сойдёт) [БЫЛО: #define IS_ORGANIC_ORGAN(organ) (organ.organ_flags & ORGAN_ORGANIC)]
/// Helper to figure out if an organ is robotic
#define IS_ROBOTIC_ORGAN(organ) (organ.organ_flags & ORGAN_SYNTHETIC)  // BLUEMOON EDIT - фикс прока [БЫЛО: #define IS_ROBOTIC_ORGAN(organ) (organ.organ_flags & ORGAN_ROBOTIC)]

// Organ defines for carbon mobs
#define ORGAN_ORGANIC   1
#define ORGAN_ROBOTIC   2

#define BODYPART_ORGANIC   1
#define BODYPART_ROBOTIC   2
#define BODYPART_HYBRID    3
#define BODYPART_NANITES   4
// BLUEMOON CHANGES START - повышен порог урона и максимального ремонтируемого урона, 10 до 15
#define HYBRID_BODYPART_DAMAGE_THRESHHOLD 25 //How much damage has to be suffered until the damage threshhold counts as passed
#define HYBRID_BODYPART_THESHHOLD_MINDAMAGE 15 //Which damage value this limb cannot be healed out of via easy nonsurgical means if the threshhold has been passed, state resets if damage value goes below mindamage.
// BLUEMOON CHANGES END
#define BODYPART_NOT_DISABLED 0
#define BODYPART_DISABLED_DAMAGE 1
#define BODYPART_DISABLED_PARALYSIS 2
#define BODYPART_DISABLED_WOUND 3

#define DEFAULT_BODYPART_ICON 'icons/mob/human_parts.dmi'
#define DEFAULT_BODYPART_ICON_ORGANIC 'modular_bluemoon/icons/mob/human/species.dmi' // BLUEMOON CHANGES - was 'icons/mob/human_parts_greyscale.dmi'
#define DEFAULT_BODYPART_ICON_ROBOTIC 'icons/mob/augmentation/augments.dmi'
#define VOX_BODY_COLOR_DEFAULT "526D29" // Bluemoon ADD: Choosing the natural shade uses the original, unmodified body art.
#define VOX_LIMB_COLOR_DEFAULT "526D29" // Bluemoon ADD: Цвет конечностей по умолчанию возвращает оригинальную окраску модели.
#define VOX_TAIL_COLOR_DEFAULT "526D29" // Bluemoon ADD: Цвет хвоста по умолчанию возвращает естественную окраску модели.

#define MONKEY_BODYPART  "monkey"
#define ALIEN_BODYPART   "alien"
#define LARVA_BODYPART   "larva"
#define DEVIL_BODYPART   "devil"
#define WENDIGO_BODYPART "wendigo"
/*see __DEFINES/inventory.dm for bodypart bitflag defines*/

// Health/damage defines for carbon mobs
#define HUMAN_MAX_OXYLOSS 3
#define HUMAN_CRIT_MAX_OXYLOSS (SSmobs.wait/30)

#define HEAT_DAMAGE_LEVEL_1 2	// Amount of damage applied when your body temperature just passes the 360.15k safety point
#define HEAT_DAMAGE_LEVEL_2 3	// Amount of damage applied when your body temperature passes the 400K point
#define HEAT_DAMAGE_LEVEL_3 8	// Amount of damage applied when your body temperature passes the 460K point and you are on fire

#define COLD_DAMAGE_LEVEL_1 0.5	// Amount of damage applied when your body temperature just passes the 260.15k safety point
#define COLD_DAMAGE_LEVEL_2 1.5	// Amount of damage applied when your body temperature passes the 200K point
#define COLD_DAMAGE_LEVEL_3 3	// Amount of damage applied when your body temperature passes the 120K point

// Note that gas heat damage is only applied once every FOUR ticks.
#define HEAT_GAS_DAMAGE_LEVEL_1 2	// Amount of damage applied when the current breath's temperature just passes the 360.15k safety point
#define HEAT_GAS_DAMAGE_LEVEL_2 4	// Amount of damage applied when the current breath's temperature passes the 400K point
#define HEAT_GAS_DAMAGE_LEVEL_3 8	// Amount of damage applied when the current breath's temperature passes the 1000K point

#define COLD_GAS_DAMAGE_LEVEL_1 0.5	// Amount of damage applied when the current breath's temperature just passes the 260.15k safety point
#define COLD_GAS_DAMAGE_LEVEL_2 1.5	// Amount of damage applied when the current breath's temperature passes the 200K point
#define COLD_GAS_DAMAGE_LEVEL_3 3	// Amount of damage applied when the current breath's temperature passes the 120K point

// Brain Damage defines
#define BRAIN_DAMAGE_MILD   20
#define BRAIN_DAMAGE_SEVERE 100
#define BRAIN_DAMAGE_DEATH  200
/// С этого урона мозга моргание перестаёт быть синхронным у обоих глаз.
#define BRAIN_DAMAGE_ASYNC_BLINKING 60

#define BRAIN_TRAUMA_MILD /datum/brain_trauma/mild
#define BRAIN_TRAUMA_SEVERE /datum/brain_trauma/severe
#define BRAIN_TRAUMA_SPECIAL /datum/brain_trauma/special
#define BRAIN_TRAUMA_MAGIC /datum/brain_trauma/magic

#define TRAUMA_RESILIENCE_BASIC    1	// Curable with chems
#define TRAUMA_RESILIENCE_SURGERY  2	// Curable with brain surgery
#define TRAUMA_RESILIENCE_LOBOTOMY 3	// Curable with lobotomy
#define TRAUMA_RESILIENCE_WOUND    4	// Curable by healing the head wound
#define TRAUMA_RESILIENCE_MAGIC    5	// Curable only with magic
#define TRAUMA_RESILIENCE_ABSOLUTE 6	// This is here to stay

// Limit of traumas for each resilience tier
#define TRAUMA_LIMIT_BASIC	  3
#define TRAUMA_LIMIT_SURGERY  2
#define TRAUMA_LIMIT_WOUND	  2
#define TRAUMA_LIMIT_LOBOTOMY 3
#define TRAUMA_LIMIT_MAGIC	  3
#define TRAUMA_LIMIT_ABSOLUTE INFINITY

#define BRAIN_DAMAGE_INTEGRITY_MULTIPLIER 0.5

// Surgery Defines
#define BIOWARE_GENERIC "generic"
#define BIOWARE_NERVES "nerves"
#define BIOWARE_CIRCULATION "circulation"
#define BIOWARE_LIGAMENTS "ligaments"

// Health hud screws for carbon mobs
#define SCREWYHUD_NONE	  0
#define SCREWYHUD_CRIT	  1
#define SCREWYHUD_DEAD	  2
#define SCREWYHUD_HEALTHY 3

// Threshold levels for beauty for humans
#define BEAUTY_LEVEL_HORRID -66
#define BEAUTY_LEVEL_BAD    -33
#define BEAUTY_LEVEL_DECENT  33
#define BEAUTY_LEVEL_GOOD    66
#define BEAUTY_LEVEL_GREAT  100

// Moods levels for humans
#define MOOD_LEVEL_HAPPY4  15
#define MOOD_LEVEL_HAPPY3  10
#define MOOD_LEVEL_HAPPY2   6
#define MOOD_LEVEL_HAPPY1   2
#define MOOD_LEVEL_NEUTRAL  0
#define MOOD_LEVEL_SAD1    -3
#define MOOD_LEVEL_SAD2   -12
#define MOOD_LEVEL_SAD3   -18
#define MOOD_LEVEL_SAD4   -25

// Sanity levels for humans
#define SANITY_AMAZING	 150
#define SANITY_GREAT	 125
#define SANITY_NEUTRAL	 100
#define SANITY_DISTURBED 75
#define SANITY_UNSTABLE	 50
#define SANITY_CRAZY	 25
#define SANITY_INSANE	 0

// Nutrition levels for humans
#define NUTRITION_LEVEL_FAT		 600
#define NUTRITION_LEVEL_FULL	 550
#define SYNTH_GQ_PER_NUTRITION	 154 // фиксированный расход синтетика: 1 nutrition = 154 GQ, независимо от ёмкости батареи
#define NUTRITION_LEVEL_WELL_FED 450
#define NUTRITION_LEVEL_FED		 350
#define NUTRITION_LEVEL_HUNGRY	 250
#define NUTRITION_LEVEL_STARVING 150

#define NUTRITION_LEVEL_START_MIN 250
#define NUTRITION_LEVEL_START_MAX 400

// Disgust levels for humans
#define DISGUST_LEVEL_MAXEDOUT  150
#define DISGUST_LEVEL_DISGUSTED	 75
#define DISGUST_LEVEL_VERYGROSS	 50
#define DISGUST_LEVEL_GROSS		 25

// Charge levels for Ethereals
#define ETHEREAL_CHARGE_NONE		0
#define ETHEREAL_CHARGE_LOWPOWER   20
#define ETHEREAL_CHARGE_NORMAL	   50
#define ETHEREAL_CHARGE_ALMOSTFULL 75
#define ETHEREAL_CHARGE_FULL	  100
#define ETHEREAL_CHARGE_OVERLOAD  125
#define ETHEREAL_CHARGE_DANGEROUS 150

// Slime evolution threshold. Controls how fast slimes can split/grow
#define SLIME_EVOLUTION_THRESHOLD 10

// Slime extract crossing. Controls how many extracts is required to feed to a slime to core-cross.
#define SLIME_EXTRACT_CROSSING_REQUIRED 10

// How long a slime waits before re-scanning view() for prey after a scan that found no targets.
// Keeps idle pens from paying a full view(7) scan every Life tick.
#define SLIME_HUNT_SCAN_COOLDOWN (4 SECONDS)
/// world.time gate between aimless wander steps of a slime with no target and no leader.
#define SLIME_WANDER_COOLDOWN (4 SECONDS)

// Slime commands defines
#define SLIME_FRIENDSHIP_FOLLOW 			3 // Min friendship to order it to follow
#define SLIME_FRIENDSHIP_STOPEAT 			5 // Min friendship to order it to stop eating someone
#define SLIME_FRIENDSHIP_STOPEAT_NOANGRY	7 // Min friendship to order it to stop eating someone without it losing friendship
#define SLIME_FRIENDSHIP_STOPCHASE			4 // Min friendship to order it to stop chasing someone (their target)
#define SLIME_FRIENDSHIP_STOPCHASE_NOANGRY	6 // Min friendship to order it to stop chasing someone (their target) without it losing friendship
#define SLIME_FRIENDSHIP_STAY				3 // Min friendship to order it to stay
#define SLIME_FRIENDSHIP_ATTACK				8 // Min friendship to order it to attack

// Sentience types, to prevent things like sentience potions from giving bosses sentience
#define SENTIENCE_ORGANIC	 1
#define SENTIENCE_ARTIFICIAL 2
//#define SENTIENCE_OTHER	 3	// Unused
#define SENTIENCE_MINEBOT	 4
#define SENTIENCE_BOSS		 5

// Mob AI Status

// Hostile simple animals
// If you add a new status, be sure to add a list for it to the simple_animals global in _globalvars/lists/mobs.dm
#define AI_ON		1
#define AI_IDLE		2
#define AI_OFF		3
#define AI_Z_OFF	4

/// Distance within which a player must be for NPC AI to remain active
#define NEARBY_PLAYER_DISTANCE 15

/// Distance within which a player must be for full Life() processing of clientless mobs
#define NEARBY_LIVING_DISTANCE 20

// determines if a mob can smash through it
#define ENVIRONMENT_SMASH_NONE		  0
#define ENVIRONMENT_SMASH_STRUCTURES (1<<0)	// crates, lockers, ect
#define ENVIRONMENT_SMASH_WALLS		 (1<<1)	// walls
#define ENVIRONMENT_SMASH_RWALLS	 (1<<2)	// rwalls

#define NO_SLIP_WHEN_WALKING (1<<0)
#define SLIDE				 (1<<1)
#define GALOSHES_DONT_HELP	 (1<<2)
#define FLYING_DOESNT_HELP	 (1<<3)
#define SLIDE_ICE			 (1<<4)
#define SLIP_WHEN_CRAWLING	 (1<<5)	// clown planet ruin amongst others
#define SLIP_WHEN_JOGGING	 (1<<6)	// slips prevented by walking are also dodged if the mob is nor sprinting or fatigued... unless this flag is on.
// BLUEMOON ADD - скольжение не глохнет на 4 тайлах: жертва улетает, пока не во что-то не врежется
#define SLIDE_INTO_SPACE	 (1<<7)
/// На сколько тайлов вперёд планирует траекторию скольжение с SLIDE_INTO_SPACE
#define SLIDE_INTO_SPACE_RANGE 14


#define MAX_CHICKENS 50

// /Flags used by the flags parameter of electrocute act.

// /Makes it so that the shock doesn't take gloves into account.
#define SHOCK_NOGLOVES   (1 << 0)
// /Used when the shock is from a tesla bolt.
#define SHOCK_TESLA		 (1 << 1)
// /Used when an illusion shocks something. Makes the shock deal stamina damage and not trigger certain secondary effects.
#define SHOCK_ILLUSION	 (1 << 2)
// /The shock doesn't stun.
#define SHOCK_NOSTUN	 (1 << 3)


#define INCORPOREAL_MOVE_BASIC  1
#define INCORPOREAL_MOVE_SHADOW 2	// leaves a trail of shadows
#define INCORPOREAL_MOVE_JAUNT  3	// is blocked by holy water/salt

// Secbot and ED209 judgement criteria bitflag values
#define JUDGE_EMAGGED		(1<<0)
#define JUDGE_IDCHECK		(1<<1)
#define JUDGE_WEAPONCHECK	(1<<2)
#define JUDGE_RECORDCHECK	(1<<3)
// ED209's ignore monkeys
#define JUDGE_IGNOREMONKEYS	(1<<4)

#define MEGAFAUNA_DEFAULT_RECOVERY_TIME 5

#define SHADOW_SPECIES_LIGHT_THRESHOLD 0.05

// Offsets defines

#define OFFSET_UNIFORM	"uniform"
#define OFFSET_ID		"id"
#define OFFSET_GLOVES	"gloves"
#define OFFSET_GLASSES	"glasses"
#define OFFSET_EARS		"ears"
#define OFFSET_SHOES	"shoes"
#define OFFSET_S_STORE	"s_store"
#define OFFSET_FACEMASK	"mask"
#define OFFSET_HEAD		"head"
#define OFFSET_EYES		"eyes"
#define OFFSET_LIPS		"lips"
#define OFFSET_BELT		"belt"
#define OFFSET_BACK		"back"
#define OFFSET_SUIT		"suit"
#define OFFSET_NECK		"neck"
#define OFFSET_HAIR		"hair"
#define OFFSET_FHAIR	"fhair"
#define OFFSET_MUTPARTS	"mutantparts"
//skyrat edit
#define OFFSET_UNDERWEAR "underwear"
#define	OFFSET_SOCKS "socks"
#define OFFSET_SHIRT "shirt"
#define OFFSET_WRISTS "wrist"
//

// MINOR TWEAKS/MISC
#define AGE_MIN					18	// youngest a character can be // CITADEL EDIT - 17 --> 18
#define AGE_MAX					85	// oldest a character can be randomly generated
#define AGE_MAX_INPUT			16777216 // oldest a character's age can be manually set
#define WIZARD_AGE_MIN			30	// youngest a wizard can be
#define APPRENTICE_AGE_MIN		29	// youngest an apprentice can be
#define SHOES_SLOWDOWN			 0	// How much shoes slow you down by default. Negative values speed you up
#define SHOES_SPEED_SLIGHT	SHOES_SLOWDOWN - 1 // slightest speed boost to movement
#define POCKET_STRIP_DELAY (4 SECONDS) //time taken to search somebody's pockets
#define DOOR_CRUSH_DAMAGE		15	// the amount of damage that airlocks deal when they crush you

#define	HUNGER_FACTOR			 0.06	// factor at which mob nutrition decreases
#define THIRST_FACTOR			 0.06	// factor at which mob thirst increases
#define	ETHEREAL_CHARGE_FACTOR	 0.06	// factor at which ethereal's charge decreases
#define	REAGENTS_METABOLISM		 0.2	// How many units of reagent are consumed per tick, by default.
#define REM (REAGENTS_METABOLISM / 0.4)	// By defining the effect multiplier this way, it'll exactly adjust all effects according to how they originally were with the 0.4 metabolism

// Roundstart trait system

#define MAX_QUIRKS 6 // The maximum amount of quirks one character can have at roundstart
#define BASE_QUIRK_BALANCE 3 // Базовый минимум очков выдаваемый без каких-либо условий

#define MAX_REVIVE_FIRE_DAMAGE  180
#define MAX_REVIVE_BRUTE_DAMAGE 180

// AI Toggles
#define AI_CAMERA_LUMINOSITY	5
#define AI_VOX // Comment out if you don't want VOX to be enabled and have players download the voice sounds.

// Функции, уже исполненные в текущем вызове до обхода органов.
#define ORGAN_TICK_METABOLIZED (1<<0)
#define ORGAN_TICK_DIGESTED (1<<1)

// /obj/item/bodypart on_mob_life() retval flag
#define BODYPART_LIFE_UPDATE_HEALTH	(1<<0)

#define HUMAN_FIRE_STACK_ICON_NUM	3

#define TYPING_INDICATOR_TIMEOUT 20 MINUTES

#define GRAB_PIXEL_SHIFT_PASSIVE	6
#define GRAB_PIXEL_SHIFT_AGGRESSIVE	12
#define GRAB_PIXEL_SHIFT_NECK		16
/// Насколько тащимый выше или ниже тянущего: южный рисуется поверх северного
#define PULL_LAYER_STEP			0.001

#define SLEEP_CHECK_DEATH(X) sleep(X); if(QDELETED(src) || stat == DEAD) return;
#define INTERACTING_WITH(X, Y) (Y in X.do_afters)

#define DOING_INTERACTION_WITH_TARGET(user, target) (LAZYACCESS(user.do_afters, target))

// / Field of vision defines.
#define FOV_90_DEGREES	90
#define FOV_180_DEGREES	180
#define FOV_270_DEGREES	270

// / How far away you can be to make eye contact with someone while examining
#define EYE_CONTACT_RANGE	5

// / If you examine the same atom twice in this timeframe, we call examine_more() instead of examine()
#define EXAMINE_MORE_TIME	1 SECONDS

/// Maximum range a player can use the deregulated glow-examine verb to inspect a glowing (emissive)
/// character in total darkness, even beyond normal see_in_dark / view() range.
#define EXAMINE_GLOW_MAX_RANGE	10

/// How far into darkness a character with active emissive (body-part) glow can see, so that distant
/// glowing characters are delivered to the client and their emissive pixels render at any radius.
/// Matches the client view radius (15x15 -> 7), plus margin so the whole on-screen glow shows.
#define EMISSIVE_DARKSIGHT_RANGE	8

#define SILENCE_RANGED_MESSAGE	(1<<0)
#define SIMPLE_MOB_PROJECTILE_ARMOR (1<<1)

// Body position defines.
/// Mob is standing up, usually associated with lying_angle value of 0.
#define STANDING_UP 0
/// Mob is lying down, usually associated with lying_angle values of 90 or 270.
#define LYING_DOWN 1

///Define for spawning megafauna instead of a mob for cave gen
#define SPAWN_MEGAFAUNA "bluh bluh huge boss"

/*
 * Defines for "AI emotions", allowing the AI to expression emotions
 * with status displays via emotes.
 */

#define AI_EMOTION_VERY_HAPPY 				"Very Happy"
#define AI_EMOTION_HAPPY 					"Happy"
#define AI_EMOTION_NEUTRAL 					"Neutral"
#define AI_EMOTION_UNSURE					"Unsure"
#define AI_EMOTION_CONFUSED 				"Confused"
#define AI_EMOTION_SAD 						"Sad"
#define AI_EMOTION_BSOD 					"BSOD"
#define AI_EMOTION_BLANK 					"Blank"
#define AI_EMOTION_PROBLEMS 				"Problems?"
#define AI_EMOTION_AWESOME 					"Awesome"
#define AI_EMOTION_FACEPALM 				"Facepalm"
#define AI_EMOTION_THINKING 				"Thinking"
#define AI_EMOTION_FRIEND_COMPUTER 			"Friend Computer"
#define AI_EMOTION_DORFY 					"Dorfy"
#define AI_EMOTION_BLUE_GLOW 				"Blue Glow"
#define AI_EMOTION_RED_GLOW 				"Red Glow"
#define AI_EMOTION_TRIBUNAL 				"Tribunal"
#define AI_EMOTION_TRIBUNAL_MALF 			"Trubinal Malf"

// / Breathing types. Lungs can access either by these or by a string, which will be considered a gas ID.
#define BREATH_OXY		/datum/breathing_class/oxygen
#define BREATH_PLASMA	/datum/breathing_class/plasma
#define BREATH_METHANE	/datum/breathing_class/methane
#define BREATH_NITROGEN	/datum/breathing_class/nitrogen

//Gremlins
#define NPC_TAMPER_ACT_FORGET 1 //Don't try to tamper with this again
#define NPC_TAMPER_ACT_NOMSG  2 //Don't produce a visible message

//Game mode list indexes
#define CURRENT_LIVING_PLAYERS	"living_players_list"
#define CURRENT_LIVING_ANTAGS	"living_antags_list"
#define CURRENT_DEAD_PLAYERS	"dead_players_list"
#define CURRENT_OBSERVERS		"current_observers_list"

#define STATUS_UPDATE_HEALTH 1
#define STATUS_UPDATE_STAT 2
#define STATUS_UPDATE_STAMINA 8
#define STATUS_UPDATE_BLIND 16
#define STATUS_UPDATE_NEARSIGHTED 64
#define STATUS_UPDATE_NONE 0
#define STATUS_UPDATE_ALL (~0)

// Pain statuses
#define PAIN_NO 0 // painkillers or robot
#define PAIN_LOW 1 // TRAIT_BLUEMOON_HIGH_PAIN_THRESHOLD
#define PAIN_MEDIUM 2 // drunkenness
#define PAIN_FULL 3

// Уровни искажения речи (текста) в проценте если рот прикрыт
#define MUFFLE_NONE 0 // Нет искажений
#define MUFFLE_LOW 30 // Речь разборчивая, но приглушенная
#define MUFFLE_MEDIUM 60 // Явно невнятная, слова узнаваемы
#define MUFFLE_HIGH 75 // Почти не разборчиво

// Специальная константа для полной немоты
#define MUFFLE_MUTE 255 // Запрещает издавать любые звуки

// Уровни сенсорной депривации слуха
#define HEARING_DEPRIV_NONE 0
#define HEARING_DEPRIV_LOW 25 // Стандарт для виспера
#define HEARING_DEPRIV_MEDIUM 50
#define HEARING_DEPRIV_HIGH 75
