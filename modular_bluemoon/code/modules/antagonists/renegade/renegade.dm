// Отдельный антагонист-ренегат: выдаётся только своим рулсетом, обычного трейтора не трогает.

/datum/antagonist/renegade
	name = "Renegade"
	roundend_category = "renegades"
	antagpanel_category = "Renegade"
	ui_name = "AntagInfoRenegade"
	ui_intro = FALSE
	job_rank = ROLE_RENEGADE
	antag_moodlet = /datum/mood_event/focused
	threat = 5
	reminded_times_left = 2
	var/datum/component/uplink/renegade/uplink
	var/list/granted_ability_types = list()
	var/list/datum/action/innate/inteq_renegade_ability/granted_ability_datums = list()
	var/list/granted_abilities_ui = list()
	var/list/pending_ability_choices = list()
	var/list/ability_choice_history = list()
	var/list/ability_unlocks_done = list()
	var/recruited_agents = 0
	var/renegade_nuke_reinforcements_called = FALSE
	var/static/list/ability_types = list(
		/datum/action/innate/inteq_renegade_ability/stealth/apc_shutdown,
		/datum/action/innate/inteq_renegade_ability/stealth/silent_footsteps,
		/datum/action/innate/inteq_renegade_ability/stealth/thermal_vision,
		/datum/action/innate/inteq_renegade_ability/stealth/area_blackout,
		/datum/action/innate/inteq_renegade_ability/stealth/stealth_cocoon,
		/datum/action/innate/inteq_renegade_ability/stealth/warp_recall,
		/datum/action/innate/inteq_renegade_ability/stealth/xray_vision,
		/datum/action/innate/inteq_renegade_ability/stealth/optical_suite,
		/datum/action/innate/inteq_renegade_ability/deception/fake_mindshield,
		/datum/action/innate/inteq_renegade_ability/deception/freedom_pulse,
		/datum/action/innate/inteq_renegade_ability/deception/hidden_storage,
		/datum/action/innate/inteq_renegade_ability/deception/door_access,
		/datum/action/innate/inteq_renegade_ability/deception/internal_radio,
		/datum/action/innate/inteq_renegade_ability/deception/deathrattle_signal,
		/datum/action/innate/inteq_renegade_ability/deception/biomorphed_liver,
		/datum/action/innate/inteq_renegade_ability/deception/biomorphed_lungs,
		/datum/action/innate/inteq_renegade_ability/assault/adrenal_implant,
		/datum/action/innate/inteq_renegade_ability/assault/adrenaline_surge,
		/datum/action/innate/inteq_renegade_ability/assault/reinforced_jump,
		/datum/action/innate/inteq_renegade_ability/assault/combat_stimulant,
		/datum/action/innate/inteq_renegade_ability/assault/mantis_blade,
		/datum/action/innate/inteq_renegade_ability/assault/monowire,
		/datum/action/innate/inteq_renegade_ability/assault/berserker,
		/datum/action/innate/inteq_renegade_ability/assault/ballistic_processor,
	)

/datum/antagonist/renegade/on_gain()
	owner.special_role = job_rank
	forge_renegade_objectives()
	equip_renegade(silent)
	uplink = get_renegade_uplink_for_mind(owner)
	if(uplink && !uplink.has_received_first_directive)
		SSdirectives.give_personal_batch(uplink, rand(1, RENEGADE_MAX_ACTIVE_DIRECTIVES))
	check_ability_unlocks()
	if(SSticker.mode)
		SSticker.mode.traitors += owner
	return ..()

/datum/antagonist/renegade/on_removal()
	if(!silent && owner?.current)
		to_chat(owner.current, span_userdanger("Вы больше не ренегат!"))
	if(SSticker.mode)
		SSticker.mode.traitors -= owner
	if(owner)
		owner.special_role = null
	// Снимаем эффекты и действия до parent: он вызовет remove_innate_effects и удалит датум.
	cleanup_granted_abilities(owner?.current)
	QDEL_LIST(granted_ability_datums)
	var/datum/component/uplink/renegade/old_uplink = uplink
	uplink = null
	if(old_uplink && !QDELETED(old_uplink))
		var/atom/uplink_parent = old_uplink.parent
		if(istype(uplink_parent, /obj/item/implant))
			qdel(uplink_parent)
		else
			qdel(old_uplink)
	return ..()

/// Выдаёт способности PR #4659, чей порог репутации уже достигнут. Вызывается при получении роли и каждом росте репутации.
/datum/antagonist/renegade/proc/check_ability_unlocks()
	if(!owner || !owner.current || !ishuman(owner.current))
		return
	if(!uplink || QDELETED(uplink))
		uplink = get_renegade_uplink_for_mind(owner)
	if(!uplink)
		return
	for(var/threshold in list(300, 600, 900, 1200))
		if(uplink.reputation < threshold)
			continue
		var/unlock_key = "[threshold]"
		if(ability_unlocks_done[unlock_key] || pending_ability_choices[unlock_key])
			continue
		var/list/candidates = list()
		for(var/branch in list("stealth", "deception", "assault"))
			var/list/branch_candidates = get_ability_candidates(branch, threshold)
			if(length(branch_candidates))
				candidates += pick(branch_candidates)
		if(!length(candidates))
			ability_unlocks_done[unlock_key] = TRUE
			continue
		pending_ability_choices[unlock_key] = list("threshold" = threshold, "candidates" = candidates)
		to_chat(owner.current, span_notice("Открыт рынок имплантов: выберите одну способность за порог репутации [threshold] в аплинке."))
		SStgui.update_uis(uplink)
	if(renegade_round_has_final_goal() && uplink.reputation >= RENEGADE_REPUTATION_GOAL)
		grant_final_operation()

/datum/antagonist/renegade/proc/grant_final_operation()
	for(var/datum/objective/objective as anything in objectives)
		if(istype(objective, /datum/objective/renegade/final_operation) && !QDELETED(objective))
			return
	var/list/final_operation_types = list(
		/datum/objective/renegade/final_operation/hijack,
		/datum/objective/renegade/final_operation/nuclear,
	)
	if(owner.current?.onSyndieBase())
		final_operation_types += /datum/objective/renegade/final_operation/reinforcement
	if(GLOB.main_supermatter_engine && !QDELETED(GLOB.main_supermatter_engine))
		final_operation_types += /datum/objective/renegade/final_operation/crystal
	if(length(SSjob.get_living_heads()))
		final_operation_types += /datum/objective/renegade/final_operation/heads
	var/selected_type = pick(final_operation_types)
	var/datum/objective/renegade/final_operation/selected = new selected_type
	selected.owner = owner
	objectives += selected
	// Эвакуация несовместима с захватом шаттла и уничтожением станции.
	if(istype(selected, /datum/objective/renegade/final_operation/hijack) || istype(selected, /datum/objective/renegade/final_operation/nuclear) || istype(selected, /datum/objective/renegade/final_operation/crystal))
		for(var/datum/objective/escape/escape_objective in objectives.Copy())
			objectives -= escape_objective
			qdel(escape_objective)
	selected.prepare_operation()
	to_chat(owner.current, span_boldnotice("Предельная репутация достигнута. Командование InteQ передало финальную операцию: [selected.explanation_text]"))
	owner.announce_objectives()
	SStgui.update_uis(src)
	SStgui.update_uis(uplink)

/datum/antagonist/renegade/hijack_speed()
	if(has_renegade_final_operation(owner, /datum/objective/renegade/final_operation/hijack))
		return 1
	return ..()

/datum/antagonist/renegade/proc/get_ability_candidates(branch, threshold)
	var/list/candidates = list()
	for(var/datum/action/innate/inteq_renegade_ability/ability_type as anything in ability_types)
		if(initial(ability_type.ability_branch) == branch && initial(ability_type.ability_threshold) == threshold)
			candidates += ability_type
	return candidates

/datum/antagonist/renegade/proc/get_ability_branch_label(branch)
	switch(branch)
		if("stealth")
			return "Скрытность"
		if("deception")
			return "Афера"
		if("assault")
			return "Штурм"
	return branch

/datum/antagonist/renegade/proc/grant_ability_stub(ability_type)
	if(!(ability_type in ability_types) || !owner?.current || !iscarbon(owner.current))
		return null
	var/datum/action/innate/inteq_renegade_ability/ability = new ability_type
	granted_ability_datums += ability
	if(ability.ability_kind == "passive")
		ability.owner = owner.current
		ability.apply_passive(owner.current)
	else
		ability.Grant(owner.current)
	return ability

/datum/antagonist/renegade/proc/choose_granted_ability(mob/user, threshold, ability_type_text)
	if(!user || !owner || user.mind != owner || owner.current != user || !iscarbon(user))
		return FALSE
	if(istext(threshold))
		threshold = text2num(threshold)
	if(!isnum(threshold) || !istext(ability_type_text))
		return FALSE
	threshold = round(threshold)
	var/unlock_key = "[threshold]"
	var/list/pending = pending_ability_choices[unlock_key]
	var/list/candidates = pending?["candidates"]
	var/ability_type = text2path(ability_type_text)
	if(!candidates || !uplink || uplink.reputation < threshold || !(ability_type in candidates) || (ability_type in granted_ability_types))
		return FALSE
	var/datum/action/innate/inteq_renegade_ability/ability = grant_ability_stub(ability_type)
	if(!ability)
		return FALSE
	granted_ability_types += ability_type
	granted_abilities_ui += list(list("name" = ability.name, "branch" = ability.ability_branch, "threshold" = threshold, "type" = "[ability_type]"))
	ability_choice_history[unlock_key] = candidates.Copy()
	pending_ability_choices.Remove(unlock_key)
	ability_unlocks_done[unlock_key] = TRUE
	return TRUE

/datum/antagonist/renegade/proc/cancel_granted_ability(mob/user, threshold)
	if(!user || !owner || user.mind != owner || owner.current != user || !iscarbon(user) || !uplink)
		return FALSE
	if(istext(threshold))
		threshold = text2num(threshold)
	if(!isnum(threshold))
		return FALSE
	threshold = round(threshold)
	var/unlock_key = "[threshold]"
	var/list/granted_entry
	for(var/list/entry as anything in granted_abilities_ui)
		if(entry["threshold"] == threshold)
			granted_entry = entry
			break
	if(!granted_entry)
		return FALSE
	var/chosen_type = text2path(granted_entry["type"])
	for(var/datum/action/innate/inteq_renegade_ability/ability as anything in granted_ability_datums.Copy())
		if(ability.type != chosen_type)
			continue
		ability.cleanup_effects(user)
		ability.Remove(user)
		granted_ability_datums -= ability
		qdel(ability)
	granted_ability_types -= chosen_type
	for(var/index in 1 to length(granted_abilities_ui))
		if(granted_abilities_ui[index] == granted_entry)
			granted_abilities_ui.Cut(index, index + 1)
			break
	uplink.add_reputation(-50)
	if(ability_choice_history[unlock_key])
		pending_ability_choices[unlock_key] = list("threshold" = threshold, "candidates" = ability_choice_history[unlock_key])
		ability_unlocks_done -= unlock_key
	return TRUE

/datum/antagonist/renegade/proc/cleanup_granted_abilities(mob/living/carbon/mob_to_clean)
	if(!mob_to_clean)
		return
	for(var/datum/action/innate/inteq_renegade_ability/ability as anything in granted_ability_datums)
		ability.cleanup_effects(mob_to_clean)
		ability.Remove(mob_to_clean)

/datum/antagonist/renegade/Destroy()
	cleanup_granted_abilities(owner?.current)
	QDEL_LIST(granted_ability_datums)
	return ..()

/datum/antagonist/renegade/farewell()
	if(owner && owner.current)
		to_chat(owner.current, span_notice("InteQ отзывает ваши директивы. Удачи."))

/datum/antagonist/renegade/proc/equip_renegade(var/silent = FALSE)
	if(!owner || !owner.current || !ishuman(owner.current))
		return
	var/mob/living/carbon/human/mob = owner.current
	var/obj/item/implant/uplink/renegade/implant = new(mob)
	var/datum/component/uplink/renegade/component = implant.GetComponent(/datum/component/uplink/renegade)
	if(component)
		component.attach_to_mind(owner)
		uplink = component
	implant.implant(mob, null, silent = TRUE)
	if(!silent)
		to_chat(mob, span_boldnotice("Вам имплантирован отдельный аплинк ренегата. Активируйте имплант, чтобы открыть его. Выполняйте приоритетные директивы каждые несколько минут, чтобы зарабатывать репутацию и CR."))
	antag_memory += "Имплантированный аплинк ренегата: [reputation_text()]<br>"

/datum/antagonist/renegade/proc/reputation_text()
	if(!uplink || QDELETED(uplink))
		uplink = get_renegade_uplink_for_mind(owner)
	if(uplink)
		return "[uplink.reputation] ([renegade_reputation_tier(uplink.reputation)])"
	return "неизвестно"

/datum/antagonist/renegade/proc/forge_renegade_objectives()
	for(var/datum/objective/O in objectives)
		qdel(O)
	var/datum/objective/escape/escape_objective = new
	escape_objective.owner = owner
	objectives += escape_objective
	var/datum/objective/gain_reputation/reputation_objective = new
	reputation_objective.owner = owner
	objectives += reputation_objective
	var/datum/objective/renegade/complete_contracts/contracts_objective = new
	contracts_objective.owner = owner
	objectives += contracts_objective
	var/datum/objective/renegade/recruit_agent/recruit_objective = new
	recruit_objective.owner = owner
	objectives += recruit_objective

/datum/antagonist/renegade/greet()
	if(!owner.current)
		return
	owner.current.playsound_local(get_turf(owner.current), 'modular_bluemoon/sound/ambience/antag/renegade_intro.ogg', 100, FALSE, pressure_affected = FALSE)
	to_chat(owner.current, "<B><font size=3 color=yellow>Вы — ренегат.</font></B>")
	to_chat(owner.current, span_notice("InteQ назначает вас исполнять приоритетные директивы. Открывайте аплинк через имплант и следите за вкладкой директив."))
	owner.announce_objectives()

/datum/antagonist/renegade/apply_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/mob = mob_override || owner.current
	if(!mob)
		return
	// Антага могли выдать разуму без человеческого тела (админская выдача призраку):
	// тогда equip_renegade в on_gain молча вышел. Довыдаём имплант на первом живом теле.
	if(!uplink || QDELETED(uplink))
		uplink = get_renegade_uplink_for_mind(owner)
	if(!uplink && ishuman(mob))
		equip_renegade(silent)
		if(uplink && !uplink.has_received_first_directive)
			SSdirectives.give_personal_batch(uplink, rand(1, RENEGADE_MAX_ACTIVE_DIRECTIVES))
	var/datum/atom_hud/antag/traitorhud = GLOB.huds[ANTAG_HUD_TRAITOR]
	if(traitorhud)
		traitorhud.join_hud(mob)
	set_antag_hud(mob, "traitor")
	handle_clown_mutation(mob, "Тренировки позволили вам отринуть клоунскую натуру, теперь вы можете использовать оружие без риска.", TRUE)
	// Пассивные способности включаются постоянно, активные возвращаются на панель нового тела.
	for(var/datum/action/innate/inteq_renegade_ability/ability as anything in granted_ability_datums)
		if(ability.ability_kind == "passive")
			ability.owner = mob
			ability.apply_passive(mob)
		else
			ability.Grant(mob)

/datum/antagonist/renegade/remove_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/mob = mob_override || owner?.current
	if(!mob)
		return
	var/datum/atom_hud/antag/traitorhud = GLOB.huds[ANTAG_HUD_TRAITOR]
	if(traitorhud)
		traitorhud.leave_hud(mob)
	set_antag_hud(mob, null)
	handle_clown_mutation(mob, null, FALSE)
	// Снимаем постоянные эффекты с уходящего тела и освобождаем baseline инфракрасного зрения.
	for(var/datum/action/innate/inteq_renegade_ability/ability as anything in granted_ability_datums)
		ability.cleanup_effects(mob)
		ability.Remove(mob)
	var/datum/component/uplink/renegade/active_uplink = uplink
	if(!active_uplink || QDELETED(active_uplink))
		active_uplink = get_renegade_uplink_for_mind(owner)
	if(active_uplink && !QDELETED(active_uplink))
		active_uplink.clear_see_infrared_baseline(mob)

/datum/antagonist/renegade/ui_static_data(mob/user)
	var/list/data = list()
	data["theme"] = "inteq"
	data["intro"] = "Вы — оперативник InteQ Renegade. Выполняйте контракты, набирайте репутацию и доведите операцию до финала."
	data["allies"] = "Другие ренегаты InteQ не являются вашими автоматическими союзниками: у каждого собственные контракты и интересы."
	data["goal"] = renegade_round_has_final_goal() ? "Достигните [RENEGADE_REPUTATION_GOAL] репутации и выполните финальную операцию InteQ." : "Достигните [RENEGADE_REPUTATION_MAX_MEDIUM] репутации InteQ. Финальная операция в этом режиме недоступна."
	data["phrases"] = "Кодовые фразы InteQ выдаются через защищённый канал."
	data["responses"] = "Кодовые ответы InteQ выдаются через защищённый канал."
	data["reputation_goal"] = renegade_get_reputation_cap()
	return data

/datum/antagonist/renegade/ui_data(mob/user)
	var/list/data = list()
	data["objectives"] = get_objectives()
	if(!uplink || QDELETED(uplink))
		uplink = get_renegade_uplink_for_mind(owner)
	data["has_uplink"] = !!uplink
	if(uplink)
		data["reputation"] = uplink.reputation
		data["reputation_name"] = renegade_reputation_tier(uplink.reputation)
		data["completed_directive_count"] = uplink.completed_directive_count
		data["uplink_intro"] = "У вас есть отдельный имплантированный аплинк ренегата с репутацией [uplink.reputation]."
	return data

// Финальная цель: набрать репутацию директив.
/datum/objective/gain_reputation
	name = "gain_reputation"
	explanation_text = "Наберите 1500 репутации InteQ."

/datum/objective/gain_reputation/New(var/text)
	..()
	update_explanation_text()

/datum/objective/gain_reputation/update_explanation_text()
	explanation_text = "Наберите [renegade_get_reputation_cap()] репутации InteQ."

/datum/objective/gain_reputation/check_completion()
	var/list/datum/mind/owners = get_owners()
	if(!length(owners))
		return FALSE
	for(var/datum/mind/M in owners)
		var/datum/component/uplink/renegade/uplink = get_renegade_uplink_for_mind(M)
		if(!uplink || uplink.reputation < renegade_get_reputation_cap())
			return FALSE
	return TRUE

/datum/objective/renegade/complete_contracts
	name = "complete_contracts"
	explanation_text = "Выполните назначенное число контрактов InteQ."

/datum/objective/renegade/complete_contracts/New()
	target_amount = rand(5, 15)
	. = ..()
	update_explanation_text()

/datum/objective/renegade/complete_contracts/update_explanation_text()
	explanation_text = "Выполните [target_amount] контрактов InteQ."

/datum/objective/renegade/complete_contracts/check_completion()
	var/datum/component/uplink/renegade/agent_uplink = get_renegade_uplink_for_mind(owner)
	return agent_uplink && agent_uplink.completed_directive_count >= target_amount

/datum/objective/renegade/recruit_agent
	name = "recruit_agent"
	target_amount = 1
	explanation_text = "Завербуйте одного члена экипажа в InteQ."

/datum/objective/renegade/recruit_agent/check_completion()
	var/datum/antagonist/renegade/agent = owner?.has_antag_datum(/datum/antagonist/renegade)
	return agent && agent.recruited_agents >= target_amount

/datum/objective/renegade/final_operation
	name = "renegade_final_operation"
	martyr_compatible = TRUE

/datum/objective/renegade/final_operation/proc/prepare_operation()
	return

/datum/objective/renegade/final_operation/hijack
	name = "renegade_final_hijack"
	explanation_text = "ФИНАЛЬНАЯ ОПЕРАЦИЯ: захватите аварийный шаттл."

/datum/objective/renegade/final_operation/hijack/check_completion()
	if(SSshuttle.emergency.mode != SHUTTLE_ENDGAME)
		return FALSE
	var/list/datum/mind/owners = get_owners()
	if(!length(owners))
		return FALSE
	for(var/datum/mind/owner_mind as anything in owners)
		if(!considered_alive(owner_mind) || !SSshuttle.emergency.shuttle_areas[get_area(owner_mind.current)])
			return FALSE
	return SSshuttle.emergency.is_hijacked()

/datum/objective/renegade/final_operation/nuclear
	name = "renegade_final_nuclear"
	explanation_text = "ФИНАЛЬНАЯ ОПЕРАЦИЯ: уничтожьте станцию ядерным зарядом."

/datum/objective/renegade/final_operation/nuclear/check_completion()
	return SSticker?.mode?.station_was_nuked

/datum/objective/renegade/final_operation/nuclear/prepare_operation()
	for(var/obj/machinery/nuclearbomb/selfdestruct/bomb in GLOB.nuke_list)
		if(!is_station_level(bomb.z))
			continue
		if(bomb.r_code == initial(bomb.r_code))
			bomb.r_code = random_nukecode()
		to_chat(owner.current, span_boldnotice("Код авторизации станционной боеголовки: [bomb.r_code]. Добудьте диск ядерной аутентификации."))
		var/obj/item/paper/code_paper = new(get_turf(owner.current))
		code_paper.add_raw_text("Код авторизации боеголовки InteQ: [bomb.r_code].")
		owner.current.put_in_hands(code_paper)
		return
	message_admins("Ренегату [key_name_admin(owner.current)] выдан ядерный финал, но станционная боеголовка не найдена.")

/datum/objective/renegade/final_operation/reinforcement
	name = "renegade_final_reinforcement"
	explanation_text = "ФИНАЛЬНАЯ ОПЕРАЦИЯ: вызовите ядерных оперативников InteQ с базы."

/datum/objective/renegade/final_operation/reinforcement/prepare_operation()
	var/obj/item/antag_spawner/nuke_ops/renegade/beacon = new(get_turf(owner.current))
	owner.current.put_in_hands(beacon)

/datum/objective/renegade/final_operation/reinforcement/check_completion()
	var/datum/antagonist/renegade/agent = owner?.has_antag_datum(/datum/antagonist/renegade)
	return agent?.renegade_nuke_reinforcements_called

/datum/objective/renegade/final_operation/crystal
	name = "renegade_final_crystal"
	explanation_text = "ФИНАЛЬНАЯ ОПЕРАЦИЯ: вызовите деламинацию СМ особым кристаллом InteQ."
	var/cascade_started = FALSE

/datum/objective/renegade/final_operation/crystal/prepare_operation()
	var/obj/item/destabilizing_crystal/crystal = new(get_turf(owner.current), src)
	owner.current.put_in_hands(crystal)

/datum/objective/renegade/final_operation/crystal/check_completion()
	return cascade_started

/datum/objective/renegade/final_operation/heads
	name = "renegade_final_heads"
	explanation_text = "ФИНАЛЬНАЯ ОПЕРАЦИЯ: убейте всех глав отделов и отрубите им головы."
	var/list/target_mind_refs = list()
	var/list/target_body_refs = list()
	var/list/severed_head_refs = list()

/datum/objective/renegade/final_operation/heads/prepare_operation()
	var/list/target_names = list()
	for(var/datum/mind/head_mind as anything in SSjob.get_living_heads())
		var/mob/living/carbon/human/head_body = head_mind.current
		if(head_mind == owner || !ishuman(head_body))
			continue
		var/key = REF(head_mind)
		target_mind_refs[key] = WEAKREF(head_mind)
		target_body_refs[key] = WEAKREF(head_body)
		RegisterSignal(head_body, COMSIG_CARBON_POST_REMOVE_LIMB, PROC_REF(on_head_removed))
		target_names += "[head_body.real_name] ([head_mind.assigned_role])"
	explanation_text = "ФИНАЛЬНАЯ ОПЕРАЦИЯ: убейте всех перечисленных глав отделов, отрубите им головы и сохраните головы у себя: [jointext(target_names, "; ")]."

/datum/objective/renegade/final_operation/heads/proc/on_head_removed(mob/living/carbon/source, obj/item/bodypart/removed_limb, special, dismembered)
	SIGNAL_HANDLER
	if(removed_limb.body_zone != BODY_ZONE_HEAD)
		return
	for(var/key in target_body_refs)
		var/datum/weakref/body_ref = target_body_refs[key]
		if(body_ref.resolve() == source)
			severed_head_refs[key] = WEAKREF(removed_limb)

/datum/objective/renegade/final_operation/heads/check_completion()
	if(!length(target_mind_refs))
		return FALSE
	for(var/key in target_mind_refs)
		var/datum/weakref/mind_ref = target_mind_refs[key]
		var/datum/weakref/body_ref = target_body_refs[key]
		var/datum/weakref/head_ref = severed_head_refs[key]
		var/datum/mind/target_mind = mind_ref.resolve()
		var/mob/living/carbon/human/target_body = body_ref.resolve()
		var/obj/item/bodypart/head/severed_head = head_ref?.resolve()
		if(!target_body || target_body.stat != DEAD || target_body.get_bodypart(BODY_ZONE_HEAD) || !severed_head || severed_head.owner || !owner?.current?.contains_atom(severed_head))
			return FALSE
		if(target_mind?.current && target_mind.current.stat != DEAD)
			return FALSE
	return TRUE

/datum/objective/renegade/final_operation/heads/Destroy()
	for(var/key in target_body_refs)
		var/datum/weakref/body_ref = target_body_refs[key]
		var/mob/target_body = body_ref.resolve()
		if(target_body)
			UnregisterSignal(target_body, COMSIG_CARBON_POST_REMOVE_LIMB)
	target_mind_refs.Cut()
	target_body_refs.Cut()
	severed_head_refs.Cut()
	return ..()

/proc/has_renegade_final_operation(datum/mind/agent_mind, operation_type)
	var/datum/antagonist/renegade/agent = agent_mind?.has_antag_datum(/datum/antagonist/renegade)
	if(!agent)
		return FALSE
	for(var/datum/objective/objective as anything in agent.objectives)
		if(istype(objective, operation_type))
			return TRUE
	return FALSE

// Потолок репутации: в Dynamic Medium ренегат не выходит за 1000 и не получает финальную операцию.
/proc/renegade_get_reputation_cap()
	return GLOB.round_type == ROUNDTYPE_DYNAMIC_MEDIUM ? RENEGADE_REPUTATION_MAX_MEDIUM : RENEGADE_REPUTATION_MAX

/proc/renegade_round_has_final_goal()
	return GLOB.round_type != ROUNDTYPE_DYNAMIC_MEDIUM

// Roundstart-рулсет Dynamic для ренегатов: отдельный от трейторов.
/datum/dynamic_ruleset/roundstart/renegade
	name = "Renegades"
	persistent = TRUE
	antag_flag = ROLE_RENEGADE
	antag_datum = /datum/antagonist/renegade
	minimum_required_age = 0
	protected_roles = list("Vanguard Operative", "NanoTrasen Representative", "Internal Affairs Agent", "Security Officer", "Blueshield", "Peacekeeper", "Brig Physician", "Warden", "Detective", "Head of Security", "Bridge Officer", "Captain", "Head of Personnel", "Quartermaster", "Chief Engineer", "Chief Medical Officer", "Research Director")
	restricted_roles = list("AI", "Cyborg", "Positronic Brain")
	required_candidates = 1
	weight = 6
	cost = 8
	scaling_cost = 9
	intensity = 15
	required_round_type = list(ROUNDTYPE_DYNAMIC_HARD, ROUNDTYPE_DYNAMIC_MEDIUM)
	requirements = list(101, 10, 10, 10, 10, 10, 10, 10, 10, 10)
	antag_cap = list("denominator" = 40)

/datum/dynamic_ruleset/roundstart/renegade/pre_execute(population)
	. = ..()
	if(candidates.len <= 0)
		message_admins("Рулсет [name] не был активирован по причине отсутствия кандидатов.")
		return FALSE
	var/num_renegades = get_antag_cap(population) * (scaled_times + 1)
	for (var/i = 1 to num_renegades)
		var/mob/M = pick_n_take(candidates)
		if(!M?.mind)
			continue
		assigned += M.mind
		M.mind.special_role = ROLE_RENEGADE
		M.mind.restricted_roles = restricted_roles
	return TRUE
