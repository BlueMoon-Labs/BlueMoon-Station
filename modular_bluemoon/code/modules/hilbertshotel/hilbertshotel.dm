#define STATUS_IDLE "idle"
#define STATUS_ENTERING_ROOM "enter"
/// Сколько статус "enter" считается живым: загрузка шаблона спит в CHECK_TICK,
/// но если чек-ин упал с рантаймом, без протухания игрок остался бы заблокирован до конца раунда
#define HILBERT_ENTERING_STALE_AFTER (1 MINUTES)

/obj/item/hilbertshotel
	name = "Hilbert's Hotel"
	desc = "Сфера, похожая на сложную сеть блюспейсов. Детальное наблюдение, кажется, вызывает у вас головную боль, поскольку вы пытаетесь постичь бесконечное количество бесконечно различных точек на его поверхности."
	icon_state = "hilbertshotel"
	w_class = WEIGHT_CLASS_GIGANTIC
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	var/rooms_can_be_locked = FALSE
	var/is_ghost_cafe = FALSE
	var/ruinSpawned = FALSE
	var/list/list/mob_dorms = list()
	var/list/activeRooms = list()
	var/list/storedRooms = list()
	var/list/checked_in_ckeys = list()
	var/list/lockedRooms = list()
	/// Номера комнат, для которых прямо сейчас спит создание/восстановление (загрузка шаблона
	/// отпускает тик): второй параллельный вход в тот же номер плодил комнату-двойник,
	/// перезаписывал activeRooms/storedRooms и при следующем восстановлении удалял вещи игрока
	var/list/rooms_in_flight = list()
	/// Область, в которую прямо сейчас едет MobTransfer(). Пока перенос не закончен,
	/// консервировать её нельзя: питомец на поводке, отброшенный назад собственным
	/// Moved()-обработчиком, дёргал area/Exited() у ещё пустой комнаты, storeRoom()
	/// сносил резервацию, и хозяина следом ставило на голый космос.
	var/area/transfer_target
	/// Области комнат, которым сфера проставила parentSphere: область живёт дольше резервации и иначе держит удалённую сферу.
	var/list/area/hilbertshotel/linked_room_areas = list()
	light_color = "#5692d6"
	light_range = 5
	light_power = 3
	/// По стандарту отключает квирк на ночное зрение
	var/disable_night_vision = TRUE
	/// У кого снимаем квирк ночного зрения
	var/list/nv_blocked_mobs = list()

/obj/item/hilbertshotel/ghostdojo
	name = "Infinite Dormitories"
	anchored = TRUE
	interaction_flags_atom = INTERACT_ATOM_ATTACK_HAND

/obj/item/hilbertshotel/ghostdojo/ghostcafe
	rooms_can_be_locked = TRUE
	is_ghost_cafe = TRUE

/obj/item/hilbertshotel/Initialize(mapload)
	. = ..()
	if(!length(SShilbertshotel.hotel_map_list) && CONFIG_GET(flag/hilbertshotel_enabled))
		INVOKE_ASYNC(SShilbertshotel, TYPE_PROC_REF(/datum/controller/subsystem/hilbertshotel, prepare_rooms))

	SShilbertshotel.all_hilbert_spheres += src

/obj/item/hilbertshotel/Destroy()
	SShilbertshotel.all_hilbert_spheres -= src
	transfer_target = null // жёсткая ссылка на область, если сферу снесли посреди переноса
	ejectRooms()
	for(var/area/hilbertshotel/room_area as anything in linked_room_areas)
		if(room_area.parentSphere == src)
			room_area.parentSphere = null
	linked_room_areas.Cut()
	return ..()

/obj/item/hilbertshotel/attack(mob/living/M, mob/living/user)
	if(M.mind)
		to_chat(user, span_notice("You invite [M] to the hotel."))
		ui_interact(user)
	else
		to_chat(user, span_warning("[M] is not intelligent enough to understand how to use this device!"))

/obj/item/hilbertshotel/attack_self(mob/user)
	. = ..()
	ui_interact(user)

/obj/item/hilbertshotel/attackby(obj/item/I, mob/user, params)
	. = ..()
	ui_interact(user)

/obj/item/hilbertshotel/ui_interact(mob/user, datum/tgui/ui)
	if(!check_user(user))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "HilbertsHotelCheckout")
		ui.set_autoupdate(TRUE)
		ui.open()

/obj/item/hilbertshotel/proc/calc_donator_tier(ckey)
	return is_donator_group(ckey, DONATOR_GROUP_TIER_1) ? DONATOR_GROUP_TIER_1 : DONATOR_GROUP_NONE

/obj/item/hilbertshotel/ui_static_data(mob/user)
	. = ..()

	// Shouldn't change during the round so we may as well cache it
	.["hotel_map_list"] = list()
	for(var/template in SShilbertshotel.hotel_map_list)
		var/datum/map_template/hilbertshotel/room_template = SShilbertshotel.hotel_map_list[template]
		.["hotel_map_list"] += list(list(
			"name" = room_template.name,
			"category" = room_template.category,
			"donator_tier" = room_template.donator_tier,
			"available" = room_template.is_allowed_for(user.key)
		))

/obj/item/hilbertshotel/ui_data(mob/user)
	var/list/data = list()

	if(!SShilbertshotel.user_data[user.ckey])
		SShilbertshotel.user_data[user.ckey] = list(
			"room_number" = 1,
			"template" = SShilbertshotel.default_template,
			"donator_tier" = calc_donator_tier(user.ckey),
			"status" = STATUS_IDLE
		)

	data["current_room"] = SShilbertshotel.user_data[user.ckey]["room_number"]
	data["selected_template"] = SShilbertshotel.user_data[user.ckey]["template"]
	data["user_donator_tier"] = SShilbertshotel.user_data[user.ckey]["donator_tier"]
	data["user_ckey"] = user.ckey
	data["nv_block"] = disable_night_vision


	data["active_rooms"] = list()
/*
	for(var/room_number in SShilbertshotel.room_data)
		var/list/room = SShilbertshotel.room_data["[room_number]"]
		if(room["room_preferences"]["visibility"] == ROOM_VISIBLE && (room["is_ghost_cafe"] == is_ghost_cafe || !CONFIG_GET(flag/hilbertshotel_ghost_cafe_restricted)))
			data["active_rooms"] += list(list(
				"number" = room_number,
				"occupants" = SShilbertshotel.generate_occupant_list(room_number),
				"room_preferences" = room["room_preferences"]
			))
*/
	data["conservated_rooms"] = list()
/*
	for(var/room_number in SShilbertshotel.conservated_rooms)
		var/list/room = SShilbertshotel.conservated_rooms[room_number]
		var/visibility = room["room_preferences"]["visibility"]
		if(room["is_ghost_cafe"] != is_ghost_cafe && CONFIG_GET(flag/hilbertshotel_ghost_cafe_restricted))
			continue
		switch(visibility)
			if(ROOM_VISIBLE)
				data["conservated_rooms"] += list(list(
					"number" = room_number,
					"room_preferences" = room["room_preferences"]
					))
			if(ROOM_GUESTS_ONLY)
				if((user.mind in room["access_restrictions"]["trusted_guests"]) || (user.mind == room["access_restrictions"]["room_owner"]))
					data["conservated_rooms"] += list(list(
						"number" = room_number,
						"room_preferences" = room["room_preferences"]
					))
			if(ROOM_CLOSED)
				if((user.mind == room["access_restrictions"]["room_owner"]))
					data["conservated_rooms"] += list(list(
						"number" = room_number,
						"room_preferences" = room["room_preferences"]
					))
*/
	return data

/obj/item/hilbertshotel/ui_act(action, params)
	. = ..()
	if(.) // Orange eye; updates but is not interactive
		return

	if(QDELETED(usr) || !usr.ckey)
		return
	var/mob/living/user = usr

	if(!SShilbertshotel.user_data[user.ckey])
		SShilbertshotel.user_data[user.ckey] = list(
			"room_number" = 1,
			"template" = SShilbertshotel.default_template,
			"status" = STATUS_IDLE
		)
	SShilbertshotel.user_data[user.ckey]["donator_tier"] = calc_donator_tier(user.ckey)
	if(SShilbertshotel.user_data[user.ckey]["status"] == null)
		SShilbertshotel.user_data[user.ckey]["status"] = STATUS_IDLE

	user.DelayNextAction(CLICK_CD_RAPID)
	switch(action)
		if("update_room")
			var/new_room = params["room"]
			if(!isnum(new_room) || new_room < 1 || new_room > SHORT_REAL_LIMIT || new_room != round(new_room))
				return FALSE
			SShilbertshotel.user_data[user.ckey]["room_number"] = new_room
			return TRUE

		if("select_room")
			var/template_name = params["room"]
			if(!(template_name in SShilbertshotel.hotel_map_list))
				return FALSE
			var/datum/map_template/hilbertshotel/room_template = SShilbertshotel.hotel_map_list[template_name]
			if(!room_template.is_allowed_for(user.key))
				return FALSE
			//проверка тира
			if(room_template.donator_tier > DONATOR_GROUP_NONE \
				&& calc_donator_tier(user.ckey) < room_template.donator_tier)
				to_chat(user, span_warning("This room requires donator tier [room_template.donator_tier]!"))
				return FALSE
			SShilbertshotel.user_data[user.ckey]["template"] = template_name
			return TRUE

		if("checkin")
			// Заселение может передать клиент другому телу: статус принадлежит исходному ckey.
			var/list/checkin_data = SShilbertshotel.user_data[user.ckey]
			// Статус протухает: если прошлый чек-ин умер с рантаймом, вечный "enter"
			// молча блокировал бы игроку все инфинити до конца раунда
			if(SShilbertshotel.user_data[user.ckey]["status"] == STATUS_ENTERING_ROOM \
				&& world.time - SShilbertshotel.user_data[user.ckey]["entering_since"] < HILBERT_ENTERING_STALE_AFTER)
				to_chat(user, span_warning("Комната уже готовится, подождите..."))
				return FALSE
			var/template = SShilbertshotel.user_data[user.ckey]["template"]
			// Номер берём из интерфейса: user_data мог не обновиться (потерянный update_room),
			// и чек-ин молча вёл в старый номер вместо введённого
			var/room_number = params["room"]
			if(!isnum(room_number))
				room_number = SShilbertshotel.user_data[user.ckey]["room_number"]
			if(!isnum(room_number) || room_number < 1 || room_number > SHORT_REAL_LIMIT || room_number != round(room_number))
				return FALSE
			checkin_data["room_number"] = room_number
			if(!template || !(template in SShilbertshotel.hotel_map_list))
				return FALSE
			var/datum/map_template/hilbertshotel/room_template = SShilbertshotel.hotel_map_list[template]
			if(!room_template.is_allowed_for(user.key))
				return FALSE
			//проверка тира
			if(room_template.donator_tier > DONATOR_GROUP_NONE \
				&& calc_donator_tier(user.ckey) < room_template.donator_tier)
				to_chat(user, span_warning("This room requires donator tier [room_template.donator_tier]!"))
				return FALSE
			SShilbertshotel.user_data[user.ckey]["status"] = STATUS_ENTERING_ROOM
			SShilbertshotel.user_data[user.ckey]["entering_since"] = world.time
			if(type == /obj/item/hilbertshotel)
				user = istype(loc, /mob/living) ? loc : user
			try
				promptAndCheckIn(user, user, room_number, template)
			catch(var/exception/checkin_error)
				checkin_data["status"] = STATUS_IDLE
				throw checkin_error
			checkin_data["status"] = STATUS_IDLE
			return TRUE

		if("toggle_night_vision")
			disable_night_vision = !disable_night_vision
			if(!disable_night_vision)
				for(var/mob/living/L in nv_blocked_mobs)
					if(!QDELETED(L) && !L.has_quirk(/datum/quirk/night_vision))
						L.add_quirk(/datum/quirk/night_vision, FALSE)
				nv_blocked_mobs.Cut()
			return TRUE

/obj/item/hilbertshotel/proc/check_user(mob/user, pulled = FALSE)
	. = FALSE
	var/static/list/protected_jobs = list(
		"Captain", "NanoTrasen Representative", "Head of Personnel", "Quartermaster", "Chief Engineer", "Chief Medical Officer", "Research Director", "Head of Security",
		"Security Officer", "Blueshield", "Peacekeeper", "Brig Physician", "Warden", "Detective"
	)
	// Защита от NonCon без последствий для важных ролей
	if(pulled && iscarbon(user))
		var/mob/living/carbon/C = user
		if((C.stat > CONSCIOUS || C.restrained(TRUE)) && ((user.job in protected_jobs) || (user.mind?.assigned_role in protected_jobs)) \
			&& !is_hilbert_hotel_zlevel(user.z))
			return
	if(GLOB.master_mode == "Extended")
		return TRUE
	if(!user.mind)
		return TRUE

	var/datum/mind/mind = user.mind
	if(mind.has_antag_datum(/datum/antagonist/ghost_role))
		return TRUE
	if(!(mind.antag_datums || HAS_MIND_TRAIT(user, TRAIT_MINDSHIELD)))
		return TRUE
	if(mind.has_antag_datum(/datum/antagonist/ashwalker))
		return TRUE
	if(mind.has_antag_datum(/datum/antagonist/gang))
		return TRUE

	to_chat(user, span_warning("Your special role doesn't allow you to enter infinity dormitory."))

/obj/item/hilbertshotel/proc/promptAndCheckIn(mob/user, mob/target, room_number, template)
	//SPLURT EDIT - max infinidorms rooms
	var/max_rooms = CONFIG_GET(number/max_infinidorms)
	if(!max_rooms)
		playsound(src, 'sound/machines/terminal_error.ogg', 15, 1)
		to_chat(user, span_warning("We're currently not offering service, please come back another day!"))
		return FALSE

	if(!mob_dorms[user] || !mob_dorms[user].Find(room_number)) //BLUEMOON ADD владелец комнаты может зайти в комнату даже если она закрыта и активна
		if(activeRooms.len && activeRooms["[room_number]"])	//лесенка ради удобства восприятия, точно-точно говорю
			if(lockedRooms.len && lockedRooms["[room_number]"])
				to_chat(user, span_warning("You cant enter in locked room, contact with room owner."))
				return FALSE										//BLUEMOON ADD END
	if(max_rooms > 0 && mob_dorms[user]?.len >= max_rooms && !activeRooms["[room_number]"] && !storedRooms["[room_number]"])
		to_chat(user, span_warning("Your free trial of Hilbert's Hotel has ended! Please select one of the rooms you've already visited."))
		room_number = input(user, "Select one of your previous rooms", "Room number") as null|anything in mob_dorms[user]

	//SPLURT EDIT END
	if(!room_number)
		return FALSE
	if(!user.CanReach(src))
		to_chat(user, span_warning("Вы слишком далеко от сферы!"))
		return FALSE
	if(room_number > SHORT_REAL_LIMIT)
		to_chat(user, span_warning("You have to check out the first [SHORT_REAL_LIMIT] rooms before you can go to a higher numbered one!"))
		return FALSE
	if((room_number < 1) || (room_number != round(room_number)))
		to_chat(user, span_warning("That is not a valid room number!"))
		return FALSE
	if(!isturf(loc))
		if((loc == user) || (loc.loc == user) || (loc.loc in user.contents) || (loc in user.GetAllContents(type)))		//short circuit, first three checks are cheaper and covers almost all cases (loc.loc covers hotel in box in backpack).
			forceMove(get_turf(user))

	if(!SShilbertshotel.storageTurf) //Blame subsystems for not allowing... huh...
		SShilbertshotel.setup_storage_turf()
	checked_in_ckeys |= user.ckey		//if anything below runtimes, guess you're outta luck!
	if(tryActiveRoom(room_number, user))
		return TRUE
	if(tryStoredRoom(room_number, user))
		return TRUE
	return sendToNewRoom(room_number, user, template)

/// Все зоны отеля внутри резервации комнаты. Можно использовать несколько типов /area для одной комнаты.
/obj/item/hilbertshotel/proc/get_reservation_areas(datum/turf_reservation/currentReservation)
	. = list()
	if(!currentReservation)
		return
	for(var/turf/T in currentReservation.reserved_turfs)
		var/area/A = T.loc
		if(istype(A, /area/hilbertshotel))
			. |= A

/// Помечает номер комнаты "в работе" на время спящих операций (загрузка шаблона отпускает тик).
/// FALSE = кто-то уже создаёт/восстанавливает эту комнату - параллельный вход плодил двойников.
/// Метка протухает: рантайм внутри спящей секции не должен запирать номер до конца раунда.
/obj/item/hilbertshotel/proc/room_op_begin(roomNumber, mob/user)
	var/started_at = rooms_in_flight["[roomNumber]"]
	if(started_at && world.time - started_at < HILBERT_ENTERING_STALE_AFTER)
		if(user)
			to_chat(user, span_warning("Эта комната уже готовится, попробуйте через пару секунд."))
		return FALSE
	rooms_in_flight["[roomNumber]"] = world.time
	return TRUE

/obj/item/hilbertshotel/proc/room_op_end(roomNumber)
	rooms_in_flight -= "[roomNumber]"

/// Загрузка комнаты спит десятки тиков: за это время сферу могли удалить, а гость - отойти, упасть или исчезнуть.
/obj/item/hilbertshotel/proc/room_load_still_wanted(mob/user)
	if(QDELETED(user))
		return FALSE
	if(QDELETED(src) || !user.CanReach(src) || user.incapacitated())
		to_chat(user, span_warning("Пока сфера готовила комнату, вы потеряли с ней связь. Попробуйте ещё раз."))
		return FALSE
	return TRUE

/// Бросает недогруженную комнату: номер свободен, а резервация и мебель шаблона не остаются висеть в пустоте.
/obj/item/hilbertshotel/proc/abort_room_load(roomNumber, datum/turf_reservation/roomReservation)
	room_op_end(roomNumber)
	for(var/turf/room_turf as anything in roomReservation.reserved_turfs)
		for(var/atom/movable/leftover in room_turf)
			if(istype(leftover, /atom/movable/lighting_object))
				continue
			// Мобы шаблона (гондола, труп из спавнера) уходят вместе с мебелью, иначе остаются на свободных клетках резервации. Игроков и наблюдателей не трогаем.
			if(ismob(leftover))
				var/mob/leftover_mob = leftover
				if(!isliving(leftover_mob) || leftover_mob.key || leftover_mob.mind || leftover_mob.client)
					continue
			qdel(leftover)
	qdel(roomReservation)

/// Общий гвард телепорта: зона приземления обязана быть комнатой отеля.
/// Любой сбой загрузки шаблона раньше молча отправлял игрока в пустой резервный космос.
/obj/item/hilbertshotel/proc/room_landing_valid(datum/turf_reservation/roomReservation, datum/map_template/hilbertshotel/mapTemplate, mob/user)
	var/turf/landing = locate(roomReservation.bottom_left_coords[1] + mapTemplate.landingZoneRelativeX, roomReservation.bottom_left_coords[2] + mapTemplate.landingZoneRelativeY, roomReservation.bottom_left_coords[3])
	if(istype(get_area(landing), /area/hilbertshotel))
		return TRUE
	stack_trace("Hilbert's Hotel: зона приземления комнаты не является областью отеля ([landing ? "[landing.x],[landing.y],[landing.z]" : "null"])")
	if(user)
		to_chat(user, span_warning("Сфера вибрирует и отказывается формировать комнату. Попробуйте ещё раз."))
	return FALSE

/area/hilbertshotel/proc/storeRoom()
	if(storing || !reservation)
		return
	storing = TRUE
	// Calculate the actual room size based on the reservation coordinates
	var/roomWidth = reservation.top_right_coords[1] - reservation.bottom_left_coords[1] + 1
	var/roomHeight = reservation.top_right_coords[2] - reservation.bottom_left_coords[2] + 1
	var/roomSize = roomWidth * roomHeight
	var/storage[roomSize]
	var/turfNumber = 1
	var/obj/item/abstracthotelstorage/storageObj = new(SShilbertshotel.storageTurf)
	storageObj.roomNumber = roomnumber
	storageObj.parentSphere = parentSphere
	storageObj.roomType = roomType // Save the room type here
	storageObj.name = "Room [roomnumber] Storage"
	for(var/i=0, i<roomWidth, i++)
		for(var/j=0, j<roomHeight, j++)
			var/turf/T = locate(reservation.bottom_left_coords[1] + i, reservation.bottom_left_coords[2] + j, reservation.bottom_left_coords[3])
			var/list/turfContents = list()
			for(var/atom/movable/A in T)
				if(istype(A, /obj/machinery/atmospherics/components)) // Skip atmos components
					continue
				if(istype(A, /atom/movable/lighting_object)) // Оверлей света принадлежит турфу: из стока он вернётся на тайл вторым слоем и зарендерит протухшую тьму
					continue
				if(ismob(A) && !isliving(A) || !isturf(A.loc)) // Turf check for items that are inside containers
					continue // Don't want to store ghosts
				turfContents += A
				A.forceMove(storageObj)
			storage[turfNumber] = turfContents
			turfNumber++
	parentSphere.storedRooms["[roomnumber]"] = storage
	parentSphere.activeRooms -= "[roomnumber]"
	var/datum/turf_reservation/old_res = reservation
	reservation = null
	qdel(old_res)
	storing = FALSE

/area/hilbertshotel/proc/update_light_switches() //SPLURT ADDITION: This will update all light switches in the given area
	for(var/obj/machinery/light_switch/LS in src)
		LS.area = src // Update the area reference for each light switch
		LS.update_appearance() // Update the appearance of the light switch

/obj/item/hilbertshotel/proc/tryActiveRoom(var/roomNumber, var/mob/user)
	if(!activeRooms["[roomNumber]"])
		return FALSE
	var/datum/turf_reservation/roomReservation = activeRooms["[roomNumber]"]
	var/area/hilbertshotel/currentArea = get_area(locate(roomReservation.bottom_left_coords[1], roomReservation.bottom_left_coords[2], roomReservation.bottom_left_coords[3]))
	if(!istype(currentArea) || QDELETED(roomReservation))
		// Комната физически исчезла, а запись осталась: раньше это давало рантайм
		// (у чужой области нет roomType) или телепорт в пустой космос. Чистим запись -
		// дальше по цепочке комната честно восстановится или создастся заново
		stack_trace("Hilbert's Hotel: activeRooms\[[roomNumber]] указывает на несуществующую комнату (область [currentArea ? currentArea.type : "null"])")
		activeRooms -= "[roomNumber]"
		return FALSE
	var/datum/map_template/hilbertshotel/mapTemplate = getMapTemplate(currentArea.roomType)
	if(!room_landing_valid(roomReservation, mapTemplate, user))
		return FALSE

	do_sparks(3, FALSE, get_turf(user))
	MobTransfer(user, locate(roomReservation.bottom_left_coords[1] + mapTemplate.landingZoneRelativeX, roomReservation.bottom_left_coords[2] + mapTemplate.landingZoneRelativeY, roomReservation.bottom_left_coords[3]))
	if(user.ckey && SShilbertshotel.user_data[user.ckey])
		SShilbertshotel.user_data[user.ckey]["status"] = STATUS_IDLE
	return TRUE

/obj/item/hilbertshotel/proc/tryStoredRoom(var/roomNumber, var/mob/user)
// SPLURT EDIT START: Load the correct stored room by loading an empty template and adding stored atoms on top of it.
	if(!storedRooms["[roomNumber]"])
		return FALSE
	// Find the storage object for the stored room
	var/obj/item/abstracthotelstorage/storageObj
	for(var/obj/item/abstracthotelstorage/S in SShilbertshotel.storageTurf)
		if(S.roomNumber == roomNumber && S.parentSphere == src)
			storageObj = S
			break

	if(!storageObj)
		return FALSE // No storage object found for this room number

	if(!room_op_begin(roomNumber, user))
		return FALSE
	// Use the stored roomType from the storage object
	var/datum/map_template/hilbertshotel/mapTemplate = getMapTemplate(storageObj.roomType)
	var/datum/turf_reservation/roomReservation = SSmapping.RequestBlockReservation(mapTemplate.width, mapTemplate.height)
	if(!roomReservation)
		room_op_end(roomNumber)
		to_chat(user, span_warning("Сфера не смогла выделить место для комнаты. Попробуйте ещё раз."))
		return FALSE
	// Загрузка спит между кусками; результат обязателен - иначе игрок уедет в пустую резервацию
	var/load_ok = mapTemplate.load_room(locate(roomReservation.bottom_left_coords[1], roomReservation.bottom_left_coords[2], roomReservation.bottom_left_coords[3]))
	if(!load_ok || !room_load_still_wanted(user) || !room_landing_valid(roomReservation, mapTemplate, user))
		abort_room_load(roomNumber, roomReservation)
		return FALSE

	// Clear all movable atoms from the loaded room template
	for(var/i in 0 to mapTemplate.width - 1)
		for(var/j in 0 to mapTemplate.height - 1)
			var/turf/T = locate(roomReservation.bottom_left_coords[1] + i, roomReservation.bottom_left_coords[2] + j, roomReservation.bottom_left_coords[3])
			for(var/atom/movable/A in T)
				QDEL_LIST(A.contents)
				qdel(A)

	// Place the STORED atoms back into the room
	var/list/stored_data = storedRooms["[roomNumber]"]
	var/stored_size = length(stored_data)
	var/turfNumber = 1
	for(var/i in 0 to mapTemplate.width - 1)
		for(var/j in 0 to mapTemplate.height - 1)
			if(turfNumber <= stored_size)
				var/list/turf_contents = stored_data[turfNumber]
				for(var/atom/movable/A in turf_contents.Copy())
					if(istype(A, /atom/movable/lighting_object)) // Сток, отравленный до фикса storeRoom: призрак прошлой эпохи не должен лечь на тайл поверх живого оверлея
						qdel(A, force = TRUE)
						continue
					if(A.loc == storageObj) // Don't want to recall something that's been moved
						A.forceMove(locate(roomReservation.bottom_left_coords[1] + i, roomReservation.bottom_left_coords[2] + j, roomReservation.bottom_left_coords[3]))
			turfNumber++
	// Re-Set the room type
	var/area/hilbertshotel/currentArea = get_area(locate(roomReservation.bottom_left_coords[1], roomReservation.bottom_left_coords[2], roomReservation.bottom_left_coords[3]))
	currentArea.roomType = storageObj.roomType // Set the room type for the area
	currentArea.update_light_switches() // Update all light switches in the area

	// Удаляем только восстановленный сток: qdel всех стоков с этим номером сносил
	// содержимое комнаты-двойника вместе с вещами игроков
	qdel(storageObj)

	storedRooms -= "[roomNumber]"
	activeRooms["[roomNumber]"] = roomReservation

	//To send the user one tile above default when teleported
	// SPLURT EDIT END
	linkTurfs(roomReservation, roomNumber, storageObj.roomType)
	room_op_end(roomNumber)
	do_sparks(3, FALSE, get_turf(user))
	MobTransfer(user, locate(roomReservation.bottom_left_coords[1] + mapTemplate.landingZoneRelativeX, roomReservation.bottom_left_coords[2] + mapTemplate.landingZoneRelativeY, roomReservation.bottom_left_coords[3]))
	if(user.ckey && SShilbertshotel.user_data[user.ckey])
		SShilbertshotel.user_data[user.ckey]["status"] = STATUS_IDLE
	return TRUE

/obj/item/hilbertshotel/proc/MobTransfer(mob/living/user, turf/T, depth = 0)
	var/area/previous_target = transfer_target
	transfer_target = get_area(T)
	// Восстановление обязано пережить рантайм внутри переноса: хвостовой строкой оно
	// пропускалось, transfer_target навсегда оставался приколот к комнате, и та уже
	// никогда не консервировалась (см. /area/hilbertshotel/Exited), а сфера держала
	// жёсткую ссылку на /area до конца раунда.
	try
		. = perform_mob_transfer(user, T, depth)
	catch(var/exception/transfer_error)
		transfer_target = previous_target
		stack_trace("Hilbert's Hotel: перенос [user] упал - [transfer_error]")
		return
	transfer_target = previous_target

/obj/item/hilbertshotel/proc/perform_mob_transfer(mob/living/user, turf/T, depth = 0)
	depth++
	if(depth > 4)
		return
	if(!istype(T))
		return
	var/atom/movable/pulledAtom
	if(user.pulling)
		pulledAtom = user.pulling
		if(istype(pulledAtom, /mob/living))
			if(check_user(pulledAtom, TRUE))
				MobTransfer(pulledAtom, T, depth)
			else
				pulledAtom = null
		else
			Atom_forceMove(pulledAtom, T)
	if(user.buckled && !user.buckled.anchored)
		if(!check_user(user, TRUE))
			return
		var/atom/movable/seating = user.buckled
		if(istype(seating, /mob/living))
			if(check_user(seating))
				MobTransfer(seating, T, depth)
			else
				Atom_forceMove(user, T)
		else
			Atom_forceMove(seating, T)
			Atom_forceMove(user, T)
			seating.buckle_mob(user, TRUE, TRUE)
	else if(user.buckled_mobs)
		var/datum/component/riding/human/riding_datum_human = user.GetComponent(/datum/component/riding/human)
		var/mob/living/buckled_mob
		for(var/mob/living/I in user.buckled_mobs)
			if(!check_user(I, TRUE))
				continue
			buckled_mob = I
			Atom_forceMove(I, T)
		user.unbuckle_all_mobs(TRUE)
		Atom_forceMove(user, T)
		if(buckled_mob)
			if(riding_datum_human && ishuman(user))
				var/mob/living/carbon/human/H = user
				H.buckle_mob(buckled_mob, TRUE, TRUE, buckle_type = riding_datum_human.buckle_type, auto_by_type = TRUE)
			else
				user.buckle_mob(buckled_mob, TRUE, TRUE)
	else
		Atom_forceMove(user, T)
	if(pulledAtom)
		user.start_pulling(pulledAtom)

/obj/item/hilbertshotel/proc/Atom_forceMove(atom/movable/AM, turf/T)
	AM.forceMove(T)
	if(!is_hilbert_hotel_zlevel(AM.z))
		return
	if(isliving(AM))
		var/mob/living/L = AM
		L.client?.view_size?.zoomIn()
		L.update_sight(TRUE)
		RegisterSignal(L, COMSIG_ENTER_AREA, PROC_REF(handler_living_hotel), TRUE)

/obj/item/hilbertshotel/proc/handler_living_hotel(mob/living/L, area/A)
	SIGNAL_HANDLER
	if(QDELETED(L))
		UnregisterSignal(L, COMSIG_ENTER_AREA)
		return
	if(is_hilbert_hotel_area(A))
		return
	L.update_sight(TRUE)
	UnregisterSignal(L, COMSIG_ENTER_AREA)

/obj/item/hilbertshotel/proc/getMapTemplate(roomType) // To load a map and remove it's atoms
	if(roomType == "Mystery Room")
		return SShilbertshotel.hotel_room_template_lore
	else if(roomType in SShilbertshotel.hotel_map_list)
		return SShilbertshotel.hotel_map_list[roomType]

	return SShilbertshotel.hotel_room_template // Default to Hotel Room if no match is found

/obj/item/hilbertshotel/proc/sendToNewRoom(roomNumber, mob/user, chosen_room)
	var/datum/map_template/hilbertshotel/mapTemplate

	if(SShilbertshotel.lore_room_spawned && roomNumber == SShilbertshotel.hhMysteryroom_number)
		chosen_room = "Mystery Room"
		mapTemplate = SShilbertshotel.hotel_room_template_lore
	else
		mapTemplate = SShilbertshotel.hotel_map_list[chosen_room]
	if(!mapTemplate)
		mapTemplate = SShilbertshotel.hotel_room_template //Default Hotel Room

	if(!room_op_begin(roomNumber, user))
		return FALSE
	var/datum/turf_reservation/roomReservation = SSmapping.RequestBlockReservation(mapTemplate.width, mapTemplate.height)
	if(!roomReservation)
		room_op_end(roomNumber)
		to_chat(user, span_warning("Сфера не смогла выделить место для комнаты. Попробуйте ещё раз."))
		return FALSE
	// Загрузка спит между кусками; результат обязателен - иначе игрок уедет в пустую резервацию
	var/load_ok = mapTemplate.load_room(locate(roomReservation.bottom_left_coords[1], roomReservation.bottom_left_coords[2], roomReservation.bottom_left_coords[3]))
	if(!load_ok || !room_load_still_wanted(user) || !room_landing_valid(roomReservation, mapTemplate, user))
		abort_room_load(roomNumber, roomReservation)
		return FALSE
	activeRooms["[roomNumber]"] = roomReservation

	// Set the room type for the newly created area
	var/area/hilbertshotel/currentArea = get_area(locate(roomReservation.bottom_left_coords[1], roomReservation.bottom_left_coords[2], roomReservation.bottom_left_coords[3]))
	currentArea.roomType = chosen_room // Sets the room type here

	linkTurfs(roomReservation, roomNumber, chosen_room)
	room_op_end(roomNumber)
	do_sparks(3, FALSE, get_turf(user))
	MobTransfer(user, locate(roomReservation.bottom_left_coords[1] + mapTemplate.landingZoneRelativeX, roomReservation.bottom_left_coords[2] + mapTemplate.landingZoneRelativeY, roomReservation.bottom_left_coords[3]))
	if(user.ckey && SShilbertshotel.user_data[user.ckey])
		SShilbertshotel.user_data[user.ckey]["status"] = STATUS_IDLE
	if(!mob_dorms[user]?.Find(roomNumber))
		if(!mob_dorms[user])
			RegisterSignal(user, COMSIG_PARENT_QDELETING, PROC_REF(forget_dorm_owner))
		LAZYADD(mob_dorms[user], roomNumber)
	return TRUE

/obj/item/hilbertshotel/proc/forget_dorm_owner(mob/owner)
	SIGNAL_HANDLER
	mob_dorms -= owner

/obj/item/hilbertshotel/proc/linkTurfs(var/datum/turf_reservation/currentReservation, var/currentRoomnumber, var/chosen_room = null)
	var/area/hilbertshotel/mainArea = get_area(locate(currentReservation.bottom_left_coords[1], currentReservation.bottom_left_coords[2], currentReservation.bottom_left_coords[3]))
	mainArea.name = "Hilbert's Hotel Room [currentRoomnumber]"
	var/datum/map_template/hilbertshotel/room_template
	if(chosen_room)
		room_template = getMapTemplate(chosen_room)
	for(var/area/hilbertshotel/currentArea in get_reservation_areas(currentReservation))
		currentArea.parentSphere = src
		linked_room_areas |= currentArea
		currentArea.storageTurf = SShilbertshotel.storageTurf
		currentArea.roomnumber = currentRoomnumber
		currentArea.reservation = currentReservation
		if(chosen_room)
			currentArea.roomType = chosen_room
		if(length(room_template?.ambience_tracks) && istype(currentArea, /area/hilbertshotel/ambience))
			currentArea.hotel_ambience_tracks = room_template.ambience_tracks.Copy()
		for(var/turf/closed/indestructible/hoteldoor/door in currentArea)
			door.parentSphere = src
			door.roomnumber = currentRoomnumber
		for(var/turf/open/space/bluespace/BSturf in currentArea)
			BSturf.parentSphere = src
	mainArea.ensure_room_service_panel()

/obj/item/hilbertshotel/proc/ejectRooms()
	for(var/x in activeRooms)
		var/datum/turf_reservation/room = activeRooms[x]
		for(var/i in 0 to room.width-1)
			for(var/j in 0 to room.height-1)
				for(var/atom/movable/A in locate(room.bottom_left_coords[1] + i, room.bottom_left_coords[2] + j, room.bottom_left_coords[3]))
					if(!istype(A, /atom/movable/lighting_object))
						eject_from_room(A)
		qdel(room)
	// Хранилище номера - объект на общем тайле: выбрасывается то, что в нём лежит, а не записи storedRooms
	for(var/obj/item/abstracthotelstorage/S in SShilbertshotel.storageTurf)
		if(S.parentSphere != src)
			continue
		for(var/atom/movable/A in S)
			eject_from_room(A)
		qdel(S)
	storedRooms.Cut()

/// Выбрасывает атом из номера разрушенной сферы в случайную точку космоса.
/obj/item/hilbertshotel/proc/eject_from_room(atom/movable/A)
	if(ismob(A))
		var/mob/M = A
		if(M.mind)
			to_chat(M, span_warning("Сфера рассыпается, и вас выбрасывает в открытый космос!"))
	var/list/possible_transitions = list()
	for(var/datum/space_level/D as anything in SSmapping.z_list)
		if(D.linkage == CROSSLINKED)
			possible_transitions += D.z_value
	var/turf/T = length(possible_transitions) ? locate(rand(1 + TRANSITIONEDGE, world.maxx - TRANSITIONEDGE), rand(1 + TRANSITIONEDGE, world.maxy - TRANSITIONEDGE), pick(possible_transitions)) : get_turf(src)
	A.forceMove(T)

//Turfs and Areas
/turf/closed/indestructible/hotelwall
	name = "hotel wall"
	desc = "Стена, предназначенная для защиты безопасности гостей отеля."
	icon_state = "hotelwall"
	canSmoothWith = list(/turf/closed/indestructible/hotelwall)
	explosion_block = INFINITY

/turf/open/indestructible/hotelwood
	desc = "Стильное темное дерево с дополнительным усилением. Прочно крепится к полу, чтобы предотвратить несанкционированное вмешательство."
	icon_state = "wood"
	footstep = FOOTSTEP_WOOD
	turf_flags = TURF_FLAGS_DEFAULT

/turf/open/indestructible/hoteltile
	desc = "Гладкая плитка с дополнительным армированием. Прочно крепится к полу, чтобы предотвратить несанкционированное вмешательство."
	icon_state = "showroomfloor"
	footstep = FOOTSTEP_FLOOR
	turf_flags = TURF_FLAGS_DEFAULT

/turf/open/space/bluespace
	name = "\proper bluespace hyperzone"
	icon_state = "bluespace"
	baseturfs = /turf/open/space/bluespace
	flags_1 = NOJAUNT_1
	explosion_block = INFINITY
	var/obj/item/hilbertshotel/parentSphere

/turf/open/space/bluespace/Entered(atom/movable/arrived, atom/old_loc)
	. = ..()
	if(!parentSphere)
		return
	// Exited() исходного турфа успевает утащить или вовсе удалить пришедшего: гиперспейс
	// сбрасывает предмет в космос, а TRAIT_DEL_ON_SPACE_DUMP - qdel-ит его. Тогда наш
	// forceMove бил по qdel-нутому (прод-раунд 10150, ящики донк-покетов). Гард ровно
	// тот же, что стоит у /turf/open/space/Entered и /turf/open/space/transit/Entered.
	if(QDELETED(arrived) || arrived.loc != src)
		return
	arrived.forceMove(get_turf(parentSphere))

/turf/closed/indestructible/hoteldoor
	name = "Hotel Door"
	icon_state = "hoteldoor"
	explosion_block = INFINITY
	var/obj/item/hilbertshotel/parentSphere
	var/roomnumber
	desc = "Дверь в этот гостиничный номер. Странно, эта дверь, кажется, даже не открывается. Дверная ручка, однако, кажется, гудит с необычной энергией..."

/turf/closed/indestructible/hoteldoor/proc/promptExit(mob/living/user)
	if(!isliving(user))
		return
	if(!user.mind)
		return
	if(!parentSphere)
		to_chat(user, "<span class='warning'>The door seems to be malfunctioning and refuses to operate!</span>")
		return
	if(alert(user, "Hilbert's Hotel would like to remind you that while we will do everything we can to protect the belongings you leave behind, we make no guarantees of their safety while you're gone, especially that of the health of any living creatures. With that in mind, are you ready to leave?", "Exit", "Leave", "Stay") == "Leave")
		if(!CHECK_MOBILITY(user, MOBILITY_MOVE) || (get_dist(get_turf(src), get_turf(user)) > 1)) //no teleporting around if they're dead or moved away during the prompt.
			return
		parentSphere.MobTransfer(user, get_turf(parentSphere))
		do_sparks(3, FALSE, get_turf(user))

/turf/closed/indestructible/hoteldoor/attack_ghost(mob/dead/observer/user)
	if(!isobserver(user) || !parentSphere)
		return ..()
	user.forceMove(get_turf(parentSphere))

//If only this could be simplified...
/turf/closed/indestructible/hoteldoor/attack_tk(mob/user)
	return //need to be close.

/turf/closed/indestructible/hoteldoor/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	promptExit(user)

/turf/closed/indestructible/hoteldoor/attack_animal(mob/user)
	promptExit(user)

/turf/closed/indestructible/hoteldoor/attack_paw(mob/user)
	promptExit(user)

/turf/closed/indestructible/hoteldoor/attack_hulk(mob/living/carbon/human/user, does_attack_animation)
	promptExit(user)

/turf/closed/indestructible/hoteldoor/attack_larva(mob/user)
	promptExit(user)

/turf/closed/indestructible/hoteldoor/attack_slime(mob/user)
	promptExit(user)

/turf/closed/indestructible/hoteldoor/attackby(obj/item/I, mob/user, params)
	promptExit(user)

/turf/closed/indestructible/hoteldoor/attack_robot(mob/user)
	if(get_dist(get_turf(src), get_turf(user)) <= 1)
		promptExit(user)

/turf/closed/indestructible/hoteldoor/examine(mob/user)
	. = ..()
	if(!isliving(user))
		return
	. += "The placard reads 'Room [roomnumber]'."
	. += "<span class='info'>Alt-Click to look through the peephole.</span>"
	if(parentSphere && parentSphere.rooms_can_be_locked)
		. += "<span class='info'>Ctrl-Click to lock door if you owner of the room.</span>"

/turf/closed/indestructible/hoteldoor/CtrlClick(mob/user)
	. = ..()
	var/area/hilbertshotel/HB = get_area(src)
	var/roomnumber = "[HB.roomnumber]"
	if(!parentSphere)
		return
	if(!parentSphere.rooms_can_be_locked)
		return
	if(!parentSphere.mob_dorms[user] || !parentSphere.mob_dorms[user].Find(HB.roomnumber))
		return
	if(get_dist(get_turf(src), get_turf(user)) > 1)
		return

	if(parentSphere.lockedRooms[roomnumber])
		parentSphere.lockedRooms -= roomnumber
		playsound(src, 'sound/machines/locker_open.ogg', 50, 1)
	else
		parentSphere.lockedRooms[roomnumber] = TRUE
		playsound(src, 'sound/machines/locker_close.ogg', 50, 1)

	to_chat(user, "<span class='notice'>You [parentSphere.lockedRooms[roomnumber] ? "locked" : "unlocked"] room...</span>")

/turf/closed/indestructible/hoteldoor/AltClick(mob/user)
	. = ..()
	if(get_dist(get_turf(src), get_turf(user)) <= 1)
		to_chat(user, "<span class='notice'>You peak through the door's bluespace peephole...</span>")
		user.reset_perspective(parentSphere)
		user.set_machine(src)
		var/datum/action/peepholeCancel/PHC = new
		user.overlay_fullscreen("remote_view", /atom/movable/screen/fullscreen/scaled/impaired, 1)
		PHC.Grant(user)
		return TRUE

/turf/closed/indestructible/hoteldoor/check_eye(mob/user)
	if(get_dist(get_turf(src), get_turf(user)) >= 2)
		user.unset_machine()
		for(var/datum/action/peepholeCancel/PHC in user.actions)
			PHC.Trigger()

/datum/action/peepholeCancel
	name = "Cancel View"
	desc = "Хватит смотреть в глазок блюспейса."
	button_icon_state = "cancel_peephole"

/datum/action/peepholeCancel/Trigger()
	. = ..()
	to_chat(owner, "<span class='warning'>You move away from the peephole.</span>")
	owner.reset_perspective()
	owner.clear_fullscreen("remote_view", 0)
	qdel(src)

/area/hilbertshotel
	name = "Hilbert's Hotel Room"
	icon_state = "hilbertshotel"
	requires_power = FALSE
	has_gravity = TRUE
	area_flags =  NOTELEPORT | HIDDEN_AREA
	dynamic_lighting = DYNAMIC_LIGHTING_FORCED
	var/roomnumber = 0
	var/obj/item/hilbertshotel/parentSphere
	var/datum/turf_reservation/reservation
	var/turf/storageTurf
	var/roomType = "Hotel Room" // SPLURT ADDITION: Default room type
	var/storing = FALSE

/area/hilbertshotel/illuminated
	dynamic_lighting = DYNAMIC_LIGHTING_DISABLED

/area/hilbertshotel/Destroy()
	parentSphere?.linked_room_areas -= src
	parentSphere = null
	return ..()

/area/hilbertshotel/Entered(atom/movable/AM)
	. = ..()
	if(istype(AM, /obj/item/hilbertshotel))
		relocate(AM)
	var/list/obj/item/hilbertshotel/hotels = AM.GetAllContents(/obj/item/hilbertshotel)
	for(var/obj/item/hilbertshotel/H in hotels)
		if(parentSphere == H)
			relocate(H)

	//отбираение квирка внутри комнат
	if(parentSphere?.disable_night_vision && istype(AM, /mob/living))
		var/mob/living/L = AM
		if(L.has_quirk(/datum/quirk/night_vision))
			parentSphere.nv_blocked_mobs[L] = TRUE
			L.remove_quirk(/datum/quirk/night_vision)

/area/hilbertshotel/proc/relocate(obj/item/hilbertshotel/H)
	if(prob(0.135685)) //Because screw you
		qdel(H)
		return
	var/turf/targetturf = find_safe_turf()
	if(!targetturf)
		if(GLOB.blobstart.len > 0)
			targetturf = get_turf(pick(GLOB.blobstart))
		else
			CRASH("Unable to find a blobstart landmark")
	var/turf/T = get_turf(H)
	var/area/A = T.loc
	log_game("[H] entered itself. Moving it to [loc_name(targetturf)].")
	message_admins("[H] entered itself. Moving it to [ADMIN_VERBOSEJMP(targetturf)].")
	for(var/mob/M in A)
		to_chat(M, "<span class='danger'>[H] almost implodes in upon itself, but quickly rebounds, shooting off into a random point in space!</span>")
	H.forceMove(targetturf)

/area/hilbertshotel/Exited(atom/movable/AM)
	. = ..()
	if(!ismob(AM))
		return
	var/mob/M = AM
	parentSphere?.checked_in_ckeys -= M.ckey
	// возврат квирка тем, у кого отнимали
	if(parentSphere?.disable_night_vision && isliving(M))
		var/mob/living/L = M
		if(L in parentSphere.nv_blocked_mobs)
			parentSphere.nv_blocked_mobs -= L
			L.add_quirk(/datum/quirk/night_vision, FALSE)
	if(!M.mind || !reservation || !parentSphere)
		return
	var/area/hilbertshotel/transfer_area = parentSphere.transfer_target
	if(istype(transfer_area) && transfer_area.reservation == reservation)
		return
	var/stillPopulated = FALSE
	for(var/area/hilbertshotel/room_area in parentSphere.get_reservation_areas(reservation))
		for(var/mob/living/L in room_area.GetAllContents(/mob/living))
			if(L.mind)
				stillPopulated = TRUE
				break
		if(stillPopulated)
			break
	if(!stillPopulated)
		storeRoom()

/area/hilbertshotelstorage
	name = "Hilbert's Hotel Storage Room"
	icon_state = "hilbertshotel"
	requires_power = FALSE
	has_gravity = TRUE
	area_flags =  NOTELEPORT | HIDDEN_AREA

/obj/item/abstracthotelstorage
	anchored = TRUE
	invisibility = INVISIBILITY_ABSTRACT
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	item_flags = ABSTRACT
	var/roomNumber
	var/obj/item/hilbertshotel/parentSphere
	var/roomType = "Hotel Room" // Default room type

/obj/item/abstracthotelstorage/Entered(atom/movable/AM, atom/oldLoc)
	. = ..()
	if(ismob(AM))
		var/mob/M = AM
		M.mob_transforming = TRUE

/obj/item/abstracthotelstorage/Exited(atom/movable/AM, atom/newLoc)
	. = ..()
	if(ismob(AM))
		var/mob/M = AM
		M.mob_transforming = FALSE
	if(QDELETED(AM))
		forget_stored_atom(AM)

/// Атом, удалённый внутри стока (истёкший визуал, дым), уходит из списков комнаты: иначе они держат его до восстановления.
/obj/item/abstracthotelstorage/proc/forget_stored_atom(atom/movable/gone)
	var/list/room_turfs = parentSphere?.storedRooms["[roomNumber]"]
	for(var/list/turf_contents in room_turfs)
		turf_contents -= gone

#undef STATUS_IDLE
#undef STATUS_ENTERING_ROOM
#undef HILBERT_ENTERING_STALE_AFTER
