/*! playsound

playsound is a proc used to play a 3D sound in a specific range. This uses SOUND_RANGE + extra_range to determine that.

source - Origin of sound
soundin - Either a file, or a string that can be used to get an SFX
vol - The volume of the sound, excluding falloff and pressure affection.
vary - bool that determines if the sound changes pitch every time it plays
extrarange - modifier for sound range. This gets added on top of SOUND_RANGE
falloff_exponent - Rate of falloff for the audio. Higher means quicker drop to low volume. Should generally be over 1 to indicate a quick dive to 0 rather than a slow dive.
frequency - playback speed of audio
channel - The channel the sound is played at
pressure_affected - Whether or not difference in pressure affects the sound (E.g. if you can hear in space)
ignore_walls - Whether or not the sound can pass through walls.
falloff_distance - Distance at which falloff begins. Sound is at peak volume (in regards to falloff) aslong as it is in this range.
excluded_listeners - Список мобов, которым не отправляется этот звук.
use_reverb - Разрешить area/override environment. По умолчанию TRUE позиционный звук
             получает эхо своей зоны, если у игрока включён тумблер sound_reverb.
sound_id - Категория громкости/тумблера из GLOB.sound_category_toggles.

*/

/proc/playsound(atom/source, soundin, vol as num, vary, extrarange as num, falloff_exponent = SOUND_FALLOFF_EXPONENT, frequency = null, channel = 0, pressure_affected = TRUE, ignore_walls = TRUE,
	falloff_distance = SOUND_DEFAULT_FALLOFF_DISTANCE, envwet = -10000, envdry = 0, distance_multiplier = SOUND_DEFAULT_DISTANCE_MULTIPLIER, distance_multiplier_min_range = SOUND_DEFAULT_MULTIPLIER_EFFECT_RANGE, list/excluded_listeners, local_only = FALSE,
	use_reverb = TRUE, sound_id = null)
	if(isarea(source))
		CRASH("playsound(): source is an area")

	var/turf/turf_source = get_turf(source)

	if (!turf_source)
		return

	var/maxdistance = SOUND_RANGE + extrarange
	var/source_z = turf_source.z
	var/turf/above_turf = local_only ? null : SSmapping.get_turf_above(turf_source)
	var/turf/below_turf = local_only ? null : SSmapping.get_turf_below(turf_source)

	var/list/listeners
	// Extra listener lists to iterate separately when we can avoid Copy()
	var/list/extra_listeners_1
	var/list/extra_listeners_2
	// Наблюдатели слышат сквозь стены даже у не проникающих звуков: в view-пути
	// их добирает отдельный проход (в грид-пути они уже в канале CLIENTS)
	var/list/extra_dead_listeners

	if(SSspatial_grid.initialized)
		// Канал CLIENTS спатиал-грида вместо обхода всех клиентов z-уровня:
		// платим за ячейки вокруг источника, а не за онлайн. Мобов в контейнерах
		// канал тоже знает (important_recursive_contents).
		if(!ignore_walls) //these sounds don't carry through walls
			listeners = get_hearers_in_view(maxdistance, turf_source, SPATIAL_GRID_CONTENTS_TYPE_CLIENTS)

			if(above_turf && isopenspaceturf(above_turf))
				listeners += get_hearers_in_view(maxdistance, above_turf, SPATIAL_GRID_CONTENTS_TYPE_CLIENTS)

			if(below_turf && isopenspaceturf(turf_source))
				listeners += get_hearers_in_view(maxdistance, below_turf, SPATIAL_GRID_CONTENTS_TYPE_CLIENTS)

			extra_dead_listeners = SSmobs.dead_players_on_zlevel(source_z)
		else
			listeners = SSspatial_grid.orthogonal_range_search(turf_source, SPATIAL_GRID_CONTENTS_TYPE_CLIENTS, maxdistance)

			if(above_turf && isopenspaceturf(above_turf))
				extra_listeners_1 = SSspatial_grid.orthogonal_range_search(above_turf, SPATIAL_GRID_CONTENTS_TYPE_CLIENTS, maxdistance)

			if(below_turf && isopenspaceturf(turf_source))
				extra_listeners_2 = SSspatial_grid.orthogonal_range_search(below_turf, SPATIAL_GRID_CONTENTS_TYPE_CLIENTS, maxdistance)
	else //фолбэк до инита грида: старый обход клиентов z-уровня
		// Реестры читаем через гарды: до MaxZChanged() строки под свежий z в них ещё нет,
		// и прямое индексирование даёт рантайм "cannot read from list" прямо на
		// инициализации мира, где погасить его нечем.
		if(!ignore_walls)
			var/list/z_listeners = SSmobs.clients_on_zlevel(source_z)
			listeners = z_listeners ? z_listeners.Copy() : list()
			listeners = listeners & hearers(maxdistance,turf_source)

			if(above_turf && isopenspaceturf(above_turf))
				listeners += hearers(maxdistance,above_turf)

			if(below_turf && isopenspaceturf(turf_source))
				listeners += hearers(maxdistance,below_turf)
		else
			listeners = SSmobs.clients_on_zlevel(source_z)

			if(above_turf && isopenspaceturf(above_turf))
				extra_listeners_1 = SSmobs.clients_on_zlevel(above_turf.z)

			if(below_turf && isopenspaceturf(turf_source))
				extra_listeners_2 = SSmobs.clients_on_zlevel(below_turf.z)

		extra_dead_listeners = SSmobs.dead_players_on_zlevel(source_z)

	// Слушателей нет - выходим ДО выделения канала и до постройки /sound.
	// Перепись датумов раунда 10060 (Delta, 3.5 часа без единого игрока):
	// 1.6 млн /sound за раунд, ~127 штук в секунду. Каждый строился здесь и
	// умирал, не дойдя ни до одного клиента, а канал из SSsounds занимался
	// впустую. Проверяем именно собранные списки, а не число клиентов в мире:
	// слушателем может быть и мёртвый на этом z, и клиент с этажа выше/ниже.
	if(!length(listeners) && !length(extra_listeners_1) && !length(extra_listeners_2) && !length(extra_dead_listeners))
		return

	//allocate a channel if necessary now so its the same for everyone
	channel = channel || SSsounds.random_available_channel()

	// Looping through the player list has the added bonus of working for mobs inside containers
	var/datum/sound_effect/sfx = istext(soundin) ? GLOB.sfx_datum_by_key[soundin] : null
	if(sfx)
		soundin = sfx.return_sfx()
		vol *= sfx.get_volume_multiplier()
		if(vary && !frequency && (sfx.pitch_min != 100 || sfx.pitch_max != 100))
			frequency = sfx.get_frequency(null)
	var/sound/S = sound(get_sfx(soundin))
	var/source_pressure
	var/list/source_echo = sound_echo_for(envdry, use_reverb && envwet == -10000 ? 0 : envwet)
	if(pressure_affected)
		var/datum/gas_mixture/source_env = turf_source.return_air()
		source_pressure = source_env ? source_env.return_pressure() : 0

	for(var/mob/M as anything in listeners)
		// Лобби живёт на настоящем турфе /area/start и зарегистрировано в CLIENTS,
		// поэтому без этого фильтра слышало каждый позиционный звук рядом с точкой старта.
		if(isnewplayer(M))
			continue
		var/dist = get_dist(M, turf_source)
		if(dist <= maxdistance)
			M.playsound_local(turf_source, soundin, vol, vary, frequency, falloff_exponent, channel, pressure_affected, S, maxdistance, falloff_distance, dist <= distance_multiplier_min_range? 1 : distance_multiplier, envwet, envdry, null, source_pressure, source_echo, excluded_listeners, use_reverb, sound_id)
	for(var/mob/M as anything in extra_listeners_1)
		if(isnewplayer(M))
			continue
		var/dist = get_dist(M, turf_source)
		if(dist <= maxdistance)
			M.playsound_local(turf_source, soundin, vol, vary, frequency, falloff_exponent, channel, pressure_affected, S, maxdistance, falloff_distance, dist <= distance_multiplier_min_range? 1 : distance_multiplier, envwet, envdry, null, source_pressure, source_echo, excluded_listeners, use_reverb, sound_id)
	for(var/mob/M as anything in extra_listeners_2)
		if(isnewplayer(M))
			continue
		var/dist = get_dist(M, turf_source)
		if(dist <= maxdistance)
			M.playsound_local(turf_source, soundin, vol, vary, frequency, falloff_exponent, channel, pressure_affected, S, maxdistance, falloff_distance, dist <= distance_multiplier_min_range? 1 : distance_multiplier, envwet, envdry, null, source_pressure, source_echo, excluded_listeners, use_reverb, sound_id)
	for(var/mob/M as anything in extra_dead_listeners)
		if(isnewplayer(M) || (M in listeners)) //уже получил звук из канала CLIENTS (был в поле зрения)
			continue
		var/dist = get_dist(M, turf_source)
		if(dist <= maxdistance)
			M.playsound_local(turf_source, soundin, vol, vary, frequency, falloff_exponent, channel, pressure_affected, S, maxdistance, falloff_distance, dist <= distance_multiplier_min_range? 1 : distance_multiplier, envwet, envdry, null, source_pressure, source_echo, excluded_listeners, use_reverb, sound_id)

/*! playsound

playsound_local is a proc used to play a sound directly on a mob from a specific turf.
This is called by playsound to send sounds to players, in which case it also gets the max_distance of that sound.

turf_source - Origin of sound
soundin - Either a file, or a string that can be used to get an SFX
vol - The volume of the sound, excluding falloff
vary - bool that determines if the sound changes pitch every time it plays
frequency - playback speed of audio
falloff_exponent - Rate of falloff for the audio. Higher means quicker drop to low volume. Should generally be over 1 to indicate a quick dive to 0 rather than a slow dive.
channel - The channel the sound is played at
pressure_affected - Whether or not difference in pressure affects the sound (E.g. if you can hear in space)
max_distance - The peak distance of the sound, if this is a 3D sound
falloff_distance - Distance at which falloff begins, if this is a 3D sound
distance_multiplier - Can be used to multiply the distance at which the sound is heard
use_reverb - Разрешить area/override environment. По умолчанию TRUE; непозиционные
             звуки всё равно остаются сухими.
sound_id - Категория громкости/тумблера из GLOB.sound_category_toggles.

*/

/// Пара "[envdry]|[envwet]" -> готовый список эха. Глобалкой, а не статиком внутри прока:
/// статик из теста не снять и не вернуть, а тест обязан проверять именно предел роста -
/// то есть заполнять кэш мусором и убирать за собой.
GLOBAL_LIST_EMPTY(sound_echo_cache)

/**
 * Категории громкости
 */
GLOBAL_LIST_INIT(sound_category_toggles, list(
	"announcements" = list("flag" = SOUND_ANNOUNCEMENTS, "field" = "toggles"),
	"prayers" = list("flag" = SOUND_PRAYERS, "field" = "toggles"),
	"adminhelp" = list("flag" = SOUND_ADMINHELP, "field" = "toggles"),
	"mentorhelp" = list("flag" = SOUND_MENTORHELP, "field" = "mentor_toggles"),
	"fax" = list("flag" = SOUND_FAX, "field" = "toggles"),
	"midi" = list("flag" = SOUND_MIDI, "field" = "toggles"),
	"ambience" = list("flag" = SOUND_AMBIENCE, "field" = "toggles"),
	"ship_ambience" = list("flag" = SOUND_SHIP_AMBIENCE, "field" = "toggles"),
	"bark" = list("flag" = SOUND_BARK, "field" = "toggles"),
	"tts" = list("flag" = SOUND_TTS, "field" = "sound_toggles"),
	"emote" = list("flag" = SOUND_EMOTE, "field" = "toggles"),
	"instruments" = list("flag" = SOUND_INSTRUMENTS, "field" = "toggles"),
	"jukeboxes" = list("flag" = SOUND_JUKEBOXES, "field" = "toggles"),
	"personal_jukeboxes" = list("flag" = SOUND_PERSONAL_JUKEBOXES, "field" = "toggles"),
	"buttons" = list("flag" = SOUND_BUTTONS, "field" = "sound_toggles"),
	"heretic_dance" = list("flag" = 0, "field" = "toggles"),
	"heretic_sky" = list("flag" = 0, "field" = "toggles"),
))

/// Проверки по категории
/proc/prefs_allows_sound_category(datum/preferences/prefs, sound_id)
	if(!sound_id || !prefs)
		return TRUE
	var/list/category = GLOB.sound_category_toggles[sound_id]
	if(!category)
		return TRUE
	var/flag = category["flag"]
	if(!flag)
		return TRUE
	var/field = category["field"] || "toggles"
	if(!(field in prefs.vars))
		return TRUE
	var/flags = prefs.vars[field]
	return !!(flags & flag)

/// Обёртка
/proc/client_allows_sound_category(client/C, sound_id)
	if(!C)
		return TRUE
	return prefs_allows_sound_category(C.prefs, sound_id)

/// Тумблер реверба.
/proc/prefs_allows_reverb(datum/preferences/prefs)
	if(!prefs)
		return TRUE
	return !!prefs.sound_reverb

/proc/client_allows_reverb(client/C)
	if(!C)
		return TRUE
	return prefs_allows_reverb(C.prefs)

/// Мастер-громкость поверх звука без категории
/proc/prefs_master_volume(datum/preferences/prefs, base_volume = 100)
	if(!prefs)
		return base_volume
	var/master = prefs.get_sound_volume("master")
	if(!isnum(master))
		return base_volume
	return base_volume * clamp(master, 0, 100) / 100

/proc/prefs_sound_volume(datum/preferences/prefs, sound_id, base_volume = 100)
	if(!sound_id || !prefs)
		return base_volume
	var/pref_volume = prefs.get_sound_volume(sound_id)
	if(isnull(pref_volume))
		return base_volume
	return base_volume * clamp(pref_volume, 0, 100) / 100

/// Обёртка
/proc/resolve_sound_volume(client/C, sound_id, base_volume = 100)
	if(!C)
		return base_volume
	return prefs_sound_volume(C.prefs, sound_id, base_volume)

/// EAX Room для звука. При выключенном ревербе -10000 глушит комнату; при
/// включённом дефолтный -10000 надо поднять до 0, иначе opt-in ничего не даст.
/proc/sound_effective_envwet(use_reverb, envwet)
	if(use_reverb && envwet == -10000)
		return 0
	return envwet

/// Environment для позиционного звука. По умолчанию реверба нет, area/override
/// читаются только при явном use_reverb, чтобы не вернуть прежний concert hall.
/proc/sound_environment_for(mob/hearer, use_reverb)
	if(!use_reverb || !hearer || !client_allows_reverb(hearer.client))
		return SOUND_ENVIRONMENT_NONE
	var/environment = hearer.sound_environment_override
	if(environment != SOUND_ENVIRONMENT_NONE)
		return environment
	var/area/hearer_area = get_area(hearer)
	if(hearer_area)
		return hearer_area.sound_environment
	return SOUND_ENVIRONMENT_NONE

/**
 * Reverb-профили для каждой зоны
 */
GLOBAL_LIST_INIT(sound_reverb_profiles, alist(
	SOUND_ENVIRONMENT_NONE = list(-10000, -10000),
	SOUND_ENVIRONMENT_GENERIC = list(-600, -900),
	SOUND_ENVIRONMENT_PADDED_CELL = list(-1800, -2400),
	SOUND_ENVIRONMENT_ROOM = list(-500, -900),
	SOUND_ENVIRONMENT_BATHROOM = list(-120, -400),
	SOUND_ENVIRONMENT_LIVINGROOM = list(-800, -1300),
	SOUND_ENVIRONMENT_STONEROOM = list(-80, -300),
	SOUND_ENVIRONMENT_AUDITORIUM = list(0, -100),
	SOUND_ENVIRONMENT_CONCERT_HALL = list(0, -50),
	SOUND_ENVIRONMENT_CAVE = list(0, -200),
	SOUND_ENVIRONMENT_ARENA = list(0, -100),
	SOUND_ENVIRONMENT_HANGAR = list(-100, -300),
	SOUND_ENVIRONMENT_CARPETED_HALLWAY = list(-900, -1400),
	SOUND_ENVIRONMENT_HALLWAY = list(-250, -550),
	SOUND_ENVIRONMENT_STONE_CORRIDOR = list(-60, -250),
	SOUND_ENVIRONMENT_ALLEY = list(-300, -600),
	SOUND_ENVIRONMENT_FOREST = list(-1200, -1700),
	SOUND_ENVIRONMENT_CITY = list(-400, -800),
	SOUND_ENVIRONMENT_MOUNTAINS = list(-700, -1100),
	SOUND_ENVIRONMENT_QUARRY = list(-150, -450),
	SOUND_ENVIRONMENT_PLAIN = list(-1500, -2000),
	SOUND_ENVIRONMENT_PARKING_LOT = list(-350, -700),
	SOUND_ENVIRONMENT_SEWER_PIPE = list(-60, -250),
	SOUND_ENVIRONMENT_UNDERWATER = list(0, -150),
	SOUND_ENVIRONMENT_DRUGGED = list(-200, -500),
	SOUND_ENVIRONMENT_DIZZY = list(-400, -800),
	SOUND_ENVIRONMENT_PSYCHOTIC = list(0, -150),
))

/proc/sound_reverb_profile(environment)
	var/list/profile = GLOB.sound_reverb_profiles[environment]
	if(profile)
		return profile
	return GLOB.sound_reverb_profiles[SOUND_ENVIRONMENT_GENERIC]

/**
 * Целевой реверб
 */
/client/proc/refresh_reverb_state(mob/hearer)
	var/use_reverb = prefs_allows_reverb(prefs)
	var/turf/hearer_turf = hearer ? get_turf(hearer) : null
	var/override = hearer?.sound_environment_override

	if(hearer_turf == sound_reverb_last_loc && override == sound_reverb_last_override && use_reverb == sound_reverb_last_use)
		return
	sound_reverb_last_loc = hearer_turf
	sound_reverb_last_override = override
	sound_reverb_last_use = use_reverb

	if(!use_reverb)
		if(sound_reverb_target_environment == SOUND_ENVIRONMENT_NONE)
			return
		sound_reverb_target_environment = SOUND_ENVIRONMENT_NONE
		sound_reverb_target_room = -10000
		sound_reverb_target_hf = -10000
		return

	var/environment = override
	if(environment == SOUND_ENVIRONMENT_NONE)
		var/area/hearer_area = hearer ? get_area(hearer) : null
		environment = hearer_area?.sound_environment || SOUND_ENVIRONMENT_NONE
	if(environment == sound_reverb_target_environment)
		return
	sound_reverb_target_environment = environment
	var/list/profile = sound_reverb_profile(environment)
	sound_reverb_target_room = profile[1]
	sound_reverb_target_hf = profile[2]

/client/proc/get_reverb_echo(mob/hearer)
	refresh_reverb_state(hearer)
	var/elapsed = max(world.time - sound_reverb_last_update, 0)
	if(elapsed > 0)
		sound_reverb_last_update = world.time
		var/alpha = clamp(elapsed / 30, 0, 1)
		sound_reverb_room = LERP(sound_reverb_room, sound_reverb_target_room, alpha)
		sound_reverb_hf = LERP(sound_reverb_hf, sound_reverb_target_hf, alpha)

	var/room = round(sound_reverb_room)
	var/hf = round(sound_reverb_hf)
	if(isnull(sound_reverb_echo) || room != sound_reverb_echo_room || hf != sound_reverb_echo_hf)
		sound_reverb_echo_room = room
		sound_reverb_echo_hf = hf
		sound_reverb_echo = sound_echo_for(0, room, hf)
	return sound_reverb_echo

/**
 * Список из восемнадцати слотов для sound.echo.
 *
 * Меняются в нём первый (envdry), третий (Room) и четвёртый (RoomHF). Все три приходят
 * аргументами вызова, то есть у всех слушателей одного playsound() одинаковые - а список строился
 * заново на КАЖДОГО слушателя. По переписи раунда 10125 это двадцать пять звуков в
 * секунду, при восьми слушателях на звук - около двухсот восемнадцатислотовых списков в
 * секунду, которых не видит ни одна строка переписи: список не датум, /datum/New() на нём
 * не срабатывает, и в глобальных списках его нет.
 *
 * Отдавать один и тот же список всем безопасно: после присваивания S.echo его никто не
 * мутирует. Если кому-то понадобится менять Room/RoomHF под конкретного слушателя -
 * он обязан сделать личную копию, а не писать в общий список.
 */
/proc/sound_echo_for(envdry, envwet, room_hf = null)
	if(isnull(room_hf))
		room_hf = envwet
	var/key = "[envdry]|[envwet]|[room_hf]"
	var/list/cached = GLOB.sound_echo_cache[key]
	if(cached)
		return cached
	var/list/built = list(envdry, null, envwet, room_hf, null, null, null, null, null, null, null, null, null, 1, 1, 1, null, null)
	if(length(GLOB.sound_echo_cache) < SOUND_ECHO_CACHE_MAX)
		GLOB.sound_echo_cache[key] = built
	return built

/// Готовый сухой список
/proc/sound_echo_dry()
	var/static/list/dry = list(0, null, -10000, -10000, null, null, null, null, null, null, null, null, null, 1, 1, 1, null, null)
	return dry

// Возвращает TRUE только при отправке звука собственному клиенту этого моба.
/mob/proc/playsound_local(turf/turf_source, soundin, vol as num, vary, frequency, falloff_exponent = SOUND_FALLOFF_EXPONENT, channel = 0, pressure_affected = TRUE, sound/S, max_distance,
	falloff_distance = SOUND_DEFAULT_FALLOFF_DISTANCE, distance_multiplier = SOUND_DEFAULT_DISTANCE_MULTIPLIER, envwet = -10000, envdry = 0, virtual_hearer, source_pressure, list/source_echo, list/excluded_listeners,
	use_reverb = TRUE, sound_id = null)
	if(QDELETED(src) || (excluded_listeners && (src in excluded_listeners)))
		return
	if(audiovisual_redirect)
		if(audiovisual_redirect == src || audiovisual_redirect.audiovisual_redirect == src)
			return
		var/turf/redirect_hearer = virtual_hearer || get_turf(src)
		audiovisual_redirect.playsound_local(turf_source, soundin, vol, vary, frequency, falloff_exponent, channel, pressure_affected, S, max_distance, falloff_distance, distance_multiplier, envwet, envdry, redirect_hearer, source_pressure, source_echo, excluded_listeners, use_reverb, sound_id)
		//No return here, as we want to deliberately support the possibility of shenanigans in which mobs with clients can have active AV redirects to completely different players
	if(!client)
		return

	if(!S)
		S = sound(get_sfx(soundin))

	if(!can_hear() && !(S.status & SOUND_UPDATE)) //This is primarily to make sure sound updates still go through when a spaceman's deaf
		return

	if(sound_id)
		if(!client_allows_sound_category(client, sound_id))
			return
		vol = round(resolve_sound_volume(client, sound_id, vol))
		if(vol <= 0)
			return
		if(sound_id == "announcements")
			client.duck_ambience(2 SECONDS, 0.35)
	else
		vol = round(prefs_master_volume(client?.prefs, vol))
		if(vol <= 0)
			return

	S.wait = 0 //No queue
	if(!isnum(channel) || channel <= 0)
		channel = SSsounds.random_available_channel()
	if(!channel)
		return
	S.channel = channel
	S.volume = vol

	// Реверб area-based
	var/reverb_active = use_reverb && isturf(turf_source) && client_allows_reverb(client)
	// GENERIC
	S.environment = reverb_active ? SOUND_ENVIRONMENT_GENERIC : SOUND_ENVIRONMENT_NONE
	S.echo = reverb_active ? client.get_reverb_echo(src) : sound_echo_dry()

	if(vary)
		if(frequency)
			S.frequency = frequency
		else
			S.frequency = get_rand_frequency_medium_range()

	if(isturf(turf_source))
		var/turf/T = virtual_hearer || get_turf(src)

		//sound volume falloff with distance
		var/distance = get_dist(T, turf_source)

		distance *= distance_multiplier

		if(max_distance) //If theres no max_distance we're not a 3D sound, so no falloff.
			var/denom = max(max_distance, distance) - falloff_distance
			if(denom > 0 && falloff_exponent > 0)
				S.volume -= (max(distance - falloff_distance, 0) ** (1 / falloff_exponent)) / (denom ** (1 / falloff_exponent)) * S.volume
			//https://www.desmos.com/calculator/sqdfl8ipgf

		if(pressure_affected)
			//Atmosphere affects sound
			var/pressure_factor = 1
			var/datum/gas_mixture/hearer_env = T.return_air()
			if(isnull(source_pressure))
				var/datum/gas_mixture/source_env = turf_source.return_air()
				source_pressure = source_env ? source_env.return_pressure() : 0

			if(hearer_env)
				var/pressure = min(hearer_env.return_pressure(), source_pressure)
				if(pressure < ONE_ATMOSPHERE)
					pressure_factor = max((pressure - SOUND_MINIMUM_PRESSURE)/(ONE_ATMOSPHERE - SOUND_MINIMUM_PRESSURE), 0)
			else //space
				pressure_factor = 0

			if(distance <= 1)
				pressure_factor = max(pressure_factor, 0.15) //touching the source of the sound

			S.volume *= pressure_factor
			//End Atmosphere affecting sound

		if(S.volume <= 0)
			return //No sound

		var/dx = turf_source.x - T.x // Hearing from the right/left
		S.x = dx * distance_multiplier
		var/dz = turf_source.y - T.y // Hearing from infront/behind
		S.z = dz * distance_multiplier
		var/dy = (turf_source.z - T.z) * 5 * distance_multiplier // Hearing from  above / below, multiplied by 5 because we assume height is further along coords.
		S.y = dy + distance_multiplier

		S.falloff = isnull(max_distance)? FALLOFF_SOUNDS : max_distance //use max_distance, else just use 1 as we are a direct sound so falloff isnt relevant.

		// It's not the best decision to rely on file path, but most straightforward and reliable.
		if(HAS_TRAIT(src, TRAIT_AWOO)  && iscarbon(src))
			if((S.file == 'modular_citadel/sound/voice/awoo.ogg' || S.file == 'modular_splurt/sound/voice/wolfhowl.ogg') && (distance > 0))
				var/mob/living/carbon/C = src
				var/datum/quirk/awoo/quirk_target = locate() in C.roundstart_quirks
				quirk_target.do_awoo()

	SEND_SOUND(src, S)
	return TRUE

/proc/sound_to_playing_players(soundin, volume = 100, vary = FALSE, frequency = 0, channel = 0, pressure_affected = FALSE, sound/S, sound_id)
	if(!S)
		S = sound(get_sfx(soundin))
	for(var/mob/M as anything in GLOB.player_list)
		if(!isnewplayer(M))
			M.playsound_local(M, null, volume, vary, frequency, null, channel, pressure_affected, S, sound_id = sound_id)

/**
 * Команды каналу (стоп и громкость) шлются одним и тем же датумом на весь раунд.
 *
 * SEND_SOUND - это `target << sound`, и BYOND сериализует состояние датума прямо в
 * момент вывода: после отправки датум никому не принадлежит и переиспользуется без
 * последствий. Ровно на этом уже держится сама playsound() (один S на всех слушателей)
 * и джукбокс, который мутирует один долгоживущий датум под каждого моба.
 *
 * Цена вопроса не в размере, а в черне аллокатора: process_decay() инструментов зовёт
 * set_sound_channel_volume() на КАЖДЫЙ живой канал КАЖДОМУ слышащему КАЖДЫЙ тик - до
 * 128 каналов на инструмент. Один играющий на гитаре закрывает бюджет в три миллиона
 * /sound за раунд (перепись раунда 10113) в одиночку, а этот черн двигает храповик
 * VmSize в 32-битном DreamDaemon.
 *
 * Оба датума не имеют состояния сверх полей, которые переписываются перед каждой
 * отправкой, поэтому залипнуть между вызовами нечему. Спать между присвоением и
 * SEND_SOUND тут негде - иначе общий датум успел бы уехать чужому адресату.
 */
/mob/proc/stop_sound_channel(chan)
	if(QDELETED(src) || !isnum(chan) || chan <= 0)
		return
	var/static/sound/channel_stop = sound(null, repeat = 0, wait = 0)
	channel_stop.channel = chan
	SEND_SOUND(src, channel_stop)

/mob/proc/set_sound_channel_volume(channel, volume)
	if(QDELETED(src) || !isnum(channel) || channel <= 0)
		return
	var/static/sound/channel_volume = sound(null, FALSE, FALSE)
	channel_volume.channel = channel
	channel_volume.volume = volume
	channel_volume.status = SOUND_UPDATE
	SEND_SOUND(src, channel_volume)

/client/proc/get_ambience_volume(sound_id, fallback)
	var/volume = prefs?.get_sound_volume(sound_id)
	if(isnull(volume))
		volume = fallback
	return clamp(volume, 0, 100)

/**
 * Приглушает эмбиент на время объявления.
 */
/client/proc/duck_ambience(duration = 2 SECONDS, factor = 0.35)
	if(QDELETED(src) || !mob)
		return
	ambience_duck_token++
	var/token = ambience_duck_token
	ambience_duck_gain = clamp(factor, 0, 1)
	var/base_volume = get_ambience_volume("ambience", 27)
	var/ambience_volume = round(base_volume * ambience_duck_gain)
	var/fading_volume = round(base_volume * ambience_duck_gain * ambience_fade_factor)
	var/ship_volume = round(get_ambience_volume("ship_ambience", 35) * ambience_duck_gain)
	mob.set_sound_channel_volume(CHANNEL_AMBIENCE, ambience_volume)
	mob.set_sound_channel_volume(CHANNEL_AMBIENCE_ALT, ambience_volume)
	if(ambience_fading_sound?.channel)
		mob.set_sound_channel_volume(ambience_fading_sound.channel, fading_volume)
	mob.set_sound_channel_volume(CHANNEL_BUZZ, ship_volume)
	addtimer(CALLBACK(src, PROC_REF(unduck_ambience), token), duration)

/client/proc/unduck_ambience(token)
	if(QDELETED(src) || token != ambience_duck_token || !mob)
		return
	ambience_duck_gain = 1
	var/base_volume = round(get_ambience_volume("ambience", 27))
	mob.set_sound_channel_volume(CHANNEL_AMBIENCE, base_volume)
	mob.set_sound_channel_volume(CHANNEL_AMBIENCE_ALT, base_volume)
	if(ambience_fading_sound?.channel)
		mob.set_sound_channel_volume(ambience_fading_sound.channel, round(base_volume * ambience_fade_factor))
	mob.set_sound_channel_volume(CHANNEL_BUZZ, round(get_ambience_volume("ship_ambience", 35)))

/client/proc/play_ambience_crossfade(mob/hearer, sound/track, volume, duration = 6 SECONDS)
	if(QDELETED(src) || !hearer || !track)
		return
	if(volume <= 0)
		stop_ambience_channels()
		return

	var/old_channel = ambience_channel
	if(old_channel && !ambience_current_sound)
		hearer.stop_sound_channel(old_channel)
		old_channel = 0
	var/new_channel = (old_channel == CHANNEL_AMBIENCE) ? CHANNEL_AMBIENCE_ALT : CHANNEL_AMBIENCE
	if(!old_channel)
		new_channel = CHANNEL_AMBIENCE

	if(ambience_fading_sound)
		hearer.stop_sound_channel(ambience_fading_sound.channel)
		ambience_fading_sound = null
		ambience_previous_channel = 0

	track.channel = new_channel
	track.wait = 0
	track.repeat = 0
	track.volume = clamp(round(volume * ambience_duck_gain), 0, 100)
	SEND_SOUND(hearer, track)

	if(!old_channel)
		ambience_current_sound = track
		ambience_channel = new_channel
		ambience_fade_factor = 1
		return

	ambience_fading_sound = ambience_current_sound
	ambience_fade_factor = 1
	ambience_current_sound = track
	ambience_previous_channel = old_channel
	ambience_channel = new_channel
	ambience_fade_token++
	var/token = ambience_fade_token
	var/steps = max(1, round(duration / (2 DECISECONDS)))
	for(var/step in 1 to steps)
		addtimer(CALLBACK(src, PROC_REF(ambience_fade_step), token, step, steps, old_channel), step * (duration / steps))

/client/proc/ambience_fade_step(token, step, steps, old_channel)
	if(QDELETED(src) || token != ambience_fade_token || !mob || !ambience_fading_sound)
		return
	var/factor = 1 - (step / steps)
	ambience_fade_factor = factor
	var/base_volume = get_ambience_volume("ambience", 27)
	ambience_fading_sound.volume = clamp(round(base_volume * factor * ambience_duck_gain), 0, 100)
	ambience_fading_sound.status = SOUND_UPDATE
	SEND_SOUND(mob, ambience_fading_sound)
	if(step >= steps)
		mob.stop_sound_channel(old_channel)
		ambience_fading_sound = null
		ambience_fade_factor = 1
		ambience_previous_channel = 0

/client/proc/stop_ambience_channels()
	ambience_fade_token++
	if(mob)
		mob.stop_sound_channel(CHANNEL_AMBIENCE)
		mob.stop_sound_channel(CHANNEL_AMBIENCE_ALT)
	ambience_current_sound = null
	ambience_fading_sound = null
	ambience_fade_factor = 1
	ambience_channel = 0
	ambience_previous_channel = 0

/client/proc/refresh_ambience_volume()
	if(QDELETED(src) || !mob)
		return
	var/volume = get_ambience_volume("ambience", 27)
	if(ambience_current_sound)
		ambience_current_sound.volume = clamp(round(volume * ambience_duck_gain), 0, 100)
		ambience_current_sound.status = SOUND_UPDATE
		SEND_SOUND(mob, ambience_current_sound)
	if(ambience_fading_sound)
		ambience_fading_sound.volume = clamp(round(volume * ambience_fade_factor * ambience_duck_gain), 0, 100)
		ambience_fading_sound.status = SOUND_UPDATE
		SEND_SOUND(mob, ambience_fading_sound)
	mob.set_sound_channel_volume(CHANNEL_BUZZ, round(get_ambience_volume("ship_ambience", 35) * ambience_duck_gain))

/client/proc/playtitlemusic(vol = 85)
	set waitfor = FALSE
	UNTIL(SSticker.login_music) //wait for SSticker init to set the login music

	if(prefs && (prefs.toggles & SOUND_LOBBY))
		SEND_SOUND(src, sound(SSticker.login_music, repeat = 0, wait = 0, volume = prefs_master_volume(prefs, vol), channel = CHANNEL_LOBBYMUSIC)) // MAD JAMS

/proc/get_rand_frequency()
	return rand(32000, 55000) //Frequency stuff only works with 45kbps oggs.

///get_rand_frequency but lower range.
/proc/get_rand_frequency_low_range()
	return rand(38000, 45000)

/proc/get_rand_frequency_medium_range()
	return rand(42000, 50000)

///Used to convert a SFX define into a .ogg so we can add some variance to sounds. If soundin is already a .ogg, we simply return it
/proc/get_sfx(soundin)
	if(!istext(soundin))
		return soundin
	var/datum/sound_effect/sfx = GLOB.sfx_datum_by_key[soundin]
	return sfx?.return_sfx() || soundin
