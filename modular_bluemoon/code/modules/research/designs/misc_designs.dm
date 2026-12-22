/datum/design/roller_normal
	name = "Roller bed"
	desc = "Сложенная роликовая кровать, которую можно переносить."
	id = "normal_roller_bed"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 4000)
	build_path = /obj/item/roller
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL|DEPARTMENTAL_FLAG_SECURITY

/datum/design/roller_heavy
	name = "Heavy roller bed"
	desc = "Сложенная роликовая кровать, которую можно переносить. Может использоваться для перемещения тяжелых космонавтов и космических вульфов."
	id = "heavy_roller_bed"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 8000)
	build_path = /obj/item/roller/heavy
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL|DEPARTMENTAL_FLAG_SECURITY

/datum/design/roller_stasis
	name = "Stasis roller bed"
	desc = "Сложенная роликовая кровать с функцией стазиса, которую можно переносить."
	id = "stasis_roller_bed"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 4000, /datum/material/glass = 400, /datum/material/silver = 2000)
	build_path = /obj/item/roller/stasis
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL|DEPARTMENTAL_FLAG_SECURITY

/datum/design/nanite_protector
	name = "Nanite Protector"
	desc = "Экспериментальный инжектор, содержащий серую массу непонятного происхождения. При попадании в организм она необратимо меняет клетки и перестраивает структуры, не давая им взаимодействовать с нанитами. Использование более одного раза не несет эффекта."
	id = "nanite_protector"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 600, /datum/material/glass = 200, /datum/material/plasma = 2000, /datum/material/silver = 1000, /datum/material/gold = 1000, /datum/material/diamond = 300)
	build_path = /obj/item/reagent_containers/hypospray/medipen/nanite_protector
	category = list("Medical Designs")

/datum/design/blast_control
	name = "Blast Door Controller"
	id = "blast_control"
	build_type = AUTOLATHE | PROTOLATHE
	materials = list(/datum/material/iron = 50, /datum/material/glass = 50)
	build_path = /obj/item/assembly/control
	category = list("initial", "Electronics")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/janicart_uprgade_omni
	name = "(janicart) vacuum + floor buffer Upgrade"
	desc = "Двойное улучшение, которое можно прикрепить к транспортным средствам."
	id = "omni_janicart"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 6000, /datum/material/glass = 400, /datum/material/silver = 500)
	build_path = /obj/item/janicart_upgrade/omni
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/adv_mop_uprgade_cleaner
	name = "(advanced mop) cleaner modification"
	desc = "Обновление для продвинутой швабры"
	id = "adv_mop_cleaner"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 8000, /datum/material/glass = 1500, /datum/material/silver = 2000, /datum/material/gold = 2000, /datum/material/diamond = 2000)
	build_path = /obj/item/advanced_mop_upgrade/cleaner
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/adv_mop_uprgade_charge
	name = "(advanced mop) charge modification"
	desc = "Обновление для продвинутой швабры"
	id = "adv_mop_charge"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2000, /datum/material/silver = 1000, /datum/material/gold = 1000)
	build_path = /obj/item/advanced_mop_upgrade/charge_rate
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/adv_mop_uprgade_light
	name = "(advanced mop) light modification"
	desc = "Обновление для продвинутой швабры"
	id = "adv_mop_light"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 5000)
	build_path = /obj/item/advanced_mop_upgrade/light
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/adv_mop_uprgade_capacity
	name = "(advanced mop) capacity modification"
	desc = "Обновление для продвинутой швабры"
	id = "adv_mop_capacity"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 10000, /datum/material/glass = 5000)
	build_path = /obj/item/advanced_mop_upgrade/capacity
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/adv_mop_uprgade_reach
	name = "(advanced mop) reach modification"
	desc = "Обновление для продвинутой швабры"
	id = "adv_mop_reach"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 6000, /datum/material/glass = 400, /datum/material/silver = 500)
	build_path = /obj/item/advanced_mop_upgrade/reach
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE
