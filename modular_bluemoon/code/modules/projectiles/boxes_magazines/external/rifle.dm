// ACR-5m26 magazines
/obj/item/ammo_box/magazine/acr5m30
	name = "ACR-5 magazine (5.8x40mm)"
	desc = "Стандартный магазин для винтовки ACR."
	icon = 'modular_bluemoon/icons/obj/ammo.dmi'
	icon_state = "acr58mm"
	ammo_type = /obj/item/ammo_casing/a58mm
	caliber = "5.8x40mm"
	max_ammo = 26

/obj/item/ammo_box/magazine/acr5m30/update_icon_state()
	..()
	icon_state = "[initial(icon_state)]-[ammo_count() ? "30" : "0"]"

/obj/item/ammo_box/magazine/acr5m30/empty
	start_empty = TRUE

/obj/item/ammo_box/magazine/acr5m30/ap
	name = "ACR-5 magazine (AP 5.8x40mm)"
	desc = "Магазин для винтовки ACR с бронебойными пулями."
	icon_state = "acr58mm_ap"
	ammo_type = /obj/item/ammo_casing/a58mm/ap

/obj/item/ammo_box/magazine/acr5m30/hp
	name = "ACR-5 magazine (HP 5.8x40mm)"
	desc = "Магазин для винтовки ACR с экспансивными патронами."
	icon_state = "acr58mm_hp"
	ammo_type = /obj/item/ammo_casing/a58mm/hollowpoint

// Admin abuse ammo
/obj/item/ammo_box/magazine/acr5m30/he
	name = "ACR-5 magazine (HE 5.8x40mm)"
	desc = "Магазин для винтовки ACR с разрывными пулями."
	icon_state = "acr58mm_he"
	ammo_type = /obj/item/ammo_casing/a58mm/he

//ACRM ammo.
/obj/item/ammo_box/magazine/acrm
	name = "ACRM magazine (7.62x39mm)"
	desc = "Высококачественный журнал нового поколения. Винтовка АКРМ."
	icon = 'modular_bluemoon/icons/obj/ammo.dmi'
	icon_state = "acr762mm"
	ammo_type = /obj/item/ammo_casing/a762x39
	caliber = "a762x39"
	max_ammo = 25

/obj/item/ammo_box/magazine/acrm/empty
	start_empty = TRUE

/obj/item/ammo_box/magazine/acrm/ap
	name = "ACRM magazine (AP 7.62x39mm)"
	desc = "Высококачественный журнал нового поколения. Винтовка ACRM с бронебойными пулями."
	icon_state = "acr762mm"
	ammo_type = /obj/item/ammo_casing/a762x39/ap

/obj/item/ammo_box/magazine/acrm/hp
	name = "ACRM magazine (HP 7.62x39mm)"
	desc = "Высококачественный журнал нового поколения. Винтовка ACRM с экспансивными патронами."
	icon_state = "acr762mm"
	ammo_type = /obj/item/ammo_casing/a762x39/hp



////////////////////////////////////////////////////////////////////
// M16A4 magazines
/obj/item/ammo_box/magazine/m16
	name = "\improper M16A4 magazine"
	desc = "Двухрядный полупрозрачный полимерный магазин для винтовок M16A4. Вмещает 30 патронов калибра 5,56."
	icon = 'modular_bluemoon/phenyamomota/icon/obj/guns/ammo.dmi'
	icon_state = "m16e"
	ammo_type = /obj/item/ammo_casing/a556
	caliber = "a556"
	max_ammo = 30
	multiple_sprites = 2

/obj/item/ammo_box/magazine/m16/ap
	name = "\improper M16A4 armor-piercing magazine"
	desc = "Двухрядный полупрозрачный полимерный магазин для винтовок M16A4. Вмещает 30 патронов бронебойного калибра 5,56."
	ammo_type = /obj/item/ammo_casing/a556/ap

/obj/item/ammo_box/magazine/m16/hp
	name = "\improper M16A4 hollow-point magazine"
	desc = "Двухрядный полупрозрачный полимерный магазин для винтовок M16A4. Вмещает 30 патронов калибра 5,56 с полым наконечником."
	ammo_type = /obj/item/ammo_casing/a556/hp

/obj/item/ammo_box/magazine/m16/rubber
	name = "\improper M16A4 rubber magazine"
	desc = "Двухрядный полупрозрачный полимерный магазин для винтовок M16A4. Вмещает 30 патронов от резины 5,56."
	ammo_type = /obj/item/ammo_casing/a556/rubber

////////////////////////////////////////////////////////////////////
// AK-47 magazines
/obj/item/ammo_box/magazine/ak47
	name = "\improper AK-47 magazine"
	desc = "двухрядный магазин банановой формы на 30 патронов калибра 7,62."
	icon = 'modular_bluemoon/phenyamomota/icon/obj/guns/ammo.dmi'
	icon_state = "ak47"
	ammo_type = /obj/item/ammo_casing/a762x39
	caliber = "a762x39"
	max_ammo = 30
	multiple_sprites = 2

/obj/item/ammo_box/magazine/ak47/ap
	name = "\improper AK-47 armor-piercing magazine"
	desc = "двухрядный магазин банановой формы на 30 патронов бронебойного калибра 7,62."
	ammo_type = /obj/item/ammo_casing/a762x39/ap

/obj/item/ammo_box/magazine/ak47/hp
	name = "\improper AK-47 hollow-point magazine"
	desc = "двухрядный магазин банановой формы, вмещающий 30 патронов калибра 7,62 с полым наконечником."
	ammo_type = /obj/item/ammo_casing/a762x39/hp

/obj/item/ammo_box/magazine/ak47/rubber
	name = "\improper AK-47 rubber magazine"
	desc = "двухрядный магазин банановой формы на 30 резиновых патронов калибра 7,62."
	ammo_type = /obj/item/ammo_casing/a762x39/rubber

////////////////////////////////////////////////////////////////////
// .50 sniper magazines

/obj/item/ammo_box/magazine/sniper_rounds/soporific/lewd
	name = "sniper rounds (crocin)"
	desc = "Магазин кроциновых патрон, метрический калибр 12.7 мм. Идеально подходит для тихой и спокойной охоты на сексуальную дичь..."
	icon = 'modular_bluemoon/icons/obj/ammo.dmi'
	icon_state = ".50lewd"
	ammo_type = /obj/item/ammo_casing/p50/lewd
	max_ammo = 3
	caliber = ".50"

////////////////////////////////////////////////////////////////////
