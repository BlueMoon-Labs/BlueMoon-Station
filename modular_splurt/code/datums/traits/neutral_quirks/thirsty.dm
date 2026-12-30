/datum/quirk/thirsty
	name = "Жаждущий"
	desc = "Вам необычайно хочется пить. Приходится пить в два раза больше, чем обычно."
	value = 0
	flavor_quirk = TRUE
	gain_text = span_danger("Вы начинаете испытывать жажду гораздо быстрее.")
	lose_text = span_notice("Ваша повышенная тяга к воде начинает угасать.")
	medical_record_text = "Пациент сообщает, что пьет в два раза больше жидкости в день, чем обычно для его вида."
	organ_grants = list(ORGAN_SLOT_THIRST_GLAND = /obj/item/organ/accessory/thirst)

/obj/item/organ/accessory/thirst
	name = "osmotic gland"
	desc = "Железа удваивает потребность в воде."
	slot = ORGAN_SLOT_THIRST_GLAND
	thirst_multiplier = 2
