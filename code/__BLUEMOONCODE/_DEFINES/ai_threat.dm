// Приоритет целей hostile AI по опасности (code/datums/ai/targeting/threat_priority.dm)

///Сколько удар или попадание держит обидчика активной угрозой
#define AI_THREAT_ACTIVE_WINDOW (10 SECONDS)
///Когда моб в последний раз бил жертву из BB_AI_TARGET_HEALTH_REF: по ней решается, свежа ли она для спасателя
#define BB_AI_TARGET_HEALTH_AT "BB_ai_target_health_at"
///Радиус, в котором удар по союзнику делает обидчика заметнее
#define AI_THREAT_ALLY_ASSIST_RANGE 4
///Потолок союзников, чьи обиды читаются за проход скоринга
#define AI_THREAT_ALLY_SCAN_MAX 6
///Потолок союзников, которых проход скоринга вообще осматривает: орда рядом не читается целиком
#define AI_THREAT_ALLY_EXAMINE_MAX 12
///Со скольких других охотников цель считается занятой
#define AI_THREAT_CROWD_HOLDERS 2

///Бил или стрелял по мобу за последние AI_THREAT_ACTIVE_WINDOW
#define AI_THREAT_FLAG_ACTIVE (1<<0)
///Пушка в руках или дальнобойный моб
#define AI_THREAT_FLAG_ARMED (1<<1)
///Бил союзника рядом
#define AI_THREAT_FLAG_ALLY_ATTACKER (1<<2)
///Тащит или лечит выведенного из строя
#define AI_THREAT_FLAG_RESCUER (1<<3)
///Лежит или без сознания
#define AI_THREAT_FLAG_DOWN (1<<4)
///Без сознания или в крите
#define AI_THREAT_FLAG_HELPLESS (1<<5)
///Рядом стоит вооружённый или активная угроза: лежачий не приоритетен
#define AI_THREAT_FLAG_GUARDED (1<<6)
///Рядом стоит активная угроза или его уносят: беспомощного отложить
#define AI_THREAT_FLAG_CONTESTED (1<<7)
///Его уже держат AI_THREAT_CROWD_HOLDERS союзников: свободному охотнику лучше взять другого
#define AI_THREAT_FLAG_CROWDED (1<<8)

#define TARGET_SCORE_ACTIVE_THREAT_BONUS 20
#define TARGET_SCORE_ARMED_BONUS 12
#define TARGET_SCORE_ALLY_ATTACKER_BONUS 12
#define TARGET_SCORE_RESCUER_BONUS 25
#define TARGET_SCORE_CONTESTED_HELPLESS_PENALTY 20
#define TARGET_SCORE_CROWDED_PENALTY 8
