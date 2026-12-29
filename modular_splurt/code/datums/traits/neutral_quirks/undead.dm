/datum/quirk/undead
	name = "Не-мёртвый"
	desc = "Ваше тело, будь то аномальное или просто отказывающееся умирать, действительно стало нежитью. Из-за этого вы испытываете сильный голод."
	value = 2
	mob_trait = TRAIT_UNDEAD
	organ_layout = list(ORGAN_SLOT_UNDEAD_GLAND = /obj/item/organ/accessory/periodic/undead)

/datum/quirk/undead/can_grant_organs(mob/living/carbon/body)
	// Смешанные биотипы и раньше могли получить этот квирк.
	return body.mob_biotypes != MOB_ROBOTIC

/obj/item/organ/accessory/periodic/undead
	name = "necrotic gland"
	desc = "Поддерживает в теле признаки нежити и усиливает голод и жажду."
	icon_state = "blacktumor"
	slot = ORGAN_SLOT_UNDEAD_GLAND
	granted_traits = list(
		TRAIT_STABLEHEART, TRAIT_EASYDISMEMBER, TRAIT_VIRUSIMMUNE, TRAIT_RADIMMUNE,
		TRAIT_FAKEDEATH, TRAIT_NOSOFTCRIT, TRAIT_NOPULSE, TRAIT_NOBREATH,
	)
	hunger_multiplier = 1.8
	thirst_multiplier = 1.8
	var/added_biotype = FALSE

/obj/item/organ/accessory/periodic/undead/apply_effects(mob/living/carbon/body)
	. = ..()
	if(!effects_applied || QDELETED(src) || owner != body)
		return
	RegisterSignal(body, COMSIG_SPECIES_GAIN, PROC_REF(restore_biotype))
	restore_biotype(body, body.dna?.species)

/obj/item/organ/accessory/periodic/undead/proc/restore_biotype(mob/living/carbon/body, datum/species/form)
	SIGNAL_HANDLER
	if(owner != body || !effects_applied || QDELETED(body) || body.dna?.species != form)
		return
	if(form?.inherent_biotypes & MOB_UNDEAD)
		added_biotype = FALSE
	else if(!(body.mob_biotypes & MOB_UNDEAD))
		body.mob_biotypes |= MOB_UNDEAD
		added_biotype = TRUE

/obj/item/organ/accessory/periodic/undead/remove_effects(mob/living/carbon/body)
	UnregisterSignal(body, COMSIG_SPECIES_GAIN)
	if(added_biotype && !(body.dna?.species?.inherent_biotypes & MOB_UNDEAD))
		body.mob_biotypes &= ~MOB_UNDEAD
	added_biotype = FALSE
	body.set_screwyhud(SCREWYHUD_NONE, src)
	return ..()

/obj/item/organ/accessory/periodic/undead/process_body(mob/living/carbon/body)
	body.set_screwyhud(SCREWYHUD_HEALTHY, src)
