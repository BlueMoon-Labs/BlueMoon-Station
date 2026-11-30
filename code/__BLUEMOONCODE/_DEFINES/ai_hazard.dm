// Реакция hostile AI на опасность рядом: уход от взведённых гранат и
// "ударил - отскочил" мили-охотников.

///Радиус поражения гранаты без собственных параметров взрыва (флешки, химия, дым)
#define AI_HAZARD_DEFAULT_RADIUS 3
///Запас сверх радиуса поражения, который моб старается набрать
#define AI_HAZARD_MARGIN 1
///Пауза между тем, как моб увидел взведённую гранату, и рывком прочь (до множителя характера)
#define AI_HAZARD_REACTION_DELAY (0.5 SECONDS)
///Сработавшая, но не удалённая граната перестаёт числиться опасной через это время
#define AI_HAZARD_STALE_GRACE (2 SECONDS)

///REF(граната) -> world.time, с которого моб реагирует на замеченную гранату
#define BB_AI_HAZARD_NOTICED "BB_ai_hazard_noticed"
///Тайл, куда моб уходит из радиуса поражения
#define BB_AI_HAZARD_TILE "BB_ai_hazard_tile"
///TRUE - моб гранат не замечает (безмозглые, рои)
#define BB_AI_HAZARD_IGNORE "BB_ai_hazard_ignore"

///На сколько клеток мили-охотник отскакивает после удара
#define AI_HIT_RUN_MAX_STEPS 2
///Запас времени на возврат к цели к концу кулдауна удара
#define AI_HIT_RUN_RETURN_SLACK (0.2 SECONDS)
///Сколько союзников вплотную к цели считаются кольцом, которое отскок разорвёт
#define AI_HIT_RUN_RING_ALLIES 2
///Предмет в руке с такой силой и выше считается оружием ближнего боя
#define AI_HIT_RUN_WEAPON_FORCE 10

///Конец кулдауна удара, после которого уже был отскок (один отскок на удар)
#define BB_AI_HIT_RUN_HANDLED_CD "BB_ai_hit_run_handled_cd"
///С этого момента моб перестаёт отходить и возвращается к цели
#define BB_AI_HIT_RUN_RETURN_AT "BB_ai_hit_run_return_at"
///На какой дистанции от цели моб пережидает кулдаун удара
#define BB_AI_HIT_RUN_DISTANCE "BB_ai_hit_run_distance"
