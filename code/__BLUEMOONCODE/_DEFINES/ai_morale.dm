// Мораль стаи hostile AI и память о «зонах смерти» (code/datums/ai/pack_morale.dm)

///Радиус, в котором союзники узнают о гибели своего
#define AI_MORALE_ALERT_RANGE 7
///Окно, в котором потери складываются в одну беду
#define AI_MORALE_LOSS_WINDOW (15 SECONDS)
///Меньше стольких потерь за окно мораль не ломается: пара - ещё не стая
#define AI_MORALE_BREAK_MIN_LOSSES 2
///Доля погибших среди стаи (погибшие + живые рядом), от которой выжившие дрогнут
#define AI_MORALE_BREAK_FRAC 0.5
///Сколько длится отход сломленного
#define AI_MORALE_BROKEN_TIME (8 SECONDS)
///Гистерезис: после возврата в бой мораль не ломается снова так долго
#define AI_MORALE_REBREAK_COOLDOWN (20 SECONDS)
///Дальше этого от убийцы бегут уже от своей цели
#define AI_MORALE_FLEE_RANGE 9
///Не чаще одного эмоута слома на особь
#define AI_MORALE_EMOTE_COOLDOWN (30 SECONDS)
///Бесстрашные по природе: нежить, машины, духи
#define AI_MORALE_FEARLESS_BIOTYPES (MOB_UNDEAD|MOB_ROBOTIC|MOB_SPIRIT)
///Вожак - тот, кто крепче самого крепкого из выживших хотя бы во столько раз
#define AI_MORALE_LEADER_HEALTH_MULT 1.5
///Вожак считается только в стае не меньше такой (живых рядом)
#define AI_MORALE_LEADER_MIN_PACK 3
///Сколько потерь весит гибель вожака
#define AI_MORALE_LEADER_LOSS_WEIGHT 2
///В каком радиусе сломленный ищет своего, к кому отойти
#define AI_MORALE_RALLY_RANGE 7
///Угроза ближе этого - сначала оторваться, к своим потом
#define AI_MORALE_RALLY_PANIC_RANGE 2
///Дальше этого к якорю патруля не отходят
#define AI_MORALE_RALLY_ANCHOR_RANGE 12
///Столько планов подряд на месте, не дойдя до точки сбора, - путь к ней закрыт
#define AI_MORALE_RALLY_STALL_PLANS 3

///Сколько клетка, где своего убили дальним огнём, считается простреливаемой
#define AI_DEATH_ZONE_TIME (30 SECONDS)
///Больше стольких зон особь не помнит
#define AI_DEATH_ZONE_MAX 8
///Сколько клеток створа убийца -> жертва помечает одна гибель
#define AI_DEATH_ZONE_LANE_TILES 3
///Штраф огневому тайлу в зоне смерти: больше бонуса укрытия от стрелка, меньше бонуса линии огня
#define AI_DEATH_ZONE_FIRE_PENALTY 200
///Штраф тайлу подхода мили в зоне смерти: перевешивает любой крюк вокруг цели
#define AI_DEATH_ZONE_APPROACH_PENALTY 10

///До какого момента мораль сломлена (отход)
#define BB_AI_MORALE_BROKEN_UNTIL "BB_ai_morale_broken_until"
///До какого момента мораль не ломается снова
#define BB_AI_MORALE_STEADY_UNTIL "BB_ai_morale_steady_until"
///Убийца, от которого отходит сломленный (чистится по удалению и по возврату в бой)
#define BB_AI_MORALE_THREAT "BB_ai_morale_threat"
///Когда особь последний раз показывала слом
#define BB_AI_MORALE_EMOTE_AT "BB_ai_morale_emote_at"
///К кому (или к какому якорю) отходит сломленный
#define BB_AI_MORALE_RALLY "BB_ai_morale_rally"
///Сломленный добежал до своего и передал ему угрозу
#define BB_AI_MORALE_RALLIED "BB_ai_morale_rallied"
///Где сломленный стоял на прошлом плане отхода к своим
#define BB_AI_MORALE_RALLY_POS "BB_ai_morale_rally_pos"
///Сколько планов подряд сломленный не сдвинулся по пути к своим
#define BB_AI_MORALE_RALLY_STALLS "BB_ai_morale_rally_stalls"
///До какого момента к своим не отходят: путь к ним был закрыт
#define BB_AI_MORALE_RALLY_BANNED_UNTIL "BB_ai_morale_rally_banned_until"

///tick_pack_morale(): мораль цела / сломлена / только что вернулась
#define AI_MORALE_STEADY 0
#define AI_MORALE_BROKEN 1
#define AI_MORALE_RECOVERED 2
