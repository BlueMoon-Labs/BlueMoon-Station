// Итоговые коэффициенты тела пересчитываются при изменении источников и переживают смену вида.
/datum/physiology
	var/brute_mod = 1
	var/burn_mod = 1
	var/tox_mod = 1
	var/oxy_mod = 1
	var/clone_mod = 1
	var/stamina_mod = 1
	var/stamina_buffer_mod = 1
	var/brain_mod = 1
	var/pressure_mod = 1
	var/heat_mod = 1
	var/cold_mod = 1
	var/damage_resistance = 0
	var/siemens_coeff = 1
	var/stun_mod = 1
	var/bleed_mod = 1
	var/hunger_mod = 1
	var/thirst_mod = 1
	var/datum/armor/armor
	// Звук шага определяется установленными конечностями.
	var/footstep_type
	var/list/modifiers
	var/list/modifier_sources
	var/list/base_modifiers
	var/list/base_armor
	var/static/list/scalar_keys = list("brute_mod", "burn_mod", "tox_mod", "oxy_mod", "clone_mod", "stamina_mod", "stamina_buffer_mod", "brain_mod", "pressure_mod", "heat_mod", "cold_mod", "damage_resistance", "siemens_coeff", "stun_mod", "bleed_mod", "hunger_mod", "thirst_mod")
	var/static/list/armor_keys = list("melee", "bullet", "laser", "energy", "bomb", "bio", "rad", "fire", "acid", "magic", "wound")

/datum/physiology/New()
	..()
	base_modifiers = list(
		"brute_mod" = brute_mod,
		"burn_mod" = burn_mod,
		"tox_mod" = tox_mod,
		"oxy_mod" = oxy_mod,
		"clone_mod" = clone_mod,
		"stamina_mod" = stamina_mod,
		"stamina_buffer_mod" = stamina_buffer_mod,
		"brain_mod" = brain_mod,
		"pressure_mod" = pressure_mod,
		"heat_mod" = heat_mod,
		"cold_mod" = cold_mod,
		"damage_resistance" = damage_resistance,
		"siemens_coeff" = siemens_coeff,
		"stun_mod" = stun_mod,
		"bleed_mod" = bleed_mod,
		"hunger_mod" = hunger_mod,
		"thirst_mod" = thirst_mod,
	)
	if(!armor)
		armor = getArmor()
	base_armor = armor.getList()

/datum/physiology/Destroy()
	QDEL_LIST_ASSOC_VAL(modifiers)
	modifier_sources = null
	base_modifiers = null
	base_armor = null
	// Профили брони общие, их сроком жизни управляет getArmor.
	armor = null
	return ..()

// Один источник может независимо владеть несколькими именованными эффектами.
/datum/physiology/proc/set_modifier(datum/source, id, list/multipliers, list/additions, list/armor)
	if(QDELETED(src) || QDELETED(source) || !istext(id) || !length(id))
		return FALSE
	if(!valid_values(multipliers, scalar_keys) || !valid_values(additions, scalar_keys) || !valid_values(armor, armor_keys))
		return FALSE
	var/source_key = REF(source)
	var/key = "[source_key]/[id]"
	var/datum/physiology_modifier/entry = modifiers?[key]
	if(entry?.matches(multipliers, additions, armor))
		return TRUE
	if(!entry)
		entry = new(source_key)
		LAZYSET(modifiers, key, entry)
	if(!modifier_sources?[source_key])
		LAZYSET(modifier_sources, source_key, WEAKREF(source))
		RegisterSignal(source, COMSIG_PARENT_QDELETING, PROC_REF(on_source_deleted))
	entry.multipliers = multipliers?.Copy()
	entry.additions = additions?.Copy()
	entry.armor = armor?.Copy()
	recalculate()
	return TRUE

/datum/physiology/proc/remove_modifier(datum/source, id)
	if(QDELETED(src) || !source)
		return FALSE
	var/source_key = REF(source)
	var/key = "[source_key]/[id]"
	var/datum/physiology_modifier/entry = modifiers?[key]
	if(!entry)
		return FALSE
	LAZYREMOVE(modifiers, key)
	qdel(entry)
	var/has_other_entries = FALSE
	for(var/other_key in modifiers)
		var/datum/physiology_modifier/other = modifiers[other_key]
		if(other.source_key == source_key)
			has_other_entries = TRUE
			break
	if(!has_other_entries)
		UnregisterSignal(source, COMSIG_PARENT_QDELETING)
		LAZYREMOVE(modifier_sources, source_key)
	recalculate()
	return TRUE

// Удаление источника снимает его вклады и штатную подписку DCS.
/datum/physiology/proc/on_source_deleted(datum/source)
	SIGNAL_HANDLER
	var/source_key = REF(source)
	for(var/index = length(modifiers), index >= 1, index--)
		var/key = modifiers[index]
		var/datum/physiology_modifier/entry = modifiers[key]
		if(entry.source_key == source_key)
			LAZYREMOVE(modifiers, key)
			qdel(entry)
	UnregisterSignal(source, COMSIG_PARENT_QDELETING)
	LAZYREMOVE(modifier_sources, source_key)
	recalculate()

/datum/physiology/proc/valid_values(list/values, list/allowed_keys)
	if(!isnull(values) && !islist(values))
		return FALSE
	for(var/key in values)
		if(!(key in allowed_keys) || !isnum(values[key]))
			return FALSE
	return TRUE

// Пересчёт выполняется только при изменении вклада; игровые формулы читают готовые поля.
/datum/physiology/proc/recalculate()
	var/list/totals = base_modifiers.Copy()
	var/list/additions = list()
	var/list/ratings = base_armor.Copy()
	for(var/key in modifiers)
		var/datum/physiology_modifier/entry = modifiers[key]
		for(var/field in entry.multipliers)
			totals[field] *= entry.multipliers[field]
		for(var/field in entry.additions)
			additions[field] += entry.additions[field]
		for(var/field in entry.armor)
			ratings[field] += entry.armor[field]
	brute_mod = totals["brute_mod"] + additions["brute_mod"]
	burn_mod = totals["burn_mod"] + additions["burn_mod"]
	tox_mod = totals["tox_mod"] + additions["tox_mod"]
	oxy_mod = totals["oxy_mod"] + additions["oxy_mod"]
	clone_mod = totals["clone_mod"] + additions["clone_mod"]
	stamina_mod = totals["stamina_mod"] + additions["stamina_mod"]
	stamina_buffer_mod = totals["stamina_buffer_mod"] + additions["stamina_buffer_mod"]
	brain_mod = totals["brain_mod"] + additions["brain_mod"]
	pressure_mod = totals["pressure_mod"] + additions["pressure_mod"]
	heat_mod = totals["heat_mod"] + additions["heat_mod"]
	cold_mod = totals["cold_mod"] + additions["cold_mod"]
	damage_resistance = totals["damage_resistance"] + additions["damage_resistance"]
	siemens_coeff = totals["siemens_coeff"] + additions["siemens_coeff"]
	stun_mod = totals["stun_mod"] + additions["stun_mod"]
	bleed_mod = totals["bleed_mod"] + additions["bleed_mod"]
	hunger_mod = totals["hunger_mod"] + additions["hunger_mod"]
	thirst_mod = totals["thirst_mod"] + additions["thirst_mod"]
	armor = getArmor(arglist(ratings))

/datum/physiology/vv_get_dropdown()
	. = ..()
	VV_DROPDOWN_OPTION(VV_HK_PHYSIOLOGY_SOURCES, "Источники физиологии")

/datum/physiology/vv_do_topic(list/href_list)
	. = ..()
	if(!. || !href_list[VV_HK_PHYSIOLOGY_SOURCES] || QDELETED(src) || !check_rights(NONE))
		return
	var/datum/browser/popup = new(usr, "physiology[REF(src)]", "Источники физиологии", 820, 680)
	popup.add_head_content({"<style>
		.uiContent table { width:100%; text-align:left; margin-top:8px; border-collapse:collapse; }
		.uiContent th, .uiContent td { vertical-align:top; padding:5px; }
		.uiContent th:first-child { width:22%; overflow-wrap:anywhere; }
		.uiContent td { white-space:nowrap; }
		.uiContent td:last-child { white-space:normal; overflow-wrap:anywhere; }
		.uiContent tbody tr:nth-child(odd) { background:#303030; }
	</style>"})
	var/refresh = VV_HREF_TARGET(src, VV_HK_PHYSIOLOGY_SOURCES, "Обновить")
	popup.set_content("[refresh] Сначала применяются множители, затем прибавки.[vv_modifier_report()]")
	popup.open(use_onclose = FALSE)
	qdel(popup)

// Снимок по запросу VV. Читаем фактические значения, не пересчитываем эффекты и не удерживаем источники.
/datum/physiology/proc/vv_modifier_report()
	var/list/sources = list()
	for(var/key in modifiers)
		var/datum/physiology_modifier/entry = modifiers[key]
		var/datum/weakref/source_ref = modifier_sources?[entry.source_key]
		var/datum/source = source_ref?.resolve()
		var/label = source ? "[source.type]" : "Источник недоступен"
		if(isatom(source))
			var/atom/item = source
			label = "[item.name] ([label])"
		sources[key] = html_encode("[label] [key]")

	var/list/ratings = armor?.getList()
	var/list/active = list()
	var/list/inactive = list()
	for(var/field in scalar_keys + armor_keys)
		var/is_armor = (field in armor_keys)
		var/base = is_armor ? base_armor[field] : base_modifiers[field]
		var/total = is_armor ? ratings?[field] : vars[field]
		var/list/factors = list()
		var/list/offsets = list()
		for(var/key in modifiers)
			var/datum/physiology_modifier/entry = modifiers[key]
			var/factor = entry.multipliers?[field]
			var/offset = is_armor ? entry.armor?[field] : entry.additions?[field]
			if(isnum(factor))
				factors += "<b>×[factor]</b> [sources[key]]"
			if(isnum(offset))
				offsets += "<b>[offset >= 0 ? "+" : ""][offset]</b> [sources[key]]"
		var/list/changes = factors + offsets
		var/field_name = is_armor ? "armor.[field]" : field
		var/row = "<tr><th scope='row'>[html_encode(field_name)]</th><td>[html_encode("[base]")]</td><td><b>[html_encode("[total]")]</b></td><td>[length(changes) ? changes.Join("<br>") : "—"]</td></tr>"
		if(length(changes))
			active += row
		else
			inactive += row
	return {"
		<table>
		<thead class='highlight'><tr><th scope='col'>Поле</th><th scope='col'>База</th><th scope='col'>Итог</th><th scope='col'>Вклад, источник и ID эффекта</th></tr></thead>
		<tbody>[active.Join()][inactive.Join()]</tbody></table>
	"}

/datum/physiology/vv_edit_var(var_name, var_value, massedit)
	if(var_name in scalar_keys)
		if(!isnum(var_value))
			return FALSE
		if(!..())
			return FALSE
		// VV меняет базу тела, сохраняя действующие эффекты.
		base_modifiers[var_name] = var_value
		recalculate()
		return TRUE
	if(var_name == NAMEOF(src, armor))
		if(!istype(var_value, /datum/armor) || !..())
			return FALSE
		base_armor = armor.getList()
		recalculate()
		return TRUE
	if(var_name in list(NAMEOF(src, modifiers), NAMEOF(src, modifier_sources), NAMEOF(src, base_modifiers), NAMEOF(src, base_armor), NAMEOF(src, scalar_keys), NAMEOF(src, armor_keys)))
		return FALSE
	return ..()

// Запись принадлежит physiology и не удерживает владельца эффекта.
/datum/physiology_modifier
	var/source_key
	var/list/multipliers
	var/list/additions
	var/list/armor

/datum/physiology_modifier/New(new_source_key)
	..()
	source_key = new_source_key

/datum/physiology_modifier/Destroy()
	multipliers = null
	additions = null
	armor = null
	return ..()

/datum/physiology_modifier/proc/matches(list/new_multipliers, list/new_additions, list/new_armor)
	return equal_values(multipliers, new_multipliers) && equal_values(additions, new_additions) && equal_values(armor, new_armor)

/datum/physiology_modifier/proc/equal_values(list/previous, list/next)
	if(length(previous) != length(next))
		return FALSE
	for(var/key in previous)
		if(!(key in next) || previous[key] != next[key])
			return FALSE
	return TRUE
