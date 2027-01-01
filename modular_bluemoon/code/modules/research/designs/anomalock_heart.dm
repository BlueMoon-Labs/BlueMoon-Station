/datum/design/cybernetic_heart/anomalock
	name = "Voltaic Combat Cyberheart"
	desc = "Ультрасовременное киберсердце, изначально разработанное для эскадронов смерти НаноТрейзен, но позже рассекреченное для обычных исследований. Электрическая технология позволяет сердцу удерживать носителя на ногах даже в критических ситуациях, а перенаправление энергии потоковой аномалии полностью защищает его от ударов током и электромагнитных импульсов. Без ядра потоковой аномалии не работает."
	id = "cybernetic_heart_anomalock"
	construction_time = 50
	materials = list(
		/datum/material/iron = 500,
		/datum/material/glass = 500,
		/datum/material/titanium = 500,
		/datum/material/diamond = 100,
	)
	build_path = /obj/item/organ/heart/cybernetic/anomalock
	category = list("Cybernetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE
