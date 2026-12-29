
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
#define ORGAN_SLOT_ADAPTATION_GLAND "adaptation_gland"
#define ORGAN_SLOT_BALANCE_GLAND "balance_gland"
