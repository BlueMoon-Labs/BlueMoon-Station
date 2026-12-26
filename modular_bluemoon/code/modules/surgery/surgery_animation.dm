// Анимация привязана к пациенту и видна всем, кто его видит во время шага.
/datum/surgery_animation
	var/obj/effect/overlay/vis/instrument
	var/obj/effect/overlay/vis/cut

/datum/surgery_animation/New(mob/user, datum/surgery/operation, datum/surgery_step/step, obj/item/tool, duration)
	..()
	var/mob/living/carbon/patient = operation.target
	if(!user.client || !istype(patient) || QDELETED(patient) || duration <= 0)
		return
	var/obj/item/bodypart/part = operation.operated_bodypart
	if(part && (QDELETED(part) || part.owner != patient || (part.body_part & patient.hidden_injury_parts())))
		return
	RegisterSignal(user, list(COMSIG_MOB_CLIENT_LOGOUT, COMSIG_PARENT_QDELETING), PROC_REF(stop_motion))
	if(patient != user)
		RegisterSignal(patient, COMSIG_PARENT_QDELETING, PROC_REF(stop_motion))
	RegisterSignal(operation, COMSIG_PARENT_QDELETING, PROC_REF(stop_motion))
	var/site = "[operation.surgery_silhouette()]_[operation.surgery_site()]"
	var/access = operation.access_animation(step.incision_stage)
	if(access)
		var/list/tint = operation.uses_service_panel() ? null : wound_color_matrix(patient.get_wound_color())
		cut = play_animation(patient, operation.access_sprite_file(), "[site]_[access]", -LOWER_MEDICINE_LAYER, tint)
	var/action = instrument_action(step, tool)
	var/sprite_file = 'modular_bluemoon/icons/mob/human/surgery_tools.dmi'
	if(action in list(TOOL_SCREWDRIVER, TOOL_WRENCH, TOOL_CROWBAR, TOOL_WIRECUTTER, TOOL_MULTITOOL, TOOL_WELDER, "cable", "plate", "nanogel", "hatch"))
		sprite_file = 'modular_bluemoon/icons/mob/human/service_tools.dmi'
	var/tool_state = "[site]_[action]"
	var/tool_icon = assemble_tool_icon(sprite_file, site, action)
	if(tool_icon)
		instrument = play_animation(patient, tool_icon, tool_state, ABOVE_MOB_LAYER)

// 64 анимации по 8 кадров в 4 направлениях — 8 МиБ в распакованном виде.
#define SURGERY_TOOL_CACHE_LIMIT 64

// Один вариант движения используется в нескольких зонах и ракурсах. Собираем только
// нужный инструмент, чтобы клиенту не приходилось загружать все комбинации сразу.
/datum/surgery_animation/proc/assemble_tool_icon(sprite_file, site, action)
	// Для каждого из четырёх направлений: номер позы и сдвиги X/Y в пикселях.
	// Порядок соответствует DMI: юг, север, восток, запад. Весь цикл сдвигается целиком.
	var/static/list/positions = list(
		"human_head" = list(list(1, 2, 4), list(1, 2, 4), list(1, 2, 4), list(2, 0, 4)),
		"human_chest" = list(list(3, 2, 1), list(3, 2, 1), list(4, 1, 1), list(5, 1, 1)),
		"human_r_arm" = list(list(5, -4, 1), list(6, -2, 1), list(5, 0, 0), list(4, 2, 0)),
		"human_l_arm" = list(list(6, -2, 1), list(5, -4, 1), list(5, 0, 0), list(4, 2, 0)),
		"human_r_leg" = list(list(5, 0, -10), list(4, 2, -10), list(5, 2, -10), list(4, 0, -10)),
		"human_l_leg" = list(list(4, 2, -10), list(5, 0, -10), list(5, 2, -10), list(4, 0, -10)),
		"human_eyes" = list(list(7, 2, 3), list(7, 2, 3), list(8, 1, 3), list(7, 1, 3)),
		"human_mouth" = list(list(7, 2, 1), list(7, 2, 1), list(8, 1, 1), list(7, 1, 1)),
		"human_groin" = list(list(9, 2, -5), list(9, 2, -5), list(10, 1, -5), list(9, 1, -5)),
		"teshari_head" = list(list(7, 2, 0), list(7, 2, 0), list(8, 0, 0), list(7, 2, 0)),
		"teshari_chest" = list(list(5, 2, -3), list(5, 2, -3), list(5, 1, -6), list(4, 1, -6)),
		"teshari_r_arm" = list(list(5, -1, -2), list(6, -4, -2), list(4, 0, -3), list(5, 2, -3)),
		"teshari_l_arm" = list(list(6, -4, -2), list(5, -1, -2), list(4, 0, -3), list(5, 2, -3)),
		"teshari_r_leg" = list(list(11, 0, -11), list(12, 2, -11), list(11, 1, -12), list(12, 1, -12)),
		"teshari_l_leg" = list(list(12, 2, -11), list(11, 0, -11), list(11, 1, -12), list(12, 1, -12)),
		"teshari_eyes" = list(list(13, 2, 6), list(13, 2, 6), list(14, 2, 6), list(13, 0, 6)),
		"teshari_mouth" = list(list(15, 2, 4), list(15, 2, 4), list(16, 2, 4), list(15, 0, 4)),
		"teshari_groin" = list(list(9, 2, -8), list(9, 2, -8), list(9, 1, -8), list(10, 1, -8)),
		"vox_head" = list(list(1, 2, 4), list(1, 2, 4), list(2, 2, 4), list(1, 0, 4)),
		"vox_chest" = list(list(5, 2, -1), list(5, 2, 0), list(4, 1, 0), list(5, 1, 0)),
		"vox_r_arm" = list(list(5, -3, 1), list(6, -3, 1), list(5, 0, 0), list(4, 2, 0)),
		"vox_l_arm" = list(list(6, -3, 1), list(5, -3, 1), list(5, 0, 0), list(4, 2, 0)),
		"vox_r_leg" = list(list(5, -1, -11), list(4, 2, -10), list(4, 2, -10), list(5, 0, -10)),
		"vox_l_leg" = list(list(4, 2, -10), list(5, -1, -11), list(4, 2, -10), list(5, 0, -10)),
		"vox_eyes" = list(list(7, 2, 3), list(7, 2, 3), list(17, -3, 3), list(7, -2, 3)),
		"vox_mouth" = list(list(7, 2, 1), list(7, 2, 1), list(17, -3, 1), list(7, -2, 1)),
		"vox_groin" = list(list(9, 2, -5), list(9, 2, -5), list(10, 1, -5), list(9, 1, -5)),
		"monkey_head" = list(list(1, 2, 4), list(1, 2, 4), list(1, 2, 4), list(2, 0, 4)),
		"monkey_chest" = list(list(5, 2, 2), list(5, 2, 2), list(4, 1, 2), list(5, 1, 2)),
		"monkey_r_arm" = list(list(5, -3, 2), list(6, -3, 2), list(5, 0, 2), list(4, 2, 2)),
		"monkey_l_arm" = list(list(6, -3, 2), list(5, -3, 2), list(5, 0, 2), list(4, 2, 2)),
		"monkey_r_leg" = list(list(11, -1, -4), list(12, 2, -4), list(11, 2, -4), list(12, 0, -4)),
		"monkey_l_leg" = list(list(12, 2, -4), list(11, -1, -4), list(11, 2, -4), list(12, 0, -4)),
		"monkey_eyes" = list(list(7, 2, 3), list(7, 2, 3), list(8, 1, 3), list(7, 1, 3)),
		"monkey_mouth" = list(list(7, 2, 1), list(7, 2, 1), list(8, 1, 1), list(7, 1, 1)),
		"monkey_groin" = list(list(9, 2, -1), list(9, 2, -1), list(10, 1, -1), list(9, 1, -1)),
	)
	var/static/list/facings = list(SOUTH, NORTH, EAST, WEST)
	var/static/list/cache = list()
	var/tool_state = "[site]_[action]"
	var/cached_icon = cache[tool_state]
	if(cached_icon)
		return cached_icon
	var/list/poses = positions[site]
	if(!poses)
		return null
	// Номер позы задаёт суффикс состояния в DMI. Совпадающие движения используют
	// одно состояние, поэтому у разных групп инструментов своя нумерация.
	var/static/list/standard = list(1, 2, 3, 4, 3, 5, 1, 2, 3, 4, 3, 4, 3, 4, 3, 4, 6)
	var/static/list/scalpel = list(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 9, 10, 9, 10, 13)
	var/static/list/bloodfilter = list(1, 2, 3, 4, 3, 5, 1, 2, 3, 4, 3, 4, 6, 7, 3, 4, 8)
	var/static/list/screwdriver = list(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 9, 10, 9, 10, 9, 10, 11)
	var/static/list/crowbar = list(1, 2, 3, 4, 3, 5, 1, 2, 3, 4, 3, 4, 6, 7, 6, 7, 8)
	var/list/variants = standard
	switch(action)
		if(TOOL_SCALPEL, TOOL_SAW, TOOL_CAUTERY, "dressing", TOOL_WELDER)
			variants = scalpel
		if(TOOL_BLOODFILTER, TOOL_MULTITOOL)
			variants = bloodfilter
		if(TOOL_SCREWDRIVER)
			variants = screwdriver
		if(TOOL_CROWBAR)
			variants = crowbar
	var/icon/result = new
	for(var/index in 1 to length(facings))
		var/list/pose = poses[index]
		var/icon/motion = icon(sprite_file, "[action]_[variants[pose[1]]]")
		var/dx = pose[2]
		var/dy = pose[3]
		if(dx)
			motion.Shift(dx > 0 ? EAST : WEST, abs(dx))
		if(dy)
			motion.Shift(dy > 0 ? NORTH : SOUTH, abs(dy))
		result.Insert(motion, icon_state = tool_state, dir = facings[index])
	cached_icon = fcopy_rsc(result)
	if(length(cache) >= SURGERY_TOOL_CACHE_LIMIT)
		cache.Cut(1, 2)
	cache[tool_state] = cached_icon
	return cached_icon

#undef SURGERY_TOOL_CACHE_LIMIT

/datum/surgery_animation/proc/instrument_action(datum/surgery_step/step, obj/item/tool)
	if(!tool)
		return istype(step, /datum/surgery_step/open_hatch) ? "hatch" : "hand"
	switch(tool.tool_behaviour)
		if(TOOL_SCALPEL, TOOL_HEMOSTAT, TOOL_RETRACTOR, TOOL_SAW, TOOL_DRILL, TOOL_CAUTERY, TOOL_BONESET, TOOL_BLOODFILTER, TOOL_SCREWDRIVER, TOOL_WRENCH, TOOL_CROWBAR, TOOL_WIRECUTTER, TOOL_MULTITOOL, TOOL_WELDER)
			return tool.tool_behaviour
	if(istype(tool, /obj/item/stack/cable_coil))
		return "cable"
	if(istype(tool, /obj/item/stack/sheet/metal))
		return "plate"
	if(istype(tool, /obj/item/stack/medical/nanogel))
		return "nanogel"
	if(istype(tool, /obj/item/card/emag) || istype(tool, /obj/item/borg/upgrade/restart))
		return TOOL_MULTITOOL
	if(istype(tool, /obj/item/reagent_containers/syringe) || istype(tool, /obj/item/stack/medical/bone_gel))
		return "syringe"
	if(istype(tool, /obj/item/stack/medical) || istype(tool, /obj/item/stack/sticky_tape))
		return "dressing"
	if(istype(tool, /obj/item/shockpaddles) || istype(tool, /obj/item/defibrillator))
		return "paddles"
	if(istype(step, /datum/surgery_step/incise) || istype(tool, /obj/item/kitchen/knife) || istype(tool, /obj/item/shard))
		return TOOL_SCALPEL
	if(istype(step, /datum/surgery_step/close))
		return TOOL_CAUTERY
	if(istype(step, /datum/surgery_step/saw))
		return TOOL_SAW
	return "implant"

/datum/surgery_animation/proc/play_animation(mob/living/carbon/patient, sprite_file, sprite_state, draw_layer, tint)
	var/obj/effect/overlay/vis/effect = new(null)
	effect.icon = sprite_file
	effect.icon_state = sprite_state
	effect.layer = draw_layer
	effect.vis_flags = VIS_INHERIT_DIR | VIS_INHERIT_PLANE
	effect.appearance_flags = RESET_COLOR | PIXEL_SCALE
	if(tint)
		effect.color = tint
	patient.vis_contents += effect
	flick(sprite_state, effect)
	return effect

/datum/surgery_animation/proc/stop_motion()
	SIGNAL_HANDLER
	qdel(src)

/datum/surgery_animation/Destroy()
	QDEL_NULL(instrument)
	QDEL_NULL(cut)
	return ..()
