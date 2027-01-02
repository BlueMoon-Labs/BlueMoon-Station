#define BLURRY_VISION_ONE	1
#define BLURRY_VISION_TWO	2
#define BLIND_VISION_THREE	3

/obj/item/organ/eyes
	name = BODY_ZONE_PRECISE_EYES
	ru_name = "глаза"
	ru_name_capital = "Глаза"
	icon_state = "eyeballs"
	desc = "I see you!"
	zone = BODY_ZONE_PRECISE_EYES
	slot = ORGAN_SLOT_EYES
	nanite_overflow_stage = NANITE_OVERFLOW_SENSORY
	installed_signals = list(COMSIG_HUMAN_PREFS_COPIED_TO = PROC_REF(on_preferences_copied))
	gender = PLURAL

	healing_factor = STANDARD_ORGAN_HEALING
	decay_factor = STANDARD_ORGAN_DECAY
	maxHealth = 0.5 * STANDARD_ORGAN_THRESHOLD		//half the normal health max since we go blind at 30, a permanent blindness at 50 therefore makes sense unless medicine is administered
	high_threshold = 0.3 * STANDARD_ORGAN_THRESHOLD	//threshold at 30
	low_threshold = 0.2 * STANDARD_ORGAN_THRESHOLD	//threshold at 15

	low_threshold_passed = "<span class='info'>Distant objects become somewhat less tangible.</span>"
	high_threshold_passed = "<span class='info'>Everything starts to look a lot less clear.</span>"
	now_failing = "<span class='warning'>Darkness envelopes you, as your eyes go blind!</span>"
	now_fixed = "<span class='info'>Color and shapes are once again perceivable.</span>"
	high_threshold_cleared = "<span class='info'>Your vision functions passably once more.</span>"
	low_threshold_cleared = "<span class='info'>Your vision is cleared of any ailment.</span>"

	var/sight_flags = 0
	var/see_in_dark = 2
	var/tint = 0
	var/left_eye_color = "" //set to a hex code to override a mob's eye color
	var/right_eye_color = ""
	var/old_left_eye_color = "fff"
	var/old_right_eye_color = "fff"
	var/flash_protect = 0
	var/see_invisible = SEE_INVISIBLE_LIVING
	var/lighting_alpha
	var/lighting_cutoff = null
	var/list/color_cutoffs = null
	var/eye_damaged	= FALSE	//indicates that our eyes are undergoing some level of negative effect
	/// Могут ли эти глаза моргать вообще; отключается только у типов без век.
	var/blink_animation = TRUE
	// Включено ли обычное автоматическое моргание.
	var/blink_enabled = TRUE
	/// Стиль моргания (BLINK_STYLE_*).
	var/blink_style = BLINK_STYLE_NORMAL
	/// Скорость моргания в процентах от базовой.
	var/blink_speed = BLINK_SPEED_NORMAL
	/// Цвет век без "#"; пусто - цвет кожи головы.
	var/eyelid_color = ""
	/// Синхронно ли моргают оба глаза; при повреждении мозга синхронизация пропадает.
	var/synchronized_blinking = TRUE
	/// Абстрактные объекты-веки, через которые проигрывается анимация моргания.
	var/obj/effect/abstract/eyelid_effect/eyelid_left
	var/obj/effect/abstract/eyelid_effect/eyelid_right
	/// Добавлены ли веки в vis_contents владельца.
	var/eyelids_visible = FALSE
	/// ID запланированного автоматического моргания.
	var/blink_timer
	/// Задержка запланированного моргания, чтобы не перезапускать таймер без причины.
	var/blink_timer_delay = 0
	/// Какое веко моргнёт следующим в попеременном стиле.
	var/alternating_left = TRUE
	// При выключенном автоматическом моргании создаём веки по запросу.
	var/blink_requested = FALSE

/datum/body_modification/organ_eyes
	item_type = /obj/item/organ/eyes
	group = list(
		"base" = /obj/item/organ/eyes,
		"label" = "Глаза",
		"options" = list(list(
			"id" = "organic",
			"label" = "Обычные",
			"cost" = 0,
		)),
	)
	organ_policy = list(
		"base" = /obj/item/organ/eyes,
		"modifications" = list(/datum/organ_modification/light_filter, /datum/organ_modification/reinforced),
		"replacements" = list(/obj/item/organ/eyes),
	)

// До смены вида: при извлечении прежние глаза должны вернуть выбранный цвет тела.
/obj/item/organ/eyes/proc/remember_body_colors(mob/living/carbon/human/body)
	old_left_eye_color = body.left_eye_color
	old_right_eye_color = body.right_eye_color
	if(!initial(left_eye_color))
		left_eye_color = body.left_eye_color
		right_eye_color = body.right_eye_color

/obj/item/organ/eyes/proc/on_preferences_copied(mob/living/carbon/human/body, datum/preferences/prefs)
	SIGNAL_HANDLER
	if(!installed_in(body) || !body.dna?.species)
		return
	var/datum/species/form = body.dna.species
	blink_enabled = prefs.blink_enabled
	blink_style = form.can_blink_style(prefs.blink_style) ? prefs.blink_style : form.default_blink_style
	blink_speed = prefs.blink_speed
	eyelid_color = prefs.eyelid_color

/obj/item/organ/eyes/Insert(mob/living/carbon/M, special = FALSE, drop_if_replaced = FALSE)
	. = ..()
	if(!.)
		return
	if(!special)
		M.set_blurriness(0)
	switch(eye_damaged)
		if(BLURRY_VISION_ONE, BLURRY_VISION_TWO)
			owner.overlay_fullscreen("eye_damage", /atom/movable/screen/fullscreen/scaled/impaired, eye_damaged)
		if(BLIND_VISION_THREE)
			owner.become_blind(EYE_DAMAGE)
	if(ishuman(owner))
		var/mob/living/carbon/human/H = owner
		old_left_eye_color = H.left_eye_color
		old_right_eye_color = H.right_eye_color

		if(left_eye_color)
			H.left_eye_color = left_eye_color
		else
			left_eye_color = H.left_eye_color

		if(right_eye_color)
			H.right_eye_color = right_eye_color
		else
			right_eye_color = H.right_eye_color

		if(!special)
			H.dna?.species?.handle_body(H) //regenerate eyeballs overlays.
	M.update_tint()
	owner.update_sight()

/obj/item/organ/eyes/Remove(special = FALSE)
	. = ..()
	var/mob/living/carbon/C = .
	if(QDELETED(C))
		return
	clear_eyelids(C)
	switch(eye_damaged)
		if(BLURRY_VISION_ONE, BLURRY_VISION_TWO)
			C.clear_fullscreen("eye_damage")
		if(BLIND_VISION_THREE)
			C.cure_blind(EYE_DAMAGE)
	if(ishuman(C) && left_eye_color && right_eye_color)
		var/mob/living/carbon/human/H = C
		H.left_eye_color = old_left_eye_color
		H.right_eye_color = old_right_eye_color
		if(!special)
			H.dna.species.handle_body(H)
	if(!special)
		C.update_tint()
		C.update_sight()


/obj/item/organ/eyes/applyOrganDamage(d, maximum = maxHealth)
	. = ..()
	if(!owner)
		return FALSE
	apply_damaged_eye_effects()

/// Applies effects to our owner based on how damaged our eyes are
/obj/item/organ/eyes/proc/apply_damaged_eye_effects()
	// we're in healthy threshold, either try to heal (if damaged) or do nothing
	if(damage <= low_threshold)
		if(eye_damaged)
			eye_damaged = FALSE
			// clear nearsightedness from damage
			owner.clear_fullscreen(EYE_DAMAGE)
			// and cure blindness from damage
			owner.cure_blind(EYE_DAMAGE)
		return

	//various degrees of "oh fuck my eyes", from "point a laser at your eye" to "staring at the Sun" intensities
	// 50 - blind
	// 49-31 - nearsighted (2 severity)
	// 30-20 - nearsighted (1 severity)
	if(organ_flags & ORGAN_FAILING)
		// become blind from damage
		owner.become_blind(EYE_DAMAGE)

	else
		// become nearsighted from damage
		owner.overlay_fullscreen(EYE_DAMAGE, /atom/movable/screen/fullscreen/scaled/impaired, damage > high_threshold ? 2 : 1)

	eye_damaged = TRUE

#define NIGHTVISION_LIGHT_OFF 0
#define NIGHTVISION_LIGHT_LOW 1
#define NIGHTVISION_LIGHT_MID 2
#define NIGHTVISION_LIGHT_HIG 3

/obj/item/organ/eyes/night_vision
	name = "shadow eyes"
	desc = "A spooky set of eyes that can see in the dark."
	see_in_dark = 8
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE
	actions_types = list(/datum/action/item_action/organ_action/use)

	// Color cutoff lists for the 4-level toggle
	var/list/low_light_cutoff = list(5, 10, 15)
	var/list/medium_light_cutoff = list(15, 25, 30)
	var/list/high_light_cutoff = list(30, 45, 50)
	var/light_level = NIGHTVISION_LIGHT_OFF

/datum/body_modification/organ_eyes_night_vision
	item_type = /obj/item/organ/eyes/night_vision
	organ_policy = list(
		"base" = /obj/item/organ/eyes/night_vision,
		"modifications" = list(/datum/organ_modification/light_filter, /datum/organ_modification/reinforced),
	)

/obj/item/organ/eyes/night_vision/Initialize(mapload)
	. = ..()
	if(low_light_cutoff)
		color_cutoffs = low_light_cutoff.Copy()
	light_level = NIGHTVISION_LIGHT_LOW

/obj/item/organ/eyes/night_vision/ui_action_click()
	sight_flags = initial(sight_flags)
	switch(light_level)
		if (NIGHTVISION_LIGHT_OFF)
			color_cutoffs = low_light_cutoff?.Copy()
			light_level = NIGHTVISION_LIGHT_LOW
		if (NIGHTVISION_LIGHT_LOW)
			color_cutoffs = medium_light_cutoff?.Copy()
			light_level = NIGHTVISION_LIGHT_MID
		if (NIGHTVISION_LIGHT_MID)
			color_cutoffs = high_light_cutoff?.Copy()
			light_level = NIGHTVISION_LIGHT_HIG
		else
			color_cutoffs = null
			light_level = NIGHTVISION_LIGHT_OFF
	owner.update_sight()

/obj/item/organ/eyes/night_vision/alien
	name = "alien eyes"
	desc = "It turned out they had them after all!"
	sight_flags = SEE_MOBS

/obj/item/organ/eyes/night_vision/zombie
	name = "undead eyes"
	desc = "Somewhat counterintuitively, these half-rotten eyes actually have superior vision to those of a living human."
	sight_flags = SEE_MOBS

/obj/item/organ/eyes/night_vision/nightmare
	name = "burning red eyes"
	desc = "Even without their shadowy owner, looking at these eyes gives you a sense of dread."
	icon_state = "burning_eyes"

/datum/body_modification/organ_eyes_night_vision_nightmare
	item_type = /obj/item/organ/eyes/night_vision/nightmare
	organ_policy = list(
		"base" = /obj/item/organ/eyes/night_vision/nightmare,
		"modifications" = list(/datum/organ_modification/reinforced),
	)

/obj/item/organ/eyes/night_vision/mushroom
	name = "fung-eye"
	desc = "While on the outside they look inert and dead, the eyes of mushroom people are actually very advanced."
	low_light_cutoff = list(0, 15, 20)
	medium_light_cutoff = list(0, 20, 35)
	high_light_cutoff = list(0, 40, 50)

/datum/body_modification/organ_eyes_night_vision_mushroom
	item_type = /obj/item/organ/eyes/night_vision/mushroom
	organ_policy = list(
		"base" = /obj/item/organ/eyes/night_vision/mushroom,
		"modifications" = list(/datum/organ_modification/light_filter, /datum/organ_modification/reinforced),
	)

///Robotic

/obj/item/organ/eyes/robotic
	name = "robotic eyes"
	icon = 'modular_bluemoon/icons/obj/surgery.dmi' //BLUEMOON ADD респрайты киберглаз
	icon_state = "cybernetic_eyeballs"
	desc = "Your vision is augmented."
	status = ORGAN_ROBOTIC
	organ_flags = ORGAN_SYNTHETIC

/datum/body_modification/organ_eyes_robotic
	item_type = /obj/item/organ/eyes/robotic
	option = list("id" = "robotic", "label" = "Кибернетические", "cost" = 0, "path" = /obj/item/organ/eyes/robotic)

/obj/item/organ/eyes/robotic/emp_act(severity)
	. = ..()
	if(!owner || . & EMP_PROTECT_SELF)
		return
	to_chat(owner, "<span class='warning'>Static obfuscates your vision!</span>")
	owner.flash_act(visual = 1)
	if(severity >= 70)
		owner.adjustOrganLoss(ORGAN_SLOT_EYES, 20)

/obj/item/organ/eyes/robotic/toggled
	actions_types = list(/datum/action/item_action/organ_action/use)
	var/active = TRUE
	//"You [active ? "de" : null]activate your [to_activate_text]."
	var/to_activate_text = ""

/obj/item/organ/eyes/robotic/toggled/proc/toggle(silent = FALSE)
	active = !active
	if(!silent && to_activate_text)
		to_chat(owner, span_notice("You [!active ? "de" : null]activate your [to_activate_text]."))
	owner.update_sight()

/obj/item/organ/eyes/robotic/toggled/ui_action_click()
	toggle()

/obj/item/organ/eyes/robotic/toggled/deactivate(removing)
	. = ..()
	if(active)
		toggle(silent = removing)

/obj/item/organ/eyes/robotic/toggled/xray
	name = "\improper X-ray eyes"
	desc = "These cybernetic eyes will give you X-ray vision. Blinking is futile."
	left_eye_color = "000"
	right_eye_color = "000"
	icon_state = "xray_eyes" //BLUEMOON ADD респрайты киберглаз
	see_in_dark = 8
	sight_flags = SEE_MOBS | SEE_OBJS | SEE_TURFS
	to_activate_text = "X-ray vision"

/obj/item/organ/eyes/robotic/toggled/xray/toggle(silent)
	if(active)
		sight_flags &= ~(initial(sight_flags))
	else
		sight_flags |= (initial(sight_flags))
	return ..()

/obj/item/organ/eyes/robotic/toggled/thermals
	name = "thermal eyes"
	desc = "These cybernetic eye implants will give you thermal vision. Vertical slit pupil included."
	left_eye_color = "FC0"
	right_eye_color = "FC0"
	icon_state = "thermal_eyes" //BLUEMOON ADD респрайты киберглаз
	sight_flags = SEE_MOBS
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE
	color_cutoffs = list(25, 8, 5)
	flash_protect = -1
	see_in_dark = 8
	to_activate_text = "thermal vision"
	/// Цветовой буст включённых термалов. initial() на list-переменной не возвращает
	/// список (update_sight падал на .Copy() и терял тепловизионную подсветку навсегда)
	var/list/active_color_cutoffs = list(25, 8, 5)

/obj/item/organ/eyes/robotic/toggled/thermals/toggle(silent)
	if(active)
		sight_flags &= ~(initial(sight_flags))
		lighting_alpha = initial(lighting_alpha)
		color_cutoffs = null
		flash_protect = initial(flash_protect)
	else
		sight_flags |= (initial(sight_flags))
		lighting_alpha = initial(lighting_alpha)
		color_cutoffs = active_color_cutoffs.Copy()
		flash_protect = initial(flash_protect)
	return ..()

/obj/item/organ/eyes/robotic/toggled/thermals/sec_level
	name = "Corporate Thermal eyes"
	active_security_level = THERMAL_EYES_SEC_LEVEL

/obj/item/organ/eyes/robotic/toggled/w_shield
	name = "shielded robotic eyes"
	desc = "These reactive micro-shields will protect you from welders and flashes without obscuring your vision."
	icon_state = "shielded_eyes" //BLUEMOON ADD респрайты киберглаз
	to_activate_text = "welding shields"
	flash_protect = 2

/obj/item/organ/eyes/robotic/toggled/w_shield/toggle(silent)
	if(active)
		flash_protect = parent_type:flash_protect
	else
		flash_protect = initial(flash_protect)
	return ..()

/obj/item/organ/eyes/robotic/toggled/w_shield/emp_act(severity)
	return

/obj/item/organ/eyes/robotic/flashlight
	name = "flashlight eyes"
	desc = "It's two flashlights rigged together with some wire. Why would you put these in someone's head?"
	left_eye_color ="fee5a3"
	right_eye_color ="fee5a3"
	icon = 'icons/obj/lighting.dmi'
	icon_state = "flashlight_eyes"
	flash_protect = 2
	tint = INFINITY
	var/obj/item/flashlight/eyelight/eye
	var/active = FALSE

/obj/item/organ/eyes/robotic/flashlight/emp_act(severity)
	return

/obj/item/organ/eyes/robotic/flashlight/Insert(mob/living/carbon/M, special = FALSE, drop_if_replaced = FALSE)
	. = ..()
	if(!.)
		return
	if(!eye)
		eye = new
	code_activate()

/obj/item/organ/eyes/robotic/flashlight/code_activate()
	. = ..()
	if(active)
		return
	eye.on = TRUE
	eye.forceMove(owner)
	eye.update_brightness(owner)
	owner.become_blind("flashlight_eyes")
	active = !active

/obj/item/organ/eyes/robotic/flashlight/deactivate(removing)
	. = ..()
	if(!active)
		return
	eye.on = FALSE
	eye.update_brightness(owner)
	eye.forceMove(src)
	owner.cure_blind("flashlight_eyes")
	active = !active

#define MAX_SATURATION 192
#define MAX_LIGHTNESS 256
#define RGB2EYECOLORSTRING(definitionvar) ("[copytext_char(definitionvar, 2, 3)][copytext_char(definitionvar, 4, 5)][copytext_char(definitionvar, 6, 7)]")

/obj/item/organ/eyes/robotic/toggled/glow
	name = "High Luminosity Eyes"
	desc = "Special glowing eyes, used by snowflakes who want to be special."
	left_eye_color = "000"
	right_eye_color = "000"
	actions_types = list(/datum/action/item_action/organ_action/use, /datum/action/item_action/organ_action/toggle)
	icon_state = "light_eyes" //BLUEMOON ADD респрайты киберглаз
	active = FALSE
	var/current_color_string = "#ffffff"
	var/max_light_beam_distance = 5
	var/light_beam_distance = 5
	var/light_object_range = 1
	var/light_object_power = 2
	var/list/obj/effect/abstract/eye_lighting/eye_lighting
	var/obj/effect/abstract/eye_lighting/on_mob
	var/image/mob_overlay

/datum/body_modification/organ_eyes_robotic_toggled_glow
	item_type = /obj/item/organ/eyes/robotic/toggled/glow
	option = list("id" = "glow", "label" = "Светящиеся", "cost" = 1, "path" = /obj/item/organ/eyes/robotic/toggled/glow)

/obj/item/organ/eyes/robotic/toggled/glow/apply_starting_preferences(mob/living/carbon/human/body, datum/preferences/prefs)
	if(!owner)
		if(length(body.left_eye_color))
			left_eye_color = body.left_eye_color
			current_color_string = "#[left_eye_color]"
		if(length(body.right_eye_color))
			right_eye_color = body.right_eye_color
	return ..()

/obj/item/organ/eyes/robotic/toggled/glow/Initialize(mapload)
	. = ..()
	mob_overlay = image('icons/mob/human_face.dmi', "eyes_glow_gs")

/obj/item/organ/eyes/robotic/toggled/glow/Destroy()
	terminate_effects()
	. = ..()

/obj/item/organ/eyes/robotic/toggled/glow/Remove(special = FALSE)
	terminate_effects()
	. = ..()

/obj/item/organ/eyes/robotic/toggled/glow/proc/terminate_effects()
	if(owner && active)
		toggle(silent = TRUE)
	clear_visuals(TRUE)

/obj/item/organ/eyes/robotic/toggled/glow/ui_action_click(owner, action)
	if(istype(action, /datum/action/item_action/organ_action/toggle))
		toggle()
	else if(istype(action, /datum/action/item_action/organ_action/use))
		prompt_for_controls(owner)

/obj/item/organ/eyes/robotic/toggled/glow/toggle(silent)
	if(active)
		clear_visuals()
		if(!silent)
			to_chat(owner, span_warning("Your [src] shuts off!"))
		UnregisterSignal(owner, COMSIG_ATOM_DIR_CHANGE)
		remove_mob_overlay()
	else
		start_visuals()
		if(!silent)
			to_chat(owner, span_warning("Your [src] clicks and makes a whining noise, before shooting out a beam of light!"))
		RegisterSignal(owner, COMSIG_ATOM_DIR_CHANGE, PROC_REF(update_visuals))
		cycle_mob_overlay()
	return ..()

/obj/item/organ/eyes/robotic/toggled/glow/proc/prompt_for_controls(mob/user)
	var/C = tgui_input_color(owner, "Select Color", "Select color", "#ffffff")
	if(!C || QDELETED(src) || QDELETED(user) || QDELETED(owner) || owner != user)
		return
	var/range = tgui_input_number(user, "Введите дальность (0–[max_light_beam_distance]).", "Выбор дальности", 0)
	if(!isnum(range))
		return

	set_distance(clamp(range, 0, max_light_beam_distance))
	assume_rgb(C)

/obj/item/organ/eyes/robotic/toggled/glow/proc/assume_rgb(newcolor)
	var/current_color = RGB2EYECOLORSTRING(newcolor)
	left_eye_color = current_color
	right_eye_color = current_color
	var/list/hsv = ReadHSV(RGBtoHSV(newcolor))
	hsv[2] = clamp(hsv[2], 0, MAX_SATURATION)
	hsv[3] = clamp(hsv[3], 0, MAX_LIGHTNESS)
	var/new_hsv = hsv(hsv[1], hsv[2], hsv[3])
	current_color_string = HSVtoRGB(new_hsv)
	sync_light_effects()
	cycle_mob_overlay()
	if(!QDELETED(owner) && ishuman(owner))		//Other carbon mobs don't have eye color.
		owner.dna.species.handle_body(owner)

/obj/item/organ/eyes/robotic/toggled/glow/proc/cycle_mob_overlay()
	remove_mob_overlay()
	mob_overlay.color = current_color_string
	add_mob_overlay()

/obj/item/organ/eyes/robotic/toggled/glow/proc/add_mob_overlay()
	if(!QDELETED(owner))
		owner.add_overlay(mob_overlay)

/obj/item/organ/eyes/robotic/toggled/glow/proc/remove_mob_overlay()
	if(!QDELETED(owner))
		owner.cut_overlay(mob_overlay)

/obj/item/organ/eyes/robotic/toggled/glow/emp_act()
	. = ..()
	if(!active || . & EMP_PROTECT_SELF)
		return
	toggle(silent = TRUE)

/obj/item/organ/eyes/robotic/toggled/glow/proc/update_visuals(datum/source, olddir, newdir)
	SIGNAL_HANDLER
	if(QDELETED(owner))
		return
	if((LAZYLEN(eye_lighting) < light_beam_distance) || QDELETED(on_mob))
		regenerate_light_effects()
	var/turf/scanfrom = get_turf(owner)
	if(!istype(scanfrom))
		clear_visuals()
		return
	var/scandir = owner.dir
	if (newdir && scandir != newdir) // COMSIG_ATOM_DIR_CHANGE happens before the dir change, but with a reference to the new direction.
		scandir = newdir
	var/turf/scanning = scanfrom
	var/stop = FALSE
	if(on_mob)
		on_mob.forceMove(scanning)
	for(var/i in 1 to light_beam_distance)
		scanning = get_step(scanning, scandir)
		if(!scanning)
			break
		if(scanning.opacity || (scanning.lighting_flags & TURF_HAS_OPAQUE_ATOM))
			stop = TRUE
		var/obj/effect/abstract/eye_lighting/L = LAZYACCESS(eye_lighting, i)
		if(!L)
			continue
		if(stop)
			L.forceMove(src)
		else
			L.forceMove(scanning)

/obj/item/organ/eyes/robotic/toggled/glow/proc/clear_visuals(delete_everything = FALSE)
	if(delete_everything)
		QDEL_LIST(eye_lighting)
		QDEL_NULL(on_mob)
	else
		for(var/i in eye_lighting)
			var/obj/effect/abstract/eye_lighting/L = i
			if(!L)
				continue
			L.forceMove(src)
		if(!QDELETED(on_mob))
			on_mob.forceMove(src)

/obj/item/organ/eyes/robotic/toggled/glow/proc/start_visuals()
	if(!islist(eye_lighting))
		regenerate_light_effects()
	if((LAZYLEN(eye_lighting) < light_beam_distance) || !on_mob)
		regenerate_light_effects()
	sync_light_effects()
	update_visuals()

/obj/item/organ/eyes/robotic/toggled/glow/proc/set_distance(dist)
	light_beam_distance = dist
	regenerate_light_effects()

/obj/item/organ/eyes/robotic/toggled/glow/proc/regenerate_light_effects()
	clear_visuals(TRUE)
	on_mob = new(src)
	for(var/i in 1 to light_beam_distance)
		LAZYADD(eye_lighting,new /obj/effect/abstract/eye_lighting(src))
	sync_light_effects()

/obj/item/organ/eyes/robotic/toggled/glow/proc/sync_light_effects()
	for(var/I in eye_lighting)
		var/obj/effect/abstract/eye_lighting/L = I
		L.set_light(light_object_range, light_object_power, current_color_string)
	if(on_mob)
		on_mob.set_light(1, 1, current_color_string)

#undef MAX_SATURATION
#undef MAX_LIGHTNESS
#undef RGB2EYECOLORSTRING

/obj/effect/abstract/eye_lighting
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/obj/item/organ/eyes/robotic/toggled/glow/parent

/obj/effect/abstract/eye_lighting/Initialize(mapload)
	. = ..()
	parent = loc
	if(!istype(parent))
		return INITIALIZE_HINT_QDEL

/obj/effect/abstract/eye_lighting/Destroy()
	if(parent)
		if(parent.eye_lighting)
			parent.eye_lighting -= src
		if(parent.on_mob == src)
			parent.on_mob = null
		parent = null
	return ..()

/obj/item/organ/eyes/insect
	name = "insect eyes"
	desc = "These eyes seem to have increased sensitivity to bright light, with no improvement to low light vision."
	flash_protect = -1

/obj/item/organ/eyes/ipc
	name = "optical sensor array"
	desc = "A paired optical sensor package built for IPC chassis."
	icon_state = "cybernetic_eyeballs"
	organ_flags = ORGAN_SYNTHETIC // BLUEMOON ADD - органы синтетиков не должны гнить и должны быть подвержены ЭМИ
	ru_name = "оптический блок"

/datum/body_modification/organ_eyes_ipc
	item_type = /obj/item/organ/eyes/ipc
	organ_policy = list(
		"base" = /obj/item/organ/eyes/ipc,
		"modifications" = list(/datum/organ_modification/light_filter, /datum/organ_modification/reinforced),
		"replacements" = list(/obj/item/organ/eyes),
	)

/obj/item/organ/eyes/ipc/emp_act(severity)
	. = ..()
	if(!owner || . & EMP_PROTECT_SELF)
		return
	to_chat(owner, "<span class='warning'>Alert: Perception visuals overload!</span>")
	owner.flash_act(intensity = 0, visual = TRUE)

	// BLUEMOON ADD START - шанс на перманентный выход из строя
	owner.blur_eyes(rand(5,10))
	if(prob(10)) //Chance of permanent effects
		organ_flags |= ORGAN_SYNTHETIC_EMP //Starts organ faliure - gonna need replacing soon.
		if(HAS_TRAIT(owner, TRAIT_ROBOTIC_ORGANISM))
			to_chat(owner, span_userdanger("Fatal failure detected in \the [src] - Seek for replace immediately."))
	// BLUEMOON ADD END

/obj/item/organ/eyes/night_vision/arachnid
	name = "arachnid eyes"
	desc = "These eyes seem to have increased sensitivity to bright light, offset by basic night vision."
	see_in_dark = 4
	flash_protect = -1
	low_light_cutoff = list(2, 8, 2)
	medium_light_cutoff = list(5, 15, 5)

#undef BLURRY_VISION_ONE
#undef BLURRY_VISION_TWO
#undef BLIND_VISION_THREE

/datum/body_modification/organ_eyes_night_vision_arachnid
	item_type = /obj/item/organ/eyes/night_vision/arachnid
	organ_policy = list(
		"base" = /obj/item/organ/eyes/night_vision/arachnid,
		"modifications" = list(/datum/organ_modification/light_filter, /datum/organ_modification/reinforced),
	)

// MARK: Моргание

#define BASE_BLINKING_DELAY 5 SECONDS
#define RAND_BLINKING_DELAY 1 SECONDS
#define BLINK_DURATION 0.15 SECONDS
#define BLINK_BURST_CHANCE 30

/obj/item/organ/eyes/Destroy()
	clear_eyelids(owner)
	QDEL_NULL(eyelid_left)
	QDEL_NULL(eyelid_right)
	return ..()

/// Убирает веки из vis_contents и останавливает автоматическое моргание.
/obj/item/organ/eyes/proc/clear_eyelids(atom/movable/parent)
	stop_blinking()
	if(eyelids_visible && !QDELETED(parent))
		parent.vis_contents -= eyelid_left
		parent.vis_contents -= eyelid_right
	eyelids_visible = FALSE

// Прерывает также ручное моргание, у которого нет таймера.
/obj/item/organ/eyes/proc/stop_blinking()
	if(blink_timer)
		deltimer(blink_timer)
		blink_timer = null
	if(eyelids_visible)
		animate(eyelid_left, alpha = 0, time = 0)
		animate(eyelid_right, alpha = 0, time = 0)
	blink_timer_delay = 0

/// Интервал между автоматическими морганиями с учётом скорости.
/obj/item/organ/eyes/proc/blink_interval()
	var/speed = blink_speed || BLINK_SPEED_NORMAL
	return max(1, round(BASE_BLINKING_DELAY * BLINK_SPEED_NORMAL / speed))

/// Разрешает ли клиент владельца показывать моргание (клиентская настройка).
/obj/item/organ/eyes/proc/client_allows_blinking()
	var/datum/preferences/prefs = owner?.client?.prefs
	return isnull(prefs) ? TRUE : !!prefs.blink_display

/obj/item/organ/eyes/proc/can_auto_blink(mob/living/carbon/human/parent)
	if(QDELETED(parent) || parent != owner || parent.stat >= UNCONSCIOUS || !blink_animation || !client_allows_blinking() || HAS_TRAIT(parent, TRAIT_PREVENT_BLINK_LOOPS))
		return FALSE
	return blink_enabled || parent.getOrganLoss(ORGAN_SLOT_BRAIN) >= BRAIN_DAMAGE_ASYNC_BLINKING

/obj/item/organ/eyes/proc/ensure_blinking(mob/living/carbon/human/parent)
	if(!can_auto_blink(parent))
		if(blink_timer)
			stop_blinking()
		return
	var/next_delay = blink_interval()
	if(blink_timer && blink_timer_delay == next_delay)
		return
	if(blink_timer)
		stop_blinking()
	blink_timer_delay = next_delay
	blink_timer = addtimer(CALLBACK(src, PROC_REF(automatic_blink), parent), next_delay, TIMER_STOPPABLE)

/obj/item/organ/eyes/proc/automatic_blink(mob/living/carbon/human/parent)
	blink_timer = null
	if(QDELETED(src) || !can_auto_blink(parent))
		return
	blink()
	ensure_blinking(parent)

// Повторы идут в одной цепочке анимации, без отдельных таймеров на каждое движение.
/obj/item/organ/eyes/proc/animate_eyelid_style(obj/effect/abstract/eyelid_effect/eyelid, style, duration = BLINK_DURATION, delay = 0, repetitions = 1)
	if(isnull(eyelid))
		return
	var/base_y = eyelid.pixel_y
	animate(eyelid, alpha = 0, time = 0)
	if(delay)
		animate(time = delay)
	switch(style)
		if(BLINK_STYLE_VERTICAL)
			animate(alpha = 255, pixel_y = base_y + 1, time = 0)
			animate(pixel_y = base_y, time = max(1, duration * 0.5))
			animate(pixel_y = base_y + 1, time = max(1, duration * 0.5))
			animate(pixel_y = base_y, alpha = 0, time = 0)
		if(BLINK_STYLE_FLICKER)
			for(var/i in 1 to 3)
				animate(alpha = 200, time = 0)
				animate(alpha = 0, time = max(1, duration * 0.33))
		else
			if(style == BLINK_STYLE_DOUBLE)
				repetitions = 2
			for(var/i in 1 to repetitions)
				if(i > 1)
					animate(time = duration)
				animate(alpha = 255, time = 0)
				animate(time = duration)
				animate(alpha = 0, time = 0)

// Скрывают ли глаза надетые вещи с флагом HIDEEYES (шлем скафандра, маска, костюм с капюшоном).
// Иначе веко видно прямо на визоре скафандра поверх него.
/obj/item/organ/eyes/proc/clothing_hides_eyes()
	if(!ishuman(owner))
		return FALSE
	var/mob/living/carbon/human/H = owner
	if(H.head && (H.head.flags_inv & HIDEEYES))
		return TRUE
	if(H.wear_mask && (H.wear_mask.flags_inv & HIDEEYES))
		return TRUE
	if(H.wear_suit && (H.wear_suit.flags_inv & HIDEEYES))
		return TRUE
	return FALSE

// Серии и непроизвольное моргание задействуют оба глаза независимо от стиля подмигивания.
/obj/item/organ/eyes/proc/blink(duration = BLINK_DURATION, repetitions = 1, initial_delay = 0)
	if(QDELETED(owner) || !ishuman(owner) || owner.stat >= UNCONSCIOUS || !blink_animation || !client_allows_blinking() || clothing_hides_eyes())
		return
	// Следующее автоматическое моргание не должно оборвать ручную серию.
	if(blink_timer)
		stop_blinking()
		ensure_blinking(owner)
	if(!eyelids_visible)
		blink_requested = TRUE
		owner.update_body()
		blink_requested = FALSE
		if(!eyelids_visible)
			return
	var/brain_damage = owner.getOrganLoss(ORGAN_SLOT_BRAIN) >= BRAIN_DAMAGE_ASYNC_BLINKING
	var/delay = (brain_damage || !synchronized_blinking) ? rand(0.2 SECONDS, RAND_BLINKING_DELAY) : 0
	if(brain_damage && repetitions == 1 && prob(BLINK_BURST_CHANCE))
		repetitions = rand(2, 3)
	var/style = (brain_damage || repetitions > 1) ? BLINK_STYLE_NORMAL : (blink_style || BLINK_STYLE_NORMAL)
	switch(style)
		if(BLINK_STYLE_WINK_LEFT)
			animate_eyelid_style(eyelid_left, BLINK_STYLE_NORMAL, duration)
			return
		if(BLINK_STYLE_WINK_RIGHT)
			animate_eyelid_style(eyelid_right, BLINK_STYLE_NORMAL, duration)
			return
		if(BLINK_STYLE_ALTERNATING)
			alternating_left = !alternating_left
			animate_eyelid_style(alternating_left ? eyelid_left : eyelid_right, BLINK_STYLE_NORMAL, duration)
			return
	// При рассинхронизации одно веко запаздывает.
	var/left_delayed = delay && prob(50)
	animate_eyelid_style(eyelid_left, style, duration, initial_delay + (left_delayed ? delay : 0), repetitions)
	animate_eyelid_style(eyelid_right, style, duration, initial_delay + (left_delayed ? 0 : delay), repetitions)

/// Готовит веки под текущий спрайт глаз и возвращает два relay-оверлея для слоя тела.
/obj/item/organ/eyes/proc/get_eyelid_overlays(mob/living/carbon/human/parent, mutable_appearance/eye_left, mutable_appearance/eye_right, lid_color)
	if(QDELETED(parent) || isnull(lid_color) || !blink_animation)
		clear_eyelids(parent)
		return
	if(!blink_enabled && !blink_requested && !parent.blink_after_revive && !eyelids_visible)
		ensure_blinking(parent)
		return

	if(isnull(eyelid_left))
		eyelid_left = new(src)
		eyelid_right = new(src)

	eyelid_left.icon = eye_left.icon
	eyelid_left.icon_state = eye_left.icon_state
	eyelid_left.color = lid_color
	eyelid_left.pixel_x = eye_left.pixel_x
	eyelid_left.pixel_y = eye_left.pixel_y

	eyelid_right.icon = eye_right.icon
	eyelid_right.icon_state = eye_right.icon_state
	eyelid_right.color = lid_color
	eyelid_right.pixel_x = eye_right.pixel_x
	eyelid_right.pixel_y = eye_right.pixel_y

	eyelid_left.render_target = "*[REF(parent)]_eyelid_left"
	eyelid_right.render_target = "*[REF(parent)]_eyelid_right"

	// Светящиеся глаза не должны просвечивать сквозь закрытое веко.
	if(has_emissive_part(parent.dna?.features, "eyes"))
		eyelid_left.update_emissive_blocker(eye_left, parent)
		eyelid_right.update_emissive_blocker(eye_right, parent)
	else
		eyelid_left.update_emissive_blocker(null, parent)
		eyelid_right.update_emissive_blocker(null, parent)

	if(!eyelids_visible)
		parent.vis_contents += eyelid_left
		parent.vis_contents += eyelid_right
		eyelids_visible = TRUE

	ensure_blinking(parent)

	var/mutable_appearance/left_relay = mutable_appearance(null, layer = -BODY_LAYER + 0.1)
	left_relay.render_source = eyelid_left.render_target
	var/mutable_appearance/right_relay = mutable_appearance(null, layer = -BODY_LAYER + 0.1)
	right_relay.render_source = eyelid_right.render_target
	return list(left_relay, right_relay)

/// Источник картинки века для relay-оверлеев: сам висит в vis_contents скрытым.
/obj/effect/abstract/eyelid_effect
	name = "eyelid"
	layer = -1000
	// Глаза открыты с момента появления, даже если таймер моргания не запустится.
	alpha = 0
	vis_flags = VIS_INHERIT_DIR | VIS_INHERIT_PLANE | VIS_INHERIT_ID

/// Блокер свечения на эмиссивной плоскости: наследует прозрачность века,
/// поэтому светящиеся глаза гаснут ровно на время закрытия.
/obj/effect/abstract/eyelid_effect/proc/update_emissive_blocker(mutable_appearance/eye_overlay, atom/offset_spokesman)
	overlays.Cut()
	if(isnull(eye_overlay) || isnull(offset_spokesman))
		return
	var/mutable_appearance/blocker = new(eye_overlay)
	blocker.pixel_x = 0
	blocker.pixel_y = 0
	blocker.overlays = null
	blocker.plane = EMISSIVE_PLANE
	SET_PLANE_EXPLICIT(blocker, EMISSIVE_PLANE, offset_spokesman)
	blocker.layer = -BODY_LAYER + 0.05
	blocker.color = GLOB.em_block_color
	blocker.appearance_flags = (blocker.appearance_flags & ~KEEP_APART) | KEEP_TOGETHER | TILE_BOUND | PIXEL_SCALE
	overlays += blocker

/obj/item/organ/eyes/shrimp
	name = "compound eyes"
	ru_name = "фасеточные глаза"
	ru_name_capital = "Фасеточные глаза"
	desc = "Фасеточные глаза креветки на коротких стебельках. Лишены век; повреждение светочувствительных тканей ухудшает зрение."
	blink_animation = FALSE

/datum/body_modification/organ_eyes_shrimp
	item_type = /obj/item/organ/eyes/shrimp
	organ_policy = list(
		"base" = /obj/item/organ/eyes/shrimp,
		"modifications" = list(/datum/organ_modification/light_filter, /datum/organ_modification/reinforced),
	)

/obj/item/organ/eyes/jelly
	name = "photosensitive eyespots"
	ru_name = "фотосенсорные глазки"
	ru_name_capital = "Фотосенсорные глазки"
	desc = "Светочувствительные глазки слайма. Они расположены в глубине тела и не поддаются удалению."
	zone = BODY_ZONE_CHEST
	organ_flags = ORGAN_UNREMOVABLE
	blink_animation = FALSE

/datum/body_modification/organ_eyes_jelly
	item_type = /obj/item/organ/eyes/jelly
	organ_policy = list(
		"base" = /obj/item/organ/eyes/jelly,
		"modifications" = list(/datum/organ_modification/light_filter, /datum/organ_modification/reinforced),
	)

/obj/item/organ/eyes/roundstartslime
	name = "photosensitive eyespots"
	ru_name = "фотосенсорные глазки"
	ru_name_capital = "Фотосенсорные глазки"
	desc = "Светочувствительные глазки слайма. Они расположены в глубине тела и не поддаются удалению."
	zone = BODY_ZONE_CHEST
	organ_flags = ORGAN_UNREMOVABLE
	blink_animation = FALSE

#undef BASE_BLINKING_DELAY
#undef RAND_BLINKING_DELAY
#undef BLINK_DURATION
#undef BLINK_BURST_CHANCE

/datum/body_modification/organ_eyes_roundstartslime
	item_type = /obj/item/organ/eyes/roundstartslime
	organ_policy = list(
		"base" = /obj/item/organ/eyes/roundstartslime,
		"modifications" = list(/datum/organ_modification/light_filter, /datum/organ_modification/reinforced),
	)

/obj/item/organ/eyes/scan_damage(datum/medical_scan/scan)
	if(scan.advanced)
		if(organ_flags & ORGAN_FAILING)
			return span_alert("Зрение утрачено из-за отказа глаз.")
		if(HAS_TRAIT(owner, TRAIT_BLIND))
			return ..()
		if(damage > high_threshold)
			return span_alert("Сильное помутнение зрения.")
		if(damage > low_threshold)
			return span_alert("Помутнение зрения.")
		if(damage)
			return span_info("Зрение не нарушено повреждениями глаз.")
	return ..()

/obj/item/organ/eyes/scan_notes(datum/medical_scan/scan)
	if(!scan.advanced)
		return
	if(HAS_TRAIT(owner, TRAIT_BLIND))
		if(!(organ_flags & ORGAN_FAILING))
			return span_alert("Зрение отсутствует.")
	else if(HAS_TRAIT(owner, TRAIT_NEARSIGHT))
		return span_alert("Близорукость. Снижена чёткость дальнего зрения.")
