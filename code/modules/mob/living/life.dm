///Фаеров подряд, которые бакет держит моба на z-уровне без клиентов или вне мира.
///Горящий моб из бакета исключён явно.
#define LIFE_EMPTY_Z_SKIP_FIRES 4
///Каденс Life живого моба вдали от игроков, в фаерах SSmobs (4 фаера = 8 секунд).
#define LIFE_FAR_ALIVE_CADENCE 4
///Каденс Life трупа вдали от игроков, в фаерах SSmobs (15 фаеров = 30 секунд).
#define LIFE_FAR_DEAD_CADENCE 15
///Каденс Life трупа рядом с игроком, в фаерах SSmobs.
#define LIFE_NEAR_DEAD_CADENCE 4
///Ближайший times_fired строго больше current, на котором (fire + phase) % cadence == 0.
///Корректен только когда сам current НЕ кратен каденсу - то есть в ветке пропуска.
#define LIFE_NEXT_DUE_FIRE(current, phase, cadence) ((current) + ((cadence) - (((current) + (phase)) % (cadence))))

/**
  * Called by SSmobs at an interval of 2 seconds.
  * Splits off into PhysicalLife() and BiologicalLife(). Override those instead of this.
  */
/mob/living/proc/Life(seconds, times_fired)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(src)) // моб qdel-нут посреди фаера SSmobs, но currentrun ещё держит хардреф
		return

	// Фаеры, которые бакет пропустил мимо Life() целиком, для учёта долга времени
	// ничем не отличаются от фаеров, на которых Life() зашёл и сразу вышел.
	// Считается до выхода по mob_transforming, иначе долгая трансформация
	// раздула бы долг так, будто моба всё это время держал бакет.
	var/fires_elapsed = life_last_fire ? max(1, times_fired - life_last_fire) : 1
	life_last_fire = times_fired
	var/skipped_seconds = seconds * fires_elapsed
	// Бронь снимается на каждом входе: ветки троттла ниже выставят её заново, а
	// клиентские и ближние мобы останутся с нулём - им положен каждый фаер.
	life_next_fire = 0

	if(mob_transforming)
		return

	// BLUEMOON OPTIMIZATION: throttle clientless mobs far from players.
	// Троттл СОХРАНЯЕТ игровое время: пропущенные секунды копятся в
	// life_time_debt и доезжают следующим обработанным тиком, а ленивые фазовые
	// бакеты размазывают дальних мобов по тикам вместо синхронного залпа
	// каждый N-й фаер (залп давал p95 ~50мс при медиане ~4мс).
	if(!client)
		var/turf/our_turf = get_turf(src)
		if(!our_turf)
			// Вне мира (loc == null) наблюдаемого Life нет, и огонь тут не трогаем:
			// handle_fire() читает loc.return_air(), а loc пуст.
			if(registered_z && !audiovisual_redirect)
				update_z(null)
			life_next_fire = times_fired + LIFE_EMPTY_Z_SKIP_FIRES
			return
		var/list/clients_on_z = SSmobs.clients_by_zlevel
		if((!active_without_players || stat == DEAD) && islist(clients_on_z) && our_turf.z <= length(clients_on_z))
			if(!length(clients_on_z[our_turf.z]))
				// No players on this Z-level: skip everything except fire
				if(on_fire)
					handle_fire()
				else
					life_next_fire = times_fired + LIFE_EMPTY_Z_SKIP_FIRES
				return
			// Lever 4: memoize proximity (TTL 2 fires); the throttle only acts on
			// the result every 4th/15th fire, so hitting the grid every fire for
			// hundreds of clientless mobs was pure overhead.
			var/nearby_player = has_nearby_player_cached(times_fired)
			// Players on Z-level but none nearby: stagger processing
			if(!nearby_player && !should_bypass_life_throttle())
				if(stat == DEAD)
					// Dead far from players: process once per 30 sec
					if((times_fired + life_stagger_phase) % LIFE_FAR_DEAD_CADENCE != 0)
						life_time_debt += skipped_seconds
						life_next_fire = LIFE_NEXT_DUE_FIRE(times_fired, life_stagger_phase, LIFE_FAR_DEAD_CADENCE)
						return
					if(fires_elapsed > 1) //фаеры, съеденные бакетом, тоже игровое время
						life_time_debt += seconds * (fires_elapsed - 1)
					var/dead_seconds = seconds + life_time_debt
					life_time_debt = 0
					life_next_fire = times_fired + LIFE_FAR_DEAD_CADENCE
					BiologicalLife(dead_seconds, times_fired)
					return
				// Alive far from players: process once per 8 sec
				if((times_fired + life_stagger_phase) % LIFE_FAR_ALIVE_CADENCE != 0)
					life_time_debt += skipped_seconds
					life_next_fire = LIFE_NEXT_DUE_FIRE(times_fired, life_stagger_phase, LIFE_FAR_ALIVE_CADENCE)
					return
				// Фаер настал - бронируем следующий сразу. Иначе SSmobs звал бы
				// Life() и на промежуточных фаерах, только чтобы тот ушёл в
				// бакет: 2 вызова из 4 вместо одного.
				life_next_fire = times_fired + LIFE_FAR_ALIVE_CADENCE
			// Lever 1: a corpse NEAR a player - slow decay cadence (organs/rot/
			// disease are slow; defib and the zombie organ run via SSobj, not
			// Life). Exempt corpses carrying a dead-process reagent (revival).
			else if(nearby_player && stat == DEAD && !should_bypass_life_throttle() && !dead_life_is_time_sensitive())
				if((times_fired + life_stagger_phase) % LIFE_NEAR_DEAD_CADENCE != 0)
					life_time_debt += skipped_seconds
					life_next_fire = LIFE_NEXT_DUE_FIRE(times_fired, life_stagger_phase, LIFE_NEAR_DEAD_CADENCE)
					return
				life_next_fire = times_fired + LIFE_NEAR_DEAD_CADENCE
	// END BLUEMOON OPTIMIZATION

	// Фаеры, которые бакет пропустил мимо Life() до этого прохода, тоже игровое
	// время: без этого наступивший фаер каденса (или пробуждение через
	// wake_life) молча съедал бы 6-28 секунд метаболизма.
	if(fires_elapsed > 1)
		life_time_debt += seconds * (fires_elapsed - 1)

	// накопленный долг времени доезжает первым же полноценным тиком
	if(life_time_debt)
		seconds += life_time_debt
		life_time_debt = 0

	. = SEND_SIGNAL(src, COMSIG_LIVING_LIFE, seconds, times_fired)
	// Dead clientless mobs: only need BiologicalLife for rot/disease/organ decay, skip expensive PhysicalLife and status effects
	if(stat == DEAD && !client)
		if(!(. & COMPONENT_INTERRUPT_LIFE_BIOLOGICAL))
			BiologicalLife(seconds, times_fired)
		return
	if(!(. & COMPONENT_INTERRUPT_LIFE_PHYSICAL))
		PhysicalLife(seconds, times_fired)
	if(!(. & COMPONENT_INTERRUPT_LIFE_BIOLOGICAL))
		BiologicalLife(seconds, times_fired)
	if(QDELETED(src))
		return
	if(!(. & COMPONET_INTERRUPT_STATUS_EFFECTS))
		handle_status_effects() //all special effects, stun, knockdown, jitteryness, hallucination, sleeping, etc
	// CODE BELOW SHOULD ONLY BE THINGS THAT SHOULD HAPPEN NO MATTER WHAT AND CAN NOT BE SUSPENDED!
	// Otherwise, it goes into one of the two split Life procs!

	if (client)
		var/turf/T = get_turf(src)
		if(!T)
			for(var/obj/effect/landmark/error/E in GLOB.landmarks_list)
				forceMove(E.loc)
				break
			var/msg = "[key_name_admin(src)] [ADMIN_JMP(src)] was found to have no .loc with an attached client, if the cause is unknown it would be wise to ask how this was accomplished."
			message_admins(msg)
			INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(send2tgs_adminless_only), "Mob", msg, R_ADMIN)
			log_game("[key_name(src)] was found to have no .loc with an attached client.")

		// This is a temporary error tracker to make sure we've caught everything
		else if (registered_z != T.z)
#ifdef TESTING
			message_admins("[src] [ADMIN_FLW(src)] has somehow ended up in Z-level [T.z] despite being registered in Z-level [registered_z]. If you could ask them how that happened and notify coderbus, it would be appreciated.")
#endif
			log_game("Z-TRACKING: [src] has somehow ended up in Z-level [T.z] despite being registered in Z-level [registered_z].")
			update_z(T.z)
	// audiovisual_redirect - это тело, чей клиент сидит в VR-капсуле: оно намеренно остаётся
	// в реестре z-уровней, чтобы звук и речь доезжали, и update_z(null) для него выходит
	// вхолостую (см. гард в /mob/living/proc/update_z). Без парного гарда здесь запись
	// оставалась, лог писался каждый Life-тик и повторялся до конца VR-сессии: прод-раунд
	// 9832 - 46 одинаковых строк за четыре минуты у одного игрока.
	else if (registered_z && !audiovisual_redirect)
		log_game("Z-TRACKING: [src] of type [src.type] has a Z-registration despite not having a client.")
		update_z(null)

///Дальний моб, которому нельзя резать каденс Life: горит, не в сознании
///(крит/агония) или ведёт активный бой - его состояние меняется прямо сейчас,
///и восьмисекундная дискретизация была бы заметна снаружи.
/mob/living/proc/should_bypass_life_throttle()
	if(on_fire)
		return TRUE
	if(stat != CONSCIOUS && stat != DEAD)
		return TRUE
	if(ai_controller && ai_controller.ai_status == AI_STATUS_ON && !isnull(ai_controller.blackboard[BB_AI_CURRENT_TARGET]))
		return TRUE
	return FALSE

// Храним предложения только до конца синхронного запроса. Вложенная рассылка получает свой список.
/datum/life_function
	var/list/offers = list()
	var/collecting = FALSE

#define LIFE_OFFER_SIZE 5
#define LIFE_OFFER_ID 1
#define LIFE_OFFER_SOURCE 2
#define LIFE_OFFER_PROC 3
#define LIFE_OFFER_CHECK 4

// При равном приоритете сравниваем постоянные идентификаторы мест. Совпавшие заявки неоднозначны.
/datum/life_function/proc/offer(datum/provider, perform, id, priority = LIFE_PRIORITY_FALLBACK, check)
	if(!collecting || QDELETED(provider) || !perform || !istext(id) || !length(id))
		return
	var/index = 1
	while(index <= length(offers))
		if(priority > offers[index])
			break
		if(priority == offers[index])
			var/order = sorttextEx(id, offers[index + LIFE_OFFER_ID])
			if(order == 1)
				break
			if(!order)
				if(provider != offers[index + LIFE_OFFER_SOURCE] || perform != offers[index + LIFE_OFFER_PROC] || check != offers[index + LIFE_OFFER_CHECK])
					offers[index + LIFE_OFFER_SOURCE] = null
				return
		index += LIFE_OFFER_SIZE
	offers.Insert(index, priority, id, provider, perform, check)

// Внутри dispatch эти условия проверяют снимок после каждого внешнего вызова.
#define LIFE_REQUEST_INTERRUPTED (QDELETED(body) || (subject && QDELING(subject)) || (body.stat == DEAD) != was_dead \
	|| LIFE_ANATOMY_CHANGED(carbon_body ? carbon_body.dna : body.has_dna(), original_dna, original_species, original_layout))
#define LIFE_PROVIDER_AVAILABLE (!QDELETED(provider) && provider.signal_enabled && provider.signal_procs?[body]?[function_signal])

/datum/life_function/proc/dispatch(mob/living/body, function_signal, delta_time, times_fired, flags, datum/subject)
	SHOULD_NOT_SLEEP(TRUE)
	var/interrupted_result = (flags & LIFE_FUNCTION_CHECK) ? FALSE : ((flags & LIFE_FUNCTION_QUERY) ? null : TRUE)
	var/mob/living/carbon/carbon_body = astype(body, /mob/living/carbon)
	var/datum/dna/original_dna = carbon_body ? carbon_body.dna : body.has_dna()
	var/datum/species/original_species = original_dna?.species
	var/list/original_layout = original_species?.organ_layout
	var/was_dead = body.stat == DEAD
	collecting = TRUE
	// Для одного слушателя аргументы DCS передаются напрямую. Снимок нескольких получателей и диагностика остаются в _SendSignal.
	var/datum/listener = body.comp_lookup?[function_signal]
	var/handler = !islist(listener) && istype(listener) && listener.signal_enabled ? listener.signal_procs?[body]?[function_signal] : null
	if(handler)
		call(listener, handler)(body, delta_time, times_fired, function_signal, src, subject)
	else
		SEND_SIGNAL(body, function_signal, delta_time, times_fired, function_signal, src, subject)
	collecting = FALSE
	for(var/index in 1 to length(offers) step LIFE_OFFER_SIZE)
		if(LIFE_REQUEST_INTERRUPTED)
			return interrupted_result
		var/datum/provider = offers[index + LIFE_OFFER_SOURCE]
		if(!LIFE_PROVIDER_AVAILABLE)
			continue
		var/check = offers[index + LIFE_OFFER_CHECK]
		if(check)
			if(!call(provider, check)(body, function_signal, subject))
				continue
			if(LIFE_REQUEST_INTERRUPTED)
				return interrupted_result
			if(!LIFE_PROVIDER_AVAILABLE)
				continue
		if(flags & LIFE_FUNCTION_CHECK)
			return TRUE
		// Побочный эффект выполняется один раз. Исполнитель может явно разрешить продолжение.
		var/result = call(provider, offers[index + LIFE_OFFER_PROC])(body, delta_time, times_fired, function_signal, subject)
		if(flags & LIFE_FUNCTION_FILTER)
			return result || LIFE_REQUEST_INTERRUPTED
		if(flags & LIFE_FUNCTION_QUERY)
			if(!LIFE_REQUEST_INTERRUPTED && LIFE_PROVIDER_AVAILABLE)
				return result
			return null
		return TRUE
	if(flags & LIFE_FUNCTION_CHECK)
		return FALSE
	if(flags & LIFE_FUNCTION_QUERY)
		return null
	return LIFE_REQUEST_INTERRUPTED

#undef LIFE_OFFER_SIZE
#undef LIFE_OFFER_ID
#undef LIFE_OFFER_SOURCE
#undef LIFE_OFFER_PROC
#undef LIFE_OFFER_CHECK

// Состав функций задаёт владелец при подключении. DCS остаётся источником актуальной подписки.
// Декларации не удерживают исполнителя; изменённую таблицу целиком регистрируют заново.
/datum/proc/register_life_functions(mob/living/body, list/functions, handler)
	if(QDELETED(src) || QDELETED(body) || !length(functions))
		return
	RegisterSignal(body, functions, handler)
	var/list/binding = list(handler, functions)
	var/datum/weakref/provider_ref = WEAKREF(src)
	for(var/function_signal in functions)
		var/list/providers = body.life_function_bindings?[function_signal]
		if(!providers)
			providers = list()
			LAZYSET(body.life_function_bindings, function_signal, providers)
		providers[provider_ref] = binding

/datum/proc/unregister_life_functions(mob/living/body, list/functions)
	if(!body)
		return
	for(var/function_signal in functions)
		var/list/providers = body.life_function_bindings?[function_signal]
		if(!providers)
			continue
		providers -= weak_reference
		if(!length(providers))
			LAZYREMOVE(body.life_function_bindings, function_signal)
	UnregisterSignal(body, functions)

/datum/proc/can_perform_life_function(mob/living/carbon/body, function_signal, datum/subject)
	SHOULD_NOT_SLEEP(TRUE)
	return FALSE

/mob/living/proc/dispatch_life_function(function_signal, delta_time, times_fired, flags = NONE, datum/subject)
	SHOULD_CALL_PARENT(TRUE)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(src) || (stat == DEAD && !(flags & LIFE_FUNCTION_ALLOW_DEAD)))
		return (flags & LIFE_FUNCTION_CHECK) ? FALSE : ((flags & LIFE_FUNCTION_QUERY) ? null : TRUE)
	if(!comp_lookup?[function_signal])
		return (flags & LIFE_FUNCTION_QUERY) && !(flags & LIFE_FUNCTION_CHECK) ? null : FALSE
	var/datum/provider = comp_lookup[function_signal]
	if(!islist(provider) && istype(provider) && provider.signal_enabled)
		var/list/providers = life_function_bindings?[function_signal]
		var/list/binding = providers?[provider.weak_reference]
		var/list/functions = binding?[LIFE_BINDING_FUNCTIONS]
		var/perform = binding && binding[LIFE_BINDING_HANDLER] == provider.signal_procs?[src]?[function_signal] ? functions?[function_signal] : null
		if(perform)
			// Единственный исполнитель не требует заявки, списка предложений и повторной диспетчеризации.
			var/mob/living/body = src
			var/mob/living/carbon/carbon_body = astype(src, /mob/living/carbon)
			var/datum/dna/original_dna = carbon_body ? carbon_body.dna : has_dna()
			var/datum/species/original_species = original_dna?.species
			var/list/original_layout = original_species?.organ_layout
			var/was_dead = stat == DEAD
			if(LIFE_REQUEST_INTERRUPTED)
				return (flags & LIFE_FUNCTION_CHECK) ? FALSE : ((flags & LIFE_FUNCTION_QUERY) ? null : TRUE)
			var/ready = provider.can_perform_life_function(src, function_signal, subject)
			if(LIFE_REQUEST_INTERRUPTED)
				return (flags & LIFE_FUNCTION_CHECK) ? FALSE : ((flags & LIFE_FUNCTION_QUERY) ? null : TRUE)
			if(!ready || !LIFE_PROVIDER_AVAILABLE)
				return (flags & LIFE_FUNCTION_QUERY) && !(flags & LIFE_FUNCTION_CHECK) ? null : FALSE
			if(flags & LIFE_FUNCTION_CHECK)
				return TRUE
			var/result = call(provider, perform)(src, delta_time, times_fired, function_signal, subject)
			if(flags & LIFE_FUNCTION_FILTER)
				return result || LIFE_REQUEST_INTERRUPTED
			if(flags & LIFE_FUNCTION_QUERY)
				return !LIFE_REQUEST_INTERRUPTED && LIFE_PROVIDER_AVAILABLE ? result : null
			return TRUE
	// Берём только свободную заявку. Вложенный запрос из проверки или исполнения не видит внешние предложения.
	var/datum/life_function/request = life_request
	if(request)
		life_request = null
	else if(nested_life_request)
		request = nested_life_request
		nested_life_request = null
	else
		request = new
	. = request.dispatch(src, function_signal, delta_time, times_fired, flags, subject)
	request.offers.Cut()
	if(QDELETED(src))
		qdel(request)
	else if(!life_request)
		life_request = request
	else if(!nested_life_request)
		nested_life_request = request
	else
		qdel(request)

#undef LIFE_REQUEST_INTERRUPTED
#undef LIFE_PROVIDER_AVAILABLE

// Внешний виртуальный API сохраняется у мобов; последовательностью владеет физиология вида.
/mob/living/proc/BiologicalLife(delta_time, times_fired)
	var/datum/biological_tick/tick = new(src)
	if(tick.species)
		. = tick.species.run_biological_tick(src, delta_time, times_fired, tick)
	else
		var/datum/biology/biology = iscarbon(src) ? GLOB.default_carbon_biology : GLOB.default_living_biology
		. = biology.run_biological_tick(src, delta_time, times_fired, tick)
	qdel(tick)

// Вызовы обработчиков могут заменить схему даже без смены экземпляра вида.
#define LIFE_CONTEXT_CHANGED (QDELETED(src) || LIFE_ANATOMY_CHANGED(carbon_body ? carbon_body.dna : has_dna(), current_dna, current_species, current_layout))

/**
  * Handles physical life processes like being on fire. Don't ask why this is considered "Life".
  * Returns TRUE or FALSE based on if we were interrupted. This is used by overridden variants to check if they should stop.
  */
/mob/living/proc/PhysicalLife(seconds, times_fired)
	var/mob/living/carbon/carbon_body = astype(src, /mob/living/carbon)
	var/datum/dna/current_dna = carbon_body ? carbon_body.dna : has_dna()
	var/datum/species/current_species = current_dna?.species
	var/list/current_layout = current_species?.organ_layout
	SEND_SIGNAL(src, COMSIG_LIVING_PHYSICAL_LIFE, seconds, times_fired)
	if(LIFE_CONTEXT_CHANGED)
		return FALSE
	if(digitalinvis)
		handle_diginvis() //AI becomes unable to see mob

	if((movement_type & FLYING) && !(movement_type & FLOATING))	//TODO: Better floating
		INVOKE_ASYNC(src, TYPE_PROC_REF(/atom/movable, float), TRUE)

	if(!loc)
		return FALSE

	// Skip expensive environment/gravity processing for clientless mobs on Z-levels with no players
	if(!client)
		var/turf/T = get_turf(src)
		if(T)
			var/list/clients_on_z = SSmobs.clients_by_zlevel
			if(islist(clients_on_z) && T.z <= length(clients_on_z) && !length(clients_on_z[T.z]))
				if(on_fire)
					handle_fire()
				return !LIFE_CONTEXT_CHANGED

	//Handle temperature/pressure differences between body and environment
	if(!environment_processing_immune)
		var/datum/gas_mixture/environment = loc.return_air()
		if(environment)
			handle_environment(environment)
			if(LIFE_CONTEXT_CHANGED)
				return FALSE

	handle_fire()
	if(LIFE_CONTEXT_CHANGED)
		return FALSE

	handle_gravity()

	if(machine && !LIFE_CONTEXT_CHANGED)
		machine.check_eye(src)
	return !LIFE_CONTEXT_CHANGED

#undef LIFE_CONTEXT_CHANGED

/mob/living/proc/handle_breathing(times_fired)
	return

/mob/living/proc/handle_mutations_and_radiation()
	radiation = 0 //so radiation don't accumulate in simple animals
	return

/mob/living/proc/handle_diseases()
	return

/mob/living/proc/handle_wounds()
	return

/mob/living/proc/handle_diginvis()
	if(!digitaldisguise)
		src.digitaldisguise = image(loc = src)
	src.digitaldisguise.override = 1
	for(var/mob/living/silicon/ai/AI in GLOB.player_list)
		AI.client.images |= src.digitaldisguise


/mob/living/proc/handle_random_events()
	return

/mob/living/proc/handle_environment(datum/gas_mixture/environment)
	return

/mob/living/proc/handle_fire()
	if(fire_stacks < 0) //If we've doused ourselves in water to avoid fire, dry off slowly
		fire_stacks = min(0, fire_stacks + 1)//So we dry ourselves back to default, nonflammable.
	if(!on_fire)
		return TRUE
	if(fire_stacks > 0)
		adjust_fire_stacks(-0.1) //the fire is slowly consumed
	else
		ExtinguishMob()
		return
	var/datum/gas_mixture/G = loc.return_air() // Check if we're standing in an oxygenless environment
	if(!G || !G.get_moles(GAS_O2, 1))
		ExtinguishMob() //If there's no oxygen in the tile we're on, put out the fire
		return
	var/turf/location = get_turf(src)
	location.hotspot_expose(700, 10, 1)

/mob/living/proc/handle_stomach()
	return

/*
 * this updates some effects: mostly old stuff such as drunkness, druggy, stuttering, etc.
 * that should be converted to status effect datums one day.
 */
/mob/living/proc/handle_status_effects()
	if(confused)
		confused = max(0, confused - 1)

	if(stuttering)
		stuttering = max(stuttering-1, 0)

	if(slurring)
		slurring = max(slurring-1,0)

	if(cultslurring)
		cultslurring = max(cultslurring-1, 0)

	if(clockcultslurring)
		clockcultslurring = max(clockcultslurring-1, 0)

/mob/living/proc/handle_traits()
	//Eyes
	if(eye_blind)			//blindness, heals slowly over time
		if(!stat && !(HAS_TRAIT(src, TRAIT_BLIND)))
			eye_blind = max(eye_blind-1,0)
			if(!eye_blind)
				// Очищаем оверлей и без клиента: иначе у пустой оболочки,
				// оживлённой до входа ИИ, слепота всплывёт при подключении клиента.
				clear_alert("blind")
				clear_fullscreen("blind")
		else
			eye_blind = max(eye_blind-1,1)
	else if(eye_blurry)			//blurry eyes heal slowly
		eye_blurry = max(eye_blurry-1, 0)
		if(client)
			update_eye_blur()

/mob/living/proc/update_damage_hud()
	return

/**
  * Кэширующая версия refresh_gravity(): помнит loc и результат, чтобы
  * handle_gravity() не опрашивал has_gravity() на каждом тике Life, и не зовёт
  * update_gravity() впустую, когда значение не изменилось.
  */
/mob/living/refresh_gravity(skip_if_unchanged = FALSE)
	gravity_cache_dirty = FALSE
	var/gravity = mob_has_gravity()
	if(skip_if_unchanged && gravity == cached_gravity_value)
		return gravity
	cached_gravity_value = gravity
	update_gravity(gravity)
	return gravity

/mob/living/proc/handle_gravity()
	// has_gravity() платился на каждого моба каждый тик Life. Пока моб стоит на
	// том же месте, пересчитывать нечего: всё, что меняет гравитацию без
	// перемещения (генератор, магботы, forced_gravity, смена вида), зовёт
	// refresh_gravity() само, а перемещение поднимает gravity_cache_dirty.
	if(gravity_cache_dirty)
		refresh_gravity(skip_if_unchanged = TRUE)
	if(cached_gravity_value > STANDARD_GRAVITY)
		gravity_animate()
		handle_high_gravity(cached_gravity_value)

/mob/living/proc/gravity_animate()
	if(!get_filter("gravity"))
		add_filter("gravity",1, GRAVITY_MOTION_BLUR)
	INVOKE_ASYNC(src, PROC_REF(gravity_pulse_animation))

/mob/living/proc/gravity_pulse_animation()
	animate(get_filter("gravity"), y = 1, time = 10)
	sleep(10)
	animate(get_filter("gravity"), y = 0, time = 10)

/mob/living/proc/handle_high_gravity(gravity)
	if(gravity >= GRAVITY_DAMAGE_TRESHOLD) //Aka gravity values of 3 or more
		var/grav_stregth = gravity - GRAVITY_DAMAGE_TRESHOLD
		adjustBruteLoss(min(grav_stregth,3))
