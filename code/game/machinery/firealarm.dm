#define FIREALARM_COOLDOWN 67 // Chosen fairly arbitrarily, it is the length of the audio in FireAlarm.ogg. The actual track length is 7 seconds 8ms but but the audio stops at 6s 700ms

/obj/item/electronics/firealarm
	name = "fire alarm electronics"
	custom_price = PRICE_CHEAP
	desc = "Схема пожарной сигнализации. Выдерживает температуру до 40 градусов Цельсия."

/obj/item/wallframe/firealarm
	name = "fire alarm frame"
	desc = "Используется для построения пожарной сигнализации."
	icon = 'icons/obj/monitors.dmi'
	icon_state = "fire_bitem"
	result_path = /obj/machinery/firealarm

/obj/machinery/firealarm
	name = "fire alarm"
	desc = "<i>\"Дёрните рычаг в случае чрезвычайной ситуации\"</i>. Наверняка, его допустимо тянуть и в иных случаях..."
	icon = 'icons/obj/monitors.dmi'
	icon_state = "fire0"
	plane = ABOVE_WALL_PLANE
	max_integrity = 250
	integrity_failure = 0.4
	armor_type = /datum/armor/firealarm
	mouse_over_pointer = MOUSE_HAND_POINTER
	use_power = IDLE_POWER_USE
	idle_power_usage = 2
	active_power_usage = 6
	power_channel = ENVIRON
	resistance_flags = FIRE_PROOF

	light_power = 0
	light_range = 7
	light_color = "#ff3232"

	var/detecting = 1
	var/buildstage = 2 // 2 = complete, 1 = no wires, 0 = circuit gone
	COOLDOWN_DECLARE(last_alarm)
	var/area/myarea = null
	//Has this firealarm been triggered by its enviroment?
	var/triggered = FALSE

	var/alarm_active = FALSE
	///Беспламенная тревога по жару уже поднята для текущей горячей серии.
	///Снимается сама, когда воздух возвращается ниже ATMOS_HEAT_ALARM_HYSTERESIS
	///под порогом. См. should_atmos_process().
	var/heat_alarm_latched = FALSE
	var/wire_override = FALSE
	var/button_wire_cut = FALSE

/obj/machinery/firealarm/directional/north //Pixel offsets get overwritten on New()
	pixel_y = 28

/obj/machinery/firealarm/directional/south
	pixel_y = -28

/obj/machinery/firealarm/directional/east
	pixel_x = 28

/obj/machinery/firealarm/directional/west
	pixel_x = -28

/obj/machinery/firealarm/Initialize(mapload, dir, building)
	. = ..()
	if(dir)
		src.setDir(dir)
	if(building)
		buildstage = 0
		panel_open = TRUE
		pixel_x = (dir & 3)? 0 : (dir == 4 ? -24 : 24)
		pixel_y = (dir & 3)? (dir ==1 ? -24 : 24) : 0
	update_icon()
	myarea = get_base_area(src)
	LAZYADD(myarea.firealarms, src)
	myarea.refresh_fire_detect()

	if(buildstage == 2)
		set_wires(new /datum/wires/firealarm(src))
	register_context()
	// Hot AIR detection: temperature_expose only fires from a hotspot touching
	// this very tile, so a room could be lethally hot with no flame and no
	// alarm. The exposure element covers the flameless case.
	AddElement(/datum/element/atmos_sensitive, mapload)

/obj/machinery/firealarm/on_area_swap(area/old_area, area/new_area)
	. = ..()
	// Сломанная/разобранная сигнализация снята с учёта в obj_break() - в новую зону её
	// возвращать нельзя, иначе разбитая коробка снова начинала бы считаться исправным детектором.
	var/was_registered = myarea && (src in myarea.firealarms)
	if(myarea)
		// Тревогу гасим так же, как в Destroy(): без этого покинутая зона навсегда
		// оставалась с fire = TRUE и захлопнутыми файрлоками.
		myarea.firereset(src)
		// firereset() зовёт clear_alarm(), а тот определяет область лениво через get_area(src) -
		// турф к этому моменту уже переписан на новую зону, поэтому у старой тревогу
		// снимаем адресно.
		myarea.alarm_manager.clear_alarm_from_area(ALARM_FIRE, myarea)
		LAZYREMOVE(myarea.firealarms, src)
		myarea.refresh_fire_detect()
	myarea = get_base_area(src)
	if(myarea && was_registered)
		LAZYADD(myarea.firealarms, src)
		myarea.refresh_fire_detect()

/obj/machinery/firealarm/add_context(atom/source, list/context, obj/item/held_item, mob/living/user)
	. = ..()
	if(can_use_button())
		LAZYSET(context[SCREENTIP_CONTEXT_CTRL_LMB], INTENT_ANY, "Разблокировать фаерлоки зоны")
		. = CONTEXTUAL_SCREENTIP_SET

	if(isnull(held_item) && can_use_button())
		var/area/location = get_area(src)
		LAZYSET(context[SCREENTIP_CONTEXT_LMB], INTENT_ANY, (location.fire ? "Выключить тревогу" : "Включить тревогу"))
		return CONTEXTUAL_SCREENTIP_SET

/obj/machinery/firealarm/Destroy()
	myarea.firereset(src)
	LAZYREMOVE(myarea.firealarms, src)
	myarea.refresh_fire_detect()

	qdel(wires)
	wires = null

	return ..()

/obj/machinery/firealarm/power_change()
	..()
	update_icon()

/obj/machinery/firealarm/update_icon_state()
	if(panel_open)
		icon_state = "fire_b[buildstage]"
		return

	if(machine_stat & BROKEN)
		icon_state = "firex"
		set_light(0)
		return

	if(machine_stat & NOPOWER)
		icon_state = "firep"
		set_light(0)
		return

	else if(triggered)
		icon_state = "fire1"
		set_light(5, 0.8, COLOR_RED_LIGHT)

	icon_state = "fire0"
	set_light(2, 1, COLOR_GREEN)

/obj/machinery/firealarm/update_overlays()
	. = ..()
	SSvis_overlays.remove_vis_overlay(src, managed_vis_overlays)

	. += "fire_overlay"

	if(is_station_level(z))
		. += "fire_[GLOB.security_level]"
		. += mutable_appearance(icon, "overlay_[NUM2SECLEVEL(GLOB.security_level)]")
		. += emissive_appearance(icon, "overlay_[NUM2SECLEVEL(GLOB.security_level)]", offset_spokesman = src)
	else
		. += "overlay_[NUM2SECLEVEL(SEC_LEVEL_GREEN)]"
		. += mutable_appearance(icon, "overlay_[NUM2SECLEVEL(GLOB.security_level)]")
		. += emissive_appearance(icon, "overlay_[NUM2SECLEVEL(GLOB.security_level)]", offset_spokesman = src)

	if(obj_flags & EMAGGED)
		. += "overlay_emagged"
		. += mutable_appearance(icon, "overlay_emagged")
		. += emissive_appearance(icon, "overlay_emagged", offset_spokesman = src)
	else
		. += "fire_on"
		. += mutable_appearance(icon, "fire_on")
		. += emissive_appearance(icon, "fire_on", offset_spokesman = src)

/obj/machinery/firealarm/examine(mob/user)
	. = ..()
	switch(buildstage)
		if(0)
			. += span_notice("В корпусе отсутствует <b>электроника</b>. Корпус прикручен к стене <b>болтами</b>.")
		if(1)
			. += span_notice("Плата управления установлена, но <b>проводка отсутствует</b>. Плата <b>плохо закреплена</b> в корпусе.")
		if(2)
			if(panel_open)
				. += span_notice("Панель обслуживания <b>открыта</b>, наружу свисают <b>провода</b>.")
			else
				. += span_notice("Панель обслуживания <b>закрыта</b>.")
	if(machine_stat & BROKEN)
		. += span_warning("Плата управления <b>разрушена</b> и требует замены.")
	else if(panel_open && obj_integrity < max_integrity)
		. += span_notice("<b>Сварные швы</b> на корпусе повреждены.")
	. += span_notice("Текущий уровень угрозы: <b><u>[SECURITY_LEVEL_COLORED_UPPERTEXT(GLOB.security_level)]</u></b>.")
	. += span_notice("Фаерлоков с блокировкой автозакрытия дольше [DisplayTimeText(FIRELOCK_MANUAL_OVERRIDE_GRACE)] в зоне: <b>[length(get_blocked_firelocks())]</b>.")
	if(buildstage == 2 && !panel_open)
		. += span_notice("Ctrl-клик снимает все блокировки автозакрытия фаерлоков зоны, включая краткие.")

// Кнопка доступна только у полностью собранной сигнализации с закрытой панелью.
/obj/machinery/firealarm/proc/can_use_button()
	return buildstage == 2 && !panel_open && is_operational() && !wire_override && !button_wire_cut

/obj/machinery/firealarm/proc/get_blocked_firelocks(include_manual_grace = FALSE)
	var/list/blocked_firelocks = list()
	for(var/area/affected_area as anything in get_sub_areas(myarea))
		for(var/obj/machinery/door/firedoor/firelock as anything in affected_area.firedoors)
			if(QDELETED(firelock) || firelock.can_auto_close())
				continue
			if(!include_manual_grace && firelock.should_block_on_ctrl_click())
				continue
			blocked_firelocks[firelock] = TRUE
	return blocked_firelocks

/obj/machinery/firealarm/emp_act(severity)
	. = ..()

	if (. & EMP_PROTECT_SELF)
		return

	if(prob(severity/1.8))
		alarm()

/obj/machinery/firealarm/emag_act(mob/user)
	. = ..()
	if(obj_flags & EMAGGED)
		return
	log_admin("[key_name(usr)] emagged [src] at [AREACOORD(src)]")
	obj_flags |= EMAGGED
	update_icon()
	myarea?.refresh_fire_detect()
	if(user)
		user.visible_message("<span class='warning'>Sparks fly out of [src]!</span>",
							"<span class='notice'>You emag [src], disabling its thermal sensors.</span>")
	playsound(src, "sparks", 50, 1)
	return TRUE

/obj/machinery/firealarm/temperature_expose(datum/gas_mixture/air, temperature, volume)
	if((temperature > T0C + 200 || temperature < BODYTEMP_COLD_DAMAGE_LIMIT) && COOLDOWN_FINISHED(src, last_alarm) && !(obj_flags & EMAGGED) && detecting && !machine_stat)
		alarm()
	..()

// Heat only: cold rooms are the decompression/firelock paths' business, and a
// breached room would otherwise double-alarm from both systems at once.
//
// Взводится один раз на горячую серию. process_exposure() зовёт atmos_expose()
// каждый фаер SSair, пока условие держится, а держится оно в турбинном зале или
// камере сгорания до конца раунда: сирена и захлопывание файрлоков раз в
// FIREALARM_COOLDOWN, и кнопка сброса не может выиграть - через 6.7 секунды
// тревога поднималась заново. Пока взвод стоит, слушаем только возврат воздуха
// ниже полосы: он и перевзводит детектор на следующую серию.
/obj/machinery/firealarm/should_atmos_process(datum/gas_mixture/exposed_air, exposed_temperature)
	if(buildstage != 2 || !detecting || (obj_flags & EMAGGED) || machine_stat)
		return FALSE
	if(heat_alarm_latched)
		return exposed_temperature < ATMOS_HEAT_ALARM_TEMPERATURE - ATMOS_HEAT_ALARM_HYSTERESIS
	return exposed_temperature > ATMOS_HEAT_ALARM_TEMPERATURE

/obj/machinery/firealarm/atmos_expose(datum/gas_mixture/exposed_air, exposed_temperature)
	if(heat_alarm_latched)
		heat_alarm_latched = FALSE
		return
	heat_alarm_latched = TRUE
	alarm()

/// Единственная точка, где меняется детекция. Провод в сигнализации гасит не
/// только её собственный термометр, но и датчики пожарных шлюзов зоны: это
/// штатный способ снять автоматику с комнаты, которую греют или морозят
/// намеренно, и он же ответ на "тревога сработала, а выключить нечем".
/obj/machinery/firealarm/proc/set_detecting(new_state)
	new_state = !!new_state
	if(detecting == new_state)
		return
	detecting = new_state
	if(!detecting)
		// Взведённый беспламенный детектор снимается вместе с детекцией, иначе
		// после обратного подключения провода он промолчит о настоящем пожаре.
		heat_alarm_latched = FALSE
	myarea?.refresh_fire_detect()

/obj/machinery/firealarm/proc/alarm(mob/user)
	if(buildstage != 2 || !is_operational())
		return
	// Кулдаун сдерживает сирену и автоматику, но не ручное нажатие сразу после сброса.
	var/siren_ready = COOLDOWN_FINISHED(src, last_alarm)
	if(!siren_ready && !user)
		return
	var/area/A = get_base_area(src)
	A.firealert(src, manual = !!user)
	if(siren_ready)
		COOLDOWN_START(src, last_alarm, FIREALARM_COOLDOWN)
		playsound(loc, 'goon/sound/machinery/FireAlarm.ogg', 75)
	if(user)
		log_game("[user] triggered a fire alarm at [COORD(src)]")

	alarm_active = TRUE

/obj/machinery/firealarm/proc/reset(mob/user)
	if(buildstage != 2 || !is_operational())
		return
	// Нажатие кнопки - это подтверждение "я знаю, здесь горячо". Взводим
	// беспламенный детектор, чтобы он не поднял ту же тревогу заново, пока
	// воздух не остынет и не нагреется снова. Взводим ТОЛЬКО на горячем: на
	// холодном взвод снимается лишь новым сигналом с турфа, а покоящийся турф
	// его не шлёт - и настоящий пожар потом остался бы незамеченным.
	var/turf/open/here = loc
	if(istype(here) && here.air && here.air.return_temperature() > ATMOS_HEAT_ALARM_TEMPERATURE)
		heat_alarm_latched = TRUE
	var/area/A = get_base_area(src)
	A.firereset(manual = !!user)
	if(user)
		log_game("[user] reset a fire alarm at [COORD(src)]")

	alarm_active = FALSE

/obj/machinery/firealarm/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	if(buildstage != 2 || panel_open)
		return
	add_fingerprint(user)
	var/area/A = get_base_area(src)
	if(!can_use_button())
		balloon_alert(user, "не отвечает!")
	else if(A.fire)
		reset(user)
		balloon_alert(user, "деактивировано")
	else
		alarm(user)
		balloon_alert(user, "активировано")

/obj/machinery/firealarm/attack_ai(mob/user)
	return attack_hand(user)

/obj/machinery/firealarm/attack_robot(mob/user)
	return attack_hand(user)

/obj/machinery/firealarm/CtrlClick(mob/user)
	if(!user.canUseTopic(src, be_close = TRUE))
		return
	if(!can_use_button())
		balloon_alert(user, "сигнализация не отвечает!")
		return
	add_fingerprint(user)
	var/list/blocked_firelocks = get_blocked_firelocks(include_manual_grace = TRUE)
	if(!length(blocked_firelocks))
		balloon_alert(user, "заблокированных фаерлоков нет")
		return
	for(var/obj/machinery/door/firedoor/firelock as anything in blocked_firelocks)
		firelock.unblock_automatic_closing()
	balloon_alert(user, "блокировки фаерлоков сняты")
	log_game("[key_name(user)] снял блокировки автозакрытия [length(blocked_firelocks)] фаерлоков через пожарную сигнализацию в [AREACOORD(src)]")

/obj/machinery/firealarm/attackby(obj/item/W, mob/user, params)
	add_fingerprint(user)

	if(W.tool_behaviour == TOOL_SCREWDRIVER && buildstage == 2)
		W.play_tool_sound(src)
		panel_open = !panel_open
		to_chat(user, "<span class='notice'>The wires have been [panel_open ? "exposed" : "unexposed"].</span>")
		update_icon()
		return

	if(panel_open)

		if(buildstage == 2 && is_wire_tool(W) && user.a_intent == INTENT_HELP)
			wires.interact(user)
			return

		if((W.tool_behaviour == TOOL_WELDER) && user.a_intent == INTENT_HELP)
			if(obj_integrity < max_integrity)
				if(!W.tool_start_check(user, amount=0))
					return

				to_chat(user, "<span class='notice'>Вы начинаете чинить [src]...</span>")
				if(W.use_tool(src, user, 40, volume=50))
					obj_integrity = max_integrity
					to_chat(user, "<span class='notice'>Вы починили [src].</span>")
			else
				to_chat(user, "<span class='warning'>[src] is already in good condition!</span>")
			return

		switch(buildstage)
			if(2)
				if(W.tool_behaviour == TOOL_WIRECUTTER && !(user.a_intent == INTENT_HELP))
					buildstage = 1
					W.play_tool_sound(src)
					new /obj/item/stack/cable_coil(user.loc, 5)
					to_chat(user, "<span class='notice'>You cut the wires from \the [src].</span>")

					alarm_active = FALSE
					wire_override = FALSE
					button_wire_cut = FALSE
					qdel(wires)
					wires = null
					atmos_conditions_changed()

					update_icon()
					return
			if(1)
				if(istype(W, /obj/item/stack/cable_coil))
					if(!W.use_tool(src, user, 0, 5))
						to_chat(user, "<span class='warning'>You need more cable for this!</span>")
					else
						buildstage = 2
						to_chat(user, "<span class='notice'>You wire \the [src].</span>")

						set_wires(new /datum/wires/firealarm(src))
						atmos_conditions_changed()

						update_icon()
					return

				else if(W.tool_behaviour == TOOL_CROWBAR)
					user.visible_message("[user.name] removes the electronics from [src.name].", \
										"<span class='notice'>You start prying out the circuit...</span>")
					if(W.use_tool(src, user, 20, volume=50))
						if(buildstage == 1)
							if(machine_stat & BROKEN)
								to_chat(user, "<span class='notice'>You remove the destroyed circuit.</span>")
								set_machine_stat(machine_stat & ~BROKEN)
							else
								to_chat(user, "<span class='notice'>You pry out the circuit.</span>")
								new /obj/item/electronics/firealarm(user.loc)
							buildstage = 0
							update_icon()
					return
			if(0)
				if(istype(W, /obj/item/electronics/firealarm))
					to_chat(user, "<span class='notice'>You insert the circuit.</span>")
					qdel(W)
					buildstage = 1
					update_icon()
					return

				else if(istype(W, /obj/item/electroadaptive_pseudocircuit))
					var/obj/item/electroadaptive_pseudocircuit/P = W
					if(!P.adapt_circuit(user, 15))
						return
					user.visible_message("<span class='notice'>[user] fabricates a circuit and places it into [src].</span>", \
					"<span class='notice'>You adapt a fire alarm circuit and slot it into the assembly.</span>")
					buildstage = 1
					update_icon()
					return

				else if(W.tool_behaviour == TOOL_WRENCH)
					user.visible_message("[user] removes the fire alarm assembly from the wall.", \
										 "<span class='notice'>You remove the fire alarm assembly from the wall.</span>")
					var/obj/item/wallframe/firealarm/frame = new /obj/item/wallframe/firealarm()
					frame.forceMove(user.drop_location())
					W.play_tool_sound(src)
					qdel(src)
					return
	return ..()

/obj/machinery/firealarm/rcd_vals(mob/user, obj/item/construction/rcd/the_rcd)
	if((buildstage == 0) && (the_rcd.construction_upgrades & RCD_UPGRADE_SIMPLE_CIRCUITS))
		return list("mode" = RCD_UPGRADE_SIMPLE_CIRCUITS, "delay" = 20, "cost" = 1)
	return FALSE

/obj/machinery/firealarm/rcd_act(mob/user, obj/item/construction/rcd/the_rcd, passed_mode)
	switch(passed_mode)
		if(RCD_UPGRADE_SIMPLE_CIRCUITS)
			user.visible_message("<span class='notice'>[user] fabricates a circuit and places it into [src].</span>", \
			"<span class='notice'>You adapt a fire alarm circuit and slot it into the assembly.</span>")
			buildstage = 1
			update_icon()
			return TRUE
	return FALSE

/obj/machinery/firealarm/take_damage(damage_amount, damage_type = BRUTE, damage_flag = 0, sound_effect = 1, attack_dir)
	. = ..()
	if(.) // Получено повреждение.
		if(obj_integrity > 0 && !(machine_stat & BROKEN) && buildstage == 2 && !panel_open)
			if(prob(33))
				alarm()

/obj/machinery/firealarm/singularity_pull(S, current_size)
	if (current_size >= STAGE_FIVE) // If the singulo is strong enough to pull anchored objects, the fire alarm experiences integrity failure
		deconstruct()
	..()

/obj/machinery/firealarm/obj_break(damage_flag)
	if(!(machine_stat & BROKEN) && !(flags_1 & NODECONSTRUCT_1) && buildstage != 0) //can't break the electronics if there isn't any inside.
		LAZYREMOVE(myarea.firealarms, src)
		myarea.refresh_fire_detect()
		set_machine_stat(machine_stat | BROKEN)
		update_icon()

/obj/machinery/firealarm/deconstruct(disassembled = TRUE)
	if(!(flags_1 & NODECONSTRUCT_1))
		new /obj/item/stack/sheet/metal(loc, 1)
		if(!(machine_stat & BROKEN))
			var/obj/item/I = new /obj/item/electronics/firealarm(loc)
			if(!disassembled)
				I.obj_integrity = I.max_integrity * 0.5
		new /obj/item/stack/cable_coil(loc, 3)
	qdel(src)

/obj/machinery/firealarm/proc/update_fire_light(fire)
	if(fire == !!light_power)
		return  // do nothing if we're already active
	if(fire)
		set_light(l_power = 0.8)
	else
		set_light(l_power = 0)

/*
 * Return of Party button
 */

/area
	var/party = FALSE

/obj/machinery/firealarm/partyalarm
	name = "\improper PARTY BUTTON"
	desc = "Кубинец Пит в доме!"
	var/static/party_overlay

/obj/machinery/firealarm/partyalarm/reset()
	if (machine_stat & (NOPOWER|BROKEN))
		return
	var/area/A = get_base_area(src)
	if (!A || !A.party)
		return
	A.party = FALSE
	A.cut_overlay(party_overlay)

/obj/machinery/firealarm/partyalarm/alarm()
	if (machine_stat & (NOPOWER|BROKEN))
		return
	var/area/A = get_base_area(src)
	if (!A || A.party || A.name == "Space")
		return
	A.party = TRUE
	if (!party_overlay)
		party_overlay = iconstate2appearance('icons/turf/areas.dmi', "party")
	A.add_overlay(party_overlay)
