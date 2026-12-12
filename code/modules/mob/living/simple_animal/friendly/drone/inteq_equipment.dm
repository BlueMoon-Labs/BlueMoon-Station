/// The pinpointer keeps tracking the same body through death and screwdriver reactivation.
/obj/item/pinpointer/inteq_drone
	name = "InteQ drone controller"
	desc = "Пульт связанного дрона InteQ. Активация переключает локатор и показывает состояние и координаты дрона. Кнопка «Камера дрона» переключает изображение. Для просмотра держите пульт при себе и оставайтесь на месте."
	resets_target = FALSE
	actions_types = list(/datum/action/item_action/inteq_drone_camera)
	var/mob/living/viewer
	var/turf/viewer_turf

/obj/item/pinpointer/inteq_drone/Destroy()
	stop_camera()
	return ..()

/obj/item/pinpointer/inteq_drone/proc/is_operator(mob/living/user)
	var/mob/living/simple_animal/drone/syndrone/badass/inteq/drone = target
	return istype(drone) && !QDELETED(drone) && user && drone.mind?.enslaved_to == user

/obj/item/pinpointer/inteq_drone/attack_self(mob/living/user)
	if(!is_operator(user))
		to_chat(user, span_warning("Нет связи с вашим дроном."))
		return
	..()
	// Switching off the locator must not stop camera validity checks.
	if(viewer)
		START_PROCESSING(SSfastprocess, src)
	var/mob/living/simple_animal/drone/syndrone/badass/inteq/drone = target
	var/turf/drone_turf = get_turf(drone)
	if(drone_turf)
		to_chat(user, span_notice("[drone.real_name]: [drone.stat == DEAD ? "ОТКЛЮЧЁН — требуется перезапуск отвёрткой" : "активен"]. [get_area_name(drone, TRUE)], координаты ([drone_turf.x], [drone_turf.y], [drone_turf.z])."))

/obj/item/pinpointer/inteq_drone/ui_action_click(mob/living/user, datum/action/action)
	if(istype(action, /datum/action/item_action/inteq_drone_camera))
		toggle_camera(user)
		return
	return ..()

/obj/item/pinpointer/inteq_drone/proc/toggle_camera(mob/living/user)
	if(viewer == user)
		stop_camera()
		return TRUE
	if(!is_operator(user) || loc != user || !user.client || user.incapacitated())
		to_chat(user, span_warning("Для подключения к камере держите пульт при себе. Доступ есть только у оператора связанного дрона."))
		return FALSE
	var/mob/living/drone = target
	if(drone.stat == DEAD || !isturf(drone.loc))
		to_chat(user, span_warning("Камера недоступна: дрон отключён или находится внутри другого объекта."))
		return FALSE
	stop_camera()
	viewer = user
	viewer_turf = get_turf(user)
	user.reset_perspective(drone)
	START_PROCESSING(SSfastprocess, src)
	return TRUE

/obj/item/pinpointer/inteq_drone/proc/stop_camera()
	var/mob/living/old_viewer = viewer
	viewer = null
	viewer_turf = null
	// Another camera, death or a forced move may already have changed the eye.
	if(old_viewer?.client && old_viewer.client.eye == target)
		old_viewer.reset_perspective()
	if(!active)
		STOP_PROCESSING(SSfastprocess, src)

/obj/item/pinpointer/inteq_drone/process()
	if(viewer)
		var/mob/living/drone = target
		if(!is_operator(viewer) || loc != viewer || viewer.incapacitated() || get_turf(viewer) != viewer_turf || viewer.client?.eye != drone || drone.stat == DEAD || !isturf(drone.loc))
			stop_camera()
	if(active)
		return ..()
	if(!viewer)
		return PROCESS_KILL

/obj/item/pinpointer/inteq_drone/dropped(mob/user)
	stop_camera()
	return ..()

/obj/item/pinpointer/inteq_drone/unset_target()
	stop_camera()
	return ..()

/datum/action/item_action/inteq_drone_camera
	name = "Камера дрона"
	desc = "Включить или выключить изображение с камеры связанного дрона InteQ. Движение прерывает просмотр."

/datum/action/innate/inteq_drone_cannon
	name = "Водокалиевая пушка"
	desc = "Выдвинуть или убрать встроенный гранатомёт. Стрельба — обычным кликом по цели. Вмещает одну водокалиевую гранату, которая восстанавливается через минуту после выстрела."
	icon_icon = 'icons/obj/guns/projectile.dmi'
	button_icon_state = "riotgun"
	check_flags = AB_CHECK_CONSCIOUS | AB_CHECK_RESTRAINED | AB_CHECK_STUN

/datum/action/innate/inteq_drone_cannon/Activate()
	var/obj/item/gun/grenadelauncher/inteq_drone/cannon = target
	if(!IsAvailable() || QDELETED(cannon) || cannon.drone_ref?.resolve() != owner)
		return FALSE
	if(owner.is_holding(cannon))
		return owner.transferItemToLoc(cannon, owner, force = TRUE)
	if(!length(owner.get_empty_held_indexes()))
		to_chat(owner, span_warning("Для выдвижения пушки нужен свободный манипулятор."))
		return FALSE
	return owner.put_in_hands(cannon)

/// A built-in version of the normal launcher, with one regenerating chemical grenade.
/obj/item/gun/grenadelauncher/inteq_drone
	name = "InteQ water-potassium launcher"
	desc = "Встроенный гранатомёт дрона InteQ. Вмещает одну водокалиевую гранату и восстанавливает её через минуту после выстрела. Граната взрывается через 1,5 секунды после запуска."
	max_grenades = 1
	pin = null
	no_pin_required = TRUE
	clumsy_check = FALSE
	can_turret = FALSE
	can_circuit = FALSE
	can_emitter = FALSE
	var/datum/weakref/drone_ref
	var/next_grenade_time = 0
	var/regeneration_timer

/obj/item/gun/grenadelauncher/inteq_drone/Initialize(mapload)
	. = ..()
	if(istype(loc, /mob/living/simple_animal/drone/syndrone/badass/inteq))
		drone_ref = WEAKREF(loc)
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)
	regenerate_grenade()

/obj/item/gun/grenadelauncher/inteq_drone/Destroy()
	drone_ref = null
	if(regeneration_timer)
		deltimer(regeneration_timer)
	regeneration_timer = null
	QDEL_LIST(grenades)
	return ..()

/obj/item/gun/grenadelauncher/inteq_drone/examine(mob/user)
	. = ..()
	if(next_grenade_time > world.time)
		. += span_notice("До восстановления гранаты: [DisplayTimeText(next_grenade_time - world.time)].")

/obj/item/gun/grenadelauncher/inteq_drone/attackby(obj/item/item, mob/user, params)
	if(istype(item, /obj/item/grenade))
		to_chat(user, span_warning("Встроенный гранатомёт сам синтезирует боеприпасы и не поддерживает ручное заряжание."))
		return
	return ..()

/obj/item/gun/grenadelauncher/inteq_drone/can_trigger_gun(mob/living/user)
	if(QDELETED(user) || user != drone_ref?.resolve())
		return FALSE
	if(HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, span_warning("Пацифизм не позволяет вам стрелять взрывными гранатами!"))
		return FALSE
	return ..()

/obj/item/gun/grenadelauncher/inteq_drone/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0, stam_cost = 0)
	if(!target || !can_shoot() || !can_trigger_gun(user) || user.incapacitated() || !user.is_holding(src) || !isturf(user.loc))
		return FALSE
	var/turf/target_turf = get_turf(target)
	if(!target_turf || target_turf.z != user.z)
		return FALSE
	var/obj/item/grenade/grenade = grenades[1]
	grenade.primed_by = user
	grenade.add_fingerprint(user)
	// The parent throws and arms the real grenade with its normal 1.5-second fuse.
	..()
	next_grenade_time = world.time + 1 MINUTES
	regeneration_timer = addtimer(CALLBACK(src, PROC_REF(regenerate_grenade)), 1 MINUTES, TIMER_STOPPABLE)
	return TRUE

/obj/item/gun/grenadelauncher/inteq_drone/proc/regenerate_grenade()
	if(QDELETED(src) || length(grenades) || world.time < next_grenade_time)
		return
	if(regeneration_timer)
		deltimer(regeneration_timer)
	regeneration_timer = null
	next_grenade_time = 0
	grenades += new /obj/item/grenade/chem_grenade/inteq_drone(src)

/obj/item/gun/grenadelauncher/inteq_drone/dropped(mob/user)
	. = ..()
	var/mob/living/simple_animal/drone/syndrone/badass/inteq/drone = drone_ref?.resolve()
	if(!QDELETED(drone) && loc != drone)
		forceMove(drone)
		return ITEM_RELOCATED_BY_DROPPED
