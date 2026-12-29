#define CALL_BOT_COOLDOWN 900

//Not sure why this is necessary...
/proc/AutoUpdateAI(obj/subject)
	var/is_in_use = 0
	if (subject!=null)
		for(var/A in GLOB.ai_list)
			var/mob/living/silicon/ai/M = A
			if ((M.client && M.machine == subject))
				is_in_use = 1
				subject.attack_ai(M)
	return is_in_use


/mob/living/silicon/ai
	name = "AI"
	icon = 'icons/mob/AI.dmi'
	icon_state = "ai"
	move_resist = MOVE_FORCE_OVERPOWERING
	density = TRUE
	mobility_flags = ALL
	status_flags = CANSTUN|CANPUSH
	a_intent = INTENT_HARM //so we always get pushed instead of trying to swap
	sight = SEE_TURFS | SEE_MOBS | SEE_OBJS
	see_in_dark = 8
	deathsound = 'sound/voice/scream/android_scream.ogg'
	hud_type = /datum/hud/ai
	med_hud = DATA_HUD_MEDICAL_BASIC
	sec_hud = DATA_HUD_SECURITY_BASIC
	d_hud = DATA_HUD_DIAGNOSTIC_ADVANCED
	mob_size = MOB_SIZE_LARGE
	has_field_of_vision = FALSE //Vision through cameras.
	var/battery = 200 //emergency power if the AI's APC is off
	var/list/network = list("ss13")
	var/obj/machinery/camera/current
	var/list/connected_robots = list()
	var/list/linked_humans = list() // (ADD) Pe4enika: Список подключенных через нейролинк
	var/aiRestorePowerRoutine = 0
	var/requires_power = POWER_REQ_ALL
	var/can_be_carded = TRUE
	var/icon/holo_icon //Female is assigned when AI is created.
	var/obj/controlled_equipment //A piece of equipment, to determine whether to relaymove or use the AI eye.
	var/radio_enabled = TRUE //Determins if a carded AI can speak with its built in radio or not.
	radiomod = ";" //AIs will, by default, state their laws on the internal radio.
	var/obj/item/modular_computer/pda/silicon/aiPDA
	var/obj/item/multitool/aiMulti
	var/datum/weakref/bot_ref
	var/tracking = FALSE //this is 1 if the AI is currently tracking somebody, but the track has not yet been completed.
	var/datum/effect_system/spark_spread/spark_system //So they can initialize sparks whenever/N
	var/obj/machinery/status_display/controlled_display

	//MALFUNCTION
	var/datum/module_picker/malf_picker
	var/list/datum/AI_Module/current_modules = list()
	var/can_dominate_mechs = FALSE
	var/shunted = FALSE	//1 if the AI is currently shunted. Used to differentiate between shunted and ghosted/braindead

	var/control_disabled = FALSE	// Set to 1 to stop AI from interacting via Click()
	var/malfhacking = FALSE		// More or less a copy of the above var, so that malf AIs can hack and still get new cyborgs -- NeoFite
	var/malf_cooldown = 0		//Cooldown var for malf modules, stores a worldtime + cooldown

	var/obj/machinery/power/apc/malfhack
	var/explosive = FALSE		//does the AI explode when it dies?
	/// BLUEMOON ADD: переключаемый стелс АПЦ (APC Camouflage) + его энергия 0-3000
	var/apc_stealth_on = FALSE
	var/apc_stealth_energy = 3000

	var/mob/living/silicon/ai/parent
	var/camera_light_on = FALSE
	var/list/obj/machinery/camera/lit_cameras = list()

	var/datum/trackable/track = new

	var/obj/item/paper/last_paper_seen = null
	var/can_shunt = TRUE
	var/last_announcement = "" 		// For AI VOX, if enabled
	var/turf/waypoint //Holds the turf of the currently selected waypoint.
	var/waypoint_mode = FALSE		//Waypoint mode is for selecting a turf via clicking.
	var/call_bot_cooldown = 0		//time of next call bot command
	var/apc_override = FALSE		//hack for letting the AI use its APC even when visionless
	var/nuking = FALSE
	var/obj/machinery/doomsday_device/doomsday_device

	var/mob/camera/aiEye/eyeobj
	var/sprint = 10
	var/cooldown = 0
	var/acceleration = 1

	var/atom/movable/linked_core // Physical data core or a legacy terminal used to return from an exosuit.
	var/mob/living/silicon/robot/deployed_shell = null //For shell control
	var/datum/action/innate/deploy_shell/deploy_action = new
	var/datum/action/innate/deploy_last_shell/redeploy_action = new
	var/datum/action/innate/custom_holoform/custom_holoform = new
	var/chnotify = 0

	var/obj/screen/fullscreen/boot_overlay // (ADD) Pe4henika bluemoon - BOOT LOADING
	var/boot_initialized = FALSE

	var/multicam_on = FALSE
	var/atom/movable/screen/movable/pic_in_pic/ai/master_multicam
	var/list/multicam_screens = list()
	var/list/all_eyes = list()
	var/max_multicams = 6
	var/display_icon_override
	var/emote_display = "Neutral" //text string of the current emote we set for the status displays, to prevent logins resetting it.

	var/datum/robot_control/robot_control
	/// Station alert datum for showing alerts UI
	var/datum/station_alert/alert_control
	/// Announcement UI
	var/datum/ai_announcement/ai_announcement
	/// Lists possible spoken words for announcements
	var/datum/announcement_help/announcement_help
	/// Saved AI eye locations for quick camera recall.
	var/list/turf/saved_camera_positions = list()
	/// Задержка VOX учебного ИИ: общая задержка станции ему не нужна и от него не ставится.
	var/training_vox_at = 0
	///remember AI's last location
	var/atom/lastloc
	interaction_range = INFINITY
	///whether its cover is opened, so you can wirecut it for deconstruction
	var/opened = FALSE
	///whether AI is anchored or not, used for checks
	var/is_anchored = TRUE

	var/hologram_color = rgb(125, 180, 225) // BLUEMOON ADD (Pe4henika)

/mob/living/silicon/ai/Initialize(mapload, datum/ai_laws/L, mob/target_ai, datum/callback/validate, obj/item/mmi/device)
	. = ..()
	if(!target_ai) //If there is no player/brain inside.
		new/obj/structure/ai_core/deactivated(loc) //New empty terminal.
		return INITIALIZE_HINT_QDEL //Delete AI.

	ADD_TRAIT(src, TRAIT_NO_TELEPORT, INNATE_TRAIT)
	var/datum/mind/person = target_ai.mind
	if(person && target_ai != src)
		// Login и обработчики ролей могут обращаться к законам до завершения передачи.
		make_laws()
	var/accepted = TRUE
	if(device)
		accepted = device.brainmob == target_ai && device.dock_in_silicon(src, TRUE, validate)
	else if(person && target_ai != src)
		accepted = person.try_transfer_from(target_ai, src, validate = validate)
	if(QDELETED(src))
		return INITIALIZE_HINT_QDEL
	if(!accepted)
		// Законы до подтверждения остаются у исходного устройства.
		if(!mind && !key && !client)
			return INITIALIZE_HINT_QDEL
		L = null
		person = null
	// Копия в АПЦ остаётся связана с исходным ядром. Ей не нужен второй физический носитель.
	if(!device && (target_ai == src || !isAI(target_ai)))
		var/obj/item/mmi/stock = new /obj/item/mmi/posibrain(src, TRUE)
		if(!stock.dock_in_silicon(src) && !QDELETED(stock) && stock.loc == src && !stock.is_occupied())
			qdel(stock)
	if(!QDELETED(L) && istype(L, /datum/ai_laws))
		if(laws && laws != L)
			qdel(laws)
		laws = L.owner && L.owner != src ? L.copy_program() : L
		laws.associate(src)
	else if(!laws)
		make_laws()

	if(person && mind == person)
		if(mind.special_role)
			mind.store_memory("As an AI, you must obey your silicon laws above all else. Your objectives will consider you to be dead.")
			to_chat(src, "<span class='userdanger'>You have been installed as an AI! </span>")
			to_chat(src, "<span class='danger'>You must obey your silicon laws above all else. Your objectives will consider you to be dead.</span>")
		if(!mind.has_ever_been_ai)
			mind.has_ever_been_ai = TRUE

	to_chat(src, "<B>You are playing the station's AI. The AI cannot move, but can interact with many objects while viewing them (through cameras).</B>")
	to_chat(src, "<B>To look at other parts of the station, click on yourself to get a camera menu.</B>")
	if(length(SSmapping.get_connected_levels(get_turf(src))) > 1)
		to_chat(src, "<B>Станция многоэтажная: этаж камеры меняют красные стрелки в правом нижнем углу экрана или команды Move Upwards и Move Down.</B>")
	to_chat(src, "<B>While observing through a camera, you can use most (networked) devices which you can see, such as computers, APCs, intercoms, doors, etc.</B>")
	to_chat(src, "To use something, simply click on it.")
	to_chat(src, "Use say :b to speak to your cyborgs through binary.")
	to_chat(src, "For department channels, use the following say commands:")
	to_chat(src, ":o - AI Private, :c - Command, :s - Security, :e - Engineering, :u - Supply, :v - Service, :m - Medical, :n - Science.")
	show_laws()
	to_chat(src, "<b>These laws may be changed by other players, or by you being the traitor.</b>")

	job = "AI"

	create_eye()
	apply_pref_name("ai")

	set_core_display_icon()

	holo_icon = getHologramIcon(icon('icons/mob/AI.dmi',"female"))

	spark_system = new /datum/effect_system/spark_spread()
	spark_system.set_up(5, 0, src)
	spark_system.attach(src)

	add_verb(src, /mob/living/silicon/ai/proc/show_laws_verb)

	aiPDA = new/obj/item/modular_computer/pda/silicon(src)
	aiPDA.imprint_id(name, "AI")

	aiMulti = new(src)
	radio = new /obj/item/radio/headset/silicon/ai(src)
	aicamera = new/obj/item/camera/siliconcam/ai_camera(src)

	deploy_action.Grant(src)
	custom_holoform.Grant(src)

	if(isturf(loc))
		add_verb(src, list(/mob/living/silicon/ai/proc/ai_network_change, \
		/mob/living/silicon/ai/proc/ai_statuschange, /mob/living/silicon/ai/proc/ai_hologram_change, \
		/mob/living/silicon/ai/proc/botcall, /mob/living/silicon/ai/proc/control_integrated_radio, \
		/mob/living/silicon/ai/proc/set_automatic_say_channel, /mob/living/silicon/ai/proc/change_hologram_color, \
		/mob/living/silicon/ai/proc/change_voice_type )) // BLUEMOON EDIT

	GLOB.ai_list += src
	if(!istype(get_area(src), /area/ai_debug_lab))
		GLOB.shuttle_caller_list += src

	builtInCamera = new (src)
	builtInCamera.network = list("ss13")

	var/turf/home = get_turf(src)
	alert_control = new(src, list(ALARM_ATMOS, ALARM_FIRE, ALARM_POWER, ALARM_CAMERA, ALARM_BURGLAR, ALARM_MOTION), SSmapping.get_connected_levels(home?.z).Copy(), camera_view = TRUE)
	RegisterSignal(alert_control.listener, COMSIG_ALARM_TRIGGERED, PROC_REF(alarm_triggered))
	RegisterSignal(alert_control.listener, COMSIG_ALARM_CLEARED, PROC_REF(alarm_cleared))
	src.overlay_fullscreen("boot_blind", /atom/movable/screen/fullscreen/scaled/blind)
	addtimer(CALLBACK(src, PROC_REF(initialize_decentralized_ai)), 0)

/mob/living/silicon/ai/Destroy()
	var/registered = (src in GLOB.ai_list)
	destroy_decentralized_ai()
	GLOB.ai_list -= src
	GLOB.shuttle_caller_list -= src
	//боты держат ссылку на вызвавший их ИИ до прибытия к вейпоинту - при
	//удалении ИИ отвязываемся, иначе calling_ai вечно пиннит удалённого моба
	for(var/mob/living/simple_animal/bot/called_bot as anything in GLOB.bots_list)
		if(called_bot.calling_ai == src)
			called_bot.calling_ai = null
	if(registered && !training_origin && !istype(get_area(src), /area/ai_debug_lab))
		SSshuttle.autoEvac()
	stop_controlling_display()
	QDEL_NULL(eyeobj) // No AI, no Eye
	QDEL_NULL(spark_system)
	QDEL_NULL(deploy_action)
	QDEL_NULL(redeploy_action)
	QDEL_NULL(custom_holoform)
	QDEL_NULL(master_multicam)
	if(deployed_shell?.mainframe == src)
		deployed_shell.end_shell_control(src)
	deployed_shell = null
	parent = null
	QDEL_NULL(spark_system)
	QDEL_NULL(malf_picker)
	QDEL_NULL(doomsday_device)
	QDEL_NULL(robot_control)
	QDEL_NULL(alert_control)
	QDEL_NULL(ai_announcement)
	QDEL_NULL(announcement_help)
	QDEL_NULL(aiMulti)
	QDEL_NULL(aiPDA)
	malfhack = null
	current = null
	bot_ref = null
	controlled_equipment = null
	linked_core = null
	apc_override = null
	for(var/mob/living/silicon/robot/linked_robot as anything in connected_robots)
		if(QDELETED(linked_robot))
			continue
		linked_robot.set_connected_ai(null)
	connected_robots.Cut()
	// Взломанные малфом APC держат ИИ через malfai/occupier до собственного
	// Destroy - то есть обычно до конца раунда
	for(var/obj/machinery/power/apc/apc as anything in GLOB.apcs_list)
		if(apc.malfai == src)
			apc.malfai = null
		if(apc.occupier == src)
			apc.occupier = null
	return ..()

/mob/living/silicon/ai/IgniteMob()
	fire_stacks = 0
	. = ..()

// MARK: Core Display Icon
// (C)Pe4henika | Встроена возможность выбора донатных/приватных дисплейчиков
/mob/living/silicon/ai/proc/set_core_display_icon(input, client/C)
	set waitfor = FALSE
	core_offline_state = null
	if(core_portrait)
		cut_overlay(core_portrait)
		core_portrait = null
	if(client && !C)
		C = client
	if(!input && !C?.prefs?.preferred_ai_core_display)
		icon_state = initial(icon_state)
		icon = initial(icon)
	else
		var/preferred_icon = input ? input : C.prefs.preferred_ai_core_display

		var/donor_found = FALSE
		if(C)
			for(var/datum/ai_donator_screen/donor_screen in GLOB.ai_donator_screens)
				if(donor_screen.name == preferred_icon && donor_screen.is_allowed_for(C.key))
					icon = donor_screen.icon
					core_offline_state = donor_screen.offline_state
					icon_state = (src.stat == DEAD) ? donor_screen.icon_state_dead : donor_screen.icon_state
					donor_found = TRUE
					break

		if(!donor_found)
			icon = initial(icon)
			icon_state = resolve_ai_icon(preferred_icon, C = C, dead = (src.stat == DEAD))
	refresh_core_screen()

/mob/living/silicon/ai/verb/pick_icon()
	set category = "AI Commands"
	set name = "Set AI Core Display"
	if(incapacitated())
		return

	var/list/iconstates = GLOB.ai_core_display_screens.Copy()

	var/client/C = client
	if(C)
		for(var/datum/ai_donator_screen/donor_screen in GLOB.ai_donator_screens)
			if(donor_screen.is_allowed_for(C.key))
				iconstates += donor_screen.name

	var/list/icon_images = list()
	for(var/option in iconstates)
		if(option == "Random")
			icon_images[option] = image(icon = initial(icon), icon_state = "ai-random")
			continue

		var/donor_icon = null
		var/donor_icon_state = null
		if(C)
			for(var/datum/ai_donator_screen/donor_screen in GLOB.ai_donator_screens)
				if(donor_screen.name == option && donor_screen.is_allowed_for(C.key))
					donor_icon = donor_screen.icon
					donor_icon_state = donor_screen.icon_state
					break

		if(donor_icon)
			var/image/preview = image(icon = donor_icon, icon_state = donor_icon_state)
			var/icon/first_frame = icon(donor_icon, donor_icon_state, SOUTH, 1)
			var/preview_size = max(first_frame.Width(), first_frame.Height())
			if(preview_size > world.icon_size)
				preview.transform = matrix().Scale(world.icon_size / preview_size)
				preview.pixel_y = (world.icon_size - first_frame.Height()) / 2
			icon_images[option] = preview
		else
			icon_images[option] = image(icon = initial(icon), icon_state = resolve_ai_icon(option, radial_preview = TRUE))

	view_core()
	var/atom/anchor = istype(loc, /obj/machinery/ai/data_core) ? loc : src
	var/ai_core_icon = show_radial_menu(src, anchor, icon_images, radius = 42)

	if(!ai_core_icon || incapacitated() || !client || client != C || (anchor != src && loc != anchor))
		return

	display_icon_override = ai_core_icon
	set_core_display_icon(ai_core_icon)
// --

// (ADD) Pe4henika Bluemonn -- start
// MARK: Status Tab
/mob/living/silicon/ai/get_status_tab_items()
    . = ..()
    if(stat != CONSCIOUS)
        . += "Systems nonfunctional"
        return

    . += "System integrity: [(health + 100) * 0.5]%"
    if(isturf(loc))
        . += "Backup Power: [battery * 0.5]%"

    if(malf_picker)
        . += "APC Camouflage: [apc_stealth_on ? "ON" : "OFF"] | Charge: [apc_stealth_energy]/3000 kW"

    // КИБОРГИ
    . += "Connected cyborgs: [length(connected_robots)]"
    for(var/mob/living/silicon/robot/R in connected_robots)
        var/r_status = (R.stat == CONSCIOUS && R.client) ? "NOMINAL" : "OFFLINE"
        . += "[R.name] | Integrity: [R.health]% | Loc: [get_area_name(R, TRUE)] | Status: [r_status]"

    // НЕЙРОЛИНКИ
    . += "Active Neurolinks: [length(linked_humans)]"
    for(var/h in linked_humans)
        var/mob/living/carbon/H = h
        if(!H)
            linked_humans -= h
            continue

        var/p_status = "CONNECTED"
        if(H.stat == DEAD)
            p_status = "SIGNAL LOST (DEAD)"
        else if(H.stat == UNCONSCIOUS)
            p_status = "UNCONSCIOUS"

        var/p_job = (H.mind && H.mind.assigned_role) ? H.mind.assigned_role : "Unknown"

        . += "\[LINK\] [H.name] ([p_job]) | Health: [H.health]% | Loc: [get_area_name(H, TRUE)] | Status: [p_status]"

    . += "AI shell beacons detected: [LAZYLEN(GLOB.available_ai_shells)]"
// (ADD) Pe4henika bluemoon -- end

/mob/living/silicon/ai/proc/ai_call_shuttle()
	if(control_disabled)
		to_chat(usr, "<span class='warning'>Wireless control is disabled!</span>")
		return

	var/reason = tgui_input_text(src, "Опишите причину чрезвычайной ситуации (не менее [CALL_SHUTTLE_REASON_LENGTH] символов).", "Подтверждение вызова шаттла", trim_input = FALSE)

	if(incapacitated())
		return

	if(trim(reason))
		SSshuttle.requestEvac(src, reason)

	// hack to display shuttle timer
	if(!EMERGENCY_IDLE_OR_RECALLED)
		var/obj/machinery/computer/communications/C = locate() in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/communications)
		if(C)
			C.post_status("shuttle")

/mob/living/silicon/ai/can_interact_with(atom/A)
	. = ..()
	var/turf/ai = get_turf(src)
	var/turf/target = get_turf(A)

	if(!target)
		return

	if ((ai.z != target.z) && !is_station_level(ai.z))
		return FALSE

	if (istype(loc, /obj/item/aicard))
		var/turf/T0 = get_turf(src)
		var/turf/T1 = get_turf(A)
		if (!T0 || ! T1)
			return FALSE
		return ISINRANGE(T1.x, T0.x - interaction_range, T0.x + interaction_range) && ISINRANGE(T1.y, T0.y - interaction_range, T0.y + interaction_range)
	else
		return GLOB.cameranet.checkTurfVis(get_turf(A))

/mob/living/silicon/ai/cancel_camera()
	view_core()

/mob/living/silicon/ai/verb/toggle_anchor()
	set category = "AI Commands"
	set name = "Toggle Floor Bolts"
	if(!isturf(loc)) // if their location isn't a turf
		return // stop
	if(incapacitated())
		if(battery < 50)
			to_chat(src, span_warning("Insufficient backup power!"))
			return
		battery = battery - 50
		to_chat(src, span_notice("You route power from your backup battery to move the bolts."))
	flip_anchored()
	to_chat(src, "<b>You are now [is_anchored ? "" : "un"]anchored.</b>")

/mob/living/silicon/ai/proc/flip_anchored()
	if(is_anchored)
		is_anchored = !is_anchored
		move_resist = MOVE_FORCE_NORMAL
		status_flags |= CANPUSH
		REMOVE_TRAIT(src, TRAIT_NO_TELEPORT, INNATE_TRAIT)
	else
		is_anchored = !is_anchored
		move_resist = MOVE_FORCE_OVERPOWERING
		status_flags &= ~CANPUSH
		ADD_TRAIT(src, TRAIT_NO_TELEPORT, INNATE_TRAIT)

// Один выход используется для разборки и снятия ИИ на карту. На карту уходит программа, ММИ остаётся в каркасе.
/mob/living/silicon/ai/proc/can_release_core(turf/output, datum/callback/validate)
	SHOULD_NOT_SLEEP(TRUE)
	return !QDELETED(src) && !deployed_shell && !QDELETED(output) && get_turf(src) == output && (!validate || validate.Invoke())

/mob/living/silicon/ai/proc/release_core(transfer_identity, datum/callback/validate)
	RETURN_TYPE(/obj/structure/ai_core/deactivated)
	var/turf/output = get_turf(src)
	if(mob_transforming || !can_release_core(output, validate))
		return
	var/obj/item/mmi/device = mmi
	if(QDELETED(device) || device.loc != src || device != mmi || !device.has_receiving_core())
		return
	if(transfer_identity)
		mob_transforming = TRUE
		var/moved = device.receive_from_silicon(src, CALLBACK(src, PROC_REF(can_release_core), output, validate))
		mob_transforming = FALSE
		if(!moved || QDELETED(src) || mind || key || client || mmi != device)
			return
	else if(device.brainmob?.mind || device.brainmob?.key || device.brainmob?.client)
		return
	var/obj/structure/ai_core/deactivated/frame = new(output, device)
	if(QDELETED(frame) || QDELETED(device) || QDELETED(frame.circuit) || frame.core_mmi != device || device.loc != frame)
		if(!QDELETED(frame) && !frame.core_mmi)
			qdel(frame)
		return
	frame.circuit.battery = battery
	return frame

/mob/living/silicon/ai/proc/ai_mob_to_structure(datum/callback/validate)
	RETURN_TYPE(/obj/structure/ai_core/deactivated)
	if((validate && !validate.Invoke()) || !disconnect_shell() || QDELETED(src))
		return
	var/obj/structure/ai_core/deactivated/frame = release_core(TRUE, validate)
	if(QDELETED(frame) || QDELETED(src) || mind || key || client || mmi)
		return
	ShutOffDoomsdayDevice()
	if(hack_software)
		new /obj/item/malf_upgrade(get_turf(frame))
	qdel(src)
	return frame

// AIs are immobile
/mob/living/silicon/ai/update_mobility()
	mobility_flags = ALL
	return ALL

/mob/living/silicon/ai/proc/ai_cancel_call()
	set category = "Malfunction"
	if(control_disabled)
		to_chat(src, "<span class='warning'>Wireless control is disabled!</span>")
		return
	SSshuttle.cancelEvac(src)

/mob/living/silicon/ai/restrained(ignore_grab)
	. = 0

/mob/living/silicon/ai/Topic(href, href_list)
	if(usr != src || incapacitated())
		return
	..()
	if (href_list["mach_close"])
		var/t1 = "window=[href_list["mach_close"]]"
		unset_machine()
		src << browse(null, t1)
	if (href_list["switchcamera"])
		switchCamera(locate(href_list["switchcamera"]) in GLOB.cameranet.cameras)
	if (href_list["showalerts"])
		alert_control.ui_interact(src)
#ifdef AI_VOX
	if(href_list["say_word"])
		play_vox_word(href_list["say_word"], null, src)
		return
#endif
	if(href_list["show_paper"])
		if(last_paper_seen)
			//src << browse(last_paper_seen, "window=show_paper")
			last_paper_seen.ui_interact(src)
	//Carn: holopad requests
	if(href_list["jumptoholopad"])
		var/obj/machinery/holopad/H = locate(href_list["jumptoholopad"])
		if(istype(H))
			H.attack_ai(src) //may as well recycle
		else
			to_chat(src, "<span class='notice'>Unable to locate the holopad.</span>")
	if(href_list["track"])
		var/string = href_list["track"]
		trackable_mobs()
		var/list/trackeable = list()
		trackeable += track.humans + track.others
		var/list/target = list()
		for(var/I in trackeable)
			var/mob/M = trackeable[I]
			if(M.name == string)
				target += M
		if(name == string)
			target += src
		if(target.len)
			ai_actual_track(pick(target))
		else
			to_chat(src, "Target is not on or near any active cameras on the station.")
		return

	if (href_list["ai_take_control"]) //Mech domination
		var/obj/vehicle/sealed/mecha/M = locate(href_list["ai_take_control"]) in GLOB.mechas_list
		if (!M)
			return

		var/mech_has_controlbeacon = FALSE
		for(var/obj/item/mecha_parts/mecha_tracking/ai_control/A in M.trackers)
			mech_has_controlbeacon = TRUE
			break
		if(!can_dominate_mechs && !mech_has_controlbeacon)
			message_admins("Warning: possible href exploit by [key_name(usr)] - attempted control of a mecha without can_dominate_mechs or a control beacon in the mech.")
			usr.log_message("possibly attempting href exploit - attempted control of a mecha without can_dominate_mechs or a control beacon in the mech.", LOG_ADMIN)
			return

		if(controlled_equipment)
			to_chat(src, span_warning("You are already loaded into an onboard computer!"))
			return
		if(!GLOB.cameranet.checkCameraVis(M))
			to_chat(src, span_warning("Exosuit is no longer near active cameras."))
			return
		if(!in_network_core())
			to_chat(src, span_warning("You aren't in your core!"))
			return
		if(M)
			M.transfer_ai(AI_MECH_HACK, src, usr) //Called on the mech itself.

/mob/living/silicon/ai/proc/switchCamera(obj/machinery/camera/C)
	if(QDELETED(C) || !antag_training_camera_visible(C, src))
		return FALSE

	if(!tracking)
		cameraFollow = null

	if(QDELETED(eyeobj))
		view_core()
		return
	// ok, we're alive, camera is good and in our network...
	eyeobj.setLoc(get_turf(C))
	return TRUE

/mob/living/silicon/ai/proc/botcall()
	set category = "AI Commands"
	set name = "Access Robot Control"
	set desc = "Беспроводное управление различными автоматическими роботами."

	if(!robot_control)
		robot_control = new(src)

	robot_control.ui_interact(src)

/mob/living/silicon/ai/proc/set_waypoint(atom/A)
	var/turf/turf_check = get_turf(A)
		//The target must be in view of a camera or near the core.
	if(turf_check in range(get_turf(src)))
		call_bot(turf_check)
	else if(GLOB.cameranet && GLOB.cameranet.checkTurfVis(turf_check))
		call_bot(turf_check)
	else
		to_chat(src, span_danger("Selected location is not visible."))

/mob/living/silicon/ai/proc/ensure_saved_camera_position_slots()
	LAZYINITLIST(saved_camera_positions)
	if(saved_camera_positions.len < 9)
		saved_camera_positions.len = 9

/mob/living/silicon/ai/proc/save_camera_position(slot)
	if(!isnum(slot) || slot < 1 || slot > 9)
		return FALSE
	ensure_saved_camera_position_slots()
	if(QDELETED(eyeobj) || !eyeobj)
		create_eye()
	if(QDELETED(eyeobj) || !eyeobj)
		return FALSE

	var/turf/current_turf = get_turf(eyeobj)
	if(!current_turf)
		to_chat(src, "<span class='warning'>Failed to save camera position.</span>")
		return FALSE

	saved_camera_positions[slot] = current_turf
	to_chat(src, "<span class='notice'>Saved camera position #[slot]: [get_area_name(current_turf, TRUE)].</span>")
	return TRUE

/mob/living/silicon/ai/proc/restore_camera_position(slot)
	if(!isnum(slot) || slot < 1 || slot > 9)
		return FALSE
	ensure_saved_camera_position_slots()
	if(QDELETED(eyeobj) || !eyeobj)
		create_eye()
	if(QDELETED(eyeobj) || !eyeobj)
		return FALSE

	var/turf/saved_turf = saved_camera_positions[slot]
	if(!saved_turf)
		to_chat(src, "<span class='warning'>No camera position has been saved in slot #[slot] yet.</span>")
		return FALSE

	eyeobj.setLoc(saved_turf, TRUE)
	return TRUE

/mob/living/silicon/ai/proc/call_bot(turf/waypoint)
	var/mob/living/simple_animal/bot/bot = bot_ref.resolve()
	if(!bot)
		return

	if(bot.calling_ai && bot.calling_ai != src) //Prevents an override if another AI is controlling this bot.
		to_chat(src, span_danger("Interface error. Unit is already in use."))
		return
	to_chat(src, span_notice("Sending command to bot..."))
	call_bot_cooldown = world.time + CALL_BOT_COOLDOWN
	bot.call_bot(src, waypoint)
	call_bot_cooldown = 0

/mob/living/silicon/ai/proc/alarm_triggered(datum/source, alarm_type, area/source_area)
	SIGNAL_HANDLER
	var/list/cameras = source_area.cameras
	var/home_name = source_area.name

	if (length(cameras))
		var/obj/machinery/camera/cam = cameras[1]
		if (cam.can_use())
			queueAlarm("--- [alarm_type] alarm detected in [home_name]! (<A HREF=?src=[REF(src)];switchcamera=[REF(cam)]>[cam.c_tag]</A>)", alarm_type)
		else
			var/first_run = FALSE
			var/dat2 = ""
			for (var/obj/machinery/camera/camera as anything in cameras)
				dat2 += "[(!first_run) ? "" : " | "]<A HREF=?src=[REF(src)];switchcamera=[REF(camera)]>[camera.c_tag]</A>"
				first_run = TRUE
			queueAlarm("--- [alarm_type] alarm detected in [home_name]! ([dat2])", alarm_type)
	else
		queueAlarm("--- [alarm_type] alarm detected in [home_name]! (No Camera)", alarm_type)
	return TRUE

/mob/living/silicon/ai/proc/alarm_cleared(datum/source, alarm_type, area/source_area)
	SIGNAL_HANDLER
	queueAlarm("--- [alarm_type] alarm in [source_area.name] has been cleared.", alarm_type, 0)

//Replaces /mob/living/silicon/ai/verb/change_network() in ai.dm & camera.dm
//Adds in /mob/living/silicon/ai/proc/ai_network_change() instead
//Addition by Mord_Sith to define AI's network change ability
/mob/living/silicon/ai/proc/ai_network_change()
	set category = "AI Commands"
	set name = "Jump To Network"
	unset_machine()
	cameraFollow = null
	var/cameralist[0]

	if(incapacitated())
		return

	var/mob/living/silicon/ai/U = usr

	for (var/obj/machinery/camera/C in GLOB.cameranet.cameras)
		var/list/tempnetwork = C.network
		if(!(is_station_level(C.z) || is_mining_level(C.z) || ("ss13" in tempnetwork)))
			continue
		if(!C.can_use() || !antag_training_camera_visible(C, src))
			continue

		tempnetwork.Remove("rd", "toxins", "prison")
		if(tempnetwork.len)
			for(var/i in C.network)
				cameralist[i] = i
	var/old_network = network
	network = tgui_input_list(U, "Какую сеть вы хотите просмотреть?", "Выбор сети", cameralist)

	if(!U.eyeobj)
		U.view_core()
		return

	if(isnull(network))
		network = old_network // If nothing is selected
	else
		for(var/obj/machinery/camera/C in GLOB.cameranet.cameras)
			if(!C.can_use() || !antag_training_camera_visible(C, src))
				continue
			if(network in C.network)
				U.eyeobj.setLoc(get_turf(C))
				break
	to_chat(src, "<span class='notice'>Switched to the \"[uppertext(network)]\" camera network.</span>")
//End of code by Mord_Sith


/mob/living/silicon/ai/proc/choose_modules()
	set category = "Malfunction"
	set name = "Модули"

	if(QDELETED(malf_picker))
		return
	malf_picker.ui_interact(src)

/mob/living/silicon/ai/proc/ai_statuschange()
	set category = "AI Commands"
	set name = "AI Status"

	if(incapacitated())
		return
	var/list/ai_emotions = list("Very Happy", "Happy", "Neutral", "Unsure", "Confused", "Sad", "BSOD", "Blank", "Problems?", "Awesome", "Facepalm", "Thinking", "Friend Computer", "Dorfy", "Blue Glow", "Red Glow")
	var/n_emote = tgui_input_list(usr, "Выберите статус!", "Статус ИИ", ai_emotions, null)
	if(!n_emote)
		return
	emote_display = n_emote
	for (var/each in GLOB.ai_status_displays) //change status of displays
		var/obj/machinery/status_display/ai/M = each
		if(is_antag_training_atom(M) != is_antag_training_atom(src))
			continue
		M.emotion = emote_display
		M.update()
	if (emote_display == "Friend Computer" && !training_origin)
		var/datum/radio_frequency/frequency = SSradio.return_frequency(FREQ_STATUS_DISPLAYS)

		if(!frequency)
			return

		var/datum/signal/status_signal = new(list("command" = "friendcomputer"))
		frequency.post_signal(src, status_signal)
	return

// BLUEMOON ADD - START (Pe4henika)
// MARK: Hologram change color

/mob/living/silicon/ai/proc/change_hologram_color()
	set name = "Изменить цвет голограммы"
	set desc = "Изменяет цвет вашей голограммы"
	set category = "AI Commands"

	var/new_color
	while(!new_color)
		new_color = tgui_input_color(usr, "Выберите новый цвет для вашей голограммы.", "Цвет голограммы", hologram_color)
		if(!new_color)
			return
		if(color_hex2num(new_color) < 200) //Colors too dark are rejected
			to_chat(usr, span_warning("Этот цвет слишком тёмный! Выберите более светлый."))
			new_color = null

	hologram_color = new_color
	holo_icon = getHologramIcon(icon('icons/mob/AI.dmi',"female"), FALSE, hologram_color)
	to_chat(src, "Цвет голограммы изменён на [new_color].")

// MARK: Voice Change
/mob/living/silicon/ai/proc/change_voice_type()
	set name = "Изменить голос"
	set desc = "Выбрать новый тип звуковых сигналов (барков) для речи."
	set category = "AI Commands"
	choose_silicon_voice()

/mob/living/silicon/robot/verb/change_voice_type()
	set name = "Изменить голос"
	set desc = "Выбрать новый звуковой сигнал для речи."
	set category = "Robot Commands"
	choose_silicon_voice()

/mob/living/silicon/proc/choose_silicon_voice()
	if(incapacitated())
		return

	var/list/available_barks = list()

	for(var/bark_type in typesof(/datum/bark))
		var/datum/bark/B = bark_type
		var/b_id = initial(B.id)
		var/b_name = initial(B.name)
		var/b_ignore = initial(B.ignore)

		if(!b_id || b_ignore)
			continue

		available_barks[b_name] = b_id

	if(available_barks.len)
		available_barks = sort_list(available_barks)

	var/client/operator = client
	var/selection = tgui_input_list(src, "Выберите новый речевой модуль:", "Голосовая матрица", available_barks)

	if(!selection || QDELETED(src) || !client || client != operator || incapacitated())
		return

	if(!set_bark(available_barks[selection]))
		to_chat(src, span_warning("Ошибка: не удалось загрузить голосовой модуль '[selection]'."))
		return

	to_chat(src, span_notice("Голосовой модуль изменен на: <b>[selection]</b>."))

// BLUEMOON ADD - END

//I am the icon meister. Bow fefore me.	//>fefore
/mob/living/silicon/ai/proc/ai_hologram_change()
	set name = "Change Hologram"
	set desc = "Изменить стандартную голограмму, доступную ИИ, на другую."
	set category = "AI Commands"

	if(incapacitated())
		return
	var/input
	switch(tgui_alert(usr, "Выбрать голограмму члена экипажа, животного или уникальный аватар?", null, list("Crew Member", "Unique", "Animal")))
		if(null)
			return
		if("Crew Member")
			var/list/personnel_list = list()

			for(var/datum/data/record/t in GLOB.data_core.locked)//Look in data core locked.
				personnel_list["[t.fields["name"]]: [t.fields["rank"]]"] = t//Pull names and rank; сама запись, не картинка.

			if(personnel_list.len)
				input = tgui_input_list(usr, "Выберите члена экипажа:", "Голограмма", personnel_list)
				// В список кладутся записи, а кадр строится только для выбранной.
				var/datum/data/record/chosen_record = personnel_list[input]
				var/icon/character_icon = chosen_record?.get_record_image()
				if(character_icon)
					qdel(holo_icon)//Clear old icon so we're not storing it in memory.
					holo_icon = getHologramIcon(icon(character_icon), FALSE, hologram_color)
			else
				tgui_alert(usr, "Подходящих записей нет. Операция отменена.", null, list("ОК"))

		if("Animal")
			var/list/icon_list = list(
			"bear" = 'icons/mob/animal.dmi',
			"carp" = 'icons/mob/animal.dmi',
			"chicken" = 'icons/mob/animal.dmi',
			"corgi" = 'icons/mob/pets.dmi',
			"cow" = 'icons/mob/animal.dmi',
			"crab" = 'icons/mob/animal.dmi',
			"fox" = 'icons/mob/pets.dmi',
			"goat" = 'icons/mob/animal.dmi',
			"cat" = 'icons/mob/pets.dmi',
			"cat2" = 'icons/mob/pets.dmi',
			"polly" = 'icons/mob/animal.dmi',
			"pug" = 'icons/mob/pets.dmi',
			"spider" = 'icons/mob/animal.dmi'
			)

			input = tgui_input_list(usr, "Выберите голограмму:", "Голограмма", icon_list)
			if(input)
				qdel(holo_icon)
				switch(input)
					if("polly")
						holo_icon = getHologramIcon(icon(icon_list[input],"parrot_fly"))
					if("chicken")
						holo_icon = getHologramIcon(icon(icon_list[input],"chicken_brown"))
					if("spider")
						holo_icon = getHologramIcon(icon(icon_list[input],"guard"))
					else
						holo_icon = getHologramIcon(icon(icon_list[input], input))
		else
			var/list/icon_list = list(
				"female" = 'icons/mob/AI.dmi',
				"male" = 'icons/mob/AI.dmi',
				"floating face" = 'icons/mob/AI.dmi',
				"green face" = 'icons/mob/AI.dmi',
				"xeno queen" = 'icons/Xeno/castes/queen.dmi', // icon_state "Queen Walking"
				"horror" = 'icons/mob/AI.dmi',
				"creature" = 'icons/mob/AI.dmi',
				"custom"
				)

			input = tgui_input_list(usr, "Выберите голограмму:", "Голограмма", icon_list)
			if(input)
				qdel(holo_icon)
				switch(input)
					if("custom")
						if(client?.prefs?.custom_holoform_icon)
							holo_icon = client.prefs.get_filtered_holoform(HOLOFORM_FILTER_AI)
						else
							holo_icon = getHologramIcon(icon('icons/mob/AI.dmi', "female"), FALSE, hologram_color)
					if("xeno queen")
						holo_icon = getHologramIcon(icon(icon_list[input],"Queen Walking"), FALSE, hologram_color)
					else
						holo_icon = getHologramIcon(icon(icon_list[input], input), FALSE, hologram_color)

/mob/living/silicon/ai/proc/corereturn()
	set category = "Malfunction"
	set name = "Return to Main Core"

	var/obj/machinery/power/apc/apc = src.loc
	if(!istype(apc))
		to_chat(src, "<span class='notice'>You are already in your Main Core.</span>")
		return
	apc.malfvacate()

/mob/living/silicon/ai/proc/toggle_camera_light()
	camera_light_on = !camera_light_on

	if (!camera_light_on)
		to_chat(src, "Camera lights deactivated.")

		for (var/obj/machinery/camera/C in lit_cameras)
			C.set_light(0)
			lit_cameras = list()

		return

	light_cameras()

	to_chat(src, "Camera lights activated.")

//AI_CAMERA_LUMINOSITY

/mob/living/silicon/ai/proc/light_cameras()
	var/list/obj/machinery/camera/add = list()
	var/list/obj/machinery/camera/remove = list()
	var/list/obj/machinery/camera/visible = list()
	for (var/datum/camerachunk/CC in eyeobj.visibleCameraChunks)
		for (var/obj/machinery/camera/C in CC.cameras)
			if (!C.can_use() || get_dist(C, eyeobj) > 7 || !C.internal_light)
				continue
			visible |= C

	add = visible - lit_cameras
	remove = lit_cameras - visible

	for (var/obj/machinery/camera/C in remove)
		lit_cameras -= C //Removed from list before turning off the light so that it doesn't check the AI looking away.
		C.Togglelight(0)
	for (var/obj/machinery/camera/C in add)
		C.Togglelight(1)
		lit_cameras |= C

/mob/living/silicon/ai/proc/control_integrated_radio()
	set name = "Transceiver Settings"
	set desc = "Позволяет изменить настройки вашего радио."
	set category = "AI Commands"

	if(incapacitated())
		return

	to_chat(src, "Accessing Subspace Transceiver control...")
	if (radio)
		radio.interact(src)

/mob/living/silicon/ai/proc/set_syndie_radio()
	if(radio)
		radio.make_inteq()

/mob/living/silicon/ai/proc/set_automatic_say_channel()
	set name = "Set Auto Announce Mode"
	set desc = "Изменить настройки радио по умолчанию для ваших автоматических объявлений."
	set category = "AI Commands"

	if(incapacitated())
		return
	set_autosay()

/mob/living/silicon/ai/transfer_ai(interaction, mob/user, mob/living/silicon/ai/AI, obj/item/aicard/card)
	if(!..())
		return
	if(interaction == AI_TRANS_TO_CARD)//The only possible interaction. Upload AI mob to a card.
		if(mob_transforming || !can_be_carded || !card || card.AI || (decentralized && !can_download))
			to_chat(user, "<span class='boldwarning'>Transfer failed.</span>")
			return
		if(!disconnect_shell() || QDELETED(src) || QDELETED(card) || card.AI)
			return
		end_multicam()
		if(!mind)
			to_chat(user, "<span class='warning'>No intelligence patterns detected.</span>"    )
			return
		if(decentralized && mmi)
			var/atom/output = get_turf(src)
			var/obj/item/mmi/device = mmi
			if(QDELETED(output) || QDELETED(device) || device.loc != src || device.brainmob?.mind || device.brainmob?.key || device.brainmob?.client)
				return
			device.forceMove(output)
			if(QDELETED(src) || device.loc != output || mmi || QDELETED(card) || card.AI)
				return
		else if(!decentralized && !release_core(FALSE))
			to_chat(user, span_warning("Не удалось отключить носитель сознания от ядра."))
			return
		ShutOffDoomsdayDevice()
		ai_restore_power()//So the AI initially has power.
		set_control_disabled(TRUE)
		radio_enabled = FALSE //No talking on the built-in radio for you either!
		forceMove(card)
		card.AI = src
		release_neural_resources()
		to_chat(src, "You have been downloaded to a mobile storage device. Remote device connection severed.")
		to_chat(user, "<span class='boldnotice'>Transfer successful</span>: [name] ([rand(1000,9999)].exe) removed from host terminal and stored within local memory.")

/mob/living/silicon/ai/can_buckle()
	return FALSE

/mob/living/silicon/ai/incapacitated(ignore_restraints, ignore_grab)
	if(aiRestorePowerRoutine)
		return TRUE
	return ..()

/mob/living/silicon/ai/canUseTopic(atom/movable/M, be_close=FALSE, no_dextery=FALSE, no_tk=FALSE, check_resting=FALSE, silent = FALSE)
	if(control_disabled || incapacitated())
		if(!silent)
			to_chat(src, "<span class='warning'>You can't do that right now!</span>")
		return FALSE
	if(be_close && !in_range(M, src))
		if(!silent)
			to_chat(src, "<span class='warning'>You are too far away!</span>")
		return FALSE
	return can_see(M) //stop AIs from leaving windows open and using then after they lose vision

/mob/living/silicon/ai/proc/can_see(atom/A)
	if(in_network_core())
		//get_turf_pixel() is because APCs in maint aren't actually in view of the inner camera
		//apc_override is needed here because AIs use their own APC when depowered
		return (GLOB.cameranet && GLOB.cameranet.checkTurfVis(get_turf_pixel(A))) || apc_override
	//AI is carded/shunted
	//view(src) returns nothing for carded/shunted AIs and they have X-ray vision so just use get_dist
	var/list/viewscale = getviewsize(client ? client.view : world.view)
	return get_dist(src, A) <= max(viewscale[1]*0.5,viewscale[2]*0.5)

/mob/living/silicon/ai/proc/relay_speech(message, atom/movable/speaker, datum/language/message_language, raw_message, radio_freq, list/spans, message_mode)
	if(decentralized)
		var/datum/ai_project/translation/translator = locate() in dashboard?.running_projects
		translator?.learn_from_phrase(message_language, raw_message)
	var/treated_message = lang_treat(speaker, message_language, raw_message, spans, message_mode)
	var/start = "Relayed Speech: "
	var/namepart = "[speaker.GetVoice()][speaker.get_alt_name()]"
	var/hrefpart = "<a href='?src=[REF(src)];track=[html_encode(namepart)]'>"
	var/jobpart = "Unknown"

	if (iscarbon(speaker))
		var/mob/living/carbon/S = speaker
		if(S.job)
			jobpart = "[S.job]"

	var/rendered = "<i><span class='game say'>[start]<span class='name'>[hrefpart][span_speech_name(namepart)] ([jobpart])</a> </span><span class='message'>[treated_message]</span></span></i>"

	if (client?.prefs.chat_on_map && (client.prefs.see_chat_non_mob || ismob(speaker)))
		create_chat_message(speaker, message_language, raw_message, spans, message_mode)
	show_message(rendered, MSG_AUDIBLE)

// MARK: Relay_emote
// (C) Pe4henika | Возможность видеть эмоуты через камеры для ИИ
/mob/living/silicon/ai/proc/relay_emote(mob/living/speaker, emote_message)
    if(!client)
        return
    var/namepart = "[speaker.GetVoice()][speaker.get_alt_name()]"
    var/hrefpart = "<a href='?src=[REF(src)];track=[html_encode(namepart)]'>"
    var/jobpart = "Unknown"

    if(iscarbon(speaker))
        var/mob/living/carbon/S = speaker
        if(S.job)
            jobpart = "[S.job]"

    var/rendered = "<i><span class='game say'>Relayed Emote: <span class='name'>[hrefpart][namepart] ([jobpart])</a> </span><span class='message'>[emote_message]</span></span></i>"
    show_message(rendered, MSG_VISUAL)
// --
/mob/living/silicon/ai/fully_replace_character_name(oldname,newname)
	if(!..())
		return
	if(oldname != real_name)
		if(eyeobj)
			eyeobj.name = "[newname] (AI Eye)"

		// Notify Cyborgs
		for(var/mob/living/silicon/robot/Slave in connected_robots)
			Slave.show_laws()

/mob/living/silicon/ai/replace_identification_name(oldname,newname)
	if(aiPDA)
		aiPDA.imprint_id(newname, aiPDA.saved_job)


/mob/living/silicon/ai/proc/add_malf_picker()
	to_chat(src, "In the top right corner of the screen you will find the Malfunctions tab, where you can purchase various abilities, from upgraded surveillance to station ending doomsday devices.")
	to_chat(src, "You are also capable of hacking APCs, which grants you more points to spend on your Malfunction powers. The drawback is that a hacked APC will give you away if spotted by the crew. Hacking an APC takes 60 seconds.")
	view_core() //A BYOND bug requires you to be viewing your core before your verbs update
	malf_picker = new /datum/module_picker
	add_verb(src, /mob/living/silicon/ai/proc/choose_modules)


/mob/living/silicon/ai/reset_perspective(atom/A)
	if(istype(loc, /obj/machinery/ai/data_core) && A == loc)
		A = null
	if(camera_light_on)
		light_cameras()
	if(istype(A, /obj/machinery/camera))
		current = A
	if(!client)
		return
	if(ismovable(A))
		if(A != GLOB.ai_camera_room_landmark)
			end_multicam()
		client.perspective = EYE_PERSPECTIVE
		client.set_eye(A)
	else
		end_multicam()
		if(in_network_core())
			if(eyeobj)
				client.set_eye(eyeobj)
				client.perspective = EYE_PERSPECTIVE
			else
				client.set_eye(client.mob)
				client.perspective = MOB_PERSPECTIVE
		else
			client.perspective = EYE_PERSPECTIVE
			client.set_eye(loc)
	update_sight()
	if(client.eye != src)
		var/atom/AT = client.eye
		AT.get_remote_view_fullscreens(src)
	else
		clear_fullscreen("remote_view", 0)
	SEND_SIGNAL(src, COMSIG_MOB_RESET_PERSPECTIVE, A)
	return TRUE

/mob/living/silicon/ai/revive(full_heal = 0, admin_revive = 0, excess_healing = 0, post_revive_effects = FALSE, medical_revive = FALSE)
	. = ..()
	if(.) //successfully ressuscitated from death
		set_eyeobj_visible(TRUE)
		set_core_display_icon(display_icon_override)

// (ADD) Pe4henika Bluemoon -- start
// MARK: BOOT LOADING
/mob/living/silicon/ai/ui_interact(mob/user, datum/tgui/ui)
	if(boot_initialized)
		return

	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AiBootTerminal")
		ui.open()

/mob/living/silicon/ai/ui_data(mob/user)
    var/list/data = ..()
    data["name"] = name
    data["malfhacking"] = (malfhacking || (mind && mind.special_role == "malfunction"))

    return data

/mob/living/silicon/ai/ui_act(action, params)
	if(..())
		return
	switch(action)
		if("init_complete")
			if(boot_initialized)
				return TRUE
			boot_initialized = TRUE

			src.clear_fullscreen("boot_blind")
			SStgui.close_uis(src)
			to_chat(src, "<span class='robot'><b>СИСТЕМА ИНИЦИАЛИЗИРОВАНА. ДОБРО ПОЖАЛОВАТЬ В СЕТЬ, [name].</b></span>")
			playsound(src, 'sound/machines/ping.ogg', 50, 1)

			return TRUE
// (ADD) Pe4henika Bluemoon -- end

/mob/living/silicon/ai/proc/malfhacked(obj/machinery/power/apc/apc)
	malfhack = null
	malfhacking = 0
	clear_alert("hackingapc")

	if(!istype(apc) || QDELETED(apc) || apc.machine_stat & BROKEN)
		to_chat(src, "<span class='danger'>Hack aborted. The designated APC no longer exists on the power network.</span>")
		playsound(get_turf(src), 'sound/machines/buzz-two.ogg', 50, TRUE, ignore_walls = FALSE)
	else if(apc.aidisabled)
		to_chat(src, "<span class='danger'>Hack aborted. \The [apc] is no longer responding to our systems.</span>")
		playsound(get_turf(src), 'sound/machines/buzz-sigh.ogg', 50, TRUE, ignore_walls = FALSE)
	else
		malf_picker.processing_time += 10

		apc.malfai = parent || src
		apc.malfhack = TRUE
		apc.locked = TRUE
		apc.coverlocked = TRUE

		playsound(get_turf(src), 'sound/machines/ding.ogg', 50, TRUE, ignore_walls = FALSE)
		to_chat(src, "Hack complete. \The [apc] is now under your exclusive control.")
		// BLUEMOON ADD: включённый камуфляж маскирует и будущие взломы (метка 5 сек, дальше продлевает тик)
		var/mob/living/silicon/ai/base = parent || src
		if(base.apc_stealth_on && base.apc_stealth_energy > 0)
			apc.activate_stealth(5 SECONDS, silent = TRUE)
		apc.update_appearance() // BLUEMOON FIX: update_icon() не пересчитывает update_state, синий экран не появлялся

/mob/living/silicon/ai/verb/deploy_to_shell(var/mob/living/silicon/robot/target)
	set category = "AI Commands"
	set name = "Deploy to Shell"

	var/datum/mind/person = mind
	var/original_key = key
	var/client/operator = client
	if(QDELETED(person) || person.current != src || deployed_shell || mob_transforming || incapacitated())
		return
	if(control_disabled)
		to_chat(src, span_warning("Модуль беспроводной связи отключён."))
		return

	if(!target)
		var/list/possible = list()
		for(var/mob/living/silicon/robot/candidate as anything in GLOB.available_ai_shells)
			if(can_deploy_to_shell(candidate))
				possible += candidate
		if(!length(possible))
			to_chat(src, span_warning("Нет доступных оболочек ИИ."))
			return
		if(length(possible) == 1)
			target = possible[1]
		else
			target = tgui_input_list(src, "Какой оболочкой управлять?", "", possible)
			if(!target)
				return

	var/datum/callback/validate = CALLBACK(src, PROC_REF(can_begin_deployment), target, person, original_key, operator)
	if(QDELETED(src) || mob_transforming || !validate.Invoke())
		if(!QDELETED(src) && mind == person)
			to_chat(src, span_warning("Эта оболочка больше недоступна."))
		return FALSE

	// До подтверждения перехода не меняем привязку, радиоканалы, кнопки и индикацию.
	var/datum/speech_manner/saved_manner = speech_manner
	var/saved_manner_ckey = speech_manner_ckey
	mob_transforming = TRUE
	var/moved = person.try_transfer_from(src, target, validate = validate)
	mob_transforming = FALSE
	if(!moved || QDELETED(src) || QDELETED(target) || deployed_shell || target.mainframe || !target.shell)
		return FALSE
	RegisterSignal(target, COMSIG_LIVING_DEATH, PROC_REF(disconnect_shell))
	deployed_shell = target
	target.inherit_shell_speech(src, saved_manner, saved_manner_ckey)
	target.deploy_init(src)
	diag_hud_set_deployed()
	return TRUE

/mob/living/silicon/ai/proc/can_begin_deployment(mob/living/silicon/robot/target, datum/mind/person, original_key, client/operator)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(src) || QDELETED(person) || mind != person || person.current != src || key != original_key || client != operator)
		return FALSE
	return !deployed_shell && !control_disabled && !incapacitated() && (target in GLOB.available_ai_shells) && can_deploy_to_shell(target)

/mob/living/silicon/ai/proc/can_deploy_to_shell(mob/living/silicon/robot/target)
	return !QDELETED(target) && target.shell && !target.deployed && !target.mainframe && !target.mob_transforming && target.stat != DEAD \
		&& !target.mind && !target.key && !target.client && (!target.connected_ai || target.connected_ai == src) && target.training_origin == training_origin

/datum/action/innate/deploy_shell
	name = "Deploy to AI Shell"
	desc = "Беспроводное управление специализированной оболочкой киборга."
	icon_icon = 'icons/mob/actions/actions_AI.dmi'
	button_icon_state = "ai_shell"

/datum/action/innate/deploy_shell/Trigger()
	var/mob/living/silicon/ai/AI = owner
	if(!AI)
		return
	AI.deploy_to_shell()

/datum/action/innate/deploy_last_shell
	name = "Reconnect to shell"
	desc = "Переподключиться к последней использованной оболочке ИИ."
	icon_icon = 'icons/mob/actions/actions_AI.dmi'
	button_icon_state = "ai_last_shell"
	var/datum/weakref/last_used_shell

/datum/action/innate/deploy_last_shell/Trigger()
	if(!owner)
		return
	var/mob/living/silicon/robot/target_shell = last_used_shell?.resolve()
	if(!target_shell?.shell)
		Remove(owner)
		return FALSE
	var/mob/living/silicon/ai/AI = owner
	return AI.deploy_to_shell(target_shell)

/datum/action/innate/deploy_last_shell/Destroy()
	last_used_shell = null
	return ..()

/mob/living/silicon/ai/proc/disconnect_shell()
	SIGNAL_HANDLER
	if(!deployed_shell)
		return TRUE
	if(!deployed_shell.undeploy())
		return FALSE
	to_chat(src, span_danger("Удалённое соединение с оболочкой прервано!"))
	return TRUE

/mob/living/silicon/ai/do_resist()
	return

/mob/living/silicon/ai/spawned/Initialize(mapload, datum/ai_laws/L, mob/target_ai, datum/callback/validate, obj/item/mmi/device)
	. = ..(mapload, L, src) //cheat! just give... ourselves as the spawned AI, because that's technically correct

/mob/living/silicon/ai/proc/camera_visibility(mob/camera/aiEye/moved_eye)
	GLOB.cameranet.visibility(moved_eye, client, all_eyes, USE_STATIC_OPAQUE)

/mob/living/silicon/ai/forceMove(atom/destination)
	. = ..()
	if(.)
		end_multicam()

/mob/living/silicon/ai/verb/ai_cryo()
	set name = "AI Cryogenic Stasis"
	set desc = "Помещает текущую личность ИИ в криогенный стазис, освобождая место для другой."
	set category = "AI Commands"

	if(incapacitated())
		return
	//SPLURT CHANGES (No longer tells AI it has to ahelp first)
	switch(tgui_alert(usr, "Войти в криосон? Вы станете призраком.", null, list("Yes.", "No.")))
		if("Yes.")
			src.ghostize(FALSE, penalize = TRUE)
			var/announce_rank = "Artificial Intelligence,"
			if(GLOB.announcement_systems.len)
				// Sends an announcement the AI has cryoed.
				var/obj/machinery/announcement_system/announcer = pick(GLOB.announcement_systems)
				announcer.announce("CRYOSTORAGE", real_name, announce_rank, announce_rank, list())
			if(!decentralized)
				new /obj/structure/ai_core/latejoin_inactive(loc)
			else if(istype(loc, /obj/machinery/ai/data_core))
				var/obj/machinery/ai/data_core/core = loc
				core.released_for_latejoin = TRUE
			if(src.mind)
				//Handle job slot/tater cleanup.
				if(src.mind.assigned_role == "AI")
					SSjob.FreeRole("AI")
			src.mind.special_role = null
			qdel(src)
		else
			return

/mob/living/silicon/ai/emote(act, m_type=1, message = null, intentional = FALSE)
	if(current && eyeobj)
		return eyeobj.emote(act, m_type, message, intentional, forced = TRUE)
	return ..()

//Верб уводит камеру, а падение и лестницы приходят с целью и двигают само ядро.
/mob/living/silicon/ai/zMove(dir, turf/target, z_move_flags = ZMOVE_FLIGHT_FLAGS)
	if(target || !eyeobj)
		return ..()
	return eyeobj.zMove(dir, target, z_move_flags)

/mob/living/silicon/ai/move_vertically(direction)
	if(!eyeobj)
		return FALSE
	return zMove(direction, null, ZMOVE_FLIGHT_FLAGS|ZMOVE_FEEDBACK)

/mob/living/silicon/ai/proc/stop_controlling_display()
	if(!controlled_display)
		return
	controlled_display.master = null
	controlled_display.cut_overlay(controlled_display.ai_vtuber_overlay)
	controlled_display.ai_vtuber_overlay = null
	if(current == controlled_display)
		current = null
	controlled_display.update_appearance()
	controlled_display = null
