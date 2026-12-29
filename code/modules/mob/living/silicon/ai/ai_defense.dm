/mob/living/silicon/ai/attacked_by(obj/item/I, mob/living/user, def_zone, attackchain_flags = NONE, damage_multiplier = 1)
	. = ..()
	if(!.)
		return FALSE
	if(I.force && I.damtype != STAMINA && stat != DEAD && !QDELETED(src)) //only sparks if real damage is dealt.
		spark_system.start()

/mob/living/silicon/ai/attack_slime(mob/living/simple_animal/slime/user)
	return //immune to slimes

/mob/living/silicon/ai/blob_act(obj/structure/blob/B)
	if (stat != DEAD)
		adjustBruteLoss(60)
		updatehealth()
		return TRUE
	return FALSE

/mob/living/silicon/ai/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	if(severity >= 60)
		disconnect_shell()
		if(prob(30))
			switch(pick(1,2))
				if(1)
					view_core()
				if(2)
					if(!training_origin)
						SSshuttle.requestEvac(src,"ALERT: Energy surge detected in AI core! Station integrity may be compromised! Initiati--%m091#ar-BZZT")

/mob/living/silicon/ai/ex_act(severity, target, origin)
	switch(severity)
		if(1)
			gib()
		if(2)
			if (stat != DEAD)
				adjustBruteLoss(60)
				adjustFireLoss(60)
		if(3)
			if (stat != DEAD)
				adjustBruteLoss(30)



/mob/living/silicon/ai/bullet_act(obj/item/projectile/Proj)
	. = ..()
	if(QDELETED(src)) //on_hit внутри ..() мог уничтожить цель
		return
	updatehealth()

/mob/living/silicon/ai/flash_act(intensity = 1, override_blindness_check = 0, affect_silicon = 0, visual = 0, type = /atom/movable/screen/fullscreen/tiled/flash/static, override_protection = 0, duration = 25)
	return // no eyes, no flashing

/mob/living/silicon/ai/emag_act(mob/user, obj/item/card/emag/emag_card) ///emags access panel lock, so you can crowbar it without robotics access or consent
	. = ..()
	if(emagged)
		balloon_alert(user, "access panel lock already shorted!")
		return
	balloon_alert(user, "access panel lock shorted")
	var/message = (user ? "[user] shorts out your access panel lock!" : "Your access panel lock was short circuited!")
	to_chat(src, span_warning(message))
	do_sparks(3, FALSE, src) // just a bit of extra "oh shit" to the ai - might grab its attention
	emagged = TRUE
	return TRUE

/mob/living/silicon/ai/wrench_act(mob/living/user, obj/item/tool)
	. = ..()
	if(user.a_intent == INTENT_HARM)
		return
	balloon_alert(user, "[!is_anchored ? "tightening" : "loosening"] bolts...")
	balloon_alert(src, "bolts being [!is_anchored ? "tightened" : "loosened"]...")
	if(!tool.use_tool(src, user, 4 SECONDS))
		return TRUE
	flip_anchored()
	balloon_alert(user, "bolts [is_anchored ? "tightened" : "loosened"]")
	balloon_alert(src, "bolts [is_anchored ? "tightened" : "loosened"]")
	return TRUE

/mob/living/silicon/ai/crowbar_act(mob/living/user, obj/item/tool)
	. = ..()
	if(user.a_intent == INTENT_HARM)
		return
	if(!is_anchored)
		balloon_alert(user, "bolt it down first!")
		return TRUE
	if(opened)
		if(emagged)
			balloon_alert(user, "access panel lock damaged!")
			return TRUE
		balloon_alert(user, "closing access panel...")
		balloon_alert(src, "access panel being closed...")
		if(!tool.use_tool(src, user, 5 SECONDS))
			return TRUE
		balloon_alert(src, "access panel closed")
		balloon_alert(user, "access panel closed")
		opened = FALSE
		return TRUE
	if(stat == DEAD)
		to_chat(user, span_warning("The access panel looks damaged, you try dislodging the cover."))
	else
		var/consent
		var/consent_override = FALSE
		if(ishuman(user))
			var/mob/living/carbon/human/human_user = user
			if(human_user.wear_id)
				var/list/access = human_user.wear_id.GetAccess()
				if(ACCESS_ROBOTICS in access)
					consent_override = TRUE
		if(mind)
			consent = tgui_alert(src, "[user] is attempting to open your access panel, unlock the cover?", "AI Access Panel", list("Yes", "No"))
			if(consent == "No" && !consent_override && !emagged)
				to_chat(user, span_notice("[src] refuses to unlock its access panel."))
				return TRUE
			if(consent != "Yes" && (consent_override || emagged))
				to_chat(user, span_warning("[src] refuses to unlock its access panel...so you[!emagged ? " swipe your ID and " : " "]open it anyway!"))
		else
			if(!consent_override && !emagged)
				to_chat(user, span_notice("[src] did not respond to your request to unlock its access panel cover lock."))
				return TRUE
			else
				to_chat(user, span_notice("[src] did not respond to your request to unlock its access panel cover lock. You[!emagged ? " swipe your ID and " : " "]open it anyway."))

	balloon_alert(user, "prying open access panel...")
	balloon_alert(src, "access panel being pried open...")
	if(!tool.use_tool(src, user, (stat == DEAD ? 40 SECONDS : 5 SECONDS)))
		return TRUE
	balloon_alert(src, "access panel opened")
	balloon_alert(user, "access panel opened")
	opened = TRUE
	return TRUE

/mob/living/silicon/ai/proc/can_cut_interface(mob/living/user, obj/item/tool, obj/item/mmi/device, datum/callback/contents_check, datum/mind/person, original_key)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(src) || !is_anchored || !opened || QDELETED(user) || user.incapacitated() || !Adjacent(user) || QDELETED(tool) || user.get_active_held_item() != tool)
		return FALSE
	var/mob/living/silicon/operator_body = deployed_shell || src
	if(QDELETED(operator_body) || operator_body.mind != person || operator_body.key != original_key)
		return FALSE
	return !QDELETED(device) && mmi == device && device.loc == src && contents_check.Invoke()

/mob/living/silicon/ai/wirecutter_act(mob/living/user, obj/item/tool)
	. = ..()
	if(user.a_intent == INTENT_HARM)
		return
	if(!is_anchored)
		balloon_alert(user, "bolt it down first!")
		return TRUE
	if(!opened)
		balloon_alert(user, "open the access panel first!")
		return TRUE
	var/mob/living/silicon/operator_body = deployed_shell || src
	var/obj/item/mmi/device = mmi
	var/datum/callback/validate = CALLBACK(src, PROC_REF(can_cut_interface), user, tool, device, device?.snapshot_contents(), operator_body.mind, operator_body.key)
	balloon_alert(src, "отключение нейросети…")
	balloon_alert(user, "отключение нейросети…")
	if(!tool.use_tool(src, user, (stat == DEAD ? 40 SECONDS : 5 SECONDS), extra_checks = validate) || !validate.Invoke() || mmi != device)
		return TRUE
	if(IS_MALF_AI(src))
		to_chat(user, span_userdanger("The voltage inside the wires rises dramatically!"))
		user.electrocute_act(120, src)
		opened = FALSE
		return TRUE
	var/atom/ai_structure = ai_mob_to_structure(validate)
	if(!QDELETED(user))
		if(!QDELETED(ai_structure))
			ai_structure.balloon_alert(user, "нейросеть отключена")
		else
			user.balloon_alert(user, "отключение прервано")
	return TRUE
