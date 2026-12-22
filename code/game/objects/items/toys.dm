/* Toys!
 * Contains
 *		Balloons
 *		Fake singularity
 *		Toy gun
 *		Toy crossbow
 *		Toy swords
 *		Crayons
 *		Snap pops
 *      Mech prizes
 *		AI core prizes
 *		Toy codex gigas
 * 		Skeleton toys
 *		Cards
 *		Toy nuke
 *		Fake meteor
 *		Foam armblade
 *		Toy big red button
 *		Beach ball
 *		Toy xeno
 *  	Kitty toys!
 *		Snowballs
 *		Clockwork Watches
 *		Toy Daggers
 */

/obj/item/toy
	throwforce = 0
	throw_speed = 3
	throw_range = 7
	force = 0
	total_mass = TOTAL_MASS_TINY_ITEM
	hitsound = 'sound/weapons/tap.ogg'

/obj/item/toy/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_CUSTOM_TAP_SOUND, INNATE_TRAIT)

// Balloons — see toy_balloons.dm

// У фильтра импульсов знак смещения обратен фильтру линзы сингулярности.
/atom/movable/singularity_lens/toy
	icon_state = "gravitational_anti_lens"
	plane = TOY_SINGULARITY_PLANE
	pixel_x = -128
	pixel_y = -128
	alpha = 96

#define TOY_SINGULARITY_DELAY (3 SECONDS)

/obj/item/toy/spinningtoy
	name = "gravitational singularity"
	desc = "Волчок «Сингуло». Пока он крутится, кажется, будто всё вокруг затягивает в его центр."
	icon = 'icons/obj/singularity.dmi'
	icon_state = "singularity_s11"
	var/atom/movable/singularity_lens/toy/lens
	var/armed = FALSE

/obj/item/toy/spinningtoy/Initialize(mapload)
	. = ..()
	update_lens()

/obj/item/toy/spinningtoy/Destroy()
	remove_lens()
	return ..()

/obj/item/toy/spinningtoy/emag_act(mob/user)
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	to_chat(user, span_notice("Вы отключили ограничитель волчка. Активируйте его в руке, и через [DisplayTimeText(TOY_SINGULARITY_DELAY)] он притянет всё вокруг и сгорит."))
	return TRUE

/obj/item/toy/spinningtoy/examine(mob/user)
	. = ..()
	if(armed)
		. += span_danger("Волчок быстро набирает обороты!")
	else if(obj_flags & EMAGGED)
		. += span_warning("Ограничитель отключён. Волчок создаст гравитационный импульс через [DisplayTimeText(TOY_SINGULARITY_DELAY)] после активации в руке.")

/obj/item/toy/spinningtoy/interact(mob/user)
	. = ..()
	if(!(obj_flags & EMAGGED) || armed || QDELETED(src) || QDELETED(user) || loc != user || !user.is_holding(src))
		return
	armed = TRUE
	addtimer(CALLBACK(src, PROC_REF(release_vortex)), TOY_SINGULARITY_DELAY)
	log_grief("[key_name(user)] активировал игрушечную сингулярность в [AREACOORD(user)].")
	if(iscarbon(user))
		var/mob/living/carbon/thrower = user
		thrower.throw_mode_on()
	playsound(src, 'sound/weapons/armbomb.ogg', 60, TRUE)
	to_chat(user, span_warning("Вы раскрутили волчок! До гравитационного импульса [DisplayTimeText(TOY_SINGULARITY_DELAY)]!"))

/obj/item/toy/spinningtoy/proc/release_vortex()
	if(!armed || QDELETED(src))
		return
	var/turf/center = get_turf(src)
	if(center)
		log_grief("Игрушечная сингулярность сработала в [AREACOORD(center)].")
		playsound(center, 'sound/weapons/marauder.ogg', 50, TRUE)
		new /obj/effect/temp_visual/gravpush(center)
		singularity_vortex(center, physical_targets_only = TRUE)
	qdel(src)

#undef TOY_SINGULARITY_DELAY

/obj/item/toy/spinningtoy/Moved(atom/OldLoc, Dir, Forced = FALSE)
	. = ..()
	if(!isturf(OldLoc) || !isturf(loc))
		update_lens()

/obj/item/toy/spinningtoy/equipped(mob/user, slot, initial = FALSE)
	. = ..()
	update_lens()

/obj/item/toy/spinningtoy/dropped(mob/user, silent = FALSE)
	. = ..()
	update_lens()

/obj/item/toy/spinningtoy/onEnteredNullspace(old_z)
	. = ..()
	update_lens()

/obj/item/toy/spinningtoy/proc/update_lens()
	if(QDELETED(src))
		return
	// В руке сама игрушка рисуется на HUD, поэтому линзу переносим на персонажа.
	var/atom/movable/host
	if(isturf(loc))
		host = src
	else if(ismob(loc))
		var/mob/holder = loc
		if(LAZYFIND(holder.held_items, src))
			host = holder
	if(QDELETED(host))
		remove_lens()
		return
	if(lens)
		if(host in lens.vis_locs)
			return
		lens.vis_locs = null
	else
		lens = new(null)
		lens.transform = matrix().Scale(0.5)
		animate(lens, alpha = 255, time = 1 SECONDS, easing = SINE_EASING, loop = -1)
		animate(alpha = initial(lens.alpha), time = 1 SECONDS, easing = SINE_EASING)
	host.add_vis_on_floor(lens)

/obj/item/toy/spinningtoy/proc/remove_lens()
	if(!lens)
		return
	animate(lens)
	QDEL_NULL(lens)

/*
 * Toy gun: Why isnt this an /obj/item/gun?
 */
/obj/item/toy/gun
	name = "cap gun"
	desc = "Выглядит почти как настоящий! Возраст от 8 лет и старше. Пожалуйста, переработайте на токарном станке, когда у вас закончатся крышки."
	icon = 'icons/obj/guns/projectile.dmi'
	icon_state = "revolver"
	item_state = "gun"
	lefthand_file = 'icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/guns_righthand.dmi'
	flags_1 =  CONDUCT_1
	slot_flags = ITEM_SLOT_BELT
	w_class = WEIGHT_CLASS_NORMAL
	custom_materials = list(/datum/material/iron=10, /datum/material/glass=10)
	attack_verb = list("struck", "pistol whipped", "hit", "bashed")
	var/bullets = 7

/obj/item/toy/gun/examine(mob/user)
	. = ..()
	. += "There [bullets == 1 ? "is" : "are"] [bullets] cap\s left."

/obj/item/toy/gun/attackby(obj/item/toy/ammo/gun/A, mob/user, params)

	if(istype(A, /obj/item/toy/ammo/gun))
		if (src.bullets >= 7)
			to_chat(user, "<span class='warning'>It's already fully loaded!</span>")
			return TRUE
		if (A.amount_left <= 0)
			to_chat(user, "<span class='warning'>There are no more caps!</span>")
			return TRUE
		if (A.amount_left < (7 - src.bullets))
			src.bullets += A.amount_left
			to_chat(user, text("<span class='notice'>You reload [] cap\s.</span>", A.amount_left))
			A.amount_left = 0
		else
			to_chat(user, text("<span class='notice'>You reload [] cap\s.</span>", 7 - src.bullets))
			A.amount_left -= 7 - src.bullets
			src.bullets = 7
		A.update_icon()
		return TRUE
	else
		return ..()

/obj/item/toy/gun/afterattack(atom/target as mob|obj|turf|area, mob/user, flag)
	. = ..()
	if (flag)
		return
	if (!user.IsAdvancedToolUser())
		to_chat(user, "<span class='warning'>You don't have the dexterity to do this!</span>")
		return
	src.add_fingerprint(user)
	if (src.bullets < 1)
		user.show_message("<span class='warning'>*click*</span>", MSG_AUDIBLE)
		playsound(src, "gun_dry_fire", 30, 1)
		return
	playsound(user, 'sound/weapons/gunshot.ogg', 100, 1)
	src.bullets--
	user.visible_message("<span class='danger'>[user] fires [src] at [target]!</span>", \
						"<span class='danger'>You fire [src] at [target]!</span>", \
						"<span class='italics'>You hear a gunshot!</span>")

/obj/item/toy/ammo/gun
	name = "capgun ammo"
	desc = "Обязательно переработайте коробку на токарном станке, когда она опустеет."
	icon = 'icons/obj/ammo.dmi'
	icon_state = "357OLD-7"
	w_class = WEIGHT_CLASS_TINY
	custom_materials = list(/datum/material/iron=10, /datum/material/glass=10)
	var/amount_left = 7

/obj/item/toy/ammo/gun/update_icon_state()
	icon_state = "357OLD-[amount_left]"

/obj/item/toy/ammo/gun/examine(mob/user)
	. = ..()
	. += "There [amount_left == 1 ? "is" : "are"] [amount_left] cap\s left."

/*
 * Toy swords
 */
/obj/item/toy/sword
	name = "toy sword"
	desc = "Дешевая пластиковая копия энергетического меча. Реалистичные звуки! Возраст от 8 лет и старше."
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "sword0"
	item_state = "sword0"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	var/active = 0
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("attacked", "struck", "hit")
	var/hacked = FALSE
	total_mass = 0.4
	var/total_mass_on = TOTAL_MASS_TOY_SWORD
	var/activation_sound = 'sound/weapons/saberon.ogg'
	var/deactivation_sound = 'sound/weapons/saberoff.ogg'
	var/activation_message = "You extend the plastic blade with a quick flick of your wrist."
	var/deactivation_message = "You push the plastic blade back down into the handle."
	var/transform_volume = 20

/obj/item/toy/sword/attack_self(mob/user)
	active = !active
	if (active)
		to_chat(user, "<span class='notice'>[activation_message]</span>")
		playsound(user, activation_sound, transform_volume, 1)
		w_class = WEIGHT_CLASS_BULKY
		AddElement(/datum/element/sword_point)
		total_mass = total_mass_on
	else
		to_chat(user, "<span class='notice'>[deactivation_message]</span>")
		playsound(user, deactivation_sound, transform_volume, 1)
		w_class = WEIGHT_CLASS_SMALL
		RemoveElement(/datum/element/sword_point)
		total_mass = initial(total_mass)

	update_icon()
	add_fingerprint(user)

/obj/item/toy/sword/update_icon_state()
	if(active)
		if(hacked)
			icon_state = "swordrainbow"
			item_state = "swordrainbow"
		else
			icon_state = "swordblue"
			item_state = "swordblue"
	else
		icon_state = "sword0"
		item_state = "sword0"

// Copied from /obj/item/melee/transforming/energy/sword/attackby
/obj/item/toy/sword/attackby(obj/item/W, mob/living/user, params)
	if(istype(W, /obj/item/toy/sword))
		if(HAS_TRAIT(W, TRAIT_NODROP) || HAS_TRAIT(src, TRAIT_NODROP))
			to_chat(user, "<span class='warning'>\the [HAS_TRAIT(src, TRAIT_NODROP)  ? src : W] is stuck to your hand, you can't attach it to \the [HAS_TRAIT(src, TRAIT_NODROP) ? W : src]!</span>")
			return
		else
			to_chat(user, "<span class='notice'>You attach the ends of the two plastic swords, making a single double-bladed toy! You're fake-cool.</span>")
			var/obj/item/dualsaber/toy/newSaber = new /obj/item/dualsaber/toy(user.loc)
			if(hacked) // That's right, we'll only check the "original" "sword".
				newSaber.hacked = TRUE
			qdel(W)
			qdel(src)
	else if(W.tool_behaviour == TOOL_MULTITOOL)
		if(!hacked)
			hacked = TRUE
			to_chat(user, "<span class='warning'>RNBW_ENGAGE</span>")
			if(active)
				update_icon()
				user.update_inv_hands()
		else
			to_chat(user, "<span class='warning'>It's already fabulous!</span>")
	else
		return ..()

/obj/item/toy/sword/cx
	name = "\improper DX Non-Euplastic LightSword"
	desc = "Роскошная игрушечная копия энергетического меча. Реалистичные визуальные эффекты и звуки! Возраст от 8 лет и старше."
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "cxsword_hilt"
	item_state = "cxsword"
	active = FALSE
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("poked", "jabbed", "hit")
	light_color = "#37FFF7"
	activation_sound = 'sound/weapons/nebon.ogg'
	deactivation_sound = 'sound/weapons/neboff.ogg'
	transform_volume = 50
	activation_message = "You activate the holographic blade with a press of a button."
	deactivation_message = "You deactivate the holographic blade with a press of a button."
	var/light_brightness = 3
	actions_types = list()

/obj/item/toy/sword/cx/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/update_icon_updates_onmob)

/obj/item/toy/sword/cx/attack_self(mob/user)
	. = ..()
	set_light(active ? light_brightness : 0)

/obj/item/toy/sword/cx/update_icon_state()
	return

/obj/item/toy/sword/cx/update_overlays()
	. = ..()
	var/mutable_appearance/blade_overlay = mutable_appearance(icon, "cxsword_blade")
	var/mutable_appearance/gem_overlay = mutable_appearance(icon, "cxsword_gem")

	if(light_color)
		blade_overlay.color = light_color
		gem_overlay.color = light_color

	. += gem_overlay

	if(active)
		. += blade_overlay

/obj/item/toy/sword/cx/AltClick(mob/living/user)
	. = ..()
	if(!in_range(src, user))	//Basic checks to prevent abuse
		return
	if(user.incapacitated() || !istype(user))
		to_chat(user, "<span class='warning'>You can't do that right now!</span>")
		return TRUE

	if(alert("Are you sure you want to recolor your blade?", "Confirm Repaint", "Yes", "No") == "Yes")
		var/energy_color_input = tgui_input_color(usr,"","Choose Energy Color",light_color)
		if(energy_color_input)
			light_color = sanitize_hexcolor(energy_color_input, desired_format=6, include_crunch=1)
		update_icon()
		update_light()
	return TRUE

/obj/item/toy/sword/cx/worn_overlays(isinhands, icon_file, used_state, style_flags = NONE)
	. = ..()
	if(active)
		if(isinhands)
			var/mutable_appearance/blade_inhand = mutable_appearance(icon_file, "cxsword_blade")
			blade_inhand.color = light_color
			. += blade_inhand

/obj/item/toy/sword/cx/attackby(obj/item/W, mob/living/user, params)
	if(istype(W, /obj/item/toy/sword/cx))
		if(HAS_TRAIT(W, TRAIT_NODROP) || HAS_TRAIT(src, TRAIT_NODROP))
			to_chat(user, "<span class='warning'>\the [HAS_TRAIT(src, TRAIT_NODROP) ? src : W] is stuck to your hand, you can't attach it to \the [HAS_TRAIT(src, TRAIT_NODROP) ? W : src]!</span>")
			return
		else
			to_chat(user, "<span class='notice'>You combine the two plastic swords, making a single supermassive toy! You're fake-cool.</span>")
			new /obj/item/dualsaber/hypereutactic/toy(user.loc)
			qdel(W)
			qdel(src)
	else
		return ..()

/obj/item/toy/sword/cx/examine(mob/user)
	. = ..()
	. += "<span class='notice'>Alt-click to recolor it.</span>"

/*
 * Foam armblade
 */
/obj/item/toy/foamblade
	name = "foam armblade"
	desc = "На нем написано \"Sternside Changs #1 fan\"."
	icon = 'icons/obj/toys/toy.dmi'
	icon_state = "foamblade"
	item_state = "arm_blade"
	lefthand_file = 'icons/mob/inhands/antag/changeling_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/antag/changeling_righthand.dmi'
	attack_verb = list("pricked", "absorbed", "gored")
	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb = list("attacked", "slashed", "stabbed", "sliced", "torn", "ripped", "diced", "cut")
	w_class = WEIGHT_CLASS_SMALL
	resistance_flags = FLAMMABLE

/obj/item/toy/foamblade/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/ambidextria_attack, /obj/item/toy/foamblade)

/obj/item/toy/windupToolbox
	name = "windup toolbox"
	desc = "Копия ящика для инструментов, который грохочет при повороте ключа."
	icon_state = "his_grace"
	item_state = "toolbox_green"
	lefthand_file = 'icons/mob/inhands/equipment/toolbox_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/toolbox_righthand.dmi'
	var/active = FALSE
	icon = 'icons/obj/items_and_weapons.dmi'
	hitsound = 'sound/weapons/smash.ogg'
	drop_sound = 'sound/items/handling/toolbox_drop.ogg'
	pickup_sound = 'sound/items/handling/toolbox_pickup.ogg'
	attack_verb = list("robusted")

/obj/item/toy/windupToolbox/attack_self(mob/user)
	if(!active)
		icon_state = "his_grace_awakened"
		to_chat(user, "<span class='warning'>You wind up [src], it begins to rumble.</span>")
		active = TRUE
		playsound(src, 'sound/effects/pope_entry.ogg', 100)
		Rumble()
		addtimer(CALLBACK(src, PROC_REF(stopRumble)), 600)
	else
		to_chat(user, "[src] is already active.")

/obj/item/toy/windupToolbox/proc/Rumble()
	var/static/list/transforms
	if(!transforms)
		var/matrix/M1 = matrix()
		var/matrix/M2 = matrix()
		var/matrix/M3 = matrix()
		var/matrix/M4 = matrix()
		M1.Translate(-1, 0)
		M2.Translate(0, 1)
		M3.Translate(1, 0)
		M4.Translate(0, -1)
		transforms = list(M1, M2, M3, M4)
	animate(src, transform=transforms[1], time=0.2, loop=-1)
	animate(transform=transforms[2], time=0.1)
	animate(transform=transforms[3], time=0.2)
	animate(transform=transforms[4], time=0.3)

/obj/item/toy/windupToolbox/proc/stopRumble()
	icon_state = initial(icon_state)
	active = FALSE
	animate(src, transform=matrix())

/*
 * Subtype of Double-Bladed Energy Swords
 */
/obj/item/dualsaber/toy
	name = "double-bladed toy sword"
	desc = "Дешевая пластиковая копия ДВУХ энергетических мечей.  Удвойте удовольствие!"
	force = 0
	throwforce = 0
	throw_speed = 3
	throw_range = 5
	block_parry_data = null
	attack_verb = list("attacked", "struck", "hit")
	total_mass_on = TOTAL_MASS_TOY_SWORD
	sharpness = SHARP_NONE

/obj/item/dualsaber/toy/ComponentInitialize()
	AddComponent(/datum/component/two_handed, force_unwielded=0, force_wielded=0, wieldsound='sound/weapons/saberon.ogg', unwieldsound='sound/weapons/saberoff.ogg')

/obj/item/dualsaber/toy/run_block(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, final_block_chance, list/block_return)
	return BLOCK_NONE

/obj/item/dualsaber/hypereutactic/toy
	name = "\improper DX Hyper-Euplastic LightSword"
	desc = "Сверхмассивная игрушка, призванная расколоть саму ткань пространства и времени пополам. Реалистичные визуальные эффекты и звуки! Возраст от 8 лет и старше."
	force = 0
	throwforce = 0
	throw_speed = 3
	throw_range = 5
	block_parry_data = /datum/block_parry_data/chair //Раньше он наследовал dualsaber, теперь стул, что честно т.к занимает две руки.
	block_chance = 50
	can_reflect = FALSE
	attack_verb = list("attacked", "struck", "hit")
	total_mass_on = TOTAL_MASS_TOY_SWORD
	slowdown_wielded = 0
	sharpness = SHARP_NONE

/obj/item/dualsaber/hypereutactic/toy/ComponentInitialize()
	AddComponent(/datum/component/two_handed, force_unwielded=0, force_wielded=0, wieldsound='sound/weapons/saberon.ogg', unwieldsound='sound/weapons/saberoff.ogg')

/obj/item/dualsaber/hypereutactic/toy/run_block(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, final_block_chance, list/block_return)
	return BLOCK_NONE

/obj/item/dualsaber/hypereutactic/toy/directional_block(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, final_block_chance, list/block_return, override_direction)
	return BLOCK_NONE

/obj/item/dualsaber/hypereutactic/toy/rainbow
	name = "\improper Hyper-Euclidean Reciprocating Trigonometrc Zweihander"
	desc = "Изготовленная на заказ игрушка со встроенными причудливыми радужными огнями."
	hacked = TRUE

/obj/item/toy/katana
	name = "replica katana"
	desc = "Ужасно недостаточная мощность в D20."
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "katana"
	item_state = "katana"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BELT | ITEM_SLOT_BACK
	force = 5
	throwforce = 5
	total_mass = null
	w_class = WEIGHT_CLASS_NORMAL
	attack_verb = list("attacked", "slashed", "stabbed", "sliced")
	hitsound = 'sound/weapons/bladeslice.ogg'

/obj/item/toy/katana/suicide_act(mob/living/carbon/user)
	user.visible_message("<span class='suicide'>[user] is slitting [user.ru_ego()] stomach open with [src]! It looks like [user.ru_who()] trying to commit seppuku!</span>")
	playsound(src, 'sound/weapons/bladeslice.ogg', 50, 1)
	return(BRUTELOSS)

/*
 * Snap pops
 */

/obj/item/toy/snappop
	name = "snap pop"
	desc = "Вау!"
	icon = 'icons/obj/toys/toy.dmi'
	icon_state = "snappop"
	w_class = WEIGHT_CLASS_TINY
	var/ash_type = /obj/effect/decal/cleanable/ash

/obj/item/toy/snappop/proc/pop_burst(var/n=3, var/c=1)
	var/datum/effect_system/spark_spread/s = new()
	s.set_up(n, c, src)
	s.start()
	new ash_type(loc)
	visible_message("<span class='warning'>[src] explodes!</span>",
		"<span class='italics'>You hear a snap!</span>")
	playsound(src, 'sound/effects/snap.ogg', 50, 1)
	qdel(src)

/obj/item/toy/snappop/fire_act(exposed_temperature, exposed_volume)
	pop_burst()

/obj/item/toy/snappop/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	if(!..())
		pop_burst()

/obj/item/toy/snappop/Crossed(H as mob|obj)
	. = ..()
	if(ishuman(H) || issilicon(H)) //i guess carp and shit shouldn't set them off
		var/mob/living/carbon/M = H
		if(issilicon(H) || M.m_intent == MOVE_INTENT_RUN)
			to_chat(M, "<span class='danger'>You step on the snap pop!</span>")
			pop_burst(2, 0)

/obj/item/toy/snappop/phoenix
	name = "phoenix snap pop"
	desc = "Вау! И вау! И вау!"
	ash_type = /obj/effect/decal/cleanable/ash/snappop_phoenix

/obj/effect/decal/cleanable/ash/snappop_phoenix
	var/respawn_time = 30 SECONDS

/obj/effect/decal/cleanable/ash/snappop_phoenix/Initialize(mapload)
	. = ..()
	if(!QDELETED(src))
		addtimer(CALLBACK(src, PROC_REF(respawn)), respawn_time)

/obj/effect/decal/cleanable/ash/snappop_phoenix/proc/respawn()
	new /obj/item/toy/snappop/phoenix(get_turf(src))
	qdel(src)

/*
 * Mech prizes
 */
/obj/item/toy/prize
	icon = 'icons/obj/toy.dmi'
	icon_state = "ripleytoy"
	w_class = WEIGHT_CLASS_SMALL
	var/timer = 0
	var/cooldown = 30
	var/quiet = 0

//all credit to skasi for toy mech fun ideas
/obj/item/toy/prize/attack_self(mob/user)
	if(timer < world.time)
		to_chat(user, "<span class='notice'>You play with [src].</span>")
		timer = world.time + cooldown
		if(!quiet)
			playsound(user, 'sound/mecha/mechstep.ogg', 20, 1)
	else
		. = ..()

/obj/item/toy/prize/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	if(loc == user)
		attack_self(user)

/obj/item/toy/prize/ripley
	name = "toy Ripley"
	desc = "Фигурка мини-механика! Соберите их все! 1/12."

/obj/item/toy/prize/fireripley
	name = "toy firefighting Ripley"
	desc = "Фигурка мини-механика! Соберите их все! 2/12."
	icon_state = "fireripleytoy"

/obj/item/toy/prize/deathripley
	name = "toy deathsquad Ripley"
	desc = "Фигурка мини-механика! Соберите их все! 3/12."
	icon_state = "deathripleytoy"

/obj/item/toy/prize/gygax
	name = "toy Gygax"
	desc = "Фигурка мини-механика! Соберите их все! 4/12."
	icon_state = "gygaxtoy"

/obj/item/toy/prize/durand
	name = "toy Durand"
	desc = "Фигурка мини-механика! Соберите их все! 5/12."
	icon_state = "durandprize"

/obj/item/toy/prize/honk
	name = "toy H.O.N.K."
	desc = "Фигурка мини-механика! Соберите их все! 6/12."
	icon_state = "honkprize"

/obj/item/toy/prize/marauder
	name = "toy Marauder"
	desc = "Фигурка мини-механика! Соберите их все! 7/12."
	icon_state = "marauderprize"

/obj/item/toy/prize/seraph
	name = "toy Seraph"
	desc = "Фигурка мини-механика! Соберите их все! 8/12."
	icon_state = "seraphprize"

/obj/item/toy/prize/mauler
	name = "toy Mauler"
	desc = "Фигурка мини-механика! Соберите их все! 9/12."
	icon_state = "maulerprize"

/obj/item/toy/prize/odysseus
	name = "toy Odysseus"
	desc = "Фигурка мини-механика! Соберите их все! 10/12."
	icon_state = "odysseusprize"

/obj/item/toy/prize/phazon
	name = "toy Phazon"
	desc = "Фигурка мини-механика! Соберите их все! 11/12."
	icon_state = "phazonprize"

/obj/item/toy/prize/reticence
	name = "toy Reticence"
	desc = "Фигурка мини-механика! Соберите их все! 12/12."
	icon_state = "reticenceprize"
	quiet = 1

/obj/item/toy/talking
	name = "talking action figure"
	desc = "Обычная фигурка, созданная по образцу ничего особенного."
	icon = 'icons/obj/toys/toy.dmi'
	icon_state = "owlprize"
	w_class = WEIGHT_CLASS_SMALL
	var/cooldown = FALSE
	var/messages = list("I'm super generic!", "Mathematics class is of variable difficulty!")
	var/span = "danger"
	var/recharge_time = 30

	var/chattering = FALSE
	var/phomeme

// Talking toys are language universal, and thus all species can use them
/obj/item/toy/talking/attack_alien(mob/user)
	return attack_hand(user)

/obj/item/toy/talking/attack_self(mob/user)
	if(!cooldown)
		var/list/messages = generate_messages()
		activation_message(user)
		playsound(loc, 'sound/machines/click.ogg', 20, 1)

		spawn(0)
			for(var/message in messages)
				toy_talk(user, message)
				sleep(10)

		cooldown = TRUE
		spawn(recharge_time)
			cooldown = FALSE
		return
	..()

/obj/item/toy/talking/proc/activation_message(mob/user)
	user.visible_message(
		"<span class='notice'>[user] pulls the string on \the [src].</span>",
		"<span class='notice'>You pull the string on \the [src].</span>",
		"<span class='notice'>You hear a string being pulled.</span>")

/obj/item/toy/talking/proc/generate_messages()
	return list(pick(messages))

/obj/item/toy/talking/proc/toy_talk(mob/user, message)
	user.loc.visible_message("<span class='[span]'>[icon2html(src, viewers(user.loc))] [message]</span>")
	if(chattering)
		chatter(message, phomeme, user)

/*
 * AI core prizes
 */
/obj/item/toy/talking/AI
	name = "toy AI"
	desc = "Маленькая игрушечная модель ИИ ядра с настоящим законом, объявляющим действие!"
	icon_state = "AI"

/obj/item/toy/talking/AI/generate_messages()
	return list(generate_ion_law())

/obj/item/toy/talking/codex_gigas
	name = "Toy Codex Gigas"
	desc = "Инструмент, который поможет вам написать вымышленных дьяволов!"
	icon = 'icons/obj/library.dmi'
	icon_state = "demonomicon"
	lefthand_file = 'icons/mob/inhands/misc/books_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/books_righthand.dmi'
	w_class = WEIGHT_CLASS_SMALL
	recharge_time = 60

/obj/item/toy/talking/codex_gigas/activation_message(mob/user)
	user.visible_message(
		"<span class='notice'>[user] presses the button on \the [src].</span>",
		"<span class='notice'>You press the button on \the [src].</span>",
		"<span class='notice'>You hear a soft click.</span>")

/obj/item/toy/talking/codex_gigas/generate_messages()
	var/datum/fakeDevil/devil = new
	var/list/messages = list()
	messages += "Some fun facts about: [devil.truename]"
	messages += "[GLOB.lawlorify[LORE][devil.bane]]"
	messages += "[GLOB.lawlorify[LORE][devil.obligation]]"
	messages += "[GLOB.lawlorify[LORE][devil.ban]]"
	messages += "[GLOB.lawlorify[LORE][devil.banish]]"
	return messages

/obj/item/toy/talking/owl
	name = "owl action figure"
	desc = "Фигурка, созданная по образцу Совы, защитника справедливости."
	icon_state = "owlprize"
	messages = list("You won't get away this time, Griffin!", "Stop right there, criminal!", "Hoot! Hoot!", "I am the night!")
	chattering = TRUE
	phomeme = "owl"

/obj/item/toy/talking/griffin
	name = "griffin action figure"
	desc = "Фигурка, созданная по образцу «Грифона», криминального вдохновителя."
	icon_state = "griffinprize"
	messages = list("You can't stop me, Owl!", "My plan is flawless! The vault is mine!", "Caaaawwww!", "You will never catch me!")
	chattering = TRUE
	phomeme = "griffin"

/*
 * Fake nuke
 */

/obj/item/toy/nuke
	name = "\improper Nuclear Fission Explosive toy"
	desc = "Пластиковая модель взрывчатки ядерного деления."
	icon = 'icons/obj/toys/toy.dmi'
	icon_state = "nuketoyidle"
	w_class = WEIGHT_CLASS_SMALL
	var/cooldown = 0

/obj/item/toy/nuke/attack_self(mob/user)
	if(obj_flags & EMAGGED && cooldown < world.time)
		cooldown = world.time + 1800 // 3 minutes
		user.visible_message(span_warning("[user] presses a button on [src]."), span_notice("You activate [src], it plays a loud noise!"), span_hear("You hear the click of a button."))
		sleep(0.5 SECONDS)
		icon_state = "nuketoy"
		playsound(src, 'sound/machines/alarm.ogg', 100, 0)
		sleep(14 SECONDS)
		user.visible_message(span_alert("[src] violently explodes!"))
		explosion(src, light_impact_range = 1)
		qdel(src)
	else if(cooldown < world.time)
		cooldown = world.time + 1800 // 3 minutes
		user.visible_message(span_warning("[user] presses a button on [src]."), span_notice("You activate [src], it plays a loud noise!"), span_hear("You hear the click of a button."))
		sleep(0.5 SECONDS)
		icon_state = "nuketoy"
		playsound(src, 'sound/machines/alarm.ogg', 100, 0)
		sleep(13.5 SECONDS)
		icon_state = "nuketoycool"
		sleep(cooldown - world.time)
		icon_state = "nuketoyidle"
	else
		var/timeleft = (cooldown - world.time)
		to_chat(user, span_alert("Nothing happens, and '[round(timeleft/10)]' appears on a small display."))

/obj/item/toy/nuke/emag_act(mob/user)
	if(obj_flags & EMAGGED)
		return FALSE
	balloon_alert(user, "explosive simulation enabled")
	obj_flags |= EMAGGED
	return TRUE

/*
 * Fake meteor
 */

/obj/item/toy/minimeteor
	name = "\improper Mini-Meteor"
	desc = "Оживите волнение метеоритного дождя! SweetMeat-или. Co не несет ответственности за любые травмы, головные боли или потерю слуха, вызванные Mini-Meteor."
	icon = 'icons/obj/toys/toy.dmi'
	icon_state = "minimeteor"
	w_class = WEIGHT_CLASS_SMALL

/obj/item/toy/minimeteor/emag_act(mob/user)
	if(obj_flags & EMAGGED)
		return FALSE
	to_chat(user, span_warning("You short circuit whatever electronics exist inside. The \"meteor\" suddenly feels a lot heavier...?"))
	obj_flags |= EMAGGED
	return TRUE

/obj/item/toy/minimeteor/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	playsound(src, 'sound/effects/meteorimpact.ogg', 40, TRUE)
	for(var/mob/M in urange(10, src))
		if(!M.stat && !isAI(M))
			shake_camera(M, 3, 1)
	if(obj_flags & EMAGGED)
		explosion(src, devastation_range = -1, heavy_impact_range = -1, light_impact_range = 1)
	if(!..())
		qdel(src)

/*
 * Toy big red button
 */
/obj/item/toy/redbutton
	name = "big red button"
	desc = "Большая пластиковая красная кнопка. Читает «От шуток HonkCo?» на спине."
	icon = 'icons/obj/assemblies.dmi'
	icon_state = "bigred"
	w_class = WEIGHT_CLASS_SMALL
	var/cooldown = 0

/obj/item/toy/redbutton/attack_self(mob/user)
	if (cooldown < world.time)
		cooldown = (world.time + 300) // Sets cooldown at 30 seconds
		user.visible_message("<span class='warning'>[user] presses the big red button.</span>", "<span class='notice'>You press the button, it plays a loud noise!</span>", "<span class='italics'>The button clicks loudly.</span>")
		playsound(src, 'sound/effects/explosionfar.ogg', 50, 0)
		for(var/mob/M in urange(10, src)) // Checks range
			if(!M.stat && !isAI(M)) // Checks to make sure whoever's getting shaken is alive/not the AI
				sleep(8) // Short delay to match up with the explosion sound
				shake_camera(M, 2, 1) // Shakes player camera 2 squares for 1 second.

	else
		to_chat(user, "<span class='alert'>Nothing happens.</span>")

/*
 * Snowballs
 */

/obj/item/toy/snowball
	name = "snowball"
	desc = "Компактный снежный комок. Хорошо бросаться в людей."
	icon = 'icons/obj/toys/toy.dmi'
	icon_state = "snowball"
	throwforce = 12 //pelt your enemies to death with lumps of snow
	damtype = STAMINA

/obj/item/toy/snowball/afterattack(atom/target as mob|obj|turf|area, mob/user)
	. = ..()
	if(user.dropItemToGround(src))
		throw_at(target, throw_range, throw_speed)

/obj/item/toy/snowball/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	if(!..())
		playsound(src, 'sound/effects/pop.ogg', 20, 1)
		qdel(src)

/*
 * Beach ball
 */
/obj/item/toy/beach_ball
	icon = 'icons/misc/beach.dmi'
	icon_state = "ball"
	name = "beach ball"
	item_state = "beachball"
	w_class = WEIGHT_CLASS_BULKY //Stops people from hiding it in their bags/pockets

/obj/item/toy/beach_ball/afterattack(atom/target as mob|obj|turf|area, mob/user)
	. = ..()
	if(user.dropItemToGround(src))
		throw_at(target, throw_range, throw_speed)

/*
 * Clockwork Watch
 */

/obj/item/toy/clockwork_watch
	name = "steampunk watch"
	desc = "Стильные часы в стиле стимпанк, сделанные из тысяч крошечных зубчатых колесиков."
	icon = 'icons/obj/clockwork_objects.dmi'
	icon_state = "clockwork_slab"
	slot_flags = ITEM_SLOT_BELT
	w_class = WEIGHT_CLASS_SMALL
	var/cooldown = 0

/obj/item/toy/clockwork_watch/attack_self(mob/user)
	if (cooldown < world.time)
		cooldown = world.time + 1800 //3 minutes
		user.visible_message("<span class='warning'>[user] rotates a cogwheel on [src].</span>", "<span class='notice'>You rotate a cogwheel on [src], it plays a loud noise!</span>", "<span class='italics'>You hear cogwheels turning.</span>")
		playsound(src, 'sound/magic/clockwork/ark_activation.ogg', 50, 0)
	else
		to_chat(user, "<span class='alert'>The cogwheels are already turning!</span>")

/obj/item/toy/clockwork_watch/examine(mob/user)
	. = ..()
	. += "<span class='info'>Station Time: [STATION_TIME_TIMESTAMP("hh:mm:ss", world.time)]"

/*
 * Toy Dagger
 */

/obj/item/toy/toy_dagger
	name = "toy dagger"
	desc = "Дешевая пластиковая копия кинжала. Производство компании ARM Toys, Inc."
	icon = 'icons/obj/wizard.dmi'
	icon_state = "render"
	item_state = "cultdagger"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	w_class = WEIGHT_CLASS_SMALL

/*
 * Xenomorph action figure
 */

/obj/item/toy/toy_xeno
	icon = 'icons/obj/toys/toy.dmi'
	icon_state = "toy_xeno"
	name = "xenomorph action figure"
	desc = "МЕГА представляет новую фигурку Ксенос Изолированный! Поставляется в комплекте с реалистичными звуками! Потяните веревку, чтобы использовать."
	w_class = WEIGHT_CLASS_SMALL
	var/cooldown = 0

/obj/item/toy/toy_xeno/attack_self(mob/user)
	if(cooldown <= world.time)
		cooldown = (world.time + 50) //5 second cooldown
		user.visible_message("<span class='notice'>[user] pulls back the string on [src].</span>")
		icon_state = "[initial(icon_state)]_used"
		sleep(5)
		audible_message("<span class='danger'>[icon2html(src, viewers(src))] Hiss!</span>")
		var/list/possible_sounds = list('sound/voice/hiss1.ogg', 'sound/voice/hiss2.ogg', 'sound/voice/hiss3.ogg', 'sound/voice/hiss4.ogg')
		var/chosen_sound = pick(possible_sounds)
		playsound(get_turf(src), chosen_sound, 50, 1)
		spawn(45)
			if(src)
				icon_state = "[initial(icon_state)]"
	else
		to_chat(user, "<span class='warning'>The string on [src] hasn't rewound all the way!</span>")
		return

// TOY MOUSEYS :3 :3 :3

/obj/item/toy/cattoy
	name = "toy mouse"
	desc = "Красочная игрушечная мышка!"
	icon = 'icons/obj/toys/toy.dmi'
	icon_state = "toy_mouse"
	w_class = WEIGHT_CLASS_SMALL
	var/cooldown = 0
	resistance_flags = FLAMMABLE


/*
 * Action Figures
 */

/obj/item/toy/figure
	name = "Non-Specific Action Figure action figure"
	desc = null
	icon = 'icons/obj/toy.dmi'
	icon_state = "nuketoy"
	w_class = WEIGHT_CLASS_SMALL
	var/cooldown = 0
	var/toysay = "What the fuck did you do?"
	var/toysound = 'sound/machines/click.ogg'

/obj/item/toy/figure/New()
	desc = "[src] марки \"Space Life\"."
	..()

/obj/item/toy/figure/attack_self(mob/user as mob)
	if(cooldown <= world.time)
		cooldown = world.time + 50
		to_chat(user, "<span class='notice'>[src] says \"[toysay]\"</span>")
		playsound(user, toysound, 20, 1)

/obj/item/toy/figure/cmo
	name = "Chief Medical Officer action figure"
	icon_state = "cmo"
	toysay = "Suit sensors!"

/obj/item/toy/figure/assistant
	name = "Assistant action figure"
	icon_state = "assistant"
	toysay = "Grey tide world wide!"

/obj/item/toy/figure/atmos
	name = "Atmospheric Technician action figure"
	icon_state = "atmos"
	toysay = "Glory to Atmosia!"

/obj/item/toy/figure/bartender
	name = "Bartender action figure"
	icon_state = "bartender"
	toysay = "Where is Pun Pun?"

/obj/item/toy/figure/borg
	name = "Cyborg action figure"
	icon_state = "borg"
	toysay = "I. LIVE. AGAIN."
	toysound = 'sound/voice/liveagain.ogg'

/obj/item/toy/figure/botanist
	name = "Botanist action figure"
	icon_state = "botanist"
	toysay = "Blaze it!"

/obj/item/toy/figure/captain
	name = "Captain action figure"
	icon_state = "captain"
	toysay = "Any heads of staff?"

/obj/item/toy/figure/cargotech
	name = "Cargo Technician action figure"
	icon_state = "cargotech"
	toysay = "For Cargonia!"

/obj/item/toy/figure/ce
	name = "Chief Engineer action figure"
	icon_state = "ce"
	toysay = "Wire the solars!"

/obj/item/toy/figure/chaplain
	name = "Chaplain action figure"
	icon_state = "chaplain"
	toysay = "Praise Space Jesus!"

/obj/item/toy/figure/chef
	name = "Chef action figure"
	icon_state = "chef"
	toysay = " I'll make you into a burger!"

/obj/item/toy/figure/chemist
	name = "Chemist action figure"
	icon_state = "chemist"
	toysay = "Get your pills!"

/obj/item/toy/figure/clown
	name = "Clown action figure"
	icon_state = "clown"
	toysay = "Honk!"
	toysound = 'sound/items/bikehorn.ogg'

/obj/item/toy/figure/ian
	name = "Ian action figure"
	icon_state = "ian"
	toysay = "Arf!"

/obj/item/toy/figure/detective
	name = "Detective action figure"
	icon_state = "detective"
	toysay = "This airlock has grey jumpsuit and insulated glove fibers on it."

/obj/item/toy/figure/dsquad
	name = "Death Squad Officer action figure"
	icon_state = "dsquad"
	toysay = "Kill em all!"

/obj/item/toy/figure/engineer
	name = "Engineer action figure"
	icon_state = "engineer"
	toysay = "Oh god, the singularity is loose!"

/obj/item/toy/figure/geneticist
	name = "Geneticist action figure"
	icon_state = "geneticist"
	toysay = "Smash!"

/obj/item/toy/figure/hop
	name = "Head of Personnel action figure"
	icon_state = "hop"
	toysay = "Giving out all access!"

/obj/item/toy/figure/hos
	name = "Head of Security action figure"
	icon_state = "hos"
	toysay = "Go ahead, make my day."

/obj/item/toy/figure/qm
	name = "Quartermaster action figure"
	icon_state = "qm"
	toysay = "Please sign this form in triplicate and we will see about geting you a welding mask within 3 business days."

/obj/item/toy/figure/janitor
	name = "Janitor action figure"
	icon_state = "janitor"
	toysay = "Look at the signs, you idiot."

/obj/item/toy/figure/lawyer
	name = "Lawyer action figure"
	icon_state = "lawyer"
	toysay = "My client is a dirty traitor!"

/obj/item/toy/figure/curator
	name = "Curator action figure"
	icon_state = "curator"
	toysay = "One day while..."

/obj/item/toy/figure/md
	name = "Medical Doctor action figure"
	icon_state = "md"
	toysay = "The patient is already dead!"

/obj/item/toy/figure/mime
	name = "Mime action figure"
	icon_state = "mime"
	toysay = "..."
	toysound = null

/obj/item/toy/figure/miner
	name = "Shaft Miner action figure"
	icon_state = "miner"
	toysay = "COLOSSUS RIGHT OUTSIDE THE BASE!"

/obj/item/toy/figure/ninja
	name = "Ninja action figure"
	icon_state = "ninja"
	toysay = "Oh god! Stop shooting, I'm friendly!"

/obj/item/toy/figure/wizard
	name = "Wizard action figure"
	icon_state = "wizard"
	toysay = "Ei Nath!"
	toysound = 'sound/magic/disintegrate.ogg'

/obj/item/toy/figure/rd
	name = "Research Director action figure"
	icon_state = "rd"
	toysay = "Blowing all of the borgs!"

/obj/item/toy/figure/roboticist
	name = "Roboticist action figure"
	icon_state = "roboticist"
	toysay = "Big stompy mechs!"
	toysound = 'sound/mecha/mechstep.ogg'

/obj/item/toy/figure/scientist
	name = "Scientist action figure"
	icon_state = "scientist"
	toysay = "I call toxins."
	toysound = 'sound/effects/explosionfar.ogg'

/obj/item/toy/figure/syndie
	name = "Syndicate Operative action figure"
	icon_state = "syndie"
	toysay = "Protect that fucking disk!"

/obj/item/toy/figure/inteq
	name = "Nuclear Inteq Operative action figure"
	icon_state = "inteq"
	toysay = "Get that fucking disk!"

/obj/item/toy/figure/prisoner
	name = "prisoner action figure"
	icon_state = "prisoner"
	toysay = "Riot!"

/obj/item/toy/figure/paramedic
	name = "paramedic action figure"
	icon_state = "paramedic"
	toysay = "Turn on your sensors."

/obj/item/toy/figure/secofficer
	name = "Security Officer action figure"
	icon_state = "secofficer"
	toysay = "I am the law!"
	toysound = 'sound/voice/complionator/dredd.ogg'

/obj/item/toy/figure/virologist
	name = "Virologist action figure"
	icon_state = "virologist"
	toysay = "The cure is potassium!"

/obj/item/toy/figure/warden
	name = "Warden action figure"
	icon_state = "warden"
	toysay = "Seventeen minutes for coughing at an officer!"


/obj/item/toy/dummy
	name = "ventriloquist dummy"
	desc = "Это манекен, манекен."
	icon = 'icons/obj/toys/toy.dmi'
	icon_state = "assistant"
	item_state = "doll"
	var/doll_name = "Dummy"

//Add changing looks when i feel suicidal about making 20 inhands for these.
/obj/item/toy/dummy/attack_self(mob/user)
	var/new_name = stripped_input(usr,"What would you like to name the dummy?","Input a name",doll_name,MAX_NAME_LEN)
	if(!new_name)
		return
	doll_name = new_name
	to_chat(user, "You name the dummy as \"[doll_name]\"")
	name = "[initial(name)] - [doll_name]"

/obj/item/toy/dummy/talk_into(atom/movable/A, message, channel, list/spans, datum/language/language)
	var/mob/M = A
	if (istype(M))
		M.log_talk(message, LOG_SAY, tag="dummy toy")

	say(message, language)
	return NOPASS

/obj/item/toy/dummy/GetVoice()
	return doll_name

/obj/item/toy/seashell
	name = "seashell"
	desc = "Пусть у тебя всегда будет ракушка в кармане и песок в ботинках. Что бы это ни значило."
	icon = 'icons/misc/beach.dmi'
	icon_state = "shell1"
	var/static/list/possible_colors = list("" =  2, COLOR_PURPLE_GRAY = 1, COLOR_OLIVE = 1, COLOR_PALE_BLUE_GRAY = 1, COLOR_RED_GRAY = 1)

/obj/item/toy/seashell/Initialize(mapload)
	. = ..()
	pixel_x = rand(-5, 5)
	pixel_y = rand(-5, 5)
	icon_state = "shell[rand(1,3)]"
	color = pickweight(possible_colors)
	setDir(pick(GLOB.cardinals))

/obj/item/toy/prizeball
	name = "prize ball"
	desc = "Игрушка игрушкой, а призовой шар может быть чем угодно! Это может быть даже игрушка!"
	icon = 'icons/obj/machines/arcade.dmi'
	icon_state = "prizeball_1"
	var/opening = 0
	var/possible_contents = list(/obj/effect/spawner/lootdrop/figure, /obj/effect/spawner/lootdrop/therapy, /obj/item/toy/syndicateballoon)

/obj/item/toy/prizeball/figure
	name = "Action Figure Capsule"
	desc = "Содержит одну фигурку!"
	possible_contents = list(/obj/effect/spawner/lootdrop/figure)

/obj/item/toy/prizeball/therapy
	name = "Therapy Doll Capsule"
	desc = "В комплект входит одна мягкая кукла для терапии."
	possible_contents = list(/obj/effect/spawner/lootdrop/therapy)

/obj/effect/spawner/lootdrop/figure
	name = "Random Action Figure"
	desc = "Это случайная игрушечная фигурка."
	icon = 'icons/obj/toy.dmi'
	icon_state = "nuketoy"

/obj/effect/spawner/lootdrop/figure/Initialize(mapload)
	loot = typecacheof(/obj/item/toy/figure)
	. = ..()

/obj/effect/spawner/lootdrop/therapy
	name = "Random Therapy Doll"
	desc = "Это случайная терапевтическая кукла."
	icon = 'icons/obj/toy.dmi'
	icon_state = "therapyred"

/obj/effect/spawner/lootdrop/therapy/Initialize(mapload)
	loot = typecacheof(/obj/item/toy/plush/therapy)
	. = ..()

/obj/item/toy/prizeball/New()
	..()
	icon_state = pick("prizeball_1","prizeball_2","prizeball_3")

/obj/item/toy/prizeball/attack_self(mob/user as mob)
	if(opening)
		return
	opening = 1
	playsound(loc, 'sound/items/bubblewrap.ogg', 30, TRUE)
	icon_state = "prizeconfetti"
	src.color = pick(GLOB.random_color_list)
	var/prize_inside = pick(possible_contents)
	spawn(10)
		user.temporarilyRemoveItemFromInventory(src)
		if(ispath(prize_inside,/obj/item/stack))
			var/amount = pick(5, 10, 15, 25, 50)
			new prize_inside(user.loc, amount)
		else
			new prize_inside(user.loc)
		qdel(src)

/obj/item/toy/prizeball/therapy
	name = "Therapy Doll Capsule"
	desc = "В комплект входит одна мягкая кукла для терапии."
	possible_contents = list(/obj/effect/spawner/lootdrop/therapy)

////////////////////
//money eater/maker//
////////////////////

/obj/item/gobbler
	name = "Coin Gobbler"
	desc = "Накормите его кредитами и активируйте его, получив шанс выплюнуть ДВОЙНУЮ сумму!"
	icon = 'icons/obj/plushes.dmi'
	icon_state = "debug"
	var/money = 0
	var/moneyeaten = 0
	var/cooldown = 0
	var/cooldowndelay = 20
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/gobbler/examine(mob/user)
	. = ..()
	. += "<span class='notice'>The Coin Gobbler holds [money] credits.</span>"

/obj/item/gobbler/attackby()
	return

/obj/item/gobbler/attack_self(mob/user)
	if(cooldown > world.time)
		return
	cooldown = world.time + cooldowndelay
	if (money<=0)
		to_chat(user, "<span class='notice'>The [src] has no money stored.</span>")
		return

	playsound(src.loc, 'sound/creatures/rattle.ogg', 10, 1)
	user.visible_message("<span class='notice'>[src]'s eyes start spinning! What will happen?</span>", \
		"<span class='notice'>You activate [src].</span>")
	sleep(10)

	if(prob(33*(777+moneyeaten-money)/777))
		playsound(src.loc, 'sound/arcade/win.ogg', 10, 1)
		user.visible_message("<span class='warning'>[src] cashes out! [user] starts spitting credits!</span>", \
		"<span class='notice'>[src] cashes out!</span>")
		var/obj/item/holochip/payout = new (user.drop_location(), money*2)
		payout.throw_at( get_step(loc,user.dir) ,3,1,user)
		moneyeaten-=money
		money=0
	else
		user.visible_message("<span class='notice'>[src] gobbles up all the money!</span>", \
		"<span class='notice'>[src] gobbles up all the money!</span>")
		moneyeaten+=money
		money=0
		playsound(src.loc, 'sound/machines/buzz-sigh.ogg', 10, 1)

/obj/item/gobbler/afterattack(atom/A, mob/user, proximity)
	. = ..()
	if(!proximity)
		return
	var/cash_money = 0

	if(istype(A, /obj/item/holochip))
		var/obj/item/holochip/HC = A
		cash_money = HC.get_item_credit_value()
	else if(istype(A, /obj/item/stack/spacecash))
		var/obj/item/stack/spacecash/SC = A
		cash_money = SC.get_item_credit_value()
	else if(istype(A, /obj/item/coin))
		var/obj/item/coin/CN = A
		cash_money = CN.get_item_credit_value()

	if (!cash_money)
		to_chat(user, "<span class='warning'>[src] spits out [A] as it is not worth anything!</span>")
		return
	money+=cash_money
	to_chat(user, "<span class='notice'>[src] quicky gobbles up [A], and the value goes up by [cash_money].</span>")
	qdel(A)
//BLUE MOON ADD
/obj/item/toy/desk
	name = "desk toy master"
	desc = "Родительский объект для настольных игрушек."
	icon = 'icons/obj/toy.dmi'
	layer = ABOVE_MOB_LAYER
	var/on = FALSE
	var/activation_sound = 'sound/effects/pop.ogg' // заменено на существующий звук

/obj/item/toy/desk/update_icon_state()
	icon_state = "[initial(icon_state)][on ? "-on" : ""]"

/obj/item/toy/desk/attack_self(mob/user)
	on = !on
	if(activation_sound)
		playsound(get_turf(src), activation_sound, 75, TRUE)
	update_icon()
	return TRUE

/obj/item/toy/desk/proc/rotate(mob/user)
	if(!user)
		return
	if(user.incapacitated() || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		to_chat(user, span_warning("Сейчас ты не можешь этого сделать!"))
		return
	dir = turn(dir, 270)
	to_chat(user, span_notice("Ты поворачиваешь [src.name]."))
	return TRUE

/obj/item/toy/desk/AltClick(mob/user)
	rotate(user)
	return TRUE


/obj/item/toy/desk/officetoy
	name = "office toy"
	desc = "Обычная настольная игрушка на базе микрофузии. Генерирует только магнетизм и скуку."
	icon_state = "desktoy"

/obj/item/toy/desk/dippingbird
	name = "dipping bird toy"
	desc = "Древний человек-птица-идол, которому поклонялись клерки и конторские жокеи."
	icon_state = "dippybird"

/obj/item/toy/desk/newtoncradle
	name = "Newton's cradle"
	desc = "Древняя настольная игрушка XXI века, демонстрирующая смертоносность сэра Исаака Ньютона."
	icon_state = "newtoncradle"
	var/sound_playing = FALSE

/obj/item/toy/desk/newtoncradle/attack_self(mob/user)
	on = !on
	update_icon()
	if(on && !sound_playing)
		sound_playing = TRUE
		playsound(get_turf(src), 'sound/effects/pop.ogg', 50, TRUE)
	else
		sound_playing = FALSE
	return TRUE


/obj/item/toy/desk/fan
	name = "office fan"
	desc = "Ваш самый большой фанат."
	icon_state = "fan"
	var/sound_playing = FALSE

/obj/item/toy/desk/fan/attack_self(mob/user)
	on = !on
	update_icon()
	if(on && !sound_playing)
		sound_playing = TRUE
		playsound(get_turf(src), 'sound/effects/pop.ogg', 60, TRUE)
	else
		sound_playing = FALSE
	return TRUE
//BLUE MOON END
