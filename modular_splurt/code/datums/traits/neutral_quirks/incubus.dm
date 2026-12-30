/datum/quirk/incubus
	name = "Инкуб"
	desc = "Ваш голод может быть утолен только молоком. (И семенем, если вы также Суккуб.)"
	value = 0
	organ_grants = list(ORGAN_SLOT_INCUBUS_GLAND = /obj/item/organ/accessory/periodic/diet/incubus)

/obj/item/organ/accessory/periodic/diet/incubus
	name = "incubus gland"
	desc = "Позволяет получать питательные вещества из молока и подавляет жажду."
	slot = ORGAN_SLOT_INCUBUS_GLAND
	granted_traits = list(TRAIT_INCUBUS, TRAIT_NO_PROCESS_FOOD, TRAIT_NOTHIRST)
	nutrition_by_family = list(/datum/reagent/consumable/milk = 1.5)

/obj/item/organ/accessory/periodic/diet/incubus/nutrition_rules(mob/living/carbon/body)
	. = ..()
	if(!HAS_TRAIT(body, TRAIT_FAT))
		. |= NUTRITION_SKIP_DIGESTION
	if(HAS_TRAIT(body, TRAIT_SUCCUBUS))
		. |= NUTRITION_HIDE_FULLNESS
