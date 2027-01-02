
// Отвечает за код в который печатаются и активируются некоторые органы, импланты
#define ANTI_DROP_SEC_LEVEL 		SEC_LEVEL_AMBER
#define REVIVER_SEC_LEVEL 			SEC_LEVEL_AMBER
#define CNS_REBOOTER_SEC_LEVEL 		SEC_LEVEL_AMBER
#define RIOT_SHIELD_SEC_LEVEL 		SEC_LEVEL_BLUE
#define CHEM_SEQ_SEC_LEVEL 			SEC_LEVEL_AMBER
#define MANTIS_IMPLANT_SEC_LEVEL 	SEC_LEVEL_AMBER
#define THERMAL_EYES_SEC_LEVEL		SEC_LEVEL_RED

// Доступные вмешательства задаёт мозг или предмет, выполняющий его функции.
#define BRAIN_OP_SURGERY (1<<0)
#define BRAIN_OP_REPAIR (1<<1)
#define BRAIN_OP_REBOOT (1<<2)
#define BRAIN_OP_NECROSIS (1<<3)

// Стандартное гнездо конечности проецируется в карту одиночных ролей тела.
#define LIMB_SOCKET_AUGMENT "augment"

// Независимый бюджет физических органов и кибернетических модулей в редакторе.
#define ORGAN_MODIFICATION_BUDGET 6
// Перенос меняет доступ при операции и риск утраты органа, но не даёт очков.
#define MAX_ORGAN_RELOCATIONS 2
#define ORGAN_PLACEMENT_TORSO list(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_GROIN)
#define ORGAN_PLACEMENT_COMPACT list(BODY_ZONE_CHEST, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
#define ORGAN_SLOT_ADAPTATION_GLAND "adaptation_gland"
#define ORGAN_SLOT_BALANCE_GLAND "balance_gland"
