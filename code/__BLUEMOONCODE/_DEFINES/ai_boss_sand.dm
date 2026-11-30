// Выбор приёмов sand-боссов по дистанции до цели

///Sif: рывок только с этой дистанции, ближе - вращение
#define SIF_RUSH_MIN_DIST 3
///Sif: задержка шага рывка, дс
#define SIF_RUSH_STEP_DELAY 1
///Sif: рык перед вращением, дс - окно отскочить
#define SIF_SPIN_TELEGRAPH_TIME 6
///Sif: заряд для спецприёма - спокойный, разъярённый, в бешенстве
#define SIF_SPECIAL_POWER_CALM 100
#define SIF_SPECIAL_POWER_ANGERED 50
#define SIF_SPECIAL_POWER_ENRAGED 30
#define SIF_SPECIAL_RUSH "rush"
#define SIF_SPECIAL_SPIN "spin"

///Гладиатор: рывок щитом и ножи только с этой дистанции
#define GLADIATOR_CHARGE_MIN_DIST 3
///Гладиатор: вращение цвайхандером достаёт не дальше
#define GLADIATOR_SPIN_MAX_DIST 4
///Гладиатор: шансы дальних приёмов по фазам, %
#define GLADIATOR_SPIN_CHANCE_PHASE_ONE 25
#define GLADIATOR_CHARGE_CHANCE_PHASE_ONE 66
#define GLADIATOR_SPIN_CHANCE_PHASE_TWO 40
#define GLADIATOR_KNIVES_CHANCE_PHASE_TWO 40
#define GLADIATOR_KNIVES_CHANCE_PHASE_THREE 35
///Гладиатор: шанс прыжка за спину после удара, % за каждую фазу
#define GLADIATOR_HIT_TELEPORT_CHANCE_PER_PHASE 5
///Гладиатор: перезарядка дальних приёмов
#define GLADIATOR_SPIN_COOLDOWN_PHASE_ONE (7 SECONDS)
#define GLADIATOR_SPIN_COOLDOWN (5.5 SECONDS)
#define GLADIATOR_CHARGE_COOLDOWN (4 SECONDS)
#define GLADIATOR_KNIVES_COOLDOWN_PHASE_TWO (3.5 SECONDS)
#define GLADIATOR_KNIVES_COOLDOWN (3 SECONDS)
#define GLADIATOR_TELEPORT_COOLDOWN_PHASE_ONE (3.5 SECONDS)
#define GLADIATOR_TELEPORT_COOLDOWN_PHASE_TWO (3 SECONDS)
#define GLADIATOR_TELEPORT_COOLDOWN_PHASE_THREE (2 SECONDS)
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
///Rogue Process: дальность ударных волн и шаг волны (время на клетку)
#define ROGUE_SHOCKWAVE_STEP_TIME (0.15 SECONDS)
#define ROGUE_AIMED_SHOCKWAVE_RANGE 7
#define ROGUE_AIMED_SHOCKWAVE_STEP_TIME (0.25 SECONDS)
#define ROGUE_CROSS_SHOCKWAVE_RANGE 10
#define ROGUE_CROSS_SHOCKWAVE_STEP_TIME (0.1 SECONDS)
#define ROGUE_CHAIN_SHOCKWAVE_RANGE 15
#define ROGUE_CARDINAL_SHOCKWAVE_RANGE 7
#define ROGUE_CARDINAL_SHOCKWAVE_STEP_TIME (0.1 SECONDS)
///Rogue Process: круговая волна - радиус и время на кольцо
#define ROGUE_ULTI_SHOCKWAVE_RANGE 7
#define ROGUE_ULTI_SHOCKWAVE_RING_TIME (0.5 SECONDS)
#define ROGUE_ATTACK_PLASMA_VOLLEY "plasma_volley"
#define ROGUE_ATTACK_AIMED_SHOCKWAVE "aimed_shockwave"
#define ROGUE_ATTACK_PLASMA_BURST "plasma_burst"
#define ROGUE_ATTACK_CROSS_SHOCKWAVE "cross_shockwave"
#define ROGUE_ATTACK_BURST_CHAIN "burst_chain"
#define ROGUE_ATTACK_PLASMA_CARDINALS "plasma_cardinals"
#define ROGUE_ATTACK_ULTI_SHOCKWAVE "ulti_shockwave"
