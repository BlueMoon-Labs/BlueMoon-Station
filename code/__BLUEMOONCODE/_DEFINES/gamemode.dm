#define ROUNDTYPE_DYNAMIC "Dynamic (Random)"

#define ROUNDTYPE_DYNAMIC_TEAMBASED "Dynamic (Team-Based)"
#define ROUNDTYPE_DYNAMIC_HARD "Dynamic (Hard)"
#define ROUNDTYPE_DYNAMIC_MEDIUM "Dynamic (Medium)"
#define ROUNDTYPE_DYNAMIC_LIGHT "Dynamic (Light)"
#define ROUNDTYPE_EXTENDED "Extended"

/// Группы ротации roundtype: лёгкие (Extended / Light) vs тяжёлые (Medium / Hard / Team-Based).
#define ROUNDTYPE_ROTATION_LIGHT "light"
#define ROUNDTYPE_ROTATION_HEAVY "heavy"

#define ROUNDTYPE_MAX_COMBO 2

#define ROUNDTYPE_LIGHT_EXTENDED (GLOB.round_type == ROUNDTYPE_EXTENDED || GLOB.round_type == ROUNDTYPE_DYNAMIC_LIGHT)
