/datum/component/ammo_hud
	// SPLURT EDIT START - FIX AMMO COUNTER HUD
	/// The ammo counter screen object itself
	var/atom/movable/screen/ammo_counter/hud
	/// A weakref to the mob who currently owns the hud
	var/datum/weakref/current_hud_owner
	// SPLURT EDIT END - FIX AMMO COUNTER HUD
/datum/component/ammo_hud/Initialize()
	. = ..()
	if(!istype(parent, /obj/item/gun) && !istype(parent, /obj/item/weldingtool))
		return COMPONENT_INCOMPATIBLE
	RegisterSignal(parent, COMSIG_ITEM_EQUIPPED, PROC_REF(wake_up))

/datum/component/ammo_hud/Destroy()
	turn_off()
	return ..()

/datum/component/ammo_hud/proc/wake_up(datum/source, mob/user, slot)
	SIGNAL_HANDLER

	if(istype(user, /mob/living/carbon/human))
		var/mob/living/carbon/human/H = user
		if(H.is_holding(parent))
			if(!is_smartlink_enabled(H)) //BLUEMOON ADD: преф "Смартлинк" и квирк "Несовместимость со смартлинком" управляют показом боевого HUD
				turn_off()
				return
			if(H.hud_used)
				var/atom/movable/screen/ammo_counter/counter = H.hud_used.ammo_counter
				// SPLURT EDIT START - FIX AMMO COUNTER HUD
				// Счётчик уже показывает другое оружие - не держим его без подписки на удаление.
				if(!counter.on)
					hud = counter
					current_hud_owner = WEAKREF(user)
					RegisterSignal(user, COMSIG_PARENT_QDELETING, PROC_REF(turn_off))
					turn_on()
				// SPLURT EDIT END - FIX AMMO COUNTER HUD
		else
			turn_off()

// BLUEMOON ADD START
/// Может ли юзер видеть боевой HUD: преф "Смартлинк" включён и нет квирка "Несовместимость со смартлинком"
/datum/component/ammo_hud/proc/is_smartlink_enabled(mob/living/carbon/human/H)
	if(H.has_quirk(/datum/quirk/smartlink_incompatible))
		return FALSE
	if(H.client?.prefs && !H.client.prefs.smartlink)
		return FALSE
	return TRUE

/// Пересчёт состояния HUD для удерживаемого предмета, переиспользует eligibility из wake_up()
/datum/component/ammo_hud/proc/recalculate_ammo_hud(mob/living/carbon/human/user)
	wake_up(parent, user, null)

/// Пересчёт боевого HUD для всех предметов, удерживаемых юзером в руках
/mob/proc/refresh_ammo_hud()
	if(!ishuman(src))
		return
	var/mob/living/carbon/human/H = src
	for(var/obj/item/held in list(H.get_active_held_item(), H.get_inactive_held_item()))
		var/datum/component/ammo_hud/ammo_component = held?.GetComponent(/datum/component/ammo_hud)
		ammo_component?.recalculate_ammo_hud(H)
// BLUEMOON ADD END

/datum/component/ammo_hud/proc/turn_on()
	SIGNAL_HANDLER

	RegisterSignal(hud, COMSIG_PARENT_QDELETING, PROC_REF(turn_off)) // SPLURT EDIT - FIX AMMO COUNTER HUD
	RegisterSignal(parent, COMSIG_PARENT_PREQDELETED, PROC_REF(turn_off))
	RegisterSignal(parent, COMSIG_ITEM_DROPPED, PROC_REF(on_dropped))
	RegisterSignal(parent, COMSIG_UPDATE_AMMO_HUD, PROC_REF(update_hud))

	hud.turn_on()
	update_hud()

/// Счётчик освобождается - его подхватывает оружие, оставшееся в другой руке.
/datum/component/ammo_hud/proc/on_dropped(datum/source, mob/user)
	SIGNAL_HANDLER
	var/mob/owner = current_hud_owner?.resolve()
	turn_off()
	owner?.refresh_ammo_hud()

/datum/component/ammo_hud/proc/turn_off()
	SIGNAL_HANDLER

	UnregisterSignal(parent, list(COMSIG_PARENT_PREQDELETED, COMSIG_ITEM_DROPPED, COMSIG_UPDATE_AMMO_HUD))
	// SPLURT EDIT START - FIX AMMO COUNTER HUD
	var/mob/living/carbon/human/current_owner = current_hud_owner?.resolve()
	if(isnull(current_owner))
		current_hud_owner = null
	else
		UnregisterSignal(current_owner, COMSIG_PARENT_QDELETING)
	// SPLURT EDIT END - FIX AMMO COUNTER HUD

	if(hud)
		hud.turn_off()
		UnregisterSignal(hud, COMSIG_PARENT_QDELETING)	// SPLURT EDIT - FIX COUNTING HUD
		hud = null

	current_hud_owner = null // SPLURT EDIT - FIX AMMO COUNTER HUD

/// Returns get_ammo() with the appropriate args passed to it - some guns like the revolver and bow are special cases
/datum/component/ammo_hud/proc/get_accurate_ammo_count(obj/item/gun/ballistic/the_gun)
	// fucking revolvers indeed - do not count empty or chambered rounds for the display HUD
	if(istype(the_gun, /obj/item/gun/ballistic/revolver))
		var/obj/item/gun/ballistic/revolver/the_revolver = the_gun
		return the_revolver.get_ammo(countchambered = FALSE, countempties = FALSE)

	// bows are also weird and shouldn't count the chambered
	if(istype(the_gun, /obj/item/gun/ballistic/bow))
		return the_gun.get_ammo(countchambered = FALSE)

	return the_gun.get_ammo(countchambered = TRUE)


/datum/component/ammo_hud/proc/update_hud()
	SIGNAL_HANDLER
	if(istype(parent, /obj/item/gun/ballistic))
		var/obj/item/gun/ballistic/pew = parent
		hud.maptext = null
		hud.icon_state = "backing"
		var/backing_color = COLOR_CYAN
		if(!pew.magazine)
			hud.set_hud(backing_color, "oe", "te", "he", "no_mag")
			return
		if(!pew.get_ammo())
			hud.set_hud(backing_color, "oe", "te", "he", "empty_flash")
			return

		var/indicator
		var/rounds = num2text(get_accurate_ammo_count(pew))
		var/oth_o
		var/oth_t
		var/oth_h

		switch(length(rounds))
			if(1)
				oth_o = "o[rounds[1]]"
			if(2)
				oth_o = "o[rounds[2]]"
				oth_t = "t[rounds[1]]"
			if(3)
				oth_o = "o[rounds[3]]"
				oth_t = "t[rounds[2]]"
				oth_h = "h[rounds[1]]"
			else
				oth_o = "o9"
				oth_t = "t9"
				oth_h = "h9"
		hud.set_hud(backing_color, oth_o, oth_t, oth_h, indicator)

	else if(istype(parent, /obj/item/gun/energy))
		var/obj/item/gun/energy/pew = parent
		hud.icon_state = "eammo_counter"
		hud.cut_overlays()
		hud.maptext_x = -12
		if(!length(pew.ammo_type))
			hud.icon_state = "eammo_counter_empty"
			hud.maptext = null
			return
		var/obj/item/ammo_casing/energy/shot = pew.ammo_type[pew.current_firemode_index]
		var/batt_percent = 0
		var/shot_cost_percent = 0
		if(pew.cell)
			batt_percent = FLOOR(clamp(pew.cell.charge / pew.cell.maxcharge, 0, 1) * 100, 1)
			shot_cost_percent = FLOOR(clamp(shot.e_cost / pew.cell.maxcharge, 0, 1) * 100, 1)
		if(batt_percent > 99 || shot_cost_percent > 99)
			hud.maptext_x = -12
		else
			hud.maptext_x = -8
		if(!pew.can_shoot())
			hud.icon_state = "eammo_counter_empty"
			hud.maptext = "<div align='center' valign='middle' style='position:relative'><font color='[COLOR_RED]'><b>[batt_percent]%</b></font><br><font color='[COLOR_CYAN]'>[shot_cost_percent]%</font></div>"
			return
		if(batt_percent <= 25)
			hud.maptext = "<div align='center' valign='middle' style='position:relative'><font color='[COLOR_YELLOW]'><b>[batt_percent]%</b></font><br><font color='[COLOR_CYAN]'>[shot_cost_percent]%</font></div>"
			return
		hud.maptext = "<div align='center' valign='middle' style='position:relative'><font color='[COLOR_VIBRANT_LIME]'><b>[batt_percent]%</b></font><br><font color='[COLOR_CYAN]'>[shot_cost_percent]%</font></div>"

	else if(istype(parent, /obj/item/gun/microfusion))
		var/obj/item/gun/microfusion/rifle = parent
		hud.cut_overlays()
		hud.maptext = null
		if(!rifle.phase_emitter || !rifle.cell)
			hud.icon_state = "microfusion_counter_no_emitter"
			return
		var/heat_state = rifle.phase_emitter.get_heat_icon_state()
		hud.icon_state = "microfusion_counter_[heat_state]"
		if(rifle.phase_emitter.damaged)
			return
		var/charge_percent = FLOOR(clamp(rifle.cell.percent(), 0, 100), 1)
		var/shot_cost_percent = FLOOR(clamp(rifle.lens.e_cost * 100 / rifle.cell.maxcharge, 0, 100), 1)
		var/charge_color = COLOR_VIBRANT_LIME
		if(!rifle.can_shoot())
			charge_color = COLOR_RED
		else if(charge_percent <= 25)
			charge_color = COLOR_YELLOW
		hud.maptext_x = charge_percent == 100 || shot_cost_percent == 100 ? -12 : -8
		hud.maptext = "<div align='center' valign='middle' style='position:relative'><font color='[charge_color]'><b>[charge_percent]%</b></font><br><font color='[COLOR_CYAN]'>[shot_cost_percent]%</font></div>"

	else if(istype(parent, /obj/item/weldingtool))
		var/obj/item/weldingtool/welder = parent
		hud.maptext = null
		var/backing_color = COLOR_TAN_ORANGE
		hud.icon_state = "backing"

		if(welder.get_fuel() < 1)
			hud.set_hud(backing_color, "oe", "te", "he", "empty_flash")
			return

		var/indicator
		var/fuel = num2text(welder.get_fuel())
		var/oth_o
		var/oth_t
		var/oth_h

		if(welder.welding)
			indicator = "flame_on"
		else
			indicator = "flame_off"

		fuel = num2text(welder.get_fuel())

		switch(length(fuel))
			if(1)
				oth_o = "o[fuel[1]]"
			if(2)
				oth_o = "o[fuel[2]]"
				oth_t = "t[fuel[1]]"
			if(3)
				oth_o = "o[fuel[3]]"
				oth_t = "t[fuel[2]]"
				oth_h = "h[fuel[1]]"
			else
				oth_o = "o9"
				oth_t = "t9"
				oth_h = "h9"
		hud.set_hud(backing_color, oth_o, oth_t, oth_h, indicator)


/obj/item/gun/ballistic/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ammo_hud)

/obj/item/gun/energy/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ammo_hud)

/obj/item/weldingtool/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ammo_hud)


// BLUEMOON EDIT ADDITION START - сигналы обновления счётчика патронов
// Патронное оружие дергает update_icon() при любом изменении состояния
// (выстрел, смена магазина, разрядка камеры и т.д.), так что ловим его,
// чтобы HUD обновлялся.
/obj/item/gun/ballistic/update_icon()
	. = ..()
	SEND_SIGNAL(src, COMSIG_UPDATE_AMMO_HUD)

/obj/item/gun/energy/update_icon()
	. = ..()
	SEND_SIGNAL(src, COMSIG_UPDATE_AMMO_HUD)

/obj/item/gun/energy/select_fire(mob/living/user)
	. = ..()
	SEND_SIGNAL(src, COMSIG_UPDATE_AMMO_HUD)

// Для само-заряжающихся энергетических стволов показываем проценты вживую.
/obj/item/gun/energy/process()
	. = ..()
	if(selfcharge && cell && cell.percent() < 100)
		SEND_SIGNAL(src, COMSIG_UPDATE_AMMO_HUD)

/obj/item/weldingtool/switched_on(mob/user)
	. = ..()
	SEND_SIGNAL(src, COMSIG_UPDATE_AMMO_HUD)

/obj/item/weldingtool/switched_off(mob/user)
	. = ..()
	SEND_SIGNAL(src, COMSIG_UPDATE_AMMO_HUD)

// Горелка жрёт топливо через use(), так что следим и за ним.
/obj/item/weldingtool/use(used = 0)
	. = ..()
	if(.)
		SEND_SIGNAL(src, COMSIG_UPDATE_AMMO_HUD)
// BLUEMOON EDIT ADDITION END
