/*
Overview:
   Used to create objects that need a per step proc call.  Default definition of 'Initialize()'
   stores a reference to src machine in global 'machines list'.  Default definition
   of 'Destroy' removes reference to src machine in global 'machines list'.

Class Variables:
   use_power (num)
      current state of auto power use.
      Possible Values:
         NO_POWER_USE -- no auto power use
         IDLE_POWER_USE -- machine is using power at its idle power level
         ACTIVE_POWER_USE -- machine is using power at its active power level

   active_power_usage (num)
      Value for the amount of power to use when in active power mode

   idle_power_usage (num)
      Value for the amount of power to use when in idle power mode

   power_channel (num)
      What channel to draw from when drawing power for power mode
      Possible Values:
         EQUIP:0 -- Equipment Channel
         LIGHT:2 -- Lighting Channel
         ENVIRON:3 -- Environment Channel

   component_parts (list)
      A list of component parts of machine used by frame based machines.

   stat (bitflag)
      Machine status bit flags.
      Possible bit flags:
         BROKEN -- Machine is broken
         NOPOWER -- No power is being supplied to machine.
         MAINT -- machine is currently under going maintenance.
         EMPED -- temporary broken by EMP pulse

Class Procs:
   Initialize()                     'game/machinery/machine.dm'

   Destroy()                   'game/machinery/machine.dm'

   auto_use_power()            'game/machinery/machine.dm'
      This proc determines how power mode power is deducted by the machine.
      'auto_use_power()' is called by the 'master_controller' game_controller every
      tick.

      Return Value:
         return:1 -- if object is powered
         return:0 -- if object is not powered.

      Default definition uses 'use_power', 'power_channel', 'active_power_usage',
      'idle_power_usage', 'powered()', and 'use_power()' implement behavior.

   powered(chan = EQUIP)         'modules/power/power.dm'
      Checks to see if area that contains the object has power available for power
      channel given in 'chan'.

   use_power(amount, chan=EQUIP)   'modules/power/power.dm'
      Deducts 'amount' from the power channel 'chan' of the area that contains the object.

   power_change()               'modules/power/power.dm'
      Called by the area that contains the object when ever that area under goes a
      power state change (area runs out of power, or area channel is turned off).

   RefreshParts()               'game/machinery/machine.dm'
      Called to refresh the variables in the machine that are contributed to by parts
      contained in the component_parts list. (example: glass and material amounts for
      the autolathe)

      Default definition does nothing.

   process()                  'game/machinery/machine.dm'
      Called by the 'machinery subsystem' once per machinery tick for each machine that is listed in its 'machines' list.

   process_atmos()
      Called by the 'air subsystem' once per atmos tick for each machine that is listed in its 'atmos_machines' list.

   is_operational()
		Returns 0 if the machine is unpowered, broken or undergoing maintenance, something else if not

	Compiled by Aygar
*/

/obj/machinery
	armor_type = /datum/armor/machinery_standard
	name = "machinery"
	icon = 'icons/obj/stationobjs.dmi'
	desc = "Какого-то рода машинерия."
	verb_say = "beeps"
	verb_yell = "blares"
	pressure_resistance = 15
	pass_flags_self = PASSMACHINE
	max_integrity = 200
	layer = BELOW_OBJ_LAYER //keeps shit coming out of the machine from ending up underneath it.
	flags_1 = DEFAULT_RICOCHET_1
	flags_ricochet = RICOCHET_HARD
	ricochet_chance_mod = 0.3

	explosion_flags = EXPLOSION_FLAG_DENSITY_DEPENDENT
	wave_explosion_block = EXPLOSION_BLOCK_MACHINE
	wave_explosion_multiply = EXPLOSION_DAMPEN_MACHINE

	anchored = TRUE
	interaction_flags_atom = INTERACT_ATOM_ATTACK_HAND | INTERACT_ATOM_UI_INTERACT

	vocal_bark_id = "synth"
	vocal_pitch = 0.6
	vocal_volume = 40

	var/machine_stat = 0
	var/use_power = IDLE_POWER_USE
		//0 = dont run the auto
		//1 = run auto, use idle
		//2 = run auto, use active
	var/idle_power_usage = 100
	var/active_power_usage = 500
	var/power_channel = EQUIP
		//EQUIP,ENVIRON or LIGHT
	var/list/component_parts = null //list of all the parts used to build it, if made from certain kinds of frames.
	var/panel_open = FALSE
	var/state_open = FALSE
	var/critical_machine = FALSE //If this machine is critical to station operation and should have the area be excempted from power failures.
	var/list/occupant_typecache //if set, turned into typecache in Initialize, other wise, defaults to mob/living typecache
	var/atom/movable/occupant
	var/new_occupant_dir = SOUTH //The direction the occupant will be set to look at when entering the machine.
	var/speed_process = FALSE // Process as fast as possible?
	var/obj/item/circuitboard/circuit // Circuit to be created and inserted when the machinery is created
	var/wire_compatible = FALSE
		// For storing and overriding ui id and dimensions
	var/tgui_id // ID of TGUI interface
	var/ui_style // ID of custom TGUI style (optional)
	var/ui_x
	var/ui_y
	var/init_process = TRUE //Stop processing from starting on init
	var/interaction_flags_machine = INTERACT_MACHINE_WIRES_IF_OPEN | INTERACT_MACHINE_ALLOW_SILICON | INTERACT_MACHINE_OPEN_SILICON | INTERACT_MACHINE_SET_MACHINE

	var/fair_market_price = 69
	var/market_verb = "Customer"
	var/payment_department = ACCOUNT_ENG

	var/clickvol = 40	// sound volume played on succesful click
	var/next_clicksound = 0	// value to compare with world.time for whether to play clicksound according to CLICKSOUND_INTERVAL
	var/clicksound	// sound played on succesful interface use by a carbon lifeform
	/// What was our power state the last time we updated its appearance?
	/// TRUE for on, FALSE for off, -1 for never checked
	var/appearance_power_state = -1

	var/allow_oversized_characters = FALSE // BLUEMOON ADD - чтобы большие персонажи могли помещаться в некоторые машины

	///A combination of factors such as having power, not being broken and so on. Boolean.
	var/is_operational = TRUE
	///Boolean on whether this machines interact with atmos
	var/atmos_processing = FALSE
	///Machinery error message cooldown
	COOLDOWN_DECLARE(error_message_cooldown)

	///TRUE while the machine deliberately sleeps off SSmachines with its draw converted to a static area load. See machine_sleep().
	var/machine_sleeping = FALSE
	///Watts billed to the area as a static load while we sleep, so APC readouts stay honest without per-tick auto_use_power().
	var/sleep_static_power = 0
	///The area currently holding our sleep_static_power contribution; tracked so we can pull it back out even after moving.
	var/area/sleep_static_power_area
	///The area we listen to for COMSIG_AREA_POWER_CHANGE. Tracked so a move re-points the subscription instead of stacking a second one.
	var/area/power_change_area
	///The STATIC_* channel our sleep_static_power was billed to; tracked so a later power_channel change still removes from the right channel.
	var/sleep_static_power_channel

/obj/machinery/Initialize(mapload)
	. = ..()
	set_is_operational(!(machine_stat & (NOPOWER|BROKEN|MAINT)))
	SSmachines.register_machine(src)
	GLOB.machines += src

	check_on_table()

	if(ispath(circuit, /obj/item/circuitboard))
		circuit = new circuit(src)
		circuit.apply_default_parts(src)

	if(init_process) // Required to prevent non-speed non-init machines from running
		if(speed_process)
			START_PROCESSING(SSfastprocess, src)
		else
			START_PROCESSING(SSmachines, src)
	RegisterSignal(src, COMSIG_ENTER_AREA, PROC_REF(on_enter_area))
	RegisterSignal(src, COMSIG_EXIT_AREA, PROC_REF(on_exit_area))
	register_power_change_area(get_area(src))

	if (occupant_typecache)
		occupant_typecache = typecacheof(occupant_typecache)
	return INITIALIZE_HINT_LATELOAD

/obj/machinery/LateInitialize()
	. = ..()
	power_change()

/obj/machinery/Destroy()
	SSmachines.unregister_machine(src)
	GLOB.machines.Remove(src)
	register_power_change_area(null)
	if(machine_sleeping)
		machine_sleeping = FALSE
		SSmachines.sleeping_machines--
		set_sleep_static_power(0)
	if(!speed_process)
		STOP_PROCESSING(SSmachines, src)
	else
		STOP_PROCESSING(SSfastprocess, src)
	dropContents()
	// QDEL_LIST, а не ручной цикл: qdel детали уводит её в нуль-спейс, наш Exited() на это
	// вычёркивает её из component_parts, и обход живого списка пропускал каждую вторую.
	QDEL_LIST(component_parts)
	if(circuit)
		QDEL_NULL(circuit)
	return ..()

/**
 * Points our COMSIG_AREA_POWER_CHANGE subscription at `new_area`, dropping whatever we listened to
 * before. The area broadcasts its power state over that signal rather than walking its own contents
 * hunting for machines, so a machine that is not subscribed never hears about a blackout.
 */
/obj/machinery/proc/register_power_change_area(area/new_area)
	if(power_change_area == new_area)
		return
	if(power_change_area)
		UnregisterSignal(power_change_area, COMSIG_AREA_POWER_CHANGE)
	power_change_area = new_area
	if(new_area)
		RegisterSignal(new_area, COMSIG_AREA_POWER_CHANGE, PROC_REF(on_area_power_change))

/// Турф под машиной сменил область (разметка комнаты блюпринтами, создание шаттла).
/// Питание вызывающий уже переподписал; здесь машина чинит СВОИ реестры в области -
/// у атмос-машинерии он живёт не в самой машине, а в списках area, и без этого
/// венты/скрабберы навсегда оставались приписанными к зоне, из которой их вырезали.
/obj/machinery/proc/on_area_swap(area/old_area, area/new_area)
	return

///Re-homes the subscription on an area move and resyncs: the new area's channels can differ from the old one's.
/obj/machinery/proc/on_enter_area(datum/source, area/new_area)
	SIGNAL_HANDLER
	SHOULD_CALL_PARENT(TRUE)
	register_power_change_area(new_area)
	power_change()

///Drops the subscription on the way out, so a machine parked in nullspace stops following its old area.
/obj/machinery/proc/on_exit_area(datum/source, area/old_area)
	SIGNAL_HANDLER
	SHOULD_CALL_PARENT(TRUE)
	if(power_change_area == old_area)
		register_power_change_area(null)

/obj/machinery/Moved(atom/OldLoc, Dir, Forced = FALSE)
	. = ..()
	if(!.)
		return
	var/area/current_area = get_area(src)
	if(current_area && current_area != power_change_area)
		on_enter_area(src, current_area)

///Signal wrapper: power_change() returns TRUE on a state flip, which must not leak into the signal's return bitfield.
///APC щёлкает каналами по одному, а сигнал слышит вся область: машина, которой щелчок ничего не меняет, его пропускает.
/obj/machinery/proc/on_area_power_change(datum/source)
	SIGNAL_HANDLER
	SHOULD_CALL_PARENT(TRUE)
	if(!area_power_change_relevant())
		return
	power_change()

///Сменит ли power_change() флаг NOPOWER машины.
/obj/machinery/proc/area_power_change_relevant()
	var/has_power = powered(power_channel) ? TRUE : FALSE
	var/flagged_unpowered = (machine_stat & NOPOWER) ? TRUE : FALSE
	return has_power == flagged_unpowered

/obj/machinery/proc/locate_machinery()
	return

/obj/machinery/process(delta_time)//If you dont use process or power why are you here
	return PROCESS_KILL

/obj/machinery/proc/process_atmos()//If you dont use process why are you here
	return PROCESS_KILL

///Called when we want to change the value of the stat variable. Holds bitflags.
/obj/machinery/proc/set_machine_stat(new_value)
	if(new_value == machine_stat)
		return
	. = machine_stat
	machine_stat = new_value
	on_stat_update(.)

///Called when the value of `stat` changes, so we can react to it.
/obj/machinery/proc/on_stat_update(old_value)
	set_is_operational(!(machine_stat & (NOPOWER|BROKEN|MAINT)))
	if(machine_sleeping)
		update_sleep_static_power()

/**
 * Parks the machine off the SSmachines processing list while nothing about its state can change,
 * converting its idle/active draw into a static load on the area so the power grid stays honest.
 *
 * Callers inside process() should `return machine_sleep()` (it returns PROCESS_KILL). Every code
 * path that can make the machine need processing again MUST call machine_wake().
 */
/obj/machinery/proc/machine_sleep()
	if(machine_sleeping || speed_process) // SSfastprocess machines are not ours to park
		return PROCESS_KILL
	machine_sleeping = TRUE
	SSmachines.sleeping_machines++
	update_sleep_static_power()
	STOP_PROCESSING(SSmachines, src)
	return PROCESS_KILL

///Wakes the machine from machine_sleep(): drops the static stand-in draw and resumes processing.
/obj/machinery/proc/machine_wake()
	if(!machine_sleeping)
		return
	machine_sleeping = FALSE
	SSmachines.sleeping_machines--
	set_sleep_static_power(0)
	if(!QDELETED(src))
		START_PROCESSING(SSmachines, src)

/**
 * Recomputes the static stand-in draw of a sleeping machine. Funnels every change through one
 * place: sleep entry, NOPOWER flips (via on_stat_update/power_change) and area moves (via
 * power_change from COMSIG_ENTER_AREA). Mirrors what auto_use_power() would bill dynamically.
 */
/obj/machinery/proc/update_sleep_static_power()
	var/watts = 0
	if(machine_sleeping && !(machine_stat & NOPOWER))
		if(use_power == IDLE_POWER_USE)
			watts = idle_power_usage
		else if(use_power >= ACTIVE_POWER_USE)
			watts = active_power_usage
	set_sleep_static_power(watts)

///Moves our static stand-in draw from wherever it is registered onto the current area at the new wattage.
///Always removes the old contribution from the channel it was actually billed to, not the live power_channel,
///so a power_channel change while asleep cannot strand load on the wrong channel.
/obj/machinery/proc/set_sleep_static_power(new_watts)
	var/area/new_area = new_watts ? get_area(src) : null
	if(!new_area)
		new_watts = 0
	var/new_channel = DYNAMIC_TO_STATIC_CHANNEL(power_channel)
	if(new_watts == sleep_static_power && new_area == sleep_static_power_area && new_channel == sleep_static_power_channel)
		return
	if(sleep_static_power_area)
		sleep_static_power_area.addStaticPower(-sleep_static_power, sleep_static_power_channel)
	if(new_area)
		new_area.addStaticPower(new_watts, new_channel)
	sleep_static_power = new_watts
	sleep_static_power_area = new_area
	sleep_static_power_channel = new_channel

/obj/machinery/vv_edit_var(var_name, var_value)
	. = ..()
	// A sleeping machine's static stand-in is only re-derived on power/area hooks, never on a bare
	// var write. Re-home it when an admin live-edits what it should bill (channel or wattage).
	if(machine_sleeping)
		switch(var_name)
			if(NAMEOF(src, power_channel), NAMEOF(src, use_power), NAMEOF(src, idle_power_usage), NAMEOF(src, active_power_usage))
				update_sleep_static_power()

/obj/machinery/emp_act(severity)
	. = ..()
	if(use_power && !machine_stat && !(. & EMP_PROTECT_SELF))
		use_power(1000 + severity*65)
		new /obj/effect/temp_visual/emp(loc)

/obj/machinery/proc/open_machine(drop = TRUE)
	state_open = TRUE
	density = FALSE
	if(drop)
		dropContents()
	update_icon()
	updateUsrDialog()

/obj/machinery/proc/dropContents(list/subset = null)
	var/turf/T = get_turf(src)
	for(var/atom/movable/A in contents)
		if(subset && !(A in subset))
			continue
		A.forceMove(T)
		if(isliving(A))
			var/mob/living/L = A
			L.update_mobility()
	if(occupant)
		SEND_SIGNAL(src, COMSIG_MACHINE_EJECT_OCCUPANT, occupant)
		occupant = null

/obj/machinery/proc/can_be_occupant(atom/movable/am)
	return occupant_typecache ? is_type_in_typecache(am, occupant_typecache) : isliving(am)

/obj/machinery/proc/close_machine(atom/movable/target = null)
	state_open = FALSE
	density = TRUE
	if(!target)
		for(var/am in loc)
			if (!(can_be_occupant(am)))
				continue
			var/atom/movable/AM = am
			if(AM.has_buckled_mobs())
				continue
			if(isliving(AM))
				var/mob/living/L = am
				if(L.buckled || (!allow_oversized_characters && L.mob_size >= MOB_SIZE_LARGE)) // BLUEMOON EDIT - добавлено allow_oversized_characters
					continue
			target = am

	var/mob/living/mobtarget = target
	if(target && !target.has_buckled_mobs() && (!isliving(target) || !mobtarget.buckled))
		occupant = target
		target.forceMove(src)
		target.setDir(new_occupant_dir)
	updateUsrDialog()
	update_icon()

/obj/machinery/proc/set_occupant(atom/movable/new_occupant)
	SHOULD_CALL_PARENT(TRUE)

	SEND_SIGNAL(src, COMSIG_MACHINERY_SET_OCCUPANT, new_occupant)
	occupant = new_occupant

/obj/machinery/proc/auto_use_power()
	if(machine_sleeping) // someone re-added us to processing behind machine_wake()'s back; drop the static stand-in so we do not double-bill
		machine_wake()
	var/area/our_area = get_area(src)
	if(!our_area?.powered(power_channel))
		return FALSE
	if(use_power == IDLE_POWER_USE)
		our_area.use_power(idle_power_usage, power_channel)
	else if(use_power >= ACTIVE_POWER_USE)
		our_area.use_power(active_power_usage, power_channel)
	return TRUE

/**
 * Puts passed object in to user's hand
 *
 * Puts the passed object in to the users hand if they are adjacent.
 * If the user is not adjacent then place the object on top of the machine.
 *
 * Vars:
 * * object (obj) The object to be moved in to the users hand.
 * * user (mob/living) The user to recive the object
 */
/obj/machinery/proc/try_put_in_hand(obj/object, mob/living/user)
	if(!issilicon(user) && in_range(src, user))
		user.put_in_hands(object)
	else
		object.forceMove(drop_location())

/obj/machinery/proc/is_operational()
	return !(machine_stat & (NOPOWER|BROKEN|MAINT))

/obj/machinery/can_interact(mob/user)
	if((machine_stat & (NOPOWER|BROKEN)) && !(interaction_flags_machine & INTERACT_MACHINE_OFFLINE)) // Check if the machine is broken, and if we can still interact with it if so
		return FALSE

	if(IsAdminGhost(user))
		return TRUE //if you're an admin, you probably know what you're doing (or at least have permission to do what you're doing)

	if(!isliving(user))
		return FALSE //no ghosts in the machine allowed, sorry

	// if(SEND_SIGNAL(user, COMSIG_TRY_USE_MACHINE, src) & COMPONENT_CANT_USE_MACHINE_INTERACT)
	// 	return FALSE

	var/mob/living/living_user = user

	var/is_dextrous = FALSE
	if(isanimal(user))
		var/mob/living/simple_animal/user_as_animal = user
		if (user_as_animal.dextrous)
			is_dextrous = TRUE

	if(!issilicon(user) && !is_dextrous && !user.can_hold_items())
		return FALSE //spiders gtfo

	if(issilicon(user)) // If we are a silicon, make sure the machine allows silicons to interact with it
		if(!(interaction_flags_machine & INTERACT_MACHINE_ALLOW_SILICON))
			return FALSE

		if(panel_open && !(interaction_flags_machine & INTERACT_MACHINE_OPEN) && !(interaction_flags_machine & INTERACT_MACHINE_OPEN_SILICON))
			return FALSE

		return TRUE //silicons don't care about petty mortal concerns like needing to be next to a machine to use it

	if(living_user.incapacitated()) //idk why silicons aren't supposed to care about incapacitation when interacting with machines, but it was apparently like this before
		return FALSE

	// TODO: nerf blind people
	// if((interaction_flags_machine & INTERACT_MACHINE_REQUIRES_SIGHT) && user.is_blind())
	// 	to_chat(user, span_warning("This machine requires sight to use."))
	// 	return FALSE

	if(panel_open && !(interaction_flags_machine & INTERACT_MACHINE_OPEN))
		return FALSE

	if(interaction_flags_machine & INTERACT_MACHINE_REQUIRES_SILICON) //if the user was a silicon, we'd have returned out earlier, so the user must not be a silicon
		return FALSE

	if(!Adjacent(user)) // Next make sure we are next to the machine unless we have telekinesis
		var/mob/living/carbon/carbon_user = living_user
		if(!istype(carbon_user) || !carbon_user.has_dna() || !carbon_user.dna.check_mutation(TK))
			return FALSE

	return TRUE // If we passed all of those checks, woohoo! We can interact with this machine.

/obj/machinery/proc/can_transact(obj/item/card/id/thecard, allowdepartment, silent)
	if(!istype(thecard))
		if(!silent && COOLDOWN_FINISHED(src, error_message_cooldown))
			COOLDOWN_START(src, error_message_cooldown, 6 SECONDS)
			say("Карта не найдена.")
		return FALSE
	else if (!thecard.registered_account)
		if(!silent && COOLDOWN_FINISHED(src, error_message_cooldown))
			COOLDOWN_START(src, error_message_cooldown, 6 SECONDS)
			say("Аккаунт не найден.")
		return FALSE
//	else if(!allowdepartment && !thecard.registered_account.account_job)
//		if(!silent)
//			say("Departmental accounts have been blacklisted from personal expenses due to embezzlement.")
//		return FALSE
	return TRUE

/obj/machinery/proc/attempt_transact(obj/item/card/id/thecard, transaction_cost)
	if(!istype(thecard))
		return FALSE
	var/datum/bank_account/account = thecard.registered_account
	if(!istype(account))
		return FALSE

	if(transaction_cost)
		if(!SSeconomy.move(account, SSeconomy.get_dep_account(payment_department), transaction_cost, ECON_PURCHASE, memo = "Оплата: [name]"))
			return FALSE
	return TRUE

/obj/machinery/proc/check_nap_violations()
	if(!SSeconomy.full_ancap)
		return TRUE
	if(occupant && !state_open)
		var/mob/living/L = occupant
		var/obj/item/card/id/I = L.get_idcard(TRUE)
		if(I)
			var/datum/bank_account/insurance = I.registered_account
			if(!insurance)
				say("[market_verb] NAP Violation: Не найден банковский счёт.")
				nap_violation(L)
				return FALSE
			else
				if(!SSeconomy.move(insurance, SSeconomy.get_dep_account(payment_department), fair_market_price, ECON_PURCHASE, L, "Оплата: [name]"))
					say("[market_verb] NAP Violation: Невозможно оплатить.")
					nap_violation(L)
					return FALSE
		else
			say("[market_verb] NAP Violation: Карта не найдена.")
			nap_violation(L)
			return FALSE
	return TRUE

/obj/machinery/proc/nap_violation(mob/violator)
	return

////////////////////////////////////////////////////////////////////////////////////////////

//Return a non FALSE value to interrupt attack_hand propagation to subtypes.
/obj/machinery/interact(mob/user, special_state)
	if(!user)
		return
	if(interaction_flags_machine & INTERACT_MACHINE_SET_MACHINE)
		user.set_machine(src)
	. = ..()

/obj/machinery/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(params["ic_advactivator"])
		return
	add_fingerprint(usr)
	return ..()

/obj/machinery/Topic(href, href_list)
	..()
	if(!can_interact(usr))
		return TRUE
	if(!usr.canUseTopic(src))
		return TRUE
	add_fingerprint(usr)
	return FALSE

////////////////////////////////////////////////////////////////////////////////////////////

/obj/machinery/attack_paw(mob/living/user)
	if(user.a_intent != INTENT_HARM)
		return attack_hand(user)
	else
		user.DelayNextAction(CLICK_CD_MELEE)
		user.do_attack_animation(src, ATTACK_EFFECT_PUNCH)
		user.visible_message("<span class='danger'>[user.name] бьёт [src.name] своими лапами.</span>", null, null, COMBAT_MESSAGE_RANGE)
		take_damage(4, BRUTE, MELEE, 1)

/obj/machinery/attack_robot(mob/user)
	if(!(interaction_flags_machine & INTERACT_MACHINE_ALLOW_SILICON) && !IsAdminGhost(user))
		return FALSE
	return _try_interact(user)

/obj/machinery/attack_ai(mob/user)
	if(!(interaction_flags_machine & INTERACT_MACHINE_ALLOW_SILICON) && !IsAdminGhost(user))
		return FALSE
	if(iscyborg(user))// For some reason attack_robot doesn't work
		return attack_robot(user)
	else
		return _try_interact(user)

/obj/machinery/_try_interact(mob/user)
	if((interaction_flags_machine & INTERACT_MACHINE_WIRES_IF_OPEN) && panel_open && (attempt_wire_interaction(user) == WIRE_INTERACTION_BLOCK))
		return TRUE
	return ..()

/obj/machinery/CheckParts(list/parts_list)
	..()
	RefreshParts()

/obj/machinery/proc/RefreshParts() //Placeholder proc for machines that are built using frames.
	return

/obj/machinery/proc/default_pry_open(obj/item/I)
	. = !(state_open || panel_open || is_operational() || (flags_1 & NODECONSTRUCT_1)) && I.tool_behaviour == TOOL_CROWBAR
	if(.)
		I.play_tool_sound(src, 50)
		visible_message(span_notice("[usr] вскрывает \the [src]."), span_notice("Вы вскрыли \the [src]."))
		open_machine()

/obj/machinery/proc/default_deconstruction_crowbar(obj/item/I, ignore_panel = 0)
	. = (panel_open || ignore_panel) && !(flags_1 & NODECONSTRUCT_1) && I.tool_behaviour == TOOL_CROWBAR
	if(.)
		I.play_tool_sound(src, 50)
		deconstruct(TRUE)

/obj/machinery/deconstruct(disassembled = TRUE)
	if(!(flags_1 & NODECONSTRUCT_1))
		on_deconstruction()
		if(LAZYLEN(component_parts))
			spawn_frame(disassembled)
			// Снапшот обязателен: forceMove детали приводит к нашему же Exited(), а тот
			// вычёркивает её из component_parts. Обход живого списка сдвигал индекс и
			// пропускал элементы - плата так и оставалась внутри уходящей в qdel машины.
			for(var/obj/item/I as anything in component_parts.Copy())
				I.forceMove(loc)
			LAZYCLEARLIST(component_parts)
			circuit = null
	qdel(src)

/**
 * Drop every movable atom in the machine's contents list that is not a component_part.
 *
 * Proc does not drop components and will skip over anything in the component_parts list.
 * Call dump_contents() to drop all contents including components.
 * Arguments:
 * * subset - If this is not null, only atoms that are also contained within the subset list will be dropped.
 */
/obj/machinery/proc/dump_inventory_contents(list/subset = null)
	var/turf/this_turf = get_turf(src)
	for(var/atom/movable/movable_atom in contents)
		if(subset && !(movable_atom in subset))
			continue

		if(movable_atom in component_parts)
			continue

		movable_atom.forceMove(this_turf)

		if(occupant == movable_atom)
			set_occupant(null)

/obj/machinery/proc/spawn_frame(disassembled)
	var/obj/structure/frame/machine/M = new /obj/structure/frame/machine(loc)
	. = M
	M.setAnchored(anchored)
	if(!disassembled)
		M.obj_integrity = M.max_integrity * 0.5 //the frame is already half broken
	transfer_fingerprints_to(M)
	M.state = 2
	M.icon_state = "box_1"

/obj/machinery/obj_break(damage_flag)
	. = ..()
	if(!(machine_stat & BROKEN) && !(flags_1 & NODECONSTRUCT_1))
		set_machine_stat(machine_stat | BROKEN)
		SEND_SIGNAL(src, COMSIG_MACHINERY_BROKEN, damage_flag)
		update_appearance()
		return TRUE

/obj/machinery/contents_explosion(severity, target, origin)
	if(occupant)
		occupant.ex_act(severity, target, origin)

/obj/machinery/handle_atom_del(atom/A)
	if(A == occupant)
		occupant = null
		update_icon()
		updateUsrDialog()

/obj/machinery/CanAllowThrough(atom/movable/mover, turf/target)
	. = ..()

	if(mover.pass_flags & PASSMACHINE)
		return TRUE

/obj/machinery/proc/default_deconstruction_screwdriver(mob/user, icon_state_open, icon_state_closed, obj/item/I)
	if((flags_1 & NODECONSTRUCT_1) || I.tool_behaviour != TOOL_SCREWDRIVER)
		return FALSE

	I.play_tool_sound(src, 50)
	panel_open = !panel_open
	if(panel_open)
		icon_state = icon_state_open
		to_chat(user, span_notice("Вы скручиваете винты панели обслуживания [src]."))
	else
		icon_state = icon_state_closed
		to_chat(user, span_notice("Вы вкручиваете панель обслуживания [src] обратно."))
	update_icon()
	return TRUE

/obj/machinery/proc/default_change_direction_wrench(mob/user, obj/item/I)
	if(panel_open && I.tool_behaviour == TOOL_WRENCH)
		I.play_tool_sound(src, 50)
		setDir(turn(dir,-90))
		to_chat(user, span_notice("Вы поворачиваете [src]."))
		return TRUE
	return FALSE

/obj/proc/can_be_unfasten_wrench(mob/user, silent) //if we can unwrench this object; returns SUCCESSFUL_UNFASTEN and FAILED_UNFASTEN, which are both TRUE, or CANT_UNFASTEN, which isn't.
	if(!(isfloorturf(loc) || istype(loc, /turf/open/indestructible)) && !anchored)
		if(!silent)
			to_chat(user, span_warning("[src] не выйдет прикрутить к поверхности, которой нет!"))
		return FAILED_UNFASTEN
	return SUCCESSFUL_UNFASTEN

/obj/proc/default_unfasten_wrench(mob/user, obj/item/I, time = 20) //try to unwrench an object in a WONDERFUL DYNAMIC WAY
	if(!(flags_1 & NODECONSTRUCT_1) && I.tool_behaviour == TOOL_WRENCH)
		var/can_be_unfasten = can_be_unfasten_wrench(user)
		if(!can_be_unfasten || can_be_unfasten == FAILED_UNFASTEN)
			return can_be_unfasten
		if(time)
			to_chat(user, span_notice("Вы начинаете [anchored ? "откручивать" : "прикручивать"] [src]..."))
		I.play_tool_sound(src, 50)
		var/prev_anchored = anchored
		//as long as we're the same anchored state and we're either on a floor or are anchored, toggle our anchored state
		if(I.use_tool(src, user, time, extra_checks = CALLBACK(src, PROC_REF(unfasten_wrench_check), prev_anchored, user)))
			to_chat(user, span_notice("Вы [anchored ? "открутили [src] от" : "прикрутили [src] к"] поверхности пола."))
			setAnchored(!anchored)
			check_on_table()
			playsound(src, 'sound/items/deconstruct.ogg', 50, 1)
			SEND_SIGNAL(src, COMSIG_OBJ_DEFAULT_UNFASTEN_WRENCH, anchored)
			return SUCCESSFUL_UNFASTEN
		return FAILED_UNFASTEN
	return CANT_UNFASTEN

/obj/proc/unfasten_wrench_check(prev_anchored, mob/user) //for the do_after, this checks if unfastening conditions are still valid
	if(anchored != prev_anchored)
		return FALSE
	if(can_be_unfasten_wrench(user, TRUE) != SUCCESSFUL_UNFASTEN) //if we aren't explicitly successful, cancel the fuck out
		return FALSE
	return TRUE

/obj/machinery/proc/exchange_parts(mob/user, obj/item/storage/part_replacer/W)
	if(!istype(W))
		return FALSE
	if((flags_1 & NODECONSTRUCT_1) && !W.works_from_distance)
		return FALSE
	var/shouldplaysound = 0
	if(!component_parts)
		return FALSE
	if(!panel_open && !W.works_from_distance)
		to_chat(user, display_parts(user))
		return FALSE
	var/obj/item/circuitboard/machine/machine_board = locate(/obj/item/circuitboard/machine) in component_parts
	if(!machine_board)
		return FALSE
	var/P
	var/list/message_list = list()
	for(var/obj/item/A in component_parts)
		for(var/D in machine_board.req_components)
			if(istype(A, D))
				P = D
				break
		for(var/obj/item/B in W.contents)
			if(istype(B, P) && istype(A, P))
				if(B.get_part_rating() > A.get_part_rating())
					if(istype(B,/obj/item/stack)) //conveniently this will mean A is also a stack and I will kill the first person to prove me wrong
						var/obj/item/stack/SA = A
						var/obj/item/stack/SB = B
						var/used_amt = SA.get_amount()
						if(!SB.use(used_amt))
							continue //if we don't have the exact amount to replace we don't
						var/obj/item/stack/SN = new SB.merge_type(null,used_amt)
						component_parts += SN
					else
						if(SEND_SIGNAL(W, COMSIG_TRY_STORAGE_TAKE, B, src))
							component_parts += B
							B.moveToNullspace()
					SEND_SIGNAL(W, COMSIG_TRY_STORAGE_INSERT, A, null, null, TRUE)
					component_parts -= A
					message_list += span_notice("[icon2html(A, user)] [capitalize(A.name)] replaced with [icon2html(B, user)] [B.name].")
					shouldplaysound = 1 //Only play the sound when parts are actually replaced!
					break
	if(message_list.len)
		var/message = jointext(message_list, "\n")
		to_chat(user,message)
	if(W.works_from_distance)
		to_chat(user, display_parts(user))
	RefreshParts()
	if(shouldplaysound)
		W.play_rped_sound()
	return TRUE

/obj/machinery/proc/display_parts(mob/user)
	. = list()
	. += span_notice("Содержит следующие детали:")
	for(var/obj/item/C in component_parts)
		. += span_notice("[icon2html(C, user)] [C].")
	. = jointext(., "")

/obj/machinery/examine(mob/user)
	. = ..()
	if(machine_stat & BROKEN)
		. += span_notice("Выглядит сломанным и нерабочим.")
	if(!(resistance_flags & INDESTRUCTIBLE))
		if(resistance_flags & ON_FIRE)
			. += span_warning("Оно горит!")
		var/healthpercent = max_integrity ? round((obj_integrity / max_integrity) * 100) : 100
		switch(healthpercent)
			if(51 to 99)
				. += span_warning("Выглядит слегка поврежденным.")
			if(26 to 50)
				. += span_warning("Выглядит крайне поврежденным.")
			if(0 to 25)
				. += span_warning("Вот-вот развалится!")
	var/status_display = examine_display(user)
	if(status_display)
		. += status_display
	if(HAS_TRAIT(user, TRAIT_RESEARCH_SCANNER) && component_parts)
		. += display_parts(user, TRUE)

/**
 * Прок выведения экзамайн строки машины с гиперссылкой на статы, получаемые от деталей
 */
/obj/machinery/proc/examine_display(mob/user)
	if(!examine_display_content(user))
		return null
	if(is_blind(user))
		return span_warning("Вы ничего не можете разглядеть!")
	var/is_close = isobserver(user) \
		|| isAI(user) \
		|| iscyborg(user) \
		|| in_range(user, src) \
		|| (HAS_TRAIT(user, TRAIT_RESEARCH_SCANNER) && can_see(user, src))
	if(!is_close)
		return span_warning("Издалека видно небольшой дисплей.")
	var/isnt_working = !isobserver(user) \
		&& ((machine_stat & (BROKEN|MAINT)) \
		|| ((machine_stat & NOPOWER) && use_power != NO_POWER_USE))
	if(isnt_working)
		return span_warning("Статус-дисплей потух чёрным экраном.")

	return span_notice("Вы видите работающий <a href='?src=[REF(src)];display_stats=1'>статус-дисплей</a>.")

/**
 * Прок содержимого гиперссылки со статами машины, вызывать его как родителя нельзя
 */
/obj/machinery/proc/examine_display_content(mob/user)
	return FALSE

/obj/machinery/Topic(href, href_list)
	if(href_list["display_stats"])
		if(!check_read_stats(usr)) // Да, здесь понадобится usr - это по сути верб-вызов гиперссылки из чата.
			return TRUE // И я не хочу, чтобы описание дёргалось по предварительно экзамайнатой машине
		if(!isobserver(usr) && ((machine_stat & (BROKEN|MAINT)) || ((machine_stat & NOPOWER) && use_power != NO_POWER_USE)))
			to_chat(usr, span_warning("Статус-дисплей у [src] потух!"))
			return TRUE

		var/readout = span_notice("<b>Статус-дисплей [src]</b>\n")
		readout += examine_display_content(usr)
		if(readout)
			to_chat(usr, examine_block(readout))
		return TRUE
	. = ..()
	if(.)
		return .

/**
 * Булевый прок-проверка.
 *
 * Проверяет является ли юзер: гостом, ИИ/киборгом, слепым; в радиусе ли 1 тайла он; имеет ли трейт научсканера и в радиусе видимости ли src
 */
/obj/machinery/proc/check_read_stats(mob/user)
	if(isobserver(user) || isAI(user) || iscyborg(user))
		return TRUE
	if(is_blind(user))
		to_chat(user, span_warning("Вы слепы и ничего не можете рассмотреть!"))
		return FALSE
	if(in_range(user, src) || (HAS_TRAIT(user, TRAIT_RESEARCH_SCANNER) && can_see(user, src)))
		return TRUE
	to_chat(user, span_warning("Вы не можете разглядеть статус-дисплей у [src] с этого расстояния!"))
	return FALSE

//called on machinery construction (i.e from frame to machinery) but not on initialization
/obj/machinery/proc/on_construction()
	for(var/obj/I in contents)
		I.moveToNullspace()
	return

//called on deconstruction before the final deletion
/obj/machinery/proc/on_deconstruction()
	return

/obj/machinery/proc/can_be_overridden()
	. = 1

/obj/machinery/zap_act(power, zap_flags, shocked_objects)
	. = ..()
	if(prob(85) && (zap_flags & ZAP_MACHINE_EXPLOSIVE))
		explosion(src, 1, 2, 4, flame_range = 2, adminlog = FALSE, smoke = FALSE)
	else if(zap_flags & ZAP_OBJ_DAMAGE)
		take_damage(power/2000, BURN, ENERGY)
		if(prob(40))
			emp_act(50)

/obj/machinery/Exited(atom/movable/AM, atom/newloc)
	. = ..()
	// if(AM == occupant)
	// 	set_occupant(null)
	if (AM == occupant)
		SEND_SIGNAL(src, COMSIG_MACHINE_EJECT_OCCUPANT, occupant)
		occupant = null
	// Проверка circuit.loc здесь ОБЯЗАТЕЛЬНА, хотя и выглядит мёртвой: Exited() зовётся до
	// присвоения loc, поэтому на уходе платы её loc ещё равен src и очистка не срабатывает.
	// Именно на это и рассчитан deconstruct(): spawn_frame() перекладывает плату в новый
	// фрейм, и если снять её из component_parts здесь, следующий же цикл выкладывания её
	// пропустит - плата останется во фрейме вместо турфа. Тест machine_disassembly это
	// ловит. Держателя платы у уходящей в qdel машины закрывать надо не отсюда.
	if(AM == circuit && circuit.loc != src)
		component_parts -= AM //TODO: make the cmp part functions use lazyX
		circuit = null

/obj/machinery/proc/adjust_item_drop_location(atom/movable/AM) // Adjust item drop location to a 3x3 grid inside the tile, returns slot id from 0 to 8
	var/md5 = md5(AM.name) // Oh, and it's deterministic too. A specific item will always drop from the same slot.
	for (var/i in 1 to 32)
		. += hex2num(md5[i])
	. = . % 9
	AM.pixel_x = -8 + ((.%3)*8)
	AM.pixel_y = -8 + (round( . / 3)*8)

/obj/machinery/rust_heretic_act()
	take_damage(500, BRUTE, MELEE, 1)

/**
 * Alerts the AI that a hack is in progress.
 *
 * Sends all AIs a message that a hack is occurring.  Specifically used for space ninja tampering as this proc was originally in the ninja files.
 * However, the proc may also be used elsewhere.
 */
/obj/machinery/proc/AI_notify_hack()
	var/alertstr = span_userdanger("Network Alert: Замечена попытка взлома[get_area(src)?" в [get_area_name(src, TRUE)]":". Невозможно отследить местоположение"].")
	for(var/mob/living/silicon/ai/AI in GLOB.player_list)
		if(is_antag_training_atom(AI) == is_antag_training_atom(src))
			to_chat(AI, alertstr)

/obj/machinery/proc/play_click_sound(custom_clicksound)
	if((custom_clicksound||clicksound) && world.time > next_clicksound)
		next_clicksound = world.time + CLICKSOUND_INTERVAL
		if(custom_clicksound)
			playsound(src, custom_clicksound, clickvol)
		else if(clicksound)
			playsound(src, clicksound, clickvol)
	return

/// Adjusts the vertical pixel offset when the object is anchored on a tile with table
/obj/proc/check_on_table()
	if(anchored_tabletop_offset != 0 && !istype(src, /obj/structure/table) && locate(/obj/structure/table) in loc)
		pixel_y = anchored ? anchored_tabletop_offset : initial(pixel_y)

///Called when we want to change the value of the `is_operational` variable. Boolean.
/obj/machinery/proc/set_is_operational(new_value)
	if(new_value == is_operational)
		return
	. = is_operational
	is_operational = new_value
	on_set_is_operational(.)

///Called when the value of `is_operational` changes, so we can react to it.
/obj/machinery/proc/on_set_is_operational(old_value)
	return

// Направленные подтипы для карт: смещения задаются здесь, а не в каждом объекте.
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/camera, 0)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/camera/motion, 0)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/computer/security/telescreen/entertainment, 32)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/computer/security/telescreen/forgotten_ship/sci, 32)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/defibrillator_mount, 28)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/digital_clock, 28)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/door/window/brigdoor/right, 0)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/door/window/left, 0)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/flasher, 26)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/health_station, 32)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/incident_display/delam, 32)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/iv_drip/health_station, 32)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/newscaster, 30)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/power/apc/auto_name, 32)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/requests_console, 30)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/ticket_machine, 32)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/wall_healer/free, 32)

// Карты используют путь через /power/, а сам генератор объявлен без него.
/obj/machinery/power/shieldwallgen
	parent_type = /obj/machinery/shieldwallgen

/obj/machinery/power/shieldwallgen/anchored
	anchored = TRUE

/obj/machinery/power/shieldwallgen/unlocked
	locked = FALSE

/obj/machinery/vending/boozeomat/syndicate
	parent_type = /obj/machinery/vending/boozeomat/syndicate_access

