/obj/item/sharpener/forge
	name = "forge whetstone"
	desc = "Мелкозернистый камень для доводки кромки кованого оружия. После работы покрывается металлической пылью."
	increment = 3
	max = FORGE_MAX_WEAPON_FORCE
	prefix = "honed"
	requires_sharpness = TRUE

/obj/structure/forge_grindstone
	name = "pedal grindstone"
	desc = "Старый точильный круг на ржавой станине. Ножной привод, корыто с водой и широкое каменное колесо для доводки кромки."
	icon = 'modular_bluemoon/icons/obj/machines/forge_grindstone.dmi'
	icon_state = "grindstone"
	anchored = TRUE
	density = TRUE
	var/obj/item/melee/forge/stored_weapon
	var/mob/living/operator
	var/datum/weakref/operator_ui_ref
	var/grind_active = FALSE
	var/grind_progress = 0
	var/grind_pass = 1
	var/grind_passes = 5
	var/grind_zone_started_at = 0
	var/grind_angle = 50
	var/upgrade_speed = 0
	var/upgrade_precision = 0
	var/forge_upgrade_count = 0
	var/max_forge_upgrades = 3
	var/grind_accuracy = 0
	var/grind_ticks = 0
	var/grind_hold_until = 0
	var/next_grind_tick = 0
	var/last_ui_update = 0
	var/last_message = "Станок готов. Вставьте кованое оружие и удерживайте клинок на камне."
	var/last_result = 0
	var/finished = FALSE

/obj/structure/forge_grindstone/Initialize(mapload)
	. = ..()
	update_appearance()

/obj/structure/forge_grindstone/Destroy()
	STOP_PROCESSING(SSfastprocess, src)
	if(stored_weapon)
		if(!QDELETED(stored_weapon))
			stored_weapon.forceMove(get_turf(src) || src)
		stored_weapon = null
	operator = null
	operator_ui_ref = null
	return ..()

/obj/structure/forge_grindstone/update_icon_state()
	icon_state = grind_active ? "grindstone_active" : "grindstone"
	return ..()

/obj/structure/forge_grindstone/proc/get_forge_user_skill(mob/user)
	if(!user || QDELETED(user) || !user.mind)
		return 0
	return user.mind.get_skill_level(FORGE_SKILL)

/obj/structure/forge_grindstone/proc/get_grind_zone()
	var/skill = get_forge_user_skill(operator)
	var/half_width = clamp(4 + skill * 0.6 + (upgrade_precision * 1.5), 4, 20)
	var/amplitude = 34 - half_width
	var/center = 50
	var/phase = 0
	var/moving = grind_active && grind_zone_started_at
	if(moving)
		phase = ((world.time - grind_zone_started_at) * 2.2) % 360
		center += sin(phase) * amplitude
	return list(
		"min" = clamp(center - half_width, 0, 100),
		"max" = clamp(center + half_width, 0, 100),
		"center" = center,
		"half_width" = half_width,
		"amplitude" = amplitude,
		"phase" = phase,
		"moving" = moving,
	)

/obj/structure/forge_grindstone/proc/reset_grind()
	grind_active = FALSE
	grind_progress = 0
	grind_pass = 1
	grind_angle = 50
	grind_accuracy = 0
	grind_ticks = 0
	grind_hold_until = 0
	grind_zone_started_at = 0
	next_grind_tick = 0
	last_result = 0
	finished = FALSE
	STOP_PROCESSING(SSfastprocess, src)
	update_appearance()

/obj/structure/forge_grindstone/proc/can_accept_weapon(obj/item/melee/forge/weapon, mob/user)
	if(!weapon)
		return FALSE
	if(weapon.force >= FORGE_MAX_WEAPON_FORCE)
		to_chat(user, span_warning("Кромка [weapon] уже не выдержит дальнейшей заточки."))
		return FALSE
	if(!weapon.get_sharpness())
		to_chat(user, span_warning("На этом оружии ещё нет сформированной кромки."))
		return FALSE
	if(weapon.edge_sharpened)
		to_chat(user, span_warning("Кромка [weapon] уже доведена на камне."))
		return FALSE
	return TRUE

/obj/structure/forge_grindstone/examine(mob/user)
	. = ..()
	if(forge_upgrade_count)
		. += span_notice("Кузнечные модули: <b>[forge_upgrade_count]/[max_forge_upgrades]</b>. Привод: <b>[upgrade_speed]</b> · Стабилизатор: <b>[upgrade_precision]</b>.")
	else
		. += span_notice("Можно установить до <b>[max_forge_upgrades]</b> модулей привода или стабилизатора.")

/obj/structure/forge_grindstone/proc/install_grindstone_upgrade(obj/item/forge_upgrade/module, mob/user)
	if(grind_active)
		to_chat(user, span_warning("Нельзя устанавливать модуль во время заточки."))
		return TRUE
	if(forge_upgrade_count >= max_forge_upgrades)
		to_chat(user, span_warning("На станке уже установлен максимум кузнечных модулей."))
		return TRUE
	switch(module.upgrade_stat)
		if("speed")
			upgrade_speed++
		if("precision")
			upgrade_precision++
		if("capacity")
			to_chat(user, span_warning("Модуль резервуара не подходит к точильному станку."))
			return TRUE
		if("heating")
			to_chat(user, span_warning("Стабилизатор нагрева не подходит к точильному станку."))
			return TRUE
		else
			return FALSE
	var/module_name = module.name
	forge_upgrade_count++
	qdel(module)
	to_chat(user, span_notice("Вы устанавливаете [module_name] на [src]. Модулей: [forge_upgrade_count]/[max_forge_upgrades]."))
	playsound(src, 'sound/items/deconstruct.ogg', 30, TRUE)
	return TRUE

/obj/structure/forge_grindstone/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/forge_upgrade))
		return install_grindstone_upgrade(I, user)
	if(istype(I, /obj/item/melee/forge))
		var/obj/item/melee/forge/weapon = I
		if(stored_weapon)
			to_chat(user, span_warning("Сначала заберите [stored_weapon] со станка."))
			ui_interact(user)
			return TRUE
		if(!can_accept_weapon(weapon, user))
			return TRUE
		if(!user.transferItemToLoc(weapon, src))
			return TRUE
		stored_weapon = weapon
		operator = user
		reset_grind()
		last_message = "Клинок закреплён. Двигайте мышью угол и удерживайте ЛКМ на камне."
		if(!ui_interact(user))
			if(stored_weapon == weapon && operator == user)
				stored_weapon = null
				operator = null
				operator_ui_ref = null
				reset_grind()
				if(!user.put_in_hands(weapon))
					weapon.forceMove(get_turf(src) || src)
				to_chat(user, span_warning("Не удалось открыть окно станка. Клинок возвращён."))
		return TRUE
	return ..()

/obj/structure/forge_grindstone/attack_hand(mob/user)
	ui_interact(user)
	return TRUE

/obj/structure/forge_grindstone/AltClick(mob/user)
	if(!Adjacent(user))
		return ..()
	if(operator && !QDELETED(operator) && operator != user)
		to_chat(user, span_warning("Станком управляет другой кузнец."))
		return TRUE
	eject_weapon(user)
	return TRUE

/obj/structure/forge_grindstone/proc/eject_weapon(mob/user)
	if(!stored_weapon)
		return
	grind_active = FALSE
	var/obj/item/melee/forge/weapon = stored_weapon
	stored_weapon = null
	operator = null
	operator_ui_ref = null
	reset_grind()
	if(weapon && !QDELETED(weapon))
		if(user)
			if(!user.put_in_hands(weapon))
				weapon.forceMove(get_turf(src))
		else
			weapon.forceMove(get_turf(src))
	last_message = "Клинок снят со станка."
	SStgui.update_uis(src)

/obj/structure/forge_grindstone/proc/start_grind(mob/user)
	if(!stored_weapon || QDELETED(stored_weapon) || grind_active)
		return
	if(stored_weapon.edge_sharpened)
		last_message = "Кромка уже доведена. Заберите клинок."
		SStgui.update_uis(src)
		return
	if(operator && !QDELETED(operator) && operator != user)
		to_chat(user, span_warning("Станком управляет другой кузнец."))
		return
	grind_active = TRUE
	grind_zone_started_at = world.time
	grind_hold_until = world.time + 6
	next_grind_tick = world.time
	last_message = "Клинок прижат к камню. Ведите угол за движущейся зелёной зоной."
	START_PROCESSING(SSfastprocess, src)
	update_appearance()
	playsound(src, FORGE_SFX_GRIND, 34, TRUE, 2, SOUND_FALLOFF_EXPONENT, rand(0.9, 1.08))
	SStgui.update_uis(src)

/obj/structure/forge_grindstone/proc/stop_grind()
	if(!grind_active)
		return
	grind_active = FALSE
	last_message = "Клинок отведён от камня."
	STOP_PROCESSING(SSfastprocess, src)
	update_appearance()
	SStgui.update_uis(src)

/obj/structure/forge_grindstone/proc/grind_tick(angle)
	if(!grind_active || !stored_weapon || QDELETED(stored_weapon))
		return
	if(world.time > grind_hold_until + 3)
		stop_grind()
		return
	if(world.time < next_grind_tick)
		return
	next_grind_tick = world.time + 2
	grind_hold_until = world.time + 4
	grind_angle = clamp(angle, 0, 100)
	var/list/zone = get_grind_zone()
	var/center = zone["center"]
	var/half = zone["half_width"]
	var/difference = abs(grind_angle - center)
	grind_ticks++
	var/progress_mult = 1 + (upgrade_speed * 0.1)
	if(difference <= half * 0.35)
		grind_accuracy += 1
		grind_progress += 2.2 * progress_mult
		if(grind_ticks % 2 == 0)
			playsound(src, 'sound/effects/sparks2.ogg', 18, TRUE)
			do_sparks(1, FALSE, src)
	else if(difference <= half)
		grind_accuracy += 0.55
		grind_progress += 1.1 * progress_mult
		if(grind_ticks % 3 == 0)
			playsound(src, 'sound/effects/sparks1.ogg', 14, TRUE)
	else if(difference <= half * 2.5)
		grind_accuracy -= 0.1
		grind_progress += 0.15 * progress_mult
	else
		grind_accuracy -= 0.7
		grind_progress -= 1.2
	grind_progress = clamp(grind_progress, 0, 100)
	if(grind_progress >= 100)
		finish_grind()
		return
	var/pass_threshold = 100 / grind_passes
	if(grind_pass < grind_passes && grind_progress >= grind_pass * pass_threshold)
		grind_pass++
		last_message = "Перейдите к следующему участку кромки."
		playsound(src, 'sound/machines/chime.ogg', 22, TRUE)

/obj/structure/forge_grindstone/proc/finish_grind()
	if(!stored_weapon || QDELETED(stored_weapon))
		return
	var/obj/item/melee/forge/weapon = stored_weapon
	var/accuracy = grind_ticks ? clamp(grind_accuracy / grind_ticks, -0.2, 1) : 0
	var/gain = round((2 + max(0, weapon.quality)) * (0.5 + max(0, accuracy)))
	if(accuracy < 0.25)
		gain = 1
		last_message = "Кромка получилась неровной, но стала острее."
	else if(accuracy > 0.75)
		last_message = "Кромка доведена до зеркального блеска."
	else
		last_message = "Кромка аккуратно доведена на камне."
	var/max_force = FORGE_MAX_WEAPON_FORCE
	var/old_force = weapon.force
	var/force_gain = min(gain, max(0, max_force - weapon.force))
	weapon.force += force_gain
	weapon.throwforce += min(1, max(0, FORGE_MAX_THROW_FORCE - weapon.throwforce))
	var/datum/component/two_handed/grip = weapon.GetComponent(/datum/component/two_handed)
	if(grip && grip.force_wielded)
		grip.force_unwielded += force_gain
		grip.force_wielded += min(gain, max(0, max_force - grip.force_wielded))
		if(grip.sharpened_increase && grip.force_wielded <= max_force)
			grip.sharpened_increase = min(grip.sharpened_increase, max(0, max_force - grip.force_wielded))
	weapon.sharpness = SHARP_EDGED
	weapon.edge_sharpened = TRUE
	if(!findtext(weapon.name, "sharpened"))
		weapon.name = "sharpened [weapon.name]"
	if(!findtext(weapon.desc, "педальном точильном"))
		weapon.desc = "Кромка доведена на педальном точильном станке. [weapon.desc]"
	last_result = weapon.force - old_force
	finished = TRUE
	grind_active = FALSE
	STOP_PROCESSING(SSfastprocess, src)
	playsound(src, FORGE_SFX_ANVIL_RING, 45, TRUE, 2, SOUND_FALLOFF_EXPONENT, rand(0.92, 1.08))
	do_sparks(3, FALSE, src)
	update_appearance()
	SStgui.update_uis(src)

/obj/structure/forge_grindstone/process(seconds_per_tick)
	if(grind_active && world.time > grind_hold_until + 3)
		stop_grind()
	if(world.time >= last_ui_update + 10)
		last_ui_update = world.time
		SStgui.update_uis(src)

/obj/structure/forge_grindstone/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ForgeGrindstone", "Точильный станок")
		if(!ui.open())
			return FALSE
	if(operator && operator == user)
		operator_ui_ref = WEAKREF(ui)
	return TRUE

/obj/structure/forge_grindstone/ui_close(mob/user, datum/tgui/ui)
	var/datum/tgui/operator_ui = operator_ui_ref?.resolve()
	var/closed_operator_ui = operator_ui && operator_ui == ui
	if(closed_operator_ui)
		operator_ui_ref = null
	if(operator && !QDELETED(operator) && operator != user)
		if(!closed_operator_ui)
			return
		INVOKE_ASYNC(src, PROC_REF(eject_weapon), null)
		return
	var/mob/nearby_user = (user && !QDELETED(user) && in_range(src, user)) ? user : null
	INVOKE_ASYNC(src, PROC_REF(eject_weapon), nearby_user)

/obj/structure/forge_grindstone/ui_data(mob/user)
	. = list()
	.["active"] = grind_active
	.["progress"] = round(grind_progress, 0.1)
	.["pass"] = grind_pass
	.["passes"] = grind_passes
	var/list/zone = get_grind_zone()
	.["target_min"] = round(zone["min"], 0.1)
	.["target_max"] = round(zone["max"], 0.1)
	.["zone"] = list(
		"center" = 50,
		"amplitude" = zone["amplitude"],
		"half_width" = zone["half_width"],
		"phase" = zone["phase"],
		"speed" = 22,
		"moving" = zone["moving"],
		"run" = grind_zone_started_at,
	)
	.["skill"] = get_forge_user_skill(user)
	.["message"] = last_message
	.["finished"] = finished
	.["last_result"] = last_result
	.["accuracy"] = grind_ticks ? clamp(round((grind_accuracy / grind_ticks) * 100), 0, 100) : 0
	.["can_operate"] = !operator || QDELETED(operator) || operator == user
	.["weapon"] = null
	if(stored_weapon && !QDELETED(stored_weapon))
		.["weapon"] = list(
			"name" = stored_weapon.name,
			"force" = stored_weapon.force,
			"max_force" = FORGE_MAX_WEAPON_FORCE,
			"quality" = forge_quality_name(stored_weapon.quality),
			"quality_color" = forge_quality_color(stored_weapon.quality),
			"sharpened" = stored_weapon.edge_sharpened,
		)

/obj/structure/forge_grindstone/ui_act(action, params)
	. = ..()
	if(.)
		return
	var/mob/user = usr
	if(!user)
		return TRUE
	if(operator && !QDELETED(operator) && operator != user && (action in list("start", "grind", "stop", "eject")))
		to_chat(user, span_warning("Станком управляет другой кузнец."))
		return TRUE
	switch(action)
		if("start")
			start_grind(user)
		if("grind")
			var/angle_value = params["angle"]
			if(!isnum(angle_value))
				angle_value = text2num(angle_value)
			if(isnum(angle_value))
				grind_tick(angle_value)
			// Клиент сам двигает зону между снимками; частые ответы на каждый тик не нужны.
			// Завершение и остановка отправляют обновление явно.
			return FALSE
		if("stop")
			stop_grind()
		if("eject")
			eject_weapon(user)
			return TRUE
		if("close")
			if(operator && !QDELETED(operator) && operator != user)
				SStgui.close_user_uis(user, src)
				return TRUE
			eject_weapon(user)
			SStgui.close_user_uis(user, src)
			return TRUE
	SStgui.update_uis(src)
	return TRUE

/obj/item/forge_grindstone_kit
	name = "pedal grindstone assembly kit"
	desc = "Разобранный педальный точильный станок. Используйте в руке или на свободной клетке рядом, чтобы установить его."
	icon = 'modular_bluemoon/icons/obj/machines/forge_grindstone.dmi'
	icon_state = "grindstone"
	w_class = WEIGHT_CLASS_BULKY

/obj/item/forge_grindstone_kit/proc/try_deploy(mob/living/user, turf/target)
	if(!target || !user)
		return FALSE
	if(target.is_blocked_turf(exclude_mobs = TRUE, source_atom = src))
		to_chat(user, span_warning("Здесь не хватает места для установки [src]."))
		return FALSE
	var/obj/structure/forge_grindstone/grindstone = new(target)
	if(!grindstone)
		to_chat(user, span_warning("Не удалось установить [src]."))
		return FALSE
	user.visible_message(span_notice("[user] устанавливает [src]."), span_notice("Вы устанавливаете [src] на место."))
	playsound(target, 'sound/items/deconstruct.ogg', 30, TRUE)
	qdel(src)
	return TRUE

/obj/item/forge_grindstone_kit/attack_self(mob/user)
	. = ..()
	if(.)
		return
	try_deploy(user, get_step(user, user.dir) || get_turf(user))
	return TRUE

/obj/item/forge_grindstone_kit/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	if(!proximity_flag || !isturf(target))
		return
	try_deploy(user, target)
