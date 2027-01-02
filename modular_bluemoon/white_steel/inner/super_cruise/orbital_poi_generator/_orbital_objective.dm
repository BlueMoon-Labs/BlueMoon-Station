//WHITE-STEEL FIX: сколько подряд на руине не должно быть живых игроков, прежде чем
//экспедиционный шаттл уедет сам. Защита от транзитного сбоя проверки.
#define MISSION_SHUTTLE_EMPTY_GRACE (30 SECONDS)
#define ORBITAL_OBJECTIVE_PAYOUT_CAP 10000

/datum/orbital_objective
	var/name = "Null Objective"
	var/datum/orbital_object/z_linked/beacon/ruin/linked_beacon
	var/payout = 0
	var/completed = FALSE
	var/min_payout = 0
	var/max_payout = 0
	var/id = 0
	var/station_name
	var/static/objective_num = 0
	//WHITE-STEEL PORT: Z-уровень сгенерированной руины миссии (выставляется генератором руин).
	//Нужен для проверки состояния экспедиционного шаттла «на миссии».
	var/objective_z_level
	//WHITE-STEEL PORT: защита от повторной отправки шаттла с миссии.
	var/mission_shuttle_dispatched = FALSE
	//WHITE-STEEL FIX: с какого момента (world.time) на руине не видно живых игроков.
	//Шаттл уедет сам, только если это длится дольше MISSION_SHUTTLE_EMPTY_GRACE.
	var/mission_shuttle_empty_since = 0
	//WHITE-STEEL PORT: ckey'и авангардцев, зафиксированные на борту шаттла в момент старта миссии.
	//null - снимок не сделан (ограничение по очкам не применяется), list() - на шаттле никого не было.
	var/list/expedition_crew_ckeys
	//WHITE-STEEL FIX: ДНК авангардцев на старте миссии. По нему узнаём тела без mind и ckey
	//(после ghost'а) - тот же ключ, что использует find_brainless_body() при фултоне останков.
	var/list/expedition_crew_enzymes
	//WHITE-STEEL FIX: чтобы не спамить лог, пока заражение блокирует авто-возврат.
	var/mission_shuttle_infection_blocked = FALSE

/datum/orbital_objective/New()
	. = ..()
	id = objective_num ++
	station_name = new_station_name()

/datum/orbital_objective/Destroy()
	//WHITE-STEEL FIX: разрываем цикл objective <-> beacon. Без этого при удалении
	//задания (QDEL_NULL(SSorbits.current_objective)) живой маяк удерживал objective
	//через linked_objective, а objective удерживал маяк через linked_beacon, и оба
	//датума не собирались GC (hard del, утечка маяков/заданий).
	if(linked_beacon)
		linked_beacon.linked_objective = null
		linked_beacon = null
	//WHITE-STEEL PORT: миссия закончилась и экспедиция улетела с руины - тела погибших
	//авангардцев отправляем домой на приёмный маяк, иначе их съест аннигилятор уровня.
	fulton_dead_expeditors_home(TRUE)
	return ..()

/datum/orbital_objective/proc/on_assign(obj/machinery/computer/objective/objective_computer)
	return

/datum/orbital_objective/proc/generate_objective_stuff(turf/chosen_turf)
	return

/datum/orbital_objective/proc/check_failed()
	return TRUE

/datum/orbital_objective/proc/get_text()
	return ""

//WHITE-STEEL PORT: атом-цель задания, на который наводится пинпоинтер задания.
//null, пока цель не создана (руина ещё не сгенерирована).
/datum/orbital_objective/proc/get_target()
	return null

/datum/orbital_objective/proc/unregister_mission_body(mob/target)
	if(!ismob(target))
		return
	var/target_name = target.real_name
	if(istext(target_name))
		LAZYREMOVE(GLOB.mob_spawners[target_name], target)
		if(!LAZYLEN(GLOB.mob_spawners[target_name]))
			GLOB.mob_spawners -= target_name
/datum/orbital_objective/proc/cleanup_undelivered_body(mob/target, force_delete = FALSE)
	if(!ismob(target))
		return
	unregister_mission_body(target)
	if(QDELETED(target))
		return
	if(!force_delete && (is_station_level(target.z) || is_centcom_level(target.z)))
		return
	if(target.client)
		target.ghostize()
	qdel(target)

/datum/orbital_objective/proc/generate_payout()
	payout = rand(min(min_payout, ORBITAL_OBJECTIVE_PAYOUT_CAP), min(max_payout, ORBITAL_OBJECTIVE_PAYOUT_CAP))

/datum/orbital_objective/proc/generate_attached_beacon()
	linked_beacon = new
	linked_beacon.name = "(ЗАДАНИЕ) [linked_beacon.name]"
	linked_beacon.linked_objective = src

/datum/orbital_objective/proc/remove_objective()
	QDEL_NULL(SSorbits.current_objective)

//=====================
// WHITE-STEEL PORT: эвакуация экспедиции с миссии
//=====================
//Авто-возврат экспедиционного шаттла с ЛЮБОЙ миссии, если все игроки на руине мертвы, и
//фултон их тел на мостик шаттла. Вызывается каждый тик из SSorbits для текущего задания.
//Раньше эта логика существовала только у headhunt.
/datum/orbital_objective/proc/handle_mission_shuttle()
	if(!objective_z_level || mission_shuttle_dispatched)
		return
	var/obj/docking_port/mobile/exploration = SSshuttle.getShuttle("exploration")
	if(!exploration || exploration.mode != SHUTTLE_IDLE || exploration.z != objective_z_level)
		return
	var/atom/movable/npc_target = get_target()
	//Считаем живых игроков на руине (цель-непись миссии игнорируем). Намеренно НЕ требуем
	//наличия client: живой игрок мог на миг потерять соединение или уйти в SSD — оставлять
	//его на руине, посчитав команду мёртвой, нельзя.
	var/found_alive = FALSE
	for(var/mob/living/carbon/human/H as() in GLOB.human_list)
		if(QDELETED(H) || H.z != objective_z_level || H.stat == DEAD || !H.mind)
			continue
		if(H == npc_target)
			continue
		found_alive = TRUE
		break
	if(found_alive)
		mission_shuttle_empty_since = 0
		return
	//WHITE-STEEL FIX: никого живого не видно. Не улетаем по одному «пустому» тику — ждём
	//grace-период, иначе транзитный сбой проверки (игрок в Move(), моргнувший client и т.п.)
	//оставлял человека на руине без шаттла.
	if(!mission_shuttle_empty_since)
		mission_shuttle_empty_since = world.time
		var/list/who = list()
		for(var/mob/living/carbon/human/H as() in GLOB.human_list)
			if(QDELETED(H) || H.z != objective_z_level)
				continue
			who += "[key_name(H)] ([H.stat == DEAD ? "мёртв" : "жив"][H.client ? "" : ", нет клиента"])"
		log_game("[name]: на руине (z=[objective_z_level]) не видно живых игроков (на уровне: [length(who) ? who.Join("; ") : "никого"]), повторная проверка через [MISSION_SHUTTLE_EMPTY_GRACE / (1 SECONDS)]с.")
		return
	if(world.time - mission_shuttle_empty_since < MISSION_SHUTTLE_EMPTY_GRACE)
		return
	//WHITE-STEEL FIX: заражённая яйцами ужаса экспедиция не уезжает на станцию.
	//Проверяем и трупы на руине, и всё, что уже на борту, до фултона и moveShuttle.
	if(expedition_has_terror_eggs())
		if(!mission_shuttle_infection_blocked)
			log_game("[name]: авто-возврат заблокирован — в экспедиции обнаружены яйца пауков ужаса.")
			mission_shuttle_infection_blocked = TRUE
		return
	mission_shuttle_infection_blocked = FALSE
	mission_shuttle_dispatched = TRUE
	log_game("[name]: вся команда на руине (z=[objective_z_level]) мертва, шаттл авангарда возвращается на базу.")
	//Тела погибших — на приёмный маяк авангарда (а если маяка на карте нет, то на мостик шаттла),
	//чтобы уехали домой и не были зачищены аннигилятором уровня.
	fulton_dead_expeditors_home()
	//WHITE-STEEL FIX: шаттл ушёл сам после гибели экспедиции — пауки ужаса на борту
	//не должны добраться до станции.
	purge_terror_spiders_from_shuttle(exploration)
	SSzclear.temp_keep_z(exploration.z)
	var/obj/docking_port/stationary/home_port = SSshuttle.getDock("exploration_home")
	if(home_port)
		SSzclear.temp_keep_z(home_port.z)
	if(SSshuttle.moveShuttle("exploration", "exploration_home", 1) == 0)
		broadcast_auto_return()

//WHITE-STEEL FIX: экспедиция заражена яйцами пауков ужаса? Смотрим живых и трупы авангардцев
//на руине, плюс всё содержимое шаттла (орган может лежать в трупе/рюкзаке, а не в mob_living_list).
/datum/orbital_objective/proc/expedition_has_terror_eggs()
	var/obj/docking_port/mobile/exploration = SSshuttle.getShuttle("exploration")
	var/atom/movable/npc_target = get_target()
	for(var/mob/living/carbon/C as anything in GLOB.mob_living_list)
		if(QDELETED(C) || !iscarbon(C) || C == npc_target)
			continue
		var/turf/T = get_turf(C)
		if(!T)
			continue
		var/on_ruin = (T.z == objective_z_level)
		var/on_shuttle = exploration && (get_area(C) in exploration.shuttle_areas)
		if(!on_ruin && !on_shuttle)
			continue
		//После ghost'а у трупа может не быть ни mind, ни ckey - страхуемся снимком ckey
		//и ДНК на старте миссии (ДНК - тот же ключ, что в find_brainless_body()).
		if(on_ruin && !is_expedition_body(C) && !on_shuttle)
			continue
		if(C.getorgan(/obj/item/organ/body_egg/terror_eggs))
			return TRUE
	if(exploration)
		for(var/area/A in exploration.shuttle_areas)
			for(var/atom/movable/AM in A.GetAllContents())
				if(istype(AM, /obj/item/organ/body_egg/terror_eggs))
					return TRUE
				if(iscarbon(AM))
					var/mob/living/carbon/C = AM
					if(C.getorgan(/obj/item/organ/body_egg/terror_eggs))
						return TRUE
	return FALSE

//WHITE-STEEL FIX: убрать всех пауков ужаса (и их выводок) с шаттла перед возвратом на базу.
//qdel, а не gib: Destroy() сам чистит GLOB.ts_spiderlist / ts_egg_list / ts_spiderling_list.
/datum/orbital_objective/proc/purge_terror_spiders_from_shuttle(obj/docking_port/mobile/exploration)
	if(!exploration)
		return
	for(var/area/A in exploration.shuttle_areas)
		for(var/atom/movable/AM in A.GetAllContents())
			if(isterrorspider(AM) || istype(AM, /obj/structure/spider/spiderling/terror_spiderling) || istype(AM, /obj/structure/spider/eggcluster/terror_eggcluster))
				qdel(AM)

//WHITE-STEEL PORT: фултон тел погибших на приёмный маяк авангарда (/obj/structure/fulton_beacon),
//который игрок ставит на карте. Если маяка на карте нет - старое поведение: тела едут на мостик
//экспедиционного шаттла. Тело перемещаем СРАЗУ (до moveShuttle), чтобы оно гарантированно уехало
//домой вместе с шаттлом; фултон-эффект — отдельная визуалка на месте гибели.
//require_departure - доставлять тела только если экспедиция уже улетела с руины (шаттл ещё
//стоит на её Z-уровне - тела пока оставляем на месте).
/datum/orbital_objective/proc/fulton_dead_expeditors_home(require_departure = FALSE)
	if(!objective_z_level)
		return
	if(require_departure)
		var/obj/docking_port/mobile/exploration = SSshuttle.getShuttle("exploration")
		if(exploration && exploration.z == objective_z_level)
			return
	var/obj/structure/fulton_beacon/beacon = get_expedition_body_beacon()
	var/turf/bridge = null
	if(!beacon)
		bridge = get_exploration_bridge_turf()
	var/turf/shuttle_fallback = null
	var/obj/docking_port/mobile/exploration_shuttle = SSshuttle.getShuttle("exploration")
	if(exploration_shuttle)
		for(var/area/A in exploration_shuttle.shuttle_areas)
			for(var/turf/open/floor/F in A)
				if(!F.density)
					shuttle_fallback = F
					break
			if(shuttle_fallback)
				break
	if(!beacon && !bridge && !shuttle_fallback)
		return
	var/atom/movable/npc_target = get_target()
	var/skipped_mindless = 0
	for(var/mob/living/L as anything in GLOB.mob_living_list)
		if(QDELETED(L) || L == npc_target)
			continue
		var/turf/start = get_turf(L)
		if(start?.z != objective_z_level)
			continue
		//Только авангард: трупы живцов руины и цель миссии на маяк не летят.
		//После ghost'а у трупа нет ни mind, ни ckey — узнаём его по ДНК, снятой на старте
		//миссии. stat == DEAD не даёт фултонуть живого человека с совпавшей ДНК.
		var/is_crew = FALSE
		if(L.mind)
			is_crew = is_expedition_crew(L)
		else if(iscarbon(L) && L.stat == DEAD)
			var/mob/living/carbon/body = L
			is_crew = is_expedition_body(body)
			if(!is_crew)
				skipped_mindless++
		if(!is_crew)
			continue
		//Сознание в отрубленной голове, мозге или MMI: сам он с руины не уйдёт, везём носитель.
		var/atom/movable/remains = L
		if(isbrain(L))
			remains = get_brain_carrier(L)
		else if(L.stat != DEAD)
			continue
		//Останки уходят на маяк (на свободный пол рядом с ним) или, если маяка нет, на мостик шаттла.
		var/turf/destination = beacon ? beacon.get_delivery_turf() : (bridge || shuttle_fallback)
		if(!send_remains_home(remains, destination))
			continue
		log_game("[name]: останки [key_name(L)] отправлены с руины (z=[objective_z_level]) домой.")
		if(isbrain(L))
			send_remains_home(find_brainless_body(L), destination)
	if(skipped_mindless)
		log_game("[name]: на руине (z=[objective_z_level]) осталось [skipped_mindless] мёртвых тел без mind/ckey, не совпавших со снимком экипажа.")

/datum/orbital_objective/proc/send_remains_home(atom/movable/remains, turf/destination)
	if(QDELETED(remains) || !destination)
		return FALSE
	var/turf/start = get_turf(remains)
	if(ismob(remains.loc) && isitem(remains))
		var/mob/holder = remains.loc
		if(!holder.is_holding(remains) || !holder.temporarilyRemoveItemFromInventory(remains, TRUE))
			return FALSE
	remains.forceMove(destination)
	fulton_launch_effect(start)
	return TRUE

/// Предмет, в котором лежит сознание: отрубленная голова, мозг или MMI. null, если его не вынуть (MMI в киборге или мехе).
/datum/orbital_objective/proc/get_brain_carrier(mob/living/brain/brainmob)
	var/obj/item/carrier = brainmob.loc
	while(istype(carrier?.loc, /obj/item/bodypart) || istype(carrier?.loc, /obj/item/mmi))
		carrier = carrier.loc
	if(!isitem(carrier) || istype(carrier.loc, /obj/vehicle))
		return null
	if(ismob(carrier.loc))
		var/mob/holder = carrier.loc
		if(!holder.is_holding(carrier))
			return null
	return carrier

/// Тело, из которого достали этот мозг (вместе с головой или без), если оно лежит на руине.
/datum/orbital_objective/proc/find_brainless_body(mob/living/brain/brainmob)
	var/enzymes = brainmob.stored_dna?.unique_enzymes
	if(!enzymes)
		return null
	for(var/mob/living/carbon/human/H as anything in GLOB.human_list)
		if(QDELETED(H) || H.mind || H.get_anatomy_item(ORGAN_SLOT_BRAIN))
			continue
		var/turf/T = get_turf(H)
		if(T?.z != objective_z_level || H.dna?.unique_enzymes != enzymes)
			continue
		return H
	return null

//WHITE-STEEL PORT: авангардовец ли это? (по профессии). Цель миссии и прочие живцы руины - нет.
/datum/orbital_objective/proc/is_expedition_crew(mob/living/L)
	if(L == get_target())
		return FALSE
	if(!L.mind || !L.mind.assigned_role)
		return FALSE
	return istype(SSjob.GetJob(L.mind.assigned_role), /datum/job/expeditor)

//WHITE-STEEL FIX: труп авангардца, у которого после ghost'а нет ни mind, ни ckey.
//Сначала старая проверка (профессия / ckey из снимка), затем ДНК из снимка - тем же
//unique_enzymes, по которому find_brainless_body() находит безмозглое тело для фултона.
/datum/orbital_objective/proc/is_expedition_body(mob/living/carbon/C)
	if(is_expedition_crew(C) || (expedition_crew_ckeys && C.ckey && (C.ckey in expedition_crew_ckeys)))
		return TRUE
	var/enzymes = C.dna?.unique_enzymes
	return !isnull(enzymes) && expedition_crew_enzymes && (enzymes in expedition_crew_enzymes)

//WHITE-STEEL PORT: приёмный маяк для тел экспедиции. Приоритет у маяков на станции (их ставит
//игрок на карте сам), если таких нет - берём любой маяк. null - маяков на карте нет вообще.
//Цель миссии (npc_target) сюда не попадает: её труп разбирает сам тип задания.
/datum/orbital_objective/proc/get_expedition_body_beacon()
	var/obj/structure/fulton_beacon/fallback
	for(var/obj/structure/fulton_beacon/beacon in GLOB.expedition_body_beacons)
		if(QDELETED(beacon))
			continue
		if(is_station_level(beacon.z))
			return beacon
		if(!fallback && beacon.z != objective_z_level)
			fallback = beacon
	return fallback

//WHITE-STEEL PORT: тайл мостика экспедиционного шаттла (по консоли полёта).
/datum/orbital_objective/proc/get_exploration_bridge_turf()
	for(var/obj/machinery/computer/shuttle_flight/exploration/flight_console in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/shuttle_flight/exploration))
		var/turf/T = get_turf(flight_console)
		if(T)
			return T
	return null

//WHITE-STEEL PORT: визуальный запуск фултона (шарик вверх) на месте гибели — упрощённая
//копия анимации /obj/item/extraction_pack без маяка и предмета.
//Глобальный proc (а не метод датума): эффект зовём и из Destroy() задания, где датум уже умирает.
/proc/fulton_launch_effect(turf/launch_turf)
	set waitfor = FALSE
	if(QDELETED(launch_turf))
		return
	playsound(launch_turf, 'sound/items/fultext_launch.wav', 50, 1, -3)
	var/obj/effect/extraction_holder/holder = new(launch_turf)
	var/mutable_appearance/balloon = mutable_appearance('icons/obj/fulton_balloon.dmi', "fulton_balloon")
	balloon.pixel_y = 10
	balloon.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM
	holder.add_overlay(balloon)
	animate(holder, pixel_z = 1000, time = 25)
	sleep(25)
	qdel(holder)

//WHITE-STEEL PORT: сообщение в общий канал от консоли шаттла при авто-возврате.
/datum/orbital_objective/proc/broadcast_auto_return()
	for(var/obj/machinery/computer/shuttle_flight/exploration/console in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/shuttle_flight/exploration))
		console.speak_common("Потеряна связь с датчиками экспедиции, возвращаюсь на станцию.")
		break

//WHITE-STEEL PORT: есть ли живой подключённый игрок вне шаттла на руине текущей миссии.
//Используется консолью шаттла, чтобы запретить запуск, пока часть состава снаружи.
/datum/orbital_objective/proc/expedition_crew_left_behind()
	if(!objective_z_level)
		return FALSE
	var/obj/docking_port/mobile/exploration = SSshuttle.getShuttle("exploration")
	if(!exploration)
		return FALSE
	//WHITE-STEEL FIX: гейт нужен, только когда шаттл СТОИТ на руине миссии (тогда запуск =
	//бросок экипажа). Если шаттл уже у базы, запуск — это отправка на спасение, блокировать нельзя.
	if(exploration.z != objective_z_level)
		return FALSE
	var/atom/movable/npc_target = get_target()
	for(var/mob/living/carbon/human/H as() in GLOB.human_list)
		if(QDELETED(H) || H.z != objective_z_level || H.stat == DEAD || !H.mind)
			continue
		if(H == npc_target)
			continue
		var/area/A = get_area(H)
		if(!A)
			continue
		if(A in exploration.shuttle_areas)
			continue
		return TRUE
	return FALSE

//WHITE-STEEL PORT: голосование призраков за гостроль (ВИП/цель охоты). В отличие от
//notify_ghosts + клика по телу, это полноценный опрос (SSpolling) с HUD-иконкой.
//Опрос блокирующий (UNTIL), поэтому запускаем через INVOKE_ASYNC; если тело так и
//не заняли игроком — повторяем каждые 30 секунд, пока тело свободно и задание живо.
/datum/orbital_objective/proc/start_ghost_role_poll(mob/target, question, ignore_category, role_text, takeover_message)
	if(QDELETED(target) || target.key || target.client)
		return
	INVOKE_ASYNC(src, PROC_REF(run_ghost_role_poll), target, question, ignore_category, role_text, takeover_message)

/datum/orbital_objective/proc/run_ghost_role_poll(mob/target, question, ignore_category, role_text, takeover_message)
	set waitfor = FALSE
	if(QDELETED(src) || QDELETED(target) || target.key || target.client)
		return
	var/list/candidates = pollGhostCandidates(question, null, null, 0, 30 SECONDS, ignore_category, FALSE, 1, FALSE, role_text)
	for(var/mob/candidate as anything in candidates)
		if(QDELETED(src) || QDELETED(target) || target.key || target.client)
			return
		if(!candidate?.client)
			continue
		candidate.transfer_ckey(target, FALSE)
		target.client?.init_verbs()
		if(takeover_message)
			to_chat(target, span_boldnotice(takeover_message))
		log_game("Orbital objective: [key_name(target)] занял гостроль '[role_text]' через голосование ([REF(target)]).")
		return
	// Никто не откликнулся — повторяем опрос, пока тело по-прежнему свободно.
	if(!QDELETED(src) && !QDELETED(target) && !target.key && !target.client)
		addtimer(CALLBACK(src, PROC_REF(run_ghost_role_poll), target, question, ignore_category, role_text, takeover_message), 30 SECONDS)

/datum/orbital_objective/proc/snapshot_expedition_crew()
	var/obj/docking_port/mobile/exploration = SSshuttle.getShuttle("exploration")
	if(!exploration)
		expedition_crew_ckeys = list()
		expedition_crew_enzymes = list()
		return
	expedition_crew_ckeys = list()
	expedition_crew_enzymes = list()
	for(var/mob/living/carbon/human/H as() in GLOB.human_list)
		if(QDELETED(H) || H.stat == DEAD || !H.mind || !H.ckey)
			continue
		var/area/A = get_area(H)
		if(!A || !(A in exploration.shuttle_areas))
			continue
		expedition_crew_ckeys += H.ckey
		if(H.dna?.unique_enzymes)
			expedition_crew_enzymes += H.dna.unique_enzymes

/datum/controller/subsystem/economy
	/// Сколько денег орбитальные задания выпустили за смену: людям и доля снабжения
	var/orbital_paid = 0

/// Какую часть награды payout NT оплатит, если задание закрыть сейчас: до orbital_shift_cap за смену - всю (и задание, которое его перешагнёт), после - orbital_overcap_share процентов.
/datum/controller/subsystem/economy/proc/orbital_payable(payout)
	var/cap = settings.orbital_shift_cap
	if(!cap || orbital_paid < cap)
		return payout
	return round(payout * settings.orbital_overcap_share / 100)

/// Оплачиваемая часть награды payout; вся эмиссия задания идёт в счёт потолка смены.
/datum/controller/subsystem/economy/proc/claim_orbital_payout(payout)
	. = orbital_payable(payout)
	orbital_paid += . + round(. * settings.orbital_cargo_mult)

/datum/controller/subsystem/economy/proc/orbital_payout_left()
	var/cap = settings.orbital_shift_cap
	return cap ? max(cap - orbital_paid, 0) : null

/datum/orbital_objective/proc/complete_objective()
	if(completed)
		//Delete
		QDEL_NULL(SSorbits.current_objective)
		return
	completed = TRUE
	var/paid = SSeconomy.claim_orbital_payout(payout)
	var/cap_note = paid < payout ? " Задания смены вместе с долей снабжения уже выпустили больше [SSeconomy.settings.orbital_shift_cap] кр., поэтому NT платит [SSeconomy.settings.orbital_overcap_share]% награды: [paid] из [payout] кр." : ""
	var/list/datum/bank_account/ranger_accounts = list()
	var/list/datum/bank_account/crew_accounts = list()
	for(var/datum/bank_account/payee_account as anything in SSeconomy.bank_accounts)
		if(payee_account.offstation || payee_account.state != ACCOUNT_ACTIVE || !payee_account.owner_ref)
			continue
		if(istype(payee_account, /datum/bank_account/department) || istype(payee_account, /datum/bank_account/system))
			continue
		if(istype(payee_account.account_job, /datum/job/expeditor))
			ranger_accounts += payee_account
		else
			crew_accounts += payee_account
	var/ranger_share = length(ranger_accounts) ? round((paid / 2) / length(ranger_accounts)) : 0
	for(var/datum/bank_account/payee_account as anything in ranger_accounts)
		var/net = SSeconomy.pay_personal(null, payee_account, ranger_share, ECON_ORBITAL, memo = "Орбитальное задание")
		if(net)
			payee_account.bank_card_talk("Орбитальное задание: [ranger_share] кр. до налога, на руки [net] кр.[cap_note]", balloon = "задание +[net] кр")
		else if(!paid)
			payee_account.bank_card_talk("Орбитальное задание выполнено, но задания смены уже выпустили больше [SSeconomy.settings.orbital_shift_cap] кр., а сверх этого NT сейчас не платит: денег за него не будет, очки Авангарда - участникам вылета.")
	var/crew_share = length(crew_accounts) ? round((paid / 2) / length(crew_accounts)) : 0
	for(var/datum/bank_account/payee_account as anything in crew_accounts)
		var/net = SSeconomy.pay_personal(null, payee_account, crew_share, ECON_ORBITAL, memo = "Содействие орбитальному заданию")
		if(net)
			payee_account.bank_card_talk("Содействие орбитальному заданию NT: [crew_share] кр. до налога, на руки [net] кр.", quiet = TRUE)
	//WHITE-STEEL PORT: очки задания. Половина пула начисляется на общий счёт карго,
	//каждый действующий авангард дополнительно получает В ДВА раза больше очков на свой ID.
	var/cargo_share = round(payout / 2)
	GLOB.cargo_objective_points += cargo_share
	for(var/mob/living/carbon/human/H as() in GLOB.human_list)
		if(!H.mind)
			continue
		var/is_vanguard = FALSE
		var/datum/job/J = SSjob.GetJob(H.mind.assigned_role)
		if(istype(J, /datum/job/expeditor))
			is_vanguard = TRUE
		var/obj/item/card/id/id_card = H.get_idcard(TRUE)
		if(!is_vanguard && id_card)
			var/assign = lowertext(id_card.get_assignment_name() || "")
			if(findtext(assign, "vanguard") || findtext(assign, "expeditor"))
				is_vanguard = TRUE
		if(!is_vanguard && H.mind.assigned_role)
			var/role_txt = lowertext(H.mind.assigned_role)
			if(findtext(role_txt, "vanguard") || findtext(role_txt, "expeditor"))
				is_vanguard = TRUE
		if(!is_vanguard)
			continue
		if(!isnull(expedition_crew_ckeys) && (!H.ckey || !(H.ckey in expedition_crew_ckeys)))
			continue
		if(!id_card)
			id_card = H.get_idcard(TRUE)
		if(!id_card)
			continue
		id_card.contraband_points += cargo_share * 2
		to_chat(H, span_notice("Вы получили [cargo_share * 2] очков Авангарда за выполнение задания."))
	var/datum/bank_account/department/cargo_dep = SSeconomy.get_dep_account(ACCOUNT_CAR)
	var/cargo_money = round(paid * SSeconomy.settings.orbital_cargo_mult)
	if(cargo_dep && cargo_money > 0)
		cargo_dep.credit(cargo_money, ECON_ORBITAL, memo = "Орбитальное задание")
	log_econ("Орбитальное задание \"[name]\" выполнено: награда [payout] кр., оплачено [paid] кр., рейнджерам [length(ranger_accounts)] x [ranger_share], экипажу [length(crew_accounts)] x [crew_share], снабжению [cargo_dep ? cargo_money : 0]")
	//Delete
	QDEL_NULL(SSorbits.current_objective)

#undef ORBITAL_OBJECTIVE_PAYOUT_CAP
