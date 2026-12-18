// Полоса дистанции боссов с легаси retreat_distance (легион): держится на
// расстоянии и работает способностями, а не лезет вплотную. Переменные пауна
// читаются вживую. Рывок легиона обнуляет retreat_distance на 6 с, но мувер
// стоит (can_ai_controller_move): легион крутится, бросается на цель и кусает
// только оказавшихся рядом, не отступая, - это окно уязвимости.
// Шаг назад и прорыв - общие кайт-поведения стрелков.

///Перенести легаси-полосу пауна в блэкборд (та же формула, что в setup_from_pawn)
/datum/ai_controller/hostile_adapter/boss/proc/sync_distance_band()
	var/mob/living/simple_animal/hostile/boss = pawn
	if(!istype(boss))
		return
	if(boss.retreat_distance > 0)
		blackboard[BB_AI_MIN_DISTANCE] = boss.retreat_distance
		blackboard[BB_AI_MAX_DISTANCE] = max(boss.minimum_distance, boss.retreat_distance + 2)
	else if(boss.ranged)
		blackboard[BB_AI_MIN_DISTANCE] = 0
		blackboard[BB_AI_MAX_DISTANCE] = max(boss.minimum_distance, 1)
	else
		blackboard -= BB_AI_MIN_DISTANCE
		blackboard -= BB_AI_MAX_DISTANCE

///Держит ли босс дистанцию против цели прямо сейчас. Беспомощную цель, цель
///без видимости и не-моба он не кайтит: туда идёт обычное мили-преследование.
/datum/ai_controller/hostile_adapter/boss/proc/distance_band_active(atom/target)
	var/mob/living/simple_animal/hostile/boss = pawn
	if(!istype(boss) || !(boss.retreat_distance > 0))
		return FALSE
	var/mob/living/living_target = target
	if(!isliving(living_target) || QDELETED(living_target) || living_target.stat != CONSCIOUS)
		return FALSE
	return can_see(boss, living_target, AI_BOSS_SIGHT_RANGE)

/datum/ai_planning_subtree/maintain_distance/boss
	require_ranged_pawn = FALSE
	view_distance = AI_BOSS_SIGHT_RANGE

/datum/ai_planning_subtree/maintain_distance/boss/SelectBehaviors(datum/ai_controller/controller, delta_time)
	var/datum/ai_controller/hostile_adapter/boss/boss_controller = controller
	if(!istype(boss_controller))
		return
	boss_controller.sync_distance_band()
	if(!boss_controller.distance_band_active(controller.blackboard[target_key]))
		return
	return ..()

///Зажатый вплотную босс бьёт в упор и прорывается. Способности с таблицей
///ведёт селектор: здесь легаси-OpenFire в обход колоды не зовётся.
/datum/ai_planning_subtree/hostile_break_away/boss/SelectBehaviors(datum/ai_controller/controller, delta_time)
	var/datum/ai_controller/hostile_adapter/boss/boss_controller = controller
	var/atom/target = controller.blackboard[target_key]
	if(!istype(boss_controller) || !boss_controller.distance_band_active(target) || get_dist(controller.pawn, target) > 1)
		return
	if(controller.planned_behaviors[GET_AI_BEHAVIOR(retreat_behavior)])
		return
	controller.queue_behavior(/datum/ai_behavior/point_blank_shot/boss, target_key)
	controller.queue_behavior(/datum/ai_behavior/ranged_break_away, target_key)
	return SUBTREE_RETURN_FINISH_PLANNING

///Мили-добив боссового профиля: при активной полосе дистанции вплотную не идёт
/datum/ai_planning_subtree/hostile_melee/boss/SelectBehaviors(datum/ai_controller/controller, delta_time)
	var/datum/ai_controller/hostile_adapter/boss/boss_controller = controller
	if(istype(boss_controller) && boss_controller.distance_band_active(controller.blackboard[BB_AI_CURRENT_TARGET]))
		return
	return ..()

/datum/ai_behavior/point_blank_shot/boss

/datum/ai_behavior/point_blank_shot/boss/perform(delta_time, datum/ai_controller/controller, target_key)
	var/mob/living/simple_animal/hostile/boss = controller.pawn
	if(!istype(boss) || !boss.ai_attack_tables_active)
		return ..()
	var/atom/target = controller.blackboard[target_key]
	if(QDELETED(target) || get_dist(boss, target) > 1)
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED
	boss.target = target
	INVOKE_ASYNC(boss, TYPE_PROC_REF(/mob/living/simple_animal/hostile, AttackingTarget))
	return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED
