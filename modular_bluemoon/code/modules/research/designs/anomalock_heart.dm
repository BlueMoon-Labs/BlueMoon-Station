/datum/design/cybernetic_heart/anomalock
	name = "Voltaic Combat Cyberheart"
	desc = "Ультрасовременное киберсердце, изначально разработанное для использования отрядами убийц НаноТрейзен, но позже рассекреченное для обычных исследований. Вольтовическая технология позволяет сердцу поддерживать тело в вертикальном положении в тяжелых обстоятельствах, а также перенаправлять аномальную энергию потока, чтобы полностью защитить пользователя от ударов и электромагнитных импульсов. Ничего не делает без ядра аномалии потока."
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
