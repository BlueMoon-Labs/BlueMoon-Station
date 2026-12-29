/datum/quirk/succubus
	name = "Суккуб"
	desc = "Ваш голод может быть утолен только семенем. (И молоком, если вы также Инкуб.)"
	value = 0
	organ_layout = list(ORGAN_SLOT_SUCCUBUS_GLAND = /obj/item/organ/accessory/periodic/diet/succubus)

/obj/item/organ/accessory/periodic/diet/succubus
	name = "succubus gland"
	desc = "Позволяет получать питательные вещества из семени и подавляет жажду."
	slot = ORGAN_SLOT_SUCCUBUS_GLAND
	granted_traits = list(TRAIT_SUCCUBUS, TRAIT_NO_PROCESS_FOOD, TRAIT_NOTHIRST)
	nutrition_by_family = list(
		/datum/reagent/consumable/semen = 1,
		/datum/reagent/consumable/ethanol/cum_in_a_hot_tub/semen = 0.5,
	)
