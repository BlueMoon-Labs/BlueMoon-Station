// "Ударил - отскочил": быстрый мили-охотник не стоит вплотную под ответными
// ударами, пока у него идёт кулдаун собственного удара, а отходит на 1-2 клетки и
// возвращается к его концу. Кулдауны и скорость не меняются - используется только
// окно, которое уже есть. Ставится перед hostile_melee.

/datum/ai_planning_subtree/melee_hit_and_run

/datum/ai_planning_subtree/melee_hit_and_run/SelectBehaviors(datum/ai_controller/controller, delta_time)
	. = ..()
	var/mob/living/simple_animal/hostile/pawn = controller.pawn
	var/mob/living/target = controller.blackboard[BB_AI_CURRENT_TARGET]
	if(!istype(pawn) || pawn.ranged || !isliving(target) || QDELETED(target))
		end_backoff(controller)
		return
	var/cooldown_end = controller.behavior_cooldowns[GET_AI_BEHAVIOR(/datum/ai_behavior/hostile_melee_attack)]
	if(!(cooldown_end > world.time))
		end_backoff(controller)
		return
	//один отскок на удар: решение по этому кулдауну уже принято
	if(controller.blackboard[BB_AI_HIT_RUN_HANDLED_CD] != cooldown_end)
		controller.blackboard[BB_AI_HIT_RUN_HANDLED_CD] = cooldown_end
		if(!start_backoff(controller, pawn, target, cooldown_end))
			return
	var/return_at = controller.blackboard[BB_AI_HIT_RUN_RETURN_AT]
	if(isnull(return_at))
		return
	if(world.time >= return_at || !target_worth_dodging(controller, target))
		end_backoff(controller)
		return
	if(get_dist(pawn, target) >= controller.blackboard[BB_AI_HIT_RUN_DISTANCE])
		return SUBTREE_RETURN_FINISH_PLANNING
	controller.queue_behavior(/datum/ai_behavior/step_away, BB_AI_CURRENT_TARGET)
	if(!controller.current_behaviors[GET_AI_BEHAVIOR(/datum/ai_behavior/step_away)])
		end_backoff(controller)
		return
	return SUBTREE_RETURN_FINISH_PLANNING

/datum/ai_planning_subtree/melee_hit_and_run/proc/start_backoff(datum/ai_controller/controller, mob/living/simple_animal/hostile/pawn, mob/living/target, cooldown_end)
	if(!pawn.in_melee || get_dist(pawn, target) > 1 || !pawn.can_ai_controller_move())
		return FALSE
	if(!target_worth_dodging(controller, target) || pack_ring_holds(controller, target))
		return FALSE
	var/step_time = max(controller.movement_delay, world.tick_lag)
	var/steps = min(AI_HIT_RUN_MAX_STEPS, round((cooldown_end - world.time - AI_HIT_RUN_RETURN_SLACK) / (2 * step_time)))
	if(steps < 1)
		return FALSE
	if(isnull(controller.best_retreat_tile(controller.get_nearby_threats())))
		return FALSE
	controller.blackboard[BB_AI_HIT_RUN_RETURN_AT] = cooldown_end - steps * step_time - AI_HIT_RUN_RETURN_SLACK
	controller.blackboard[BB_AI_HIT_RUN_DISTANCE] = 1 + steps
	AI_TRACE(controller, "hit_run", "отскок на [steps] кл. от [target] до конца кулдауна удара")
	return TRUE

///Стоит ли уходить из-под ответа: цель на ногах и опасна в ближнем бою, но не стрелок -
///от стрелка отход только подставляет под огонь, там работает виляние tactical_approach
/datum/ai_planning_subtree/melee_hit_and_run/proc/target_worth_dodging(datum/ai_controller/controller, mob/living/target)
	if(target.stat != CONSCIOUS || target.incapacitated() || !CHECK_MOBILITY(target, MOBILITY_STAND))
		return FALSE
	if(ai_target_is_ranged(target) || controller.knows_target_shoots(target))
		return FALSE
	if(ishuman(target))
		return TRUE
	for(var/obj/item/held in target.held_items)
		if(held.force >= AI_HIT_RUN_WEAPON_FORCE)
			return TRUE
	return FALSE

///Союзники уже обступили цель: отскок открыл бы брешь в кольце
/datum/ai_planning_subtree/melee_hit_and_run/proc/pack_ring_holds(datum/ai_controller/controller, mob/living/target)
	var/ring = 0
	for(var/mob/living/ally as anything in controller.get_nearby_allies(AI_HIT_RUN_MAX_STEPS))
		if(get_dist(ally, target) > 1)
			continue
		ring++
		if(ring >= AI_HIT_RUN_RING_ALLIES)
			return TRUE
	return FALSE

/datum/ai_planning_subtree/melee_hit_and_run/proc/end_backoff(datum/ai_controller/controller)
	controller.blackboard -= list(BB_AI_HIT_RUN_RETURN_AT, BB_AI_HIT_RUN_DISTANCE)
