#define REPLAY_BATCH_SIZE 512
#define REPLAY_APPEARANCE_LIMIT 32768
// У клетки постоянный адрес. Мобильные объекты могут повторно получить адрес удалённого объекта.
#define REPLAY_ID(A) (ismovable(A) ? A.UID() : "\ref[A]")

SUBSYSTEM_DEF(replay)
	name = "Round Replay"
	init_order = INIT_ORDER_STATPANELS
	runlevels = RUNLEVELS_DEFAULT | RUNLEVEL_LOBBY
	wait = 1
	flags = SS_BACKGROUND
	var/recording = FALSE
	var/output_path
	var/start_time
	var/list/buffer = list()
	var/list/dirty = list()
	var/list/pending = list()
	var/list/appearances = list()
	var/list/sprite_queue = list()
	var/next_sprite = 0
	var/next_flush = 0
	// Только недавно изменённые объекты. Ссылок на атомы здесь нет.
	var/list/recent_states = list()

/datum/controller/subsystem/replay/Initialize(start_timeofday)
	if(!CONFIG_GET(flag/log_replay) || !GLOB.log_directory)
		can_fire = FALSE
		return ..()
	output_path = "[GLOB.log_directory]/replay.bmr"
	var/part = 1
	while(fexists(output_path))
		output_path = "[GLOB.log_directory]/replay-[++part].bmr"
	write_record(list("BMR", GLOB.round_id, world.maxx, world.maxy, world.maxz, world.icon_size))
	// Начальный снимок выполняется до запуска игры. Время снимка всегда нулевое.
	recording = TRUE
	for(var/atom/entry in world)
		if(!recording)
			return ..()
		capture(entry)
		CHECK_TICK
	start_time = world.time
	write_record(list("ready", 0))
	flush_records()
	return ..()

/datum/controller/subsystem/replay/Recover()
	. = ..()
	recording = SSreplay.recording
	output_path = SSreplay.output_path
	start_time = SSreplay.start_time
	buffer = SSreplay.buffer
	dirty = SSreplay.dirty
	pending = SSreplay.pending
	appearances = SSreplay.appearances
	sprite_queue = SSreplay.sprite_queue
	next_sprite = SSreplay.next_sprite
	recent_states = SSreplay.recent_states
	next_flush = SSreplay.next_flush
	can_fire = SSreplay.can_fire

/datum/controller/subsystem/replay/proc/write_record(list/record)
	buffer += json_encode(record)
	if(length(buffer) >= REPLAY_BATCH_SIZE)
		flush_records()

/datum/controller/subsystem/replay/proc/flush_records()
	if(length(buffer))
		var/error = rustg_log_write(output_path, "[buffer.Join("\n")]\n", "false")
		buffer.Cut()
		if(error)
			recording = FALSE
			can_fire = FALSE
			dirty = list()
			pending = list()
			appearances.Cut()
			sprite_queue.Cut()
			recent_states.Cut()
			log_game("Не удалось записать [output_path]: [error]")
	next_flush = world.time + 1 SECONDS

/datum/controller/subsystem/replay/proc/mark(atom/entry)
	if(!QDELETED(entry) && !isarea(entry))
		dirty[entry] = TRUE

/datum/controller/subsystem/replay/proc/forget(atom/entry)
	dirty -= entry
	pending -= entry
	if(isarea(entry) || (ismovable(entry) && !entry.unique_datum_id))
		return
	var/object_id = REPLAY_ID(entry)
	recent_states -= object_id
	write_record(list("d", isnull(start_time) ? 0 : world.time - start_time, object_id))

/datum/controller/subsystem/replay/proc/event(atom/source, category, message, atom/target)
	var/turf/location = get_turf(source)
	write_record(list("e", isnull(start_time) ? 0 : world.time - start_time, REPLAY_ID(source), category, source.name, "[message]", location?.x, location?.y, location?.z, target ? REPLAY_ID(target) : null))
	// Снимок в момент события нужен для разбора нескольких ударов между проходами подсистемы.
	if(category == "Attack" || category == "Death" || category == "Revive")
		capture(source, defer_sprite = TRUE)
		if(target && target != source)
			capture(target, defer_sprite = TRUE)
	else
		mark(source)
		mark(target)

/datum/controller/subsystem/replay/proc/record_step(atom/movable/entry, forced)
	if(isnull(start_time) || !isturf(entry.loc) || istype(entry, /atom/movable/lighting_object) || istype(entry, /atom/movable/screen))
		return
	var/duration = (!forced && entry.glide_size > 0) ? world.tick_lag * world.icon_size / entry.glide_size : 0
	write_record(list("m", world.time - start_time, REPLAY_ID(entry), duration))

/datum/controller/subsystem/replay/proc/record_lunge(atom/movable/entry, shift_x, shift_y, angle)
	if(!isnull(start_time))
		write_record(list("a", world.time - start_time, REPLAY_ID(entry), shift_x, shift_y, angle))

/datum/controller/subsystem/replay/proc/record_effect(atom/target, image/visual, kind, list/path)
	if(isnull(start_time) || QDELETED(target) || !visual)
		return
	var/key = "fx:\ref[visual.appearance]:[visual.dir]"
	var/list/cached = appearances[key]
	if(!cached)
		if(length(appearances) >= REPLAY_APPEARANCE_LIMIT)
			appearances.Cut()
		cached = list(++next_sprite, visual.appearance, visual.dir)
		appearances[key] = cached
		sprite_queue += list(cached)
	write_record(list("fx", world.time - start_time, REPLAY_ID(target), cached[1], kind, path))

/datum/controller/subsystem/replay/proc/capture(atom/entry, defer_sprite = FALSE)
	if(QDELETED(entry) || isarea(entry) || istype(entry, /atom/movable/lighting_object) || istype(entry, /atom/movable/screen))
		return
	var/elapsed = isnull(start_time) ? 0 : world.time - start_time
	var/atom/container = entry.loc
	if(!container && !isturf(entry))
		forget(entry)
		return
	var/key = "\ref[entry.appearance]:[entry.dir]"
	var/list/cached = appearances[key]
	if(!cached)
		// Удерживаем аппиранс до вытеснения, иначе BYOND переиспользует его номер.
		if(length(appearances) >= REPLAY_APPEARANCE_LIMIT)
			appearances.Cut()
		cached = list(++next_sprite, entry.appearance, entry.dir)
		appearances[key] = cached
		// Движение сохраняет неизменяемый снимок. Сборка PNG идёт в бюджете подсистемы.
		if(defer_sprite)
			sprite_queue += list(cached)
		else
			write_sprite(cached)
	var/obj/item/item = entry
	var/mob/living/actor = entry
	var/parent_id = ismovable(container) ? container.UID() : null
	var/slot = (istype(item) && ismob(container) && (item.item_flags & IN_INVENTORY)) ? item.current_equipped_slot : null
	var/object_id = REPLAY_ID(entry)
	var/hp = istype(actor) ? actor.health : null
	if(!isnull(start_time))
		var/list/previous = recent_states[object_id]
		if(previous && previous[1] == cached[1] && previous[2] == entry.x && previous[3] == entry.y && previous[4] == entry.z \
			&& previous[5] == parent_id && previous[6] == hp && previous[7] == slot && previous[8] == entry.name && previous[9] == entry.type)
			return
		if(length(recent_states) >= REPLAY_APPEARANCE_LIMIT)
			recent_states.Cut()
		recent_states[object_id] = list(cached[1], entry.x, entry.y, entry.z, parent_id, hp, slot, entry.name, entry.type)
	write_record(list("u", elapsed, object_id, entry.x, entry.y, entry.z, cached[1], parent_id, entry.name, "[entry.type]", hp, slot))

/datum/controller/subsystem/replay/proc/write_sprite(list/cached)
	var/image/snapshot = new
	snapshot.appearance = cached[2]
	// У image своё направление. Восстанавливаем его до сборки всех слоёв.
	snapshot.dir = cached[3]
	var/list/offsets = list()
	var/png
	try
		var/icon/flat = getFlatIcon(snapshot, no_anim = TRUE, icon_offsets = offsets)
		if(flat)
			png = icon2base64(flat)
	catch(var/exception/problem)
		log_game("Ошибка спрайта реплея [cached[1]]: [problem]")
	var/matrix/pose = snapshot.transform
	var/list/transform_values = pose ? list(pose.a, pose.b, pose.c, pose.d, pose.e, pose.f) : null
	write_record(list("s", cached[1], istext(png) ? png : "", snapshot.plane, snapshot.layer, \
		snapshot.pixel_x + snapshot.pixel_w - offsets["x"], snapshot.pixel_y + snapshot.pixel_z - offsets["y"], \
		snapshot.dir, snapshot.invisibility, transform_values))

/datum/controller/subsystem/replay/fire(resumed = FALSE)
	if(!recording)
		return
	if(world.time >= next_flush)
		write_record(list("time", world.time - start_time))
		flush_records()
	if(!length(pending))
		pending = dirty
		dirty = list()
	// Чередуем снимки и сборку PNG, чтобы движение не вытесняло обновления экипировки.
	while(length(pending) || length(sprite_queue))
		if(length(pending))
			var/atom/entry = pending[length(pending)]
			pending.len--
			capture(entry, defer_sprite = TRUE)
		if(length(sprite_queue))
			var/list/cached = sprite_queue[length(sprite_queue)]
			sprite_queue.len--
			write_sprite(cached)
		if(MC_TICK_CHECK)
			return

/datum/controller/subsystem/replay/Shutdown()
	if(recording)
		for(var/list/cached as anything in sprite_queue)
			write_sprite(cached)
		sprite_queue.Cut()
		for(var/atom/entry as anything in pending | dirty)
			capture(entry)
		recording = FALSE
		write_record(list("end", world.time - start_time))
		flush_records()
		pending.Cut()
		dirty.Cut()
		appearances.Cut()
		recent_states.Cut()
	return ..()

#undef REPLAY_BATCH_SIZE
#undef REPLAY_APPEARANCE_LIMIT
#undef REPLAY_ID
