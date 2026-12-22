#define PROXIMITY_NONE ""
#define PROXIMITY_ON_SCREEN "_red"
#define PROXIMITY_NEAR "_yellow"

/**
 * Multitool -- A multitool is used for hacking electronic devices.
 *
 */




/obj/item/multitool
	name = "multitool"
	desc = "Используется для пульсации проводов, чтобы проверить, какой из них следует разрезать. Не рекомендуется врачами. Вы можете активировать его вручную, чтобы найти ближайший ЛКП."
	icon = 'icons/obj/device.dmi'
	icon_state = "multitool"
	item_state = "multitool"
	lefthand_file = 'icons/mob/inhands/equipment/tools_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/tools_righthand.dmi'
	force = 5
	w_class = WEIGHT_CLASS_SMALL
	tool_behaviour = TOOL_MULTITOOL
	item_flags = SURGICAL_TOOL
	throwforce = 0
	throw_range = 7
	throw_speed = 3
	custom_materials = list(/datum/material/iron=50, /datum/material/glass=20)
	buffer = null // simple machine buffer for device linkage
	toolspeed = 1
	usesound = 'sound/weapons/empty.ogg'
	drop_sound = 'sound/items/handling/multitool_drop.ogg'
	pickup_sound = 'sound/items/handling/multitool_pickup.ogg'
	used_skills = list(/datum/skill/level/job/wiring) //BLUEMOON ADD
	var/mode = 0
	var/apc_scanner = TRUE
	COOLDOWN_DECLARE(next_apc_scan)

/obj/item/multitool/chaplain
	name = "\improper hypertool"
	desc = "Используется для пульсации проводов, чтобы проверить, какой из них следует разрезать. Также излучает микроволны, чтобы поджарить мозги!"
	damtype = BRAIN
	force = 18
	armour_penetration = MELEE_AP_ANTAGONIST
	hitsound = 'sound/effects/sparks4.ogg'
	var/chaplain_spawnable = TRUE
	total_mass = TOTAL_MASS_MEDIEVAL_WEAPON
	throw_speed = 3
	throw_range = 4
	throwforce = 10
	obj_flags = UNIQUE_RENAME

/obj/item/multitool/chaplain/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/anti_magic, TRUE, TRUE, FALSE, null, null, FALSE)

/obj/item/multitool/examine(mob/user)
	. = ..()
	if(selected_io || buffer)
		. += "<span class='notice'>Activate [src] to detach the data wire or clear buffer.</span>"
	if(buffer)
		if(istype(buffer, /datum/techweb))
			var/datum/techweb/web = buffer
			. += "<span class='notice'>В буффере находится: тех-сеть <b>[web.organization]</b>.</span>"
		else
			. += "<span class='notice'>Its buffer contains <b>[buffer]</b>.</span>"

/obj/item/multitool/suicide_act(mob/living/carbon/user)
	user.visible_message("<span class='suicide'>[user] puts the [src] to [user.ru_ego()] chest. It looks like [user.ru_who()] trying to pulse [user.ru_ego()] heart off!</span>")
	return OXYLOSS//theres a reason it wasnt recommended by doctors

/obj/item/multitool/attack_self(mob/user)
	if(selected_io)
		selected_io = null
		to_chat(user, "<span class='notice'>You clear the wired connection from the multitool.</span>")
	else if(buffer)
		buffer = null
		to_chat(user, "<span class='notice'>You clear the multitool's buffer.</span>")
	else if(apc_scanner)
		scan_apc(user)
	update_icon()

/obj/item/multitool/proc/scan_apc(mob/user)
	if(!COOLDOWN_FINISHED(src, next_apc_scan))
		return

	COOLDOWN_START(src, next_apc_scan, 2 SECONDS)

	var/area/local_area = get_area(src)
	var/obj/machinery/power/apc/power_controller = local_area.power_apc
	if(!power_controller)
		user.balloon_alert(user, "couldn't find apc!")
		return

	var/dist = get_dist(src, power_controller)
	var/dir = get_dir(user, power_controller)
	var/arrow_color

	switch(dist)
		if (0)
			user.balloon_alert(user, "found apc!")
			return
		if(1 to 5)
			arrow_color = COLOR_GREEN
		if(6 to 10)
			arrow_color = COLOR_YELLOW
		if(11 to 15)
			arrow_color = COLOR_ORANGE
		else
			arrow_color = COLOR_RED

	user.balloon_alert(user, "apc: [dir2text_ru(dir)]")

	var/datum/hud/user_hud = user.hud_used
	if(!user_hud || !istype(user_hud, /datum/hud) || !islist(user_hud.infodisplay))
		return

	var/atom/movable/screen/multitool_arrow/arrow = new(null, user_hud)
	arrow.color = arrow_color
	arrow.screen_loc = around_player
	arrow.transform = matrix(dir2angle(dir), MATRIX_ROTATE)

	user_hud.infodisplay += arrow
	user_hud.show_hud(user_hud.hud_version)

	QDEL_IN(arrow, 1.5 SECONDS)

/obj/item/multitool/update_icon_state()
	icon_state = initial(icon_state)
	if(selected_io)
		icon_state += "_wiring"
	else if(buffer)
		icon_state += "_buffer"

/obj/item/multitool/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	update_icon()

/obj/item/proc/wire(var/datum/integrated_io/io, mob/user)
	if(!io.holder.assembly)
		to_chat(user, "<span class='warning'>\The [io.holder] needs to be secured inside an assembly first.</span>")
		return

	if(selected_io)
		if(io == selected_io)
			to_chat(user, "<span class='warning'>Wiring \the [selected_io.holder]'s [selected_io.name] into itself is rather pointless.</span>")
			return
		if(io.io_type != selected_io.io_type)
			to_chat(user, "<span class='warning'>Those two types of channels are incompatible.  The first is a [selected_io.io_type], \
			while the second is a [io.io_type].</span>")
			return
		if(io.holder.assembly && io.holder.assembly != selected_io.holder.assembly)
			to_chat(user, "<span class='warning'>Both \the [io.holder] and \the [selected_io.holder] need to be inside the same assembly.</span>")
			return
		io.connect_pin(selected_io)

		to_chat(user, "<span class='notice'>You connect \the [selected_io.holder]'s [selected_io.name] to \the [io.holder]'s [io.name].</span>")
		selected_io.holder.interact(user) // This is to update the UI.
		selected_io = null

	else
		selected_io = io
		to_chat(user, "<span class='notice'>You link \the multitool to \the [selected_io.holder]'s [selected_io.name] data channel.</span>")

	update_icon()


/obj/item/proc/unwire(var/datum/integrated_io/io1, var/datum/integrated_io/io2, mob/user)
	if(!io1.linked.len || !io2.linked.len)
		to_chat(user, "<span class='warning'>There is nothing connected to the data channel.</span>")
		return

	if(!(io1 in io2.linked) || !(io2 in io1.linked) )
		to_chat(user, "<span class='warning'>These data pins aren't connected!</span>")
		return
	else
		io1.disconnect_pin(io2)
		to_chat(user, "<span class='notice'>You clip the data connection between the [io1.holder.displayed_name]'s \
		[io1.name] and the [io2.holder.displayed_name]'s [io2.name].</span>")
		io1.holder.interact(user) // This is to update the UI.
		update_icon()



// Syndicate device disguised as a multitool; it will turn red when an AI camera is nearby.

/obj/item/multitool/ai_detect
	apc_scanner = FALSE
	var/track_cooldown = 0
	var/track_delay = 10 //How often it checks for proximity
	var/detect_state = PROXIMITY_NONE
	var/rangealert = 11	//Glows red when inside
	var/rangewarning = 22 //Glows yellow when inside
	var/hud_type = DATA_HUD_AI_DETECT
	var/hud_on = FALSE
	var/mob/camera/aiEye/remote/ai_detector/eye
	var/datum/action/item_action/toggle_multitool/toggle_action

/obj/item/multitool/ai_detect/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)
	eye = new /mob/camera/aiEye/remote/ai_detector()
	toggle_action = new /datum/action/item_action/toggle_multitool(src)

/obj/item/multitool/ai_detect/Destroy()
	STOP_PROCESSING(SSobj, src)
	if(hud_on && ismob(loc))
		remove_hud(loc)
	QDEL_NULL(toggle_action)
	QDEL_NULL(eye)
	return ..()

/obj/item/multitool/ai_detect/ui_action_click()
	return

/obj/item/multitool/ai_detect/update_icon_state()
	if(detect_state == PROXIMITY_NONE)
		..()
	else
		icon_state = "[initial(icon_state)][detect_state]"

/obj/item/multitool/ai_detect/equipped(mob/living/carbon/human/user, slot)
	..()
	if(hud_on)
		show_hud(user)

/obj/item/multitool/ai_detect/dropped(mob/living/carbon/human/user)
	..()
	if(hud_on)
		remove_hud(user)

/obj/item/multitool/ai_detect/process()
	if(track_cooldown > world.time)
		return
	detect_state = PROXIMITY_NONE
	if(eye.eye_user)
		eye.setLoc(get_turf(src))
	multitool_detect()
	update_icon()
	track_cooldown = world.time + track_delay

/obj/item/multitool/ai_detect/proc/toggle_hud(mob/user)
	hud_on = !hud_on
	if(user)
		to_chat(user, "<span class='notice'>You toggle the ai detection HUD on [src] [hud_on ? "on" : "off"].</span>")
	if(hud_on)
		show_hud(user)
	else
		remove_hud(user)

/obj/item/multitool/ai_detect/proc/show_hud(mob/user)
	if(user && hud_type)
		for(var/atom/movable/screen/plane_master/PM as anything in user.hud_used?.get_true_plane_masters(CAMERA_STATIC_PLANE))
			PM.set_alpha(150)
		var/datum/atom_hud/H = GLOB.huds[hud_type]
		if(!H.hudusers[user])
			H.add_hud_to(user)
		eye.eye_user = user
		eye.setLoc(get_turf(src))

/obj/item/multitool/ai_detect/proc/remove_hud(mob/user)
	if(user && hud_type)
		for(var/atom/movable/screen/plane_master/PM as anything in user.hud_used?.get_true_plane_masters(CAMERA_STATIC_PLANE))
			PM.set_alpha(255)
		var/datum/atom_hud/H = GLOB.huds[hud_type]
		H.remove_hud_from(user)
		if(eye)
			eye.setLoc(null)
			eye.eye_user = null

/obj/item/multitool/ai_detect/proc/multitool_detect()
	var/turf/our_turf = get_turf(src)
	for(var/mob/living/silicon/ai/AI in GLOB.ai_list)
		if(AI.cameraFollow == src)
			detect_state = PROXIMITY_ON_SCREEN
			break

	if(detect_state)
		return
	var/datum/camerachunk/chunk = GLOB.cameranet.chunkGenerated(our_turf.x, our_turf.y, our_turf.z)
	if(chunk && chunk.seenby.len)
		for(var/mob/camera/aiEye/A in chunk.seenby)
			if(!A.ai_detector_visible)
				continue
			var/turf/detect_turf = get_turf(A)
			if(get_dist(our_turf, detect_turf) < rangealert)
				detect_state = PROXIMITY_ON_SCREEN
				break
			if(get_dist(our_turf, detect_turf) < rangewarning)
				detect_state = PROXIMITY_NEAR
				break

/mob/camera/aiEye/remote/ai_detector
	name = "AI detector eye"
	ai_detector_visible = FALSE
	use_static = USE_STATIC_TRANSPARENT
	visible_icon = FALSE

/datum/action/item_action/toggle_multitool
	name = "Toggle AI detector HUD"
	check_flags = NONE

/datum/action/item_action/toggle_multitool/Trigger()
	if(!..())
		return FALSE
	if(target)
		var/obj/item/multitool/ai_detect/M = target
		M.toggle_hud(owner)
	return TRUE

/obj/item/multitool/cyborg
	name = "multitool"
	desc = "Оптимизированная и урезанная версия обычного мультитула."
	icon = 'icons/obj/items_cyborg.dmi'
	icon_state = "multitool_cyborg"
	toolspeed = 0.5

/obj/item/multitool/cyborg/update_icon_state()
	return

/obj/item/multitool/abductor
	name = "alien multitool"
	desc = "Омнитехнологичный интерфейс."
	icon = 'icons/obj/abductor.dmi'
	icon_state = "multitool"
	toolspeed = 0.1
	show_wires = TRUE

/obj/item/multitool/abductor/update_icon_state()
	return

/obj/item/multitool/advanced
	name = "advanced multitool"
	desc = "Копия мультитула похитителя, этот мультитул - классное серебро."
	icon = 'icons/obj/advancedtools.dmi'
	icon_state = "adv_multitool"
	toolspeed = 0.2
	show_wires = TRUE

/obj/item/multitool/advanced/update_icon_state()
	return

/obj/item/multitool/advanced/brass
	name = "clockwork multitool"
	desc = "Латунь...мультитул? С тремя контактами, между которыми возникает электрическая дуга. Он слегка вибрирует в вашей руке."
	icon = 'icons/obj/tools.dmi'
	icon_state = "clockitool"
	toolspeed = 0.2

/obj/item/multitool/advanced/brass/update_icon_state()
	return

/atom/movable/screen/multitool_arrow
	icon = 'icons/effects/multitool_arrows.dmi'
	icon_state = "multitool_arrow"
	pixel_x = -32
	pixel_y = -32

/atom/movable/screen/multitool_arrow/Destroy()
	if(hud)
		hud.infodisplay -= src
		INVOKE_ASYNC(hud, TYPE_PROC_REF(/datum/hud, show_hud), hud.hud_version)
	return ..()
