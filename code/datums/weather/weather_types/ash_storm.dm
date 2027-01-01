//A reference to this list is passed into area sound managers, and it's modified in a manner that preserves that reference in ash_storm.dm
GLOBAL_LIST_EMPTY(ash_storm_sounds)

#define MAXIMUM_WEATHER_SEVERITY 100
#define INVERSE_LERP(a, b, value) (((value) - (a)) / ((b) - (a)))

// Particles are rendered by attaching a particle system to a world atom that is
// carried on the client's screen through vis_contents (the same proven pattern
// as /obj/effect/synthcorrupt_particles_holder).  BYOND does not reliably render
// particle systems on bare screen atoms.
/atom/movable/screen/weather_holder
	icon = null
	appearance_flags = PIXEL_SCALE | RESET_TRANSFORM
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	screen_loc = "CENTER,CENTER"
	plane = FULLSCREEN_PLANE
	layer = FULLSCREEN_LAYER
	clear_with_screen = FALSE
	/// Клиент, на экране которого висит якорь: моб мог смениться, а снимать надо с него.
	var/client/owner_client

/atom/movable/screen/weather_holder/Destroy()
	owner_client = null
	return ..()

/obj/effect/abstract/weather_holder
	icon = null
	appearance_flags = TILE_BOUND | PIXEL_SCALE
	blocks_emissive = EMISSIVE_BLOCK_NONE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	plane = FULLSCREEN_PLANE
	layer = FULLSCREEN_LAYER

/datum/weather/particle
	parent_type = /datum/weather
	var/particles/weather/particle_type
	var/particles/weather/emissive_type

	var/min_severity = 1
	var/max_severity = MAXIMUM_WEATHER_SEVERITY
	var/severity_variation = 5
	var/optimal_severity = 70
	var/severity_cooldown = 5 SECONDS

	var/severity = 0
	var/last_severity_tick = 0
	var/wind_sign = 0

	/// assoc list: моб => список /atom/movable/screen/weather_holder (якорь и его держатели)
	var/list/particle_viewers = list()
	/// TIMER_LOOP id for particle_tick; null when inactive
	var/particle_timer_id

/datum/weather/particle/telegraph()
	. = ..()
	if(!particle_timer_id && (particle_type || emissive_type))
		particle_timer_id = addtimer(CALLBACK(src, PROC_REF(particle_tick)), 1 SECONDS, TIMER_STOPPABLE | TIMER_LOOP)

/datum/weather/particle/end()
	if(particle_timer_id)
		deltimer(particle_timer_id)
		particle_timer_id = null
	remove_all_particle_viewers()
	return ..()

/datum/weather/particle/Destroy()
	if(particle_timer_id)
		deltimer(particle_timer_id)
		particle_timer_id = null
	remove_all_particle_viewers()
	return ..()

// ---- particle tick (driven by TIMER_LOOP) --------------------------------

/datum/weather/particle/proc/particle_tick()
	if(QDELETED(src) || stage == END_STAGE)
		return
	process_particles()
	update_particle_viewers()

/datum/weather/particle/proc/process_particles()
	if(last_severity_tick + severity_cooldown > world.time)
		return
	last_severity_tick = world.time
	var/new_severity = severity
	switch(stage)
		if(STARTUP_STAGE)
			// Плавный разгон к нижней границе силы: частицы появляются сразу, но не
			// на полной плотности, а к основной фазе буря подходит уже на минимуме.
			// Прежняя формула при severity не ниже min_severity давала ОТРИЦАТЕЛЬНУЮ
			// добавку, и сила бури на старте сама себя придавливала в ноль.
			new_severity = LERP(severity, min_severity, 1 / 3)
		if(MAIN_STAGE)
			var/low = -severity_variation * clamp(INVERSE_LERP(min_severity, optimal_severity, severity), 0, 1)
			var/high = severity_variation * clamp(INVERSE_LERP(max_severity, optimal_severity, severity), 0, 1)
			new_severity += LERP(low, high, rand())
			// Нижняя граница - именно min_severity: прежний вариант ограничивал её
			// собственным значением и не держал заявленный минимум силы бури.
			new_severity = clamp(new_severity, min_severity, max_severity)
		if(WIND_DOWN_STAGE)
			new_severity += rand() * -severity_variation * 4 * max(severity / min_severity, 1)
	animate_severity(new_severity)

/datum/weather/particle/proc/animate_severity(new_severity)
	if(!wind_sign)
		wind_sign = pick(-1, 1)
	severity = clamp(new_severity, 0, max_severity)
	for(var/mob/viewer as anything in particle_viewers)
		apply_particle_severity(particle_viewers[viewer])

/// Раздаёт текущую силу бури всем эффектам одной связки: [1] - экранный якорь,
/// остальные - держатели частиц в его vis_contents.
/datum/weather/particle/proc/apply_particle_severity(list/viewer_objects)
	if(isnull(viewer_objects) || !max_severity)
		return
	var/normalized_severity = severity / max_severity
	for(var/index in 2 to viewer_objects.len)
		var/obj/effect/abstract/weather_holder/holder = viewer_objects[index]
		var/particles/weather/particle_effect = holder.particles
		if(!isnull(particle_effect))
			particle_effect.animate_severity(normalized_severity, wind_sign)

// ---- viewer management ----------------------------------------------------

/datum/weather/particle/proc/update_particle_viewers()
	if(stage == END_STAGE)
		remove_all_particle_viewers()
		return
	// Собираем зрителей, чья точка обзора стоит на открытой площадке затронутого
	// z-уровня. Пепел в помещении не рисуется: укрытие закрывает обзор, а сам пепел
	// снаружи виден через окна оверлеем тех турфов, а не экранными частицами.
	// Камеры и гость получают их там, куда действительно смотрят.
	var/list/wanted_viewers = list()
	for(var/mob/possible_viewer as anything in GLOB.player_list)
		if(can_show_particles(possible_viewer))
			wanted_viewers += possible_viewer
	// Снимаем тех, кто вышел из бури, закрыл обзор или отключил частицы.
	for(var/mob/old_viewer as anything in particle_viewers)
		if(!(old_viewer in wanted_viewers))
			remove_particle_viewer(old_viewer)
	// Добавляем новых зрителей.
	for(var/mob/new_viewer as anything in wanted_viewers)
		if(!(new_viewer in particle_viewers))
			add_particle_viewer(new_viewer)

/// Показывать ли частицы этому мобу: игрок не отключил их в префах, а точка
/// обзора (глаз клиента - тело, госта или камера) стоит на открытой площадке,
/// которую буря действительно задевает. Укрытие частицы не пропускает: область
/// проверяется та же, что и у урона, поэтому пепел не сыплется поверх интерьера.
/datum/weather/particle/proc/can_show_particles(mob/viewer)
	var/client/viewer_client = viewer?.client
	if(isnull(viewer_client))
		return FALSE
	// Преф гасит только визуал: урон, звуки и предупреждения бури остаются.
	if(!viewer_client.prefs?.ash_storm_particles)
		return FALSE
	var/turf/viewer_turf = get_turf(viewer_client.eye || viewer)
	if(isnull(viewer_turf))
		return FALSE
	if(!(viewer_turf.z in impacted_z_levels))
		return FALSE
	return viewer_turf.loc in impacted_areas

/datum/weather/particle/proc/add_particle_viewer(mob/viewer)
	if(isnull(viewer?.client))
		return
	// viewer_objects[1] is always the screen anchor; the following entries are
	// the world particle holders attached to it through vis_contents.
	var/list/viewer_objects = list()
	var/atom/movable/screen/weather_holder/anchor = new()
	viewer_objects += anchor
	if(particle_type)
		var/obj/effect/abstract/weather_holder/holder = new(anchor)
		holder.particles = new particle_type()
		anchor.vis_contents += holder
		viewer_objects += holder
	if(emissive_type)
		var/obj/effect/abstract/weather_holder/holder = new(anchor)
		holder.particles = new emissive_type()
		holder.layer = FULLSCREEN_LAYER + 0.1
		anchor.vis_contents += holder
		viewer_objects += holder
	viewer.client.screen += anchor
	anchor.owner_client = viewer.client
	particle_viewers[viewer] = viewer_objects
	// Новый зритель обязан увидеть бурю сразу, а не ждать следующего пересчёта силы.
	apply_particle_severity(viewer_objects)

/// Пересобирает частицы у одного клиента: после смены префа, глаза или стадии бури.
/datum/weather/particle/proc/update_particle_viewer(client/viewer_client)
	if(isnull(viewer_client))
		return
	var/mob/viewer = viewer_client.mob
	if(!isnull(viewer))
		remove_particle_viewer(viewer)
	if(stage == END_STAGE || isnull(viewer))
		return
	if(can_show_particles(viewer))
		add_particle_viewer(viewer)

/datum/weather/particle/proc/remove_particle_viewer(mob/viewer)
	var/list/viewer_objects = particle_viewers[viewer]
	if(isnull(viewer_objects))
		return
	var/atom/movable/screen/weather_holder/anchor = viewer_objects[1]
	for(var/index in 2 to viewer_objects.len)
		var/obj/effect/abstract/weather_holder/holder = viewer_objects[index]
		if(anchor)
			anchor.vis_contents -= holder
		qdel(holder)
	// Якорь снимаем с того клиента, которому его выдали: моб мог смениться или уйти в логаут.
	if(anchor?.owner_client)
		anchor.owner_client.screen -= anchor
	if(anchor)
		qdel(anchor)
	particle_viewers -= viewer

/datum/weather/particle/proc/remove_all_particle_viewers()
	for(var/mob/viewer as anything in particle_viewers)
		remove_particle_viewer(viewer)
	particle_viewers = list()

// ---------------------------------------------------------------------------
// Base weather particle system
// ---------------------------------------------------------------------------
/particles/weather
	spawning = 0
	width = 800
	height = 800
	count = 8000

	lifespan = 30 SECONDS
	fade = 1 SECONDS
	fadein = 0.5 SECONDS

	/// Increase in speed per tick
	var/wind_strength = 0
	/// Minimum number of spawned particles per tick for easing
	var/min_spawn = 0
	/// Maximum amount of spawned particles at full strength
	var/max_spawn = 0

/particles/weather/proc/animate_severity(severity, wind_sign)
	if(severity <= 0)
		spawning = 0
		return
	var/wind = wind_strength * severity * wind_sign
	spawning = LERP(min_spawn, max_spawn, severity)
	if(islist(gravity) && length(gravity))
		gravity[1] = wind
	else
		gravity = list(wind)

// ---------------------------------------------------------------------------
// Ash-storm particles
// ---------------------------------------------------------------------------

/particles/weather/ash_storm
	icon = 'icons/effects/particles/smoke.dmi'
	icon_state = list("chill_1" = 4, "chill_2" = 3, "chill_3" = 2)
	position = generator("box", list(-510, -256, 0), list(400, 512, 0))
	grow = list(-0.01, -0.01)
	gravity = list(0, -7, 0.5)
	drift = generator("box", list(-1, -1, 0), list(1, 0, 0))
	friction = 0.3
	min_spawn = 20
	max_spawn = 400
	wind_strength = 16
	spin = generator("num", -5, 5)
	var/gravity_power = -12

/particles/weather/ash_storm/animate_severity(severity, wind_sign)
	. = ..()
	if(length(gravity) > 1)
		gravity[2] = gravity_power * severity
	else
		gravity = list(length(gravity) ? gravity[1] : 0, gravity_power * severity, 0.5)

/particles/weather/ash_storm/embers
	icon = 'icons/effects/particles/generic.dmi'
	icon_state = list("dot" = 4, "cross" = 2, "curl" = 1)
	color = LIGHT_COLOR_FIRE
	min_spawn = 10
	max_spawn = 80

/particles/weather/ash_storm/emberfall
	min_spawn = 20
	max_spawn = 200
	wind_strength = 3
	gravity_power = -2

/particles/weather/ash_storm/embers/emberfall
	min_spawn = 20
	max_spawn = 200
	wind_strength = 3
	gravity_power = -2

// ---------------------------------------------------------------------------
// Ash storm datum
//
// parent_type is set to /datum/weather/particle so that the ash_storm inherits
// the particle framework while keeping the /datum/weather/ash_storm path
// unchanged (required by the unit test and all external references).
// ---------------------------------------------------------------------------

/datum/weather/ash_storm
	parent_type = /datum/weather/particle
	parallax_profile = "planet_embers_storm"
	name = "ash storm"
	desc = "Сильный атмосферный шторм поднимает пепел с поверхности планеты и разносит его по всей территории, нанося сильный огненный урон незащищенным."

	particle_type = /particles/weather/ash_storm
	emissive_type = /particles/weather/ash_storm/embers

	min_severity = 60
	optimal_severity = 80
	wind_sign = -1 // Always blows left to sync with the animated overlays

	telegraph_message = "<span class='boldwarning'>Жуткий Вой поднялся по округе. Облака горящего пепла застилают горизонт. Ищите Убежище!</span>"
	telegraph_duration = 300
	telegraph_overlay = "light_ash"

	weather_message = "<span class='userdanger'><i>Тлеющие облака раскаленного пепла вздымаются вокруг вас! Ищите Укрытие!</i></span>"
	weather_duration_lower = 600
	weather_duration_upper = 1200
	weather_overlay = "ash_storm"

	end_message = "<span class='boldannounce'>Пронзительный ветер сдувает остатки пепла и стихает до своего обычного шепота. Теперь выходить из Укрытия можно; должно быть, уже безопасно!</span>"
	end_duration = 300
	end_overlay = "light_ash"

	// Урон бури получают только турфы из impacted_areas (открытые площадки на
	// затронутом z): укрытия, руины и прочие помещения защищают. Экранные частицы
	// живут по тому же правилу и в помещении не рисуются - укрытие их гасит.
	area_type = /area
	protect_indoors = TRUE
	target_trait = ZTRAIT_ASHSTORM

	immunity_type = TRAIT_ASHSTORM_IMMUNE

	probability = 90

	barometer_predictable = TRUE
	var/list/weak_sounds = list()
	var/list/strong_sounds = list()

	/// Chance per particle_tick (≈ 1 s) to strike with lightning during MAIN_STAGE.
	/// NovaSector scales strikes by impacted turf count; over a 60-120 s storm this
	/// yields a visible strike roughly every few seconds.
	var/thunder_chance = 0.2
	/// Color applied to the thunderbolt visual
	var/thunder_color = "#7a0000"

// ---- sound management (unit-test contract) ---------------------------------

/datum/weather/ash_storm/telegraph()
	var/list/eligible_areas = list()
	for(var/z in impacted_z_levels)
		var/list/on_z = SSmapping.areas_in_z["[z]"]
		if(on_z)
			eligible_areas |= on_z
	for(var/area/place as anything in eligible_areas)
		if(place.outdoors)
			weak_sounds[place] = /datum/looping_sound/weak_outside_ashstorm
			strong_sounds[place] = /datum/looping_sound/active_outside_ashstorm
		else
			weak_sounds[place] = /datum/looping_sound/weak_inside_ashstorm
			strong_sounds[place] = /datum/looping_sound/active_inside_ashstorm
		CHECK_TICK

	//We modify this list instead of setting it to weak/strong sounds in order to preserve things that hold a reference to it
	//It's essentially a playlist for a bunch of components that chose what sound to loop based on the area a player is in
	GLOB.ash_storm_sounds += weak_sounds
	return ..()

/datum/weather/ash_storm/start()
	GLOB.ash_storm_sounds -= weak_sounds
	GLOB.ash_storm_sounds += strong_sounds
	return ..()

/datum/weather/ash_storm/wind_down()
	GLOB.ash_storm_sounds -= strong_sounds
	GLOB.ash_storm_sounds += weak_sounds
	return ..()

/datum/weather/ash_storm/end()
	GLOB.ash_storm_sounds -= weak_sounds
	for(var/turf/open/floor/plating/asteroid/basalt/basalt as anything in GLOB.dug_up_basalt)
		if(!(basalt.loc in impacted_areas) || !(basalt.z in impacted_z_levels))
			continue
		basalt.refill_dug()
	return ..()

// ---- immunity & damage -----------------------------------------------------

/datum/weather/ash_storm/proc/is_ash_immune(atom/L)
	while(L && !isturf(L))
		if(ismecha(L))
			return TRUE
		if(ishuman(L))
			var/mob/living/carbon/human/H = L
			if(H.easy_thermal_protection() >= FIRE_IMMUNITY_MAX_TEMP_PROTECT)
				return TRUE
		L = L.loc
	return FALSE

/datum/weather/ash_storm/weather_act(mob/living/L)
	if(is_ash_immune(L))
		return
	if(is_species(L, /datum/species/lizard/ashwalker) || HAS_TRAIT(L, TRAIT_ASHRESISTANCE))
		if(L.getStaminaLoss() < (STAMINA_CRIT - 40))
			L.adjustStaminaLoss(4)
		return
	L.adjustFireLoss(4)

// ---- thunder --------------------------------------------------------------

/datum/weather/ash_storm/particle_tick()
	. = ..()
	if(!aesthetic && stage == MAIN_STAGE && prob(thunder_chance * 100))
		thunder_act()

/datum/weather/ash_storm/proc/thunder_act()
	if(!length(impacted_areas))
		return
	var/area/picked_area = pick(impacted_areas)
	var/list/candidate_turfs = list()
	for(var/turf/open/possible in picked_area.contents)
		if(possible.z in impacted_z_levels)
			candidate_turfs += possible
			if(length(candidate_turfs) >= 200)
				break
	if(!length(candidate_turfs))
		return
	var/turf/strike_target = pick(candidate_turfs)

	strike_target.flash_lighting_fx(_range = 7, _power = 2, _color = thunder_color, _duration = 1 SECONDS)
	playsound(strike_target, 'sound/magic/lightningbolt.ogg', 100, extrarange = 10, falloff_distance = 10)
	strike_target.visible_message(span_danger("A thunderbolt strikes [strike_target]!"))
	new /obj/effect/hotspot(strike_target)

	for(var/mob/living/hit_mob in strike_target.contents)
		to_chat(hit_mob, span_userdanger("You've been struck by lightning!"))
		hit_mob.electrocute_act(50, "thunder", flags = SHOCK_TESLA | SHOCK_NOGLOVES)

	for(var/obj/item/stack/ore/hit_ore in strike_target.contents)
		if(QDELETED(hit_ore))
			continue
		hit_ore.fire_act(30000)

// ---------------------------------------------------------------------------
// Emberfalls are the result of an ash storm passing by close to the playable
// area of lavaland.  They have a 10% chance to trigger in place of an ash storm.
// ---------------------------------------------------------------------------

/datum/weather/ash_storm/emberfall
	name = "emberfall"
	desc = "Проходящая пепельная буря покрывает местность безобидными угольками."

	particle_type = /particles/weather/ash_storm/emberfall
	emissive_type = /particles/weather/ash_storm/embers/emberfall

	weather_message = "<span class='notice'>Гладкий пепел осыпается вокруг вас, как гротескный снег. Шторм, кажется, прошел мимо...</span>"
	weather_overlay = "light_ash"

	end_message = "<span class='notice'>Падение пепла замедляется и останавливается. Еще один слой затвердевшей сажи на базальте под вашими ногами.</span>"
	end_sound = null

	aesthetic = TRUE

	probability = 10

#undef MAXIMUM_WEATHER_SEVERITY
#undef INVERSE_LERP
