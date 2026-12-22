/*
DOG BORG EQUIPMENT HERE
SLEEPER CODE IS IN game/objects/items/devices/dogborg_sleeper.dm !
*/

/obj/item/dogborg/jaws
	name = "Dogborg jaws"
	desc = "Челюсти ошибок отладки, о боже."
	icon = 'modular_sand/icons/mob/dogborg.dmi'
	flags_1 = CONDUCT_1
	force = 1
	throwforce = 0
	w_class = 3
	hitsound = 'sound/weapons/bite.ogg'
	sharpness = SHARP_EDGED

/obj/item/dogborg/jaws/big
	name = "combat jaws"
	desc = "Челюсти закона. Очень острый."
	icon_state = "jaws_2"
	force = 10 //Lowered to match secborg. No reason it should be more than a secborg's baton.
	attack_verb = list("chomped", "bit", "ripped", "mauled", "enforced")

/obj/item/dogborg/jaws/small
	name = "puppy jaws"
	desc = "Прорезиненные зубы предназначены для защиты от случайных повреждений. Однако достаточно острый для специализированных задач."
	icon_state = "jaws_2"
	force = 6
	attack_verb = list("nibbled", "bit", "gnawed", "chomped", "nommed")
	var/status = 0

/obj/item/dogborg/jaws/attack(atom/A, mob/living/silicon/robot/user)
	..()
	user.do_attack_animation(A, ATTACK_EFFECT_BITE)

/obj/item/dogborg/jaws/small/attack_self(mob/user)
	var/mob/living/silicon/robot/R = user
	if(R.cell && R.cell.charge > 100)
		if(R.emagged && status == 0)
			name = "combat jaws"
			icon_state = "jaws"
			desc = "Челюсти закона."
			force = 12
			attack_verb = list("chomped", "bit", "ripped", "mauled", "enforced")
			status = 1
			to_chat(user, "<span class='notice'>Your jaws are now [status ? "Combat" : "Pup'd"].</span>")
		else
			name = "puppy jaws"
			icon_state = "smalljaws"
			desc = "Челюсти маленькой собаки."
			force = 5
			attack_verb = list("nibbled", "bit", "gnawed", "chomped", "nommed")
			status = 0
			if(R.emagged)
				to_chat(user, "<span class='notice'>Your jaws are now [status ? "Combat" : "Pup'd"].</span>")
	update_icon()

//Boop

/obj/item/analyzer/nose
	name = "boop module"
	icon = 'modular_sand/icons/mob/dogborg.dmi'
	icon_state = "nose"
	desc = "Модуль БООП"
	flags_1 = CONDUCT_1
	force = 0
	throwforce = 0
	attack_verb = list("nuzzles", "pushes", "boops")
	w_class = 1

/obj/item/analyzer/nose/attack_self(mob/user)
	user.visible_message("[user] sniffs around the air.", "<span class='warning'>You sniff the air for gas traces.</span>")

	var/turf/location = user.loc
	if(!istype(location))
		return

	var/datum/gas_mixture/environment = location.return_air()

	var/pressure = environment.return_pressure()
	var/total_moles = environment.total_moles()

	to_chat(user, "<span class='info'><B>Results:</B></span>")
	if(abs(pressure - ONE_ATMOSPHERE) < 10)
		to_chat(user, "<span class='info'>Pressure: [round(pressure,0.1)] kPa</span>")
	else
		to_chat(user, "<span class='alert'>Pressure: [round(pressure,0.1)] kPa</span>")
	if(total_moles)
		var/list/env_gases = environment.get_gases()

		var/o2_concentration = env_gases[/datum/gas/oxygen]/total_moles
		var/n2_concentration = env_gases[/datum/gas/nitrogen]/total_moles
		var/co2_concentration = env_gases[/datum/gas/carbon_dioxide]/total_moles
		var/plasma_concentration = env_gases[/datum/gas/plasma]/total_moles

		if(abs(n2_concentration - N2STANDARD) < 20)
			to_chat(user, "<span class='info'>Nitrogen: [round(n2_concentration*100, 0.01)] %</span>")
		else
			to_chat(user, "<span class='alert'>Nitrogen: [round(n2_concentration*100, 0.01)] %</span>")

		if(abs(o2_concentration - O2STANDARD) < 2)
			to_chat(user, "<span class='info'>Oxygen: [round(o2_concentration*100, 0.01)] %</span>")
		else
			to_chat(user, "<span class='alert'>Oxygen: [round(o2_concentration*100, 0.01)] %</span>")

		if(co2_concentration > 0.01)
			to_chat(user, "<span class='alert'>CO2: [round(co2_concentration*100, 0.01)] %</span>")
		else
			to_chat(user, "<span class='info'>CO2: [round(co2_concentration*100, 0.01)] %</span>")

		if(plasma_concentration > 0.005)
			to_chat(user, "<span class='alert'>Plasma: [round(plasma_concentration*100, 0.01)] %</span>")
		else
			to_chat(user, "<span class='info'>Plasma: [round(plasma_concentration*100, 0.01)] %</span>")


		for(var/id in env_gases)
			if(id in GLOB.hardcoded_gases)
				continue
			var/gas_concentration = env_gases[id]/total_moles
			to_chat(user, "<span class='alert'>[GLOB.gas_data.names[id]]: [round(gas_concentration*100, 0.01)] %</span>")
		to_chat(user, "<span class='info'>Temperature: [round(environment.return_temperature()-T0C)] &deg;C</span>")

/obj/item/analyzer/nose/afterattack(atom/target, mob/user, proximity)
	. = ..()
	if(!proximity)
		return
	do_attack_animation(target, null, src)
	user.visible_message("<span class='notice'>[user] [pick(attack_verb)] \the [target.name] with their nose!</span>")

//Delivery
/obj/item/storage/bag/borgdelivery
	name = "fetching storage"
	desc = "Принеси вещь!"
	icon = 'modular_sand/icons/mob/dogborg.dmi'
	icon_state = "dbag"
	w_class = WEIGHT_CLASS_BULKY

/obj/item/storage/bag/borgdelivery/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_w_class = WEIGHT_CLASS_BULKY
	STR.max_combined_w_class = 5
	STR.max_items = 1
	STR.cant_hold = typecacheof(list(/obj/item/disk/nuclear, /obj/item/radio/intercom))

//Tongue stuff
/obj/item/soap/synthtongue
	name = "synthetic tongue"
	desc = "Полезно для того, чтобы слизать грязь с пола перед тем, как ласково облизать лица членов экипажа."
	icon = 'modular_sand/icons/mob/dogborg.dmi'
	icon_state = "synthtongue"
	hitsound = 'sound/effects/attackblob.ogg'
	cleanspeed = 80
	var/overcharge = FALSE

/obj/item/soap/synthtongue/scrubpup
	cleanspeed = 25 //slightly faster than a mop.

/obj/item/soap/synthtongue/attack_self(mob/living/silicon/robot/user)
	if(!istype(user))
		return

	if(user.cell && user.cell.charge > 100) // если резко пропадёт емаг, то при следующем использовании переключится в обычный режим
		if(!overcharge && user.emagged)
			overcharge = TRUE
			name = "energized tongue"
			desc = "Ваш язык заряжен энергией для опасно максимальной эффективности."
			icon_state = "syndietongue"
			cleanspeed = 10 //(nerf'd)tator soap stat
		else
			overcharge = FALSE
			name = "synthetic tongue"
			desc = "Полезно для того, чтобы слизать грязь с пола перед тем, как ласково облизать лица членов экипажа."
			icon_state = "synthtongue"
			cleanspeed = initial(cleanspeed)
		if(user.emagged)
			to_chat(user, span_notice("Ваш язык теперь [overcharge ? "заряжен" : "обычный"]."))
	update_icon()

/obj/item/soap/synthtongue/afterattack(atom/target, mob/living/silicon/robot/user, proximity)
	if(!proximity || !check_allowed_items(target))
		return
	if(user.client && (target in user.client.screen))
		to_chat(user, "<span class='warning'>You need to take that [target.name] off before cleaning it!</span>")
	else if(is_cleanable(target))
		user.visible_message("[user] begins to lick off \the [target.name].", "<span class='warning'>You begin to lick off \the [target.name]...</span>")
		if(do_after(user, src.cleanspeed, target = target))
			if(!in_range(src, target)) //Proximity is probably old news by now, do a new check.
				return //If they moved away, you can't eat them.
			to_chat(user, "<span class='notice'>You finish licking off \the [target.name].</span>")
			qdel(target)
			user.cell.give(50)
	else if(isobj(target)) //hoo boy. danger zone man
		if(istype(target,/obj/item/trash))
			user.visible_message("[user] nibbles away at \the [target.name].", "<span class='warning'>You begin to nibble away at \the [target.name]...</span>")
			if(!do_after(user, src.cleanspeed, target = target))
				return //If they moved away, you can't eat them.
			to_chat(user, "<span class='notice'>You finish off \the [target.name].</span>")
			qdel(target)
			user.cell.give(250)
			return
		if(istype(target,/obj/item/stock_parts/cell))
			user.visible_message("[user] begins cramming \the [target.name] down its throat.", "<span class='warning'>You begin cramming \the [target.name] down your throat...</span>")
			if(!do_after(user, 50, target = target))
				return //If they moved away, you can't eat them.
			to_chat(user, "<span class='notice'>You finish off \the [target.name].</span>")
			var/obj/item/stock_parts/cell/C = target
			user.cell.charge = user.cell.charge + (C.charge / 3) //Instant full cell upgrades op idgaf
			qdel(target)
			return
		var/obj/item/I = target //HAHA FUCK IT, NOT LIKE WE ALREADY HAVE A SHITTON OF WAYS TO REMOVE SHIT
		if(!I.anchored && user.emagged)
			user.visible_message("[user] begins chewing up \the [target.name]. Looks like it's trying to loophole around its diet restriction!", "<span class='warning'>You begin chewing up \the [target.name]...</span>")
			if(!do_after(user, 100, target = I)) //Nerf dat time yo
				return //If they moved away, you can't eat them.
			visible_message("<span class='warning'>[user] chews up \the [target.name] and cleans off the debris!</span>")
			to_chat(user, "<span class='notice'>You finish off \the [target.name].</span>")
			qdel(I)
			user.cell.give(500)
			return
		user.visible_message("[user] begins to lick \the [target.name] clean...", "<span class='notice'>You begin to lick \the [target.name] clean...</span>")
	else if(ishuman(target))
		var/mob/living/L = target
		if(overcharge)
			L.Stun(4) // normal stunbaton is force 7 gimme a break good sir!
			L.Knockdown(80)
			L.apply_effect(EFFECT_STUTTER, 4)
			L.visible_message("<span class='danger'>[user] has shocked [L] with its tongue!</span>", \
								"<span class='userdanger'>[user] has shocked you with its tongue!</span>")
			playsound(loc, 'sound/weapons/Egloves.ogg', 50, 1, -1)
			user.cell.use(666)
			log_combat(user, L, "tongue stunned")
			return

		if(!clean_human(target, user, TRUE))
			return

		user.show_message(span_notice("На вкус [L.name] можно описать как [L.get_taste_message()]."))
		if(L.fire_stacks > 0)
			L.adjust_fire_stacks(-10)

	else if(istype(target, /obj/structure/window))
		user.visible_message("[user] begins to lick \the [target.name] clean...", "<span class='notice'>You begin to lick \the [target.name] clean...</span>")
		if(do_after(user, src.cleanspeed, target = target))
			to_chat(user, "<span class='notice'>You clean \the [target.name].</span>")
			target.remove_atom_colour(WASHABLE_COLOUR_PRIORITY)
			target.set_opacity(initial(target.opacity))
	else
		user.visible_message("[user] begins to lick \the [target.name] clean...", "<span class='notice'>You begin to lick \the [target.name] clean...</span>")
		if(do_after(user, src.cleanspeed, target = target))
			to_chat(user, "<span class='notice'>You clean \the [target.name].</span>")
			var/obj/effect/decal/cleanable/C = locate() in target
			qdel(C)
			target.remove_atom_colour(WASHABLE_COLOUR_PRIORITY)
			SEND_SIGNAL(target, COMSIG_COMPONENT_CLEAN_ACT, CLEAN_MEDIUM)
			target.wash_cream()
			target.wash_cum()
	return

//Dogfood

/obj/item/trash/rkibble
	name = "robo kibble"
	desc = "Новинка, состоящая из различных побочных продуктов производителей мехов. Насмешливо скормите это второй собаке, чтобы она перезарядилась."
	icon = 'modular_sand/icons/mob/dogborg.dmi'
	icon_state= "kibble"

//Defibs

/obj/item/shockpaddles/cyborg/hound
	name = "Paws of Life"
	desc = "Специальные ударные лапы MediHound."
	icon = 'modular_sand/icons/mob/dogborg.dmi'
	icon_state = "defibpaddles0"
	item_state = "defibpaddles0"

/obj/item/shockpaddles/cyborg/hound/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed)

// Pounce stuff for K-9

/obj/item/dogborg/pounce
	name = "pounce"
	icon = 'modular_sand/icons/mob/dogborg.dmi'
	icon_state = "pounce"
	desc = "Прыгните на цель, чтобы на мгновение оглушить ее."
	force = 0
	throwforce = 0

/obj/item/dogborg/pounce/New()
	..()
	item_flags |= NOBLUDGEON

/mob/living/silicon/robot
	var/leaping = FALSE
	var/pounce_cooldown = FALSE
	var/pounce_cooldown_until = 0
	var/pounce_cooldown_time = 20 // Existing K9 recharge duration.
	var/pounce_spoolup = 1
	var/leap_at

#define MAX_K9_LEAP_DIST 4

/mob/living/silicon/robot/proc/reset_pounce_cooldown()
	// Older callbacks cannot cancel a newer recharge.
	if(world.time >= pounce_cooldown_until)
		pounce_cooldown = FALSE

/obj/item/dogborg/pounce/afterattack(atom/A, mob/user)
	var/mob/living/silicon/robot/R = user
	if(!istype(R) || !A)
		return
	if(R.pounce_cooldown && world.time < R.pounce_cooldown_until)
		to_chat(R, "<span class='danger'>Your leg actuators are still recharging!</span>")
		return
	R.pounce_cooldown = TRUE
	R.pounce_cooldown_until = world.time + R.pounce_cooldown_time
	to_chat(R, "<span class='warning'>Your targeting systems lock on to [A]...</span>")
	addtimer(CALLBACK(R, TYPE_PROC_REF(/mob/living/silicon/robot, leap_at), A), R.pounce_spoolup)
	addtimer(CALLBACK(R, TYPE_PROC_REF(/mob/living/silicon/robot, reset_pounce_cooldown)), R.pounce_cooldown_time)

/mob/living/silicon/robot/proc/leap_at(atom/A)
	if(leaping || stat || buckled || lying || QDELETED(A))
		return
	if(!has_gravity(src) || !has_gravity(A))
		to_chat(src, "<span class='danger'>It is unsafe to leap without gravity!</span>")
		return
	if(!cell || cell.charge <= 750 || !cell.use(750))
		to_chat(src, "<span class='danger'>Insufficient reserves for jump actuators!</span>")
		return
	leaping = TRUE
	pixel_y = 10
	update_icons()
	throw_at(A, MAX_K9_LEAP_DIST, 1, spin = 0, diagonals_first = 1)

/mob/living/silicon/robot/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	if(!leaping)
		return ..()
	if(hit_atom)
		if(isliving(hit_atom))
			var/mob/living/L = hit_atom
			var/list/block_return = list()
			if(!(L.mob_run_block(src, 0, "the [name]", ATTACK_TYPE_TACKLE, 0, src, hit_atom, block_return) & BLOCK_SUCCESS))
				L.visible_message("<span class='danger'>[src] pounces on [L]!</span>", "<span class='userdanger'>[src] pounces on you!</span>")
				L.DefaultCombatKnockdown(50, override_stamdmg = 0)
				playsound(src, 'sound/weapons/Egloves.ogg', 50, 1)
				sleep(2) // Prevent repeated Bump() calls on hulks.
				if(!QDELETED(L))
					step_towards(src, L)
					log_combat(src, L, "borg pounced")
			else
				Knockdown(15, 1, 1)
			pounce_cooldown_until = max(pounce_cooldown_until, world.time + pounce_cooldown_time)
			addtimer(CALLBACK(src, PROC_REF(reset_pounce_cooldown)), pounce_cooldown_time)
		else if(hit_atom.density && !hit_atom.CanPass(src))
			visible_message("<span class='danger'>[src] smashes into [hit_atom]!</span>", "<span class='userdanger'>You smash into [hit_atom]!</span>")
			playsound(src, 'sound/items/trayhit1.ogg', 50, 1)
			Knockdown(15, 1, 1)
	// A miss also ends the leap; never leave the borg raised or immobile.
	leaping = FALSE
	pixel_y = initial(pixel_y)
	update_icons()
	update_mobility()

// PLEASUREMAW ERP ROUTING: retain existing climax and reagent production
// Only tools actually activated in a robot's module slots can collect liquid.
/mob/living/silicon/robot/proc/get_equipped_pleasuremaw()
	if(!module || (disabled_modules & BORG_MODULE_ALL_DISABLED))
		return null
	for(var/obj/item/sucking_machine/pleasuremaw/maw in held_items)
		if(QDELETED(maw) || maw.loc != src || !maw.on || !(maw in module.modules))
			continue
		if(QDELETED(maw.inserted_item) || !maw.inserted_item.reagents)
			continue
		return maw
	return null

// Called only when an existing climax procedure actually delivers its reagents.
// The non-spill flag means the recipient is being filled, not splashed.
/proc/resolve_pleasuremaw_fluid_target(atom/target, spill)
	if(spill || !iscyborg(target))
		return target
	var/mob/living/silicon/robot/borg = target
	var/obj/item/sucking_machine/pleasuremaw/maw = borg.get_equipped_pleasuremaw()
	if(maw)
		return maw.inserted_item
	return target

//pleasuremaw stuff
/obj/item/sucking_machine/pleasuremaw
	name = "pleasuremaw"
	desc = "Модуль, благодаря которому собачья пасть становится скользкой, теплой, липкой и мягкой. Идеальное место, чтобы вставить член внутрь и расслабиться, накормить и помочь заряжать боргов."
	icon = 'modular_sand/icons/mob/dogborg.dmi'
	icon_state = "pleasuremaw"
	on = TRUE
	var/toggle_process_regents = FALSE
	var/consumption_rate = 2
	var/mob/living/silicon/robot/borg_self = null

/obj/item/sucking_machine/pleasuremaw/Initialize()
	. = ..()
	inserted_item = new /obj/item/reagent_containers/glass/beaker/large(src)
	inserted_item.name = "cyborg stomach"
	inserted_item.desc = "Желудок киборга. Кажется, он интегрирован в механизм [src]."

/obj/item/sucking_machine/pleasuremaw/Destroy()
	STOP_PROCESSING(SSobj, src) //please no
	QDEL_NULL(inserted_item)
	borg_self = null
	. = ..()

/obj/item/sucking_machine/pleasuremaw/interact(mob/user)
	//start processing the regents in the container - and slowly use em up to create power
	toggle_process_regents = !toggle_process_regents
	if (toggle_process_regents)
		to_chat(user, "<span class='notice'>You start churning the sexual fluids from your [inserted_item.name] into energy.</span>")
		borg_self = user
		START_PROCESSING(SSobj, src)
	else
		STOP_PROCESSING(SSobj, src)
		to_chat(user, "<span class='notice'>You stop processing the fluids from the [inserted_item.name].</span>")
	return

/obj/item/sucking_machine/pleasuremaw/process()
	//TODO: Check if any of the regents are not erotic fluids - if they are - stop the process and spit out a message to the user.
	if (inserted_item.reagents.total_volume < consumption_rate)
		src.interact(borg_self)
		return
	inserted_item.reagents.remove_all(consumption_rate)
	borg_self.cell.charge = min(borg_self.cell.charge + borg_self.cell.maxcharge/50, borg_self.cell.maxcharge)

/obj/item/sucking_machine/pleasuremaw/AltClick(mob/living/user)
	//function for when alt-clicked -  do nothing for now - do not call parent
	return

/obj/item/sucking_machine/pleasuremaw/afterattack(atom/target, mob/living/silicon/robot/user, proximity)
	//use pleasuremaw on designated body part in different ways depending on the intent
	if(!proximity || !check_allowed_items(target) || !istype(user))
		return

	if(istype(target, /obj/item/reagent_containers))
		if(inserted_item?.reagents?.total_volume <= 1) //oh noes my 0.62 units of extra luxurious semen
			to_chat(user, span_info("Pleasure maw tank empty."))
			return
		user.visible_message(span_notice("You open your mouth and dispense the contents of your [src.name]'s storage into \the [target]."),
			span_notice("[user] opens [ru_ego()] [src.name] and dispenses something sticky into \the [target]!")
		)
		inserted_item.reagents.trans_to(target, inserted_item.reagents.total_volume)
		return
	//TODO: check if internal beaker is too full - and if yes - spill rest onto floor

	if(!ishuman(target))
		return
	var/mob/living/carbon/human/victim = target
	target_organ = null

	//TODO: arms and legs?
	switch(user.zone_selected) //i can't make it pretty jeremy
		if(BODY_ZONE_PRECISE_MOUTH)
			//mouth
			//TODO: on harm intent feed contents of cyborg stomach to person instead
			//		make a check for if the mouth is covered
			user.visible_message(span_warning("[user] kisses [victim]!"),
				span_notice("You kiss [victim]!")
			)
			playsound(src.loc, 'sound/effects/attackblob.ogg', 30, 1)
			victim.add_lust(10)

		if(BODY_ZONE_HEAD, BODY_ZONE_PRECISE_EYES) //It's still funny how he thought hypercode was from sand lol
			user.visible_message(span_warning("[user] licks [victim]'s ears!"),
				span_notice("You lick [victim]'s ears!")
			)
			playsound(src.loc, 'sound/effects/attackblob.ogg', 30, 1)
			victim.add_lust(5)
		if(BODY_ZONE_CHEST)
			var/obj/item/organ/genital/breasts/breasts = victim.getorganslot(ORGAN_SLOT_BREASTS)
			if(breasts?.is_exposed())
				user.visible_message(span_warning("[user] sucks on [victim]'s [breasts.name]]!"),
					span_notice("You suck on [victim]'s [breasts.name]]!")
				)
				playsound(src.loc, 'sound/effects/attackblob.ogg', 30, 1)
				victim.add_lust(10)
				return ..() //this is giving me chain aneurisms but i don't have the patience to fix this
			else
				to_chat(user, span_info("Lickable breasts not found!"))
		if(BODY_ZONE_PRECISE_GROIN)
			//penis,testies,vag,ass
			//TODO: add only the parts that the target actually has to the radial menu
			//		add color to images and make them correspond with the type that the target user has
			//		make it so that if a covered up part is chosen - it licks the outside (the clothes). (apply this to the mouth interaction)
			var/static/list/possible_choices = sort_list(list(
				"Penis" = image(icon = 'icons/obj/genitals/penis.dmi', icon_state = "penis"),
				"Testicles" = image(icon= 'icons/obj/genitals/testicles.dmi', icon_state = "testicles"),
				"Vagina" = image(icon= 'icons/obj/genitals/vagina.dmi', icon_state = "vagina"),
				"Butt" = image(icon= 'icons/obj/genitals/breasts.dmi', icon_state = "butt"),
				"Belly" = image(icon= 'modular_splurt/icons/obj/genitals/belly_onmob.dmi', icon_state = "belly_pair_4_0_FRONT")
			))
			var/choice = show_radial_menu(user, src, possible_choices)
			if(!choice)
				return
			switch(choice)
				if("Penis")
					var/obj/item/organ/genital/penis/penis = victim.getorganslot(ORGAN_SLOT_PENIS)
					if(penis?.is_exposed())
						target_organ = ORGAN_SLOT_PENIS
						user.visible_message(span_warning("[user] blows [victim]'s [penis.name]!"),
							span_notice("You blow [victim]'s [penis.name]!")
						)
						playsound(src.loc, 'sound/effects/attackblob.ogg', 30, 1)
						victim.add_lust(10)
						return ..()
					else
						to_chat(user, span_info("Lickable penis not found!"))
				if("Testicles")
					var/obj/item/organ/genital/testicles/testicles = victim.getorganslot(ORGAN_SLOT_TESTICLES)
					if(testicles?.is_exposed())
						user.visible_message(span_warning("[user] laps [victim]'s [testicles.name]!"),
							span_notice("You lap [victim]'s [testicles.name]!")
						)
						playsound(src.loc, 'sound/effects/attackblob.ogg', 30, 1)
						victim.add_lust(10)
						return ..()
					else
						to_chat(user, span_info("Lickable testicles not found!"))
				if("Vagina")
					var/obj/item/organ/genital/vagina/vagina = victim.getorganslot(ORGAN_SLOT_VAGINA)
					if(vagina?.is_exposed())
						target_organ = ORGAN_SLOT_VAGINA
						user.visible_message(span_warning("[user] tongue fucks [victim]'s [vagina.name]!"),
							span_notice("You tongue fuck [victim]'s [vagina.name]!")
						)
						playsound(src.loc, 'sound/effects/attackblob.ogg', 30, 1)
						victim.add_lust(10)
						return ..()
					else
						to_chat(user, span_info("Lickable pussy not found!"))
				if("Butt")
					var/obj/item/organ/genital/butt/butt = victim.getorganslot(ORGAN_SLOT_BUTT)
					if(butt?.is_exposed())
						user.visible_message(span_warning("[user]'s giving [victim] a rimjob!"),
							span_notice("You rim [victim]'s [butt.name]!")
						)
						playsound(src.loc, 'sound/effects/attackblob.ogg', 30, 1)
						victim.add_lust(15)
					else
						to_chat(user, span_info("Lickable ass not found!"))
				if("Belly")
					var/obj/item/organ/genital/belly/belly = victim.getorganslot(ORGAN_SLOT_BELLY)
					if(belly?.is_exposed())
						user.visible_message(span_notice("[user]'s lapping [victim]'s [belly.name]!"),
							span_notice("You lick [victim]'s [belly.name]!")
						)
						playsound(src, 'sound/effects/attackblob.ogg', 30, 1)
						victim.add_lust(5)
					else
						to_chat(user, span_info("Lickable belly not found!"))
		//TODO:	make check for if is in harm intent - if yes (spit regents from cyborg stomach) at target
		//		if is nearby
		// 			if target has a mouth and target_bodypart is mouth
		// 				feed all of the regents to target
		//			else
		// 				splash target with regents
		//		else spit regents in direction of where it was clicked and get what was hit (target)
		// 			if target has a mouth and target_bodypart is mouth
		// 				feed 10u of the regents to target
		// 			splash target with remaining regents
