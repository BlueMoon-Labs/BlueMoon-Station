/datum/traitor_reputation_contract
	var/contract_id
	var/title
	var/description
	var/location = "Станция"
	var/reward_tc = 0
	var/reputation_reward = 0
	var/required_item
	var/completed = FALSE
	var/contract_type = "item_retrieval"
	var/datum/weakref/target_ref
	var/target_name
	var/target_species
	var/target_role
	var/datum/weakref/required_item_ref
	var/required_item_name
	var/required_item_owner_name
	var/datum/weakref/required_owner_ref
	var/theft_completed = FALSE
	var/quality_grade = "Стандарт"
	var/required_zone
	var/required_damage_type
	var/required_damage = 0

/datum/traitor_reputation_contract/proc/Initialize(contract_id_input, title_input, description_input, required_item_input, reward_tc_input, reputation_reward_input)
	contract_id = contract_id_input
	title = title_input
	description = description_input
	required_item = required_item_input
	reward_tc = reward_tc_input
	reputation_reward = reputation_reward_input
	return src

GLOBAL_LIST_INIT(traitor_reputation_event_occurrences, list())
GLOBAL_VAR_INIT(traitor_reputation_event_round, 0)

/datum/traitor_reputation_system
	var/static/author = "motespeck"
	var/datum/weakref/owner_ref
	var/reputation = 0
	var/earned_tc = 0
	var/spent_tc = 0
	var/completed_goals = 0
	var/quality_score = 0
	var/quality_contracts = 0
	var/threat_level = "neutral"
	var/passive_reputation_timer
	var/next_reroll = 0
	var/next_comms_perk = 0
	var/next_recruit_perk = 0
	var/next_alert_perk = 0
	var/next_evac_perk = 0
	var/list/active_contracts = list()
	var/list/contract_pool = list()
	var/static/list/reputation_tiers = list(
		list("threshold" = 150, "bonus_tc" = 4, "threat_level" = "caution", "label" = "Повышенная настороженность"),
		list("threshold" = 300, "bonus_tc" = 6, "threat_level" = "warning", "label" = "Подозрение подтверждено"),
		list("threshold" = 600, "bonus_tc" = 10, "threat_level" = "high_alert", "label" = "Активная охота"),
		list("threshold" = 1000, "bonus_tc" = 13, "threat_level" = "critical", "label" = "Критическая угроза"),
	)
	var/static/list/contract_templates = list(
		list("title" = "Кодовый квантовый ключ", "description" = "Достаньте рабочий мультитул из инженерной сети и передайте через аплинк.", "item" = /obj/item/multitool, "tc" = 3, "rep" = 55),
		list("title" = "Промышленные следы", "description" = "Извлеките пласталь из защищённого хранилища станции.", "item" = /obj/item/stack/sheet/plasteel, "tc" = 5, "rep" = 85),
		list("title" = "Архивовая распечатка ядра", "description" = "Перехватите диск ядерной аутентификации. Контроль станции не должен узнать о передаче.", "item" = /obj/item/disk/nuclear, "tc" = 8, "rep" = 140),
	)

/datum/traitor_reputation_system/New(datum/antagonist/traitor/owner_input)
	. = ..()
	if(GLOB.traitor_reputation_event_round != SSticker.round_start_time)
		GLOB.traitor_reputation_event_round = SSticker.round_start_time
		GLOB.traitor_reputation_event_occurrences.Cut()
	if(owner_input)
		owner_ref = WEAKREF(owner_input)
		generate_contract_set()
		generate_action_contract_pool()
	schedule_passive_reputation()

/datum/traitor_reputation_system/Destroy()
	if(passive_reputation_timer)
		deltimer(passive_reputation_timer)
		passive_reputation_timer = null
	active_contracts.Cut()
	owner_ref = null
	return ..()

/datum/traitor_reputation_system/proc/schedule_passive_reputation()
	if(passive_reputation_timer)
		deltimer(passive_reputation_timer)
	passive_reputation_timer = addtimer(CALLBACK(src, PROC_REF(passive_reputation_tick)), TRAITOR_REPUTATION_PASSIVE_INTERVAL, TIMER_STOPPABLE)

/datum/traitor_reputation_system/proc/passive_reputation_tick()
	passive_reputation_timer = null
	if(!owner_ref?.resolve())
		return
	add_reputation(TRAITOR_REPUTATION_PASSIVE_GAIN)
	schedule_passive_reputation()

/datum/traitor_reputation_system/proc/get_owner()
	var/datum/antagonist/traitor/owner = owner_ref?.resolve()
	return owner

/datum/traitor_reputation_system/proc/get_current_tier()
	var/list/current_tier
	for(var/list/tier as anything in reputation_tiers)
		if(reputation >= tier["threshold"])
			current_tier = tier
		else
			break
	return current_tier

/datum/traitor_reputation_system/proc/get_next_tier()
	for(var/list/tier as anything in reputation_tiers)
		if(reputation < tier["threshold"])
			return tier
	return null

/datum/traitor_reputation_system/proc/add_reputation(amount)
	if(amount < 0)
		CRASH("Reputation gain must be non-negative.")
	var/old_reputation = reputation
	reputation += amount
	update_threat_level()
	for(var/list/tier as anything in reputation_tiers)
		var/threshold = tier["threshold"]
		if(old_reputation >= threshold || reputation < threshold)
			continue
		var/datum/antagonist/traitor/owner = get_owner()
		if(owner?.uplink)
			owner.uplink.telecrystals += tier["bonus_tc"]
			earned_tc += tier["bonus_tc"]
			owner.uplink.uplink_catalog_seed = rand(1, 999999)
			SStgui.update_uis(owner.uplink)
		minor_announce("Уровень активности вражеского агента повышен до «[tier["label"]]».", "Центральное командование", TRUE)
	return reputation

/datum/traitor_reputation_system/proc/update_threat_level()
	var/list/current_tier = get_current_tier()
	threat_level = current_tier ? current_tier["threat_level"] : "neutral"
	return threat_level

/datum/traitor_reputation_system/proc/has_perk(perk_name)
	switch(perk_name)
		if("agent_chat")
			return reputation >= 150
		if("comms_blackout", "crew_recruit")
			return reputation >= 300
		if("false_alert")
			return reputation >= 600
		if("evac_priority")
			return reputation >= 1000
	return FALSE

/datum/traitor_reputation_system/proc/send_agent_chat(mob/living/user, message)
	if(!has_perk("agent_chat"))
		return FALSE
	if(!istext(message))
		return FALSE
	message = trim(sanitize(copytext_char(message, 1, 201)))
	if(!length(message))
		return FALSE
	var/datum/antagonist/traitor/owner = get_owner()
	var/sender_name = owner?.owner?.name || "Агент"
	for(var/datum/mind/mind as anything in SSticker.mode.traitors)
		var/datum/antagonist/traitor/traitor_datum = mind?.has_antag_datum(/datum/antagonist/traitor)
		if(traitor_datum?.reputation_system)
			to_chat(mind.current, span_notice("[sender_name] по защищённому каналу: [message]"))
	return TRUE

/datum/traitor_reputation_system/proc/activate_comms_blackout(mob/living/user)
	if(!has_perk("comms_blackout"))
		return FALSE
	if(world.time < next_comms_perk)
		return FALSE
	next_comms_perk = world.time + TRAITOR_REPUTATION_COMMS_COOLDOWN
	var/list/disabled = list()
	for(var/obj/machinery/telecomms/machine as anything in GLOB.telecomms_list)
		if(machine.toggled)
			disabled += machine
			machine.toggled = FALSE
			machine.update_power()
	if(!length(disabled))
		return FALSE
	addtimer(CALLBACK(src, PROC_REF(restore_comms), disabled), 90 SECONDS, TIMER_STOPPABLE)
	to_chat(user, span_notice("Защищённый канал отключит телекоммуникации на 90 секунд."))
	minor_announce("Кратковременное нарушение работы телекоммуникационной сети.", "Система связи")
	return TRUE

/datum/traitor_reputation_system/proc/restore_comms(list/disabled)
	for(var/obj/machinery/telecomms/machine as anything in disabled)
		if(!QDELETED(machine))
			machine.toggled = TRUE
			machine.update_power()

/datum/traitor_reputation_system/proc/send_false_head_alert(mob/living/user)
	if(!has_perk("false_alert"))
		return FALSE
	if(world.time < next_alert_perk)
		return FALSE
	next_alert_perk = world.time + TRAITOR_REPUTATION_ALERT_COOLDOWN
	var/list/heads = SSjob.get_living_heads()
	if(!length(heads))
		return FALSE
	for(var/datum/mind/head as anything in heads)
		if(head.current)
			to_chat(head.current, span_warning("В документах отдела обнаружено несоответствие штатному составу. Проверьте кадровые записи."))
	to_chat(user, span_notice("Канал InteQ отправил руководителям ложное кадровое уведомление."))
	return TRUE

/datum/traitor_reputation_system/proc/recruit_crew(mob/living/user, target_ref)
	if(!has_perk("crew_recruit"))
		return FALSE
	if(world.time < next_recruit_perk)
		return FALSE
	if(!istext(target_ref))
		return FALSE
	var/mob/living/carbon/human/target = locate(target_ref)
	if(!ishuman(target) || QDELETED(target) || target.stat == DEAD || !target.mind || target.mind.antag_datums.len)
		return FALSE
	INVOKE_ASYNC(src, PROC_REF(offer_recruitment), user, target)
	next_recruit_perk = world.time + TRAITOR_REPUTATION_RECRUIT_COOLDOWN
	return TRUE

/datum/traitor_reputation_system/proc/offer_recruitment(mob/living/user, mob/living/carbon/human/target)
	if(!target?.mind)
		return
	to_chat(target, span_warning("Вам поступило предложение скрытого сотрудничества с InteQ."))
	if(tgui_alert(target, "Присоединиться к агентам InteQ?", "Канал InteQ", list("Принять", "Отказаться")) != "Принять")
		return
	target.mind.add_antag_datum(/datum/antagonist/traitor)
	to_chat(user, span_notice("Контакт [target.real_name] принял предложение InteQ."))

/datum/traitor_reputation_system/proc/activate_evac_priority(mob/living/user)
	if(!has_perk("evac_priority"))
		return FALSE
	if(world.time < next_evac_perk)
		return FALSE
	var/obj/docking_port/mobile/emergency/shuttle = SSshuttle.emergency
	if(!shuttle || shuttle.mode != SHUTTLE_CALL)
		to_chat(user, span_warning("Экстренное ускорение доступно только после вызова эвакуационного шаттла."))
		return FALSE
	next_evac_perk = world.time + TRAITOR_REPUTATION_EVAC_COOLDOWN
	shuttle.setTimer(min(shuttle.timeLeft(), 2 MINUTES))
	minor_announce("В эвакуационной программе обнаружено вмешательство. Отправление ускорено.", "Система эвакуации")
	to_chat(user, span_notice("InteQ ускорил отправление эвакуационного шаттла."))
	return TRUE

/datum/traitor_reputation_system/proc/minimum_reputation_for_item(datum/uplink_item/item)
	if(!item || !(item.purchasable_from & UPLINK_TRAITORS))
		return 0
	var/item_cost = initial(item.cost)
	if(item_cost >= 30)
		return 1000
	if(item_cost >= 20)
		return 600
	if(item_cost >= 10)
		return 300
	if(item_cost >= 5)
		return 150
	return 0

/datum/traitor_reputation_system/proc/generate_contract_set()
	active_contracts.Cut()
	for(var/list/template as anything in contract_templates)
		generate_contract(template)

/datum/traitor_reputation_system/proc/generate_action_contract_pool()
	for(var/datum/traitor_reputation_contract/old_contract as anything in contract_pool)
		qdel(old_contract)
	contract_pool.Cut()
	var/datum/antagonist/traitor/owning_antag = get_owner()
	var/list/targets = list()
	for(var/mob/living/carbon/human/target as anything in GLOB.human_list)
		if(QDELETED(target) || target.stat == DEAD || !target.mind || !target.client)
			continue
		if(target.mind == owning_antag?.owner)
			continue
		if(target.mind.antag_datums.len)
			continue
		targets += target
	if(!length(targets))
		return
	var/list/generated_contracts = list()
	var/list/body_zones = list(
		list("zone" = BODY_ZONE_HEAD, "name" = "головы"),
		list("zone" = BODY_ZONE_CHEST, "name" = "груди"),
		list("zone" = BODY_ZONE_PRECISE_GROIN, "name" = "паха"),
		list("zone" = BODY_ZONE_L_ARM, "name" = "левой руки"),
		list("zone" = BODY_ZONE_R_ARM, "name" = "правой руки"),
		list("zone" = BODY_ZONE_L_LEG, "name" = "левой ноги"),
		list("zone" = BODY_ZONE_R_LEG, "name" = "правой ноги"),
	)
	var/list/damage_profiles = list(
		list("type" = BRUTE, "label" = "Удар", "name" = "ударного урона"),
		list("type" = BURN, "label" = "Ожог", "name" = "ожогового урона"),
		list("type" = STAMINA, "label" = "Выносливость", "name" = "урона выносливости"),
	)
	var/list/damage_thresholds = list(5, 10, 15)
	var/contract_index = 0
	for(var/mob/living/carbon/human/target as anything in shuffle(targets))
		var/datum/job/target_job = SSjob.GetJob(target.mind.assigned_role)
		var/target_role = target_job?.title || target.mind.assigned_role || "экипаж"
		var/target_species = target.dna?.custom_species || target.dna?.species?.name || "не установлена"
		for(var/obj/item/item as anything in target.GetAllContents())
			if(QDELETED(item))
				continue
			contract_index++
			var/datum/traitor_reputation_contract/theft_contract = new
			theft_contract.contract_id = REF(src) + "-pool-[world.time]-[contract_index]-[rand(1, 999999)]"
			theft_contract.contract_type = "steal_item"
			theft_contract.target_ref = WEAKREF(target)
			theft_contract.target_name = target.real_name
			theft_contract.target_species = target_species
			theft_contract.target_role = target_role
			theft_contract.required_item_ref = WEAKREF(item)
			theft_contract.required_item_name = item.name
			theft_contract.required_item_owner_name = target.real_name
			theft_contract.required_owner_ref = WEAKREF(target)
			theft_contract.title = "Изъятие: [item.name]"
			theft_contract.description = "Незаметно заберите [item.name] у [target.real_name] и сохраните предмет."
			theft_contract.reward_tc = 3
			theft_contract.reputation_reward = 55
			theft_contract.location = "Станция"
			generated_contracts += theft_contract

		for(var/list/body_zone as anything in body_zones)
			for(var/list/damage_profile as anything in damage_profiles)
				for(var/damage_threshold in damage_thresholds)
					contract_index++
					var/datum/traitor_reputation_contract/damage_contract = new
					damage_contract.contract_id = REF(src) + "-pool-[world.time]-[contract_index]-[rand(1, 999999)]"
					damage_contract.contract_type = "injure_zone"
					damage_contract.target_ref = WEAKREF(target)
					damage_contract.target_name = target.real_name
					damage_contract.target_species = target_species
					damage_contract.target_role = target_role
					damage_contract.required_zone = body_zone["zone"]
					damage_contract.required_damage_type = damage_profile["type"]
					damage_contract.required_damage = damage_threshold
					damage_contract.title = "[damage_profile["label"]]: [body_zone["name"]] — [damage_threshold]"
					damage_contract.description = "Нанесите [damage_threshold] единиц [damage_profile["name"]] в область [body_zone["name"]] персонажа [target.real_name]. Урон суммируется только от агента."
					damage_contract.reward_tc = 3 + round(damage_threshold / 10)
					damage_contract.reputation_reward = 45 + (damage_threshold * 3)
					damage_contract.location = "Станция"
					generated_contracts += damage_contract

		contract_index++
		var/datum/traitor_reputation_contract/knockout_contract = new
		knockout_contract.contract_id = REF(src) + "-pool-[world.time]-[contract_index]-[rand(1, 999999)]"
		knockout_contract.contract_type = "knock_out"
		knockout_contract.target_ref = WEAKREF(target)
		knockout_contract.target_name = target.real_name
		knockout_contract.target_species = target_species
		knockout_contract.target_role = target_role
		knockout_contract.title = "Вывести из строя: [target.real_name]"
		knockout_contract.description = "Оглушите [target.real_name] в прямом столкновении, не убивая цель."
		knockout_contract.reward_tc = 5
		knockout_contract.reputation_reward = 85
		knockout_contract.location = "Станция"
		generated_contracts += knockout_contract

	shuffle_inplace(generated_contracts)
	var/selected_contracts = 0
	for(var/datum/traitor_reputation_contract/contract as anything in generated_contracts)
		if(selected_contracts < 50)
			contract_pool += contract
			selected_contracts++
		else
			qdel(contract)

/datum/traitor_reputation_system/proc/activate_contract(contract_id)
	if(length(active_contracts) >= 3)
		return FALSE
	var/datum/traitor_reputation_contract/contract
	for(var/datum/traitor_reputation_contract/candidate as anything in contract_pool)
		if(candidate.contract_id == contract_id)
			contract = candidate
			break
	if(!contract)
		return FALSE
	var/mob/living/carbon/human/target = contract.target_ref?.resolve()
	if(!target || target.stat == DEAD)
		return FALSE
	if(contract.contract_type == "steal_item")
		var/obj/item/required_item = contract.required_item_ref?.resolve()
		var/mob/living/carbon/human/required_owner = contract.required_owner_ref?.resolve()
		if(!required_item || !required_owner || !(required_item in required_owner.GetAllContents()))
			return FALSE
	contract_pool -= contract
	active_contracts += contract
	new /datum/traitor_reputation_action_tracker(contract, src)
	if(uplink_owner())
		SStgui.update_uis(uplink_owner())
	return TRUE

/datum/traitor_reputation_system/proc/uplink_owner()
	var/datum/antagonist/traitor/owner = get_owner()
	return owner?.uplink

/datum/traitor_reputation_system/proc/generate_contract(list/template)
	var/datum/traitor_reputation_contract/contract = new
	contract.Initialize(
		REF(src) + "-[world.time]-[rand(1, 999999)]",
		template["title"],
		template["description"],
		template["item"],
		template["tc"],
		template["rep"],
	)
	active_contracts += contract
	return contract

/datum/traitor_reputation_system/proc/reroll_contract()
	if(world.time < next_reroll)
		return FALSE
	next_reroll = world.time + TRAITOR_REPUTATION_CONTRACT_REROLL_COOLDOWN
	generate_contract_set()
	generate_action_contract_pool()
	return TRUE

/datum/traitor_reputation_system/proc/can_spawn_repeated_event(event_type)
	if(!(event_type in GLOB.traitor_reputation_event_occurrences))
		GLOB.traitor_reputation_event_occurrences[event_type] = 0
	return GLOB.traitor_reputation_event_occurrences[event_type] < TRAITOR_REPUTATION_EVENT_MAX_OCCURRENCES

/datum/traitor_reputation_system/proc/register_repeated_event(event_type)
	if(!(event_type in GLOB.traitor_reputation_event_occurrences))
		GLOB.traitor_reputation_event_occurrences[event_type] = 0
	GLOB.traitor_reputation_event_occurrences[event_type]++

/datum/traitor_reputation_system/proc/pvp_events_enabled()
	if(GLOB.round_type == ROUNDTYPE_DYNAMIC_MEDIUM)
		return TRUE
	if(GLOB.round_type == ROUNDTYPE_DYNAMIC_HARD)
		return TRUE
	if(GLOB.round_type == ROUNDTYPE_DYNAMIC_TEAMBASED)
		return TRUE
	return FALSE

/datum/traitor_reputation_system/proc/spawn_pvp_contract()
	var/datum/antagonist/traitor/owner = get_owner()
	var/datum/mind/owner_mind = owner?.owner
	var/mob/living/owner_mob = owner_mind?.current
	if(!owner_mob)
		return FALSE
	if(!pvp_events_enabled())
		to_chat(owner_mob, span_warning("PVP-досье недоступно в текущем режиме."))
		return FALSE
	if(!can_spawn_repeated_event("pvp_contract"))
		to_chat(owner_mob, span_warning("Лимит PVP-досье на эту смену исчерпан."))
		return FALSE
	for(var/datum/traitor_reputation_contract/active_contract as anything in active_contracts)
		if(active_contract.contract_type == "pvp_contract")
			to_chat(owner_mob, span_warning("Активное PVP-досье уже получено."))
			return FALSE
	var/list/targets = list()
	for(var/mob/living/carbon/human/target as anything in GLOB.human_list)
		if(QDELETED(target) || target.stat == DEAD || !target.mind || !target.client)
			continue
		if(target.mind == owner.owner)
			continue
		if(target.mind.antag_datums.len)
			continue
		targets += target
	if(!length(targets))
		to_chat(owner_mob, span_warning("Для PVP-досье сейчас нет подходящей цели."))
		return FALSE
	var/mob/living/carbon/human/target = pick(targets)
	var/target_species_name = target.dna?.custom_species || target.dna?.species?.name || "не установлена"
	var/datum/job/target_job = SSjob.GetJob(target.mind.assigned_role)
	var/target_role_name = target_job?.title || target.mind.assigned_role || "экипаж"
	var/list/target_slots = list(
		ITEM_SLOT_OCLOTHING,
		ITEM_SLOT_ICLOTHING,
		ITEM_SLOT_GLOVES,
		ITEM_SLOT_EYES,
		ITEM_SLOT_MASK,
		ITEM_SLOT_HEAD,
		ITEM_SLOT_FEET,
		ITEM_SLOT_BELT,
		ITEM_SLOT_BACK,
		ITEM_SLOT_NECK,
		ITEM_SLOT_UNDERWEAR,
		ITEM_SLOT_SOCKS,
		ITEM_SLOT_SHIRT,
		ITEM_SLOT_TOP,
	)
	var/list/target_items = list()
	for(var/slot in target_slots)
		var/obj/item/equipment = target.get_item_by_slot(slot)
		if(equipment)
			target_items += equipment
	if(!length(target_items))
		target_items += target.GetAllContents()
	if(!length(target_items))
		to_chat(owner_mob, span_warning("На цели нет подходящей вещи для PVP-досье."))
		return FALSE
	var/obj/item/required_item = pick(target_items)
	var/datum/traitor_reputation_contract/contract = new
	contract.contract_id = REF(src) + "-pvp-[world.time]-[rand(1, 999999)]"
	contract.contract_type = "pvp_contract"
	contract.title = "Целевая ликвидация"
	contract.description = "Украдите указанную вещь с цели и ликвидируйте цель."
	contract.target_ref = WEAKREF(target)
	contract.target_name = target.real_name
	contract.target_species = target_species_name
	contract.target_role = target_role_name
	contract.location = "Промежуточная точка станции"
	contract.reward_tc = 6
	contract.reputation_reward = 120
	contract.required_item_ref = WEAKREF(required_item)
	contract.required_item_name = required_item.name
	contract.required_item_owner_name = target.real_name
	active_contracts += contract
	register_repeated_event("pvp_contract")
	new /datum/traitor_reputation_kill_tracker(target, src, contract)
	to_chat(owner_mob, span_notice("Цель PVP-досье получена: [contract.target_name], [contract.target_role]."))
	owner_mob.playsound_local(owner_mob, 'sound/machines/uplinkpurchase.ogg', 50, FALSE)
	SStgui.update_uis(owner.uplink)
	return TRUE

/datum/traitor_reputation_system/proc/submit_item_contract(mob/living/user, contract_id)
	if(!user || user.stat == DEAD)
		return FALSE
	var/datum/traitor_reputation_contract/contract
	for(var/datum/traitor_reputation_contract/active_contract as anything in active_contracts)
		if(active_contract.contract_id == contract_id)
			contract = active_contract
			break
	if(!contract)
		return FALSE
	var/obj/item/turned_in
	for(var/obj/item/item as anything in user.GetAllContents())
		if(istype(item, contract.required_item))
			turned_in = item
			break
	if(!turned_in)
		to_chat(user, span_warning("Для этого контракта у вас нет требуемого предмета."))
		return FALSE
	contract.completed = TRUE
	var/quality_grade = get_contract_quality(turned_in)
	var/quality_multiplier = 1
	var/quality_bonus_tc = 0
	switch(quality_grade)
		if("Безупречно")
			quality_multiplier = 1.25
			quality_bonus_tc = 1
		if("Надёжно")
			quality_multiplier = 1
		else
			quality_multiplier = 0.75
	contract.quality_grade = quality_grade
	var/reputation_reward = round(contract.reputation_reward * quality_multiplier)
	var/tc_reward = contract.reward_tc + quality_bonus_tc
	qdel(turned_in)
	add_reputation(reputation_reward)
	completed_goals += 1
	quality_contracts += 1
	quality_score = round(((quality_score * (quality_contracts - 1)) + (quality_grade == "Безупречно" ? 100 : quality_grade == "Надёжно" ? 75 : 50)) / quality_contracts)
	var/obj/item/traitor_reputation_evidence/evidence = new(get_turf(user))
	evidence.configure(src, contract, user)
	var/datum/antagonist/traitor/owner = get_owner()
	if(owner?.uplink)
		owner.uplink.telecrystals += tc_reward
		earned_tc += tc_reward
		SStgui.update_uis(owner.uplink)
	active_contracts -= contract
	generate_contract(contract_templates[rand(1, length(contract_templates))])
	to_chat(user, span_notice("Контракт «[contract.title]» выполнен с оценкой «[quality_grade]». Начислено [reputation_reward] репутации и [tc_reward] ТК."))
	qdel(contract)
	return TRUE

/datum/traitor_reputation_system/proc/get_contract_quality(obj/item/item)
	if(!item)
		return "Обычно"
	if(istype(item, /obj/item/stack))
		var/obj/item/stack/stack = item
		if(stack.amount >= 20)
			return "Безупречно"
		if(stack.amount >= 10)
			return "Надёжно"
		return "Обычно"
	if(item.max_integrity > 0 && item.obj_integrity >= item.max_integrity)
		return "Безупречно"
	if(item.max_integrity > 0 && item.obj_integrity >= item.max_integrity * 0.75)
		return "Надёжно"
	return "Обычно"

/datum/traitor_reputation_system/proc/record_purchase(amount)
	if(amount > 0)
		spent_tc += amount

/datum/traitor_reputation_system/proc/build_tgui_payload(available_tc = 0)
	var/list/contracts = list()
	var/list/contract_pool = list()
	for(var/datum/traitor_reputation_contract/contract as anything in active_contracts)
		contracts += list(list(
			"contract_id" = contract.contract_id,
			"title" = contract.title,
			"description" = contract.description,
			"location" = contract.location,
			"reward_tc" = contract.reward_tc,
			"reputation_reward" = contract.reputation_reward,
			"contract_type" = contract.contract_type,
			"target_name" = contract.target_name,
			"target_species" = contract.target_species,
			"target_role" = contract.target_role,
			"required_item_name" = contract.required_item_name,
			"required_item_owner_name" = contract.required_item_owner_name,
			"theft_completed" = contract.theft_completed,
			"quality_grade" = contract.quality_grade,
		))
	for(var/datum/traitor_reputation_contract/contract as anything in src.contract_pool)
		contract_pool += list(list(
			"contract_id" = contract.contract_id,
			"title" = contract.title,
			"description" = contract.description,
			"contract_type" = contract.contract_type,
			"target_name" = contract.target_name,
			"target_role" = contract.target_role,
			"required_item_name" = contract.required_item_name,
			"reward_tc" = contract.reward_tc,
			"reputation_reward" = contract.reputation_reward,
		))
	var/list/current_tier = get_current_tier()
	var/list/next_tier = get_next_tier()
	var/list/recruit_candidates = list()
	if(reputation >= 300)
		for(var/mob/living/carbon/human/candidate as anything in GLOB.human_list)
			if(QDELETED(candidate) || candidate.stat == DEAD || !candidate.mind || !candidate.client)
				continue
			if(candidate.mind.antag_datums.len)
				continue
			var/datum/job/candidate_job = SSjob.GetJob(candidate.mind.assigned_role)
			recruit_candidates += list(list(
				"ref" = REF(candidate),
				"name" = candidate.real_name,
				"role" = candidate_job?.title || candidate.mind.assigned_role || "экипаж",
			))
	var/threat_label = "Нет подтверждённых признаков"
	if(current_tier)
		threat_label = current_tier["label"]
	var/datum/antagonist/traitor/owner = get_owner()
	var/owner_name = "Агент"
	if(owner)
		var/datum/mind/owner_mind = owner.owner
		if(owner_mind)
			owner_name = owner_mind.name
	return list(
		"name" = owner_name,
		"author" = author,
		"reputation" = reputation,
		"available_tc" = available_tc,
		"earned_tc" = earned_tc,
		"spent_tc" = spent_tc,
		"completed_goals" = completed_goals,
		"quality_score" = quality_score,
		"quality_contracts" = quality_contracts,
		"threat_level" = threat_level,
		"threat_label" = threat_label,
		"next_threshold" = next_tier ? next_tier["threshold"] : 0,
		"contracts" = contracts,
		"contract_pool" = contract_pool,
		"reroll_ready" = world.time >= next_reroll,
		"pvp_enabled" = pvp_events_enabled(),
		"perks" = list(
			"agent_chat" = has_perk("agent_chat"),
			"comms_blackout" = has_perk("comms_blackout"),
			"crew_recruit" = has_perk("crew_recruit"),
			"false_alert" = has_perk("false_alert"),
			"evac_priority" = has_perk("evac_priority"),
		),
		"perk_cooldowns" = list(
			"comms" = max(next_comms_perk - world.time, 0),
			"recruit" = max(next_recruit_perk - world.time, 0),
			"alert" = max(next_alert_perk - world.time, 0),
			"evac" = max(next_evac_perk - world.time, 0),
		),
		"recruit_candidates" = recruit_candidates,
	)

/datum/traitor_reputation_action_tracker
	var/datum/weakref/target_ref
	var/datum/weakref/system_ref
	var/datum/weakref/contract_ref
	var/datum/weakref/required_item_ref
	var/last_attacker_ckey
	var/damage_progress = 0

/datum/traitor_reputation_action_tracker/New(datum/traitor_reputation_contract/contract, datum/traitor_reputation_system/system)
	. = ..()
	contract_ref = WEAKREF(contract)
	system_ref = WEAKREF(system)
	var/mob/living/carbon/human/target = contract.target_ref?.resolve()
	target_ref = WEAKREF(target)
	if(target)
		RegisterSignal(target, COMSIG_MOB_APPLY_DAMAGE, PROC_REF(on_target_damage))
		RegisterSignal(target, COMSIG_LIVING_ATTACKER_SET, PROC_REF(on_target_attacker_set))
		RegisterSignal(target, COMSIG_LIVING_STATUS_UNCONSCIOUS, PROC_REF(on_target_unconscious))
		RegisterSignal(target, COMSIG_LIVING_DEATH, PROC_REF(on_target_death))
		RegisterSignal(target, COMSIG_PARENT_QDELETING, PROC_REF(on_target_deleted))
	var/obj/item/required_item = contract.required_item_ref?.resolve()
	if(required_item)
		required_item_ref = WEAKREF(required_item)
		RegisterSignal(required_item, COMSIG_ITEM_PICKUP, PROC_REF(on_required_item_pickup))

/datum/traitor_reputation_action_tracker/Destroy()
	var/mob/living/carbon/human/target = target_ref?.resolve()
	if(target)
		UnregisterSignal(target, COMSIG_MOB_APPLY_DAMAGE)
		UnregisterSignal(target, COMSIG_LIVING_ATTACKER_SET)
		UnregisterSignal(target, COMSIG_LIVING_STATUS_UNCONSCIOUS)
		UnregisterSignal(target, list(COMSIG_LIVING_DEATH, COMSIG_PARENT_QDELETING))
	var/obj/item/required_item = required_item_ref?.resolve()
	if(required_item)
		UnregisterSignal(required_item, COMSIG_ITEM_PICKUP)
	target_ref = null
	system_ref = null
	contract_ref = null
	required_item_ref = null
	last_attacker_ckey = null
	return ..()

/datum/traitor_reputation_action_tracker/proc/on_target_attacker_set(datum/source, mob/living/attacker)
	SIGNAL_HANDLER
	last_attacker_ckey = attacker?.ckey

/datum/traitor_reputation_action_tracker/proc/on_target_damage(datum/source, damage, damagetype, def_zone)
	SIGNAL_HANDLER
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	var/datum/antagonist/traitor/owner = system?.get_owner()
	var/datum/mind/owner_mind = owner?.owner
	if(!contract || last_attacker_ckey != owner_mind?.key)
		return
	if(contract.contract_type == "injure_zone")
		if(def_zone != contract.required_zone || damagetype != contract.required_damage_type || damage <= 0)
			return
		damage_progress += damage
		if(damage_progress >= contract.required_damage)
			complete_action()
		return
	if(damagetype != BRUTE)
		return
	if(damage <= 0)
		return
	if(contract.contract_type == "break_arm" && damage >= 15 && (def_zone == BODY_ZONE_L_ARM || def_zone == BODY_ZONE_R_ARM))
		complete_action()
	if(contract.contract_type == "break_leg" && damage >= 15 && (def_zone == BODY_ZONE_L_LEG || def_zone == BODY_ZONE_R_LEG))
		complete_action()

/datum/traitor_reputation_action_tracker/proc/on_target_unconscious(datum/source, amount, updating, ignore_canstun)
	SIGNAL_HANDLER
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	var/datum/antagonist/traitor/owner = system?.get_owner()
	var/datum/mind/owner_mind = owner?.owner
	if(contract?.contract_type == "knock_out" && amount >= 30 && last_attacker_ckey == owner_mind?.key)
		complete_action()

/datum/traitor_reputation_action_tracker/proc/on_target_death(mob/living/target, gibbed)
	SIGNAL_HANDLER
	expire_contract()

/datum/traitor_reputation_action_tracker/proc/on_target_deleted(datum/source)
	SIGNAL_HANDLER
	expire_contract()

/datum/traitor_reputation_action_tracker/proc/expire_contract()
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	if(system && contract)
		system.active_contracts -= contract
		qdel(contract)
		var/datum/antagonist/traitor/owner = system.get_owner()
		if(owner?.uplink)
			SStgui.update_uis(owner.uplink)
	qdel(src)

/datum/traitor_reputation_action_tracker/proc/on_required_item_pickup(datum/source, mob/living/picker)
	SIGNAL_HANDLER
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	var/datum/antagonist/traitor/owner = system?.get_owner()
	var/datum/mind/owner_mind = owner?.owner
	if(!system || !contract || !owner_mind?.key || picker?.ckey != owner_mind.key)
		return
	var/mob/living/carbon/human/required_owner = contract.required_owner_ref?.resolve()
	var/obj/item/required_item = required_item_ref?.resolve()
	if(!required_owner || required_owner.stat == DEAD || !required_item || !(required_item in required_owner.GetAllContents()))
		return
	addtimer(CALLBACK(src, PROC_REF(confirm_required_item_pickup), picker), 0)

/datum/traitor_reputation_action_tracker/proc/confirm_required_item_pickup(mob/living/picker)
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	var/datum/antagonist/traitor/owner = system?.get_owner()
	var/datum/mind/owner_mind = owner?.owner
	var/obj/item/required_item = required_item_ref?.resolve()
	if(!system || !contract || !owner_mind?.key || picker?.ckey != owner_mind.key || !required_item || !(required_item in picker.GetAllContents()))
		return
	contract.theft_completed = TRUE
	complete_action()

/datum/traitor_reputation_action_tracker/proc/complete_action()
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	if(!system || !contract)
		qdel(src)
		return
	system.active_contracts -= contract
	system.completed_goals += 1
	system.quality_contracts += 1
	system.quality_score = round(((system.quality_score * (system.quality_contracts - 1)) + 85) / system.quality_contracts)
	system.add_reputation(contract.reputation_reward)
	system.earned_tc += contract.reward_tc
	var/datum/antagonist/traitor/owner = system.get_owner()
	var/datum/mind/owner_mind = owner?.owner
	if(owner?.uplink)
		owner.uplink.telecrystals += contract.reward_tc
		SStgui.update_uis(owner.uplink)
	var/mob/living/owner_mob = owner_mind?.current
	if(owner_mob)
		to_chat(owner_mob, span_notice("Контракт «[contract.title]» выполнен: [contract.reputation_reward] репутации и [contract.reward_tc] ТК."))
		var/turf/evidence_turf = get_turf(owner_mob)
		var/obj/item/traitor_reputation_evidence/evidence = new(evidence_turf)
		evidence.configure(system, contract, owner_mob)
	qdel(contract)
	qdel(src)

/obj/item/traitor_reputation_evidence
	name = "аномальная служебная улика"
	desc = "Запечатанный предмет с клеймом канала InteQ. На поверхности сохраняются следы прикосновения."
	icon = 'icons/obj/card.dmi'
	icon_state = "fingerprint0"
	w_class = WEIGHT_CLASS_TINY
	var/datum/weakref/agent_ref
	var/datum/weakref/system_ref
	var/datum/weakref/contract_ref
	var/event_description

/obj/item/traitor_reputation_evidence/proc/configure(datum/traitor_reputation_system/system, datum/traitor_reputation_contract/contract, mob/living/agent)
	system_ref = WEAKREF(system)
	contract_ref = WEAKREF(contract)
	agent_ref = WEAKREF(agent)
	event_description = contract?.title || "неизвестное задание"
	add_fingerprint(agent)
	add_hiddenprint(agent)
	icon_state = "fingerprint1"

/obj/item/traitor_reputation_evidence/examine(mob/user)
	. = ..()
	var/mob/living/agent = agent_ref?.resolve()
	. += span_notice("Тип события: [event_description].")
	if(agent)
		. += span_warning("Криминалистический анализ может связать улику с отпечатком или ДНК агента.")
	else
		. += span_warning("Источник отпечатка уже недоступен для сопоставления.")

/datum/traitor_reputation_kill_tracker
	var/datum/weakref/target_ref
	var/datum/weakref/system_ref
	var/datum/weakref/contract_ref
	var/datum/weakref/required_item_ref

/datum/traitor_reputation_kill_tracker/New(mob/living/carbon/human/target, datum/traitor_reputation_system/system, datum/traitor_reputation_contract/contract)
	. = ..()
	target_ref = WEAKREF(target)
	system_ref = WEAKREF(system)
	contract_ref = WEAKREF(contract)
	RegisterSignal(target, COMSIG_LIVING_DEATH, PROC_REF(on_target_death))
	RegisterSignal(target, COMSIG_PARENT_QDELETING, PROC_REF(on_target_deleted))
	var/obj/item/required_item = contract.required_item_ref?.resolve()
	if(required_item)
		required_item_ref = WEAKREF(required_item)
		RegisterSignal(required_item, COMSIG_ITEM_PICKUP, PROC_REF(on_required_item_pickup))

/datum/traitor_reputation_kill_tracker/Destroy()
	var/mob/living/carbon/human/target = target_ref?.resolve()
	if(target)
		UnregisterSignal(target, list(COMSIG_LIVING_DEATH, COMSIG_PARENT_QDELETING))
	var/obj/item/required_item = required_item_ref?.resolve()
	if(required_item)
		UnregisterSignal(required_item, COMSIG_ITEM_PICKUP)
	system_ref = null
	contract_ref = null
	target_ref = null
	required_item_ref = null
	return ..()

/datum/traitor_reputation_kill_tracker/proc/on_required_item_pickup(datum/source, mob/living/picker)
	SIGNAL_HANDLER
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/antagonist/traitor/owner = system?.get_owner()
	var/datum/mind/owner_mind = owner?.owner
	if(!contract || !owner_mind?.key)
		return
	if(picker?.ckey != owner_mind.key)
		to_chat(picker, span_warning("Эта вещь числится по назначенному InteQ-досье другого агента."))
		return
	var/mob/living/carbon/human/target = target_ref?.resolve()
	var/obj/item/required_item = required_item_ref?.resolve()
	if(!target || !required_item || !(required_item in target.GetAllContents()))
		return
	addtimer(CALLBACK(src, PROC_REF(confirm_required_item_pickup), picker), 0)

/datum/traitor_reputation_kill_tracker/proc/confirm_required_item_pickup(mob/living/picker)
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/antagonist/traitor/owner = system?.get_owner()
	var/datum/mind/owner_mind = owner?.owner
	var/obj/item/required_item = required_item_ref?.resolve()
	if(!contract || !owner_mind?.key || picker?.ckey != owner_mind.key || !required_item || !(required_item in picker.GetAllContents()))
		return
	contract.theft_completed = TRUE
	to_chat(picker, span_notice("Предмет [contract.required_item_name] изъят с владельца [contract.required_item_owner_name]. Ликвидируйте цель, чтобы закрыть досье."))
	var/mob/living/owner_mob = owner_mind.current
	if(owner_mob)
		owner_mob.playsound_local(owner_mob, 'sound/machines/terminal_off.ogg', 40, FALSE)
		if(owner.uplink)
			SStgui.update_uis(owner.uplink)

/datum/traitor_reputation_kill_tracker/proc/on_target_death(mob/living/carbon/human/target, gibbed)
	SIGNAL_HANDLER
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	if(!system || !contract)
		qdel(src)
		return
	var/datum/antagonist/traitor/owner = system.get_owner()
	var/datum/mind/owner_mind = owner?.owner
	var/mob/living/owner_mob = owner_mind?.current
	if(!owner_mind?.key || !owner_mob || target.lastattackerckey != owner_mind.key)
		system.active_contracts -= contract
		qdel(contract)
		if(owner?.uplink)
			SStgui.update_uis(owner.uplink)
		qdel(src)
		return
	if(!contract.theft_completed)
		to_chat(owner_mob, span_warning("PVP-досье не завершено: сначала украдите [contract.required_item_name] с цели [contract.required_item_owner_name]."))
		system.active_contracts -= contract
		qdel(contract)
		if(owner?.uplink)
			SStgui.update_uis(owner.uplink)
		qdel(src)
		return
	var/obj/item/required_item = contract.required_item_ref?.resolve()
	var/item_in_agent = FALSE
	if(required_item)
		for(var/obj/item/owned_item as anything in owner_mob.GetAllContents())
			if(owned_item == required_item)
				item_in_agent = TRUE
				break
	if(!item_in_agent)
		to_chat(owner_mob, span_warning("Предмет [contract.required_item_name] не был у вас при ликвидации. Досье закрыто без награды."))
		system.active_contracts -= contract
		qdel(contract)
		if(owner?.uplink)
			SStgui.update_uis(owner.uplink)
		qdel(src)
		return
	system.active_contracts -= contract
	system.completed_goals += 1
	var/witness_free = TRUE
	var/turf/event_turf = get_turf(target)
	for(var/mob/living/carbon/human/witness as anything in GLOB.human_list)
		if(QDELETED(witness) || witness == target || witness.stat == DEAD || !witness.client)
			continue
		if(event_turf && get_dist(witness, event_turf) <= 7)
			witness_free = FALSE
			break
	var/quality_reputation = contract.reputation_reward
	var/quality_tc = contract.reward_tc
	var/quality_grade = "Надёжно"
	if(witness_free)
		quality_reputation = round(quality_reputation * 1.25)
		quality_tc += 2
		quality_grade = "Безупречно"
	contract.quality_grade = quality_grade
	system.add_reputation(quality_reputation)
	system.quality_contracts += 1
	system.quality_score = round(((system.quality_score * (system.quality_contracts - 1)) + (witness_free ? 100 : 75)) / system.quality_contracts)
	system.earned_tc += quality_tc
	if(owner?.uplink)
		owner.uplink.telecrystals += quality_tc
		SStgui.update_uis(owner.uplink)
	if(owner_mob)
		owner_mob.playsound_local(owner_mob, 'sound/machines/uplinkpurchase.ogg', 50, FALSE)
		to_chat(owner_mob, span_notice("PVP-досье выполнено с оценкой «[quality_grade]»: [quality_reputation] репутации и [quality_tc] ТК."))
	var/obj/item/traitor_reputation_evidence/evidence = new(event_turf)
	evidence.configure(system, contract, owner_mob)
	qdel(contract)
	qdel(src)

// Цель удалена до завершения — контракт снимается без награды.
/datum/traitor_reputation_kill_tracker/proc/on_target_deleted(datum/source)
	SIGNAL_HANDLER
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	if(system && contract)
		system.active_contracts -= contract
		qdel(contract)
		var/datum/antagonist/traitor/owner = system.get_owner()
		if(owner?.uplink)
			SStgui.update_uis(owner.uplink)
	qdel(src)
