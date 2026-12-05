// This is the base type that does all the hardware stuff.
// Other types expand it - tablets use a direct subtypes, and
// consoles and laptops use "procssor" item that is held inside machinery piece
/obj/item/modular_computer
	name = "modular microcomputer"
	desc = "A small portable microcomputer."
	icon = 'icons/obj/computer.dmi'
	icon_state = "laptop-open"
	light_system = OVERLAY_LIGHT // фонарик ПДА/планшета: носимый источник, оверлейный свет
	light_on = FALSE
	integrity_failure = 0.5
	max_integrity = 100
	rad_flags = RAD_PROTECT_CONTENTS
	armor_type = /datum/armor/modular_computer

	var/enabled = 0 // Whether the computer is turned on.
	var/screen_on = 1 // Whether the computer is active/opened/it's screen is on.
	var/device_theme = "ntos" // Sets the theme for the main menu, hardware config, and file browser apps. Overridden by certain non-NT devices.
	var/datum/computer_file/program/active_program = null // A currently active program running on the computer.
	var/hardware_flag = 0 // A flag that describes this device type
	var/last_power_usage = 0
	var/last_battery_percent = 0 // Used for deciding if battery percentage has chandged
	var/last_world_time = "00:00"
	var/list/last_header_icons
	///Looping sound for when the computer is on
	var/datum/looping_sound/computer/soundloop
	///Whether or not this modular computer uses the looping sound
	var/looping_sound = TRUE

	var/base_active_power_usage = 50 // Power usage when the computer is open (screen is active) and can be interacted with. Remember hardware can use power too.
	var/base_idle_power_usage = 5 // Power usage when the computer is idle and screen is off (currently only applies to laptops)

	// Modular computers can run on various devices. Each DEVICE (Laptop, Console, Tablet,..)
	// must have it's own DMI file. Icon states must be called exactly the same in all files, but may look differently
	// If you create a program which is limited to Laptops and Consoles you don't have to add it's icon_state overlay for Tablets too, for example.

	var/icon_state_unpowered = null // Icon state when the computer is turned off.
	var/icon_state_powered = null // Icon state when the computer is turned on.
	var/icon_state_menu = "menu" // Icon state overlay when the computer is turned on, but no program is loaded that would override the screen.
	var/display_overlays = TRUE // If FALSE, don't draw overlays on this device at all
	/// If TRUE, draw active program's program_icon_state as screen overlay. PDAs disable this.
	var/show_program_icon = TRUE
	var/max_hardware_size = 0 // Maximal hardware w_class. Tablets/PDAs have 1, laptops 2, consoles 4.
	var/steel_sheet_cost = 5 // Amount of steel sheets refunded when disassembling an empty frame of this computer.

	/// List of "connection ports" in this computer and the components with which they are plugged
	var/list/all_components = list()
	/// Lazy List of extra hardware slots that can be used modularly.
	var/list/expansion_bays
	/// Number of total expansion bays this computer has available.
	var/max_bays = 0

	var/list/idle_threads // Idle programs on background. They still receive process calls but can't be interacted with.
	var/obj/physical = null // Object that represents our computer. It's used for Adjacent() and UI visibility checks.
	var/has_light = FALSE //If the computer has a flashlight/LED light/what-have-you installed
	var/comp_light_luminosity = 3 //The brightness of that light
	var/comp_light_color //The color of that light

	// === PDA/Direct storage support ===
	// These vars allow PDA-type devices to store files directly on the computer
	// without requiring hardware components (hard_drive, processor, etc.)

	/// Direct file storage for PDA-type devices. Tablets use hard_drive hardware instead.
	var/list/datum/computer_file/stored_files = list()
	/// Maximum file storage capacity (used by PDAs)
	var/max_capacity = 128
	/// Maximum number of idle background programs
	var/max_idle_programs = 2
	/// Programs to install on Initialize (subtype-specific)
	var/list/datum/computer_file/starting_programs = list()
	/// Default programs installed on all devices of this type
	var/static/list/datum/computer_file/default_programs = list(
		/datum/computer_file/program/computerconfig,
		/datum/computer_file/program/ntnetdownload,
		/datum/computer_file/program/filemanager,
	)

	/// The icon file used for PDA overlays (id_overlay, light_overlay, etc.)
	var/overlays_icon
	/// Owner's displayed name (set when ID is inserted or by outfit code)
	var/saved_identification
	/// Owner's displayed job title
	var/saved_job
	/// The ID card stored directly in the computer (used by PDAs instead of card_slot hardware)
	var/obj/item/card/id/stored_id
	/// Inserted computer disk or cartridge (virus carts, etc.)
	var/obj/item/inserted_disk
	/// Inserted pAI card
	var/obj/item/paicard/inserted_pai
	/// Whether this device has extended signal range
	var/long_ranged = FALSE
	/// Allow people with chunky fingers to use?
	var/allow_chunky = FALSE

	/// Amount of paper stored in the device
	var/stored_paper = 10
	/// Remaining honk virus ticks
	var/honkvirus_amount = 0
	/// User's preferred PDA color (from preferences), passed to TGUI
	var/pda_color


/obj/item/modular_computer/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)
	if(!physical)
		physical = src
	comp_light_color = "#FFFFFF"
	idle_threads = list()
	if(looping_sound)
		soundloop = new(src, enabled)
	install_default_programs()
	update_appearance()

/obj/item/modular_computer/Destroy()
	kill_program(forced = TRUE)
	STOP_PROCESSING(SSobj, src)
	for(var/H in all_components)
		var/obj/item/computer_hardware/CH = all_components[H]
		if(CH.holder == src)
			CH.holder = null
			all_components.Remove(CH.device_type)
			qdel(CH)
	//Some components will actually try and interact with this, so let's do it later
	QDEL_NULL(soundloop)
	physical = null
	return ..()

/**
 * Plays a ping sound.
 *
 * Timers runtime if you try to make them call playsound. Yep.
 */
/obj/item/modular_computer/proc/play_ping()
	playsound(loc, 'sound/machines/ping.ogg', get_clamped_volume(), FALSE, -1)

/obj/item/modular_computer/AltClick(mob/user)
	..()
	if(issilicon(user))
		return

	if(user.canUseTopic(src, BE_CLOSE, check_resting = w_class <= WEIGHT_CLASS_SMALL))
		var/obj/item/computer_hardware/card_slot/card_slot2 = all_components[MC_CARD2]
		var/obj/item/computer_hardware/card_slot/card_slot = all_components[MC_CARD]
		return (card_slot2?.try_eject(user) || card_slot?.try_eject(user)) //Try the secondary one first.

// Gets IDs/access levels from card slot. Would be useful when/if PDAs would become modular PCs.
/obj/item/modular_computer/GetAccess()
	var/obj/item/computer_hardware/card_slot/card_slot = all_components[MC_CARD]
	if(card_slot)
		return card_slot.GetAccess()
	return ..()

/obj/item/modular_computer/GetID()
	var/obj/item/computer_hardware/card_slot/card_slot = all_components[MC_CARD]
	var/obj/item/computer_hardware/card_slot/card_slot2 = all_components[MC_CARD2]

	var/obj/item/card/id/first_id = card_slot?.GetID()
	var/obj/item/card/id/second_id = card_slot2?.GetID()

	// If we don't have both ID slots filled, pick the one that is filled.
	if(first_id)
		return first_id
	if(second_id)
		return second_id

	// Otherwise, we have no ID at all.
	return ..()

/obj/item/modular_computer/RemoveID()
	var/obj/item/computer_hardware/card_slot/card_slot2 = all_components[MC_CARD2]
	var/obj/item/computer_hardware/card_slot/card_slot = all_components[MC_CARD]

	var/removed_id = (card_slot2?.try_eject() || card_slot?.try_eject())
	if(removed_id)
		if(ishuman(loc))
			var/mob/living/carbon/human/human_wearer = loc
			if(human_wearer.wear_id == src)
				human_wearer.sec_hud_set_ID()
		update_slot_icon()
		return removed_id

	return ..()

/obj/item/modular_computer/InsertID(obj/item/inserting_item)
	var/obj/item/computer_hardware/card_slot/card_slot = all_components[MC_CARD]
	var/obj/item/computer_hardware/card_slot/card_slot2 = all_components[MC_CARD2]
	if(!(card_slot || card_slot2))
		return FALSE

	var/obj/item/card/inserting_id = inserting_item.RemoveID()
	if(!inserting_id)
		return FALSE

	if((card_slot?.try_insert(inserting_id)) || (card_slot2?.try_insert(inserting_id)))
		if(ishuman(loc))
			var/mob/living/carbon/human/human_wearer = loc
			if(human_wearer.wear_id == src)
				human_wearer.sec_hud_set_ID()
		update_slot_icon()
		return TRUE

	return FALSE

/obj/item/modular_computer/MouseDrop(obj/over_object, src_location, over_location)
	var/mob/M = usr
	if((!istype(over_object, /atom/movable/screen)) && usr.canUseTopic(src, BE_CLOSE, w_class <= WEIGHT_CLASS_SMALL))
		return attack_self(M)
	return ..()

/obj/item/modular_computer/attack_ai(mob/user)
	return attack_self(user)

/obj/item/modular_computer/attack_ghost(mob/dead/observer/user)
	. = ..()
	if(.)
		return
	if(!IsAdminGhost(user))
		if(istype(src, /obj/item/modular_computer/pda))
			var/obj/item/modular_computer/pda/pda = src
			if(pda.owner != user.real_name)
				return
		else
			return
	if(enabled)
		ui_interact(user)
	else if(IsAdminGhost(user))
		var/response = alert(user, "This computer is turned off. Would you like to turn it on?", "Admin Override", "Yes", "No")
		if(response == "Yes")
			turn_on(user)

/obj/item/modular_computer/emag_act(mob/user)
	if(!enabled)
		to_chat(user, span_warning("You'd need to turn the [src] on first."))
		return FALSE
	obj_flags |= EMAGGED //Mostly for consistancy purposes; the programs will do their own emag handling
	var/newemag = FALSE
	var/list/all_files = get_all_files()
	for(var/datum/computer_file/program/app in all_files)
		if(!istype(app))
			continue
		if(app.run_emag())
			newemag = TRUE
	if(newemag)
		to_chat(user, span_notice("You swipe \the [src]. A console window momentarily fills the screen, with white text rapidly scrolling past."))
		return TRUE
	to_chat(user, span_notice("You swipe \the [src]. A console window fills the screen, but it quickly closes itself after only a few lines are written to it."))
	log_admin("[key_name(usr)] emagged [src] at [AREACOORD(src)]")
	return FALSE

/obj/item/modular_computer/examine(mob/user)
	. = ..()
	if(obj_integrity <= integrity_failure * max_integrity)
		. += span_danger("It is heavily damaged!")
	else if(obj_integrity < max_integrity)
		. += span_warning("It is damaged.")

	. += get_modular_computer_parts_examine(user)

/obj/item/modular_computer/update_icon_state()
	if(enabled && icon_state_powered)
		icon_state = icon_state_powered
	else if(!enabled && icon_state_unpowered)
		icon_state = icon_state_unpowered
	return ..()

/obj/item/modular_computer/update_overlays()
	. = ..()
	if(!display_overlays)
		return

	if(enabled)
		var/screen_state = (show_program_icon && active_program?.program_icon_state) || icon_state_menu
		if(screen_state)
			var/mutable_appearance/screen_overlay = mutable_appearance(icon, screen_state)
			if(pda_color)
				screen_overlay.color = pda_color
			. += screen_overlay
	if(obj_integrity <= integrity_failure * max_integrity)
		. += "bsod"
		. += "broken"


// On-click handling. Turns on the computer if it's off and opens the GUI.
/obj/item/modular_computer/interact(mob/user)
	if(enabled)
		ui_interact(user)
	else
		turn_on(user)

/obj/item/modular_computer/proc/turn_on(mob/user, open_ui = TRUE)
	var/issynth = issilicon(user) // Robots and AIs get different activation messages.
	if(obj_integrity <= integrity_failure * max_integrity)
		if(issynth)
			to_chat(user, span_warning("You send an activation signal to \the [src], but it responds with an error code. It must be damaged."))
		else
			to_chat(user, span_warning("You press the power button, but the computer fails to boot up, displaying variety of errors before shutting down again."))
		return FALSE

	// If we have a recharger, enable it automatically. Lets computer without a battery work.
	var/obj/item/computer_hardware/recharger/recharger = all_components[MC_CHARGE]
	if(recharger)
		recharger.enabled = 1

	if((all_components[MC_CPU] || all_components[MC_HDD] || length(stored_files)) && use_power()) // use_power() checks if the PC is powered. PDAs with HDD/stored_files don't need a CPU.
		if(issynth)
			to_chat(user, span_notice("You send an activation signal to \the [src], turning it on."))
		else
			to_chat(user, span_notice("You press the power button and start up \the [src]."))
		if(looping_sound)
			soundloop.start()
		enabled = 1
		update_appearance()
		if(open_ui)
			ui_interact(user)
		return TRUE
	else // Unpowered
		if(issynth)
			to_chat(user, span_warning("You send an activation signal to \the [src] but it does not respond."))
		else
			to_chat(user, span_warning("You press the power button but \the [src] does not respond."))
		return FALSE

// Process currently calls handle_power(), may be expanded in future if more things are added.
/obj/item/modular_computer/process(delta_time)
	if(!enabled) // The computer is turned off
		last_power_usage = 0
		return

	if(obj_integrity <= integrity_failure * max_integrity)
		shutdown_computer()
		return

	if(active_program && active_program.requires_ntnet && !get_ntnet_status(active_program.requires_ntnet_feature))
		active_program.event_networkfailure(0) // Active program requires NTNet to run but we've just lost connection. Crash.

	for(var/I in idle_threads)
		var/datum/computer_file/program/P = I
		if(P.requires_ntnet && !get_ntnet_status(P.requires_ntnet_feature))
			P.event_networkfailure(1)

	if(active_program)
		if(active_program.program_state != PROGRAM_STATE_KILLED)
			active_program.process_tick(delta_time)
			active_program.ntnet_status = get_ntnet_status()
		else
			active_program = null

	for(var/I in idle_threads)
		var/datum/computer_file/program/P = I
		if(P.program_state != PROGRAM_STATE_KILLED)
			P.process_tick(delta_time)
			P.ntnet_status = get_ntnet_status()
		else
			idle_threads.Remove(P)

	handle_power(delta_time) // Handles all computer power interaction
	//check_update_ui_need()

/**
 * Displays notification text alongside a soundbeep when requested to by a program.
 *
 * After checking tha the requesting program is allowed to send an alert, creates
 * a visible message of the requested text alongside a soundbeep. This proc adds
 * text to indicate that the message is coming from this device and the program
 * on it, so the supplied text should be the exact message and ending punctuation.
 *
 * Arguments:
 * The program calling this proc.
 * The message that the program wishes to display.
 */

/obj/item/modular_computer/proc/alert_call(datum/computer_file/program/caller, alerttext, sound = 'sound/machines/twobeep_high.ogg')
	if(!caller || !caller.alert_able || caller.alert_silenced || !alerttext) //Yeah, we're checking alert_able. No, you don't get to make alerts that the user can't silence.
		return
	playsound(src, sound, 50, TRUE)
	visible_message(span_notice("The [src] displays a [caller.filedesc] notification: [alerttext]"))
	var/mob/living/holder = loc
	if(istype(holder))
		to_chat(holder, "[icon2html(src)] [span_notice("The [src] displays a [caller.filedesc] notification: [alerttext]")]")

// Function used by NanoUI's to obtain data for header. All relevant entries begin with "PC_"
/obj/item/modular_computer/proc/get_header_data()
	var/list/data = list()

	data["PC_device_theme"] = device_theme

	var/obj/item/computer_hardware/battery/battery_module = all_components[MC_CELL]
	var/obj/item/computer_hardware/recharger/recharger = all_components[MC_CHARGE]

	var/battery_percent = get_battery_percent()
	if(!isnull(battery_percent))
		data["PC_batterypercent"] = "[round(battery_percent)]%"
		data["PC_showbatteryicon"] = 1
		data["PC_batteryicon"] = "batt_100.gif" // Legacy, replaced by TGUI bars
	else if(battery_module)
		data["PC_batterypercent"] = "N/C"
		data["PC_showbatteryicon"] = 1
	else
		data["PC_batterypercent"] = "N/C"
		data["PC_showbatteryicon"] = 0

	if(recharger && recharger.enabled && recharger.check_functionality() && recharger.use_power(0))
		data["PC_apclinkicon"] = "charging.gif"

	switch(get_ntnet_status())
		if(0)
			data["PC_ntneticon"] = "sig_none.gif"
		if(1)
			data["PC_ntneticon"] = "sig_low.gif"
		if(2)
			data["PC_ntneticon"] = "sig_high.gif"
		if(3)
			data["PC_ntneticon"] = "sig_lan.gif"

	if(idle_threads.len)
		var/list/program_headers = list()
		for(var/I in idle_threads)
			var/datum/computer_file/program/P = I
			if(!P.ui_header)
				continue
			program_headers.Add(list(list(
				"icon" = P.ui_header
			)))

		data["PC_programheaders"] = program_headers

	data["PC_stationtime"] = STATION_TIME_TIMESTAMP("hh:mm:ss", world.time)
	data["PC_hasheader"] = 1
	data["PC_showexitprogram"] = active_program ? 1 : 0 // Hides "Exit Program" button on mainscreen
	return data

// Relays kill program request to currently active program. Use this to quit current program.
/obj/item/modular_computer/proc/kill_program(forced = FALSE)
	if(active_program)
		active_program.kill_program(forced)
		active_program = null
	if(QDELING(src))
		return
	var/mob/user = usr
	if(user && istype(user))
		ui_interact(user) // Re-open the UI on this computer. It should show the main screen now.
	update_appearance()

// Returns 0 for No Signal, 1 for Low Signal and 2 for Good Signal. 3 is for wired connection (always-on)
/obj/item/modular_computer/proc/get_ntnet_status(specific_action = 0)
	var/obj/item/computer_hardware/network_card/network_card = all_components[MC_NET]
	if(network_card)
		return network_card.get_signal(specific_action)
	else
		return FALSE

/obj/item/modular_computer/proc/add_log(text)
	if(!get_ntnet_status())
		return FALSE
	var/obj/item/computer_hardware/network_card/network_card = all_components[MC_NET]

	return SSnetworks.station_network.add_log(text, network_card)

/obj/item/modular_computer/proc/shutdown_computer(loud = 1)
	kill_program(forced = TRUE)
	for(var/datum/computer_file/program/P in idle_threads)
		P.kill_program(forced = TRUE)
		idle_threads.Remove(P)
	if(looping_sound)
		soundloop.stop()
	if(loud)
		physical.visible_message(span_notice("\The [src] shuts down."))
	enabled = 0
	update_appearance()

/**
 * Toggles the computer's flashlight, if it has one.
 *
 * Called from ui_act(), does as the name implies.
 * It is seperated from ui_act() to be overwritten as needed.
*/
/obj/item/modular_computer/proc/toggle_flashlight()
	if(HAS_TRAIT(src, TRAIT_MOD_DISRUPTED))
		return FALSE
	if(!has_light)
		return FALSE
	set_light_range_power_color(comp_light_luminosity, 1, comp_light_color)
	set_light_on(!light_on)
	return TRUE

/**
 * Sets the computer's light color, if it has a light.
 *
 * Called from ui_act(), this proc takes a color string and applies it.
 * It is seperated from ui_act() to be overwritten as needed.
 * Arguments:
 ** color is the string that holds the color value that we should use. Proc auto-fails if this is null.
*/
/obj/item/modular_computer/proc/set_flashlight_color(color)
	if(!has_light || !color)
		return FALSE
	comp_light_color = color
	set_light_color(color)
	update_light()
	return TRUE

/obj/item/modular_computer/screwdriver_act(mob/user, obj/item/tool)
	if(user.a_intent == INTENT_HARM)
		return
	. = TRUE
	if(!all_components.len)
		to_chat(user, span_warning("This device doesn't have any components installed."))
		return
	var/list/components_to_remove = list()
	if(user.a_intent == INTENT_HELP)
		var/list/component_names = list()
		for(var/h in all_components)
			var/obj/item/computer_hardware/H = all_components[h]
			component_names.Add(H.name)
		var/choice = input(user, "Which component do you want to uninstall?", "Computer maintenance", null) as null|anything in sort_list(component_names)
		if(!choice || !Adjacent(user))
			return
		var/obj/item/computer_hardware/H = find_hardware_by_name(choice)
		if(!H)
			return
		components_to_remove += H
	else
		for(var/h in all_components)
			components_to_remove += all_components[h]

	if(components_to_remove.len > 1 && !tool.use_tool(physical, user, 1.5 SECONDS, volume = 50))
		return
	for(var/obj/item/computer_hardware/H in components_to_remove)
		uninstall_component(H, user)

/obj/item/modular_computer/attackby(obj/item/W as obj, mob/user as mob)
	// Check for ID first
	if(istype(W, /obj/item/card/id) && InsertID(W))
		return

	// Бумага сначала предлагается сканеру документов: иначе принтер принял бы её
	// в переработку раньше, чем программа успела прочитать бланк. Если сканер
	// занят, вторую бумагу тоже не отдаём принтеру - иначе документ молча исчезнет.
	if(istype(W, /obj/item/paper))
		var/obj/item/computer_hardware/paper_scanner/scanner = all_components[MC_PAPER_SCAN]
		if(scanner)
			scanner.try_insert(W, user)
			return

	// Insert items into the components
	for(var/h in all_components)
		var/obj/item/computer_hardware/H = all_components[h]
		if(H.try_insert(W, user))
			return

	// Insert new hardware
	if(istype(W, /obj/item/computer_hardware))
		if(install_component(W, user))
			return

	if(W.tool_behaviour == TOOL_WRENCH)
		if(all_components.len)
			to_chat(user, span_warning("Remove all components from \the [src] before disassembling it."))
			return
		new /obj/item/stack/sheet/metal( get_turf(src.loc), steel_sheet_cost )
		physical.visible_message(span_notice("\The [src] is disassembled by [user]."))
		relay_qdel()
		qdel(src)
		return

	if(W.tool_behaviour == TOOL_WELDER)
		if(obj_integrity == max_integrity)
			to_chat(user, span_warning("\The [src] does not require repairs."))
			return

		if(!W.tool_start_check(user, amount=1))
			return

		to_chat(user, span_notice("Вы начинаете чинить [src]..."))
		if(W.use_tool(src, user, 20, volume=50, amount=1))
			obj_integrity = max_integrity
			to_chat(user, span_notice("Вы починили [src]."))
		return

	var/obj/item/computer_hardware/card_slot/card_slot = all_components[MC_CARD]
	// Check to see if we have an ID inside, and a valid input for money
	if(card_slot?.GetID() && iscash(W))
		var/obj/item/card/id/id = card_slot.GetID()
		id.attackby(W, user) // If we do, try and put that attacking object in
		return
	..()

// =====================
// Direct storage procs (used by PDA-type devices that don't use hard_drive hardware)
// =====================

/// Stores a file directly on the computer (bypasses hard_drive). Used by PDAs.
/obj/item/modular_computer/proc/store_file(datum/computer_file/file_storing)
	if(!file_storing)
		return FALSE
	stored_files += file_storing
	if(istype(file_storing, /datum/computer_file/program))
		var/datum/computer_file/program/prog = file_storing
		prog.computer = src
		prog.on_install()
	SEND_SIGNAL(src, COMSIG_MODULAR_COMPUTER_FILE_STORE, file_storing)
	SEND_SIGNAL(file_storing, COMSIG_COMPUTER_FILE_STORE, src)
	return TRUE

/// Removes a file from direct storage.
/obj/item/modular_computer/proc/remove_file(datum/computer_file/file_removing)
	if(!file_removing)
		return FALSE
	stored_files -= file_removing
	SEND_SIGNAL(src, COMSIG_MODULAR_COMPUTER_FILE_DELETE, file_removing)
	SEND_SIGNAL(file_removing, COMSIG_COMPUTER_FILE_DELETE)
	return TRUE

/// Installs default programs. Override in subtypes (e.g. PDA) for custom behavior.
/obj/item/modular_computer/proc/install_default_programs()
	return

/// Returns the list of all program files on this computer (checks hard_drive first, then direct storage).
/obj/item/modular_computer/proc/get_all_files()
	var/obj/item/computer_hardware/hard_drive/hard_drive = all_components[MC_HDD]
	if(hard_drive)
		return hard_drive.stored_files
	if(length(stored_files))
		return stored_files
	return list()

/// Finds a file by name across all storage.
/obj/item/modular_computer/proc/find_file_by_name(filename)
	for(var/datum/computer_file/file in get_all_files())
		if(file.filename == filename)
			return file
	return null

/// Finds a file by UID across all storage.
/obj/item/modular_computer/proc/find_file_by_uid(uid)
	for(var/datum/computer_file/file in get_all_files())
		if(file.uid == uid)
			return file
	return null

/// Plays a ringtone sound and shows balloon alerts.
/obj/item/modular_computer/proc/ring(ringtone, list/balloon_alertees)
	if(!ringtone)
		return
	var/sound_file = GLOB.pda_ringtones[ringtone] || 'sound/machines/twobeep_high.ogg'
	playsound(src, sound_file, 50, TRUE)
	for(var/mob/target as anything in balloon_alertees)
		if(target)
			target.balloon_alert(target, "[ringtone]")
	for(var/mob/target as anything in balloon_alertees)
		if(target)
			var/turf/turf_loc = get_turf(target)
			if(turf_loc)
				for(var/mob/nearby in hearers(4, turf_loc))
					if(nearby.client)
						to_chat(nearby, span_notice("[icon2html(src, nearby)] *[ringtone]*"))



/// Plays a sound to indicate a message was sent.
/obj/item/modular_computer/proc/send_sound()
	playsound(src, 'sound/machines/twobeep_high.ogg', 50, TRUE)

/// Sets identification and job on this device (used when ID is scanned).
/obj/item/modular_computer/proc/update_id_imprint(new_name, new_job)
	saved_identification = new_name
	saved_job = new_job
	if(new_name || new_job)
		SEND_SIGNAL(src, COMSIG_MODULAR_PDA_IMPRINT_UPDATED, new_name, new_job)
	else
		SEND_SIGNAL(src, COMSIG_MODULAR_PDA_IMPRINT_RESET)

/// Returns battery charge percentage (0-100), or null if no battery.
/obj/item/modular_computer/proc/get_battery_percent()
	var/obj/item/computer_hardware/battery/battery_module = all_components[MC_CELL]
	if(battery_module?.battery)
		return battery_module.battery.percent()
	return null

// Used by processor to relay qdel() to machinery type.
/obj/item/modular_computer/proc/relay_qdel()
	return

// Perform adjacency checks on our physical counterpart, if any.
/obj/item/modular_computer/Adjacent(atom/neighbor)
	if(physical && physical != src)
		return physical.Adjacent(neighbor)
	return ..()
