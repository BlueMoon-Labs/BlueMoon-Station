#define HERETIC_FX_GRIP_INK "#c9404f"
#define HERETIC_FX_HOLY_INK "#fff3c4"
#define HERETIC_FX_HOLD_FADE_IN (0.3 SECONDS)
#define HERETIC_FX_HOLD_FADE_OUT (0.5 SECONDS)
#define HERETIC_FX_HOLD_PARTICLES 8
#define HERETIC_FX_HOLD_SPAWNING 0.25
#define HERETIC_FX_HOLD_SPREAD 9
#define HERETIC_FX_HOLD_FEET_LOW -15
#define HERETIC_FX_HOLD_FEET_HIGH -8
#define HERETIC_FX_HOLD_DRIFT 0.4
#define HERETIC_FX_HOLD_RISE 1.2
#define HERETIC_FX_QUIET_VOLUME 20
#define HERETIC_FX_HOLD_VOLUME 30
#define HERETIC_FX_EVENT_VOLUME 45
#define HERETIC_FX_LOUD_VOLUME 55
#define HERETIC_FX_CRAFT_PULSE (0.8 SECONDS)
#define HERETIC_FX_CRAFT_BURST (0.1 SECONDS)
#define HERETIC_FX_DISPEL_PULSE (0.6 SECONDS)
#define HERETIC_FX_SHAKE_PULSE (0.5 SECONDS)
#define HERETIC_FX_FLASH_RANGE 2
#define HERETIC_FX_FLASH_POWER 1.5
#define HERETIC_FX_FLASH_TIME (0.4 SECONDS)
#define HERETIC_FX_SEAM_WIDTH 0.12
#define HERETIC_FX_SEAM_HEIGHT 0.45
#define HERETIC_FX_SEAM_TAIL (0.3 SECONDS)
#define HERETIC_FX_SEAM_ALPHA 220
#define HERETIC_FX_RIFT_OPEN (0.35 SECONDS)
#define HERETIC_FX_RIFT_CLOSE (0.45 SECONDS)
#define HERETIC_FX_PULL_MIN (0.4 SECONDS)
#define HERETIC_FX_PULL_RADIUS 48
#define HERETIC_FX_PULL_ARMS 5
#define HERETIC_FX_PULL_SWIRL 0.5
#define HERETIC_FX_VANISH_TIME (0.4 SECONDS)
#define HERETIC_FX_VANISH_SQUEEZE 0.1
#define HERETIC_FX_VANISH_STRETCH 1.25
#define HERETIC_FX_STEP_OUT (0.9 SECONDS)
#define HERETIC_FX_GHOST_ALPHA 190
#define HERETIC_FX_QUAKE_RADIUS 3
#define HERETIC_FX_QUAKE_STRENGTH 0.6
#define HERETIC_FX_QUAKE_TIME (0.4 SECONDS)
#define HERETIC_FX_TEAR_SHAKE 2
#define HERETIC_FX_TEAR_STEP (0.15 SECONDS)
#define HERETIC_FX_TEAR_STAGES 3
#define HERETIC_FX_TEAR_STAGE_VOLUME 12
#define HERETIC_FX_WARNING_BLINK (0.5 SECONDS)
#define HERETIC_FX_WARNING_ALPHA 110
#define HERETIC_FX_GRIP_TIME (0.5 SECONDS)
#define HERETIC_FX_GRIP_SPRITE (1.75 SECONDS)
#define HERETIC_FX_REFUSAL_PULSE (0.4 SECONDS)
#define HERETIC_FX_REFUSAL_QUAKE (0.3 SECONDS)
#define HERETIC_FX_REFUSAL_SPRITE (0.7 SECONDS)
#define HERETIC_FX_REFUSAL_SPRAY 180
#define HERETIC_FX_LARGE_OFFSET -16
#define HERETIC_FX_BREACH_POWER 3
#define HERETIC_FX_OUTLINE_THIN 1
#define HERETIC_FX_OUTLINE_WIDE 2
#define HERETIC_FX_GATHER_CLOSE 1
#define HERETIC_FX_GATHER_RADIUS 2
#define HERETIC_FX_FLASH_NEAR 1
#define HERETIC_FX_QUAKE_SELF 0
#define HERETIC_FX_QUAKE_HIT 1
#define HERETIC_FX_FIZZLE_COOLDOWN (2 SECONDS)
#define HERETIC_FX_FIZZLE_PULSE (0.3 SECONDS)

/// Звук из набора пути в Мансусе: deposit, warning, hit, escape, step, pickup.
/proc/heretic_fx_theme_sound(path_id, key)
	var/list/theme = GLOB.heretic_mansus_themes[path_id]
	return theme?[key]

/// Метка захвата -> свой звук защёлкивания; остальные захваты звучат ударом своего пути.
GLOBAL_LIST_INIT(heretic_capture_latch_sounds, list(
	"ash_shroud" = 'modular_bluemoon/sound/heretic/capture/ash_latch.ogg',
	"sand" ='modular_bluemoon/sound/heretic/capture/sand_latch.ogg',
	"cosmic" = 'modular_bluemoon/sound/heretic/capture/cosmic_latch.ogg',
	"lock" = 'modular_bluemoon/sound/heretic/capture/lock_latch.ogg',
	"rust_roots" = 'modular_bluemoon/sound/heretic/capture/rust_latch.ogg',
	"tide" ='modular_bluemoon/sound/heretic/capture/tide_latch.ogg',
	"spirit_hold" = 'modular_bluemoon/sound/heretic/capture/spirit_latch.ogg',
	"glass" = 'modular_bluemoon/sound/heretic/capture/glass_latch.ogg',
	"moon" = 'modular_bluemoon/sound/heretic/capture/moon_latch.ogg',
	"flesh_latch" = 'modular_bluemoon/sound/heretic/capture/flesh_latch.ogg',
	"echo" = 'modular_bluemoon/sound/heretic/capture/echo_latch.ogg',
	"blood" = 'modular_bluemoon/sound/heretic/capture/blood_latch.ogg',
	"blade_throat" = 'modular_bluemoon/sound/heretic/capture/throat_latch.ogg',
	"blade_oath" = 'modular_bluemoon/sound/heretic/capture/oath_latch.ogg',
	"wax" = 'modular_bluemoon/sound/heretic/capture/wax_latch.ogg',
	"void_prison" = 'modular_bluemoon/sound/heretic/capture/void_latch.ogg',
	"dance_invite" = 'modular_bluemoon/sound/heretic/capture/dance_latch.ogg',
	"dance_lead" = 'modular_bluemoon/sound/heretic/capture/dance_latch.ogg',
	"dance_partner" = 'modular_bluemoon/sound/heretic/capture/dance_latch.ogg',
	"dusk_grip" = 'modular_bluemoon/sound/heretic/capture/dusk_latch.ogg',
	"hammer_nail" = 'modular_bluemoon/sound/heretic/capture/hammer_latch.ogg',
	"lead_named" = 'modular_bluemoon/sound/heretic/capture/lead_latch.ogg',
	"plague_fever" = 'modular_bluemoon/sound/heretic/capture/plague_latch.ogg',
))

/// Метка захвата по источнику удержания: у сна-захвата это метка усыпившего захвата.
/proc/heretic_fx_capture_id(source)
	if(!istext(source))
		return null
	if(findtext(source, "\[0x") == 1)
		var/datum/status_effect/heretic_capture_knockout/knockout = locate(source)
		return istype(knockout) ? knockout.capture_id : null
	return source

/proc/heretic_fx_latch_sound(source)
	var/capture_id = heretic_fx_capture_id(source)
	return istext(capture_id) ? GLOB.heretic_capture_latch_sounds[capture_id] : null

/// Частицы пути для мелких событий или null.
/proc/heretic_fx_particles(path_id)
	var/datum/heretic_path/path = GLOB.heretic_paths[path_id]
	return path?.vfx_particles

/// Путь захвата: по метке «путь_...», по знанию усыпившего захвата или по изнанке, куда цель увели.
/proc/heretic_fx_capture_path(mob/living/victim, source)
	if(istext(source))
		if(findtext(source, "\[0x") == 1)
			var/datum/status_effect/heretic_capture_knockout/knockout = locate(source)
			if(istype(knockout))
				var/datum/eldritch_knowledge/knowledge = knockout.knowledge_ref?.resolve()
				return knowledge?.route
		for(var/path_id in GLOB.heretic_paths)
			if(findtext(source, lowertext(path_id)) == 1)
				return path_id
	for(var/datum/heretic_pocket/pocket as anything in GLOB.heretic_pockets)
		if(pocket.active && pocket.victim == victim)
			return pocket.owner?.selected_path
	return null

// Ремесло: тихая вспышка на помеченном объекте и рассеивание нулевым жезлом.

/proc/heretic_craft_placed_fx(atom/crafted, datum/eldritch_knowledge/owner)
	if(QDELETED(crafted))
		return
	var/path_id = owner?.route
	heretic_vfx_pulse(crafted, heretic_path_ink(path_id), HERETIC_FX_OUTLINE_THIN, HERETIC_FX_CRAFT_PULSE)
	var/particles_type = heretic_fx_particles(path_id)
	if(particles_type && heretic_vfx_watched(crafted))
		heretic_vfx_burst(crafted, particles_type, HERETIC_FX_CRAFT_BURST)
	var/deposit = heretic_fx_theme_sound(path_id, "deposit")
	if(deposit)
		playsound(crafted, deposit, HERETIC_FX_QUIET_VOLUME, TRUE, SILENCED_SOUND_EXTRARANGE)

/proc/heretic_craft_dispel_fx(atom/crafted, datum/eldritch_knowledge/owner)
	if(QDELETED(crafted))
		return
	heretic_vfx_pulse(crafted, HERETIC_FX_HOLY_INK, HERETIC_FX_OUTLINE_WIDE, HERETIC_FX_DISPEL_PULSE)
	heretic_vfx_flash(crafted, HERETIC_FX_HOLY_INK, HERETIC_FX_FLASH_RANGE, HERETIC_FX_FLASH_POWER, HERETIC_FX_FLASH_TIME)
	var/particles_type = heretic_fx_particles(owner?.route)
	if(particles_type)
		heretic_vfx_burst(crafted, particles_type)
	playsound(crafted, 'sound/magic/Teleport_diss.ogg', HERETIC_FX_EVENT_VOLUME, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)

// Захват: пока хоть один захват держит цель, у её ног лужа Мансуса, щупальца в чернилах пути и частицы пути.

/mob/living
	var/obj/effect/abstract/heretic_capture_mark/front/heretic_capture_mark

/proc/heretic_capture_hold_fx(mob/living/victim, source)
	if(QDELETED(victim))
		return null
	if(victim.heretic_capture_mark)
		return victim.heretic_capture_mark
	var/path_id = heretic_fx_capture_path(victim, source)
	var/obj/effect/abstract/heretic_capture_mark/front/mark = new(null, victim, path_id)
	if(QDELETED(mark))
		return null
	victim.heretic_capture_mark = mark
	var/latch = heretic_fx_latch_sound(source)
	var/grip_sound = latch || heretic_fx_theme_sound(path_id, "hit")
	if(grip_sound && isturf(victim.loc))
		playsound(victim, grip_sound, latch ? HERETIC_FX_EVENT_VOLUME : HERETIC_FX_HOLD_VOLUME, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	return mark

/proc/heretic_capture_unhold_fx(mob/living/victim)
	victim?.heretic_capture_mark?.fade_out()

/// Цель растолкали: хватка вспыхивает и рвётся, дальше метка гаснет вместе с захватом.
/proc/heretic_capture_shaken_fx(mob/living/helper, mob/living/victim)
	if(QDELETED(victim))
		return
	var/obj/effect/abstract/heretic_capture_mark/front/mark = victim.heretic_capture_mark
	heretic_vfx_pulse(victim, mark?.ink || HERETIC_FX_GRIP_INK, HERETIC_FX_OUTLINE_WIDE, HERETIC_FX_SHAKE_PULSE)
	var/particles_type = heretic_fx_particles(mark?.path_id)
	if(particles_type)
		heretic_vfx_burst(victim, particles_type)
	playsound(victim, 'sound/magic/Repulse.ogg', HERETIC_FX_EVENT_VOLUME, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)

/// Слой метки в vis_contents цели: не ложится вместе с ней и не перекрашивается её цветом.
/// Иконка 32x16 - нижняя половина тайла, BYOND кладёт её от левого нижнего угла.
/obj/effect/abstract/heretic_capture_mark
	icon = 'modular_bluemoon/icons/obj/heretic_capture.dmi'
	icon_state = "hold_back"
	layer = FLOAT_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	appearance_flags = RESET_COLOR | RESET_TRANSFORM | PIXEL_SCALE
	vis_flags = VIS_INHERIT_PLANE | VIS_UNDERLAY
	var/datum/weakref/host_ref
	var/path_id
	var/ink

/obj/effect/abstract/heretic_capture_mark/Initialize(mapload, mob/living/host, new_path_id)
	. = ..()
	if(QDELETED(host))
		return INITIALIZE_HINT_QDEL
	path_id = new_path_id
	ink = path_id ? heretic_path_ink(path_id) : HERETIC_FX_GRIP_INK
	var/mutable_appearance/edge = mutable_appearance(icon, "[icon_state]_glow")
	edge.color = ink
	add_overlay(edge)
	add_floor_overlay(emissive_appearance(icon, "[icon_state]_glow", offset_spokesman = src))
	host_ref = WEAKREF(host)
	host.add_vis_on_floor(src)
	alpha = 0
	animate(src, alpha = 255, time = HERETIC_FX_HOLD_FADE_IN, easing = SINE_EASING | EASE_OUT)

/obj/effect/abstract/heretic_capture_mark/Destroy()
	var/mob/living/host = host_ref?.resolve()
	if(host)
		host.vis_contents -= src
	host_ref = null
	return ..()

/obj/effect/abstract/heretic_capture_mark/front
	icon_state = "hold_front"
	vis_flags = VIS_INHERIT_PLANE | VIS_INHERIT_DIR
	var/obj/effect/abstract/heretic_capture_mark/back
	var/fading = FALSE
	/// Щупальца у всех путей одни, путь отличают его частицы у ног.
	var/obj/effect/abstract/heretic_particle_holder/accent

/obj/effect/abstract/heretic_capture_mark/front/Initialize(mapload, mob/living/host, new_path_id)
	. = ..()
	if(. == INITIALIZE_HINT_QDEL)
		return
	back = new(null, host, new_path_id)
	add_path_accent(heretic_fx_particles(new_path_id))
	RegisterSignal(host, COMSIG_PARENT_QDELETING, PROC_REF(on_host_deleted))

/obj/effect/abstract/heretic_capture_mark/front/proc/add_path_accent(particles_type)
	if(!particles_type)
		return
	accent = new(null, particles_type, FALSE)
	if(QDELETED(accent))
		accent = null
		return
	var/particles/flow = accent.particles
	flow.count = HERETIC_FX_HOLD_PARTICLES
	flow.spawning = HERETIC_FX_HOLD_SPAWNING
	flow.position = generator("box", list(-HERETIC_FX_HOLD_SPREAD, HERETIC_FX_HOLD_FEET_LOW, 0), list(HERETIC_FX_HOLD_SPREAD, HERETIC_FX_HOLD_FEET_HIGH, 0))
	flow.velocity = generator("box", list(-HERETIC_FX_HOLD_DRIFT, 0, 0), list(HERETIC_FX_HOLD_DRIFT, HERETIC_FX_HOLD_RISE, 0))
	vis_contents += accent

/obj/effect/abstract/heretic_capture_mark/front/proc/on_host_deleted(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/// Щупальца отпускают за HERETIC_FX_HOLD_FADE_OUT; новый захват в это время рисует свою метку.
/obj/effect/abstract/heretic_capture_mark/front/proc/fade_out()
	var/mob/living/host = host_ref?.resolve()
	if(host?.heretic_capture_mark == src)
		host.heretic_capture_mark = null
	if(fading || QDELETED(src))
		return
	fading = TRUE
	animate(src, alpha = 0, time = HERETIC_FX_HOLD_FADE_OUT, easing = SINE_EASING | EASE_IN)
	if(accent?.particles)
		accent.particles.spawning = 0
	if(back)
		animate(back, alpha = 0, time = HERETIC_FX_HOLD_FADE_OUT, easing = SINE_EASING | EASE_IN)
	QDEL_IN(src, HERETIC_FX_HOLD_FADE_OUT)

/obj/effect/abstract/heretic_capture_mark/front/Destroy()
	var/mob/living/host = host_ref?.resolve()
	if(host)
		UnregisterSignal(host, COMSIG_PARENT_QDELETING)
		if(host.heretic_capture_mark == src)
			host.heretic_capture_mark = null
	QDEL_NULL(back)
	vis_contents -= accent
	QDEL_NULL(accent)
	return ..()

// Изнанка: шов перед уводом, разрыв открывается и схлопывается, выход к своему месту.

/// Стейт разрыва с кромкой в чернилах пути поверх и свечением в темноте.
/proc/heretic_rift_show(atom/movable/rift, state, ink)
	rift.icon_state = state
	rift.cut_overlays()
	var/mutable_appearance/edge = mutable_appearance(rift.icon, "[state]_glow")
	edge.color = ink
	rift.add_overlay(edge)
	rift.add_overlay(emissive_appearance(rift.icon, "[state]_glow", offset_spokesman = rift))

/obj/effect/heretic_pocket_rift/proc/settle()
	heretic_rift_show(src, rift_state, heretic_path_ink(pocket?.owner?.selected_path))

/// Копия разрыва изнанки на клетке: раскрывается из щели за open_time и стягивается к концу жизни; без open_time схлопывается своей анимацией.
/obj/effect/temp_visual/heretic_vfx/pocket_seam
	icon = 'modular_bluemoon/icons/obj/heretic_pocket_rift.dmi'
	icon_state = "rift"
	layer = BELOW_MOB_LAYER

/obj/effect/temp_visual/heretic_vfx/pocket_seam/Initialize(mapload, ink, lifetime = HERETIC_FX_STEP_OUT, open_time = HERETIC_FX_RIFT_OPEN, peak_alpha = 255)
	duration = lifetime
	. = ..()
	open_time = clamp(open_time, 0, lifetime)
	heretic_rift_show(src, open_time ? "rift" : "rift_close", ink)
	if(!open_time)
		alpha = peak_alpha
		return
	var/matrix/slit = matrix(HERETIC_FX_SEAM_WIDTH, 0, 0, 0, HERETIC_FX_SEAM_HEIGHT, 0)
	transform = slit
	alpha = 0
	animate(src, transform = matrix(), alpha = peak_alpha, time = open_time, easing = BACK_EASING | EASE_OUT)
	animate(transform = slit, alpha = 0, time = lifetime - open_time, easing = SINE_EASING | EASE_IN)

/// Телеграф увода: у цели прорезается шов, чернила пути стягиваются к ней, издалека тянется нить еретика.
/proc/heretic_pocket_pull_fx(mob/living/user, mob/living/victim, turf/entry, pull_time, path_id)
	var/turf/place = get_turf(victim)
	if(!place)
		return
	var/ink = heretic_path_ink(path_id)
	playsound(place, 'modular_bluemoon/sound/heretic/capture/pocket_pull.ogg', HERETIC_FX_EVENT_VOLUME, TRUE)
	heretic_vfx_pulse(victim, ink, HERETIC_FX_OUTLINE_WIDE, max(pull_time, HERETIC_FX_PULL_MIN))
	if(path_id == PATH_DANCE)
		playsound(place, 'modular_bluemoon/sound/heretic/dance/door.ogg', HERETIC_FX_EVENT_VOLUME, TRUE)
		new /obj/effect/temp_visual/heretic_dance/ribbons(place)
	if(pull_time <= 0)
		return
	new /obj/effect/temp_visual/heretic_vfx/pocket_seam(entry || place, ink, pull_time + HERETIC_FX_SEAM_TAIL, pull_time, HERETIC_FX_SEAM_ALPHA)
	heretic_vfx_gather(place, ink, HERETIC_FX_GATHER_RADIUS, pull_time)
	var/particles_type = heretic_fx_particles(path_id)
	if(particles_type && heretic_vfx_watched(place))
		heretic_vfx_converge(place, particles_type, HERETIC_FX_PULL_RADIUS, pull_time, pull_time / 2, HERETIC_FX_PULL_ARMS, HERETIC_FX_PULL_SWIRL)
	if(user && get_dist(user, victim) > 1)
		var/obj/effect/temp_visual/heretic_vfx/thread/thread = heretic_vfx_thread(user, victim, ink, pull_time)
		thread?.grow(pull_time / 2)
		heretic_vfx_pulse(user, ink, HERETIC_FX_OUTLINE_THIN, pull_time)

/// Уходящие в изнанку сплющиваются в щель и втягиваются к разрыву.
/proc/heretic_pocket_vanish_fx(list/travellers, turf/entry, path_id)
	var/list/tint = heretic_vfx_ink_tint(heretic_path_ink(path_id))
	for(var/mob/living/traveller as anything in travellers)
		var/turf/from = get_turf(traveller)
		if(!from)
			continue
		var/obj/effect/temp_visual/heretic_vfx/ghost/ghost = heretic_vfx_ghost(traveller, from, tint, HERETIC_FX_VANISH_TIME, TRUE)
		if(!ghost)
			continue
		ghost.alpha = ghost.model_share(HERETIC_FX_GHOST_ALPHA)
		var/matrix/squeezed = matrix(ghost.transform)
		squeezed.Scale(HERETIC_FX_VANISH_SQUEEZE, HERETIC_FX_VANISH_STRETCH)
		var/shift_x = entry && entry.z == from.z ? (entry.x - from.x) * world.icon_size : 0
		var/shift_y = entry && entry.z == from.z ? (entry.y - from.y) * world.icon_size : 0
		animate(ghost, transform = squeezed, alpha = 0, pixel_x = ghost.pixel_x + shift_x, pixel_y = ghost.pixel_y + shift_y, time = HERETIC_FX_VANISH_TIME, easing = QUAD_EASING | EASE_IN)

/// Разрыв распахивается из щели со вспышкой и выбросом частиц пути; изнутри звучит вход в изнанку.
/proc/heretic_pocket_rift_open_fx(obj/effect/heretic_pocket_rift/rift, path_id)
	var/ink = heretic_path_ink(path_id)
	heretic_rift_show(rift, "[rift.rift_state]_open", ink)
	addtimer(CALLBACK(rift, TYPE_PROC_REF(/obj/effect/heretic_pocket_rift, settle)), HERETIC_FX_RIFT_OPEN)
	var/turf/place = get_turf(rift)
	if(!place)
		return
	heretic_vfx_flash(place, ink, HERETIC_FX_FLASH_RANGE, HERETIC_FX_FLASH_POWER, HERETIC_FX_FLASH_TIME)
	var/particles_type = heretic_fx_particles(path_id)
	if(particles_type && heretic_vfx_watched(place))
		heretic_vfx_burst(place, particles_type)
	var/inside = istype(rift, /obj/effect/heretic_pocket_rift/inner)
	playsound(place, inside ? 'modular_bluemoon/sound/heretic/capture/pocket_enter.ogg' : 'modular_bluemoon/sound/heretic/capture/pocket_open.ogg', HERETIC_FX_LOUD_VOLUME, TRUE)

/// Удалённый разрыв оставляет копию, которая стягивается в щель.
/proc/heretic_pocket_rift_close_fx(obj/effect/heretic_pocket_rift/rift, path_id)
	var/turf/place = get_turf(rift)
	if(!place)
		return
	new /obj/effect/temp_visual/heretic_vfx/pocket_seam(place, heretic_path_ink(path_id), HERETIC_FX_RIFT_CLOSE, 0)
	var/particles_type = heretic_fx_particles(path_id)
	if(particles_type && heretic_vfx_watched(place))
		heretic_vfx_burst(place, particles_type)

/// Изнанка истончается: оба разрыва мигают до конца, снаружи и внутри слышно предупреждение пути.
/proc/heretic_pocket_warning_fx(datum/heretic_pocket/pocket)
	var/warning = heretic_fx_theme_sound(pocket?.owner?.selected_path, "warning")
	for(var/obj/effect/heretic_pocket_rift/rift as anything in list(pocket?.rift, pocket?.inner_rift))
		if(QDELETED(rift))
			continue
		var/blinks = max(1, round(HERETIC_POCKET_WARNING / (HERETIC_FX_WARNING_BLINK * 2)))
		animate(rift, alpha = HERETIC_FX_WARNING_ALPHA, time = HERETIC_FX_WARNING_BLINK, loop = blinks, easing = SINE_EASING)
		animate(alpha = 255, time = HERETIC_FX_WARNING_BLINK, easing = SINE_EASING)
		if(warning)
			playsound(rift, warning, HERETIC_FX_EVENT_VOLUME, TRUE)
	if(pocket?.inner_rift)
		heretic_vfx_quake(pocket.inner_rift, HERETIC_FX_QUAKE_RADIUS, HERETIC_FX_QUAKE_STRENGTH, HERETIC_FX_QUAKE_TIME)

/// Разрыв рвут руками: кромка дрожит всё время попытки, треск нарастает к её концу.
/proc/heretic_pocket_tear_fx(obj/effect/heretic_pocket_rift/rift, tear_time)
	if(QDELETED(rift))
		return
	var/shakes = max(1, round(tear_time / (HERETIC_FX_TEAR_STEP * 3)))
	animate(rift, pixel_x = HERETIC_FX_TEAR_SHAKE, time = HERETIC_FX_TEAR_STEP, loop = shakes)
	animate(pixel_x = -HERETIC_FX_TEAR_SHAKE, time = HERETIC_FX_TEAR_STEP)
	animate(pixel_x = 0, time = HERETIC_FX_TEAR_STEP)
	deltimer(rift.tear_crackle_timer)
	rift.tear_crackle(1, tear_time / HERETIC_FX_TEAR_STAGES)

/obj/effect/heretic_pocket_rift/proc/tear_crackle(stage, step)
	tear_crackle_timer = null
	playsound(src, 'modular_bluemoon/sound/heretic/capture/pocket_tear.ogg', HERETIC_FX_QUIET_VOLUME + stage * HERETIC_FX_TEAR_STAGE_VOLUME, TRUE)
	if(stage < HERETIC_FX_TEAR_STAGES)
		tear_crackle_timer = addtimer(CALLBACK(src, PROC_REF(tear_crackle), stage + 1, step), step, TIMER_STOPPABLE)

/proc/heretic_pocket_tear_stop_fx(obj/effect/heretic_pocket_rift/rift)
	if(QDELETED(rift))
		return
	animate(rift, pixel_x = 0, time = HERETIC_FX_TEAR_STEP)
	deltimer(rift.tear_crackle_timer)
	rift.tear_crackle_timer = null

/// Разрыв закрыли святыней или разорвали руками: вспышка у разрыва, всех рядом встряхивает.
/proc/heretic_pocket_breach_fx(obj/effect/heretic_pocket_rift/rift, holy = FALSE)
	var/turf/place = get_turf(rift)
	if(!place)
		return
	heretic_vfx_flash(place, holy ? HERETIC_FX_HOLY_INK : heretic_path_ink(rift.pocket?.owner?.selected_path), HERETIC_FX_FLASH_RANGE, HERETIC_FX_BREACH_POWER, HERETIC_FX_FLASH_TIME)
	heretic_vfx_quake(place, HERETIC_FX_QUAKE_RADIUS, HERETIC_FX_QUAKE_STRENGTH, HERETIC_FX_QUAKE_TIME)
	if(holy)
		playsound(place, 'modular_bluemoon/sound/heretic/capture/pocket_seal.ogg', HERETIC_FX_LOUD_VOLUME, TRUE)

/// Изнанка схлопывается: у входа слышен провал внутрь себя.
/proc/heretic_pocket_collapse_fx(turf/exit)
	if(exit)
		playsound(exit, 'modular_bluemoon/sound/heretic/capture/pocket_collapse.ogg', HERETIC_FX_LOUD_VOLUME, TRUE)

/// Выход из изнанки: воздух расходится щелью, фигура проступает из неё, ремесло пути рядом отзывается.
/proc/heretic_pocket_exit_fx(mob/living/traveller, turf/landing, path_id)
	landing ||= get_turf(traveller)
	if(!landing)
		return
	var/ink = heretic_path_ink(path_id)
	new /obj/effect/temp_visual/heretic_vfx/pocket_seam(landing, ink)
	var/obj/effect/temp_visual/heretic_vfx/ghost/ghost = heretic_vfx_ghost(traveller, landing, heretic_vfx_ink_tint(ink), HERETIC_FX_STEP_OUT, TRUE)
	if(ghost)
		var/matrix/natural = matrix(ghost.transform)
		var/matrix/slit = matrix(natural)
		slit.Scale(HERETIC_FX_VANISH_SQUEEZE, HERETIC_FX_VANISH_STRETCH)
		ghost.transform = slit
		ghost.alpha = 0
		animate(ghost, transform = natural, alpha = ghost.model_share(HERETIC_FX_GHOST_ALPHA), time = HERETIC_FX_STEP_OUT / 3, easing = CUBIC_EASING | EASE_OUT)
		animate(alpha = 0, time = HERETIC_FX_STEP_OUT * 2 / 3, easing = SINE_EASING | EASE_IN)
	heretic_vfx_flash(landing, ink, HERETIC_FX_FLASH_RANGE, HERETIC_FX_FLASH_POWER, HERETIC_FX_FLASH_TIME)
	var/particles_type = heretic_fx_particles(path_id)
	if(particles_type && heretic_vfx_watched(landing))
		heretic_vfx_burst(landing, particles_type)
	playsound(landing, 'modular_bluemoon/sound/heretic/capture/pocket_exit.ogg', HERETIC_FX_LOUD_VOLUME, TRUE)
	for(var/atom/nearby as anything in range(1, landing))
		if(nearby.GetComponent(/datum/component/heretic_craft))
			heretic_vfx_pulse(nearby, ink, HERETIC_FX_OUTLINE_WIDE, HERETIC_FX_STEP_OUT)

/// Вещи и цель выпадают у входа схлопнувшейся изнанки.
/proc/heretic_pocket_drop_fx(turf/exit, path_id)
	if(!exit || !heretic_vfx_watched(exit))
		return
	var/particles_type = heretic_fx_particles(path_id)
	if(particles_type)
		heretic_vfx_burst(exit, particles_type)
	heretic_vfx_flash(exit, heretic_path_ink(path_id), HERETIC_FX_FLASH_RANGE, HERETIC_FX_FLASH_POWER, HERETIC_FX_FLASH_TIME)

// Отдача механик, которые подключаются одной строкой.

/// Сердце прижимает цель к полу: удар сердца, из тёмной лужи под ней смыкаются когти и пульсируют в такт. Вызывать при наложении прижатия.
/proc/heretic_door_grip_fx(mob/living/victim)
	var/turf/place = get_turf(victim)
	if(!place)
		return
	playsound(place, 'modular_bluemoon/sound/heretic/capture/heart_grip.ogg', HERETIC_FX_LOUD_VOLUME, TRUE)
	heretic_vfx_gather(place, HERETIC_FX_GRIP_INK, HERETIC_FX_GATHER_RADIUS, HERETIC_FX_GRIP_TIME)
	heretic_vfx_pulse(victim, HERETIC_FX_GRIP_INK, HERETIC_FX_OUTLINE_WIDE, HERETIC_FX_GRIP_TIME)
	new /obj/effect/temp_visual/heretic_large_fx/door_grip(place)
	heretic_vfx_quake(place, HERETIC_FX_QUAKE_SELF, HERETIC_FX_QUAKE_HIT, HERETIC_FX_GRIP_TIME)

/// Невидимый клинок бьёт отказавшегося от дуэли плашмя сверху: свист, шлепок стали, искры.
/proc/heretic_blade_refusal_fx(mob/living/target)
	var/turf/place = get_turf(target)
	if(!place)
		return
	var/ink = heretic_path_ink(PATH_BLADE, TRUE)
	new /obj/effect/temp_visual/heretic_large_fx/blade_refusal(place)
	heretic_vfx_spray(place, /particles/heretic_ascension/blade/sparks, HERETIC_FX_REFUSAL_SPRAY)
	heretic_vfx_flash(place, ink, HERETIC_FX_FLASH_NEAR, HERETIC_FX_FLASH_POWER, HERETIC_FX_FLASH_TIME)
	heretic_vfx_pulse(target, ink, HERETIC_FX_OUTLINE_WIDE, HERETIC_FX_REFUSAL_PULSE)
	heretic_vfx_quake(place, HERETIC_FX_QUAKE_SELF, HERETIC_FX_QUAKE_HIT, HERETIC_FX_REFUSAL_QUAKE)
	playsound(place, 'modular_bluemoon/sound/heretic/capture/blade_refusal.ogg', HERETIC_FX_LOUD_VOLUME, TRUE)

/// Разовая анимация 64x64 вокруг клетки; маска _glow светится в темноте.
/obj/effect/temp_visual/heretic_large_fx
	icon = 'modular_bluemoon/icons/obj/heretic_capture_large.dmi'
	randomdir = FALSE
	pixel_x = HERETIC_FX_LARGE_OFFSET
	pixel_y = HERETIC_FX_LARGE_OFFSET

/obj/effect/temp_visual/heretic_large_fx/Initialize(mapload)
	. = ..()
	add_overlay(emissive_appearance(icon, "[icon_state]_glow", offset_spokesman = src))

/// Когти из лужи под прижатой целью.
/obj/effect/temp_visual/heretic_large_fx/door_grip
	icon_state = "door_grip"
	layer = BELOW_MOB_LAYER
	duration = HERETIC_FX_GRIP_SPRITE

/// Клинок плашмя падает на голову цели: низ холста совпадает с клеткой.
/obj/effect/temp_visual/heretic_large_fx/blade_refusal
	icon_state = "blade_refusal"
	layer = ABOVE_MOB_LAYER
	pixel_y = 0
	duration = HERETIC_FX_REFUSAL_SPRITE

/// Замах к горлу: кольцо в стальных чернилах сжимается на цели, пока клинок идёт к ней.
/proc/heretic_blade_throat_fx(mob/living/victim, telegraph)
	var/ink = heretic_path_ink(PATH_BLADE, TRUE)
	heretic_vfx_gather(victim, ink, HERETIC_FX_GATHER_CLOSE, telegraph)
	heretic_vfx_pulse(victim, ink, HERETIC_FX_OUTLINE_THIN, telegraph)

/// Кукла тает: над рукой еретика капает воск, у цели шипит пар и шепчет кукла.
/proc/heretic_wax_melt_fx(mob/living/model, mob/living/caster)
	if(!QDELETED(caster))
		heretic_vfx_pulse(caster, heretic_path_ink(PATH_WAX, TRUE), HERETIC_FX_OUTLINE_THIN, HERETIC_WAX_PUPPET_SLEEP_CHANNEL)
		heretic_vfx_burst(caster, /particles/heretic_ascension/wax/drip)
	if(!QDELETED(model))
		heretic_wax_heat_cue(model)

/obj/effect/proc_holder/spell
	COOLDOWN_DECLARE(heretic_fizzle_cooldown)

/// Заклинание не сложилось под оглушением или в оковах: знаки пути гаснут у рук, видно и слышно рядом.
/obj/effect/proc_holder/spell/proc/heretic_fizzle_fx(mob/living/user)
	if(!isliving(user) || !COOLDOWN_FINISHED(src, heretic_fizzle_cooldown))
		return
	COOLDOWN_START(src, heretic_fizzle_cooldown, HERETIC_FX_FIZZLE_COOLDOWN)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/path_id = heretic?.selected_path
	heretic_vfx_pulse(user, heretic_path_ink(path_id), HERETIC_FX_OUTLINE_THIN, HERETIC_FX_FIZZLE_PULSE)
	var/particles_type = heretic_fx_particles(path_id)
	if(particles_type && heretic_vfx_watched(user))
		heretic_vfx_burst(user, particles_type, HERETIC_FX_CRAFT_BURST)
	playsound(user, 'sound/effects/light_flicker.ogg', HERETIC_FX_HOLD_VOLUME, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	user.balloon_alert(user, "знаки гаснут")

#undef HERETIC_FX_GRIP_INK
#undef HERETIC_FX_HOLY_INK
#undef HERETIC_FX_HOLD_FADE_IN
#undef HERETIC_FX_HOLD_FADE_OUT
#undef HERETIC_FX_HOLD_PARTICLES
#undef HERETIC_FX_HOLD_SPAWNING
#undef HERETIC_FX_HOLD_SPREAD
#undef HERETIC_FX_HOLD_FEET_LOW
#undef HERETIC_FX_HOLD_FEET_HIGH
#undef HERETIC_FX_HOLD_DRIFT
#undef HERETIC_FX_HOLD_RISE
#undef HERETIC_FX_QUIET_VOLUME
#undef HERETIC_FX_HOLD_VOLUME
#undef HERETIC_FX_EVENT_VOLUME
#undef HERETIC_FX_LOUD_VOLUME
#undef HERETIC_FX_CRAFT_PULSE
#undef HERETIC_FX_CRAFT_BURST
#undef HERETIC_FX_DISPEL_PULSE
#undef HERETIC_FX_SHAKE_PULSE
#undef HERETIC_FX_FLASH_RANGE
#undef HERETIC_FX_FLASH_POWER
#undef HERETIC_FX_FLASH_TIME
#undef HERETIC_FX_SEAM_WIDTH
#undef HERETIC_FX_SEAM_HEIGHT
#undef HERETIC_FX_SEAM_TAIL
#undef HERETIC_FX_SEAM_ALPHA
#undef HERETIC_FX_RIFT_OPEN
#undef HERETIC_FX_RIFT_CLOSE
#undef HERETIC_FX_PULL_MIN
#undef HERETIC_FX_PULL_RADIUS
#undef HERETIC_FX_PULL_ARMS
#undef HERETIC_FX_PULL_SWIRL
#undef HERETIC_FX_VANISH_TIME
#undef HERETIC_FX_VANISH_SQUEEZE
#undef HERETIC_FX_VANISH_STRETCH
#undef HERETIC_FX_STEP_OUT
#undef HERETIC_FX_GHOST_ALPHA
#undef HERETIC_FX_QUAKE_RADIUS
#undef HERETIC_FX_QUAKE_STRENGTH
#undef HERETIC_FX_QUAKE_TIME
#undef HERETIC_FX_TEAR_SHAKE
#undef HERETIC_FX_TEAR_STEP
#undef HERETIC_FX_TEAR_STAGES
#undef HERETIC_FX_TEAR_STAGE_VOLUME
#undef HERETIC_FX_WARNING_BLINK
#undef HERETIC_FX_WARNING_ALPHA
#undef HERETIC_FX_GRIP_TIME
#undef HERETIC_FX_GRIP_SPRITE
#undef HERETIC_FX_REFUSAL_PULSE
#undef HERETIC_FX_REFUSAL_QUAKE
#undef HERETIC_FX_REFUSAL_SPRITE
#undef HERETIC_FX_REFUSAL_SPRAY
#undef HERETIC_FX_LARGE_OFFSET
#undef HERETIC_FX_BREACH_POWER
#undef HERETIC_FX_OUTLINE_THIN
#undef HERETIC_FX_OUTLINE_WIDE
#undef HERETIC_FX_GATHER_CLOSE
#undef HERETIC_FX_GATHER_RADIUS
#undef HERETIC_FX_FLASH_NEAR
#undef HERETIC_FX_QUAKE_SELF
#undef HERETIC_FX_QUAKE_HIT
#undef HERETIC_FX_FIZZLE_COOLDOWN
#undef HERETIC_FX_FIZZLE_PULSE
