/obj/item/implanter
	name = "Implanter"
	desc = "Стерильный инжектор-автоимплантер."
	icon = 'icons/obj/syringe.dmi'
	icon_state = "implanter0"
	item_state = "syringe_0"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	throw_speed = 3
	throw_range = 5
	w_class = WEIGHT_CLASS_SMALL
	custom_materials = list(/datum/material/iron=600, /datum/material/glass=200)
	var/obj/item/implant/imp = null
	var/imp_type = null

/obj/item/implanter/update_icon_state()
	if(imp)
		icon_state = "implanter1"
	else
		icon_state = "implanter0"

// Обработчик мог забрать выбранный имплант и оставить в инструменте другой.
/obj/item/implanter/proc/check_implant(obj/item/implant/selected)
	if(imp == selected && (QDELETED(selected) || selected.loc != src || selected.imp_in))
		imp = null
		update_icon()

/obj/item/implanter/attack(mob/living/M, mob/user)
	var/obj/item/implant/selected = imp
	if(!istype(M) || QDELETED(user) || QDELETED(selected) || selected.loc != src || !get_turf(M))
		return
	if(M != user)
		M.visible_message(span_warning("[user] имплантирует [M]."))
		if(!do_mob(user, M, 5 SECONDS))
			return
	if(QDELETED(src) || QDELETED(user) || QDELETED(M) || QDELETED(selected) || imp != selected || selected.loc != src || !user.is_holding(src))
		return
	var/success = selected.implant(M, user)
	if(!QDELETED(src))
		check_implant(selected)
	if(QDELETED(user) || QDELETED(M))
		return
	if(!success)
		to_chat(user, span_warning("Вам не удалось имплантировать [M] при помощи [src]."))
	else if(M == user)
		to_chat(user, span_notice("Вы имплантировали себя."))
	else
		M.visible_message("[user] имплантирует [M].", span_notice("[user] имплантирует вас."))

/obj/item/implanter/attackby(obj/item/W, mob/user, params)
	if(istype(W, /obj/item/pen))
		if(!user.can_write(W))
			to_chat(user, "<span class='notice'>Вы тыкаете в [src] при помощи [W]!</span>")
			return
		var/t = tgui_input_text(user, "Какую надпись вы хотите сделать?", "Подпись имплантера", name, max_length = MAX_MESSAGE_LEN, encode = TRUE)
		if(isnull(t) || t == name)
			return
		if(user.get_active_held_item() != W)
			return
		if(!user.canUseTopic(src, BE_CLOSE))
			return
		if(t)
			name = "Implanter ([t])"
		else
			name = "Implanter"
	else
		return ..()

/obj/item/implanter/Initialize(mapload)
	. = ..()
	if(imp_type)
		imp = new imp_type(src)
	update_icon()

/obj/item/implanter/adrenalin
	name = "Implanter (adrenalin)"
	imp_type = /obj/item/implant/adrenalin

/obj/item/implanter/emp
	name = "Implanter (EMP)"
	imp_type = /obj/item/implant/emp

/obj/item/implanter/stealth
	name = "Implanter (stealth)"
	imp_type = /obj/item/implant/stealth

/obj/item/implanter/hijack
	name = "Implanter (hijack)"
	imp_type = /obj/item/implant/hijack
