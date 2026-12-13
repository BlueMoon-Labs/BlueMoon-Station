/obj/item/singularityhammer
	name = "singularity hammer"
	desc = "The pinnacle of close combat technology, the hammer harnesses the power of a miniaturized singularity to deal crushing blows."
	icon_state = "singularity_hammer0"
	lefthand_file = 'icons/mob/inhands/weapons/hammers_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/hammers_righthand.dmi'
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BACK
	force = 5
	throwforce = 15
	throw_range = 1
	w_class = WEIGHT_CLASS_HUGE
	armor_type = /datum/armor/singularityhammer
	resistance_flags = FIRE_PROOF | ACID_PROOF
	force_string = "LORD SINGULOTH HIMSELF"
	total_mass = TOTAL_MASS_MEDIEVAL_WEAPON
	var/charged = 5
	var/wielded = FALSE // track wielded status on item

/obj/item/singularityhammer/New()
	..()
	RegisterSignal(src, COMSIG_TWOHANDED_WIELD, PROC_REF(on_wield))
	RegisterSignal(src, COMSIG_TWOHANDED_UNWIELD, PROC_REF(on_unwield))
	START_PROCESSING(SSobj, src)

/obj/item/singularityhammer/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_multiplier=4, icon_wielded="singularity_hammer1")

/// triggered on wield of two handed item
/obj/item/singularityhammer/proc/on_wield(obj/item/source, mob/user)
	wielded = TRUE

/// triggered on unwield of two handed item
/obj/item/singularityhammer/proc/on_unwield(obj/item/source, mob/user)
	wielded = FALSE

/obj/item/singularityhammer/update_icon_state()
	icon_state = "singularity_hammer0"

/obj/item/singularityhammer/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/singularityhammer/process()
	if(charged < 5)
		charged++
	return

#define SINGULARITY_VORTEX_RADIUS 5
#define SINGULARITY_VORTEX_STEPS 3

/proc/singularity_vortex(turf/center, mob/exempt = null, physical_targets_only = FALSE)
	if(!center)
		return
	// У волчка под импульс попадает и тот, кто держит его в момент срабатывания.
	var/list/targets = physical_targets_only ? range(SINGULARITY_VORTEX_RADIUS, center) : orange(SINGULARITY_VORTEX_RADIUS, center)
	for(var/atom/movable/target in targets)
		if(QDELETED(target) || target == exempt)
			continue
		if(physical_targets_only)
			if(target.anchored || target.move_resist == INFINITY || !isturf(target.loc))
				continue
			if(!isliving(target) && (!isobj(target) || iseffect(target) || isprojectile(target)))
				continue
		if(ishuman(target))
			var/mob/living/carbon/human/human = target
			if(human.has_active_magboots())
				continue
			human.apply_effect(2 SECONDS, EFFECT_KNOCKDOWN)
		else if(target.anchored)
			continue
		for(var/step_index in 1 to SINGULARITY_VORTEX_STEPS)
			if(QDELETED(target) || !isturf(target.loc) || target.z != center.z || target.loc == center)
				break
			if(!step_towards(target, center))
				break

#undef SINGULARITY_VORTEX_RADIUS
#undef SINGULARITY_VORTEX_STEPS

/obj/item/singularityhammer/afterattack(atom/A as mob|obj|turf|area, mob/user, proximity)
	. = ..()
	if(!proximity)
		return
	if(wielded)
		if(charged == 5)
			charged = 0
			if(istype(A, /mob/living/))
				var/mob/living/Z = A
				Z.take_bodypart_damage(20,0)
			playsound(user, 'sound/weapons/marauder.ogg', 50, 1)
			var/turf/target = get_turf(A)
			singularity_vortex(target, user)

/obj/item/mjollnir
	name = "Mjolnir"
	desc = "A weapon worthy of a god, able to strike with the force of a lightning bolt. It crackles with barely contained energy."
	icon_state = "mjollnir0"
	lefthand_file = 'icons/mob/inhands/weapons/hammers_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/hammers_righthand.dmi'
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BACK
	force = 5
	throwforce = 30
	throw_range = 7
	w_class = WEIGHT_CLASS_HUGE
	total_mass = TOTAL_MASS_MEDIEVAL_WEAPON
	var/wielded = FALSE // track wielded status on item

/obj/item/mjollnir/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_TWOHANDED_WIELD, PROC_REF(on_wield))
	RegisterSignal(src, COMSIG_TWOHANDED_UNWIELD, PROC_REF(on_unwield))

/obj/item/mjollnir/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_multiplier=5, icon_wielded="mjollnir1", attacksound="sparks")

/// triggered on wield of two handed item
/obj/item/mjollnir/proc/on_wield(obj/item/source, mob/user)
	wielded = TRUE

/// triggered on unwield of two handed item
/obj/item/mjollnir/proc/on_unwield(obj/item/source, mob/user)
	wielded = FALSE

/obj/item/mjollnir/update_icon_state()
	icon_state = "mjollnir0"

/obj/item/mjollnir/proc/shock(mob/living/target)
	target.Stun(10)
	target.DefaultCombatKnockdown(90)
	var/datum/effect_system/lightning_spread/s = new /datum/effect_system/lightning_spread
	s.set_up(5, 1, target.loc)
	s.start()
	target.visible_message("<span class='danger'>[target.name] was shocked by [src]!</span>", \
		"<span class='userdanger'>You feel a powerful shock course through your body sending you flying!</span>", \
		"<span class='italics'>You hear a heavy electrical crack!</span>")
	var/atom/throw_target = get_edge_target_turf(target, get_dir(src, get_step_away(target, src)))
	target.throw_at(throw_target, 200, 4)
	return

/obj/item/mjollnir/attack(mob/living/M, mob/user)
	..()
	if(wielded)
		shock(M)

/obj/item/mjollnir/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	. = ..()
	if(isliving(hit_atom))
		shock(hit_atom)
