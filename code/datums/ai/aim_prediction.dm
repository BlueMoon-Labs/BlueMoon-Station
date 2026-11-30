// Упреждение AI-стрелков: снаряд летит туда, где цель будет к его прилёту.
//
// Скорость цели оценивается по её последним подтверждённым шагам (сигнал
// перемещения, пока она текущая цель стрелка), а не по нажатым кнопкам. Оценка
// усредняет пару последних шагов, поэтому резкий разворот сбивает упреждение и
// даёт цели шанс увернуться. Стоящая цель упреждения не получает.

/datum/ai_controller
	///Берёт ли стрелок упреждение по движущейся цели
	var/ai_aim_lead = FALSE
	///История шагов текущей цели стрельбы
	var/datum/ai_aim_tracker/aim_tracker

/datum/ai_controller/hostile_adapter
	ai_aim_lead = TRUE

/datum/ai_controller/hostile_adapter/boss
	ai_aim_lead = FALSE

/datum/ai_controller/hostile_adapter/curseblob
	ai_aim_lead = FALSE

/datum/ai_controller/hostile_adapter/floor_cluwne
	ai_aim_lead = FALSE

/datum/ai_controller/hostile_adapter/decoy_escape
	ai_aim_lead = FALSE

/datum/ai_controller/hostile_adapter/mecha_pilot
	ai_aim_lead = FALSE

/datum/ai_controller/hostile_adapter/bee
	ai_aim_lead = FALSE

/datum/ai_temperament
	///Множитель случайной ошибки упреждения. Больше = мажет сильнее.
	var/aim_error_mult = 1

/datum/ai_temperament/skittish
	aim_error_mult = 1.5

/datum/ai_temperament/bold
	aim_error_mult = 1.3

/datum/ai_temperament/cautious
	aim_error_mult = 0.7

///Трекер шагов одной цели. Ссылок на контроллер и пауна не держит: снимается
///по удалению контроллера или цели, потере цели и сам, если по ней давно не стреляли.
/datum/ai_aim_tracker
	var/atom/movable/tracked
	///Плоский список записей по AI_AIM_SAMPLE_SIZE чисел (поля AI_AIM_SAMPLE_*); старые в начале
	var/list/samples
	///Когда по цели в последний раз целились
	var/last_aim_at = 0

/datum/ai_aim_tracker/New(datum/ai_controller/owner)
	. = ..()
	RegisterSignal(owner, COMSIG_PARENT_QDELETING, PROC_REF(on_owner_deleted))

/datum/ai_aim_tracker/Destroy(force)
	stop_tracking()
	return ..()

/datum/ai_aim_tracker/proc/on_owner_deleted(datum/ai_controller/source)
	SIGNAL_HANDLER
	if(source.aim_tracker == src)
		source.aim_tracker = null
	qdel(src)

/datum/ai_aim_tracker/proc/track(atom/movable/new_target)
	if(tracked == new_target)
		return
	stop_tracking()
	tracked = new_target
	RegisterSignal(tracked, COMSIG_MOVABLE_MOVED, PROC_REF(on_tracked_moved))
	RegisterSignal(tracked, COMSIG_PARENT_QDELETING, PROC_REF(on_tracked_deleted))
	record(get_turf(tracked), world.time)

/datum/ai_aim_tracker/proc/stop_tracking()
	if(tracked)
		UnregisterSignal(tracked, list(COMSIG_MOVABLE_MOVED, COMSIG_PARENT_QDELETING))
	tracked = null
	samples = null

/datum/ai_aim_tracker/proc/on_tracked_moved(atom/movable/source)
	SIGNAL_HANDLER
	if(world.time - last_aim_at > AI_AIM_TRACK_IDLE_TIMEOUT)
		stop_tracking()
		return
	record(get_turf(source), world.time)

/datum/ai_aim_tracker/proc/on_tracked_deleted(datum/source)
	SIGNAL_HANDLER
	stop_tracking()

///Записать подтверждённую позицию. Смена z, уход в контейнер или прыжок рвут историю.
/datum/ai_aim_tracker/proc/record(turf/where, when)
	if(!where)
		samples = null
		return
	var/last = length(samples) - AI_AIM_SAMPLE_SIZE
	if(last >= 0)
		var/last_x = samples[last + AI_AIM_SAMPLE_X]
		var/last_y = samples[last + AI_AIM_SAMPLE_Y]
		if(samples[last + AI_AIM_SAMPLE_Z] != where.z || max(abs(where.x - last_x), abs(where.y - last_y)) > AI_AIM_MAX_SAMPLE_STEP)
			samples = null
		else if(last_x == where.x && last_y == where.y)
			return
	LAZYINITLIST(samples)
	samples += list(where.x, where.y, where.z, when)
	if(length(samples) > AI_AIM_HISTORY_SIZE * AI_AIM_SAMPLE_SIZE)
		samples.Cut(1, AI_AIM_SAMPLE_SIZE + 1)

///Совпадает ли последняя запись с этим тайлом
/datum/ai_aim_tracker/proc/last_sample_is(turf/where)
	var/last = length(samples) - AI_AIM_SAMPLE_SIZE
	return last >= 0 && where && samples[last + AI_AIM_SAMPLE_X] == where.x && samples[last + AI_AIM_SAMPLE_Y] == where.y && samples[last + AI_AIM_SAMPLE_Z] == where.z

///Скорость цели в тайлах за децисекунду по свежей непрерывной цепочке шагов:
///list(vx, vy) или null, если цель стоит или история протухла.
/datum/ai_aim_tracker/proc/estimate_velocity(now)
	var/count = length(samples) / AI_AIM_SAMPLE_SIZE
	if(count < 2)
		return null
	var/tip = (count - 1) * AI_AIM_SAMPLE_SIZE
	var/last_time = samples[tip + AI_AIM_SAMPLE_TIME]
	if(now - last_time > AI_AIM_STALE_TIME)
		return null
	var/base = tip
	while(base > 0 && samples[base + AI_AIM_SAMPLE_TIME] - samples[base - AI_AIM_SAMPLE_SIZE + AI_AIM_SAMPLE_TIME] <= AI_AIM_STALE_TIME)
		base -= AI_AIM_SAMPLE_SIZE
	var/elapsed = last_time - samples[base + AI_AIM_SAMPLE_TIME]
	if(base == tip || elapsed <= 0)
		return null
	return list((samples[tip + AI_AIM_SAMPLE_X] - samples[base + AI_AIM_SAMPLE_X]) / elapsed, (samples[tip + AI_AIM_SAMPLE_Y] - samples[base + AI_AIM_SAMPLE_Y]) / elapsed)

///Трекер для этой цели; заводится лениво при первом выстреле
/datum/ai_controller/proc/ai_aim_track(atom/movable/target)
	if(!aim_tracker)
		aim_tracker = new(src)
	aim_tracker.track(target)
	aim_tracker.last_aim_at = world.time
	return aim_tracker

///Можно ли этому стрелку брать упреждение. Игрок в теле моба, мегафауна,
///опт-аут профиля и неподвижные цели - мимо.
/mob/living/simple_animal/hostile/proc/ai_aim_allowed(atom/target)
	if(!ai_controller?.ai_aim_lead || GET_CLIENT(src) || ismegafauna(src))
		return FALSE
	return ismovable(target) && !QDELETED(target)

///Скорость снаряда, которым реально стреляем, в тайлах за децисекунду; 0 - хитскан или не снаряд
/mob/living/simple_animal/hostile/proc/ai_aim_projectile_speed(projectile_type)
	var/obj/item/projectile/projectile_path = projectile_type
	if(casingtype)
		var/obj/item/ammo_casing/casing_path = casingtype
		projectile_path = initial(casing_path.projectile_type)
	if(!ispath(projectile_path, /obj/item/projectile) || initial(projectile_path.hitscan))
		return 0
	var/pixels_per_second = initial(projectile_path.pixels_per_second)
	if(pixels_per_second <= 0)
		return 0
	return pixels_per_second * SSprojectiles.global_projectile_speed_multiplier / (world.icon_size * (1 SECONDS))

///Множитель выноса: случайная ошибка, раздутая или сжатая характером
/mob/living/simple_animal/hostile/proc/ai_roll_aim_error()
	var/datum/ai_temperament/temperament = ai_controller.get_temperament()
	var/error_mult = temperament.aim_error_mult
	//под огнём рука дрожит
	if(ai_controller.blackboard[BB_AI_UNDER_FIRE_UNTIL] > world.time)
		error_mult *= AI_AIM_SUPPRESSED_ERROR_MULT
	var/error = (rand() * 2 - 1) * AI_AIM_LEAD_JITTER * error_mult
	return clamp(1 + error, AI_AIM_LEAD_FACTOR_MIN, AI_AIM_LEAD_FACTOR_MAX)

///Тайл, где будет цель к прилёту снаряда, или null, если упреждать нечего
/mob/living/simple_animal/hostile/proc/ai_predict_aim_turf(atom/movable/target, projectile_type, error_factor = 1)
	var/datum/ai_aim_tracker/tracker = ai_controller?.aim_tracker
	if(!tracker || tracker.tracked != target)
		return null
	var/list/velocity = tracker.estimate_velocity(world.time)
	if(!velocity || (!velocity[1] && !velocity[2]))
		return null
	var/tiles_per_decisecond = ai_aim_projectile_speed(projectile_type)
	if(tiles_per_decisecond <= 0)
		return null
	var/turf/start_turf = get_turf(targets_from || src)
	var/turf/target_turf = get_turf(target)
	if(!start_turf || !target_turf || start_turf.z != target_turf.z)
		return null
	var/lead_x = 0
	var/lead_y = 0
	//Второй проход уточняет время полёта уже до вынесенной точки
	for(var/pass in 1 to 2)
		var/flight_time = sqrt((target_turf.x + lead_x - start_turf.x) ** 2 + (target_turf.y + lead_y - start_turf.y) ** 2) / tiles_per_decisecond
		lead_x = velocity[1] * flight_time * error_factor
		lead_y = velocity[2] * flight_time * error_factor
	var/lead_length = sqrt(lead_x ** 2 + lead_y ** 2)
	if(lead_length > AI_AIM_LEAD_MAX_TILES)
		lead_x *= AI_AIM_LEAD_MAX_TILES / lead_length
		lead_y *= AI_AIM_LEAD_MAX_TILES / lead_length
	var/turf/aim_turf = locate(clamp(round(target_turf.x + lead_x, 1), 1, world.maxx), clamp(round(target_turf.y + lead_y, 1), 1, world.maxy), target_turf.z)
	if(!aim_turf || aim_turf == target_turf || aim_turf == start_turf || aim_turf.density)
		return null
	return aim_turf

///Куда стрелять: в точку упреждения, если трасса к ней безопасна, иначе в саму цель.
///Ошибка выноса роллится на каждый снаряд, так что очередь пересчитывает упреждение.
/mob/living/simple_animal/hostile/proc/ai_choose_aim(atom/target, projectile_type, error_factor)
	if(!ai_aim_allowed(target) || ai_aim_projectile_speed(projectile_type) <= 0)
		return target
	var/datum/ai_aim_tracker/tracker = ai_controller.ai_aim_track(target)
	var/turf/target_turf = get_turf(target)
	if(!tracker.last_sample_is(target_turf))
		tracker.record(target_turf, world.time)
	if(isnull(error_factor))
		error_factor = ai_roll_aim_error()
	var/turf/aim_turf = ai_predict_aim_turf(target, projectile_type, error_factor)
	if(!aim_turf)
		return target
	//союзник или преграда на самой клетке упреждения тоже закрывают выстрел
	if(ranged_fire_lane_state(aim_turf, targets_from || src, !ranged_ignores_vision, !attack_same, TRUE) == AI_FIRE_LANE_BLOCKED)
		AI_TRACE_THROTTLED(ai_controller, "aim", "упреждение по [target] закрыто - стреляю в упор по цели")
		return target
	AI_TRACE_THROTTLED(ai_controller, "aim", "упреждение по [target]: ([aim_turf.x],[aim_turf.y]) вместо ([target_turf.x],[target_turf.y])")
	//ствол смотрит в точку выноса: внимательный игрок видит, куда метят
	face_atom(aim_turf)
	return aim_turf

///Гильза наводит снаряд по переданному атому и пишет его в original. При
///упреждении original возвращается цели: попадание по лежачей цели, лог
///стрельбы и сигналы снаряда должны видеть её, а не тайл.
/mob/living/simple_animal/hostile/proc/ai_fire_casing(obj/item/ammo_casing/casing, atom/target, atom/aim_atom, params)
	if(aim_atom == target)
		return casing.fire_casing(target, src, params, null, null, ran_zone(), 0, src)
	ai_aim_restore_target = target
	ai_aim_restore_point = aim_atom
	RegisterSignal(src, COMSIG_PROJECTILE_BEFORE_FIRE, PROC_REF(ai_restore_aim_original), override = TRUE)
	. = casing.fire_casing(aim_atom, src, params, null, null, ran_zone(), 0, src)
	UnregisterSignal(src, COMSIG_PROJECTILE_BEFORE_FIRE)
	ai_aim_restore_target = null
	ai_aim_restore_point = null

/mob/living/simple_animal/hostile
	///Цель и точка упреждения на время выстрела гильзой
	var/atom/ai_aim_restore_target
	var/atom/ai_aim_restore_point

/mob/living/simple_animal/hostile/proc/ai_restore_aim_original(datum/source, obj/item/projectile/fired, atom/original_target)
	SIGNAL_HANDLER
	if(fired.original == ai_aim_restore_point && !QDELETED(ai_aim_restore_target))
		fired.original = ai_aim_restore_target
