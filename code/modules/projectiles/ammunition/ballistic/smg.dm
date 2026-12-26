// 4.6x30mm (Autorifles)

/obj/item/ammo_casing/c46x30mm
	name = "4.6x30mm bullet casing"
	desc = "Патрон калибра 4,6х30 мм."
	caliber = "4.6x30mm"
	projectile_type = /obj/item/projectile/bullet/c46x30mm
	can_be_printed = TRUE
	custom_materials = list(/datum/material/iron = 400)

/obj/item/ammo_casing/c46x30mm/ap
	name = "4.6x30mm armor-piercing bullet casing"
	desc = "Патрон калибра 4,6х30 мм с бронебойной пулей."
	projectile_type = /obj/item/projectile/bullet/c46x30mm/ap
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 400, /datum/material/titanium = 100)

/obj/item/ammo_casing/c46x30mm/inc
	name = "4.6x30mm incendiary bullet casing"
	desc = "Патрон калибра 4,6х30 мм с зажигательной пулей."
	projectile_type = /obj/item/projectile/bullet/incendiary/c46x30mm
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 400, /datum/material/plasma = 100)

// .45 (M1911 + C20r)

/obj/item/ammo_casing/c45
	name = ".45 bullet rubber casing" // BLUEMOON CHANGE adding "rubber" to name
	desc = "Патрон калибра .45."
	icon = 'modular_bluemoon/icons/obj/ammo.dmi' // BLUEMOON ADD custom states
	icon_state = "casing-universal" // BLUEMOON ADD custom states
	caliber = ".45"
	projectile_type = /obj/item/projectile/bullet/c45
	can_be_printed = TRUE

/obj/item/ammo_casing/c45/kitchengun
	desc = "Патрон калибра .45. К нему прикреплена небольшая губка."
	projectile_type = /obj/item/projectile/bullet/c45_cleaning
	can_be_printed = FALSE

/obj/item/ammo_casing/c45/kitchengun/inteq
	desc = "Патрон калибра .45 с небольшим логотипом InteQ."
	projectile_type = /obj/item/projectile/bullet/c45_cleaning
	can_be_printed = FALSE
