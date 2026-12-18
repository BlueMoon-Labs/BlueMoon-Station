/datum/antagonist/heretic
	var/list/ability_hotkey_types = list(/obj/effect/proc_holder/spell/targeted/touch/mansus_grasp)

/datum/antagonist/heretic/proc/format_ability_hotkey_help(datum/preferences/preferences)
	var/datum/keybinding/grasp = GLOB.keybindings_by_name["ability_slot_1"]
	var/datum/keybinding/cancel = GLOB.keybindings_by_name["cancel_ability"]
	var/datum/keybinding/drop = GLOB.keybindings_by_name["drop_item"]
	return "Хватка Мансуса: [grasp.format_keys(preferences)]. Отмена подготовки: [cancel.format_keys(preferences)] или [drop.format_keys(preferences)]. Остальные сочетания — в подсказках кнопок и в кодексе («Знания»). Переназначение — в настройках клавиш: «Способность 1–10»."

/datum/action/spell_action/format_tooltip(mob/viewer, base_description)
	. = ..()
	if(viewer != owner || !IS_HERETIC(viewer))
		return
	var/datum/antagonist/heretic/heretic = IS_HERETIC(viewer)
	var/list/spells = list()
	heretic.collect_combat_spells(spells)
	if(!(target in spells))
		return
	var/obj/effect/proc_holder/spell/spell = target
	var/slot = heretic.ability_hotkey_types.Find(spell.type)
	if(!slot || slot > ABILITY_HOTKEY_SLOTS)
		return
	var/datum/preferences/preferences = viewer.client?.prefs
	var/datum/keybinding/binding = GLOB.keybindings_by_name["ability_slot_[slot]"]
	var/datum/keybinding/cancel = GLOB.keybindings_by_name["cancel_ability"]
	var/datum/keybinding/drop = GLOB.keybindings_by_name["drop_item"]
	. += "<br><b>Горячая клавиша:</b> [html_encode(binding.format_keys(preferences))] (Способность [slot])."
	. += "<br><b>Отмена подготовки:</b> [html_encode(cancel.format_keys(preferences))] или [html_encode(drop.format_keys(preferences))]. Клавиши можно переназначить в настройках управления."

/// Кнопки знания помимо combat_power и granted_spell: выбор внутри пути и выбранный приём.
/datum/eldritch_knowledge/proc/extra_combat_spells()
	return null

/datum/eldritch_knowledge/lead_mark/extra_combat_spells()
	return list(choice_power, school_power, school_rain)

/datum/eldritch_knowledge/lead_relic/extra_combat_spells()
	return list(recall_power)

/datum/antagonist/heretic/proc/collect_combat_spells(list/spells)
	if(!QDELETED(subpath_power))
		spells |= subpath_power
	for(var/knowledge_type in researched_knowledge)
		var/datum/eldritch_knowledge/knowledge = researched_knowledge[knowledge_type]
		if(!QDELETED(knowledge.combat_power))
			spells |= knowledge.combat_power
		for(var/obj/effect/proc_holder/spell/extra as anything in knowledge.extra_combat_spells())
			if(!QDELETED(extra))
				spells |= extra
		if(istype(knowledge, /datum/eldritch_knowledge/base_moon))
			var/datum/eldritch_knowledge/base_moon/moon = knowledge
			spells |= moon.reflection_spell
		if(istype(knowledge, /datum/eldritch_knowledge/base_flesh))
			var/datum/eldritch_knowledge/base_flesh/flesh = knowledge
			spells |= flesh.shed_spell
		if(istype(knowledge, /datum/eldritch_knowledge/base_cosmic))
			var/datum/eldritch_knowledge/base_cosmic/cosmic = knowledge
			spells |= cosmic.manifest_spell
		if(istype(knowledge, /datum/eldritch_knowledge/base_lock))
			var/datum/eldritch_knowledge/base_lock/lock = knowledge
			spells |= lock.seal_spell
		if(istype(knowledge, /datum/eldritch_knowledge/base_blade))
			var/datum/eldritch_knowledge/base_blade/blade = knowledge
			spells |= blade.challenge_spell
		if(istype(knowledge, /datum/eldritch_knowledge/base_tide))
			var/datum/eldritch_knowledge/base_tide/tide = knowledge
			spells |= tide.dive_power
		if(istype(knowledge, /datum/eldritch_knowledge/base_dusk))
			var/datum/eldritch_knowledge/base_dusk/dusk = knowledge
			if(!QDELETED(dusk.beam_power))
				spells |= dusk.beam_power
		if(istype(knowledge, /datum/eldritch_knowledge/base_echo))
			var/datum/eldritch_knowledge/base_echo/echo = knowledge
			spells |= echo.listen_spell
		if(istype(knowledge, /datum/eldritch_knowledge/spell) && !istype(knowledge, /datum/eldritch_knowledge/spell/summon))
			var/datum/eldritch_knowledge/spell/spell_knowledge = knowledge
			if(!QDELETED(spell_knowledge.granted_spell))
				spells |= spell_knowledge.granted_spell
		if(istype(knowledge, /datum/eldritch_knowledge/final_eldritch))
			var/datum/eldritch_knowledge/final_eldritch/final_knowledge = knowledge
			spells |= final_knowledge.ascension_spell_instances
	for(var/obj/effect/proc_holder/spell/spell as anything in spells.Copy())
		if(QDELETED(spell) || !(spell in owner?.spell_list))
			spells -= spell
			continue
		ability_hotkey_types |= spell.type

/// Выбранный приём встаёт на клавишу кнопки выбора, а не в конец списка.
/datum/antagonist/heretic/proc/swap_ability_hotkey(old_type, new_type)
	var/slot = ability_hotkey_types.Find(old_type)
	if(slot && !(new_type in ability_hotkey_types))
		ability_hotkey_types[slot] = new_type

/datum/antagonist/heretic/activate_ability_hotkey(mob/living/user, slot)
	if(role_removed || owner?.current != user || user.mind != owner)
		return FALSE
	var/list/spells = list()
	collect_combat_spells(spells)
	if(slot < 1 || slot > ABILITY_HOTKEY_SLOTS || slot > length(ability_hotkey_types))
		return FALSE
	for(var/obj/effect/proc_holder/spell/spell as anything in spells)
		if(spell.type != ability_hotkey_types[slot])
			continue
		if(istype(spell, /obj/effect/proc_holder/spell/targeted/touch))
			var/obj/effect/proc_holder/spell/targeted/touch/touch_spell = spell
			if(touch_spell.attached_hand)
				return touch_spell.cancel_cast(user)
		if(user.ranged_ability == spell)
			spell.remove_ranged_ability(span_notice("Прицеливание отменено."))
			return TRUE
		if(heretic_incapacitated(user, ignore_grab = TRUE))
			to_chat(user, span_warning("Сейчас вы не можете использовать способность."))
			return TRUE
		spell.Trigger(user, FALSE)
		return TRUE
	return FALSE

/obj/effect/proc_holder/spell/pointed/heretic_lunge
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/heretic_feint
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/heretic_plague/fever
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/heretic_blood
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/heretic_flesh_stitch
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/heretic_spirit/sever
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/heretic_spirit/reap
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/heretic_tide/drown
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/heretic_echo/lullaby
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/heretic_wax/imprint
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/heretic_dance/invite
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/heretic_moon/exchange
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/heretic_glass/casket
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/heretic_sand/stasis
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/heretic_lock/bolt
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/heretic_lock/shackles
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/blood_siphon
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/cleave
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/manse_link
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/boogie_woogie
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/trigger/blind/eldritch
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/trigger/mute/eldritch
	aim_assist_radius = 1

/obj/effect/proc_holder/spell/pointed/heretic_moon/create
	aim_assist_turf = TRUE

/obj/effect/proc_holder/spell/pointed/heretic_lock/seal
	aim_assist_turf = TRUE

/obj/effect/proc_holder/spell/pointed/heretic_lock/court
	aim_assist_turf = TRUE

/obj/effect/proc_holder/spell/pointed/heretic_glass/shards
	aim_assist_turf = TRUE
