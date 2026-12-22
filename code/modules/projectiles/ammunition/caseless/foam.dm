/obj/item/ammo_casing/caseless/foam_dart
	name = "foam dart"
	desc = "Либо нерф, либо ничего! Возраст от 8 лет и старше."
	projectile_type = /obj/item/projectile/bullet/reusable/foam_dart
	caliber = "foam_force"
	icon = 'icons/obj/guns/toy.dmi'
	icon_state = "foamdart"
	custom_materials = list(/datum/material/iron = 11.25)
	harmful = FALSE
	var/modified = FALSE

/obj/item/ammo_casing/caseless/foam_dart/update_icon_state()
	if (modified)
		icon_state = "foamdart_empty"
		desc = "Либо нерф, либо ничего! ... Хотя этот выглядит не слишком безопасным."
		if(BB)
			BB.icon_state = "foamdart_empty"
	else
		icon_state = initial(icon_state)
		desc = "Либо нерф, либо ничего! Возраст от 8 лет и старше."
		if(BB)
			BB.icon_state = initial(BB.icon_state)


/obj/item/ammo_casing/caseless/foam_dart/attackby(obj/item/A, mob/user, params)
	var/obj/item/projectile/bullet/reusable/foam_dart/FD = BB
	if(A.tool_behaviour == TOOL_SCREWDRIVER && !modified)
		modified = TRUE
		FD.modified = TRUE
		FD.damage_type = BRUTE
		to_chat(user, "<span class='notice'>You pop the safety cap off [src].</span>")
		update_icon()
	else if(istype(A, /obj/item/pen))
		if(modified)
			if(!FD.pen)
				harmful = TRUE
				if(!user.transferItemToLoc(A, FD))
					return
				FD.pen = A
				FD.damage = 5
				FD.nodamage = FALSE
				to_chat(user, "<span class='notice'>You insert [A] into [src].</span>")
			else
				to_chat(user, "<span class='warning'>There's already something in [src].</span>")
		else
			to_chat(user, "<span class='warning'>The safety cap prevents you from inserting [A] into [src].</span>")
	else
		return ..()

/obj/item/ammo_casing/caseless/foam_dart/attack_self(mob/living/user)
	var/obj/item/projectile/bullet/reusable/foam_dart/FD = BB
	if(FD.pen)
		FD.damage = initial(FD.damage)
		FD.nodamage = initial(FD.nodamage)
		user.put_in_hands(FD.pen)
		to_chat(user, "<span class='notice'>You remove [FD.pen] from [src].</span>")
		FD.pen = null

/obj/item/ammo_casing/caseless/foam_dart/riot
	name = "riot foam dart"
	desc = "Чья умная идея заключалась в использовании игрушек для сдерживания толпы? Возраст от 18 лет и старше."
	projectile_type = /obj/item/projectile/bullet/reusable/foam_dart/riot
	icon_state = "foamdart_riot"
	custom_materials = list(/datum/material/iron = 1125)

/obj/item/ammo_casing/caseless/foam_dart/mag
	name = "magfoam dart"
	desc = "Пенопластовый дротик с забавными светящимися снарядами, приводимыми в действие магнитами!"
	projectile_type = /obj/item/projectile/bullet/reusable/foam_dart/mag

/obj/item/ammo_casing/caseless/foam_dart/sniper
	name = "foam sniper dart"
	desc = "Для большого нерфа! Возраст от 8 лет и старше."
	icon_state = "foamdartsniper"
	custom_materials = list(/datum/material/iron = 1125)
	caliber = "foam_force_sniper"
	projectile_type = /obj/item/projectile/bullet/reusable/foam_dart/sniper

/obj/item/ammo_casing/caseless/foam_dart/sniper/update_icon()
	..()
	if(modified)
		icon_state = "foamdartsniper_empty"
		desc = "Это нерф или ничего! ... Хотя этот выглядит не слишком безопасным."
		if(BB)
			BB.icon_state = "foamdartsniper_empty"
	else
		icon_state = initial(icon_state)
		if(BB)
			BB.icon_state = initial(BB.icon_state)

/obj/item/ammo_casing/caseless/foam_dart/sniper/riot
	name = "riot foam sniper dart"
	desc = "Для старшего брата игрушки по контролю толпы. Возраст от 18 лет и старше."
	icon_state = "foamdartsniper_riot"
	custom_materials = list(/datum/material/iron = 1800)
	caliber = "foam_force_sniper"
	projectile_type = /obj/item/projectile/bullet/reusable/foam_dart/sniper/riot
