/datum/antagonist/changeling
	var/evolution_biomass = 0
	var/evolution_stage = 0
	var/evolution_active = FALSE
	var/evolution_level = 1
	var/harvest_uses = 0
	COOLDOWN_DECLARE(evolution_absorb_cd)
	COOLDOWN_DECLARE(evolution_extract_cd)
	var/static/evolution_harvest_limit = 10
	// При поглощении только новой ДНК стадии открываются на 2-й, 4-й и 7-й жертве.
	var/static/list/evolution_level_thresholds = list(0, 20, 60, 140, 220, 300, 900, 1500, 2400, 3600)
	var/static/list/evolution_level_multipliers = list(1, 2, 4, 8, 16, 32, 64, 128, 256, 512)
	var/static/list/evolution_stage_by_level = list(0, 0, 1, 1, 1, 2, 2, 2, 2, 3)
	var/static/list/changeling_evolution_stages = list(
		list(
			"name" = "Личинка",
			"biomass" = 0,
			"chem_storage" = 50,
			"genome" = 0,
			"resistance" = 0,
			"rip_chance" = 0,
			"regen" = 0,
			"acid_blood" = FALSE,
			"apex" = FALSE,
			"powers" = list(
				/datum/action/changeling/mimicvoice,
			),
			"announce_title" = null,
			"announce_text" = null,
			"announce_sound" = null,
		),
		list(
			"name" = "Охотник",
			"biomass" = 60,
			"chem_storage" = 75,
			"genome" = 3,
			"resistance" = 25,
			"rip_chance" = 0,
			"regen" = 0,
			"acid_blood" = FALSE,
			"apex" = FALSE,
			"powers" = list(
				/datum/action/changeling/weapon/arm_blade,
				/datum/action/changeling/chameleon_skin,
				/datum/action/changeling/digitalcamo,
				/datum/action/changeling/transform,
				/datum/action/changeling/hunter_form,
			),
			"announce_title" = "Центральное Командование",
			"announce_text" = "Внимание экипажу станции. Сканеры зафиксировали генетическую аномалию в вашем секторе. Персоналу надлежит сохранять бдительность и немедленно сообщать службе безопасности о подозрительных личностях.",
			"announce_sound" = 'sound/announcer/classic/attention.ogg',
		),
		list(
			"name" = "Хищник",
			"biomass" = 300,
			"chem_storage" = 100,
			"genome" = 3,
			"resistance" = 50,
			"rip_chance" = 45,
			"regen" = 3,
			"acid_blood" = TRUE,
			"apex" = FALSE,
			"powers" = list(
				/datum/action/changeling/weapon/tentacle,
				/datum/action/changeling/suit/armor,
				/datum/action/changeling/fleshmend,
				/datum/action/changeling/adrenaline,
			),
			"announce_title" = "ВНИМАНИЕ: БИОЛОГИЧЕСКАЯ УГРОЗА 3-ГО УРОВНЯ",
			"announce_text" = "Подтверждено присутствие чужеродной формы жизни, развившейся до стадии активного хищника. Службе безопасности разрешено применение летальной силы. Персоналу рекомендуется избегать одиночных перемещений по станции.",
			"announce_sound" = 'sound/announcer/classic/attention.ogg',
		),
		list(
			"name" = "Апекс",
			"biomass" = 3600,
			"chem_storage" = 125,
			"genome" = 3,
			"resistance" = 85,
			"rip_chance" = 100,
			"regen" = 3,
			"acid_blood" = TRUE,
			"apex" = TRUE,
			"powers" = list(
				/datum/action/changeling/bio_shmat,
				/datum/action/changeling/resonant_shriek,
				/datum/action/changeling/spiders,
			),
			"announce_title" = "ВНИМАНИЕ: БИОЛОГИЧЕСКАЯ УГРОЗА 5-ГО УРОВНЯ",
			"announce_text" = "Обнаружена финальная форма чужеродного организма. Носитель подлежит уничтожению огнём любой ценой. Стандартное оружие малоэффективно: применяйте зажигательные средства и не дайте особи скрыться.",
			"announce_sound" = 'sound/misc/airraid.ogg',
		),
	)

/datum/antagonist/changeling/proc/evolution_allowed()
	return TRUE

/datum/antagonist/changeling/proc/is_evolution_round()
	if(!evolution_allowed())
		return FALSE
	return GLOB.master_mode in list(
		"dynamic",
		ROUNDTYPE_DYNAMIC,
		ROUNDTYPE_DYNAMIC_MEDIUM,
		ROUNDTYPE_DYNAMIC_HARD,
		ROUNDTYPE_DYNAMIC_TEAMBASED,
	)

/datum/antagonist/changeling/proc/get_evolution_stage_data(stage_index)
	return changeling_evolution_stages[clamp(stage_index, 1, changeling_evolution_stages.len)]

/datum/antagonist/changeling/proc/get_evolution_stage_name()
	var/list/stage_data = get_evolution_stage_data(evolution_stage + 1)
	return stage_data["name"]

/datum/antagonist/changeling/proc/get_next_evolution_biomass()
	if(evolution_level >= evolution_level_thresholds.len)
		return null
	return evolution_level_thresholds[evolution_level + 1]

/datum/antagonist/changeling/proc/register_evolution_harvest(base_amount)
	if(!evolution_active)
		return
	harvest_uses++
	add_evolution_biomass(base_amount * evolution_level_multipliers[evolution_level])

/datum/antagonist/changeling/proc/evolution_power_stage(power_type)
	for(var/stage_index in 1 to changeling_evolution_stages.len)
		var/list/stage_data = changeling_evolution_stages[stage_index]
		if(power_type in stage_data["powers"])
			return stage_index - 1
	return -1

/datum/antagonist/changeling/proc/evolution_fire_blocks_healing(mob/living/user)
	if(!evolution_active || !user.on_fire)
		return FALSE
	var/list/stage_data = get_evolution_stage_data(evolution_stage + 1)
	return stage_data["apex"]

/datum/antagonist/changeling/proc/grant_evolution_power(power_path, apply_loudness)
	for(var/datum/action/changeling/owned_power in purchasedpowers)
		if(owned_power.type == power_path)
			return
	var/datum/action/changeling/new_power = new power_path()
	purchasedpowers += new_power
	var/mob/living/simple_animal/hostile/changeling_hunter/hunter = owner.current
	if(istype(hunter) && !QDELETED(hunter.stored_changeling))
		new_power.on_purchase(hunter.stored_changeling)
	else
		new_power.on_purchase(owner.current)
	if(apply_loudness)
		account_power_loudness(new_power)

/datum/antagonist/changeling/proc/grant_evolution_powers(stage_index, apply_loudness)
	var/list/stage_data = get_evolution_stage_data(stage_index + 1)
	for(var/power_path in stage_data["powers"])
		grant_evolution_power(power_path, apply_loudness)

/datum/antagonist/changeling/proc/refresh_evolution_component()
	var/mob/living/carbon/human/host = owner?.current
	if(!ishuman(host))
		return
	var/datum/component/changeling_evolution/component = host.GetComponent(/datum/component/changeling_evolution)
	if(component)
		component.refresh_evolution()
	else if(evolution_active)
		host.AddComponent(/datum/component/changeling_evolution, src)

/datum/antagonist/changeling/proc/apply_evolution_stage(new_stage)
	evolution_stage = new_stage
	var/list/stage_data = get_evolution_stage_data(new_stage + 1)
	chem_storage = stage_data["chem_storage"]
	chem_charges = min(chem_charges, chem_storage)
	geneticpoints += stage_data["genome"]
	maxgeneticpoints += stage_data["genome"]
	grant_evolution_powers(new_stage, TRUE)
	refresh_evolution_component()
	var/mob/living/user = owner?.current
	if(istype(user, /mob/living/simple_animal/hostile/changeling_hunter))
		var/mob/living/simple_animal/hostile/changeling_hunter/hunter = user
		hunter.upgrade_hunter(new_stage)
	if(user)
		var/list/power_names = list()
		for(var/power_path in stage_data["powers"])
			var/datum/action/changeling/power_sample = power_path
			power_names += initial(power_sample.name)
		to_chat(user, span_boldnotice("Эволюция: стадия «[stage_data["name"]]». Новые способности: [jointext(power_names, ", ")]."))
		user.playsound_local(get_turf(user), 'sound/effects/lingreadapt.ogg', 100, FALSE, pressure_affected = FALSE)
	if(stage_data["announce_text"])
		priority_announce(stage_data["announce_text"], stage_data["announce_title"], stage_data["announce_sound"])

/datum/antagonist/changeling/proc/add_evolution_biomass(amount)
	if(!evolution_active || !isnum(amount) || amount <= 0)
		return
	evolution_biomass += amount
	sync_evolution_progress()

/datum/antagonist/changeling/proc/sync_evolution_progress()
	if(!evolution_active)
		return
	while(evolution_level < evolution_level_thresholds.len)
		var/next_threshold = evolution_level_thresholds[evolution_level + 1]
		if(evolution_biomass < next_threshold)
			break
		evolution_level++
		var/new_stage = evolution_stage_by_level[evolution_level]
		if(new_stage > evolution_stage)
			apply_evolution_stage(new_stage)
		else
			var/mob/living/user = owner?.current
			if(user)
				to_chat(user, span_boldnotice("Уровень эволюции повышен до [evolution_level]."))
	var/mob/living/user = owner?.current
	if(user)
		to_chat(user, span_notice("Биомасса: [evolution_biomass]. Уровень: [evolution_level]. Стадия: [get_evolution_stage_name()]."))
	SStgui.update_uis(src)
	if(cellular_emporium)
		SStgui.update_uis(cellular_emporium)

/datum/antagonist/changeling/proc/initialize_evolution(enabled)
	evolution_active = enabled
	evolution_stage = initial(evolution_stage)
	evolution_biomass = initial(evolution_biomass)
	evolution_level = initial(evolution_level)
	if(evolution_active)
		var/list/stage_data = get_evolution_stage_data(1)
		chem_storage = stage_data["chem_storage"]
		chem_charges = min(chem_charges, chem_storage)

/datum/antagonist/changeling/on_gain()
	initialize_evolution(is_evolution_round())
	harvest_uses = 0
	. = ..()

/datum/antagonist/changeling/on_removal()
	. = ..()
	evolution_active = FALSE

/datum/antagonist/changeling/reset_powers()
	. = ..()
	if(evolution_active)
		for(var/stage_pos in 0 to evolution_stage)
			grant_evolution_powers(stage_pos, FALSE)

/datum/antagonist/changeling/power_refusal(datum/action/changeling/ability)
	if(evolution_active)
		return "В этой форме способности выдаются эволюцией по стадиям, эмпориум недоступен."
	return null

/datum/antagonist/changeling/apply_innate_effects()
	. = ..()
	if(evolution_active)
		refresh_evolution_component()

/datum/antagonist/changeling/remove_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/carbon/human/host = mob_override || owner?.current
	if(ishuman(host))
		var/datum/component/changeling_evolution/component = host.GetComponent(/datum/component/changeling_evolution)
		if(component)
			qdel(component)

/datum/antagonist/changeling/training/evolution_allowed()
	return FALSE
