// Уход hostile AI от взведённых гранат. Граната при взводе встаёт в общий реестр
// с моментом детонации и радиусом; мобы с этим сабтри сверяются с реестром на
// своём планировании, так что пустой реестр стоит одной проверки длины.

GLOBAL_DATUM_INIT(ai_hazards, /datum/ai_hazard_registry, new)

///Безмозглые и рои: гранату за угрозу не считают
GLOBAL_LIST_INIT(ai_hazard_oblivious_types, typecacheof(list(
	/mob/living/simple_animal/hostile/asteroid/hivelordbrood,
	/mob/living/simple_animal/hostile/blob,
	/mob/living/simple_animal/hostile/hivebot,
	/mob/living/simple_animal/hostile/killertomato,
	/mob/living/simple_animal/hostile/mimic,
	/mob/living/simple_animal/hostile/venus_human_trap,
	/mob/living/simple_animal/hostile/viscerator,
	/mob/living/simple_animal/hostile/zombie,
)))

/datum/ai_hazard_registry
	///опасность -> world.time детонации
	var/list/detonate_at = list()
	///опасность -> радиус поражения
	var/list/blast_radius = list()

/datum/ai_hazard_registry/proc/add_hazard(atom/movable/hazard, fuse, radius)
	if(QDELETED(hazard))
		return
	if(isnull(detonate_at[hazard]))
		RegisterSignal(hazard, COMSIG_PARENT_QDELETING, PROC_REF(on_hazard_deleted))
	detonate_at[hazard] = world.time + fuse
	blast_radius[hazard] = radius

/datum/ai_hazard_registry/proc/remove_hazard(atom/movable/hazard)
	if(isnull(detonate_at[hazard]))
		return
	UnregisterSignal(hazard, COMSIG_PARENT_QDELETING)
	detonate_at -= hazard
	blast_radius -= hazard

/datum/ai_hazard_registry/proc/on_hazard_deleted(datum/source)
	SIGNAL_HANDLER
	remove_hazard(source)

///Сработавшие, но не удалённые опасности (дымовая шашка лежит и после взрыва)
/datum/ai_hazard_registry/proc/prune()
	var/list/stale
	for(var/atom/movable/hazard as anything in detonate_at)
		if(detonate_at[hazard] + AI_HAZARD_STALE_GRACE < world.time)
			LAZYADD(stale, hazard)
	for(var/atom/movable/hazard as anything in stale)
		remove_hazard(hazard)

///Радиус поражения для AI: параметры взрыва и осколков, иначе общий дефайн
/obj/item/grenade/proc/ai_hazard_radius()
	. = max(ex_dev, ex_heavy, ex_light, ex_flame)
	if(shrapnel_type && shrapnel_radius)
		. = max(., shrapnel_radius)
	if(!.)
		. = AI_HAZARD_DEFAULT_RADIUS

///Моб замечает взведённую гранату в радиусе поражения (с запасом), выжидает
///реакцию по характеру и уходит из радиуса; до взрыва назад не лезет, потом
///планирование идёт как обычно. Не успевает убежать - не дёргается.
/datum/ai_planning_subtree/hazard_avoidance

/datum/ai_planning_subtree/hazard_avoidance/SelectBehaviors(datum/ai_controller/controller, delta_time)
	. = ..()
	var/datum/ai_hazard_registry/registry = GLOB.ai_hazards
	var/mob/living/pawn = controller.pawn
	if(!length(registry.detonate_at) || controller.blackboard[BB_AI_HAZARD_IGNORE] || !isliving(pawn) || is_type_in_typecache(pawn, GLOB.ai_hazard_oblivious_types))
		forget_hazards(controller)
		return
	var/turf/pawn_turf = get_turf(pawn)
	if(!pawn_turf)
		return
	registry.prune()
	var/list/noticed = controller.blackboard[BB_AI_HAZARD_NOTICED]
	var/list/still_noticed
	var/turf/threat_turf
	var/threat_radius
	var/threat_time_left = INFINITY
	for(var/atom/movable/hazard as anything in registry.detonate_at)
		var/time_left = registry.detonate_at[hazard] - world.time
		if(time_left <= 0)
			continue
		var/turf/hazard_turf = get_turf(hazard)
		if(!hazard_turf || hazard_turf.z != pawn_turf.z)
			continue
		var/danger_radius = registry.blast_radius[hazard] + AI_HAZARD_MARGIN
		var/distance = get_dist(pawn_turf, hazard_turf)
		var/hazard_ref = REF(hazard)
		var/react_at = noticed ? noticed[hazard_ref] : null
		if(isnull(react_at))
			if(distance > danger_radius || !(isturf(hazard.loc) || ismob(hazard.loc)) || !can_see(pawn_turf, hazard_turf, danger_radius))
				continue
			var/datum/ai_temperament/temperament = controller.get_temperament()
			react_at = world.time + AI_HAZARD_REACTION_DELAY * temperament.alert_pause_mult
			AI_TRACE(controller, "hazard", "заметил [hazard] в [distance] кл., до взрыва [time_left / 10] с")
		else if(distance > danger_radius + AI_HAZARD_MARGIN)
			continue
		//замеченную гранату помним до взрыва: выйдя из радиуса, моб не лезет обратно
		LAZYSET(still_noticed, hazard_ref, react_at)
		if(world.time < react_at || distance > danger_radius || time_left >= threat_time_left)
			continue
		threat_turf = hazard_turf
		threat_radius = danger_radius
		threat_time_left = time_left
	if(still_noticed)
		controller.blackboard[BB_AI_HAZARD_NOTICED] = still_noticed
	else
		forget_hazards(controller)
		return
	if(!threat_turf)
		clear_escape_tile(controller)
		//вне радиуса, но граната ещё не взорвалась - пережидаем на месте
		for(var/hazard_ref in still_noticed)
			if(world.time >= still_noticed[hazard_ref])
				return SUBTREE_RETURN_FINISH_PLANNING
		return
	var/turf/escape = controller.blackboard[BB_AI_HAZARD_TILE]
	if(isnull(escape) || get_dist(escape, threat_turf) <= threat_radius)
		escape = pick_escape_tile(controller, pawn, pawn_turf, threat_turf, threat_radius)
	if(isnull(escape) || get_dist(pawn_turf, escape) * max(controller.movement_delay, world.tick_lag) > threat_time_left)
		clear_escape_tile(controller)
		return
	if(controller.blackboard[BB_AI_HAZARD_TILE] != escape)
		var/datum/ai_behavior/retreat = GET_AI_BEHAVIOR(/datum/ai_behavior/hold_covering_position/hazard_retreat)
		if(controller.current_behaviors[retreat])
			controller.fail_behavior(retreat)
		controller.set_blackboard_key(BB_AI_HAZARD_TILE, escape)
		AI_TRACE(controller, "hazard", "ухожу от гранаты на [escape.x],[escape.y]")
	controller.queue_behavior(/datum/ai_behavior/hold_covering_position/hazard_retreat, escape)
	return SUBTREE_RETURN_FINISH_PLANNING

///Ближайший проходимый тайл за радиусом поражения по одному из восьми лучей.
///Луч, ведущий ближе к гранате, отбрасывается: мимо неё не бегут.
/datum/ai_planning_subtree/hazard_avoidance/proc/pick_escape_tile(datum/ai_controller/controller, mob/living/pawn, turf/pawn_turf, turf/threat_turf, threat_radius)
	var/turf/best
	var/best_steps = INFINITY
	var/best_distance = 0
	var/max_steps = threat_radius + 1
	for(var/direction in GLOB.alldirs)
		var/turf/current = pawn_turf
		var/current_distance = get_dist(pawn_turf, threat_turf)
		for(var/steps in 1 to max_steps)
			if(steps > best_steps)
				break
			var/turf/next = get_step(current, direction)
			if(!next || !controller.can_enter_turf(next) || next.is_blocked_turf(source_atom = pawn))
				break
			var/next_distance = get_dist(next, threat_turf)
			if(next_distance < current_distance)
				break
			current = next
			current_distance = next_distance
			if(current_distance <= threat_radius)
				continue
			if(steps < best_steps || current_distance > best_distance)
				best = current
				best_steps = steps
				best_distance = current_distance
			break
	return best

/datum/ai_planning_subtree/hazard_avoidance/proc/clear_escape_tile(datum/ai_controller/controller)
	if(!isnull(controller.blackboard[BB_AI_HAZARD_TILE]))
		controller.clear_blackboard_key(BB_AI_HAZARD_TILE)

/datum/ai_planning_subtree/hazard_avoidance/proc/forget_hazards(datum/ai_controller/controller)
	controller.blackboard -= BB_AI_HAZARD_NOTICED
	clear_escape_tile(controller)

///Бег к тайлу за радиусом поражения: отдельный синглтон, чтобы фланговые и
///прикрывающие манёвры не снимали его как своё поведение
/datum/ai_behavior/hold_covering_position/hazard_retreat
	action_cooldown = 0.2 SECONDS
