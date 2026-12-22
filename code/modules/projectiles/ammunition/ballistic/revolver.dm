// .357 (Syndie Revolver)

/obj/item/ammo_casing/a357
	name = ".357 bullet casing"
	desc = "Гильза от пули .357."
	caliber = "357"
	projectile_type = /obj/item/projectile/bullet/a357
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 1200)

/obj/item/ammo_casing/a357/ap
	name = ".357 armor-piercing bullet casing"
	desc = "Гильза бронебойной пули калибра .357."
	projectile_type = /obj/item/projectile/bullet/a357/ap
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 1200, /datum/material/titanium = 600)

/obj/item/ammo_casing/a357/match
	name = ".357 match bullet casing"
	desc = "Гильза для пули калибра .357, изготовленная по высочайшим стандартам."
	projectile_type = /obj/item/projectile/bullet/a357/match
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 1200, /datum/material/plastic = 600)

/obj/item/ammo_casing/a357/dumdum
	name = ".357 DumDum bullet casing"
	desc = "Гильза от пули .357. Использование этих боеприпасов будет считаться военным преступлением в вашем регионе."
	projectile_type = /obj/item/projectile/bullet/a357/dumdum
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 2400)

/// 12.7x55mm (The Central Requiem) — отдельный калибр, не .357
/obj/item/ammo_casing/a357/requiem
	name = "12.7x55mm bullet casing"
	desc = "Гильза для тяжелого револьверного патрона 12,7х55 мм, выпущенная для «Реквиема»."
	caliber = "12.7x55mm"
	projectile_type = /obj/item/projectile/bullet/a357/requiem
	can_be_printed = FALSE

// 7.62x38mmR (Nagant Revolver)

/obj/item/ammo_casing/n762
	name = "7.62x38mmR bullet casing"
	desc = "Гильза от пули 7,62x38 ммR."
	caliber = "n762"
	projectile_type = /obj/item/projectile/bullet/n762
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 1200)

// .38 (Detective's Gun)

/obj/item/ammo_casing/c38
	name = ".38 rubber bullet casing"
	desc = "Резиновая гильза от пули калибра .38."
	caliber = "38"
	projectile_type = /obj/item/projectile/bullet/c38/rubber
	harmful = FALSE
	can_be_printed = TRUE
	custom_materials = list(/datum/material/glass = 800)

/obj/item/ammo_casing/c38/lethal
	name = ".38 bullet casing"
	desc = "Гильза от пули .38."
	projectile_type = /obj/item/projectile/bullet/c38
	can_be_printed = TRUE
	custom_materials = list(/datum/material/iron = 800)

/obj/item/ammo_casing/c38/trac
	name = ".38 TRAC bullet casing"
	desc = "Гильза от пули .38 \"TRAC\"."
	projectile_type = /obj/item/projectile/bullet/c38/trac
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 800, /datum/material/uranium = 200)

/obj/item/ammo_casing/c38/hotshot
	name = ".38 Hot Shot bullet casing"
	desc = "Гильза от пули .38 Hot Shot."
	caliber = "38"
	projectile_type = /obj/item/projectile/bullet/c38/hotshot
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 800, /datum/material/plasma = 200)

/obj/item/ammo_casing/c38/iceblox
	name = ".38 Iceblox bullet casing"
	desc = "Гильза от пули .38 Iceblox."
	caliber = "38"
	projectile_type = /obj/item/projectile/bullet/c38/iceblox
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/glass = 800, /datum/material/plasma = 200)

/obj/item/ammo_casing/c38/match
	name = ".38 Match bullet casing"
	desc = "Гильза для пули .38, изготовленная по высочайшим стандартам."
	projectile_type = /obj/item/projectile/bullet/c38/match
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 800, /datum/material/plastic = 200)

/obj/item/ammo_casing/c38/match/bouncy
	name = ".38 Rubber bullet casing"
	desc = "Резиновая гильза для пули калибра .38, изготовленная по высочайшим стандартам."
	projectile_type = /obj/item/projectile/bullet/c38/match/bouncy
	harmful = FALSE
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 800, /datum/material/plastic = 600)

/obj/item/ammo_casing/c38/dumdum
	name = ".38 DumDum bullet casing"
	desc = "Гильза от пули .38 ДумДум."
	projectile_type = /obj/item/projectile/bullet/c38/dumdum
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 1600)

//.45-70 GOVT (Gunslinger's Derringer)

/obj/item/ammo_casing/g4570
	name= ".45-70 Govt bullet casing"
	desc = "Чрезвычайно редкая гильза от пули калибра .45-70 Govt."
	caliber = "45-70g"
	projectile_type = /obj/item/projectile/bullet/g4570
	can_be_printed = FALSE
