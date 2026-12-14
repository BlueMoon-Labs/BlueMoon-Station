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
	var/quality_grade = "Стандарт"

/datum/traitor_reputation_contract/proc/Initialize(contract_id_input, title_input, description_input, required_item_input, reward_tc_input, reputation_reward_input)
	contract_id = contract_id_input
	title = title_input
	description = description_input
	required_item = required_item_input
	reward_tc = reward_tc_input
	reputation_reward = reputation_reward_input
	return src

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
	var/list/active_contracts = list()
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
	if(owner_input)
		owner_ref = WEAKREF(owner_input)
		generate_contract_set()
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
	return TRUE

/datum/traitor_reputation_system/proc/pvp_events_enabled()
	if(GLOB.round_type == ROUNDTYPE_DYNAMIC_MEDIUM)
		return TRUE
	if(GLOB.round_type == ROUNDTYPE_DYNAMIC_HARD)
		return TRUE
	if(GLOB.round_type == ROUNDTYPE_DYNAMIC_TEAMBASED)
		return TRUE
	return FALSE

/datum/traitor_reputation_system/proc/spawn_pvp_contract()
	if(!pvp_events_enabled())
		to_chat(get_owner()?.owner?.current, span_warning("PVP-досье недоступно в текущем режиме."))
		return FALSE
	for(var/datum/traitor_reputation_contract/active_contract as anything in active_contracts)
		if(active_contract.contract_type == "pvp_dropcase")
			to_chat(get_owner()?.owner?.current, span_warning("Активное PVP-досье уже получено."))
			return FALSE
	var/datum/antagonist/traitor/owner = get_owner()
	if(!owner?.owner?.current)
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
		to_chat(owner.owner.current, span_warning("Для PVP-досье сейчас нет подходящей цели."))
		return FALSE
	var/mob/living/carbon/human/target = pick(targets)
	var/target_species_name = target.dna?.custom_species || target.dna?.species?.name || "не установлена"
	var/target_role_name = target.mind.assigned_role?.title || "экипаж"
	var/datum/traitor_reputation_contract/contract = new
	contract.contract_id = REF(src) + "-pvp-[world.time]-[rand(1, 999999)]"
	contract.contract_type = "pvp_dropcase"
	contract.title = "Фиксация цели"
	contract.description = "Получите чёрный кейс, установите его в точке размещения и завершите ликвидацию цели рядом с ним."
	contract.target_ref = WEAKREF(target)
	contract.target_name = target.real_name
	contract.target_species = target_species_name
	contract.target_role = target_role_name
	contract.location = "Промежуточная точка станции"
	contract.reward_tc = 6
	contract.reputation_reward = 120
	active_contracts += contract
	var/obj/item/storage/briefcase/traitor_reputation/dropcase = new(owner.owner.current)
	dropcase.configure(src, contract, target)
	if(!owner.owner.current.put_in_hands(dropcase))
		dropcase.forceMove(owner.owner.current.drop_location())
	to_chat(owner.owner.current, span_notice("Чёрный кейс привязан к вам: установите его на пол, выберите цель и ликвидируйте у точки размещения."))
	owner.owner.current.playsound_local(owner.owner.current, 'sound/machines/uplinkpurchase.ogg', 50, FALSE)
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
	for(var/obj/item/item as anything in user.get_all_contents())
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
			"quality_grade" = contract.quality_grade,
		))
	var/list/current_tier = get_current_tier()
	var/list/next_tier = get_next_tier()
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
		"reroll_ready" = world.time >= next_reroll,
		"pvp_enabled" = pvp_events_enabled(),
	)

/obj/item/storage/briefcase/traitor_reputation
	name = "чёрный кейс Синдиката"
	desc = "Герметичный кейс с незарегистрированной меткой. Кейс привязан к одному агенту и фиксирует точку ликвидации."
	icon_state = "briefcase"
	var/datum/weakref/owner_ref
	var/datum/weakref/system_ref
	var/datum/weakref/contract_ref
	var/datum/weakref/target_ref
	var/datum/weakref/deployed_turf_ref
	var/owner_ckey
	var/deployed = FALSE

/obj/item/storage/briefcase/traitor_reputation/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_w_class = WEIGHT_CLASS_NORMAL
	STR.max_combined_w_class = 21

/obj/item/storage/briefcase/traitor_reputation/proc/configure(datum/traitor_reputation_system/system, datum/traitor_reputation_contract/contract, mob/living/carbon/human/target)
	system_ref = WEAKREF(system)
	contract_ref = WEAKREF(contract)
	target_ref = WEAKREF(target)
	var/datum/antagonist/traitor/owner = system.get_owner()
	owner_ref = WEAKREF(owner)
	owner_ckey = owner?.owner?.key
	RegisterSignal(src, COMSIG_ITEM_DROPPED, PROC_REF(on_case_dropped))
	RegisterSignal(target, COMSIG_LIVING_DEATH, PROC_REF(on_target_death))
	RegisterSignal(target, COMSIG_PARENT_QDELETING, PROC_REF(on_target_deleted))

/obj/item/storage/briefcase/traitor_reputation/Destroy()
	var/mob/living/carbon/human/target = target_ref?.resolve()
	if(target)
		UnregisterSignal(target, list(COMSIG_LIVING_DEATH, COMSIG_PARENT_QDELETING))
	UnregisterSignal(src, COMSIG_ITEM_DROPPED)
	owner_ref = null
	system_ref = null
	contract_ref = null
	target_ref = null
	deployed_turf_ref = null
	return ..()

/obj/item/storage/briefcase/traitor_reputation/pickup(mob/living/picker)
	if(picker?.ckey == owner_ckey)
		return ..()
	to_chat(picker, span_warning("Кейс привязан к другому агенту."))
	return

/obj/item/storage/briefcase/traitor_reputation/proc/on_case_dropped(datum/source, mob/living/dropper)
	SIGNAL_HANDLER
	if(deployed)
		return
	if(dropper?.ckey != owner_ckey)
		dropper?.dropItemToGround(src)
		return
	var/turf/deployed_turf = get_turf(src)
	if(!deployed_turf)
		return
	deployed_turf_ref = WEAKREF(deployed_turf)
	deployed = TRUE
	name = "размещённый чёрный кейс"
	desc = "Кейс установлен агентом [dropper.real_name]. Метка привязана к текущей точке размещения."
	dropper.playsound_local(dropper, 'sound/machines/terminal_off.ogg', 50, FALSE)
	to_chat(dropper, span_notice("Точка размещения зафиксирована. Ликвидация засчитается только рядом с кейсом."))

/obj/item/storage/briefcase/traitor_reputation/proc/on_target_death(mob/living/carbon/human/target, gibbed)
	SIGNAL_HANDLER
	if(!deployed)
		return
	var/turf/deployed_turf = deployed_turf_ref?.resolve()
	if(!deployed_turf || target.loc == null)
		return
	if(get_dist(target, deployed_turf) > TRAITOR_REPUTATION_PVP_MAX_DISTANCE)
		return
	if(target.lastattackerckey != owner_ckey)
		return
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	if(!system || !contract)
		qdel(src)
		return
	system.active_contracts -= contract
	system.completed_goals += 1
	var/witness_free = TRUE
	for(var/mob/living/carbon/human/witness as anything in GLOB.human_list)
		if(QDELETED(witness) || witness == target || witness.stat == DEAD || !witness.client)
			continue
		if(get_dist(witness, deployed_turf) <= 7)
			witness_free = FALSE
			break
	var/quality_reputation = contract.reputation_reward
	var/quality_tc = contract.reward_tc
	var/quality_grade = "Надёжно"
	if(witness_free)
		quality_reputation = round(quality_reputation * 1.25)
		quality_tc += 2
		quality_grade = "Безупречно"
	else if(get_dist(target, deployed_turf) <= 1)
		quality_grade = "Официально"
	contract.quality_grade = quality_grade
	system.add_reputation(quality_reputation)
	system.quality_contracts += 1
	system.quality_score = round(((system.quality_score * (system.quality_contracts - 1)) + (witness_free ? 100 : 75)) / system.quality_contracts)
	system.earned_tc += quality_tc
	var/datum/antagonist/traitor/owner = owner_ref?.resolve()
	if(owner?.uplink)
		owner.uplink.telecrystals += quality_tc
		SStgui.update_uis(owner.uplink)
	var/mob/living/owner_mob = owner?.owner?.current
	if(owner_mob)
		owner_mob.playsound_local(owner_mob, 'sound/machines/uplinkpurchase.ogg', 50, FALSE)
		to_chat(owner_mob, span_notice("PVP-досье выполнено с оценкой «[quality_grade]»: [quality_reputation] репутации и [quality_tc] ТК."))
	qdel(contract)
	qdel(src)

/obj/item/storage/briefcase/traitor_reputation/proc/on_target_deleted(datum/source)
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
