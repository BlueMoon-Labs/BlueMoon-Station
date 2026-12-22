/obj/item/gun/energy/e_gun
	name = "Energy Gun"
	desc = "Базовая гибридная энергетическая пушка с двумя настройками: отключить и убить."
	icon_state = "energy"
	item_state = null	//so the human update icon uses the icon_state instead.
	ammo_type = list(/obj/item/ammo_casing/energy/disabler, /obj/item/ammo_casing/energy/laser)
	w_class = WEIGHT_CLASS_NORMAL
	modifystate = 1
	can_flashlight = 1
	ammo_x_offset = 3
	flight_x_offset = 15
	flight_y_offset = 10

/obj/item/gun/energy/e_gun/mini
	name = "Miniature Energy Gun"
	desc = "Небольшой энергетический пистолет размером с пистолет со встроенным фонариком. У него есть две настройки: оглушить и убить."
	icon_state = "mini"
	item_state = "gun"
	w_class = WEIGHT_CLASS_SMALL
	cell_type = /obj/item/stock_parts/cell{charge = 600; maxcharge = 600}
	ammo_x_offset = 2
	charge_sections = 3
	gunlight_state = "mini-light"
	can_flashlight = 0 // Can't attach or detach the flashlight, and override it's icon update
	shot_type_overlay = FALSE

/obj/item/gun/energy/e_gun/mini/Initialize(mapload)
	gun_light = new /obj/item/flashlight/seclite(src)
	return ..()

/obj/item/gun/energy/e_gun/stun
	name = "Tactical Energy Gun"
	desc = "Энергетический пистолет военного образца, способный стрелять оглушающими патронами."
	icon_state = "energytac"
	ammo_x_offset = 2
	cell_type = /obj/item/stock_parts/cell{charge = 3500; maxcharge = 3500}  //bluemoon change
	ammo_type = list(/obj/item/ammo_casing/energy/electrode/spec, /obj/item/ammo_casing/energy/disabler, /obj/item/ammo_casing/energy/laser)

/obj/item/gun/energy/e_gun/old
	name = "Prototype Energy Gun"
	desc = "NT-P:01 Прототип энергетической пушки. Ранняя стадия разработки уникальной лазерной винтовки с многогранной энергетической линзой, позволяющей изменять форму снаряда, который он выпускает по команде."
	icon_state = "protolaser"
	ammo_x_offset = 2
	ammo_type = list(/obj/item/ammo_casing/energy/laser, /obj/item/ammo_casing/energy/electrode/old)

/obj/item/gun/energy/e_gun/mini/practice_phaser
	name = "Practice Phaser"
	desc = "Модифицированная версия базового фазера, стреляет менее концентрированными энергетическими зарядами, предназначенными для тренировок по мишеням."
	ammo_type = list(/obj/item/ammo_casing/energy/disabler, /obj/item/ammo_casing/energy/laser/practice)
	icon_state = "decloner"
	//You have no icons for energy types, you're a decloner
	modifystate = FALSE

/obj/item/gun/energy/e_gun/hos
	name = "\improper X-01 MultiPhase Energy Gun"
	desc = "Это дорогая современная версия старинного лазерного пистолета. Это ружье имеет несколько уникальных режимов огня, но не имеет возможности перезарядки с течением времени в обмен на встроенную усовершенствованную ЭМИ-защиту огнестрельного оружия. <span class='boldnotice'>Щелкните правой кнопкой мыши в боевом режиме или воспользуйтесь меню действий, чтобы произвести выстрел электрошокером с перезарядкой.</span>"
	icon_state = "hoslaser"
	cell_type = /obj/item/stock_parts/cell{charge = 1500; maxcharge = 1500}
	force = 10
	ammo_type = list(/obj/item/ammo_casing/energy/disabler, /obj/item/ammo_casing/energy/laser/hos, /obj/item/ammo_casing/energy/ion/hos, /obj/item/ammo_casing/energy/electrode/hos)
	ammo_x_offset = 4
	w_class = WEIGHT_CLASS_NORMAL
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	var/last_altfire = 0
	var/altfire_delay = CLICK_CD_RANGE // BLUEMOON EDIT - WAS 0 (фикс отсутствия КД при стрельбе оружия ГСБ)

/obj/item/gun/energy/e_gun/hos/altafterattack(atom/target, mob/user, proximity_flag, params)
	. = TRUE
	if(last_altfire + altfire_delay > world.time)
		return
	var/current_index = current_firemode_index
	set_firemode_to_type(/obj/item/ammo_casing/energy/electrode)
	process_afterattack(target, user, proximity_flag, params)
	set_firemode_index(current_index)
	last_altfire = world.time

/obj/item/gun/energy/e_gun/hos/emp_act(severity)
	return

/obj/item/gun/energy/e_gun/dragnet
	name = "\improper DRAGnet"
	desc = "Сеть \"Dynamic Rapid-Prehension of Guilty\" — это революция в технологиях правоохранительных органов."
	icon_state = "dragnet"
	item_state = "dragnet"
	lefthand_file = 'icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/guns_righthand.dmi'
	ammo_type = list(/obj/item/ammo_casing/energy/net, /obj/item/ammo_casing/energy/trap)
	w_class = WEIGHT_CLASS_NORMAL
	modifystate = FALSE
	can_flashlight = 0
	ammo_x_offset = 1

/obj/item/gun/energy/e_gun/dragnet/snare
	name = "Energy Snare Launcher"
	desc = "Выпускает энергетическую ловушку, замедляющую цель."
	ammo_type = list(/obj/item/ammo_casing/energy/trap)

/obj/item/gun/energy/e_gun/turret
	name = "Hybrid Turret Gun"
	desc = "Тяжелая гибридная энергетическая пушка с двумя настройками: оглушить и убить."
	icon_state = "turretlaser"
	item_state = "turretlaser"
	slot_flags = null
	w_class = WEIGHT_CLASS_HUGE
	ammo_type = list(/obj/item/ammo_casing/energy/electrode, /obj/item/ammo_casing/energy/laser)
	weapon_weight = WEAPON_HEAVY
	can_flashlight = 0
	trigger_guard = TRIGGER_GUARD_NONE
	ammo_x_offset = 2

/obj/item/gun/energy/e_gun/nuclear
	name = "Advanced Energy Gun"
	desc = "Энергетическая пушка с экспериментальным миниатюрным ядерным реактором, автоматически заряжающим внутренний аккумулятор."
	icon_state = "nucgun"
	item_state = "nucgun"
	charge_delay = 5
	pin = null
	can_charge = 0
	ammo_x_offset = 1
	ammo_type = list(/obj/item/ammo_casing/energy/disabler, /obj/item/ammo_casing/energy/laser)
	selfcharge = EGUN_SELFCHARGE
	var/fail_tick = 0
	var/fail_chance = 1

/obj/item/gun/energy/e_gun/nuclear/pin
	pin = /obj/item/firing_pin

/obj/item/gun/energy/e_gun/nuclear/process()
	if(fail_tick > 0)
		fail_tick--
	..()

/obj/item/gun/energy/e_gun/nuclear/shoot_live_shot(mob/living/user, pointblank = FALSE, mob/pbtarget, message = 1, stam_cost = 0)
	failcheck()
	update_icon()
	..()

/obj/item/gun/energy/e_gun/nuclear/proc/failcheck()
	if(prob(fail_chance))
		switch(fail_tick)
			if(0 to 200)
				fail_tick += (2*(fail_chance))
				radiation_pulse(src, 50)
				var/mob/M = (ismob(loc) && loc) || (ismob(loc.loc) && loc.loc)		//thank you short circuiting. if you powergame and nest these guns deeply you get to suffer no-warning radiation death.
				if(M)
					to_chat(M, "<span class='userdanger'>Your [name] feels warmer.</span>")
			if(201 to INFINITY)
				STOP_PROCESSING(SSobj, src)
				radiation_pulse(src, 200)
				crit_fail = TRUE
				var/mob/M = (ismob(loc) && loc) || (ismob(loc.loc) && loc.loc)
				if(M)
					to_chat(M, "<span class='userdanger'>Your [name]'s reactor overloads!</span>")

/obj/item/gun/energy/e_gun/nuclear/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	fail_chance = min(fail_chance + round(severity/6.6), 100)

/obj/item/gun/energy/e_gun/nuclear/update_overlays()
	. = ..()
	if(crit_fail)
		. += "[icon_state]_fail_3"
	else
		switch(fail_tick)
			if(0)
				. += "[icon_state]_fail_0"
			if(1 to 150)
				. += "[icon_state]_fail_1"
			if(151 to INFINITY)
				. += "[icon_state]_fail_2"


/obj/item/gun/energy/e_gun/nuclear/ert
	name = "ERT energy pistol"
	desc = "Усовершенствованный энергетический пистолет с экспериментальным миниатюрным ядерным реактором, который автоматически заряжает внутренний аккумулятор."
	icon_state = "nucgun_ert"
	item_state = "gun"
	charge_delay = 5
	w_class = WEIGHT_CLASS_SMALL
	pin = /obj/item/firing_pin/implant/mindshield
	cell_type = /obj/item/stock_parts/cell{charge = 6000; maxcharge = 6000}
	can_charge = 0
	ammo_x_offset = 1
	ammo_type = list(/obj/item/ammo_casing/energy/disabler, /obj/item/ammo_casing/energy/laser)
	selfcharge = EGUN_SELFCHARGE * 5
	fail_tick = 0
	fail_chance = 1
	fire_select_modes = list(SELECT_SEMI_AUTOMATIC, SELECT_BURST_SHOT)
	fire_delay = 2
	burst_size = 2
	burst_spread = 16
	burst_shot_delay = 2
	var/icon_charge = "nucgun"


/obj/item/gun/energy/e_gun/nuclear/ert/update_overlays()
	. = ..()
	if(QDELETED(src))
		return
	if(!automatic_charge_overlays)
		return
	var/overlay_icon_state  = "[icon_charge]_charge"
	var/ratio = get_charge_ratio()
	if (modifystate)
		var/obj/item/ammo_casing/energy/shot = ammo_type[current_firemode_index]
		. += "[icon_charge]_[shot.select_name]"
		overlay_icon_state += "_[shot.select_name]"
	if(ratio == 0)
		. += "[icon_charge]_empty"
	else
		if(!shaded_charge)
			var/mutable_appearance/charge_overlay = mutable_appearance(icon, overlay_icon_state)
			for(var/i = ratio, i >= 1, i--)
				charge_overlay.pixel_x = ammo_x_offset * (i - 1)
				charge_overlay.pixel_y = ammo_y_offset * (i - 1)
				. += new /mutable_appearance(charge_overlay)
		else
			. += "[icon_charge]_charge[ratio]"

	if(crit_fail)
		. += "[icon_charge]_fail_3"
	else
		switch(fail_tick)
			if(0)
				. += "[icon_charge]_fail_0"
			if(1 to 150)
				. += "[icon_charge]_fail_1"
			if(151 to INFINITY)
				. += "[icon_charge]_fail_2"
