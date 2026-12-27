// Crew has to build a bluespace cannon
// Cargo orders part for high price
// Requires high amount of power (modular: power scales with energy fed to BSA)
// Requires high level stock parts

// BSA modular system states and constants
#define BSA_SYSTEM_READY "SYSTEM READY"
#define BSA_SYSTEM_PREFIRE "! SYSTEM PREFIRING !"
#define BSA_SYSTEM_FIRING "SYSTEM FIRING"
#define BSA_SYSTEM_RELOADING "SYSTEM RELOADING"
#define BSA_SYSTEM_LOW_POWER "SYSTEM POWER LOW"
#define BSA_SYSTEM_CHARGE_CAPACITORS "SYSTEM CHARGING CAPACITORS"
#define BSA_RELOAD_TIME 20 SECONDS
#define BSA_FIRE_POWER_THRESHOLD 1000000 // 1 MW minimum to fire
#define BSA_FRONT_LENGTH 6
#define BSA_BACK_LENGTH 4
#define BSA_HALF_WIDTH 1

/datum/station_goal/bluespace_cannon
	name = "Bluespace Artillery"

/datum/station_goal/bluespace_cannon/get_report()
	return {" <b>Наше военное присутствие в вашем секторе недостаточно.</b><br>
	Нам нужно, чтобы вы построили артиллерийскую установку BSA-[rand(1,99)] на борту вашей станции.
	После постройки необходимо проверить работоспособность, выстрелив по любой цели.
	<br><br>
	Основа для артиллерии доступна к заказу в карго.
	<br>
	- Флотское командование Нанотрейзен"}

/datum/station_goal/bluespace_cannon/on_report()
	//Unlock BSA parts
	var/datum/supply_pack/engineering/bsa/P = SSshuttle.supply_packs[/datum/supply_pack/engineering/bsa]
	P.special_enabled = TRUE

/datum/station_goal/bluespace_cannon/check_completion()
	if(!..())
		return FALSE
	for(var/obj/machinery/bsa/full/B in SSmachines.get_machines_by_type(/obj/machinery/bsa/full))
		if(B && !B.machine_stat && (is_station_level(B.z) || is_mining_level(B.z)))
			return TRUE
	return FALSE

/obj/machinery/bsa
	icon = 'icons/obj/machines/particle_accelerator.dmi'
	density = TRUE
	anchored = TRUE

/obj/machinery/bsa/wrench_act(mob/living/user, obj/item/I)
	..()
	default_unfasten_wrench(user, I, 10)
	return TRUE

/obj/machinery/bsa/back
	name = "Bluespace Artillery Generator"
	desc = "Генерирует пушечный импульс. Необходимо соединить с фьюзором."
	icon_state = "power_box"

/obj/machinery/bsa/back/multitool_act(mob/living/user, obj/item/I)
	if(I.tool_behaviour == TOOL_MULTITOOL) // Lies and deception
		I.buffer = src
		to_chat(user, "<span class='notice'>You store linkage information in [I]'s buffer.</span>")
	else
		to_chat(user, "<span class='warning'>[I] has no data buffer!</span>")
	return TRUE

/obj/machinery/bsa/front
	name = "Bluespace Artillery Bore"
	desc = "Не стойте перед пушкой во время работы. Необходимо соединить с фьюзором."
	icon_state = "emitter_center"

/obj/machinery/bsa/front/multitool_act(mob/living/user, obj/item/I)
	if(I.tool_behaviour == TOOL_MULTITOOL) // Lies and deception
		I.buffer = src
		to_chat(user, "<span class='notice'>You store linkage information in [I]'s buffer.</span>")
	else
		to_chat(user, "<span class='warning'>[I] has no data buffer!</span>")
	return TRUE

/obj/machinery/bsa/middle
	name = "Bluespace Artillery Fusor"
	desc = "Содержимое засекречено командованием флота Нанотрейзен. Соедините с остальными частями БСА мультитулом. Ствол и генератор должны находиться по разные стороны от фузора: на одной горизонтали либо стволом на север, генератором на юг."
	icon_state = "fuel_chamber"
	var/obj/machinery/bsa/back/back
	var/obj/machinery/bsa/front/front

/obj/machinery/bsa/middle/multitool_act(mob/living/user, obj/item/I)
	if(I.tool_behaviour == TOOL_MULTITOOL) // Lies and deception
		if(I.buffer)
			if(istype(I.buffer, /obj/machinery/bsa/back))
				back = I.buffer
				I.buffer = null
				to_chat(user, "<span class='notice'>You link [src] with [back].</span>")
			else if(istype(I.buffer, /obj/machinery/bsa/front))
				front = I.buffer
				I.buffer = null
				to_chat(user, "<span class='notice'>You link [src] with [front].</span>")
		else
			to_chat(user, "<span class='warning'>[I]'s data buffer is empty!</span>")
	else
		to_chat(user, "<span class='warning'>[I] has no data buffer!</span>")
	return TRUE

/obj/machinery/bsa/middle/proc/check_completion()
	if(QDELETED(front) || QDELETED(back))
		return "Не обнаружены связанные части БСА!"
	if(!front.anchored || !back.anchored || !anchored)
		return "Закрепите все связанные части БСА!"
	if(!get_cannon_direction())
		return "Части БСА должны стоять на одной линии, стволом на восток, запад или север!"
	if(!has_space())
		return "Недостаточно свободного места для БСА!"

/obj/machinery/bsa/middle/proc/has_space()
	var/cannon_dir = get_cannon_direction()
	if(!cannon_dir)
		return FALSE
	var/forward_x = cannon_dir == EAST ? 1 : (cannon_dir == WEST ? -1 : 0)
	var/forward_y = cannon_dir == NORTH ? 1 : 0
	var/side_x = forward_y * BSA_HALF_WIDTH
	var/side_y = abs(forward_x) * BSA_HALF_WIDTH
	var/turf/back_corner = locate(x - forward_x * BSA_BACK_LENGTH - side_x, y - forward_y * BSA_BACK_LENGTH - side_y, z)
	var/turf/front_corner = locate(x + forward_x * BSA_FRONT_LENGTH + side_x, y + forward_y * BSA_FRONT_LENGTH + side_y, z)
	if(!back_corner || !front_corner)
		return FALSE
	for(var/turf/tile in block(back_corner, front_corner))
		if(tile.density || isspaceturf(tile))
			return FALSE
	return TRUE

/obj/machinery/bsa/middle/proc/get_cannon_direction()
	if(QDELETED(front) || QDELETED(back) || front.z != z || back.z != z)
		return NONE
	if(front.y == y && back.y == y)
		if(front.x > x && back.x < x)
			return EAST
		if(front.x < x && back.x > x)
			return WEST
	if(front.x == x && back.x == x && front.y > y && back.y < y)
		return NORTH
	return NONE


/obj/machinery/bsa/full
	name = "Bluespace Artillery"
	desc = "Дальнобойная блюспейс-артиллерия. Модульность: мощность взрыва зависит от энергии, подаваемой в конденсаторы."
	icon = 'icons/obj/lavaland/cannon.dmi'
	icon_state = "orbital_cannon1"
	use_power = NO_POWER_USE
	pixel_y = -32
	pixel_x = -192
	bound_width = 352
	bound_x = -192
	appearance_flags = NONE
	max_integrity = 2000

	var/capacitor_power = 0
	var/power_suck_cap = 1000000
	var/target_power = 1000000
	var/max_charge = 300000000 // 300 MW
	var/system_state = BSA_SYSTEM_READY
	var/obj/machinery/computer/bsa_control/control_computer

/obj/machinery/bsa/full/Initialize(mapload, cannon_direction = WEST)
	. = ..()
	var/top_icon_state
	switch(cannon_direction)
		if(WEST)
			setDir(WEST)
			top_icon_state = "top_west"
			icon_state = "cannon_west"
		if(EAST)
			setDir(EAST)
			pixel_x = -128
			bound_x = -128
			top_icon_state = "top_east"
			icon_state = "cannon_east"
		if(NORTH)
			setDir(NORTH)
			icon = 'icons/obj/lavaland/cannon_north.dmi'
			icon_state = "cannon_nort"
			pixel_x = -22 // Center the 76 px sprite on the 32 px collision column.
			pixel_y = -128
			bound_x = 0
			bound_y = -128
			bound_width = world.icon_size
			bound_height = (BSA_FRONT_LENGTH + BSA_BACK_LENGTH + 1) * world.icon_size
	if(top_icon_state)
		add_overlay(mutable_appearance(icon, top_icon_state, ABOVE_MOB_LAYER))
	reload()

/obj/machinery/bsa/full/Destroy()
	control_computer = null
	return ..()

/obj/machinery/bsa/full/wrench_act(mob/living/user, obj/item/I)
	return FALSE

/obj/machinery/bsa/full/proc/get_front_turf()
	switch(dir)
		if(WEST)
			return locate(x - 7,y,z)
		if(EAST)
			return locate(x + 7,y,z)
		if(NORTH)
			return locate(x,y + BSA_FRONT_LENGTH + 1,z)
	return get_turf(src)

/obj/machinery/bsa/full/proc/get_back_turf()
	switch(dir)
		if(WEST)
			return locate(x + 5,y,z)
		if(EAST)
			return locate(x - 5,y,z)
		if(NORTH)
			return locate(x,y - BSA_BACK_LENGTH - 1,z)
	return get_turf(src)

/obj/machinery/bsa/full/proc/get_target_turf()
	switch(dir)
		if(WEST)
			return locate(1,y,z)
		if(EAST)
			return locate(world.maxx,y,z)
		if(NORTH)
			return locate(x,world.maxy,z)
	return get_turf(src)

/// Pull from APC cell into capacitor; amount_watts is in powernet watts (same as powersink/add_delayedload).
/obj/machinery/bsa/full/proc/draw_from_apc_cell(obj/machinery/power/apc/apc, amount_watts)
	if(!apc?.cell || amount_watts <= 0)
		return 0
	if(!apc.operating)
		return 0
	var/cell_take = min(apc.cell.charge, amount_watts JOULES)
	if(cell_take <= 0)
		return 0
	if(!apc.cell.use(cell_take))
		return 0
	if(apc.charging == 2) // was APC_FULLY_CHARGED; define is file-local to apc.dm
		apc.charging = 1 // APC_CHARGING
	return cell_take WATTS

/obj/machinery/bsa/full/proc/draw_from_smes(obj/machinery/power/smes/smes, amount_watts)
	if(!smes || amount_watts <= 0 || (smes.machine_stat & BROKEN))
		return 0
	if(smes.charge <= 0)
		return 0
	var/max_watts = round(smes.charge / 0.05)
	var/take_w = min(amount_watts, max_watts)
	if(take_w <= 0)
		return 0
	smes.charge -= take_w * 0.05
	return take_w

/obj/machinery/bsa/full/proc/charge_capacitors()
	if(capacitor_power >= target_power)
		if(capacitor_power < BSA_FIRE_POWER_THRESHOLD)
			system_state = BSA_SYSTEM_LOW_POWER
		else
			system_state = BSA_SYSTEM_READY
		STOP_PROCESSING(SSobj, src)
		return

	var/area/our_area = get_area(src)
	if(!our_area)
		return
	var/obj/machinery/power/apc/our_apc = our_area.get_apc()
	if(!our_apc)
		return
	var/obj/machinery/power/terminal/our_terminal = our_apc.terminal
	if(!our_terminal?.powernet)
		return

	var/datum/powernet/our_powernet = our_terminal.powernet
	var/needed = min(power_suck_cap, max_charge - capacitor_power)
	if(needed <= 0)
		return

	var/drawn_total = 0
	var/drawn = 0

	// 1) Local APC cell first (area buffer)
	drawn = draw_from_apc_cell(our_apc, needed)
	drawn_total += drawn
	needed -= drawn

	// 2) SMES units in the same area (local storage)
	if(needed > 0)
		for(var/obj/machinery/power/smes/smes_unit in our_area)
			if(needed <= 0)
				break
			drawn = draw_from_smes(smes_unit, needed)
			drawn_total += drawn
			needed -= drawn

	// 3) Powernet via delayed load (same mechanism as /obj/item/powersink — actually drains the grid)
	if(needed > 0)
		drawn = min(needed, our_terminal.delayed_surplus())
		if(drawn > 0)
			our_terminal.add_delayedload(drawn)
			drawn_total += drawn
			needed -= drawn

	// 4) Other APC cells on this powernet (powersink spillover when the net is thin)
	if(needed > 0)
		for(var/obj/machinery/power/terminal/remote_term as anything in our_powernet.nodes)
			if(needed <= 0)
				break
			if(!istype(remote_term, /obj/machinery/power/terminal))
				continue
			if(!istype(remote_term.master, /obj/machinery/power/apc))
				continue
			var/obj/machinery/power/apc/remote_apc = remote_term.master
			if(remote_apc == our_apc)
				continue
			drawn = draw_from_apc_cell(remote_apc, needed)
			drawn_total += drawn
			needed -= drawn

	capacitor_power += drawn_total

/obj/machinery/bsa/full/proc/get_available_powercap()
	var/area/our_area = get_area(src)
	if(!our_area)
		return 0
	var/obj/machinery/power/apc/our_apc = our_area.get_apc()
	if(!our_apc)
		return 0
	var/obj/machinery/power/terminal/our_terminal = our_apc.terminal
	if(!our_terminal?.powernet)
		return 0
	var/total = our_terminal.delayed_surplus()
	if(our_apc.cell && our_apc.operating)
		total += min(our_apc.cell.charge, our_apc.cell.maxcharge) WATTS
	for(var/obj/machinery/power/smes/smes_unit in our_area)
		if(!(smes_unit.machine_stat & BROKEN))
			total += round(smes_unit.charge / 0.05)
	for(var/obj/machinery/power/terminal/remote_term as anything in our_terminal.powernet.nodes)
		if(!istype(remote_term, /obj/machinery/power/terminal))
			continue
		if(!istype(remote_term.master, /obj/machinery/power/apc))
			continue
		var/obj/machinery/power/apc/remote_apc = remote_term.master
		if(remote_apc == our_apc || !remote_apc.operating || !remote_apc.cell)
			continue
		total += min(remote_apc.cell.charge, remote_apc.cell.maxcharge) WATTS
	return total

/obj/machinery/bsa/full/process()
	if(system_state == BSA_SYSTEM_CHARGE_CAPACITORS)
		charge_capacitors()

/obj/machinery/bsa/full/proc/pre_fire(mob/user, turf/bullseye)
	if(system_state != BSA_SYSTEM_READY)
		return
	system_state = BSA_SYSTEM_PREFIRE
	priority_announce("ПАРАМЕТРЫ НАЦЕЛЕНИВАНИЯ BSA УСТАНОВЛЕНЫ, ПРОВОДИТСЯ ПОДГОТОВКА К ВЫСТРЕЛУ... ЗАРЯД КОНДЕНСАТОРА НА [round(capacitor_power / 1000000, 0.1)] МВт, ВЫСТРЕЛ ЧЕРЕЗ 20 СЕКУНД!", "ВНИМАНИЕ: БЛЮСПЕЙС-АРТИЛЛЕРИЯ")
	sound_to_playing_players('sound/effects/bsa/superlaser_prefire.ogg', 80)
	message_admins("[user] has started the fire cycle of [src]! Firing at: [ADMIN_VERBOSEJMP(bullseye)]")
	set_light(5, 5, "#6A97B0")
	addtimer(CALLBACK(src, PROC_REF(fire), user, bullseye), 20 SECONDS, TIMER_CLIENT_TIME)

/obj/machinery/bsa/full/proc/fire(mob/user, turf/bullseye)
	if(system_state != BSA_SYSTEM_PREFIRE || machine_stat)
		minor_announce("ВЫСТРЕЛ ИЗ БЛЮСПЕЙС-АРТИЛЛЕРИИ НЕУДАЧЕН!", "ВНИМАНИЕ: Блюспейс-Артиллерия", TRUE)
		system_state = BSA_SYSTEM_READY
		return
	system_state = BSA_SYSTEM_FIRING
	reload()
	var/turf/point = get_front_turf()
	var/turf/target = get_target_turf()
	var/atom/movable/blocker
	for(var/turf/iterating_turf in get_line(get_step(point, dir), target))
		if(SEND_SIGNAL(iterating_turf, COMSIG_ATOM_BSA_BEAM) & COMSIG_ATOM_BLOCKS_BSA_BEAM)
			blocker = iterating_turf
		else
			for(var/atom/movable/iterating_atom in iterating_turf)
				if(SEND_SIGNAL(iterating_atom, COMSIG_ATOM_BSA_BEAM) & COMSIG_ATOM_BLOCKS_BSA_BEAM)
					blocker = iterating_atom
					break
		if(blocker)
			target = iterating_turf
			break
		else
			iterating_turf.ex_act(EXPLODE_DEVASTATE)
	point.Beam(target, icon_state = "bsa_beam", time = 5 SECONDS, maxdistance = max(world.maxx, world.maxy))
	new /obj/effect/temp_visual/bsa_splash(point, dir)

	if(!blocker)
		message_admins("[ADMIN_LOOKUPFLW(user)] has launched an artillery strike targeting [ADMIN_VERBOSEJMP(bullseye)].")
		log_game("[key_name(user)] has launched an artillery strike targeting [AREACOORD(bullseye)].")
		minor_announce("ВЫСТРЕЛ ИЗ БЛЮСПЕЙС-АРТИЛЛЕРИИ УСПЕШЕН! ПРЯМОЕ ПОПАДАНИЕ!", "ВНИМАНИЕ: Блюспейс-Артиллерия", TRUE)
		sound_to_playing_players('sound/effects/bsa/superlaser_firing.ogg', 80)
		create_calculated_explosion(bullseye)
		capacitor_power = 0
		if(is_station_level(z) || is_mining_level(z))
			var/datum/station_goal/bluespace_cannon/B = locate() in SSticker.mode?.station_goals
			B?.completed = TRUE
	else
		message_admins("[ADMIN_LOOKUPFLW(user)] has launched an artillery strike targeting [ADMIN_VERBOSEJMP(bullseye)] but it was blocked by [blocker] at [ADMIN_VERBOSEJMP(target)].")
		log_game("[key_name(user)] has launched an artillery strike targeting [AREACOORD(bullseye)] but it was blocked by [blocker] at [AREACOORD(target)].")
		minor_announce("БЛЮСПЕЙС-АРТИЛЛЕРИЯ НЕИСПРАВНА!", "ВНИМАНИЕ: Блюспейс-Артиллерия", TRUE)

/obj/machinery/bsa/full/proc/create_calculated_explosion(atom/target)
	var/calculated_explosion_power = capacitor_power / 20000000
	explosion(target, calculated_explosion_power, calculated_explosion_power * 1.5, calculated_explosion_power * 2, ignorecap = TRUE)

/obj/machinery/bsa/full/proc/reload()
	system_state = BSA_SYSTEM_RELOADING
	set_light(0)
	STOP_PROCESSING(SSobj, src)
	addtimer(CALLBACK(src, PROC_REF(ready_cannon)), BSA_RELOAD_TIME)

/obj/machinery/bsa/full/proc/ready_cannon()
	if(capacitor_power < BSA_FIRE_POWER_THRESHOLD)
		system_state = BSA_SYSTEM_LOW_POWER
	else
		system_state = BSA_SYSTEM_READY
	STOP_PROCESSING(SSobj, src)

/obj/structure/filler
	name = "big machinery part"
	density = TRUE
	anchored = TRUE
	invisibility = INVISIBILITY_ABSTRACT
	var/obj/machinery/parent

/obj/structure/filler/Destroy()
	// Взрывы филлер игнорирует, но сингулярность/лава/админка удаляют его в обход
	// родителя - вычищаем себя из parent.fillers, иначе мультитайл-машина держит
	// зомби-структуру. При смерти самой машины список не трогаем (QDEL_LIST в её
	// Destroy итерирует его, самоудаление ломало бы обход - остаток срежет Cut())
	if(parent && !QDELING(parent) && ("fillers" in parent.vars))
		var/list/parent_fillers = parent.vars["fillers"]
		if(islist(parent_fillers))
			parent_fillers -= src
	parent = null
	return ..()

/obj/structure/filler/ex_act(severity, target, origin)
	return

/obj/machinery/computer/bsa_control
	name = "bluespace artillery control"
	use_power = NO_POWER_USE
	circuit = /obj/item/circuitboard/computer/bsa_control
	icon = 'icons/obj/machines/particle_accelerator.dmi'
	icon_state = "control_boxp"
	unique_icon = TRUE
	icon_keyboard = null

	var/datum/weakref/connected_cannon
	var/notice
	var/target
	var/area_aim = FALSE

/obj/machinery/computer/bsa_control/ui_state(mob/user)
	return GLOB.physical_state

/obj/machinery/computer/bsa_control/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "BluespaceArtillery", name)
		ui.open()

/obj/machinery/computer/bsa_control/ui_data()
	var/list/data = list()
	var/obj/machinery/bsa/full/cannon = connected_cannon?.resolve()
	data["connected"] = cannon
	data["notice"] = notice
	data["unlocked"] = GLOB.bsa_unlock
	data["powernet_power"] = cannon?.get_available_powercap()
	data["power_suck_cap"] = cannon?.power_suck_cap
	data["status"] = cannon?.system_state
	data["capacitor_charge"] = cannon?.capacitor_power
	data["target_capacitor_charge"] = cannon?.target_power
	data["max_capacitor_charge"] = cannon?.max_charge
	if(target)
		data["target"] = get_target_name()
	return data

/obj/machinery/computer/bsa_control/ui_act(action, params)
	if(..())
		return
	switch(action)
		if("build")
			deploy()
			. = TRUE
		if("fire")
			fire(usr)
			. = TRUE
		if("recalibrate")
			calibrate(usr)
			. = TRUE
		if("charge")
			charge()
			. = TRUE
		if("capacitor_target_change")
			change_capacitor_target(params["capacitor_target"])
			. = TRUE
	update_icon()

/obj/machinery/computer/bsa_control/proc/change_capacitor_target(new_target)
	var/obj/machinery/bsa/full/cannon = connected_cannon?.resolve()
	if(!cannon)
		return
	var/num = isnum(new_target) ? new_target : text2num("[new_target]")
	if(!isnum(num))
		return
	cannon.target_power = clamp(num, 0, cannon.max_charge)

/obj/machinery/computer/bsa_control/proc/charge()
	var/obj/machinery/bsa/full/cannon = connected_cannon?.resolve()
	if(!cannon)
		return
	if(cannon.system_state != BSA_SYSTEM_READY && cannon.system_state != BSA_SYSTEM_LOW_POWER)
		return
	cannon.system_state = BSA_SYSTEM_CHARGE_CAPACITORS
	START_PROCESSING(SSobj, cannon)

/obj/machinery/computer/bsa_control/proc/calibrate(mob/user)
	if(!GLOB.bsa_unlock)
		return
	var/list/gps_locators = list()
	for(var/datum/component/gps/G in GLOB.GPS_list) //nulls on the list somehow
		if(G.tracking)
			gps_locators[G.gpstag] = G

	var/list/options = gps_locators
	if(area_aim)
		options += GLOB.teleportlocs
	var/V = tgui_input_list(user, "Выберите цель.", "Выбор цели", options, null)
	target = options[V]


/obj/machinery/computer/bsa_control/proc/get_target_name()
	if(istype(target, /area))
		return get_area_name(target, TRUE)
	else if(istype(target, /datum/component/gps))
		var/datum/component/gps/G = target
		return G.gpstag

/obj/machinery/computer/bsa_control/proc/get_impact_turf()
	if(istype(target, /area))
		return pick(get_area_turfs(target))
	else if(istype(target, /datum/component/gps))
		var/datum/component/gps/G = target
		return get_turf(G.parent)

/obj/machinery/computer/bsa_control/proc/fire(mob/user)
	var/obj/machinery/bsa/full/cannon = connected_cannon?.resolve()
	if(!cannon)
		notice = "System error"
		return
	if(cannon.machine_stat & BROKEN)
		notice = "Cannon integrity failure!"
		return
	if(cannon.machine_stat & NOPOWER)
		notice = "Cannon unpowered!"
		return
	var/turf/target_turf = get_impact_turf()
	notice = cannon.pre_fire(user, target_turf)

/obj/machinery/computer/bsa_control/proc/deploy(force=FALSE)
	var/obj/machinery/bsa/full/prebuilt = locate() in range(7, src)
	if(prebuilt)
		prebuilt.control_computer = src
		connected_cannon = WEAKREF(prebuilt)
		return

	var/obj/machinery/bsa/middle/centerpiece = locate() in range(7, src)
	if(!centerpiece)
		notice = "No BSA parts detected nearby."
		return
	notice = centerpiece.check_completion()
	if(notice)
		return
	var/datum/effect_system/smoke_spread/s = new
	s.set_up(4, get_turf(centerpiece))
	s.start()
	var/obj/machinery/bsa/full/cannon = new(get_turf(centerpiece), centerpiece.get_cannon_direction())
	cannon.control_computer = src
	if(centerpiece.front)
		qdel(centerpiece.front)
	if(centerpiece.back)
		qdel(centerpiece.back)
	qdel(centerpiece)
	connected_cannon = WEAKREF(cannon)
