/**
 * Borg private/donator skins registry.
 *
 * Инструкция:
 * 1. Для каждого приватного спрайта создавайте отдельный subtype от /datum/borg_donator_skin ниже.
 * 2. В module_type укажите модуль борга, в radial-меню которого должен появляться этот спрайт.
 * 3. В preview_icon/preview_icon_state укажите иконку и icon_state, которые будут показываться в превью radial-меню.
 * 4. В cyborg_base_icon и cyborg_icon_override укажите реальные спрайты, которые борг получит после выбора.
 * 5. Не забудьте добавить новый datum в GLOB.borg_donator_skins внизу файла.
 *
 * Правила доступа:
 * - ckey_whitelist поддерживает исходные key, нормализованные ckey и enc1 ID от любого из этих вариантов.
 * - donator_group можно использовать вместо ckey_whitelist или вместе с ним.
 */

/proc/build_private_radial_preview(icon/icon_file, icon_state, pixel_x = 0, pixel_y = 0)
	var/image/preview = image(icon = icon_file, icon_state = icon_state)
	preview.pixel_x = pixel_x
	preview.pixel_y = pixel_y

	return preview

/datum/borg_donator_skin
	var/name = ""
	var/module_type = /obj/item/robot_module

	var/icon/preview_icon = 'icons/mob/robots.dmi'
	var/preview_icon_state = ""
	var/preview_pixel_x = 0
	var/preview_pixel_y = 0

	var/list/ckey_whitelist = list()
	var/donator_group = DONATOR_GROUP_NONE

	var/cyborg_base_icon = null
	var/icon/cyborg_icon_override = null
	var/special_light_key = null
	var/sleeper_overlay = null
	var/moduleselect_icon = null
	var/icon/moduleselect_alternate_icon = null
	var/hat_offset = null
	var/hasrest = null
	var/dogborg = null
	var/drakerest = null
	var/has_snowflake_deadsprite = null
	var/cyborg_pixel_offset = null
	var/sit_lamp_has_state = null

/datum/borg_donator_skin/proc/can_use(client/C)
	return C && is_allowed_for(C.key)

/// Whitelist membership OR donor group membership grants access; neither configured means no access.
/datum/borg_donator_skin/proc/is_allowed_for(user_key)
	if(!length_char(ckey(user_key)))
		return FALSE

	if(length(ckey_whitelist) && is_key_in_whitelist(user_key, ckey_whitelist))
		return TRUE

	if(donator_group != DONATOR_GROUP_NONE && is_donator_group(user_key, donator_group))
		return TRUE

	return FALSE

/datum/borg_donator_skin/proc/is_available_for(obj/item/robot_module/module, client/C)
	return module && istype(module, module_type) && can_use(C)

/datum/borg_donator_skin/proc/build_preview()
	return build_private_radial_preview(preview_icon, preview_icon_state, preview_pixel_x, preview_pixel_y)

/datum/borg_donator_skin/proc/apply_to(obj/item/robot_module/module)
	if(isnull(cyborg_base_icon))
		CRASH("Borg donator skin [type] does not define cyborg_base_icon.")

	module.cyborg_base_icon = cyborg_base_icon

	if(!isnull(cyborg_icon_override))
		module.cyborg_icon_override = cyborg_icon_override
	if(!isnull(special_light_key))
		module.special_light_key = special_light_key
	if(!isnull(sleeper_overlay))
		module.sleeper_overlay = sleeper_overlay
	if(!isnull(moduleselect_icon))
		module.moduleselect_icon = moduleselect_icon
	if(!isnull(moduleselect_alternate_icon))
		module.moduleselect_alternate_icon = moduleselect_alternate_icon
	if(!isnull(hat_offset))
		module.hat_offset = hat_offset
	if(!isnull(hasrest))
		module.hasrest = hasrest
	if(!isnull(dogborg))
		module.dogborg = dogborg
	if(!isnull(drakerest))
		module.drakerest = drakerest
	if(!isnull(has_snowflake_deadsprite))
		module.has_snowflake_deadsprite = has_snowflake_deadsprite
	if(!isnull(cyborg_pixel_offset))
		module.cyborg_pixel_offset = cyborg_pixel_offset
	//Учитесь сосунки
	module.sit_lamp_has_state =  module.sit_lamp_has_state || sit_lamp_has_state

/obj/item/robot_module/proc/get_selectable_borg_icons(list/base_icons, client/C)
	var/list/selectable_icons = base_icons.Copy()

	if(C)
		for(var/datum/borg_donator_skin/donor_skin in GLOB.borg_donator_skins)
			if(donor_skin.is_available_for(src, C))
				selectable_icons[donor_skin.name] = donor_skin.build_preview()

	return sort_list(selectable_icons)

/obj/item/robot_module
	var/use_private_skin_optional_menu = FALSE
	var/private_skin_optional_menu_used = FALSE
	var/sit_lamp_has_state = FALSE

/obj/item/robot_module/proc/get_available_donator_borg_icons(client/C)
	var/list/donor_icons = list()

	if(C)
		for(var/datum/borg_donator_skin/donor_skin in GLOB.borg_donator_skins)
			if(donor_skin.is_available_for(src, C))
				donor_icons[donor_skin.name] = donor_skin.build_preview()

	return sort_list(donor_icons)

/obj/item/robot_module/proc/show_optional_donator_borg_icon_menu(mob/living/silicon/robot/R, cancel_uses_default = FALSE)
	if(private_skin_optional_menu_used)
		return TRUE
	if(!istype(R) || !R.client)
		return TRUE

	var/list/donor_icons = get_available_donator_borg_icons(R.client)
	if(!length(donor_icons))
		return TRUE

	var/icon/default_icon = 'icons/mob/robots.dmi'
	if(!isnull(cyborg_icon_override))
		default_icon = cyborg_icon_override

	var/list/selectable_icons = list("Default" = image(icon = default_icon, icon_state = cyborg_base_icon))
	for(var/donor_icon_name in donor_icons)
		selectable_icons[donor_icon_name] = donor_icons[donor_icon_name]

	var/choice = show_radial_menu(R, R, sort_list(selectable_icons), custom_check = CALLBACK(src, PROC_REF(check_menu), R), radius = 42, require_near = TRUE)
	if(!choice)
		if(cancel_uses_default)
			private_skin_optional_menu_used = TRUE
			return TRUE
		return FALSE

	if(choice == "Default")
		private_skin_optional_menu_used = TRUE
		return TRUE

	if(!apply_donator_borg_icon(choice, R.client))
		return FALSE
	private_skin_optional_menu_used = TRUE
	return TRUE

/obj/item/robot_module/proc/apply_donator_borg_icon(selection_name, client/C)
	if(!selection_name || !C)
		return FALSE

	for(var/datum/borg_donator_skin/donor_skin in GLOB.borg_donator_skins)
		if(donor_skin.name != selection_name)
			continue
		if(!donor_skin.is_available_for(src, C))
			continue

		donor_skin.apply_to(src)
		return TRUE

	return FALSE

// РАБОЧИЙ ШАБЛОН
// 1. Скопируйте этот пример.
// 2. Укажите уникальный путь datum, name, module_type и ckey_whitelist/donator_group.
// 3. Укажите preview_icon/preview_icon_state для radial-меню.
// 4. Укажите cyborg_base_icon/cyborg_icon_override для фактического спрайта борга.
// 5. Раскомментируйте datum и добавьте его в GLOB.borg_donator_skins ниже.
//
// /datum/borg_donator_skin/example/pe4henika
// 	name = "Pe4henika Debug Skin"
// 	module_type = /obj/item/robot_module/standard
// 	preview_icon = 'modular_splurt/icons/mob/robots.dmi'
// 	preview_icon_state = "missm_sd"
// 	ckey_whitelist = list("pe4henika")
// 	cyborg_base_icon = "missm_sd"
// 	cyborg_icon_override = 'modular_splurt/icons/mob/robots.dmi'
// 	hat_offset = 3
//
// ВОЗМОЖНЫЕ module_type
// /obj/item/robot_module - базовый Default; обычно не используйте, потому что совпадёт со всеми модулями.
// /obj/item/robot_module/standard - Standard
// /obj/item/robot_module/medical - Medical
// /obj/item/robot_module/engineering - Engineering
// /obj/item/robot_module/security - Security
// /obj/item/robot_module/peacekeeper - Peacekeeper
// /obj/item/robot_module/clown - Clown
// /obj/item/robot_module/butler - Service
// /obj/item/robot_module/miner - Miner
// /obj/item/robot_module/cargo - Cargo
// /obj/item/robot_module/roleplay - Roleplay
// /obj/item/robot_module/syndicatejack - Syndicate
// /obj/item/robot_module/syndicate - Syndicate Assault
// /obj/item/robot_module/syndicate_medical - Syndicate Medical
// /obj/item/robot_module/syndicate_medical/slaver - Slaver Medical Combat
// /obj/item/robot_module/saboteur - Syndicate Saboteur
// /obj/item/robot_module/syndicate/inteq - InteQ Assault
// /obj/item/robot_module/syndicate_medical/inteq - InteQ Medical
// /obj/item/robot_module/saboteur/inteq - InteQ Saboteur
// /obj/item/robot_module/inteq_builder - InteQ Engineering
// /obj/item/robot_module/syndicate/spider - Spider Assault
// /obj/item/robot_module/syndicate_medical/spider - Spider Medical
// /obj/item/robot_module/saboteur/spider - Spider Saboteur


/datum/borg_donator_skin/syndicate/inteq/mekafl
	name = "ANI-Meka"
	module_type = /obj/item/robot_module/syndicate/inteq
	preview_icon = 'modular_splurt/icons/mob/robots_32x64.dmi'
	preview_icon_state = "mekafl"
	ckey_whitelist = list("foxrtotlimda")
	cyborg_base_icon = "mekafl"
	cyborg_icon_override = 'modular_splurt/icons/mob/robots_32x64.dmi'
	hat_offset = TALL_HAT_OFFSET
	hasrest = TRUE

/datum/borg_donator_skin/syndicate_medical/inteq/mekafl
	name = "ANI-Meka"
	module_type = /obj/item/robot_module/syndicate_medical/inteq
	preview_icon = 'modular_splurt/icons/mob/robots_32x64.dmi'
	preview_icon_state = "mekafl"
	ckey_whitelist = list("foxrtotlimda")
	cyborg_base_icon = "mekafl"
	cyborg_icon_override = 'modular_splurt/icons/mob/robots_32x64.dmi'
	hat_offset = TALL_HAT_OFFSET
	hasrest = TRUE

/datum/borg_donator_skin/saboteur/inteq/mekafl
	name = "ANI-Meka"
	module_type = /obj/item/robot_module/saboteur/inteq
	preview_icon = 'modular_splurt/icons/mob/robots_32x64.dmi'
	preview_icon_state = "mekafl"
	ckey_whitelist = list("foxrtotlimda")
	cyborg_base_icon = "mekafl"
	cyborg_icon_override = 'modular_splurt/icons/mob/robots_32x64.dmi'
	hat_offset = TALL_HAT_OFFSET
	hasrest = TRUE

/datum/borg_donator_skin/inteq_builder/mekafl
	name = "ANI-Meka"
	module_type = /obj/item/robot_module/inteq_builder
	preview_icon = 'modular_splurt/icons/mob/robots_32x64.dmi'
	preview_icon_state = "mekafl"
	ckey_whitelist = list("foxrtotlimda")
	cyborg_base_icon = "mekafl"
	cyborg_icon_override = 'modular_splurt/icons/mob/robots_32x64.dmi'
	hat_offset = TALL_HAT_OFFSET
	hasrest = TRUE

/datum/borg_donator_skin/security/swatmeka
	name = "S.W.A.T. Meka"
	module_type = /obj/item/robot_module/security
	preview_icon = 'modular_splurt/icons/mob/robots_32x64.dmi'
	preview_icon_state = "swatmeka"
	ckey_whitelist = list("foxrtotlimda")
	cyborg_base_icon = "swatmeka"
	cyborg_icon_override = 'modular_splurt/icons/mob/robots_32x64.dmi'
	hat_offset = TALL_HAT_OFFSET
	hasrest = TRUE

/datum/borg_donator_skin/medical/epmeka
	name = "Heretic Meka"
	module_type = /obj/item/robot_module/medical
	preview_icon = 'modular_splurt/icons/mob/robots_32x64.dmi'
	preview_icon_state = "epmeka"
	ckey_whitelist = list("foxrtotlimda")
	cyborg_base_icon = "epmeka"
	cyborg_icon_override = 'modular_splurt/icons/mob/robots_32x64.dmi'
	hat_offset = TALL_HAT_OFFSET
	hasrest = TRUE

/datum/borg_donator_skin/engineering/ratvarmeka
	name = "Ratvar Meka"
	module_type = /obj/item/robot_module/engineering
	preview_icon = 'modular_splurt/icons/mob/robots_32x64.dmi'
	preview_icon_state = "ratvrarmeka"
	ckey_whitelist = list("foxrtotlimda")
	cyborg_base_icon = "ratvrarmeka"
	cyborg_icon_override = 'modular_splurt/icons/mob/robots_32x64.dmi'
	hat_offset = TALL_HAT_OFFSET
	hasrest = TRUE

/datum/borg_donator_skin/syndicatejack/ratvarmeka
	name = "Ratvar Meka"
	module_type = /obj/item/robot_module/syndicatejack
	preview_icon = 'modular_splurt/icons/mob/robots_32x64.dmi'
	preview_icon_state = "ratvrarmeka"
	ckey_whitelist = list("foxrtotlimda")
	cyborg_base_icon = "ratvrarmeka"
	cyborg_icon_override = 'modular_splurt/icons/mob/robots_32x64.dmi'
	hat_offset = TALL_HAT_OFFSET
	hasrest = TRUE

/datum/borg_donator_skin/peacemaker/moth_meka
	name = "Moth Meka"
	module_type = /obj/item/robot_module/peacekeeper
	preview_icon = 'modular_splurt/icons/mob/robots_tech_r2_32x64.dmi'
	preview_icon_state = "mekamoth"
	ckey_whitelist = list("techgrid", "mrpelmenik007")
	cyborg_base_icon = "mekamoth"
	cyborg_icon_override = 'modular_splurt/icons/mob/robots_tech_r2_32x64.dmi'
	hat_offset = TALL_HAT_OFFSET
	hasrest = TRUE
	sit_lamp_has_state = TRUE

/datum/borg_donator_skin/medical
	name = "Moth Meka"
	module_type = /obj/item/robot_module/medical
	preview_icon = 'modular_splurt/icons/mob/robots_tech_r2_32x64.dmi'
	preview_icon_state = "mekamoth"
	ckey_whitelist = list("techgrid", "mrpelmenik007")
	cyborg_base_icon = "mekamoth"
	cyborg_icon_override = 'modular_splurt/icons/mob/robots_tech_r2_32x64.dmi'
	hat_offset = TALL_HAT_OFFSET
	hasrest = TRUE
	sit_lamp_has_state = TRUE

/datum/borg_donator_skin/standard/servmeka
	name = "Serv Meka"
	module_type = /obj/item/robot_module/standard
	preview_icon = 'modular_splurt/icons/mob/robots_32x64.dmi'
	preview_icon_state = "sfmekaserv"
	ckey_whitelist = list("foxrtotlimda")
	cyborg_base_icon = "sfmekaserv"
	cyborg_icon_override = 'modular_splurt/icons/mob/robots_32x64.dmi'
	hat_offset = TALL_HAT_OFFSET
	hasrest = TRUE

/datum/borg_donator_skin/butler/servmeka
	name = "Serv Meka"
	module_type = /obj/item/robot_module/butler
	preview_icon = 'modular_splurt/icons/mob/robots_32x64.dmi'
	preview_icon_state = "sfmekaserv"
	ckey_whitelist = list("foxrtotlimda")
	cyborg_base_icon = "sfmekaserv"
	cyborg_icon_override = 'modular_splurt/icons/mob/robots_32x64.dmi'
	hat_offset = TALL_HAT_OFFSET
	hasrest = TRUE

/datum/borg_donator_skin/syndicatejack/flmekagas
	name = "Plasma Meka"
	module_type = /obj/item/robot_module/syndicatejack
	preview_icon = 'modular_splurt/icons/mob/robots_32x64.dmi'
	preview_icon_state = "flmekagas"
	ckey_whitelist = list("foxrtotlimda")
	cyborg_base_icon = "flmekagas"
	cyborg_icon_override = 'modular_splurt/icons/mob/robots_32x64.dmi'
	hat_offset = TALL_HAT_OFFSET
	hasrest = TRUE

/datum/borg_donator_skin/miner/flmekagas
	name = "Plasma Meka"
	module_type = /obj/item/robot_module/miner
	preview_icon = 'modular_splurt/icons/mob/robots_32x64.dmi'
	preview_icon_state = "flmekagas"
	ckey_whitelist = list("foxrtotlimda")
	cyborg_base_icon = "flmekagas"
	cyborg_icon_override = 'modular_splurt/icons/mob/robots_32x64.dmi'
	hat_offset = TALL_HAT_OFFSET
	hasrest = TRUE

/datum/borg_donator_skin/security/flmekagas
	name = "Plasma Meka"
	module_type = /obj/item/robot_module/security
	preview_icon = 'modular_splurt/icons/mob/robots_32x64.dmi'
	preview_icon_state = "flmekagas"
	ckey_whitelist = list("foxrtotlimda")
	cyborg_base_icon = "flmekagas"
	cyborg_icon_override = 'modular_splurt/icons/mob/robots_32x64.dmi'
	hat_offset = TALL_HAT_OFFSET
	hasrest = TRUE

/datum/borg_donator_skin/satin
	name = "satin"
	module_type = /obj/item/robot_module/standard
	ckey_whitelist = list("pe4henika")
	cyborg_base_icon = "satin_gem"
	cyborg_icon_override = 'modular_bluemoon/icons/mob/robot/dullahan_satin.dmi'
	special_light_key = "satin_gem"
	hat_offset = alist(
		HAT_STAND_OFFSET = alist("north" = list(0, 15), "south" = list(0, 15), "east" = list(2, 15), "west" = list(-2, 15)),
		HAT_REST_OFFSET = alist("north" = list(0, 1), "south" = list(0, 1), "east" = list(1, 1), "west" = list(-1, 1)),
		HAT_SIT_OFFSET = alist("north" = list(0, 4), "south" = list(0, 4), "east" = list(-2, 4), "west" = list(2, 4)),
	)
	hasrest = TRUE
	has_snowflake_deadsprite = TRUE
	sit_lamp_has_state = TRUE

/datum/borg_donator_skin/satin/New()
	..()
	preview_icon = cyborg_icon_override
	preview_icon_state = cyborg_base_icon

/datum/borg_donator_skin/satin/apply_to(obj/item/robot_module/module)
	. = ..()
	// От предыдущего корпуса могла остаться поза, которой нет у satin.
	var/mob/living/silicon/robot/owner = module.loc
	if(istype(owner) && !("[cyborg_base_icon]-[owner.resting_state]" in icon_states(cyborg_icon_override)))
		owner.resting_state = initial(owner.resting_state)

// Модули ниндзя наследуют модули Синдиката, но используют другой корпус с тем же именем в меню.
/datum/borg_donator_skin/satin/is_available_for(obj/item/robot_module/module, client/C)
	return module?.type == module_type && ..()

/datum/borg_donator_skin/satin/engineering
	module_type = /obj/item/robot_module/engineering
	cyborg_base_icon = "satin_gem_eng"

/datum/borg_donator_skin/satin/medical
	module_type = /obj/item/robot_module/medical
	cyborg_base_icon = "satin_gem_med"

/datum/borg_donator_skin/satin/security
	module_type = /obj/item/robot_module/security
	cyborg_base_icon = "satin_gem_peace"

/datum/borg_donator_skin/satin/security/peacekeeper
	module_type = /obj/item/robot_module/peacekeeper

/datum/borg_donator_skin/satin/cargo
	module_type = /obj/item/robot_module/cargo
	cyborg_base_icon = "satin_gem_cargo"

/datum/borg_donator_skin/satin/miner
	module_type = /obj/item/robot_module/miner
	cyborg_base_icon = "satin_gem_mine"

/datum/borg_donator_skin/satin/service
	module_type = /obj/item/robot_module/butler
	cyborg_base_icon = "satin_gem_serv"

/datum/borg_donator_skin/satin/clown
	module_type = /obj/item/robot_module/clown
	cyborg_base_icon = "satin_gem_clown"

/datum/borg_donator_skin/satin/syndicate
	module_type = /obj/item/robot_module/syndicate
	cyborg_base_icon = "satin_gem_syndi"

/datum/borg_donator_skin/satin/syndicate/medical
	module_type = /obj/item/robot_module/syndicate_medical

/datum/borg_donator_skin/satin/syndicate/saboteur
	module_type = /obj/item/robot_module/saboteur

/datum/borg_donator_skin/satin/syndicate/jack
	module_type = /obj/item/robot_module/syndicatejack

/datum/borg_donator_skin/satin/ninja
	module_type = /obj/item/robot_module/syndicate/spider
	cyborg_base_icon = "satin_gem_ninja"

/datum/borg_donator_skin/satin/ninja/medical
	module_type = /obj/item/robot_module/syndicate_medical/spider

/datum/borg_donator_skin/satin/ninja/saboteur
	module_type = /obj/item/robot_module/saboteur/spider

/proc/smart_init_borgs_skin()
	. = list()
	for(var/datum/borg_donator_skin/donor_skin_type as anything in subtypesof(/datum/borg_donator_skin))
		var/datum/borg_donator_skin/donor_skin = new donor_skin_type
		if(length(donor_skin.ckey_whitelist) || donor_skin.donator_group != DONATOR_GROUP_NONE)
			. += donor_skin

GLOBAL_LIST_INIT(borg_donator_skins, smart_init_borgs_skin())

