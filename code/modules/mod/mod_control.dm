GLOBAL_LIST_INIT(possible_modsuit_slot, list(ITEM_SLOT_BACK, ITEM_SLOT_BELT))
//увы в дефайны МОДов этот список не пихнуть, потому что дефайны слотов компилятся позже

/obj/item/mod
	name = "Base MOD"
	desc = "Вы не должны это видеть, кричите на кодера!"
	icon = 'modular_bluemoon/icons/obj/clothing/modsuit/mod_clothing.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/modsuit/mod_clothing.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/modsuit/mod_clothing_anthro.dmi'
	var/mod_flags
	icon_state = "standard-control"
	item_state = "standard-control"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/mod/control
	armor_type = /datum/armor/modsuit_parts_and_control
	name = "MOD control unit"
	desc = "Управляющий блок Модульного Внешнего Устройства — питаемый костюм на спине, защищающий от различных условий окружающей среды."
	icon_state = "control"
	item_state = "control"
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK
	strip_delay = 10 SECONDS
	actions_types = list(
		/datum/action/item_action/mod/deploy,
		/datum/action/item_action/mod/activate,
		/datum/action/item_action/mod/module,
		/datum/action/item_action/mod/panel,
		/datum/action/item_action/mod/deploy/ai,
		/datum/action/item_action/mod/activate/ai,
		/datum/action/item_action/mod/module/ai,
		/datum/action/item_action/mod/panel/ai,
		/datum/action/item_action/mod/hardlight_deploy,
		/datum/action/item_action/mod/hardlight_deploy/chooce_color,
	)
	resistance_flags = NONE
	max_heat_protection_temperature = SPACE_SUIT_MAX_TEMP_PROTECT
	min_cold_protection_temperature = SPACE_SUIT_MIN_TEMP_PROTECT
	permeability_coefficient = 0.01
	siemens_coefficient = 0.5
	alternate_worn_layer = BODY_FRONT_LAYER
	light_system = OVERLAY_LIGHT_DIRECTIONAL
	light_on = FALSE
	var/obj/item/mod/core/core
	var/applied_core = /obj/item/mod/core/standard
	var/datum/mod_link/mod_link
	var/starting_frequency
	var/status_flags
	var/datum/mod_theme/theme = /datum/mod_theme

	var/skin = "standard"
	var/visual_skin
	var/ui_theme = "ntos"
	var/modkit_name
	var/modkit_desc
	var/datum/armolex_hud/armolex_hud
	var/have_emp_special = FALSE
	var/seconds_electrified = MACHINE_NOT_ELECTRIFIED
	var/interface_break = FALSE
	var/complexity_max = DEFAULT_MAX_COMPLEXITY
	var/complexity = 0
	var/cell_drain = DEFAULT_CHARGE_DRAIN
	var/slowdown_inactive = 2
	var/slowdown_active = 1
	var/extended_desc
	var/activation_step_time = MOD_ACTIVATION_STEP_TIME
	var/list/need_to_conseal = list()
	var/datum/overlay_effect/hardlight_effect
	var/alist/mod_parts = alist(
		MOD_PART_HEAD = /obj/item/clothing/mod_part/head,
		MOD_PART_CHEST = /obj/item/clothing/mod_part/suit,
		MOD_PART_GLOVES = /obj/item/clothing/mod_part/gloves,
		MOD_PART_FEET = /obj/item/clothing/mod_part/shoes,
		MOD_PART_CELL = null,
		MOD_PART_SELF = null,
	)

	var/list/initial_modules = list()
	var/list/modules = list()
	var/obj/item/mod/module/selected_module
	var/mob/living/silicon/ai
	var/movedelay = 0
	COOLDOWN_DECLARE(cooldown_mod_move)
	var/mob/living/carbon/human/wearer
	var/can_install_pai = FALSE
	var/current_armor_module_installed = 0
	var/max_armor_module_count = 2
	var/allowed_genital_overlays = FALSE

/obj/item/mod/control/Initialize(mapload, new_theme, new_skin, list/parts)
	. = ..()
	if(new_theme)
		theme = new_theme
	theme = GLOB.mod_themes[theme]
	set_wires(new /datum/wires/mod(src))
	if(ispath(MOD_CELL))
		var/cell_type = mod_parts[MOD_PART_CELL]
		mod_parts[MOD_PART_CELL] = new cell_type
	for(var/index in mod_parts)
		if(!ispath(mod_parts[index]) || index == MOD_PART_CELL)
			continue
		var/part_type = mod_parts[index]
		var/obj/item/clothing/mod_part/part = new part_type
		mod_parts[index] = part
		part.mod = src
	mod_parts[MOD_PART_SELF] = src
	core = new applied_core
	core.install(src)
	mod_link = new(src, starting_frequency)
	theme.setup_theme(src, new_skin)
	update_flags()
	update_speed()
	for(var/obj/item/mod/module/module as anything in initial_modules)
		module = new module
		if(module.type in theme.inbuilt_modules)
			module.removable = module.removable_inbuilt
		install(module)
	RegisterSignal(src, COMSIG_ATOM_EXITED, PROC_REF(on_exit))
	movedelay = CONFIG_GET(number/movedelay/run_delay)
	mod_parts[MOD_PART_SELF] = src

/obj/item/mod/control/Destroy()
	UnregisterSignal(src, COMSIG_ATOM_EXITED)
	QDEL_NULL(armolex_hud)
	remove_pai()
	QDEL_NULL(mod_link)
	if(is_active())
		STOP_PROCESSING(SSobj, src)
	if(wearer)
		for(var/obj/item/clothing/mod_part/part in get_mod_parts(include_cell = FALSE))
			if(part.loc == wearer)
				conceal(null, part, TRUE)
		wearer.clear_bodypart_overlays()
		unset_wearer()
	for(var/obj/item/mod/module/module as anything in modules.Copy())
		uninstall(module, deleting = TRUE)
		qdel(module)
	QDEL_NULL(hardlight_effect)
	QDEL_NULL(core)
	for(var/index in mod_parts.Copy())
		var/obj/item/part = mod_parts[index]
		mod_parts -= index
		if(QDELETED(part))
			continue
		qdel(part)
	QDEL_NULL(ai)
	QDEL_NULL(wires)
	return ..()

/obj/item/mod/control/examine_more(mob/user)
	. = ..()
	. += extended_desc

/obj/item/mod/control/process(delta_time)
	var/obj/item/stock_parts/cell/cell = get_cell()
	if(seconds_electrified > MACHINE_NOT_ELECTRIFIED)
		seconds_electrified--
	if(!check_charge(cell_drain) && is_active())
		power_off()
		return PROCESS_KILL
	if(cell?.cell_is_radioactive)
		AddComponent(/datum/component/radioactive, 0, src, 0)
	var/malfunctioning_charge_drain = 0
	if(is_malfunctioning())
		malfunctioning_charge_drain = rand(1,20)
	subtract_charge((cell_drain + malfunctioning_charge_drain) * delta_time)
	update_cell_alert()
	armolex_hud?.update()
	for(var/obj/item/mod/module/module as anything in modules)
		if(is_malfunctioning() && module.active && DT_PROB(MOD_EMP_SHUTDOWN_CHANCE, delta_time))
			module.on_deactivation()
		module.on_process(delta_time)
	if(is_malfunctioning() && DT_PROB(MOD_EMP_SHUTDOWN_CHANCE, delta_time)) //Случайное отключение/включение при ЕМП
		toggle_activate()

/obj/item/mod/control/equipped(mob/user, slot)
	..()
	if(slot == slot_flags)
		set_wearer(user)
	else if(wearer)
		unset_wearer()

/obj/item/mod/control/mob_can_equip(mob/living/M, mob/living/equipper, slot, disable_warning, bypass_equip_delay_self, clothing_check, list/return_warning)
	. = ..()
	if(slot == slot_flags && !M.get_item_by_slot(slot_flags))
		return TRUE

/obj/item/mod/control/dropped(mob/user)
	. = ..()
	for(var/obj/item/clothing/mod_part/part as anything in get_mod_parts(include_cell = FALSE))
		part.on_dropped(user, part, TRUE, drop_location())
	if(wearer)
		unset_wearer()

/obj/item/mod/control/item_action_slot_check(slot)
	if(slot == slot_flags)
		return TRUE

/obj/item/mod/control/allow_attack_hand_drop(mob/user)
	var/mob/living/carbon/carbon_user = user
	if(!istype(carbon_user) || src != carbon_user.back)
		return ..()
	for(var/obj/item/part as anything in get_mod_parts(include_cell = FALSE))
		if(part.loc != src)
			balloon_alert(carbon_user, "выдвиньте элементы МОДа!")
			playsound(src, 'sound/machines/scanbuzz.ogg', 25, FALSE, SILENCED_SOUND_EXTRARANGE)
			return FALSE
	return ..()

/obj/item/mod/control/MouseDrop(atom/over_object)
	var/obj/item/target_object = wearer?.get_item_by_slot(slot_flags)
	if(is_welded())
		return balloon_alert(wearer, "Заварено!")
	if(src != target_object || !istype(over_object, /atom/movable/screen/inventory/hand))
		return ..()
	if(is_active())
		balloon_alert(wearer, "Отключите МОД!")
		return playsound(src, 'sound/machines/scanbuzz.ogg', 25, FALSE, SILENCED_SOUND_EXTRARANGE)

	if(one_of_parts_deployed())
		balloon_alert(wearer, "выдвиньте элементы МОДа!")
		playsound(src, 'sound/machines/scanbuzz.ogg', 25, FALSE, SILENCED_SOUND_EXTRARANGE)
		return

	if(!wearer.incapacitated())
		var/atom/movable/screen/inventory/hand/ui_hand = over_object
		if(wearer.putItemFromInventoryInHandIfPossible(src, ui_hand.held_index))
			add_fingerprint(wearer)
			return ..()

/obj/item/mod/control/attack_hand(mob/user)
	var/obj/item/stock_parts/cell/cell = get_cell()
	if(seconds_electrified && cell?.charge)
		if(shock(user))
			return
	if(is_open() && loc == user)
		if(!can_replace_cell())
			return
		if(!cell)
			balloon_alert(user, "нет батареи!")
			return
		balloon_alert(user, "изъятие батареи...")
		if(!do_after(user, 1 SECONDS, target = src))
			balloon_alert(user, "прервано!")
			return
		if(!can_replace_cell() || get_cell() != cell)
			return
		playsound(src, 'sound/machines/click.ogg', 50, TRUE, SILENCED_SOUND_EXTRARANGE)
		if(!user.put_in_hands(cell))
			cell.forceMove(drop_location())
		mod_parts[MOD_PART_CELL] = null
		update_cell_alert()
		return
	if(!is_active() || GetComponent(/datum/component/storage))
		return ..()

/obj/item/mod/control/AltClick(mob/user)
	var/obj/item/stock_parts/cell/cell = get_cell()
	if(seconds_electrified && cell?.charge && (shock(user)))
		return

	return ..()

/obj/item/mod/control/screwdriver_act(mob/living/user, obj/item/screwdriver)
	if(is_welded())
		balloon_alert(user, "Заварено!")
		return TOOL_ACT_TOOLTYPE_SUCCESS
	if(is_dna_locked())
		var/obj/item/mod/module/dna_lock/lock = locate() in modules
		if(!ishuman(user) || (lock && !lock.dna_check(user)))
			balloon_alert(user, "Заблокировано на ДНК!")
			return TOOL_ACT_TOOLTYPE_SUCCESS
	if(is_active() || is_activating())
		balloon_alert(user, "сначала отключите костюм!")
		return TOOL_ACT_TOOLTYPE_SUCCESS
	if(!screwdriver.use_tool(src, user, 0.5 SECONDS))
		balloon_alert(user, "прервано!")
		return TOOL_ACT_TOOLTYPE_SUCCESS
	if(is_active() || is_activating() || is_welded())
		balloon_alert(user, "панель заблокирована!")
		return TOOL_ACT_TOOLTYPE_SUCCESS
	screwdriver.play_tool_sound(src, MOD_PANEL_VOLUME)
	toggle_state(MOD_OPEN)
	return TOOL_ACT_TOOLTYPE_SUCCESS

/obj/item/mod/control/crowbar_act(mob/living/user, obj/item/crowbar)
	. = ..()
	if(!is_open())
		balloon_alert(user, "сначала откройте панель!")
		playsound(src, 'sound/machines/scanbuzz.ogg', 25, TRUE, SILENCED_SOUND_EXTRARANGE)
		return FALSE
	if(!allowed(user))
		balloon_alert(user, "недостаточный доступ!")
		playsound(src, 'sound/machines/scanbuzz.ogg', 25, TRUE, SILENCED_SOUND_EXTRARANGE)
		return
	if(SEND_SIGNAL(src, COMSIG_MOD_MODULE_REMOVAL, user) & MOD_CANCEL_REMOVAL)
		return FALSE
	if(length(modules))
		var/list/removable_modules = list()
		for(var/obj/item/mod/module/module as anything in modules)
			if(!module.removable)
				continue
			removable_modules += module
		var/obj/item/mod/module/module_to_remove = tgui_input_list(user, "Какой модуль вы хотите снять?", "Снять модули", removable_modules)
		if(module_to_remove?.mod != src || !module_to_remove.removable || (SEND_SIGNAL(src, COMSIG_MOD_MODULE_REMOVAL, user) & MOD_CANCEL_REMOVAL))
			return FALSE
		uninstall(module_to_remove, user)
		if(!QDELETED(module_to_remove))
			module_to_remove.forceMove(drop_location())
		crowbar.play_tool_sound(src, 100)
		return TRUE
	balloon_alert(user, "нет модулей!")
	playsound(src, 'sound/machines/scanbuzz.ogg', 25, TRUE, SILENCED_SOUND_EXTRARANGE)
	return FALSE

/obj/item/mod/control/welder_act(mob/living/user, obj/item/tool)
	. = ..()
	if(is_open() || !tool.tool_start_check(user, amount=5))
		return

	if(tool.use_tool(src, user, MOD_WELD_TIME, volume=100, amount=MOD_WELD_FUEL_COST))
		balloon_alert(user, "Успешно")
		toggle_state(MOD_WELDED)
		return

/obj/item/mod/control/wirecutter_act(mob/living/user, obj/item/tool)
	. = ..()
	if(!is_open())
		return
	wires.interact(user)

/obj/item/mod/control/attackby(obj/item/attacking_item, mob/living/user, params)
	var/obj/item/stock_parts/cell/cell = get_cell()
	// if(!is_open() && !attacking_item.tool_behaviour)
	// 	balloon_alert(user, "Откройте панель!")
	// 	playsound(src, 'sound/machines/scanbuzz.ogg', 25, TRUE, SILENCED_SOUND_EXTRARANGE)
	// 	return FALSE
	if(istype(attacking_item, /obj/item/paicard))
		return handle_paicard_insertion(attacking_item, user)

	if(istype(attacking_item, /obj/item/slimepotion))
		return handle_slimepotion_effect(attacking_item, user)

	if(istype(attacking_item, /obj/item/mod/module))
		return handle_module_inserting(attacking_item, user)

	else if(istype(attacking_item, /obj/item/stock_parts/cell))
		return handle_attack_cell(attacking_item, cell, user)

	else if(attacking_item.GetID())
		handle_change_access(attacking_item, user)
	return ..()

/obj/item/mod/control/proc/disable_emp_status()
	if(!is_malfunctioning() || QDELETED(src))
		return
	DISABLE_BITFIELD(status_flags, MOD_MALFUNCTION)
	interface_break = FALSE
	if(wearer)
		balloon_alert(wearer, "Системы вернулись в норму")

/obj/item/mod/control/emp_act(severity)
	. = ..()
	to_chat(wearer, span_notice("Обнаружен [severity > 1 ? "слабый" : "сильный"] электромагнитный импульс!"))
	if(!is_active() || !wearer || . & EMP_PROTECT_CONTENTS)
		return
	//Так как модули находятся в null спейсе, emp_act до них не доходит. Приходится вручную перебирать
	for(var/obj/item/mod/module/emp_target as anything in modules)
		emp_target.emp_act(severity)
	ENABLE_BITFIELD(status_flags, MOD_MALFUNCTION)
	addtimer(CALLBACK(src, PROC_REF(disable_emp_status)), 5 SECONDS, TIMER_UNIQUE|TIMER_OVERRIDE)
	selected_module = null
	if(have_emp_special) //некоторые особые модули дают высокую уязвимость к ЕМП носителю.
		emp_special(severity) //если есть ЕМП защита, то до этого прока даже не доходит.

/obj/item/mod/control/proc/emp_special(severity)
	wearer.apply_damage(severity*0.2, BURN, spread_damage=TRUE)
	to_chat(wearer, span_danger("Вы ощущаете как [src] нагревается из-за ЭМИ и обжигает вас!"))
	if (wearer.stat < UNCONSCIOUS && prob(10))
		wearer.emote("realagony")

/obj/item/mod/control/on_outfit_equip(mob/living/carbon/human/outfit_wearer, visuals_only, item_slot)
	if(visuals_only)
		set_wearer(outfit_wearer)
	quick_activation()

/obj/item/mod/control/proc/check_can_item_can_unlock(obj/item/target_item)
	var/is_pointy = target_item?.get_sharpness() == SHARP_POINTY
	var/is_saw = target_item?.tool_behaviour == TOOL_SAW
	var/is_welder = target_item?.tool_behaviour == TOOL_WELDER

	return is_pointy || is_saw || is_welder

/obj/item/mod/control/doStrip(mob/living/stripper, mob/owner)
	var/obj/item/item_in_hand = stripper.get_active_held_item()

	if(is_dna_locked() || is_welded())
		if(!check_can_item_can_unlock(item_in_hand) || !item_in_hand)
			return balloon_alert(stripper, "[is_dna_locked() ? "Заблокировано на ДНК!" : "Заварено!"]")
		else
			DISABLE_BITFIELD(status_flags, MOD_DNA_LOCKED)
			DISABLE_BITFIELD(status_flags, MOD_WELDED)

	if(!toggle_activate(stripper, force_deactivate = TRUE))
		return

	var/mob/living/carbon/human/stripped_wearer = wearer
	if(!stripped_wearer)
		return ..()
	for(var/obj/item/part as anything in get_mod_parts(include_cell = FALSE))
		conceal(null, part)
	stripped_wearer.clear_bodypart_overlays()
	return ..()

/obj/item/mod/control/worn_overlays(isinhands = FALSE, icon_file)
	. = ..()
	if(!isinhands)
		. += get_armor_plate_overlays("control", get_armor_visual_tier(), FALSE, get_visual_skin())
	if(!is_active())
		return
	if(get_visual_skin() == "luna")
		return
	for(var/obj/item/mod/module/module as anything in modules)
		var/list/module_icons = module.generate_worn_overlay()
		if(!length(module_icons))
			continue
		. += module_icons

/obj/item/mod/control/proc/set_wearer(mob/user)
	wearer = user
	armolex_hud?.bind_wearer()
	RegisterSignal(wearer, COMSIG_ATOM_EXITED, PROC_REF(on_exit))
	RegisterSignal(wearer, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, PROC_REF(on_borg_charge))
	RegisterSignal(wearer, COMSIG_PARENT_QDELETING, PROC_REF(on_wearer_deleted), override = TRUE)
	update_cell_alert()
	update_hardlight()
	for(var/obj/item/mod/module/module as anything in modules)
		module.on_equip()
	update_speed()

/obj/item/mod/control/proc/on_wearer_deleted(datum/source)
	SIGNAL_HANDLER
	unset_wearer()

/obj/item/mod/control/proc/unset_wearer()
	if(!wearer)
		return
	mod_link?.end_call()
	for(var/obj/item/mod/module/module as anything in modules)
		if(module.active)
			module.on_deactivation()
	if(is_active())
		finish_activation(FALSE)
	remove_hardlight()
	for(var/obj/item/mod/module/module as anything in modules)
		module.on_unequip()

	remove_module_actions(wearer)

	UnregisterSignal(wearer, list(COMSIG_ATOM_EXITED, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, COMSIG_PARENT_QDELETING))
	wearer.clear_alert("mod_charge")
	wearer = null
	armolex_hud?.bind_wearer()

/obj/item/mod/control/proc/remove_module_actions(mob/user, obj/item/mod/module/removed_module)
	for(var/datum/action/cooldown/module_action/action in user?.actions?.Copy())
		var/obj/item/mod/module/module = action.target
		if(module?.mod == src && (!removed_module || module == removed_module))
			qdel(action)

/obj/item/mod/control/proc/update_flags()
	var/list/used_skin = theme.skins[skin]
	// Установка платы и создание костюма обходят set_mod_skin(). При смене темы возвращаем штатный слой.
	alternate_worn_layer = LAZYACCESS(used_skin, CONTROL_LAYER) || initial(alternate_worn_layer)
	for(var/obj/item/clothing/mod_part/part in get_mod_parts(include_cell = FALSE))
		part.update_flags(used_skin)

/obj/item/mod/control/proc/quick_module(mob/user, right_click = FALSE)
	if(!length(modules))
		return
	var/list/display_names = list()
	var/list/items = list()
	for(var/obj/item/mod/module/module as anything in modules)
		if(module.module_type == MODULE_PASSIVE || module.module_type == MODULE_ARMOR)
			continue
		display_names[module.name] = REF(module)
		var/image/module_image = image(icon = module.icon, icon_state = module.icon_state)
		items += list(module.name = module_image)
	if(!length(items))
		return
	var/pick = show_radial_menu(user, src, items, custom_check = FALSE, require_near = TRUE)
	if(!pick)
		return
	var/module_reference = display_names[pick]
	var/obj/item/mod/module/selected_module = locate(module_reference) in modules
	if(!istype(selected_module) || user.incapacitated() || (user != wearer && user != ai))
		return

	return right_click ? generate_ability_button(selected_module, user) : selected_module.on_select()

/obj/item/mod/control/proc/generate_ability_button(obj/item/mod/module/M, mob/user = wearer)
	if(!user || (user != wearer && user != ai) || !(M in modules) || M.module_type == MODULE_PASSIVE || M.module_type == MODULE_ARMOR)
		return FALSE
	for(var/datum/action/cooldown/module_action/action in user.actions)
		if(action.target == M)
			return FALSE
	var/datum/action/cooldown/module_action/new_action = new(M)
	new_action.Grant(user)
	return TRUE

/obj/item/mod/control/proc/set_mod_color(new_color)
	var/list/all_parts = mod_parts
	for(var/index in all_parts)
		if(index == MOD_PART_CELL)
			continue
		var/obj/item/clothing/mod_part/part = all_parts[index]
		part.remove_atom_colour(WASHABLE_COLOUR_PRIORITY)
		part.add_atom_colour(new_color, FIXED_COLOUR_PRIORITY)
	src.remove_atom_colour(WASHABLE_COLOUR_PRIORITY)
	src.add_atom_colour(new_color, FIXED_COLOUR_PRIORITY)
	wearer?.regenerate_icons()

/obj/item/mod/control/proc/set_mod_skin(new_skin)
	if(is_active())
		CRASH("[src] tried to set skin while active!")
	// Вариант без собственных флагов меняет только внешний вид и сохраняет защиту темы.
	if(!(new_skin in theme.skins))
		return set_visual_skin(new_skin)
	clear_part_skins()
	visual_skin = null
	skin = new_skin
	var/list/skin_updating = mod_parts.Copy()
	for(var/index in skin_updating)
		if(index == MOD_PART_CELL)
			continue
		var/obj/item/clothing/mod_part/piece = skin_updating[index]
		piece.icon_state = "[skin]-[initial(piece.icon_state)]"
		piece.item_state = "[skin]-[initial(piece.item_state)]"
	src.icon_state = "[skin]-[initial(src.icon_state)]"
	update_flags()
	wearer?.regenerate_icons()

/obj/item/mod/control/proc/get_visual_skin()
	return visual_skin || skin

/obj/item/mod/control/proc/set_visual_skin(new_skin)
	if(!istext(new_skin) || !length(new_skin))
		return FALSE
	clear_part_skins()
	visual_skin = new_skin
	for(var/obj/item/part in get_mod_parts(include_cell = FALSE, include_mod = TRUE))
		var/sealed_suffix = findtext(part.icon_state, "-sealed") ? "-sealed" : ""
		part.icon_state = "[visual_skin]-[initial(part.icon_state)][sealed_suffix]"
		part.item_state = "[visual_skin]-[initial(part.item_state)][sealed_suffix]"
	update_icon_state()
	wearer?.regenerate_icons()
	return TRUE

/obj/item/mod/control/proc/clear_part_skins()
	for(var/obj/item/clothing/mod_part/part as anything in get_mod_parts(include_cell = FALSE))
		part.paint_skin = null

/obj/item/mod/control/proc/shock(mob/living/user)
	var/obj/item/stock_parts/cell/cell = get_cell()
	if(!istype(user) || cell?.charge < 1)
		return FALSE
	do_sparks(5, TRUE, src)
	var/check_range = TRUE
	return electrocute_mob(user, cell, src, 0.7, check_range)

/obj/item/mod/control/proc/install(module, mob/user)
	var/obj/item/mod/module/new_module = module
	if(QDELETED(new_module) || new_module.mod || is_active() || is_activating())
		if(user)
			balloon_alert(user, "Сначала отключите костюм!")
		return FALSE
	if(!new_module.can_install(src, user))
		return FALSE
	if(is_type_in_list(new_module, theme.module_blacklist))
		return FALSE
	if(new_module.is_armor_module())
		if(!can_install_armor(new_module, user))
			return FALSE
	for(var/obj/item/mod/module/old_module as anything in modules)
		if(!check_modules_in_restricted_list(old_module, new_module, module, user))
			return
	if(!check_new_complexity(new_module, user))
		return
	if(user && !user.temporarilyRemoveItemFromInventory(new_module))
		return FALSE
	handle_pre_install(new_module)
	new_module.on_install()
	if(wearer)
		new_module.on_equip()
	if(user)
		balloon_alert(user, "[new_module] добавлен")
		playsound(src, 'sound/machines/click.ogg', 50, TRUE, SILENCED_SOUND_EXTRARANGE)

/obj/item/mod/control/proc/uninstall(module, user, deleting = FALSE)
	var/obj/item/mod/module/old_module = module
	if(!(old_module in modules))
		old_module.mod = null
		return
	modules -= old_module
	complexity -= old_module.complexity
	remove_module_actions(wearer, old_module)
	remove_module_actions(ai, old_module)
	if(old_module.active)
		old_module.on_deactivation()
	if(is_active())
		old_module.on_suit_deactivation()
	if(wearer)
		old_module.on_unequip()
	old_module.on_uninstall(deleting, user)
	old_module.mod = null

/obj/item/mod/control/proc/can_install_armor(obj/item/mod/module/armor/module, mob/user)
	if(!istype(module, /obj/item/mod/module/armor))
		return FALSE
	if(locate(/obj/item/mod/module/stealth/wraith) in modules)
		if(user)
			balloon_alert(user, "несовместимо с Wraith")
		return FALSE
	if(!check_compatible_theme_with_armor(user) || !module.check_unfinished_armor_state(user))
		return FALSE
	var/count = 0
	for(var/obj/item/mod/module/armor/installed in modules)
		if(installed.armor_module_type == module.armor_module_type)
			count++
	return check_max_count_armor(count, module, user)

/obj/item/mod/control/proc/update_access(mob/user, obj/item/card/id/card)
	if(!allowed(user))
		balloon_alert(user, "недостаточный доступ!")
		playsound(src, 'sound/machines/scanbuzz.ogg', 25, TRUE, SILENCED_SOUND_EXTRARANGE)
		return
	req_access = card.access.Copy()
	balloon_alert(user, "доступ обновлён")

/obj/item/mod/control/proc/update_cell_alert()
	if(!wearer)
		return
	if(!core?.charge_source())
		wearer.throw_alert("mod_charge", /atom/movable/screen/alert/nocell)
		return
	var/remaining_cell = get_charge() / core.max_charge_amount()
	switch(remaining_cell)
		if(0.75 to INFINITY)
			wearer.clear_alert("mod_charge")
		if(0.5 to 0.75)
			wearer.throw_alert("mod_charge", /atom/movable/screen/alert/lowcell, 1)
		if(0.25 to 0.5)
			wearer.throw_alert("mod_charge", /atom/movable/screen/alert/lowcell, 2)
		if(0.01 to 0.25)
			wearer.throw_alert("mod_charge", /atom/movable/screen/alert/lowcell, 3)
		else
			wearer.throw_alert("mod_charge", /atom/movable/screen/alert/emptycell)

/obj/item/mod/control/proc/update_speed()
	var/list/parts = get_deployable_parts()
	if(!length(parts))
		return
	var/slowdown = is_active() ? slowdown_active : slowdown_inactive
	for(var/obj/item/mod/module/module as anything in modules)
		slowdown += module.get_slowdown()
	var/part_slowdown = slowdown / length(parts)
	for(var/obj/item/clothing/mod_part/part as anything in parts)
		part.slowdown = (obj_flags & SPEED_POTION_EFFECT || part.obj_flags & SPEED_POTION_EFFECT) ? 0 : part_slowdown
	wearer?.update_equipment_speed_mods()

/obj/item/mod/control/proc/power_off()
	balloon_alert(wearer, "обесточено!")
	toggle_activate(wearer, force_deactivate = TRUE)

/obj/item/mod/control/proc/on_exit(datum/source, atom/movable/part, direction)
	SIGNAL_HANDLER
	if(part.loc == src || part == src)
		return
	if(ispAI(ai))
		var/mob/living/silicon/pai/pai = ai
		if(part == pai || part == pai.card)
			remove_pai()
			return
	var/obj/item/stock_parts/cell/cell = get_cell()
	if(part == cell)
		mod_parts[MOD_PART_CELL] = null
		update_cell_alert()
		return
	if(part.loc == wearer)
		return
	if(modules.Find(part))
		uninstall(part)
		return
	if(is_mod_part(part))
		INVOKE_ASYNC(src, PROC_REF(conceal), wearer, part)
		if(is_active())
			INVOKE_ASYNC(src, PROC_REF(toggle_activate), wearer, TRUE)
		return

/obj/item/mod/control/proc/quick_toggle_parts(mob/user)
	if(!wearer || is_activating())
		return FALSE
	var/retract = all_parts_deployed()
	var/mob/living/carbon/human/current_wearer = wearer
	ENABLE_BITFIELD(status_flags, MOD_ACTIVATING)
	for(var/obj/item/clothing/mod_part/part as anything in get_deployable_parts())
		var/deployed = wearer.get_item_by_slot(part.slot_flags) == part
		if(deployed != retract)
			continue
		if(!do_after(wearer, activation_step_time, wearer, MOD_ACTIVATION_STEP_FLAGS, extra_checks = CALLBACK(src, PROC_REF(has_wearer))))
			break
		if(QDELETED(src) || wearer != current_wearer)
			break
		if(retract)
			conceal(user, part)
		else if(deploy(user, part))
			part.seal_part(is_active())
	DISABLE_BITFIELD(status_flags, MOD_ACTIVATING)
	update_control_overlay()
	return TRUE

/obj/item/mod/control/proc/on_borg_charge(datum/source, amount)
	SIGNAL_HANDLER
	var/obj/item/stock_parts/cell/cell = get_cell()

	if(!cell)
		return
	cell.give(amount)

/obj/item/mod/control/proc/send_modsuit_message(viewer, title, message)

	var/dat = "<style>"

	dat += ".background-box {background-color: #120101; border: 1px solid #d4cccc; padding: 0; font-family: 'Courier New', monospace; color: #b0b0b0; box-shadow: 0 0 15px rgb(255, 248, 248);}"

	dat += ".message-header {background-color: #120101; color: #f1f1f1; text-align: center; font-weight: bold; padding: 10px 0; margin: 0; text-transform: uppercase; border-bottom: 1px solid #910101; text-shadow: 0 0 8px #910101; letter-spacing: 2px; position: relative;}"

	dat += ".message-header::before { position: absolute; left: 15px; animation: retro-spin 1s linear infinite; color: #0d1735;}"
	dat += ".message-row {padding: 10px 15px; margin: 4px 0; line-height: 1.4; font-size: 12px; transition: all 0.1s; border-left: 2px solid transparent;}"
	dat += ".message-row:hover {background-color: #1b4b5a; color: #ffffff; border-left: 2px solid #15cffd;}"

	dat += ".message-row:nth-child(odd) {background-color: #080808;}"

	dat += "</style>"

	dat += "<div class='background-box'>"
	dat += "<div class='message-header'>[title]</div>"
	dat += "<div class='message-row'>[message]</div>"
	dat += "</div>"

	to_chat(viewer, dat)
