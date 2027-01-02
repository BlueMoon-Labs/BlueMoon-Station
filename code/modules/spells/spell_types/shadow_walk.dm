/obj/effect/proc_holder/spell/targeted/shadowwalk
	name = "Shadow Walk"
	desc = "Позволяет беспрепятственно перемещаться в темноте."
	charge_max = 0
	clothes_req = NONE
	phase_allowed = 1
	selection_type = "range"
	range = -1
	include_user = 1
	cooldown_min = 0
	overlay = null
	action_icon = 'icons/mob/actions/actions_minor_antag.dmi'
	action_icon_state = "ninja_cloak"
	action_background_icon_state = "bg_alien"
	antimagic_allowed = TRUE

/obj/effect/proc_holder/spell/targeted/shadowwalk/cast(list/targets, mob/living/user = usr)
	var/obj/effect/dummy/phased_mob/shadow/shade = user.loc
	if(istype(shade))
		shade.end_jaunt()
		return
	var/turf/spot = get_turf(user)
	if(!spot || spot.get_lumcount() >= SHADOW_SPECIES_LIGHT_THRESHOLD)
		to_chat(user, span_warning("Здесь недостаточно темно!"))
		return
	var/atom/origin = user.loc
	user.SetAllImmobility(0)
	if(QDELETED(src) || QDELETED(user) || user.loc != origin)
		return
	user.setStaminaLoss(0, 0)
	if(QDELETED(src) || QDELETED(user) || user.loc != origin || get_turf(user) != spot)
		return
	shade = new(spot, user, src)
	if(!user.forceMove(shade) || QDELETED(user) || user.loc != shade)
		qdel(shade)
		return
	playsound(spot, 'sound/magic/ethereal_enter.ogg', 50, TRUE, -1)
	shade.visible_message(span_boldwarning("[user] растворяется в тени!"))

#define SHADOW_WALK_LIGHT_LIMIT 0.4

/obj/effect/dummy/phased_mob/shadow
	name = "darkness"
	icon = 'icons/effects/effects.dmi'
	icon_state = "nothing"
	density = FALSE
	anchored = TRUE
	invisibility = 60
	resistance_flags = LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	var/canmove = 1
	var/mob/living/jaunter

/obj/effect/dummy/phased_mob/shadow/Initialize(mapload, mob/living/walker, obj/effect/proc_holder/spell/targeted/shadowwalk/spell)
	. = ..()
	jaunter = walker
	if(spell)
		RegisterSignal(spell, COMSIG_PARENT_QDELETING, PROC_REF(on_spell_deleted))
	START_PROCESSING(SSobj, src)

/obj/effect/dummy/phased_mob/shadow/proc/on_spell_deleted()
	SIGNAL_HANDLER
	// При удалении тела его заклинания исчезают раньше, чем оно покидает contents.
	if(jaunter?.loc == src && QDELING(jaunter))
		QDEL_IN(src, 0)
		return
	qdel(src)

/obj/effect/dummy/phased_mob/shadow/Destroy()
	STOP_PROCESSING(SSobj, src)
	// Вне карты родитель не может высадить пассажира на тайл и удалит его вместе с оболочкой.
	if(!QDELETED(jaunter) && jaunter.loc == src && !get_turf(src))
		jaunter.moveToNullspace()
	jaunter = null
	// Родитель выпускает только оставшихся внутри, не возвращая тех, кто уже вышел.
	return ..()

/obj/effect/dummy/phased_mob/shadow/relaymove(mob/user, direction)
	if(user != jaunter || user.loc != src)
		return
	var/turf/destination = get_step(src, direction)
	if(!destination || isspaceturf(destination))
		to_chat(user, span_warning("Выходить в космос в таком виде опасно."))
		return
	forceMove(destination)
	if(!QDELETED(src))
		check_light_level()

/obj/effect/dummy/phased_mob/shadow/proc/check_light_level()
	var/turf/spot = get_turf(src)
	if(!spot || QDELETED(jaunter) || jaunter.loc != src)
		qdel(src)
		return
	var/light_amount = spot.get_lumcount()
	if(light_amount > SHADOW_WALK_LIGHT_LIMIT)
		end_jaunt(TRUE)
	else if(light_amount < SHADOW_WALK_LIGHT_LIMIT)
		jaunter.heal_overall_damage(1, 1)

/obj/effect/dummy/phased_mob/shadow/proc/end_jaunt(forced = FALSE)
	if(!QDELETED(jaunter) && jaunter.loc == src)
		if(forced)
			visible_message(span_boldwarning("Свет выдаёт [jaunter]!"))
		else
			visible_message(span_boldwarning("[jaunter] выходит из тени!"))
		playsound(get_turf(src), 'sound/magic/ethereal_exit.ogg', 50, TRUE, -1)
	qdel(src)

/obj/effect/dummy/phased_mob/shadow/process()
	check_light_level()

#undef SHADOW_WALK_LIGHT_LIMIT

/obj/effect/dummy/phased_mob/shadow/ex_act(severity, target, origin)
	return

/obj/effect/dummy/phased_mob/shadow/wave_ex_act(power, datum/wave_explosion/explosion, dir)
	return power

/obj/effect/dummy/phased_mob/shadow/bullet_act()
	return BULLET_ACT_FORCE_PIERCE

/obj/effect/dummy/phased_mob/shadow/singularity_act()
	return
