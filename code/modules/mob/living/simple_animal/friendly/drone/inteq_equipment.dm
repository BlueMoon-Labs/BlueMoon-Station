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

/datum/action/cooldown/inteq_drone_cannon
	name = "Водокалиевая пушка"
	desc = "Выстрелить взрывной водокалиевой капсулой по выбранной цели. Дальность — 7 тайлов, перезарядка — одна минута. Взрыв может задеть союзников."
	icon_icon = 'icons/obj/projectiles.dmi'
	button_icon_state = "bolter"
	check_flags = AB_CHECK_CONSCIOUS | AB_CHECK_RESTRAINED | AB_CHECK_STUN
	cooldown_time = 1 MINUTES
	click_to_activate = TRUE

/datum/action/cooldown/inteq_drone_cannon/Activate(atom/target)
	if(!IsAvailable() || !istype(owner, /mob/living/simple_animal/drone/syndrone/badass/inteq) || !isturf(owner.loc))
		return FALSE
	var/turf/target_turf = get_turf(target)
	var/turf/start = get_turf(owner)
	if(!target_turf || target_turf == start || target_turf.z != start.z || get_dist(start, target_turf) > 7 || !(target in view(7, owner)))
		return FALSE
	if(HAS_TRAIT(owner, TRAIT_PACIFISM))
		to_chat(owner, span_warning("Пацифизм не позволяет вам стрелять взрывными капсулами!"))
		return FALSE
	StartCooldown()
	var/obj/item/projectile/inteq_water_potassium/shot = new(start)
	shot.firer = owner
	shot.fingerprintslast = owner.ckey
	shot.preparePixelProjectile(target, owner)
	playsound(owner, 'sound/weapons/blastcannon.ogg', 75, TRUE)
	owner.visible_message(span_danger("[owner] стреляет водокалиевой капсулой!"))
	log_game("[key_name(owner)] fired an InteQ drone water-potassium capsule at [target] at [AREACOORD(target)].")
	shot.fire()
	return TRUE

/obj/item/projectile/inteq_water_potassium
	name = "water-potassium capsule"
	icon_state = "bolter"
	damage = 0
	range = 7

/obj/item/projectile/inteq_water_potassium/on_hit(atom/target, blocked = FALSE)
	. = ..()
	// Keep the reagents separate until impact, then use the normal chemical reaction.
	create_reagents(20)
	reagents.add_reagent(/datum/reagent/water, 10)
	reagents.add_reagent(/datum/reagent/potassium, 10)
