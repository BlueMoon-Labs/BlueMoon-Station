/obj/item/stock_parts/cell
	name = "power cell"
	desc = "A rechargeable electrochemical power cell."
	icon = 'icons/obj/power.dmi'
	icon_state = "cell"
	item_state = "cell"
	lefthand_file = 'icons/mob/inhands/misc/devices_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/devices_righthand.dmi'
	force = 5
	throwforce = 5
	throw_speed = 2
	throw_range = 5
	w_class = WEIGHT_CLASS_SMALL
	var/charging_icon = "cell_in" /// The charge overlay icon file for the cell charge lights
	var/connector_type = null
	var/charge = 0	// note %age conveted to actual charge in New
	var/maxcharge = 1000
	custom_materials = list(/datum/material/iron=700, /datum/material/glass=50)
	var/start_charged = TRUE
	grind_results = list(/datum/reagent/lithium = 15, /datum/reagent/iron = 5, /datum/reagent/silicon = 5)
	var/rigged = FALSE	// true if rigged to explode
	var/chargerate = 100 //how much power is given every tick in a recharger
	var/self_recharge = 0 //does it self recharge, over time, or not?
	var/ratingdesc = TRUE
	///If it's a grown that acts as a battery, add a wire overlay to it.
	var/grown_battery = FALSE
	/// If true, add the o1 and o2 overlays based on charge level.
	var/has_charge_overlay = TRUE
	rad_flags = RAD_NO_CONTAMINATE // Prevent the same cheese as with the stock parts

	/// If a cell emits any radiation
	var/cell_is_radioactive = FALSE
	/// The strength of emmited radiation
	var/rad_strength = 0

/datum/body_modification/stock_parts_cell
	item_type = /obj/item/stock_parts/cell
	group = list(
		"slot" = ORGAN_SLOT_POWER_CELL,
		"label" = "Аккумулятор",
		"socket_type" = /datum/organ_socket/item/cell,
		"options" = list(list(
			"id" = "stock",
			"label" = "Штатная супербатарея",
			"cost" = 0,
		)),
		"base" = /obj/item/stock_parts/cell,
	)
	option = list("id" = "basic", "label" = "Обычная — 1 000", "cost" = -3, "path" = /obj/item/stock_parts/cell, "slot" = ORGAN_SLOT_POWER_CELL)

/obj/item/stock_parts/cell/get_cell()
	return src

// Админское восстановление заряжает установленный экземпляр без обычного обмена и его побочных эффектов.
/obj/item/stock_parts/cell/fully_heal_organ(admin_revive)
	. = ..()
	if(admin_revive)
		charge = maxcharge
		update_icon()

/obj/item/stock_parts/cell/Initialize(mapload, override_maxcharge)
	. = ..()
	if(self_recharge)
		START_PROCESSING(SSobj, src)
	create_reagents(5, INJECTABLE | DRAINABLE)
	if (override_maxcharge)
		maxcharge = override_maxcharge
	if(start_charged)
		charge = maxcharge
	if(ratingdesc)
		desc += " This one has a rating of [DisplayEnergy(maxcharge)], and you should not swallow it."
	update_icon()

/obj/item/stock_parts/cell/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/stock_parts/cell/vv_edit_var(var_name, var_value)
	switch(var_name)
		if(NAMEOF(src, self_recharge))
			if(var_value)
				START_PROCESSING(SSobj, src)
			else
				STOP_PROCESSING(SSobj, src)
	. = ..()

/obj/item/stock_parts/cell/process()
	var/has_process = self_recharge || cell_is_radioactive
	if(has_process)
		if(self_recharge)
			if(give(chargerate * 0.25) && iscarbon(loc) && installed_in_body(loc))
				SEND_SIGNAL(loc, COMSIG_CARBON_POWER_UPDATED)
		if(cell_is_radioactive)
			irradiate()
	else
		return PROCESS_KILL

/// Proc for radioactive cells made with uranium and considered as contaminating its surroundings
/obj/item/stock_parts/cell/proc/irradiate(datum/component/radioactive/Comp)
	AddComponent(/datum/component/radioactive, 0, src, 0)
	Comp = GetComponent(/datum/component/radioactive)
	Comp.set_strength(round(rad_strength*(charge < maxcharge ? 1 : 0.5), 0.5)) // Округляем к ближайшей целой половине

/obj/item/stock_parts/cell/update_overlays()
	. = ..()
	if(grown_battery)
		. += image('icons/obj/power.dmi', "grown_wires")
		return
	if(has_charge_overlay)
		var/indicator = charge_overlay_state()
		if(indicator)
			. += indicator

/obj/item/stock_parts/cell/proc/charge_overlay_state()
	var/charge_percent = percent()
	if(charge_percent < 1)
		return
	if(charge_percent >= 98)
		return "cell-o2"
	if(charge_percent >= 6)
		return "cell-o1"
	return "cell-o1_blink"

// Заряд мог измениться вне обмена с телом. Сверяемся с последней отрисовкой самой ячейки.
/obj/item/stock_parts/cell/proc/charge_indicator_is_current()
	if(grown_battery || !has_charge_overlay || (resistance_flags & ON_FIRE) || LAZYLEN(managed_vis_overlays))
		return FALSE
	if(comp_lookup?[COMSIG_ATOM_UPDATE_ICON] || comp_lookup?[COMSIG_ATOM_UPDATE_ICON_STATE] || comp_lookup?[COMSIG_ATOM_UPDATE_OVERLAYS] || comp_lookup?[COMSIG_ATOM_UPDATED_ICON])
		return FALSE
	var/indicator = charge_overlay_state()
	var/expected = indicator ? iconstate2appearance(icon, indicator) : null
	if(blocks_emissive == EMISSIVE_BLOCK_NONE)
		return managed_overlays == expected
	if(blocks_emissive != EMISSIVE_BLOCK_GENERIC)
		return FALSE
	// Штатный блокер идёт первым. Без индикатора update_icon хранит его без списка.
	var/mutable_appearance/blocker
	if(indicator)
		if(!islist(managed_overlays) || length(managed_overlays) != 2 || managed_overlays[2] != expected)
			return FALSE
		blocker = managed_overlays[1]
	else
		blocker = managed_overlays
	if(!isappearance(blocker) || blocker.icon != icon || blocker.icon_state != icon_state || blocker.dir != dir || blocker.alpha != alpha)
		return FALSE
	// update_emissive_block добавляет флаги предмета к исходным флагам нового слоя.
	var/static/base_blocker_flags
	if(isnull(base_blocker_flags))
		var/mutable_appearance/base_blocker = new()
		base_blocker_flags = base_blocker.appearance_flags
	if(blocker.appearance_flags != (base_blocker_flags | appearance_flags))
		return FALSE
	var/turf/location = SSmapping.max_plane_offset ? get_turf(src) : null
	return blocker.plane == MUTATE_PLANE(EMISSIVE_PLANE, location)

/obj/item/stock_parts/cell/proc/percent()		// return % charge of cell
	return 100*charge/maxcharge

// use power from a cell
/obj/item/stock_parts/cell/use(amount, can_explode = TRUE)
	if(rigged && amount > 0 && can_explode)
		explode()
		return FALSE
	if(charge < amount)
		return FALSE
	charge -= amount
	if(!istype(loc, /obj/machinery/power/apc))
		SSblackbox.record_feedback("tally", "cell_used", 1, type)
	return TRUE

// recharge the cell
/obj/item/stock_parts/cell/proc/give(amount)
	if(amount < 0)
		return
	if(rigged && amount > 0)
		explode()
		return FALSE
	if(maxcharge < amount)
		amount = maxcharge
	var/power_used = min(maxcharge-charge,amount)
	charge += power_used
	return power_used

// Сведения для сканера и HUD снимаются одним запросом, только в момент осмотра.
/datum/power_report
	var/obj/item/device
	var/percent
	var/charge
	var/capacity
	var/reserve_percent
	var/shared_percent

/datum/power_report/New(mob/living/carbon/body)
	SEND_SIGNAL(body, COMSIG_CARBON_POWER_REPORT, src)

/datum/power_report/Destroy()
	device = null
	return ..()

// Все преобразователи получают исходную величину. Применяется один наибольший коэффициент.
/datum/power_conversion
	var/datum/requester
	var/amount
	var/multiplier = 1

/datum/power_conversion/proc/offer(factor)
	if(isnum(factor) && factor > multiplier)
		multiplier = factor

/datum/power_conversion/Destroy()
	requester = null
	return ..()

/obj/item/stock_parts/cell/proc/connect_power_socket(mob/living/carbon/body)
	RegisterSignal(body, COMSIG_LIVING_POWER_CAPABILITIES, PROC_REF(on_cell_query))
	RegisterSignal(body, COMSIG_CARBON_CHARGE_RESERVE, PROC_REF(on_charge_reserve))
	RegisterSignal(body, COMSIG_CARBON_POWER_REPORT, PROC_REF(on_power_report))
	RegisterSignal(body, COMSIG_CARBON_DEFIB_DISCHARGE, PROC_REF(on_defib_discharge))
	RegisterSignal(body, COMSIG_CARBON_NUTRITION_MOOD, PROC_REF(on_nutrition_mood))

/obj/item/stock_parts/cell/proc/disconnect_power_socket(mob/living/carbon/body)
	UnregisterSignal(body, list(COMSIG_LIVING_POWER_CAPABILITIES, COMSIG_CARBON_CHARGE_RESERVE, COMSIG_CARBON_POWER_REPORT, COMSIG_CARBON_DEFIB_DISCHARGE, COMSIG_CARBON_NUTRITION_MOOD))

// Внутренний перенос завершается до пересчёта питания: последняя порция уже доступна в резерве.
/obj/item/stock_parts/cell/proc/on_charge_reserve(mob/living/carbon/body, obj/item/organ/recipient, amount)
	SIGNAL_HANDLER
	if(charge <= 0 || !isnum(amount) || amount <= 0 || !installed_in_body(body) || QDELETED(recipient) || !recipient.installed_in(body))
		return
	amount = min(amount, charge)
	if((SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_BLOCKED) || !installed_in_body(body) || QDELETED(recipient) || !recipient.installed_in(body))
		return
	if(SEND_SIGNAL(body, COMSIG_CARBON_CHECK_POWER, recipient, -amount, TRUE, src) & COMPONENT_POWER_REJECTED)
		return
	if(!installed_in_body(body) || QDELETED(recipient) || !recipient.installed_in(body) || body.stat == DEAD)
		return
	var/before = charge
	if(!use(amount) || QDELETED(src))
		return
	var/result = NONE
	if(installed_in_body(body) && !QDELETED(recipient) && recipient.installed_in(body))
		result = SEND_SIGNAL(recipient, COMSIG_ORGAN_RECEIVE_RESERVE, body, amount)
	if(!(result & COMPONENT_POWER_TRANSFERRED) && !QDELETED(src))
		give(clamp(before - charge, 0, amount))
	if(!QDELETED(src))
		update_icon()
	if(result & COMPONENT_POWER_SOURCE_ADDED)
		refresh_power_sources(body)
	else if(!QDELETED(body))
		SEND_SIGNAL(body, COMSIG_CARBON_POWER_UPDATED)

/obj/item/stock_parts/cell/proc/installed_in_body(mob/living/carbon/body)
	return !QDELETED(src) && !QDELETED(body) && loc == body && (SEND_SIGNAL(src, COMSIG_ITEM_CHECK_SOCKET, body) & COMPONENT_ITEM_INSTALLED)

/obj/item/stock_parts/cell/proc/supply_level(mob/living/carbon/body)
	if(!QDELETED(src) && loc == body && maxcharge > 0)
		return nutrition_level()

/obj/item/stock_parts/cell/proc/on_power_report(mob/living/carbon/body, datum/power_report/report)
	SIGNAL_HANDLER
	if(!installed_in_body(body) || QDELETED(report))
		return
	report.device = src
	report.percent = percent()
	report.charge = charge
	report.capacity = maxcharge

/obj/item/stock_parts/cell/proc/on_nutrition_mood(mob/living/carbon/body, datum/component/mood/mood)
	SIGNAL_HANDLER
	if(!installed_in_body(body) || QDELETED(mood) || HAS_TRAIT(body, TRAIT_NOHUNGER))
		return
	switch(percent())
		if(0 to 20)
			mood.add_event(null, "nutrition", /datum/mood_event/starving)
		if(20 to 60)
			mood.clear_event(null, "nutrition")
		if(100 to INFINITY)
			mood.add_event(null, "nutrition", /datum/mood_event/wellfed)
		else
			mood.add_event(null, "nutrition", /datum/mood_event/fed)
	return COMPONENT_NUTRITION_APPLIED

/obj/item/stock_parts/cell/proc/nutrition_level()
	if(charge <= 0 || maxcharge <= 0)
		return 0
	return clamp(round(percent() / 100 * NUTRITION_LEVEL_FULL, 1), 1, NUTRITION_LEVEL_FULL)

/obj/item/stock_parts/cell/proc/on_cell_query(mob/living/carbon/body, datum/power_connection/connection)
	SIGNAL_HANDLER
	if(installed_in_body(body))
		return POWER_CAP_CELL_INSTALLED

/obj/item/stock_parts/cell/proc/on_defib_discharge(mob/living/carbon/body, obj/item/shockpaddles/paddles)
	SIGNAL_HANDLER
	if(!installed_in_body(body) || body.stat != DEAD)
		return
	qdel(src)
	return COMPONENT_DEFIB_DISCHARGED

// Подтверждение обмена кабелем не меняет заряд. use() и give() сохраняют поведение подтипов и взведённых батарей.
/obj/item/stock_parts/cell/proc/prepare_exchange(datum/power_exchange/request, amount)
	if(QDELETED(request) || request.storage != src || QDELETED(src) || (amount > 0 ? charge >= maxcharge : charge < -amount))
		return FALSE
	return request.bind(src, PROC_REF(apply_exchange), PROC_REF(refund_exchange), amount)

/obj/item/stock_parts/cell/proc/apply_exchange(datum/power_exchange/request)
	if(request.connection && !installed_in_body(request.connection.body))
		return FALSE
	var/success
	if(request.amount > 0)
		success = give(request.amount) > 0
	else
		var/before = charge
		success = use(-request.amount)
		if(success && !QDELETED(src))
			request.debited = clamp(before - charge, 0, -request.amount)
	if(QDELETED(src))
		return FALSE
	update_icon()
	return success

/obj/item/stock_parts/cell/proc/refund_exchange(datum/power_exchange/request)
	// Возврат в тот же физический предмет идёт в GQ, без конвертации или повторного запроса к телу.
	give(request.debited)
	if(!QDELETED(src))
		update_icon()
		if(iscarbon(loc) && (!request.connection || request.connection.body != loc) && installed_in_body(loc))
			SEND_SIGNAL(loc, COMSIG_CARBON_POWER_UPDATED)

/obj/item/stock_parts/cell/proc/transfer_power(mob/living/carbon/body, datum/requester, amount, exact)
	SHOULD_NOT_SLEEP(TRUE)
	if(!installed_in_body(body))
		return COMPONENT_POWER_REJECTED
	var/success = TRUE
	if(amount > 0)
		success = give(amount) > 0
	else if(amount < 0)
		success = (exact || charge > 0) && use(exact ? -amount : min(-amount, charge))
	// Взведённая ячейка может взорваться, а её место в том же вызове может занять другая.
	if(!installed_in_body(body))
		return COMPONENT_POWER_REJECTED
	if(!charge_indicator_is_current())
		update_icon()
	return success ? COMPONENT_POWER_TRANSFERRED : COMPONENT_POWER_REJECTED

/obj/item/stock_parts/cell/examine(mob/user)
	. = ..()
	if(rigged)
		. += "<span class='danger'>This power cell seems to be faulty!</span>"
	else
		. += "The charge meter reads [round(src.percent() )]%."

/obj/item/stock_parts/cell/suicide_act(mob/user)
	user.visible_message("<span class='suicide'>[user] is licking the electrodes of [src]! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	return (FIRELOSS)

/obj/item/stock_parts/cell/on_reagent_change(changetype)
	..()
	rigged = reagents?.has_reagent(/datum/reagent/toxin/plasma, 5) ? TRUE : FALSE //has_reagent returns the reagent datum

/obj/item/stock_parts/cell/proc/explode()
	var/turf/T = get_turf(src.loc)
	if (charge==0)
		return
	var/devastation_range = -1 //round(charge/11000)
	var/heavy_impact_range = round(sqrt(charge)/60)
	var/light_impact_range = round(sqrt(charge)/30)
	var/flash_range = light_impact_range
	if (light_impact_range==0)
		rigged = FALSE
		corrupt()
		return
	//explosion(T, 0, 1, 2, 2)
	explosion(T, devastation_range, heavy_impact_range, light_impact_range, flash_range)
	qdel(src)

/obj/item/stock_parts/cell/proc/corrupt()
	charge /= 2
	maxcharge = max(maxcharge/2, chargerate)
	if (prob(10))
		rigged = TRUE //broken batterys are dangerous

/obj/item/stock_parts/cell/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	charge -= 10 * severity
	if(charge < 0)
		charge = 0
	if(iscarbon(loc) && installed_in_body(loc))
		SEND_SIGNAL(loc, COMSIG_CARBON_POWER_UPDATED)

/obj/item/stock_parts/cell/ex_act(severity, target, origin)
	..()
	if(!QDELETED(src))
		switch(severity)
			if(2)
				if(prob(50))
					corrupt()
			if(3)
				if(prob(25))
					corrupt()

// Контакт забирает 100 единиц батареи за 3 единицы заряда организма.
#define CELL_CONTACT_COST 100
#define CELL_CONTACT_GAIN 3
#define CELL_CONTACT_LIMIT 146

/obj/item/stock_parts/cell/attack_self(mob/user)
	if(!can_channel_power(user) || QDELETED(src) || QDELETED(user))
		return
	var/datum/bioelectric_channel/channel = prepare_contact(user)
	channel.perform_exchange(0.5 SECONDS)
	qdel(channel)

/obj/item/stock_parts/cell/proc/prepare_contact(mob/living/carbon/user)
	RETURN_TYPE(/datum/bioelectric_channel)
	return new /datum/bioelectric_channel(user, src, PROC_REF(check_contact), CELL_CONTACT_GAIN, src, CELL_CONTACT_COST, CELL_CONTACT_LIMIT)

/obj/item/stock_parts/cell/proc/check_contact(datum/bioelectric_channel/channel)
	return channel.cell == src && loc == channel.body && channel.body.get_active_held_item() == src

// Прямой контакт исторически не запускает взрыватель или цикл работы подключённого прибора.
/obj/item/stock_parts/cell/proc/exchange_on_contact(mob/living/carbon/body, datum/body_store/storage, energy, change)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(src) || QDELETED(storage) || !isnum(energy) || !isnum(change) || energy * change <= 0 || storage.storage_signal != COMSIG_CARBON_BIOELECTRIC_STORAGE || !storage.connected_to(body) || QDELETED(src) || (energy > 0 ? charge < energy : charge >= maxcharge))
		return FALSE
	var/previous = charge
	charge = min(maxcharge, charge - energy)
	if(!storage.adjust(body, change, change < 0))
		if(!QDELETED(src))
			charge = previous
		return FALSE
	if(!QDELETED(src))
		update_icon()
	return TRUE

#undef CELL_CONTACT_COST
#undef CELL_CONTACT_GAIN
#undef CELL_CONTACT_LIMIT

/obj/item/stock_parts/cell/blob_act(obj/structure/blob/B)
	ex_act(EXPLODE_DEVASTATE)

/obj/item/stock_parts/cell/proc/get_electrocute_damage()
	if(charge >= 1000)
		return clamp(round(charge/10000), 10, 90) + rand(-5,5)
	else
		return FALSE

/obj/item/stock_parts/cell/get_part_rating()
	return self_recharge > 0 ? rating * maxcharge * self_recharge * 5 : rating * maxcharge

/* Cell variants*/
/obj/item/stock_parts/cell/empty
	start_charged = FALSE

/obj/item/stock_parts/cell/crap
	name = "\improper Nanotrasen brand rechargeable AA battery"
	desc = "You can't top the plasma top." //TOTALLY TRADEMARK INFRINGEMENT
	maxcharge = 500
	custom_materials = list(/datum/material/glass=40)

/obj/item/stock_parts/cell/crap/empty
	start_charged = FALSE

/obj/item/stock_parts/cell/upgraded
	name = "upgraded power cell"
	desc = "A power cell with a slightly higher capacity than normal!"
	maxcharge = 2500
	custom_materials = list(/datum/material/glass=50)
	chargerate = 1000

/datum/body_modification/stock_parts_cell_upgraded
	item_type = /obj/item/stock_parts/cell/upgraded
	option = list("id" = "upgraded", "label" = "Улучшенная — 2 500", "cost" = -3, "path" = /obj/item/stock_parts/cell/upgraded, "slot" = ORGAN_SLOT_POWER_CELL)

/obj/item/stock_parts/cell/upgraded/plus
	name = "upgraded power cell+"
	desc = "A power cell with an even higher capacity than the base model!"
	maxcharge = 5000

/datum/body_modification/stock_parts_cell_upgraded_plus
	item_type = /obj/item/stock_parts/cell/upgraded/plus
	option = list("id" = "upgraded_plus", "label" = "Улучшенная плюс — 5 000", "cost" = -2, "path" = /obj/item/stock_parts/cell/upgraded/plus, "slot" = ORGAN_SLOT_POWER_CELL)

/obj/item/stock_parts/cell/secborg
	name = "security borg rechargeable D battery"
	maxcharge = 1250	//25/12/6 disabler/laser/taser shots.
	custom_materials = list(/datum/material/glass=40)

/obj/item/stock_parts/cell/secborg/empty
	start_charged = FALSE

/obj/item/stock_parts/cell/lascarbine
	name = "laser carbine power supply"
	maxcharge = 2100			//~30 laser shots.

/obj/item/stock_parts/cell/pulse //200 pulse shots
	name = "pulse rifle power cell"
	maxcharge = 40000
	chargerate = 1500

/obj/item/stock_parts/cell/pulse/carbine //25 pulse shots
	name = "pulse carbine power cell"
	maxcharge = 5000

/obj/item/stock_parts/cell/pulse/pistol //10 pulse shots
	name = "pulse pistol power cell"
	maxcharge = 2000

/obj/item/stock_parts/cell/plasma/light
	maxcharge = 3000

/obj/item/stock_parts/cell/plasma/heavy

	maxcharge = 3600

/obj/item/stock_parts/cell/crystal_cell
	name = "crystal power cell"
	desc = "A very high power cell made from crystallized plasma."
	icon_state = "crystal_cell"
	maxcharge = 50000
	chargerate = 0
	has_charge_overlay = FALSE
	custom_materials = null
	grind_results = null

/obj/item/stock_parts/cell/crystal_ultra_cell
	name = "crystal ultra power cell"
	desc = "An ultra-high capacity transdimensional cell grown in a crystallizer from exotic gases."
	icon_state = "crystalUltraCell"
	maxcharge = 100000 // 100 MJ
	chargerate = 1600 // 2x vortex self-recharge / recharger rate
	self_recharge = 1
	rating = 7
	has_charge_overlay = FALSE
	custom_materials = null
	grind_results = null

/obj/item/stock_parts/cell/high
	name = "high-capacity power cell"
	icon_state = "hcell"
	charging_icon = "hcell_in"
	maxcharge = 10000
	custom_materials = list(/datum/material/glass=60)
	chargerate = 1500

/datum/body_modification/stock_parts_cell_high
	item_type = /obj/item/stock_parts/cell/high
	option = list("id" = "high", "label" = "Повышенной ёмкости — 10 000", "cost" = -2, "path" = /obj/item/stock_parts/cell/high, "slot" = ORGAN_SLOT_POWER_CELL)

/obj/item/stock_parts/cell/high/plus
	name = "high-capacity power cell+"
	desc = "Where did these come from?"
	icon_state = "h+cell"
	charging_icon = "hpcell_in"
	maxcharge = 15000
	chargerate = 2250
	rating = 2

/datum/body_modification/stock_parts_cell_high_plus
	item_type = /obj/item/stock_parts/cell/high/plus
	option = list("id" = "high_plus", "label" = "Повышенной ёмкости плюс — 15 000", "cost" = -1, "path" = /obj/item/stock_parts/cell/high/plus, "slot" = ORGAN_SLOT_POWER_CELL)

/obj/item/stock_parts/cell/high/empty
	start_charged = FALSE

/obj/item/stock_parts/cell/thermal
	name = "thermal power cell"
	icon_state = "hcell"
	charging_icon = "hcell_in"
	maxcharge = 7500 // 6 thermal nanite shots (6 x 1250)
	custom_materials = list(/datum/material/glass=60)
	chargerate = 1500

/obj/item/stock_parts/cell/super
	name = "super-capacity power cell"
	icon_state = "scell"
	charging_icon = "scell_in"
	maxcharge = 20000
	custom_materials = list(/datum/material/glass=300)
	chargerate = 2000
	rating = 3

/datum/body_modification/stock_parts_cell_super
	item_type = /obj/item/stock_parts/cell/super
	option = list("id" = "super", "label" = "Супербатарея — 20 000", "cost" = 0, "path" = /obj/item/stock_parts/cell/super, "slot" = ORGAN_SLOT_POWER_CELL)

/obj/item/stock_parts/cell/super/empty
	start_charged = FALSE

/obj/item/stock_parts/cell/hyper
	name = "hyper-capacity power cell"
	icon_state = "hpcell"
	charging_icon = "hpcell_in"
	maxcharge = 30000
	custom_materials = list(/datum/material/glass=400)
	chargerate = 3000
	rating = 4

/datum/body_modification/stock_parts_cell_hyper
	item_type = /obj/item/stock_parts/cell/hyper
	option = list("id" = "hyper", "label" = "Гипербатарея — 30 000", "cost" = 1, "path" = /obj/item/stock_parts/cell/hyper, "slot" = ORGAN_SLOT_POWER_CELL)

/obj/item/stock_parts/cell/hyper/empty
	start_charged = FALSE

/obj/item/stock_parts/cell/bluespace
	name = "bluespace power cell"
	desc = "A rechargeable transdimensional power cell."
	icon_state = "bscell"
	charging_icon = "bscell_in"
	maxcharge = 40000
	custom_materials = list(/datum/material/glass=600)
	chargerate = 4000
	rating = 5

/datum/body_modification/stock_parts_cell_bluespace
	item_type = /obj/item/stock_parts/cell/bluespace
	option = list("id" = "bluespace", "label" = "Блюспейс — 40 000", "cost" = 2, "path" = /obj/item/stock_parts/cell/bluespace, "slot" = ORGAN_SLOT_POWER_CELL)

/obj/item/stock_parts/cell/bluespace/empty
	start_charged = FALSE

/obj/item/stock_parts/cell/infinite
	name = "infinite-capacity power cell!"
	icon_state = "icell"
	charging_icon = "icell_in"
	maxcharge = 30000
	custom_materials = list(/datum/material/glass=1000)
	rating = 100
	chargerate = 10000
	self_recharge = 1

/obj/item/stock_parts/cell/infinite/use()
	return TRUE

/obj/item/stock_parts/cell/infinite/abductor
	name = "void core"
	desc = "An alien power cell that produces energy seemingly out of nowhere."
	icon = 'icons/obj/abductor.dmi'
	icon_state = "cell"
	maxcharge = 50000
	ratingdesc = FALSE

/obj/item/stock_parts/cell/infinite/abductor/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/update_icon_blocker)


/obj/item/stock_parts/cell/potato
	name = "potato battery"
	desc = "A rechargeable starch based power cell."
	icon = 'icons/obj/hydroponics/harvest.dmi'
	icon_state = "potato"
	charging_icon = "potato_in"
	charge = 100
	maxcharge = 300
	custom_materials = null
	grown_battery = TRUE //it has the overlays for wires

/obj/item/stock_parts/cell/high/slime
	name = "charged slime core"
	desc = "A yellow slime core infused with plasma, it crackles with power."
	icon = 'icons/mob/slimes.dmi'
	icon_state = "yellow slime extract"
	charging_icon = "slime_in"
	custom_materials = null
	rating = 5 //self-recharge makes these desirable
	self_recharge = 1 // Infused slime cores self-recharge, over time
	chargerate = 500

/obj/item/stock_parts/cell/high/slime/hypercharged
	name = "hypercharged slime core"
	desc = "A charged yellow slime extract, infused with even more plasma. It almost hurts to touch."
	rating = 7
	maxcharge = 50000
	chargerate = 250

/obj/item/stock_parts/cell/emproof
	name = "\improper EMP-proof cell"
	desc = "An EMP-proof cell."
	charging_icon = "hpcell_in"
	maxcharge = 500
	rating = 3

/obj/item/stock_parts/cell/emproof/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/empprotection, EMP_PROTECT_SELF)

/obj/item/stock_parts/cell/emproof/empty
	start_charged = FALSE

/obj/item/stock_parts/cell/emproof/corrupt()
	return

/obj/item/stock_parts/cell/beam_rifle
	name = "beam rifle capacitor"
	desc = "A high powered capacitor that can provide huge amounts of energy in an instant."
	maxcharge = 50000
	chargerate = 5000	//Extremely energy intensive

/obj/item/stock_parts/cell/beam_rifle/corrupt()
	return

/obj/item/stock_parts/cell/beam_rifle/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	charge = clamp((charge-(100*severity)),0,maxcharge)

/obj/item/stock_parts/cell/emergency_light
	name = "miniature power cell"
	desc = "A tiny power cell with a very low power capacity. Used in light fixtures to power them in the event of an outage."
	maxcharge = 120 //Emergency lights drain 5 W per process tick, meaning ~30 seconds of emergency power from a cell
	custom_materials = list(/datum/material/glass = 20)
	w_class = WEIGHT_CLASS_TINY

/obj/item/stock_parts/cell/emergency_light/Initialize(mapload)
	. = ..()
	var/area/A = get_area(src)
	if(!A.lightswitch || !A.light_power)
		charge = 0 //For naturally depowered areas, we start with no power

//found inside the inducers ordered from cargo.
/obj/item/stock_parts/cell/inducer_supply
	maxcharge = 5000

/obj/item/stock_parts/cell/magnetic
	name = "magrifle power supply"
	maxcharge = 12000
	chargerate = 600

/obj/item/stock_parts/cell/magnetic/pistol
	name = "magpistol power supply"
	maxcharge = 6000

/obj/item/stock_parts/cell/toymagburst
	name = "toy mag burst rifle power supply"
	maxcharge = 4000

/obj/item/stock_parts/cell/family
	name = "broken power cell"
	desc = "An old faulty power cell. You can see your family name faintly etched onto it."
	maxcharge = 100
	self_recharge = -5 //it loses power over time instead of gaining
	rating = 1

/obj/item/stock_parts/cell/lead
	name = "lead-acid battery"
	desc = "Примитивная тяжёлая батарея. Электрические рыбы почему-то не против такого лакомства."
	icon = 'icons/obj/maintenance_loot.dmi'
	icon_state = "lead_battery"
	force = 10
	throwforce = 10
	w_class = WEIGHT_CLASS_NORMAL
	has_charge_overlay = FALSE
	charging_icon = null

/obj/item/stock_parts/cell/vortex
	name = "vortex power cell"
	desc = "A rechargeable transdimensional power cell."
	icon = 'modular_sand/icons/obj/power.dmi'
	icon_state = "vortexcell"
	maxcharge = 60000
	custom_materials = list(/datum/material/glass=600)
	chargerate = 1500 //Recharges slowly.
	self_recharge = 1
	rating = 6

/obj/item/stock_parts/cell/vortex/empty
	start_charged = FALSE

/obj/item/stock_parts/cell/bluespacereactor
	name = "bluespace reactor power cell"
	desc = "A self charging transdimensional power cell, houses a miniature reactor within its bluespace power pocket. Suffers in terms of capacity as a result and radiates while working."
	icon_state = "bsreactorcell"
	maxcharge = 20000
	custom_materials = list(/datum/material/glass=600)
	chargerate = 1000
	rating = 5
	self_recharge = 1
	cell_is_radioactive = TRUE
	rad_strength = 29
