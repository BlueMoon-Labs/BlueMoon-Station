// Приоритетные директивы ренегата: портированная архитектура BeeStation
// (directive_team, shared/personal, allocate_teams/generate, репутационные потери,
// трекинг через get_track_atom). Адаптации к локальным API отмечены комментариями:
//  - uplink.owner (mind) в Bee -> uplink.resolve_mind() здесь;
//  - uplink.reputation из Bee -> поле и add_reputation() компонента ренегата;
//  - uplink.uplink_log.completed_directive_names -> completed_directive_names аплинка.

/datum/directive_team
	var/list/datum/component/uplink/renegade/uplinks
	var/list/data

/datum/directive_team/New(list/uplinks_input, list/data_input)
	uplinks = islist(uplinks_input) ? uplinks_input : list(uplinks_input)
	data = islist(data_input) ? data_input : list()

/datum/directive_team/Destroy()
	uplinks = null
	data = null
	return ..()

/datum/directive_team/proc/grant_reward(datum/priority_directive/directive, tc_amount, reputation_amount)
	for(var/datum/component/uplink/renegade/uplink in uplinks)
		if(QDELETED(uplink))
			continue
		var/tc_gain = ceil(tc_amount * uplink.directive_tc_multiplier)
		uplink.telecrystals += tc_gain
		if(reputation_amount)
			uplink.add_reputation(reputation_amount)
		uplink.completed_directive_count++
		uplink.completed_directive_names |= directive.objective_explanation
	for(var/datum/component/uplink/renegade/uplink in uplinks)
		if(!QDELETED(uplink))
			send_uplink_message_to(uplink, "[ceil(tc_amount * uplink.directive_tc_multiplier)] CR и [reputation_amount] репутации авторизовано для вашего использования.")

/datum/directive_team/proc/grant_punishment(loss_amount)
	for(var/datum/component/uplink/renegade/uplink in uplinks)
		if(!QDELETED(uplink) && loss_amount)
			uplink.add_reputation(-loss_amount)
	if(loss_amount)
		send_message("Вы провалили прямой приказ командования. Потеряно [loss_amount] репутации в качестве административного наказания.")
	else
		send_message("Вы провалили прямой приказ командования. Ожидайте дальнейших инструкций и продолжайте выполнять прежние задачи.")

/datum/directive_team/proc/send_message(message)
	for(var/datum/component/uplink/renegade/uplink in uplinks)
		if(!QDELETED(uplink))
			send_uplink_message_to(uplink, message)

/datum/directive_special_action
	var/action_name

/datum/directive_special_action/New(action_name_input)
	action_name = action_name_input

/proc/send_uplink_message_to(datum/component/uplink/renegade/uplink, message)
	var/datum/mind/owner_mind = uplink.resolve_mind()
	var/mob/living/holder = owner_mind?.current
	if(!holder || QDELETED(holder))
		return
	// Bee пропускает заблокированный аплинк обычного трейтора; у ренегата аплинк-имплант всегда разблокирован при активации.
	to_chat(holder, span_notice("<b>[uppertext(message)]</b>"))
	playsound(holder, 'sound/machines/twobeep_high.ogg', volume = 50)
	SStgui.update_uis(uplink)

/proc/log_directive(message)
	log_game(message)

/datum/priority_directive
	var/id = 0
	var/name
	var/objective_explanation
	var/details
	var/last_for = 10 MINUTES
	var/end_at
	var/rejected = FALSE
	var/tc_reward
	var/reputation_reward = RENEGADE_REPUTATION_GAIN_PER_DIRECTIVE
	var/reputation_loss = REPUTATION_LOSS_SOLO_DIRECTIVE
	var/can_timeout = TRUE
	var/shared = FALSE
	VAR_PRIVATE/list/datum/directive_team/teams = list()

/// Check if we are allowed to run this directive or not
/datum/priority_directive/proc/can_run(list/uplinks, list/player_minds, force = FALSE)
	SHOULD_NOT_OVERRIDE(TRUE)
	teams.Cut()
	rejected = FALSE
	can_timeout = TRUE
	allocate_teams(uplinks, player_minds, force)
	return !rejected

/// Allocate teams for this directive. Call reject() to reject this directive and
/// add_antagonist_team to add antagonist teams.
/datum/priority_directive/proc/allocate_teams(list/uplinks, list/player_minds, force = FALSE)
	PROTECTED_PROC(TRUE)
	for(var/datum/component/uplink/renegade/uplink in uplinks)
		add_antagonist_team(uplink)

/datum/priority_directive/proc/late_allocate(datum/component/uplink/renegade/uplink)
	RETURN_TYPE(/datum/directive_team)
	return null

/// Return the reward type and amount
/datum/priority_directive/proc/generate(list/teams)
	PROTECTED_PROC(TRUE)
	return rand(2, 4)

/// Get the tracking target of this atom
/datum/priority_directive/proc/get_track_atom(turf/origin, datum/component/uplink/renegade/tracker)
	return null

/// Check if we have finished early. We always complete after a set time period.
/datum/priority_directive/proc/is_completed()
	return FALSE

/datum/priority_directive/proc/is_timed_out()
	SHOULD_NOT_OVERRIDE(TRUE)
	return can_timeout && (world.time > end_at)

/datum/priority_directive/proc/finish()
	SHOULD_CALL_PARENT(TRUE)
	SSdirectives.active_directives -= src
	qdel(src)

/// Activate the directive, requires a list of uplink components
/datum/priority_directive/proc/start(list/uplinks)
	SHOULD_NOT_OVERRIDE(TRUE)
	end_at = world.time + RENEGADE_DIRECTIVE_DURATION
	reputation_reward = rand(25, 30)
	tc_reward = generate(teams)
	for(var/datum/component/uplink/renegade/uplink in uplinks)
		var/datum/mind/owner_mind = uplink.resolve_mind()
		log_directive("Priority directive: [objective_explanation]. Assigned: [owner_mind ? key_name(owner_mind.current) : "Unknown"].")
	mission_update("Новая приоритетная директива передана доступным аплинкам. [objective_explanation]", prefix = "")

/datum/priority_directive/proc/add_antagonist_team(list/uplinks_input, list/data_input = null)
	SHOULD_NOT_OVERRIDE(TRUE)
	RETURN_TYPE(/datum/directive_team)
	var/datum/directive_team/created = new(islist(uplinks_input) ? uplinks_input : list(uplinks_input), islist(data_input) ? data_input : list())
	teams += created
	return created

/datum/priority_directive/proc/reject()
	PROTECTED_PROC(TRUE)
	rejected = TRUE

/// Get any special uplink actions
/datum/priority_directive/proc/get_special_action(datum/component/uplink/renegade/uplink)
	RETURN_TYPE(/datum/directive_special_action)
	return null

/datum/priority_directive/proc/remove_uplink_from_teams(datum/component/uplink/renegade/uplink)
	for(var/datum/directive_team/team in teams)
		team.uplinks -= uplink

/datum/priority_directive/proc/get_team(datum/component/uplink/renegade/uplink)
	SHOULD_NOT_OVERRIDE(TRUE)
	RETURN_TYPE(/datum/directive_team)
	for(var/datum/directive_team/team in teams)
		if(uplink in team.uplinks)
			return team
	return null

/// Perform the special directive action
/datum/priority_directive/proc/perform_special_action(datum/component/uplink/renegade/uplink, mob/living/user)

/datum/priority_directive/proc/get_explanation(datum/component/uplink/renegade/uplink)
	return objective_explanation

/datum/priority_directive/proc/get_details(datum/component/uplink/renegade/uplink)
	return details

/datum/priority_directive/proc/mission_update(message, prefix = "ВАЖНОЕ СООБЩЕНИЕ ПО ЗАДАНИЮ: ")
	PROTECTED_PROC(TRUE)
	for(var/datum/directive_team/team in teams)
		team.send_message("[prefix][uppertext(message)]")
	var/atom/follow_atom = get_track_atom(SSmapping.get_station_center(), null)
	if(follow_atom)
		if(ismob(follow_atom.loc))
			deadchat_broadcast("<span class='deadsay bold'>Директива InteQ: [message]</span>", follow_target = follow_atom)
		else
			deadchat_broadcast("<span class='deadsay bold'>Директива InteQ: [message]</span>", turf_target = get_turf(follow_atom))
	else
		deadchat_broadcast("<span class='deadsay bold'>Директива InteQ: [message]</span>")
	log_directive("Priority directive: [objective_explanation]. Mission Update: [message]")

/datum/priority_directive/proc/grant_victory(datum/directive_team/victor_team)
	log_directive("Priority directive: [objective_explanation]. Directive Completed")
	victor_team?.grant_reward(src, tc_reward, reputation_reward)
	for(var/datum/directive_team/team in teams)
		if(team == victor_team)
			continue
		team.grant_punishment(reputation_loss)

/datum/priority_directive/proc/grant_universal_victory()
	if(is_timed_out())
		grant_timeout_punishment()
		return
	for(var/datum/directive_team/team in teams)
		team.grant_reward(src, tc_reward, reputation_reward)

/datum/priority_directive/proc/confirm_inventory_pickup(datum/weakref/picker_mind_ref)
	var/datum/mind/picker_mind = picker_mind_ref?.resolve()
	if(!picker_mind || QDELETED(src) || !is_completed())
		return
	grant_universal_victory()
	finish()

// Подсистема выдаёт один цикл личных или общих директив по общему расписанию.
SUBSYSTEM_DEF(directives)
	name = "Priority Directives"
	wait = 10 SECONDS
	/// Активные директивы (shared и персональные).
	var/list/datum/priority_directive/active_directives = list()
	/// Время следующего цикла выдачи директив.
	var/next_directive_time
	/// Типы директив (только пути, экземпляры создаются при проверке).
	var/list/directive_types = list()
	/// Время следующего пассивного начисления репутации.
	var/next_passive_reputation_time
	var/first_directive_types = list(
		/datum/priority_directive/steal,
		/datum/priority_directive/item_retrieval,
	)

/datum/controller/subsystem/directives/Initialize()
	next_directive_time = world.time + RENEGADE_FIRST_DIRECTIVE_DELAY
	next_passive_reputation_time = world.time + RENEGADE_PASSIVE_REPUTATION_INTERVAL
	directive_types = subtypesof(/datum/priority_directive)
	directive_types -= /datum/priority_directive
	return ..()

/datum/controller/subsystem/directives/fire(resumed = FALSE)
	if(world.time >= next_passive_reputation_time)
		next_passive_reputation_time = world.time + RENEGADE_PASSIVE_REPUTATION_INTERVAL
		for(var/datum/component/uplink/renegade/uplink in GLOB.uplinks)
			if(QDELETED(uplink))
				continue
			var/datum/mind/owner_mind = uplink.resolve_mind()
			if(owner_mind?.current && owner_mind.current.stat != DEAD && owner_mind.has_antag_datum(/datum/antagonist/renegade))
				uplink.add_reputation(RENEGADE_PASSIVE_REPUTATION_GAIN)
	// Активные директивы: завершение или таймаут.
	for(var/datum/priority_directive/active_directive as anything in active_directives.Copy())
		if(QDELETED(active_directive))
			active_directives -= active_directive
			continue
		if(active_directive.is_completed())
			active_directive.grant_universal_victory()
			active_directive.finish()
		else if(active_directive.is_timed_out())
			var/datum/directive_team/winner = active_directive.get_timeout_winner()
			if(winner)
				active_directive.grant_victory(winner)
			else
				active_directive.grant_timeout_punishment()
			active_directive.finish()
	// Личные директивы проверяем по собственному таймеру аплинка,
	// чтобы общий цикл командных директив не пропускал готовые аплинки.
	check_personal_directives()
	// Время следующего цикла выдачи директив.
	if(world.time < next_directive_time)
		return
	// Все разумы живых людей на станции нужны только при выборе следующего цикла.
	var/list/player_minds = list()
	for(var/datum/mind/player_mind in SSticker.minds)
		if(!ishuman(player_mind.current) || !is_station_level(player_mind.current.z))
			continue
		player_minds += player_mind
	// Для первой директивы каждому ренегату сначала выдаётся личная кража/доставка предмета.
	// Общие директивы допускаются только после этой первой задачи и по истечении личного cooldown.
	var/list/filtered_uplinks = list()
	for(var/datum/component/uplink/renegade/uplink in GLOB.uplinks)
		if(QDELETED(uplink))
			continue
		var/datum/mind/owner_mind = uplink.resolve_mind()
		if(!owner_mind?.current || owner_mind.current.stat == DEAD || !owner_mind.has_antag_datum(/datum/antagonist/renegade))
			continue
		if(!(uplink.directive_flags & DIRECTIVE_FLAG_COMPETITIVE))
			continue
		if(uplink.next_personal_objective_time > world.time)
			continue
		if(!uplink.has_received_first_directive)
			continue
		if(count_active_directives_for_uplink(uplink) >= RENEGADE_MAX_ACTIVE_DIRECTIVES)
			continue
		filtered_uplinks += uplink
	// Проверяем shared-директивы.
	var/list/valid_directives = list()
	for(var/datum/priority_directive/directive_type as anything in directive_types)
		var/datum/priority_directive/instance = new directive_type
		if(!instance.shared)
			qdel(instance)
			continue
		if(!instance.can_run(filtered_uplinks, player_minds))
			qdel(instance)
			continue
		valid_directives += instance
	// 30% шанс персональных директив вместо командных.
	if(!length(valid_directives) || prob(30))
		check_personal_directives(player_minds)
		next_directive_time = world.time + get_random_directive_delay()
		return
	var/datum/priority_directive/selected = pick(valid_directives)
	for(var/datum/priority_directive/instance as anything in valid_directives - selected)
		qdel(instance)
	selected.start(filtered_uplinks)
	for(var/datum/component/uplink/renegade/uplink as anything in filtered_uplinks)
		uplink.next_personal_objective_time = world.time + get_random_directive_delay()
	next_directive_time = world.time + get_random_directive_delay()
	active_directives += selected

/// Победитель по таймауту: по умолчанию никто (наказание всем).
/datum/priority_directive/proc/get_timeout_winner()
	return null

/datum/priority_directive/proc/grant_timeout_punishment()
	for(var/datum/directive_team/team in teams)
		team.grant_punishment(reputation_loss)

/datum/controller/subsystem/directives/proc/get_station_minds()
	var/list/player_minds = list()
	for(var/datum/mind/player_mind in SSticker.minds)
		if(ishuman(player_mind.current) && is_station_level(player_mind.current.z))
			player_minds += player_mind
	return player_minds

/datum/controller/subsystem/directives/proc/give_personal_batch(datum/component/uplink/renegade/uplink, amount)
	if(QDELETED(uplink) || !(uplink.directive_flags & DIRECTIVE_FLAG_PERSONAL))
		return 0
	var/datum/mind/agent = uplink.resolve_mind()
	if(!agent?.current || agent.current.stat == DEAD || !agent.has_antag_datum(/datum/antagonist/renegade))
		return 0
	var/available = min(amount, RENEGADE_MAX_ACTIVE_DIRECTIVES - count_active_directives_for_uplink(uplink))
	if(available <= 0)
		return 0
	var/list/player_minds = get_station_minds()
	var/granted = 0
	while(granted < available && give_personal_objective(player_minds, uplink))
		granted++
	return granted

/// Выдача персональных директив готовым аплинкам.
/datum/controller/subsystem/directives/proc/check_personal_directives(list/player_minds = null)
	for(var/datum/component/uplink/renegade/uplink in GLOB.uplinks)
		if(QDELETED(uplink))
			continue
		if(!(uplink.directive_flags & DIRECTIVE_FLAG_PERSONAL))
			continue
		if(uplink.next_personal_objective_time > world.time)
			continue
		if(count_active_directives_for_uplink(uplink) >= RENEGADE_MAX_ACTIVE_DIRECTIVES)
			continue
		var/datum/mind/owner_mind = uplink.resolve_mind()
		if(!owner_mind?.current || owner_mind.current.stat == DEAD || !owner_mind.has_antag_datum(/datum/antagonist/renegade))
			continue
		if(isnull(player_minds))
			player_minds = get_station_minds()
		give_personal_objective(player_minds, uplink)

/datum/controller/subsystem/directives/proc/give_personal_objective(list/player_minds, datum/component/uplink/renegade/uplink)
	var/list/uplink_list = list(uplink)
	var/list/valid_directives = list()
	for(var/datum/priority_directive/directive_type as anything in directive_types)
		if(!uplink.has_received_first_directive && !(directive_type in first_directive_types))
			continue
		var/datum/priority_directive/instance = new directive_type
		if(instance.shared)
			qdel(instance)
			continue
		if(!instance.can_run(uplink_list, player_minds))
			qdel(instance)
			continue
		valid_directives += instance
	if(!length(valid_directives))
		if(!uplink.has_received_first_directive)
			uplink.next_personal_objective_time = world.time + 1 MINUTES
		else
			uplink.next_personal_objective_time = world.time + get_random_directive_delay()
		return null
	var/datum/priority_directive/selected = pick(valid_directives)
	for(var/datum/priority_directive/instance as anything in valid_directives - selected)
		qdel(instance)
	selected.start(uplink_list)
	active_directives += selected
	uplink.has_received_first_directive = TRUE
	uplink.next_personal_objective_time = world.time + get_random_directive_delay()
	return selected

/// Данные аплинка для TGUI в формате Bee: позиция владельца и цели с трекингом.
/datum/controller/subsystem/directives/proc/get_uplink_data(datum/component/uplink/renegade/uplink)
	var/list/data = list()
	data["time"] = world.time
	var/atom/uplink_owner = uplink.parent
	if(istype(uplink_owner, /obj/item/implant/uplink))
		var/obj/item/implant/uplink/uplink_implant = uplink_owner
		uplink_owner = uplink_implant.imp_in || uplink_owner
	var/turf/uplink_turf = uplink_owner && get_turf(uplink_owner)
	if(istype(uplink_turf))
		data["pos_x"] = uplink_turf?.x
		data["pos_y"] = uplink_turf?.y
		data["pos_z"] = uplink_turf?.z
	// Владелец известен только ренегатам: финальные цели берём из нашего антагониста.
	var/datum/mind/owner_mind = uplink.resolve_mind()
	if(owner_mind?.has_antag_datum(/datum/antagonist/renegade))
		var/list/known_objectives = list()
		var/datum/antagonist/renegade/renegade = owner_mind.has_antag_datum(/datum/antagonist/renegade)
		if(renegade)
			for(var/datum/objective/objective in renegade.objectives)
				known_objectives += list(list(
					"name" = objective.name,
					"tasks" = list(objective.explanation_text),
					"final" = TRUE,
				))
		for(var/datum/priority_directive/active_directive as anything in active_directives)
			if(QDELETED(active_directive) || !active_directive.get_team(uplink))
				continue
			var/atom/track_atom = active_directive.get_track_atom(uplink_turf, uplink)
			var/turf/track_turf = track_atom && get_turf(track_atom)
			var/datum/directive_special_action/special = active_directive.get_special_action(uplink)
			known_objectives += list(list(
				"ref" = REF(active_directive),
				"name" = active_directive.name,
				"tasks" = list(active_directive.get_explanation(uplink)),
				"time" = active_directive.end_at,
				"details" = active_directive.get_details(uplink),
				"reward" = ceil(active_directive.tc_reward * uplink.directive_tc_multiplier),
				"rep_gain" = active_directive.reputation_reward,
				"rep_loss" = active_directive.reputation_loss,
				"track_x" = track_turf?.x,
				"track_y" = track_turf?.y,
				"track_z" = track_turf?.z,
				"action" = special?.action_name,
				"personal" = !active_directive.shared,
			))
		data["objectives"] = known_objectives
	return data

/datum/controller/subsystem/directives/proc/directive_action(datum/component/uplink/renegade/uplink, mob/living/user, directive_ref)
	var/datum/mind/owner_mind = uplink?.resolve_mind()
	if(!owner_mind?.has_antag_datum(/datum/antagonist/renegade) || user?.mind != owner_mind)
		return
	for(var/datum/priority_directive/directive as anything in active_directives)
		if(QDELETED(directive) || REF(directive) != directive_ref || !directive.get_team(uplink))
			continue
		directive.perform_special_action(uplink, user)

/datum/controller/subsystem/directives/proc/queue_directive()
	next_directive_time = world.time + get_random_directive_delay()

/datum/controller/subsystem/directives/proc/get_next_personal_objective_time()
	return world.time + get_random_directive_delay()

/datum/controller/subsystem/directives/proc/get_random_directive_delay()
	return RENEGADE_DIRECTIVE_INTERVAL

/datum/controller/subsystem/directives/proc/count_active_directives_for_uplink(datum/component/uplink/renegade/uplink)
	var/active_count = 0
	for(var/datum/priority_directive/directive as anything in active_directives)
		if(!QDELETED(directive) && directive.get_team(uplink))
			active_count++
	return active_count

/proc/renegade_reputation_tier(value)
	switch(value)
		if(RENEGADE_REPUTATION_MAX to INFINITY)
			return "Легенда"
		if(RENEGADE_REPUTATION_ELITE to RENEGADE_REPUTATION_MAX)
			return "Элита"
		if(RENEGADE_REPUTATION_EXCELLENT to RENEGADE_REPUTATION_ELITE)
			return "Эксперт"
		if(RENEGADE_REPUTATION_GOOD to RENEGADE_REPUTATION_EXCELLENT)
			return "Ветеран"
		if(RENEGADE_REPUTATION_STANDARD to RENEGADE_REPUTATION_GOOD)
			return "Специалист"
		if(RENEGADE_REPUTATION_LOW to RENEGADE_REPUTATION_STANDARD)
			return "Рекрут"
	return "Новичок"

/proc/get_renegade_uplink_for_mind(datum/mind/mind)
	if(!mind)
		return null
	for(var/datum/component/uplink/renegade/uplink in GLOB.uplinks)
		if(QDELETED(uplink))
			continue
		if(uplink.resolve_mind() == mind)
			return uplink
	return null
