/// Admin-selectable: occupies a slot in the admin queue / random roll with no effect (useful to dilute random events).
/datum/shuttle_event/hyperspace_nothing
	name = "Ничего"
	event_probability = 90

/datum/shuttle_event/hyperspace_nothing/event_process()
	if(!active)
		if(world.time < activate_at)
			return FALSE
		active = TRUE
	return SHUTTLE_EVENT_CLEAR

/// InteQ hitchhiker — ghost role with /datum/outfit/inteq/full, optional prefs load first, then a single equip.
/datum/shuttle_event/simple_spawner/player_controlled/human/hitchhiker/inteq
	name = "Оперативники ИнтеКью (автостоп по гиперпространству)"
	admin_forceable = TRUE
	ghost_alert_string = "Налёт оперативников InteQ у эвакуационного шаттла. Я подсяду?"
	spawning_list = list(/mob/living/carbon/human = 3)
	spawning_flags = SHUTTLE_EVENT_HIT_SHUTTLE
	event_probability = 10
	spawn_probability_per_process = 5
	activation_fraction = 0.2
	spawn_anyway_if_no_player = FALSE
	remove_from_list_when_spawned = TRUE
	self_destruct_when_empty = TRUE
	role_type = ROLE_SENTIENCE

/datum/shuttle_event/simple_spawner/player_controlled/human/hitchhiker/inteq/get_batch_poll_message(count)
	return "[ghost_alert_string] (До [count] оперативников. Вы не вернётесь в прежнее тело!)"

/datum/shuttle_event/simple_spawner/player_controlled/human/hitchhiker/inteq/post_spawn(atom/movable/spawnee)
	// Skip assistant hitchhiker outfit from parent; gear is applied once in post_player_assigned / NPC path.
	call(src, /datum/shuttle_event/simple_spawner/proc/post_spawn)(spawnee)

/datum/shuttle_event/simple_spawner/player_controlled/human/hitchhiker/inteq/post_player_assigned(mob/living/mob)
	if(!ishuman(mob))
		return
	var/mob/living/carbon/human/human = mob
	equip_inteq_hitchhiker(human)
	if(human.client)
		if(tgui_alert(human, "Загрузить внешность, расу и имя вашего персонажа?", "Внешность", list("Да", "Нет")) == "Да")
			human.load_client_appearance(human.client, FALSE)

/datum/shuttle_event/simple_spawner/player_controlled/human/hitchhiker/inteq/on_batch_npc_spawn(mob/living/mob)
	if(ishuman(mob))
		equip_inteq_hitchhiker(mob)

/datum/shuttle_event/simple_spawner/player_controlled/human/hitchhiker/inteq/proc/equip_inteq_hitchhiker(mob/living/carbon/human/human)
	if(QDELETED(human))
		return
	human.equipOutfit(/datum/outfit/inteq/full)
	if(human.internal)
		human.update_action_buttons_icon()

/// Налёт InteQ на эвакуационный шаттл: спавним отряд и объявляем станции попытку угона.
/datum/shuttle_event/simple_spawner/player_controlled/human/hitchhiker/inteq/spawn_movable(spawn_type)
	// аргумент обязателен: базовый player_controlled/spawn_movable отсекает не-ispath,
	// и без него ..() всегда отдаёт FALSE, из-за чего тело ниже было мёртвым кодом
	. = ..()
	if(!.)
		return
	// Налёт ИнтеКью направлен на эвакуационный шаттл — увеличиваем его таймер на 120 секунд.
	// Берём emergency shuttle напрямую (надёжнее, чем через port события), с фоллбэком на
	// поиск через область порта на случай, если SSshuttle.emergency ещё не назначен.
	var/obj/docking_port/mobile/emergency/emergency = SSshuttle.emergency
	var/obj/docking_port/mobile/S = emergency
	if(!S && port)
		var/area/A = get_area(port)
		S = A ? SSshuttle.get_containing_shuttle(A) : null
	if(S && !emergency?.swarmer_evacuation)
		S.setTimer(S.timeLeft(1) + 120 SECONDS)
	priority_announce(
		"Перехвачен сигнал: к аварийному шаттлу сближается десант ИнтеКью. Зафиксирована попытка угона - шаттл пытаются украсть.",
		null,
		"shuttledock",
		"Priority",
	)
