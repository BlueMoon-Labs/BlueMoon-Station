//backpack item
#define HALFWAYCRITDEATH ((HEALTH_THRESHOLD_CRIT + HEALTH_THRESHOLD_DEAD) * 0.5)

/obj/item/defibrillator
	name = "defibrillator"
	desc = "A device that delivers powerful shocks to detachable paddles that resuscitate incapacitated patients."
	icon = 'icons/obj/defibrillators.dmi'
	icon_state = "defibunit"
	item_state = "defibunit"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	slot_flags = ITEM_SLOT_BACK
	force = 5
	throwforce = 6
	w_class = WEIGHT_CLASS_BULKY
	actions_types = list(/datum/action/item_action/toggle_paddles)
	armor_type = /datum/armor/clothing_and_general_objects

	var/on = FALSE //if the paddles are equipped (1) or on the defib (0)
	var/safety = TRUE //if you can zap people with the defibs on harm mode
	var/powered = FALSE //if there's a cell in the defib with enough power for a revive, blocks paddles from reviving otherwise
	/// If the cell can be removed via screwdriver
	var/cell_removable = TRUE
	var/obj/item/shockpaddles/paddles
	var/obj/item/stock_parts/cell/cell
	var/combat = FALSE //if true, revive through hardsuits, allow for combat shocking, and tint paddles syndicate colors
	var/grab_ghost = FALSE // Do we pull the ghost back into their body?
	var/healdisk = FALSE // Does the unit have the healdisk upgrade?
	var/pullshocksafely = FALSE // Will we shock people dragging the body?
	var/primetime = 0 // is the defib faster
	var/timedeath = 10
	var/disarm_shock_time = 10
	var/always_emagged = FALSE
	/// The icon state for the paddle overlay, not applied if null
	var/paddle_state = "defibunit-paddles"
	/// The icon state for the powered on overlay, not applied if null
	var/powered_state = "defibunit-powered"
	/// The icon state for the charge bar overlay, not applied if null
	var/charge_state = "defibunit-charge"
	/// The icon state for the missing cell overlay, not applied if null
	var/nocell_state = "defibunit-nocell"
	/// The icon state for the emagged overlay, not applied if null
	var/emagged_state = "defibunit-emagged"

/obj/item/defibrillator/get_cell()
	return cell

/obj/item/defibrillator/Initialize(mapload) //starts without a cell for rnd
	. = ..()
	if(cell)
		cell = new cell(src)
	paddles = make_paddles()
	update_power()
	return

/obj/item/defibrillator/loaded
	cell = /obj/item/stock_parts/cell/high

/obj/item/defibrillator/proc/update_power()
	if(!QDELETED(cell))
		if(QDELETED(paddles) || cell.charge < paddles.revivecost)
			powered = FALSE
		else
			powered = TRUE
	else
		powered = FALSE
	update_icon()

/obj/item/defibrillator/update_overlays()
	. = ..()

	if(!on && paddle_state)
		. += paddle_state
	if(powered && powered_state)
		. += powered_state
		if(!QDELETED(cell) && charge_state)
			var/ratio = cell.charge / cell.maxcharge
			ratio = CEILING(ratio*4, 1) * 25
			. += "[charge_state][ratio]"
	if(!cell && nocell_state)
		. += "[nocell_state]"
	if(!safety && emagged_state)
		. += emagged_state

/obj/item/defibrillator/CheckParts(list/parts_list)
	..()
	cell = locate(/obj/item/stock_parts/cell) in contents
	update_power()

/obj/item/defibrillator/ui_action_click()
	toggle_paddles()

/obj/item/defibrillator/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	if(loc == user)
		if(slot_flags == ITEM_SLOT_BACK)
			if(user.get_item_by_slot(ITEM_SLOT_BACK) == src)
				ui_action_click()
			else
				to_chat(user, "<span class='warning'>Put the defibrillator on your back first!</span>")

		else if(slot_flags == ITEM_SLOT_BELT)
			if(user.get_item_by_slot(ITEM_SLOT_BELT) == src)
				ui_action_click()
			else
				to_chat(user, "<span class='warning'>Strap the defibrillator's belt on first!</span>")
		return
	else if(istype(loc, /obj/machinery/defibrillator_mount))
		ui_action_click() //checks for this are handled in defibrillator.mount.dm
	return ..()

/obj/item/defibrillator/MouseDrop(obj/over_object)
	. = ..()
	if(!. && ismob(loc) && loc == usr)
		var/mob/M = loc
		if(!M.incapacitated() && istype(over_object, /atom/movable/screen/inventory/hand))
			var/atom/movable/screen/inventory/hand/H = over_object
			M.putItemFromInventoryInHandIfPossible(src, H.held_index)

/obj/item/defibrillator/screwdriver_act(mob/living/user, obj/item/tool)
	if(!cell || !cell_removable)
		return FALSE

	cell.update_appearance()
	cell.forceMove(get_turf(src))
	balloon_alert(user, "removed [cell]")
	cell = null
	tool.play_tool_sound(src, 50)
	update_power()
	return TRUE

/obj/item/defibrillator/attackby(obj/item/W, mob/user, params)
	if(W == paddles)
		toggle_paddles()
	else if(istype(W, /obj/item/stock_parts/cell))
		var/obj/item/stock_parts/cell/C = W
		if(cell)
			to_chat(user, "<span class='notice'>[src] already has a cell.</span>")
		else
			if(C.maxcharge < paddles.revivecost)
				to_chat(user, "<span class='notice'>[src] requires a higher capacity cell.</span>")
				return
			if(!user.transferItemToLoc(W, src))
				return
			cell = W
			to_chat(user, "<span class='notice'>You install a cell in [src].</span>")
			update_power()

	else
		return ..()

/obj/item/defibrillator/emag_act(mob/user)
	. = ..()
	always_emagged = TRUE
	safety = !safety
	log_admin("[key_name(usr)] emagged [src] at [AREACOORD(src)]")
	to_chat(user, "<span class='warning'>You silently [safety ? "enable" : "disable"] [src]'s safety protocols with the cryptographic sequencer.</span>")
	return TRUE

/obj/item/defibrillator/emp_act(severity)
	. = ..()
	if(cell && !(. & EMP_PROTECT_CONTENTS))
		deductcharge(severity*10)
	if (. & EMP_PROTECT_SELF)
		return
	if(safety)
		safety = FALSE
		visible_message("<span class='notice'>[src] beeps: Safety protocols disabled!</span>")
		playsound(src, 'sound/machines/defib_saftyOff.ogg', 50, 0)
	else if(!always_emagged)
		safety = TRUE
		visible_message("<span class='notice'>[src] beeps: Safety protocols enabled!</span>")
		playsound(src, 'sound/machines/defib_saftyOn.ogg', 50, 0)
	update_power()

/obj/item/defibrillator/proc/toggle_paddles()
	set name = "Toggle Paddles"
	set category = "Object"
	on = !on

	var/mob/living/carbon/user = usr
	if(on)
		//Detach the paddles into the user's hands
		if(!usr.put_in_hands(paddles))
			on = FALSE
			to_chat(user, "<span class='warning'>You need a free hand to hold the paddles!</span>")
			update_power()
			return
	else
		//Remove from their hands and back onto the defib unit
		remove_paddles(user)

	update_power()
	for(var/X in actions)
		var/datum/action/A = X
		A.UpdateButtons()

/obj/item/defibrillator/proc/make_paddles()
	if(!combat)
		return new /obj/item/shockpaddles(src)
	return new /obj/item/shockpaddles/syndicate(src)

/obj/item/defibrillator/equipped(mob/user, slot)
	..()
	if((slot_flags == ITEM_SLOT_BACK && slot != ITEM_SLOT_BACK) || (slot_flags == ITEM_SLOT_BELT && slot != ITEM_SLOT_BELT))
		remove_paddles(user)
		update_power()

/obj/item/defibrillator/item_action_slot_check(slot, mob/user, datum/action/A)
	if(slot == user.getBackSlot())
		return TRUE

/obj/item/defibrillator/proc/remove_paddles(mob/user) //this fox the bug with the paddles when other player stole you the defib when you have the paddles equiped
	if(ismob(paddles.loc))
		var/mob/M = paddles.loc
		M.dropItemToGround(paddles, TRUE)
	return

/obj/item/defibrillator/Destroy()
	if(on)
		var/M = get(paddles, /mob)
		remove_paddles(M)
	QDEL_NULL(paddles)
	QDEL_NULL(cell)
	return ..()

/obj/item/defibrillator/proc/deductcharge(chrgdeductamt)
	if(cell)
		if(cell.charge < (paddles.revivecost+chrgdeductamt))
			powered = FALSE
			update_power()
		if(cell.use(chrgdeductamt))
			update_power()
			return TRUE
		else
			update_power()
			return FALSE

/obj/item/defibrillator/proc/cooldowncheck(mob/user)
	spawn(50)
		if(QDELETED(src) || QDELETED(paddles))
			return
		if(cell)
			if(cell.charge >= paddles.revivecost)
				user.visible_message("<span class='notice'>[src] beeps: Unit ready.</span>")
				playsound(src, 'sound/machines/defib_ready.ogg', 50, 0)
			else
				user.visible_message("<span class='notice'>[src] beeps: Charge depleted.</span>")
				playsound(src, 'sound/machines/defib_failed.ogg', 50, 0)
		paddles.cooldown = FALSE
		paddles.update_icon()
		update_power()

/obj/item/defibrillator/compact
	name = "compact defibrillator"
	desc = "A belt-equipped defibrillator that can be rapidly deployed."
	icon_state = "defibcompact"
	item_state = "defibcompact"
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_BELT
	paddle_state = "defibcompact-paddles"
	powered_state = "defibcompact-powered"
	charge_state = "defibcompact-charge"
	nocell_state = "defibcompact-nocell"
	emagged_state = "defibcompact-emagged"

/// Награда кристаллизатора за хилиум. Встроенное лечебное улучшение помогает
/// стабилизировать пациента после реанимации, но прочие ограничения обычного
/// компактного дефибриллятора сохраняются.
/obj/item/defibrillator/compact/loaded/crystallizer
	name = "healium defibrillator"
	desc = "Компактный дефибриллятор, выращенный в кристаллизаторе. Хилиумная решётка смягчает повреждения при успешной реанимации."
	icon_state = "defibcompact_healium"
	item_state = "defibcompact_healium"
	paddle_state = "defibcompact_healium-paddles"
	healdisk = TRUE

/obj/item/defibrillator/compact/item_action_slot_check(slot, mob/user, datum/action/A)
	if(slot == user.getBeltSlot())
		return TRUE

/obj/item/defibrillator/compact/loaded
	cell = /obj/item/stock_parts/cell/high

/obj/item/defibrillator/compact/loaded_ert
	cell = /obj/item/stock_parts/cell/vortex

/obj/item/defibrillator/compact/combat
	name = "combat defibrillator"
	desc = "A belt-equipped blood-red defibrillator that can be rapidly deployed. Does not have the restrictions or safeties of conventional defibrillators and can revive through space suits."
	icon_state = "defibcombat" //needs defib inhand sprites
	item_state = "defibcombat"
	combat = TRUE
	safety = FALSE
	always_emagged = TRUE
	disarm_shock_time = 0
	cell = /obj/item/stock_parts/cell/hyper //BLUEMOON REBALANCE /obj/item/stock_parts/cell/infinite ---> /obj/item/stock_parts/cell/hyper (лол кто вообще инфинити сунул, а код снизу не работал и её можно было достать)))))))
	paddles = /obj/item/shockpaddles/syndicate
	paddle_state = "defibcombat-paddles"
	powered_state = null
	emagged_state = null

/obj/item/defibrillator/compact/combat/loaded
	cell_removable = FALSE // Don't let people just have an infinite power cell

/obj/item/shockpaddles/syndicate
	name = "syndicate defibrillator paddles"
	desc = "A pair of paddles used to revive deceased operatives. It possesses both the ability to penetrate armor and to deliver powerful shocks offensively."
	combat = TRUE
	icon = 'icons/obj/defibrillators.dmi'
	icon_state = "syndiepaddles0"
	item_state = "syndiepaddles0"
	base_icon_state = "syndiepaddles"

//paddles

/obj/item/shockpaddles
	name = "defibrillator paddles"
	desc = "A pair of plastic-gripped paddles with flat metal surfaces that are used to deliver powerful electric shocks."
	icon = 'icons/obj/defibrillators.dmi'
	icon_state = "defibpaddles0"
	item_state = "defibpaddles0"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'

	force = 0
	throwforce = 6
	w_class = WEIGHT_CLASS_BULKY

	var/revivecost = 1000
	var/cooldown = FALSE
	var/busy = FALSE
	var/obj/item/defibrillator/defib
	var/req_defib = TRUE
	var/combat = FALSE //If it penetrates armor and gives additional functionality
	var/grab_ghost = FALSE
	var/tlimit = DEFIB_TIME_LIMIT * 100
	base_icon_state = "defibpaddles"
	var/disarm_shock_time = 10
	var/wielded = FALSE // track wielded status on item
	/// Mob we registered COMSIG_MOVABLE_MOVED on for range checks.
	var/mob/signal_owner

/obj/item/shockpaddles/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_TWOHANDED_WIELD, PROC_REF(on_wield))
	RegisterSignal(src, COMSIG_TWOHANDED_UNWIELD, PROC_REF(on_unwield))
	if(!req_defib)
		return //If it doesn't need a defib, just say it exists
	if (!loc || !istype(loc, /obj/item/defibrillator)) //To avoid weird issues from admin spawns
		return INITIALIZE_HINT_QDEL
	defib = loc
	busy = FALSE
	update_icon()

/obj/item/shockpaddles/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/update_icon_updates_onmob)
	AddComponent(/datum/component/two_handed, force_unwielded=8, force_wielded=12)

/// triggered on wield of two handed item
/obj/item/shockpaddles/proc/on_wield(obj/item/source, mob/user)
	wielded = TRUE

/// triggered on unwield of two handed item
/obj/item/shockpaddles/proc/on_unwield(obj/item/source, mob/user)
	wielded = FALSE

/obj/item/shockpaddles/Destroy()
	if(signal_owner)
		UnregisterSignal(signal_owner, COMSIG_MOVABLE_MOVED)
		signal_owner = null
	if(defib?.paddles == src)
		defib.paddles = null
		defib.on = FALSE
	defib = null
	return ..()

/obj/item/shockpaddles/equipped(mob/user, slot)
	. = ..()
	if(!req_defib)
		return
	if(signal_owner)
		UnregisterSignal(signal_owner, COMSIG_MOVABLE_MOVED)
	signal_owner = user
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(check_range))

/obj/item/shockpaddles/Moved()
	. = ..()
	check_range()

/obj/item/shockpaddles/proc/check_range()
	if(!req_defib || !defib)
		return
	if(!in_range(src,defib))
		var/mob/living/L = loc
		if(istype(L))
			to_chat(L, "<span class='warning'>[defib]'s paddles overextend and come out of your hands!</span>")
		else
			visible_message("<span class='notice'>[src] snap back into [defib].</span>")
		snap_back()

/obj/item/shockpaddles/proc/recharge(var/time)
	if(req_defib || !time)
		return
	cooldown = TRUE
	update_icon()
	addtimer(CALLBACK(src, PROC_REF(finish_recharge)), time)

/obj/item/shockpaddles/proc/finish_recharge()
	var/turf/T = get_turf(src)
	if(isturf(T))
		T.audible_message("<span class='notice'>[src] beeps: Unit is recharged.</span>")
	playsound(src, 'sound/machines/defib_ready.ogg', 50, 0)
	cooldown = FALSE
	update_icon()

/obj/item/shockpaddles/suicide_act(mob/user)
	user.visible_message("<span class='danger'>[user] is putting the live paddles on [user.ru_ego()] chest! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	if(req_defib)
		defib.deductcharge(revivecost)
	playsound(src, 'sound/machines/defib_zap.ogg', 50, 1, -1)
	return (OXYLOSS)

/obj/item/shockpaddles/update_icon_state()
	icon_state = "[base_icon_state][wielded]"
	item_state = icon_state
	if(cooldown)
		icon_state = "[base_icon_state][wielded]_cooldown"

/obj/item/shockpaddles/dropped(mob/user)
	. = ..()
	if(signal_owner)
		UnregisterSignal(signal_owner, COMSIG_MOVABLE_MOVED)
		signal_owner = null
	if(req_defib)
		if(user)
			to_chat(user, span_notice("The paddles snap back into the main unit."))
		snap_back()

/obj/item/shockpaddles/proc/snap_back()
	if(!defib)
		return
	if(signal_owner)
		UnregisterSignal(signal_owner, COMSIG_MOVABLE_MOVED)
		signal_owner = null
	defib.on = FALSE
	forceMove(defib)
	defib.update_power()

/obj/item/shockpaddles/proc/ready_for_use(mob/user, in_progress = FALSE)
	SHOULD_CALL_PARENT(TRUE)
	if(QDELETED(src) || QDELETED(user) || busy != in_progress)
		return FALSE
	if(req_defib && (QDELETED(defib) || defib.paddles != src || !defib.powered || QDELETED(defib.cell) || defib.cell.charge < revivecost))
		to_chat(user, span_warning("Дефибриллятор обесточен."))
		playsound(src, 'sound/machines/defib_failed.ogg', 50, FALSE)
		return FALSE
	if(!wielded)
		to_chat(user, span_warning(iscyborg(user) ? "Сначала активируйте электроды в модуле." : "Возьмите электроды обеими руками."))
		return FALSE
	if(cooldown)
		to_chat(user, span_warning("Электроды ещё заряжаются."))
		return FALSE
	return !(SEND_SIGNAL(src, COMSIG_DEFIBRILLATOR_CHECK, user) & COMPONENT_DEFIB_STOP) && !QDELETED(src) && !QDELETED(user)

/obj/item/shockpaddles/attack(mob/M, mob/user)
	if(!ready_for_use(user))
		return

	if(user.a_intent == INTENT_DISARM)
		do_disarm(M, user)
		return

	if(!iscarbon(M))
		if(req_defib)
			to_chat(user, "<span class='warning'>The instructions on [defib] don't mention how to revive that...</span>")
		else
			to_chat(user, "<span class='warning'>You aren't sure how to revive that...</span>")
		return
	var/mob/living/carbon/H = M


	if(user.zone_selected != BODY_ZONE_CHEST)
		to_chat(user, "<span class='warning'>You need to target your patient's chest with [src]!</span>")
		return

	if(user.a_intent == INTENT_HARM)
		do_harm(H, user)
		return

	return do_help(H, user)

/obj/item/shockpaddles/proc/shock_touching(dmg, mob/H)
	if(!H.pulledby || !isliving(H.pulledby))
		return
	if(req_defib && defib.pullshocksafely)
		H.visible_message("<span class='danger'>The defibrillator safely discharges the excessive charge into the floor!</span>")
		return
	var/mob/living/M = H.pulledby
	if(M.electrocute_act(30, H))
		M.visible_message("<span class='danger'>[M] is electrocuted by [M.ru_ego()] contact with [H]!</span>")
		if(!HAS_TRAIT(M, TRAIT_ROBOTIC_ORGANISM)) // BLUEMOON ADD - роботы не кричат от боли
			M.emote("scream")

/obj/item/shockpaddles/proc/do_disarm(mob/living/M, mob/living/user)
	if(req_defib && defib.safety)
		return
	if(!req_defib && !combat)
		return
	M.visible_message("<span class='danger'>[user] hastily places [src] on [M]'s chest!</span>", \
			"<span class='userdanger'>[user] hastily places [src] on [M]'s chest!</span>")
	busy = TRUE
	if(do_after(user, isnull(defib?.disarm_shock_time)? disarm_shock_time : defib.disarm_shock_time, M))
		M.visible_message("<span class='danger'>[user] zaps [M] with [src]!</span>", \
				"<span class='userdanger'>[user] zaps [M] with [src]!</span>")
		M.DefaultCombatKnockdown(140)
		M.updatehealth() //forces health update before next life tick
		playsound(src,  'sound/machines/defib_zap.ogg', 50, 1, -1)
		M.emote("gasp")
		log_combat(user, M, "stunned", src)
		busy = FALSE
		if(req_defib)
			defib.deductcharge(revivecost)
			cooldown = TRUE
	busy = FALSE
	update_icon()
	if(SEND_SIGNAL(src, COMSIG_DEFIBRILLATOR_SUCCESS) & COMPONENT_DEFIB_STOP)
		return
	if(req_defib)
		defib.cooldowncheck(user)
	else
		recharge(60)

/obj/item/shockpaddles/proc/do_harm(mob/living/carbon/H, mob/living/user)
	if(req_defib && defib.safety)
		return
	if(!req_defib && !combat)
		return
	user.visible_message("<span class='warning'>[user] begins to place [src] on [H]'s chest.</span>",
		"<span class='warning'>You overcharge the paddles and begin to place them onto [H]'s chest...</span>")
	busy = TRUE
	update_icon()
	if(do_after(user, 3 SECONDS, H))
		user.visible_message("<span class='notice'>[user] places [src] on [H]'s chest.</span>",
			"<span class='warning'>You place [src] on [H]'s chest and begin to charge them.</span>")
		var/turf/T = get_turf(defib)
		playsound(src, 'sound/machines/defib_charge.ogg', 50, 0)
		if(req_defib)
			T.audible_message("<span class='warning'>\The [defib] lets out an urgent beep and lets out a steadily rising hum...</span>")
		else
			user.audible_message("<span class='warning'>[src] let out an urgent beep.</span>")
		if(do_after(user, 3 SECONDS, H)) //Takes longer due to overcharging
			if(!H)
				busy = FALSE
				update_icon()
				return
			if(H && H.stat == DEAD)
				to_chat(user, "<span class='warning'>[H] is dead.</span>")
				playsound(src, 'sound/machines/defib_failed.ogg', 50, 0)
				busy = FALSE
				update_icon()
				return
			user.visible_message("<span class='boldannounce'><i>[user] shocks [H] with \the [src]!</span>", "<span class='warning'>You shock [H] with \the [src]!</span>")
			playsound(src, 'sound/machines/defib_zap.ogg', 100, 1, -1)
			playsound(src, 'sound/weapons/egloves.ogg', 100, 1, -1)
			if(!HAS_TRAIT(H, TRAIT_ROBOTIC_ORGANISM)) // BLUEMOON ADD - роботы не кричат от боли
				H.emote("scream")
			shock_touching(45, H)
			if(H.can_heartattack() && !H.undergoing_cardiac_arrest())
				if(!H.stat)
					H.visible_message("<span class='warning'>[H] thrashes wildly, clutching at [H.ru_ego()] chest!</span>",
						"<span class='userdanger'>You feel a horrible agony in your chest!</span>")
				H.set_heartattack(TRUE)
			H.apply_damage(50, BURN, BODY_ZONE_CHEST)
			log_combat(user, H, "overloaded the heart of", defib)
			H.DefaultCombatKnockdown(100)
			H.Jitter(100)
			if(req_defib)
				defib.deductcharge(revivecost)
				cooldown = TRUE
			busy = FALSE
			update_icon()
			if(SEND_SIGNAL(src, COMSIG_DEFIBRILLATOR_SUCCESS) & COMPONENT_DEFIB_STOP)
				return
			if(!req_defib)
				recharge(60)
			if(req_defib && (defib.cooldowncheck(user)))
				return
	busy = FALSE
	update_icon()

/obj/item/shockpaddles/proc/detonate_dead_synth_battery(mob/living/carbon/H, mob/living/user)
	user.visible_message(
		span_danger("[user] прикладывает [src] к груди [H] - разряд проходит через его батарею!"),
		span_danger("Вы разряжаете [src] через [H]. Батарея даёт разряд по стороне!"),
	)
	playsound(src, 'sound/machines/defib_zap.ogg', 100, 1, -1)
	playsound(src, 'sound/weapons/egloves.ogg', 100, 1, -1)

	H.Jitter(200)
	H.do_jitter_animation(H.jitteriness)
	addtimer(VARSET_CALLBACK(H, jitteriness, 0), 4 SECONDS)

	for(var/mob/living/L in orange(3, H))
		if(L == H || L.stat == DEAD)
			continue
		H.Beam(L, icon_state = "lightning[rand(1,12)]", time = 5, maxdistance = INFINITY)
		L.electrocute_act(rand(20, 35), H, 1, SHOCK_TESLA)
		if(!HAS_TRAIT(L, TRAIT_ROBOTIC_ORGANISM))
			L.emote("scream")

	log_combat(user, H, "electrocuted everyone around the battery of", src)

// Одна попытка реанимации относится к прежней личности, органам и моменту смерти.
/datum/resuscitation
	var/mob/living/carbon/patient
	var/datum/mind/identity
	var/datum/species/species
	var/death_time
	var/list/targets = list()

/datum/resuscitation/New(mob/living/carbon/body)
	..()
	patient = body
	identity = body.mind
	species = body.dna?.species
	death_time = body.timeofdeath
	targets[ORGAN_SLOT_HEART] = body.get_anatomy_item(ORGAN_SLOT_HEART)
	targets[ORGAN_SLOT_BRAIN] = body.get_anatomy_item(ORGAN_SLOT_BRAIN)
	for(var/slot in species?.get_vital_organ_slots())
		targets[slot] = body.get_anatomy_item(slot)

/datum/resuscitation/Destroy()
	patient = null
	identity = null
	species = null
	targets = null
	return ..()

/datum/resuscitation/proc/current()
	if(QDELETED(src) || QDELETED(patient) || patient.mind != identity || patient.dna?.species != species || patient.timeofdeath != death_time)
		return FALSE
	for(var/slot in targets)
		var/obj/item/original = targets[slot]
		if((original && QDELETED(original)) || original != patient.get_anatomy_item(slot))
			return FALSE
	return TRUE

// Состояние тела проверяем после стимуляции. Уникальной схеме не навязываем человеческий мозг.
/datum/resuscitation/proc/failure_reason(time_limit, elapsed)
	if(!current() || patient.stat != DEAD || !patient.can_be_medically_revived(require_player = FALSE))
		return "Возвращение сознания в это тело невозможно."
	if(elapsed > time_limit)
		return "С момента смерти прошло слишком много времени."
	if(patient.requires_heart_for_revival())
		var/obj/item/organ/heart = patient.getorganslot(ORGAN_SLOT_HEART)
		if(QDELETED(heart))
			return "У пациента отсутствует сердце."
		if(heart.organ_flags & ORGAN_FAILING)
			return "Сердце пациента сильно повреждено."
	if(patient.getFireLoss() >= MAX_REVIVE_FIRE_DAMAGE || patient.getBruteLoss() >= MAX_REVIVE_BRUTE_DAMAGE)
		return "Тело пациента слишком сильно повреждено."
	if(!patient.client && !patient.is_antag_training_patient())
		return "Дождитесь возвращения сознания пациента в тело и повторите попытку."
	if(!patient.has_vital_organs(require_functional = TRUE))
		return "Жизненно важный орган отсутствует или не функционирует."
	return null

/datum/resuscitation/proc/restart()
	if(!current() || patient.stat != DEAD)
		return FALSE
	var/breathless = HAS_TRAIT(patient, TRAIT_NOBREATH)
	var/delta = patient.health - HALFWAYCRITDEATH
	if(!breathless && delta > 0)
		patient.adjustOxyLoss(delta, FALSE)
	else
		var/brute = patient.getBruteLoss()
		var/burn = patient.getFireLoss()
		var/tox = patient.getToxLoss()
		var/oxy = patient.getOxyLoss()
		var/total = brute + burn + tox + oxy
		if(total)
			patient.adjustOxyLoss(delta * (oxy / total), FALSE)
			patient.adjustToxLoss(delta * (tox / total), FALSE)
			patient.adjustFireLoss(delta * (burn / total), FALSE)
			patient.adjustBruteLoss(delta * (brute / total), FALSE)
	if(!current())
		return FALSE
	patient.updatehealth()
	if(!current() || patient.stat != DEAD || !patient.can_be_medically_revived() || !patient.has_vital_organs(require_functional = TRUE))
		return FALSE
	patient.set_heartattack(FALSE)
	if(!current() || !patient.revive(post_revive_effects = TRUE, medical_revive = TRUE) || QDELETED(patient) || patient.stat == DEAD)
		return FALSE
	if(breathless)
		patient.emote("twitch")
		if(patient.health > HALFWAYCRITDEATH)
			patient.adjustStaminaLoss(max(STAMINA_CRIT - patient.getStaminaLoss(), 0), FALSE)
		patient.AdjustConfused(rand(10, 15) SECONDS, 0, 15 SECONDS)
	else
		patient.emote("gasp")
	patient.Jitter(100)
	SEND_SIGNAL(patient, COMSIG_LIVING_MINOR_SHOCK)
	return !QDELETED(patient) && patient.stat != DEAD && patient.mind == identity

/obj/item/shockpaddles/proc/notify_patient(mob/living/carbon/patient)
	if((!req_defib && grab_ghost) || (req_defib && defib.grab_ghost))
		patient.notify_ghost_cloning("Ваше сердце пытаются запустить дефибриллятором!")
		patient.grab_ghost()
	else if(patient.can_revive())
		patient.notify_ghost_cloning("Вас пытаются оживить дефибриллятором. Вернитесь в тело, если хотите ожить!", source = src)

// Обычное применение и кардиоверсия используют одну последовательность зарядки и разряда.
/obj/item/shockpaddles/proc/do_help(mob/living/carbon/patient, mob/living/user, datum/callback/intervention)
	if(QDELETED(patient) || QDELETED(user) || busy || (intervention && (user.a_intent != INTENT_HELP || !ready_for_use(user))))
		return FALSE
	busy = TRUE
	update_icon()
	var/datum/resuscitation/attempt = new(patient)
	notify_patient(patient)
	if(attempt.current() && !QDELETED(src) && !QDELETED(user))
		. = charge_and_apply(attempt, user, intervention)
	qdel(attempt)
	if(!QDELETED(src))
		busy = FALSE
		update_icon()

/obj/item/shockpaddles/proc/can_continue(datum/resuscitation/attempt, mob/living/user, obj/item/stock_parts/cell/original, datum/callback/intervention, final_stage)
	if(!attempt.current() || !ready_for_use(user, TRUE) || !user.Adjacent(attempt.patient) || user.get_active_held_item() != src)
		return FALSE
	if(req_defib && (QDELETED(defib) || defib.cell != original || !in_range(src, defib)))
		return FALSE
	if(intervention && (user.a_intent != INTENT_HELP || !intervention.Invoke(final_stage)))
		return FALSE
	return attempt.current() && !QDELETED(src) && !QDELETED(user) && (!req_defib || (!QDELETED(defib) && defib.cell == original))

/obj/item/shockpaddles/proc/charge_and_apply(datum/resuscitation/attempt, mob/living/user, datum/callback/intervention)
	var/mob/living/carbon/patient = attempt.patient
	var/obj/item/stock_parts/cell/original = defib?.cell
	var/boost = req_defib ? defib.primetime : 0
	user.visible_message(span_warning("[user] подносит [src] к груди [patient]."), span_warning("Вы подносите [src] к груди [patient]..."))
	if(!do_after(user, 3 SECONDS - boost, patient) || !can_continue(attempt, user, original, intervention, FALSE))
		return FALSE
	user.visible_message(span_notice("[user] прикладывает [src] к груди [patient]."), span_notice("Вы прикладываете [src] к груди [patient]."))
	playsound(src, 'sound/machines/defib_charge.ogg', 75, FALSE)
	var/elapsed = world.time - patient.timeofdeath
	if(!do_after(user, 2 SECONDS - boost, patient))
		return FALSE
	if(!attempt.current() || QDELETED(src) || QDELETED(user) || (req_defib && QDELETED(defib)))
		return FALSE
	if(!(req_defib ? defib.combat : combat) && (locate(/obj/item/clothing/suit/space) in patient.contents))
		user.audible_message(span_warning("Грудная клетка пациента заслонена. Операция прервана."))
		playsound(src, 'sound/machines/defib_failed.ogg', 50, FALSE)
		return FALSE
	if(!can_continue(attempt, user, original, intervention, TRUE))
		return FALSE
	if(patient.stat != DEAD)
		return correct_rhythm(patient, user)
	. = resuscitate(attempt, user, elapsed)
	if(!QDELETED(src))
		finish_discharge(user)

/obj/item/shockpaddles/proc/finish_discharge(mob/user)
	SHOULD_CALL_PARENT(TRUE)
	if(req_defib && !QDELETED(defib))
		defib.deductcharge(revivecost)
		cooldown = TRUE
	if(QDELETED(src))
		return
	update_icon()
	if((SEND_SIGNAL(src, COMSIG_DEFIBRILLATOR_SUCCESS) & COMPONENT_DEFIB_STOP) || QDELETED(src))
		return
	if(req_defib)
		if(!QDELETED(defib))
			defib.cooldowncheck(user)
	else
		recharge(6 SECONDS)

/obj/item/shockpaddles/proc/correct_rhythm(mob/living/carbon/patient, mob/living/user)
	var/obj/item/organ/heart = patient.getorganslot(ORGAN_SLOT_HEART)
	if(patient.requires_heart_for_revival() && !heart)
		user.visible_message(span_warning("У пациента отсутствует сердце. Разряд отменён."))
	else if(patient.undergoing_cardiac_arrest() && heart)
		if(!(heart.organ_flags & ORGAN_FAILING))
			patient.set_heartattack(FALSE)
			user.visible_message(span_notice("Сердце пациента снова бьётся."))
			playsound(src, 'sound/machines/defib_zap.ogg', 50, TRUE, -1)
			return TRUE
		user.visible_message(span_warning("Не удалось запустить повреждённое сердце."))
	else if(patient.has_status_effect(/datum/status_effect/heretic_dance_earworm))
		patient.remove_status_effect(/datum/status_effect/heretic_dance_earworm)
		user.visible_message(span_notice("Аритмия устранена."))
		playsound(src, 'sound/machines/defib_zap.ogg', 50, TRUE, -1)
		return TRUE
	else
		user.visible_message(span_warning("Состояние пациента не позволяет применить дефибриллятор."))
	playsound(src, 'sound/machines/defib_failed.ogg', 50, FALSE)
	return FALSE

/obj/item/shockpaddles/proc/resuscitate(datum/resuscitation/attempt, mob/living/user, elapsed)
	var/mob/living/carbon/patient = attempt.patient
	if(SEND_SIGNAL(patient, COMSIG_CARBON_DEFIB_DISCHARGE, src) & COMPONENT_DEFIB_DISCHARGED)
		if(!QDELETED(patient) && !QDELETED(src) && !QDELETED(user))
			detonate_dead_synth_battery(patient, user)
		return FALSE
	if(!attempt.current() || QDELETED(src) || QDELETED(user))
		return FALSE
	patient.visible_message(span_warning("Тело [patient] вздрагивает от разряда."))
	playsound(src, "bodyfall", 50, TRUE)
	playsound(src, 'sound/machines/defib_zap.ogg', 75, TRUE, -1)
	shock_touching(30, patient)
	var/reason = attempt.failure_reason(tlimit, elapsed)
	if(reason || !attempt.restart())
		user.visible_message(span_warning("Реанимация не удалась. [reason || "Тело не может поддерживать жизнь."]"))
		playsound(src, 'sound/machines/defib_failed.ogg', 50, FALSE)
		return FALSE
	var/loss_time = DEFIB_TIME_LOSS * (req_defib ? defib.timedeath : 10)
	if(elapsed > loss_time)
		// Разряд не лечит накопленные повреждения и сам не доводит мозг до тяжёлой травмы.
		patient.setOrganLoss(ORGAN_SLOT_BRAIN, max(patient.getOrganLoss(ORGAN_SLOT_BRAIN), clamp((tlimit - elapsed) / tlimit * 100, 0, BRAIN_DAMAGE_SEVERE - 1)))
	if(req_defib && defib.healdisk)
		patient.heal_overall_damage(25, 25)
	return report_revival(patient, user)

/obj/item/shockpaddles/proc/report_revival(mob/living/carbon/patient, mob/living/user)
	if(QDELETED(patient) || patient.stat == DEAD || QDELETED(user))
		return FALSE
	user.visible_message(span_notice("Реанимация прошла успешно."))
	playsound(src, 'sound/machines/defib_success.ogg', 50, FALSE)
	log_combat(user, patient, "revived", defib)
	econ_record_revive(user, patient)
	patient.mind?.revival_handle_memory("defibrillator")
	return TRUE

/obj/item/defibrillator/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/disk/medical/defib_heal))
		if(healdisk)
			to_chat(user, "<span class='notice'>This unit is already upgraded with this disk!</span>")
			return TRUE
		to_chat(user, "<span class='notice'>You upgrade the unit with Heal upgrade disk!</span>")
		healdisk = TRUE
		return TRUE
	if(istype(I, /obj/item/disk/medical/defib_shock))
		if(pullshocksafely)
			to_chat(user, "<span class='notice'>This unit is already upgraded with this disk!</span>")
			return TRUE
		to_chat(user, "<span class='notice'>You upgrade the unit with Shock Safety upgrade disk!</span>")
		pullshocksafely = TRUE
		return TRUE
	if(istype(I, /obj/item/disk/medical/defib_speed))
		if(!primetime == initial(primetime))
			to_chat(user, "<span class='notice'>This unit is already upgraded with this disk!</span>")
			return TRUE
		to_chat(user, "<span class='notice'>You upgrade the unit with Speed upgrade disk!</span>")
		primetime = 10
		return TRUE
	if(istype(I, /obj/item/disk/medical/defib_decay))
		if(!timedeath == initial(timedeath))
			to_chat(user, "<span class='notice'>This unit is already upgraded with this disk!</span>")
			return TRUE
		to_chat(user, "<span class='notice'>You upgrade the unit with Longer Decay upgrade disk!</span>")
		timedeath = 20
		return TRUE
	return ..()

/obj/item/shockpaddles/cyborg
	name = "cyborg defibrillator paddles"
	icon = 'icons/obj/defibrillators.dmi'
	icon_state = "defibpaddles0"
	item_state = "defibpaddles0"
	req_defib = FALSE

/obj/item/shockpaddles/cyborg/ready_for_use(mob/user, in_progress = FALSE)
	combat = FALSE
	if(iscyborg(user))
		var/mob/living/silicon/robot/robot = user
		combat = robot.emagged
	return ..()

/obj/item/shockpaddles/syndicate
	name = "syndicate defibrillator paddles"
	desc = "A pair of paddles used to revive deceased operatives. It possesses both the ability to penetrate armor and to deliver powerful shocks offensively."
	combat = TRUE
	icon = 'icons/obj/defibrillators.dmi'
	icon_state = "syndiepaddles0"
	item_state = "syndiepaddles0"
	base_icon_state = "syndiepaddles"

/obj/item/shockpaddles/syndicate/cyborg
	req_defib = FALSE

///////////////////////////////////////////
/////////Defibrillator Disks//////////////
///////////////////////////////////////////

/obj/item/disk/medical
	name = "Defibrillator Upgrade Disk"
	desc = "A blank upgrade disk, made for a defibrillator"
	icon_state = "heal_disk"
	item_state = "defib_disk"
	w_class = WEIGHT_CLASS_SMALL

/obj/item/disk/medical/defib_heal
	name = "Defibrillator Healing Disk"
	desc = "An upgrade which increases the healing power of the defibrillator."
	icon_state = "heal_disk"
	custom_materials = list(/datum/material/iron=16000, /datum/material/glass = 18000, /datum/material/gold = 6000, /datum/material/silver = 6000)

/obj/item/disk/medical/defib_shock
	name = "Defibrillator Anti-Shock Disk"
	desc = "A safety upgrade that guarantees only the patient will get shocked."
	icon_state = "zap_disk"
	custom_materials = list(/datum/material/iron=16000, /datum/material/glass = 18000, /datum/material/gold = 6000, /datum/material/silver = 6000)

/obj/item/disk/medical/defib_decay
	name = "Defibrillator Body-Decay Extender Disk"
	desc = "An upgrade allowing the defibrillator to work on bodies that have decayed further."
	icon_state = "body_disk"
	custom_materials = list(/datum/material/iron=16000, /datum/material/glass = 18000, /datum/material/gold = 16000, /datum/material/silver = 6000, /datum/material/titanium = 2000)

/obj/item/disk/medical/defib_speed
	name = "Defibrillator Fast Charge Disk"
	desc = "An upgrade to the defibrillator capacitors, which lets it charge faster."
	icon_state = "fast_disk"
	custom_materials = list(/datum/material/iron=16000, /datum/material/glass = 8000, /datum/material/gold = 26000, /datum/material/silver = 26000)
