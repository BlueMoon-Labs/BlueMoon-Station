#define SYNTH_NEURAL_SOURCE "SPECIES"

// Интерфейс нужен до установки органов. Его могут одновременно использовать импланты и снаряжение.
/datum/species/proc/attach_synth_interface(mob/living/carbon/owner)
	RegisterSignal(owner, COMSIG_CARBON_SERVICE, PROC_REF(on_missing_radio))
	var/datum/component/neural_interface/interface = owner.LoadComponent(/datum/component/neural_interface)
	if(interface && !(SYNTH_NEURAL_SOURCE in interface.sources))
		interface.AddSource(SYNTH_NEURAL_SOURCE)

/datum/species/proc/detach_synth_interface(mob/living/carbon/owner)
	UnregisterSignal(owner, COMSIG_CARBON_SERVICE)
	var/datum/component/neural_interface/interface = owner.GetComponent(/datum/component/neural_interface)
	if(interface && (SYNTH_NEURAL_SOURCE in interface.sources))
		interface.RemoveSource(SYNTH_NEURAL_SOURCE)

// Если модуль извлекли, попытка открыть его панель не должна стать ударом отвёрткой.
/datum/species/proc/on_missing_radio(mob/living/carbon/body, obj/item/tool, mob/user, datum/body_service/request)
	SIGNAL_HANDLER
	if(!tool || !is_active_on(body) || !isrobotic(body))
		return
	if(!istype(tool, /obj/item/encryptionkey) && !(tool.tool_behaviour == TOOL_SCREWDRIVER && user.zone_selected == BODY_ZONE_HEAD))
		return
	if(!(SEND_SIGNAL(body, COMSIG_CARBON_RADIO_CAPABILITIES) & COMPONENT_RADIO_INSTALLED))
		request.offer("Проверить радиомодуль", CALLBACK(src, PROC_REF(report_missing_radio), user), SERVICE_FALLBACK)

/datum/species/proc/report_missing_radio(mob/user)
	to_chat(user, span_warning("Встроенное радио не установлено."))

#undef SYNTH_NEURAL_SOURCE

/datum/species/proc/clear_synth_clone_damage(mob/living/carbon/human/owner)
	if(owner.getCloneLoss() > 0)
		owner.setCloneLoss(0, TRUE)

// BLUEMOON ADD START - системный монитор синтетиков
/**
 * Экшен «Система»: монитор в стиле диспетчера задач.
 * Графики GPU/RAM/CPU декоративные, INTERNET зависит от NTNet.
 * Внутреннее хранилище синтетика - 256 ГБ, приложения ставятся через NTNet.
 */
#define SYNTH_SYSTEM_STORAGE 256

/datum/action/innate/synth_system
	name = "Система"
	desc = "Открыть системный монитор синтетика."
	check_flags = AB_CHECK_CONSCIOUS
	required_mobility_flags = NONE
	icon_icon = 'icons/mob/actions/actions_AI.dmi'
	button_icon_state = "ai_core"
	background_icon_state = "bg_tech_blue"

	var/list/installed_apps = list()
	var/datum/computer_file/program/downloading_app
	var/download_completion = 0
	var/download_start_time = 0
	var/download_speed = 1
	var/download_error = ""
	var/obj/item/modular_computer/synth_internal/virtual_computer

/datum/action/innate/synth_system/Destroy()
	QDEL_LIST(installed_apps)
	QDEL_NULL(downloading_app)
	QDEL_NULL(virtual_computer)
	return ..()

/datum/action/innate/synth_system/proc/ensure_virtual_computer()
	if(virtual_computer && !QDELETED(virtual_computer))
		return virtual_computer
	if(!ishuman(owner))
		return null
	var/mob/living/carbon/human/H = owner
	virtual_computer = new(H, H)
	// Кард-слот читает ID напрямую из слота ID владельца.
	var/obj/item/computer_hardware/card_slot/synth_internal/card = new(virtual_computer)
	card.holder = virtual_computer
	card.forceMove(virtual_computer)
	virtual_computer.all_components[MC_CARD] = card
	return virtual_computer

/datum/action/innate/synth_system/Activate()
	ui_interact(owner)

/datum/action/innate/synth_system/ui_host(mob/user)
	return owner

/datum/action/innate/synth_system/ui_state(mob/user)
	if(isprotean(owner))
		return GLOB.protean_internal_state
	return ..()

/datum/action/innate/synth_system/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "SynthSystem", name)
		ui.open()

// Монитор работает с конкретным установленным модулем, включая пересаженный.
/datum/action/innate/synth_system/proc/get_radio_organ()
	var/mob/living/carbon/body = astype(owner, /mob/living/carbon)
	var/obj/item/organ/synthetic_radio/module = body?.getorganslot(ORGAN_SLOT_SYNTH_RADIO)
	if(istype(module) && !QDELETED(module) && module.owner == body)
		return module

/// Состояние встроенного радиомодуля: missing / broken / damaged / ok
/datum/action/innate/synth_system/proc/get_radio_status()
	var/obj/item/organ/synthetic_radio/O = get_radio_organ()
	if(!O)
		return "missing"
	if((O.organ_flags & ORGAN_FAILING) || O.damage >= O.maxHealth)
		return "broken"
	if(O.damage > 0 || (O.organ_flags & ORGAN_SYNTHETIC_EMP))
		return "damaged"
	return "ok"

/datum/action/innate/synth_system/proc/has_ntnet()
	if(!owner || owner.stat == DEAD)
		return FALSE
	var/status = get_radio_status()
	if(status != "ok" && status != "damaged")
		return FALSE
	return !!SSnetworks.station_network?.check_function(NTNET_SOFTWAREDOWNLOAD)

/datum/action/innate/synth_system/proc/get_used_storage()
	. = 0
	for(var/datum/computer_file/F in installed_apps)
		. += F.size
	if(downloading_app)
		. += download_completion

/datum/action/innate/synth_system/proc/find_installed_app(filename)
	for(var/datum/computer_file/program/P in installed_apps)
		if(P.filename == filename)
			return P

/datum/action/innate/synth_system/proc/advance_download()
	if(!downloading_app)
		return
	var/status = get_radio_status()
	if(status != "ok" && status != "damaged")
		QDEL_NULL(downloading_app)
		download_completion = 0
		download_error = "Встроенный радиомодуль недоступен - загрузка прервана."
		return
	if(!has_ntnet())
		QDEL_NULL(downloading_app)
		download_completion = 0
		download_error = "Нет подключения к NTNet - загрузка прервана."
		return
	download_completion = min(downloading_app.size, (world.time - download_start_time) / 10 * download_speed)
	if(download_completion < downloading_app.size)
		return
	var/datum/computer_file/program/P = downloading_app
	downloading_app = null
	download_completion = 0
	if(get_used_storage() + P.size > SYNTH_SYSTEM_STORAGE)
		qdel(P)
		download_error = "Недостаточно места во внутренней памяти."
		return
	installed_apps += P
	download_error = ""

/datum/action/innate/synth_system/proc/begin_app_download(filename)
	if(downloading_app || !has_ntnet())
		return FALSE
	var/datum/computer_file/program/P = SSnetworks.station_network?.find_ntnet_file_by_name(filename)
	if(!istype(P) || !P.available_on_ntnet || P.available_on_syndinet || istype(P, /datum/computer_file/program/messenger))
		return FALSE
	if(find_installed_app(P.filename))
		return FALSE
	if(get_used_storage() + P.size > SYNTH_SYSTEM_STORAGE)
		download_error = "Недостаточно места во внутренней памяти."
		return FALSE
	downloading_app = P.clone()
	if(!downloading_app)
		return FALSE
	download_start_time = world.time
	download_completion = 0
	// Скорость зависит от качества приёма NTNet.
	download_speed = SSnetworks.station_network.check_function() ? 2 : 1
	download_error = ""
	return TRUE

/datum/action/innate/synth_system/ui_data(mob/user)
	var/list/data = list()
	var/mob/living/carbon/human/H = owner
	data["name"] = H ? H.real_name : (owner ? owner.name : "Неизвестно")
	data["species"] = H?.dna?.species?.name
	data["station_time"] = STATION_TIME_TIMESTAMP("hh:mm:ss", world.time)
	data["online"] = owner && owner.stat == CONSCIOUS

	// NTNet и внутренняя память
	data["ntnet_connected"] = has_ntnet()
	advance_download()
	var/used = 0
	for(var/datum/computer_file/F in installed_apps)
		used += F.size
	data["disk_size"] = SYNTH_SYSTEM_STORAGE
	data["disk_used"] = used
	data["disk_free"] = SYNTH_SYSTEM_STORAGE - used - (downloading_app ? download_completion : 0)
	data["download_error"] = download_error
	if(downloading_app)
		data["downloading"] = TRUE
		data["downloadname"] = downloading_app.filedesc
		data["downloadfilename"] = downloading_app.filename
		data["downloadsize"] = downloading_app.size
		data["downloadcompletion"] = download_completion
		data["downloadspeed"] = download_speed
	else
		data["downloading"] = FALSE

	data["categories"] = list(PROGRAM_CATEGORY_CREW, PROGRAM_CATEGORY_ENGI, PROGRAM_CATEGORY_ROBO, PROGRAM_CATEGORY_SUPL, PROGRAM_CATEGORY_MISC, PROGRAM_CATEGORY_SCIENCE, PROGRAM_CATEGORY_SECURITY, PROGRAM_CATEGORY_GAMES)
	data["programs"] = list()
	for(var/datum/computer_file/program/P in SSnetworks.station_network?.available_station_software)
		if(!istype(P) || !P.available_on_ntnet || P.available_on_syndinet || istype(P, /datum/computer_file/program/messenger))
			continue
		data["programs"] += list(list(
			"filename" = P.filename,
			"filedesc" = P.filedesc,
			"fileinfo" = P.extended_desc,
			"icon" = P.program_icon,
			"category" = P.category,
			"size" = P.size,
			"installed" = !!find_installed_app(P.filename),
		))
	data["installed_apps"] = list()
	for(var/datum/computer_file/program/P in installed_apps)
		data["installed_apps"] += list(list(
			"filename" = P.filename,
			"filedesc" = P.filedesc,
			"icon" = P.program_icon,
			"size" = P.size,
		))

	var/status = get_radio_status()
	data["radio_status"] = status
	data["radio_present"] = (status == "ok" || status == "damaged")
	switch(status)
		if("missing")
			data["radio_message"] = "Модуль встроенного радио не установлен."
		if("broken")
			data["radio_message"] = "Встроенное радио сломано: связь недоступна. Требуется ремонт или замена модуля."
		if("damaged")
			data["radio_message"] = "Встроенное радио повреждено: возможны помехи и искажения связи."
		else
			data["radio_message"] = "Встроенное радио исправно."

	var/obj/item/organ/synthetic_radio/O = get_radio_organ()
	var/obj/item/radio/internal/synthetic/R = O?.radio
	if(R && QDELETED(R))
		R = null
	if(R && data["radio_present"])
		data["on"] = R.on
		data["frequency"] = R.frequency
		data["minFrequency"] = R.freerange ? MIN_FREE_FREQ : MIN_FREQ
		data["maxFrequency"] = R.freerange ? MAX_FREE_FREQ : MAX_FREQ
		data["listening"] = R.listening
		data["broadcasting"] = R.broadcasting
		data["command"] = R.command
		data["useCommand"] = R.use_command
		data["freqlock"] = R.freqlock
		data["subspace"] = R.subspace_transmission
		data["jammed"] = R.is_jammed()
		data["channels"] = list()
		for(var/channel in R.channels)
			data["channels"][channel] = R.channels[channel] & R.FREQ_LISTENING
		data["keys"] = list()
		for(var/obj/item/encryptionkey/K in R.keyslots)
			var/list/tokens = list()
			for(var/ch in K.channels)
				var/token = GLOB.channel_tokens[ch]
				if(token)
					tokens += token
			if(K.translate_binary && GLOB.channel_tokens[MODE_BINARY])
				tokens += GLOB.channel_tokens[MODE_BINARY]
			data["keys"] += list(list(
				"name" = K.name,
				"desc" = K.desc,
				"icon" = icon2base64html(K, sourceonly = TRUE),
				"tokens" = tokens.Join(", "),
			))
	return data

/datum/action/innate/synth_system/ui_act(action, params, datum/tgui/ui)
	if(..())
		return TRUE
	var/mob/living/carbon/human/H = owner
	if(!H)
		return FALSE
	switch(action)
		if("app_download")
			if(!has_ntnet())
				download_error = "Нет подключения к NTNet."
			else
				begin_app_download(params["filename"])
			return TRUE
		if("app_cancel")
			QDEL_NULL(downloading_app)
			download_completion = 0
			return TRUE
		if("app_run")
			var/datum/computer_file/program/P = find_installed_app(params["filename"])
			if(!P || !P.tgui_id)
				download_error = "У этого приложения нет интерфейса."
				return TRUE
			var/obj/item/modular_computer/synth_internal/VC = ensure_virtual_computer()
			if(!VC)
				return TRUE
			for(var/datum/computer_file/program/Inst in installed_apps)
				if(!(Inst in VC.stored_files))
					VC.stored_files += Inst
				Inst.computer = VC
			if(VC.active_program && VC.active_program != P)
				VC.active_program.kill_program(TRUE)
			VC.active_program = P
			if(!P.run_program(owner))
				return TRUE
			P.ui_interact(owner)
			return TRUE
		if("app_uninstall")
			var/datum/computer_file/program/P = find_installed_app(params["filename"])
			if(P && !P.undeletable)
				if(virtual_computer && virtual_computer.active_program == P)
					virtual_computer.active_program = null
				if(virtual_computer && !QDELETED(virtual_computer))
					virtual_computer.remove_file(P)
				installed_apps -= P
				qdel(P)
			return TRUE
		if("app_clear_error")
			download_error = ""
			return TRUE
		if("radio_power", "command", "frequency", "listen", "broadcast", "channel", "amplify", "subspace")
			var/status = get_radio_status()
			if(status != "ok" && status != "damaged")
				return TRUE
			var/obj/item/organ/synthetic_radio/O = get_radio_organ()
			var/obj/item/radio/internal/synthetic/R = O?.radio
			if(!R || QDELETED(R))
				return TRUE
			if(action == "radio_power")
				R.on = !R.on
				return TRUE
			// Без проверки разрешения любой синтетик смог бы включить громкоговоритель.
			if(action == "command" && !R.command)
				return TRUE
			return R.ui_act(action, params, ui)
	return FALSE

/**
 * Виртуальный вычислитель для запуска приложений, установленных в голове синтетика.
 * Не показывается в инвентаре, живёт внутри владельца экшена.
 */
/obj/item/modular_computer/synth_internal
	name = "внутренний вычислитель"
	desc = "Вычислитель, встроенный в корпус синтетика."
	icon_state = ""
	item_flags = ABSTRACT | DROPDEL
	display_overlays = FALSE
	show_program_icon = FALSE
	device_theme = "ntos_synth"
	hardware_flag = PROGRAM_PDA
	long_ranged = TRUE
	looping_sound = FALSE
	enabled = TRUE
	screen_on = TRUE
	max_capacity = SYNTH_SYSTEM_STORAGE
	var/mob/living/carbon/human/synth_owner

/obj/item/modular_computer/synth_internal/Initialize(mapload, mob/living/carbon/human/owner_mob)
	physical = owner_mob
	synth_owner = owner_mob
	. = ..()
	if(owner_mob)
		forceMove(owner_mob)
	var/obj/item/computer_hardware/sensorpackage/sensors = new(src)
	sensors.holder = src
	sensors.forceMove(src)
	all_components[MC_SENSORS] = sensors

/obj/item/modular_computer/synth_internal/Destroy()
	synth_owner = null
	return ..()

/obj/item/modular_computer/synth_internal/install_default_programs()
	return

/// Питается внутренним запасом синтетика, поэтому не отключается на первом тике.
/obj/item/modular_computer/synth_internal/use_power(amount = 0)
	if(!synth_owner || synth_owner.stat == DEAD)
		return FALSE
	var/result = SEND_SIGNAL(synth_owner, COMSIG_CARBON_POWER_DEVICE, src)
	return (result & COMPONENT_POWER_TRANSFERRED) && !(result & COMPONENT_POWER_REJECTED)

/obj/item/modular_computer/synth_internal/get_ntnet_status(specific_action = 0)
	if(synth_owner)
		for(var/datum/action/innate/synth_system/S in synth_owner.actions)
			if(S.has_ntnet())
				return 3
	return FALSE

/obj/item/modular_computer/synth_internal/kill_program(forced = FALSE)
	if(active_program)
		active_program.kill_program(forced)
		active_program = null

/obj/item/modular_computer/synth_internal/ui_state(mob/user)
	if(isprotean(synth_owner))
		return GLOB.protean_internal_state
	return ..()

/obj/item/modular_computer/synth_internal/ui_status(mob/user, datum/ui_state/state)
	if(isprotean(synth_owner))
		return GLOB.protean_internal_state.can_use_topic(synth_owner, user)
	return ..()

/// Кард-слот, синхронизированный с картой в слоте ID владельца синтетика.
/obj/item/computer_hardware/card_slot/synth_internal
	device_type = MC_CARD

/obj/item/computer_hardware/card_slot/synth_internal/GetID()
	var/obj/item/modular_computer/synth_internal/C = holder
	if(!C?.synth_owner)
		return null
	var/obj/item/id_slot = C.synth_owner.get_item_by_slot(ITEM_SLOT_ID)
	if(!id_slot)
		return null
	var/obj/item/card/id/card = id_slot.GetID()
	if(!card && istype(id_slot, /obj/item/card/id))
		card = id_slot
	return card

/obj/item/computer_hardware/card_slot/synth_internal/GetAccess()
	var/obj/item/card/id/card = GetID()
	return card?.GetAccess()

/datum/species/proc/give_synth_system(mob/living/carbon/C)
	if(!ishuman(C))
		return
	var/mob/living/carbon/human/H = C
	// Protean не имеет TRAIT_ROBOTIC_ORGANISM, но получил радиомодуль синтетиков: ему тоже нужен системный монитор.
	if(!isrobotic(H) && !(SEND_SIGNAL(H, COMSIG_CARBON_RADIO_CAPABILITIES) & COMPONENT_RADIO_INSTALLED))
		return
	for(var/datum/action/innate/synth_system/existing in H.actions)
		return
	grant_species_action(H, /datum/action/innate/synth_system, H)

/datum/species/proc/clear_synth_system(mob/living/carbon/C)
	if(!ishuman(C))
		return
	var/mob/living/carbon/human/H = C
	for(var/datum/action/innate/synth_system/action in species_actions)
		if(action.owner == H)
			action.Remove(H)
		qdel(action)
		return
// BLUEMOON ADD END

/datum/species/ipc
	name = "I.P.C."
	id = SPECIES_IPC
	say_mod = "beeps"
	default_color = "00FF00"
	blacklisted = 0
	sexes = 0
	inherent_traits = SPECIES_IPC_TRAITS
	species_traits = list(MUTCOLORS,NOEYES,NOTRANSSTING,HAS_FLESH,HAS_BONE,HAIR,FACEHAIR,ROBOTIC_LIMBS)
	hair_alpha = 255
	inherent_biotypes = MOB_ROBOTIC|MOB_HUMANOID
	mutant_bodyparts = list("ipc_screen" = "Blank", "deco_wings" = "None", "ipc_antenna" = "None", "mam_tail" = "None", "mam_ears" = "None", "horns" = "None")
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/ipc
	gib_types = SPECIES_IPC_GIB_TYPES

	organ_layout = list(
		BODY_ZONE_HEAD = list(
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/ipc),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears/ipc),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/robot/ipc),
			),
			ORGAN_SLOT_SYNTH_RADIO = new /datum/organ_socket/organ(/obj/item/organ/synthetic_radio, regenerates = FALSE),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart/ipc),
			ORGAN_SLOT_LUNGS = new /datum/organ_socket/organ(/obj/item/organ/lungs/ipc),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/ipc),
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/consciousness/posibrain,
			ORGAN_SLOT_POWER_CELL = new /datum/organ_socket/item/cell/equipped/main,
		),
		BODY_ZONE_L_ARM = list(
			ORGAN_SLOT_LEFT_ARM_AUG = new /datum/organ_socket/organ(/obj/item/organ/cyberimp/arm/power_cord, regenerates = FALSE),
		),
	)
// BLUEMOON ADD START
	punchdamagelow = 5 // больше среднего урона с руки, чем у людей
	minimal_damage_threshold = 5 // слабый удар кулаком не наносит повреждений - по сути, баллон и более половины ударов кулаком всё ещё сильнее
// BLUEMOON ADD END

	coldmod = 0.5
	heatmod = 1.2
	cold_offset = SYNTH_COLD_OFFSET	//Can handle pretty cold environments, but it's still a slightly bad idea if you enter a room thats full of near-absolute-zero gas
	blacklisted_quirks = SPECIES_IPC_BLACKLISTED_QUIRKS
	balance_point_values = TRUE

	exotic_bloodtype = "HF" // BLUEMOON EDIT - было "S"
	exotic_blood_color = BLOOD_COLOR_OIL
	species_category = SPECIES_CATEGORY_ROBOT
	wings_icons = SPECIES_WINGS_ROBOT

	family_heirlooms = list(
		// Gives a broken powercell for flavor text!
		/obj/item/stock_parts/cell/family
	)

	languagewhitelist = list("Encoded Audio Language")
	var/has_ipc_controls = TRUE

/datum/species/ipc/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	if(isipcperson(C))
		RegisterSignal(C, COMSIG_CARBON_SYSTEM_SHUTDOWN, PROC_REF(show_shutdown_screen))
		if(has_ipc_controls)
			grant_species_action(C, /datum/action/innate/monitor_change)
			grant_species_action(C, /datum/action/innate/ipc_designation)
		attach_synth_interface(C)
	. = ..()
	if(!is_active_on(C))
		return
	give_synth_system(C)

/datum/species/ipc/on_species_loss(mob/living/carbon/human/C, datum/species/new_species, pref_load)
	UnregisterSignal(C, COMSIG_CARBON_SYSTEM_SHUTDOWN)
	clear_synth_system(C)
	// Экран и обозначение снимаются после монитора, до отключения интерфейса.
	remove_species_actions()
	detach_synth_interface(C)
	return ..()

/datum/species/ipc/proc/show_shutdown_screen(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	if(is_active_on(body) && ishuman(body))
		body.dna.features["ipc_screen"] = "BSOD"
		body.update_body()

/datum/species/ipc/spec_updatehealth(mob/living/carbon/human/H)
	clear_synth_clone_damage(H)

/datum/action/innate/monitor_change
	name = "Screen Change"
	check_flags = AB_CHECK_CONSCIOUS
	icon_icon = 'icons/mob/actions/actions_silicon.dmi'
	button_icon_state = "drone_vision"

/datum/action/innate/monitor_change/Activate()
	var/mob/living/carbon/human/body = owner
	if(!istype(body) || !body.client || !IsAvailable())
		return
	var/client/player = body.client
	var/datum/species/species = body.dna?.species
	var/screen = tgui_input_list(body, "Выберите экран персонажа.", "Изображение на мониторе", GLOB.ipc_screens_list)
	if(QDELETED(src) || owner != body || !species?.is_active_on(body) || !player || body.client != player || !IsAvailable() || !(screen in GLOB.ipc_screens_list))
		return
	body.dna.features["ipc_screen"] = screen
	body.update_body()

/datum/action/innate/ipc_designation
	name = "Set Designation"
	check_flags = AB_CHECK_CONSCIOUS
	icon_icon = 'icons/mob/actions/actions_silicon.dmi'
	button_icon_state = "drone_vision"

	var/pending = FALSE
	var/prompt_timer
	var/client/prompt_user

/datum/action/innate/ipc_designation/Grant(mob/grant_to)
	var/mob/previous = owner
	. = ..()
	if(owner && owner != previous)
		RegisterSignal(owner, COMSIG_CARBON_REQUEST_DESIGNATION, PROC_REF(on_request))
		RegisterSignal(owner, COMSIG_MOB_CLIENT_LOGIN, PROC_REF(on_login))
		RegisterSignal(owner, COMSIG_MOB_CLIENT_LOGOUT, PROC_REF(on_logout))

/datum/action/innate/ipc_designation/Remove(mob/remove_from)
	if(owner && owner == remove_from)
		UnregisterSignal(owner, list(COMSIG_CARBON_REQUEST_DESIGNATION, COMSIG_MOB_CLIENT_LOGIN, COMSIG_MOB_CLIENT_LOGOUT))
		cancel_prompt()
		pending = FALSE
	return ..()

/datum/action/innate/ipc_designation/proc/on_request(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	if(!QDELETED(src) && owner == body)
		pending = TRUE
		schedule_prompt()

/datum/action/innate/ipc_designation/proc/on_login(mob/body)
	SIGNAL_HANDLER
	if(!QDELETED(src) && owner == body && pending)
		schedule_prompt()

/datum/action/innate/ipc_designation/proc/on_logout(mob/body)
	SIGNAL_HANDLER
	if(owner == body)
		cancel_prompt()

/datum/action/innate/ipc_designation/proc/cancel_prompt()
	if(prompt_timer)
		deltimer(prompt_timer)
		prompt_timer = null
	prompt_user = null

/datum/action/innate/ipc_designation/proc/schedule_prompt()
	if(owner?.client && !prompt_timer && !prompt_user)
		prompt_timer = addtimer(CALLBACK(src, PROC_REF(Activate)), 1 SECONDS, TIMER_STOPPABLE)

/datum/action/innate/ipc_designation/Activate()
	var/mob/living/carbon/human/body = owner
	if(prompt_user || !istype(body) || !body.client)
		return
	cancel_prompt()
	if(!pending)
		to_chat(body, span_notice("Обозначение уже установлено."))
		return
	if(!IsAvailable())
		return
	var/client/player = body.client
	var/datum/species/species = body.dna?.species
	var/datum/mind/identity = body.mind
	prompt_user = player
	var/answer = tgui_input_text(body, "Выберите обозначение синтетика.", "Обозначение", max_length = MAX_NAME_LEN, encode = TRUE)
	if(QDELETED(src) || !player || prompt_user != player)
		return
	prompt_user = null
	if(!answer || !pending || owner != body || !species?.is_active_on(body) || body.client != player || body.mind != identity || !IsAvailable())
		return
	var/new_name = reject_bad_name(answer, TRUE)
	if(!new_name)
		return
	pending = FALSE
	body.fully_replace_character_name(body.real_name, new_name)
	if(!QDELETED(body) && body.dna)
		body.dna.real_name = new_name
		to_chat(body, span_notice("Обозначение установлено. Теперь вы [new_name]."))
