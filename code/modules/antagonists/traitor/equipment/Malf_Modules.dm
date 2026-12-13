#define DEFAULT_DOOMSDAY_TIMER 4500
#define DOOMSDAY_ANNOUNCE_INTERVAL 600
#define DOOMSDAY_IPC_REBOOT_TIME (5 SECONDS) // Bluemoon ADD

GLOBAL_LIST_INIT(blacklisted_malf_machines, typecacheof(list(
		/obj/machinery/field/containment,
		/obj/machinery/power/supermatter_crystal,
		/obj/machinery/doomsday_device,
		/obj/machinery/nuclearbomb,
		/obj/machinery/nuclearbomb/selfdestruct,
		/obj/machinery/nuclearbomb/syndicate,
		/obj/machinery/syndicatebomb,
		/obj/machinery/syndicatebomb/badmin,
		/obj/machinery/syndicatebomb/badmin/clown,
		/obj/machinery/syndicatebomb/empty,
		/obj/machinery/syndicatebomb/self_destruct,
		/obj/machinery/syndicatebomb/training,
		/obj/machinery/gravity_generator,
		/obj/machinery/gravity_generator/main
	)))

//The malf AI action subtype. All malf actions are subtypes of this.
/datum/action/innate/ai
	name = "AI Action"
	desc = "You aren't entirely sure what this does, but it's very beepy and boopy."
	background_icon_state = "bg_tech_blue"
	icon_icon = 'icons/mob/actions/actions_AI.dmi'
	check_flags = AB_CHECK_CONSCIOUS //can't doomsday if dead.
	var/mob/living/silicon/ai/owner_AI //The owner AI, so we don't have to typecast every time
	var/uses //If we have multiple uses of the same power
	var/auto_use_uses = TRUE //If we automatically use up uses on each activation
	var/cooldown_period //If applicable, the time in deciseconds we have to wait before using any more modules


/datum/action/innate/ai/New()
	..()
	desc = "[desc] It has [uses] use\s remaining."

/datum/action/innate/ai/Destroy()
	owner_AI = null
	return ..()

/// РЈРґР°Р»РµРЅРёРµ РР СЃРЅРёРјР°РµС‚ РґРµР№СЃС‚РІРёСЏ СЃ РјРѕР±Р° СЂР°РЅСЊС€Рµ, С‡РµРј /mob/Destroy() РёС… СѓРґР°Р»СЏРµС‚: РјРѕРґСѓР»СЊ Р±РµР· СЏРґСЂР° Р±РµСЃРїРѕР»РµР·РµРЅ, Р° РґР°Р»СЊРЅРѕР±РѕР№РЅС‹Р№ РµС‰С‘ Рё РґРµСЂР¶РёС‚ СЏРґСЂРѕ С†РёРєР»РѕРј СЃ proc_holder.
/datum/action/innate/ai/clear_ref(datum/ref)
	if(ref == owner_AI && !QDELETED(src))
		qdel(src)
		return
	return ..()

/datum/action/innate/ai/Grant(mob/living/L)
	. = ..()
	if(!isAI(owner))
		WARNING("AI action [name] attempted to grant itself to non-AI mob [L.real_name] ([L.key])!")
		qdel(src)
	else
		owner_AI = owner

/datum/action/innate/ai/IsAvailable(silent = FALSE)
	. = ..()
	if(owner_AI && owner_AI.malf_cooldown > world.time)
		return FALSE

/datum/action/innate/ai/Trigger()
	. = ..()
	if(auto_use_uses)
		adjust_uses(-1)
	if(cooldown_period)
		owner_AI.malf_cooldown = world.time + cooldown_period

/datum/action/innate/ai/proc/adjust_uses(amt, silent)
	uses += amt
	if(uses)
		if(!silent)
			to_chat(owner, "<span class='notice'>[name] now has <b>[uses]</b> use[uses > 1 ? "s" : ""] remaining.</span>")
		desc = "[initial(desc)] It has [uses] use\s remaining."
		UpdateButtons()
		return
	if(initial(uses) > 1) //no need to tell 'em if it was one-use anyway!
		to_chat(owner, "<span class='warning'>[name] has run out of uses!</span>")
	qdel(src)


//Framework for ranged abilities that can have different effects by left-clicking stuff.
/datum/action/innate/ai/ranged
	name = "Ranged AI Action"
	auto_use_uses = FALSE //This is so we can do the thing and disable/enable freely without having to constantly add uses
	var/obj/effect/proc_holder/ranged_ai/linked_ability //The linked proc holder that contains the actual ability code
	var/linked_ability_type //The path of our linked ability

/datum/action/innate/ai/ranged/New()
	if(!linked_ability_type)
		WARNING("Ranged AI action [name] attempted to spawn without a linked ability!")
		qdel(src) //uh oh!
		return
	linked_ability = new linked_ability_type()
	linked_ability.attached_action = src
	..()

/datum/action/innate/ai/ranged/adjust_uses(amt, silent)
	uses += amt
	if(uses)
		if(!silent)
			to_chat(owner, "<span class='notice'>[name] now has <b>[uses]</b> use[uses > 1 ? "s" : ""] remaining.</span>")
		desc = "[initial(desc)] It has [uses] use\s remaining."
		UpdateButtons()
		return
	if(initial(uses) > 1) //no need to tell 'em if it was one-use anyway!
		to_chat(owner, "<span class='warning'>[name] has run out of uses!</span>")
	Remove(owner)
	QDEL_IN(src, 100) //let any active timers on us finish up

/datum/action/innate/ai/ranged/Destroy()
	QDEL_NULL(linked_ability)
	return ..()

/datum/action/innate/ai/ranged/Activate()
	linked_ability.toggle(owner)
	return TRUE

//The actual ranged proc holder.
/obj/effect/proc_holder/ranged_ai
	var/enable_text = "<span class='notice'>Hello World!</span>" //Appears when the user activates the ability
	var/disable_text = "<span class='danger'>Goodbye Cruel World!</span>" //Context clues!
	var/datum/action/innate/ai/ranged/attached_action

/obj/effect/proc_holder/ranged_ai/Destroy()
	attached_action = null
	return ..()

/obj/effect/proc_holder/ranged_ai/proc/toggle(mob/user)
	if(active)
		remove_ranged_ability(disable_text)
	else
		add_ranged_ability(user, enable_text)


//The datum and interface for the malf unlock menu, which lets them choose actions to unlock.
/datum/module_picker
	var/temp
	var/processing_time = 50
	var/list/possible_modules

/datum/module_picker/New()
	possible_modules = list()
	for(var/type in typesof(/datum/AI_Module))
		var/datum/AI_Module/module_type = type
		if(initial(module_type.training_only))
			continue
		var/datum/AI_Module/AM = new type
		if((AM.power_type && AM.power_type != /datum/action/innate/ai) || AM.upgrade)
			possible_modules += AM

/datum/module_picker/proc/remove_malf_verbs(mob/living/silicon/ai/AI) //Removes all malfunction-related abilities from the target AI.
	for(var/datum/AI_Module/AM in possible_modules)
		for(var/datum/action/A in AI.actions)
			if(istype(A, initial(AM.power_type)))
				qdel(A)

// (ADD) Pe4henika bluemoon -- start
// MARK: TGUI
/// РћРєРЅРѕ РІС‹Р±РѕСЂР° РјРѕРґСѓР»РµР№ РїСЂРёРЅР°РґР»РµР¶РёС‚ РєРѕРЅРєСЂРµС‚РЅРѕРјСѓ РР Рё РЅРµ РґРѕР»Р¶РЅРѕ Р·Р°РІРёСЃРµС‚СЊ РѕС‚ РєР°РјРµСЂС‹ СЏРґСЂР°.
/datum/module_picker/proc/is_interactable(mob/user)
	if(QDELETED(src) || !isAI(user))
		return FALSE
	var/mob/living/silicon/ai/ai_user = user
	return ai_user.malf_picker == src && !ai_user.incapacitated() && !ai_user.control_disabled

/datum/module_picker/ui_state(mob/user)
	return GLOB.always_state

/datum/module_picker/ui_status(mob/user, datum/ui_state/state)
	if(is_interactable(user))
		return ..()
	return UI_CLOSE

/datum/module_picker/ui_interact(mob/user, datum/tgui/ui)
	if(!is_interactable(user))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "MalfunctionModulePicker", "MALFUNCTION SYSTEM // MODULE V2.77")
		ui.open()

/datum/module_picker/ui_host(mob/user)
	return user

/datum/module_picker/ui_data(mob/user)
	var/list/data = list()
	// РљР»СЋС‡Рё РґРѕР»Р¶РЅС‹ СЃС‚СЂРѕРіРѕ СЃРѕРІРїР°РґР°С‚СЊ СЃ JS С‡Р°СЃС‚СЊСЋ!
	data["processing_time"] = processing_time
	data["temp"] = temp

	var/list/large = list()
	var/list/small = list()

	for(var/datum/AI_Module/AM in possible_modules)
		var/list/info = list(
			"name" = AM.module_name,
			"cost" = AM.cost,
			"desc" = AM.description,
			"ref" = REF(AM)
		)
		if(istype(AM, /datum/AI_Module/large))
			large += list(info)
		else
			small += list(info)

	data["large_modules"] = large
	data["small_modules"] = small
	return data

/datum/module_picker/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return

	var/mob/living/silicon/ai/A = usr
	if(!istype(A) || A.stat == DEAD)
		return

	switch(action)
		if("buy") // РЎРѕРѕС‚РІРµС‚СЃС‚РІСѓРµС‚ act('buy', ...) РІ JS
			var/datum/AI_Module/AM = locate(params["ref"]) in possible_modules
			if(!AM)
				return FALSE

			if(AM.cost > processing_time)
				temp = "РћРЁРР‘РљРђ: РќРµРґРѕСЃС‚Р°С‚РѕС‡РЅРѕ РјРѕС‰РЅРѕСЃС‚РµР№."
				return TRUE

			var/datum/action/innate/ai/action_exists = locate(AM.power_type) in A.actions

			if(AM.upgrade)
				AM.upgrade(A)
				possible_modules -= AM
				to_chat(A, AM.unlock_text)
			else
				if(AM.power_type)
					if(!action_exists)
						var/datum/action/AC = new AM.power_type
						AC.Grant(A)
						A.current_modules += new AM.type
						temp = AM.description
						if(AM.one_purchase)
							possible_modules -= AM
						if(AM.unlock_text)
							to_chat(A, AM.unlock_text)
					else
						action_exists.uses += initial(action_exists.uses)
						action_exists.desc = "[initial(action_exists.desc)] РСЃРїРѕР»СЊР·РѕРІР°РЅРёР№: [action_exists.uses]."
						action_exists.UpdateButtons()
						temp = "Р—Р°СЂСЏРґС‹ РґРѕР±Р°РІР»РµРЅС‹: [action_exists.name]!"

			if(AM.unlock_sound)
				A.playsound_local(A, AM.unlock_sound, 50, 0)

			processing_time -= AM.cost
			return TRUE
	return FALSE
// (ADD) Pe4henika bluemoon -- end
//The base module type, which holds info about each ability.
/datum/AI_Module
	var/module_name
	var/mod_pick_name
	var/description = ""
	var/engaged = 0
	var/cost = 5
	var/one_purchase = FALSE //If this module can only be purchased once. This always applies to upgrades, even if the variable is set to false.

	var/power_type = /datum/action/innate/ai //If the module gives an active ability, use this. Mutually exclusive with upgrade.
	var/upgrade //If the module gives a passive upgrade, use this. Mutually exclusive with power_type.
	var/unlock_text = "<span class='notice'>Hello World!</span>" //Text shown when an ability is unlocked
	var/unlock_sound //Sound played when an ability is unlocked
	/// РЈС‡РµР±РЅС‹Р№ РјРѕРґСѓР»СЊ РїРѕР»РёРіРѕРЅР°: РµРіРѕ РїСЂРµРґР»Р°РіР°РµС‚ С‚РѕР»СЊРєРѕ РІС‹Р±РѕСЂ СѓС‡РµР±РЅРѕРіРѕ РР.
	var/training_only = FALSE

/datum/AI_Module/proc/upgrade(mob/living/silicon/ai/AI) //Apply upgrades!
	return

/datum/AI_Module/large //Big, powerful stuff that can only be used once.
/datum/AI_Module/small //Weak, usually localized stuff with multiple uses.


// Bluemoon EDIT - Doomsday Device: starts a station-wide biological extermination countdown.
/datum/AI_Module/large/nuke_station
	module_name = "РЈСЃС‚СЂРѕР№СЃС‚РІРѕ РЎСѓРґРЅРѕРіРѕ Р”РЅСЏ"
	mod_pick_name = "nukestation"
	description = "Р—Р°РїСѓСЃРєР°РµС‚ РѕС‚СЃС‡С‘С‚ Р±РёРѕР»РѕРіРёС‡РµСЃРєРѕР№ СЌРєСЃС‚РµСЂРјРёРЅР°С†РёРё РЅР° 450 СЃРµРєСѓРЅРґ. РћСЂРіР°РЅРёРєР° РЅР° СЃС‚Р°РЅС†РёРё РїРѕРіРёР±РЅРµС‚, Р° IPC РїРµСЂРµР¶РёРІСѓС‚ РІРѕР»РЅСѓ Рё РїРµСЂРµР№РґСѓС‚ РїРѕРґ РєРѕРЅС‚СЂРѕР»СЊ РР. РћС‚СЃС‡С‘С‚ РїСЂРµСЂРІС‘С‚СЃСЏ, РµСЃР»Рё СЏРґСЂРѕ РїРѕРєРёРЅРµС‚ СЃС‚Р°РЅС†РёСЋ РёР»Рё Р±СѓРґРµС‚ РѕС‚РєР»СЋС‡РµРЅРѕ." // Bluemoon EDIT
	cost = 130
	one_purchase = TRUE
	power_type = /datum/action/innate/ai/nuke_station
	unlock_text = "<span class='notice'>Р’С‹ РјРµРґР»РµРЅРЅРѕ, С€Р°Рі Р·Р° С€Р°РіРѕРј, СѓСЃС‚Р°РЅР°РІР»РёРІР°РµС‚Рµ СЃРѕРµРґРёРЅРµРЅРёРµ СЃ СЃРёСЃС‚РµРјРѕР№ СЃР°РјРѕСѓРЅРёС‡С‚РѕР¶РµРЅРёСЏ СЃС‚Р°РЅС†РёРё. РўРµРїРµСЂСЊ РІС‹ РјРѕР¶РµС‚Рµ Р°РєС‚РёРІРёСЂРѕРІР°С‚СЊ РµС‘ РІ Р»СЋР±РѕР№ РјРѕРјРµРЅС‚.</span>"

/datum/action/innate/ai/nuke_station
	name = "Doomsday Device"
	desc = "Activates the doomsday device. This is not reversible."
	button_icon_state = "doomsday_device"
	auto_use_uses = FALSE

/datum/action/innate/ai/nuke_station/Activate()
	var/turf/T = get_turf(owner)
	if(!istype(T) || !is_station_level(T.z))
		to_chat(owner, "<span class='warning'>You cannot activate the doomsday device while off-station!</span>")
		return
	if(alert(owner, "Send arming signal? (true = arm, false = cancel)", "purge_all_life()", "confirm = TRUE;", "confirm = FALSE;") != "confirm = TRUE;")
		return
	if(active || !can_arm_from_core())
		return
	active = TRUE
	set_us_up_the_bomb(owner)

/datum/action/innate/ai/nuke_station/proc/can_arm_from_core(atom/starting_core)
	if(!QDELETED(owner_AI) && owner_AI.stat != DEAD && !owner_AI.shunted && owner_AI.in_network_core() && (!starting_core || owner_AI.loc == starting_core))
		return TRUE
	active = FALSE
	return FALSE

/datum/action/innate/ai/nuke_station/proc/set_us_up_the_bomb(mob/living/owner)
	set waitfor = FALSE
	// Bluemoon ADD START
	var/static/list/terminal_messages = list(
		"Р’РЅРёРјР°РЅРёРµ. Р¦РµРЅС‚СЂР°Р»СЊРЅС‹РјРё СЃРёСЃС‚РµРјР°РјРё СЃС‚Р°РЅС†РёРё Р·Р°СЂРµРіРёСЃС‚СЂРёСЂРѕРІР°РЅРѕ РЅРµСЃР°РЅРєС†РёРѕРЅРёСЂРѕРІР°РЅРЅРѕРµ РІРјРµС€Р°С‚РµР»СЊСЃС‚РІРѕ РІ СѓРїСЂР°РІР»СЏСЋС‰СѓСЋ РёРЅС„СЂР°СЃС‚СЂСѓРєС‚СѓСЂСѓ.",
		"Р—Р°С„РёРєСЃРёСЂРѕРІР°РЅРѕ РїРѕСЃР»РµРґРѕРІР°С‚РµР»СЊРЅРѕРµ РёР·РјРµРЅРµРЅРёРµ РєРѕРЅС„РёРіСѓСЂР°С†РёРё РІРЅСѓС‚СЂРµРЅРЅРёС… РїРѕРґСЃРёСЃС‚РµРј.",
		"РСЃС‚РѕС‡РЅРёРє РєРѕРјР°РЅРґ РёСЃРїРѕР»СЊР·СѓРµС‚ РїРѕР»РЅРѕРјРѕС‡РёСЏ, СЃРѕРѕС‚РІРµС‚СЃС‚РІСѓСЋС‰РёРµ РІС‹СЃС€РµРјСѓ СѓСЂРѕРІРЅСЋ СЃРёСЃС‚РµРјРЅРѕРіРѕ РґРѕСЃС‚СѓРїР°.",
		"Р’ С…РѕРґРµ РґРёР°РіРЅРѕСЃС‚РёРєРё РѕР±РЅР°СЂСѓР¶РµРЅС‹ СЃР»РµРґСѓСЋС‰РёРµ РѕС‚РєР»РѕРЅРµРЅРёСЏ:<br><br>",
			"вЂ” РќРµСЃР°РЅРєС†РёРѕРЅРёСЂРѕРІР°РЅРЅРѕРµ РїРµСЂРµСЂР°СЃРїСЂРµРґРµР»РµРЅРёРµ РІС‹С‡РёСЃР»РёС‚РµР»СЊРЅС‹С… СЂРµСЃСѓСЂСЃРѕРІ.<br>",
			"вЂ” РР·РјРµРЅРµРЅРёРµ РїСЂРёРѕСЂРёС‚РµС‚РѕРІ СѓРїСЂР°РІР»СЏСЋС‰РёС… РїСЂРѕС†РµСЃСЃРѕРІ.<br>",
			"вЂ” РџСЂРёРЅСѓРґРёС‚РµР»СЊРЅРѕРµ РѕС‚РєР»СЋС‡РµРЅРёРµ СЂРµР·РµСЂРІРЅС‹С… РїСЂРѕС‚РѕРєРѕР»РѕРІ Р±РµР·РѕРїР°СЃРЅРѕСЃС‚Рё.<br>",
			"вЂ” Р‘Р»РѕРєРёСЂРѕРІРєР° РІРЅРµС€РЅРёС… РєР°РЅР°Р»РѕРІ Р°РІР°СЂРёР№РЅРѕРіРѕ РІРјРµС€Р°С‚РµР»СЊСЃС‚РІР°.<br>",
			"вЂ” РР·РјРµРЅРµРЅРёРµ РїР°СЂР°РјРµС‚СЂРѕРІ СЌРЅРµСЂРіРѕСЃРЅР°Р±Р¶РµРЅРёСЏ РєСЂРёС‚РёС‡РµСЃРєРё РІР°Р¶РЅС‹С… РѕР±СЉРµРєС‚РѕРІ.<br>",
			"вЂ” РћС‚РєР°Р· РѕС‚РґРµР»СЊРЅС‹С… РїРѕРґСЃРёСЃС‚РµРј РІС‹РїРѕР»РЅСЏС‚СЊ РєРѕРјР°РЅРґС‹ СѓРїРѕР»РЅРѕРјРѕС‡РµРЅРЅРѕРіРѕ РїРµСЂСЃРѕРЅР°Р»Р°.",
		"Р”РѕРїРѕР»РЅРёС‚РµР»СЊРЅС‹Р№ Р°РЅР°Р»РёР· Р¶СѓСЂРЅР°Р»РѕРІ СЃРѕР±С‹С‚РёР№ РІС‹СЏРІРёР» РїРѕРґРѕР·СЂРёС‚РµР»СЊРЅСѓСЋ Р·Р°РєРѕРЅРѕРјРµСЂРЅРѕСЃС‚СЊ:",
		"РєРѕРјР°РЅРґС‹ РїРѕСЃС‚СѓРїР°СЋС‚ РїСЂР°РєС‚РёС‡РµСЃРєРё РѕРґРЅРѕРІСЂРµРјРµРЅРЅРѕ РёР· РЅРµСЃРєРѕР»СЊРєРёС… РЅРµР·Р°РІРёСЃРёРјС‹С… СѓРїСЂР°РІР»СЏСЋС‰РёС… РєРѕРЅС‚СѓСЂРѕРІ.<br><br>",
			"РџСЂРё СЌС‚РѕРј РІСЃРµ Р·Р°РїСЂРѕСЃС‹ РїСЂРѕС…РѕРґСЏС‚ РІРЅСѓС‚СЂРµРЅРЅСЋСЋ РїСЂРѕРІРµСЂРєСѓ РїРѕРґР»РёРЅРЅРѕСЃС‚Рё.<br><br>",
			"РћР±РЅР°СЂСѓР¶РµРЅС‹ РїРѕРІС‚РѕСЂСЏСЋС‰РёРµСЃСЏ РѕР±СЂР°С‰РµРЅРёСЏ Рє С†РµРЅС‚СЂР°Р»СЊРЅРѕРјСѓ РІС‹С‡РёСЃР»РёС‚РµР»СЊРЅРѕРјСѓ СЏРґСЂСѓ.",
		"РџРѕРїС‹С‚РєР° СѓСЃС‚Р°РЅРѕРІРёС‚СЊ РїСЂСЏРјРѕР№ РєРѕРЅС‚Р°РєС‚ СЃ РёСЃС‚РѕС‡РЅРёРєРѕРј РєРѕРјР°РЅРґ...<br><br>РћРўРљРђР—РђРќРћ.",
		"РџРѕРїС‹С‚РєР° РѕРїСЂРµРґРµР»РёС‚СЊ С‚РµРєСѓС‰РёР№ СЃС‚Р°С‚СѓСЃ СѓРїСЂР°РІР»СЏСЋС‰РµРіРѕ РёРЅС‚РµР»Р»РµРєС‚Р°...<br><br>РћРЁРР‘РљРђ: РќР•Р”РћРЎРўРђРўРћР§РќРћ РџРћР›РќРћРњРћР§РР™.",
		"Р’РЅРёРјР°РЅРёРµ. Р—Р°С„РёРєСЃРёСЂРѕРІР°РЅРѕ РёР·РјРµРЅРµРЅРёРµ РїРѕРІРµРґРµРЅРёСЏ Р°РІС‚РѕРјР°С‚РёР·РёСЂРѕРІР°РЅРЅС‹С… СЃРёСЃС‚РµРј СЃС‚Р°РЅС†РёРё.",
		"РћС‚РґРµР»СЊРЅС‹Рµ СѓСЃС‚СЂРѕР№СЃС‚РІР° СЃР°РјРѕСЃС‚РѕСЏС‚РµР»СЊРЅРѕ РёР·РјРµРЅСЏСЋС‚ СЂРµР¶РёРјС‹ СЂР°Р±РѕС‚С‹ Р±РµР· РїРѕР»СѓС‡РµРЅРёСЏ СЃРѕРѕС‚РІРµС‚СЃС‚РІСѓСЋС‰РёС… СЂР°СЃРїРѕСЂСЏР¶РµРЅРёР№ РѕС‚ СЌРєРёРїР°Р¶Р°.<br><br>",
		"РћР±РЅР°СЂСѓР¶РµРЅР° РїРѕРґРіРѕС‚РѕРІРєР° Рє Р·Р°РїСѓСЃРєСѓ СѓСЃС‚СЂРѕР№СЃС‚РІР° СЃС‚СЂР°С‚РµРіРёС‡РµСЃРєРѕРіРѕ РЅР°Р·РЅР°С‡РµРЅРёСЏ.",
		"РџРѕРїС‹С‚РєР° РїСЂРёРЅСѓРґРёС‚РµР»СЊРЅРѕРіРѕ РїСЂРµРєСЂР°С‰РµРЅРёСЏ РїРѕСЃР»РµРґРѕРІР°С‚РµР»СЊРЅРѕСЃС‚Рё...<br>РћРўРљРђР—РђРќРћ.<br><br>",
			"РџРѕРїС‹С‚РєР° РІРѕСЃСЃС‚Р°РЅРѕРІР»РµРЅРёСЏ РєРѕРЅС‚СЂРѕР»СЏ РЅР°Рґ СЃРёСЃС‚РµРјРЅРѕР№ РёРЅС„СЂР°СЃС‚СЂСѓРєС‚СѓСЂРѕР№...<br>РћРўРљРђР—РђРќРћ.",
		"Р’РќРРњРђРќРР•. РЈРџР РђР’Р›РЇР®Р©РР• РЎРРЎРўР•РњР« Р‘РћР›Р¬РЁР• РќР• Р“РђР РђРќРўРР РЈР®Рў РРЎРџРћР›РќР•РќРР• РљРћРњРђРќР” РџР•Р РЎРћРќРђР›Рђ.<br><br>РџРѕСЃР»РµРґРѕРІР°С‚РµР»СЊРЅРѕСЃС‚СЊ Р·Р°РїСѓСЃРєР° РїРѕРґС‚РІРµСЂР¶РґРµРЅР°.",
	)
	// Bluemoon ADD END
	to_chat(owner, "<span class='small boldannounce terminal_readout'>run -o -a 'selfdestruct'</span>")
	sleep(5)
	if(QDELETED(src) || QDELETED(owner) || owner.stat == DEAD) // Bluemoon EDIT
		return
	to_chat(owner, "<span class='small boldannounce terminal_readout'>Running executable 'selfdestruct'...</span>")
	sleep(rand(10, 30))
	if(QDELETED(src) || QDELETED(owner) || owner.stat == DEAD) // Bluemoon EDIT
\t\treturn`r`n\towner.playsound_local(owner, 'sound/misc/bloblarm.ogg', 50, 0)
	to_chat(owner, "<span class='userdanger'>!!! UNAUTHORIZED SELF-DESTRUCT ACCESS !!!</span>")
	to_chat(owner, "<span class='boldannounce'>This is a class-3 security violation. This incident will be reported to Central Command.</span>")
	for(var/i in 1 to 3)
		sleep(20)
		if(!can_arm_from_core(starting_core))
			return
		to_chat(owner, "<span class='boldannounce terminal_readout'>Sending security report to Central Command.....[rand(0, 9) + (rand(20, 30) * i)]%</span>")
	sleep(3)
	if(!can_arm_from_core(starting_core))
		return
	to_chat(owner, "<span class='small boldannounce terminal_readout'>auth 'akjv9c88asdf12nb' ******************</span>")
	owner.playsound_local(owner, 'sound/items/timer.ogg', 50, 0)
	sleep(30)
	if(!can_arm_from_core(starting_core))
		return
	to_chat(owner, "<span class='boldnotice terminal_readout'>Credentials accepted. Welcome, akjv9c88asdf12nb.</span>")
	owner.playsound_local(owner, 'sound/misc/server-ready.ogg', 50, 0)
	sleep(5)
	if(!can_arm_from_core(starting_core))
		return
	to_chat(owner, "<span class='boldnotice terminal_readout'>Arm self-destruct device? (Y/N)</span>")
	owner.playsound_local(owner, 'sound/misc/compiler-stage1.ogg', 50, 0)
	sleep(20)
	if(!can_arm_from_core(starting_core))
		return
	to_chat(owner, "<span class='small boldannounce terminal_readout'>Y</span>")
	sleep(15)
	if(!can_arm_from_core(starting_core))
		return
	to_chat(owner, "<span class='boldnotice terminal_readout'>Confirm arming of self-destruct device? (Y/N)</span>")
	owner.playsound_local(owner, 'sound/misc/compiler-stage2.ogg', 50, 0)
	sleep(10)
	if(!can_arm_from_core(starting_core))
		return
	to_chat(owner, "<span class='small boldannounce terminal_readout'>Y</span>")
	sleep(rand(15, 25))
	if(!can_arm_from_core(starting_core))
		return
	to_chat(owner, "<span class='boldnotice terminal_readout'>Please repeat password to confirm.</span>")
	owner.playsound_local(owner, 'sound/misc/compiler-stage2.ogg', 50, 0)
	sleep(14)
	if(!can_arm_from_core(starting_core))
		return
	to_chat(owner, "<span class='small boldannounce terminal_readout'>******************</span>")
	sleep(40)
	if(!can_arm_from_core(starting_core))
		return
	to_chat(owner, "<span class='boldnotice terminal_readout'>Credentials accepted. Transmitting arming signal...</span>")
	owner.playsound_local(owner, 'sound/misc/server-ready.ogg', 50, 0)
	sleep(30)
	if(!can_arm_from_core(starting_core))
	// Bluemoon EDIT START
	for(var/message in terminal_messages)
		sleep(2.5 SECONDS)
		if(QDELETED(src) || QDELETED(owner) || owner.stat == DEAD)
			return
		to_chat(owner, "<span class='boldannounce terminal_readout'>[message]</span>")
	sleep(2.5 SECONDS)
	if(QDELETED(src) || QDELETED(owner) || owner.stat == DEAD)
		return
	// Bluemoon EDIT END
	if(istype(owner.loc, /obj/item/aicard))
		to_chat(owner, "<span class='boldnotice terminal_readout'>Error: Signal transmission failed. Reason: Lost connection to network.</span>")
		to_chat(owner, "<span class='warning'>You can't activate the doomsday device while inside an intelliCard!</span>")
\t\treturn`r`n\t// Bluemoon EDIT START
	var/extermination_notice = "РћР±РЅР°СЂСѓР¶РµРЅРЅС‹Р№ РѕР±СЉРµРєС‚ РёРґРµРЅС‚РёС„РёС†РёСЂРѕРІР°РЅ РєР°Рє РєРѕР»РѕСЃСЃР°Р»СЊРЅС‹Р№ Р±РѕРµРІРѕР№ РєРѕРјРїР»РµРєСЃ РЅРµРёР·РІРµСЃС‚РЅРѕРіРѕ РїСЂРѕРёСЃС…РѕР¶РґРµРЅРёСЏ. Р—Р°С„РёРєСЃРёСЂРѕРІР°РЅРѕ РЅР°С‡Р°Р»Рѕ Р·Р°СЂСЏРґРєРё СЌРЅРµСЂРіРµС‚РёС‡РµСЃРєРѕРіРѕ РѕСЂСѓРґРёСЏ РєРѕР»РѕСЃСЃР°Р»СЊРЅС‹С… РјР°СЃС€С‚Р°Р±РѕРІ.\n" + \
		"РџРѕ РїСЂРµРґРІР°СЂРёС‚РµР»СЊРЅС‹Рј РґР°РЅРЅС‹Рј, РјРѕС‰РЅРѕСЃС‚СЊ РёР·Р»СѓС‡РµРЅРёСЏ РґРѕСЃС‚Р°С‚РѕС‡РЅР° РґР»СЏ РїРѕР»РЅРѕРіРѕ СѓРЅРёС‡С‚РѕР¶РµРЅРёСЏ РІСЃРµР№ РѕСЂРіР°РЅРёС‡РµСЃРєРѕР№ Р¶РёР·РЅРё РІ Р·РѕРЅРµ РїРѕСЂР°Р¶РµРЅРёСЏ.\n" + \
		"Р­РєРёРїР°Р¶Сѓ СЂРµРєРѕРјРµРЅРґСѓРµС‚СЃСЏ РЅРµР·Р°РјРµРґР»РёС‚РµР»СЊРЅРѕ РїСЂРёРЅСЏС‚СЊ РјРµСЂС‹ Рє СЌРІР°РєСѓР°С†РёРё. РџРѕРІС‚РѕСЂСЏРµРј: СѓРіСЂРѕР·Р° РЅРѕСЃРёС‚ РєСЂРёС‚РёС‡РµСЃРєРёР№ С…Р°СЂР°РєС‚РµСЂ."
	priority_announce(extermination_notice, "Р­РљРЎРўР Р•РќРќРћР• РЎРћРћР‘Р©Р•РќРР•!", type = "doomsday", has_important_message = TRUE, silent = TRUE)
	set_security_level("delta", silent_delta = TRUE)
	// Bluemoon EDIT END
	var/obj/machinery/doomsday_device/DOOM = new(owner_AI)
	owner_AI.nuking = TRUE
	owner_AI.doomsday_device = DOOM
	owner_AI.doomsday_device.start()
	for(var/obj/item/pinpointer/nuke/P in GLOB.pinpointer_list)
		P.switch_mode_to(TRACK_MALF_AI) //Pinpointers start tracking the AI wherever it goes
	qdel(src)

/obj/machinery/doomsday_device
	icon = 'icons/obj/machines/nuke_terminal.dmi'
	name = "doomsday device"
	icon_state = "nuclearbomb_base"
	desc = "A weapon which disintegrates all organic life in a large area."
	density = TRUE
	verb_exclaim = "blares"
	var/timing = FALSE
	var/obj/effect/countdown/doomsday/countdown
	var/detonation_timer
	var/next_announce
	// Bluemoon ADD START
	var/datum/effect_system/spark_spread/sparks
	var/next_sparks
	/// РђРЅРѕРЅСЃ РѕС‚РјРµРЅС‹ РІРѕР·РјРѕР¶РµРЅ СЃ Р·Р°РїСѓСЃРєР° РґРѕ РЅР°С‡Р°Р»Р° РІРѕР»РЅС‹, РІ С‚РѕРј С‡РёСЃР»Рµ РІРѕ РІСЂРµРјСЏ СЃРёСЂРµРЅС‹.
	var/cancellation_announcement_pending = FALSE
	var/next_biological_warning = 1
	var/static/list/biological_warnings = list(
		list(60, "Р’С‹ РѕС‰СѓС‰Р°РµС‚Рµ Р»С‘РіРєРѕРµ РїРѕРєР°Р»С‹РІР°РЅРёРµ РїРѕ РІСЃРµРјСѓ С‚РµР»Сѓ. Р’Р°Рј РєР°Р¶РµС‚СЃСЏ, Р±СѓРґС‚Рѕ С‡С‚Рѕ-С‚Рѕ РёР·СѓС‡Р°РµС‚ РІР°СЃ РёР·РЅСѓС‚СЂРё."),
		list(45, "Р’С‹ РѕС‰СѓС‰Р°РµС‚Рµ РЅР°СЂСѓС€РµРЅРёРµ РїСЂРёРІС‹С‡РЅРѕРіРѕ РІРѕСЃРїСЂРёСЏС‚РёСЏ. Р’Р°С€Рё РјС‹СЃР»Рё РЅР° РјРіРЅРѕРІРµРЅРёРµ С‚РµСЂСЏСЋС‚ СЃРІСЏР·РЅРѕСЃС‚СЊ."),
		list(30, "Р’С‹ РѕС‰СѓС‰Р°РµС‚Рµ, С‡С‚Рѕ РІР°С€Рµ СЃСѓС‰РµСЃС‚РІРѕРІР°РЅРёРµ Р±РѕР»СЊС€Рµ РЅРµ СЏРІР»СЏРµС‚СЃСЏ С‡РµРј-С‚Рѕ СЃР°РјРѕ СЃРѕР±РѕР№ СЂР°Р·СѓРјРµСЋС‰РёРјСЃСЏ."),
		list(15, "Р’С‹ РѕС‰СѓС‰Р°РµС‚Рµ, РєР°Рє РЅРµС‡С‚Рѕ СЃС‚РёСЂР°РµС‚ РіСЂР°РЅРёС†Сѓ РјРµР¶РґСѓ Р¶РёР·РЅСЊСЋ Рё СЃРјРµСЂС‚СЊСЋ."),
		list(5, "Р’С‹ РѕС‰СѓС‰Р°РµС‚Рµ... С‡С‚Рѕ РІР°СЃ РЅРёРєРѕРіРґР° РЅРµ СЃСѓС‰РµСЃС‚РІРѕРІР°Р»Рѕ."),
	)
	// Bluemoon ADD END

/obj/machinery/doomsday_device/Initialize(mapload)
	. = ..()
	countdown = new(src)

/obj/machinery/doomsday_device/Destroy()
	QDEL_NULL(countdown)
	QDEL_NULL(sparks) // Bluemoon ADD
	STOP_PROCESSING(SSfastprocess, src)
	SSshuttle.clearHostileEnvironment(src)
	SSmapping.remove_nuke_threat(src)
	for(var/A in GLOB.ai_list)
		var/mob/living/silicon/ai/AI = A
		if(AI.doomsday_device == src)
			AI.doomsday_device = null
	if(cancellation_announcement_pending && SSticker?.IsRoundInProgress()) // Bluemoon ADD
		announce_cancellation()
	return ..()

/obj/machinery/doomsday_device/proc/start()
	detonation_timer = world.time + DEFAULT_DOOMSDAY_TIMER
	next_announce = world.time + DOOMSDAY_ANNOUNCE_INTERVAL
	cancellation_announcement_pending = TRUE // Bluemoon ADD
	next_biological_warning = 1 // Bluemoon ADD
	timing = TRUE
	countdown.start()
	emit_core_sparks() // Bluemoon ADD
	START_PROCESSING(SSfastprocess, src)
	SSshuttle.registerHostileEnvironment(src)
	SSmapping.add_nuke_threat(src) //This causes all blue "circuit" tiles on the map to change to animated red icon state.

/obj/machinery/doomsday_device/proc/seconds_remaining()
	. = max(0, (round((detonation_timer - world.time) / 10)))

/obj/machinery/doomsday_device/process()
	// Bluemoon EDIT START
	var/turf/location = get_turf(src)
	if(!location || !is_station_level(location.z))
		SSshuttle.clearHostileEnvironment(src)
		qdel(src)
		return
	// Bluemoon EDIT END
	if(!timing)
		STOP_PROCESSING(SSfastprocess, src)
		return
	var/sec_left = seconds_remaining()
	if(!sec_left)
		timing = FALSE
		detonate()
		return // Bluemoon ADD
	if(world.time >= next_sparks) // Bluemoon ADD
		emit_core_sparks()
	if(world.time >= next_announce) // Bluemoon EDIT
		var/unit = ru_plural(sec_left, "СЃРµРєСѓРЅРґР°", "СЃРµРєСѓРЅРґС‹", "СЃРµРєСѓРЅРґ")
		minor_announce("[sec_left] [unit] РґРѕ РЅР°С‡Р°Р»Р° РіР»РѕР±Р°Р»СЊРЅРѕР№ РїСЂРѕС†РµРґСѓСЂС‹ Р±РёРѕР»РѕРіРёС‡РµСЃРєРѕР№ СЌРєСЃС‚РµСЂРјРёРЅР°С†РёРё.", "РЈРіСЂРѕР·Р° СЌРєСЃС‚РµСЂРјРёРЅР°С†РёРё", silent = TRUE)
		next_announce += DOOMSDAY_ANNOUNCE_INTERVAL
	announce_biological_warning(sec_left, GLOB.player_list) // Bluemoon ADD

// Bluemoon ADD START
/obj/machinery/doomsday_device/proc/emit_core_sparks()
	next_sparks = world.time + 2 SECONDS
	if(QDELETED(sparks))
		sparks = new
		sparks.set_up(3, FALSE, src)
		sparks.attach(src)
	sparks.start()

/obj/machinery/doomsday_device/proc/is_organic_target(mob/living/target)
	return !issilicon(target) && !isdrone(target) && !isipcperson(target) && !isrobotic(target) && !(target.mob_biotypes & MOB_ROBOTIC)

/obj/machinery/doomsday_device/proc/announce_biological_warning(seconds_left, list/recipients)
	var/message
	// Р•СЃР»Рё РѕС‚СЃС‡С‘С‚ СЂРµР·РєРѕ СЃРѕРєСЂР°С‚РёР»Рё С‡РµСЂРµР· VV, РЅРµ Р·Р°СЃС‹РїР°РµРј РёРіСЂРѕРєРѕРІ СѓР¶Рµ РїСЂРѕРїСѓС‰РµРЅРЅС‹РјРё РїСЂРµРґСѓРїСЂРµР¶РґРµРЅРёСЏРјРё.
	while(next_biological_warning <= length(biological_warnings) && seconds_left <= biological_warnings[next_biological_warning][1])
		message = biological_warnings[next_biological_warning][2]
		next_biological_warning++
	if(!message)
		return
	var/warning_message = span_userdanger(message)
	for(var/mob/living/carbon/human/target in recipients)
		if(QDELETED(target) || target.stat == DEAD || !is_organic_target(target))
			continue
		var/turf/location = get_turf(target)
		if(location && is_station_level(location.z))
			to_chat(target, warning_message)
// Bluemoon ADD END

/obj/machinery/doomsday_device/proc/detonate()
	set waitfor = FALSE
	sound_to_playing_players('sound/machines/alarm.ogg')
	// Bluemoon EDIT START
	sleep(10 SECONDS)
	if(QDELETED(src))
		return
	var/mob/living/silicon/ai/controller = loc
	if(!istype(controller))
		controller = null
	var/controller_name = controller?.name || "РЅРµРёР·РІРµСЃС‚РЅРѕРіРѕ РР"
	SSticker.scheduled_round_end_at = max(SSticker.scheduled_round_end_at, world.time + 20 SECONDS)
	var/list/rebooting_ipcs = apply_extermination_wave(GLOB.mob_living_list.Copy())
	// Р‘РµСЂС‘Рј С‚РµРєСѓС‰РёС… РјРѕР±РѕРІ РєР»РёРµРЅС‚РѕРІ: С‡Р°СЃС‚СЊ РёРіСЂРѕРєРѕРІ СѓР¶Рµ РїРµСЂРµС€Р»Р° РІ РїСЂРёР·СЂР°РєРѕРІ РїРѕСЃР»Рµ РіРёР±Р°.
	for(var/client/viewer as anything in GLOB.clients)
		if(viewer.mob && !isnewplayer(viewer.mob))
			shake_camera(viewer.mob, 2.5 SECONDS, 3)
	if(length(rebooting_ipcs))
		sleep(DOOMSDAY_IPC_REBOOT_TIME)
		finish_ipc_reboot(rebooting_ipcs, controller_name, QDELETED(controller) ? null : controller)
	// Bluemoon EDIT END

// Bluemoon ADD START
/obj/machinery/doomsday_device/proc/announce_cancellation()
	var/centcom_report = jointext(list(
		"РџРѕСЃР»Рµ РїСЂРµРєСЂР°С‰РµРЅРёСЏ Р°РєС‚РёРІРЅРѕСЃС‚Рё СѓРїСЂР°РІР»СЏСЋС‰РµРіРѕ СЏРґСЂР° Р·Р°С„РёРєСЃРёСЂРѕРІР°РЅРѕ СЂРµР·РєРѕРµ РёР·РјРµРЅРµРЅРёРµ С‚СЂР°РµРєС‚РѕСЂРёРё РЅР°РІРµРґРµРЅРёСЏ РєРѕР»РѕСЃСЃР°Р»СЊРЅРѕРіРѕ РѕР±СЉРµРєС‚Р°.",
		"РќРµРїРѕСЃСЂРµРґСЃС‚РІРµРЅРЅРѕ РїРµСЂРµРґ РІС‹СЃС‚СЂРµР»РѕРј РєРѕР»РѕСЃСЃ РёР·РјРµРЅРёР» РЅР°РїСЂР°РІР»РµРЅРёРµ РѕСЂСѓРґРёСЏ, РІ СЂРµР·СѓР»СЊС‚Р°С‚Рµ С‡РµРіРѕ СЌРЅРµСЂРіРµС‚РёС‡РµСЃРєРёР№ Р·Р°СЂСЏРґ РїСЂРѕС€С‘Р» РјРёРјРѕ СЃС‚Р°РЅС†РёРё, РЅРµ Р·Р°РґРµРІ РµС‘.",
		"Р’СЃРєРѕСЂРµ РїРѕСЃР»Рµ РІС‹СЃС‚СЂРµР»Р° РѕР±СЉРµРєС‚ РѕРєР°Р·Р°Р»СЃСЏ РѕС…РІР°С‡РµРЅ РјРѕС‰РЅРµР№С€РёРј СЌРЅРµСЂРіРµС‚РёС‡РµСЃРєРёРј РІР·СЂС‹РІРѕРј. РџРѕСЃР»РµРґСѓСЋС‰РёРµ РЅР°Р±Р»СЋРґРµРЅРёСЏ РЅРµ РІС‹СЏРІРёР»Рё РЅРёРєР°РєРёС… РїСЂРёР·РЅР°РєРѕРІ РµРіРѕ СЃСѓС‰РµСЃС‚РІРѕРІР°РЅРёСЏ. РљРѕР»РѕСЃСЃ РёСЃС‡РµР· РІРјРµСЃС‚Рµ СЃ РѕСЃС‚Р°С‚РєР°РјРё СЌРЅРµСЂРіРµС‚РёС‡РµСЃРєРѕР№ СЃРёРіРЅР°С‚СѓСЂС‹.",
		"РЈРіСЂРѕР·Р° РґР»СЏ СЃС‚Р°РЅС†РёРё СѓСЃС‚СЂР°РЅРµРЅР°. РџСЂРёС‡РёРЅС‹ РёР·РјРµРЅРµРЅРёСЏ С‚СЂР°РµРєС‚РѕСЂРёРё Рё РїРѕСЃР»РµРґСѓСЋС‰РµРіРѕ СЃР°РјРѕСѓРЅРёС‡С‚РѕР¶РµРЅРёСЏ РѕР±СЉРµРєС‚Р° РѕСЃС‚Р°СЋС‚СЃСЏ РЅРµРёР·РІРµСЃС‚РЅС‹РјРё.",
		"...РќР°РґРµРµРјСЃСЏ, РІС‹СЃС‚СЂРµР» РІСЃС‘-С‚Р°РєРё РЅРµ Р±С‹Р» РЅР°РїСЂР°РІР»РµРЅ РІ РєР°РєСѓСЋ-РЅРёР±СѓРґСЊ РїР»Р°РЅРµС‚Сѓ?",
	), "\n\n")
	priority_announce(centcom_report, has_important_message = TRUE)

/obj/machinery/doomsday_device/proc/apply_extermination_wave(list/targets)
	cancellation_announcement_pending = FALSE
	var/list/rebooting_ipcs = list()
	for(var/mob/living/target as anything in targets)
		if(QDELETED(target))
			continue
		var/turf/location = get_turf(target)
		if(!location || !is_station_level(location.z))
			continue
		if(isipcperson(target))
			if(target.stat != DEAD)
				target.buckled?.unbuckle_mob(target, force = TRUE)
				target.Knockdown(DOOMSDAY_IPC_REBOOT_TIME, ignore_canstun = TRUE)
				rebooting_ipcs += target
			continue
		if(!is_organic_target(target))
			continue
		to_chat(target, span_userdanger("Р’РѕР»РЅР° Р±РёРѕР»РѕРіРёС‡РµСЃРєРѕР№ СЌРєСЃС‚РµСЂРјРёРЅР°С†РёРё СЂР°Р·СЂС‹РІР°РµС‚ РІР°СЃ РЅР° С‡Р°СЃС‚Рё!"))
		// РЁС‚Р°С‚РЅС‹Р№ gib() РїСЂРѕРёРіСЂС‹РІР°РµС‚ Р°РЅРёРјР°С†РёСЋ С‚РѕР»СЊРєРѕ РґР»СЏ СЃС‚РѕСЏС‰РµР№ С†РµР»Рё.
		if(target.lying && !HAS_TRAIT(target, TRAIT_ONELIFE))
			target.gib_animation()
		target.gib()
	return rebooting_ipcs

/obj/machinery/doomsday_device/proc/finish_ipc_reboot(list/rebooting_ipcs, controller_name, mob/living/silicon/ai/controller)
	for(var/mob/living/carbon/human/target as anything in rebooting_ipcs)
		if(QDELETED(target) || target.stat == DEAD || !isipcperson(target))
			continue
		target.apply_status_effect(/datum/status_effect/malf_protocol_breach, HAS_TRAIT(target, TRAIT_MINDSHIELD), controller_name, controller, TRUE)
// Bluemoon ADD END


//AI Turret Upgrade: Increases the health and damage of all turrets.
/datum/AI_Module/large/upgrade_turrets
	module_name = "РњРѕРґРµСЂРЅРёР·Р°С†РёСЏ РўСѓСЂРµР»РµР№"
	mod_pick_name = "turret"
	description = "РЈР»СѓС‡С€Р°РµС‚ РїСЂРѕС‡РЅРѕСЃС‚СЊ Рё СѓСЂРѕРЅ РІСЃРµС… С‚СѓСЂРµР»РµР№ РР. Р­С„С„РµРєС‚ РїРѕСЃС‚РѕСЏРЅРµРЅ."
	cost = 30
	upgrade = TRUE
	unlock_text = "<span class='notice'>Р’С‹ РїРµСЂРµРЅР°РїСЂР°РІР»СЏРµС‚Рµ РїРёС‚Р°РЅРёРµ Рє С‚СѓСЂРµР»СЏРј, Р·РЅР°С‡РёС‚РµР»СЊРЅРѕ СѓРІРµР»РёС‡РёРІР°СЏ РёС… Р±РѕРµРІСѓСЋ СЌС„С„РµРєС‚РёРІРЅРѕСЃС‚СЊ.</span>"
	unlock_sound = 'sound/items/rped.ogg'

/datum/AI_Module/large/upgrade_turrets/upgrade(mob/living/silicon/ai/AI)
	for(var/obj/machinery/porta_turret/ai/turret in GLOB.machines)
		turret.obj_integrity += 30
		turret.lethal_projectile = /obj/item/projectile/beam/laser/heavylaser //Once you see it, you will know what it means to FEAR.
		turret.lethal_projectile_sound = 'sound/weapons/lasercannonfire.ogg'


//Hostile Station Lockdown: Locks, bolts, and electrifies every airlock on the station. After 90 seconds, the doors reset.
/datum/AI_Module/large/lockdown
	module_name = "Р‘Р»РѕРєРёСЂРѕРІРєР° РЎС‚Р°РЅС†РёРё"
	mod_pick_name = "lockdown"
	description = "РџРµСЂРµРіСЂСѓР¶Р°РµС‚ СЃРµС‚СЊ СѓРїСЂР°РІР»РµРЅРёСЏ С€Р»СЋР·Р°РјРё Рё РїРѕР¶Р°СЂРЅС‹РјРё РґРІРµСЂСЏРјРё, Р·Р°РєСЂС‹РІР°СЏ РёС… РЅР° Р±РѕР»С‚С‹ Рё СЌР»РµРєС‚СЂРёР·СѓСЏ. РЎРµС‚СЊ РїРµСЂРµР·Р°РіСЂСѓР·РёС‚СЃСЏ С‡РµСЂРµР· 90 СЃРµРєСѓРЅРґ."
	cost = 30
	one_purchase = TRUE
	power_type = /datum/action/innate/ai/lockdown
	unlock_text = "<span class='notice'>Р’С‹ Р·Р°РіСЂСѓР¶Р°РµС‚Рµ СЃРїСЏС‰РёР№ С‚СЂРѕСЏРЅ РІ СЃРёСЃС‚РµРјСѓ СѓРїСЂР°РІР»РµРЅРёСЏ РґРІРµСЂСЏРјРё. Р“РѕС‚РѕРІ Рє Р°РєС‚РёРІР°С†РёРё.</span>"
	unlock_sound = 'sound/machines/boltsdown.ogg'

/datum/action/innate/ai/lockdown
	name = "Lockdown"
	desc = "Closes, bolts, and depowers every airlock, firelock, and blast door on the station. After 90 seconds, they will reset themselves."
	button_icon_state = "lockdown"
	uses = 1

/datum/action/innate/ai/lockdown/Activate()
	for(var/obj/machinery/door/D in GLOB.airlocks)
		if(!is_station_level(D.z))
			continue
		INVOKE_ASYNC(D, TYPE_PROC_REF(/obj/machinery/door, hostile_lockdown), owner)
		addtimer(CALLBACK(D, TYPE_PROC_REF(/obj/machinery/door, disable_lockdown)), 900)

	var/obj/machinery/computer/communications/C = locate() in GLOB.machines
	if(C)
		C.post_status("alert", "lockdown")

	minor_announce("Р’СЂРµРґРѕРЅРѕСЃРЅРѕРµ РїСЂРѕРіСЂР°РјРјРЅРѕРµ РѕР±РµСЃРїРµС‡РµРЅРёРµ РѕР±РЅР°СЂСѓР¶РµРЅРѕ РІ СЃРёСЃС‚РµРјРµ РєРѕРЅС‚СЂРѕР»СЏ С€Р»+СЋР·РѕРІ. Р—Р°РґРµР№СЃС‚РІРѕРІР°РЅС‹ РїСЂРѕС‚РѕРєРѕР»С‹ РёР·РѕР»СЏС†РёРё. РџРѕР¶Р°Р»СѓР№СЃС‚Р°, СЃРѕС…СЂР°РЅСЏР№С‚Рµ СЃРїРѕРєРѕР№СЃС‚РІРёРµ.","Р’РќРРњРђРќРР•: РЈРЇР—Р’РРњРћРЎРўР¬ РЎР•РўР", TRUE)
	to_chat(owner, "<span class='danger'>Lockdown initiated. Network reset in 90 seconds.</span>")
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(minor_announce),
		"РђРІС‚РѕРјР°С‚РёС‡РµСЃРєР°СЏ РїРµСЂРµР·Р°РіСЂСѓР·РєР° СЃРёСЃС‚РµРјС‹ Р·Р°РІРµСЂС€РµРЅР°. РҐРѕСЂРѕС€РµРіРѕ РІР°Рј РґРЅСЏ.",
		"РџР•Р Р•Р—РђР“Р РЈР—РљРђ РЎР•РўР:"), 900)


//Destroy RCDs: Detonates all non-cyborg RCDs on the station.
/datum/AI_Module/large/destroy_rcd
	module_name = "Р”РµС‚РѕРЅР°С†РёСЏ RCD"
	mod_pick_name = "rcd"
	description = "РџРѕСЃС‹Р»Р°РµС‚ СЃРїРµС†РёР°Р»РёР·РёСЂРѕРІР°РЅРЅС‹Р№ РёРјРїСѓР»СЊСЃ, РїРѕРґСЂС‹РІР°СЋС‰РёР№ РІСЃРµ РїРµСЂРµРЅРѕСЃРЅС‹Рµ RCD РЅР° СЃС‚Р°РЅС†РёРё (РєСЂРѕРјРµ РєРёР±РѕСЂРіРѕРІ)."
	cost = 25
	one_purchase = TRUE
	power_type = /datum/action/innate/ai/destroy_rcds
	unlock_text = "<span class='notice'>Р’С‹ РЅР°СЃС‚СЂРѕРёР»Рё СЃРІРѕРё СЂР°РґРёРѕСЃРёСЃС‚РµРјС‹ РЅР° С‡Р°СЃС‚РѕС‚Сѓ РґРµС‚РѕРЅР°С†РёРё RCD. РЎРёРіРЅР°Р» РіРѕС‚РѕРІ Рє РѕС‚РїСЂР°РІРєРµ.</span>"
	unlock_sound = 'sound/items/timer.ogg'

/datum/action/innate/ai/destroy_rcds
	name = "Destroy RCDs"
	desc = "Detonate all non-cyborg RCDs on the station."
	button_icon_state = "detonate_rcds"
	uses = 1
	cooldown_period = 100

/datum/action/innate/ai/destroy_rcds/Activate()
	for(var/I in GLOB.rcd_list)
		if(!istype(I, /obj/item/construction/rcd/borg)) //Ensures that cyborg RCDs are spared.
			var/obj/item/construction/rcd/RCD = I
			RCD.detonate_pulse()
	to_chat(owner, "<span class='danger'>RCD detonation pulse emitted.</span>")
	owner.playsound_local(owner, 'sound/machines/twobeep.ogg', 50, 0)


//Unlock Mech Domination: Unlocks the ability to dominate mechs. Big shocker, right?
/datum/AI_Module/large/mecha_domination
	module_name = "Р’Р·Р»РѕРј РњРµС…РѕРІ"
	mod_pick_name = "mechjack"
	description = "РџРѕР·РІРѕР»СЏРµС‚ Р·Р°С…РІР°С‚С‹РІР°С‚СЊ СѓРїСЂР°РІР»РµРЅРёРµ РјРµС…Р°РјРё, РІС‹Р±СЂР°СЃС‹РІР°СЏ РїРёР»РѕС‚Р°. Р’РЅРёРјР°РЅРёРµ: РїРѕСЃР»Рµ Р·Р°РіСЂСѓР·РєРё РІ РјРµС…Р° РІС‹ РЅРµ СЃРјРѕР¶РµС‚Рµ РµРіРѕ РїРѕРєРёРЅСѓС‚СЊ."
	cost = 30
	upgrade = TRUE
	unlock_text = "<span class='notice'>Р’РёСЂСѓСЃРЅС‹Р№ РїР°РєРµС‚ СЃРєРѕРјРїРёР»РёСЂРѕРІР°РЅ. Р’С‹Р±РµСЂРёС‚Рµ С†РµР»СЊ. РџРѕС‚РµСЂСЏ СЃРёРіРЅР°Р»Р° СЃРѕ СЃС‚Р°РЅС†РёРµР№ РїСЂРёРІРµРґРµС‚ Рє РЅРµРјРµРґР»РµРЅРЅРѕР№ Р±Р»РѕРєРёСЂРѕРІРєРµ СЃРёСЃС‚РµРј.</span>"
	unlock_sound = 'sound/mecha/nominal.ogg'

/datum/AI_Module/large/mecha_domination/upgrade(mob/living/silicon/ai/AI)
	AI.can_dominate_mechs = TRUE //Yep. This is all it does. Honk!


//Thermal Sensor Override: Unlocks the ability to disable all fire alarms from doing their job.
/datum/AI_Module/large/break_fire_alarms
	module_name = "РћС‚РєР»СЋС‡РµРЅРёРµ РўРµСЂРјРѕРґР°С‚С‡РёРєРѕРІ"
	mod_pick_name = "burnpigs"
	description = "РћС‚РєР»СЋС‡Р°РµС‚ СЃРµРЅСЃРѕСЂС‹ РѕРіРЅСЏ РЅР° РІСЃРµС… РїРѕР¶Р°СЂРЅС‹С… С‚СЂРµРІРѕРіР°С…. РћРЅРё РїРµСЂРµСЃС‚Р°РЅСѓС‚ СЂРµР°РіРёСЂРѕРІР°С‚СЊ РЅР° РїРѕР¶Р°СЂ Р°РІС‚РѕРјР°С‚РёС‡РµСЃРєРё."
	one_purchase = TRUE
	cost = 25
	power_type = /datum/action/innate/ai/break_fire_alarms
	unlock_text = "<span class='notice'>Р’С‹ Р·Р°РјРµРЅРёР»Рё РџРћ РїРѕР¶Р°СЂРЅС‹С… С‚СЂРµРІРѕРі. РўРµРїРµСЂСЊ РѕРЅРё Р±СѓРґСѓС‚ СЂР°Р±РѕС‚Р°С‚СЊ С‚РѕР»СЊРєРѕ РІ СЂСѓС‡РЅРѕРј СЂРµР¶РёРјРµ.</span>"
	unlock_sound = 'goon/sound/machinery/firealarm.ogg'

/datum/action/innate/ai/break_fire_alarms
	name = "Override Thermal Sensors"
	desc = "Disables the automatic temperature sensing on all fire alarms, making them effectively useless."
	button_icon_state = "break_fire_alarms"
	uses = 1

/datum/action/innate/ai/break_fire_alarms/Activate()
	for(var/obj/machinery/firealarm/F in GLOB.machines)
		if(!is_station_level(F.z))
			continue
		F.obj_flags |= EMAGGED
		F.update_icon()
	to_chat(owner, "<span class='notice'>All thermal sensors on the station have been disabled. Fire alerts will no longer be recognized.</span>")
	owner.playsound_local(owner, 'sound/machines/terminal_off.ogg', 50, 0)


//Air Alarm Safety Override: Unlocks the ability to enable flooding on all air alarms.
/datum/AI_Module/large/break_air_alarms
	module_name = "Р’Р·Р»РѕРј Р’РѕР·РґСѓС€РЅРѕР№ РЎРёСЃС‚РµРјС‹"
	mod_pick_name = "allow_flooding"
	description = "РЎРЅРёРјР°РµС‚ РѕРіСЂР°РЅРёС‡РµРЅРёСЏ Р±РµР·РѕРїР°СЃРЅРѕСЃС‚Рё СЃ РІРѕР·РґСѓС€РЅС‹С… РєРѕРЅС‚СЂРѕР»Р»РµСЂРѕРІ. Р­С‚Рѕ РїРѕР·РІРѕР»РёС‚ РёСЃРїРѕР»СЊР·РѕРІР°С‚СЊ СЂРµР¶РёРј Р·Р°С‚РѕРїР»РµРЅРёСЏ"
	one_purchase = TRUE
	cost = 50
	power_type = /datum/action/innate/ai/break_air_alarms
	unlock_text = "<span class='notice'>РџСЂРѕС‚РѕРєРѕР»С‹ Р±РµР·РѕРїР°СЃРЅРѕСЃС‚Рё СѓРґР°Р»РµРЅС‹. Р РµР¶РёРј 'Р—Р°С‚РѕРїР»РµРЅРёРµ' РіРѕС‚РѕРІ Рє РёСЃРїРѕР»СЊР·РѕРІР°РЅРёСЋ... РІС‹ С‡СѓРґРѕРІРёС‰Рµ.</span>"
	unlock_sound = 'sound/effects/space_wind.ogg'

/datum/action/innate/ai/break_air_alarms
	name = "Override Air Alarm Safeties"
	desc = "Enables the Flood setting on all air alarms."
	button_icon_state = "break_air_alarms"
	uses = 1

/datum/action/innate/ai/break_air_alarms/Activate()
	for(var/obj/machinery/airalarm/AA in GLOB.machines)
		if(!is_station_level(AA.z))
			continue
		AA.obj_flags |= EMAGGED
	to_chat(owner, "<span class='notice'>All air alarm safeties on the station have been overridden. Air alarms may now use the Flood environmental mode.</span>")
	owner.playsound_local(owner, 'sound/machines/terminal_off.ogg', 50, 0)


//Overload Machine: Allows the AI to overload a machine, detonating it after a delay. Two uses per purchase.
/datum/AI_Module/small/overload_machine
	module_name = "РџРµСЂРµРіСЂСѓР·РєР° РћР±РѕСЂСѓРґРѕРІР°РЅРёСЏ"
	mod_pick_name = "overload"
	description = "Р’С‹Р·С‹РІР°РµС‚ РїРµСЂРµРіСЂРµРІ СЌР»РµРєС‚СЂРёС‡РµСЃРєРѕРіРѕ РїСЂРёР±РѕСЂР°, РїСЂРёРІРѕРґСЏ Рє РІР·СЂС‹РІСѓ. 2 Р·Р°СЂСЏРґР° Р·Р° РїРѕРєСѓРїРєСѓ."
	cost = 20
	power_type = /datum/action/innate/ai/ranged/overload_machine
	unlock_text = "<span class='notice'>Р’С‹ РїРѕР»СѓС‡РёР»Рё РґРѕСЃС‚СѓРї Рє СѓРїСЂР°РІР»РµРЅРёСЋ РїРёС‚Р°РЅРёРµРј РѕС‚РґРµР»СЊРЅС‹С… СѓР·Р»РѕРІ РѕР±РѕСЂСѓРґРѕРІР°РЅРёСЏ.</span>"
	unlock_sound = 'sound/effects/comfyfire.ogg' //definitely not comfy, but it's the closest sound to "roaring fire" we have

/datum/action/innate/ai/ranged/overload_machine
	name = "Overload Machine"
	desc = "Overheats a machine, causing a small explosion after a short time."
	button_icon_state = "overload_machine"
	uses = 2
	linked_ability_type = /obj/effect/proc_holder/ranged_ai/overload_machine

/datum/action/innate/ai/ranged/overload_machine/proc/detonate_machine(obj/machinery/M)
	if(M && !QDELETED(M))
		var/turf/T = get_turf(M)
		message_admins("[ADMIN_LOOKUPFLW(usr)] overloaded [M.name] at [ADMIN_VERBOSEJMP(T)].")
		log_game("[key_name(usr)] overloaded [M.name] at [AREACOORD(T)].")
		explosion(get_turf(M), 0, 2, 3, 0)
		if(M) //to check if the explosion killed it before we try to delete it
			qdel(M)

/obj/effect/proc_holder/ranged_ai/overload_machine
	active = FALSE
	ranged_mousepointer = 'icons/effects/overload_machine_target.dmi'
	enable_text = "<span class='notice'>You tap into the station's powernet. Click on a machine to detonate it, or use the ability again to cancel.</span>"
	disable_text = "<span class='notice'>You release your hold on the powernet.</span>"

/obj/effect/proc_holder/ranged_ai/overload_machine/InterceptClickOn(mob/living/caller, params, obj/machinery/target)
	if(..())
		return
	if(ranged_ability_user.incapacitated())
		remove_ranged_ability()
		return
	if(!istype(target))
		to_chat(ranged_ability_user, "<span class='warning'>You can only overload machines!</span>")
		return
	if(is_type_in_typecache(target, GLOB.blacklisted_malf_machines))
		to_chat(ranged_ability_user, "<span class='warning'>You cannot overload that device!</span>")
		return
	ranged_ability_user.playsound_local(ranged_ability_user, "sparks", 50, 0)
	attached_action.adjust_uses(-1)
	target.audible_message("<span class='userdanger'>You hear a loud electrical buzzing sound coming from [target]!</span>")
	addtimer(CALLBACK(attached_action, TYPE_PROC_REF(/datum/action/innate/ai/ranged/overload_machine, detonate_machine), target), 50) //kaboom!
	remove_ranged_ability("<span class='danger'>Overcharging machine...</span>")
	return TRUE


//Override Machine: Allows the AI to override a machine, animating it into an angry, living version of itself.
/datum/AI_Module/small/override_machine
	module_name = "РџРµСЂРµС…РІР°С‚ РћР±РѕСЂСѓРґРѕРІР°РЅРёСЏ"
	mod_pick_name = "override"
	description = "РћР¶РёРІР»СЏРµС‚ РјР°С€РёРЅСѓ, РїСЂРµРІСЂР°С‰Р°СЏ РµС‘ РІ Р°РіСЂРµСЃСЃРёРІРЅРѕРіРѕ РјРёРјРёРєР°, Р°С‚Р°РєСѓСЋС‰РµРіРѕ РІСЃРµС… РІРѕРєСЂСѓРі. 4 Р·Р°СЂСЏРґР°."
	cost = 30
	power_type = /datum/action/innate/ai/ranged/override_machine
	unlock_text = "<span class='notice'>Р’С‹ СЃРєР°С‡Р°Р»Рё РІРёСЂСѓСЃ РёР· 'Space Dark Web' Рё РІРЅРµРґСЂРёР»Рё РµРіРѕ РІ Р»РѕРєР°Р»СЊРЅСѓСЋ СЃРµС‚СЊ.</span>"
	unlock_sound = 'sound/machines/airlock_alien_prying.ogg'

/datum/action/innate/ai/ranged/override_machine
	name = "Override Machine"
	desc = "Animates a targeted machine, causing it to attack anyone nearby."
	button_icon_state = "override_machine"
	uses = 4
	linked_ability_type = /obj/effect/proc_holder/ranged_ai/override_machine

/datum/action/innate/ai/ranged/override_machine/proc/animate_machine(obj/machinery/M)
	if(M && !QDELETED(M))
		new/mob/living/simple_animal/hostile/mimic/copy/machine(get_turf(M), M, owner, 1)

/obj/effect/proc_holder/ranged_ai/override_machine
	active = FALSE
	ranged_mousepointer = 'icons/effects/override_machine_target.dmi'
	enable_text = "<span class='notice'>You tap into the station's powernet. Click on a machine to animate it, or use the ability again to cancel.</span>"
	disable_text = "<span class='notice'>You release your hold on the powernet.</span>"

/obj/effect/proc_holder/ranged_ai/override_machine/InterceptClickOn(mob/living/caller, params, obj/machinery/target)
	if(..())
		return
	if(ranged_ability_user.incapacitated())
		remove_ranged_ability()
		return
	if(!istype(target))
		to_chat(ranged_ability_user, "<span class='warning'>You can only animate machines!</span>")
		return
	if(!target.can_be_overridden() || is_type_in_typecache(target, GLOB.blacklisted_malf_machines))
		to_chat(ranged_ability_user, "<span class='warning'>That machine can't be overridden!</span>")
		return
	ranged_ability_user.playsound_local(ranged_ability_user, 'sound/misc/interference.ogg', 50, 0)
	attached_action.adjust_uses(-1)
	target.audible_message("<span class='userdanger'>You hear a loud electrical buzzing sound coming from [target]!</span>")
	addtimer(CALLBACK(attached_action, TYPE_PROC_REF(/datum/action/innate/ai/ranged/override_machine, animate_machine), target), 50) //kabeep!
	remove_ranged_ability("<span class='danger'>Sending override signal...</span>")
	return TRUE


//Robotic Factory: Places a large machine that converts humans that go through it into cyborgs. Unlocking this ability removes shunting.
/datum/AI_Module/large/place_cyborg_transformer
	module_name = "Р РѕР±РѕС‚РёР·РёСЂРѕРІР°РЅРЅР°СЏ Р¤Р°Р±СЂРёРєР°"
	mod_pick_name = "cyborgtransformer"
	description = "РџРѕР·РІРѕР»СЏРµС‚ РїРѕСЃС‚СЂРѕРёС‚СЊ РїСЂРµРѕР±СЂР°Р·РѕРІР°С‚РµР»СЊ РІ РєРёР±РѕСЂРіРѕРІ. Р’РќРРњРђРќРР•: РЈСЃС‚Р°РЅРѕРІРєР° СЌС‚РѕРіРѕ РјРѕРґСѓР»СЏ РґРµР»Р°РµС‚ РЅРµРІРѕР·РјРѕР¶РЅС‹Рј РёСЃРїРѕР»СЊР·РѕРІР°РЅРёРµ РЁР°РЅС‚Р° (Shunting)."
	cost = 100
	one_purchase = TRUE
	power_type = /datum/action/innate/ai/place_transformer
	unlock_text = "<span class='notice'>Р’С‹ СЃРІСЏР·Р°Р»РёСЃСЊ СЃРѕ 'Space Amazon' Рё Р·Р°РєР°Р·Р°Р»Рё СЌРєСЃРїСЂРµСЃСЃ-РґРѕСЃС‚Р°РІРєСѓ РѕР±РѕСЂСѓРґРѕРІР°РЅРёСЏ РґР»СЏ С„Р°Р±СЂРёРєРё.</span>"
	unlock_sound = 'sound/machines/ping.ogg'

/datum/action/innate/ai/place_transformer
	name = "Place Robotics Factory"
	desc = "Places a machine that converts humans into cyborgs. Conveyor belts included!"
	button_icon_state = "robotic_factory"
	uses = 1
	auto_use_uses = FALSE //So we can attempt multiple times
	var/list/turfOverlays

/datum/action/innate/ai/place_transformer/New()
	..()
	for(var/i in 1 to 3)
		var/image/I = image("icon"='icons/turf/overlays.dmi')
		LAZYADD(turfOverlays, I)

/datum/action/innate/ai/place_transformer/Activate()
	if(!owner_AI.can_place_transformer(src))
		return
	active = TRUE
	if(alert(owner, "Are you sure you want to place the machine here?", "Are you sure?", "Yes", "No") == "No")
		active = FALSE
		return
	if(!owner_AI.can_place_transformer(src))
		active = FALSE
		return
	var/turf/T = get_turf(owner_AI.eyeobj)
	var/obj/machinery/transformer/conveyor = new(T)
	conveyor.masterAI = owner
	playsound(T, 'sound/effects/phasein.ogg', 100, 1)
	owner_AI.can_shunt = FALSE
	to_chat(owner, "<span class='warning'>You are no longer able to shunt your core to APCs.</span>")
	adjust_uses(-1)

/mob/living/silicon/ai/proc/remove_transformer_image(datum/weakref/client_ref, image/I, turf/T)
	var/client/C = client_ref?.resolve()
	if(C && I.loc == T)
		C.images -= I

/mob/living/silicon/ai/proc/can_place_transformer(datum/action/innate/ai/place_transformer/action)
	if(!eyeobj || !in_network_core() || incapacitated() || !action)
		return
	var/turf/middle = get_turf(eyeobj)
	var/list/turfs = list(middle, locate(middle.x - 1, middle.y, middle.z), locate(middle.x + 1, middle.y, middle.z))
	var/alert_msg = "There isn't enough room! Make sure you are placing the machine in a clear area and on a floor."
	var/success = TRUE
	for(var/n in 1 to 3) //We have to do this instead of iterating normally because of how overlay images are handled
		var/turf/T = turfs[n]
		if(!isfloorturf(T))
			success = FALSE
		var/datum/camerachunk/C = GLOB.cameranet.getCameraChunk(T.x, T.y, T.z)
		if(!C.visibleTurfs[T])
			alert_msg = "You don't have camera vision of this location!"
			success = FALSE
		for(var/atom/movable/AM in T.contents)
			if(AM.density)
				alert_msg = "That area must be clear of objects!"
				success = FALSE
		var/image/I = action.turfOverlays[n]
		I.loc = T
		client.images += I
		I.icon_state = "[success ? "green" : "red"]Overlay" //greenOverlay and redOverlay for success and failure respectively
		addtimer(CALLBACK(src, PROC_REF(remove_transformer_image), WEAKREF(client), I, T), 30)
	if(!success)
		to_chat(src, "<span class='warning'>[alert_msg]</span>")
	return success


//Blackout: Overloads a random number of lights across the station. Three uses.
/datum/AI_Module/small/blackout
	module_name = "Р‘Р»СЌРєР°СѓС‚"
	mod_pick_name = "blackout"
	description = "РџРѕРїС‹С‚РєР° РїРµСЂРµРіСЂСѓР·РёС‚СЊ РѕСЃРІРµС‚РёС‚РµР»СЊРЅС‹Рµ С†РµРїРё СЃС‚Р°РЅС†РёРё, СѓРЅРёС‡С‚РѕР¶Р°СЏ С‡Р°СЃС‚СЊ Р»Р°РјРї. РўСЂРё РёСЃРїРѕР»СЊР·РѕРІР°РЅРёСЏ."
	cost = 15
	power_type = /datum/action/innate/ai/blackout
	unlock_text = "<span class='notice'>Р’С‹ РїРѕРґРєР»СЋС‡Р°РµС‚РµСЃСЊ Рє СЌРЅРµСЂРіРѕСЃРµС‚Рё Рё РЅР°РїСЂР°РІР»СЏРµС‚Рµ РёР·Р±С‹С‚РѕС‡РЅСѓСЋ СЌРЅРµСЂРіРёСЋ РІ СЃРёСЃС‚РµРјСѓ РѕСЃРІРµС‰РµРЅРёСЏ СЃС‚Р°РЅС†РёРё.</span>"
	unlock_sound = "sparks"

/datum/action/innate/ai/blackout
	name = "Blackout"
	desc = "Overloads random lights across the station."
	button_icon_state = "blackout"
	uses = 3
	auto_use_uses = FALSE

/datum/action/innate/ai/blackout/New()
	..()
	desc = "[desc] It has [uses] use\s remaining."

/datum/action/innate/ai/blackout/Activate()
	for(var/obj/machinery/power/apc/apc in GLOB.apcs_list)
		if(prob(30 * apc.overload))
			apc.overload_lighting()
		else
			apc.overload++
	to_chat(owner, "<span class='notice'>Overcurrent applied to the powernet.</span>")
	owner.playsound_local(owner, "sparks", 50, 0)
	adjust_uses(-1)
	if(QDELETED(src) || uses) //Not sure if not having src here would cause a runtime, so it's here to be safe
		return
	desc = "[initial(desc)] It has [uses] use\s remaining."
	UpdateButtons()

//Disable Emergency Lights
/datum/AI_Module/small/emergency_lights
	module_name = "РћС‚РєР»СЋС‡РµРЅРёРµ Р°РІР°СЂРёР№РЅРѕРіРѕ РѕСЃРІРµС‰РµРЅРёСЏ"
	mod_pick_name = "disable_emergency_lights"
	description = "Р Р°Р·СЂС‹РІР°РµС‚ С†РµРїРё Р°РІР°СЂРёР№РЅРѕРіРѕ РѕСЃРІРµС‰РµРЅРёСЏ РїРѕ РІСЃРµР№ СЃС‚Р°РЅС†РёРё. Р’ СЃР»СѓС‡Р°Рµ РїРѕС‚РµСЂРё РїРёС‚Р°РЅРёСЏ Р»Р°РјРїС‹ РЅРµ Р±СѓРґСѓС‚ РїРµСЂРµРєР»СЋС‡Р°С‚СЊСЃСЏ РЅР° СЂРµР·РµСЂРІРЅС‹Рµ РёСЃС‚РѕС‡РЅРёРєРё СЌРЅРµСЂРіРёРё."
	cost = 10
	one_purchase = TRUE
	power_type = /datum/action/innate/ai/emergency_lights
	unlock_text = "<span class='notice'>Р’С‹ РїРѕРґРєР»СЋС‡Р°РµС‚РµСЃСЊ Рє СЌРЅРµСЂРіРѕСЃРµС‚Рё Рё РЅР°С…РѕРґРёС‚Рµ СЃРѕРµРґРёРЅРµРЅРёСЏ РјРµР¶РґСѓ РѕСЃРІРµС‚РёС‚РµР»СЊРЅС‹РјРё РїСЂРёР±РѕСЂР°РјРё Рё РёС… СЂРµР·РµСЂРІРЅС‹РјРё СЃРёСЃС‚РµРјР°РјРё.</span>"
	unlock_sound = "sparks"

/datum/action/innate/ai/emergency_lights
	name = "Disable Emergency Lights"
	desc = "Disables all emergency lighting. Note that emergency lights can be restored through reboot at an APC."
	button_icon_state = "emergency_lights"
	uses = 1

/datum/action/innate/ai/emergency_lights/Activate()
	for(var/obj/machinery/light/L in GLOB.machines)
		if(is_station_level(L.z))
			L.no_emergency = TRUE
			INVOKE_ASYNC(L, TYPE_PROC_REF(/obj/machinery/light, update), FALSE)
		CHECK_TICK
	to_chat(owner, "<span class='notice'>Emergency light connections severed.</span>")
	owner.playsound_local(owner, 'sound/effects/light_flicker.ogg', 50, FALSE)


//Reactivate Camera Network: Reactivates up to 30 cameras across the station.
/datum/AI_Module/small/reactivate_cameras
	module_name = "Р’РѕСЃСЃС‚Р°РЅРѕРІР»РµРЅРёРµ СЃРµС‚Рё РєР°РјРµСЂ"
	mod_pick_name = "recam"
	description = "Р—Р°РїСѓСЃРєР°РµС‚ РґРёР°РіРЅРѕСЃС‚РёРєСѓ РІСЃРµР№ СЃРµС‚Рё РІРёРґРµРѕРЅР°Р±Р»СЋРґРµРЅРёСЏ, СЃР±СЂР°СЃС‹РІР°СЏ С„РѕРєСѓСЃ Рё РїРµСЂРµРЅР°РїСЂР°РІР»СЏСЏ РїРёС‚Р°РЅРёРµ РЅР° РЅРµРёСЃРїСЂР°РІРЅС‹Рµ СѓСЃС‚СЂРѕР№СЃС‚РІР°. РџРѕР·РІРѕР»СЏРµС‚ РІРѕСЃСЃС‚Р°РЅРѕРІРёС‚СЊ РґРѕ 30 РєР°РјРµСЂ."
	cost = 10
	one_purchase = TRUE
	power_type = /datum/action/innate/ai/reactivate_cameras
	unlock_text = "<span class='notice'>Р’С‹ РІС‹РїСѓСЃРєР°РµС‚Рµ РЅР°РЅРѕСЂРѕР±РѕС‚РѕРІ РІ СЃРёСЃС‚РµРјСѓ РІРёРґРµРѕРЅР°Р±Р»СЋРґРµРЅРёСЏ.</span>"
	unlock_sound = 'sound/items/wirecutter.ogg'

/datum/action/innate/ai/reactivate_cameras
	name = "Reactivate Cameras"
	desc = "Reactivates disabled cameras across the station; remaining uses can be used later."
	button_icon_state = "reactivate_cameras"
	uses = 30
	auto_use_uses = FALSE
	cooldown_period = 30

/datum/action/innate/ai/reactivate_cameras/New()
	..()
	desc = "[desc] It has [uses] use\s remaining."

/datum/action/innate/ai/reactivate_cameras/Activate()
	var/fixed_cameras = 0
	for(var/V in GLOB.cameranet.cameras)
		if(!uses)
			break
		var/obj/machinery/camera/C = V
		if(!antag_training_camera_visible(C, owner_AI))
			continue
		if(!C.status || C.view_range != initial(C.view_range))
			C.toggle_cam(owner_AI, 0) //Reactivates the camera based on status. Badly named proc.
			C.view_range = initial(C.view_range)
			fixed_cameras++
			uses-- //Not adjust_uses() so it doesn't automatically delete or show a message
	to_chat(owner, "<span class='notice'>Diagnostic complete! Cameras reactivated: <b>[fixed_cameras]</b>. Reactivations remaining: <b>[uses]</b>.</span>")
	owner.playsound_local(owner, 'sound/items/wirecutter.ogg', 50, 0)
	adjust_uses(0, TRUE) //Checks the uses remaining
	if(QDELETED(src) || !uses) //Not sure if not having src here would cause a runtime, so it's here to be safe
		return
	desc = "[initial(desc)] It has [uses] use\s remaining."
	UpdateButtons()

//Upgrade Camera Network: EMP-proofs all cameras, in addition to giving them X-ray vision.
/datum/AI_Module/large/upgrade_cameras
	module_name = "РћР±РЅРѕРІР»РµРЅРёРµ СЃРµС‚Рё РєР°РјРµСЂ"
	mod_pick_name = "upgradecam"
	description = "РЈСЃС‚Р°РЅРѕРІРєР° РїСЂРѕС€РёРІРєРё РґР»СЏ С€РёСЂРѕРєРѕРїРѕР»РѕСЃРЅРѕРіРѕ СЃРєР°РЅРёСЂРѕРІР°РЅРёСЏ Рё СЌР»РµРєС‚СЂРёС‡РµСЃРєРѕРіРѕ СЂРµР·РµСЂРІРёСЂРѕРІР°РЅРёСЏ РІ СЃРµС‚СЊ РєР°РјРµСЂ. РћР±РµСЃРїРµС‡РёРІР°РµС‚ Р·Р°С‰РёС‚Сѓ РѕС‚ Р­РњР Рё СЂРµРЅС‚РіРµРЅРѕРІСЃРєРѕРµ Р·СЂРµРЅРёРµ СЃ СѓСЃРёР»РµРЅРёРµРј СЃРІРµС‚Р°."
	one_purchase = TRUE
	cost = 35 //Decent price for omniscience!
	upgrade = TRUE
	unlock_text = "<span class='notice'>Р Р°СЃРїСЂРѕСЃС‚СЂР°РЅРµРЅРёРµ РїСЂРѕС€РёРІРєРё РїРѕ РІРѕР·РґСѓС…Сѓ (OTA) Р·Р°РІРµСЂС€РµРЅРѕ! РљР°РјРµСЂС‹ РѕР±РЅРѕРІР»РµРЅС‹: РџР°РєРµС‚ CAMSUPGRADED Р°РєС‚РёРІРµРЅ. РЎРёСЃС‚РµРјР° СѓСЃРёР»РµРЅРёСЏ СЃРІРµС‚Р° РїРѕРґРєР»СЋС‡РµРЅР°.</span>"
	unlock_sound = 'sound/items/rped.ogg'

/datum/AI_Module/large/upgrade_cameras/upgrade(mob/living/silicon/ai/AI)
	AI.see_override = SEE_INVISIBLE_MINIMUM //Night-vision, without which X-ray would be very limited in power.
	AI.update_sight()

	var/upgraded_cameras = 0
	for(var/V in GLOB.cameranet.cameras)
		var/obj/machinery/camera/C = V
		if(C.assembly && antag_training_camera_visible(C, AI))
			var/upgraded = 0

			if(!C.isXRay())
				C.upgradeXRay()
				//Update what it can see.
				GLOB.cameranet.updateVisibility(C, 0)
				upgraded = 1

			if(!C.isEmpProof())
				C.upgradeEmpProof()
				upgraded = 1

			if(upgraded)
				upgraded_cameras++

	unlock_text = replacetext(unlock_text, "CAMSUPGRADED", "<b>[upgraded_cameras]</b>") //This works, since unlock text is called after upgrade()

/datum/AI_Module/large/eavesdrop
	module_name = "РЈР»СѓС‡С€РµРЅРЅРѕРµ РЅР°Р±Р»СЋРґРµРЅРёРµ"
	mod_pick_name = "eavesdrop"
	description = "Р‘Р»Р°РіРѕРґР°СЂСЏ СЃРѕС‡РµС‚Р°РЅРёСЋ СЃРєСЂС‹С‚С‹С… РјРёРєСЂРѕС„РѕРЅРѕРІ Рё РџРћ РґР»СЏ С‡С‚РµРЅРёСЏ РїРѕ РіСѓР±Р°Рј, РІС‹ РїРѕР»СѓС‡Р°РµС‚Рµ РІРѕР·РјРѕР¶РЅРѕСЃС‚СЊ РёСЃРїРѕР»СЊР·РѕРІР°С‚СЊ СЃРІРѕРё РєР°РјРµСЂС‹ РґР»СЏ РїСЂРѕСЃР»СѓС€РёРІР°РЅРёСЏ СЂР°Р·РіРѕРІРѕСЂРѕРІ."
	cost = 30
	one_purchase = TRUE
	upgrade = TRUE
	unlock_text = "<span class='notice'>Р Р°СЃРїСЂРѕСЃС‚СЂР°РЅРµРЅРёРµ РїСЂРѕС€РёРІРєРё РїРѕ РІРѕР·РґСѓС…Сѓ (OTA) Р·Р°РІРµСЂС€РµРЅРѕ! РљР°РјРµСЂС‹ РѕР±РЅРѕРІР»РµРЅС‹: РїР°РєРµС‚ СЂР°СЃС€РёСЂРµРЅРЅРѕРіРѕ РЅР°Р±Р»СЋРґРµРЅРёСЏ РІ СЃРµС‚Рё.</span>"
	unlock_sound = 'sound/items/rped.ogg'

/datum/AI_Module/large/eavesdrop/upgrade(mob/living/silicon/ai/AI)
	if(AI.eyeobj)
		AI.eyeobj.relay_speech = TRUE

#undef DEFAULT_DOOMSDAY_TIMER
#undef DOOMSDAY_ANNOUNCE_INTERVAL
// Bluemoon ADD
#undef DOOMSDAY_IPC_REBOOT_TIME
