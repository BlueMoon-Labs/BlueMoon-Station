// Оставляем зазор между кнопками 32×32 даже на неполной странице из семи элементов.
#define BORG_DISGUISE_MENU_RADIUS 52

/obj/item/borg_shapeshifter
	name = "cyborg chameleon projector"
	icon = 'icons/obj/device.dmi'
	icon_state = "shield0"
	flags_1 = CONDUCT_1
	item_flags = NOBLUDGEON
	item_state = "electronic"
	lefthand_file = 'icons/mob/inhands/misc/devices_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/devices_righthand.dmi'
	w_class = WEIGHT_CLASS_SMALL
	var/friendlyName
	var/savedName
	var/savedBubbleIcon
	var/savedPixelOffset
	var/savedModuleName
	var/obj/item/robot_module/savedModule
	// При отмене запуска убираем только собственные фильтры.
	var/list/startup_filters = list()
	var/mob/living/silicon/robot/startup_user
	var/active = FALSE
	var/activationCost = 150
	var/activationUpkeep = 5
	var/mob/listeningTo
	var/list/signalCache = list(
			COMSIG_PARENT_ATTACKBY,
			COMSIG_ATOM_ATTACK_HAND,
			COMSIG_MOVABLE_IMPACT_ZONE,
			COMSIG_ATOM_BULLET_ACT,
			COMSIG_ATOM_EX_ACT,
			COMSIG_ATOM_FIRE_ACT,
			COMSIG_ATOM_EMP_ACT,
			)
	var/mob/living/silicon/robot/user
	var/animation_playing = FALSE
	var/list/saved_profile
	var/saved_resting_state

/obj/item/borg_shapeshifter/Initialize(mapload)
	. = ..()
	friendlyName = pick(GLOB.ai_names)

/obj/item/borg_shapeshifter/Destroy()
	clear_startup_filters()
	deactivate(user, TRUE)
	return ..()

/obj/item/borg_shapeshifter/proc/clear_startup_filters()
	if(!QDELETED(startup_user) && length(startup_filters))
		startup_user.remove_filter(startup_filters)
	startup_filters.Cut()
	startup_user = null

/obj/item/borg_shapeshifter/proc/start_startup_filters(mob/living/silicon/robot/user)
	startup_user = user
	for(var/i in 1 to 7)
		var/wave_x
		var/wave_y
		var/rsq
		do
			wave_x = 60*rand() - 30
			wave_y = 60*rand() - 30
			rsq = wave_x*wave_x + wave_y*wave_y
		while(rsq<100 || rsq>900)
		var/filter_name = "borg_shapeshifter_wave_[i]"
		user.add_filter(filter_name, 1, list("type" = "wave", "x" = wave_x, "y" = wave_y, "size" = rand()*2.5+0.5, "offset" = rand()))
		startup_filters += filter_name
	// animate() принимает только фильтр, уже лежащий в filters, а add_filter() пересобирает весь список
	for(var/filter_name in startup_filters)
		var/own_filter = user.get_filter(filter_name)
		animate(own_filter, offset=own_filter:offset, time=0, loop=3, flags=ANIMATION_PARALLEL)
		animate(offset=own_filter:offset-1, time=rand()*20+10)

/obj/item/borg_shapeshifter/dropped(mob/user)
	. = ..()
	disrupt(user)

/obj/item/borg_shapeshifter/equipped(mob/user)
	. = ..()
	disrupt(user)

/obj/item/borg_shapeshifter/proc/check_menu(mob/living/silicon/robot/user, obj/item/robot_module/expected_module)
	if(QDELETED(src) || QDELETED(user) || QDELETED(expected_module) || loc != user || user.module != expected_module)
		return FALSE
	return user.client && !user.incapacitated() && isturf(user.loc) && !active && !animation_playing

/obj/item/borg_shapeshifter/attack_self(mob/living/silicon/robot/user)
	if(active && user == src.user)
		toggle(user)
		return
	if(user && user.cell && user.cell.charge > activationCost)
		if(isturf(user.loc))
			toggle(user)
		else
			to_chat(user, span_warning("Внутри контейнера нельзя включить [src]!"))
	else
		to_chat(user, span_warning("Для включения [src] требуется не менее [activationCost] единиц заряда!"))

/obj/item/borg_shapeshifter/proc/disguise_profiles(category)
	switch(category)
		if("Standard")
			return borg_standard_skin_profiles()
		if("Medical")
			return borg_medical_skin_profiles()
		if("Engineer")
			return borg_engineering_skin_profiles()
		if("Security")
			return borg_security_skin_profiles()
		if("Service")
			return borg_service_skin_profiles()
		if("Miner")
			return borg_mining_skin_profiles()
		if("Peacekeeper")
			return borg_peacekeeper_skin_profiles()
		if("Clown")
			// Эти два облика также доступны в категории клоунов только у проектора.
			var/static/list/clowns
			if(!clowns)
				var/list/clown_profiles = borg_clown_skin_profiles()
				clowns = clown_profiles.Copy()
				clowns["Dullahan"] = borg_standard_skin_profiles()["Dullahan"]
				clowns["Dragon"] = borg_service_skin_profiles()["(Jester) Dragon"]
			return clowns
		if("Syndicate")
			return borg_syndicate_skin_profiles()
		if("Cargo")
			return borg_cargo_skin_profiles()

/obj/item/borg_shapeshifter/proc/disguise_previews(category, list/profiles)
	var/static/list/cached_previews = list()
	if(cached_previews[category])
		return cached_previews[category]
	var/list/previews = list()
	for(var/skin_name in profiles)
		var/list/profile = profiles[skin_name]
		var/icon_file = profile["cyborg_icon_override"] || 'icons/mob/robots.dmi'
		var/base_state = profile["cyborg_base_icon"]
		if(!icon_exists(icon_file, base_state))
			continue
		var/list/size = context_menu_icon_size(icon_file)
		if(max(size[1], size[2]) <= world.icon_size)
			previews[skin_name] = image(icon = icon_file, icon_state = base_state)
			continue
		// У широких шасси много прозрачного места. Вписываем в кнопку только видимую часть кадра.
		var/list/bounds = context_menu_icon_bounds(icon_file, base_state, SOUTH)
		var/icon/frame = icon(icon_file, base_state, SOUTH, 1)
		frame.Crop(bounds[1], bounds[2], bounds[3], bounds[4])
		var/scale = world.icon_size / max(frame.Width(), frame.Height())
		if(scale < 1)
			frame.Scale(max(1, round(frame.Width() * scale)), max(1, round(frame.Height() * scale)))
		var/image/preview = image(icon = frame)
		preview.pixel_x = round((world.icon_size - frame.Width()) / 2)
		preview.pixel_y = round((world.icon_size - frame.Height()) / 2)
		previews[skin_name] = preview
	cached_previews[category] = sort_list(previews)
	return cached_previews[category]

/obj/item/borg_shapeshifter/proc/toggle(mob/living/silicon/robot/user)
	if(QDELETED(user) || loc != user || QDELETED(user.module))
		return
	if(active)
		playsound(src, 'sound/effects/pop.ogg', 100, TRUE, -6)
		to_chat(user, span_notice("Вы отключаете [src]."))
		deactivate(user)
		return
	if(animation_playing)
		to_chat(user, span_notice("[src] перезаряжается."))
		return
	var/static/list/module_icons = sort_list(list(
		"Standard" = image(icon = 'icons/mob/robots.dmi', icon_state = "robot"),
		"Medical" = image(icon = 'icons/mob/robots.dmi', icon_state = "medical"),
		"Engineer" = image(icon = 'icons/mob/robots.dmi', icon_state = "engineer"),
		"Security" = image(icon = 'icons/mob/robots.dmi', icon_state = "sec"),
		"Service" = image(icon = 'icons/mob/robots.dmi', icon_state = "service_f"),
		"Miner" = image(icon = 'icons/mob/robots.dmi', icon_state = "miner"),
		"Peacekeeper" = image(icon = 'icons/mob/robots.dmi', icon_state = "peace"),
		"Clown" = image(icon = 'icons/mob/robots.dmi', icon_state = "clown"),
		"Syndicate" = image(icon = 'icons/mob/robots.dmi', icon_state = "synd_sec"),
		"Cargo" = image(icon = 'modular_splurt/icons/mob/robots_cargo.dmi', icon_state = "cargoborg")
	))
	var/obj/item/robot_module/expected_module = user.module
	var/datum/callback/menu_check = CALLBACK(src, PROC_REF(check_menu), user, expected_module)
	var/category = show_radial_menu(user, user, module_icons, custom_check = menu_check, radius = BORG_DISGUISE_MENU_RADIUS, require_near = TRUE, tooltips = TRUE)
	if(!category || QDELETED(src))
		return FALSE
	var/list/profiles = disguise_profiles(category)
	var/list/previews = disguise_previews(category, profiles)
	var/choice = show_radial_menu(user, user, previews, custom_check = menu_check, radius = BORG_DISGUISE_MENU_RADIUS, require_near = TRUE, tooltips = TRUE)
	if(!choice || !previews[choice] || QDELETED(src))
		return FALSE

	animation_playing = TRUE
	to_chat(user, span_notice("Вы включаете [src]."))
	playsound(src, 'sound/effects/seedling_chargeup.ogg', 100, TRUE, -6)
	start_startup_filters(user)
	var/completed = do_after(user, 5 SECONDS, user)
	if(QDELETED(src))
		return
	clear_startup_filters()
	animation_playing = FALSE
	if(completed && check_menu(user, expected_module) && user.cell?.use(activationCost))
		playsound(src, 'sound/effects/bamf.ogg', 100, TRUE, -6)
		activate(user, category, profiles[choice])
		to_chat(user, span_notice("Теперь вы выглядите как киборг Nanotrasen по имени «[friendlyName]»."))
	else if(!QDELETED(user))
		to_chat(user, span_warning("Поле маскировки рассеялось."))
		do_sparks(3, FALSE, user)

/obj/item/borg_shapeshifter/process()
	if(!active)
		return PROCESS_KILL
	if(QDELETED(user) || !user.module || user.module != savedModule)
		deactivate(user, TRUE)
		return PROCESS_KILL
	if(!user.cell || !user.cell.use(activationUpkeep))
		disrupt(user)
		return PROCESS_KILL

/obj/item/borg_shapeshifter/proc/activate(mob/living/silicon/robot/user, category, list/profile)
	START_PROCESSING(SSobj, src)
	src.user = user
	savedName = user.name
	savedBubbleIcon = user.bubble_icon
	savedPixelOffset = user.module.cyborg_pixel_offset
	savedModuleName = user.module.name
	savedModule = user.module
	saved_resting_state = user.resting_state
	saved_profile = list(
		"cyborg_base_icon" = savedModule.cyborg_base_icon,
		"cyborg_icon_override" = savedModule.cyborg_icon_override,
		"special_light_key" = savedModule.special_light_key,
		"has_snowflake_deadsprite" = savedModule.has_snowflake_deadsprite,
		"hasrest" = savedModule.hasrest,
		"dogborg" = savedModule.dogborg,
		"drakerest" = savedModule.drakerest,
	)
	user.name = friendlyName
	user.module.name = category
	// Копируем только внешность. Параметры инструментов и HUD принадлежат настоящему модулю.
	var/icon_file = profile["cyborg_icon_override"] || 'icons/mob/robots.dmi'
	var/base_state = profile["cyborg_base_icon"]
	user.module.cyborg_base_icon = base_state
	user.module.cyborg_icon_override = icon_file
	user.module.special_light_key = profile["special_light_key"]
	user.module.has_snowflake_deadsprite = icon_exists(icon_file, "[base_state]-wreck")
	user.module.dogborg = !!profile["dogborg"]
	user.module.drakerest = !!profile["drakerest"]
	user.module.hasrest = icon_exists(icon_file, "[base_state]-rest")
	var/list/size = context_menu_icon_size(icon_file)
	user.module.cyborg_pixel_offset = round((world.icon_size - size[1]) / 2)
	if(!icon_exists(icon_file, "[base_state]-[user.resting_state]"))
		user.resting_state = initial(user.resting_state)
	user.bubble_icon = "robot"
	active = TRUE
	user.update_icons()

	if(listeningTo == user)
		return
	if(listeningTo)
		UnregisterSignal(listeningTo, signalCache)
	RegisterSignal(user, signalCache, PROC_REF(disrupt))
	listeningTo = user

/obj/item/borg_shapeshifter/proc/deactivate(mob/living/silicon/robot/target, silent = FALSE)
	STOP_PROCESSING(SSobj, src)
	if(listeningTo && !QDELETED(listeningTo))
		UnregisterSignal(listeningTo, signalCache)
	listeningTo = null
	var/was_active = active
	active = FALSE
	// За время маскировки модуль могли заменить.
	if(was_active && !QDELETED(target))
		if(!silent)
			do_sparks(5, FALSE, target)
		if(target.name == friendlyName)
			target.name = savedName
		if(target.module == savedModule && !QDELETED(savedModule))
			savedModule.name = savedModuleName
			savedModule.apply_borg_skin_profile(saved_profile)
			savedModule.cyborg_pixel_offset = savedPixelOffset
			target.resting_state = saved_resting_state
		if(target.bubble_icon == "robot")
			target.bubble_icon = savedBubbleIcon
		target.update_icons()
	src.user = null
	savedModule = null
	saved_profile = null

/obj/item/borg_shapeshifter/proc/disrupt(mob/living/silicon/robot/target)
	SIGNAL_HANDLER
	if(active)
		if(!QDELETED(target))
			to_chat(target, span_danger("Ваша маскировка отключилась."))
		deactivate(src.user)

/obj/item/borg_shapeshifter/stable
	signalCache = list()
	activationCost = 0
	activationUpkeep = 0

/obj/item/borg_shapeshifter/stable/activate(mob/living/silicon/robot/user, category, list/profile)
	friendlyName = user.name
	. = ..()

#undef BORG_DISGUISE_MENU_RADIUS
