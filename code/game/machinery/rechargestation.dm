/obj/machinery/recharge_station
	name = "recharging station"
	desc = "Устройство перезарядки энергии для зависимых форм жизни, вроде киборгов, этериалов, и пользователей MOD-устройств."
	icon = 'icons/obj/objects.dmi'
	icon_state = "borgcharger0"
	density = FALSE
	use_power = IDLE_POWER_USE
	idle_power_usage = 5
	active_power_usage = 1000
	req_access = list(ACCESS_ROBOTICS)
	state_open = TRUE
	circuit = /obj/item/circuitboard/machine/cyborgrecharger
	occupant_typecache = list(/mob/living/silicon/robot, /mob/living/carbon/human, /mob/living/silicon/pai)
	var/recharge_speed
	var/repairs

/obj/machinery/recharge_station/Initialize(mapload)
	. = ..()
	update_icon()

/obj/machinery/recharge_station/upgraded

/obj/machinery/recharge_station/upgraded/Initialize(mapload)
	. = ..()
	component_parts = list()
	component_parts += new /obj/item/circuitboard/machine/cyborgrecharger(null)
	component_parts += new /obj/item/stock_parts/capacitor/super(null)
	component_parts += new /obj/item/stock_parts/manipulator/pico(null)
	component_parts += new /obj/item/stock_parts/cell/hyper(null)
	RefreshParts()

/obj/machinery/recharge_station/fullupgrade

/obj/machinery/recharge_station/fullupgrade/Initialize(mapload)
	. = ..()
	component_parts = list()
	component_parts += new /obj/item/circuitboard/machine/cyborgrecharger(null)
	component_parts += new /obj/item/stock_parts/capacitor/quadratic(null)
	component_parts += new /obj/item/stock_parts/manipulator/femto(null)
	component_parts += new /obj/item/stock_parts/cell/bluespace(null)
	RefreshParts()

/obj/machinery/recharge_station/RefreshParts()
	recharge_speed = 0
	repairs = 0
	for(var/obj/item/stock_parts/capacitor/C in component_parts)
		recharge_speed += C.rating * 100
	for(var/obj/item/stock_parts/manipulator/M in component_parts)
		repairs += M.rating - 1
	for(var/obj/item/stock_parts/cell/C in component_parts)
		recharge_speed *= C.maxcharge / 10000
		// Добавляем минорное облучение, если батарея радиоактивна. Большей частью ради свечения.
		if(C.cell_is_radioactive)
			AddComponent(/datum/component/radioactive, 0, src, 0)
		else
			qdel(GetComponent(/datum/component/radioactive))

/obj/machinery/recharge_station/examine_display_content()
	. += "– Заряжается <b>[recharge_speed]J</b> заряда за цикл."
	if(repairs)
		. += "\n[src] имеет улучшения для авторемонта киборгов."

/obj/machinery/recharge_station/process()
	if(!is_operational())
		return

	if(occupant)
		process_occupant()
	return TRUE

/obj/machinery/recharge_station/relaymove(mob/user)
	if(user.stat)
		return
	open_machine()

/obj/machinery/recharge_station/emp_act(severity)
	. = ..()
	if(!(machine_stat & (BROKEN|NOPOWER)))
		if(occupant && !(. & EMP_PROTECT_CONTENTS))
			occupant.emp_act(severity)
		if (!(. & EMP_PROTECT_SELF))
			open_machine()

/obj/machinery/recharge_station/attackby(obj/item/P, mob/user, params)
	if(state_open)
		if(default_deconstruction_screwdriver(user, "borgdecon2", "borgcharger0", P))
			return

	if(default_pry_open(P))
		return

	if(default_deconstruction_crowbar(P))
		return
	return ..()

/obj/machinery/recharge_station/interact(mob/user)
	toggle_open()
	return TRUE

/obj/machinery/recharge_station/proc/toggle_open()
	if(state_open)
		close_machine()
	else
		open_machine()

/obj/machinery/recharge_station/open_machine(drop = TRUE)
	. = ..()
	use_power = IDLE_POWER_USE

/obj/machinery/recharge_station/close_machine(atom/movable/target = null)
	. = ..()
	use_power = IDLE_POWER_USE
	if(occupant)
		if(!isnull(update_consumption()) && occupant)
			add_fingerprint(occupant)

// Состав оборудования может измениться, пока станция закрыта.
/obj/machinery/recharge_station/proc/update_consumption()
	var/mob/living/passenger = occupant
	var/capabilities = SEND_SIGNAL(passenger, COMSIG_LIVING_POWER_CAPABILITIES)
	if(QDELETED(src) || QDELETED(passenger) || occupant != passenger)
		return null
	use_power = ((capabilities & POWER_CAP_STATION_ACTIVE) && !(capabilities & POWER_CAP_BLOCKED)) ? ACTIVE_POWER_USE : IDLE_POWER_USE
	return capabilities

/obj/machinery/recharge_station/update_icon_state()
	if(is_operational())
		if(state_open)
			icon_state = "borgcharger0"
		else
			icon_state = (occupant ? "borgcharger1" : "borgcharger2")
	else
		icon_state = (state_open ? "borgcharger-u0" : "borgcharger-u1")

/obj/machinery/recharge_station/power_change()
	..()
	update_icon()

/obj/machinery/recharge_station/proc/process_occupant()
	if(!occupant)
		return
	var/capabilities = update_consumption()
	if(isnull(capabilities))
		return
	// Отзыв питания не подавляет отдельные функции модулей и ремонт.
	var/amount = (capabilities & POWER_CAP_BLOCKED) ? 0 : recharge_speed
	SEND_SIGNAL(occupant, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, amount, repairs)
