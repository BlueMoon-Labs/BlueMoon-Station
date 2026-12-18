// Уход hostile AI от взведённых гранат. Граната при взводе встаёт в общий реестр
// с моментом детонации и радиусом, если она вообще ранит мобов; мобы с этим
// сабтри сверяются с реестром на своём планировании, так что пустой реестр
// стоит одной проверки длины.

GLOBAL_DATUM_INIT(ai_hazards, /datum/ai_hazard_registry, new)

///Реагенты, с которыми химграната жжёт, разъедает или взрывается
GLOBAL_LIST_INIT(ai_hazard_chem_reagents, typecacheof(list(
	/datum/reagent/clf3,
	/datum/reagent/fuel,
	/datum/reagent/napalm,
	/datum/reagent/nitroglycerin,
	/datum/reagent/phlogiston,
	/datum/reagent/toxin/acid,
)))

///Кто кричит «Граната!» вслух: люди и прочие говорящие. Остальные гуманоиды
///(гориллы, нежить, мутанты) предупреждают своих молча
GLOBAL_LIST_INIT(ai_hazard_shouter_types, typecacheof(list(
	/mob/living/simple_animal/hostile/blackmesa/blackops,
	/mob/living/simple_animal/hostile/blackmesa/hecu,
	/mob/living/simple_animal/hostile/blackmesa/sec,
	/mob/living/simple_animal/hostile/hk50,
	/mob/living/simple_animal/hostile/inteq,
	/mob/living/simple_animal/hostile/looter,
	/mob/living/simple_animal/hostile/nanotrasen,
	/mob/living/simple_animal/hostile/pirate,
	/mob/living/simple_animal/hostile/retaliate/spaceman,
	/mob/living/simple_animal/hostile/russian,
	/mob/living/simple_animal/hostile/syndicate,
	/mob/living/simple_animal/hostile/wizard,
)))

/datum/ai_hazard_registry
	///опасность -> world.time детонации
	var/list/detonate_at = list()
	///опасность -> радиус поражения
	var/list/blast_radius = list()
	///опасности, о которых уже кричали
	var/list/shouted = list()

/datum/ai_hazard_registry/proc/add_hazard(atom/movable/hazard, fuse, radius)
	if(QDELETED(hazard) || radius <= 0)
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
	shouted -= hazard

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

// ===== Чем граната ранит моба =====

///Радиус, в котором граната ранит моба: взрыв, огонь, настоящие осколки.
///0 - мобу не страшна (флешка, дым, уборка, ЭМИ).
/obj/item/grenade/proc/ai_hazard_radius()
	. = max(ex_dev, ex_heavy, ex_light, ex_flame, 0)
	if(shrapnel_radius && ai_shrapnel_hurts(shrapnel_type))
		. = max(., shrapnel_radius)

///Ранят ли осколки: резиновые шарики флешки - нет
/proc/ai_shrapnel_hurts(shrapnel_path)
	if(!ispath(shrapnel_path, /obj/item/projectile))
		return FALSE
	var/obj/item/projectile/shard = shrapnel_path
	if(initial(shard.nodamage) || initial(shard.damage_type) == STAMINA)
		return FALSE
	return initial(shard.damage) >= AI_HAZARD_SHRAPNEL_MIN_DAMAGE

/obj/item/grenade/iedcasing/ai_hazard_radius()
	return max(..(), AI_HAZARD_IED_RADIUS)

///Химграната опасна по содержимому: кислота, горючее, взрывчатка, калий с водой
/obj/item/grenade/chem_grenade/ai_hazard_radius()
	. = ..()
	var/has_potassium = FALSE
	var/has_water = FALSE
	for(var/obj/item/reagent_containers/container in beakers)
		for(var/datum/reagent/reagent as anything in container.reagents?.reagent_list)
			if(is_type_in_typecache(reagent, GLOB.ai_hazard_chem_reagents))
				return max(., affected_area)
			if(istype(reagent, /datum/reagent/potassium))
				has_potassium = TRUE
			else if(istype(reagent, /datum/reagent/water))
				has_water = TRUE
	if(has_potassium && has_water)
		return max(., affected_area)

//кислота металлопены уходит в реакцию, наружу выходит только пена
/obj/item/grenade/chem_grenade/metalfoam/ai_hazard_radius()
	return 0
/obj/item/grenade/chem_grenade/smart_metal_foam/ai_hazard_radius()
	return 0

// ===== Уход от гранаты =====

///Моб замечает брошенную взведённую гранату в радиусе поражения (с запасом),
///выжидает реакцию по характеру и уходит из радиуса; до взрыва назад не лезет,
///но за радиусом дерётся как обычно. Не успевает убежать - не дёргается.
/datum/ai_planning_subtree/hazard_avoidance

/datum/ai_planning_subtree/hazard_avoidance/SelectBehaviors(datum/ai_controller/controller, delta_time)
	. = ..()
	var/datum/ai_hazard_registry/registry = GLOB.ai_hazards
	var/mob/living/pawn = controller.pawn
	if(!length(registry.detonate_at) || controller.blackboard[BB_AI_HAZARD_IGNORE] || !isliving(pawn) || is_type_in_typecache(pawn, GLOB.ai_mindless_types))
		forget_hazards(controller)
		return
	var/turf/pawn_turf = get_turf(pawn)
	if(!pawn_turf)
		return
	registry.prune()
	var/list/noticed = controller.blackboard[BB_AI_HAZARD_NOTICED]
	var/list/still_noticed
	//гранаты, на которые моб уже реагирует: турф -> радиус с запасом
	var/list/live_zones
	var/turf/threat_turf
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
			//видна только брошенная или лежащая граната, не в руке и не в сумке
			if(distance > danger_radius || !isturf(hazard.loc) || !can_see(pawn_turf, hazard_turf, danger_radius))
				continue
			react_at = world.time + reaction_delay(controller)
			AI_TRACE(controller, "hazard", "заметил [hazard] в [distance] кл., до взрыва [time_left / 10] с")
			shout_warning(controller, pawn, hazard)
		else if(distance > danger_radius + AI_HAZARD_MARGIN)
			continue
		//замеченную гранату помним до взрыва: выйдя из радиуса, моб не лезет обратно
		LAZYSET(still_noticed, hazard_ref, react_at)
		if(world.time < react_at)
			continue
		if(!live_zones || live_zones[hazard_turf] < danger_radius)
			LAZYSET(live_zones, hazard_turf, danger_radius)
		if(distance > danger_radius || time_left >= threat_time_left)
			continue
		threat_turf = hazard_turf
		threat_time_left = time_left
	if(still_noticed)
		controller.blackboard[BB_AI_HAZARD_NOTICED] = still_noticed
	else
		forget_hazards(controller)
		return
	if(!threat_turf)
		clear_escape_tile(controller)
		return plan_outside_blast(controller, pawn, live_zones)
	var/turf/escape = controller.blackboard[BB_AI_HAZARD_TILE]
	if(isnull(escape) || in_blast(escape, live_zones))
		escape = pick_escape_tile(controller, pawn, pawn_turf, threat_turf, live_zones)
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

///Пауза между тем, как моб узнал о гранате, и рывком прочь
/datum/ai_planning_subtree/hazard_avoidance/proc/reaction_delay(datum/ai_controller/controller)
	var/datum/ai_temperament/temperament = controller.get_temperament()
	return AI_HAZARD_REACTION_DELAY * temperament.alert_pause_mult

///За радиусом, пока граната не взорвалась. Цель тоже за радиусом - обычный бой.
///Цель внутри - бьём вплотную или стреляем отсюда, но к ней не идём. Цели нет - ждём.
/datum/ai_planning_subtree/hazard_avoidance/proc/plan_outside_blast(datum/ai_controller/controller, mob/living/pawn, list/live_zones)
	if(!length(live_zones))
		return
	var/atom/target = controller.blackboard[BB_AI_CURRENT_TARGET]
	if(QDELETED(target))
		return SUBTREE_RETURN_FINISH_PLANNING
	//к цели за радиусом можно идти, только если прямая к ней не ведёт сквозь взрыв
	if(!in_blast(target, live_zones) && !path_enters_blast(get_turf(pawn), get_turf(target), live_zones))
		return
	var/target_distance = get_dist(pawn, target)
	if(target_distance <= 1)
		controller.queue_behavior(/datum/ai_behavior/hostile_melee_attack/stationary, BB_AI_CURRENT_TARGET)
		return SUBTREE_RETURN_FINISH_PLANNING
	var/mob/living/simple_animal/hostile/shooter = pawn
	if(istype(shooter) && shooter.ranged && target_distance <= AI_RANGED_MAX_FIRE_RANGE)
		controller.queue_behavior(/datum/ai_behavior/ranged_skirmish, BB_AI_CURRENT_TARGET, BB_AI_TARGETING_STRATEGY, BB_AI_TARGET_HIDING_LOCATION, AI_RANGED_MAX_FIRE_RANGE, 0)
	return SUBTREE_RETURN_FINISH_PLANNING

///Задевает ли место радиус взведённой гранаты
/datum/ai_planning_subtree/hazard_avoidance/proc/in_blast(atom/spot, list/live_zones)
	for(var/turf/zone_turf as anything in live_zones)
		if(get_dist(spot, zone_turf) <= live_zones[zone_turf])
			return TRUE
	return FALSE

///Ведут ли первые клетки прямой к цели в радиус взрыва
/datum/ai_planning_subtree/hazard_avoidance/proc/path_enters_blast(turf/from, turf/target_turf, list/live_zones)
	var/turf/step_turf = from
	for(var/lookahead in 1 to AI_HAZARD_PATH_LOOKAHEAD)
		step_turf = get_step_towards(step_turf, target_turf)
		if(!step_turf || step_turf == target_turf)
			return FALSE
		if(in_blast(step_turf, live_zones))
			return TRUE
	return FALSE

///Гуманоид, первым заметивший гранату, предупреждает своих рядом - они узнают о ней
///без своей LOS; вслух кричат только говорящие
/datum/ai_planning_subtree/hazard_avoidance/proc/shout_warning(datum/ai_controller/controller, mob/living/pawn, atom/movable/hazard)
	var/datum/ai_hazard_registry/registry = GLOB.ai_hazards
	var/speaks = is_type_in_typecache(pawn, GLOB.ai_hazard_shouter_types)
	if(!(speaks || (pawn.mob_biotypes & MOB_HUMANOID)) || pawn.stat != CONSCIOUS || registry.shouted[hazard])
		return
	if(world.time < (controller.blackboard[BB_AI_HAZARD_SHOUT_AT] || -INFINITY) + AI_HAZARD_SHOUT_COOLDOWN)
		return
	registry.shouted[hazard] = TRUE
	controller.blackboard[BB_AI_HAZARD_SHOUT_AT] = world.time
	if(speaks)
		INVOKE_ASYNC(pawn, TYPE_PROC_REF(/mob, emote), "me", EMOTE_VISIBLE, pick("кричит: «Граната!»", "орёт: «Ложись!»"))
	AI_TRACE(controller, "hazard", "[speaks ? "крик" : "молча предупредил"] о гранате [hazard]")
	var/hazard_ref = REF(hazard)
	for(var/mob/living/ally as anything in SSspatial_grid.orthogonal_range_search(pawn, SPATIAL_GRID_CONTENTS_TYPE_AI_TARGETS, AI_HAZARD_SHOUT_RANGE))
		if(QDELETED(ally) || ally == pawn || ally.stat == DEAD || ally.client)
			continue
		var/datum/ai_controller/ally_controller = ally.ai_controller
		if(!ally_controller || get_dist(pawn, ally) > AI_HAZARD_SHOUT_RANGE || !pawn.faction_check_mob(ally))
			continue
		if(!(src in ally_controller.planning_subtrees) || is_type_in_typecache(ally, GLOB.ai_mindless_types))
			continue
		//стая кричит один раз: услышавший сам уже не орёт
		ally_controller.blackboard[BB_AI_HAZARD_SHOUT_AT] = world.time
		var/list/ally_noticed = ally_controller.blackboard[BB_AI_HAZARD_NOTICED]
		if(ally_noticed && !isnull(ally_noticed[hazard_ref]))
			continue
		if(!ally_noticed)
			ally_noticed = list()
			ally_controller.blackboard[BB_AI_HAZARD_NOTICED] = ally_noticed
		ally_noticed[hazard_ref] = world.time + reaction_delay(ally_controller)

///Ближайший проходимый тайл вне радиусов всех замеченных гранат по одному из восьми
///лучей. Луч, ведущий ближе к главной гранате, отбрасывается: мимо неё не бегут.
/datum/ai_planning_subtree/hazard_avoidance/proc/pick_escape_tile(datum/ai_controller/controller, mob/living/pawn, turf/pawn_turf, turf/threat_turf, list/live_zones)
	var/turf/best
	var/best_steps = INFINITY
	var/best_distance = 0
	var/max_steps = 0
	for(var/turf/zone_turf as anything in live_zones)
		max_steps = max(max_steps, live_zones[zone_turf] + 1)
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
			if(in_blast(current, live_zones))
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
