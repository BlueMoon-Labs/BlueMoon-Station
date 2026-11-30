// Выбор приёмов sand-боссов по дистанции до цели

///Sif: рывок только с этой дистанции, ближе - вращение
#define SIF_RUSH_MIN_DIST 3
///Sif: задержка шага рывка, дс
#define SIF_RUSH_STEP_DELAY 1
///Sif: рык перед вращением, дс - окно отскочить
#define SIF_SPIN_TELEGRAPH_TIME 6
#define SIF_SPECIAL_RUSH "rush"
#define SIF_SPECIAL_SPIN "spin"

///Гладиатор: рывок щитом и ножи только с этой дистанции
#define GLADIATOR_CHARGE_MIN_DIST 3
///Гладиатор: вращение цвайхандером достаёт не дальше
#define GLADIATOR_SPIN_MAX_DIST 4
#define GLADIATOR_ATTACK_SPIN "spin"
#define GLADIATOR_ATTACK_CHARGE "charge"
#define GLADIATOR_ATTACK_KNIVES "knives"
#define GLADIATOR_ATTACK_TELEPORT "teleport"

///Бабблгам под ИИ ныряет в кровь только к цели не ближе этого
#define BUBBLEGUM_AI_WARP_MIN_DIST 4
///Бабблгам проявляется из крови за это время, дс
#define BUBBLEGUM_WARP_EMERGE_TIME 5

///Король коз: каст землетрясения
#define KING_EARTHQUAKE_CAST_TIME (6 SECONDS)
///Король коз: край землетрясения - взрывы в шаге от него, лёгкий урон до 4 клеток
#define KING_EARTHQUAKE_RING_RADIUS 5

///Rogue Process: плазменный резак не стреляет на этой дистанции и ближе
#define ROGUE_PLASMA_MIN_DIST 2
#define ROGUE_ATTACK_PLASMA_VOLLEY "plasma_volley"
#define ROGUE_ATTACK_AIMED_SHOCKWAVE "aimed_shockwave"
#define ROGUE_ATTACK_PLASMA_BURST "plasma_burst"
#define ROGUE_ATTACK_CROSS_SHOCKWAVE "cross_shockwave"
#define ROGUE_ATTACK_BURST_CHAIN "burst_chain"
#define ROGUE_ATTACK_PLASMA_CARDINALS "plasma_cardinals"
#define ROGUE_ATTACK_ULTI_SHOCKWAVE "ulti_shockwave"
