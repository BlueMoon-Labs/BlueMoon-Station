/obj/item/implantcase
	name = "implant case"
	desc = "Стеклянный ящик с имплантатом."
	icon = 'icons/obj/syringe.dmi'
	icon_state = "implantcase-0"
	item_state = "implantcase"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	throw_speed = 2
	throw_range = 5
	w_class = WEIGHT_CLASS_TINY
	custom_materials = list(/datum/material/glass=500)
	var/obj/item/implant/imp
	var/imp_type

/obj/item/implantcase/update_icon_state()
	if(imp)
		icon_state = "implantcase-[imp.implant_color]"
	else
		icon_state = "implantcase-0"

/obj/item/implantcase/attackby(obj/item/W, mob/user, params)
	if(istype(W, /obj/item/pen))
		if(!user.can_write(W))
			to_chat(user, "<span class='notice'>Вы неразборчиво чиркаете по боку [src]!</span>")
			return
		var/t = tgui_input_text(user, "Какую надпись вы хотите сделать?", "Подпись футляра", name, max_length = MAX_MESSAGE_LEN, encode = TRUE)
		if(isnull(t) || t == name)
			return
		if(user.get_active_held_item() != W)
			return
		if(!user.canUseTopic(src, BE_CLOSE))
			return
		if(t)
			name = "implant case - '[t]'"
		else
			name = "implant case"
	else if(istype(W, /obj/item/implanter))
		var/obj/item/implanter/I = W
		if(I.imp)
			if(imp || I.imp.imp_in)
				return
			I.imp.forceMove(src)
			imp = I.imp
			I.imp = null
			update_icon()
			reagents = imp.reagents
			I.update_icon()
		else
			if(imp)
				if(I.imp)
					return
				imp.forceMove(I)
				I.imp = imp
				imp = null
				reagents = null
				update_icon()
			I.update_icon()

	else
		return ..()

/obj/item/implantcase/Initialize(mapload)
	. = ..()
	if(imp_type)
		imp = new imp_type(src)
	update_icon()

/obj/item/implantcase/attack_self(mob/user)
	. = ..()
	if(!imp)
		return
	imp.attack_self(user)

/obj/item/implantcase/tracking
	name = "implant case - 'Tracking'"
	desc = "Стеклянный ящик с трекинговым имплантатом."
	imp_type = /obj/item/implant/tracking

/obj/item/implantcase/weapons_auth
	name = "implant case - 'Firearms Authentication'"
	desc = "Стеклянный ящик с имплантатом для аутентификации огнестрельного оружия."
	imp_type = /obj/item/implant/weapons_auth

/obj/item/implantcase/adrenaline
	name = "implant case - 'Adrenaline'"
	desc = "Стеклянный ящик с имплантатом адреналина."
	imp_type = /obj/item/implant/adrenalin
