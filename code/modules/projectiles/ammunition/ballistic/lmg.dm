// 7.12x82mm (SAW)

/obj/item/ammo_casing/mm712x82
	name = "7.12x82mm bullet casing"
	desc = "Гильза от пули 7,12х82 мм."
	icon_state = "762-casing"
	caliber = "mm71282"
	projectile_type = /obj/item/projectile/bullet/mm712x82
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 500, /datum/material/titanium = 100)

/obj/item/ammo_casing/mm712x82/ap
	name = "7.12x82mm armor-piercing bullet casing"
	desc = "Пуля калибра 7,12х82 мм имеет закаленный сердечник, позволяющий пробивать бронированные цели."
	projectile_type = /obj/item/projectile/bullet/mm712x82_ap
	custom_materials = list(/datum/material/iron = 900, /datum/material/titanium = 450)

/obj/item/ammo_casing/mm712x82/hollow
	name = "7.12x82mm hollow-point bullet casing"
	desc = "Гильза пули калибра 7,12х82 мм предназначена для нанесения большего урона по небронированным целям."
	projectile_type = /obj/item/projectile/bullet/mm712x82_hp
	custom_materials = list(/datum/material/iron = 1200, /datum/material/titanium = 100)

/obj/item/ammo_casing/mm712x82/incen
	name = "7.12x82mm incendiary bullet casing"
	desc = "Гильза пули размером 7,12x82 мм имеет капсулу с химическим наполнением на кончике, которая при разрыве вступает в реакцию с атмосферой, образуя огненный шар, охватывающий цель пламенем."
	projectile_type = /obj/item/projectile/bullet/incendiary/mm712x82
	custom_materials = list(/datum/material/iron = 500, /datum/material/titanium = 100, /datum/material/plasma = 300)

/obj/item/ammo_casing/mm712x82/match
	name = "7.12x82mm match bullet casing"
	desc = "Гильза для пули 7,12x82 мм, изготовленная в соответствии с неизменно высокими стандартами, позволяет вам выполнять крутые трюки."
	projectile_type = /obj/item/projectile/bullet/mm712x82/match
	custom_materials = list(/datum/material/iron = 500, /datum/material/titanium = 100, /datum/material/plastic = 300)
