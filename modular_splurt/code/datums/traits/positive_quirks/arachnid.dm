/datum/quirk/arachnid
	name = "Арахнид"
	desc = "Добавляет физическую паутинную железу для плетения паутины и коконов. Извлечение или отказ железы лишают этой возможности. У арахнидов этот орган уже есть."
	value = 1
	medical_record_text = "Пациент попытался покрыть комнату паутиной, заявляя, что \"делает гнездо\"."
	mob_trait = TRAIT_ARACHNID
	flavor_quirk = TRUE
	gain_text = span_notice("Вы чувствуете работу паутинной железы.")
	lose_text = span_notice("Ваша анатомия больше не поддерживает дополнительную паутинную железу.")
	organ_grants = list(ORGAN_SLOT_SPINNERET = /obj/item/organ/spinneret)
