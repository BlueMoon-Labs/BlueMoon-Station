//As a brief warning to all those who dare tread upon these grounds:
//The bulk of this code here was written years ago, back in the days of 512.
//We were incredibly drunk back then. And nowadays, we've found that being drunk is a hard requirement for working with this code.
//So if you're here to make changes? Brandish a glass. There are many sins here, but it's exactly as engineered as it needs to be.
//We physically won't be able to tell you what half of this code does. The only thing that'll help you here is the ballmer peak.
//Bottoms up, friend. And be sure to drink responsibly. Be sure to fetch some water, too; it eases the hangover. - Bhijn & Myr


// Jukelist indices
#define JUKE_TRACK 1
#define JUKE_CHANNEL 2
#define JUKE_BOX 3
#define JUKE_FALLOFF 4
#define JUKE_SOUND 5
#define JUKE_PERSONAL 6
/// Ассоциативный список ckey тех, кому ресурс трека уже отправлен и у кого занят канал.
/// Ключ - именно ckey, а не клиент: переподключившийся игрок трек не догонит, но и до этой
/// правки он его не догонял, потому что рассылка была разовой на старте.
#define JUKE_SENT 7
/// Ограничение зоны: area либо номер комнаты отеля. Пересчитывается каждый fire()
/// по ТЕКУЩЕЙ зоне джукбокса - переносной автомат выносят из комнаты в руках.
#define JUKE_AREA_LIMIT 8
/// world.time старта трека. Запасной отсчёт для подхвата, если реальное время не снято
#define JUKE_START 9
/// REALTIMEOFDAY старта трека - основной отсчёт для подхвата опоздавшего слушателя
#define JUKE_START_REAL 10
/// Множитель громкости для кроссфейда
#define JUKE_GAIN 11
/// Стартовое смещение в секундах
#define JUKE_OFFSET 12

/// Радиус, за пределами которого джукбокс слышно только внутри его собственной зоны
#define JUKEBOX_HEARING_RANGE 7
/// Доля громкости прямого звука, ниже которой личной шкатулке незачем слать файл: BYOND гасит
/// звук как falloff / d в единицах звука, при громкости 70 (falloff 2) это 16 тайлов.
#define JUKEBOX_AUDIBLE_GAIN 0.05

// Координаты звука относительно слушателя - те же, что кладутся в /sound. Одна формула на
// рассылку и на отправку, чтобы радиус досылки не разъезжался с тем, что реально слышно.
#define JUKEBOX_SOUND_X(source, listener) ((source.x - listener.x) * SOUND_DEFAULT_DISTANCE_MULTIPLIER)
#define JUKEBOX_SOUND_Z(source, listener) ((source.y - listener.y) * SOUND_DEFAULT_DISTANCE_MULTIPLIER)
#define JUKEBOX_SOUND_Y(source, listener) (((source.z - listener.z) * 10 * SOUND_DEFAULT_DISTANCE_MULTIPLIER) + ((source.z < listener.z) ? -5 : 5))

// Track data
/// Name of the track
#define TRACK_NAME 1
/// Length of the track (in deciseconds)
#define TRACK_LENGTH 2
/// BPM of the track (in deciseconds)
#define TRACK_BEAT 3
/// Unique code-facing identifier for this track
#define TRACK_ID 4
/// Optional group shown in the jukebox browser
#define TRACK_GROUP 5


SUBSYSTEM_DEF(jukeboxes)
	name = "Jukeboxes"
	wait = 5
	priority = FIRE_PRIORITY_SOUND_LOOPS
	/// Сколько кроссфейдов сейчас идёт
	var/crossfade_timers = 0
	/// Штатный интервал fire()
	var/default_wait = 5
	var/list/songs = list()
	var/list/song_names = list()
	var/list/songs_by_name = list()
	var/list/activejukeboxes = list()
	var/list/freejukeboxchannels = list()

/datum/track
	var/song_name = "generic"
	var/song_path = null
	var/song_length = 0
	var/song_beat = 0
	var/song_associated_id = null
	var/song_group = "Без группы"
	var/song_title = null
	var/song_artist = null
	var/song_cover = null
	var/cover_asset_name = null
	var/cover_asset_hash = null
	/// BPM из metadata.json.
	var/bpm = 0
	var/bpm_confidence = 0
	var/beat_offset_ds = 0
	var/lead_silence_ds = 0
	var/tail_silence_ds = 0
	var/intro_start_ds = 0
	var/outro_start_ds = 0
	var/metadata_loaded = FALSE
	var/play_start_ds = 0
	var/play_end_ds = 0

/datum/track/New(name, path, length, beat, assocID)
	song_name = name
	song_path = path
	song_length = length
	song_beat = beat
	song_associated_id = assocID
	recompute_play_window()

/// Пересчитывает окно воспроизведения по метаданным
/datum/track/proc/recompute_play_window()
	if(song_length <= 0)
		play_start_ds = 0
		play_end_ds = 0
		return
	var/start = intro_start_ds
	var/end = outro_start_ds
	if(!metadata_loaded || end <= start)
		end = song_length
	if(end <= start)
		end = song_length

	if(bpm > 0 && bpm_confidence >= 0.1)
		var/beat_ds = 600 / bpm
		var/first_beat = beat_offset_ds
		if(first_beat < start)
			first_beat = beat_offset_ds + ceil((start - beat_offset_ds) / beat_ds) * beat_ds
		if(first_beat >= 0 && first_beat < end - 10)
			start = first_beat

	play_start_ds = clamp(round(start), 0, max(song_length - 1, 0))
	play_end_ds = clamp(round(end), play_start_ds + 1, song_length)
	if(play_end_ds <= play_start_ds)
		play_start_ds = 0
		play_end_ds = song_length

/datum/controller/subsystem/jukeboxes/proc/jukebox_sound_enabled(mob/M, personal = FALSE)
	if(!M.client?.prefs)
		return FALSE
	if(personal)
		return M.client.prefs.toggles & SOUND_PERSONAL_JUKEBOXES
	return M.client.prefs.toggles & SOUND_JUKEBOXES

/datum/controller/subsystem/jukeboxes/proc/addjukebox(obj/jukebox, datum/track/T, jukefalloff = 1, personal = FALSE) //BLUEMOON EDIT
	if(!istype(T))
		CRASH("[src] tried to play a song with a nonexistant track")
	var/channeltoreserve = pick(freejukeboxchannels)
	if(!channeltoreserve)
		return FALSE
	var/area/juke_area = get_area(jukebox)
	var/one_area_play = get_jukebox_area_limit(juke_area) // Зона, в которой будет играть музыка, если есть ограничения
	var/sound/song_to_init = sound(T.song_path)
	freejukeboxchannels -= channeltoreserve
	var/list/sent_to = list() // Кому ресурс уже ушёл; остальным он досылается в fire(), когда подойдут
	var/list/youvegotafreejukebox = list(T, channeltoreserve, jukebox, jukefalloff, song_to_init, personal, sent_to, one_area_play, world.time, REALTIMEOFDAY, 1, T.play_start_ds / 10)

	song_to_init.status = SOUND_MUTE
	song_to_init.environment = 7
	song_to_init.channel = channeltoreserve
	song_to_init.volume = 1
	song_to_init.falloff = jukefalloff
	song_to_init.echo = list(0, null, -10000, null, null, null, null, null, null, null, null, null, null, 0, 1, 1, null, null)

	activejukeboxes.len++
	activejukeboxes[activejukeboxes.len] = youvegotafreejukebox

	// SEND_SOUND тянет клиенту весь файл трека: стартовая рассылка только тем, кому он слышен,
	// остальным fire() дошлёт по факту входа в радиус.
	var/turf/juke_turf = get_turf(jukebox)
	var/list/audible_zlevels = juke_turf ? SSmapping.get_connected_levels(juke_turf.z) : list()
	song_to_init.offset = T.play_start_ds / 10
	for(var/mob/M in GLOB.player_list)
		if(!M.client)
			continue
		if(!M.client.prefs)
			continue
		if(!jukebox_sound_enabled(M, personal))
			continue
		if(!jukebox_area_allows(M, jukebox, one_area_play))
			continue
		if(get_area(M) != juke_area && (!juke_turf || get_dist(get_turf(M), juke_turf) > JUKEBOX_HEARING_RANGE) && !jukebox_within_earshot(juke_turf, get_turf(M), jukefalloff, audible_zlevels, personal))
			continue
		SEND_SOUND(M, song_to_init)
		sent_to[M.ckey] = TRUE
	song_to_init.offset = null
	return activejukeboxes.len

/// Кто слышит джукбокс напрямую. От турфа, а не от самого предмета: hearers() от вещи в руках
/// или в рюкзаке смотрит изнутри контейнера и не видит никого вокруг.
/proc/jukebox_hearers(obj/jukebox)
	var/turf/jukebox_turf = get_turf(jukebox)
	return jukebox_turf ? hearers(JUKEBOX_HEARING_RANGE, jukebox_turf) : list()

/// Громкость трека при давлении pressure: полная от одной атмосферы, ноль на SOUND_MINIMUM_PRESSURE
/proc/jukebox_pressure_volume(base_volume, pressure)
	if(pressure >= ONE_ATMOSPHERE)
		return base_volume
	return base_volume * clamp((pressure - SOUND_MINIMUM_PRESSURE) / (ONE_ATMOSPHERE - SOUND_MINIMUM_PRESSURE), 0, 1)

/// Слышен ли прямой звук трека с такой громкостью на таком удалении (координаты - единицы BYOND,
/// как в /sound.x/y/z).
/proc/jukebox_audible_at(falloff, sound_x, sound_y, sound_z)
	if(!(falloff > 0))
		return FALSE
	var/distance = sqrt(sound_x * sound_x + sound_y * sound_y + sound_z * sound_z)
	return distance * JUKEBOX_AUDIBLE_GAIN <= falloff

/// Нужен ли слушателю файл трека. Вне зоны слышна только реверберация, а она идёт по всему уровню,
/// поэтому стационарному джукбоксу хватает достижимого z; личной шкатулке (мегабайты) - порог прямого звука.
/datum/controller/subsystem/jukeboxes/proc/jukebox_within_earshot(turf/source, turf/listener, falloff, list/audible_zlevels, personal = FALSE)
	if(!source || !listener)
		return FALSE
	if(!(listener.z in audible_zlevels))
		return FALSE
	if(!personal)
		return TRUE
	return jukebox_audible_at(falloff, JUKEBOX_SOUND_X(source, listener), JUKEBOX_SOUND_Y(source, listener), JUKEBOX_SOUND_Z(source, listener))

/**
 * Ограничение зоны для джукбокса, стоящего в этой зоне: сама зона, номер комнаты отеля либо
 * null, если зона музыку не запирает.
 *
 * Считается по ТЕКУЩЕЙ зоне и на старте, и на каждой досылке. Раньше значение снималось один
 * раз в addjukebox() и после этого решало судьбу каждого нового слушателя: шкатулку, включённую
 * в номере отеля и вынесенную в коридор, не мог услышать вообще никто - ограничение продолжало
 * требовать той самой комнаты, в которой шкатулки уже нет. Обратный случай так же плох: автомат,
 * занесённый в комнату, продолжал бы играть на весь коридор.
 */
/datum/controller/subsystem/jukeboxes/proc/get_jukebox_area_limit(area/juke_area)
	if(!juke_area || !juke_area.jukebox_restrain) // Запрет выхода музыки из зоны
		return null
	// Отель передаёт номер комнаты: все инфинити - экземпляры одного типа зоны, и сравнение
	// по самой зоне их не различает, музыка одной комнаты играла бы во всех.
	var/area/hilbertshotel/hotel_area = juke_area
	if(istype(hotel_area))
		return hotel_area.roomnumber
	return juke_area

/// Пропускает ли зона слушателя музыку этого джукбокса: глушилки, приватизация зоны
/// стационарным автоматом и ограничение "играет только в своей зоне".
/datum/controller/subsystem/jukeboxes/proc/jukebox_area_allows(mob/listener, obj/jukebox, area_limit)
	var/area/mob_area = get_area(listener)
	if(!mob_area)
		return FALSE
	if(mob_area.jukebox_silent) // Джукбокс заглушен в зоне игрока
		return FALSE
	if(mob_area.jukebox_privatized_by && mob_area.jukebox_privatized_by != jukebox) // Стационарные джукбоксы имеют приоритет игры в своей зоне и все кто в ней сидят не слышат иных джукбоксов
		return FALSE
	if(!area_limit)
		return TRUE
	if(isnum(area_limit)) // Если число, то оно обозначает номер комнаты (мы не хотим чтобы из одних инфинити слышали в других)
		var/area/hilbertshotel/hotel_area = mob_area
		if(!istype(hotel_area))
			return FALSE
		return hotel_area.roomnumber == area_limit
	return mob_area == area_limit

/**
 * Сколько секунд трека уже проиграно к этому моменту.
 *
 * Считается по РЕАЛЬНОМУ времени, а не по world.time. world.time - это игровое время, и под
 * дилатацией оно отстаёт от настенного: в раунде 10137 сервер шёл на 67%, то есть за десять
 * настоящих минут трека world.time насчитывал около шести. Опоздавший слушатель подхватывал
 * файл на шестой минуте, тогда как у всех остальных играла десятая - четыре минуты рассинхрона
 * на ровном месте, и тем больше, чем дольше играет трек.
 *
 * REALTIMEOFDAY сам переносит счётчик через полночь (MIDNIGHT_ROLLOVER_CHECK), но отметка,
 * снятая до первого обновления этого счётчика, всё равно может оказаться "в будущем", а
 * отрицательное смещение /sound понимает как перемотку в начало - поэтому режем снизу нулём.
 *
 * Чистой функцией: дилатацию иначе не проверить, не заведя настоящий джукбокс и не поспав.
 *
 * Аргументы:
 * * real_start_time - REALTIMEOFDAY на старте трека; null = отметки нет, идём в запасной отсчёт
 * * world_start_time - world.time на старте трека, запасной отсчёт
 * * real_now, world_now - "сейчас" в тех же шкалах; отдельными аргументами ради теста
 */
/proc/jukebox_catchup_seconds(real_start_time, world_start_time, real_now = REALTIMEOFDAY, world_now = world.time)
	if(!isnull(real_start_time))
		return max(real_now - real_start_time, 0) / (1 SECONDS)
	if(!isnull(world_start_time))
		return max(world_now - world_start_time, 0) / (1 SECONDS)
	return 0

/// Смещение для того, кто подключается к уже играющему треку: он должен услышать ту же секунду,
/// что и остальные, а не начало файла. base_offset_s - пропущенная ведущая тишина.
/datum/controller/subsystem/jukeboxes/proc/set_catchup_offset(sound/song, real_start_time, world_start_time, base_offset_s = 0)
	song.offset = base_offset_s + jukebox_catchup_seconds(real_start_time, world_start_time)

/// Всё, что SOUND_UPDATE меняет у слушателя. Совпала строка с прошлой отправкой - слать нечего.
/proc/jukebox_listener_state(sound/song, sent_volume)
	return "[song.status]|[song.falloff]|[sent_volume]|[song.x]|[song.y]|[song.z]|[song.echo[1]]|[song.echo[3]]"

/// Снимает смещение после досылки - именно в null, а НЕ в ноль. У /sound это разные значения:
/// null означает "позицию не трогать", ноль - "перемотать в начало". Датум звука один на всех
/// слушателей и живёт весь трек, поэтому оставленный ноль уезжает дальше с каждым SOUND_UPDATE,
/// а их fire() шлёт раз в полсекунды каждому, кто слышит: канал перематывается в начало
/// дважды в секунду, и трек играет первые полсекунды по кругу.
/datum/controller/subsystem/jukeboxes/proc/clear_catchup_offset(sound/song)
	song.offset = null


//Updates jukebox by transferring to different object or modifying falloff.
/datum/controller/subsystem/jukeboxes/proc/updatejukebox(IDtoupdate, obj/jukebox, jukefalloff)
	if(islist(activejukeboxes[IDtoupdate]))
		if(istype(jukebox))
			activejukeboxes[IDtoupdate][JUKE_BOX] = jukebox
		if(!isnull(jukefalloff))
			activejukeboxes[IDtoupdate][JUKE_FALLOFF] = jukefalloff

/// Меняет только кроссфейд-громкость записи трека
/datum/controller/subsystem/jukeboxes/proc/setjukeboxgain(list/jukeinfo, gain)
	if(!islist(jukeinfo))
		return
	jukeinfo[JUKE_GAIN] = clamp(gain, 0, 1)

/// Удаляет запись по самой ссылке, а не по индексу
/datum/controller/subsystem/jukeboxes/proc/removejukebox_info(list/jukeinfo)
	if(!islist(jukeinfo))
		return FALSE
	var/index = activejukeboxes.Find(jukeinfo)
	if(!index)
		return FALSE
	return removejukebox(index)

/datum/controller/subsystem/jukeboxes/proc/begin_crossfade_timing()
	crossfade_timers++
	wait = 1
	next_fire = min(next_fire, world.time)

/datum/controller/subsystem/jukeboxes/proc/end_crossfade_timing()
	crossfade_timers = max(crossfade_timers - 1, 0)
	if(!crossfade_timers)
		wait = default_wait

/datum/controller/subsystem/jukeboxes/proc/removejukebox(IDtoremove)
	if(!IDtoremove)
		return
	if(islist(activejukeboxes[IDtoremove]))
		var/jukechannel = activejukeboxes[IDtoremove][JUKE_CHANNEL]
		for(var/mob/M in GLOB.player_list)
			if(!M.client)
				continue
			M.stop_sound_channel(jukechannel)
		freejukeboxchannels |= jukechannel
		activejukeboxes.Cut(IDtoremove, IDtoremove+1)
		return TRUE
	else
		CRASH("Tried to remove jukebox with invalid ID")

/datum/controller/subsystem/jukeboxes/proc/findjukeboxindex(obj/jukebox)
	if(activejukeboxes.len)
		for(var/list/jukeinfo in activejukeboxes)
			if(jukebox in jukeinfo)
				return activejukeboxes.Find(jukeinfo)
	return FALSE

/datum/controller/subsystem/jukeboxes/Initialize()
	init_channels()

	if(!fexists("config/jukebox_music/sounds/"))
		return ..()

	var/list/tracks = flist("config/jukebox_music/sounds/")
	//SPLURT EDIT
	var/max_tracks = CONFIG_GET(number/max_jukebox_songs)
	if(max_tracks >= 0)
		while(tracks.len > max_tracks)
			LAZYREMOVE(tracks, pick(tracks))
	//SPLURT EDIT END
	for(var/track in tracks)
		var/datum/track/track_datum = add_track(track)
		if(!track_datum)
			continue
		songs |= track_datum

	for(var/datum/track/T in songs)
		song_names += T.song_name
		songs_by_name[T.song_name] = T

	load_track_metadata()
	return ..()

/// Читает config/jukebox_music/metadata.json, сгенерированный
/// tools/jukebox_metadata/analyzer.py. Если файла нет или он пуст - остаются
/// значения из имени файла, и кроссфейд работает по старым правилам.
/datum/controller/subsystem/jukeboxes/proc/load_track_metadata(metadata_path = "config/jukebox_music/metadata.json")
	if(!fexists(metadata_path))
		return
	var/raw = file2text(metadata_path)
	if(!raw)
		return
	var/list/data
	try
		data = r_json_decode(raw)
	catch
		data = null
	if(!islist(data))
		data = safe_json_decode(raw, null)
	if(!islist(data))
		return
	var/list/tracks = data["tracks"]
	if(!islist(tracks))
		return
	for(var/metadata_name in tracks)
		// metadata.json ключуется именем файла
		var/list/name_parts = splittext(metadata_name, "+")
		var/track_name = name_parts[1]
		var/datum/track/T = songs_by_name[track_name]
		if(!T)
			continue
		var/list/entry = tracks[metadata_name]
		if(!islist(entry) || entry["error"])
			continue
		var/duration = entry["duration_ds"]
		if(isnum(duration) && duration > 0)
			T.song_length = duration
		T.bpm = max(0, entry["bpm"] || 0)
		T.bpm_confidence = clamp(entry["bpm_confidence"] || 0, 0, 1)
		T.beat_offset_ds = max(0, entry["beat_offset_ds"] || 0)
		T.lead_silence_ds = max(0, entry["lead_silence_ds"] || 0)
		T.tail_silence_ds = max(0, entry["tail_silence_ds"] || 0)
		T.intro_start_ds = max(0, entry["intro_start_ds"] || 0)
		T.outro_start_ds = max(0, entry["outro_start_ds"] || 0)
		if(istext(entry["title"]) && entry["title"])
			T.song_title = entry["title"]
		if(istext(entry["artist"]) && entry["artist"])
			T.song_artist = entry["artist"]
		var/cover = entry["cover"]
		if(istext(cover) && cover && !findtext(cover, "/") && !findtext(cover, "\\") && !findtext(cover, ".."))
			T.song_cover = cover
		T.metadata_loaded = TRUE
		T.recompute_play_window()

/client/var/jukebox_cover_sent_key

/datum/controller/subsystem/jukeboxes/proc/get_track_cover_url(datum/track/T, client/C)
	if(!T?.song_cover)
		return null
	if(!T.cover_asset_name)
		var/cover_path = "config/jukebox_music/covers/[T.song_cover]"
		if(!fexists(cover_path))
			return null
		var/dot_pos = findlasttext(T.song_cover, ".")
		var/cover_ext = dot_pos ? copytext(T.song_cover, dot_pos) : ".jpg"
		T.cover_asset_name = "jukebox_cover_[md5(T.song_cover)][cover_ext]"
		var/cover_hash = null
		if(copytext(T.song_cover, 1, 6) == "auto_")
			var/hash_end = findtext(T.song_cover, ".", 6)
			if(hash_end > 6)
				cover_hash = copytext(T.song_cover, 6, hash_end)
		if(!cover_hash)
			cover_hash = rustg_hash_file(RUSTG_HASH_MD5, cover_path)
		T.cover_asset_hash = cover_hash || md5(T.song_cover)
		SSassets.transport.register_asset(T.cover_asset_name, file(cover_path), T.cover_asset_hash)
	var/transport_key = "[SSassets.transport.type]:[SSassets.transport.dont_mutate_filenames]:[CONFIG_GET(string/asset_cdn_url)]:[CONFIG_GET(string/asset_cdn_webroot)]"
	if(C)
		var/sent_key = "[T.cover_asset_name]:[T.cover_asset_hash]:[transport_key]"
		if(C.jukebox_cover_sent_key != sent_key)
			SSassets.transport.send_assets(C, T.cover_asset_name)
			C.jukebox_cover_sent_key = sent_key
	return SSassets.transport.get_asset_url(T.cover_asset_name)

/// Creates audio channels for jukeboxes to use, run first to prevent init failing to fill this
/datum/controller/subsystem/jukeboxes/proc/init_channels()
	for(var/i in CHANNEL_JUKEBOX_START to CHANNEL_JUKEBOX)
		freejukeboxchannels |= i

/datum/controller/subsystem/jukeboxes/proc/add_track(track)
	var/datum/track/track_datum = new()
	track_datum.song_path = file("config/jukebox_music/sounds/[track]")

	var/list/track_data = splittext(track,"+")
	if(!LAZYLEN(track_data))
		stack_trace("Invalid track: [track]")
		return FALSE
	var/track_name = LAZYACCESS(track_data, TRACK_NAME)
	if(!track_name)
		stack_trace("Track [track] lacks name???")
		return FALSE
	track_datum.song_name = track_name
	var/track_length = LAZYACCESS(track_data, TRACK_LENGTH)
	if(!track_length)
		log_world("Jukebox: Track [track] lacks length. Use format: name+length_deciseconds+beat_deciseconds+id+group.ogg (group is optional)")
		return FALSE
	track_length = text2num(track_length)
	if(!isnum(track_length))
		stack_trace("Track [track]'s length value is not a number")
		return FALSE
	track_datum.song_length = track_length
	var/track_beat = LAZYACCESS(track_data, TRACK_BEAT)
	if(!track_beat)
		stack_trace("Track [track] lacks BPM.")
		return FALSE
	track_beat = text2num(track_beat)
	if(!isnum(track_beat))
		stack_trace("Track [track]'s beat value is not a number")
		return FALSE
	track_datum.song_beat = track_beat
	track_datum.song_associated_id = LAZYACCESS(track_data, TRACK_ID) || track_name
	var/track_group = LAZYACCESS(track_data, TRACK_GROUP)
	if(track_group)
		var/extension_start = findlasttext(track_group, ".")
		if(extension_start)
			track_group = copytext(track_group, 1, extension_start)
		track_datum.song_group = trim(track_group) || "Без группы"
	track_datum.recompute_play_window()
	return track_datum


/datum/controller/subsystem/jukeboxes/fire()
	if(!activejukeboxes.len)
		return
	for(var/list/jukeinfo in activejukeboxes)
		if(!jukeinfo.len)
			stack_trace("Active jukebox without any associated metadata.")
			continue
		var/datum/track/juketrack = jukeinfo[JUKE_TRACK]
		if(!istype(juketrack))
			stack_trace("Invalid jukebox track datum.")
			continue
		var/obj/jukebox = jukeinfo[JUKE_BOX]
		if(!istype(jukebox))
			stack_trace("Nonexistant or invalid object associated with jukebox.")
			continue
		var/turf/currentturf = get_turf(jukebox)
		if(!currentturf)
			continue

		var/list/audible_zlevels = SSmapping.get_connected_levels(currentturf.z) //кэш связки, только на чтение


		var/personal = jukeinfo[JUKE_PERSONAL]
		var/sound/song_played = jukeinfo[JUKE_SOUND]
		var/area/currentarea = get_area(jukebox)
		var/list/sent_to = jukeinfo[JUKE_SENT]
		// Ограничение зоны берётся по ТЕКУЩЕЙ зоне, а не по той, где трек включили: переносную
		// шкатулку выносят из номера отеля в руках, и застывшее ограничение навсегда запирало
		// первую досылку любому новому слушателю. Пишем обратно, чтобы в списке не оставалось
		// протухшей копии.
		var/area_limit = get_jukebox_area_limit(currentarea)
		jukeinfo[JUKE_AREA_LIMIT] = area_limit
		var/start_time = jukeinfo[JUKE_START]
		var/real_start_time = jukeinfo[JUKE_START_REAL]
		var/targetfalloff = jukeinfo[JUKE_FALLOFF]
		var/base_offset_s = jukeinfo[JUKE_OFFSET] || 0
		var/mixes = ((targetfalloff*250)-750)
		var/base_volume = min((targetfalloff * 50), 100)
		var/crossfade_gain = jukeinfo[JUKE_GAIN]
		if(!isnum(crossfade_gain))
			crossfade_gain = 1
		var/inrange
		var/audible
		var/pressure_factor


		var/datum/gas_mixture/source_env = (istype(currentturf) ? currentturf.return_air() : null)
		var/datum/gas_mixture/hearer_env //We init this var outside of the mob loop for the sake of performance
		var/turf/hearerturf //ditto

		var/source_pressure = (istype(source_env) ? source_env.return_pressure() : 0)

		song_played.falloff = targetfalloff

		for(var/mob/M in GLOB.player_list)
			CHECK_TICK
			if(!M.client)
				continue
			if(!M.client.prefs)
				continue
			if(!jukebox_sound_enabled(M, personal))
				if(sent_to[M.ckey])
					M.stop_sound_channel(jukeinfo[JUKE_CHANNEL])
					sent_to -= M.ckey
				continue

			// Глушилку и приватизацию зоны надо пересматривать и для тех, кому трек уже играет:
			// раньше зона сверялась только на старте, и зашедший в заглушенную комнату продолжал
			// слышать музыку. Ограничение one_area_play сюда НЕ входит намеренно - оно решает,
			// кому вообще стартовать трек, а вышедшего за порог зоны глушить нельзя, иначе
			// шаг из комнаты рвал бы музыку вместо приглушения эхом.
			if(sent_to[M.ckey] && !jukebox_area_allows(M, jukebox, null))
				M.stop_sound_channel(jukeinfo[JUKE_CHANNEL])
				sent_to -= M.ckey // вернётся в разрешённую зону - трек стартует заново с той же секунды
				continue

			inrange = FALSE
			audible = FALSE
			pressure_factor = 0
			song_played.volume = base_volume
			song_played.status = SOUND_MUTE | SOUND_UPDATE

			if(source_pressure)
				hearerturf = get_turf(M)
				hearer_env = (istype(hearerturf) ? hearerturf.return_air() : null)
				if(istype(hearer_env))
					pressure_factor = min(source_pressure, hearer_env.return_pressure())
				if(pressure_factor && targetfalloff && M.can_hear() && (hearerturf.z in audible_zlevels))
					if(get_area(hearerturf) == currentarea || get_dist(hearerturf, currentturf) <= JUKEBOX_HEARING_RANGE)
						inrange = TRUE

					song_played.x = JUKEBOX_SOUND_X(currentturf, hearerturf)
					song_played.z = JUKEBOX_SOUND_Z(currentturf, hearerturf)
					song_played.y = JUKEBOX_SOUND_Y(currentturf, hearerturf)
					audible = personal ? jukebox_audible_at(targetfalloff, song_played.x, song_played.y, song_played.z) : TRUE

					song_played.volume = jukebox_pressure_volume(base_volume, pressure_factor)

					song_played.echo[1] = (inrange ? 0 : -10000)
					song_played.echo[3] = (inrange ? mixes : max(mixes, 0))
					song_played.status = SOUND_UPDATE
			var/first_send = FALSE
			if(!sent_to[M.ckey])
				// Ресурса у клиента ещё нет, а SOUND_UPDATE пустой канал не поднимет
				if((!inrange && !audible) || !jukebox_area_allows(M, jukebox, area_limit))
					continue
				first_send = TRUE
				song_played.status = 0 // Обычный старт, а не обновление уже играющего канала
				set_catchup_offset(song_played, real_start_time, start_time, base_offset_s) // Подхватываем с той же секунды, что слышат остальные
			var/juke_vol = M.client?.prefs?.get_sound_volume(personal ? "personal_jukeboxes" : "jukeboxes")
			var/original_volume = song_played.volume
			var/sent_volume = round(original_volume * juke_vol / 100 * crossfade_gain)
			// В sent_to лежит последнее отправленное состояние: одинаковый SOUND_UPDATE клиенту не нужен
			var/listener_state = jukebox_listener_state(song_played, sent_volume)
			if(!first_send && sent_to[M.ckey] == listener_state)
				continue
			sent_to[M.ckey] = listener_state
			song_played.volume = sent_volume
			SEND_SOUND(M, song_played)
			song_played.volume = original_volume
			if(first_send)
				clear_catchup_offset(song_played)
	return

#undef TRACK_NAME
#undef TRACK_LENGTH
#undef TRACK_BEAT
#undef TRACK_ID
#undef TRACK_GROUP

// Ближайшая публичная колонка, трек которой уже отправлен слушателю.
/datum/controller/subsystem/jukeboxes/proc/dance_music(mob/listener)
	if(!listener?.client?.prefs || !jukebox_sound_enabled(listener))
		return null
	var/best_distance = JUKEBOX_HEARING_RANGE + 1
	var/list/result
	for(var/list/info as anything in activejukeboxes)
		var/list/sent = info[JUKE_SENT]
		var/obj/box = info[JUKE_BOX]
		if(info[JUKE_PERSONAL] || !sent[listener.ckey] || QDELETED(box) || info[JUKE_FALLOFF] <= 0)
			continue
		var/turf/source = get_turf(box)
		if(!source || source.z != listener.z || get_dist(source, listener) >= best_distance)
			continue
		var/datum/component/jukebox/player = box.GetComponent(/datum/component/jukebox)
		if(!player?.active || player.current_jukeinfo != info || !jukebox_area_allows(listener, box, get_jukebox_area_limit(get_area(box))))
			continue
		var/datum/track/song = info[JUKE_TRACK]
		best_distance = get_dist(source, listener)
		var/elapsed = jukebox_catchup_seconds(info[JUKE_START_REAL], info[JUKE_START])
		result = list(
			"source" = box.name,
			"distance" = best_distance,
			"title" = song.song_title || song.song_name,
			"artist" = song.song_artist,
			"elapsed" = elapsed,
			"duration" = max(1, song.play_end_ds - song.play_start_ds) / (1 SECONDS),
			"bpm" = song.bpm_confidence >= 0.1 ? song.bpm : 0,
			"phase" = (elapsed + info[JUKE_OFFSET]) * (1 SECONDS) - song.beat_offset_ds,
		)
	return result

#undef JUKE_TRACK
#undef JUKE_CHANNEL
#undef JUKE_BOX
#undef JUKE_FALLOFF
#undef JUKE_SOUND
#undef JUKE_PERSONAL
#undef JUKE_SENT
#undef JUKE_AREA_LIMIT
#undef JUKE_START
#undef JUKE_START_REAL
#undef JUKE_GAIN
#undef JUKE_OFFSET

#undef JUKEBOX_HEARING_RANGE
#undef JUKEBOX_AUDIBLE_GAIN
#undef JUKEBOX_SOUND_X
#undef JUKEBOX_SOUND_Y
#undef JUKEBOX_SOUND_Z
