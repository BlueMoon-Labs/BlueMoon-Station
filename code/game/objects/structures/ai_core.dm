#define AI_CORE_BRAIN(X) X.braintype == "Android" ? "brain" : "MMI"

/// Все живые ядра ИИ. Ядер на станции единицы, зато разовым проходам по ним
/// (например стартовой перекраске от станционных трейтов) больше не нужно
/// перебирать весь мир.
GLOBAL_LIST_EMPTY(ai_cores)

/obj/structure/ai_core
	density = TRUE
	anchored = FALSE
	name = "\improper AI core"
	icon = 'icons/mob/AI.dmi'
	icon_state = "0"
	desc = "The framework for an artificial intelligence core."
	max_integrity = 500
	var/state = 0
	var/datum/ai_laws/laws
	var/obj/item/circuitboard/aicore/circuit = null
	var/obj/item/mmi/core_mmi

/obj/structure/ai_core/Initialize(mapload)
	. = ..()
	GLOB.ai_cores += src
	laws = new
	laws.set_laws_config()

/obj/structure/ai_core/examine(mob/user)
	. = ..()
	if(!anchored)
		if(state != EMPTY_CORE)
			. += span_notice("It has some <b>bolts</b> that could be tightened.")
		else
			. += span_notice("It has some <b>bolts</b> that could be tightened. The frame can be <b>melted</b> down.")
	else
		switch(state)
			if(EMPTY_CORE)
				. += span_notice("There is a <b>slot</b> for a circuit board, its <b>bolts</b> can be loosened.")
			if(CIRCUIT_CORE)
				. += span_notice("The circuit board can be <b>screwed</b> into place or <b>pried</b> out.")
			if(SCREWED_CORE)
				. += span_notice("The frame can be <b>wired</b>, the circuit board can be <b>unfastened</b>.")
			if(CABLED_CORE)
				if(!core_mmi)
					. += span_notice("There are wires which could be hooked up to an <b>MMI or positronic brain</b>, or <b>cut</b>.")
				else
					var/accept_laws = TRUE
					if(core_mmi.laws.id != DEFAULT_AI_LAWID || !core_mmi.brainmob || !core_mmi.brainmob?.mind)
						accept_laws = FALSE
					. += span_notice("There is a <b>slot</b> for a reinforced glass panel, the [AI_CORE_BRAIN(core_mmi)] could be <b>pried</b> out.[accept_laws ? " A law module can be <b>swiped</b> across." : ""]")
			if(GLASS_CORE)
				. += span_notice("The monitor [core_mmi?.brainmob?.mind && !core_mmi?.brainmob?.suiciding ? "and neural interface " : ""]can be <b>screwed</b> in, the panel can be <b>pried</b> out.")
			if(AI_READY_CORE)
				. += span_notice("The monitor's connection can be <b>cut</b>[core_mmi?.brainmob?.mind && !core_mmi?.brainmob?.suiciding ? " the neural interface can be <b>screwed</b> in." : "."]")

/obj/structure/ai_core/handle_atom_del(atom/A)
	if(A == circuit)
		circuit = null
		if((state != GLASS_CORE) && (state != AI_READY_CORE))
			state = EMPTY_CORE
			update_appearance()
	if(A == core_mmi)
		core_mmi = null
	return ..()

/obj/structure/ai_core/Exited(atom/movable/gone, atom/newloc)
	if(gone == core_mmi)
		core_mmi = null
	if(gone == circuit)
		circuit = null
	return ..()

/obj/structure/ai_core/Destroy()
	GLOB.ai_cores -= src
	if(!QDELETED(circuit) && circuit.loc == src)
		qdel(circuit)
	circuit = null
	core_mmi = null
	QDEL_NULL(laws)
	return ..()

/obj/structure/ai_core/deactivated
	name = "inactive AI"
	icon_state = "ai-empty"
	anchored = TRUE
	state = AI_READY_CORE

/obj/structure/ai_core/deactivated/Initialize(mapload, obj/item/mmi/device)
	. = ..()
	circuit = new(src)
	if(device)
		device.forceMove(src)
		if(!QDELETED(device) && device.loc == src)
			core_mmi = device
	else
		core_mmi = new(src)
		core_mmi.brain = new(core_mmi)
		core_mmi.update_appearance()

/obj/structure/ai_core/latejoin_inactive
	name = "networked AI core"
	desc = "This AI core is connected by bluespace transmitters to NTNet, allowing for an AI personality to be downloaded to it on the fly mid-shift."
	icon_state = "ai-empty"
	anchored = TRUE
	state = AI_READY_CORE
	var/available = TRUE
	var/safety_checks = TRUE
	var/active = TRUE

/obj/structure/ai_core/latejoin_inactive/Initialize(mapload)
	. = ..()
	circuit = new(src)
	core_mmi = new(src)
	core_mmi.brain = new(core_mmi)
	core_mmi.update_appearance()
	GLOB.latejoin_ai_cores += src

/obj/structure/ai_core/latejoin_inactive/Destroy()
	GLOB.latejoin_ai_cores -= src
	return ..()

/obj/structure/ai_core/latejoin_inactive/examine(mob/user)
	. = ..()
	. += "Its transmitter seems to be <b>[active? "on" : "off"]</b>."
	. += span_notice("You could [active? "deactivate" : "activate"] it with a multitool.")

/obj/structure/ai_core/latejoin_inactive/proc/is_available() //If people still manage to use this feature to spawn-kill AI latejoins ahelp them.
	if(!available)
		return FALSE
	if(!safety_checks)
		return TRUE
	if(!active)
		return FALSE
	return is_safe_ai_latejoin_location(src)

/proc/is_safe_ai_latejoin_location(atom/source)
	var/turf/tile = get_turf(source)
	if(!isfloorturf(tile) || !is_station_level(tile.z))
		return FALSE
	var/area/room = get_area(tile)
	return (room.area_flags & BLOBS_ALLOWED) && room.powered(EQUIP)

/obj/structure/ai_core/latejoin_inactive/attackby(obj/item/P, mob/user, params)
	if(P.tool_behaviour == TOOL_MULTITOOL)
		active = !active
		to_chat(user, "You [active? "activate" : "deactivate"] [src]'s transmitters.")
		return
	return ..()

/obj/structure/ai_core/wrench_act(mob/living/user, obj/item/tool)
	. = ..()
	default_unfasten_wrench(user, tool)
	return TRUE

/obj/structure/ai_core/screwdriver_act(mob/living/user, obj/item/tool)
	. = ..()
	if(state == AI_READY_CORE)
		if(!core_mmi)
			balloon_alert(user, "no brain installed!")
			return TRUE
		else if(!core_mmi.brainmob?.mind || core_mmi.brainmob?.suiciding)
			balloon_alert(user, "brain is inactive!")
			return TRUE
		else
			var/obj/item/mmi/selected = core_mmi
			var/mob/living/brain/resident = selected.brainmob
			var/datum/callback/contents_check = selected.snapshot_contents()
			var/obj/item/circuitboard/aicore/board = circuit
			balloon_alert(user, "подключение нейросети...")
			if(!tool.use_tool(src, user, 10 SECONDS) || QDELETED(src) || state != AI_READY_CORE || !can_start_ai(selected, resident) || circuit != board || !contents_check.Invoke() || QDELETED(user) || user.incapacitated() || !Adjacent(user) || QDELETED(tool) || user.get_active_held_item() != tool)
				return TRUE
			var/success = ai_structure_to_mob()
			if(!QDELETED(user))
				user.balloon_alert(user, success ? "нейросеть подключена" : "не удалось перенести сознание!")
			return TRUE

/obj/structure/ai_core/attackby(obj/item/P, mob/user, params)
	if(!anchored)
		if(P.tool_behaviour == TOOL_WELDER)
			if(state != EMPTY_CORE)
				balloon_alert(user, "core must be empty to deconstruct it!")
				return

			if(!P.tool_start_check(user, amount=0))
				return

			balloon_alert(user, "deconstructing frame...")
			if(P.use_tool(src, user, 20, volume=50) && state == EMPTY_CORE)
				balloon_alert(user, "deconstructed frame")
				deconstruct(TRUE)
			return
		else
			if(user.a_intent != INTENT_HARM)
				balloon_alert(user, "bolt it down first!")
				return
			else
				return ..()
	else
		switch(state)
			if(EMPTY_CORE)
				if(istype(P, /obj/item/circuitboard/aicore))
					if(!user.transferItemToLoc(P, src))
						return
					playsound(loc, 'sound/items/deconstruct.ogg', 50, 1)
					balloon_alert(user, "circuit board inserted")
					update_icon()
					state = CIRCUIT_CORE
					circuit = P
					return
			if(CIRCUIT_CORE)
				if(P.tool_behaviour == TOOL_SCREWDRIVER)
					P.play_tool_sound(src)
					balloon_alert(user, "board screwed into place")
					state = SCREWED_CORE
					update_icon()
					return
				if(P.tool_behaviour == TOOL_CROWBAR)
					P.play_tool_sound(src)
					balloon_alert(user, "circuit board removed")
					state = EMPTY_CORE
					update_icon()
					circuit.forceMove(loc)
					return
			if(SCREWED_CORE)
				if(P.tool_behaviour == TOOL_SCREWDRIVER && circuit)
					P.play_tool_sound(src)
					balloon_alert(user, "circuit board unfastened")
					state = CIRCUIT_CORE
					update_icon()
					return
				if(istype(P, /obj/item/stack/cable_coil))
					var/obj/item/stack/cable_coil/C = P
					if(C.get_amount() >= 5)
						playsound(loc, 'sound/items/deconstruct.ogg', 50, 1)
						balloon_alert(user, "adding cables to frame...")
						if(do_after(user, 20, target = src) && state == SCREWED_CORE && C.use(5))
							balloon_alert(user, "added cables to frame.")
							state = CABLED_CORE
							update_icon()
					else
						balloon_alert(user, "need five lengths of cable!")
					return
			if(CABLED_CORE)
				if(P.tool_behaviour == TOOL_WIRECUTTER)
					if(core_mmi)
						balloon_alert(user, "remove the [AI_CORE_BRAIN(core_mmi)] first!")
					else
						P.play_tool_sound(src)
						balloon_alert(user, "cables removed")
						state = SCREWED_CORE
						update_icon()
						new /obj/item/stack/cable_coil(drop_location(), 5)
					return

				if(istype(P, /obj/item/stack/sheet/rglass))
					if(!core_mmi)
						balloon_alert(user, "add a brain first!")
						return
					var/obj/item/stack/sheet/rglass/G = P
					if(G.get_amount() >= 2)
						playsound(loc, 'sound/items/deconstruct.ogg', 50, 1)
						balloon_alert(user, "adding glass panel...")
						if(do_after(user, 20, target = src) && state == CABLED_CORE && G.use(2))
							balloon_alert(user, "added glass panel")
							state = GLASS_CORE
							update_icon()
					else
						balloon_alert(user, "need two sheets of reinforced glass!")
					return

				if(istype(P, /obj/item/ai_module))
					if(!core_mmi)
						balloon_alert(user, "no brain installed!")
						return
					if(!core_mmi.brainmob || !core_mmi.brainmob?.mind || core_mmi.brainmob?.suiciding)
						balloon_alert(user, "[AI_CORE_BRAIN(core_mmi)] is inactive!")
						return
					if(core_mmi.laws.id != DEFAULT_AI_LAWID)
						balloon_alert(user, "[AI_CORE_BRAIN(core_mmi)] already has set laws!")
						return
					var/obj/item/ai_module/module = P
					module.install(laws, user)
					return

				if(istype(P, /obj/item/mmi) && !core_mmi)
					place_mmi(user, P)
					return

				if(P.tool_behaviour == TOOL_CROWBAR && core_mmi)
					P.play_tool_sound(src)
					balloon_alert(user, "removed [AI_CORE_BRAIN(core_mmi)]")
					core_mmi.forceMove(loc)
					update_icon()
					return

			if(GLASS_CORE)
				if(P.tool_behaviour == TOOL_CROWBAR)
					P.play_tool_sound(src)
					balloon_alert(user, "removed glass panel")
					state = CABLED_CORE
					update_icon()
					new /obj/item/stack/sheet/rglass(loc, 2)
					return

				if(P.tool_behaviour == TOOL_SCREWDRIVER)
					if(core_mmi?.brainmob?.suiciding)
						to_chat(user, span_warning("The brain installed is completely useless."))
						return
					P.play_tool_sound(src)
					if(core_mmi?.brainmob?.mind)
						var/success = ai_structure_to_mob()
						if(!QDELETED(user))
							user.balloon_alert(user, success ? "монитор и нейросеть подключены" : "не удалось перенести сознание!")
					else
						balloon_alert(user, "монитор подключён")
						state = AI_READY_CORE
						update_icon()
					return

			if(AI_READY_CORE)
				if(istype(P, /obj/item/aicard))
					P.transfer_ai("INACTIVE", "AICARD", src, user)
					return

				if(P.tool_behaviour == TOOL_WIRECUTTER)
					P.play_tool_sound(src)
					balloon_alert(user, "disconnected monitor")
					state = GLASS_CORE
					update_icon()
					return
	return ..()

/obj/structure/ai_core/proc/can_place_mmi(mob/user, obj/item/mmi/device, datum/callback/contents_check)
	SHOULD_NOT_SLEEP(TRUE)
	return !QDELETED(src) && anchored && state == CABLED_CORE && !core_mmi && !QDELETED(user) && !user.incapacitated() && Adjacent(user) \
		&& !QDELETED(device) && user.get_active_held_item() == device && device.loc == user && contents_check.Invoke()

/obj/structure/ai_core/proc/place_mmi(mob/user, obj/item/mmi/device)
	var/datum/callback/contents_check = device.snapshot_contents()
	if(!can_place_mmi(user, device, contents_check))
		return FALSE
	var/active = device.brain_check(user)
	if(!active && tgui_alert(user, "Носитель неактивен. Установить его в выключенное ядро?", "Установка носителя ИИ", list("Да", "Нет")) != "Да")
		return FALSE
	if(!can_place_mmi(user, device, contents_check) || device.brainmob?.suiciding)
		return FALSE
	if(device.brainmob?.mind && (!CONFIG_GET(flag/allow_ai) || jobban_isbanned(device.brainmob, "AI")))
		to_chat(user, span_warning("Этот носитель нельзя подключить к ядру ИИ."))
		return FALSE
	if(!can_place_mmi(user, device, contents_check) || (active && !device.brain_check()) || !user.transferItemToLoc(device, src))
		return FALSE
	if(QDELETED(src) || !anchored || state != CABLED_CORE || core_mmi || QDELETED(device) || device.loc != src || !contents_check.Invoke())
		if(!QDELETED(device) && device.loc == src && core_mmi != device)
			device.forceMove(drop_location())
		return FALSE
	core_mmi = device
	balloon_alert(user, "носитель установлен")
	update_appearance()
	return TRUE

/obj/structure/ai_core/proc/can_start_ai(obj/item/mmi/selected, mob/living/brain/resident)
	return !QDELETED(src) && !QDELETED(selected) && core_mmi == selected && selected.has_resident(resident, src) && selected.brain_check(require_client = FALSE) \
		&& !QDELETED(circuit) && circuit.loc == src && (state == GLASS_CORE || state == AI_READY_CORE)

// Во время переноса устройство уже находится в будущем ИИ. Место в каркасе должно оставаться свободным.
/obj/structure/ai_core/proc/can_finish_startup(atom/position, previous_state, obj/item/circuitboard/aicore/board, datum/ai_laws/program)
	SHOULD_NOT_SLEEP(TRUE)
	return !QDELETED(src) && loc == position && anchored && state == previous_state && !core_mmi && !QDELETED(board) && circuit == board && board.loc == src && !QDELETED(program) && laws == program

/obj/structure/ai_core/proc/ai_structure_to_mob()
	var/obj/item/mmi/selected = core_mmi
	var/mob/living/brain/resident = selected?.brainmob
	if(!can_start_ai(selected, resident))
		return FALSE
	var/datum/ai_laws/chosen = selected.overrides_aicore_laws ? selected.laws : laws
	var/datum/callback/check = CALLBACK(src, PROC_REF(can_finish_startup), loc, state, circuit, laws)
	var/mob/living/silicon/ai/ai_mob = selected.create_ai(loc, chosen, check)
	if(QDELETED(ai_mob))
		if(!QDELETED(src) && !QDELETED(selected) && selected.loc == src && !core_mmi)
			core_mmi = selected
		return FALSE
	if(selected.force_replace_ai_name)
		ai_mob.fully_replace_character_name(ai_mob.name, selected.replacement_ai_name())
	deadchat_broadcast(" has been brought online at <b>[get_area_name(ai_mob, format_text = TRUE)]</b>.", span_name("[ai_mob]"), follow_target = ai_mob, message_type = DEADCHAT_ANNOUNCEMENT)
	if(!QDELETED(src) && !core_mmi)
		qdel(src)
	return TRUE

/obj/structure/ai_core/update_icon_state()
	switch(state)
		if(EMPTY_CORE)
			icon_state = "0"
		if(CIRCUIT_CORE)
			icon_state = "1"
		if(SCREWED_CORE)
			icon_state = "2"
		if(CABLED_CORE)
			if(core_mmi)
				icon_state = "3b"
			else
				icon_state = "3"
		if(GLASS_CORE)
			icon_state = "4"
		if(AI_READY_CORE)
			icon_state = "ai-empty"

/obj/structure/ai_core/deconstruct(disassembled = TRUE)
	if(state >= GLASS_CORE)
		new /obj/item/stack/sheet/rglass(loc, 2)
	if(state >= CABLED_CORE)
		new /obj/item/stack/cable_coil(loc, 5)
	if(circuit)
		circuit.forceMove(loc)
		circuit = null
	new /obj/item/stack/sheet/plasteel(loc, 4)
	qdel(src)

/*
This is a good place for AI-related object verbs so I'm sticking it here.
If adding stuff to this, don't forget that an AI need to cancel_camera() whenever it physically moves to a different location.
That prevents a few funky behaviors.
*/
//The type of interaction, the player performing the operation, the AI itself, and the card object, if any.


/atom/proc/transfer_ai(interaction, mob/user, mob/living/silicon/ai/AI, obj/item/aicard/card)
	if(istype(card))
		if(card.flush)
			to_chat(user, "<span class='boldannounce'>ERROR</span>: AI flush is in progress, cannot execute transfer protocol.")
			return FALSE
	return TRUE

/obj/structure/ai_core/proc/can_upload_ai(mob/user, obj/item/aicard/card, mob/living/silicon/ai/pilot, obj/item/circuitboard/aicore/board, turf/position)
	SHOULD_NOT_SLEEP(TRUE)
	return !QDELETED(src) && anchored && state == AI_READY_CORE && !QDELETED(position) && loc == position && !QDELETED(board) && circuit == board && board.loc == src \
		&& !QDELETED(card) && !card.flush && !QDELETED(pilot) && card.AI == pilot && pilot.loc == card && !pilot.mob_transforming \
		&& !QDELETED(user) && !user.incapacitated() && user.Adjacent(src) && user.is_holding(card) && card.loc == user

/obj/structure/ai_core/transfer_ai(interaction, mob/user, mob/living/silicon/ai/AI, obj/item/aicard/card)
	if(!..() || state != AI_READY_CORE || QDELETED(user))
		return FALSE
	if(interaction != AI_TRANS_FROM_CARD)
		to_chat(user, span_alert("В этом терминале нет загруженного ИИ."))
		return FALSE
	var/datum/callback/check = CALLBACK(src, PROC_REF(can_upload_ai), user, card, AI, circuit, loc)
	if(!check.Invoke())
		return FALSE
	var/obj/item/mmi/device = core_mmi
	if(QDELETED(device) || device.loc != src || device.is_occupied() || device.brainmob?.suiciding || !device.is_core_intact() || AI.mmi)
		to_chat(user, span_warning("Для подключения нужен свободный исправный носитель сознания."))
		return FALSE
	var/datum/callback/contents_check = device.snapshot_contents()
	if(!AI.disconnect_shell() || !check.Invoke() || QDELETED(device) || device != core_mmi || device.loc != src || !contents_check.Invoke() || !device.is_core_intact())
		return FALSE
	if(!device.dock_in_silicon(AI, validate = check))
		if(!QDELETED(src) && !core_mmi && !QDELETED(device) && device.loc == src)
			core_mmi = device
		return FALSE
	if(!check.Invoke() || core_mmi || !device.is_core_intact())
		if(!QDELETED(src) && !QDELETED(device) && device.loc == AI && AI.mmi == device && !core_mmi)
			device.forceMove(src)
			if(!QDELETED(device) && device.loc == src && !core_mmi)
				core_mmi = device
		return FALSE
	var/turf/destination = loc
	var/charge = circuit.battery
	AI.forceMove(destination)
	if(QDELETED(AI) || AI.loc != destination || QDELETED(device) || device.loc != AI || AI.mmi != device)
		return FALSE
	if(!QDELETED(card) && card.AI == AI)
		card.AI = null
	AI.battery = charge
	AI.set_control_disabled(FALSE)
	AI.radio_enabled = TRUE
	to_chat(AI, build_ai_upload_notice(TRUE))
	to_chat(user, span_boldnotice("ИИ [AI.name] загружен в терминал. Карта освобождена."))
	AI.initialize_decentralized_ai()
	if(!QDELETED(src) && !core_mmi)
		qdel(src)
	return TRUE

/obj/item/circuitboard/aicore
	name = "AI core (AI Core Board)" //Well, duh, but best to be consistent
	var/battery = 200 //backup battery for when the AI loses power. Copied to/from AI mobs when carding, and placed here to avoid recharge via deconning the core

#undef AI_CORE_BRAIN
