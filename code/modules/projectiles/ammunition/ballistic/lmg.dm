// 7.12x82mm (SAW)

/obj/item/ammo_casing/mm712x82
	name = "7.12x82mm bullet casing"
	desc = "Патрон калибра 7,12х82 мм."
	icon_state = "762-casing"
	caliber = "mm71282"
	projectile_type = /obj/item/projectile/bullet/mm712x82
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 500, /datum/material/titanium = 100)

/obj/item/ammo_casing/mm712x82/ap
	name = "7.12x82mm armor-piercing bullet casing"
	desc = "Патрон калибра 7,12х82 мм с пулей с закалённым сердечником для пробития бронированных целей."
	projectile_type = /obj/item/projectile/bullet/mm712x82_ap
	custom_materials = list(/datum/material/iron = 900, /datum/material/titanium = 450)

/obj/item/ammo_casing/mm712x82/hollow
	name = "7.12x82mm hollow-point bullet casing"
	desc = "Патрон калибра 7,12х82 мм, предназначенный для нанесения повышенного урона небронированным целям."
	projectile_type = /obj/item/projectile/bullet/mm712x82_hp
	custom_materials = list(/datum/material/iron = 1200, /datum/material/titanium = 100)

/obj/item/ammo_casing/mm712x82/incen
	name = "7.12x82mm incendiary bullet casing"
	desc = "Патрон калибра 7,12x82 мм с химической капсулой на кончике пули. При разрушении капсулы её содержимое реагирует с атмосферой, создавая огненный шар и окутывая цель пламенем."
	projectile_type = /obj/item/projectile/bullet/incendiary/mm712x82
	custom_materials = list(/datum/material/iron = 500, /datum/material/titanium = 100, /datum/material/plasma = 300)

/obj/item/ammo_casing/mm712x82/match
	name = "7.12x82mm match bullet casing"
	desc = "Патрон калибра 7,12x82 мм, изготовленный по неизменно высоким стандартам. С таким можно выполнять эффектные трюковые выстрелы."
	projectile_type = /obj/item/projectile/bullet/mm712x82/match
	custom_materials = list(/datum/material/iron = 500, /datum/material/titanium = 100, /datum/material/plastic = 300)
