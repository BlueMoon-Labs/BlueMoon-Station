// Тактика боссов: флаги записей таблицы атак, ситуативные бонусы селектора,
// полоса дистанции и отказ от трупа при живом враге.

///Рывок: ценнее, когда цель далеко или уходит
#define BOSS_ATTACK_GAP_CLOSER (1<<0)
///Площадная: ценнее, чем больше живых врагов рядом; по трупу не тратится
#define BOSS_ATTACK_AOE (1<<1)
///Снаряд или луч: нужна открытая линия до цели; по трупу не тратится
#define BOSS_ATTACK_NEEDS_LANE (1<<2)
///Только вплотную или через клетку
#define BOSS_ATTACK_POINT_BLANK (1<<3)

///Бонус площадной атаке за каждого живого врага рядом сверх цели
#define AI_BOSS_AOE_BONUS_PER_ENEMY 6
///Сколько лишних врагов учитывает бонус площадной атаки
#define AI_BOSS_AOE_MAX_COUNTED 3
///Бонус рывку по далёкой или уходящей цели
#define AI_BOSS_GAP_CLOSER_BONUS 10
///С какой дистанции цель считается далёкой для рывка
#define AI_BOSS_GAP_FAR_DIST 6
///Дальность атаки POINT_BLANK
#define AI_BOSS_POINT_BLANK_RANGE 2
///Бонус атаке POINT_BLANK по цели вплотную
#define AI_BOSS_POINT_BLANK_BONUS 5
///Дальность проверки видимости для полосы дистанции и линии NEEDS_LANE
#define AI_BOSS_SIGHT_RANGE 10
///Штраф трупу в скорере, пока рядом живой враг: ниже любой живой цели
#define AI_BOSS_ABANDONED_CORPSE_PENALTY 1000
///Как часто мегафауна объявляет, что бросила тело ради живого
#define AI_BOSS_CORPSE_SHUN_EMOTE_COOLDOWN (30 SECONDS)

///REF цели, за движением которой следит селектор
#define BB_AI_BOSS_GAP_TARGET_REF "BB_ai_boss_gap_target_ref"
///Турф цели на прошлом плане селектора
#define BB_AI_BOSS_GAP_LAST_TURF "BB_ai_boss_gap_last_turf"
///Цель отошла от босса с прошлого плана
#define BB_AI_BOSS_TARGET_RETREATING "BB_ai_boss_target_retreating"
