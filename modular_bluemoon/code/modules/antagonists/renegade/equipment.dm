// Отдельный аплинк, имплант и предметы директив ренегата.
/datum/component/uplink/renegade
	name = "Renegade Uplink"
	var/reputation = RENEGADE_REPUTATION_START
	var/directive_flags = RENEGADE_TRAITOR_DIRECTIVE_FLAGS
	var/next_personal_objective_time = 0
	var/has_received_first_directive = FALSE
	var/directive_tc_multiplier = 1
	var/list/completed_directive_names = list()
	var/completed_directive_count = 0
	var/list/announced_reputation_thresholds = list()
	var/datum/weakref/mind_ref
	/// Заряды адреналинового импланта (способность assault/adrenal_implant из PR #4659).
	var/adrenal_charges = 5
	/// Базовое инфракрасное зрение тел для теплового зрения/оптики: mob -> see_infrared.
	var/list/infrared_baselines = list()

/datum/component/uplink/renegade/Initialize(_owner, _lockable = TRUE, _enabled = FALSE, uplink_flag = UPLINK_TRAITORS, starting_tc = RENEGADE_START_TC, syndicate = FALSE)
	. = ..()
	if(. == COMPONENT_INCOMPATIBLE)
		return
	uplink_theme = "inteq"
	// Базовый имплант аплинка передаёт uplink_flag = null, каталог без флага будет пуст.
	if(!uplink_flag)
		src.uplink_flag = UPLINK_TRAITORS
		update_items()
	reputation = clamp(reputation, RENEGADE_REPUTATION_EXCOMMUNICATED, renegade_get_reputation_cap())
	next_personal_objective_time = world.time + RENEGADE_FIRST_DIRECTIVE_DELAY

/datum/component/uplink/renegade/Destroy()
	var/datum/mind/attached_mind = resolve_mind()
	if(attached_mind)
		UnregisterSignal(attached_mind, list(COMSIG_MIND_TRANSFER, COMSIG_PARENT_QDELETING))
	for(var/datum/priority_directive/directive as anything in SSdirectives.active_directives)
		if(!QDELETED(directive))
			directive.remove_uplink_from_teams(src)
	mind_ref = null
	completed_directive_names.Cut()
	announced_reputation_thresholds.Cut()
	infrared_baselines.Cut()
	return ..()

/datum/component/uplink/renegade/proc/attach_to_mind(datum/mind/new_mind)
	if(!new_mind || QDELETED(new_mind))
		return
	// Базовый implanting обнуляет owner при implant(target, null): восстанавливаем ключ до раннего выхода.
	if(!owner)
		owner = new_mind.key
		if(owner)
			LAZYINITLIST(GLOB.uplink_purchase_logs_by_key)
			if(GLOB.uplink_purchase_logs_by_key[owner])
				purchase_log = GLOB.uplink_purchase_logs_by_key[owner]
			else if(!purchase_log)
				purchase_log = new(owner, src)
	var/datum/mind/old_mind = resolve_mind()
	if(old_mind == new_mind && mind_ref?.resolve() == new_mind)
		return
	if(old_mind && old_mind != new_mind)
		UnregisterSignal(old_mind, list(COMSIG_MIND_TRANSFER, COMSIG_PARENT_QDELETING))
		for(var/datum/priority_directive/directive as anything in SSdirectives.active_directives)
			if(!QDELETED(directive))
				directive.remove_uplink_from_teams(src)
	mind_ref = WEAKREF(new_mind)
	RegisterSignal(new_mind, COMSIG_MIND_TRANSFER, PROC_REF(on_mind_transfer), override = TRUE)
	RegisterSignal(new_mind, COMSIG_PARENT_QDELETING, PROC_REF(on_mind_deleting), override = TRUE)

/datum/component/uplink/renegade/proc/on_mind_transfer(datum/mind/source, mob/new_character, mob/old_character)
	SIGNAL_HANDLER
	var/datum/mind/new_mind = new_character?.mind
	if(new_mind && new_mind != source)
		attach_to_mind(new_mind)

/datum/component/uplink/renegade/proc/on_mind_deleting(datum/source)
	SIGNAL_HANDLER
	mind_ref = null

/datum/component/uplink/renegade/proc/resolve_mind()
	RETURN_TYPE(/datum/mind)
	var/datum/mind/resolved = mind_ref?.resolve()
	if(resolved)
		return resolved
	// Запасной путь: имплант уже в теле носителя, но mind ещё не привязан.
	if(istype(parent, /obj/item/implant))
		var/obj/item/implant/implant = parent
		if(implant.imp_in?.mind)
			return implant.imp_in.mind
	return null

/datum/component/uplink/renegade/implanting(datum/source, list/arguments)
	..()

/obj/item/implant/uplink/renegade/implant(mob/living/target, mob/user, silent = FALSE, force = FALSE, preserve = FALSE)
	. = ..()
	if(. && target?.mind)
		var/datum/component/uplink/renegade/uplink = GetComponent(/datum/component/uplink/renegade)
		uplink?.attach_to_mind(target.mind)

/datum/component/uplink/renegade/new_implant(datum/source, datum/component/uplink/uplink)
	// Обычный аплинк не должен удалять отдельный имплант Renegade.
	return

/datum/component/uplink/renegade/proc/add_reputation(amount)
	var/old_reputation = reputation
	reputation = clamp(reputation + amount, RENEGADE_REPUTATION_EXCOMMUNICATED, renegade_get_reputation_cap())
	for(var/threshold in list(RENEGADE_REPUTATION_LOW, RENEGADE_REPUTATION_STANDARD, RENEGADE_REPUTATION_GOOD, RENEGADE_REPUTATION_EXCELLENT, RENEGADE_REPUTATION_ELITE, RENEGADE_REPUTATION_MAX))
		if(old_reputation < threshold && reputation >= threshold && !(threshold in announced_reputation_thresholds))
			announced_reputation_thresholds += threshold
			announce_reputation_threshold(threshold)
	var/datum/mind/owner_mind = resolve_mind()
	var/datum/antagonist/renegade/renegade = owner_mind?.has_antag_datum(/datum/antagonist/renegade)
	renegade?.check_ability_unlocks()

/datum/component/uplink/renegade/proc/announce_reputation_threshold(threshold)
	var/datum/mind/owner_mind = resolve_mind()
	var/mob/living/carbon/human/agent = owner_mind?.current
	if(!ishuman(agent))
		return
	var/datum/job/agent_job = agent.mind?.assigned_role ? SSjob.GetJob(agent.mind.assigned_role) : null
	var/agent_name = agent.real_name || "личность не установлена"
	var/agent_role = "должность не установлена"
	var/agent_species = agent.dna?.species?.name || "вид не установлен"
	var/agent_gender = agent.gender == MALE ? "мужского" : agent.gender == FEMALE ? "женского" : "неопределённого"
	var/agent_department = "неизвестного отдела"
	if(agent_job)
		if(agent_job.departments & DEPARTMENT_BITFLAG_COMMAND)
			agent_department = "командования"
		else if(agent_job.departments & DEPARTMENT_BITFLAG_SECURITY)
			agent_department = "службы безопасности"
		else if(agent_job.departments & DEPARTMENT_BITFLAG_ENGINEERING)
			agent_department = "инженерного отдела"
		else if(agent_job.departments & DEPARTMENT_BITFLAG_MEDICAL)
			agent_department = "медицинского отдела"
		else if(agent_job.departments & DEPARTMENT_BITFLAG_SCIENCE)
			agent_department = "научного отдела"
		else if(agent_job.departments & DEPARTMENT_BITFLAG_SUPPLY)
			agent_department = "отдела снабжения"
		else if(agent_job.departments & DEPARTMENT_BITFLAG_SERVICE)
			agent_department = "сервисного отдела"
	switch(agent.mind?.assigned_role)
		if("Assistant")
			agent_role = "помощник"
		if("Cargo Technician")
			agent_role = "техник снабжения"
		if("Shaft Miner")
			agent_role = "шахтёр"
		if("Quartermaster")
			agent_role = "квартирмейстер"
		if("Station Engineer")
			agent_role = "инженер станции"
		if("Atmospheric Technician")
			agent_role = "атмосферный техник"
		if("Scientist")
			agent_role = "учёный"
		if("Roboticist")
			agent_role = "робототехник"
		if("Medical Doctor")
			agent_role = "врач"
		if("Chemist")
			agent_role = "химик"
		if("Paramedic")
			agent_role = "парамедик"
		if("Janitor")
			agent_role = "уборщик"
		if("Chef", "Cook")
			agent_role = "повар"
		if("Bartender")
			agent_role = "бармен"
		if("Botanist")
			agent_role = "ботаник"
		if("Curator")
			agent_role = "куратор"
		if("Chaplain")
			agent_role = "капеллан"
		if("Mime")
			agent_role = "мим"
		if("Clown")
			agent_role = "клоун"
		if("Musician")
			agent_role = "музыкант"
	var/announcement
	switch(threshold)
		if(RENEGADE_REPUTATION_LOW)
			announcement = "Уважаемый персонал! ЦК получило сведения о враждебной активности на станции. Нарушитель может быть сотрудником [agent_department]. Проверьте личный состав отдела и сообщайте о подозрительной активности."
		if(RENEGADE_REPUTATION_STANDARD)
			announcement = "Внимание, персонал! Угроза подтверждена. По данным расследования, агент — сотрудник [agent_department], [agent_gender] пола. Службе безопасности следует проверить персонал по этим признакам."
		if(RENEGADE_REPUTATION_GOOD)
			announcement = "Расследование продвигается: разыскивается сотрудник [agent_department], [agent_gender] пола, вида «[agent_species]». Продолжайте проверку и сообщайте ЦК о подозрительных лицах."
		if(RENEGADE_REPUTATION_EXCELLENT)
			announcement = "Режим повышенной угрозы. Агент InteQ предположительно занимает должность «[agent_role]», имеет вид «[agent_species]» и относится к [agent_department]. Усильте патрулирование."
		if(RENEGADE_REPUTATION_ELITE)
			announcement = "ЦК установило личность оперативника InteQ: [agent_name], должность «[agent_role]», вид «[agent_species]», [agent_gender] пол, [agent_department]. Задержание подозреваемого — приоритетная задача."
		if(RENEGADE_REPUTATION_MAX)
			announcement = "КРИТИЧЕСКАЯ УГРОЗА. Оперативник InteQ [agent_name] подтверждён: должность «[agent_role]», вид «[agent_species]», [agent_gender] пол, [agent_department]. Центральное командование требует немедленной изоляции и задержания агента."
	if(announcement)
		priority_announce(announcement, "Центральное командование", has_important_message = TRUE)

// Baseline инфракрасного зрения для теплового зрения/оптики (способности PR #4659).
/datum/component/uplink/renegade/proc/capture_see_infrared_baseline(mob/living/carbon/owner_mob)
	if(owner_mob && !(owner_mob in infrared_baselines))
		infrared_baselines[owner_mob] = owner_mob.see_infrared

/datum/component/uplink/renegade/proc/refresh_see_infrared(mob/living/carbon/owner_mob)
	if(!owner_mob)
		return
	var/datum/antagonist/renegade/renegade = resolve_mind()?.has_antag_datum(/datum/antagonist/renegade)
	var/want_infrared = FALSE
	if(renegade)
		for(var/datum/action/innate/inteq_renegade_ability/ability as anything in renegade.granted_ability_datums)
			if(istype(ability, /datum/action/innate/inteq_renegade_ability/stealth/thermal_vision))
				var/datum/action/innate/inteq_renegade_ability/stealth/thermal_vision/thermal = ability
				want_infrared ||= thermal.active_thermal
			else if(istype(ability, /datum/action/innate/inteq_renegade_ability/stealth/optical_suite))
				var/datum/action/innate/inteq_renegade_ability/stealth/optical_suite/optical = ability
				want_infrared ||= optical.active_suite
	owner_mob.see_infrared = !!infrared_baselines[owner_mob] || want_infrared

// Снимает baseline при переносе тела/удалении аплинка, иначе список держит ссылку на моба.
/datum/component/uplink/renegade/proc/clear_see_infrared_baseline(mob/living/carbon/owner_mob)
	if(!owner_mob)
		return
	var/baseline = infrared_baselines[owner_mob]
	infrared_baselines -= owner_mob
	if(!QDELETED(owner_mob))
		owner_mob.see_infrared = baseline || FALSE

/datum/component/uplink/renegade/proc/get_item_reputation_requirement(datum/uplink_item/item)
	if(!item)
		return 0
	if(item.cost <= 6)
		return RENEGADE_REPUTATION_LOW
	if(item.cost <= 14)
		return RENEGADE_REPUTATION_STANDARD
	if(item.cost <= 22)
		return RENEGADE_REPUTATION_GOOD
	if(item.cost <= 30)
		return RENEGADE_REPUTATION_EXCELLENT
	if(item.cost <= 40)
		return RENEGADE_REPUTATION_ELITE
	if(item.cost <= 60)
		return RENEGADE_REPUTATION_MAX
	return RENEGADE_REPUTATION_MAX

/datum/component/uplink/renegade/is_uplink_item_visible_to_user(mob/user, datum/uplink_item/item)
	if(!..())
		return FALSE
	var/item_identifier = lowertext("[item.type] [item.name] [item.desc]")
	if(findtext(item_identifier, "syndie") || findtext(item_identifier, "syndicate") || findtext(item_identifier, "синдикат") || findtext(item_identifier, "gorlex") || findtext(item_identifier, "donk co"))
		return FALSE
	if(findtext(item_identifier, "mech") || findtext(item_identifier, "cyborg") || findtext(item_identifier, "anti-materiel") || findtext(item_identifier, "anti materiel") || findtext(item_identifier, "anti-material"))
		return FALSE
	if(reputation < get_item_reputation_requirement(item))
		return FALSE
	return TRUE

/datum/component/uplink/renegade/ui_interact(mob/user, datum/tgui/ui)
	if(!user?.mind || user.mind != resolve_mind() || !user.mind.has_antag_datum(/datum/antagonist/renegade))
		return
	active = TRUE
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RenegadeUplink", name)
		// Как в Bee: окно обновляется само, чтобы метки и таймеры директив были живыми.
		ui.set_autoupdate(TRUE)
		ui.open()

/datum/component/uplink/renegade/ui_assets(mob/user)
	. = ..()
	. += get_asset_datum(/datum/asset/simple/radar_assets)

/datum/component/uplink/renegade/ui_data(mob/user)
	if(!user?.mind || user.mind != resolve_mind() || !user.mind.has_antag_datum(/datum/antagonist/renegade))
		return list()
	. = ..()
	if(!islist(.))
		return
	var/datum/mind/owner_mind = resolve_mind()
	var/datum/antagonist/renegade/renegade = owner_mind?.has_antag_datum(/datum/antagonist/renegade)
	renegade?.check_ability_unlocks()
	.["reputation"] = reputation
	.["reputation_name"] = renegade_reputation_tier(reputation)
	.["reputation_progress"] = clamp(round(reputation / renegade_get_reputation_cap() * 100), 0, 100)
	.["completed_directives"] = completed_directive_names
	// Контракт окна BeeStation Uplink: координаты, время и цели лежат в корне data.
	var/list/directive_data = SSdirectives.get_uplink_data(src)
	.["time"] = directive_data["time"]
	if(directive_data["pos_x"] != null)
		.["pos_x"] = directive_data["pos_x"]
	if(directive_data["pos_y"] != null)
		.["pos_y"] = directive_data["pos_y"]
	if(directive_data["pos_z"] != null)
		.["pos_z"] = directive_data["pos_z"]
	.["objectives"] = directive_data["objectives"] || list()
	.["directive_flags"] = directive_flags
	.["recruit_available"] = has_perk("crew_recruit")
	.["recruit_offer_used"] = recruitment_offer_used()
	.["recruit_candidates"] = get_recruit_candidates(user)
	.["granted_abilities"] = renegade?.granted_abilities_ui || list()
	var/list/pending_choices_ui = list()
	if(renegade)
		for(var/unlock_key in renegade.pending_ability_choices)
			var/list/pending_choice = renegade.pending_ability_choices[unlock_key]
			var/list/candidates_ui = list()
			for(var/datum/action/innate/inteq_renegade_ability/candidate_type as anything in pending_choice["candidates"])
				candidates_ui += list(list(
					"name" = initial(candidate_type.name),
					"desc" = initial(candidate_type.desc),
					"type" = "[candidate_type]",
					"branch" = initial(candidate_type.ability_branch),
					"kind" = initial(candidate_type.ability_kind),
					"cooldown_seconds" = initial(candidate_type.ability_cooldown_seconds),
				))
			pending_choices_ui += list(list("threshold" = pending_choice["threshold"], "candidates" = candidates_ui))
	.["pending_ability_choices"] = pending_choices_ui

/datum/component/uplink/renegade/ui_act(action, params)
	var/mob/living/user = usr
	if(!user?.mind || user.mind != resolve_mind() || !user.mind.has_antag_datum(/datum/antagonist/renegade))
		return
	. = ..()
	if(.)
		return
	if(!active)
		return
	switch(action)
		if("directive_action")
			SSdirectives.directive_action(src, usr, params["directive_ref"])
			SStgui.update_uis(src)
			return TRUE
		if("recruit_action")
			if(params["subaction"] == "crew_recruit")
				recruit_crew(user, params["target_ref"])
			else if(params["subaction"] == "refresh_candidates")
				get_recruit_candidates(user)
			SStgui.update_uis(src)
			return TRUE
		if("choose_ability", "cancel_ability")
			var/datum/antagonist/renegade/renegade = resolve_mind()?.has_antag_datum(/datum/antagonist/renegade)
			if(!renegade)
				return FALSE
			var/success
			if(action == "choose_ability")
				success = renegade.choose_granted_ability(user, params["threshold"], params["type"])
			else
				success = renegade.cancel_granted_ability(user, params["threshold"])
			if(success)
				SStgui.update_uis(src)
			return success

/obj/item/implant/uplink/renegade
	name = "renegade uplink implant"
	desc = "Скрытый имплант с отдельным аплинком ренегата."
	starting_tc = RENEGADE_START_TC
	uplink_flag = UPLINK_TRAITORS
	uplink_type = /datum/component/uplink/renegade

/obj/item/implanter/uplink/renegade
	name = "implanter (renegade uplink)"
	imp_type = /obj/item/implant/uplink/renegade

// Адаптация предмета /tg/station: code/game/objects/items/devices/destabilizing_crystal.dm.
/obj/item/destabilizing_crystal
	name = "destabilizing crystal"
	desc = "Особый кристалл InteQ. Установите его на основной СМ с целостностью не ниже 80%, затем вызовите деламинацию. Сама установка не завершает операцию."
	icon = 'icons/obj/nuke_tools.dmi'
	icon_state = "supermatter_sliver"
	w_class = WEIGHT_CLASS_NORMAL
	flags_1 = CONDUCT_1
	var/datum/weakref/operation_ref

/obj/item/destabilizing_crystal/Initialize(mapload, datum/objective/renegade/final_operation/crystal/operation)
	. = ..()
	if(!QDELETED(operation))
		operation_ref = WEAKREF(operation)

/obj/item/destabilizing_crystal/Destroy()
	operation_ref = null
	return ..()

/obj/item/destabilizing_crystal/proc/can_install(obj/machinery/power/supermatter_crystal/engine, mob/living/user)
	if(QDELETED(src) || QDELETED(engine) || QDELETED(user) || user.incapacitated() || !user.is_holding(src) || !engine.Adjacent(user))
		return FALSE
	var/datum/objective/renegade/final_operation/crystal/operation = operation_ref?.resolve()
	var/datum/antagonist/renegade/agent = user.mind?.has_antag_datum(/datum/antagonist/renegade)
	if(!operation || !agent || operation.owner != user.mind || !(operation in agent.objectives) || operation.cascade_started)
		to_chat(user, span_warning("Кристалл не авторизован для вашей операции."))
		return FALSE
	if(!engine.is_main_engine || !is_station_level(engine.z) || !engine.takes_damage || !engine.processes)
		to_chat(user, span_warning("Кристалл можно установить только на действующий основной СМ станции."))
		return FALSE
	if(engine.final_countdown || engine.get_integrity() < RENEGADE_SUPERMATTER_MIN_INTEGRITY)
		to_chat(user, span_warning("Для установки требуется стабильный СМ с целостностью не ниже [RENEGADE_SUPERMATTER_MIN_INTEGRITY]%."))
		return FALSE
	if(engine.renegade_crystal_operation_ref?.resolve())
		to_chat(user, span_warning("На этот СМ уже установлен особый кристалл."))
		return FALSE
	return TRUE

/obj/item/destabilizing_crystal/proc/install_on(obj/machinery/power/supermatter_crystal/engine, mob/living/user)
	if(!can_install(engine, user))
		return
	to_chat(user, span_notice("Вы начинаете устанавливать кристалл InteQ на СМ..."))
	if(!do_after(user, 5 SECONDS, target = engine) || !can_install(engine, user))
		return
	var/datum/objective/renegade/final_operation/crystal/operation = operation_ref.resolve()
	if(!user.transferItemToLoc(src, engine))
		return
	engine.renegade_crystal_operation_ref = WEAKREF(operation)
	engine.investigate_log("Кристалл InteQ установлен [key_name(user)].", INVESTIGATE_SUPERMATTER)
	to_chat(user, span_notice("Кристалл установлен. Для завершения операции доведите этот СМ до деламинации."))
	qdel(src)

// Одноразовый вызов подкрепления InteQ на финальной операции.
/datum/antagonist/nukeop/leader/renegade
	nukeop_outfit = /datum/outfit/inteq/leader/renegade

/datum/outfit/inteq/leader/renegade
	r_hand = /obj/item/nuclear_challenge/renegade

/obj/item/nuclear_challenge/renegade
	desc = "Позволяет командиру отряда InteQ объявить войну станции с оперативной базы."
	war_declaration_time_limit = INFINITY

/obj/item/nuclear_challenge/renegade/check_allowed(mob/living/user)
	if(!user?.mind)
		return FALSE
	if(!user.mind.has_antag_datum(/datum/antagonist/nukeop/leader/renegade))
		to_chat(user, span_warning("Объявить войну может только командир отряда InteQ."))
		return FALSE
	if(SSshuttle.emergency && !EMERGENCY_IDLE_OR_RECALLED)
		to_chat(user, span_warning("Нельзя объявить войну при начавшейся эвакуации. Сначала необходимо отозвать эвакуационный шаттл."))
		return FALSE
	return ..()

/obj/item/antag_spawner/nuke_ops/renegade
	name = "InteQ reinforcement beacon"
	desc = "Одноразовый маяк для вызова отряда из пяти оперативников InteQ."
	var/is_polling = FALSE

/obj/item/antag_spawner/nuke_ops/renegade/attack_self(mob/user)
	if(!check_renegade_usability(user))
		return
	is_polling = TRUE
	to_chat(user, span_notice("Маяк активирован. Ищем пятерых добровольцев среди призраков..."))
	var/datum/game_mode/nuclear/nuclear_mode = new
	var/list/candidates = pollGhostCandidates(
		"Желаете войти в отряд подкрепления ядерных оперативников InteQ?",
		ROLE_OPERATIVE,
		nuclear_mode,
		ROLE_OPERATIVE,
		RENEGADE_REINFORCEMENT_POLL_TIME,
		POLL_IGNORE_SYNDICATE,
		minimum_required = RENEGADE_REINFORCEMENT_OPERATIVE_COUNT,
	)
	qdel(nuclear_mode)
	if(QDELETED(src))
		return
	is_polling = FALSE
	if(!check_renegade_usability(user))
		return
	var/list/chosen_candidates = list()
	shuffle_inplace(candidates)
	for(var/mob/dead/observer/candidate in candidates)
		if(QDELETED(candidate) || !candidate.client || !candidate.mind || LAZYLEN(candidate.mind.antag_datums))
			continue
		chosen_candidates += candidate
		if(length(chosen_candidates) >= RENEGADE_REINFORCEMENT_OPERATIVE_COUNT)
			break
	if(length(chosen_candidates) < RENEGADE_REINFORCEMENT_OPERATIVE_COUNT)
		to_chat(user, span_warning("Не набралось пяти доступных добровольцев. Маяк можно использовать позже."))
		return
	used = TRUE
	var/turf/spawn_turf = get_turf(src)
	var/datum/team/nuclear/reinforcement_team
	var/list/datum/mind/spawned_minds = list()
	for(var/index in 1 to RENEGADE_REINFORCEMENT_OPERATIVE_COUNT)
		var/mob/dead/observer/candidate = chosen_candidates[index]
		if(QDELETED(candidate) || !candidate.client)
			continue
		var/mob/living/carbon/human/reinforcement = new(spawn_turf)
		candidate.client.prefs.copy_to(reinforcement)
		reinforcement.key = candidate.key
		reinforcement.mind.assigned_role = ROLE_OPERATIVE
		var/datum/antagonist/nukeop/reinforcement_role
		if(!reinforcement_team)
			reinforcement_role = new /datum/antagonist/nukeop/leader/renegade
		else
			reinforcement_role = new
		var/datum/antagonist/nukeop/added_role = reinforcement.mind.add_antag_datum(reinforcement_role, reinforcement_team)
		if(!added_role)
			qdel(reinforcement_role)
			qdel(reinforcement)
			continue
		if(!reinforcement_team)
			reinforcement_team = added_role.nuke_team
		spawned_minds += reinforcement.mind
	if(length(spawned_minds) != RENEGADE_REINFORCEMENT_OPERATIVE_COUNT)
		message_admins("Финальное подкрепление InteQ создало [length(spawned_minds)] из [RENEGADE_REINFORCEMENT_OPERATIVE_COUNT] оперативников.")
		return
	var/datum/antagonist/renegade/renegade = user.mind.has_antag_datum(/datum/antagonist/renegade)
	if(renegade)
		renegade.renegade_nuke_reinforcements_called = TRUE
	to_chat(user, span_notice("На оперативную базу прибыл отряд InteQ из пяти нуклеопсов. Командир может объявить войну."))
	do_sparks(4, TRUE, src)
	qdel(src)

/obj/item/antag_spawner/nuke_ops/renegade/proc/check_renegade_usability(mob/user)
	if(!user?.mind)
		return FALSE
	if(!user.onSyndieBase() || !onSyndieBase())
		to_chat(user, span_warning("Маяк вызова подкрепления работает только на оперативной базе InteQ."))
		return FALSE
	if(used || is_polling)
		to_chat(user, span_warning("Маяк уже активен или использован."))
		return FALSE
	if(!user.mind.has_antag_datum(/datum/antagonist/renegade))
		to_chat(user, span_warning("СБОЙ АУТЕНТИФИКАЦИИ. ДОСТУП ЗАПРЕЩЁН."))
		return FALSE
	if(!has_renegade_final_operation(user.mind, /datum/objective/renegade/final_operation/reinforcement))
		to_chat(user, span_warning("Командование InteQ не санкционировало вызов подкрепления."))
		return FALSE
	return TRUE

/obj/item/antag_spawner/nuke_ops/renegade/check_usability(mob/user)
	return check_renegade_usability(user)

/obj/item/renegade_beacon
	name = "renegade beacon"
	desc = "Портативный маяк для скрытой установки в технических туннелях станции."
	icon = 'icons/obj/warp_beacon.dmi'
	icon_state = "warp_beacon"
	w_class = WEIGHT_CLASS_SMALL
	var/datum/priority_directive/deploy_beacon/directive

/obj/item/renegade_beacon/Initialize(mapload, datum/priority_directive/deploy_beacon/new_directive)
	. = ..()
	directive = new_directive

/obj/item/renegade_beacon/Destroy()
	directive = null
	return ..()

/obj/item/renegade_beacon/attack_self(mob/user)
	// Проверка как в Bee (can_deploy): только владелец с разумом, директива жива, маяка ещё нет, место рядом с центром.
	if(!directive || QDELETED(directive))
		qdel(src)
		return
	if(!user.mind)
		to_chat(user, span_warning("Вы не понимаете, что делать с этим маяком."))
		return
	if(directive.deployed_beacon && !QDELETED(directive.deployed_beacon))
		to_chat(user, span_warning("Маяк уже активен. Найдите его и смените частоту взаимодействия."))
		return
	var/turf/place = get_turf(user)
	if(!place || !directive.center_turf || place.z != directive.center_turf.z || get_dist(place, directive.center_turf) > 5)
		to_chat(user, span_warning("Слишком далеко от места установки. Проверьте метку в аплинке."))
		return
	var/obj/structure/renegade_beacon/beacon = new(place, directive)
	beacon.on_deployed(directive, user)
	qdel(src)

// Структура маяка из Bee: частота команды, 4 минуты до соединения, смена частоты кликом.
GLOBAL_LIST_EMPTY(renegade_beacons)

/obj/structure/renegade_beacon
	name = "renegade beacon"
	desc = "Передатчик, который нужно удержать, пока он не установит соединение. Частоту можно сменить кликом."
	icon = 'icons/obj/warp_beacon.dmi'
	icon_state = "warp_beacon"
	density = TRUE
	anchored = TRUE
	max_integrity = 150
	resistance_flags = FIRE_PROOF | ACID_PROOF
	var/current_frequency = 0
	var/time_left = 4 MINUTES
	var/spam_cooldown = 0
	var/datum/priority_directive/deploy_beacon/directive

/obj/structure/renegade_beacon/Initialize(mapload, datum/priority_directive/deploy_beacon/new_directive)
	. = ..()
	directive = new_directive
	GLOB.renegade_beacons |= src

/obj/structure/renegade_beacon/proc/on_deployed(datum/priority_directive/deploy_beacon/new_directive, mob/user)
	directive = new_directive
	if(user?.mind)
		var/datum/component/uplink/renegade/uplink = get_renegade_uplink_for_mind(user.mind)
		var/datum/directive_team/team = uplink ? directive.get_team(uplink) : null
		current_frequency = team ? team.data["code"] : rand(0, 8)
	else
		current_frequency = rand(0, 8)
	directive.deployed_beacon = src
	directive.on_beacon_planted(current_frequency)
	START_PROCESSING(SSobj, src)

/obj/structure/renegade_beacon/process(delta_time)
	if(!directive || QDELETED(directive))
		qdel(src)
		return PROCESS_KILL
	if(time_left <= 0)
		var/datum/priority_directive/deploy_beacon/completed_directive = directive
		var/completed_frequency = current_frequency
		if(completed_directive && !QDELETED(completed_directive))
			completed_directive.complete(completed_frequency)
		if(!QDELETED(src))
			establish_connection()
			if(!QDELETED(src))
				qdel(src)
		return PROCESS_KILL
	time_left -= delta_time * 1 SECONDS
	directive.update_time(time_left)
	return NONE

/obj/structure/renegade_beacon/attack_hand(mob/user)
	if(!user?.mind || time_left <= 0)
		return
	var/datum/component/uplink/renegade/uplink = get_renegade_uplink_for_mind(user.mind)
	if(!uplink || !directive || !directive.get_team(uplink))
		to_chat(user, span_warning("Вы не понимаете, что делать с этим маяком."))
		return
	if(spam_cooldown > world.time)
		to_chat(user, span_warning("Маяку нужно ещё [DisplayTimeText(spam_cooldown - world.time)] перед сменой частоты."))
		return
	var/new_num = tgui_input_number(user, "Частота маяка (0-8)", "Маяк ренегата", current_frequency, 8, 0)
	if(QDELETED(src) || time_left <= 0 || QDELETED(user) || !user?.mind || !Adjacent(user))
		return
	uplink = get_renegade_uplink_for_mind(user.mind)
	if(!uplink || uplink.resolve_mind() != user.mind || !directive || QDELETED(directive) || !directive.get_team(uplink))
		return
	if(spam_cooldown > world.time)
		to_chat(user, span_warning("Маяку нужно ещё [DisplayTimeText(spam_cooldown - world.time)] перед сменой частоты."))
		return
	if(isnull(new_num))
		return
	new_num = round(clamp(new_num, 0, 8))
	spam_cooldown = world.time + 10 SECONDS
	update_frequency(new_num)

/obj/structure/renegade_beacon/proc/update_frequency(new_frequency)
	var/old_freq = current_frequency
	current_frequency = new_frequency
	if(!directive || QDELETED(directive))
		return
	if(time_left < 30 SECONDS)
		time_left = 30 SECONDS
	directive.beacon_colour_update(old_freq, current_frequency, time_left)

/obj/structure/renegade_beacon/proc/establish_connection()
	// Разбрасывает валюту CR вокруг и взрывается самоликвидатором.
	var/turf/origin = get_turf(src)
	var/list/turf/throw_target_turfs = list()
	for(var/turf/candidate in view(6, origin))
		throw_target_turfs += candidate
	if(!length(throw_target_turfs))
		return
	for(var/i in 1 to rand(3, 6))
		var/turf/tc_turf = pick(throw_target_turfs)
		var/sanity = 500
		while(isclosedturf(tc_turf) && sanity-- > 0)
			tc_turf = pick(throw_target_turfs)
		var/obj/item/stack/telecrystal/inteq/telecrystal = new(tc_turf, 1)
		telecrystal.pixel_x = 32 * (origin.x - tc_turf.x)
		telecrystal.pixel_y = 32 * (origin.y - tc_turf.y)
		animate(telecrystal, time = 5, pixel_x = 0, pixel_y = 0)
	balloon_alert_to_viewers("Маяк устанавливает соединение и запускает самоликвидацию!")
	playsound(src, 'sound/items/timer.ogg', 100)
	explosion(src, 0, 0, 4, 6)

/obj/structure/renegade_beacon/Destroy()
	GLOB.renegade_beacons -= src
	if(directive && !QDELETED(directive))
		directive.beacon_broken()
	directive = null
	return ..()

/obj/item/storage/deaddrop_box
	name = "sealed crate"
	desc = "Тяжёлый ящик с магнитным замком. Вскроется сам, когда директива будет завершена."
	icon = 'icons/obj/storage.dmi'
	icon_state = "box"
	w_class = WEIGHT_CLASS_BULKY
	obj_flags = INDESTRUCTIBLE

/obj/item/storage/deaddrop_box/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.locked = TRUE
	STR.max_w_class = WEIGHT_CLASS_BULKY
	STR.max_combined_w_class = 100

/obj/item/storage/deaddrop_box/proc/unlock()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	if(STR)
		STR.locked = FALSE
	obj_flags &= ~INDESTRUCTIBLE
	playsound(src, 'sound/machines/boltsup.ogg', 40, extrarange = -SOUND_RANGE + 3)

/datum/component/renegade_poisoned_item
	dupe_mode = COMPONENT_DUPE_UNIQUE

/datum/component/renegade_poisoned_item/Initialize()
	. = ..()
	if(!isitem(parent))
		return COMPONENT_INCOMPATIBLE
	RegisterSignal(parent, COMSIG_ITEM_PICKUP, PROC_REF(on_pickup))

/datum/component/renegade_poisoned_item/proc/on_pickup(obj/item/source, mob/taker)
	SIGNAL_HANDLER
	var/mob/living/carbon/picker = taker
	if(!picker || !isliving(picker))
		return
	if(picker.get_item_by_slot(ITEM_SLOT_GLOVES))
		return
	if(picker.reagents)
		picker.reagents.add_reagent(/datum/reagent/toxin/cyanide, 15)
		to_chat(picker, span_danger("Что-то жжёт кожу после прикосновения к [source]!"))
	qdel(src)

/datum/component/renegade_poisoned_item/Destroy()
	if(parent && !QDELETED(parent))
		UnregisterSignal(parent, COMSIG_ITEM_PICKUP)
	return ..()

/obj/item/poison_paper
	name = "poison-soaked paper"
	desc = "Лист, пропитанный смертельным составом. Примените его к указанному предмету."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "paper"
	w_class = WEIGHT_CLASS_TINY
	var/datum/priority_directive/poison/directive
	var/target_type

/obj/item/poison_paper/Initialize(mapload, datum/priority_directive/poison/new_directive, new_target_type)
	. = ..()
	directive = new_directive
	target_type = new_target_type

/obj/item/poison_paper/Destroy()
	directive = null
	return ..()

/obj/item/poison_paper/afterattack(atom/target, mob/user, proximity)
	. = ..()
	if(!proximity || !directive || QDELETED(directive) || !target_type)
		return
	if(!istype(target, target_type))
		user.balloon_alert(user, "неподходящая цель")
		return
	// Как в Bee: бумага шлёт сигнал применения, директива решает исход и вешает эффект на предмет.
	SEND_SIGNAL(src, COMSIG_POISON_PAPER_APPLIED, target, user)
	to_chat(user, span_notice("Яд нанесён на [target]."))
	qdel(src)

/obj/item/storage/backpack/satchel/flat/empty
	name = "renegade dead drop"
	desc = "Плоская сумка, спрятанная в технических туннелях."
/obj/item/storage/backpack/satchel/flat/empty/PopulateContents()
	return

/obj/item/storage/backpack/satchel/flat/secret/renegade
	name = "renegade dead drop"
	desc = "Плоская сумка, спрятанная под плиткой пола."

/obj/item/storage/backpack/satchel/flat/secret/renegade/PopulateContents()
	return

/obj/item/paper/renegade_deaddrop
	name = "dead drop note"
	desc = "Короткая инструкция от куратора."
/obj/item/paper/renegade_deaddrop/New(loc, text)
	..()
	if(text)
		add_raw_text(text)
