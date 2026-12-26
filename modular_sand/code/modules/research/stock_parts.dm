//Rating 5

/obj/item/stock_parts/capacitor/giga
	name = "giga capacitor"
	desc = "Конденсатор повышенной ёмкости, усовершенствованный благодаря прорыву ксенобиологии в области накопления энергии. Используется при создании различных устройств."
	icon = 'modular_bluemoon/icons/obj/stock_parts.dmi'
	icon_state = "giga_capacitor"
	rating = 5
	custom_materials = list(/datum/material/iron=50, /datum/material/glass=50)

/obj/item/stock_parts/scanning_module/unilatera_triphasic
	name = "unilatera triphasic scanning module"
	desc = "Компактный трехфазный сканирующий модуль со сверхвысоким разрешением, выполненный с использованием блюспейс-сжатия и плазменного фазового сдвига. Используется в конструкции некоторых устройств."
	icon = 'modular_bluemoon/icons/obj/stock_parts.dmi'
	icon_state = "unilatera_triphasic_scan_module"
	rating = 5
	custom_materials = list(/datum/material/iron=50, /datum/material/glass=20)

/obj/item/stock_parts/manipulator/atto
	name = "atto-manipulator"
	desc = "Крошечный манипулятор, сочетающий плазменные и инопланетные технологии для максимально эффективной работы. Используется при создании некоторых устройств."
	icon = 'modular_bluemoon/icons/obj/stock_parts.dmi'
	icon_state = "atto_mani"
	rating = 5
	custom_materials = list(/datum/material/iron=30)

/obj/item/stock_parts/micro_laser/super_quadultra
	name = "super-quad-ultra micro-laser"
	icon = 'modular_bluemoon/icons/obj/stock_parts.dmi'
	icon_state = "super_quadultra_micro_laser"
	desc = "Крошечный лазер, используемый в некоторых устройствах. Тончайшая фокусировка луча и высокая мощность достигнуты благодаря прорывам в ксенобиологии и блюспейс-накопителях."
	rating = 5
	custom_materials = list(/datum/material/iron=10, /datum/material/glass=20)

/obj/item/stock_parts/matter_bin/darkmatter
	name = "dark-matter bin"
	desc = "Контейнер, предназначенный для хранения сжатого вещества, ожидающего восстановления."
	icon = 'modular_bluemoon/icons/obj/stock_parts.dmi'
	icon_state = "dark_matter_bin"
	rating = 5
	custom_materials = list(/datum/material/iron=80)

// Makeshift stock parts, manages to be worse than the default ones

/obj/item/stock_parts/matter_bin/makeshift
	name = "Makeshift matter bin"
	desc = "Какая-то грубая металлическая коробка."
	rating = 0.5

/obj/item/stock_parts/manipulator/makeshift
	name = "makeshift-manipulator"
	desc = "Металлическое устройство с грубой электромагнитной катушкой, сделанной из кабеля."
	rating = 0.5
