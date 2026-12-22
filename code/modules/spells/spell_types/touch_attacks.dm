/obj/effect/proc_holder/spell/targeted/touch
	var/hand_path = /obj/item/melee/touch_attack
	var/obj/item/melee/touch_attack/attached_hand = null
	var/drawmessage = "You channel the power of the spell to your hand."
	var/dropmessage = "You draw the power out of your hand."
	invocation_type = "none" //you scream on connecting, not summoning
	include_user = 1
	range = -1


/obj/effect/proc_holder/spell/targeted/touch/Destroy()
	remove_hand()
	if(action?.owner)
		var/mob/guy_who_needs_to_know = action.owner
		to_chat(guy_who_needs_to_know, span_notice("The power of the spell dissipates from your hand."))
	return ..()

/obj/effect/proc_holder/spell/targeted/touch/proc/remove_hand(recharge = FALSE)
	if(QDELETED(attached_hand))
		attached_hand = null
	else
		QDEL_NULL(attached_hand)
	if(recharge)
		charge_counter = charge_max

/obj/effect/proc_holder/spell/targeted/touch/proc/on_hand_destroy(obj/item/melee/touch_attack/hand)
	if(hand != attached_hand)
		CRASH("Incorrect touch spell hand.")
	//Start recharging.
	attached_hand = null
	start_recharge() //будит SSfastprocess: рука выставляется с charge_counter = 0
	action.UpdateButtons()

/obj/effect/proc_holder/spell/targeted/touch/proc/cancel_cast(mob/user)
	if(attached_hand)
		remove_hand(TRUE)
		action?.UpdateButtons()
		if(!ismob(user))
			user = action?.owner
		if(!QDELETED(user))
			var/cancel_message = IS_HERETIC(user) ? "[name]: подготовка отменена." : dropmessage
			to_chat(user, span_notice(cancel_message))
		return TRUE

/obj/effect/proc_holder/spell/targeted/touch/cast(list/targets,mob/user = usr)
	if(cancel_cast(user))
		return

	for(var/mob/living/carbon/C in targets)
		if(!attached_hand)
			if(ChargeHand(C))
				recharging = FALSE
				return

/obj/effect/proc_holder/spell/targeted/touch/charge_check(mob/user,silent = FALSE)
	if(!QDELETED(attached_hand)) //Charge doesn't matter when putting the hand away.
		return TRUE
	else
		return ..()

/obj/effect/proc_holder/spell/targeted/touch/proc/ChargeHand(mob/living/carbon/user)
	user.prepare_ability(src)
	attached_hand = new hand_path(src)
	attached_hand.attached_spell = src
	if(!user.put_in_hands(attached_hand))
		remove_hand(TRUE)
		to_chat(user, "<span class='warning'>Your hands are full!</span>")
		return FALSE
	if(IS_HERETIC(user))
		user.balloon_alert(user, name)
		to_chat(user, span_notice("[name]: коснитесь цели активной рукой. Чтобы рассеять способность, нажмите «Выбросить» или активируйте предмет в руке. Выбор другой прицельной или контактной способности заменит эту."))
	else
		to_chat(user, "<span class='notice'>[drawmessage]</span>")
	return TRUE


/obj/effect/proc_holder/spell/targeted/touch/disintegrate
	name = "Disintegrate"
	desc = "Это заклинание заряжает вашу руку отвратительной энергией, которую можно использовать для жестокого взрыва жертв."
	hand_path = /obj/item/melee/touch_attack/disintegrate

	school = "evocation"
	charge_max = 600
	cooldown_min = 200 //100 deciseconds reduction per rank

	action_icon_state = "gib"

/obj/effect/proc_holder/spell/targeted/touch/alive_bones
	name = "Alive bones"
	desc = "Это заклинание заряжает вашу руку некромантской энергией, которая вырывает скелет из тела жертвы и оживляет ее. \
			Жертва осталась без конечностей и костей. Заклинание останавливает разложение трупов."
	hand_path = /obj/item/melee/touch_attack/alive_bones

	school = "necromancy"
	charge_max = 600
	cooldown_min = 200 //100 deciseconds reduction per rank

	action_icon_state = "zap"

/obj/effect/proc_holder/spell/targeted/touch/flesh_to_stone
	name = "Flesh to Stone"
	desc = "Это заклинание заряжает вашу руку силой превращать жертв в инертные статуи на длительный период времени."
	hand_path = /obj/item/melee/touch_attack/fleshtostone

	school = "transmutation"
	charge_max = 600
	cooldown_min = 200 //100 deciseconds reduction per rank

	action_icon_state = "statue"
	sound = 'sound/magic/fleshtostone.ogg'

/obj/effect/proc_holder/spell/targeted/touch/nuclear_fist
	name = "Nuclear Fist"
	desc = "Это заклинание передает грубую мужественность, позволяя вам бить своих врагов по всей галактике, заставляя их сильно взорваться, если они заденут любое другое живое существо в полете. Не работает в положении лежа."
	hand_path = /obj/item/melee/touch_attack/nuclearfist

	school = "evocation"
	charge_max = 100
	clothes_req = NONE
	cooldown_min = 20

	action_icon_state = "nuclearfist"
