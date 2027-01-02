/***************** WELCOME TO MECHA.DM, ENJOY YOUR STAY *****************/

/**
  * Mechs are now (finally) vehicles, this means you can make them multicrew
  * They can also grant select ability buttons based on occupant bitflags
  *
  * Movement is handled through vehicle_move() which is called by relaymove
  * Clicking is done by way of signals registering to the entering mob
  * NOTE: MMIS are NOT mobs but instead contain a brain that is, so you need special checks
  * AI also has special checks becaus it gets in and out of the mech differently
  * Always call remove_occupant(mob) when leaving the mech so the mob is removed properly
  *
  * For multi-crew, you need to set how the occupants recieve ability bitflags corresponding to their status on the vehicle(i.e: driver, gunner etc)
  * Abilities can then be set to only apply for certain bitflags and are assigned as such automatically
  *
  * Clicks are wither translated into mech_melee_attack (see mech_melee_attack.dm)
  * Or are used to call action() on equipped gear
  * Cooldown for gear is on the mech because exploits
  */
/obj/vehicle/sealed/mecha
	name = "mecha"
	desc = "Экзокостюм"
	icon = 'icons/mecha/mecha.dmi'
	resistance_flags = FIRE_PROOF | ACID_PROOF
	flags_1 = HEAR_1
	max_integrity = 300
	armor_type = /datum/armor/mecha
	movedelay = 1 SECONDS
	anchored = TRUE
	emulate_door_bumps = TRUE
	hud_possible = list (DIAG_STAT_HUD, DIAG_BATT_HUD, DIAG_MECH_HUD, DIAG_TRACK_HUD)
	attack_hand_is_action = TRUE

	/// Cooldown between in-place rotations. Kept shorter than movedelay so turning stays responsive and isn't blocked by inability to move, but slow enough not to spin on the spot.
	var/turn_delay = 0.4 SECONDS
	COOLDOWN_DECLARE(mecha_bump_smash)
	COOLDOWN_DECLARE(cooldown_vehicle_turn)
	///What direction will the mech face when entered/powered on? Defaults to South.
	var/dir_in = SOUTH
	///How much energy the mech will consume each time it moves. This variable is a backup for when leg actuators affect the energy drain.
	var/normal_step_energy_drain = 10
	///How much energy the mech will consume each time it moves. this is the current active energy consumed
	var/step_energy_drain = 10
	///How much energy we drain each time we mechpunch someone
	var/melee_energy_drain = 15
	///The minimum amount of energy charge consumed by leg overload
	var/overload_step_energy_drain_min = 10
	///chance to deflect the incoming projectiles, hits, or lesser the effect of ex_act.
	var/deflect_chance = 10
	///Modifiers for directional armor
	var/list/facing_modifiers = alist(MECHA_FRONT_ARMOUR = 1.5, MECHA_SIDE_ARMOUR = 1, MECHA_BACK_ARMOUR = 0.5)
	///if we cant use our equipment(such as due to EMP)
	var/equipment_disabled = FALSE
	/// Keeps track of the mech's cell
	var/obj/item/stock_parts/cell/cell
	/// Keeps track of the mech's scanning module
	var/obj/item/stock_parts/scanning_module/scanmod
	/// Keeps track of the mech's capacitor
	var/obj/item/stock_parts/capacitor/capacitor
	///Whether the mechs maintenance protocols are on or off
	var/construction_state = MECHA_LOCKED
	///Contains flags for the mecha
	var/mecha_flags = ADDING_ACCESS_POSSIBLE | CANSTRAFE | IS_ENCLOSED | HAS_LIGHTS
	///Stores the DNA enzymes of a carbon so tht only they can access the mech
	var/dna_lock
	/// Имя владельца на момент установки ДНК-замка; в desc не добавляется.
	var/dna_lock_name
	///Spark effects are handled by this datum
	var/datum/effect_system/spark_spread/spark_system = new
	///How powerful our lights are
	var/lights_power = 6
	///Just stop the mech from doing anything
	var/completely_disabled = FALSE
	///Whether this mech is allowed to move diagonally
	var/allow_diagonal_movement = TRUE
	///Whether or not the mech destroys walls by running into it.
	var/bumpsmash = FALSE
	/// Mobs currently entering via mob_enter (ignore in Entered for swapper teleports).
	var/list/entering_mobs

	///////////ATMOS
	///Whether we are currrently drawing from the internal tank
	var/use_internal_tank = FALSE
	///The setting of the valve on the internal tank
	var/internal_tank_valve = ONE_ATMOSPHERE
	///The internal air tank obj of the mech
	var/obj/machinery/portable_atmospherics/canister/internal_tank
	///Internal air mix datum
	var/datum/gas_mixture/cabin_air
	///The connected air port, if we have one
	var/obj/machinery/atmospherics/components/unary/portables_connector/connected_port

	///Special version of the radio, which is unsellable
	var/obj/item/radio/mech/radio
	var/list/trackers = list()

	var/max_temperature = 25000
	///health percentage below which internal damage is possible
	var/internal_damage_threshold = 50
	///Bitflags for internal damage
	var/internal_damage = NONE

	///required access level for mecha operation
	var/list/operation_req_access = list()
	// Для входа по умолчанию достаточно любого из выбранных доступов.
	var/operation_one_access = TRUE
	///required access to change internal components
	var/list/internals_req_access = list(ACCESS_ENGINE, ACCESS_ROBOTICS)
	// Внешняя панель доступа и техобслуживания, открываемая ID-картой.
	var/datum/mecha_maintenance/maintenance_panel

	///Typepath for the wreckage it spawns when destroyed
	var/wreckage

	var/list/equipment = new
	///Current active equipment
	var/obj/item/mecha_parts/mecha_equipment/selected
	// Назначение на ПКМ не занимает отдельный слот оборудования.
	var/obj/item/mecha_parts/mecha_equipment/selected_right
	// Превью пересобирается только при изменении внешности, без игрового transform.
	var/ui_preview_appearance
	var/ui_preview_icon
	///Maximum amount of equipment we can have
	var/max_equip = 3

	///Whether our steps are silent, for example in zero-G
	var/step_silent = FALSE
	///Sound played when the mech moves
	var/stepsound = 'sound/mecha/mechstep.ogg'
	///Sound played when the mech walks
	var/turnsound = 'sound/mecha/mechturn.ogg'

	///Cooldown duration between melee punches
	var/melee_cooldown = 10

	///TIme taken to leave the mech
	var/exit_delay = 2 SECONDS
	///Time you get slept for if you get forcible ejected by the mech exploding
	var/destruction_sleep_duration = 2 SECONDS
	///Whether outside viewers can see the pilot inside
	///In case theres a different iconstate for AI/MMI pilot(currently only used for ripley)
	var/silicon_icon_state = null
	///Currently ejecting, and unable to do things
	var/is_currently_ejecting = FALSE

	var/datum/effect_system/smoke_spread/smoke_system = new

	////Action vars
	///Ref to any active thrusters we might have
	var/obj/item/mecha_parts/mecha_equipment/thrusters/active_thrusters

	///Bool for energy shield on/off
	var/defense_mode = FALSE

	///Bool for leg overload on/off
	var/leg_overload_mode = FALSE
	///Во сколько раз шаг под форсажем ножных приводов дороже штатного
	var/leg_overload_coeff = 10

	//Bool for zoom on/off
	var/zoom_mode = FALSE

	///Remaining smoke charges
	var/smoke_charges = 5
	///Cooldown between using smoke
	var/smoke_cooldown = 10 SECONDS

	///Bool for if the mech is currently phasing
	var/phasing = FALSE
	///Power we use every time we phaze through something
	var/phasing_energy_drain = 200
	///icon_state for flick() when phazing
	var/phase_state = ""

	///Wether we are strafing
	var/strafe = FALSE

	///Whether thruster stabilizers are engaged (cancels space drift to hold position, like a jetpack's). Needs functional, powered thrusters.
	var/stabilizers = FALSE

	///Cooldown length between bumpsmashes
	var/smashcooldown = 3

	///Bool for whether this mech can only be used on lavaland
	var/lavaland_only = FALSE

	var/nominalphrase = "sound/mecha/nominal.ogg"
	var/imagenhphrase = "sound/mecha/imag_enh.ogg"
	// Категории шасси для проверки совместимости с модулями.
	var/mecha_type = NONE
	// Тема панели; null восстанавливает тему типа или выбирает её по доступам и категории.
	var/ui_theme = null

/obj/item/radio/mech //this has to go somewhere
	subspace_transmission = TRUE

/obj/vehicle/sealed/mecha/Initialize(mapload)
	. = ..()
	register_context()
	add_radio()
	add_cabin()
	if(enclosed)
		add_airtank()
		RegisterSignal(src, COMSIG_MOVABLE_PRE_MOVE , PROC_REF(disconnect_air))
	RegisterSignal(src, COMSIG_MOVABLE_MOVED, PROC_REF(play_stepsound))
	spark_system.set_up(2, 0, src)
	spark_system.attach(src)
	smoke_system.set_up(3, src)
	smoke_system.attach(src)
	add_cell()
	add_scanmod()
	add_capacitor()
	//сборка с карты ставит детали мимо CheckParts(): без этого мех с карты
	//платит за шаг типовые 10 вместо своей штатной цены
	update_step_energy_drain()
	START_PROCESSING(SSobj, src)
	GLOB.poi_list |= src
	AddComponent(/datum/component/hostile_machine_registry)
	log_message("[src.name] создан.", LOG_MECHA)
	GLOB.mechas_list += src //global mech list
	prepare_huds()
	for(var/datum/atom_hud/data/diagnostic/diag_hud in GLOB.all_huds)
		diag_hud.add_to_hud(src)
	diag_hud_set_mechhealth()
	diag_hud_set_mechcell()
	diag_hud_set_mechstat()
	update_icon()

/obj/vehicle/sealed/mecha/Destroy()
	for(var/ejectee in occupants)
		mob_exit(ejectee, silent = TRUE)

	if(LAZYLEN(equipment))
		for(var/obj/item/mecha_parts/mecha_equipment/equip as anything in equipment)
			equip.detach(loc)
			qdel(equip)
	radio = null

	STOP_PROCESSING(SSobj, src)
	LAZYCLEARLIST(equipment)

	QDEL_NULL(cell)
	QDEL_NULL(scanmod)
	QDEL_NULL(capacitor)
	QDEL_NULL(internal_tank)
	QDEL_NULL(cabin_air)
	QDEL_NULL(spark_system)
	QDEL_NULL(smoke_system)
	QDEL_NULL(trackers)
	QDEL_NULL(wires)
	QDEL_NULL(maintenance_panel)

	GLOB.poi_list -= src
	GLOB.mechas_list -= src //global mech list
	for(var/datum/atom_hud/data/diagnostic/diag_hud in GLOB.all_huds)
		diag_hud.remove_from_hud(src) //YEET
	return ..()

/obj/vehicle/sealed/mecha/obj_destruction()
	spark_system?.start()
	loc.assume_air(cabin_air)
	air_update_turf(FALSE, FALSE)

	var/mob/living/silicon/ai/unlucky_ai
	for(var/mob/living/occupant as anything in occupants)
		if(isAI(occupant))
			var/mob/living/silicon/ai/ai = occupant
			if(QDELETED(ai.linked_core)) // we probably shouldnt gib AIs with a core
				unlucky_ai = occupant
				ai.investigate_log("разорван на части при уничтожении своего меха.", INVESTIGATE_DEATHS)
				ai.gib() //No wreck, no AI to recover
			else
				mob_exit(ai,silent = TRUE, forced = TRUE) // so we dont ghost the AI
			continue
		mob_exit(occupant, forced = TRUE)
		if(!isbrain(occupant)) // who would win.. 1 brain vs 1 sleep proc..
			occupant.SetSleeping(destruction_sleep_duration)

	if(wreckage)
		var/obj/structure/mecha_wreckage/WR = new wreckage(loc, unlucky_ai)
		for(var/obj/item/mecha_parts/mecha_equipment/E in equipment)
			if(E.detachable && prob(30))
				WR.crowbar_salvage += E
				E.detach(WR) //detaches from src into WR
			else
				E.detach(loc)
				qdel(E)
		if(cell)
			WR.crowbar_salvage += cell
			cell.forceMove(WR)
			cell.use(rand(0, cell.charge), TRUE)
			cell = null
		if(internal_tank)
			WR.crowbar_salvage += internal_tank
			internal_tank.forceMove(WR)
			// Копипаста из блока про cell выше обнуляла cell повторно, а internal_tank
			// оставался ссылкой на уехавшую в обломки канистру - разобранная меха держала её
			// до конца раунда.
			internal_tank = null
	return ..()

/obj/vehicle/sealed/mecha/update_icon()
	icon_state = get_mecha_occupancy_state()
	return ..()

//override this proc if you need to split up mecha control between multiple people (see savannah_ivanov.dm)
/obj/vehicle/sealed/mecha/auto_assign_occupant_flags(mob/M)
	if(driver_amount() < max_drivers)
		add_control_flags(M, FULL_MECHA_CONTROL)

/obj/vehicle/sealed/mecha/proc/get_mecha_occupancy_state()
	if((mecha_flags & SILICON_PILOT) && silicon_icon_state)
		return silicon_icon_state
	if(LAZYLEN(occupants))
		return initial(icon_state)
	return "[initial(icon_state)]-open"

/obj/vehicle/sealed/mecha/get_cell()
	return cell

/obj/vehicle/sealed/mecha/rust_heretic_act()
	take_damage(500,  BRUTE)

/obj/vehicle/sealed/mecha/proc/restore_equipment()
	equipment_disabled = FALSE
	for(var/occupant in occupants)
		var/mob/mob_occupant = occupant
		SEND_SOUND(mob_occupant, sound('sound/items/timer.ogg', volume=50))
		to_chat(mob_occupant, span_notice("Блок управления оборудованием успешно перезагружен."))
		mob_occupant.update_mouse_pointer()

/obj/vehicle/sealed/mecha/CheckParts(list/parts_list)
	..()
	cell = locate(/obj/item/stock_parts/cell) in contents
	scanmod = locate(/obj/item/stock_parts/scanning_module) in contents
	capacitor = locate(/obj/item/stock_parts/capacitor) in contents
	update_part_values()

/obj/vehicle/sealed/mecha/proc/update_part_values() ///Updates the values given by scanning module and capacitor tier, called when a part is removed or inserted.
	if(scanmod)
		normal_step_energy_drain = initial(normal_step_energy_drain) * (1.5 / (scanmod.rating - 0.5)) //movement power cost is 3x of default at T1, 1x at T2, 0.6x at T3 and 0.4x at T4
	else
		normal_step_energy_drain = 500
	update_step_energy_drain()
	if(capacitor)
		armor = armor.modifyRating(energy = (capacitor.rating * 5)) //Each level of capacitor protects the mech against emp by 5%
	else //because we can still be hit without a cap, even if we can't move
		armor = armor.setRating(energy = 0)


////////////////////////
////// Helpers /////////
////////////////////////

/obj/vehicle/sealed/mecha/proc/add_airtank()
	internal_tank = new /obj/machinery/portable_atmospherics/canister/air(src)
	return internal_tank

///Adds a cell, for use in Map-spawned mechs, Nuke Ops mechs, and admin-spawned mechs. Mechs built by hand will replace this.
/obj/vehicle/sealed/mecha/proc/add_cell(obj/item/stock_parts/cell/C=null)
	QDEL_NULL(cell)
	if(C)
		C.forceMove(src)
		cell = C
		return
	cell = new /obj/item/stock_parts/cell/hyper(src)

///Adds a scanning module, for use in Map-spawned mechs, Nuke Ops mechs, and admin-spawned mechs. Mechs built by hand will replace this.
/obj/vehicle/sealed/mecha/proc/add_scanmod(obj/item/stock_parts/scanning_module/sm=null)
	QDEL_NULL(scanmod)
	if(sm)
		sm.forceMove(src)
		scanmod = sm
		return
	scanmod = new /obj/item/stock_parts/scanning_module(src)

///Adds a capacitor, for use in Map-spawned mechs, Nuke Ops mechs, and admin-spawned mechs. Mechs built by hand will replace this.
/obj/vehicle/sealed/mecha/proc/add_capacitor(obj/item/stock_parts/capacitor/cap=null)
	QDEL_NULL(capacitor)
	if(cap)
		cap.forceMove(src)
		capacitor = cap
	else
		capacitor = new /obj/item/stock_parts/capacitor(src)

/obj/vehicle/sealed/mecha/proc/add_cabin()
	cabin_air = new(200)
	cabin_air.set_temperature(T20C)
	cabin_air.set_moles(GAS_O2,O2STANDARD*cabin_air.return_volume()/(R_IDEAL_GAS_EQUATION*cabin_air.return_temperature()))
	cabin_air.set_moles(GAS_N2,N2STANDARD*cabin_air.return_volume()/(R_IDEAL_GAS_EQUATION*cabin_air.return_temperature()))
	return cabin_air

/obj/vehicle/sealed/mecha/proc/add_radio()
	radio = new(src)
	radio.name = "[src] radio"
	radio.icon = icon
	radio.icon_state = icon_state
	radio.subspace_transmission = TRUE

/obj/vehicle/sealed/mecha/proc/can_use(mob/user)
	if(istype(user) && is_occupant(user))
		if(!user.incapacitated())
			return TRUE
	return FALSE

////////////////////////////////////////////////////////////////////////////////

/obj/vehicle/sealed/mecha/examine(mob/user)
	. = ..()
	if(dna_lock)
		. += span_notice("Этот мех заблокирован ДНК[dna_lock_name ? " - [dna_lock_name]" : ""].")
	var/integrity = obj_integrity*100/max_integrity
	switch(integrity)
		if(85 to 100)
			. += span_notice("В идеальном состоянии.")
		if(65 to 85)
			. += span_notice("Видны лёгкие вмятины.")
		if(45 to 65)
			. += span_danger("Выглядит сильно повреждённым.")
		if(25 to 45)
			. += span_danger("Целостность в критическом состоянии.")
		else
			. += span_warning("Мех разваливается на части!")
	var/hide_weapon = locate(/obj/item/mecha_parts/concealed_weapon_bay) in contents
	var/hidden_weapon = hide_weapon ? (locate(/obj/item/mecha_parts/mecha_equipment/weapon) in equipment) : null
	var/list/visible_equipment = equipment - hidden_weapon
	if(visible_equipment.len)
		. += "Установлено оборудование:"
		for(var/obj/item/mecha_parts/mecha_equipment/ME in visible_equipment)
			. += "[icon2html(ME, user)] \A [ME]."
	if(!enclosed)
		if(mecha_flags & SILICON_PILOT)
			. += "[src], кажется, пилотирует себя сам..."
		else
			for(var/occupante in occupants)
				. += "Вы можете видеть [occupante] внутри."
			if(ishuman(user))
				var/mob/living/carbon/human/H = user
				for(var/O in H.held_items)
					if(istype(O, /obj/item/gun))
						. += span_warning("Похоже, вы можете попасть в пилота, если прицелитесь в центр или выше.")
						break //in case user is holding two guns
	. += span_notice("Используйте гаечный ключ и лом для вскрытия панели обслуживания и манипуляции внутренностями.")

/obj/vehicle/sealed/mecha/generate_integrity_message()
	return

//processing internal damage, temperature, air regulation, alert updates, lights power use.
/obj/vehicle/sealed/mecha/process()
	var/internal_temp_regulation = 1

	if(internal_damage)
		if(internal_damage & MECHA_INT_FIRE)
			if(!(internal_damage & MECHA_INT_TEMP_CONTROL) && prob(5))
				clearInternalDamage(MECHA_INT_FIRE)
			if(internal_tank)
				var/datum/gas_mixture/int_tank_air = internal_tank.return_air()
				if(int_tank_air.return_pressure() > internal_tank.maximum_pressure && !(internal_damage & MECHA_INT_TANK_BREACH))
					setInternalDamage(MECHA_INT_TANK_BREACH)
				if(int_tank_air && int_tank_air.return_volume() > 0) //heat the air_contents
					int_tank_air.set_temperature(min(6000+T0C, int_tank_air.return_temperature()+rand(10,15)))
			if(cabin_air && cabin_air.return_volume()>0)
				cabin_air.set_temperature(min(6000+T0C, cabin_air.return_temperature()+rand(10,15)))
				if(cabin_air.return_temperature() > max_temperature/2)
					take_damage(4/round(max_temperature/cabin_air.return_temperature(),0.1), BURN, 0, 0)

		if(internal_damage & MECHA_INT_TEMP_CONTROL)
			internal_temp_regulation = 0

		if(internal_damage & MECHA_INT_TANK_BREACH) //remove some air from internal tank
			if(internal_tank)
				assume_air_ratio(internal_tank.return_air(), 0.1)

		if(internal_damage & MECHA_INT_SHORT_CIRCUIT)
			if(get_charge())
				spark_system.start()
				cell.charge -= min(20,cell.charge)
				cell.maxcharge -= min(20,cell.maxcharge)

	if(internal_temp_regulation)
		if(cabin_air && cabin_air.return_volume() > 0)
			var/delta = cabin_air.return_temperature() - T20C
			cabin_air.set_temperature(cabin_air.return_temperature() - max(-10, min(10, round(delta/4,0.1))))

	if(internal_tank)
		var/datum/gas_mixture/tank_air = internal_tank.return_air()

		var/release_pressure = internal_tank_valve
		var/cabin_pressure = cabin_air.return_pressure()
		var/pressure_delta = min(release_pressure - cabin_pressure, (tank_air.return_pressure() - cabin_pressure)/2)
		var/transfer_moles = 0
		if(pressure_delta > 0) //cabin pressure lower than release pressure
			if(tank_air.return_temperature() > 0)
				transfer_moles = pressure_delta*cabin_air.return_volume()/(cabin_air.return_temperature() * R_IDEAL_GAS_EQUATION)
				tank_air.transfer_to(cabin_air,transfer_moles)
		else if(pressure_delta < 0) //cabin pressure higher than release pressure
			var/datum/gas_mixture/t_air = return_air()
			pressure_delta = cabin_pressure - release_pressure
			if(t_air)
				pressure_delta = min(cabin_pressure - t_air.return_pressure(), pressure_delta)
			if(pressure_delta > 0) //if location pressure is lower than cabin pressure
				transfer_moles = pressure_delta*cabin_air.return_volume()/(cabin_air.return_temperature() * R_IDEAL_GAS_EQUATION)
				cabin_air.transfer_to(t_air, transfer_moles)

	// Добавляем минорное облучение, если батарея радиоактивна. Большей частью ради свечения.
	if(cell?.cell_is_radioactive)
		AddComponent(/datum/component/radioactive, 0, src, 0)
	else
		qdel(GetComponent(/datum/component/radioactive))

	if(LAZYLEN(occupants))
		for(var/i in occupants)
			var/mob/living/occupant = i
			if(cell)
				var/cellcharge = cell.charge/cell.maxcharge
				switch(cellcharge)
					if(0.75 to INFINITY)
						occupant.clear_alert("charge")
					if(0.5 to 0.75)
						occupant.throw_alert("charge", /atom/movable/screen/alert/lowcell, 1)
					if(0.25 to 0.5)
						occupant.throw_alert("charge", /atom/movable/screen/alert/lowcell, 2)
					if(0.01 to 0.25)
						occupant.throw_alert("charge", /atom/movable/screen/alert/lowcell, 3)
					else
						occupant.throw_alert("charge", /atom/movable/screen/alert/emptycell)

			var/integrity = obj_integrity/max_integrity*100
			switch(integrity)
				if(30 to 45)
					occupant.throw_alert("mech damage", /atom/movable/screen/alert/low_mech_integrity, 1)
				if(15 to 35)
					occupant.throw_alert("mech damage", /atom/movable/screen/alert/low_mech_integrity, 2)
				if(-INFINITY to 15)
					occupant.throw_alert("mech damage", /atom/movable/screen/alert/low_mech_integrity, 3)
				else
					occupant.clear_alert("mech damage")
			var/atom/checking = occupant.loc
			// recursive check to handle all cases regarding very nested occupants,
			// such as brainmob inside brainitem inside MMI inside mecha
			while(!isnull(checking))
				if(isturf(checking))
					// Displaced (teleport, swapper, etc.) — strip mech control without shoving them back outside.
					remove_occupant(occupant)
					break
				else if (checking == src)
					break  // all good
				checking = checking.loc

	if(mecha_flags & LIGHTS_ON)
		var/lights_energy_drain = 2
		use_power(lights_energy_drain)

	for(var/mob/living/stowaway in src)
		if(is_occupant(stowaway))
			continue
		if(mecha_flags & SILICON_PILOT && (isAI(stowaway) || isbrain(stowaway)))
			continue
		stowaway.forceMove(get_turf(src))

	for(var/b in occupants)
		var/mob/living/occupant = b
		if(!enclosed && occupant?.incapacitated()) //no sides mean it's easy to just sorta fall out if you're incapacitated.
			visible_message(span_warning("[occupant] вываливается из кабины!"))
			mob_exit(occupant, randomstep = TRUE) //bye bye

//Diagnostic HUD updates
	diag_hud_set_mechhealth()
	diag_hud_set_mechcell()
	diag_hud_set_mechstat()

/obj/vehicle/sealed/mecha/fire_act() //Check if we should ignite the pilot of an open-canopy mech
	. = ..()
	if(LAZYLEN(occupants) && !enclosed && !(mecha_flags & SILICON_PILOT))
		for(var/M in occupants)
			var/mob/living/cookedalive = M
			if(cookedalive.fire_stacks < 5)
				cookedalive.fire_stacks += 1
				cookedalive.IgniteMob()

/obj/vehicle/sealed/mecha/proc/display_speech_bubble(datum/source, list/speech_args)
	SIGNAL_HANDLER
	var/list/speech_bubble_recipients = list()
	for(var/mob/M in get_hearers_in_view(7,src))
		if(M.client)
			speech_bubble_recipients.Add(M.client)
	INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(flick_overlay), image(SPEECH_BUBBLE_ICON, src, "machine[say_test(speech_args[SPEECH_MESSAGE])]",MOB_LAYER+1), speech_bubble_recipients, 30)

////////////////////////////
///// Action processing ////
////////////////////////////

/obj/vehicle/sealed/mecha/proc/on_mousewheel(mob/user, atom/target, delta_x, delta_y, list/modifiers)
	if(!is_occupant(user))
		return FALSE
	// В кабине колесо управляет модулями, а не имплантами или зоной прицеливания.
	if(!delta_y || !(occupants[user] & VEHICLE_CONTROL_EQUIPMENT) || user.incapacitated())
		return TRUE
	var/module_count = length(equipment)
	if(!module_count)
		return TRUE
	var/obj/item/mecha_parts/mecha_equipment/current = modifiers[SHIFT_CLICK] ? selected_right : selected
	var/step = delta_y < 0 ? 1 : -1
	var/index = equipment.Find(current)
	if(!index || !current.selectable || current.ui_toggle_action)
		index = step > 0 ? 0 : 1
	// Обходим установленное оборудование без временного списка на каждом событии колеса.
	for(var/attempt in 1 to module_count)
		index = WRAP(index + step, 1, module_count + 1)
		var/obj/item/mecha_parts/mecha_equipment/next_module = equipment[index]
		if(!next_module.selectable || next_module.ui_toggle_action)
			continue
		if(next_module == current)
			return TRUE
		if(modifiers[SHIFT_CLICK])
			selected_right = next_module
		else
			selected = next_module
		next_module.update_equip_info()
		return TRUE
	return TRUE

/obj/vehicle/sealed/mecha/proc/on_mouseclick(mob/user, atom/target, params)
	SIGNAL_HANDLER
	var/list/mouse_control = params2list(params)
	// Контекстное меню пилота выключено, поэтому осмотр обрабатываем до оружия.
	if(mouse_control[SHIFT_CLICK])
		if(!mouse_control[CTRL_CLICK] && !mouse_control[MIDDLE_CLICK])
			target.attempt_examinate(user)
			return COMSIG_MOB_CANCEL_CLICKON
		return
	if(!locate(/turf) in list(target,target.loc)) // Prevents inventory from being drilled
		return
	if(completely_disabled || is_currently_ejecting || (mecha_flags & CANNOT_INTERACT))
		return
	// ИИ сохраняет основное управление на СКМ и получает дополнительный модуль на ПКМ.
	if(isAI(user) && !mouse_control[MIDDLE_CLICK] && !mouse_control[RIGHT_CLICK])
		return
	if(phasing)
		to_chat(occupants, "[icon2html(src, occupants)][span_warning("Невозможно взаимодействовать с объектами в фазовом режиме.")]")
		return
	if(user.incapacitated())
		return
	if(construction_state)
		to_chat(occupants, "[icon2html(src, occupants)][span_warning("Активирован протокол техобслуживания.")]")
		return
	if(!get_charge())
		return
	if(src == target)
		return
	var/dir_to_target = get_dir(src,target)
	if(dir_to_target && !(dir_to_target & dir))//wrong direction
		return
	if(internal_damage & MECHA_INT_CONTROL_LOST)
		target = pick(view(3,target))
		if(!target)
			return
	var/mob/living/L = user
	var/obj/item/mecha_parts/mecha_equipment/active_equipment = mouse_control[RIGHT_CLICK] ? selected_right : selected
	if(mouse_control[RIGHT_CLICK] && !active_equipment)
		return
	if(active_equipment && (L in return_controllers_with_flag(VEHICLE_CONTROL_EQUIPMENT)))
		if(!Adjacent(target) && (active_equipment.range & MECHA_RANGED))
			if(HAS_TRAIT(L, TRAIT_PACIFISM) && active_equipment.harmful)
				to_chat(L, span_warning("Вы не хотите причинять вред другим живым существам!"))
				return
			if(SEND_SIGNAL(src, COMSIG_MECHA_EQUIPMENT_CLICK, L, target) & COMPONENT_CANCEL_EQUIPMENT_CLICK)
				return
			INVOKE_ASYNC(active_equipment, TYPE_PROC_REF(/obj/item/mecha_parts/mecha_equipment, action), user, target, params)
			return
		if((active_equipment.range & MECHA_MELEE) && Adjacent(target))
			if(isliving(target) && active_equipment.harmful && HAS_TRAIT(L, TRAIT_PACIFISM))
				to_chat(L, span_warning("Вы не хотите причинять вред другим живым существам!"))
				return
			if(SEND_SIGNAL(src, COMSIG_MECHA_EQUIPMENT_CLICK, L, target) & COMPONENT_CANCEL_EQUIPMENT_CLICK)
				return
			INVOKE_ASYNC(active_equipment, TYPE_PROC_REF(/obj/item/mecha_parts/mecha_equipment, action), user, target, params)
			return
	if(mouse_control[RIGHT_CLICK])
		return
	if(!(L in return_controllers_with_flag(VEHICLE_CONTROL_MELEE)))
		to_chat(L, span_warning("С этого места нельзя управлять манипуляторами."))
		return
	var/on_cooldown = TIMER_COOLDOWN_CHECK(src, COOLDOWN_MECHA_MELEE_ATTACK)
	var/adjacent = Adjacent(target)
	if(SEND_SIGNAL(src, COMSIG_MECHA_MELEE_CLICK, L, target, on_cooldown, adjacent) & COMPONENT_CANCEL_MELEE_CLICK)
		return
	if(on_cooldown || !adjacent)
		return
	if(internal_damage & MECHA_INT_CONTROL_LOST)
		var/list/possible_targets = oview(1,src)
		if(!length(possible_targets))
			return
		target = pick(possible_targets)
	target.mech_melee_attack(src, user)
	TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MELEE_ATTACK, melee_cooldown)


//////////////////////////////////
////////  Movement procs  ////////
//////////////////////////////////

///Plays the mech step sound effect. Split from movement procs so that other mechs (HONK) can override this one specific part.
/obj/vehicle/sealed/mecha/proc/play_stepsound()
	SIGNAL_HANDLER
	// step_silent is set for thrust / push-off; inertia_moving is set while space drift carries us.
	// Neither is a footstep, so don't play the walk sound.
	if(step_silent)
		step_silent = FALSE
		return
	if(inertia_moving)
		return
	if(stepsound)
		play_step_audio(stepsound, 40)

/obj/vehicle/sealed/mecha/proc/play_step_audio(step_sound, volume)
	var/turf/source = get_turf(src)
	if(!source)
		return
	var/sound_file = get_sfx(step_sound)
	playsound(src, sound_file, volume, TRUE, excluded_listeners = occupants)
	for(var/mob/occupant as anything in occupants)
		occupant.playsound_local(source, sound_file, volume * 0.3, TRUE, max_distance = SOUND_RANGE)

/obj/vehicle/sealed/mecha/proc/disconnect_air()
	SIGNAL_HANDLER
	if(internal_tank.disconnect()) // Something moved us and broke connection
		to_chat(occupants, "[icon2html(src, occupants)][span_warning("Соединение с газовым портом разорвано!")]")
		log_message("Связь с газовым портом потеряна.", LOG_MECHA)

///Цена шага из штатной цены и состояния форсажа. Считается от штатной, а не от
///текущей: повторное включение форсажа раньше умножало уже умноженное.
/obj/vehicle/sealed/mecha/proc/update_step_energy_drain()
	if(leg_overload_mode)
		step_energy_drain = max(overload_step_energy_drain_min, normal_step_energy_drain * leg_overload_coeff)
	else
		step_energy_drain = normal_step_energy_drain

///Неприкосновенный остаток ячейки под форсаж: ниже него форсаж не включается и сам гаснет,
///чтобы мех всегда мог уйти к зарядке своим ходом. От реле Теслы резерва нет.
/obj/vehicle/sealed/mecha/proc/leg_overload_reserve()
	return cell ? cell.maxcharge * MECHA_OVERLOAD_POWER_RESERVE : 0

///Включает или выключает форсаж ножных приводов: задержка шага, цена шага, таран,
///кнопки всех пассажиров. Возвращает TRUE, если состояние сменилось; включение
///на резерве заряда отклоняется. Сообщения пилоту пишет вызывающий.
/obj/vehicle/sealed/mecha/proc/set_leg_overload(new_state)
	new_state = !!new_state
	if(leg_overload_mode == new_state)
		return FALSE
	if(new_state && get_charge() < leg_overload_reserve())
		return FALSE
	leg_overload_mode = new_state
	log_message("Форсаж ножных приводов [leg_overload_mode ? "включён" : "выключен"].", LOG_MECHA)
	if(leg_overload_mode)
		bumpsmash = TRUE
		movedelay = movement_quantize_delay(initial(movedelay) * MECHA_OVERLOAD_MOVEDELAY_MULT, world.tick_lag)
	else
		bumpsmash = initial(bumpsmash)
		movedelay = initial(movedelay)
	update_step_energy_drain()
	for(var/mob/occupant as anything in occupants)
		var/datum/action/action = LAZYACCESSASSOC(occupant_actions, occupant, /datum/action/vehicle/sealed/mecha/mech_overload_mode)
		if(!action)
			continue
		action.button_icon_state = "mech_overload_[leg_overload_mode ? "on" : "off"]"
		action.UpdateButtons()
	return TRUE

/obj/vehicle/sealed/mecha/proc/has_functional_thrusters()
	return active_thrusters && !equipment_disabled && has_charge(step_energy_drain)

/obj/vehicle/sealed/mecha/Process_Spacemove(movement_dir = 0)
	. = ..()
	if(.)
		return TRUE

	var/atom/movable/backup = get_spacemove_backup()
	if(backup)
		if(istype(backup) && movement_dir && !backup.anchored)
			if(backup.newtonian_move(turn(movement_dir, 180)))
				step_silent = TRUE
				if(return_drivers())
					to_chat(occupants, "[icon2html(src, occupants)][span_info("[src] отталкивается от [backup], чтобы начать движение.")]")
		return TRUE

	if(movedelay <= world.time && active_thrusters && movement_dir && active_thrusters.thrust(movement_dir))
		step_silent = TRUE
		return TRUE

	// Stabilized thrusters hold the mech in place: answering TRUE here also makes
	// newtonian_move()/SSspacedrift cancel any inertia, so no drift is built up.
	// Kept after the thrust branch so voluntary steps still pay their charge.
	if(stabilizers && has_functional_thrusters())
		return TRUE

	return FALSE

/obj/vehicle/sealed/mecha/relaymove(mob/living/user, direction)
	. = TRUE
	if(!canmove || !(user in return_drivers()))
		return
	vehicle_move(direction)



/obj/vehicle/sealed/mecha/vehicle_move(direction, forcerotate = FALSE)
	if(completely_disabled)
		return FALSE
	if(!direction)
		return FALSE

	// Cleared each call: Process_Spacemove sets this when we thrust / push off, and play_stepsound consumes it.
	// Resetting here keeps a thrust that didn't end in a step from silencing the next genuine footstep.
	step_silent = FALSE

	if(internal_damage & MECHA_INT_CONTROL_LOST)
		direction = pick(GLOB.alldirs)

	//only mechs with diagonal movement may move/turn diagonally
	if(!allow_diagonal_movement && ISDIAGONALDIR(direction))
		return TRUE

	// In strafe mode, a driver holding Alt turns directional input into a PURE in-place rotation: the mech turns
	// toward the input and must never step - not even once it already faces that way (otherwise it walks off after turning).
	var/strafe_rotate = FALSE
	if(strafe && !forcerotate)
		for(var/mob/driver in return_drivers())
			if(driver.client?.keys_held["Alt"])
				strafe_rotate = TRUE
				break

	// Rotation is decoupled from movement: turning must NOT be blocked by the inability to move (zero-g, no power)
	// nor share/consume the move cooldown, otherwise the mech "can't turn" in space and Alt-strafe turns get eaten.
	if((dir != direction || forcerotate) && (forcerotate || !strafe || strafe_rotate))
		if(!COOLDOWN_FINISHED(src, cooldown_vehicle_turn))
			return FALSE
		COOLDOWN_START(src, cooldown_vehicle_turn, turn_delay)
		setDir(direction)
		if(turnsound)
			playsound(src, turnsound, 40, TRUE)
		return TRUE

	// Alt-strafe is rotation-only: if we already face the requested direction, hold position instead of stepping forward.
	if(strafe_rotate)
		return TRUE

	// In strafe mode, a direction != facing without Alt means strafe-move: travel that way while keeping our facing.
	var/strafing = strafe && (dir != direction)

	if(!COOLDOWN_FINISHED(src, cooldown_vehicle_move))
		return FALSE
	//форсаж гаснет на резерве ДО расчёта цены шага: этот же шаг идёт по штатной цене
	if(leg_overload_mode && get_charge() < leg_overload_reserve() && set_leg_overload(FALSE))
		to_chat(occupants, "[icon2html(src, occupants)][span_warning("Форсаж ножных приводов отключён: достигнут резервный уровень заряда.")]")
	// Шаг меха живёт на собственном кулдауне, мимо /client/Move(), поэтому цену
	// выравнивать по тику приходится здесь же. Дробный movedelay набегает от
	// сканмодулей и капаситоров, а кулдаун всё равно проверяется только на тике.
	var/step_cost = movement_quantize_delay(movedelay, world.tick_lag)
	COOLDOWN_START(src, cooldown_vehicle_move, step_cost)
	if(internal_tank?.connected_port)
		if(TIMER_COOLDOWN_CHECK(src, COOLDOWN_MECHA_MESSAGE))
			to_chat(occupants, "[icon2html(src, occupants)][span_warning("Нельзя двигаться при подключении к газовому порту!")]")
			TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MESSAGE, 2 SECONDS)
		return FALSE
	if(construction_state)
		if(TIMER_COOLDOWN_CHECK(src, COOLDOWN_MECHA_MESSAGE))
			to_chat(occupants, "[icon2html(src, occupants)][span_danger("Активирован протокол техобслуживания.")]")
			TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MESSAGE, 2 SECONDS)
		return FALSE

	if(!Process_Spacemove(direction))
		return FALSE
	if(!has_charge(step_energy_drain))
		if(TIMER_COOLDOWN_CHECK(src, COOLDOWN_MECHA_MESSAGE))
			to_chat(occupants, "[icon2html(src, occupants)][span_warning("Недостаточно энергии для движения!")]")
			TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MESSAGE, 2 SECONDS)
		return FALSE
	if(zoom_mode)
		to_chat(occupants, "[icon2html(src, occupants)][span_warning("Нельзя двигаться в режиме увеличения обзора!")]")
		return FALSE
	if(!cell)
		to_chat(occupants, "[icon2html(src, occupants)][span_warning("Отсутствует батарея.")]")
		return FALSE
	if(!scanmod || !capacitor)
		to_chat(occupants, "[icon2html(src, occupants)][span_warning("Отсутствует [scanmod ? "конденсатор" : "сканирующий модуль"].")]")
		return FALSE
	if(lavaland_only && !is_mining_level(z))
		to_chat(occupants, "[icon2html(src, occupants)][span_warning("Неподходящие условия окружающей среды.")]")
		return FALSE

	var/olddir = dir

	set_glide_size(DELAY_TO_GLIDE_SIZE(step_cost))
	use_power(step_energy_drain)

	var/turf/current_loc = get_turf(src)
	if(!current_loc.zFall(src))
		//Otherwise just walk normally
		. = step(src,direction, dir)

	if(strafing)
		setDir(olddir)


/obj/vehicle/sealed/mecha/Bump(atom/obstacle)
	if(phasing && get_charge() >= phasing_energy_drain && !throwing)
		if(phase_state)
			flick(phase_state, src)
		forceMove(get_step(src,dir))//This is jank I hate it thanks, this should be done thrugh move not this dumb shit
		use_power(phasing_energy_drain)
		addtimer(VARSET_CALLBACK(src, movedelay, TRUE), movedelay*3)
		return
	var/turf/bump_turf = get_turf(src)
	. = ..()
	// Открывание двери может ждать пилота; после перемещения старое столкновение уже не актуально.
	if(. || get_turf(src) != bump_turf)
		return
	if(bumpsmash) //Need a pilot to push the PUNCH button.
		if(COOLDOWN_FINISHED(src, mecha_bump_smash))
			var/list/controllers = return_controllers_with_flag(VEHICLE_CONTROL_MELEE)
			var/mob/driver = length(controllers) ? controllers[1] : null
			if(can_bump_smash(obstacle, driver))
				obstacle.mech_melee_attack(src, driver)
				COOLDOWN_START(src, mecha_bump_smash, smashcooldown)
				if(!obstacle || obstacle.CanPass(src,get_step(src,dir)))
					step(src,dir)
	if(isobj(obstacle))
		var/obj/obj_obstacle = obstacle
		if(!obj_obstacle.anchored && obj_obstacle.move_resist <= move_force)
			step(obstacle, dir)
	else if(ismob(obstacle))
		var/mob/mob_obstacle = obstacle
		if(mob_obstacle.move_resist <= move_force)
			step(obstacle, dir)

/obj/vehicle/sealed/mecha/proc/can_bump_smash(atom/obstacle, mob/driver)
	return TRUE

///////////////////////////////////
////////  Internal damage  ////////
///////////////////////////////////

/obj/vehicle/sealed/mecha/proc/check_for_internal_damage(list/possible_int_damage,ignore_threshold=null)
	if(!islist(possible_int_damage) || !length(possible_int_damage))
		return
	if(prob(20))
		if(ignore_threshold || obj_integrity*100/max_integrity < internal_damage_threshold)
			for(var/T in possible_int_damage)
				if(internal_damage & T)
					possible_int_damage -= T
			if (length(possible_int_damage))
				var/int_dam_flag = pick(possible_int_damage)
				if(int_dam_flag)
					setInternalDamage(int_dam_flag)
	if(prob(5))
		if(ignore_threshold || obj_integrity*100/max_integrity < internal_damage_threshold)
			if(LAZYLEN(equipment))
				var/obj/item/mecha_parts/mecha_equipment/ME = pick(equipment)
				qdel(ME)

/obj/vehicle/sealed/mecha/proc/setInternalDamage(int_dam_flag)
	internal_damage |= int_dam_flag
	log_message("Внутреннее повреждение типа [int_dam_flag].", LOG_MECHA)
	SEND_SOUND(occupants, sound('sound/machines/warning-buzzer.ogg',wait=0))
	diag_hud_set_mechstat()

/obj/vehicle/sealed/mecha/proc/clearInternalDamage(int_dam_flag)
	if(internal_damage & int_dam_flag)
		switch(int_dam_flag)
			if(MECHA_INT_TEMP_CONTROL)
				to_chat(occupants, "[icon2html(src, occupants)][span_boldnotice("Система жизнеобеспечения восстановлена.")]")
			if(MECHA_INT_FIRE)
				to_chat(occupants, "[icon2html(src, occupants)][span_boldnotice("Внутренний пожар потушен.")]")
			if(MECHA_INT_TANK_BREACH)
				to_chat(occupants, "[icon2html(src, occupants)][span_boldnotice("Повреждённый внутренний баллон загерметизирован.")]")
	internal_damage &= ~int_dam_flag
	diag_hud_set_mechstat()

/////////////////////////////////////
//////////// AI piloting ////////////
/////////////////////////////////////

/obj/vehicle/sealed/mecha/attack_ai(mob/living/silicon/ai/user)
	if(!isAI(user))
		return
	//Allows the Malf to scan a mech's status and loadout, helping it to decide if it is a worthy chariot.
	if(user.can_dominate_mechs)
		examine(user) //Get diagnostic information!
		for(var/obj/item/mecha_parts/mecha_tracking/B in trackers)
			to_chat(user, span_danger("Внимание: обнаружен маяк слежения. Подключайтесь на свой страх и риск. Данные маяка:"))
			to_chat(user, "[B.get_mecha_info()]")
			break
		//Nothing like a big, red link to make the player feel powerful!
		to_chat(user, "<a href='?src=[REF(user)];ai_take_control=[REF(src)]'>[span_userdanger("ПРИНЯТЬ ПРЯМОЕ УПРАВЛЕНИЕ?")]</a><br>")
	else
		examine(user)
		if(length(return_drivers()) > 0)
			to_chat(user, span_warning("Этот экзокостюм уже занят пилотом, перехватить управление нельзя."))
			return
		var/can_control_mech = 0
		for(var/obj/item/mecha_parts/mecha_tracking/ai_control/A in trackers)
			can_control_mech = 1
			to_chat(user, "[span_notice("[icon2html(src, user)] Состояние [name]:")]\n[A.get_mecha_info()]")
			break
		if(!can_control_mech)
			to_chat(user, span_warning("Нельзя управлять экзокостюмом без установленного маяка управления ИИ."))
			return
		to_chat(user, "<a href='?src=[REF(user)];ai_take_control=[REF(src)]'>[span_boldnotice("Взять экзокостюм под управление?")]</a><br>")

/obj/vehicle/sealed/mecha/transfer_ai(interaction, mob/user, mob/living/silicon/ai/AI, obj/item/aicard/card)
	. = ..()
	if(!.)
		return

	//Transfer from core or card to mech. Proc is called by mech.
	switch(interaction)
		if(AI_TRANS_TO_CARD) //Upload AI from mech to AI card.
			if(!construction_state) //Mech must be in maint mode to allow carding.
				to_chat(user, span_warning("Для переноса ИИ необходимо разрешить техобслуживание [name]."))
				return
			var/list/ai_pilots = list()
			for(var/mob/living/silicon/ai/aipilot in occupants)
				ai_pilots += aipilot
			if(!length(ai_pilots)) //Mech does not have an AI for a pilot
				to_chat(user, span_warning("В бортовом компьютере [name] не обнаружен ИИ."))
				return
			if(length(ai_pilots) > 1) //Input box for multiple AIs, but if there's only one we'll default to them.
				AI = tgui_input_list(user, "Какой ИИ вы хотите перенести на карту?", "Выбор ИИ", sort_list(ai_pilots))
			else
				AI = ai_pilots[1]
			if(isnull(AI))
				return
			if(!(AI in occupants) || !user.Adjacent(src))
				return //User sat on the selection window and things changed.

			if(!AI.disconnect_shell() || QDELETED(AI) || !(AI in occupants) || QDELETED(card) || card.AI)
				return
			AI.ai_restore_power()
			AI.control_disabled = TRUE
			AI.radio_enabled = FALSE
			remove_occupant(AI)
			mecha_flags  &= ~SILICON_PILOT
			AI.forceMove(card)
			card.AI = AI
			AI.controlled_equipment = null
			AI.remote_control = null
			to_chat(AI, span_notice("Вы перенесены на мобильный накопитель. Беспроводное соединение отключено."))
			to_chat(user, "[span_boldnotice("Перенос завершён")]: [AI.name] ([rand(1000,9999)].exe) извлечён из [name] и сохранён в локальной памяти.")
			return

		if(AI_MECH_HACK) //Called by AIs on the mech
			if(!AI.in_network_core())
				return
			if(istype(AI.loc, /obj/machinery/ai/data_core))
				AI.linked_core = AI.loc
			else
				AI.linked_core = new /obj/structure/ai_core/deactivated(get_turf(AI))
			if(AI.can_dominate_mechs && LAZYLEN(occupants)) //Oh, I am sorry, were you using that?
				to_chat(AI, span_warning("Обнаружены пассажиры! Начата принудительная высадка!"))
				to_chat(occupants, span_danger("Вас принудительно высадили!"))
				for(var/ejectee in occupants)
					mob_exit(ejectee, silent = TRUE, randomstep = TRUE, forced = TRUE) //IT IS MINE, NOW. SUCK IT, RD!
				AI.can_shunt = FALSE //ONE AI ENTERS. NO AI LEAVES.

		if(AI_TRANS_FROM_CARD) //Using an AI card to upload to a mech.
			AI = card.AI
			if(!AI)
				to_chat(user, span_warning("На этом устройстве нет ИИ."))
				return
			if(!AI.disconnect_shell() || QDELETED(AI) || AI.stat || !AI.client || QDELETED(card) || card.AI != AI)
				to_chat(user, span_warning("[AI.name] не отвечает, загрузка невозможна."))
				return
			if((LAZYLEN(occupants) >= max_occupants) || dna_lock) //Normal AIs cannot steal mechs!
				to_chat(user, span_warning("Доступ запрещён. [LAZYLEN(occupants) >= max_occupants ? "В [name] нет свободных мест" : "[name] защищён ДНК-замком"]."))
				return
			AI.control_disabled = FALSE
			AI.radio_enabled = TRUE
			to_chat(user, "[span_boldnotice("Перенос завершён")]: [AI.name] ([rand(1000,9999)].exe) успешно установлен и запущен. Локальная копия удалена.")
			card.AI = null
	ai_enter_mech(AI)

//Hack and From Card interactions share some code, so leave that here for both to use.
/obj/vehicle/sealed/mecha/proc/ai_enter_mech(mob/living/silicon/ai/AI, interaction)
	AI.ai_restore_power()
	AI.ShutOffDoomsdayDevice()
	mecha_flags |= SILICON_PILOT
	moved_inside(AI)
	AI.release_neural_resources()
	AI.cancel_camera()
	AI.controlled_equipment = src
	AI.remote_control = src
	AI.mobility_flags = ALL //Much easier than adding AI checks! Be sure to set this back to 0 if you decide to allow an AI to leave a mech somehow.
	if(interaction == AI_MECH_HACK)
		AI.can_shunt = FALSE //ONE AI ENTERS. NO AI LEAVES.
	to_chat(AI, AI.can_dominate_mechs ? span_announce("Захват [name] завершён! Вы загружены в бортовой компьютер. Не пытайтесь покинуть сектор станции!") :\
		span_notice("Вы загружены в бортовой компьютер меха."))
	to_chat(AI, span_reallybig(span_boldnotice("Используйте СКМ для активации функций и оборудования меха. ЛКМ сохраняет обычное управление ИИ.")))

///Handles an actual AI (simple_animal mecha pilot) entering the mech
/obj/vehicle/sealed/mecha/proc/aimob_enter_mech(mob/living/simple_animal/hostile/syndicate/mecha_pilot/pilot_mob)
	if(!pilot_mob?.Adjacent(src))
		return
	if(LAZYLEN(occupants))
		return
	LAZYSET(occupants, pilot_mob, NONE)
	pilot_mob.mecha = src
	pilot_mob.forceMove(src)
	update_icon()

///Handles an actual AI (simple_animal mecha pilot) exiting the mech
/obj/vehicle/sealed/mecha/proc/aimob_exit_mech(mob/living/simple_animal/hostile/syndicate/mecha_pilot/pilot_mob)
	LAZYREMOVE(occupants, pilot_mob)
	if(pilot_mob.mecha == src)
		pilot_mob.mecha = null
	//пилот-контроллер водил мех мув-лупами SSai_movement: без пилота лупы
	//не нужны на любом пути выхода (эвакуация, смерть, гиб)
	SSmove_manager.stop_looping(src, SSai_movement)
	pilot_mob.forceMove(get_turf(src))
	update_icon()


/////////////////////////////////////
////////  Atmospheric stuff  ////////
/////////////////////////////////////

/obj/vehicle/sealed/mecha/remove_air(amount)
	if(use_internal_tank)
		return cabin_air.remove(amount)
	return ..()

/obj/vehicle/sealed/mecha/remove_air_ratio(ratio)
	if(use_internal_tank)
		return cabin_air.remove_ratio(ratio)
	return ..()


/obj/vehicle/sealed/mecha/return_air()
	if(use_internal_tank)
		return cabin_air
	return ..()


/obj/vehicle/sealed/mecha/proc/return_pressure()
	var/datum/gas_mixture/t_air = return_air()
	if(t_air)
		. = t_air.return_pressure()
	return

/obj/vehicle/sealed/mecha/return_temperature()
	var/datum/gas_mixture/t_air = return_air()
	if(t_air)
		. = t_air.return_temperature()
	return

/obj/vehicle/sealed/mecha/emag_act(mob/user, obj/item/card/emag/E)
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	log_message("Взлом емагом: снят ДНК-замок, добавлен слот снаряжения и отключены ограничения совместимости модулей.", LOG_MECHA)
	log_combat(user, src, "emagged", E)
	to_chat(user, span_notice("Вы замыкаете контрольную плату [src]. Блокировка ДНК снята, добавлен слот снаряжения и отключены ограничения совместимости модулей."))
	if(dna_lock)
		dna_lock = null
		dna_lock_name = null
	max_equip++
	user.visible_message(
		span_warning("[user] прикладывает что-то к контрольной панели [src]..."),
		span_notice("Слотов снаряжения теперь: [max_equip].")
	)
	do_sparks(5, TRUE, src)
	playsound(src, 'sound/effects/sparks1.ogg', 50)
	SStgui.update_uis(src)
	return TRUE

/obj/vehicle/sealed/mecha/proc/is_emagged()
	return !!(obj_flags & EMAGGED)

/obj/vehicle/sealed/mecha/mob_try_enter(mob/M)
	if(!ishuman(M)) // no silicons or drones in mechas.
		return
	log_message("[M] пытается забраться в [src].", LOG_MECHA)
	if(dna_lock && M.has_dna())
		var/mob/living/carbon/entering_carbon = M
		if(entering_carbon.dna.unique_enzymes != dna_lock)
			to_chat(M, span_warning("Доступ запрещён. [name] защищён ДНК-замком."))
			log_message("Доступ запрещён: ДНК-замок.", LOG_MECHA)
			return
	if(!operation_allowed(M))
		to_chat(M, span_warning("Доступ запрещён. Недостаточно прав доступа для управления."))
		log_message("Доступ запрещён: нет нужного кода доступа.", LOG_MECHA)
		return
	if(M.buckled)
		to_chat(M, span_warning("Вы пристёгнуты и не можете двигаться."))
		log_message("Доступ запрещён: пользователь пристёгнут.", LOG_MECHA)
		return
	if(M.has_buckled_mobs()) //mob attached to us
		to_chat(M, span_warning("Нельзя войти в экзокостюм, пока к вам прикреплены другие существа!"))
		log_message("Доступ запрещён: к пользователю прикреплены другие существа.", LOG_MECHA)
		return

	visible_message(span_notice("[M] начинает забираться в [name]."))

	if(do_after(M, enter_delay, target = src))
		if(obj_integrity <= 0)
			to_chat(M, span_warning("Нельзя войти в [name]: мех уничтожен!"))
		else if(LAZYLEN(occupants) >= max_occupants)
			to_chat(M, span_danger("[occupants[occupants.len]] успевает занять место раньше вас! Повезёт в другой раз."))//get the last one that hopped in
		else if(M.buckled)
			to_chat(M, span_warning("Нельзя войти в экзокостюм, пока вы пристёгнуты."))
		else if(M.has_buckled_mobs())
			to_chat(M, span_warning("Нельзя войти в экзокостюм, пока к вам прикреплены другие существа!"))
		else
			// Только moved_inside(): он сам делает forceMove и add_occupant. Прежний
			// "return ..()" сразу после него уводил в /obj/vehicle/sealed/mob_try_enter,
			// то есть во ВТОРОЙ do_after и второй mob_enter -> add_occupant по тому же
			// мобу. На одноместных это гасил гард по max_occupants, а на двухместной
			// Savannah-Ivanov проходило и дублировало подписки на моба.
			return moved_inside(M)
	else
		to_chat(M, span_warning("Вы прекращаете забираться в экзокостюм!"))


/obj/vehicle/sealed/mecha/generate_actions()
	initialize_passenger_action_type(/datum/action/vehicle/sealed/mecha/mech_eject) // I don't see a single problem in generating exit vehicle action.
	initialize_controller_action_type(/datum/action/vehicle/sealed/mecha/mech_toggle_internals, VEHICLE_CONTROL_SETTINGS)
	initialize_controller_action_type(/datum/action/vehicle/sealed/mecha/mech_toggle_lights, VEHICLE_CONTROL_SETTINGS)
	initialize_passenger_action_type(/datum/action/vehicle/sealed/mecha/mech_view_stats)
	initialize_controller_action_type(/datum/action/vehicle/sealed/mecha/strafe, VEHICLE_CONTROL_DRIVE)
	initialize_controller_action_type(/datum/action/vehicle/sealed/mecha/toggle_stabilizers, VEHICLE_CONTROL_DRIVE)
	if(max_occupants > 1)
		initialize_passenger_action_type(/datum/action/vehicle/sealed/mecha/swap_seat)

/obj/vehicle/sealed/mecha/proc/moved_inside(mob/living/H)
	. = FALSE
	if(!(H?.client))
		return
	if(ishuman(H) && !Adjacent(H))
		return
	LAZYADD(entering_mobs, H)
	H.forceMove(src)
	add_occupant(H)
	LAZYREMOVE(entering_mobs, H)
	add_fingerprint(H)
	log_message("[H] занимает место пилота.", LOG_MECHA)
	setDir(dir_in)
	playsound(src, 'sound/machines/windowdoor.ogg', 50, TRUE)
	if(!internal_damage)
		SEND_SOUND(H, sound(nominalphrase,volume=50))
	return TRUE

/obj/vehicle/sealed/mecha/proc/mmi_move_inside(obj/item/mmi/M, mob/user)
	if(!M.brainmob || !M.brainmob.client)
		to_chat(user, span_warning("Матрица сознания не обнаружена!"))
		return FALSE
	else if(M.brainmob.stat)
		to_chat(user, span_warning("Бета-ритм ниже допустимого уровня!"))
		return FALSE
	var/mob/living/brain/B = M.brainmob
	if(LAZYLEN(occupants) >= max_occupants)
		to_chat(user, span_warning("Все места заняты!"))
		return FALSE
	if(dna_lock && (!B.stored_dna || (dna_lock != B.stored_dna.unique_enzymes)))
		to_chat(user, span_warning("Доступ запрещён. [name] защищён ДНК-замком."))
		return FALSE

	visible_message(span_notice("[user] начинает устанавливать нейроинтерфейс в [name]."))

	if(do_after(user, 40, target = src))
		if(LAZYLEN(occupants) < max_occupants)
			return mmi_moved_inside(M, user)
		else
			to_chat(user, span_warning("Все места заняты!"))
	else
		to_chat(user, span_notice("Вы прекращаете установку нейроинтерфейса."))
	return FALSE

/obj/vehicle/sealed/mecha/proc/mmi_moved_inside(obj/item/mmi/M, mob/user)
	if(!(Adjacent(M) && Adjacent(user)))
		return FALSE
	if(!M.brainmob || !M.brainmob.client)
		to_chat(user, span_warning("Матрица сознания не обнаружена!"))
		return FALSE
	else if(M.brainmob.stat)
		to_chat(user, span_warning("Бета-ритм ниже допустимого уровня!"))
		return FALSE

	var/mob/living/brain/B = M.brainmob
	if(!user.transferItemToLoc(M, src))
		to_chat(user, span_warning("[M] не отлипает от вашей руки, установить его в [src] нельзя!"))
		return FALSE

	M.mecha = src
	add_occupant(B)//Note this forcemoves the brain into the mech to allow relaymove
	mecha_flags |= SILICON_PILOT
	B.reset_perspective(src)
	B.remote_control = src
	B.update_mobility()
	setDir(dir_in)
	log_message("[M] занимает место пилота.", LOG_MECHA)
	if(!internal_damage)
		SEND_SOUND(M, sound(nominalphrase,volume=50))
	log_game("[key_name(user)] устанавливает нейроинтерфейс или позитронный мозг [key_name(B)] в [src] в [AREACOORD(src)]")
	return TRUE

/obj/vehicle/sealed/mecha/container_resist(mob/living/user)
	if(isAI(user))
		var/mob/living/silicon/ai/AI = user
		if(!AI.can_shunt)
			to_chat(AI, span_notice("Нельзя покинуть мех после захвата его систем!"))
			return FALSE
	to_chat(user, span_notice("Вы начинаете процедуру выхода. Оборудование временно отключено. Не двигайтесь до завершения процедуры."))
	is_currently_ejecting = TRUE
	if(do_after(user, has_gravity() ? exit_delay : 0 , target = src))
		to_chat(user, span_notice("Вы покидаете мех."))
		mob_exit(user, silent = TRUE)
	else
		to_chat(user, span_notice("Вы прерываете выход из меха. Оружие снова доступно."))
	is_currently_ejecting = FALSE

/obj/vehicle/sealed/mecha/mob_exit(mob/M, silent = FALSE, randomstep = FALSE, forced = FALSE)
	var/atom/movable/mob_container
	var/turf/newloc = get_turf(src)
	if(ishuman(M))
		mob_container = M
	else if(isbrain(M))
		var/mob/living/brain/brain = M
		mob_container = brain.container
	else if(isAI(M))
		var/mob/living/silicon/ai/AI = M
		var/obj/machinery/ai/data_core/data_core = AI.linked_core
		if(istype(data_core) && !QDELETED(data_core))
			if(!data_core.transfer_AI(AI))
				if(!forced)
					to_chat(AI, span_warning("Физическое ядро не готово принять ИИ."))
					return FALSE
				AI.forceMove(get_turf(data_core) || newloc)
			AI.linked_core = null
			AI.controlled_equipment = null
			AI.remote_control = null
			AI.eyeobj?.UnregisterSignal(src, COMSIG_MOVABLE_MOVED)
			AI.view_core()
			mecha_flags &= ~SILICON_PILOT
			SStgui.close_user_uis(AI, src)
			return ..(M, silent = TRUE, randomstep = FALSE)
		//stop listening to this signal, as the static update is now handled by the eyeobj's setLoc
		AI.eyeobj?.UnregisterSignal(src, COMSIG_MOVABLE_MOVED)
		AI.eyeobj?.forceMove(newloc) //kick the eye out as well
		if(forced)//This should only happen if there are multiple AIs in a round, and at least one is Malf.
			if(QDELETED(AI.linked_core)) //if the victim AI has no core
				AI.investigate_log("разорван на части при принудительном извлечении из меха другим ИИ.", INVESTIGATE_DEATHS)
				AI.gib()  //If one Malf decides to steal a mech from another AI (even other Malfs!), they are destroyed, as they have nowhere to go when replaced.
			AI = null
			mecha_flags &= ~SILICON_PILOT
			return
		else
			if(QDELETED(AI.linked_core))
				if(!silent)
					to_chat(AI, span_userdanger("Неактивное ядро уничтожено. Вернуться невозможно."))
				AI.linked_core = null
				return
			if(!silent)
				to_chat(AI, span_notice("Возвращение в ядро..."))
			AI.controlled_equipment = null
			AI.remote_control = null
			mob_container = AI
			newloc = get_turf(AI.linked_core)
			qdel(AI.linked_core)
	else
		return ..()
	var/mob/living/ejector = M
	mecha_flags  &= ~SILICON_PILOT
	mob_container.forceMove(newloc)//ejecting mob container
	log_message("[mob_container] покидает мех.", LOG_MECHA)
	SStgui.close_user_uis(M, src)
	if(istype(mob_container, /obj/item/mmi))
		var/obj/item/mmi/mmi = mob_container
		if(mmi.brainmob)
			ejector.forceMove(mmi)
			ejector.reset_perspective()
			remove_occupant(ejector)
		mmi.mecha = null
		mmi.update_appearance()
	setDir(SOUTH)
	return ..()


/obj/vehicle/sealed/mecha/mob_enter(mob/M, silent = FALSE)
	LAZYADD(entering_mobs, M)
	. = ..()
	LAZYREMOVE(entering_mobs, M)

/obj/vehicle/sealed/mecha/proc/on_occupant_displaced(mob/living/occupant, channel, turf/origin, turf/destination)
	SIGNAL_HANDLER
	if(!occupant || !is_occupant(occupant))
		return
	var/atom/checking = occupant.loc
	while(!isnull(checking))
		if(isturf(checking))
			remove_occupant(occupant)
			occupant.update_mouse_pointer()
			return
		if(checking == src)
			return
		checking = checking.loc

/obj/vehicle/sealed/mecha/add_occupant(mob/M, control_flags)
	// Сначала родитель, и только по его успеху - подписки. Родитель отказывает по
	// is_occupant(M) (/obj/vehicle/sealed/add_occupant), а прежний порядок вешал четыре
	// сигнала ДО отказа: на повторном заходе они перевешивались вторым слоем и в лог летели
	// четыре "&lt;signal&gt; overridden". Снимает их remove_occupant ровно один раз, поэтому
	// лишний слой держал меху у моба и после высадки. Видно это было только на
	// двухместной Savannah-Ivanov: одноместные отсекает гард по max_occupants.
	. = ..()
	if(!.)
		return
	RegisterSignal(M, COMSIG_MOB_DEATH, PROC_REF(mob_exit))
	RegisterSignal(M, COMSIG_MOB_CLICKON, PROC_REF(on_mouseclick))
	M.register_mousewheel_handler(src, PROC_REF(on_mousewheel), MOUSEWHEEL_PRIORITY_MECHA)
	RegisterSignal(M, COMSIG_MOB_SAY, PROC_REF(display_speech_bubble))
	RegisterSignal(M, COMSIG_MOVABLE_TELEPORTED, PROC_REF(on_occupant_displaced))
	RegisterSignal(M, COMSIG_MOB_CLIENT_LOGIN, PROC_REF(disable_occupant_popup_menus))
	RegisterSignal(M, COMSIG_MOB_CLIENT_LOGOUT, PROC_REF(restore_occupant_popup_menus))
	disable_occupant_popup_menus(M)

/obj/vehicle/sealed/mecha/after_add_occupant(mob/M)
	. = ..()
	update_icon()
	M.update_mouse_pointer()

/obj/vehicle/sealed/mecha/remove_occupant(mob/M)
	UnregisterSignal(M, COMSIG_MOB_DEATH)
	UnregisterSignal(M, COMSIG_MOB_CLICKON)
	M.unregister_mousewheel_handler(src)
	UnregisterSignal(M, COMSIG_MOB_SAY)
	UnregisterSignal(M, COMSIG_MOVABLE_TELEPORTED)
	UnregisterSignal(M, list(COMSIG_MOB_CLIENT_LOGIN, COMSIG_MOB_CLIENT_LOGOUT))
	SStgui.close_user_uis(M, src)
	M.clear_alert("charge")
	M.clear_alert("mech damage")
	if(M.client)
		M.client.view_size.resetToDefault()
		zoom_mode = 0
	return ..()

/obj/vehicle/sealed/mecha/after_remove_occupant(mob/M)
	. = ..()
	update_icon()
	M.update_mouse_pointer()
	// только здесь мех уже не считает его пилотом
	restore_occupant_popup_menus(M)

/// ПКМ пилота - кликом по карте даже у ИИ, у которого обычно на ПКМ меню BYOND
/obj/vehicle/sealed/mecha/proc/disable_occupant_popup_menus(mob/pilot)
	SIGNAL_HANDLER
	if(pilot.client)
		winset(pilot.client, "mapwindow.map", "right-click=true")
		pilot.client.show_popup_menus = FALSE

/obj/vehicle/sealed/mecha/proc/restore_occupant_popup_menus(mob/pilot, client/pilot_client)
	SIGNAL_HANDLER
	pilot_client ||= pilot.client
	pilot_client?.update_right_click_mode()

/////////////////////////
////// Access stuff /////
/////////////////////////

/obj/vehicle/sealed/mecha/proc/operation_allowed(mob/M)
	req_access = operation_one_access ? list() : operation_req_access
	req_one_access = operation_one_access ? operation_req_access : list()
	return allowed(M)

/obj/vehicle/sealed/mecha/proc/internals_access_allowed(mob/M)
	req_one_access = internals_req_access
	req_access = list()
	return allowed(M)


///////////////////////
///// Power stuff /////
///////////////////////

/obj/vehicle/sealed/mecha/proc/has_charge(amount)
	return (get_charge()>=amount)

/obj/vehicle/sealed/mecha/proc/get_charge()
	for(var/obj/item/mecha_parts/mecha_equipment/tesla_energy_relay/R in equipment)
		var/relay_charge = R.get_charge()
		if(relay_charge)
			return relay_charge
	if(cell)
		return max(0, cell.charge)

/obj/vehicle/sealed/mecha/proc/use_power(amount)
	if(get_charge() && cell.use(amount))
		return TRUE
	return FALSE

/obj/vehicle/sealed/mecha/proc/give_power(amount)
	if(!isnull(get_charge()))
		cell.give(amount)
		return TRUE
	return FALSE

///////////////////////
////// Ammo stuff /////
///////////////////////

/obj/vehicle/sealed/mecha/proc/ammo_resupply(obj/item/mecha_ammo/A, mob/user,fail_chat_override = FALSE)
	if(!A.rounds)
		if(!fail_chat_override)
			to_chat(user, span_warning("Этот ящик боеприпасов пуст!"))
		return FALSE
	var/ammo_needed
	var/found_gun
	for(var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/gun in equipment)
		ammo_needed = 0

		if(istype(gun, /obj/item/mecha_parts/mecha_equipment/weapon/ballistic) && gun.ammo_type == A.ammo_type)
			found_gun = TRUE
			if(A.direct_load)
				ammo_needed = initial(gun.projectiles) - gun.projectiles
			else
				ammo_needed = gun.projectiles_cache_max - gun.projectiles_cache

			if(ammo_needed)
				if(ammo_needed < A.rounds)
					if(A.direct_load)
						gun.projectiles = gun.projectiles + ammo_needed
					else
						gun.projectiles_cache = gun.projectiles_cache + ammo_needed
					playsound(get_turf(user),A.load_audio,50,TRUE)
					to_chat(user, span_notice("Вы пополняете боезапас [gun.name] на [ammo_needed] ед."))
					A.rounds = A.rounds - ammo_needed
					A.update_name()
					return TRUE

				else
					if(A.direct_load)
						gun.projectiles = gun.projectiles + A.rounds
					else
						gun.projectiles_cache = gun.projectiles_cache + A.rounds
					playsound(get_turf(user),A.load_audio,50,TRUE)
					to_chat(user, span_notice("Вы пополняете боезапас [gun.name] на [A.rounds] ед."))
					A.rounds = 0
					A.update_name()
					return TRUE
	if(!fail_chat_override)
		if(found_gun)
			to_chat(user, span_notice("Боезапас этого типа уже заполнен!"))
		else
			to_chat(user, span_notice("Ни один модуль этого экзокостюма не использует такие боеприпасы!"))
	return FALSE
