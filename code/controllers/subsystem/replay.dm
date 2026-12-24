#define REPLAY_BATCH_SIZE 512
#define REPLAY_APPEARANCE_LIMIT 32768
#define REPLAY_CRYPTO_CHUNK 32768
#define REPLAY_CRYPTO_MAX_SEQUENCE 16777215
#define REPLAY_CRYPTO_QUEUE_LIMIT 16777216
#define REPLAY_SPRITE_RETRY_LIMIT 3
#define REPLAY_SPRITE_RETRY_SLOT 4
#define REPLAY_SHUTDOWN_TIMEOUT (10 SECONDS)
// У клетки постоянный адрес. Мобильные объекты могут повторно получить адрес удалённого объекта.
#define REPLAY_ID(A) (ismovable(A) ? A.UID() : "\ref[A]")

SUBSYSTEM_DEF(replay)
	name = "Round Replay"
	init_order = INIT_ORDER_REPLAY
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
	var/list/sprite_retries = list()
	var/next_sprite = 0
	var/next_flush = 0
	// Только недавно изменённые объекты. Ссылок на атомы здесь нет.
	var/list/recent_states = list()
	var/crypto_id
	var/crypto_secret
	var/crypto_server
	var/crypto_previous
	var/crypto_sequence = 0
	var/list/access_keys = list()
	var/list/crypto_queue = list()
	var/crypto_queued_size = 0
	var/crypto_offset = 1

/datum/controller/subsystem/replay/Initialize(start_timeofday)
	if(!CONFIG_GET(flag/log_replay))
		can_fire = FALSE
		log_game("Запись реплея отключена настройкой LOG_REPLAY (раунд [GLOB.round_id]).")
		return ..()
	if(!GLOB.log_directory)
		report_creation_failure("не задан каталог логов")
		return ..()
	output_path = "[GLOB.log_directory]/replay.bmr"
	var/part = 1
	while(fexists(output_path))
		output_path = "[GLOB.log_directory]/replay-[++part].bmr"
	// Ошибки списка доверенных ограничивают выдачу доступа, но не запись раунда.
	var/list/trusted_config
	var/list/trusted = list()
	var/list/access_config
	try
		trusted_config = read_access_config("[global.config.directory]/replay_trusted.json", "\[")
	catch
		log_game("Не удалось прочитать replay_trusted.json; реплей будет записан без доверенных администраторов (раунд [GLOB.round_id]).")
	if(islist(trusted_config))
		for(var/entry in trusted_config)
			if(!istext(entry))
				log_game("replay_trusted.json: пропущена запись, не являющаяся строкой (раунд [GLOB.round_id]).")
				continue
			var/admin_ckey = ckey(entry)
			if(!length(admin_ckey) || length(admin_ckey) > 64)
				log_game("replay_trusted.json: пропущена запись с пустым или слишком длинным ckey (раунд [GLOB.round_id]).")
				continue
			if(!(admin_ckey in trusted))
				trusted += admin_ckey
			if(length(trusted) >= 128)
				break
	else
		log_game("replay_trusted.json отсутствует или некорректен; реплей будет записан без доверенных администраторов (раунд [GLOB.round_id]).")
	try
		if(fexists("[global.config.directory]/replay_access.json"))
			access_config = read_access_config("[global.config.directory]/replay_access.json", "{")
		else
			access_config = list("server" = rustg_csprng_chacha20(RUSTG_RNG_FORMAT_HEX, 32), "administrators" = list())
	catch
		log_game("Не удалось прочитать replay_access.json; хранилище ключей будет создано заново (раунд [GLOB.round_id]).")
	if(!islist(access_config))
		access_config = list("server" = rustg_csprng_chacha20(RUSTG_RNG_FORMAT_HEX, 32), "administrators" = list())
	if(!islist(access_config["administrators"]))
		access_config["administrators"] = list()
	if(!valid_crypto_hex(access_config["server"], 64))
		access_config["server"] = rustg_csprng_chacha20(RUSTG_RNG_FORMAT_HEX, 32)
	crypto_server = access_config["server"]
	if(!valid_crypto_hex(crypto_server, 64))
		report_creation_failure("неверный идентификатор сервера в хранилище ключей")
		return ..()
	var/list/stored_access_keys = access_config["administrators"]
	access_keys = list()
	var/list/administrators = list()
	for(var/admin_ckey in trusted)
		var/datum/admins/holder = GLOB.admin_datums[admin_ckey]
		if(!holder)
			holder = GLOB.deadmins[admin_ckey]
		var/required_rights = R_ADMIN | R_SENSITIVE
		if(holder?.rank && (holder.rank.rights & required_rights) == required_rights)
			if(!valid_crypto_hex(stored_access_keys[admin_ckey], 64))
				stored_access_keys[admin_ckey] = rustg_csprng_chacha20(RUSTG_RNG_FORMAT_HEX, 32)
			if(!valid_crypto_hex(stored_access_keys[admin_ckey], 64))
				log_game("Не удалось подготовить ключ доступа администратора; запись реплея продолжится без него (раунд [GLOB.round_id]).")
				continue
			administrators += admin_ckey
			access_keys[admin_ckey] = stored_access_keys[admin_ckey]
	if(!length(administrators))
		var/message = "Реплей будет записываться, но доступ к просмотру не получит ни один администратор: список доверенных пуст или ни у кого нет одновременно прав R_ADMIN и R_SENSITIVE (раунд [GLOB.round_id])."
		log_game(message)
		message_admins(message)
	// Копию открытых событий на диск не пишем. Сохраняем только секретный конфиг.
	rustg_file_write(json_encode(access_config), "[global.config.directory]/replay_access.json")
	if(file2text("[global.config.directory]/replay_access.json") != json_encode(access_config))
		log_game("Не удалось сохранить replay_access.json; запись реплея продолжится, но новые ключи доступа могут быть недоступны после перезапуска (раунд [GLOB.round_id]).")
	crypto_id = rustg_csprng_chacha20(RUSTG_RNG_FORMAT_HEX, 32)
	crypto_secret = rustg_csprng_chacha20(RUSTG_RNG_FORMAT_HEX, 32)
	if(!valid_crypto_hex(crypto_id, 64) || !valid_crypto_hex(crypto_secret, 64))
		report_creation_failure("генератор случайных чисел вернул некорректный ключ")
		return ..()
	var/list/wrapped = list()
	try
		for(var/admin_ckey in administrators)
			wrapped[admin_ckey] = crypt_text(crypto_secret, "BlueMoonReplayWrap/[access_keys[admin_ckey]]/[crypto_id]/[admin_ckey]")
	catch
		report_creation_failure("не удалось защитить ключ раунда")
		return ..()
	var/wrapped_json = length(wrapped) ? json_encode(wrapped) : "{}"
	var/signature
	try
		signature = crypto_tag("BMRSEC02/[crypto_id]/[crypto_server]/[wrapped_json]", "header")
		if(valid_crypto_hex(signature, 32))
			crypto_previous = rustg_hash_string(RUSTG_HASH_SHA256, signature)
	catch
		signature = null
	if(!valid_crypto_hex(signature, 32) || !valid_crypto_hex(crypto_previous, 64))
		report_creation_failure("не удалось сформировать подпись заголовка")
		return ..()
	if(!text2file(json_encode(list("BMRSEC02", crypto_id, crypto_server, wrapped_json, signature)), output_path))
		report_creation_failure("не удалось создать файл [output_path]")
		return ..()
	write_record(list("BMR", GLOB.round_id, world.maxx, world.maxy, world.maxz, world.icon_size))
	// Начальный снимок выполняется до запуска игры. Время снимка всегда нулевое.
	log_game("Начат начальный снимок реплея: [output_path] (раунд [GLOB.round_id]).")
	recording = TRUE
	// Копия списка: capture и уступки тика могут создавать и удалять атомы.
	var/list/start_atoms = world.contents.Copy()
	var/captured_count = 0
	for(var/atom/entry in start_atoms)
		if(!recording)
			return ..()
		try
			capture(entry)
			drain_crypto()
		catch(var/exception/problem)
			stop_recording("ошибка начального снимка: [problem]")
			return ..()
		captured_count++
		if(captured_count % 50000 == 0)
			log_game("Начальный снимок реплея: обработано [captured_count] из [length(start_atoms)] объектов (раунд [GLOB.round_id]).")
		CHECK_TICK
	if(!recording)
		return ..()
	start_time = world.time
	write_record(list("ready", 0))
	flush_records()
	while(length(crypto_queue) && can_fire)
		drain_crypto()
		CHECK_TICK
	if(recording)
		log_game("Начальный снимок реплея завершён, запись запущена: [output_path] (раунд [GLOB.round_id]).")
	return ..()

/datum/controller/subsystem/replay/proc/report_creation_failure(reason)
	can_fire = FALSE
	var/message = "Реплей не создан: [reason] (раунд [GLOB.round_id])."
	log_game(message)
	message_admins(message)

/client/proc/retry_replay_creation()
	set name = "Перезагрузить реплей"
	set category = "Debug"
	set desc = "Повторить попытку создания файла реплея, если он не был создан."
	if(!check_rights(R_SERVER))
		return
	if(SSreplay.recording || SSreplay.can_fire)
		to_chat(src, span_warning("Запись реплея уже активна или ещё не завершилась ошибкой."))
		return
	if(SSreplay.output_path && fexists(SSreplay.output_path))
		to_chat(src, span_warning("Файл реплея уже существует: [SSreplay.output_path]. Повторная попытка отменена."))
		return
	log_admin("[key_name(src)] повторно запустил создание реплея (раунд [GLOB.round_id]).")
	message_admins("[key_name_admin(src)] повторно запускает создание реплея.")
	SSreplay.can_fire = TRUE
	SSreplay.Initialize(world.time)
	if(SSreplay.recording)
		to_chat(src, span_notice("Запись реплея запущена: [SSreplay.output_path]."))
	else
		to_chat(src, span_warning("Повторная попытка создания реплея не удалась. Проверьте игровой лог."))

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
	sprite_retries = SSreplay.sprite_retries
	next_sprite = SSreplay.next_sprite
	recent_states = SSreplay.recent_states
	next_flush = SSreplay.next_flush
	can_fire = SSreplay.can_fire
	crypto_id = SSreplay.crypto_id
	crypto_secret = SSreplay.crypto_secret
	crypto_server = SSreplay.crypto_server
	crypto_previous = SSreplay.crypto_previous
	crypto_sequence = SSreplay.crypto_sequence
	access_keys = SSreplay.access_keys
	crypto_queue = SSreplay.crypto_queue
	crypto_queued_size = SSreplay.crypto_queued_size
	crypto_offset = SSreplay.crypto_offset

/datum/controller/subsystem/replay/proc/read_access_config(path, root_character)
	var/raw = file2text(path)
	if(!istext(raw) || !length(raw))
		log_game("Конфигурация реплея [path]: файл отсутствует, пуст или недоступен для чтения")
		return null
	// Редакторы Windows могут добавлять UTF-8 BOM, который json_decode не принимает.
	var/bom = ascii2text(65279)
	if(copytext(raw, 1, length(bom) + 1) == bom)
		raw = copytext(raw, length(bom) + 1)
	raw = trim(raw)
	if(length(raw) && copytext(raw, 1, 2) != root_character)
		// Служебный префикс (например, BOM в иной кодировке): корень обязан быть первым символом.
		var/root_position = findtext(raw, root_character)
		if(root_position > 1)
			raw = trim(copytext(raw, root_position))
	if(!length(raw) || copytext(raw, 1, 2) != root_character || !rustg_json_is_valid(raw))
		log_game("Конфигурация реплея [path]: ожидается корректный JSON UTF-8, начинающийся с [root_character]. Проверьте кодировку, кавычки и отсутствие комментариев")
		return null
	try
		return json_decode(raw)
	catch
		// Не включаем содержимое файла в ошибку: конфиг доступа содержит секреты.
		log_game("Конфигурация реплея [path]: JSON не поддерживается декодером BYOND")
		return null

/datum/controller/subsystem/replay/proc/valid_crypto_hex(value, size)
	if(!istext(value) || length(value) != size)
		return FALSE
	// Блоками: copytext на длинной строке сканирует от начала, цикл посимвольно квадратичен.
	for(var/block_start = 1; block_start <= size; block_start += 256)
		var/block_size = min(256, size - block_start + 1)
		var/block = copytext(value, block_start, block_start + block_size)
		for(var/index in 1 to block_size)
			if(!findtext("0123456789abcdef", copytext(block, index, index + 1)))
				return FALSE
	return TRUE

/datum/controller/subsystem/replay/proc/crypt_text(data, seed)
	var/stream = rustg_prng_chacha20_seeded(RUSTG_RNG_FORMAT_HEX, length(data), seed)
	if(!valid_crypto_hex(stream, length(data) * 2))
		CRASH("Не удалось получить поток шифрования реплея")
	var/list/result = list()
	// Блоками по 256 байт: copytext/text2ascii на длинных строках сканируют от начала.
	for(var/block_start = 1; block_start <= length(data); block_start += 256)
		var/block_size = min(256, length(data) - block_start + 1)
		var/data_block = copytext(data, block_start, block_start + block_size)
		var/stream_block = copytext(stream, (block_start - 1) * 2 + 1, (block_start - 1) * 2 + block_size * 2 + 1)
		for(var/index in 1 to block_size)
			result += num2hex(text2ascii(data_block, index) ^ hex2num(copytext(stream_block, index * 2 - 1, index * 2 + 1)), 2)
	return lowertext(result.Join())

/datum/controller/subsystem/replay/proc/crypto_tag(message, sequence)
	// Для каждого блока свой одноразовый ключ Poly1305; вход — SHA-256 сообщения в hex.
	var/key = rustg_prng_chacha20_seeded(RUSTG_RNG_FORMAT_HEX, 32, "BlueMoonReplayTag/[crypto_secret]/[crypto_id]/[sequence]")
	if(!valid_crypto_hex(key, 64))
		CRASH("Не удалось создать ключ проверки целостности реплея")
	return poly1305(rustg_hash_string(RUSTG_HASH_SHA256, message), key)

/datum/controller/subsystem/replay/proc/poly1305(message, key)
	// RFC 8439, раздел 2.5. Основание 256: промежуточные числа точно помещаются в DM float.
	var/list/multiplier = list()
	var/list/accumulator = list()
	multiplier.len = 16
	accumulator.len = 17
	for(var/index in 1 to 17)
		accumulator[index] = 0
		if(index <= 16)
			var/value = hex2num(copytext(key, index * 2 - 1, index * 2 + 1))
			if(index == 4 || index == 8 || index == 12 || index == 16)
				value &= 15
			if(index == 5 || index == 9 || index == 13)
				value &= 252
			multiplier[index] = value
	for(var/offset = 1; offset <= length(message); offset += 16)
		var/chunk_size = min(16, length(message) - offset + 1)
		for(var/index in 1 to chunk_size)
			accumulator[index] += text2ascii(message, offset + index - 1)
		accumulator[chunk_size + 1] += 1
		var/list/product = list()
		product.len = 34
		for(var/index in 1 to 34)
			product[index] = 0
		for(var/left in 1 to 17)
			for(var/right in 1 to 16)
				product[left + right - 1] += accumulator[left] * multiplier[right]
		for(var/index in 1 to 33)
			product[index + 1] += round(product[index] / 256)
			product[index] %= 256
		// 256^17 = 2^136 = 320 (mod 2^130 - 5).
		for(var/index = 34; index >= 18; index--)
			product[index - 17] += product[index] * 320
		for(var/index in 1 to 17)
			accumulator[index] = product[index]
		while(TRUE)
			for(var/index in 1 to 16)
				accumulator[index + 1] += round(accumulator[index] / 256)
				accumulator[index] %= 256
			var/overflow = round(accumulator[17] / 4)
			accumulator[17] %= 4
			if(!overflow)
				break
			accumulator[1] += overflow * 5
		var/subtract_modulus = accumulator[17] == 3 && accumulator[1] >= 251
		for(var/index in 2 to 16)
			if(accumulator[index] != 255)
				subtract_modulus = FALSE
		if(subtract_modulus)
			accumulator[1] -= 251
			for(var/index in 2 to 17)
				accumulator[index] = 0
	var/list/result = list()
	var/carry = 0
	for(var/index in 1 to 16)
		var/value = accumulator[index] + hex2num(copytext(key, 32 + index * 2 - 1, 32 + index * 2 + 1)) + carry
		carry = round(value / 256)
		result += num2hex(value % 256, 2)
	return lowertext(result.Join())

/datum/controller/subsystem/replay/proc/write_crypto_block(data, final_frame = 0)
	if(!can_fire)
		return
	try
		if(crypto_sequence > REPLAY_CRYPTO_MAX_SEQUENCE)
			CRASH("Исчерпан счётчик блоков реплея")
		var/cipher = length(data) ? crypt_text(data, "BlueMoonReplayData/[crypto_secret]/[crypto_id]/[num2text(crypto_sequence, 20)]") : ""
		var/signature = crypto_tag("BMRSEC02/[crypto_id]/[num2text(crypto_sequence, 20)]/[final_frame]/[crypto_previous]/[cipher]", num2text(crypto_sequence, 20))
		if(!valid_crypto_hex(signature, 32) || !text2file(json_encode(list("block", num2text(crypto_sequence, 20), final_frame, cipher, signature)), output_path))
			CRASH("Не удалось сохранить зашифрованный блок реплея")
		crypto_previous = rustg_hash_string(RUSTG_HASH_SHA256, signature)
		crypto_sequence++
	catch
		stop_recording("ошибка шифрования или записи блока")

/datum/controller/subsystem/replay/proc/stop_recording(reason)
	if(!recording && !can_fire)
		return
	recording = FALSE
	can_fire = FALSE
	buffer.Cut()
	dirty.Cut()
	pending.Cut()
	appearances.Cut()
	sprite_queue.Cut()
	sprite_retries.Cut()
	recent_states.Cut()
	crypto_queue.Cut()
	crypto_queued_size = 0
	crypto_offset = 1
	crypto_secret = null
	var/message = "Запись реплея остановлена: [reason] (раунд [GLOB.round_id])."
	log_game(message)
	message_admins(message)

/datum/controller/subsystem/replay/proc/write_record(list/record)
	if(!can_fire)
		return
	buffer += json_encode(record)
	if(length(buffer) >= REPLAY_BATCH_SIZE)
		flush_records()

/datum/controller/subsystem/replay/proc/flush_records()
	if(length(buffer))
		// Base64 переносит UTF-8 через DM без двоичных строк и нулевых байтов.
		var/data = rustg_encode_base64("[buffer.Join("\n")]\n")
		buffer.Cut()
		if(!length(data) || length(data) > REPLAY_CRYPTO_QUEUE_LIMIT - crypto_queued_size)
			stop_recording("очередь шифрования переполнена или ошибка base64")
			return
		crypto_queue += list(data)
		crypto_queued_size += length(data)
	next_flush = world.time + 1 SECONDS

/datum/controller/subsystem/replay/proc/drain_crypto()
	// Внутри блока нет сна. Номер и MAC фиксируются до уступки бюджету подсистемы.
	while(length(crypto_queue) && can_fire)
		var/data = crypto_queue[1]
		write_crypto_block(copytext(data, crypto_offset, crypto_offset + REPLAY_CRYPTO_CHUNK))
		if(!can_fire)
			return FALSE
		crypto_offset += REPLAY_CRYPTO_CHUNK
		if(crypto_offset > length(data))
			crypto_queue.Cut(1, 2)
			crypto_queued_size -= length(data)
			crypto_offset = 1
		if(MC_TICK_CHECK)
			break
	if(!can_fire)
		crypto_queue.Cut()
		crypto_queued_size = 0
	return can_fire && !length(crypto_queue)

/datum/controller/subsystem/replay/proc/mark(atom/entry)
	// Остановка записи очищает очереди; не возвращаем в них ссылки на атомы.
	if(!recording)
		return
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
	if(!recording || isnull(start_time) || QDELETED(target) || !visual)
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
	// Событие могло остановить запись уже после входа в составную операцию.
	if(!recording || QDELETED(entry) || isarea(entry) || istype(entry, /atom/movable/lighting_object) || istype(entry, /atom/movable/screen))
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
	var/failure
	try
		var/icon/flat = getFlatIcon(snapshot, no_anim = TRUE, icon_offsets = offsets)
		if(flat)
			png = icon2base64(flat)
			// Пустая строка не PNG: icon2base64 так сообщает об ошибке сохранения.
			if(!istext(png) || !length(png))
				failure = "пустой PNG"
	catch(var/exception/problem)
		failure = problem
	if(failure)
		// Кэш создаётся из трёх полей; добавляем слот до чтения счётчика повторов.
		cached.len = max(length(cached), REPLAY_SPRITE_RETRY_SLOT)
		cached[REPLAY_SPRITE_RETRY_SLOT] = (isnum(cached[REPLAY_SPRITE_RETRY_SLOT]) ? cached[REPLAY_SPRITE_RETRY_SLOT] : 0) + 1
		if(cached[REPLAY_SPRITE_RETRY_SLOT] <= REPLAY_SPRITE_RETRY_LIMIT)
			// ID уже мог попасть в записанные ссылки: успешный повтор даст им PNG.
			sprite_retries += list(cached)
			return
		log_game("Ошибка спрайта реплея [cached[1]]: [failure] (повторы исчерпаны)")
	var/matrix/pose = snapshot.transform
	var/list/transform_values = pose ? list(pose.a, pose.b, pose.c, pose.d, pose.e, pose.f) : null
	var/offset_x = isnum(offsets["x"]) ? offsets["x"] : 0
	var/offset_y = isnum(offsets["y"]) ? offsets["y"] : 0
	write_record(list("s", cached[1], istext(png) ? png : "", snapshot.plane, snapshot.layer, \
		snapshot.pixel_x + snapshot.pixel_w - offset_x, snapshot.pixel_y + snapshot.pixel_z - offset_y, \
		snapshot.dir, snapshot.invisibility, transform_values))

/datum/controller/subsystem/replay/fire(resumed = FALSE)
	if(!recording)
		return
	if(world.time >= next_flush)
		write_record(list("time", world.time - start_time))
		flush_records()
	if(!drain_crypto())
		return
	// Повторяем неудачные сборки по одной за проход, чтобы файловая операция успела восстановиться.
	if(length(sprite_retries))
		var/list/cached = sprite_retries[length(sprite_retries)]
		sprite_retries.len--
		write_sprite(cached)
	if(!recording)
		return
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
		while(length(sprite_retries))
			var/list/cached = sprite_retries[length(sprite_retries)]
			sprite_retries.len--
			write_sprite(cached)
		for(var/atom/entry as anything in pending | dirty)
			capture(entry)
		recording = FALSE
		write_record(list("end", world.time - start_time))
		flush_records()
		var/deadline = world.time + REPLAY_SHUTDOWN_TIMEOUT
		while(length(crypto_queue) && can_fire && world.time <= deadline)
			drain_crypto()
			CHECK_TICK
		if(length(crypto_queue))
			can_fire = FALSE
			var/message = "Реплей остался незавершённым: шифрование не успело обработать очередь при остановке (раунд [GLOB.round_id])."
			log_game(message)
			message_admins(message)
		write_crypto_block("", 1)
		crypto_queue.Cut()
		crypto_queued_size = 0
		crypto_secret = null
		pending.Cut()
		dirty.Cut()
		appearances.Cut()
		recent_states.Cut()
	return ..()

#undef REPLAY_BATCH_SIZE
#undef REPLAY_APPEARANCE_LIMIT
#undef REPLAY_CRYPTO_CHUNK
#undef REPLAY_CRYPTO_MAX_SEQUENCE
#undef REPLAY_CRYPTO_QUEUE_LIMIT
#undef REPLAY_SPRITE_RETRY_LIMIT
#undef REPLAY_SPRITE_RETRY_SLOT
#undef REPLAY_SHUTDOWN_TIMEOUT
#undef REPLAY_ID

/client/proc/replay_access()
	set name = "Replay Access"
	set category = "Admin"
	set desc = "Получить личный доступ к автономному просмотрщику реплеев."
	var/denial = SSreplay.access_denial(src)
	if(denial)
		log_admin("ReplaySystem: [key_name(src)] — отказ в открытии доступа: [denial] (раунд [GLOB.round_id])")
		to_chat(src, span_warning("Доступ к реплеям не выдан: [denial]."))
		return
	var/datum/replay_access_panel/panel = new(src)
	panel.ui_interact(mob)

/datum/controller/subsystem/replay/proc/access_denial(client/user)
	var/required_rights = R_ADMIN | R_SENSITIVE
	if(!user?.holder?.rank || (user.holder.rank.rights & required_rights) != required_rights)
		return "необходимы права R_ADMIN и R_SENSITIVE"
	var/list/trusted = read_access_config("[global.config.directory]/replay_trusted.json", "\[")
	if(!islist(trusted))
		return "список доверенных недоступен или некорректен"
	var/is_trusted = FALSE
	for(var/entry in trusted)
		if(istext(entry) && ckey(entry) == user.ckey)
			is_trusted = TRUE
			break
	if(!is_trusted)
		return "ckey отсутствует в списке доверенных"
	if(!valid_crypto_hex(access_keys[user.ckey], 64) || !valid_crypto_hex(crypto_server, 64))
		return "ключ доступа ещё не подготовлен; обратитесь к оператору и начните новый раунд"
	return null

/datum/replay_access_panel
	var/datum/weakref/owner
	var/revealed = FALSE

/datum/replay_access_panel/New(client/user)
	. = ..()
	owner = WEAKREF(user)

/datum/replay_access_panel/Destroy()
	SStgui.close_uis(src)
	owner = null
	revealed = FALSE
	return ..()

/datum/replay_access_panel/ui_state(mob/user)
	return GLOB.admin_state

/datum/replay_access_panel/ui_status(mob/user, datum/ui_state/state)
	var/required_rights = R_ADMIN | R_SENSITIVE
	if(!user?.client || user.client != owner?.resolve() || !user.client.holder?.rank || (user.client.holder.rank.rights & required_rights) != required_rights)
		return UI_CLOSE
	return UI_INTERACTIVE

/datum/replay_access_panel/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(ui)
		return
	ui = new(user, src, "ReplayAccess", "Доступ к ReplaySystem")
	ui.set_autoupdate(FALSE)
	if(!ui.open())
		if(!QDELETED(ui))
			qdel(ui)
		if(!QDELETED(src))
			qdel(src)
		return
	log_admin("ReplaySystem: [key_name(user)] открыл окно личного доступа (раунд [GLOB.round_id])")

/datum/replay_access_panel/ui_data(mob/user)
	if(ui_status(user, null) != UI_INTERACTIVE)
		return list()
	var/denial = SSreplay.access_denial(user.client)
	var/list/data = list("ckey" = user.ckey, "error" = denial, "code" = "")
	if(revealed && !denial)
		data["code"] = json_encode(list("version" = 2, "ckey" = user.ckey, "secret" = SSreplay.access_keys[user.ckey], "server" = SSreplay.crypto_server))
	return data

/datum/replay_access_panel/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(action != "reveal" && action != "hide")
		return
	var/mob/user = ui.user
	if(usr != user || ui_status(user, state) != UI_INTERACTIVE)
		log_admin("ReplaySystem: [key_name(usr)] — отказ в действии окна доступа: неверный владелец или недостаточно прав (раунд [GLOB.round_id])")
		return TRUE
	if(action == "hide")
		revealed = FALSE
		return TRUE
	var/denial = SSreplay.access_denial(user.client)
	if(denial)
		revealed = FALSE
		log_admin("ReplaySystem: [key_name(user)] — отказ в получении кода: [denial] (раунд [GLOB.round_id])")
		return TRUE
	revealed = TRUE
	log_admin("ReplaySystem: [key_name(user)] получил свой личный код доступа (раунд [GLOB.round_id])")
	return TRUE

/datum/replay_access_panel/ui_close(mob/user, datum/tgui/ui)
	qdel(src)
