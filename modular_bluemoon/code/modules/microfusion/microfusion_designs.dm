// Все чертежи МКР лежат в общей категории "Weapons", чтобы отображаться
// в протолате и техфабе Службы Безопасности без отдельных категорий.

// Fabricator costs use CatcringeAss's units per sheet.
#define MICROFUSION_HALF_SHEET (MINERAL_MATERIAL_AMOUNT / 2)
#define MICROFUSION_SMALL_AMOUNT (MINERAL_MATERIAL_AMOUNT / 10)

// BASE FOR MCR DESIGNS
/datum/design/microfusion
	name = "Microfusion Part"
	build_type = PROTOLATHE
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	construction_time = 10 SECONDS
	category = list("Weapons")

// EMITTERS

/datum/design/microfusion/phase_emitter
	name = "Microfusion Phase Emitter"
	desc = "Ядро микрофузионной винтовки и источник ее лазерного луча."
	category = list("Weapons")

/datum/design/microfusion/phase_emitter/enhanced
	name = "Enhanced Microfusion Phase Emitter"
	desc = "Ядро микрофузионного лучевого оружия, создающее лазерный луч."
	id = "enhanced_microfusion_phase_emitter"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/silver = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_phase_emitter/enhanced

/datum/design/microfusion/phase_emitter/advanced
	name = "Advanced Microfusion Phase Emitter"
	id = "advanced_microfusion_phase_emitter"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/silver = MICROFUSION_HALF_SHEET,
		/datum/material/gold = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_phase_emitter/advanced

/datum/design/microfusion/phase_emitter/bluespace
	name = "Bluespace Microfusion Phase Emitter"
	id = "bluespace_microfusion_phase_emitter"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/silver = MICROFUSION_HALF_SHEET,
		/datum/material/gold = MICROFUSION_HALF_SHEET,
		/datum/material/diamond = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_phase_emitter/bluespace

// CELLS

/datum/design/microfusion/cell
	name = "Microfusion Cell"
	category = list("Weapons")

/datum/design/microfusion/cell/basic
	name = "Basic Microfusion Cell"
	desc = "Базовая микрофузионная энергоячейка ёмкостью 1200 MF и 1 точкой крепления."
	id = "basic_microfusion_cell"
	build_type = PROTOLATHE | AUTOLATHE
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_SMALL_AMOUNT * 2,
	)
	build_path = /obj/item/stock_parts/cell/microfusion
	category = list(
		"initial",
		"Security",
		"Weapons",
	)

/datum/design/microfusion/cell/enhanced
	name = "Enhanced Microfusion Cell"
	desc = "Улучшенная микрофузионная энергоячейка ёмкостью 1500 MF и 1 точкой крепления."
	id = "enhanced_microfusion_cell"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_SMALL_AMOUNT * 2,
		/datum/material/uranium = MICROFUSION_SMALL_AMOUNT * 2,
	)
	build_path = /obj/item/stock_parts/cell/microfusion/enhanced

/datum/design/microfusion/cell/advanced
	name = "Advanced Microfusion Cell"
	desc = "Усовершенствованная микрофузионная энергоячейка ёмкостью 1700 MF и 3 точками крепления."
	id = "advanced_microfusion_cell"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/gold = MICROFUSION_SMALL_AMOUNT * 3,
		/datum/material/silver = MICROFUSION_SMALL_AMOUNT * 3,
		/datum/material/glass = MICROFUSION_SMALL_AMOUNT * 3,
		/datum/material/uranium = MICROFUSION_SMALL_AMOUNT * 3,
	)
	build_path = /obj/item/stock_parts/cell/microfusion/advanced

/datum/design/microfusion/cell/bluespace
	name = "Bluespace Microfusion Cell"
	desc = "Блюспейс-микрофузионная энергоячейка ёмкостью 2000 MF и 4 точками крепления."
	id = "bluespace_microfusion_cell"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/gold = MICROFUSION_SMALL_AMOUNT * 3,
		/datum/material/glass = MICROFUSION_SMALL_AMOUNT * 3,
		/datum/material/diamond = MICROFUSION_SMALL_AMOUNT * 3,
		/datum/material/uranium = MICROFUSION_SMALL_AMOUNT * 3,
		/datum/material/titanium = MICROFUSION_SMALL_AMOUNT * 3,
		/datum/material/bluespace = MICROFUSION_SMALL_AMOUNT * 3,
	)
	build_path = /obj/item/stock_parts/cell/microfusion/bluespace

// CELL UPGRADES

/datum/design/microfusion/cell_attachment
	name = "Microfusion Cell Attachment"
	category = list("Weapons")

/datum/design/microfusion/cell_attachment/stabilising
	name = "Stabilising Microfusion Cell Attachment"
	desc = "Стабилизирует термоядерную реакцию внутри микрофузионных энергоячеек, предотвращая искрение при стрельбе и случайные выбросы радиации при совместном использовании с модулем самозарядки."
	id = "microfusion_cell_attachment_stabiliser"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/plasma = MICROFUSION_HALF_SHEET,
		/datum/material/silver = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_cell_attachment/stabiliser

/datum/design/microfusion/cell_attachment/overcapacity
	name = "Overcapacity Microfusion Cell Attachment"
	desc = "Модуль для микрофузионных энергоячеек, увеличивающий их ёмкость MF."
	id = "microfusion_cell_attachment_overcapacity"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/plasma = MICROFUSION_HALF_SHEET,
		/datum/material/gold = MINERAL_MATERIAL_AMOUNT * 4,
	)
	build_path = /obj/item/microfusion_cell_attachment/overcapacity

/datum/design/microfusion/cell_attachment/selfcharging
	name = "Self-Charging Microfusion Cell Attachment"
	desc = "Содержит небольшое количество бесконечно разлагающегося ядерного материала, что делает реакцию термоядерного синтеза самоподдерживающейся. ВНИМАНИЕ: Если не стабилизировать, может вызвать радиационные ожоги."
	id = "microfusion_cell_attachment_selfcharging"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/diamond = MICROFUSION_HALF_SHEET,
		/datum/material/uranium = MINERAL_MATERIAL_AMOUNT * 3,
		/datum/material/titanium = MINERAL_MATERIAL_AMOUNT * 3,
		/datum/material/bluespace = MINERAL_MATERIAL_AMOUNT,
	)
	build_path = /obj/item/microfusion_cell_attachment/selfcharging

/datum/design/microfusion/attachment
	name = "Microfusion Rifle Attachment"
	category = list("Weapons")

// RAIL MODS

/datum/design/microfusion/attachment/rail_slot
	name = "Microfusion Rail Slot Attachment"
	category = list("Weapons")

/datum/design/microfusion/attachment/rail_slot/rail
	name = "Microfusion Weapon Rail"
	desc = "Ручка для переноски с монтажной планкой для дополнительных приспособлений, например фонарика СБ и/или штыка."
	id = "microfusion_gun_attachment_rail"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/silver = MICROFUSION_HALF_SHEET,
		/datum/material/gold = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/rail

/datum/design/microfusion/attachment/rail_slot/scope
	name = "Microfusion Weapon Scope"
	desc = "Прицел. Вероятно, для микрофузионных оружейных платформ."
	id = "microfusion_gun_attachment_scope"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/silver = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/scope

// UNDERBARREL MODS

/datum/design/microfusion/attachment/underbarrel
	name = "Microfusion Underbarrel Slot Attachment"
	category = list("Weapons")

/datum/design/microfusion/attachment/underbarrel/grip
	name = "Microfusion Weapon Grip"
	desc = "Рукоятка. По всей видимости, для микрофузионных оружейных платформ."
	id = "microfusion_gun_attachment_grip"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/silver = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/grip

/datum/design/microfusion/attachment/underbarrel/heatsink
	name = "Phase Emitter Heatsink"
	desc = "Насадка-радиатор для вашего микрофузионного оружия. Значительно увеличивает охлаждающий потенциал."
	id = "microfusion_gun_attachment_heatsink"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/silver = MICROFUSION_HALF_SHEET,
		/datum/material/gold = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/heatsink

// BARREL MODS (there's a lot)

/datum/design/microfusion/attachment/barrel
	name = "Microfusion Barrel Slot Attachment"
	category = list("Weapons")

/datum/design/microfusion/attachment/barrel/disabler
	name = "Microfusion Disabler Module"
	desc = "Ствольный модуль, преобразующий лазер MCR-01 в дизейблерный луч нелетального действия."
	id = "microfusion_gun_attachment_disabler"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/silver = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/barrel/disabler

/datum/design/microfusion/attachment/barrel/suppressor
	name = "Suppressor Lens Attachment"
	desc = "Экспериментальная насадка для ствола, которая гасит звуковую волну излучателя, подавляя звук. Не делает сами лазеры более скрытными, так как они и есть лазеры."
	id = "microfusion_gun_attachment_suppressor"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/silver = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/barrel/suppressor

/datum/design/microfusion/attachment/barrel/honk
	name = "Bananium Phase Emitter \"Upgrade\""
	desc = "Превращает ваши лазеры в величайший инструмент для клоунады, когда-либо созданный. ХОНК!"
	id = "microfusion_gun_attachment_honk"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/bananium = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/barrel/honk

/datum/design/microfusion/attachment/barrel/lance
	name = "Lance Induction Carriage"
	desc = "Превращает оружие в марксманскую винтовку."
	id = "microfusion_gun_attachment_lance"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/diamond = MICROFUSION_HALF_SHEET,
		/datum/material/plasma = MICROFUSION_HALF_SHEET,
		/datum/material/bluespace = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/barrel/lance

// EMITTER UPGRADES (they're still barrel upgrades, though)

/datum/design/microfusion/attachment/barrel/scatter
	name = "Diffuser Microfusion Lens Attachment"
	desc = "Разделяет луч микрофузионного лазера, попадающий в линзу."
	id = "microfusion_gun_attachment_scatter"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/diamond = MICROFUSION_HALF_SHEET,
		/datum/material/silver = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/barrel/scatter

/datum/design/microfusion/attachment/barrel/scatter/max
	name = "Crystalline Diffuser Microfusion Lens Attachment"
	desc = "Еще больше расщепляет луч микрофузионного лазера, попадающий в линзу."
	id = "microfusion_gun_attachment_scattermax"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/diamond = MICROFUSION_HALF_SHEET,
		/datum/material/silver = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/barrel/scatter/max

/datum/design/microfusion/attachment/barrel/superheat
	name = "Superheating Phase Emitter Upgrade"
	desc = "Перегревает луч, вызывая возгорание целей."
	id = "microfusion_gun_attachment_superheat"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/diamond = MICROFUSION_HALF_SHEET,
		/datum/material/plasma = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/barrel/superheat

/datum/design/microfusion/attachment/barrel/hellfire
	name = "Hellfire Phase Emitter Upgrade"
	desc = "Перегревает луч, вызывая более серьезные раны и больший урон."
	id = "microfusion_gun_attachment_hellfire"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/diamond = MICROFUSION_HALF_SHEET,
		/datum/material/plasma = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/barrel/hellfire

/datum/design/microfusion/attachment/barrel/repeater
	name = "Repeating Phase Emitter Upgrade"
	desc = "Улучшает центральный фазовый излучатель, позволяя выпускать два луча подряд."
	id = "microfusion_gun_attachment_repeater"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/diamond = MICROFUSION_HALF_SHEET,
		/datum/material/bluespace = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/barrel/repeater

/datum/design/microfusion/attachment/barrel/repeater/penetrator
	name = "Focused Repeating Phase Emitter Upgrade"
	desc = "Улучшает центральный фазовый излучатель, позволяя выпускать два бронебойных луча подряд."
	id = "microfusion_gun_attachment_penetrator"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/diamond = MICROFUSION_HALF_SHEET,
		/datum/material/bluespace = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/barrel/repeater/penetrator

/datum/design/microfusion/attachment/barrel/xray
	name = "Phase Inverter Emitter Array"
	desc = "Экспериментальная технология инверсии центрального фазового излучателя, смещающая частоту волн в рентгеновский диапазон для прохождения сквозь твёрдые объекты. ВНИМАНИЕ: Фазовый излучатель очень быстро нагревается."
	id = "microfusion_gun_attachment_xray"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/diamond = MICROFUSION_HALF_SHEET,
		/datum/material/uranium = MICROFUSION_HALF_SHEET,
		/datum/material/bluespace = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/barrel/xray

// COSMETICS

/datum/design/microfusion/attachment/unique
	name = "Microfusion Cosmetic Attachment"
	category = list("Weapons")

/datum/design/microfusion/attachment/unique/rgb
	name = "Phase Emitter Spectrograph"
	desc = "Модуль для фазового излучателя, позволяющий регулировать цвет луча. Широко используется фракциями, сумевшими заполучить микрофузионное оружие, как визитная карточка или просто ради развлечения."
	id = "microfusion_gun_attachment_rgb"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/silver = MICROFUSION_HALF_SHEET,
		/datum/material/gold = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/rgb

/datum/design/microfusion/attachment/unique/camo_black
	name = "Black Camo Microfusion Frame"
	desc = "Модификация корпуса MCR-01, меняющая цвет оружия на чёрный."
	id = "microfusion_gun_attachment_black_camo"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/gold = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/camo

/datum/design/microfusion/attachment/unique/camo_nanotrasen
	name = "Nanotrasen Camo Microfusion Frame"
	desc = "Модификация корпуса MCR-01, меняющая цвет оружия на синий."
	id = "microfusion_gun_attachment_nt_camo"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/plasma = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/camo/nanotrasen

/datum/design/microfusion/attachment/unique/camo_syndicate
	name = "Blood Red Camo Microfusion Frame"
	desc = "Модификация корпуса MCR-01, меняющая цвет оружия на эффектный кроваво-красный."
	id = "microfusion_gun_attachment_syndi_camo"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/titanium = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/camo/syndicate

/datum/design/microfusion/attachment/unique/camo_bananium
	name = "Bananium Microfusion Frame"
	desc = "Модификация корпуса MCR-01, покрывающая оружие бананиумом."
	id = "microfusion_gun_attachment_honk_camo"
	materials = list(
		/datum/material/iron = MICROFUSION_HALF_SHEET,
		/datum/material/glass = MICROFUSION_HALF_SHEET,
		/datum/material/bananium = MICROFUSION_HALF_SHEET,
	)
	build_path = /obj/item/microfusion_gun_attachment/camo/honk

#undef MICROFUSION_HALF_SHEET
#undef MICROFUSION_SMALL_AMOUNT
