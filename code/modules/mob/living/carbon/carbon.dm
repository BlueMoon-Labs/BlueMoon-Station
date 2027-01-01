/mob/living/carbon
	blood_volume = BLOOD_VOLUME_NORMAL
	deathsound = list ('sound/voice/deathgasp1.ogg', 'sound/voice/deathgasp2.ogg')
	/// Reused breath sample to avoid per-breath gas_mixture churn.
	var/datum/gas_mixture/breath_buffer
	// Дополнения к схеме вида принадлежат телу и не копируются вместе с ДНК.
	var/tmp/list/quirk_organ_grants
	// У тел без установленного вида исходную схему задаёт конструктор самого тела.
	var/tmp/list/native_organ_layout
	// Индекс физических предметных разъёмов этого тела.
	var/tmp/list/anatomy_devices
	// Синхронный обработчик установки не может начать второй комплект на том же теле.
	var/tmp/applying_body_mods = FALSE
	// Фактическое время между органными стадиями; внешний Life уже учитывает пропущенные запуски.
	var/tmp/organ_life_time_debt = 0

/mob/living/carbon/proc/get_organ_socket(slot)
	RETURN_TYPE(/datum/component/organ_socket)
	var/datum/component/organ_socket/socket = anatomy_devices?[slot]
	if(!QDELETED(socket) && socket.parent == src && socket.slot == slot)
		return socket

/mob/living/carbon/Initialize(mapload)
	. = ..()
	var/static/next_carbon_life_periodic_phase = 0
	// Carbon initialization may create other living mobs, so use a carbon-only
	// sequence to keep breathing and organ work evenly distributed.
	life_periodic_phase = next_carbon_life_periodic_phase ^ 1
	next_carbon_life_periodic_phase++
	create_reagents(1000, NONE, NO_REAGENTS_VALUE)
	update_body_parts() //to update the carbon's new bodyparts appearance
	GLOB.carbon_list += src
	blood_volume = (BLOOD_VOLUME_NORMAL * blood_ratio)
	add_movespeed_modifier(/datum/movespeed_modifier/carbon_crawling)
	register_context()
	breath_buffer = new
	// _direct = FALSE: звук идёт через playsound() от моба, а не SEND_SOUND'ом напрямую
	// в его клиент — иначе дышащего в баллоне слышит только он сам. vary/pressure_affected
	// из /datum/looping_sound/breathing в прямом пути вообще не работают.
	breathing_loop = new(src, _direct = FALSE)

/mob/living/carbon/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/trait_component, TRAIT_ROBOTIC_ORGANISM, /datum/component/synthetic_physiology)
	RegisterSignal(src, SIGNAL_TRAIT(TRAIT_NEVER_WOUNDED), PROC_REF(on_wound_immunity_change))

/mob/living/carbon/proc/on_wound_immunity_change(datum/source, change)
	SIGNAL_HANDLER
	if(change != COMPONENT_ADD_TRAIT)
		return
	for(var/datum/wound/wound as anything in all_wounds?.Copy())
		qdel(wound)

/mob/living/carbon/Destroy()
	//This must be done first, so the mob ghosts correctly before DNA etc is nulled
	. =  ..()

	QDEL_NULL(small_sprite)
	// Физические предметы уже обработаны родителем. Внешнее перемещение сохраняет предмет.
	consciousness_carrier = null
	quirk_organ_grants = null
	native_organ_layout = null
	QDEL_LIST(internal_organs)
	QDEL_LIST(stomach_contents)
	QDEL_LAZYLIST(all_wounds)
	QDEL_LAZYLIST(all_scars)
	QDEL_LIST(bodyparts)
	limb_modules = null
	limbs_by_id = null
	limb_slots = null
	limb_aliases = null
	pending_limb_layout = null
	native_limb_slots = null
	extra_limb_slots = null
	hand_bodyparts = null		//Just references out bodyparts, don't need to delete twice.
	QDEL_NULL(breath_buffer)
	QDEL_NULL(dna)
	QDEL_NULL(breathing_loop)
	last_mind = null
	GLOB.carbon_list -= src
	//unequip при QDELING(моб) пропускается (см. /obj/item/Destroy), поэтому
	//слот-вары отпускаем вручную - иначе зависший в GC моб пиннит экипировку
	back = null
	wear_mask = null
	wear_neck = null
	internal = null
	head = null
	handcuffed = null
	legcuffed = null
	//фантом items-галлюцинации живёт в nullspace и без qdel утёк бы насовсем
	QDEL_NULL(halitem)

/mob/living/carbon/execute_mode(obj/item/expected_item, expected_active_hand_index, force = FALSE)
	. = ..()
	if(!isnull(.))
		return

	// Активация имплантов в руке
	var/obj/item/bodypart/hand = get_active_hand()
	var/obj/item/organ/cyberimp/arm/implant = hand?.arm_module_for_action()
	if(!implant)
		return
	if(!implant.activate_allowed(user = src, silent = FALSE))
		return FALSE
	implant.ui_action_click(src)
	return TRUE

/mob/living/carbon/proc/get_breath_buffer()
	if(!breath_buffer)
		breath_buffer = new
	return breath_buffer

/// Used by glass shards and similar pickup edge hazards — suit/uniform glove coverage counts, not only the glove slot (e.g. space suits hide hands via HIDEGLOVES).
/mob/living/carbon/proc/hands_unprotected_for_shard_pickup_damage()
	if(HAS_TRAIT(src, TRAIT_PIERCEIMMUNE))
		return FALSE
	var/obj/item/bodypart/hand_part = get_active_hand()
	if(hand_part?.is_robotic_limb())
		return FALSE
	if(gloves)
		return FALSE
	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		if(H.wear_suit && (H.wear_suit.body_parts_covered & HANDS))
			return FALSE
		if(H.w_uniform && (H.w_uniform.body_parts_covered & HANDS))
			return FALSE
	return TRUE

/mob/living/carbon/relaymove(mob/user, direction)
	if(user in src.stomach_contents)
		if(prob(40))
			if(prob(25))
				audible_message("<span class='warning'>You hear something rumbling inside [src]'s stomach...</span>", \
								"<span class='warning'>You hear something rumbling.</span>", 4,\
							    "<span class='userdanger'>Something is rumbling inside your stomach!</span>")
			var/obj/item/I = user.get_active_held_item()
			if(I && I.force)
				var/d = rand(round(I.force / 4), I.force)
				var/obj/item/bodypart/BP = get_bodypart(BODY_ZONE_CHEST)
				if(BP.receive_damage(d, 0))
					update_damage_overlays()
				visible_message("<span class='danger'>[user] attacks [src]'s stomach wall with the [I.name]!</span>", \
									"<span class='userdanger'>[user] attacks your stomach wall with the [I.name]!</span>")
				playsound(user.loc, 'sound/effects/attackblob.ogg', 50, 1)

				if(prob(src.getBruteLoss() - 50))
					for(var/atom/movable/A in stomach_contents.Copy())
						A.forceMove(drop_location())
						remove_from_stomach(A)
					src.gib()


/mob/living/carbon/swap_hand(held_index)
	. = ..()
	if(!.)
		return FALSE
	if(!held_index)
		held_index = get_next_swap_hand_index()
	if(!can_swap_to_hand_index(held_index))
		return FALSE
	var/oindex = active_hand_index
	active_hand_index = held_index
	if(hud_used)
		var/atom/movable/screen/inventory/hand/H
		H = hud_used.hand_slots["[oindex]"]
		if(H)
			H.update_icon()
		H = hud_used.hand_slots["[held_index]"]
		if(H)
			H.update_icon()
	return TRUE


/mob/living/carbon/activate_hand(selhand) //l/r OR 1-held_items.len
	if(!selhand)
		selhand = (active_hand_index % held_items.len)+1

	if(istext(selhand))
		selhand = lowertext(selhand)
		if(selhand == "right" || selhand == "r")
			selhand = 2
		if(selhand == "left" || selhand == "l")
			selhand = 1

	if(selhand != active_hand_index)
		swap_hand(selhand)
	else
		mode() // Activate held item

/mob/living/carbon/AltClick(mob/user)
	if(user.canUseTopic(src, BE_CLOSE) && try_body_service(src, null, user))
		return
	return ..()

/mob/living/carbon/attackby(obj/item/I, mob/user, params)
	if(try_body_service(src, I, user))
		return STOP_ATTACK_PROC_CHAIN
	if(lying && surgeries.len)
		// Вправление вывиха остаётся лечением травмы даже при начатой операции
		// на той же конечности. Иначе хирургический инструмент перехватит клик.
		if(user.a_intent == INTENT_HELP)
			for(var/datum/wound/blunt/moderate/dislocation in all_wounds)
				if(dislocation.try_treating(I, user))
					return STOP_ATTACK_PROC_CHAIN
		if(user.a_intent == INTENT_HELP || user.a_intent == INTENT_DISARM)
			if(continue_surgery(src, user, user.a_intent))
				return STOP_ATTACK_PROC_CHAIN

	if(!all_wounds || !(user.a_intent == INTENT_HELP || user == src))
		return ..()

	for(var/i in shuffle(all_wounds))
		var/datum/wound/W = i
		if(W.try_treating(I, user))
			return STOP_ATTACK_PROC_CHAIN

	return ..()

/mob/living/carbon/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	. = ..()
	var/hurt = TRUE
	var/extra_speed = 0
	// BLUEMOON ADDITION AHEAD - для изменения урона в зависимости от наличия квирка тяжести персонажа
	var/damage = max(0, 10 + ((src.mob_weight - MOB_WEIGHT_NORMAL) * 25))
	var/combat_knockdown = max(0, 20 + ((src.mob_weight - MOB_WEIGHT_NORMAL) * 20))
	// BLUEMOON ADDITION END
	if(throwingdatum && throwingdatum.thrower != src)
		extra_speed = min(max(0, throwingdatum.speed - initial(throw_speed)), 3)
	if(GetComponent(/datum/component/tackler))
		return
	if(throwingdatum?.thrower && iscyborg(throwingdatum.thrower))
		var/mob/living/silicon/robot/R = throwingdatum.thrower
		if(!R.emagged)
			hurt = FALSE
	if(hit_atom.density && isturf(hit_atom))
		if(hurt)
			DefaultCombatKnockdown(combat_knockdown)
			take_bodypart_damage(damage + 5 * extra_speed, check_armor = TRUE, wound_bonus = extra_speed * 5)
	if(iscarbon(hit_atom) && hit_atom != src)
		var/mob/living/carbon/victim = hit_atom
		if(victim.movement_type & FLYING)
			return
		if(hurt)
			victim.take_bodypart_damage(damage + 5 * extra_speed, check_armor = TRUE, wound_bonus = extra_speed * 5)
			take_bodypart_damage(damage + 5 * extra_speed, check_armor = TRUE, wound_bonus = extra_speed * 5)
			victim.DefaultCombatKnockdown(combat_knockdown)
			DefaultCombatKnockdown(combat_knockdown)
			visible_message("<span class='danger'>[src] crashes into [victim][extra_speed ? " really hard" : ""], knocking them both over!</span>",\
				"<span class='userdanger'>You violently crash into [victim][extra_speed ? " extra hard" : ""]!</span>")
		playsound(src,'sound/weapons/punch1.ogg',50,1)


//Throwing stuff
/mob/living/carbon/proc/toggle_throw_mode()
	if(stat)
		return
	if(throw_mode)
		throw_mode_off()
	else
		throw_mode_on()


/mob/living/carbon/proc/throw_mode_off()
	throw_mode = FALSE
	if(client && hud_used)
		hud_used.throw_icon.icon_state = "act_throw_off"


/mob/living/carbon/proc/throw_mode_on()
	if(cancel_prepared_abilities())
		balloon_alert(src, "режим броска")
		to_chat(src, span_notice("Подготовленная способность отменена: включён режим броска."))
	throw_mode = TRUE
	if(client && hud_used)
		hud_used.throw_icon.icon_state = "act_throw_on"

/mob/proc/throw_item(atom/target)
	SEND_SIGNAL(src, COMSIG_MOB_THROW, target)
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_CARBON_THROW_THING, src, target)
	return TRUE

/mob/living/carbon/throw_item(atom/target)
	. = ..()
	throw_mode_off()
	update_mouse_pointer()
	if(!target || !isturf(loc))
		return FALSE
	if(istype(target, /atom/movable/screen))
		return FALSE

	//CIT CHANGES - makes it impossible to throw while in stamina softcrit
	if(IS_STAMCRIT(src))
		to_chat(src, "<span class='warning'>Вы слишком устали.</span>")
		return

	var/random_turn = a_intent == INTENT_HARM
	//END OF CIT CHANGES

	var/atom/movable/thrown_thing
	var/obj/item/held_item = get_active_held_item()
	var/verb_text = pick("throw", "toss", "hurl", "chuck", "fling")
	if(prob(0.5))
		verb_text = "yeet"

	var/neckgrab_throw = FALSE
	if(!held_item)
		if(pulling && isliving(pulling) && grab_state >= GRAB_AGGRESSIVE)
			var/mob/living/throwable_mob = pulling
			if(!throwable_mob.buckled)
				thrown_thing = throwable_mob
				if(grab_state >= GRAB_NECK)
					neckgrab_throw = TRUE
				stop_pulling()
				if(HAS_TRAIT(src, TRAIT_PACIFISM))
					to_chat(src, span_notice("You gently let go of [throwable_mob]."))
					return FALSE
				if(!UseStaminaBuffer(STAM_COST_THROW_MOB * ((throwable_mob.mob_size+1)**2), TRUE))
					return FALSE
	else
		thrown_thing = held_item.on_thrown(src, target)
	if(!thrown_thing)
		return FALSE
	var/power_throw = 0
	if(isliving(thrown_thing))
		var/turf/start_T = get_turf(loc) //Get the start and target tile for the descriptors
		var/turf/end_T = get_turf(target)
		if(start_T && end_T)
			log_combat(src, thrown_thing, "thrown", addition="grab from tile in [AREACOORD(start_T)] towards tile at [AREACOORD(end_T)]")
		//BLUEMOON ADDITION AHEAD
		var/mob/living/L = thrown_thing
		switch(L.mob_weight)
			if(MOB_WEIGHT_HEAVY_SUPER)
				power_throw = -10
			if(MOB_WEIGHT_HEAVY)
				power_throw -= 2
		//BLUEMOON ADDITION END
	if(HAS_TRAIT(src, TRAIT_HULK))
		power_throw++
	if(HAS_TRAIT(src, TRAIT_DWARF))
		power_throw--
	if(HAS_TRAIT(thrown_thing, TRAIT_DWARF))
		power_throw++
	if(neckgrab_throw)
		power_throw++
	if(isitem(thrown_thing))
		var/obj/item/thrown_item = thrown_thing
		if(thrown_item.throw_verb)
			verb_text = thrown_item.throw_verb
	visible_message(span_danger("[src] [verb_text][plural_s(verb_text)] [thrown_thing][power_throw ? " really hard!" : "."]"), \
					span_danger("You [verb_text] [thrown_thing][power_throw ? " really hard!" : "."]"))
	log_message("has thrown [thrown_thing] [power_throw > 0 ? "really hard" : ""]", LOG_ATTACK, target = thrown_thing)
	do_attack_animation(target, no_effect = 1)
	var/extra_throw_range = 0 // HAS_TRAIT(src, TRAIT_THROWINGARM) ? 2 : 0
	playsound(loc, 'sound/weapons/punchmiss.ogg', 50, 1, -1)
	newtonian_move(get_dir(target, src))
	thrown_thing.safe_throw_at(target, thrown_thing.throw_range + extra_throw_range, max(1,thrown_thing.throw_speed + power_throw), src, null, null, null, move_force, random_turn)
	DelayNextAction(CLICK_CD_THROW)

/mob/living/carbon/restrained(ignore_grab)
	. = (HAS_TRAIT(src, TRAIT_RESTRAINED) || handcuffed || (!ignore_grab && pulledby && pulledby.grab_state >= GRAB_AGGRESSIVE))

/mob/living/carbon/proc/canBeHandcuffed()
	return FALSE

/mob/living/carbon/Topic(href, href_list)
	..()
	if(href_list["embedded_object"] && usr.canUseTopic(src, BE_CLOSE))
		var/obj/item/bodypart/L = locate(href_list["embedded_limb"]) in bodyparts
		if(!L)
			return
		var/obj/item/I = locate(href_list["embedded_object"]) in L.embedded_objects
		if(!I || I.loc != src) //no item, no limb, or item is not in limb or in the person anymore
			return
		SEND_SIGNAL(src, COMSIG_CARBON_EMBED_RIP, I, L)
		return

	if(href_list["remove_gauze"] && usr == src && usr.canUseTopic(src, BE_CLOSE))
		var/obj/item/bodypart/L = locate(href_list["gauze_limb"]) in bodyparts
		if(!L?.current_gauze)
			return
		var/obj/item/stack/medical/gauze/g = L.current_gauze
		var/time_taken = g.self_delay
		visible_message("<span class='notice'>[usr] начинает снимать [g] с [L.ru_name_v].</span>", "<span class='notice'>Вы начинаете снимать [g] с вашей [L.ru_name_v]...</span>")
		if(do_after(usr, time_taken, target = src))
			if(L.current_gauze == g)
				L.remove_gauze(usr)
				visible_message("<span class='notice'>[usr] снимает [g] с [L.ru_name_v].</span>", "<span class='notice'>Вы снимаете [g] с вашей [L.ru_name_v].</span>")
		return

/mob/living/carbon/fall(forced)
	loc.handle_fall(src, forced)//it's loc so it doesn't call the mob's handle_fall which does nothing

/mob/living/carbon/is_muzzled()
	return get_muzzle_strength() == MUFFLE_MUTE

/mob/living/carbon/get_muzzle_strength()
	if(src.wear_mask && istype(src.wear_mask, /obj/item/clothing/mask/muzzle))
		var/obj/item/clothing/mask/muzzle/M = src.wear_mask
		return M.mute

	return MUFFLE_NONE

/mob/living/carbon/get_speech_fx_spans(datum/language/message_language)
	. = ..()
	if(drunkenness >= SPEECH_FX_DRUNK_MIN)
		. += SPAN_DRUNK
	// Порог как у холодового урона вида: синтетик и морозостойкий не дрожат.
	if(bodytemperature < BODYTEMP_COLD_DAMAGE_LIMIT + dna?.species?.cold_offset && !HAS_TRAIT(src, TRAIT_RESISTCOLD))
		. += SPAN_SHIVER
	if(drowsyness >= SPEECH_FX_DROWSY_MIN)
		. += SPAN_SLEEPY
	if(has_pain() > PAIN_MEDIUM && getBruteLoss() + getFireLoss() >= SPEECH_FX_PAIN_MIN)
		. += SPAN_PAINED
	if(message_language && initial(message_language.visual_language))
		return
	if(getStaminaLoss() >= SPEECH_FX_STAMINA_MIN && !HAS_TRAIT(src, TRAIT_NOBREATH))
		. += SPAN_PANT

/mob/living/carbon/apply_hearing_fx(message, atom/movable/speaker, datum/language/message_language)
	. = ..()
	if(speaker == src || speaker?.GetSource() == src)
		return
	// Жесты читают глазами, уши им не мешают.
	if(message_language && initial(message_language.visual_language))
		return
	var/obj/item/organ/ears/ears = getorganslot(ORGAN_SLOT_EARS)
	if(ears && !ears.deaf && ears.damage > ears.low_threshold)
		. = "<span class='hear_muffled'>[.]</span>"

/// Уровень сенсорной депривации слуха на основе TRAIT_HEARING_DEPRIVED
/mob/living/carbon/get_hearing_deprivation_strength()
	if(!HAS_TRAIT(src, TRAIT_HEARING_DEPRIVED))
		return HEARING_DEPRIV_NONE

	var/max_deprive = 0

	if(src.ears && istype(src.ears, /obj/item/clothing/ears/earmuffs/kink))
		var/obj/item/clothing/ears/earmuffs/kink/E = src.ears
		max_deprive = E.deprive_percent

	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		if(H.ears_extra && istype(H.ears_extra, /obj/item/clothing/ears/earmuffs/kink))
			var/obj/item/clothing/ears/earmuffs/kink/E = H.ears_extra
			if(E.deprive_percent > max_deprive)
				max_deprive = E.deprive_percent

	return max_deprive > 0 ? max_deprive : HEARING_DEPRIV_LOW

/mob/living/carbon/hallucinating()
	if(hallucination)
		return TRUE
	else
		return FALSE

/mob/living/carbon/resist_buckle()
	. = FALSE
	if(!buckled)
		return
	if(istype(buckled, /obj/structure/bed/nest))
		return buckled.user_unbuckle_mob(src, src)
	if(restrained())
		if(handcuffed && is_hulk())
			MarkResistTime()
			cuff_resist(handcuffed)
			return
		// too soon.
		var/buckle_cd = 600
		if(handcuffed)
			var/obj/item/restraints/O = src.get_item_by_slot(ITEM_SLOT_HANDCUFFED)
			buckle_cd = O.breakouttime
		MarkResistTime()
		visible_message("<span class='warning'>[src] пытается выбраться!</span>", \
					"<span class='notice'>Ты пытаешься выбраться... (Это займёт около [round(buckle_cd/600,1)] минут и тебе не стоит двигаться в процессе.)</span>")
		if(do_after(src, buckle_cd, src, timed_action_flags = IGNORE_HELD_ITEM | IGNORE_INCAPACITATED, extra_checks = CALLBACK(src, PROC_REF(cuff_resist_check))))
			if(!buckled)
				return
			buckled.user_unbuckle_mob(src, src)
		else
			if(src && buckled)
				to_chat(src, "<span class='warning'>Тебе не удалось выбраться!</span>")
	else if(ishuman(buckled))
		var/mob/living/carbon/human/H = buckled
		var/datum/component/riding/human/riding_comp = H.GetComponent(/datum/component/riding/human)
		if(riding_comp)
			riding_comp.force_dismount(src, TRUE)
		else
			buckled.user_unbuckle_mob(src,src)
	else
		buckled.user_unbuckle_mob(src,src)

/mob/living/carbon/resist_fire()
	fire_stacks -= 5
	DefaultCombatKnockdown(60, TRUE, TRUE)
	spin(32,2)
	visible_message("<span class='danger'>[src] падает и крутится, сбрасывая с себя пламя!</span>", \
		"<span class='notice'>Вы остановились, упали и начали крутиться!</span>")
	MarkResistTime(30)
	sleep(30)
	if(fire_stacks <= 0)
		visible_message("<span class='danger'>[src] успешно сбрасывает с себя пламя!</span>", \
			"<span class='notice'>Вы успешно потушили себя.</span>")
		ExtinguishMob()

/mob/living/carbon/resist_restraints()
	var/obj/item/I = null
	if(handcuffed)
		I = handcuffed
	else if(legcuffed)
		I = legcuffed
	if(I)
		MarkResistTime()
		cuff_resist(I)

/mob/living/carbon/proc/cuff_resist(obj/item/I, breakouttime = 600, cuff_break = 0)
	if(I.item_flags & BEING_REMOVED)
		to_chat(src, "<span class='warning'>Вы уже пытаетесь сбросить [I]!</span>")
		return
	var/allow_breakout_movement = IGNORE_INCAPACITATED
	I.item_flags |= BEING_REMOVED
	breakouttime = I.breakouttime
	if(!cuff_break)
		visible_message("<span class='warning'>[src] пытается сбросить [I]!</span>")
		to_chat(src, "<span class='notice'>Ты пытаешься сбросить [I]... (Это займёт около [DisplayTimeText(breakouttime)]. Тебе не стоит делать лишних движений.)</span>")
		if(do_after(src, breakouttime, target = src, timed_action_flags = allow_breakout_movement, extra_checks = CALLBACK(src, PROC_REF(cuff_resist_check)), show_cog = FALSE))
			clear_cuffs(I, cuff_break)
		else
			to_chat(src, "<span class='warning'>Тебе не удалось сбросить [I]!</span>")

	else if(cuff_break == FAST_CUFFBREAK)
		breakouttime = 50
		visible_message("<span class='warning'>[src] is trying to break [I]!</span>")
		to_chat(src, "<span class='notice'>You attempt to break [I]... (This will take around 5 seconds and you need to stand still.)</span>")
		if(do_after(src, breakouttime, target = src, timed_action_flags = allow_breakout_movement, extra_checks = CALLBACK(src, PROC_REF(cuff_resist_check)), show_cog = FALSE))
			clear_cuffs(I, cuff_break)
		else
			to_chat(src, "<span class='warning'>Тебе не удалось сломать [I]!</span>")

	else if(cuff_break == INSTANT_CUFFBREAK)
		clear_cuffs(I, cuff_break)

	I.item_flags &= ~BEING_REMOVED

/mob/living/carbon/proc/cuff_resist_check()
	return !incapacitated(ignore_restraints = TRUE)

/mob/living/carbon/proc/is_hulk()
	if(dna)
		for(var/datum/mutation/human/HM in dna.mutations)
			if(istype(HM.type, /datum/mutation/human/hulk))
				return TRUE
	return FALSE

/mob/living/carbon/proc/uncuff()
	if (handcuffed)
		var/obj/item/W = handcuffed
		handcuffed = null
		if (buckled && buckled.buckle_requires_restraints)
			buckled.unbuckle_mob(src)
		update_handcuffed()
		remove_from_hud_screens(W)
		if (W)
			W.forceMove(drop_location())
			W.dropped(src)
			if (W)
				W.layer = initial(W.layer)
				RESET_PLANE_EXPLICIT(W, W)
		SetNextAction(0)
	if (legcuffed)
		var/obj/item/W = legcuffed
		legcuffed = null
		update_inv_legcuffed()
		remove_from_hud_screens(W)
		if (W)
			W.forceMove(drop_location())
			W.dropped(src)
			if (W)
				W.layer = initial(W.layer)
				RESET_PLANE_EXPLICIT(W, W)
		SetNextAction(0)
	update_equipment_speed_mods() // In case cuffs ever change speed

/mob/living/carbon/proc/clear_cuffs(obj/item/I, cuff_break, is_hidden = FALSE)
	if(!I.loc || buckled)
		return
	visible_message(span_danger("[src] [cuff_break ? "разрывает" : "снимает"] [I]!"), vision_distance = INTERACTION_MESSAGE_RANGE(is_hidden), visible_message_flags = INTERACTION_MESSAGE_FLAGS(is_hidden))
	to_chat(src, "<span class='notice'>You successfully [cuff_break ? "break" : "remove"] [I].</span>")

	if(cuff_break)
		. = !((I == handcuffed) || (I == legcuffed))
		qdel(I)
		return

	else
		if(I == handcuffed)
			handcuffed.forceMove(drop_location())
			handcuffed = null
			I.dropped(src)
			if(buckled && buckled.buckle_requires_restraints)
				buckled.unbuckle_mob(src)
			update_handcuffed()
			return
		if(I == legcuffed)
			legcuffed.forceMove(drop_location())
			legcuffed = null
			I.dropped(src)
			if(istype(I, /obj/item/restraints/legcuffs))
				var/obj/item/restraints/legcuffs/lgcf = I
				lgcf.on_removed()
			update_inv_legcuffed()
			return
		else
			dropItemToGround(I)
			return

/mob/living/carbon/get_standard_pixel_y_offset(lying = 0)
	. = ..()
	if(lying)
		. -= 6

/mob/living/carbon/proc/accident(obj/item/I)
	if(!I || (I.item_flags & ABSTRACT) || HAS_TRAIT(I, TRAIT_NODROP))
		return

	//dropItemToGround(I) CIT CHANGE - makes it so the item doesn't drop if the modifier rolls above 100

	var/modifier = 50

	if(HAS_TRAIT(src, TRAIT_CLUMSY))
		modifier -= 40 //Clumsy people are more likely to hit themselves -Honk!

	if(modifier < 100)
		dropItemToGround(I)
	//END OF CIT CHANGES

	switch(rand(1,100)+modifier) //91-100=Nothing special happens
		if(-INFINITY to 0) //attack yourself
			I.attack(src,src)
		if(1 to 30) //throw it at yourself
			I.throw_impact(src)
		if(31 to 60) //Throw object in facing direction
			var/turf/target = get_turf(loc)
			var/range = rand(2,I.throw_range)
			for(var/i = 1; i < range; i++)
				var/turf/new_turf = get_step(target, dir)
				target = new_turf
				if(new_turf.density)
					break
			I.throw_at(target,I.throw_range,I.throw_speed,src)
		if(61 to 90) //throw it down to the floor
			var/turf/target = get_turf(loc)
			I.safe_throw_at(target,I.throw_range,I.throw_speed,src, force = move_force)

/mob/living/carbon/get_status_tab_items()
	SHOULD_CALL_PARENT(TRUE)
	. = ..()
	SEND_SIGNAL(src, COMSIG_CARBON_STATUS_TAB, .)

/mob/living/carbon/get_proc_holders()
	. = ..()
	. += add_abilities_to_panel()

/mob/living/carbon/attack_ui(slot)
	if(!has_hand_for_held_index(active_hand_index))
		return FALSE
	return ..()

///////////////////////////////////////////////////////////////////////////
// РАССЧЁТ ИЗМЕНЕНИЯ ГОЛОДА И ЖАЖДЫ, И ИЗМЕНЕНИЯ HUD ИЗ-ЗА ЭТОГО
// Цепочка проков сначала сравнивает старое значение

// Голод
/mob/living/carbon/adjust_nutrition(change, max = INFINITY)
	SHOULD_CALL_PARENT(TRUE)
	if((SEND_SIGNAL(src, COMSIG_CARBON_CHECK_NUTRITION, change, max) & COMPONENT_NUTRITION_BLOCKED) || QDELETED(src))
		return 0
	var/handled = SEND_SIGNAL(src, COMSIG_CARBON_ADJUST_NUTRITION, change, max)
	if(handled & COMPONENT_NUTRITION_BLOCKED)
		return 0
	if(handled & COMPONENT_NUTRITION_APPLIED)
		return change
	var/old_nutrition = get_nutrition_hud_level(nutrition)
	. = ..()
	var/new_nutrition = get_nutrition_hud_level(nutrition)
	if(new_nutrition != old_nutrition)
		update_hunger_and_thirst_hud(update_hunger = TRUE, nutrition_level = new_nutrition)

/mob/living/carbon/set_nutrition(change)
	SHOULD_CALL_PARENT(TRUE)
	if(SEND_SIGNAL(src, COMSIG_CARBON_SET_NUTRITION, change) & COMPONENT_NUTRITION_BLOCKED)
		return 0
	var/old_nutrition = get_nutrition_hud_level(nutrition)
	. = ..()
	var/new_nutrition = get_nutrition_hud_level(nutrition)
	if(new_nutrition != old_nutrition)
		update_hunger_and_thirst_hud(update_hunger = TRUE, nutrition_level = new_nutrition)

/mob/living/carbon/proc/get_nutrition_hud_level(value)
	if(!hud_used)
		return
	switch(value)
		if(NUTRITION_LEVEL_FULL to INFINITY)
			return 0 // Следует прогонять через isnull(), если нам нужно "0", а не "null"
		if(NUTRITION_LEVEL_WELL_FED to NUTRITION_LEVEL_FULL)
			return 1
		if(NUTRITION_LEVEL_HUNGRY to NUTRITION_LEVEL_WELL_FED)
			return 2
		if(NUTRITION_LEVEL_STARVING to NUTRITION_LEVEL_HUNGRY)
			return 3
		if(-INFINITY to NUTRITION_LEVEL_STARVING)
			return 4

// Жажда
/mob/living/carbon/adjust_thirst(change, max = INFINITY)
	var/old_thirst = get_thirst_hud_level(thirst)
	. = ..()
	var/new_thirst = get_thirst_hud_level(thirst)
	if(new_thirst != old_thirst)
		update_hunger_and_thirst_hud(update_thirst = TRUE, thirst_level = new_thirst)

/mob/living/carbon/set_thirst(change)
	var/old_thirst = get_thirst_hud_level(thirst)
	. = ..()
	var/new_thirst = get_thirst_hud_level(thirst)
	if(new_thirst != old_thirst)
		update_hunger_and_thirst_hud(update_thirst = TRUE, thirst_level = new_thirst)

/mob/living/carbon/proc/get_thirst_hud_level(value)
	if(!hud_used)
		return
	if(HAS_TRAIT(src, TRAIT_NOTHIRST)) // Персонажи, которые не имеют жажды, вечно полные
		return 0 // Следует прогонять через isnull(), если нам нужно "0", а не "null"
	switch(value)
		if(THIRST_LEVEL_FULL to INFINITY)
			return 0 // Следует прогонять через isnull(), если нам нужно "0", а не "null"
		if(THIRST_LEVEL_QUENCHED to THIRST_LEVEL_FULL)
			return 1
		if(THIRST_LEVEL_THIRSTY to THIRST_LEVEL_QUENCHED)
			return 2
		if(THIRST_LEVEL_PARCHED to THIRST_LEVEL_THIRSTY)
			return 3
		if(0 to THIRST_LEVEL_PARCHED)
			return 4

/// Уже переписанный Sandstorm прок обновления HUD, отвечающих за индикацию голода
/mob/living/carbon/proc/update_hunger_and_thirst_hud(update_hunger, update_thirst, nutrition_level, thirst_level)
	if(!client || !hud_used)
		return

	if(update_hunger)
		var/shows_charge = hud_used.charge && !hud_used.charge.invisibility
		var/atom/movable/screen/gauge = shows_charge ? hud_used.charge : hud_used.hunger
		if(gauge && !gauge.invisibility)
			var/nutrition_status = isnull(nutrition_level) ? get_nutrition_hud_level(nutrition) : nutrition_level
			var/nutrition_state = "[shows_charge ? "charge" : "nutrition"][nutrition_status]"
			if(gauge.icon_state != nutrition_state)
				gauge.icon_state = nutrition_state

	if(update_thirst && hud_used.thirst && !hud_used.thirst.invisibility)
		var/thirst_status = isnull(thirst_level) ? get_thirst_hud_level(thirst) : thirst_level
		var/thirst_state = "hydration[thirst_status]"
		if(hud_used.thirst.icon_state != thirst_state)
			hud_used.thirst.icon_state = thirst_state

///////////////////////////////////////////////////////////////////////////

/mob/living/carbon/proc/vomit(lost_nutrition = 10, blood = FALSE, stun = TRUE, distance = 1, message = TRUE, vomit_type = VOMIT_TOXIC, harm = TRUE, force = FALSE, purge_ratio = 0.1)
	if(HAS_TRAIT(src, TRAIT_NOHUNGER) && !force)
		return TRUE

	if(nutrition < 100 && !blood && !force)
		if(message)
			visible_message("<span class='warning'>[src] dry heaves!</span>", \
							"<span class='userdanger'>You try to throw up, but there's nothing in your stomach!</span>")
		if(stun)
			DefaultCombatKnockdown(200)
		return TRUE

	if(is_mouth_covered()) //make this add a blood/vomit overlay later it'll be hilarious
		if(message)
			visible_message("<span class='danger'>[src] throws up all over [p_them()]self!</span>", \
							"<span class='userdanger'>You throw up all over yourself!</span>")
			SEND_SIGNAL(src, COMSIG_ADD_MOOD_EVENT, "vomit", /datum/mood_event/vomitself)
		distance = 0
	else
		if(message)
			visible_message("<span class='danger'>[src] throws up!</span>", "<span class='userdanger'>You throw up!</span>")
			if(!isflyperson(src))
				SEND_SIGNAL(src, COMSIG_ADD_MOOD_EVENT, "vomit", /datum/mood_event/vomit)

	if(stun)
		Stun(20)

	playsound(get_turf(src), 'sound/effects/splat.ogg', 50, TRUE)
	var/turf/T = get_turf(src)
	if(!blood)
		adjust_nutrition(-lost_nutrition)
		adjustToxLoss(-3)

	for(var/i=0 to distance)
		if(blood)
			if(T)
				add_splatter_floor(T)
			if(harm)
				adjustBruteLoss(3)
		else
			if(T)
				T.add_vomit_floor(src, vomit_type, purge_ratio) //toxic barf looks different || call purge when doing detoxicfication to pump more chems out of the stomach.
		T = get_step(T, dir)
		if (is_blocked_turf(T))
			break
	return TRUE

/mob/living/carbon/proc/spew_organ(power = 5, amt = 1, exclude_brain = FALSE)
	var/list/spillable_organs = list()
	for(var/A in internal_organs)
		var/obj/item/organ/O = A
		if(exclude_brain && istype(O, /obj/item/organ/brain))
			continue
		if(!(O.organ_flags & ORGAN_NO_DISMEMBERMENT))
			spillable_organs += O
	for(var/i in 1 to amt)
		if(!spillable_organs.len)
			break //Guess we're out of organs!
		var/obj/item/organ/guts = pick(spillable_organs)
		spillable_organs -= guts
		var/turf/T = get_turf(src)
		guts.Remove()
		guts.forceMove(T)
		var/atom/throw_target = get_edge_target_turf(guts, dir)
		guts.throw_at(throw_target, power, 4, src)



/mob/living/carbon/fully_replace_character_name(oldname,newname)
	if(!..())
		return
	if(dna)
		dna.real_name = real_name

//Updates the mob's health from bodyparts and mob damage variables
/mob/living/carbon/updatehealth()
	if(status_flags & GODMODE)
		return
	var/total_burn	= 0
	var/total_brute	= 0
	var/total_stamina = 0
	for(var/X in bodyparts)	//hardcoded to streamline things a bit
		var/obj/item/bodypart/BP = X
		total_brute	+= (BP.brute_dam * BP.body_damage_coeff)
		total_burn	+= (BP.burn_dam * BP.body_damage_coeff)
		total_stamina += (BP.stamina_dam * BP.stam_damage_coeff)
	health = round(maxHealth - getOxyLoss() - getToxLoss() - getCloneLoss() - total_burn - total_brute, DAMAGE_PRECISION)
	staminaloss = round(total_stamina, DAMAGE_PRECISION)
	update_stat()
	if(((maxHealth - total_burn) < HEALTH_THRESHOLD_DEAD*2) && stat == DEAD )
		become_husk("burn")
	med_hud_set_health()
	if(stat == SOFT_CRIT)
		add_movespeed_modifier(/datum/movespeed_modifier/carbon_softcrit)
	else
		remove_movespeed_modifier(/datum/movespeed_modifier/carbon_softcrit)
	SEND_SIGNAL(src, COMSIG_CARBON_UPDATEHEALTH)

/mob/living/carbon/update_stamina()
	var/total_health = getStaminaLoss()
	if(total_health)
		if(!(combat_flags & COMBAT_FLAG_HARD_STAMCRIT) && total_health >= STAMINA_CRIT && !stat)
			to_chat(src, "<span class='notice'>Вы слишком устали, чтобы продолжать...</span>")
			set_resting(TRUE, FALSE, FALSE)
			SEND_SIGNAL(src, COMSIG_DISABLE_COMBAT_MODE)
			combat_flags |= COMBAT_FLAG_HARD_STAMCRIT
			if(istype(buckled, /obj/vehicle/ridden))
				buckled.visible_message(span_warning("[src] выпадает из [buckled]!"))
				buckled.unbuckle_mob(src, TRUE)
			add_filter("staminacrit", 1, CIT_FILTER_STAMINACRIT)
			update_mobility()
	if((combat_flags & COMBAT_FLAG_HARD_STAMCRIT) && total_health <= STAMINA_CRIT_REMOVAL_THRESHOLD)
		to_chat(src, "<span class='notice'>Вы больше не чувствуете себя так измотанно.</span>")
		combat_flags &= ~(COMBAT_FLAG_HARD_STAMCRIT)
		remove_filter("staminacrit")
		update_mobility()
	UpdateStaminaBuffer()
	update_health_hud()

/mob/living/carbon/update_sight(forced = TRUE)
	if(!GET_CLIENT(src))
		return
	if(stat == DEAD)
		sight = (SEE_TURFS|SEE_MOBS|SEE_OBJS)
		see_in_dark = 8
		see_invisible = SEE_INVISIBLE_OBSERVER
		return

	sight = initial(sight)
	lighting_alpha = initial(lighting_alpha)
	lighting_cutoff = initial(lighting_cutoff)
	var/list/color_cutoffs_accumulator
	var/obj/item/organ/eyes/E = getorganslot(ORGAN_SLOT_EYES)
	if(!E)
		see_invisible = initial(see_invisible)
		see_in_dark = initial(see_in_dark)
		update_tint()
	else
		see_invisible = E.see_invisible
		see_in_dark = E.see_in_dark
		sight |= E.sight_flags
		if(!isnull(E.lighting_alpha))
			lighting_alpha = E.lighting_alpha
		if(!isnull(E.lighting_cutoff))
			lighting_cutoff = E.lighting_cutoff
		if(!isnull(E.color_cutoffs))
			color_cutoffs_accumulator = E.color_cutoffs?.Copy()

	if(HAS_TRAIT(src, TRAIT_NIGHT_VISION))
		lighting_alpha = min(LIGHTING_PLANE_ALPHA_NV_TRAIT, lighting_alpha)
		see_in_dark = max(NIGHT_VISION_DARKSIGHT_RANGE, see_in_dark)
		lighting_cutoff = max(lighting_cutoff, LIGHTING_CUTOFF_REAL_LOW)

	if(client?.eye && client.eye != src)
		var/atom/A = client.eye
		if(A.update_remote_sight(src)) //returns 1 if we override all other sight updates.
			SEND_SIGNAL(src, COMSIG_MOB_UPDATE_SIGHT)
			return

	if(glasses && istype(glasses, /obj/item/clothing/glasses))
		var/obj/item/clothing/glasses/G = glasses
		sight |= G.vision_flags
		see_in_dark = max(G.darkness_view, see_in_dark)
		if(G.invis_override)
			see_invisible = G.invis_override
		else
			see_invisible = min(G.invis_view, see_invisible)
		if(!isnull(G.lighting_alpha))
			lighting_alpha = min(lighting_alpha, G.lighting_alpha)
		if(!isnull(G.lighting_cutoff))
			lighting_cutoff = max(lighting_cutoff, G.lighting_cutoff)
		if(length(G.color_cutoffs))
			color_cutoffs_accumulator = color_cutoffs_accumulator ? blend_cutoff_colors(color_cutoffs_accumulator, G.color_cutoffs) : G.color_cutoffs.Copy()
	if(head && istype(head, /obj/item/clothing/head) || istype(head, /obj/item/clothing/mod_part/head))
		var/obj/item/clothing/head/H = head
		sight |= H.vision_flags
		see_in_dark = max(H.darkness_view, see_in_dark)

		if(!isnull(H.lighting_alpha))
			lighting_alpha = min(lighting_alpha, H.lighting_alpha)
		if(!isnull(H.lighting_cutoff))
			lighting_cutoff = max(lighting_cutoff, H.lighting_cutoff)
		if(length(H.color_cutoffs))
			color_cutoffs_accumulator = color_cutoffs_accumulator ? blend_cutoff_colors(color_cutoffs_accumulator, H.color_cutoffs) : H.color_cutoffs.Copy()
	if(dna)
		for(var/X in dna.mutations)
			var/datum/mutation/M = X
			if(M.name == XRAY)
				sight |= (SEE_TURFS|SEE_MOBS|SEE_OBJS)
				see_in_dark = max(see_in_dark, 8)

	if(HAS_TRAIT(src, TRAIT_TRUE_NIGHT_VISION))
		lighting_alpha = min(lighting_alpha, LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE)
		see_in_dark = max(see_in_dark, 8)
		lighting_cutoff = max(lighting_cutoff, LIGHTING_CUTOFF_HIGH)

	if(HAS_TRAIT(src, TRAIT_MESON_VISION))
		sight |= SEE_TURFS
		lighting_alpha = min(lighting_alpha, LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE)
		lighting_cutoff = max(lighting_cutoff, LIGHTING_CUTOFF_MEDIUM)

	if(HAS_TRAIT(src, TRAIT_THERMAL_VISION))
		sight |= SEE_MOBS
		lighting_alpha = min(lighting_alpha, LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE)
		lighting_cutoff = max(lighting_cutoff, LIGHTING_CUTOFF_MEDIUM)

	if(HAS_TRAIT(src, TRAIT_MINOR_NIGHT_VISION))
		lighting_cutoff = max(lighting_cutoff, LIGHTING_CUTOFF_LOW)

	if(HAS_TRAIT(src, TRAIT_XRAY_VISION))
		sight |= SEE_TURFS|SEE_MOBS|SEE_OBJS
		see_in_dark = max(see_in_dark, 8)

	// A character with active emissive (body-part) glow can see farther into darkness so that distant
	// glowing atoms get delivered to the client and their emissive pixels render at any radius.
	if(has_active_emissive())
		see_in_dark = max(see_in_dark, EMISSIVE_DARKSIGHT_RANGE)

	lighting_color_cutoffs = color_cutoffs_accumulator

	if(see_override)
		see_invisible = see_override
	var/turf/mob_turf = get_turf(src)
	if(mob_turf && is_hilbert_hotel_zlevel(mob_turf.z))
		sight = initial(sight)

	. = ..()


//to recalculate and update the mob's total tint from tinted equipment it's wearing.
/mob/living/carbon/proc/update_tint()
	if(!GLOB.tinted_weldhelh)
		return
	tinttotal = get_total_tint()
	if(tinttotal >= TINT_BLIND)
		become_blind(EYES_COVERED)
	else if(tinttotal >= TINT_DARKENED)
		cure_blind(EYES_COVERED)
		overlay_fullscreen("tint", /atom/movable/screen/fullscreen/scaled/impaired, 2)
	else
		cure_blind(EYES_COVERED)
		clear_fullscreen("tint", 0)

/mob/living/carbon/proc/get_total_tint()
	. = 0
	if(istype(head, /obj/item/clothing/head) || istype(head, /obj/item/clothing/mod_part))
		var/obj/item/clothing/head/HT = head
		. += HT.tint
	if(istype(wear_mask, /obj/item/clothing))
		. += wear_mask.tint

	var/obj/item/organ/eyes/E = getorganslot(ORGAN_SLOT_EYES)
	if(E)
		. += E.tint

	else if(!(SEND_SIGNAL(src, COMSIG_CARBON_QUERY_SENSE, ORGAN_SLOT_EYES) & COMPONENT_SENSE_AVAILABLE))
		. += INFINITY

/mob/living/carbon/get_permeability_protection(list/target_zones = list(HANDS,CHEST,GROIN,LEGS,FEET,ARMS,HEAD))
	var/list/tally = list()
	for(var/obj/item/I in get_equipped_items())
		for(var/zone in target_zones)
			if(I.body_parts_covered & zone)
				tally["[zone]"] = max(1 - I.permeability_coefficient, target_zones["[zone]"])
	var/protection = 0
	for(var/key in tally)
		protection += tally[key]
	protection *= INVERSE(target_zones.len)
	return protection

//this handles hud updates
/mob/living/carbon/update_damage_hud()

	if(!client)
		return

	if(health <= crit_threshold)
		var/severity = 0
		switch(health)
			if(-20 to -10)
				severity = 1
			if(-30 to -20)
				severity = 2
			if(-40 to -30)
				severity = 3
			if(-50 to -40)
				severity = 4
			if(-50 to -40)
				severity = 5
			if(-60 to -50)
				severity = 6
			if(-70 to -60)
				severity = 7
			if(-90 to -70)
				severity = 8
			if(-95 to -90)
				severity = 9
			if(-INFINITY to -95)
				severity = 10
		if(!InFullCritical())
			var/visionseverity = 4
			switch(health)
				if(-8 to -4)
					visionseverity = 5
				if(-12 to -8)
					visionseverity = 6
				if(-16 to -12)
					visionseverity = 7
				if(-20 to -16)
					visionseverity = 8
				if(-24 to -20)
					visionseverity = 9
				if(-INFINITY to -24)
					visionseverity = 10
			overlay_fullscreen("critvision", /atom/movable/screen/fullscreen/scaled/crit/vision, visionseverity)
		else
			clear_fullscreen("critvision")
		overlay_fullscreen("crit", /atom/movable/screen/fullscreen/scaled/crit, severity)
	else
		clear_fullscreen("crit")
		clear_fullscreen("critvision")

	//Oxygen damage overlay
	var/windedup = getOxyLoss() + getStaminaLoss() * 0.2
	if(windedup)
		var/severity = 0
		switch(windedup)
			if(10 to 20)
				severity = 1
			if(20 to 25)
				severity = 2
			if(25 to 30)
				severity = 3
			if(30 to 35)
				severity = 4
			if(35 to 40)
				severity = 5
			if(40 to 45)
				severity = 6
			if(45 to INFINITY)
				severity = 7
		overlay_fullscreen("oxy", /atom/movable/screen/fullscreen/scaled/oxy, severity)
	else
		clear_fullscreen("oxy")

	//Fire and Brute damage overlay (BSSR)
	var/hurtdamage = getBruteLoss() + getFireLoss() + damageoverlaytemp
	if(hurtdamage)
		var/severity = 0
		switch(hurtdamage)
			if(5 to 15)
				severity = 1
			if(15 to 30)
				severity = 2
			if(30 to 45)
				severity = 3
			if(45 to 70)
				severity = 4
			if(70 to 85)
				severity = 5
			if(85 to INFINITY)
				severity = 6
		overlay_fullscreen("brute", /atom/movable/screen/fullscreen/scaled/brute, severity)
	else
		clear_fullscreen("brute")

	var/toxdamage = getToxLoss()
	if(toxdamage)
		var/severity = 0
		switch(toxdamage)
			if(5 to 15)
				severity = 1
			if(15 to 30)
				severity = 2
			if(30 to 45)
				severity = 3
			if(45 to 70)
				severity = 4
			if(70 to 85)
				severity = 5
			if(85 to INFINITY)
				severity = 6
		overlay_fullscreen("synthcorrupt", /atom/movable/screen/fullscreen/scaled/synthcorrupt, severity)
	else
		clear_fullscreen("synthcorrupt")

	var/blood_effect_volume = blood_volume + integrating_blood
	var/blood_threshold_high = BLOOD_VOLUME_OKAY * blood_ratio
	var/blood_threshold_low = BLOOD_VOLUME_SURVIVE * blood_ratio
	if(blood_effect_volume < blood_threshold_high)
		var/blood_range = blood_threshold_high - blood_threshold_low
		var/severity = clamp(round(10 * (1 - (blood_effect_volume - blood_threshold_low) / blood_range)), 1, 10)
		overlay_fullscreen("bloodloss", /atom/movable/screen/fullscreen/scaled/bloodloss, severity)
	else
		clear_fullscreen("bloodloss")

/mob/living/carbon/update_health_hud(shown_health_amount)
	if(!client || !hud_used)
		return
	if(hud_used.healths)
		if(stat != DEAD)
			. = 1
			if(!shown_health_amount)
				shown_health_amount = health
			if(shown_health_amount >= maxHealth)
				hud_used.healths.icon_state = "health0"
			else if(shown_health_amount > maxHealth*0.8)
				hud_used.healths.icon_state = "health1"
			else if(shown_health_amount > maxHealth*0.6)
				hud_used.healths.icon_state = "health2"
			else if(shown_health_amount > maxHealth*0.4)
				hud_used.healths.icon_state = "health3"
			else if(shown_health_amount > maxHealth*0.2)
				hud_used.healths.icon_state = "health4"
			else if(shown_health_amount > 0)
				hud_used.healths.icon_state = "health5"
			else
				hud_used.healths.icon_state = "health6"
		else
			hud_used.healths.icon_state = "health7"

/mob/living/carbon/update_stat()
	if(status_flags & GODMODE)
		return
	if(stat != CONSCIOUS)
		clear_typing_indicator()
	if(stat != DEAD)
		if(health <= HEALTH_THRESHOLD_DEAD && !HAS_TRAIT(src, TRAIT_NODEATH))
			death()
			return
		var/previous_stat = stat
		if(IsUnconscious() || IsSleeping() || getOxyLoss() > 50 || (HAS_TRAIT(src, TRAIT_DEATHCOMA)) || (health <= HEALTH_THRESHOLD_FULLCRIT && !HAS_TRAIT(src, TRAIT_NOHARDCRIT)))
			set_stat(UNCONSCIOUS)
			SEND_SIGNAL(src, COMSIG_DISABLE_COMBAT_MODE)
			if(!eye_blind)
				blind_eyes(1)
		else
			if(health <= crit_threshold && !HAS_TRAIT(src, TRAIT_NOSOFTCRIT))
				set_stat(SOFT_CRIT)
				SEND_SIGNAL(src, COMSIG_DISABLE_COMBAT_MODE)
			else
				set_stat(CONSCIOUS)
			if(eye_blind <= 1)
				adjust_blindness(-1)
		// The only mobility input this proc can have touched is `stat`. Stuns,
		// grabs, resting, limbs and traits all refresh mobility from their own
		// setters, and BiologicalLife keeps a once-per-tick catch-all — so a
		// health change that left `stat` alone has nothing to recompute.
		if(stat != previous_stat)
			update_mobility()
	update_crit_status()
	update_damage_hud()
	update_health_hud()
	med_hud_set_status()
	..()

/mob/living/carbon/proc/update_crit_status()
	// Adding or removing a filter rebuilds the atom's entire filter list, so only
	// touch it when the crit state actually flipped.
	var/in_crit = (health <= crit_threshold)
	if(in_crit == !!get_filter_index("hardcrit"))
		return
	if(in_crit)
		add_filter("hardcrit", 2, BM_FILTER_HARDCRIT)
	else
		remove_filter("hardcrit")

//called when we get cuffed/uncuffed
/mob/living/carbon/proc/update_handcuffed()
	if(handcuffed)
		drop_all_held_items()
		stop_pulling()
		if(handcuffed.restrained_alert)
			throw_alert("handcuffed", handcuffed.restrained_alert)
		else
			throw_alert("handcuffed", /atom/movable/screen/alert/restrained/handcuffed, new_master = src.handcuffed)
		if(HAS_TRAIT(src, "bondaged"))
			SEND_SIGNAL(src, COMSIG_ADD_MOOD_EVENT, QMOOD_BONDAGE, /datum/mood_event/bondage)	 //For bondage enjoyer quirk. - Gardelin0
		if(handcuffed.demoralize_criminals)
			SEND_SIGNAL(src, COMSIG_ADD_MOOD_EVENT, "handcuffed", /datum/mood_event/handcuffed)
	else
		clear_alert("handcuffed")
		SEND_SIGNAL(src, COMSIG_CLEAR_MOOD_EVENT, "handcuffed")
		SEND_SIGNAL(src, COMSIG_CLEAR_MOOD_EVENT, QMOOD_BONDAGE, /datum/mood_event/bondage)	//For bondage enjoyer quirk. - Gardelin0
	update_action_buttons_icon() //some of our action buttons might be unusable when we're handcuffed.
	update_inv_handcuffed()
	update_hud_handcuffed()

// Временная стабилизация сердца не заменяет сам орган при реанимации.
/mob/living/carbon/proc/requires_heart_for_revival()
	var/datum/species/species = dna?.species
	return !species || !!species.resolve_organ_type(ORGAN_SLOT_HEART)

/mob/living/carbon/proc/has_vital_organs(require_functional = FALSE, life_tick = FALSE)
	var/datum/species/species = dna?.species
	if(species?.resolve_consciousness_socket())
		var/datum/component/consciousness_carrier/component = get_consciousness_component()
		if(!component || (require_functional && !component.is_functional()))
			return FALSE
	var/list/vital_slots = species?.get_vital_organ_slots()
	if(!species)
		// У карбонов без вида извлечение и отказ обрабатывает сам орган.
		if(life_tick)
			return TRUE
		// Раньше генокрад мог ожить без мозга, но медицинская реанимация требовала исправный мозг.
		var/obj/item/organ/brain/brain = getorgan(/obj/item/organ/brain)
		if(!require_functional)
			return !!brain || !!mind?.has_antag_datum(/datum/antagonist/changeling)
		return !QDELETED(brain) && !brain.brain_death && !brain.brainmob?.suiciding && !(brain.organ_flags & ORGAN_FAILING)

	for(var/slot in vital_slots)
		var/obj/item/organ/organ_type = vital_slots[slot]
		var/obj/item/organ/organ = getorganslot(slot)
		// При пересадке мозг донора может принадлежать другому виду.
		if(slot == ORGAN_SLOT_BRAIN && ispath(organ_type, /obj/item/organ/brain))
			if(QDELETED(organ) && (life_tick || !require_functional) && mind?.has_antag_datum(/datum/antagonist/changeling))
				continue
			organ_type = /obj/item/organ/brain
		if(QDELETED(organ) || !istype(organ, organ_type))
			return FALSE
		if(!require_functional)
			continue
		if(organ.organ_flags & ORGAN_FAILING)
			return FALSE
		if(istype(organ, /obj/item/organ/brain))
			var/obj/item/organ/brain/brain = organ
			if(brain.brain_death || brain.brainmob?.suiciding)
				return FALSE
	return TRUE

/mob/living/carbon/proc/can_revive(ignore_timelimit = FALSE, maximum_brute_dam = MAX_REVIVE_BRUTE_DAMAGE, maximum_fire_dam = MAX_REVIVE_FIRE_DAMAGE, ignore_heart = FALSE)
	var/tlimit = DEFIB_TIME_LIMIT * 10
	var/obj/item/organ/heart = getorganslot(ORGAN_SLOT_HEART)
	if(!can_be_medically_revived() || HAS_TRAIT_NOT_FROM(src, TRAIT_HUSK, CHANGELING_DRAIN) || AmBloodsucker(src))
		return
	if(!ignore_timelimit && (world.time - timeofdeath) > tlimit)
		return
	if((getBruteLoss() >= maximum_brute_dam) || (getFireLoss() >= maximum_fire_dam))
		return
	if(!ignore_heart && requires_heart_for_revival() && (!heart || (heart.organ_flags & ORGAN_FAILING)))
		return
	if(suiciding || !has_vital_organs(require_functional = TRUE))
		return
	return TRUE

/mob/living/carbon/fully_heal(admin_revive = FALSE)
	if(reagents)
		reagents.clear_reagents()
	SEND_SIGNAL(src, COMSIG_CARBON_HEAL_ORGANS, admin_revive)
	if(QDELETED(src))
		return
	for(var/thing in diseases)
		var/datum/disease/D = thing
		if(D.severity != DISEASE_SEVERITY_POSITIVE)
			D.cure(FALSE)
	for(var/thing in all_wounds)
		var/datum/wound/W = thing
		W.remove_wound()
	if(admin_revive)
		regenerate_limbs()
		regenerate_organs()
		handcuffed = initial(handcuffed)
		for(var/obj/item/restraints/R in contents) //actually remove cuffs from inventory
			qdel(R)
		update_handcuffed()
		if(reagents)
			for(var/addi in reagents.addiction_list)
				reagents.remove_addiction(addi)
	cure_all_traumas(TRAUMA_RESILIENCE_MAGIC)
	..()
	// heal ears after healing traits, since ears check TRAIT_DEAF trait
	// when healing.
	restoreEars()

/mob/living/carbon/can_be_revived()
	if(!..())
		return FALSE
	return has_vital_organs(require_functional = !!dna?.species)

/mob/living/carbon/harvest(mob/living/user)
	if(QDELETED(src))
		return
	var/organs_amt = 0
	for(var/X in internal_organs)
		var/obj/item/organ/O = X
		if(prob(50))
			organs_amt++
			O.Remove()
			O.forceMove(drop_location())
	if(organs_amt)
		to_chat(user, "<span class='notice'>You retrieve some of [src]\'s internal organs!</span>")

/mob/living/carbon/ExtinguishMob()
	var/list/items_to_check = get_equipped_items() + held_items
	for(var/X in items_to_check)
		if(!X)
			continue
		var/obj/item/I = X
		var/datum/component/acid/acid = I.GetComponent(/datum/component/acid)
		if(acid)
			acid.level = 0
		I.extinguish() //extinguishes our clothes
	..()

/mob/living/carbon/fakefire(var/fire_icon = "Generic_mob_burning")
	var/mutable_appearance/new_fire_overlay = mutable_appearance('icons/mob/OnFire.dmi', fire_icon, -FIRE_LAYER)
	new_fire_overlay.appearance_flags = RESET_COLOR
	overlays_standing[FIRE_LAYER] = new_fire_overlay
	apply_overlay(FIRE_LAYER)

/mob/living/carbon/fakefireextinguish()
	remove_overlay(FIRE_LAYER)


/mob/living/carbon/proc/devour_mob(mob/living/carbon/C, devour_time = 130)
	if(antag_training_member_body(C))
		to_chat(src, span_warning("На полигоне нельзя проглотить тело другого участника."))
		return
	C.visible_message("<span class='danger'>[src] is attempting to devour [C]!</span>", \
					"<span class='userdanger'>[src] is attempting to devour you!</span>")
	if(!do_mob(src, C, devour_time))
		return
	if(pulling && pulling == C && grab_state >= GRAB_AGGRESSIVE && a_intent == INTENT_GRAB)
		C.visible_message("<span class='danger'>[src] devours [C]!</span>", \
						"<span class='userdanger'>[src] devours you!</span>")
		C.forceMove(src)
		add_to_stomach(C)
		log_combat(src, C, "devoured")

/**
 * Кладёт объект в stomach_contents.
 *
 * Главная задача - не пускать в список уже мёртвых: /obj/effect/decal/Initialize
 * отвечает INITIALIZE_HINT_QDEL на любой не-турф, поэтому декаль, созданная
 * внутри моба (партийная граната сработала в руках, гибспаунер внутри карбона),
 * возвращается из конструктора уже qdel-нутой. Вычищать её было некому:
 * handle_stomach() перебирал только /mob/living. Раунд 9813 - 20 конфетти
 * одним тиком, каждое с одной внешней ссылкой.
 */
/mob/living/carbon/proc/add_to_stomach(atom/movable/swallowed)
	if(QDELETED(swallowed) || (swallowed in stomach_contents))
		return
	stomach_contents += swallowed

/// Снимает объект с желудка вручную (вытащили, срыгнули, передали другому мобу).
/mob/living/carbon/proc/remove_from_stomach(atom/movable/swallowed)
	if(!swallowed)
		return
	stomach_contents -= swallowed

/// Догоняет содержимое, удалённое кем-то со стороны. Зовётся из handle_stomach(),
/// то есть только для мобов, у которых в желудке реально что-то лежит.
/mob/living/carbon/proc/prune_stomach_contents()
	for(var/atom/movable/content as anything in stomach_contents.Copy())
		if(QDELETED(content))
			stomach_contents -= content

/mob/living/carbon/proc/create_bodyparts()
	var/list/part_types = bodyparts
	bodyparts = list()
	limbs_by_id = list()
	native_limb_slots = list()
	limb_slots = native_limb_slots
	for(var/obj/item/bodypart/part_type as anything in part_types)
		var/datum/limb_slot/place = native_limb_slot(part_type)
		var/id = place.zone
		if(native_limb_slots[id])
			var/index = place.hand_index
			if(!index)
				CRASH("Для повторяющейся зоны [id] требуется явная схема конечностей.")
			while(index <= length(hand_bodyparts) && hand_bodyparts[index])
				index += 2
			id = "hand_[index]"
			place = new(part_type, index, "hand_[index % 2 ? index + 1 : index - 1]")
		native_limb_slots[id] = place
		if(place.hand_index > length(hand_bodyparts))
			hand_bodyparts.len = place.hand_index
		var/obj/item/bodypart/part = new part_type()
		part.native_limb = TRUE
		if(!index_limb(part, id))
			qdel(part)
			CRASH("Не удалось зарегистрировать [part_type] в месте [id] тела [type].")
	if(length(hand_bodyparts) > length(held_items))
		held_items.len = length(hand_bodyparts)

/mob/living/carbon/proc/create_internal_organs()
	for(var/obj/item/organ/organ as anything in internal_organs)
		if(!dna?.species && organ.slot)
			LAZYSET(native_organ_layout, organ.slot, organ.type)
		organ.Insert(src)

/mob/living/carbon/proc/update_disabled_bodyparts(silent = FALSE)
	for(var/B in bodyparts)
		var/obj/item/bodypart/BP = B
		BP.update_disabled(silent)

// В VV нужны и органы, и сами разъёмы: пустая батарейная панель тоже существует физически.
/mob/living/carbon/proc/anatomy_debug_options()
	var/list/options = list()
	var/list/anatomy = installed_anatomy()
	for(var/slot in anatomy)
		var/obj/item/device = anatomy[slot]
		if(!QDELETED(device) && !get_organ_socket(slot))
			options["[slot] — [anatomy_location(slot, device)]: [device.name]"] = device
	for(var/slot in anatomy_devices)
		var/datum/component/organ_socket/socket = get_organ_socket(slot)
		if(!QDELETED(socket))
			options["[slot] — [anatomy_location(slot)]: [socket.item ? socket.item.name : "пустой разъём"]"] = socket
	return options

/mob/living/carbon/vv_get_dropdown()
	. = ..()
	VV_DROPDOWN_OPTION("", "---------")
	VV_DROPDOWN_OPTION(VV_HK_MAKE_AI, "Make AI")
	VV_DROPDOWN_OPTION(VV_HK_MODIFY_BODYPART, "Modify bodypart")
	VV_DROPDOWN_OPTION(VV_HK_MODIFY_ORGANS, "Modify organs")
	VV_DROPDOWN_OPTION(VV_HK_ANATOMY_SOCKETS, "Анатомия и разъёмы")
	VV_DROPDOWN_OPTION(VV_HK_HALLUCINATION, "Hallucinate")
	VV_DROPDOWN_OPTION(VV_HK_MARTIAL_ART, "Give Martial Arts")
	VV_DROPDOWN_OPTION(VV_HK_GIVE_TRAUMA, "Give Brain Trauma")
	VV_DROPDOWN_OPTION(VV_HK_CURE_TRAUMA, "Cure Brain Traumas")

/mob/living/carbon/vv_do_topic(list/href_list)
	. = ..()
	if(href_list[VV_HK_ANATOMY_SOCKETS])
		if(!check_rights(NONE))
			return
		var/client/viewer = usr.client
		var/datum/admins/viewer_holder = viewer.holder
		var/list/options = anatomy_debug_options()
		var/choice = tgui_input_list(viewer, "Выберите орган или разъём. У разъёма поле item содержит установленную деталь.", "Анатомия и разъёмы", options)
		if(!choice || QDELETED(src) || !viewer_holder?.can_continue_admin_action(viewer, NONE))
			return
		var/list/current = anatomy_debug_options()
		var/datum/selected = options[choice]
		if(!QDELETED(selected) && current[choice] == selected)
			viewer.debug_variables(selected)
		return
	if(href_list[VV_HK_MODIFY_BODYPART])
		if(!check_rights(R_SPAWN))
			return
		var/edit_action = tgui_input_list(usr, "Что вы хотите сделать?", "Изменение части тела", list("add","remove", "augment"), localize = TRUE)
		if(!edit_action)
			return
		var/list/limb_list = list()
		if(edit_action == "remove" || edit_action == "augment")
			for(var/obj/item/bodypart/B in bodyparts)
				limb_list += B.body_zone
			if(edit_action == "remove")
				limb_list -= BODY_ZONE_CHEST
		else
			limb_list = list(BODY_ZONE_HEAD, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
			for(var/obj/item/bodypart/B in bodyparts)
				limb_list -= B.body_zone
		var/result = tgui_input_list(usr, "Выберите часть тела для операции.", "Изменение части тела", limb_list)
		if(result)
			var/obj/item/bodypart/BP = get_bodypart(result)
			switch(edit_action)
				if("remove")
					if(BP)
						BP.drop_limb()
					else
						to_chat(usr, "[src] doesn't have such bodypart.")
				if("add")
					if(BP)
						to_chat(usr, "[src] already has such bodypart.")
					else
						if(!regenerate_limb(result))
							to_chat(usr, "[src] cannot have such bodypart.")
				if("augment")
					if(ishuman(src))
						if(BP)
							BP.change_bodypart_status(BODYPART_ROBOTIC, TRUE, TRUE)
						else
							to_chat(usr, "[src] doesn't have such bodypart.")
					else
						to_chat(usr, "Only humans can be augmented.")
		admin_ticket_log("[key_name_admin(usr)] has modified the bodyparts of [src]")
	if(href_list[VV_HK_MAKE_AI])
		if(!check_rights(R_SPAWN))
			return
		if(tgui_alert(usr, "Подтвердить изменение типа моба?", null, list("Превратить", "Отмена")) != "Превратить")
			return
		usr?.client?.holder?.Topic("vv_override", list("makeai" = href_list[VV_HK_TARGET], "admin_token" = href_list["admin_token"]))
	if(href_list[VV_HK_MODIFY_ORGANS])
		if(!check_rights(NONE))
			return
		usr.client.manipulate_organs(src)
	if(href_list[VV_HK_MARTIAL_ART])
		if(!check_rights(NONE))
			return
		usr.client.teach_martial_art(src)
	if(href_list[VV_HK_GIVE_TRAUMA])
		if(!check_rights(NONE))
			return
		var/list/traumas = subtypesof(/datum/brain_trauma)
		var/result = tgui_input_list(usr, "Выберите травму мозга.", "Нанесение травмы", traumas)
		if(!usr)
			return
		if(QDELETED(src))
			to_chat(usr, "Mob doesn't exist anymore")
			return
		if(!result)
			return
		var/datum/brain_trauma/BT = gain_trauma(result)
		if(BT)
			log_admin("[key_name(usr)] has traumatized [key_name(src)] with [BT.name]")
			message_admins("<span class='notice'>[key_name_admin(usr)] has traumatized [key_name_admin(src)] with [BT.name].</span>")
	if(href_list[VV_HK_CURE_TRAUMA])
		if(!check_rights(NONE))
			return
		cure_all_traumas(TRAUMA_RESILIENCE_ABSOLUTE)
		log_admin("[key_name(usr)] has cured all traumas from [key_name(src)].")
		message_admins("<span class='notice'>[key_name_admin(usr)] has cured all traumas from [key_name_admin(src)].</span>")
	if(href_list[VV_HK_HALLUCINATION])
		if(!check_rights(NONE))
			return
		var/list/hallucinations = subtypesof(/datum/hallucination)
		var/result = tgui_input_list(usr, "Выберите галлюцинацию.", "Вызвать галлюцинацию", hallucinations)
		if(!usr)
			return
		if(QDELETED(src))
			to_chat(usr, "Mob doesn't exist anymore")
			return
		if(result)
			new result(src, TRUE)

/mob/living/carbon/can_resist()
	return bodyparts.len > 2 && ..()

/mob/living/carbon/proc/hypnosis_vulnerable()//unused atm, but added in case
	if(HAS_TRAIT(src, TRAIT_MINDSHIELD))
		return FALSE
	if(hallucinating())
		return TRUE
	if(IsSleeping())
		return TRUE
	if(HAS_TRAIT(src, TRAIT_DUMB))
		return TRUE
	var/datum/component/mood/mood = src.GetComponent(/datum/component/mood)
	if(mood)
		if(mood.sanity < SANITY_UNSTABLE)
			return TRUE

/mob/living/carbon/can_see_reagents()
	. = ..()
	if(.) //No need to run through all of this if it's already true.
		return
	if(isclothing(head))
		var/obj/item/clothing/H = head
		if(H.clothing_flags & SCAN_REAGENTS)
			return TRUE
	if(isclothing(wear_mask) && (wear_mask.clothing_flags & SCAN_REAGENTS))
		return TRUE
	// BLUEMOON ADDITION AHEAD making use of trait system
	else if (HAS_TRAIT(src.mind, TRAIT_REAGENT_EXPERT))
		return TRUE
	// BLUEMOON ADDITION END

/mob/living/carbon/can_hold_items()
	return TRUE

/mob/living/carbon/set_gender(ngender = NEUTER, silent = FALSE, update_icon = TRUE, forced = FALSE)
	var/bender = gender != ngender
	. = ..()
	if(!.)
		return
	if(dna && bender)
		if(ngender == MALE || ngender == FEMALE)
			dna.features["body_model"] = ngender
			if(!silent)
				var/adj = ngender == MALE ? "masculine" : "feminine"
				visible_message("<span class='boldnotice'>[src] suddenly looks more [adj]!</span>", "<span class='boldwarning'>You suddenly feel more [adj]!</span>")
		else if(ngender == NEUTER)
			dna.features["body_model"] = MALE
	if(update_icon)
		update_body()

/mob/living/carbon/check_obscured_slots()
	if(head)
		if(head.flags_inv & HIDEMASK)
			LAZYOR(., ITEM_SLOT_MASK)
		if(head.flags_inv & HIDEEYES)
			LAZYOR(., ITEM_SLOT_EYES)
		if(head.flags_inv & HIDEEARS)
			LAZYOR(., ITEM_SLOT_EARS_LEFT)
			LAZYOR(., ITEM_SLOT_EARS_RIGHT)

	if(wear_mask)
		if(wear_mask.flags_inv & HIDEEYES)
			LAZYOR(., ITEM_SLOT_EYES)

// if any of our bodyparts are bleeding
/mob/living/carbon/proc/is_bleeding()
	for(var/i in bodyparts)
		var/obj/item/bodypart/BP = i
		if(BP.get_bleed_rate())
			return TRUE

// get our total bleedrate
/mob/living/carbon/proc/get_total_bleed_rate()
	var/total_bleed_rate = 0
	for(var/i in bodyparts)
		var/obj/item/bodypart/BP = i
		total_bleed_rate += BP.get_bleed_rate()

	return total_bleed_rate

/**
  * generate_fake_scars()- for when you want to scar someone, but you don't want to hurt them first. These scars don't count for temporal scarring (hence, fake)
  *
  * If you want a specific wound scar, pass that wound type as the second arg, otherwise you can pass a list like WOUND_LIST_SLASH to generate a random cut scar.
  *
  * Arguments:
  * * num_scars- A number for how many scars you want to add
  * * forced_type- Which wound or category of wounds you want to choose from, WOUND_LIST_BLUNT, WOUND_LIST_SLASH, or WOUND_LIST_BURN (or some combination). If passed a list, picks randomly from the listed wounds. Defaults to all 3 types
  */
/mob/living/carbon/proc/generate_fake_scars(num_scars, forced_type)
	for(var/i in 1 to num_scars)
		var/datum/scar/scaries = new
		var/obj/item/bodypart/scar_part = pick(bodyparts)

		var/wound_type
		if(forced_type)
			if(islist(forced_type))
				wound_type = pick(forced_type)
			else
				wound_type = forced_type
		else
			wound_type = pick(GLOB.global_all_wound_types)

		var/datum/wound/phantom_wound = new wound_type
		scaries.generate(scar_part, phantom_wound)
		scaries.fake = TRUE
		QDEL_NULL(phantom_wound)

/**
  * get_biological_state is a helper used to see what kind of wounds we roll for. By default we just assume carbons (read:monkeys) are flesh and bone, but humans rely on their species datums
  *
  * go look at the species def for more info [/datum/species/proc/get_biological_state]
  */
/mob/living/carbon/proc/get_biological_state()
	return BIO_FLESH_BONE

/mob/living/carbon/altattackby(obj/item/W, mob/living/carbon/user, params)
	if(user.incapacitated() || !user.Adjacent(src))
		return FALSE
	if(W && user.a_intent == INTENT_HELP && W.can_give())
		user.give(src)
		return TRUE

/mob/living/carbon/verb/give_verb()
	set src in oview(1)
	set category = "IC"
	set name = "Give"

	if(usr.incapacitated() || !usr.Adjacent(src))
		return

	if(!usr.get_active_held_item()) // Let me know if this has any problems -Yota
		return
	var/obj/item/I = usr.get_active_held_item()
	var/mob/living/carbon/C = usr
	if(I.can_give())
		C.give(src)

/mob/living/carbon/proc/functional_blood()
	return blood_volume + integrating_blood

/mob/living/carbon/has_pain(obj/item/bodypart/limb)
	. = ..()
	if(. == PAIN_NO)
		return .
	if(limb && limb.is_robotic_limb())
		return PAIN_NO
	if(. > PAIN_MEDIUM && drunkenness > 20)
		return PAIN_MEDIUM
