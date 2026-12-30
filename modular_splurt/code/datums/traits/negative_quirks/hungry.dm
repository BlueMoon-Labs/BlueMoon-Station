// Small issue with this. If the quirk holder has NO_HUNGER or NO_THIRST, this trait can still be taken and they will still get the benefits of it.
// It's unlikely that someone will be both, especially at round start, but vampirism makes me wary of having these separate.
/datum/quirk/hungry
	name = "Бездонный Желудок"
	desc = "В вас быстрее просыпаются голод и жажда. Необходимо есть и пить в два раза больше."
	value = -1
	flavor_quirk = TRUE
	gain_text = span_danger("Вы хотите есть и пить чаще.")
	lose_text = span_notice("Жор идёт на спад.")
	medical_record_text = "Пациенту требуется вдвое большее количество еды, по сравнению с типичным представителем их вида."
	organ_grants = list(ORGAN_SLOT_HUNGER_GLAND = /obj/item/organ/accessory/hunger)

/obj/item/organ/accessory/hunger
	name = "metabolic gland"
	desc = "Железа удваивает расход питательных веществ."
	slot = ORGAN_SLOT_HUNGER_GLAND
	hunger_multiplier = 2
