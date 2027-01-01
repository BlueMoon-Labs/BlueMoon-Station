///Плазме меч
/obj/item/melee/transforming/plasmasword
	name = "Plasma Sword"
	desc = "Клинок из чистой плазмы разогретой от двух до девяти тысяч градусов по желанию владельца. Силовой модуль выполненный в виде рукояти разогревает газ и поддерживает его форму сильнейшим магнитным полем. Кажется таких клинков не выпускали со времён открытия световых мечей."
	icon_state = "psword_2k"
	icon_state_on = "psword_2k_on"
	icon = 'modular_bluemoon/Ren/Icons/Obj/misc.dmi'
	lefthand_file = 'modular_bluemoon/Ren/Icons/Mob/inhand_l.dmi'
	righthand_file = 'modular_bluemoon/Ren/Icons/Mob/inhand_r.dmi'
	armour_penetration = MELEE_AP_ANTAGONIST
	force_on = 35
	damtype = "brute"
	throwforce_on = 20
	force = 3
	throwforce = 5
	hitsound = "swing_hit" //it starts deactivated plasma_hit
	hitsound_on = 'modular_bluemoon/Ren/Sound/4.111.ogg'
	transform_on_sound = 'modular_bluemoon/Ren/Sound/2.1.ogg'
	transform_off_sound = 'modular_bluemoon/Ren/Sound/2.1.ogg'
	attack_verb_off = list("tapped", "poked")
	throw_speed = 3
	throw_range = 5
	sharpness = SHARP_EDGED
	embedding = list("embed_chance" = 75, "impact_pain_mult" = 10)
	block_chance = 50
	item_flags = NEEDS_PERMIT | ITEM_CAN_PARRY
	block_parry_data = /datum/block_parry_data/energy_sword
	light_color = "#FF3900"
	var/safe = 0

	unique_reskin = list(
		"Red safe" = list(icon_state_on = "psword_2k_alt_on", icon_state = "psword_2k_alt", safe = 1),
		"Blue" = list(icon_state = "psword_2k", icon_state_on = "psword_12k_on", light_color = "#20214f, "),
		"Blue safe" = list(icon_state = "psword_2k_alt", icon_state_on = "psword_12k_alt_on", light_color = "#20214f", safe = 1),
		"Lavender" = list(icon_state = "psword_2k", icon_state_on = "psword_15k_on", light_color = "a2a2d0"),
		"Lavender safe" = list(icon_state = "psword_2k_alt", icon_state_on = "psword_15k_alt_on", light_color = "a2a2d0", safe = 1)
	)

/obj/item/melee/transforming/plasmasword/transform_weapon(mob/living/user, supress_message_text)
	. = ..()
	if(.)
		if(active)
			START_PROCESSING(SSobj, src)
			set_light(3)
			do_sparks(3, TRUE, src)
		else
			STOP_PROCESSING(SSobj, src)
			set_light(0)

/obj/item/melee/transforming/plasmasword/transform_weapon(mob/living/user, supress_message_text)
	. = ..()
	if(active)
		AddElement(/datum/element/sword_point)
	else
		RemoveElement(/datum/element/sword_point)

/obj/item/melee/transforming/plasmasword/run_block(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, final_block_chance, list/block_return)
	if(!active)
		return NONE
	if(is_energy_reflectable_projectile(object) && (attack_type & ATTACK_TYPE_PROJECTILE) && prob(50))
		owner.visible_message("<span class='danger'>[owner] just melted bullet in air!</span>")
		playsound(src, pick('modular_bluemoon/Ren/Sound/plasma_hit.ogg'), 75, 1)
		var/turf/owner_turf = get_turf(owner)
		new /obj/effect/decal/cleanable/plasma(drop_location(owner_turf))
		new /obj/effect/temp_visual/scythe_block(owner_turf)
		block_return[BLOCK_RETURN_REDIRECT_METHOD] = REDIRECT_METHOD_RETURN_TO_SENDER
		return BLOCK_SUCCESS | BLOCK_REDIRECTED | BLOCK_SHOULD_REDIRECT
	return ..()

/obj/item/melee/transforming/energy/sword/on_active_parry(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, list/block_return, parry_efficiency, parry_time)
	. = ..()
	if(parry_efficiency >= 100)		// perfect parry
		block_return[BLOCK_RETURN_REDIRECT_METHOD] = REDIRECT_METHOD_RETURN_TO_SENDER
		. |= BLOCK_SHOULD_REDIRECT


//Плазма коса
/obj/item/plasmascythe
	parent_type = /obj/item/dualsaber
	name = "plasma axe"
	icon_state = "plasma_axealt"	// Прошло голосование за смену спрайта с аниме косы на топор
	var/icon_state_on = "plasma_axealt_on"
	icon = 'modular_bluemoon/Ren/Icons/Obj/misc.dmi'
	lefthand_file = 'modular_bluemoon/Ren/Icons/Mob/64_64_l.dmi'
	righthand_file =  'modular_bluemoon/Ren/Icons/Mob/64_64_r.dmi'
	inhand_x_dimension = -2
	inhand_y_dimension = -2
	heat = 300
	hitsound_on = 'modular_bluemoon/Ren/Sound/4.111.ogg'
	light_color = "#FF3900"
	possible_colors = null
	can_hack = FALSE
	unique_reskin = list(
		"scythe" = list(name = "plasma scythe", icon_state_on = "plasma_scythe_on", icon_state = "plasma_scythe", light_color = "#FF3900" ), // Прошло голосование за смену спрайта с аниме косы на топор
		"old axe" = list(icon_state_on = "plasma_axe_on", light_color = "#FF3900", icon_state = "plasma_axe" ),
		"12000 kelvin scythe" = list(icon_state_on = "plasma_scythe_blue_on", icon_state = "plasma_scythe", light_color = "#20214f" ),
		"30000 kelvin scythe" = list(icon_state_on = "plasma_scythe_green_on", icon_state = "plasma_scythe", light_color = "#1c542d" )
	)

/obj/effect/temp_visual/scythe_block
	name = "scythe block"
	desc = "Мерцающий плазменный клинок."
	icon = 'modular_bluemoon/Ren/Icons/Obj/misc.dmi'
	layer = FLY_LAYER
	light_range = 2
	duration = 5
	light_color = "#ff9900"
	color = "#ff9900"
	var/number

/obj/effect/temp_visual/scythe_block/blue
	color = "#20214f"
	light_color = "#20214f"

/obj/effect/temp_visual/scythe_block/green
	color = "#1c542d"
	light_color = "#1c542d"

/obj/effect/temp_visual/scythe_block/Initialize(mapload)
	. = ..()
	if(!number)
		number = rand(3)
	icon_state = "deflect[number]"


/obj/item/plasmascythe/on_active_parry(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, list/block_return, parry_efficiency, parry_time)
	. = ..()
	if(parry_efficiency >= 90)
		block_return[BLOCK_RETURN_REDIRECT_METHOD] = REDIRECT_METHOD_RETURN_TO_SENDER
		. |= BLOCK_SHOULD_REDIRECT

/obj/item/plasmascythe/run_block(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, final_block_chance, list/block_return)
	. = ..()
	if(. & BLOCK_REDIRECTED)
		owner.visible_message("<span class='danger'>[owner] отражает луч в воздухе!</span>")
		playsound(src, 'modular_bluemoon/Ren/Sound/plasma_hit.ogg', 75, TRUE)
		var/turf/owner_turf = get_turf(owner)
		if(icon_state == "plasma_scythe_on" || icon_state == "plasma_axe_on" )
			new /obj/effect/temp_visual/scythe_block(owner_turf)
		if(icon_state == "plasma_scythe_blue_on")
			new /obj/effect/temp_visual/scythe_block/blue(owner_turf)
		if(icon_state == "plasma_scythe_green_on")
			new /obj/effect/temp_visual/scythe_block/green(owner_turf)
		new /obj/effect/decal/cleanable/plasma((owner_turf))

/obj/item/plasmascythe/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded=3, force_wielded=45, \
					wieldsound='modular_bluemoon/Ren/Sound/2.1.ogg', unwieldsound='modular_bluemoon/Ren/Sound/2.1.ogg')

/obj/item/plasmascythe/on_wield(obj/item/source, mob/living/carbon/user)
	// SIGNAL_HANDLER наследуется от /obj/item/dualsaber/proc/on_wield.
	. = ..()
	if(. & COMPONENT_TWOHANDED_BLOCK_WIELD)
		return
	hitsound = hitsound_on
	heat = 3800
	do_sparks(5, TRUE, src)

/obj/item/plasmascythe/on_unwield(obj/item/source, mob/living/carbon/user)
	// SIGNAL_HANDLER наследуется от /obj/item/dualsaber/proc/on_unwield.
	. = ..()
	heat = initial(heat)

/obj/item/plasmascythe/update_icon_state()
	if(wielded)
		icon_state = icon_state_on
		clean_blood()
		return
	icon_state = initial(icon_state)
	if(icon_state_on == "plasma_axe_on")
		icon_state = "plasma_axe"
	else if(icon_state_on == "plasma_scythe_on" || icon_state_on == "plasma_scythe_blue_on" || icon_state_on == "plasma_scythe_green_on")
		icon_state = "plasma_scythe"
	clean_blood()

/obj/item/plasmascythe/toy
	name = "Toy Plasma Scythe"
	desc = "Дешевая пластиковая копия плазменной косы. Реалистичные огни и звуки! Возраст от 8 лет и старше."
	force = 0
	throwforce = 0
	heat = 0
	armour_penetration = 0
	block_parry_data = null
	attack_verb = list("attacked", "struck", "hit")
	total_mass_on = TOTAL_MASS_TOY_SWORD
	sharpness = SHARP_NONE
	wound_bonus = 0
	bare_wound_bonus = 0
	always_reskinnable = TRUE
	unique_reskin = list(
		"scythe" = list(name = "plasma scythe", icon_state_on = "plasma_scythe_on", icon_state = "plasma_scythe", light_color = "#FF3900" ), // Прошло голосование за смену спрайта с аниме косы на топор
		"old axe" = list(icon_state_on = "plasma_axe_on", light_color = "#FF3900", icon_state = "plasma_axe" ),
		"12000 kelvin scythe" = list(icon_state_on = "plasma_scythe_blue_on", icon_state = "plasma_scythe", light_color = "#20214f" ),
		"30000 kelvin scythe" = list(icon_state_on = "plasma_scythe_green_on", icon_state = "plasma_scythe", light_color = "#1c542d" )
	)

/obj/item/plasmascythe/toy/ComponentInitialize()
	AddComponent(/datum/component/two_handed, force_unwielded=0, force_wielded=0, \
					wieldsound='modular_bluemoon/Ren/Sound/2.1.ogg', unwieldsound='modular_bluemoon/Ren/Sound/2.1.ogg')
	if(islist(unique_reskin) && length(unique_reskin))
		AddElement(/datum/element/object_reskinning)

/obj/item/plasmascythe/toy/run_block(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, final_block_chance, list/block_return)
	return BLOCK_NONE
