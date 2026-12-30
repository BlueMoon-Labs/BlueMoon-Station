/datum/quirk/breathless
	name = "Недышащий"
	desc = "Благодаря генной инженерии, технологиям или магии блюспейса вам больше не нужен воздух для жизнедеятельности. Это также означает, что проведение таких жизненно важных манипуляций, как искусственное дыхание, станет невозможным."
	value = 3
	medical_record_text = "Биологические показатели пациента свидетельствуют об отсутствии необходимости в дыхании."
	gain_text = span_notice("Вам больше не нужно дышать.")
	lose_text = span_notice("Вам нужно снова дышать...")
	organ_grants = list(ORGAN_SLOT_RESPIRATORY_GLAND = /obj/item/organ/accessory/respiratory)

/obj/item/organ/accessory/respiratory
	name = "respiratory gland"
	desc = "Железа позволяет организму обходиться без дыхания."
	slot = ORGAN_SLOT_RESPIRATORY_GLAND
	granted_traits = list(TRAIT_NOBREATH)
