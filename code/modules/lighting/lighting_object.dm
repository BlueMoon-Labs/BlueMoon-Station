/atom/movable/lighting_object
	icon = LIGHTING_ICON
	icon_state = null
	plane = LIGHTING_PLANE
	layer = LIGHTING_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM
	anchored = TRUE
	rad_flags = RAD_NO_CONTAMINATE
	// color ставится в New() ПОСЛЕ ..(), а не типовым дефолтом. Типовой дефолт цвета
	// проходит через /atom/Initialize -> `if(color) add_atom_colour(...)`, а тот заводит
	// каждому инстансу личный atom_colours на четыре слота с личной копией этой самой
	// двадцатиэлементной матрицы внутри. Читать atom_colours у объекта освещения некому:
	// update() пишет color напрямую, мимо системы приоритетов. При четверти миллиона
	// объектов на мир это 344 Б на штуку впустую. У tg по той же причине color = null.

	///whether we are already in the SSlighting.objects_queue list
	var/needs_update = FALSE

	///the turf that our light is applied to
	var/turf/affected_turf

	// Двенадцати поканальных prev_* здесь больше нет. Они держали предыдущее значение
	// каждого канала ради гейта "ничего визуально не изменилось", но гейт сравнивал СУММУ
	// двенадцати abs-дельт с LIGHTING_ROUND_VALUE = 1/32, а углы округляются к той же 1/32
	// (lighting_corner.dm:140-148): один шаг сетки на одном канале уже даёт ровно порог, а
	// смена яркости угла двигает все три его канала разом. Контраст зоны только УВЕЛИЧИВАЕТ
	// значения (1 / 1.1 / 1.15), так что пройти под порог мог разве что одноканальный свет
	// на углу с тремя непрозрачными соседями - и то на разницу, которой не видно. За это
	// платилось три ступени блока переменных (16.2 Б * 12) на 256 761 объект прода, около
	// 50 МБ из 4094 потолка, плюс 34 арифметические операции в самом горячем проке света
	// на КАЖДЫЙ апдейт. См. lighting_object_var_diet.dm.

	/// Общий буфер матрицы: Rust возвращает числовой список, а BYOND копирует его при присвоении color.
	var/static/list/shared_color_buffer = list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1)

	// Fast skip for turfs that stay dark — avoids ALL corner reads, shadow, profile, and matrix work
	var/prev_was_dark = FALSE

	/// TRUE только у объекта на ГРАНИЦЕ зон - у него профиль усреднён с соседями и лежит в
	/// blended_* ниже. У всех остальных профиль равен профилю собственной зоны и на объекте
	/// не хранится: четыре записи на 256 761 объект прода это ступень блока переменных,
	/// то есть 16.6 МБ, а разыменование affected_turf.loc в апдейте не стоит ничего.
	/// Ставится и снимается ТОЛЬКО под условием - безусловная запись FALSE поверх FALSE в
	/// BYOND всё равно занимает слот (см. reference_byond_instance_var_block_model).
	var/blend_is_local = FALSE

	// Cached blended area profile — заполняется ТОЛЬКО при blend_is_local, см. выше
	var/blended_temperature = 0
	var/blended_contrast = 1
	var/blended_contact_shadow = 1
	var/blended_ambient = AMBIENT_LIGHT_DEFAULT

/atom/movable/lighting_object/New(turf/source)
	// Объект лежит на турфе (loc = source) и в vis_contents турфа не дублируется.
	// loc обязателен: у nullspace-атома, видимого только через vis_contents, animate() цвета
	// до клиентов не доезжает, и зоны застревают в устаревшей тьме до пересинка турфа.
	// Дубль в vis_contents SendMaps осматривал второй раз на каждом тайле обзора каждого
	// клиента: без него вызов на клиента дешевле на четверть. Сквозь openspace свет нижнего
	// этажа виден и так - турф в vis_contents показывает своё содержимое.
	// Обходы contents от служебного атома огорожены точечно: onShuttleMove() no-op,
	// скип в фотозахвате, блэклист радиации. Каноническое создание - new(turf).
	..()
	// Начальная матрица - полностью освещённая белая, чтобы первый animate() интерполировал
	// от неё, а не от пустого цвета. Ставится здесь, а не типовым дефолтом: см. комментарий
	// у объявления типа.
	color = LIGHTING_BASE_MATRIX
	if(!isturf(source))
		qdel(src, force=TRUE)
		stack_trace("a lighting object was assigned to [source], a non turf! ")
		return

	affected_turf = source
	if (affected_turf.lighting_object)
		qdel(affected_turf.lighting_object, force = TRUE)
		stack_trace("a lighting object was assigned to a turf that already had a lighting object!")

	affected_turf.lighting_object = src
	affected_turf.set_lighting_luminosity(0)

	if(SSlighting.init_in_progress)
		// During init, collect space turfs for batch processing (deduped via assoc list)
		for(var/turf/open/space/space_tile in RANGE_TURFS(1, affected_turf))
			GLOB.lighting_deferred_starlight[space_tile] = TRUE
	else if(GLOB.lighting_defer_active)
		// Перелёт шаттла: соседей поставит в очередь звёздного света сама стыковка после переноса.
		GLOB.lighting_deferred_starlight += affected_turf
	else
		for(var/turf/open/space/space_tile in RANGE_TURFS(1, affected_turf))
			space_tile.update_starlight()

	// Compute blended area profile from this turf + cardinal neighbors for soft zone transitions
	calculate_area_blend()

	needs_update = TRUE
	GLOB.lighting_update_objects += src

/atom/movable/lighting_object/Destroy(force)
	if (!force)
		return QDEL_HINT_LETMELIVE
	// Remove from queues and detach from the turf BEFORE we fire the animation cancel.
	needs_update = FALSE
	GLOB.lighting_update_objects -= src
	GLOB.lighting_update_blends -= src
	if (isturf(affected_turf))
		// Турф отвязываем только если он всё ещё наш: у призрака из переработанной резервации
		// affected_turf уже занят свежим оверлеем нового жильца - гасить его состояние нельзя
		if (affected_turf.lighting_object == src)
			affected_turf.lighting_object = null
			affected_turf.set_lighting_luminosity(1)
	affected_turf = null
	// Cancel any in-progress animation to release BYOND's internal reference that prevents GC.
	// ANIMATION_END_NOW alone is a no-op — BYOND only runs the "end current" path when there is a
	// real animate() call to queue. time=0 immediately completes the stub animation so the last
	// internal ref BYOND holds on the atom is released.
	// Animate a var that NO other animate() on this atom ever touches (alpha) — update() only
	// animates color, so the "new target == current target" short-circuit BYOND uses for fresh
	// LIGHTING_DARK_MATRIX vs in-flight-to-LIGHTING_DARK_MATRIX cannot apply here.
	animate(src, alpha = 0, time = 0, flags = ANIMATION_END_NOW)
	. = ..()
	// Мимо очереди GC, кроме выборки, см. LIGHTING_GC_QUEUE_SAMPLE.
	var/static/gc_sample_counter = 0
	gc_sample_counter = (gc_sample_counter + 1) % LIGHTING_GC_QUEUE_SAMPLE
	if(gc_sample_counter)
		return QDEL_HINT_IWILLGC

/// Computes blended area lighting profile by averaging this turf's area with 4 cardinal neighbors.
/// Produces soft transitions at zone boundaries instead of hard color jumps.
/atom/movable/lighting_object/proc/calculate_area_blend()
	if(!affected_turf)
		return
	prev_was_dark = FALSE
	var/area/center_area = affected_turf.loc
	var/turf/n_turf = get_step(affected_turf, NORTH)
	var/turf/s_turf = get_step(affected_turf, SOUTH)
	var/turf/e_turf = get_step(affected_turf, EAST)
	var/turf/w_turf = get_step(affected_turf, WEST)
	// Fast path: all cardinal neighbors belong to the same area — skip averaging
	if((!n_turf || n_turf.loc == center_area) && (!s_turf || s_turf.loc == center_area) && \
	   (!e_turf || e_turf.loc == center_area) && (!w_turf || w_turf.loc == center_area))
		// Профиль равен профилю собственной зоны - копировать его на объект незачем,
		// update() прочитает его через affected_turf.loc. Снимаем флаг только если он был:
		// объект, ни разу не побывавший на границе, не должен платить за эту переменную.
		if(blend_is_local)
			blend_is_local = FALSE
		return
	// Slow path: area boundary — average with neighbors for soft transitions
	var/total_temp = center_area.light_temperature
	var/total_contrast = center_area.light_contrast
	var/total_contact = center_area.contact_shadow_multiplier
	var/total_ambient = center_area.ambient_light
	var/count = 1
	var/area/neighbor_area
	if(n_turf)
		neighbor_area = n_turf.loc
		total_temp += neighbor_area.light_temperature
		total_contrast += neighbor_area.light_contrast
		total_contact += neighbor_area.contact_shadow_multiplier
		total_ambient += neighbor_area.ambient_light
		count++
	if(s_turf)
		neighbor_area = s_turf.loc
		total_temp += neighbor_area.light_temperature
		total_contrast += neighbor_area.light_contrast
		total_contact += neighbor_area.contact_shadow_multiplier
		total_ambient += neighbor_area.ambient_light
		count++
	if(e_turf)
		neighbor_area = e_turf.loc
		total_temp += neighbor_area.light_temperature
		total_contrast += neighbor_area.light_contrast
		total_contact += neighbor_area.contact_shadow_multiplier
		total_ambient += neighbor_area.ambient_light
		count++
	if(w_turf)
		neighbor_area = w_turf.loc
		total_temp += neighbor_area.light_temperature
		total_contrast += neighbor_area.light_contrast
		total_contact += neighbor_area.contact_shadow_multiplier
		total_ambient += neighbor_area.ambient_light
		count++
	blended_temperature = total_temp / count
	blended_contrast = total_contrast / count
	blended_contact_shadow = total_contact / count
	blended_ambient = total_ambient / count
	blend_is_local = TRUE

/atom/movable/lighting_object/proc/update(animate_time = LIGHTING_ANIMATE_TIME, use_animate = TRUE)
	if(GLOB.nightshift_animate_override && world.time < GLOB.nightshift_animate_until)
		animate_time = GLOB.nightshift_animate_override
	// To the future coder who sees this and thinks
	// "Why didn't he just use a loop?"
	// Well my man, it's because the loop performed like shit.
	// And there's no way to improve it because
	// without a loop you can make the list all at once which is the fastest you're gonna get.
	// Oh it's also shorter line wise.
	// Including with these comments.
	var/static/datum/lighting_corner/dummy/dummy_lighting_corner = new

	var/datum/lighting_corner/red_corner = affected_turf.lc_bottomleft || dummy_lighting_corner
	var/datum/lighting_corner/green_corner = affected_turf.lc_bottomright || dummy_lighting_corner
	var/datum/lighting_corner/blue_corner = affected_turf.lc_topleft || dummy_lighting_corner
	var/datum/lighting_corner/alpha_corner = affected_turf.lc_topright || dummy_lighting_corner

	// Fast skip: if this turf was dark last update and all corners are still dark,
	// skip ALL 12 corner value reads, shadow calculation, profile, epsilon, and matrix work
	if(prev_was_dark)
		if(red_corner.cache_mx <= LIGHTING_SOFT_THRESHOLD \
			&& green_corner.cache_mx <= LIGHTING_SOFT_THRESHOLD \
			&& blue_corner.cache_mx <= LIGHTING_SOFT_THRESHOLD \
			&& alpha_corner.cache_mx <= LIGHTING_SOFT_THRESHOLD)
			return

	var/max = max(red_corner.cache_mx, green_corner.cache_mx, blue_corner.cache_mx, alpha_corner.cache_mx)

	// Профиль зоны. У объекта на границе он усреднён и лежит на нём самом; у всех
	// остальных - это профиль собственной зоны, и читается он отсюда, а не с объекта:
	// хранить его на четверти миллиона объектов дороже, чем один раз разыменовать loc.
	var/area/profile_area = blend_is_local ? null : affected_turf.loc
	var/profile_contact_shadow = profile_area ? profile_area.contact_shadow_multiplier : blended_contact_shadow
	var/profile_contrast = profile_area ? profile_area.light_contrast : blended_contrast
	var/profile_temperature = profile_area ? profile_area.light_temperature : blended_temperature
	var/profile_ambient = profile_area ? profile_area.ambient_light : blended_ambient

	// Rust применит контактные тени и профиль к этим числовым значениям.
	var/contact_str = CONTACT_SHADOW_STRENGTH * profile_contact_shadow
	var/_rsc = red_corner.shadow_sqrt_cache
	var/_gsc = green_corner.shadow_sqrt_cache
	var/_bsc = blue_corner.shadow_sqrt_cache
	var/_asc = alpha_corner.shadow_sqrt_cache

	#if LIGHTING_SOFT_THRESHOLD != 0
	var/set_luminosity = max > LIGHTING_SOFT_THRESHOLD
	#else
	// Because of floating points, it won't even be a flat 0.
	// This number is mostly arbitrary.
	var/set_luminosity = max > 1e-6
	#endif

	if(affected_turf.luminosity != set_luminosity)
		affected_turf.set_lighting_luminosity(set_luminosity)
	prev_was_dark = !set_luminosity

	affected_turf.cached_lumcount = null

	// Rust получает только числа: ссылки на турф, смена luminosity и анимация остаются в DM.
	var/list/matrix_request = list(
		"set_luminosity" = set_luminosity,
		"red_r" = red_corner.cache_r,
		"red_g" = red_corner.cache_g,
		"red_b" = red_corner.cache_b,
		"green_r" = green_corner.cache_r,
		"green_g" = green_corner.cache_g,
		"green_b" = green_corner.cache_b,
		"blue_r" = blue_corner.cache_r,
		"blue_g" = blue_corner.cache_g,
		"blue_b" = blue_corner.cache_b,
		"alpha_r" = alpha_corner.cache_r,
		"alpha_g" = alpha_corner.cache_g,
		"alpha_b" = alpha_corner.cache_b,
		"red_shadow" = _rsc,
		"green_shadow" = _gsc,
		"blue_shadow" = _bsc,
		"alpha_shadow" = _asc,
		"contact_strength" = contact_str,
		"profile_contrast" = profile_contrast,
		"profile_temperature" = profile_temperature,
		"profile_ambient" = profile_ambient,
		"shadow_tint_factor" = SHADOW_TINT_FACTOR,
		"shadow_tint_threshold" = SHADOW_TINT_THRESHOLD,
		"matrix_round" = LIGHTING_MATRIX_ROUND_VALUE,
	)
	var/list/matrix_response = json_decode(rustg_lighting_matrix(json_encode(matrix_request)))
	if(!islist(matrix_response) || !islist(matrix_response["matrix"]) || length(matrix_response["matrix"]) != 20)
		CRASH("Rust lighting returned invalid matrix")
	var/list/rust_matrix = matrix_response["matrix"]
	for(var/matrix_index in 1 to 20)
		shared_color_buffer[matrix_index] = rust_matrix[matrix_index]
	var/list/new_color = shared_color_buffer

	if(!use_animate || animate_time <= LIGHTING_ANIMATE_TIME_FAST)
		color = new_color
	else
		animate(src, color = new_color, time = animate_time)
