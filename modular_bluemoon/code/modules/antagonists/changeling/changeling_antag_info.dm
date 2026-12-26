#define CHANGELING_PANEL_LIMIT 5

/datum/antagonist/changeling
	ui_name = "AntagInfoChangeling"
	// Храним типы, чтобы выбор переживал смену тела и повторную выдачу способностей.
	var/list/human_panel = list(
		/datum/action/changeling/absorbDNA,
		/datum/action/changeling/sting/extract_dna,
		/datum/action/changeling/fakedeath,
		/datum/action/changeling/regenerate,
		/datum/action/changeling/transform,
	)
	var/list/hunter_panel = list(
		/datum/action/cooldown/changeling_hunter/scent,
		/datum/action/cooldown/changeling_hunter/echo,
		/datum/action/cooldown/changeling_hunter/pounce,
		/datum/action/cooldown/changeling_hunter/slam,
		/datum/action/cooldown/changeling_hunter/spit/toxic,
	)

/datum/antagonist/changeling/training
	ui_name = null

/datum/antagonist/changeling/xenobio
	ui_name = null

/datum/action/changeling/ShowTo(mob/viewer)
	var/datum/antagonist/changeling/ling = viewer.mind?.has_antag_datum(/datum/antagonist/changeling)
	if(ling?.ui_name && viewer == owner && !istype(src, /datum/action/changeling/humanform) && !(type in ling.human_panel))
		return
	return ..()

/datum/action/cooldown/changeling_hunter/ShowTo(mob/viewer)
	var/datum/antagonist/changeling/ling = viewer.mind?.has_antag_datum(/datum/antagonist/changeling)
	if(ling?.ui_name && viewer == owner && !(type in ling.hunter_panel))
		return
	return ..()

/datum/antagonist/changeling/proc/panel_actions(mob/host)
	var/list/available = list()
	var/action_type = istype(host, /mob/living/simple_animal/hostile/changeling_hunter) ? /datum/action/cooldown/changeling_hunter : /datum/action/changeling
	for(var/datum/action/power as anything in host.actions)
		if(istype(power, action_type) && !QDELETED(power) && power.owner == host && !istype(power, /datum/action/changeling/humanform))
			available[power.type] = power
	return available

/datum/antagonist/changeling/proc/refresh_panel(mob/host)
	if(!host.hud_used || !ui_name)
		return
	var/list/available = panel_actions(host)
	var/list/panel = istype(host, /mob/living/simple_animal/hostile/changeling_hunter) ? hunter_panel : human_panel
	for(var/path in available)
		var/datum/action/power = available[path]
		var/atom/movable/screen/movable/action_button/button = power.viewers[host.hud_used]
		if(path in panel)
			if(!button)
				power.ShowTo(host)
			continue
		if(!button)
			continue
		// Убираем только кнопку: Remove снял бы эффекты и подписки способности.
		if(host.click_intercept == power)
			host.click_intercept = null
		if(chosen_sting == power && host.hud_used.lingstingdisplay)
			chosen_sting.unset_sting(host)
		qdel(button)

/datum/antagonist/changeling/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || action != "toggle_panel_power")
		return
	var/mob/host = ui.user
	if(!ui_name || QDELETED(host) || host != usr || host != owner?.current || host.mind != owner || !host.hud_used || !istext(params["id"]) || length(params["id"]) > 64)
		return FALSE
	var/list/available = panel_actions(host)
	var/list/panel = istype(host, /mob/living/simple_animal/hostile/changeling_hunter) ? hunter_panel : human_panel
	for(var/path in available)
		var/datum/action/power = available[path]
		if(REF(power) != params["id"])
			continue
		if(path in panel)
			panel -= path
		else
			// После смены набора способностей старые типы не должны занимать места.
			for(var/old_path in panel.Copy())
				if(!(old_path in available))
					panel -= old_path
			if(length(panel) >= CHANGELING_PANEL_LIMIT)
				return FALSE
			panel += path
		refresh_panel(host)
		return TRUE
	return FALSE

/datum/antagonist/changeling/proc/restore_info_button(mob/host)
	if(!ui_name || QDELETED(host) || host != owner?.current)
		return
	// Цель действия привязана к телу: при удалении старого тела кнопка удалится вместе с ним.
	if(!QDELETED(info_button) && info_button.target != host)
		QDEL_NULL(info_button)
	if(QDELETED(info_button))
		info_button = new(host, src)
	info_button.Grant(host)
	refresh_panel(host)

/datum/antagonist/changeling/on_body_transfer(mob/living/old_body, mob/living/new_body)
	. = ..()
	restore_info_button(new_body)

/datum/antagonist/changeling/ui_data(mob/user)
	var/list/data = list()
	var/list/buttons = list()
	var/is_hunter = istype(user, /mob/living/simple_animal/hostile/changeling_hunter)
	if(user == owner?.current && user.mind == owner)
		var/list/available = panel_actions(user)
		var/list/panel = is_hunter ? hunter_panel : human_panel
		for(var/path in available)
			var/datum/action/power = available[path]
			buttons += list(list("id" = REF(power), "name" = power.name, "selected" = (path in panel)))
	data["panel_buttons"] = buttons
	data["panel_limit"] = CHANGELING_PANEL_LIMIT
	data["hunter_form"] = is_hunter
	data["changeling_id"] = changelingID
	data["objectives"] = get_objectives()
	var/list/owned_powers = list()
	for(var/datum/action/changeling/power in purchasedpowers)
		owned_powers += power.name
	data["owned_powers"] = owned_powers
	data["evolution_active"] = evolution_active
	data["biomass"] = evolution_biomass
	data["stage_index"] = evolution_stage + 1
	data["stage_name"] = evolution_active ? get_evolution_stage_name() : null
	data["next_biomass"] = evolution_active ? get_next_evolution_biomass() : null
	data["evolution_level"] = evolution_level
	data["harvest_multiplier"] = evolution_level_multipliers[evolution_level]
	data["harvest_uses"] = harvest_uses
	data["harvest_limit"] = evolution_harvest_limit
	data["chem_charges"] = round(chem_charges)
	data["chem_storage"] = chem_storage
	data["genome"] = geneticpoints
	data["genome_max"] = maxgeneticpoints
	data["dna_count"] = absorbedcount
	if(loudfactor > LINGBLOOD_EXPLOSION_THRESHOLD)
		data["blood_state"] = "взрывоопасная при нагреве"
	else if(loudfactor >= LINGBLOOD_DETECTION_THRESHOLD)
		data["blood_state"] = "воспламеняемая при нагреве"
	else
		data["blood_state"] = "стабильная"
	return data

/datum/antagonist/changeling/ui_static_data(mob/user)
	var/list/data = list()
	var/list/stages = list()
	for(var/stage_data in changeling_evolution_stages)
		var/list/powers = list()
		for(var/power_path in stage_data["powers"])
			var/datum/action/changeling/power_sample = power_path
			powers += list(list(
				"name" = initial(power_sample.name),
				"chem" = initial(power_sample.chemical_cost),
			))
		stages += list(list(
			"name" = stage_data["name"],
			"biomass" = stage_data["biomass"],
			"chem_storage" = stage_data["chem_storage"],
			"genome" = stage_data["genome"],
			"resistance" = stage_data["resistance"],
			"rip_chance" = stage_data["rip_chance"],
			"regen" = stage_data["regen"],
			"acid_blood" = stage_data["acid_blood"],
			"apex" = stage_data["apex"],
			"powers" = powers,
		))
	data["stages"] = stages
	return data

#undef CHANGELING_PANEL_LIMIT
