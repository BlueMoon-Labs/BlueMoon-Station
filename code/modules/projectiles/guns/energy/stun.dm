/obj/item/gun/energy/taser
	name = "taser gun"
	desc = "Энергетический электрошокер малой мощности, используемый службами безопасности для подавления целей на расстоянии."
	icon_state = "taser"
	item_state = null	//so the human update icon uses the icon_state instead.
	ammo_type = list(/obj/item/ammo_casing/energy/electrode)
	ammo_x_offset = 3

/obj/item/gun/energy/tesla_revolver
	name = "tesla gun"
	desc = "Экспериментальное ружье, основанное на экспериментальном двигателе, с такой же вероятностью убьет своего оператора, как и цель."
	icon_state = "tesla"
	item_state = "tesla"
	ammo_type = list(/obj/item/ammo_casing/energy/tesla_revolver)
	can_flashlight = 0
	pin = null
	shaded_charge = 1

/obj/item/gun/energy/e_gun/advtaser
	name = "hybrid taser"
	desc = "Двухрежимный электрошокер, предназначенный для стрельбы как мощными электродами ближнего действия, так и дизейблерными лучами дальнего действия. <span class='boldnotice'>Щелкните правой кнопкой мыши в боевом режиме или воспользуйтесь меню действий, чтобы произвести выстрел электрошокером с перезарядкой.</span>"
	icon_state = "advtaser"
	ammo_type = list(/obj/item/ammo_casing/energy/disabler, /obj/item/ammo_casing/energy/electrode/security = FALSE)
	ammo_x_offset = 2
	w_class = WEIGHT_CLASS_NORMAL
	// Not enough guns have altfire systems like this yet for this to be a universal framework.
	var/last_altfire = 0
	var/altfire_delay = CLICK_CD_RANGE

/obj/item/gun/energy/e_gun/advtaser/altafterattack(atom/target, mob/user, proximity_flag, params)
	. = TRUE
	if(last_altfire + altfire_delay > world.time)
		return
	var/current_index = current_firemode_index
	set_firemode_to_type(/obj/item/ammo_casing/energy/electrode)
	process_afterattack(target, user, proximity_flag, params)
	set_firemode_index(current_index)
	last_altfire = world.time

/obj/item/gun/energy/e_gun/advtaser/cyborg
	name = "cyborg taser"
	desc = "Интегрированный гибридный электрошокер, питающийся непосредственно от аккумулятора киборга. В одном имеется ограничитель, предотвращающий перегрев аккумулятора киборга."
	icon = 'icons/obj/items_cyborg.dmi'
	icon_state = "taser"
	can_flashlight = FALSE
	can_charge = FALSE
	selfcharge = EGUN_SELFCHARGE_BORG
	cell_type = /obj/item/stock_parts/cell/secborg
	charge_delay = 5

/obj/item/gun/energy/e_gun/advtaser/cyborg/mean
	desc = "Интегрированный гибридный электрошокер, питающийся непосредственно от аккумулятора киборга."
	use_cyborg_cell = TRUE
	selfcharge = EGUN_NO_SELFCHARGE

/obj/item/gun/energy/disabler
	name = "disabler"
	desc = "Оружие самообороны, которое истощает органические цели, ослабляя их до тех пор, пока они не разрушатся."
	icon_state = "disabler"
	item_state = null
	w_class = WEIGHT_CLASS_NORMAL
	ammo_type = list(/obj/item/ammo_casing/energy/disabler)
	ammo_x_offset = 3

/obj/item/gun/energy/disabler/cyborg
	name = "cyborg disabler"
	desc = "Встроенный дизейблер, питающийся от аккумулятора киборга. В нем есть ограничитель, предотвращающий перегрев аккумулятора киборга."
	icon = 'icons/obj/items_cyborg.dmi'
	icon_state = "taser"
	can_charge = FALSE
	ammo_type = list(/obj/item/ammo_casing/energy/disabler/secborg)
	selfcharge = EGUN_SELFCHARGE_BORG
	cell_type = /obj/item/stock_parts/cell/secborg
	charge_delay = 5

/obj/item/gun/energy/disabler/cyborg/mean
	desc = "Встроенный дизейблер, питающийся от аккумулятора киборга."
	use_cyborg_cell = TRUE
	selfcharge = EGUN_NO_SELFCHARGE
