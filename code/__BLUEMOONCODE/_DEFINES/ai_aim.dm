// Упреждение AI-стрелков (code/datums/ai/aim_prediction.dm).

///Сколько последних подтверждённых позиций цели помнит стрелок
#define AI_AIM_HISTORY_SIZE 3
///Длина одной записи в плоской истории шагов и смещения её полей: x, y, z, world.time
#define AI_AIM_SAMPLE_SIZE 4
#define AI_AIM_SAMPLE_X 1
#define AI_AIM_SAMPLE_Y 2
#define AI_AIM_SAMPLE_Z 3
#define AI_AIM_SAMPLE_TIME 4
///Пауза между шагами цели, после которой она считается остановившейся, а старые шаги - чужой историей
#define AI_AIM_STALE_TIME (0.5 SECONDS)
///Прыжок дальше этого числа тайлов за один шаг (телепорт, бросок) рвёт историю
#define AI_AIM_MAX_SAMPLE_STEP 2
///Потолок упреждения в тайлах от текущей клетки цели
#define AI_AIM_LEAD_MAX_TILES 4
///Случайная ошибка упреждения: доля от расчётного выноса до множителя характера
#define AI_AIM_LEAD_JITTER 0.3
///Границы множителя выноса после ошибки и характера
#define AI_AIM_LEAD_FACTOR_MIN 0.4
#define AI_AIM_LEAD_FACTOR_MAX 1.6
///Во сколько раз разлетается ошибка упреждения, пока стрелок сам под огнём
#define AI_AIM_SUPPRESSED_ERROR_MULT 1.5
///Сколько трекер слушает шаги цели после последнего выстрела по ней
#define AI_AIM_TRACK_IDLE_TIMEOUT (10 SECONDS)
