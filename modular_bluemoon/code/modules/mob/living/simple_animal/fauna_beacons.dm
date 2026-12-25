// Пацификация фауны для маяков призыва: существо остаётся собой (сохраняются
// внешность, повадки и контентные механики, включая сексуальные взаимодействия),
// но не атакует никого и не наносит урона. Ручное (tame) существо можно оседлать,
// если позволяет размер - см. /mob/living/simple_animal/can_carry_rider()
/mob/living/simple_animal/proc/pacify_fauna()
	ADD_TRAIT(src, TRAIT_PACIFISM, "pacified_fauna")
	faction = list("neutral")
	tame = TRUE
	can_buckle = TRUE
	// У призванной фауны по умолчанию мужская анатомия для lewd-взаимодействий.
	has_penis = TRUE
	has_balls = TRUE
	has_vagina = FALSE
	melee_damage_lower = 0
	melee_damage_upper = 0
	harm_intent_damage = 0
	obj_damage = 0
	environment_smash = ENVIRONMENT_SMASH_NONE
	stop_automated_movement_when_pulled = TRUE
	if(istype(src, /mob/living/simple_animal/hostile))
		var/mob/living/simple_animal/hostile/hostile_mob = src
		hostile_mob.clear_hostile_aggro()
		// Нулевое зрение: никого не высматривает и не преследует сам по себе.
		hostile_mob.vision_range = 0
		hostile_mob.aggro_vision_range = 0
		hostile_mob.ranged = FALSE
		hostile_mob.projectiletype = null
		hostile_mob.robust_searching = FALSE
		hostile_mob.attack_same = FALSE
		hostile_mob.friends = null
	if(istype(src, /mob/living/simple_animal/hostile/asteroid/fugu))
		var/mob/living/simple_animal/hostile/asteroid/fugu/fugu_mob = src
		fugu_mob.wumbo = FALSE
	// Пацифицированная фауна не должна сама перемещаться: движение остаётся за седоком.
	stop_automated_movement = TRUE
	wander = FALSE
	// Остановить уже запущенный legacy walk: отключение AI не отменяет его цикл.
	walk(src, 0)
	if(ai_controller)
		ai_controller.set_ai_status(AI_STATUS_OFF)

/mob/living/simple_animal/hostile/asteroid/goliath
	var/datum/action/cooldown/goliath_tentacles/goliath_tentacle_action
	// Перезарядка седока не сбрасывается при спешивании и не сокращается от урона по голиафу.
	var/rider_tentacle_next_use_time = 0

/mob/living/simple_animal/hostile/asteroid/goliath/post_buckle_mob(mob/living/rider)
	. = ..()
	if(!is_tame_for_riding())
		return
	QDEL_NULL(goliath_tentacle_action)
	goliath_tentacle_action = new
	goliath_tentacle_action.mount = src
	goliath_tentacle_action.next_use_time = rider_tentacle_next_use_time
	goliath_tentacle_action.Grant(rider)

/mob/living/simple_animal/hostile/asteroid/goliath/post_unbuckle_mob(mob/living/rider)
	. = ..()
	QDEL_NULL(goliath_tentacle_action)

/mob/living/simple_animal/hostile/asteroid/goliath/Destroy()
	QDEL_NULL(goliath_tentacle_action)
	return ..()

/datum/action/cooldown/goliath_tentacles
	name = "Goliath tentacles"
	desc = "Выбрать цель для удара щупальцами голиафа."
	icon_icon = 'icons/mob/actions/actions_elites.dmi'
	button_icon_state = "tentacle_patch"
	click_to_activate = TRUE
	cooldown_time = 10 SECONDS
	var/mob/living/simple_animal/hostile/asteroid/goliath/mount

/datum/action/cooldown/goliath_tentacles/Destroy()
	STOP_PROCESSING(SSfastprocess, src)
	mount = null
	return ..()

/datum/action/cooldown/goliath_tentacles/Remove(mob/remove_from)
	if(remove_from?.click_intercept == src)
		remove_from.click_intercept = null
	return ..()

/datum/action/cooldown/goliath_tentacles/IsAvailable(silent = FALSE)
	return ..() && !QDELETED(mount) && mount.is_tame_for_riding() && mount.buckled_mobs && (owner in mount.buckled_mobs)

/datum/action/cooldown/goliath_tentacles/Activate(atom/target)
	if(!IsAvailable())
		return FALSE
	if(!mount.use_tentacles(target, TRUE))
		return FALSE
	StartCooldown()
	mount.rider_tentacle_next_use_time = next_use_time
	return TRUE

/// Одноразовый маяк призыва пацифицированной фауны: выбор существа, спавн рядом
/// с владельцем, маяк после использования сгорает (qdel в generate_options).
/obj/item/choice_beacon/fauna
	name = "маяк призыва фауны"
	desc = "Одноразовый маяк: призывает пацифицированную фауну. Существо ручное и не наносит урона, а на крупном можно кататься."
	icon = 'modular_bluemoon/icons/obj/fauna_beacons.dmi'
	icon_state = "fauna_beacon_space"
	/// Список доступной фауны: отображаемое имя -> тип существа
	var/list/fauna_list = list()

/obj/item/choice_beacon/fauna/generate_display_names()
	return fauna_list

/obj/item/choice_beacon/fauna/spawn_option(atom/choice, mob/living/user)
	var/mob/living/simple_animal/fauna_mob = new choice(get_turf(user))
	fauna_mob.pacify_fauna()
	var/turf/spawn_turf = get_turf(user)
	spawn_turf.visible_message(span_notice("[fauna_mob] появляется из вспышки блюспейса рядом с [user]!"), span_notice("Вы призываете [fauna_mob] - существо мирное, ручное и неопасное."))
	to_chat(user, span_notice("Маяк сгорел, призывая [fauna_mob]."))
	playsound(spawn_turf, 'sound/effects/pop.ogg', 50, 1)

/obj/item/choice_beacon/fauna/space
	name = "маяк призыва: фауна космоса"
	icon_state = "fauna_beacon_space"
	desc = "Одноразовый маяк. Призывает пацифицированную космическую фауну: ручную, неопасную и без урона. Людей, боссов и огромных тварей не призывает."
	fauna_list = list(
		"Космический карп" = /mob/living/simple_animal/hostile/carp,
		"Глаз-карп" = /mob/living/simple_animal/hostile/carp/eyeball,
		"Гигантский паук" = /mob/living/simple_animal/hostile/poison/giant_spider,
		"Паук-охотник" = /mob/living/simple_animal/hostile/poison/giant_spider/hunter,
		"Тарантул" = /mob/living/simple_animal/hostile/poison/giant_spider/tarantula,
		"Космические пчёлы" = /mob/living/simple_animal/hostile/poison/bees/space,
		"Кавайная акула" = /mob/living/simple_animal/hostile/shark/kawaii)

/// Фауна Лавленда. Без тендрилов и их порождений, без боссов-мегафауны и элиток,
/// без древних голиафов и без живых людей (нежить-шахтарё, Интек и подобные).
/// Легион пацифицирован отдельно: не размножается и не оставляет заражённого трупа
/// (см. гейты TRAIT_PACIFISM в hivelord.dm). Проклятый блоб исключён: он смертельно
/// привязан к своей цели и без неё самоуничтожается.
/obj/item/choice_beacon/fauna/lavaland
	name = "маяк призыва: фауна Лавленда"
	icon_state = "fauna_beacon_lavaland"
	desc = "Одноразовый маяк. Призывает пацифицированную фауну Лавленда: ручную, неопасную и без урона. Тендрилов, боссов и людей не призывает. На голиафе можно кататься."
	fauna_list = list(
		"Золотогриб" = /mob/living/simple_animal/hostile/asteroid/goldgrub,
		"Голиаф" = /mob/living/simple_animal/hostile/asteroid/goliath/beast,
		"Хайвлорд" = /mob/living/simple_animal/hostile/asteroid/hivelord,
		"Легион" = /mob/living/simple_animal/hostile/asteroid/hivelord/legion,
		"Василиск-наблюдатель" = /mob/living/simple_animal/hostile/asteroid/basilisk/watcher,
		"Магмакрыл" = /mob/living/simple_animal/hostile/asteroid/basilisk/watcher/magmawing,
		"Ледяной волк" = /mob/living/simple_animal/hostile/asteroid/wolf,
		"Полярный медведь" = /mob/living/simple_animal/hostile/asteroid/polarbear,
		"Гутланч" = /mob/living/simple_animal/hostile/asteroid/gutlunch,
		"Лавовый лобстер" = /mob/living/simple_animal/hostile/asteroid/lobstrosity/lava,
		"Ледяной щенок" = /mob/living/simple_animal/hostile/asteroid/ice_whelp,
		"Ледяной демон" = /mob/living/simple_animal/hostile/asteroid/ice_demon,
		"Вумборианская фугу" = /mob/living/simple_animal/hostile/asteroid/fugu,
		"Бес" = /mob/living/simple_animal/hostile/asteroid/imp)

