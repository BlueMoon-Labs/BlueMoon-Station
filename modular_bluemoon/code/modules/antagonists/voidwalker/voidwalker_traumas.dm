GLOBAL_LIST_EMPTY(nebula_vomits)

/datum/brain_trauma/voided
	name = "Voided"
	desc = "Пациент увидел тайны космоса и вернулся изменённым."
	scan_desc = "космический нейронный рисунок"
	gain_text = ""
	lose_text = ""
	resilience = TRAUMA_RESILIENCE_LOBOTOMY
	random_gain = FALSE
	var/stable = FALSE
	var/turf/last_solid_turf
	var/datum/action/cooldown/voided_glass/glass_action
	var/mutable_appearance/space_overlay

/datum/brain_trauma/voided/on_gain()
	. = ..()
	var/trait_source = REF(src)
	ADD_TRAIT(owner, TRAIT_MUTE, trait_source)
	if(stable)
		ADD_TRAIT(owner, TRAIT_RESISTLOWPRESSURE, trait_source)
		ADD_TRAIT(owner, TRAIT_RESISTCOLD, trait_source)
		glass_action = new(src)
		glass_action.Grant(owner)
	else
		ADD_TRAIT(owner, TRAIT_PACIFISM, trait_source)
		RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
		if(!isspaceturf(get_turf(owner)))
			last_solid_turf = get_turf(owner)
	if(ishuman(owner))
		var/mob/living/carbon/human/human = owner
		human.physiology.set_modifier(src, "voided", list("brute_mod" = 1.1))
	space_overlay = mutable_appearance('modular_bluemoon/icons/mob/simple/voidwalker.dmi', "voidwalker_transparent", -FLOAT_LAYER)
	space_overlay.color = pick("#00ccff", "#b12bff", "#28ff94", "#ff7597")
	space_overlay.alpha = 100
	owner.add_overlay(space_overlay)

/datum/brain_trauma/voided/on_lose()
	var/trait_source = REF(src)
	REMOVE_TRAIT(owner, TRAIT_MUTE, trait_source)
	REMOVE_TRAIT(owner, TRAIT_RESISTLOWPRESSURE, trait_source)
	REMOVE_TRAIT(owner, TRAIT_RESISTCOLD, trait_source)
	REMOVE_TRAIT(owner, TRAIT_PACIFISM, trait_source)
	UnregisterSignal(owner, COMSIG_MOVABLE_MOVED)
	QDEL_NULL(glass_action)
	owner.cut_overlay(space_overlay)
	space_overlay = null
	if(ishuman(owner))
		var/mob/living/carbon/human/human = owner
		if(human.physiology)
			human.physiology.remove_modifier(src, "voided")
	return ..()

/datum/brain_trauma/voided/on_life()
	. = ..()
	if(!stable && owner.stat != DEAD && isturf(owner.loc) && prob(2))
		new /obj/effect/decal/cleanable/vomit/nebula(get_turf(owner))
		to_chat(owner, span_warning("Вы откашливаете мерцающую туманность."))
	if(is_mining_level(owner.z))
		owner.adjustBruteLoss(1)

/datum/brain_trauma/voided/on_death()
	. = ..()
	if(is_mining_level(owner.z))
		qdel(src)

/datum/brain_trauma/voided/proc/on_moved(atom/source, atom/old_loc, direction, forced)
	SIGNAL_HANDLER
	var/turf/location = get_turf(owner)
	if(!location)
		return
	if(!isspaceturf(location))
		last_solid_turf = location
		return
	var/turf/destination = last_solid_turf || get_safe_random_station_turf() || get_turf(SSjob.get_last_resort_spawn_points())
	if(destination && !isspaceturf(destination))
		owner.forceMove(destination)
		to_chat(owner, span_warning("Пустота больше не пускает вас к себе."))

/datum/brain_trauma/voided/stable
	name = "Stable voided"
	scan_desc = "устойчивый космический нейронный рисунок"
	stable = TRUE

/datum/action/cooldown/voided_glass
	name = "Пройти сквозь стекло"
	desc = "За две секунды пройдите через соседнее окно. Стекло останется проницаемым ещё две секунды."
	icon_icon = 'modular_bluemoon/icons/mob/actions/actions_voidwalker.dmi'
	button_icon_state = "dash"
	check_flags = AB_CHECK_ALIVE | AB_CHECK_CONSCIOUS
	click_to_activate = TRUE
	cooldown_time = 2 SECONDS
	var/phasing = FALSE

/datum/action/cooldown/voided_glass/Activate(atom/target)
	if(phasing || !istype(target, /obj/structure/window) || !owner.Adjacent(target) || !isturf(owner.loc))
		return FALSE
	phasing = TRUE
	if(!do_after(owner, 2 SECONDS, target))
		phasing = FALSE
		return FALSE
	if(QDELETED(src) || QDELETED(owner))
		return FALSE
	var/turf/destination = get_step(owner, get_dir(owner, target) || target.dir)
	for(var/obj/structure/grille/grille in destination)
		if(grille.shock(owner, 100))
			phasing = FALSE
			return FALSE
	var/old_flags = owner.pass_flags
	owner.pass_flags |= PASSGLASS | PASSGRILLE
	var/success = owner.Move(destination)
	owner.pass_flags = old_flags
	if(success)
		target.AddComponent(/datum/component/voidwalker_glass, 2 SECONDS)
		StartCooldown()
	phasing = FALSE
	return success

/obj/effect/decal/cleanable/vomit/nebula
	name = "nebula"
	desc = "Клочок космоса, пульсирующий в такт далёким звёздам."
	icon_state = "vomitnebula_1"
	random_icon_states = list("vomitnebula_1", "vomitnebula_2", "vomitnebula_3", "vomitnebula_4")

/obj/effect/decal/cleanable/vomit/nebula/Initialize(mapload)
	. = ..()
	if(. == INITIALIZE_HINT_QDEL)
		return
	GLOB.nebula_vomits += src
	particles = new /particles/voidwalker/nebula

/obj/effect/decal/cleanable/vomit/nebula/Destroy()
	GLOB.nebula_vomits -= src
	return ..()
