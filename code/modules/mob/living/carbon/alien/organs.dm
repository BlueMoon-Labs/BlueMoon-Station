/obj/item/organ/alien
	icon_state = "xgibmid2"
	food_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/toxin/acid = 10)
	var/list/alien_powers = list()
	organ_flags = ORGAN_NO_SPOIL|ORGAN_EDIBLE

/obj/item/organ/alien/Initialize(mapload)
	. = ..()
	for(var/index in 1 to length(alien_powers))
		var/power_type = alien_powers[index]
		alien_powers[index] = new power_type(src)
	RegisterSignal(src, COMSIG_ORGAN_REMOVED, PROC_REF(revoke_powers))

/obj/item/organ/alien/Destroy()
	if(owner)
		Remove(TRUE)
	QDEL_LIST(alien_powers)
	return ..()

/obj/item/organ/alien/Insert(mob/living/carbon/body, special, drop_if_replaced)
	. = ..()
	if(!. || !installed_in(body))
		return FALSE
	for(var/obj/effect/proc_holder/alien/power as anything in alien_powers)
		if(!QDELETED(power) && !(power in body.abilities))
			body.AddAbility(power)
		if(!installed_in(body))
			return FALSE

/obj/item/organ/alien/proc/revoke_powers()
	SIGNAL_HANDLER
	var/mob/living/carbon/body = owner
	if(!body)
		return
	for(var/obj/effect/proc_holder/alien/power as anything in alien_powers)
		if(!QDELETED(power) && (power in body.abilities))
			body.RemoveAbility(power)

/obj/item/organ/alien/plasmavessel
	name = "plasma vessel"
	icon_state = "plasma"
	w_class = WEIGHT_CLASS_NORMAL
	zone = BODY_ZONE_CHEST
	slot = ORGAN_SLOT_PLASMA_VESSEL
	alien_powers = list(/obj/effect/proc_holder/alien/plant, /obj/effect/proc_holder/alien/transfer)
	food_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/toxin/plasma = 10)

	installed_signals = list(
		COMSIG_CARBON_STATUS_TAB = PROC_REF(show_plasma),
		COMSIG_CARBON_PLASMA_STORAGE = PROC_REF(offer_storage),
		COMSIG_LIVING_XENO_CAPABILITIES = PROC_REF(on_xeno_capabilities),
	)
	var/datum/body_store/plasma/storage
	var/initial_plasma = 100
	var/max_plasma = 250
	var/heal_rate = 5
	var/plasma_rate = 10

/obj/item/organ/alien/plasmavessel/large
	name = "large plasma vessel"
	icon_state = "plasma_large"
	w_class = WEIGHT_CLASS_BULKY
	initial_plasma = 200
	max_plasma = 500
	plasma_rate = 15

/obj/item/organ/alien/plasmavessel/large/queen
	plasma_rate = 20

/obj/item/organ/alien/plasmavessel/small
	name = "small plasma vessel"
	icon_state = "plasma_small"
	w_class = WEIGHT_CLASS_SMALL
	initial_plasma = 100
	max_plasma = 150
	plasma_rate = 5

/obj/item/organ/alien/plasmavessel/small/tiny
	name = "tiny plasma vessel"
	icon_state = "plasma_tiny"
	w_class = WEIGHT_CLASS_TINY
	max_plasma = 100
	alien_powers = list(/obj/effect/proc_holder/alien/transfer)

/obj/item/organ/alien/plasmavessel/Initialize(mapload)
	. = ..()
	storage = new(src, initial_plasma, max_plasma, PROC_REF(installed_owner))

/obj/item/organ/alien/plasmavessel/Destroy()
	QDEL_NULL(storage)
	return ..()

/obj/item/organ/alien/plasmavessel/proc/offer_storage(mob/living/carbon/body, list/offers)
	SIGNAL_HANDLER
	if(storage?.connected_to(body))
		offers |= storage

/obj/item/organ/alien/plasmavessel/proc/show_plasma(mob/living/carbon/body, list/lines)
	SIGNAL_HANDLER
	if(storage?.connected_to(body))
		lines += "Запас плазмы: [storage.amount]/[storage.capacity]"

/obj/item/organ/alien/plasmavessel/proc/on_xeno_capabilities(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(installed_in(body))
		return XENO_USE_NEST | XENO_RESIST_NEST | XENO_OPEN_EGGS

/obj/item/organ/alien/plasmavessel/on_life()
	. = ..()
	var/mob/living/carbon/body = owner
	if(!. || !installed_in(body))
		return
	if(!(locate(/obj/structure/alien/weeds) in body.loc))
		body.adjustPlasma(plasma_rate * 0.1)
		return
	if(body.health >= body.maxHealth)
		body.adjustPlasma(plasma_rate)
		return
	var/healing = isalien(body) ? heal_rate : heal_rate * 0.2
	body.adjustPlasma(plasma_rate * 0.5)
	if(installed_in(body))
		body.adjustBruteLoss(-healing)
	if(installed_in(body))
		body.adjustFireLoss(-healing)
	if(installed_in(body))
		body.adjustOxyLoss(-healing)
	if(installed_in(body))
		body.adjustCloneLoss(-healing)
	if(installed_in(body) && body.blood_volume && body.blood_volume < BLOOD_VOLUME_NORMAL)
		body.adjust_integration_blood(5)

/obj/item/organ/alien/plasmavessel/Insert(mob/living/carbon/body, special, drop_if_replaced)
	. = ..()
	if(. && isalien(body))
		var/mob/living/carbon/alien/alien = body
		alien.updatePlasmaDisplay()
	return . && installed_in(body)

/obj/item/organ/alien/plasmavessel/Remove(special)
	. = ..()
	var/mob/living/carbon/alien/alien = .
	if(istype(alien) && !QDELETED(alien))
		alien.updatePlasmaDisplay()

#define QUEEN_DEATH_DEBUFF_DURATION (4 MINUTES)

/obj/item/organ/alien/hivenode
	name = "hive node"
	icon_state = "hivenode"
	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_HIVE_NODE
	w_class = WEIGHT_CLASS_TINY
	alien_powers = list(/obj/effect/proc_holder/alien/whisper)
	installed_signals = list(
		COMSIG_LIVING_XENO_CAPABILITIES = PROC_REF(on_xeno_capabilities),
		COMSIG_CARBON_QUEEN_DIED = PROC_REF(queen_death),
		COMSIG_CARBON_HIVE_RECOVERY = PROC_REF(on_recovery),
	)
	var/datum/organ_task/recent_queen_death

/obj/item/organ/alien/hivenode/Insert(mob/living/carbon/body, special, drop_if_replaced)
	. = ..()
	if(!.)
		return FALSE
	body.grant_factions(src, ROLE_ALIEN)
	return installed_in(body)

/obj/item/organ/alien/hivenode/Remove(special)
	clear_queen_death(FALSE)
	return ..()

/obj/item/organ/alien/hivenode/proc/on_xeno_capabilities(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(installed_in(body))
		return XENO_HIVE_NODE | (recent_queen_death ? XENO_HIVE_DISCONNECTED : NONE)

/obj/item/organ/alien/hivenode/proc/queen_death(mob/living/carbon/body, mob/living/carbon/alien/humanoid/royal/queen/queen)
	SIGNAL_HANDLER
	if(!installed_in(body) || body.stat == DEAD || body == queen || body.training_origin != queen.training_origin)
		return
	QDEL_NULL(recent_queen_death)
	recent_queen_death = while_installed(CALLBACK(src, PROC_REF(clear_queen_death)), QUEEN_DEATH_DEBUFF_DURATION)
	if(isalien(body))
		to_chat(body, span_userdanger("Ваша королева погибла!"))
		to_chat(body, span_danger("Вас пронзает мучительная боль. Мысли путаются, связь с ульем обрывается."))
		body.emote("roar")
		if(installed_in(body))
			body.Stun(20 SECONDS)
	else if(ishuman(body))
		to_chat(body, span_danger("Голова раскалывается, к горлу подступает тошнота. Вы больше не слышите улей!"))
		body.emote("scream")
		if(installed_in(body))
			body.DefaultCombatKnockdown(10 SECONDS)
	if(!installed_in(body) || !recent_queen_death)
		return
	body.jitteriness += 30
	body.confused += 30
	body.stuttering += 30
	body.throw_alert("alien_noqueen", /atom/movable/screen/alert/alien_vulnerable)

/obj/item/organ/alien/hivenode/proc/on_recovery(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(installed_in(body))
		clear_queen_death(FALSE)

/obj/item/organ/alien/hivenode/proc/clear_queen_death(notify = TRUE)
	if(!recent_queen_death)
		return
	QDEL_NULL(recent_queen_death)
	if(QDELETED(owner))
		return
	if(notify)
		to_chat(owner, span_noticealien("Боль от гибели королевы утихает. Вы снова слышите улей."))
	owner.clear_alert("alien_noqueen")

#undef QUEEN_DEATH_DEBUFF_DURATION

/obj/item/organ/alien/resinspinner
	name = "resin spinner"
	icon_state = "stomach-x"
	zone = BODY_ZONE_PRECISE_MOUTH
	slot = ORGAN_SLOT_RESIN_SPINNER
	alien_powers = list(/obj/effect/proc_holder/alien/resin)
	installed_signals = list(COMSIG_LIVING_XENO_CAPABILITIES = PROC_REF(on_xeno_capabilities))
	var/resin_capabilities = XENO_SPIN_RESIN

/obj/item/organ/alien/resinspinner/proc/on_xeno_capabilities(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(installed_in(body))
		return resin_capabilities


/obj/item/organ/alien/acid
	name = "acid gland"
	icon_state = "acid"
	zone = BODY_ZONE_PRECISE_MOUTH
	slot = ORGAN_SLOT_ACID_GLAND
	alien_powers = list(/obj/effect/proc_holder/alien/acid)


/obj/item/organ/alien/neurotoxin
	name = "neurotoxin gland"
	icon_state = "neurotox"
	zone = BODY_ZONE_PRECISE_MOUTH
	slot = ORGAN_SLOT_NEUROTOXIN_GLAND
	alien_powers = list(/obj/effect/proc_holder/alien/neurotoxin)


/obj/item/organ/alien/eggsac
	name = "egg sac"
	icon_state = "eggsac"
	zone = BODY_ZONE_PRECISE_GROIN
	slot = ORGAN_SLOT_EGG_SAC
	w_class = WEIGHT_CLASS_BULKY
	alien_powers = list(/obj/effect/proc_holder/alien/lay_egg)
