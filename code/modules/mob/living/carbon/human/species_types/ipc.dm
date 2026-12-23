/datum/species/proc/give_synth_battery(mob/living/carbon/C)
	if(!ishuman(C))
		return
	var/mob/living/carbon/human/H = C
	if(!isrobotic(H) || H.synth_battery)
		return
	var/cell_type = /obj/item/stock_parts/cell/super
	var/area/spawn_area = get_area(H)
	if(istype(spawn_area, /area/centcom/holding/shootingrange))
		cell_type = /obj/item/stock_parts/cell/infinite
	H.install_synth_battery(new cell_type(H), null, TRUE)

/datum/species/proc/clear_synth_battery(mob/living/carbon/C)
	if(!ishuman(C))
		return
	var/mob/living/carbon/human/H = C
	QDEL_NULL(H.synth_battery)
	H.set_nutrition(0)
	H.battery_panel_open = FALSE

/datum/species/proc/give_synth_radio(mob/living/carbon/C)
	if(!ishuman(C))
		return
	var/mob/living/carbon/human/H = C
	if(!isrobotic(H))
		return
	var/obj/item/organ/synthetic_radio/R = H.getorganslot(ORGAN_SLOT_SYNTH_RADIO)
	if(R)
		H.synth_radio = R.radio
		return
	R = new /obj/item/organ/synthetic_radio()
	R.Insert(H)

/datum/species/proc/clear_synth_radio(mob/living/carbon/C)
	if(!ishuman(C))
		return
	var/mob/living/carbon/human/H = C
	var/obj/item/organ/synthetic_radio/R = H.getorganslot(ORGAN_SLOT_SYNTH_RADIO)
	QDEL_NULL(R)
	if(H.synth_radio)
		for(var/obj/item/encryptionkey/K in H.synth_radio.keyslots)
			K.forceMove(get_turf(H))
		QDEL_NULL(H.synth_radio)
	H.synth_head_panel_open = FALSE

/datum/species/proc/migrate_synth_headset_keys(mob/living/carbon/C)
	if(!ishuman(C))
		return
	var/mob/living/carbon/human/H = C
	if(!H.synth_radio)
		return
	for(var/slot in list(H.ears, H.ears_extra))
		var/obj/item/radio/headset/HS = slot
		if(!istype(HS))
			continue
		// BLUEMOON ADD - громкоговоритель доступен только если он был у стартовой гарнитуры
		if(HS.command)
			H.synth_radio.command = TRUE
			H.synth_radio.commandspan = HS.commandspan
		if(HS.use_command)
			H.synth_radio.use_command = TRUE
		for(var/obj/item/encryptionkey/K in list(HS.keyslot, HS.keyslot2))
			if(!K)
				continue
			var/duplicate = FALSE
			for(var/obj/item/encryptionkey/existing in H.synth_radio.keyslots)
				if(existing.type == K.type)
					duplicate = TRUE
					break
			if(duplicate)
				continue
			K.forceMove(H)
			H.synth_radio.keyslots += K
		HS.keyslot = null
		HS.keyslot2 = null
		if(H.ears == HS)
			H.ears = null
		if(H.ears_extra == HS)
			H.ears_extra = null
		qdel(HS)
		H.update_inv_ears()
		H.update_inv_ears_extra()
	H.synth_radio.recalculateChannels()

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

/// Орган радио: сначала по слоту, затем через кэш радио (защита от рассинхрона)
/datum/action/innate/synth_system/proc/get_radio_organ()
	if(!ishuman(owner))
		return null
	var/mob/living/carbon/human/H = owner
	var/obj/item/organ/synthetic_radio/O = H.getorganslot(ORGAN_SLOT_SYNTH_RADIO)
	if(O && !QDELETED(O))
		return O
	var/obj/item/radio/internal/synthetic/R = H.synth_radio
	if(R && !QDELETED(R) && R.organ && !QDELETED(R.organ))
		return R.organ
	return null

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

	// Встроенная гарнитура: состояние берём из органа, а не из кэша H.synth_radio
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
	if(!R || QDELETED(R))
		R = H?.synth_radio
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
				R = H.synth_radio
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
	// У Protean нет батареи синтетика: вычислитель питается от его наномассы, как встроенный ПДА.
	if(isprotean(synth_owner))
		return TRUE
	if(synth_owner.nutrition > 0.1)
		synth_owner.nutrition -= 0.1
		return TRUE
	var/obj/item/stock_parts/cell/cell = synth_owner.synth_battery
	if(cell && cell.charge > 0)
		cell.use(1)
		return TRUE
	return FALSE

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
	if(!isrobotic(H) && !H.synth_radio)
		return
	for(var/datum/action/innate/synth_system/existing in H.actions)
		return
	var/datum/action/innate/synth_system/action = new(H)
	action.Grant(H)

/datum/species/proc/clear_synth_system(mob/living/carbon/C)
	if(!ishuman(C))
		return
	var/mob/living/carbon/human/H = C
	// Манекен превью может уже терять actions во время qdel - не дёргаем null.Copy().
	for(var/datum/action/innate/synth_system/action in H.actions?.Copy())
		action.Remove(H)
		qdel(action)
// BLUEMOON ADD END

/datum/species/ipc
	name = "I.P.C."
	id = SPECIES_IPC
	say_mod = "beeps"
	default_color = "00FF00"
	blacklisted = 0
	sexes = 0
	inherent_traits = list(TRAIT_EASYDISMEMBER,TRAIT_LIMBATTACHMENT,TRAIT_NO_PROCESS_FOOD, TRAIT_ROBOTIC_ORGANISM, TRAIT_RESISTLOWPRESSURE, TRAIT_NOBREATH, TRAIT_AUXILIARY_LUNGS, TRAIT_VIRUSIMMUNE, TRAIT_RESISTCOLD, TRAIT_NOTHIRST) // BLUEMOON ADD - добавлены TRAIT_VIRUSIMMUNE, TRAIT_RESISTCOLD, TRAIT_NOTHIRST
	species_traits = list(MUTCOLORS,NOEYES,NOTRANSSTING,HAS_FLESH,HAS_BONE,HAIR,FACEHAIR,ROBOTIC_LIMBS)
	hair_alpha = 255
	inherent_biotypes = MOB_ROBOTIC|MOB_HUMANOID
	mutant_bodyparts = list("ipc_screen" = "Blank", "deco_wings" = "None", "ipc_antenna" = "None", "mam_tail" = "None", "mam_ears" = "None", "horns" = "None")
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/ipc
	gib_types = list(/obj/effect/gibspawner/ipc, /obj/effect/gibspawner/ipc/bodypartless)

// BLUEMOON ADD START
	punchdamagelow = 5 // больше среднего урона с руки, чем у людей
	minimal_damage_threshold = 5 // слабый удар кулаком не наносит повреждений - по сути, баллон и более половины ударов кулаком всё ещё сильнее
// BLUEMOON ADD END

	coldmod = 0.5
	heatmod = 1.2
	cold_offset = SYNTH_COLD_OFFSET	//Can handle pretty cold environments, but it's still a slightly bad idea if you enter a room thats full of near-absolute-zero gas
	blacklisted_quirks = list(/datum/quirk/coldblooded, /datum/quirk/bloodfledge) // BLUEMOON ADD - добавлен квирк кровопийцы в исключение, т.к. кровь мешает питанию через энергию
	balance_point_values = TRUE

	//Just robo looking parts.
	mutant_heart = /obj/item/organ/heart/ipc
	mutantlungs = /obj/item/organ/lungs/ipc
	mutantliver = /obj/item/organ/liver/ipc
	mutantstomach = /obj/item/organ/stomach/ipc
	mutanteyes = /obj/item/organ/eyes/ipc
	mutantears = /obj/item/organ/ears/ipc
	mutanttongue = /obj/item/organ/tongue/robot/ipc
	mutant_brain = /obj/item/organ/brain/ipc
	mutantappendix = null // BLUEMOON REMOVAL - у синтетиков нет аппендикса

	//special cybernetic organ for getting power from apcs
	mutant_organs = list(/obj/item/organ/cyberimp/arm/power_cord, /obj/item/organ/synthetic_radio)

	exotic_bloodtype = "HF" // BLUEMOON EDIT - было "S"
	exotic_blood_color = BLOOD_COLOR_OIL
	species_category = SPECIES_CATEGORY_ROBOT
	wings_icons = SPECIES_WINGS_ROBOT

	family_heirlooms = list(
		// Gives a broken powercell for flavor text!
		/obj/item/stock_parts/cell/family
	)

	var/datum/action/innate/monitor_change/screen
	var/datum/action/innate/ipc_designation/designation
	languagewhitelist = list("Encoded Audio Language") //Skyrat change - species language whitelist

/datum/species/ipc/on_species_gain(mob/living/carbon/human/C)
	if(isipcperson(C))
		if(!screen)
			screen = new
		screen.Grant(C)
		if(!designation)
			designation = new
		designation.Grant(C)
		var/datum/component/neural_interface/interface = C.LoadComponent(/datum/component/neural_interface)
		interface.AddSource("SPECIES")
	..()
	give_synth_battery(C)
	give_synth_radio(C)
	give_synth_system(C)

/datum/species/ipc/on_species_loss(mob/living/carbon/human/C)
	clear_synth_battery(C)
	clear_synth_radio(C)
	clear_synth_system(C)
	if(screen)
		screen.Remove(C)
	if(designation)
		designation.Remove(C)

	var/datum/component/neural_interface/interface = C.LoadComponent(/datum/component/neural_interface)
	interface?.RemoveSource("SPECIES")
	..()

/datum/species/ipc/spec_updatehealth(mob/living/carbon/human/H)
	if(H.getCloneLoss() > 0)
		H.setCloneLoss(0, TRUE)

/mob/living/carbon/human
	var/ipc_name_pending = FALSE

/datum/action/innate/monitor_change
	name = "Screen Change"
	check_flags = AB_CHECK_CONSCIOUS
	icon_icon = 'icons/mob/actions/actions_silicon.dmi'
	button_icon_state = "drone_vision"

/datum/action/innate/monitor_change/Activate()
	var/mob/living/carbon/human/H = owner
	var/new_ipc_screen = input(usr, "Choose your character's screen:", "Monitor Display") as null|anything in GLOB.ipc_screens_list
	if(!new_ipc_screen)
		return
	H.dna.features["ipc_screen"] = new_ipc_screen
	H.update_body()

/datum/action/innate/ipc_designation
	name = "Set Designation"
	check_flags = AB_CHECK_CONSCIOUS
	icon_icon = 'icons/mob/actions/actions_silicon.dmi'
	button_icon_state = "drone_vision"

/datum/action/innate/ipc_designation/Activate()
	var/mob/living/carbon/human/H = owner
	H.ipc_prompt_designation()

/mob/living/carbon/human/proc/ipc_prompt_designation(force = FALSE)
	if(!isipcperson(src))
		return FALSE
	if(!ipc_name_pending && !force)
		to_chat(src, "<span class='notice'>Your designation is already set.</span>")
		return FALSE

	var/default_name = ipc_name_pending ? "" : real_name
	var/new_name = reject_bad_name(stripped_input(src, "Choose your synthetic designation.", "Synthetic Designation", default_name, MAX_NAME_LEN), TRUE)
	if(!new_name)
		return FALSE

	fully_replace_character_name(real_name, new_name)
	if(dna)
		dna.real_name = new_name
	ipc_name_pending = FALSE
	to_chat(src, "<span class='notice'>Designation set to [new_name].</span>")
	return TRUE
