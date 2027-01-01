/obj/item/ammo_box/a357
	name = "speed loader (.357)"
	desc = "Предназначен для быстрой перезарядки револьверов."
	icon_state = "357"
	ammo_type = /obj/item/ammo_casing/a357
	caliber = "357"
	max_ammo = 7
	multiple_sprites = 1
	speedloader = TRUE
	w_class = WEIGHT_CLASS_TINY

/obj/item/ammo_box/a357/match
	name = "speed loader (.357 Match)"
	desc = "Предназначен для быстрой перезарядки револьверов. Эти патроны изготовлены с высочайшей точностью, что облегчает выполнение трюковых выстрелов."
	ammo_type = /obj/item/ammo_casing/a357/match

/obj/item/ammo_box/a357/ap
	name = "speed loader (.357 AP)"
	ammo_type = /obj/item/ammo_casing/a357/ap

/obj/item/ammo_box/a357/dumdum
	name = "speed loader (.357 DumDum)"
	desc = "Предназначен для быстрой перезарядки револьверов. Применение этих патронов будет считаться военным преступлением в вашем регионе."
	ammo_type = /obj/item/ammo_casing/a357/dumdum

/obj/item/ammo_box/a357/requiem
	name = "speed loader (12.7x55mm)"
	desc = "Спидлоадер на пять патронов для «Реквиема». Каждый патрон снаряжён массивной тяжёлой пулей с низкой скоростью: чудовищные повреждения тканей и зверская отдача. Не смешивать с .357."
	icon = 'icons/obj/ammo.dmi'
	icon_state = "rsh-12"
	caliber = "12.7x55mm"
	ammo_type = /obj/item/ammo_casing/a357/requiem
	max_ammo = 5
	multiple_sprites = 1
	speedloader = TRUE
	w_class = WEIGHT_CLASS_TINY
	custom_materials = list(/datum/material/iron = 40000)

/obj/item/ammo_box/c38
	name = "speed loader (.38 rubber)"
	desc = "Предназначен для быстрой перезарядки револьверов."
	icon_state = "38"
	caliber = "38"
	ammo_type = /obj/item/ammo_casing/c38
	max_ammo = 6
	multiple_sprites = 1
	custom_materials = list(/datum/material/iron = 20000)
	speedloader = TRUE
	w_class = WEIGHT_CLASS_TINY

/obj/item/ammo_box/c38/lethal
	name = "speed loader (.38)"
	ammo_type = /obj/item/ammo_casing/c38/lethal

/obj/item/ammo_box/c38/trac
	name = "speed loader (.38 TRAC)"
	desc = "Предназначен для быстрой перезарядки револьверов. Пули TRAC встраивают в тело цели следящий имплант."
	ammo_type = /obj/item/ammo_casing/c38/trac

/obj/item/ammo_box/c38/hotshot
	name = "speed loader (.38 Hot Shot)"
	desc = "Предназначен для быстрой перезарядки револьверов. Пули Hot Shot содержат зажигательный заряд."
	ammo_type = /obj/item/ammo_casing/c38/hotshot

/obj/item/ammo_box/c38/iceblox
	name = "speed loader (.38 Iceblox)"
	desc = "Предназначен для быстрой перезарядки револьверов. Пули Iceblox содержат криогенный заряд."
	ammo_type = /obj/item/ammo_casing/c38/iceblox

/obj/item/ammo_box/c38/dumdum
	name = "speed loader (.38 DumDum)"
	desc = "Предназначен для быстрой перезарядки револьверов. Эти пули раскрываются при попадании, разрывая ткани и вызывая сильное кровотечение. Малоэффективны против брони и на больших дистанциях."
	ammo_type = /obj/item/ammo_casing/c38/dumdum

/obj/item/ammo_box/c38/match
	name = "speed loader (.38 Match)"
	desc = "Предназначен для быстрой перезарядки револьверов. Эти патроны изготовлены с высочайшей точностью, что облегчает выполнение трюковых выстрелов."
	ammo_type = /obj/item/ammo_casing/c38/match

/obj/item/ammo_box/c38/pouch
	name = "ammo packet (.38)"
	desc = "Небольшой подсумок для боеприпасов из синтетической кожи. Не слишком удобен для быстрой перезарядки, зато вмещает чуть больше патронов."
	multiload = FALSE
	max_ammo = 8
	icon_state = "38pch"

/obj/item/ammo_box/g4570
	name = "ammo box (.45-70 GOVT)"
	desc = "Эта недешёвая коробка содержит ещё 10 патронов калибра .45-70 GOVT."
	ammo_type = /obj/item/ammo_casing/g4570
	icon_state = "45box"
	max_ammo = 10

/obj/item/ammo_box/c9mm
	name = "ammo box (9mm)"
	icon = 'modular_bluemoon/icons/obj/ammo.dmi'
	icon_state = "9mmbox-l"
	ammo_type = /obj/item/ammo_casing/c9mm
	max_ammo = 30

/obj/item/ammo_box/c10mm
	name = "ammo box (10mm)"
	icon = 'modular_bluemoon/icons/obj/ammo.dmi'
	icon_state = "10mmbox"
	ammo_type = /obj/item/ammo_casing/c10mm
	max_ammo = 20

/obj/item/ammo_box/c10mm/fire
	name = "ammo box (10mm Incendiary)"
	ammo_type = /obj/item/ammo_casing/c10mm/fire
	max_ammo = 20

/obj/item/ammo_box/c10mm/hp
	name = "ammo box (10mm Hollow Point)"
	icon_state = "10mmbox-hp"
	ammo_type = /obj/item/ammo_casing/c10mm/hp
	max_ammo = 20

/obj/item/ammo_box/c10mm/ap
	name = "ammo box (10mm Armour Piercing)"
	icon_state = "10mmbox-ap"
	ammo_type = /obj/item/ammo_casing/c10mm/ap
	max_ammo = 20

/obj/item/ammo_box/c10mm/soporific
	name = "ammo box (10mm Soporific)"
	icon_state = "10mmbox-softp"
	ammo_type = /obj/item/ammo_casing/c10mm/soporific
	max_ammo = 20

/obj/item/ammo_box/c45
	name = "ammo box (.45 Rubber)"
	icon = 'modular_bluemoon/icons/obj/ammo.dmi'
	icon_state = "45box-rub"
	ammo_type = /obj/item/ammo_casing/c45
	max_ammo = 20

/obj/item/ammo_box/a40mm
	name = "ammo box (40mm grenades)"
	icon_state = "40mm"
	ammo_type = /obj/item/ammo_casing/a40mm
	max_ammo = 4
	multiple_sprites = 1

/obj/item/ammo_box/a762
	name = "stripper clip (7.62mm)"
	desc = "Обойма для быстрой зарядки винтовки."
	icon_state = "762"
	ammo_type = /obj/item/ammo_casing/a762
	max_ammo = 5
	multiple_sprites = 1
	w_class = WEIGHT_CLASS_TINY

/obj/item/ammo_box/n762
	name = "ammo box (7.62x38mmR)"
	icon_state = "10mmbox"
	ammo_type = /obj/item/ammo_casing/n762
	max_ammo = 14

/obj/item/ammo_box/foambox
	name = "ammo box (Foam Darts)"
	icon = 'icons/obj/guns/toy.dmi'
	icon_state = "foambox"
	ammo_type = /obj/item/ammo_casing/caseless/foam_dart
	max_ammo = 40
	custom_materials = list(/datum/material/iron = 500)

/obj/item/ammo_box/foambox/mag
	name = "ammo box (Magnetic Foam Darts)"
	icon = 'icons/obj/guns/toy.dmi'
	icon_state = "foambox"
	ammo_type = /obj/item/ammo_casing/caseless/foam_dart/mag
	max_ammo = 42

/obj/item/ammo_box/foambox/riot
	icon_state = "foambox_riot"
	ammo_type = /obj/item/ammo_casing/caseless/foam_dart/riot
	custom_materials = list(/datum/material/iron = 50000)

//Shotgun clips
/obj/item/ammo_box/shotgun
	name = "stripper clip (shotgun shells)"
	desc = "Обойма, позволяющая немного ускорить заряжание дробовика."
	icon = 'icons/obj/ammo.dmi'
	icon_state = "shotgunclip"
	caliber = "shotgun" // slapped in to allow shell mix n match
	slot_flags = ITEM_SLOT_BELT | ITEM_SLOT_POCKETS
	w_class = WEIGHT_CLASS_SMALL
	w_volume = ITEM_VOLUME_STRIPPER_CLIP
	ammo_type = /obj/item/ammo_casing/shotgun
	max_ammo = 4
	var/pixeloffsetx = 4
	start_empty = TRUE
	w_class = WEIGHT_CLASS_SMALL

/obj/item/ammo_box/shotgun/Initialize(mapload)
	. = ..()
	if(!start_empty && stored_ammo[1])
		var/obj/item/ammo_casing/shotgun/entry = stored_ammo[1]
		var/first_name = ispath(entry) ? initial(entry.name) : "[entry]"
		name = "[first_name] " + name

/obj/item/ammo_box/shotgun/update_overlays()
	. = ..()
	if(stored_ammo.len)
		var/offset = -4
		for(var/A as anything in stored_ammo)
			var/obj/item/ammo_casing/shotgun/C = A
			offset += pixeloffsetx
			var/mutable_appearance/shell_overlay = mutable_appearance(initial(C.icon), "[initial(C.icon_state)]-clip")
			shell_overlay.pixel_x += offset
			shell_overlay.appearance_flags = RESET_COLOR
			. += shell_overlay

/obj/item/ammo_box/shotgun/loaded
	start_empty = FALSE

/obj/item/ammo_box/shotgun/loaded/rubbershot
	ammo_type = /obj/item/ammo_casing/shotgun/rubbershot

/obj/item/ammo_box/shotgun/loaded/buckshot
	ammo_type = /obj/item/ammo_casing/shotgun/buckshot

/obj/item/ammo_box/shotgun/loaded/beanbag
	ammo_type = /obj/item/ammo_casing/shotgun/beanbag

/obj/item/ammo_box/shotgun/loaded/stunslug
	ammo_type = /obj/item/ammo_casing/shotgun/stunslug

/obj/item/ammo_box/shotgun/loaded/techshell
	ammo_type = /obj/item/ammo_casing/shotgun/techshell

/obj/item/ammo_box/shotgun/loaded/incendiary
	ammo_type = /obj/item/ammo_casing/shotgun/incendiary

/obj/item/ammo_box/shotgun/loaded/dart
	ammo_type = /obj/item/ammo_casing/shotgun/dart

//сб ревики

/obj/item/ammo_box/cal41
	name = "speed loader (.41 rubber)"
	desc = "Предназначен для быстрой перезарядки револьверов."
	icon = 'modular_bluemoon/icons/obj/ammo.dmi' 
	icon_state = "41"
	caliber = ".41cal"
	ammo_type = /obj/item/ammo_casing/cal41/rubber
	max_ammo = 6
	multiple_sprites = 1
	custom_materials = list(/datum/material/iron = 20000)
	speedloader = TRUE
	w_class = WEIGHT_CLASS_TINY

/obj/item/ammo_box/cal41/lethal
	name = "speed loader (.41)"
	ammo_type = /obj/item/ammo_casing/cal41/lethal

/obj/item/ammo_box/cal41/incendiary
	name = "speed loader (.41 incendiary)"
	ammo_type = /obj/item/ammo_casing/cal41/incendiary

/obj/item/ammo_box/cal41/dumdum
	name = "speed loader (.41 dumdum)"
	ammo_type = /obj/item/ammo_casing/cal41/dumdum

/obj/item/ammo_box/cal41/magnum
	name = "speed loader (.41 magnum)"
	ammo_type = /obj/item/ammo_casing/cal41/magnum

/obj/item/ammo_box/cal41/fmj
	name = "speed loader (.41 FMJ)"
	ammo_type = /obj/item/ammo_casing/cal41/fmj

/obj/item/ammo_box/cal41/taser
	name = "speed loader (.41 taser)"
	ammo_type = /obj/item/ammo_casing/cal41/taser

/obj/item/ammo_box/cal41/ion
	name = "speed loader (.41 ion)"
	ammo_type = /obj/item/ammo_casing/cal41/ion

/obj/item/ammo_box/cal41/ricochet
	name = "speed loader (.41 ric)"
	ammo_type = /obj/item/ammo_casing/cal41/ricochet

/obj/item/ammo_box/cal41/ratshot
	name = "speed loader (.41 ratshot)"
	ammo_type = /obj/item/ammo_casing/cal41/ratshot

//взрывной

/obj/item/ammo_box/magnum44
	name = "speed loader (.44 HE)"
	desc = "Предназначен для быстрой перезарядки револьверов."
	icon = 'modular_bluemoon/icons/obj/ammo.dmi' 
	icon_state = "41"
	caliber = ".44 magnum"
	ammo_type = /obj/item/ammo_casing/magnum44
	max_ammo = 6
	multiple_sprites = 1
	speedloader = TRUE
	w_class = WEIGHT_CLASS_TINY

/obj/item/ammo_box/magnum44_kinetic
	name = "speed loader (.44 RC)"
	desc = "Предназначен для быстрой перезарядки револьверов."
	icon = 'modular_bluemoon/icons/obj/ammo.dmi' 
	icon_state = "41"
	caliber = ".44 magnum"
	ammo_type = /obj/item/ammo_casing/magnum44_kinetic
	max_ammo = 6
	multiple_sprites = 1
	speedloader = TRUE
	w_class = WEIGHT_CLASS_TINY
