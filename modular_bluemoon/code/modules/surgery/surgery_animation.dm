#define SURGERY_MOTION_FRAMES 8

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
	var/frame_time = duration / SURGERY_MOTION_FRAMES
	var/access = operation.access_animation(step.incision_stage)
	if(access)
		var/list/tint = operation.uses_service_panel() ? null : wound_color_matrix(patient.get_wound_color())
		cut = play_frames(patient, operation.access_sprite_file(), "[site]_[access]", frame_time, -LOWER_MEDICINE_LAYER, tint)
	var/action = instrument_action(step, tool)
	var/sprite_file = 'modular_bluemoon/icons/mob/human/surgery_tools.dmi'
	if(action in list(TOOL_SCREWDRIVER, TOOL_WRENCH, TOOL_CROWBAR, TOOL_WIRECUTTER, TOOL_MULTITOOL, TOOL_WELDER, "cable", "plate", "nanogel", "hatch"))
		sprite_file = 'modular_bluemoon/icons/mob/human/service_tools.dmi'
	instrument = play_frames(patient, sprite_file, "[site]_[action]", frame_time, ABOVE_MOB_LAYER)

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

/datum/surgery_animation/proc/play_frames(mob/living/carbon/patient, sprite_file, prefix, frame_time, draw_layer, tint)
	var/obj/effect/overlay/vis/effect = new(null)
	effect.icon = sprite_file
	effect.icon_state = "[prefix]_0"
	effect.layer = draw_layer
	effect.vis_flags = VIS_INHERIT_DIR | VIS_INHERIT_PLANE
	effect.appearance_flags = RESET_COLOR | PIXEL_SCALE
	if(tint)
		effect.color = tint
	patient.vis_contents += effect
	animate(effect, time = frame_time)
	for(var/frame in 1 to SURGERY_MOTION_FRAMES - 1)
		animate(icon_state = "[prefix]_[frame]", time = 0)
		animate(time = frame_time)
	return effect

/datum/surgery_animation/proc/stop_motion()
	SIGNAL_HANDLER
	qdel(src)

/datum/surgery_animation/Destroy()
	QDEL_NULL(instrument)
	QDEL_NULL(cut)
	return ..()

#undef SURGERY_MOTION_FRAMES
