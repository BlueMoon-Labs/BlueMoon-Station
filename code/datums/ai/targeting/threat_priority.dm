// Приоритет целей по опасности: кто сейчас бьёт моба или его стаю, кто
// вооружён, кто уносит или лечит выведенного из строя, кого стая уже держит.
// Флаги собираются перед скорингом одним проходом по кандидатам из того, что
// контроллер и соседи по стае уже помнят (обиды, попадания, цели), рук, pulling
// и пристёгнутых - без обзора и трасс.

///Чем можно поднять лежачего: медик с этим рядом с жертвой - спасатель
GLOBAL_LIST_INIT(ai_rescue_tools, typecacheof(list(
	/obj/item/hypospray/mkii,
	/obj/item/reagent_containers/hypospray,
	/obj/item/reagent_containers/medspray,
	/obj/item/reagent_containers/pill,
	/obj/item/reagent_containers/syringe,
	/obj/item/shockpaddles,
	/obj/item/stack/medical,
)))

/datum/ai_controller
	///Выбирать цель с учётом опасности кандидатов
	var/threat_priority = TRUE
	///Не наваливаться всей стаей на одного, когда рядом есть другие цели
	var/pack_spreads_targets = TRUE

//боссы и сценарные профили выбирают цели по своим правилам
/datum/ai_controller/hostile_adapter/boss
	threat_priority = FALSE

/datum/ai_controller/hostile_adapter/bee
	threat_priority = FALSE

/datum/ai_controller/hostile_adapter/curseblob
	threat_priority = FALSE

/datum/ai_controller/hostile_adapter/floor_cluwne
	threat_priority = FALSE

/datum/ai_controller/hostile_adapter/decoy_escape
	threat_priority = FALSE

/datum/ai_controller/hostile_adapter/mecha_pilot
	threat_priority = FALSE

//легаси-охота змеи: видимая мышь важнее любого обидчика
/datum/ai_controller/hostile_adapter/melee_chaser/snake
	threat_priority = FALSE

/datum/ai_controller/proc/wants_threat_priority()
	return threat_priority && !ismegafauna(pawn)

///Что знает стая рядом: обидчики союзников за окно активной угрозы (в ally_threats:
///обидчик -> TRUE) и чьи цели они уже держат (в held_by: цель -> число охотников).
///Охотник из окружения не пишется: его считает координатор цели.
/datum/ai_controller/proc/collect_pack_reads(list/ally_threats, list/held_by)
	var/mob/living/living_pawn = pawn
	if(!isliving(living_pawn))
		return
	var/allies_read = 0
	var/allies_seen = 0
	for(var/mob/living/ally as anything in SSspatial_grid.orthogonal_range_search(living_pawn, SPATIAL_GRID_CONTENTS_TYPE_AI_TARGETS, AI_THREAT_ALLY_ASSIST_RANGE))
		if(ally == living_pawn || QDELETED(ally) || QDELETED(ally.ai_controller))
			continue
		if(get_dist(living_pawn, ally) > AI_THREAT_ALLY_ASSIST_RANGE || !living_pawn.faction_check_mob(ally))
			continue
		var/datum/ai_controller/ally_controller = ally.ai_controller
		var/atom/ally_target = ally_controller.blackboard[BB_AI_CURRENT_TARGET]
		if(held_by && ally_target && ally_controller.pack_focus?.target != ally_target)
			held_by[ally_target] += 1
		var/list/ally_grudges = ally_controller.blackboard[BB_AI_GRUDGE_LIST]
		if(allies_read < AI_THREAT_ALLY_SCAN_MAX && length(ally_grudges))
			allies_read++
			for(var/atom/movable/foe as anything in ally_grudges)
				if(world.time - ally_grudges[foe] <= AI_THREAT_ACTIVE_WINDOW)
					ally_threats[foe] = TRUE
		if(++allies_seen >= AI_THREAT_ALLY_EXAMINE_MAX)
			break

///Сколько других охотников окружают кандидата через координатор стаи
/proc/ai_pack_focus_holders(atom/candidate, datum/ai_controller/except)
	. = 0
	var/datum/ai_pack_focus/focus = GLOB.ai_pack_focuses[candidate]
	if(QDELETED(focus))
		return
	for(var/datum/ai_controller/member as anything in focus.members)
		if(member != except && !QDELETED(member) && member.pack_focus == focus)
			.++

///Бил или стрелял ли кандидат по мобу за окно активной угрозы
/datum/ai_controller/proc/is_active_threat(atom/candidate)
	var/list/grudges = blackboard[BB_AI_GRUDGE_LIST]
	var/grudge_time = grudges?[candidate]
	if(grudge_time && world.time - grudge_time <= AI_THREAT_ACTIVE_WINDOW)
		return TRUE
	if(!length(threat_pass_flag_memory))
		return FALSE
	var/list/shot = get_threat_memory_entry(candidate)
	return shot && world.time - shot[2] <= AI_THREAT_ACTIVE_WINDOW

/proc/ai_mob_is_down(mob/living/victim)
	return victim.stat != CONSCIOUS || !(victim.mobility_flags & MOBILITY_STAND)

///Кого стоит спасать: выведенный из строя или мёртвый человек или моб с разумом.
///Туша зверя на крюке у повара - не спасение.
/proc/ai_mob_is_rescuable(mob/living/victim)
	return ai_mob_is_down(victim) && (ishuman(victim) || victim.mind)

///Уносят ли эту лежачую цель прямо сейчас: тащат, несут на себе или катят на каталке
/proc/ai_target_being_rescued(atom/target)
	var/mob/living/victim = target
	if(!isliving(victim) || !ai_mob_is_down(victim))
		return FALSE
	return !!(victim.pulledby || ismob(victim.buckled) || victim.buckled?.pulledby)

///Флаги опасности кандидатов на один проход скоринга: кандидат -> AI_THREAT_FLAG_*.
///null - учёт выключен у скорера или контроллера.
/datum/target_scorer/proc/collect_threat_flags(datum/ai_controller/controller, list/candidates, atom/current_target)
	if(!threat_priority || !controller.wants_threat_priority())
		return null
	var/mob/living/pawn = controller.pawn
	if(!isliving(pawn))
		return null
	var/list/ally_threats = list()
	var/list/held_by = (controller.pack_spreads_targets && length(candidates) > 1) ? list() : null
	controller.collect_pack_reads(ally_threats, held_by)

	//свежие жертвы самого моба: возле них медик с аптечкой - спасатель
	var/list/victims
	if(isliving(current_target) && ai_mob_is_rescuable(current_target))
		victims = list(current_target)
	var/last_exchange = controller.blackboard[BB_AI_LAST_EXCHANGE_AT]
	if(!isnull(last_exchange) && world.time - last_exchange <= AI_THREAT_ACTIVE_WINDOW)
		var/datum/weakref/bitten_ref = controller.blackboard[BB_AI_TARGET_HEALTH_REF]
		var/mob/living/bitten = bitten_ref?.resolve()
		if(isliving(bitten) && bitten != current_target && ai_mob_is_rescuable(bitten))
			LAZYADD(victims, bitten)

	var/knows_shooters = length(controller.threat_pass_flag_memory)
	var/list/threat_flags = list()
	var/list/down_candidates
	var/list/rescued
	var/danger_standing = FALSE
	var/active_standing = FALSE
	for(var/atom/candidate as anything in candidates)
		var/flags = NONE
		if(controller.is_active_threat(candidate))
			flags |= AI_THREAT_FLAG_ACTIVE
		else if(ally_threats[candidate])
			flags |= AI_THREAT_FLAG_ALLY_ATTACKER
		//пушка в руках или память о том, что он по нам стрелял (кобура, мех, турель)
		if(ai_target_is_ranged(candidate) || (knows_shooters && controller.knows_target_shoots(candidate)))
			flags |= AI_THREAT_FLAG_ARMED
		if(isliving(candidate))
			var/mob/living/living_candidate = candidate
			if(living_candidate.stat != CONSCIOUS)
				//из крита никто не стреляет и никого не уносит
				flags = AI_THREAT_FLAG_DOWN | AI_THREAT_FLAG_HELPLESS
			else if(!(living_candidate.mobility_flags & MOBILITY_STAND))
				flags |= AI_THREAT_FLAG_DOWN
			else
				var/mob/living/saved = find_rescued_victim(pawn, living_candidate, victims)
				if(saved)
					flags |= AI_THREAT_FLAG_RESCUER
					LAZYSET(rescued, saved, TRUE)
		//беспомощного не делят: его судьбу решает CONTESTED
		if(held_by && !(flags & AI_THREAT_FLAG_HELPLESS) && held_by[candidate] + ai_pack_focus_holders(candidate, controller) >= AI_THREAT_CROWD_HOLDERS)
			flags |= AI_THREAT_FLAG_CROWDED
		if(flags & AI_THREAT_FLAG_DOWN)
			LAZYADD(down_candidates, candidate)
		else if(flags & AI_THREAT_FLAG_ACTIVE)
			active_standing = TRUE
			danger_standing = TRUE
		else if(flags & AI_THREAT_FLAG_ARMED)
			danger_standing = TRUE
		if(flags)
			threat_flags[candidate] = flags

	for(var/atom/down_candidate as anything in down_candidates)
		if(active_standing || rescued?[down_candidate])
			threat_flags[down_candidate] |= AI_THREAT_FLAG_GUARDED | AI_THREAT_FLAG_CONTESTED
		else if(danger_standing)
			threat_flags[down_candidate] |= AI_THREAT_FLAG_GUARDED
	return threat_flags

///Подходит ли тело как спасаемое от этого моба: свой враг, выведен из строя
/proc/ai_rescue_subject(mob/living/pawn, mob/living/body)
	return isliving(body) && body != pawn && ai_mob_is_rescuable(body) && !pawn.faction_check_mob(body)

///Кого из выведенных из строя кандидат уносит или лечит; null - никого
/datum/target_scorer/proc/find_rescued_victim(mob/living/pawn, mob/living/rescuer, list/victims)
	var/atom/movable/hauled = rescuer.pulling
	if(ai_rescue_subject(pawn, hauled))
		return hauled
	//каталка, кресло или кровать с пристёгнутым
	for(var/mob/living/strapped as anything in hauled?.buckled_mobs)
		if(ai_rescue_subject(pawn, strapped))
			return strapped
	//на плечах или на руках
	for(var/mob/living/carried as anything in rescuer.buckled_mobs)
		if(ai_rescue_subject(pawn, carried))
			return carried
	for(var/mob/living/victim as anything in victims)
		if(get_dist(rescuer, victim) > 1)
			continue
		for(var/obj/item/held as anything in rescuer.held_items)
			if(held && GLOB.ai_rescue_tools[held.type])
				return victim
	return null

///Поправка счёта за опасность кандидата
/datum/target_scorer/proc/threat_score(threat)
	. = 0
	if(threat & AI_THREAT_FLAG_ACTIVE)
		. += TARGET_SCORE_ACTIVE_THREAT_BONUS
	else if(threat & AI_THREAT_FLAG_ALLY_ATTACKER)
		. += TARGET_SCORE_ALLY_ATTACKER_BONUS
	if(threat & AI_THREAT_FLAG_ARMED)
		. += TARGET_SCORE_ARMED_BONUS
	if(threat & AI_THREAT_FLAG_RESCUER)
		. += TARGET_SCORE_RESCUER_BONUS
	if((threat & (AI_THREAT_FLAG_HELPLESS | AI_THREAT_FLAG_CONTESTED)) == (AI_THREAT_FLAG_HELPLESS | AI_THREAT_FLAG_CONTESTED))
		. -= TARGET_SCORE_CONTESTED_HELPLESS_PENALTY
	if(threat & AI_THREAT_FLAG_CROWDED)
		. -= TARGET_SCORE_CROWDED_PENALTY
