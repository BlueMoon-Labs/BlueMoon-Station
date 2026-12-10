/obj/item/clothing/head/helmet/skull/cosmic
	name = "cosmic skull"
	desc = "За стеклянными глазницами пульсируют далёкие звёзды. Вглядитесь в них."
	icon = 'modular_bluemoon/icons/obj/weapons/voidwalker_items.dmi'
	icon_state = "cosmic_skull_charged"
	light_range = 3
	light_color = "#CC00CC"
	var/uses = 1
	var/being_used = FALSE

/obj/item/clothing/head/helmet/skull/cosmic/attack_self(mob/user)
	if(!uses || being_used || !ishuman(user))
		return
	being_used = TRUE
	to_chat(user, span_notice("Вы вглядываетесь в пустые глазницы..."))
	if(!do_after(user, 10 SECONDS, src) || !uses)
		being_used = FALSE
		return
	var/mob/living/carbon/human/human = user
	if(human.has_trauma_type(/datum/brain_trauma/voided/stable))
		var/obj/item/void_eater/weapon = new(get_turf(user))
		var/free_hand
		for(var/hand_index in human.get_empty_held_indexes())
			if(human.can_put_in_hand(weapon, hand_index))
				free_hand = hand_index
				break
		if(!free_hand || !human.put_in_hand(weapon, free_hand))
			qdel(weapon)
			being_used = FALSE
			to_chat(user, span_warning("Для отростка нужна свободная действующая рука."))
			return
	else
		human.cure_trauma_type(/datum/brain_trauma/voided, TRAUMA_RESILIENCE_ABSOLUTE)
		human.gain_trauma(/datum/brain_trauma/voided/stable)
	uses--
	icon_state = "cosmic_skull_drained"
	set_light(0)
	being_used = FALSE
	to_chat(user, span_notice("Перед вами открывается целый мир."))

/obj/item/void_eater
	name = "void eater"
	desc = "Искажённый отросток, способный рассечь и плоть, и стекло."
	icon = 'modular_bluemoon/icons/obj/weapons/voidwalker_items.dmi'
	icon_state = "tentacle"
	item_state = "tentacle"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/antag/voidwalker_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/antag/voidwalker_righthand.dmi'
	force = 25
	armour_penetration = 35
	item_flags = ABSTRACT | DROPDEL
	resistance_flags = INDESTRUCTIBLE | ACID_PROOF | FIRE_PROOF | LAVA_PROOF
	w_class = WEIGHT_CLASS_HUGE
	hitsound = 'sound/weapons/bladeslice.ogg'
	wound_bonus = -30
	sharpness = SHARP_EDGED

/obj/item/void_eater/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, HAND_REPLACEMENT_TRAIT)

/obj/item/void_eater/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	if(proximity_flag && istype(target, /obj/structure/window))
		var/obj/structure/window/window = target
		window.AddComponent(/datum/component/voidwalker_glass, 5 SECONDS)

/obj/structure/window/fulltile/voidwalker
	name = "void-smeared window"
	desc = "По ту сторону этого стекла видны только звёзды. В нём ничего не отражается."
	max_integrity = 75
	color = "#642a94"

/// Timed deformation belongs to the glass, so it also ends if the walker dies.
/datum/component/voidwalker_glass
	dupe_mode = COMPONENT_DUPE_UNIQUE_PASSARGS
	var/restore_timer
	var/restore_at
	var/was_dense
	var/was_blocking_exit

/datum/component/voidwalker_glass/Initialize(duration)
	if(!isstructure(parent))
		return COMPONENT_INCOMPATIBLE
	var/obj/structure/glass = parent
	was_dense = glass.density
	glass.density = FALSE
	glass.add_filter("voidwalker_deform", 1, list("type" = "wave", "size" = 2, "x" = 1))
	if(istype(glass, /obj/structure/window))
		was_blocking_exit = glass.blocks_exit_checks
		glass.blocks_exit_checks = FALSE
		glass.air_update_turf(TRUE)
	restore_at = world.time + duration
	restore_timer = addtimer(CALLBACK(src, PROC_REF(restore)), duration, TIMER_STOPPABLE)

/datum/component/voidwalker_glass/InheritComponent(datum/component/new_component, i_am_original, duration)
	if(!i_am_original)
		return
	restore_at = max(restore_at, world.time + duration)
	deltimer(restore_timer)
	restore_timer = addtimer(CALLBACK(src, PROC_REF(restore)), restore_at - world.time, TIMER_STOPPABLE)

/datum/component/voidwalker_glass/proc/restore()
	qdel(src)

/datum/component/voidwalker_glass/Destroy()
	deltimer(restore_timer)
	if(!QDELETED(parent))
		var/obj/structure/glass = parent
		var/obj/structure/grille/grille = glass
		glass.density = was_dense && !(istype(grille) && grille.broken)
		glass.remove_filter("voidwalker_deform")
		if(istype(glass, /obj/structure/window))
			glass.blocks_exit_checks = was_blocking_exit
			glass.air_update_turf(TRUE)
	return ..()

/obj/effect/voidwalker_particles
	name = "cosmic distortion"
	icon = null
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	anchored = TRUE

/obj/effect/voidwalker_particles/Initialize(mapload)
	. = ..()
	particles = new /particles/voidwalker
	QDEL_IN(src, 10 SECONDS)

/particles/voidwalker
	icon = 'modular_bluemoon/icons/effects/particles/voidwalker.dmi'
	icon_state = list("kidnap_1" = 1, "kidnap_2" = 1, "kidnap_3" = 2)
	width = 100
	height = 300
	count = 100
	spawning = 3
	lifespan = 1.5 SECONDS
	fade = 1 SECONDS
	velocity = list(0, 0.4, 0)
	position = generator("sphere", 12, 12, NORMAL_RAND)
	drift = generator("sphere", 0, 1, NORMAL_RAND)
	friction = 0.2
	gravity = list(0, 0.1)
	grow = 0.05

/particles/voidwalker/nebula
	icon_state = list("void_1" = 1, "void_2" = 5)
	spawning = 1
	lifespan = 3 SECONDS
	fade = 2 SECONDS
	velocity = list(0, 0.1, 0)
	position = generator("sphere", 6, 6, NORMAL_RAND)
	drift = generator("sphere", 0, 0.05, NORMAL_RAND)
	friction = 0.1
	gravity = list(0, 0.5)
