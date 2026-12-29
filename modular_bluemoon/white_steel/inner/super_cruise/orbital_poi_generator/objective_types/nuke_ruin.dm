/datum/orbital_objective/nuclear_bomb
	name = "Ядерное Правосудие"
	mission_type = "Уничтожение объекта"
	target_description = "Добыть диск и уничтожить аванпост выданной боеголовкой"
	mission_icon = "radiation"
	var/generated = FALSE
	//The blackbox required to recover.
	var/obj/machinery/nuclearbomb/decomission/nuclear_bomb
	var/obj/item/disk/nuclear/decommission/nuclear_disk

/datum/orbital_objective/nuclear_bomb/generate_objective_stuff(turf/chosen_turf)
	generated = TRUE
	if(!nuclear_bomb)
		return
	nuclear_disk = new(chosen_turf)
	nuclear_disk.desc += " Контракт №[id], аванпост [station_name]."
	nuclear_bomb.target_z = chosen_turf.z
	nuclear_bomb.linked_objective = src

/datum/orbital_objective/nuclear_bomb/get_text()
	. = "Аванпост [station_name] требует немедленного уничтожения, так как хранит в себе информацию, которая не должна попасть в руки прессы. Добудьте диск ядерной аутентификации на аванпосте и взорвите там бомбу, которую мы доставили на ваш мостик."
	if(linked_beacon)
		. += " Станция находится в локации [linked_beacon.name]. Успехов."

/datum/orbital_objective/nuclear_bomb/get_target()
	// После запуска боеголовки пинпоинтер не должен вести к диску внутри бомбы.
	if(!QDELETED(nuclear_bomb) && nuclear_bomb.timing)
		return null
	return nuclear_disk

/datum/orbital_objective/nuclear_bomb/on_assign(obj/machinery/computer/objective/objective_computer)
	var/turf/open/T
	//WHITE-STEEL PORT: зона /area/cargo/exploration_mission может отсутствовать на карте.
	//Без неё pick(null.get_unobstructed_turfs()) ронял рантайм, а бомба не создавалась вовсе,
	//из-за чего generate_objective_stuff() падал на nuclear_bomb.target_z.
	var/area/A = GLOB.areas_by_type[/area/cargo/exploration_mission]
	if(A)
		var/list/pickable_turfs = A.get_unobstructed_turfs()
		if(length(pickable_turfs))
			T = pick(pickable_turfs)
		else
			T = locate() in shuffle(A.contents)
	if(!T)
		T = get_turf(objective_computer)
	if(!T)
		return
	nuclear_bomb = new /obj/machinery/nuclearbomb/decomission(T)
	nuclear_bomb.linked_objective = src
	nuclear_bomb.desc += " Контракт №[id], аванпост [station_name]."

/datum/orbital_objective/nuclear_bomb/check_failed()
	if((!QDELETED(nuclear_bomb) && !QDELETED(nuclear_disk) && !QDELETED(linked_beacon)) || !generated)
		return FALSE
	return TRUE

/datum/orbital_objective/nuclear_bomb/Destroy()
	//WHITE-STEEL FIX: бомба хранит linked_objective = задание, а задание — nuclear_bomb.
	//Обнуляем обратную ссылку, иначе живая бомба удерживает удалённое задание.
	if(!QDELETED(nuclear_bomb))
		nuclear_bomb.linked_objective = null
	nuclear_bomb = null
	nuclear_disk = null
	return ..()

//==============
//The disk
//==============

/obj/item/disk/nuclear/decommission
	name = "obsolete nuclear authentication disk"
	desc = "Старый, изношенный диск, используемый в устаревшей термоядерной боеголовке X-7. NanoTrasen больше не использует эту модель аутентификации из-за ее плохой безопасности."
	fake = TRUE

/obj/item/disk/nuclear/decommission/ComponentInitialize()
	AddComponent(/datum/component/gps, "AUTH0", TRUE)

//==============
//The bomb
//==============

/obj/machinery/nuclearbomb/decomission
	desc = "Термоядерная бомба для уничтожения станций. Использует старую версию дисков ядерной аутентификации."
	proper_bomb = FALSE
	var/datum/orbital_objective/nuclear_bomb/linked_objective
	var/target_z

	var/obj/item/radio/radio	//	Говорящая бомба!
	var/radio_key = /obj/item/encryptionkey/headset_exp
	var/radio_channel = RADIO_CHANNEL_SCIENCE
	var/radio_talk = TRUE
	var/timer_radio = 10
	var/timer_speed = 1

/obj/machinery/nuclearbomb/decomission/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/gps, "BOMB0", TRUE)

/obj/machinery/nuclearbomb/decomission/Initialize()
	. = ..()
	radio = new(src)
	radio.keyslot = new radio_key
	radio.subspace_transmission = TRUE
	radio.canhear_range = 3
	radio.recalculateChannels()

	GLOB.decomission_bombs += src
	r_code = "[rand(10000, 99999)]"
	print_command_report("Код взрыва ядерной бомбы: [r_code]")
	//WHITE-STEEL PORT: бомба приезжала в обычной капсуле и при посадке калечила шаттл экспедиторов.
	//Доставляем в блюспейс-капсуле (безопасная посадка, без взрыва).
	var/obj/structure/closet/supplypod/pod = podspawn(list(
		"target" = get_turf(src),
		"path" = /obj/structure/closet/supplypod/bluespacepod
	))
	if(pod)
		//WHITE-STEEL PORT: код взрыва должен приезжать вместе с бомбой, а не только в отчёте командования.
		var/obj/item/paper/code_paper = new(pod)
		code_paper.name = "Код взрыва ядерной бомбы"
		code_paper.add_raw_text("Код взрыва ядерной бомбы: [r_code]")
		code_paper.update_icon()
		forceMove(pod)

/obj/machinery/nuclearbomb/decomission/Destroy()
	. = ..()
	GLOB.decomission_bombs -= src
	QDEL_NULL(radio)

/obj/machinery/nuclearbomb/decomission/process(delta_time)
	if(z != target_z)
		timing = FALSE
		detonation_timer = null
		countdown?.stop()
		update_icon()
		return
	if(radio_talk)
		var/msg = "Код активации ядерной бомбы: [r_code]."
		timer_radio = timer_radio - delta_time * timer_speed
		if(timer_radio < 0)
			radio.talk_into(src, msg, radio_channel)
			timer_radio = 10
			radio_talk = FALSE
	. = ..()


/obj/machinery/nuclearbomb/decomission/disk_check(obj/item/disk/nuclear/D)
	// Одновременно могут выполняться несколько ядерных контрактов: диски не взаимозаменяемы.
	return !QDELETED(linked_objective) && D && D == linked_objective.nuclear_disk

/obj/machinery/nuclearbomb/decomission/set_safety()
	safety = !safety
	if(safety)
		timing = FALSE
		detonation_timer = null
		countdown.stop()
	update_icon()

/obj/machinery/nuclearbomb/decomission/set_active()
	if(safety)
		to_chat(usr, span_danger("Механизм безопасности включен."))
		return
	timing = !timing
	if(timing)
		detonation_timer = world.time + (timer_set * 10)
		countdown.start()
		//WHITE-STEEL FIX: priority_announce слал оповещение от ЦК и звук notice1.ogg на ВСЕ
		//z-уровни (всю станцию) при подрыве бомбы экспедиции. Убираем глобальное оповещение —
		//экипаж экспедиции и так получает сообщение по радио и видит таймер на самой бомбе.
		var/msg = "Инициирован финальный отсчет, до взрыва: [get_time_left()] секунд."
		radio.talk_into(src, msg, radio_channel)
	else
		detonation_timer = null
		countdown.stop()
	update_icon()

/obj/machinery/nuclearbomb/decomission/explode()
	if(z != target_z)
		timing = FALSE
		detonation_timer = null
		countdown?.stop()
		update_icon()
		return
	//WHITE-STEEL FIX: базовая explode() зовёт sound_to_playing_players('sound/machines/alarm.ogg'),
	//а тот проигрывает вой ВСЕМ игрокам на всех z-уровнях, включая станцию. Бомба экспедиции
	//рвётся на дальнем аутпосте, и общекорабельная сирена там неуместна — детонируем без неё.
	if(safety)
		timing = FALSE
		return
	exploding = TRUE
	yes_code = FALSE
	safety = TRUE
	update_icon()
	if(SSticker && SSticker.mode)
		SSticker.roundend_check_paused = TRUE
	addtimer(CALLBACK(src, PROC_REF(actually_explode)), 100)

/obj/machinery/nuclearbomb/decomission/actually_explode()
	SSticker.roundend_check_paused = FALSE
	//WHITE-STEEL FIX: complete_objective() удаляет задание, а его Destroy обнуляет наш
	//linked_objective; обращение к linked_objective.linked_beacon после этого роняло прок.
	var/datum/orbital_objective/nuclear_bomb/objective = linked_objective
	if(objective)
		QDEL_NULL(objective.linked_beacon)
		objective.complete_objective()
	qdel(src)
