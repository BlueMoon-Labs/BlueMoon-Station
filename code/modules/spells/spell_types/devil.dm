/obj/effect/proc_holder/spell/targeted/conjure_item/summon_pitchfork
	name = "Summon Pitchfork"
	desc = "Излюбленное оружие дьявола. Призывает или убирает ваши вилы."
	invocation_type = "none"
	include_user = 1
	range = -1
	clothes_req = NONE
	item_type = /obj/item/pitchfork/demonic

	school = "conjuration"
	charge_max = 150
	cooldown_min = 10
	action_icon = 'icons/mob/actions/actions_minor_antag.dmi'
	action_icon_state = "pitchfork"
	action_background_icon_state = "bg_demon"

/obj/effect/proc_holder/spell/targeted/conjure_item/summon_pitchfork/greater
	item_type = /obj/item/pitchfork/demonic/greater

/obj/effect/proc_holder/spell/targeted/conjure_item/summon_pitchfork/ascended
	item_type = /obj/item/pitchfork/demonic/ascended

/obj/effect/proc_holder/spell/targeted/conjure_item/violin
	item_type = /obj/item/instrument/violin/golden
	desc = "Любимый музыкальный инструмент дьявола.  Призывает или убирает вашу золотую скрипку."
	invocation_type = "whisper"
	invocation = "I aint have this much fun since Georgia."
	action_icon_state = "golden_violin"
	name = "Summon golden violin"
	action_icon = 'icons/mob/actions/actions_minor_antag.dmi'
	action_background_icon_state = "bg_demon"

/obj/effect/proc_holder/spell/targeted/conjure_item/summon_contract_holder
	name = "Summon Contract Holder"
	desc = "Призовите или уберите адское вместилище для своих инфернальных контрактов. Держит улики в порядке."
	item_type = /obj/item/storage/box/contract_infernal
	action_icon = 'icons/mob/actions/actions_cult.dmi'
	action_icon_state = "artificer"
	action_background_icon_state = "bg_demon"

/obj/effect/proc_holder/spell/targeted/summon_contract
	name = "Summon infernal contract"
	desc = "Не составляйте контракт вручную — просто создайте его магией."
	invocation_type = "whisper"
	invocation = "Just sign on the dotted line."
	include_user = 0
	range = 5
	clothes_req = NONE

	school = "conjuration"
	charge_max = 150
	cooldown_min = 10
	action_icon_state = "spell_default"
	action_background_icon_state = "bg_demon"

/obj/effect/proc_holder/spell/targeted/summon_contract/cast(list/targets, mob/user = usr)
	for(var/mob/living/carbon/C in targets)
		if(C.mind && user.mind)
			if(C.stat == DEAD)
				if(user.dropItemToGround(user.get_active_held_item()))
					var/obj/item/paper/contract/infernal/revive/contract = new(user.loc, C.mind, user.mind)
					user.put_in_hands(contract)
			else
				var/obj/item/paper/contract/infernal/contract  // = new(user.loc, C.mind, contractType, user.mind)
				var/contractTypeName = tgui_input_list(user, "Выберите тип контракта.", "Контракт", list("Power", "Wealth", "Prestige", "Magic", "Knowledge", "Friendship"), localize = TRUE)
				if(isnull(contractTypeName))
					continue
				switch(contractTypeName)
					if("Power")
						contract = new /obj/item/paper/contract/infernal/power(C.loc, C.mind, user.mind)
					if("Wealth")
						contract = new /obj/item/paper/contract/infernal/wealth(C.loc, C.mind, user.mind)
					if("Prestige")
						contract = new /obj/item/paper/contract/infernal/prestige(C.loc, C.mind, user.mind)
					if("Magic")
						contract = new /obj/item/paper/contract/infernal/magic(C.loc, C.mind, user.mind)
					if("Knowledge")
						contract = new /obj/item/paper/contract/infernal/knowledge(C.loc, C.mind, user.mind)
					if("Friendship")
						contract = new /obj/item/paper/contract/infernal/friend(C.loc, C.mind, user.mind)
				C.put_in_hands(contract)
		else
			to_chat(user, "<span class='notice'>[C] seems to not be sentient.  You cannot summon a contract for [C.ru_na()].</span>")


/obj/effect/proc_holder/spell/targeted/recall_contract
	name = "Recall Contract"
	desc = "Верните неподписанный контракт в пустоту или призовите в руку уже созданный. Избавляет от бумажного мусора после отказов."
	invocation_type = "whisper"
	invocation = "Return to me..."
	include_user = 1
	range = -1
	clothes_req = NONE

	school = "conjuration"
	charge_max = 50
	cooldown_min = 5
	action_icon = 'icons/mob/actions/actions_genetic.dmi'
	action_icon_state = "default"
	action_background_icon_state = "bg_demon"

/obj/effect/proc_holder/spell/targeted/recall_contract/cast(list/targets, mob/user = usr)
	if(!user.mind)
		return
	var/obj/item/held = user.get_active_held_item()
	// If holding unsigned contract - return it to void
	if(istype(held, /obj/item/paper/contract/infernal))
		var/obj/item/paper/contract/infernal/contract = held
		if(!contract.signed && contract.owner == user.mind)
			user.dropItemToGround(contract)
			qdel(contract)
			to_chat(user, "<span class='notice'>The unsigned contract dissolves into hellfire.</span>")
			return
	// Else - find nearest unsigned contract and summon to hand
	var/obj/item/paper/contract/infernal/best_contract
	var/best_dist = INFINITY
	for(var/obj/item/paper/contract/infernal/C in range(30, user))
		if(C.signed || C.owner != user.mind)
			continue
		var/dist = get_dist(user, C)
		if(dist < best_dist)
			best_dist = dist
			best_contract = C
	if(best_contract)
		if(user.put_in_hands(best_contract))
			to_chat(user, "<span class='notice'>The contract materializes in your grasp.</span>")
		else
			best_contract.forceMove(get_turf(user))
			to_chat(user, "<span class='notice'>The contract appears at your feet.</span>")
	else
		to_chat(user, "<span class='notice'>You have no unsigned contracts to recall.</span>")


/obj/effect/proc_holder/spell/aimed/fireball/hellish
	name = "Hellfire"
	desc = "Это заклинание запускает в цель адский огонь."

	school = "evocation"
	charge_max = 80
	clothes_req = NONE
	invocation = "Your very soul will catch fire!"
	invocation_type = "shout"
	range = 2

	projectile_type = /obj/item/projectile/magic/aoe/fireball/infernal

	action_background_icon_state = "bg_demon"

/obj/effect/proc_holder/spell/targeted/infernal_jaunt
	name = "Infernal Jaunt"
	desc = "Используйте адский огонь, чтобы покинуть материальный мир."
	charge_max = 200
	clothes_req = NONE
	selection_type = "range"
	range = -1
	cooldown_min = 0
	overlay = null
	include_user = 1
	action_icon_state = "jaunt"
	action_background_icon_state = "bg_demon"
	phase_allowed = 1

/obj/effect/proc_holder/spell/targeted/infernal_jaunt/cast(list/targets, mob/living/user = usr)
	if(istype(user))
		if(istype(user.loc, /obj/effect/dummy/phased_mob/slaughter/))
			if(valid_location(user))
				to_chat(user, "<span class='warning'>You are now phasing in.</span>")
				if(do_mob(user,user,150))
					if(valid_location(user))
						user.infernalphasein()
					else
						to_chat(user, "<span class='warning'>You are no longer near a potential signer.</span>")

			else
				to_chat(user, "<span class='warning'>You can only re-appear near a potential signer.</span>")
				revert_cast()
				return ..()
		else
			user.mob_transforming = TRUE
			user.fakefire()
			to_chat(src, "<span class='warning'>You begin to phase back into sinful flames.</span>")
			if(do_mob(user,user,150))
				user.infernalphaseout()
			else
				to_chat(user, "<span class='warning'>You must remain still while exiting.</span>")
				user.mob_transforming = FALSE
				user.fakefireextinguish()
		start_recharge()
		return
	revert_cast()

/obj/effect/proc_holder/spell/targeted/infernal_jaunt/proc/valid_location(mob/living/user = usr)
	if(istype(get_area(user), /area/shuttle/)) // Can always phase in in a shuttle.
		return TRUE
	else
		for(var/mob/living/C in orange(2, get_turf(user))) //Can also phase in when nearby a potential buyer.
			if (C.owns_soul())
				return TRUE
	return FALSE

/mob/living/proc/infernalphaseout()
	dust_animation()
	spawn_dust()
	visible_message("<span class='warning'>[src] disappears in a flashfire!</span>")
	playsound(get_turf(src), 'sound/magic/enter_blood.ogg', 100, 1, -1)
	var/obj/effect/dummy/phased_mob/slaughter/holder = new /obj/effect/dummy/phased_mob/slaughter(loc)
	ExtinguishMob()
	forceMove(holder)
	holder = holder
	mob_transforming = 0
	fakefireextinguish()

/mob/living/proc/infernalphasein()
	if(mob_transforming)
		to_chat(src, "<span class='warning'>You're too busy to jaunt in.</span>")
		return FALSE
	fakefire()
	forceMove(drop_location())
	client.set_eye(src)
	visible_message("<span class='warning'><B>[src] appears in a fiery blaze!</B></span>")
	playsound(get_turf(src), 'sound/magic/exit_blood.ogg', 100, 1, -1)
	addtimer(CALLBACK(src, PROC_REF(fakefireextinguish)), 15, TIMER_UNIQUE)

/obj/effect/proc_holder/spell/targeted/sintouch
	name = "Sin Touch"
	desc = "Тонко побуждайте кого-то грешить."
	charge_max = 1800
	clothes_req = NONE
	selection_type = "range"
	range = 2
	cooldown_min = 0
	overlay = null
	include_user = 0
	action_icon = 'icons/mob/actions/actions_cult.dmi'
	action_icon_state = "sintouch"
	action_background_icon_state = "bg_demon"
	phase_allowed = 0
	random_target = 1
	random_target_priority = TARGET_RANDOM
	max_targets = 3
	invocation = "TASTE SIN AND INDULGE!!"
	invocation_type = "shout"

/obj/effect/proc_holder/spell/targeted/sintouch/ascended
	name = "Greater sin touch"
	charge_max = 100
	range = 7
	max_targets = 10

/obj/effect/proc_holder/spell/targeted/sintouch/cast(list/targets, mob/living/user = usr)
	for(var/mob/living/carbon/human/H in targets)
		if(!H.mind)
			continue
		if(H.mind.has_antag_datum(/datum/antagonist/sintouched))
			continue
		if(H.anti_magic_check(FALSE, TRUE))
			continue
		H.mind.add_antag_datum(/datum/antagonist/sintouched)
		H.DefaultCombatKnockdown(400)


/obj/effect/proc_holder/spell/targeted/summon_dancefloor
	name = "Summon Dancefloor"
	desc = "Когда Дьяволу действительно нужен фанк."
	include_user = 1
	range = -1
	clothes_req = NONE

	school = "conjuration"
	charge_max = 10
	cooldown_min = 50 //5 seconds, so the smoke can't be spammed
	action_icon = 'icons/mob/actions/actions_minor_antag.dmi'
	action_icon_state = "funk"
	action_background_icon_state = "bg_demon"

	var/list/dancefloor_turfs
	var/list/dancefloor_turfs_types
	var/dancefloor_exists = FALSE
	var/datum/effect_system/smoke_spread/transparent/dancefloor_devil/smoke


/obj/effect/proc_holder/spell/targeted/summon_dancefloor/cast(list/targets, mob/user = usr)
	LAZYINITLIST(dancefloor_turfs)
	LAZYINITLIST(dancefloor_turfs_types)

	if(!smoke)
		smoke = new()
	smoke.set_up(0, get_turf(user))
	smoke.start()

	if(dancefloor_exists)
		dancefloor_exists = FALSE
		for(var/i in 1 to dancefloor_turfs.len)
			var/turf/T = dancefloor_turfs[i]
			T.ChangeTurf(dancefloor_turfs_types[i], flags = CHANGETURF_INHERIT_AIR)
	else
		var/list/funky_turfs = RANGE_TURFS(1, user)
		for(var/turf/closed/solid in funky_turfs)
			to_chat(user, "<span class='warning'>You're too close to a wall.</span>")
			return
		dancefloor_exists = TRUE
		var/i = 1
		dancefloor_turfs.len = funky_turfs.len
		dancefloor_turfs_types.len = funky_turfs.len
		for(var/t in funky_turfs)
			var/turf/T = t
			dancefloor_turfs[i] = T
			dancefloor_turfs_types[i] = T.type
			T.ChangeTurf((i % 2 == 0) ? /turf/open/floor/light/colour_cycle/dancefloor_a : /turf/open/floor/light/colour_cycle/dancefloor_b, flags = CHANGETURF_INHERIT_AIR)
			i++

/datum/effect_system/smoke_spread/transparent/dancefloor_devil
	effect_type = /obj/effect/particle_effect/smoke/transparent/dancefloor_devil

/obj/effect/particle_effect/smoke/transparent/dancefloor_devil
	lifetime = 2
