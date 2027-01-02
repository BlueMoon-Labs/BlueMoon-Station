/// Конструктор синтетиков. Занимает два тайла (машина + filler восточнее), спрайт
/// используется тот же, что и у мех-фабрикатора: fabricator / fabricator_ani / fabricator_load.
/obj/machinery/synth_constructor
	name = "конструктор синтетиков"
	desc = "Роботизированная люлька для сборки шасси синтетика с позитронным мозгом или ММИ."
	icon = 'icons/mecha/mech_fab.dmi'
	icon_state = "fabricator"
	density = TRUE
	use_power = IDLE_POWER_USE
	idle_power_usage = 15
	active_power_usage = 1500
	circuit = /obj/item/circuitboard/machine/synth_constructor
	// Спрайт 64x32 - сдвигаем его так, чтобы он занимал ровно два тайла.
	pixel_x = 16

	var/datum/synth_assembly/active_assembly
	/// Сколько синтетиков собрано на этой машине.
	var/assemblies_built = 0
	/// Четырёхзначный идентификатор текущей сборки.
	var/assembly_id = "0000"
	/// Серийный номер для маркировочной татуировки.
	var/assembly_serial = "000000"
	/// Кэш превью для tgui: base64 последнего собранного кадра и подпись входов, по
	/// которым он собран. Сборка превью - это полный манекен (set_species, шесть
	/// конечностей, гениталии, update_body) плюс getFlatIcon и icon2base64, в проде
	/// 130-250 мс синхронно. Раньше это делалось на КАЖДЫЙ ui_data - на каждое
	/// переключение вкладки и на каждый автообновляемый тик, пока окно открыто
	/// (раунд 10150: ~42 с блокировок только по Topic-ам этой машины).
	var/preview_cache_base64
	var/preview_cache_signature
	var/selected_body_size = RESIZE_DEFAULT_SIZE
	var/selected_screen
	var/stored_metal = 0
	var/stored_glass = 0
	var/stored_plastic = 0
	// Запас должен покрывать крупнейший шасси даже при максимальном размере тела.
	var/material_capacity = 200
	var/base_metal_cost = 70
	var/base_glass_cost = 30
	var/base_plastic_cost = 15
	var/base_assembly_time_seconds = 70
	var/assembly_part_tier = 1
	var/static/no_screen_option = "None"
	var/list/loaded_implants = list()

	/// Внешний вид: причёска, борода и местоимение применяются и к превью, и к готовому синтетику.
	var/selected_hair_style = "Bald"
	var/selected_facial_style = "Shaved"
	var/selected_gender = MALE

	/// Необязательная ячейка: если загружена, заменяет стандартную батарею синтетика.
	var/obj/item/stock_parts/cell/loaded_cell
	var/static/list/limb_style_icons = list(
		"standard" = 'icons/mob/augmentation/augments.dmi',
		"engineer" = 'icons/mob/augmentation/augments_engineer.dmi',
		"security" = 'icons/mob/augmentation/augments_security.dmi',
		"mining" = 'icons/mob/augmentation/augments_mining.dmi',
		"Talon" = 'icons/mob/augmentation/cosmetic_prosthetic/talon.dmi',
		"Nanotrasen" = 'icons/mob/augmentation/cosmetic_prosthetic/nanotrasen.dmi',
		"Veymed" = 'icons/mob/augmentation/cosmetic_prosthetic/veymed.dmi',
		"Grayson" = 'icons/mob/augmentation/cosmetic_prosthetic/grayson.dmi',
		"Cybersolutions" = 'icons/mob/augmentation/cosmetic_prosthetic/cybersolutions.dmi',
		"Morpheus" = 'icons/mob/augmentation/cosmetic_prosthetic/ipc/morpheus.dmi',
		"Bishop" = 'icons/mob/augmentation/cosmetic_prosthetic/ipc/bishop_ipc.dmi',
		"Bishop 2.0" = 'icons/mob/augmentation/cosmetic_prosthetic/ipc/bishop2_ipc.dmi',
		"Hephaestus" = 'icons/mob/augmentation/cosmetic_prosthetic/ipc/hephaestus_ipc.dmi',
		"Hephaestus 2.0" = 'icons/mob/augmentation/cosmetic_prosthetic/ipc/hephaestus2_ipc.dmi',
		"Shellguard" = 'icons/mob/augmentation/cosmetic_prosthetic/ipc/shellguard_ipc.dmi',
		"Ward" = 'icons/mob/augmentation/cosmetic_prosthetic/ipc/ward_ipc.dmi',
		"Xion" = 'icons/mob/augmentation/cosmetic_prosthetic/ipc/xion_ipc.dmi',
		"Xion 2.0" = 'icons/mob/augmentation/cosmetic_prosthetic/ipc/xion2_ipc.dmi',
		"Zeng-Hu" = 'icons/mob/augmentation/cosmetic_prosthetic/ipc/zenghu_ipc.dmi',
		"Mariinsky" = 'icons/mob/augmentation/cosmetic_prosthetic/ipc/mariinsky_ipc.dmi'
	)

	// Ключи совпадают с ID интерфейса. Анатомическую роль и гнёзда определяет устанавливаемая деталь.
	var/static/list/chassis_slots = list(
		BODY_ZONE_HEAD = list("type" = /obj/item/bodypart/head/robot/ipc, "label" = "Голова"),
		BODY_ZONE_CHEST = list("type" = /obj/item/bodypart/chest/robot/ipc, "label" = "Торс"),
		BODY_ZONE_L_ARM = list("type" = /obj/item/bodypart/l_arm/robot, "label" = "Левая рука", "optional" = TRUE),
		BODY_ZONE_R_ARM = list("type" = /obj/item/bodypart/r_arm/robot, "label" = "Правая рука", "optional" = TRUE),
		BODY_ZONE_L_LEG = list("type" = /obj/item/bodypart/l_leg/robot, "label" = "Левая нога", "optional" = TRUE),
		BODY_ZONE_R_LEG = list("type" = /obj/item/bodypart/r_leg/robot, "label" = "Правая нога", "optional" = TRUE),
	)
	var/static/list/organ_slots = list(
		"heart" = list("type" = /obj/item/organ/heart/ipc, "label" = "Гидравлический насос"),
		"lungs" = list("type" = /obj/item/organ/lungs/ipc, "label" = "Система охлаждения"),
		"liver" = list("type" = /obj/item/organ/liver/ipc, "label" = "Реагентный процессор"),
		"stomach" = list("type" = /obj/item/organ/biogenerator, "label" = "Биогенератор", "optional" = TRUE),
		"eyes" = list("type" = /obj/item/organ/eyes/ipc, "label" = "Оптический сенсорный блок"),
		"ears" = list("type" = /obj/item/organ/ears/ipc, "label" = "Аудиосенсорный блок"),
		"tongue" = list("type" = /obj/item/organ/tongue/robot/ipc, "label" = "Голосовой синтезатор"),
	)
	var/list/loaded_parts = list()
	var/obj/item/mmi/cognitive_core_part
	var/add_genitals = FALSE
	var/genital_has_cock = FALSE
	var/genital_has_balls = FALSE
	var/genital_has_vag = FALSE
	var/genital_has_womb = FALSE
	var/genital_has_breasts = FALSE
	var/genital_has_butt = FALSE
	var/genital_has_belly = FALSE
	var/genital_has_anus = FALSE
	var/genital_cock_length = COCK_SIZE_DEF
	var/genital_balls_size = BALLS_SIZE_DEF
	var/genital_breasts_size = BREASTS_SIZE_DEF
	var/genital_butt_size = BUTT_SIZE_DEF
	var/genital_belly_size = BELLY_SIZE_DEF
	var/genital_cock_shape = DEF_COCK_SHAPE
	var/genital_balls_shape = DEF_BALLS_SHAPE
	var/genital_vag_shape = DEF_VAGINA_SHAPE
	var/genital_breasts_shape = DEF_BREASTS_SHAPE
	var/genital_butt_shape = "Pair"
	var/genital_belly_shape = "Pair"
	var/genital_anus_shape = DEF_ANUS_SHAPE
	var/genital_cock_color = "FFFFFF"
	var/genital_balls_color = "FFFFFF"
	var/genital_vag_color = "FFFFFF"
	var/genital_breasts_color = "FFFFFF"
	var/genital_butt_color = "FFFFFF"
	var/genital_belly_color = "FFFFFF"
	var/genital_anus_color = "FFFFFF"
	var/list/obj/structure/filler/synth_constructor/fillers = list()

/obj/machinery/synth_constructor/proc/get_assembly_id()
	return "SN-" + assembly_id

/// Новый случайный идентификатор и серийный номер на каждую сборку.
/obj/machinery/synth_constructor/proc/roll_assembly_ids()
	assembly_id = add_leading(num2text(rand(1, 9999)), 4, "0")
	assembly_serial = add_leading(num2text(rand(0, 999999)), 6, "0")

/obj/machinery/synth_constructor/Initialize(mapload)
	roll_assembly_ids()
	selected_screen = get_default_screen()
	. = ..()
	create_fillers()
	update_icon()
	return .

/obj/machinery/synth_constructor/Destroy()
	QDEL_NULL(active_assembly)
	clear_fillers()
	// Родитель выгружает содержимое машины. Здесь освобождаем только свои ссылки.
	loaded_parts.Cut()
	loaded_implants.Cut()
	cognitive_core_part = null
	loaded_cell = null
	return ..()

/obj/machinery/synth_constructor/Exited(atom/movable/departing, atom/newloc)
	. = ..()
	if(QDELETED(src) || active_assembly?.installing)
		return
	if(departing == loaded_cell)
		loaded_cell = null
	else if(departing == cognitive_core_part)
		cognitive_core_part = null
	else if(departing in loaded_implants)
		loaded_implants -= departing
	else
		var/removed_id
		for(var/id in loaded_parts)
			if(loaded_parts[id] == departing)
				removed_id = id
				break
		if(!removed_id)
			return
		loaded_parts -= removed_id
	if(active_assembly)
		abort_assembly("Изменился набор загруженных деталей.")

/obj/machinery/synth_constructor/ui_interact(mob/user, datum/tgui/ui)
	. = ..()
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "SynthConstructor", src)
		ui.open()

/obj/machinery/synth_constructor/update_icon_state()
	. = ..()
	if(active_assembly)
		icon_state = "fabricator_ani"
		return
	if(panel_open)
		icon_state = "fabricator_load"
		return
	icon_state = "fabricator"

/obj/machinery/synth_constructor/ui_static_data(mob/user)
	var/list/data = list()
	data["screens"] = get_available_screens()
	data["default_screen"] = get_default_screen()
	data["limb_styles"] = get_limb_style_names()
	data["size_min"] = CONFIG_GET(number/body_size_min)
	data["size_max"] = CONFIG_GET(number/body_size_max)
	data["size_default"] = RESIZE_DEFAULT_SIZE
	data["hair_styles"] = sort_list(assoc_to_keys(GLOB.hair_styles_list))
	data["facial_styles"] = sort_list(assoc_to_keys(filter_facial_hair_by_species(GLOB.facial_hair_styles_list, null))) // Bluemoon EDIT
	data["gender_options"] = list(list("value" = MALE, "displayText" = "Он"), list("value" = FEMALE, "displayText" = "Она"))
	return data

/obj/machinery/synth_constructor/ui_data(mob/user)
	var/list/data = list()
	var/list/required_materials = get_required_materials()
	data["busy"] = !!active_assembly
	data["suggested_name"] = get_suggested_designation()
	data["suggested_first"] = get_suggested_name_part(TRUE)
	data["suggested_last"] = get_suggested_name_part(FALSE)
	data["selected_size"] = selected_body_size
	data["selected_screen"] = get_selected_screen()
	data["selected_hair"] = selected_hair_style
	data["selected_facial"] = selected_facial_style
	data["selected_gender"] = selected_gender
	data["assemblies_built"] = assemblies_built
	data["assembly_id"] = get_assembly_id()
	data["assembly_serial"] = assembly_serial
	data["cell_occupied"] = !!loaded_cell
	data["cell_name"] = loaded_cell ? loaded_cell.name : "Не установлена"
	data["cell_percent"] = loaded_cell ? round(loaded_cell.percent()) : 0
	data["mind_source"] = get_mind_source()
	data["stored_metal"] = stored_metal
	data["stored_glass"] = stored_glass
	data["stored_plastic"] = stored_plastic
	data["material_capacity"] = material_capacity
	data["required_metal"] = required_materials["metal"]
	data["required_glass"] = required_materials["glass"]
	data["required_plastic"] = required_materials["plastic"]
	data["estimated_time_seconds"] = get_assembly_time_seconds()
	data["assembly_progress"] = get_assembly_progress()
	data["assembly_remaining_seconds"] = get_assembly_remaining_seconds()
	data["assembly_status_text"] = get_assembly_status_text()
	data["assembly_part_tier"] = assembly_part_tier
	data["preinstalled_software"] = cognitive_core_part?.has_resident_intelligence() ? "Да" : "Нет"
	data["preview_icon"] = get_preview_icon_base64()
	data["implants"] = get_implant_data()
	data["genitals_enabled"] = add_genitals
	data["genital_options"] = get_genital_data()
	data["genital_size_options"] = get_genital_size_data()
	data["genital_color_options"] = get_genital_color_data()
	data["missing_optional_parts"] = get_missing_optional_parts()
	var/list/bodyparts = list()
	for(var/id in chassis_slots)
		var/list/slot = chassis_slots[id]
		bodyparts += list(get_slot_data(id, slot["label"], loaded_parts[id], optional = !!slot["optional"]))
	data["bodyparts"] = bodyparts
	var/list/organs = list(get_slot_data("cognitive_core", "Когнитивное ядро (грудь)", cognitive_core_part, get_cognitive_core_type(), optional = TRUE))
	for(var/id in organ_slots)
		var/list/slot = organ_slots[id]
		organs += list(get_slot_data(id, slot["label"], loaded_parts[id], optional = !!slot["optional"]))
	data["organs"] = organs
	var/list/problems = get_required_assembly_problems()
	data["issues"] = problems
	data["can_assemble"] = !LAZYLEN(problems)
	return data

/obj/machinery/synth_constructor/proc/get_slot_data(slot_id, label, obj/item/item, type_override, optional = FALSE)
	var/item_type = type_override
	if(!item_type && item)
		item_type = item.type
	var/style = null
	var/style_changeable = FALSE
	var/list/style_options = null
	if(item && (slot_id in chassis_slots))
		style = get_bodypart_style(item)
		style_changeable = TRUE
		style_options = get_bodypart_style_options(slot_id)
	return list(
		id = slot_id,
		label = label,
		occupied = !!item,
		optional = optional,
		name = item ? item.name : "Отсутствует",
		type = item_type,
		style = style,
		style_changeable = style_changeable,
		styles = style_options,
	)

/obj/machinery/synth_constructor/examine(mob/user)
	. = ..()
	. += span_notice("Запас стали: [stored_metal]/[material_capacity], стекла: [stored_glass]/[material_capacity], пластика: [stored_plastic]/[material_capacity].")

/obj/machinery/synth_constructor/proc/create_fillers()
	clear_fillers()
	var/turf/secondary_turf = get_step(src, EAST)
	if(!secondary_turf)
		return
	var/obj/structure/filler/synth_constructor/filler = new(secondary_turf)
	filler.parent = src
	fillers += filler

/obj/machinery/synth_constructor/proc/clear_fillers()
	for(var/obj/structure/filler/synth_constructor/filler in fillers)
		filler.parent = null
		qdel(filler)
	fillers.Cut()

/obj/machinery/synth_constructor/attackby(obj/item/user_item, mob/living/user, params)
	if(active_assembly)
		to_chat(user, span_warning("[src] уже собирает синтетика."))
		return TRUE

	if(default_deconstruction_screwdriver(user, "fabricator_load", "fabricator", user_item))
		update_icon()
		ui_close(user)
		return TRUE

	if(user_item.tool_behaviour == TOOL_WRENCH && panel_open)
		return ..()

	if(panel_open && default_deconstruction_crowbar(user_item))
		return TRUE

	if(panel_open)
		to_chat(user, span_warning("Закройте панель обслуживания перед загрузкой деталей."))
		return TRUE

	if(load_cell(user_item, user))
		return TRUE

	if(load_material(user_item, user))
		return TRUE

	if(load_implant(user_item, user))
		return TRUE

	if(insert_part(user_item, user))
		return TRUE

	return ..()

/obj/machinery/synth_constructor/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	if(!usr || !usr.canUseTopic(src))
		return TRUE
	add_fingerprint(usr)

	// Не даем подменять конфигурацию или выгружать детали посреди сборки.
	if(active_assembly || panel_open)
		to_chat(usr, span_warning("Дождитесь завершения сборки и закройте панель обслуживания [src]."))
		return TRUE

	switch(action)
		if("eject")
			var/slot_id = params["slot"]
			if(eject_slot(slot_id, usr))
				return TRUE

		if("eject_implant")
			if(!istext(params["implant"]))
				return TRUE
			var/obj/item/implant_item = locate(params["implant"]) in loaded_implants
			if(eject_implant(implant_item, usr))
				return TRUE

		if("eject_cell")
			eject_slot("cell", usr)
			return TRUE

		if("assemble")
			var/first_name = reject_bad_name(params["first_name"], TRUE)
			var/last_name = reject_bad_name(params["last_name"], TRUE)
			var/designation = first_name
			if(last_name)
				designation = first_name ? "[first_name] [last_name]" : last_name
			if(!designation)
				designation = get_suggested_designation()
			start_assembly(usr, designation, get_selected_screen())
			return TRUE

		if("set_size")
			var/new_size = text2num(params["size"])
			if(isnull(new_size))
				new_size = RESIZE_DEFAULT_SIZE
			selected_body_size = clamp(new_size, CONFIG_GET(number/body_size_min), CONFIG_GET(number/body_size_max))
			return TRUE

		if("set_screen")
			var/new_screen = params["screen"]
			if(new_screen in get_available_screens())
				selected_screen = new_screen
			else
				selected_screen = get_default_screen()
			return TRUE

		if("set_hair")
			selected_hair_style = sanitize_inlist("[params["style"]]", GLOB.hair_styles_list, "Bald")
			return TRUE

		if("set_facial")
			var/list/styles = filter_facial_hair_by_species(GLOB.facial_hair_styles_list, null) // Bluemoon ADD
			selected_facial_style = sanitize_inlist("[params["style"]]", styles, "Shaved") // Bluemoon EDIT
			return TRUE

		if("set_gender")
			var/new_gender = params["gender"]
			selected_gender = (new_gender == FEMALE) ? FEMALE : MALE
			return TRUE

		if("set_limb_style")
			var/slot_id = params["slot"]
			var/style = params["style"]
			set_bodypart_style(slot_id, style, usr)
			return TRUE

		if("toggle_genitals")
			add_genitals = !!text2num(params["enabled"])
			return TRUE

		if("set_genital_option")
			set_genital_option(params["option"], !!text2num(params["enabled"]))
			return TRUE

		if("set_genital_size")
			set_genital_size(params["size_id"], params["value"])
			return TRUE

		if("set_genital_color")
			prompt_genital_color(usr, params["color_id"])
			return TRUE

/obj/machinery/synth_constructor/on_deconstruction()
	QDEL_NULL(active_assembly)
	dump_parts()
	dump_implants()
	dump_materials()
	return ..()

/obj/machinery/synth_constructor/RefreshParts()
	var/matter_bin_rating_total = 0
	var/matter_bin_parts = 0
	var/capacitor_rating_total = 0
	var/capacitor_parts = 0
	var/manip_rating_total = 0
	var/manip_parts = 0
	var/laser_rating_total = 0
	var/laser_parts = 0

	for(var/obj/item/stock_parts/matter_bin/matter_bin in component_parts)
		matter_bin_rating_total += matter_bin.rating
		matter_bin_parts++

	for(var/obj/item/stock_parts/capacitor/capacitor in component_parts)
		capacitor_rating_total += capacitor.rating
		capacitor_parts++

	for(var/obj/item/stock_parts/manipulator/manipulator in component_parts)
		manip_rating_total += manipulator.rating
		manip_parts++

	for(var/obj/item/stock_parts/micro_laser/laser in component_parts)
		laser_rating_total += laser.rating
		laser_parts++

	var/matter_bin_rating = matter_bin_parts ? (matter_bin_rating_total / matter_bin_parts) : 1
	var/capacitor_rating = capacitor_parts ? (capacitor_rating_total / capacitor_parts) : 1
	var/manip_rating = manip_parts ? (manip_rating_total / manip_parts) : 1
	var/laser_rating = laser_parts ? (laser_rating_total / laser_parts) : 1
	assembly_part_tier = clamp((matter_bin_rating + capacitor_rating + manip_rating + laser_rating) * 0.25, 1, 5)

/// Необязательная ячейка питания. Заменяет стандартную батарею, которую вид даёт синтетику.
/obj/machinery/synth_constructor/proc/load_cell(obj/item/user_item, mob/living/user)
	if(!istype(user_item, /obj/item/stock_parts/cell))
		return FALSE
	var/obj/item/stock_parts/cell/cell = user_item
	if(cell.maxcharge <= 0)
		to_chat(user, span_warning("Для питания синтетика нужна исправная батарея."))
		return TRUE
	if(loaded_cell)
		to_chat(user, span_warning("Слот батареи уже занят [loaded_cell]. Извлеките её через консоль."))
		return TRUE
	if(!user.transferItemToLoc(user_item, src) || QDELETED(cell) || cell.loc != src)
		return TRUE
	loaded_cell = cell
	to_chat(user, span_notice("Вы загружаете [user_item] в слот батареи. Синтетик получит её вместо стандартной ячейки."))
	return TRUE

/obj/machinery/synth_constructor/proc/load_material(obj/item/user_item, mob/living/user)
	if(istype(user_item, /obj/item/stack/sheet/metal))
		var/obj/item/stack/sheet/metal/metal = user_item
		var/can_take = material_capacity - stored_metal
		if(can_take <= 0)
			to_chat(user, span_warning("[src] не может вместить больше стали."))
			return TRUE
		var/taken = min(metal.amount, can_take)
		if(!metal.use(taken))
			return TRUE
		stored_metal += taken
		to_chat(user, span_notice("Вы загружаете [taken] листов стали в [src]."))
		return TRUE

	if(istype(user_item, /obj/item/stack/sheet/glass))
		var/obj/item/stack/sheet/glass/glass = user_item
		var/can_take = material_capacity - stored_glass
		if(can_take <= 0)
			to_chat(user, span_warning("[src] не может вместить больше стекла."))
			return TRUE
		var/taken = min(glass.amount, can_take)
		if(!glass.use(taken))
			return TRUE
		stored_glass += taken
		to_chat(user, span_notice("Вы загружаете [taken] листов стекла в [src]."))
		return TRUE

	if(istype(user_item, /obj/item/stack/sheet/plastic))
		var/obj/item/stack/sheet/plastic/plastic = user_item
		var/can_take = material_capacity - stored_plastic
		if(can_take <= 0)
			to_chat(user, span_warning("[src] не может вместить больше пластика."))
			return TRUE
		var/taken = min(plastic.amount, can_take)
		if(!plastic.use(taken))
			return TRUE
		stored_plastic += taken
		to_chat(user, span_notice("Вы загружаете [taken] листов пластика в [src]."))
		return TRUE

	return FALSE

/obj/machinery/synth_constructor/proc/load_implant(obj/item/user_item, mob/living/user)
	var/obj/item/implant/implant_to_load
	var/obj/item/organ/cyberimp/cyberimp_to_load

	if(istype(user_item, /obj/item/implant))
		implant_to_load = user_item
		if(implant_to_load.imp_in)
			to_chat(user, span_warning("[implant_to_load] уже имплантирован в кого-то."))
			return TRUE
		if(!user.transferItemToLoc(implant_to_load, src))
			return TRUE

	else if(istype(user_item, /obj/item/organ/cyberimp))
		cyberimp_to_load = user_item
		if(cyberimp_to_load.owner)
			to_chat(user, span_warning("[cyberimp_to_load] уже установлен в кого-то."))
			return TRUE
		if(!user.transferItemToLoc(cyberimp_to_load, src))
			return TRUE

	else if(istype(user_item, /obj/item/implanter))
		var/obj/item/implanter/implanter = user_item
		if(!implanter.imp)
			to_chat(user, span_warning("[implanter] пуст."))
			return TRUE
		implant_to_load = implanter.imp
		implanter.imp = null
		implant_to_load.forceMove(src)
		implanter.update_icon()

	else if(istype(user_item, /obj/item/implantcase))
		var/obj/item/implantcase/implant_case = user_item
		if(!implant_case.imp)
			to_chat(user, span_warning("[implant_case] пуст."))
			return TRUE
		implant_to_load = implant_case.imp
		implant_case.imp = null
		implant_case.reagents = null
		implant_to_load.forceMove(src)
		implant_case.update_icon()

	var/obj/item/item_to_load = implant_to_load || cyberimp_to_load
	if(!item_to_load)
		return FALSE

	if(QDELETED(item_to_load) || item_to_load.loc != src)
		return TRUE
	loaded_implants |= item_to_load
	to_chat(user, span_notice("Вы загружаете [item_to_load] в [src]. Если для него нет подходящего места, он останется в лотке."))
	return TRUE

/obj/machinery/synth_constructor/proc/insert_part(obj/item/user_item, mob/living/user)
	if(istype(user_item, /obj/item/mmi))
		var/obj/item/mmi/core = user_item
		if(cognitive_core_part)
			to_chat(user, span_warning("Слот когнитивного ядра уже занят."))
			return TRUE
		if(!cognitive_core_can_be_assembled(core))
			to_chat(user, span_warning("[core] нельзя использовать для сборки синтетика в текущем состоянии."))
			return TRUE
		if(!user.transferItemToLoc(core, src) || QDELETED(core) || core.loc != src)
			return TRUE
		cognitive_core_part = core
		if(core.has_resident_intelligence() && (core.brainmob.gender in list(MALE, FEMALE)))
			selected_gender = core.brainmob.gender
		if(cognitive_core_spawns_ghost_role(core))
			to_chat(user, span_notice("[core] пуст. Готовый синтетик станет ролью для призраков."))
	else
		var/list/slots = istype(user_item, /obj/item/bodypart) ? chassis_slots : organ_slots
		var/selected_id
		for(var/id in slots)
			var/list/slot = slots[id]
			if(istype(user_item, slot["type"]))
				selected_id = id
				break
		if(!selected_id)
			return FALSE
		if(loaded_parts[selected_id])
			to_chat(user, span_warning("Место для [user_item] уже занято."))
			return TRUE
		if(!part_fits_slot(user_item, selected_id, slots[selected_id]))
			to_chat(user, span_warning("Проверьте совместимость [user_item] и извлеките установленные модули перед загрузкой."))
			return TRUE
		if(!user.transferItemToLoc(user_item, src) || QDELETED(user_item) || user_item.loc != src)
			return TRUE
		if(slots == chassis_slots)
			user_item.icon_state = initial(user_item.icon_state)
			user_item.cut_overlays()
		loaded_parts[selected_id] = user_item
	to_chat(user, span_notice("Вы загружаете [user_item] в [src]."))
	return TRUE

/obj/machinery/synth_constructor/proc/eject_slot(slot_id, mob/user)
	if(!istext(slot_id) || active_assembly)
		return FALSE
	var/obj/item/ejected
	switch(slot_id)
		if("cognitive_core")
			ejected = cognitive_core_part
			cognitive_core_part = null
		if("cell")
			ejected = loaded_cell
			loaded_cell = null
		else
			ejected = loaded_parts[slot_id]
			loaded_parts -= slot_id
	if(QDELETED(ejected) || ejected.loc != src)
		return FALSE
	ejected.forceMove(drop_location())
	if(istype(ejected, /obj/item/bodypart))
		var/obj/item/bodypart/ejected_bodypart = ejected
		ejected_bodypart.update_icon_dropped()
		ejected_bodypart.update_dropped_size(user)
	if(user)
		to_chat(user, span_notice("Вы извлекаете [ejected] из [src]."))
	return TRUE

/obj/machinery/synth_constructor/proc/eject_implant(obj/item/implant_item, mob/user)
	if(active_assembly || !(implant_item in loaded_implants))
		return FALSE
	loaded_implants -= implant_item
	if(QDELETED(implant_item) || implant_item.loc != src)
		return FALSE
	implant_item.forceMove(drop_location())
	if(user)
		to_chat(user, span_notice("Вы извлекаете [implant_item] из [src]."))
	return TRUE

/obj/machinery/synth_constructor/proc/dump_parts()
	for(var/id in loaded_parts.Copy())
		eject_slot(id)
	eject_slot("cognitive_core")
	eject_slot("cell")

/obj/machinery/synth_constructor/proc/dump_implants()
	for(var/obj/item/implant_item as anything in loaded_implants.Copy())
		eject_implant(implant_item)

/obj/machinery/synth_constructor/proc/get_implant_data()
	. = list()
	for(var/obj/item/implant_item as anything in loaded_implants)
		. += list(list(
			"id" = REF(implant_item),
			"name" = implant_item.name,
		))

/obj/machinery/synth_constructor/proc/get_genital_data()
	return list(
		list(
			"id" = "has_cock",
			"label" = "Половой член",
			"enabled" = genital_has_cock,
			"disabled" = FALSE,
		),
		list(
			"id" = "has_balls",
			"label" = "Семенники",
			"enabled" = genital_has_balls,
			"disabled" = !genital_has_cock,
		),
		list(
			"id" = "has_vag",
			"label" = "Вагина",
			"enabled" = genital_has_vag,
			"disabled" = FALSE,
		),
		list(
			"id" = "has_womb",
			"label" = "Матка",
			"enabled" = genital_has_womb,
			"disabled" = !genital_has_vag,
		),
		list(
			"id" = "has_breasts",
			"label" = "Грудь",
			"enabled" = genital_has_breasts,
			"disabled" = FALSE,
		),
		list(
			"id" = "has_butt",
			"label" = "Ягодицы",
			"enabled" = genital_has_butt,
			"disabled" = FALSE,
		),
		list(
			"id" = "has_belly",
			"label" = "Живот",
			"enabled" = genital_has_belly,
			"disabled" = FALSE,
		),
		list(
			"id" = "has_anus",
			"label" = "Анус",
			"enabled" = genital_has_anus,
			"disabled" = !genital_has_butt,
		),
	)

/obj/machinery/synth_constructor/proc/get_genital_size_data()
	return list(
		list(
			"id" = "cock_shape",
			"label" = "Тип члена",
			"type" = "list",
			"value" = genital_cock_shape,
			"options" = sort_list(assoc_to_keys(GLOB.cock_shapes_list)),
			"enabled" = genital_has_cock,
		),
		list(
			"id" = "cock_length",
			"label" = "Размер члена",
			"type" = "number",
			"value" = genital_cock_length,
			"min" = CONFIG_GET(number/penis_min_inches_prefs),
			"max" = CONFIG_GET(number/penis_max_inches_prefs),
			"enabled" = genital_has_cock,
		),
		list(
			"id" = "balls_shape",
			"label" = "Тип яиц",
			"type" = "list",
			"value" = genital_balls_shape,
			"options" = sort_list(assoc_to_keys(GLOB.balls_shapes_list)),
			"enabled" = genital_has_balls,
		),
		list(
			"id" = "balls_size",
			"label" = "Размер яиц",
			"type" = "number",
			"value" = genital_balls_size,
			"min" = BALLS_SIZE_MIN,
			"max" = BALLS_SIZE_NEW_MAX,
			"enabled" = genital_has_balls,
		),
		list(
			"id" = "vag_shape",
			"label" = "Тип вагины",
			"type" = "list",
			"value" = genital_vag_shape,
			"options" = sort_list(assoc_to_keys(GLOB.vagina_shapes_list)),
			"enabled" = genital_has_vag,
		),
		list(
			"id" = "breasts_shape",
			"label" = "Тип груди",
			"type" = "list",
			"value" = genital_breasts_shape,
			"options" = sort_list(assoc_to_keys(GLOB.breasts_shapes_list)),
			"enabled" = genital_has_breasts,
		),
		list(
			"id" = "breasts_size",
			"label" = "Размер груди",
			"type" = "list",
			"value" = genital_breasts_size,
			"options" = sort_list(assoc_to_keys(CONFIG_GET(keyed_list/breasts_cups_prefs))),
			"enabled" = genital_has_breasts,
		),
		list(
			"id" = "butt_shape",
			"label" = "Тип ягодиц",
			"type" = "list",
			"value" = genital_butt_shape,
			"options" = sort_list(assoc_to_keys(GLOB.butt_shapes_list)),
			"enabled" = genital_has_butt,
		),
		list(
			"id" = "butt_size",
			"label" = "Размер задницы",
			"type" = "number",
			"value" = genital_butt_size,
			"min" = CONFIG_GET(number/butt_min_size_prefs),
			"max" = CONFIG_GET(number/butt_max_size_prefs),
			"enabled" = genital_has_butt,
		),
		list(
			"id" = "belly_shape",
			"label" = "Тип живота",
			"type" = "list",
			"value" = genital_belly_shape,
			"options" = sort_list(assoc_to_keys(GLOB.belly_shapes_list)),
			"enabled" = genital_has_belly,
		),
		list(
			"id" = "belly_size",
			"label" = "Размер живота",
			"type" = "number",
			"value" = genital_belly_size,
			"min" = CONFIG_GET(number/belly_min_size_prefs),
			"max" = CONFIG_GET(number/belly_max_size_prefs),
			"enabled" = genital_has_belly,
		),
		list(
			"id" = "anus_shape",
			"label" = "Тип ануса",
			"type" = "list",
			"value" = genital_anus_shape,
			"options" = sort_list(assoc_to_keys(GLOB.anus_shapes_list)),
			"enabled" = genital_has_anus,
		),
	)

/obj/machinery/synth_constructor/proc/get_genital_color_data()
	return list(
		list(
			"id" = "cock_color",
			"label" = "Цвет члена",
			"value" = genital_cock_color,
			"enabled" = genital_has_cock,
		),
		list(
			"id" = "balls_color",
			"label" = "Цвет яиц",
			"value" = genital_balls_color,
			"enabled" = genital_has_balls,
		),
		list(
			"id" = "vag_color",
			"label" = "Цвет вагины",
			"value" = genital_vag_color,
			"enabled" = genital_has_vag,
		),
		list(
			"id" = "breasts_color",
			"label" = "Цвет груди",
			"value" = genital_breasts_color,
			"enabled" = genital_has_breasts,
		),
		list(
			"id" = "butt_color",
			"label" = "Цвет ягодиц",
			"value" = genital_butt_color,
			"enabled" = genital_has_butt,
		),
		list(
			"id" = "belly_color",
			"label" = "Цвет живота",
			"value" = genital_belly_color,
			"enabled" = genital_has_belly,
		),
		list(
			"id" = "anus_color",
			"label" = "Цвет ануса",
			"value" = genital_anus_color,
			"enabled" = genital_has_anus,
		),
	)

/obj/machinery/synth_constructor/proc/set_genital_option(option_id, enabled)
	switch(option_id)
		if("has_cock")
			genital_has_cock = enabled
			if(!enabled)
				genital_has_balls = FALSE
		if("has_balls")
			genital_has_balls = enabled
			if(enabled)
				genital_has_cock = TRUE
		if("has_vag")
			genital_has_vag = enabled
			if(!enabled)
				genital_has_womb = FALSE
		if("has_womb")
			genital_has_womb = enabled
			if(enabled)
				genital_has_vag = TRUE
		if("has_breasts")
			genital_has_breasts = enabled
		if("has_butt")
			genital_has_butt = enabled
			if(!enabled)
				genital_has_anus = FALSE
		if("has_belly")
			genital_has_belly = enabled
		if("has_anus")
			genital_has_anus = enabled
			if(enabled)
				genital_has_butt = TRUE

/obj/machinery/synth_constructor/proc/set_genital_size(size_id, value)
	switch(size_id)
		if("cock_shape")
			genital_cock_shape = sanitize_inlist("[value]", GLOB.cock_shapes_list, DEF_COCK_SHAPE)
		if("cock_length")
			genital_cock_length = clamp(round(text2num(value)), CONFIG_GET(number/penis_min_inches_prefs), CONFIG_GET(number/penis_max_inches_prefs))
		if("balls_shape")
			genital_balls_shape = sanitize_inlist("[value]", GLOB.balls_shapes_list, DEF_BALLS_SHAPE)
		if("balls_size")
			genital_balls_size = clamp(round(text2num(value)), BALLS_SIZE_MIN, BALLS_SIZE_NEW_MAX)
		if("vag_shape")
			genital_vag_shape = sanitize_inlist("[value]", GLOB.vagina_shapes_list, DEF_VAGINA_SHAPE)
		if("breasts_shape")
			genital_breasts_shape = sanitize_inlist("[value]", GLOB.breasts_shapes_list, DEF_BREASTS_SHAPE)
		if("breasts_size")
			genital_breasts_size = sanitize_inlist("[value]", CONFIG_GET(keyed_list/breasts_cups_prefs), BREASTS_SIZE_DEF)
		if("butt_shape")
			genital_butt_shape = sanitize_inlist("[value]", GLOB.butt_shapes_list, "Pair")
		if("butt_size")
			genital_butt_size = clamp(round(text2num(value)), CONFIG_GET(number/butt_min_size_prefs), CONFIG_GET(number/butt_max_size_prefs))
		if("belly_shape")
			genital_belly_shape = sanitize_inlist("[value]", GLOB.belly_shapes_list, "Pair")
		if("belly_size")
			genital_belly_size = clamp(round(text2num(value)), CONFIG_GET(number/belly_min_size_prefs), CONFIG_GET(number/belly_max_size_prefs))
		if("anus_shape")
			genital_anus_shape = sanitize_inlist("[value]", GLOB.anus_shapes_list, DEF_ANUS_SHAPE)

/obj/machinery/synth_constructor/proc/set_genital_color(color_id, value)
	var/hex_color = sanitize_hexcolor(value, 6, FALSE, "FFFFFF")
	switch(color_id)
		if("cock_color")
			genital_cock_color = hex_color
		if("balls_color")
			genital_balls_color = hex_color
		if("vag_color")
			genital_vag_color = hex_color
		if("breasts_color")
			genital_breasts_color = hex_color
		if("butt_color")
			genital_butt_color = hex_color
		if("belly_color")
			genital_belly_color = hex_color
		if("anus_color")
			genital_anus_color = hex_color

/obj/machinery/synth_constructor/proc/get_genital_color_value(color_id)
	switch(color_id)
		if("cock_color")
			return genital_cock_color
		if("balls_color")
			return genital_balls_color
		if("vag_color")
			return genital_vag_color
		if("breasts_color")
			return genital_breasts_color
		if("butt_color")
			return genital_butt_color
		if("belly_color")
			return genital_belly_color
		if("anus_color")
			return genital_anus_color
	return "FFFFFF"

/obj/machinery/synth_constructor/proc/get_genital_color_prompt(color_id)
	switch(color_id)
		if("cock_color")
			return "Выберите цвет члена"
		if("balls_color")
			return "Выберите цвет яиц"
		if("vag_color")
			return "Выберите цвет вагины"
		if("breasts_color")
			return "Выберите цвет груди"
		if("butt_color")
			return "Выберите цвет ягодиц"
		if("belly_color")
			return "Выберите цвет живота"
		if("anus_color")
			return "Выберите цвет ануса"
	return "Выберите цвет"

/obj/machinery/synth_constructor/proc/prompt_genital_color(mob/user, color_id)
	if(!user || active_assembly)
		return
	var/current_color = get_genital_color_value(color_id)
	var/chosen_color = tgui_input_color(user, get_genital_color_prompt(color_id), "Цвет половой системы", "#[current_color]")
	if(!chosen_color)
		return
	if(QDELETED(src) || QDELETED(user) || active_assembly || panel_open || !user.canUseTopic(src) || !is_operational())
		return
	set_genital_color(color_id, chosen_color)

// Одинаковая проверка при загрузке и при завершении сборки. Установленные органы живут в nullspace.
/obj/machinery/synth_constructor/proc/part_fits_slot(obj/item/item, id, list/slot)
	if(QDELETED(item) || !istype(item, slot["type"]))
		return FALSE
	if(istype(item, /obj/item/organ))
		var/obj/item/organ/organ = item
		var/obj/item/organ/organ_type = slot["type"]
		return !organ.owner && organ.slot == initial(organ_type.slot)
	var/obj/item/bodypart/part = item
	var/obj/item/bodypart/part_type = slot["type"]
	if(!istype(part) || part.owner || part.body_zone != id || part.is_pseudopart || part.held_index != initial(part_type.held_index))
		return FALSE
	if(istype(part, /obj/item/bodypart/head))
		var/obj/item/bodypart/head/head = part
		if(head.brain || head.brainmob || head.eyes)
			return FALSE
	for(var/obj/item/inside in part.contents)
		if(isorgan(inside) || istype(inside, /obj/item/implant) || inside.GetComponent(/datum/component/consciousness_carrier))
			return FALSE
	return TRUE

/obj/machinery/synth_constructor/proc/dump_materials()
	if(stored_metal > 0)
		new /obj/item/stack/sheet/metal(drop_location(), stored_metal)
		stored_metal = 0
	if(stored_glass > 0)
		new /obj/item/stack/sheet/glass(drop_location(), stored_glass)
		stored_glass = 0
	if(stored_plastic > 0)
		new /obj/item/stack/sheet/plastic(drop_location(), stored_plastic)
		stored_plastic = 0

/obj/machinery/synth_constructor/proc/get_suggested_designation()
	if(cognitive_core_part?.has_resident_intelligence() && cognitive_core_part?.brainmob?.real_name)
		return cognitive_core_part.brainmob.real_name
	return ""

/// Имя из когнитивного ядра можно разделить на имя и фамилию для полей сборки.
/obj/machinery/synth_constructor/proc/get_suggested_name_part(first = TRUE)
	var/list/words = splittext(trim(get_suggested_designation()), " ")
	if(!words.len)
		return ""
	return first ? words[1] : (words.len > 1 ? words[2] : "")

/obj/machinery/synth_constructor/proc/get_mind_source()
	if(!cognitive_core_part)
		return "Нет - оболочка для призрака"
	if(cognitive_core_spawns_ghost_role(cognitive_core_part))
		return "Вакантный позитронный мозг"
	if(cognitive_core_part?.has_resident_intelligence())
		return istype(cognitive_core_part, /obj/item/mmi/posibrain) ? "Активный позитронный мозг" : "ММИ с живым мозгом"
	return "Неизвестное ядро"

/obj/machinery/synth_constructor/proc/get_available_screens()
	. = list()
	for(var/screen_name in GLOB.ipc_screens_list)
		if(screen_name == "Blank")
			continue
		. += screen_name

/obj/machinery/synth_constructor/proc/get_default_screen()
	return no_screen_option

/obj/machinery/synth_constructor/proc/get_resolved_screen(screen_name = selected_screen)
	if(screen_name == "Blank")
		return no_screen_option
	if(screen_name == no_screen_option)
		return no_screen_option
	return screen_name

/obj/machinery/synth_constructor/proc/get_applied_screen(screen_name = selected_screen)
	var/resolved_screen = get_resolved_screen(screen_name)
	if(resolved_screen)
		return resolved_screen
	return get_default_screen()

/obj/machinery/synth_constructor/proc/get_selected_screen()
	var/list/available_screens = get_available_screens()
	selected_screen = get_resolved_screen(selected_screen)
	if(selected_screen in available_screens)
		return selected_screen
	selected_screen = get_default_screen()
	return selected_screen

/obj/machinery/synth_constructor/proc/get_limb_style_names()
	. = list()
	for(var/style_name in limb_style_icons)
		. += style_name

/obj/machinery/synth_constructor/proc/style_supports_slot(style_name, slot_id)
	var/icon_file = limb_style_icons[style_name]
	if(!icon_file)
		return FALSE
	if(slot_id == "head")
		var/list/head_states = icon_states(icon_file)
		return ("robotic_head" in head_states) || (("head_f" in head_states) && ("head_m" in head_states))
	if(slot_id == "chest")
		var/list/chest_states = icon_states(icon_file)
		return ("robotic_chest" in chest_states) || (("chest_f" in chest_states) && ("chest_m" in chest_states))
	return TRUE

/obj/machinery/synth_constructor/proc/get_bodypart_style_options(slot_id)
	. = list()
	for(var/style_name in limb_style_icons)
		if(style_supports_slot(style_name, slot_id))
			. += style_name

/obj/machinery/synth_constructor/proc/get_bodypart_style(obj/item/bodypart/robotic_part)
	if(!robotic_part)
		return null
	for(var/style_name in limb_style_icons)
		if(limb_style_icons[style_name] == robotic_part.icon)
			return style_name
	return "standard"

/obj/machinery/synth_constructor/proc/set_bodypart_style(slot_id, style_name, mob/user)
	if(!istext(slot_id) || !(slot_id in chassis_slots) || !istext(style_name) || !(style_name in limb_style_icons))
		return FALSE
	if(!style_supports_slot(style_name, slot_id))
		if(user)
			to_chat(user, span_warning("Эта серия не поддерживает выбранный модуль."))
		return FALSE
	var/obj/item/bodypart/robotic_part = loaded_parts[slot_id]
	if(QDELETED(robotic_part) || robotic_part.loc != src)
		if(user)
			to_chat(user, span_warning("Сначала установите соответствующую конечность."))
		return FALSE
	robotic_part.icon = limb_style_icons[style_name]
	robotic_part.update_icon_dropped()
	if(user)
		to_chat(user, span_notice("Вы меняете серию [robotic_part] на [style_name]."))
	return TRUE

/obj/machinery/synth_constructor/proc/get_cognitive_core_type()
	if(istype(cognitive_core_part, /obj/item/mmi/posibrain))
		if(cognitive_core_spawns_ghost_role(cognitive_core_part))
			return "Vacant positronic brain"
		return "Positronic brain"
	if(cognitive_core_part)
		return "MMI"
	return null

/obj/machinery/synth_constructor/proc/cognitive_core_spawns_ghost_role(obj/item/mmi/core)
	return !QDELETED(core) && core.allows_vacant_chassis() && cognitive_core_can_be_assembled(core) && !core.has_resident_intelligence()

/obj/machinery/synth_constructor/proc/cognitive_core_can_be_assembled(obj/item/mmi/core)
	if(QDELETED(core) || !core.available_for_brain() || !core.can_mount_core())
		return FALSE
	var/datum/component/consciousness_carrier/component = core.GetComponent(/datum/component/consciousness_carrier)
	if(QDELETED(component) || component.changing_connection || !component.is_functional())
		return FALSE
	if(core.has_resident_intelligence())
		return TRUE
	var/mob/living/brain/resident = core.brainmob
	return core.allows_vacant_chassis() && (!resident || (core.has_resident(resident, core.loc) && !resident.suiciding && !resident.mind && !resident.key && !resident.client))

/obj/machinery/synth_constructor/proc/get_required_materials(body_size = selected_body_size)
	var/material_multiplier = get_material_efficiency_multiplier()
	return list(
		"metal" = max(1, round(base_metal_cost * body_size * material_multiplier)),
		"glass" = max(1, round(base_glass_cost * body_size * material_multiplier)),
		"plastic" = add_genitals ? max(1, round(base_plastic_cost * body_size * material_multiplier)) : 0,
	)

/obj/machinery/synth_constructor/proc/get_material_efficiency_multiplier()
	return clamp(1 - ((assembly_part_tier - 1) * 0.1), 0.6, 1)

/obj/machinery/synth_constructor/proc/get_assembly_time_seconds()
	var/size_extra = max(0, round((selected_body_size - RESIZE_DEFAULT_SIZE) * 40))
	var/implant_extra = LAZYLEN(loaded_implants) * 6
	var/workload_seconds = base_assembly_time_seconds + size_extra + implant_extra
	var/quality_multiplier = 1 + ((5 - assembly_part_tier) * 0.25)
	return max(base_assembly_time_seconds, round(workload_seconds * quality_multiplier))

/obj/machinery/synth_constructor/proc/get_assembly_progress()
	if(!active_assembly || active_assembly.finish_at <= active_assembly.started_at)
		return 0
	var/elapsed = world.time - active_assembly.started_at
	var/duration = active_assembly.finish_at - active_assembly.started_at
	return clamp(elapsed / duration, 0, 1)

/obj/machinery/synth_constructor/proc/get_assembly_remaining_seconds()
	if(!active_assembly)
		return 0
	return max(0, round((active_assembly.finish_at - world.time) / 10))

/obj/machinery/synth_constructor/proc/get_assembly_status_text()
	if(!active_assembly)
		return null

	var/progress = get_assembly_progress()
	if(progress < 0.15)
		return "Собираем вашего синтетика..."
	if(progress < 0.3)
		return "Проверяем проводку..."
	if(progress < 0.45)
		return "Фиксируем шасси и конечности..."
	if(progress < 0.6)
		return "Подключаем внутренние модули..."
	if(progress < 0.75)
		return "Калибруем сенсорные системы..."
	if(progress < 0.9)
		return "Синхронизируем когнитивное ядро..."
	return "Завершаем инициализацию синтетика..."

/obj/machinery/synth_constructor/proc/build_preview_icon()
	var/mob/living/carbon/human/dummy/consistent/preview = new(get_turf(src))
	try
		preview.set_species(/datum/species/ipc)
		if(preview.dna)
			var/old_size = preview.dna.features["body_size"]
			preview.dna.features["ipc_screen"] = get_applied_screen()
			preview.dna.features["body_size"] = selected_body_size
			preview.update_size(get_size(preview), old_size)

		for(var/id in chassis_slots)
			var/list/slot = chassis_slots[id]
			install_preview_bodypart(preview, loaded_parts[id], id, slot["optional"] ? null : slot["type"])

		preview.gender = selected_gender
		preview.hair_style = selected_hair_style
		preview.facial_hair_style = selected_facial_style
		apply_genital_configuration(preview)
		// Половые системы должны быть видны даже на одетом/базовом манекене.
		for(var/obj/item/organ/genital/G in preview.internal_organs)
			G.genital_flags |= GENITAL_THROUGH_CLOTHES
		// Полная перерисовка: regenerate_icons тянет update_body(TRUE) -> update_genitals()
		// и раскладывает оверлеи по слоям, без этого getFlatIcon их не видит.
		preview.regenerate_icons()
		preview.update_body_parts()

		var/icon/result = getFlatIcon(preview, defdir = SOUTH, no_anim = TRUE)
		qdel(preview)
		return result
	catch(var/exception/e)
		// Манекен должен уйти даже если сборка кадра упала посредине.
		qdel(preview)
		stack_trace("synth_constructor: preview body build failed ([e]).")
		return null

/// Подпись всего, что влияет на кадр превью. Части сравниваются по ссылке и по
/// иконке: смена серии конечности (set_bodypart_style) не меняет объект, только
/// его icon. Гениталии - все переключатели, размеры, формы и цвета целиком.
/obj/machinery/synth_constructor/proc/get_preview_signature()
	var/list/signature = list(get_applied_screen(), selected_body_size, selected_hair_style, selected_facial_style, selected_gender, get_loaded_chassis_series(), assembly_serial)
	for(var/id in chassis_slots)
		var/obj/item/bodypart/part = loaded_parts[id]
		if(isnull(part))
			signature += "-"
			continue
		signature += "[REF(part)]|[part.icon]|[part.icon_state]|[part.base_bp_icon]|[part.species_color]|[part.mutation_color]|[part.should_draw_gender]|[part.species_id]|[part.px_x]|[part.px_y]"
	signature += add_genitals
	if(add_genitals)
		signature += list(
			genital_has_cock, genital_has_balls, genital_has_vag, genital_has_womb,
			genital_has_breasts, genital_has_butt, genital_has_belly, genital_has_anus,
			genital_cock_length, genital_balls_size, genital_breasts_size, genital_butt_size, genital_belly_size,
			genital_cock_shape, genital_balls_shape, genital_vag_shape, genital_breasts_shape,
			genital_butt_shape, genital_belly_shape, genital_anus_shape,
			genital_cock_color, genital_balls_color, genital_vag_color, genital_breasts_color,
			genital_butt_color, genital_belly_color, genital_anus_color,
		)
	return jointext(signature, ";")

/obj/machinery/synth_constructor/proc/get_preview_icon_base64()
	var/signature = get_preview_signature()
	if(!isnull(preview_cache_signature) && preview_cache_signature == signature)
		return preview_cache_base64
	var/base64
	try
		var/icon/preview_icon = build_preview_icon()
		if(preview_icon && isicon(preview_icon))
			base64 = icon2base64(preview_icon)
	catch(var/exception/e)
		stack_trace("synth_constructor: preview icon generation failed ([e]).")
		base64 = null
	// Провал тоже кэшируется: падающая сборка не станет успешнее на следующем тике,
	// а без кэша она падала бы (и стоила) каждое автообновление окна.
	preview_cache_base64 = base64
	preview_cache_signature = signature
	return base64

/obj/machinery/synth_constructor/proc/install_preview_bodypart(mob/living/carbon/human/preview, obj/item/bodypart/source_part, body_zone, fallback_type)
	var/obj/item/bodypart/preview_part
	if(source_part)
		preview_part = new source_part.type
	else if(fallback_type)
		preview_part = new fallback_type
	else
		remove_empty_limb(preview, body_zone)
		return

	if(source_part)
		preview_part.icon = source_part.icon
		preview_part.icon_state = source_part.icon_state
		preview_part.base_bp_icon = source_part.base_bp_icon
		preview_part.aux_icons = source_part.aux_icons?.Copy()
		preview_part.should_draw_gender = source_part.should_draw_gender
		preview_part.species_id = source_part.species_id
		preview_part.species_color = source_part.species_color
		preview_part.mutation_color = source_part.mutation_color
		preview_part.body_markings_list = source_part.body_markings_list?.Copy()
		preview_part.markings_color = source_part.markings_color?.Copy()
		preview_part.px_x = source_part.px_x
		preview_part.px_y = source_part.px_y
	if(!install_bodypart(preview, preview_part) && !QDELETED(preview_part) && !preview_part.owner)
		qdel(preview_part)

/obj/machinery/synth_constructor/proc/get_required_assembly_problems()
	. = list()
	var/list/required_materials = get_required_materials()
	for(var/list/slots as anything in list(chassis_slots, organ_slots))
		for(var/id in slots)
			var/list/slot = slots[id]
			var/obj/item/part = loaded_parts[id]
			if(!part && slot["optional"])
				continue
			if(!part)
				. += "Загрузите деталь «[slot["label"]]»."
			else if(part.loc != src || !part_fits_slot(part, id, slot))
				. += "Проверьте деталь «[slot["label"]]» и её содержимое."
	if(loaded_cell && (QDELETED(loaded_cell) || loaded_cell.loc != src || loaded_cell.maxcharge <= 0))
		. += "Загруженная батарея недоступна."
	for(var/obj/item/implant_item as anything in loaded_implants)
		if(!implant_available(implant_item))
			. += "Один из загруженных имплантов недоступен."
			break
	if(stored_metal < required_materials["metal"])
		. += "Недостаточно стали для выбранного размера шасси."
	if(stored_glass < required_materials["glass"])
		. += "Недостаточно стекла для выбранного размера шасси."
	if(stored_plastic < required_materials["plastic"])
		. += "Недостаточно пластика для модуля половых систем."
	// Без загруженного ядра остаётся штатный пустой позитронный мозг IPC.
	if(cognitive_core_part && (cognitive_core_part.loc != src || !cognitive_core_can_be_assembled(cognitive_core_part)))
		. += "Загруженное когнитивное ядро не может инициализировать синтетика."

/obj/machinery/synth_constructor/proc/get_missing_optional_parts()
	. = list()
	for(var/id in chassis_slots)
		var/list/slot = chassis_slots[id]
		if(slot["optional"] && !loaded_parts[id])
			. += lowertext(slot["label"])

// У каждого запуска свой объект. Поздний callback не может закончить другой заказ.
/datum/synth_assembly
	var/timer_id
	var/started_at
	var/finish_at
	var/installing = FALSE
	var/designation
	var/screen
	var/list/parts
	var/list/implants
	var/obj/item/stock_parts/cell/cell
	var/obj/item/mmi/core
	var/obj/item/organ/brain/brain
	var/mob/living/brain/resident
	var/datum/mind/resident_mind
	var/resident_key
	var/head_name
	var/head_real_name

/datum/synth_assembly/New(obj/machinery/synth_constructor/machine, designation, screen, duration)
	src.designation = designation
	src.screen = screen
	started_at = world.time
	finish_at = started_at + duration
	parts = machine.loaded_parts.Copy()
	implants = machine.loaded_implants.Copy()
	cell = machine.loaded_cell
	core = machine.cognitive_core_part
	brain = core?.brain
	resident = core?.brainmob
	resident_mind = resident?.mind
	if(!resident_mind)
		resident_key = resident?.key
	var/obj/item/bodypart/head/head = parts[BODY_ZONE_HEAD]
	head_name = head.name
	head_real_name = head.real_name

/datum/synth_assembly/Destroy()
	if(timer_id)
		deltimer(timer_id)
		timer_id = null
	parts = null
	implants = null
	cell = null
	core = null
	brain = null
	resident = null
	resident_mind = null
	resident_key = null
	return ..()

/datum/synth_assembly/proc/matches(obj/machinery/synth_constructor/machine)
	if(machine.cognitive_core_part != core || machine.loaded_cell != cell || core?.brain != brain || core?.brainmob != resident)
		return FALSE
	if(resident?.mind != resident_mind || (!resident_mind && resident?.key != resident_key))
		return FALSE
	if(length(machine.loaded_parts) != length(parts) || length(machine.loaded_implants) != length(implants))
		return FALSE
	for(var/id in parts)
		if(machine.loaded_parts[id] != parts[id])
			return FALSE
	for(var/i in 1 to length(implants))
		if(machine.loaded_implants[i] != implants[i])
			return FALSE
	return TRUE

/obj/machinery/synth_constructor/process()
	if(!active_assembly || active_assembly.installing)
		return
	if(!is_operational() || panel_open)
		abort_assembly("Конструктор отключён или открыт.")
		return
	use_power(active_power_usage)

/obj/machinery/synth_constructor/on_set_is_operational(old_value)
	. = ..()
	if(!is_operational && active_assembly && !active_assembly.installing)
		abort_assembly("Конструктор отключён.")

/obj/machinery/synth_constructor/proc/abort_assembly(reason)
	if(!active_assembly)
		return
	QDEL_NULL(active_assembly)
	update_icon()
	audible_message(span_warning("[src] прерывает сборку [get_assembly_id()]. [reason]"))
	playsound(src, 'sound/machines/synth_execute_02.ogg', 40, FALSE)

/obj/machinery/synth_constructor/proc/start_assembly(mob/user, designation, selected_screen)
	if(QDELETED(src) || active_assembly || panel_open || !is_operational())
		if(user)
			to_chat(user, span_warning("[src] сейчас не может начать сборку."))
		return FALSE
	var/list/problems = get_required_assembly_problems()
	if(length(problems))
		if(user)
			to_chat(user, span_warning(problems[1]))
		return FALSE

	var/assembly_time = get_assembly_time_seconds()
	var/duration = assembly_time SECONDS
	active_assembly = new(src, designation, selected_screen, duration)
	active_assembly.timer_id = addtimer(CALLBACK(src, PROC_REF(finish_assembly), active_assembly), duration, TIMER_STOPPABLE)
	roll_assembly_ids()
	use_power(active_power_usage)
	update_icon()
	visible_message(span_notice("[src] начинает сборку [get_assembly_id()]. Ориентировочное время [assembly_time] с."))
	playsound(src, pick('sound/machines/synth_sequence_01.ogg', 'sound/machines/synth_sequence_02.ogg', 'sound/machines/synth_sequence_03.ogg'), 45, FALSE)
	return TRUE

/obj/machinery/synth_constructor/proc/finish_assembly(datum/synth_assembly/order)
	if(QDELETED(src) || QDELETED(order) || order != active_assembly || order.installing)
		return FALSE
	var/turf/output_turf = get_turf(drop_location())
	if(!output_turf || !is_operational() || panel_open || !order.matches(src))
		abort_assembly("Проверьте питание, панель и загруженную комплектацию.")
		return FALSE
	var/list/problems = get_required_assembly_problems()
	if(length(problems))
		abort_assembly(problems[1])
		return FALSE

	order.installing = TRUE
	var/list/required_materials = get_required_materials()
	var/spawn_as_ghost_role = !order.core || cognitive_core_spawns_ghost_role(order.core)
	var/mob/living/carbon/human/assembled = new(output_turf)
	assembled.gender = selected_gender
	assembled.set_species(/datum/species/ipc)
	// Сначала устанавливаем обратимые детали. Перенос сознания завершает сборку.
	if(!install_hardware(assembled, order) || !hardware_ready(assembled, order) || !install_cognitive_core(assembled))
		return_hardware(assembled, order)
		reconcile_tray()
		abort_assembly("Не удалось установить детали или перенести сознание.")
		return FALSE

	var/designation = order.designation
	var/screen = order.screen
	stored_metal -= required_materials["metal"]
	stored_glass -= required_materials["glass"]
	stored_plastic -= required_materials["plastic"]
	assemblies_built++
	apply_identification_tattoo(assembled, get_loaded_chassis_series())
	loaded_parts.Cut()
	loaded_cell = null
	install_loaded_implants(assembled)

	if(designation)
		assembled.fully_replace_character_name(null, designation)
		if(assembled.dna)
			assembled.dna.real_name = designation
	else
		assembled.fully_replace_character_name(null, "Неинициализированный синтетик")
		if(assembled.dna)
			assembled.dna.real_name = assembled.real_name
		SEND_SIGNAL(assembled, COMSIG_CARBON_REQUEST_DESIGNATION)
	if(assembled.dna)
		assembled.dna.features["ipc_screen"] = get_applied_screen(screen)
		var/old_size = assembled.dna.features["body_size"]
		assembled.dna.features["body_size"] = selected_body_size
		assembled.update_size(get_size(assembled), old_size)
	assembled.hair_style = selected_hair_style
	assembled.facial_hair_style = selected_facial_style
	assembled.update_body()
	assembled.update_hair()
	assembled.update_body_parts()
	apply_genital_configuration(assembled)
	assembled.updatehealth()

	if(spawn_as_ghost_role)
		assembled.death()
		var/obj/effect/mob_spawn/human/synth_shell/spawner = new(output_turf, assembled)
		// Клик по самому телу тоже открывает вход в оболочку.
		assembled.AddComponent(/datum/component/synth_shell_activator, spawner)

	QDEL_NULL(active_assembly)
	update_icon()
	visible_message(span_notice("[src] завершает сборку [get_assembly_id()] и выпускает [assembled]."))
	playsound(src, 'sound/machines/synth_execute_01.ogg', 55, FALSE)
	return TRUE

/obj/machinery/synth_constructor/proc/install_bodypart(mob/living/carbon/human/assembled, obj/item/bodypart/new_part)
	var/obj/item/bodypart/old_part = assembled.get_bodypart(new_part.body_zone)
	new_part.replace_limb(assembled, TRUE)
	if(!QDELETED(old_part) && !old_part.owner)
		qdel(old_part)
	return !QDELETED(new_part) && new_part.owner == assembled && assembled.get_bodypart(new_part.body_zone) == new_part

/obj/machinery/synth_constructor/proc/remove_empty_limb(mob/living/carbon/human/assembled, zone)
	var/obj/item/bodypart/stock = assembled.get_bodypart(zone)
	if(!stock)
		return TRUE
	// Убираем штатные модули вместе с отсутствующей конечностью, включая встроенный кабель.
	for(var/obj/item/organ/module as anything in stock.get_organs())
		if(module.organ_origin != ORGAN_ORIGIN_SPECIES)
			return FALSE
		module.Remove(TRUE)
		if(!QDELETED(module) && !module.owner)
			qdel(module)
	stock.drop_limb(TRUE)
	if(!QDELETED(stock) && !stock.owner)
		qdel(stock)
	return !assembled.get_bodypart(zone)

/obj/machinery/synth_constructor/proc/install_hardware(mob/living/carbon/human/assembled, datum/synth_assembly/order)
	for(var/id in chassis_slots)
		var/obj/item/bodypart/part = order.parts[id]
		if(!part)
			var/list/slot = chassis_slots[id]
			if(!slot["optional"] || !remove_empty_limb(assembled, id))
				return FALSE
		else if(part.loc != src || !part_fits_slot(part, id, chassis_slots[id]) || !install_bodypart(assembled, part))
			return FALSE
	for(var/id in organ_slots)
		var/list/slot = organ_slots[id]
		var/obj/item/organ/organ = order.parts[id]
		if(!organ && slot["optional"])
			continue
		if(!part_fits_slot(organ, id, slot) || organ.loc != src || !assembled.get_bodypart(check_zone(organ.zone_for_body(assembled))))
			return FALSE
		organ.Insert(assembled, TRUE, FALSE)
		if(QDELETED(organ) || organ.owner != assembled || assembled.getorganslot(organ.slot) != organ)
			return FALSE
	if(order.cell)
		var/datum/component/organ_socket/socket = assembled.get_organ_socket(ORGAN_SLOT_POWER_CELL)
		if(QDELETED(order.cell) || order.cell.loc != src || QDELETED(socket) || !socket.granted_by_species)
			return FALSE
		if(!socket.install(order.cell, replace_stock = TRUE))
			return FALSE
	return TRUE

// Сигналы при установке могут переместить уже использованную деталь или отозвать питание.
/obj/machinery/synth_constructor/proc/hardware_ready(mob/living/carbon/human/assembled, datum/synth_assembly/order)
	if(QDELETED(src) || QDELETED(assembled) || QDELETED(order) || order != active_assembly || !order.matches(src) || !is_operational() || panel_open)
		return FALSE
	for(var/id in chassis_slots)
		var/obj/item/bodypart/part = order.parts[id]
		if(assembled.get_bodypart(id) != part || (part && (QDELETED(part) || part.owner != assembled)))
			return FALSE
	for(var/id in organ_slots)
		var/obj/item/organ/organ = order.parts[id]
		if(organ && (QDELETED(organ) || organ.owner != assembled || assembled.getorganslot(organ.slot) != organ))
			return FALSE
	return !order.cell || order.cell.installed_in_body(assembled)

// Во время монтажа Exited не должен отменять заказ из-за штатных перемещений.
/obj/machinery/synth_constructor/proc/reconcile_tray()
	for(var/id in loaded_parts.Copy())
		var/obj/item/part = loaded_parts[id]
		if(QDELETED(part) || part.loc != src)
			loaded_parts -= id
	if(QDELETED(loaded_cell) || loaded_cell.loc != src)
		loaded_cell = null
	if(QDELETED(cognitive_core_part) || cognitive_core_part.loc != src)
		cognitive_core_part = null
	for(var/obj/item/item as anything in loaded_implants.Copy())
		if(!implant_available(item))
			loaded_implants -= item

/obj/machinery/synth_constructor/proc/return_hardware(mob/living/carbon/human/assembled, datum/synth_assembly/order)
	if(QDELETED(assembled) || assembled.mind || assembled.key || assembled.client)
		return
	if(order.cell && assembled.get_anatomy_item(ORGAN_SLOT_POWER_CELL) == order.cell)
		var/datum/component/organ_socket/socket = assembled.get_organ_socket(ORGAN_SLOT_POWER_CELL)
		socket.disconnect()
		if(!QDELETED(order.cell) && order.cell.loc == assembled && !assembled.get_anatomy_item(ORGAN_SLOT_POWER_CELL))
			order.cell.forceMove(src)
	for(var/id in organ_slots)
		var/obj/item/organ/organ = order.parts[id]
		if(QDELETED(organ) || organ.owner != assembled)
			continue
		organ.Remove(TRUE)
		if(!QDELETED(organ) && !organ.owner && !organ.loc)
			organ.forceMove(src)
	for(var/id in chassis_slots)
		var/obj/item/bodypart/part = order.parts[id]
		if(QDELETED(part) || part.owner != assembled)
			continue
		part.drop_limb(TRUE)
		if(!QDELETED(part) && !part.owner && part.loc == assembled.drop_location())
			if(istype(part, /obj/item/bodypart/head))
				var/obj/item/bodypart/head/head = part
				head.name = order.head_name
				head.real_name = order.head_real_name
			part.icon_state = initial(part.icon_state)
			part.cut_overlays()
			part.forceMove(src)
	qdel(assembled)

/obj/machinery/synth_constructor/proc/apply_genital_configuration(mob/living/carbon/human/assembled)
	if(!assembled?.dna)
		return

	assembled.dna.features["has_cock"] = add_genitals && genital_has_cock
	assembled.dna.features["has_balls"] = add_genitals && genital_has_balls
	assembled.dna.features["has_vag"] = add_genitals && genital_has_vag
	assembled.dna.features["has_womb"] = add_genitals && genital_has_womb
	assembled.dna.features["has_breasts"] = add_genitals && genital_has_breasts
	assembled.dna.features["has_butt"] = add_genitals && genital_has_butt
	assembled.dna.features["has_belly"] = add_genitals && genital_has_belly
	assembled.dna.features["has_anus"] = add_genitals && genital_has_anus
	assembled.dna.features["cock_shape"] = genital_cock_shape
	assembled.dna.features["cock_length"] = genital_cock_length
	assembled.dna.features["balls_shape"] = genital_balls_shape
	assembled.dna.features["balls_size"] = genital_balls_size
	assembled.dna.features["vag_shape"] = genital_vag_shape
	assembled.dna.features["breasts_shape"] = genital_breasts_shape
	assembled.dna.features["breasts_size"] = genital_breasts_size
	assembled.dna.features["butt_shape"] = genital_butt_shape
	assembled.dna.features["butt_size"] = genital_butt_size
	assembled.dna.features["belly_shape"] = genital_belly_shape
	assembled.dna.features["belly_size"] = genital_belly_size
	assembled.dna.features["anus_shape"] = genital_anus_shape
	assembled.dna.features["cock_color"] = genital_cock_color
	assembled.dna.features["balls_color"] = genital_balls_color
	assembled.dna.features["vag_color"] = genital_vag_color
	assembled.dna.features["breasts_color"] = genital_breasts_color
	assembled.dna.features["butt_color"] = genital_butt_color
	assembled.dna.features["belly_color"] = genital_belly_color
	assembled.dna.features["anus_color"] = genital_anus_color
	assembled.dna.features["genitals_use_skintone"] = FALSE

	assembled.give_genitals(TRUE)
	assembled.update_genitals()

/obj/machinery/synth_constructor/proc/get_loaded_chassis_series()
	var/list/style_counts = list()
	for(var/id in chassis_slots)
		var/obj/item/bodypart/robotic_part = loaded_parts[id]
		if(!robotic_part)
			continue
		var/style_name = get_bodypart_style(robotic_part)
		if(!style_name)
			continue
		style_counts[style_name] = (style_counts[style_name] || 0) + 1

	if(!length(style_counts))
		return "standard"
	if(length(style_counts) > 1)
		return "Mixed"
	for(var/style_name in style_counts)
		return style_name
	return "standard"

/obj/machinery/synth_constructor/proc/get_series_code(series_name)
	switch(series_name)
		if("standard")
			return "STD"
		if("engineer")
			return "ENG"
		if("security")
			return "SEC"
		if("mining")
			return "MIN"
		if("Talon")
			return "TLN"
		if("Nanotrasen")
			return "NTS"
		if("Morpheus")
			return "MOR"
		if("Veymed")
			return "VEY"
		if("Bishop")
			return "BSH"
		if("Bishop 2.0")
			return "BS2"
		if("Hephaestus")
			return "HEP"
		if("Hephaestus 2.0")
			return "HP2"
		if("Shellguard")
			return "SHL"
		if("Xion")
			return "XION"
		if("Xion 2.0")
			return "XI2"
		if("Grayson")
			return "GRY"
		if("Cybersolutions")
			return "CYS"
		if("Ward")
			return "WRD"
		if("Zeng-Hu")
			return "ZHU"
		if("Mariinsky")
			return "MAR"
		if("Mixed")
			return "MIX"
	return uppertext(copytext("[series_name]", 1, 5))

/obj/machinery/synth_constructor/proc/apply_identification_tattoo(mob/living/carbon/human/assembled, series_name)
	var/obj/item/bodypart/head/assembled_head = assembled.get_bodypart(BODY_ZONE_HEAD)
	var/obj/item/bodypart/chest/assembled_chest = assembled.get_bodypart(BODY_ZONE_CHEST)
	if(!assembled_head)
		return
	var/serial_number = assembly_serial
	var/series_code = get_series_code(series_name)
	var/identification_text = "<span style='color:#9aa4ac'>Серия [html_encode(series_code)] | ID [html_encode(serial_number)]</span>"
	if(length(assembled_head.tattoo_text))
		assembled_head.tattoo_text += "; [identification_text]"
	else
		assembled_head.tattoo_text = identification_text
	if(add_genitals && assembled_chest)
		var/groin_identification_text = "<span style='color:#9aa4ac'>ID [html_encode(series_code)]-[html_encode(serial_number)]</span>"
		set_tattoo_text_for_zone(assembled_chest, TATTOO_ZONE_GROIN, groin_identification_text)

/obj/machinery/synth_constructor/proc/implant_available(obj/item/item)
	if(QDELETED(item) || item.loc != src)
		return FALSE
	if(istype(item, /obj/item/implant))
		var/obj/item/implant/implant = item
		return !implant.imp_in
	if(istype(item, /obj/item/organ/cyberimp))
		var/obj/item/organ/cyberimp/module = item
		return !module.owner
	return FALSE

/obj/machinery/synth_constructor/proc/install_loaded_implants(mob/living/carbon/human/assembled)
	for(var/obj/item/item as anything in loaded_implants.Copy())
		if(install_loaded_implant(assembled, item) || !implant_available(item))
			loaded_implants -= item
		else
			audible_message(span_warning("[src] не смог установить [item]. Деталь осталась в лотке."))

/obj/machinery/synth_constructor/proc/install_loaded_implant(mob/living/carbon/human/assembled, obj/item/item)
	if(!implant_available(item) || QDELETED(assembled))
		return FALSE
	if(istype(item, /obj/item/implant))
		var/obj/item/implant/implant = item
		// Объединение зарядов может штатно удалить устанавливаемый экземпляр.
		return implant.implant(assembled, null, TRUE) && (QDELETED(implant) || implant.imp_in == assembled)
	var/obj/item/organ/cyberimp/module = item
	if(!module.can_install_automatically(assembled))
		return FALSE
	module.Insert(assembled, TRUE)
	return !QDELETED(module) && module.owner == assembled

// За время предварительных сигналов могли заменить деталь, отозвать заказ или отключить станок.
/obj/machinery/synth_constructor/proc/can_commit_core(mob/living/carbon/human/assembled, obj/item/mmi/core, datum/synth_assembly/order)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(src) || QDELETED(core) || QDELETED(assembled) || active_assembly != order || (order && !hardware_ready(assembled, order)))
		return FALSE
	return core == assembled.consciousness_carrier && core.loc == assembled && assembled.get_consciousness_component()?.is_functional()

// Замена ядра разрешена только в новой пустой оболочке с исправной штатной деталью.
/obj/machinery/synth_constructor/proc/install_cognitive_core(mob/living/carbon/human/assembled)
	if(QDELETED(assembled) || assembled.mind || assembled.key || assembled.client || !assembled.carrier_granted_by_species)
		return FALSE
	var/obj/item/mmi/posibrain/stock = assembled.consciousness_carrier
	var/datum/component/consciousness_carrier/controller = assembled.get_consciousness_component()
	if(!istype(stock) || stock.brainmob || !controller?.is_functional() || controller.changing_connection)
		return FALSE
	var/obj/item/mmi/core = cognitive_core_part
	if(!core)
		return TRUE
	if(core.loc != src || !cognitive_core_can_be_assembled(core))
		return FALSE
	var/datum/callback/validate = CALLBACK(src, PROC_REF(can_commit_core), assembled, core, active_assembly)
	if(!assembled.dna?.species?.accepts_consciousness_carrier(core))
		return FALSE
	if(assembled.remove_consciousness_carrier(FALSE) != stock)
		return FALSE
	if(!assembled.install_consciousness_carrier(core, validate = validate, return_to = src))
		if(QDELETED(src) || QDELETED(assembled))
			return FALSE
		if(!QDELETED(core) && core.loc == src && !cognitive_core_part)
			cognitive_core_part = core
		if(!QDELETED(stock) && !stock.is_occupied() && stock.loc == assembled.drop_location() && assembled.install_consciousness_carrier(stock, FALSE))
			assembled.carrier_granted_by_species = TRUE
		return FALSE
	if(cognitive_core_part == core)
		cognitive_core_part = null
	if(!QDELETED(stock) && !stock.is_occupied() && stock.loc == assembled.drop_location())
		qdel(stock)
	return TRUE

/obj/structure/filler/synth_constructor
	name = "synthetic constructor frame"
	icon = 'icons/effects/effects.dmi'
	icon_state = "nothing"
	invisibility = 0
	mouse_opacity = MOUSE_OPACITY_OPAQUE

/obj/structure/filler/synth_constructor/attack_hand(mob/user, act_intent = user?.a_intent, attackchain_flags)
	if(parent)
		return parent.attack_hand(user, act_intent, attackchain_flags)
	return ..()

/obj/structure/filler/synth_constructor/attackby(obj/item/user_item, mob/living/user, params)
	if(parent)
		return parent.attackby(user_item, user, params)
	return ..()

/obj/structure/filler/synth_constructor/examine(mob/user)
	if(parent)
		return parent.examine(user)
	return ..()

/// Позволяет призраку войти в оболочку, кликнув по самому телу, а не только по спавнеру.
/datum/component/synth_shell_activator
	var/obj/effect/mob_spawn/human/synth_shell/spawner

/datum/component/synth_shell_activator/Initialize(new_spawner)
	. = ..()
	if(!isliving(parent) || !istype(new_spawner, /obj/effect/mob_spawn/human/synth_shell))
		return COMPONENT_INCOMPATIBLE
	spawner = new_spawner
	RegisterSignal(parent, COMSIG_ATOM_ATTACK_GHOST, PROC_REF(on_attack_ghost))

/datum/component/synth_shell_activator/UnregisterFromParent()
	UnregisterSignal(parent, COMSIG_ATOM_ATTACK_GHOST)
	return ..()

/datum/component/synth_shell_activator/proc/on_attack_ghost(datum/source, mob/dead/observer/user)
	SIGNAL_HANDLER
	if(QDELETED(spawner))
		return
	INVOKE_ASYNC(spawner, TYPE_PROC_REF(/atom, attack_ghost), user, FALSE)
	return COMPONENT_NO_ATTACK_HAND

/obj/effect/mob_spawn/human/synth_shell
	name = "неактивная оболочка синтетика"
	job_description = "Оболочка синтетика"
	mob_name = "неактивная оболочка синтетика"
	icon = null
	icon_state = null
	density = FALSE
	anchored = TRUE
	roundstart = FALSE
	death = FALSE
	can_load_appearance = FALSE
	ghost_usable = TRUE
	short_desc = "Вы - только что собранное шасси синтетика, ожидающее инициализации."
	flavour_text = "Вас собрали в конструкторе синтетиков без активного сознания. Ваша задача - служить станции в качестве синтетика."
	// Та же категория, что у гост-ролей вроде Гост-Кафе - попадает в общий список.
	category = "misc"
	var/mob/living/carbon/human/target_shell

/obj/effect/mob_spawn/human/synth_shell/Initialize(mapload, mob/living/carbon/human/new_shell)
	target_shell = new_shell
	if(target_shell)
		mob_name = target_shell.real_name
		name = "[target_shell.real_name] activation shell"
	. = ..()
	if(target_shell)
		var/area/shell_area = get_area(target_shell)
		notify_ghosts("[target_shell] ожидает активации: [shell_area?.name].", ghost_sound = 'sound/misc/server-ready.ogg', enter_link = "<a href=?src=[REF(src)];activate=1>(Нажмите для входа)</a>", source = src, action = NOTIFY_ATTACK, flashwindow = FALSE, ignore_dnr_observers = TRUE)

/obj/effect/mob_spawn/human/synth_shell/Destroy()
	target_shell = null
	return ..()

/obj/effect/mob_spawn/human/synth_shell/Topic(href, href_list)
	..()
	if(href_list["activate"])
		var/mob/dead/observer/ghost = usr
		if(istype(ghost))
			attack_ghost(ghost, FALSE)

/obj/effect/mob_spawn/human/synth_shell/allow_spawn(mob/user, silent = FALSE)
	if(!can_latejoin())
		if(user && !silent)
			to_chat(user, span_warning("У оболочки нет свободного позитронного мозга."))
		return FALSE
	return ..()

/obj/effect/mob_spawn/human/synth_shell/can_latejoin()
	if(QDELETED(target_shell) || target_shell.key || target_shell.client || target_shell.mind)
		return FALSE
	var/obj/item/mmi/device = target_shell.consciousness_carrier
	return istype(device) && device.allows_vacant_chassis() && !device.brainmob && target_shell.has_vital_organs(require_functional = TRUE)

/obj/effect/mob_spawn/human/synth_shell/create(ckey, name, load_character)
	// Пока призрак подтверждал вход, мозг могли извлечь или заменить занятым.
	if(!can_latejoin())
		return
	if(target_shell.stat == DEAD && !target_shell.revive())
		return
	target_shell.ckey = ckey
	ADD_TRAIT(target_shell, TRAIT_EXEMPT_HEALTH_EVENTS, GHOSTROLE_TRAIT)
	ADD_TRAIT(target_shell, TRAIT_NO_MIDROUND_ANTAG, GHOSTROLE_TRAIT)

	if(target_shell.mind)
		target_shell.mind.assigned_role = "Оболочка синтетика"

	var/output_message = ""
	output_message += "<p class='medium'>Вы - <b>[target_shell.real_name]</b>.</p>"
	output_message += "<p>[short_desc]</p>"
	if(flavour_text)
		output_message += "<p>[flavour_text]</p>"
	to_chat(target_shell, examine_block(output_message))

	qdel(src)
