// Способности ренегата InteQ из PR #4659: три ветки по порогам репутации.
// Адаптация под локальный код: репутация живёт на /datum/component/uplink/renegade,
// поэтому get_reputation_system() возвращает его компонент (локальные prev_* поля
// остаются запасным вариантом), а заряды адреналина хранятся на аплинке.

/datum/action/innate/inteq_renegade_ability
	check_flags = AB_CHECK_CONSCIOUS
	icon_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	var/ability_branch
	var/ability_threshold = 300
	// Тип и перезарядка для карточки выбора в досье: kind — "active"/"passive", cooldown — основная задержка активации в секундах.
	var/ability_kind = "active"
	var/ability_cooldown_seconds = 0
	var/next_activation = 0

/datum/action/innate/inteq_renegade_ability/Activate()
	if(owner)
		to_chat(owner, span_notice("Эта способность пока не реализована."))

/datum/action/innate/inteq_renegade_ability/proc/get_carbon_owner()
	if(iscarbon(owner))
		return owner
	return null

/datum/action/innate/inteq_renegade_ability/proc/on_cooldown()
	if(world.time < next_activation)
		if(owner)
			to_chat(owner, span_warning("Способность ещё перезаряжается."))
		return TRUE
	return FALSE

/datum/action/innate/inteq_renegade_ability/proc/begin_cooldown(delay)
	next_activation = world.time + delay

// put_in_hand без индекса всегда возвращает FALSE, поэтому перебираем свободные руки явно.
/datum/action/innate/inteq_renegade_ability/proc/put_item_in_free_hand(mob/living/carbon/owner_mob, obj/item/item)
	if(!owner_mob || QDELETED(item))
		return FALSE
	for(var/hand_index in owner_mob.get_empty_held_indexes())
		if(owner_mob.put_in_hand(item, hand_index))
			return TRUE
	return FALSE

/datum/action/innate/inteq_renegade_ability/proc/toggle_owner_trait(trait)
	if(HAS_TRAIT_FROM(owner, trait, "inteq_renegade_ability"))
		REMOVE_TRAIT(owner, trait, "inteq_renegade_ability")
		return FALSE
	ADD_TRAIT(owner, trait, "inteq_renegade_ability")
	return TRUE

// Применение пассивной способности как постоянного эффекта без кнопки действия.
/datum/action/innate/inteq_renegade_ability/proc/apply_passive(mob/living/carbon/owner_mob)

// Снятие эффектов при переносе тела или снятии роли: базовый вариант ничего не делает.
/datum/action/innate/inteq_renegade_ability/proc/get_reputation_system()
	// Локально репутация — поле аплинка ренегата, отдельной системы PR не нужно.
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	return get_renegade_uplink_for_mind(owner_mob?.mind)

/datum/action/innate/inteq_renegade_ability/proc/cleanup_effects(mob/living/carbon/owner_mob)

/datum/action/innate/inteq_renegade_ability/stealth/apc_shutdown
	name = "Отключение АПЦ"
	desc = "Временно отключает работающий АПЦ. Доступна при репутации 300."
	icon_icon = 'icons/obj/grenade.dmi'
	button_icon_state = "emp"
	ability_branch = "stealth"
	ability_cooldown_seconds = 30

/datum/action/innate/inteq_renegade_ability/stealth/silent_footsteps
	name = "Бесшумный шаг"
	desc = "Имплант делает ваши шаги бесшумными. Доступен при репутации 600."
	icon_icon = 'icons/obj/clothing/shoes.dmi'
	button_icon_state = "sneakboots"
	ability_branch = "stealth"
	ability_threshold = 600
	ability_kind = "passive"

/datum/action/innate/inteq_renegade_ability/stealth/thermal_vision
	name = "Тепловое зрение"
	desc = "Имплант позволяет видеть живые цели в инфракрасном спектре. Доступен при репутации 600."
	icon_icon = 'icons/obj/clothing/glasses.dmi'
	button_icon_state = "thermal"
	ability_branch = "stealth"
	ability_threshold = 600
	ability_kind = "passive"

/datum/action/innate/inteq_renegade_ability/stealth/area_blackout
	name = "Затемнение зоны"
	desc = "Временно гасит свет в текущей зоне. Доступна при репутации 300."
	icon_icon = 'icons/obj/lighting.dmi'
	button_icon_state = "flashlight"
	ability_branch = "stealth"
	ability_threshold = 300
	ability_cooldown_seconds = 90

/datum/action/innate/inteq_renegade_ability/stealth/stealth_cocoon
	name = "Камуфляжный кокон"
	desc = "Камуфляжный имплант скрывает вас на короткое время. Доступен при репутации 900."
	icon_icon = 'icons/obj/device.dmi'
	button_icon_state = "shield0"
	ability_branch = "stealth"
	ability_threshold = 900
	ability_cooldown_seconds = 90

/datum/action/innate/inteq_renegade_ability/stealth/warp_recall
	name = "Возвратный скачок"
	desc = "Имплант запоминает точку и возвращает вас к ней. Доступен при репутации 900."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "warp"
	ability_branch = "stealth"
	ability_threshold = 900
	ability_cooldown_seconds = 60

/datum/action/innate/inteq_renegade_ability/stealth/xray_vision
	name = "Рентгеновское зрение"
	desc = "Имплант позволяет видеть сквозь стены. Доступен при репутации 1200."
	icon_icon = 'icons/obj/clothing/glasses.dmi'
	button_icon_state = "meson"
	ability_branch = "stealth"
	ability_threshold = 1200
	ability_kind = "passive"

/datum/action/innate/inteq_renegade_ability/stealth/optical_suite
	name = "Оптический комплекс"
	desc = "Военная оптика расширяет возможности зрения. Доступна при репутации 1200."
	icon_icon = 'icons/obj/clothing/glasses.dmi'
	button_icon_state = "nvgmeson"
	ability_branch = "stealth"
	ability_threshold = 1200
	ability_kind = "passive"

/datum/action/innate/inteq_renegade_ability/deception/fake_mindshield
	name = "Поддельный майндшилд"
	desc = "Имитирует наличие майндшилда для сканеров. Доступен при репутации 300."
	icon_icon = 'icons/obj/device.dmi'
	button_icon_state = "shield1"
	ability_branch = "deception"
	ability_threshold = 300
	ability_kind = "passive"

/datum/action/innate/inteq_renegade_ability/deception/freedom_pulse
	name = "Срыв захвата"
	desc = "Имплант позволяет сбросить наручники и путы. Доступен при репутации 600."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "freedom"
	ability_branch = "deception"
	ability_threshold = 600
	ability_cooldown_seconds = 60

/datum/action/innate/inteq_renegade_ability/deception/hidden_storage
	name = "Скрытое хранилище"
	desc = "Скрытый имплант временно прячет предмет внутри тела. Доступен при репутации 600."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "storage"
	ability_branch = "deception"
	ability_threshold = 600
	ability_cooldown_seconds = 2

/datum/action/innate/inteq_renegade_ability/deception/door_access
	name = "Обход проверки доступа"
	desc = "Открывает ближайший закрытый шлюз в обход проверки доступа. Доступна при репутации 300."
	icon_icon = 'icons/obj/tools.dmi'
	button_icon_state = "jaws_cutter"
	ability_branch = "deception"
	ability_threshold = 300
	ability_cooldown_seconds = 20
	var/operation_in_progress = FALSE

/datum/action/innate/inteq_renegade_ability/deception/internal_radio
	name = "Внутреннее радио"
	desc = "Имплант открывает защищённый внутренний канал связи. Доступен при репутации 900."
	icon_icon = 'icons/obj/radio.dmi'
	button_icon_state = "headset"
	ability_branch = "deception"
	ability_threshold = 900
	ability_cooldown_seconds = 120

/datum/action/innate/inteq_renegade_ability/deception/deathrattle_signal
	name = "Сигнал напарнику"
	desc = "Имплант передаёт сигнал о критическом состоянии носителя. Доступен при репутации 900."
	icon_icon = 'icons/obj/device.dmi'
	button_icon_state = "headset_upgrade"
	ability_branch = "deception"
	ability_threshold = 900

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_liver
	name = "Биоморфная печень"
	desc = "Биоморфный имплант улучшает работу печени. Доступен при репутации 1200."
	icon_icon = 'icons/obj/surgery.dmi'
	button_icon_state = "liver"
	ability_branch = "deception"
	ability_threshold = 1200
	ability_kind = "passive"

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_lungs
	name = "Биоморфные лёгкие"
	desc = "Биоморфный имплант улучшает работу лёгких. Доступен при репутации 1200."
	icon_icon = 'icons/obj/surgery.dmi'
	button_icon_state = "lungs"
	ability_branch = "deception"
	ability_threshold = 1200
	ability_kind = "passive"

/datum/action/innate/inteq_renegade_ability/assault/adrenaline
	var/datum/weakref/boost_ref

/datum/action/innate/inteq_renegade_ability/assault/adrenal_implant
	parent_type = /datum/action/innate/inteq_renegade_ability/assault/adrenaline
	name = "Адреналиновый имплант"
	desc = "Восстанавливает выносливость и ускоряет движение на 10 секунд. Пять зарядов за раунд. Доступен при репутации 300."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "adrenal"
	ability_branch = "assault"
	ability_threshold = 300
	ability_cooldown_seconds = 30

/datum/action/innate/inteq_renegade_ability/assault/adrenaline_surge
	parent_type = /datum/action/innate/inteq_renegade_ability/assault/adrenaline
	name = "Адреналиновый рывок"
	desc = "Восстанавливает выносливость и ускоряет движение на 10 секунд. Доступен при репутации 600."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "adrenal"
	ability_branch = "assault"
	ability_threshold = 600
	ability_cooldown_seconds = 90

/datum/action/innate/inteq_renegade_ability/assault/reinforced_jump
	name = "Усиленный прыжок"
	desc = "Имплант усиливает прыжок вперёд. Доступен при репутации 600."
	icon_icon = 'icons/obj/clothing/shoes.dmi'
	button_icon_state = "jetboots"
	ability_branch = "assault"
	ability_threshold = 600
	ability_cooldown_seconds = 15

/datum/action/innate/inteq_renegade_ability/assault/combat_stimulant
	name = "Боевой стимулятор"
	desc = "Постепенно восстанавливает здоровье и выносливость. Доступен при репутации 300."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "reagents"
	ability_branch = "assault"
	ability_threshold = 300
	ability_cooldown_seconds = 120

/datum/action/innate/inteq_renegade_ability/assault/arm_weapon
	var/list/deployed_refs = list()

/datum/action/innate/inteq_renegade_ability/assault/mantis_blade
	parent_type = /datum/action/innate/inteq_renegade_ability/assault/arm_weapon
	name = "Клинок богомола"
	desc = "Выдвигает по клинку на каждой руке. Освободите обе руки. Повторное нажатие убирает клинки. Доступен при репутации 900."
	icon_icon = 'icons/obj/items_and_weapons.dmi'
	button_icon_state = "sword0"
	ability_branch = "assault"
	ability_threshold = 900
	ability_cooldown_seconds = 120

/datum/action/innate/inteq_renegade_ability/assault/monowire
	parent_type = /datum/action/innate/inteq_renegade_ability/assault/arm_weapon
	name = "Мономолекулярная струна"
	desc = "Выдвигает мононить в свободную руку. Повторное нажатие убирает струну. Доступен при репутации 900."
	icon_icon = 'icons/obj/items_and_weapons.dmi'
	button_icon_state = "wiredrod"
	ability_branch = "assault"
	ability_threshold = 900
	ability_cooldown_seconds = 120

/datum/action/innate/inteq_renegade_ability/assault/berserker
	name = "Режим берсерка"
	desc = "Боевой имплант временно усиливает носителя. Доступен при репутации 1200."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "explosive"
	ability_branch = "assault"
	ability_threshold = 1200
	ability_kind = "passive"

/datum/action/innate/inteq_renegade_ability/assault/ballistic_processor
	name = "Баллистический процессор"
	desc = "Баллистический имплант повышает эффективность огнестрельного оружия. Доступен при репутации 1200."
	icon_icon = 'icons/obj/ammo.dmi'
	button_icon_state = ".50mag"
	ability_branch = "assault"
	ability_threshold = 1200
	ability_cooldown_seconds = 30

// Реализации способностей Renegade. Все эффекты построены на механиках форка: трейты, реагенты, APC, двери, физиология.

/proc/renegade_restore_apc(datum/weakref/apc_ref)
	var/obj/machinery/power/apc/apc = apc_ref?.resolve()
	if(apc && !apc.operating)
		apc.operating = TRUE
		apc.update()
		apc.update_appearance()

/proc/renegade_restore_lights(list/light_refs)
	for(var/datum/weakref/light_ref as anything in light_refs)
		var/obj/machinery/light/light = light_ref?.resolve()
		if(light)
			light.seton(TRUE)

/datum/movespeed_modifier/inteq_berserker
	multiplicative_slowdown = -0.25

/datum/action/innate/inteq_renegade_ability/stealth/apc_shutdown/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	var/obj/machinery/power/apc/target_apc
	var/best_dist = 8
	for(var/obj/machinery/power/apc/apc in orange(7, owner_mob))
		if(!apc.operating || !apc.is_operational() || apc.failure_timer)
			continue
		var/dist = get_dist(owner_mob, apc)
		if(dist < best_dist)
			best_dist = dist
			target_apc = apc
	if(!target_apc)
		to_chat(owner_mob, span_warning("Рядом нет работающего АПЦ."))
		return
	target_apc.toggle_breaker(owner_mob)
	if(target_apc.operating)
		to_chat(owner_mob, span_warning("Не удалось отключить АПЦ."))
		return
	to_chat(owner_mob, span_notice("АПЦ выведен из строя."))
	begin_cooldown(30 SECONDS)
	addtimer(CALLBACK(GLOBAL_PROC_REF(renegade_restore_apc), WEAKREF(target_apc)), 60 SECONDS)

/datum/action/innate/inteq_renegade_ability/stealth/area_blackout/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	var/area/owner_area = get_area(owner_mob)
	if(!owner_area)
		return
	var/list/affected_light_refs = list()
	for(var/obj/machinery/light/light as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/light))
		if(get_area(light) == owner_area && light.on)
			affected_light_refs += WEAKREF(light)
			light.seton(FALSE)
	if(!length(affected_light_refs))
		to_chat(owner_mob, span_warning("В этой зоне нет включённого света."))
		return
	to_chat(owner_mob, span_notice("Свет в зоне погас."))
	begin_cooldown(90 SECONDS)
	addtimer(CALLBACK(GLOBAL_PROC_REF(renegade_restore_lights), affected_light_refs), 30 SECONDS)

/datum/action/innate/inteq_renegade_ability/stealth/silent_footsteps/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob)
		return
	if(toggle_owner_trait(TRAIT_SILENT_STEP))
		to_chat(owner_mob, span_notice("Шаги стали бесшумными."))
	else
		to_chat(owner_mob, span_notice("Шаги снова слышны."))

/datum/action/innate/inteq_renegade_ability/stealth/thermal_vision
	var/active_thermal = FALSE
	var/prev_see_infrared = FALSE

/datum/action/innate/inteq_renegade_ability/stealth/thermal_vision/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob)
		return
	var/datum/component/uplink/renegade/system = get_reputation_system()
	if(active_thermal)
		active_thermal = FALSE
		if(system)
			system.refresh_see_infrared(owner_mob)
		else
			owner_mob.see_infrared = prev_see_infrared
		to_chat(owner_mob, span_notice("Тепловое зрение выключено."))
		return
	if(system)
		system.capture_see_infrared_baseline(owner_mob)
	else
		prev_see_infrared = owner_mob.see_infrared
	active_thermal = TRUE
	if(system)
		system.refresh_see_infrared(owner_mob)
	else
		owner_mob.see_infrared = TRUE
	to_chat(owner_mob, span_notice("Тепловое зрение включено."))

/datum/action/innate/inteq_renegade_ability/stealth/thermal_vision/cleanup_effects(mob/living/carbon/owner_mob)
	if(active_thermal)
		active_thermal = FALSE
		var/datum/component/uplink/renegade/system = get_reputation_system()
		if(system)
			system.refresh_see_infrared(owner_mob)
		else
			owner_mob.see_infrared = prev_see_infrared

/datum/action/innate/inteq_renegade_ability/stealth/stealth_cocoon
	var/prev_invisibility = 0
	var/cocoon_timer

/datum/action/innate/inteq_renegade_ability/stealth/stealth_cocoon/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	prev_invisibility = owner_mob.invisibility
	owner_mob.invisibility = max(prev_invisibility, INVISIBILITY_OBSERVER)
	to_chat(owner_mob, span_notice("Камуфляжный кокон скрыл вас на 10 секунд."))
	begin_cooldown(90 SECONDS)
	cocoon_timer = addtimer(CALLBACK(src, PROC_REF(restore_invisibility)), 10 SECONDS, TIMER_STOPPABLE)

/datum/action/innate/inteq_renegade_ability/stealth/stealth_cocoon/proc/restore_invisibility()
	cocoon_timer = null
	if(owner && owner.invisibility == INVISIBILITY_OBSERVER)
		owner.invisibility = prev_invisibility

/datum/action/innate/inteq_renegade_ability/stealth/stealth_cocoon/Remove(mob/remove_from)
	if(cocoon_timer)
		deltimer(cocoon_timer)
		restore_invisibility()
	return ..()

/datum/action/innate/inteq_renegade_ability/stealth/warp_recall
	var/turf/recall_turf

/datum/action/innate/inteq_renegade_ability/stealth/warp_recall/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	if(!recall_turf)
		recall_turf = get_turf(owner_mob)
		to_chat(owner_mob, span_notice("Точка возврата запомнена: [get_area_name(recall_turf)]. Повторная активация вернёт вас сюда."))
		begin_cooldown(2 SECONDS)
		return
	if(!do_teleport(owner_mob, recall_turf, no_effects = TRUE, channel = TELEPORT_CHANNEL_QUANTUM))
		to_chat(owner_mob, span_warning("Телепортация не удалась."))
		return
	to_chat(owner_mob, span_notice("Возврат в запомненную точку."))
	begin_cooldown(60 SECONDS)

/datum/action/innate/inteq_renegade_ability/stealth/xray_vision/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob)
		return
	if(toggle_owner_trait(TRAIT_XRAY_VISION))
		to_chat(owner_mob, span_notice("Рентгеновское зрение включено."))
	else
		to_chat(owner_mob, span_notice("Рентгеновское зрение выключено."))

/datum/action/innate/inteq_renegade_ability/stealth/optical_suite
	var/active_suite = FALSE
	var/prev_see_infrared = FALSE

/datum/action/innate/inteq_renegade_ability/stealth/optical_suite/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob)
		return
	if(active_suite)
		deactivate_suite(owner_mob)
		to_chat(owner_mob, span_notice("Оптический комплекс выключен."))
		return
	var/datum/component/uplink/renegade/system = get_reputation_system()
	if(system)
		system.capture_see_infrared_baseline(owner_mob)
	else
		prev_see_infrared = owner_mob.see_infrared
	ADD_TRAIT(owner_mob, TRAIT_NIGHT_VISION, "inteq_optical_suite")
	ADD_TRAIT(owner_mob, TRAIT_MESON_VISION, "inteq_optical_suite")
	owner_mob.update_sight()
	active_suite = TRUE
	if(system)
		system.refresh_see_infrared(owner_mob)
	else
		owner_mob.see_infrared = TRUE
	to_chat(owner_mob, span_notice("Оптический комплекс включён: темнота, инфракрасное зрение и мезоны."))

// Снимаем только те эффекты зрения, которые добавил сам комплекс.
/datum/action/innate/inteq_renegade_ability/stealth/optical_suite/proc/deactivate_suite(mob/living/carbon/owner_mob)
	REMOVE_TRAIT(owner_mob, TRAIT_NIGHT_VISION, "inteq_optical_suite")
	REMOVE_TRAIT(owner_mob, TRAIT_MESON_VISION, "inteq_optical_suite")
	owner_mob.update_sight()
	active_suite = FALSE
	var/datum/component/uplink/renegade/system = get_reputation_system()
	if(system)
		system.refresh_see_infrared(owner_mob)
	else
		owner_mob.see_infrared = prev_see_infrared

/datum/action/innate/inteq_renegade_ability/stealth/optical_suite/cleanup_effects(mob/living/carbon/owner_mob)
	if(active_suite)
		deactivate_suite(owner_mob)

/datum/action/innate/inteq_renegade_ability/deception/fake_mindshield/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob)
		return
	if(toggle_owner_trait(TRAIT_FAKE_MINDSHIELD))
		to_chat(owner_mob, span_notice("Поддельный майндшилд активен: для носителей сканеров вы выглядите защищённым."))
	else
		to_chat(owner_mob, span_notice("Поддельный майндшилд отключён."))

/datum/action/innate/inteq_renegade_ability/deception/door_access/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown() || operation_in_progress)
		return
	var/obj/machinery/door/airlock/target_door
	var/best_dist = 8
	for(var/obj/machinery/door/airlock/door in orange(7, owner_mob))
		if(!door.density || door.operating)
			continue
		var/dist = get_dist(owner_mob, door)
		if(dist < best_dist)
			best_dist = dist
			target_door = door
	if(!target_door)
		to_chat(owner_mob, span_warning("Рядом нет закрытой двери."))
		return
	operation_in_progress = TRUE
	INVOKE_ASYNC(src, PROC_REF(open_door_temporary), WEAKREF(target_door))

// Временное открытие без постоянных эффектов emag: open_sesame вешает EMAGGED и блокировку навсегда.
/datum/action/innate/inteq_renegade_ability/deception/door_access/proc/open_door_temporary(datum/weakref/door_ref)
	set waitfor = FALSE
	var/obj/machinery/door/airlock/door = door_ref?.resolve()
	if(!door || QDELETED(door))
		operation_in_progress = FALSE
		return
	if(door.open())
		var/mob/living/carbon/owner_mob = get_carbon_owner()
		if(owner_mob)
			to_chat(owner_mob, span_notice("Дверь открыта в обход проверки доступа."))
			begin_cooldown(20 SECONDS)
		addtimer(CALLBACK(src, PROC_REF(close_door), door_ref), 6 SECONDS)
	else
		var/mob/living/carbon/owner_mob = get_carbon_owner()
		if(owner_mob)
			to_chat(owner_mob, span_warning("Не удалось открыть дверь: проверьте, не мешают ли этому болты или сварка."))
	operation_in_progress = FALSE

/datum/action/innate/inteq_renegade_ability/deception/door_access/proc/close_door(datum/weakref/door_ref)
	set waitfor = FALSE
	var/obj/machinery/door/airlock/door = door_ref?.resolve()
	if(door && !QDELETED(door) && !door.density)
		door.close()

/datum/action/innate/inteq_renegade_ability/deception/freedom_pulse/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	if(!owner_mob.handcuffed && !owner_mob.legcuffed)
		to_chat(owner_mob, span_warning("Вы не связаны."))
		return
	owner_mob.uncuff()
	to_chat(owner_mob, span_notice("Оковы сброшены."))
	begin_cooldown(60 SECONDS)

/datum/action/innate/inteq_renegade_ability/deception/hidden_storage
	var/obj/item/stored_item

/datum/action/innate/inteq_renegade_ability/deception/hidden_storage/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	if(stored_item)
		if(QDELETED(stored_item))
			stored_item = null
		else if(put_item_in_free_hand(owner_mob, stored_item))
			to_chat(owner_mob, span_notice("Предмет извлечён из хранилища."))
			stored_item = null
		else
			to_chat(owner_mob, span_warning("Руки заняты, предмет не помещается."))
		begin_cooldown(2 SECONDS)
		return
	var/obj/item/held_item = owner_mob.get_active_held_item()
	if(!held_item)
		to_chat(owner_mob, span_warning("В активной руке нет предмета."))
		return
	// temporarilyRemoveItemFromInventory очищает слот руки и оставляет предмет в contents моба.
	if(!owner_mob.temporarilyRemoveItemFromInventory(held_item))
		to_chat(owner_mob, span_warning("Не удалось спрятать предмет."))
		return
	stored_item = held_item
	to_chat(owner_mob, span_notice("Предмет спрятан внутри тела."))
	begin_cooldown(2 SECONDS)

/datum/action/innate/inteq_renegade_ability/deception/internal_radio/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	var/obj/item/encryptionkey/inteq/key = new(get_turf(owner_mob))
	if(!put_item_in_free_hand(owner_mob, key))
		qdel(key)
		to_chat(owner_mob, span_warning("Руки заняты, ключ не помещается."))
		return
	to_chat(owner_mob, span_notice("Получен ключ шифрования InteQ. Вставьте его в радио, чтобы выйти на закрытый канал."))
	begin_cooldown(120 SECONDS)

/datum/action/innate/inteq_renegade_ability/deception/deathrattle_signal
	var/armed = FALSE

/datum/action/innate/inteq_renegade_ability/deception/deathrattle_signal/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob)
		return
	if(armed)
		to_chat(owner_mob, span_warning("Сигнал уже взведён."))
		return
	RegisterSignal(owner_mob, COMSIG_LIVING_DEATH, PROC_REF(on_death_signal))
	armed = TRUE
	to_chat(owner_mob, span_notice("Сигнал взведён: при вашей гибели другие оперативники InteQ получат координаты."))

/datum/action/innate/inteq_renegade_ability/deception/deathrattle_signal/proc/on_death_signal(datum/source)
	SIGNAL_HANDLER
	armed = FALSE
	UnregisterSignal(source, COMSIG_LIVING_DEATH)
	var/turf/death_turf = get_turf(source)
	var/mob/dead_mob = source
	var/death_message = "Сигнал агента InteQ: [dead_mob?.real_name || "неизвестный"] погиб в [get_area_name(death_turf)] ([death_turf.x], [death_turf.y], [death_turf.z])."
	for(var/mob/player_mob in GLOB.player_list)
		var/datum/mind/candidate_mind = player_mob.mind
		if(candidate_mind?.current && candidate_mind.current != source && candidate_mind.has_antag_datum(/datum/antagonist/renegade))
			to_chat(candidate_mind.current, span_danger(death_message))

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_liver
	var/active_biomorphed = FALSE
	var/previous_tox_mod = 1

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_liver/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || !ishuman(owner_mob))
		return
	var/mob/living/carbon/human/human_owner = owner_mob
	if(active_biomorphed)
		human_owner.physiology.tox_mod = previous_tox_mod
		active_biomorphed = FALSE
		to_chat(owner_mob, span_notice("Биоморфная печень отключена."))
	else
		previous_tox_mod = human_owner.physiology.tox_mod
		human_owner.physiology.tox_mod = 0.15
		active_biomorphed = TRUE
		to_chat(owner_mob, span_notice("Биоморфная печень включена: токсины почти не вредят."))

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_lungs
	var/active_biomorphed = FALSE
	var/previous_oxy_mod = 1

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_lungs/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || !ishuman(owner_mob))
		return
	var/mob/living/carbon/human/human_owner = owner_mob
	if(active_biomorphed)
		human_owner.physiology.oxy_mod = previous_oxy_mod
		active_biomorphed = FALSE
		to_chat(owner_mob, span_notice("Биоморфные лёгкие отключены."))
	else
		previous_oxy_mod = human_owner.physiology.oxy_mod
		human_owner.physiology.oxy_mod = 0.15
		active_biomorphed = TRUE
		to_chat(owner_mob, span_notice("Биоморфные лёгкие включены: кислородное голодание почти не вредит."))

/datum/movespeed_modifier/reagent/stimulants/inteq_adrenaline

/datum/status_effect/inteq_adrenaline
	id = "inteq_adrenaline"
	duration = 10 SECONDS
	tick_interval = -1
	alert_type = null
	status_type = STATUS_EFFECT_REPLACE

/datum/status_effect/inteq_adrenaline/on_apply()
	. = ..()
	if(.)
		owner.add_movespeed_modifier(/datum/movespeed_modifier/reagent/stimulants/inteq_adrenaline)

/datum/status_effect/inteq_adrenaline/on_remove()
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/reagent/stimulants/inteq_adrenaline)
	return ..()

/datum/action/innate/inteq_renegade_ability/assault/adrenaline/proc/inject_adrenaline(mob/living/carbon/owner_mob, dose)
	if(!owner_mob.reagents?.add_reagent(/datum/reagent/medicine/epinephrine, dose))
		to_chat(owner_mob, span_warning("Не удалось впрыснуть адреналин."))
		return FALSE
	owner_mob.adjustStaminaLoss(-100)
	// Повторная инъекция заменяет ускорение, не складывая бонусы двух способностей.
	boost_ref = WEAKREF(owner_mob.apply_status_effect(/datum/status_effect/inteq_adrenaline))
	begin_cooldown(ability_cooldown_seconds * (1 SECONDS))
	return TRUE

/datum/action/innate/inteq_renegade_ability/assault/adrenaline/Remove(mob/remove_from)
	var/datum/status_effect/inteq_adrenaline/boost = boost_ref?.resolve()
	if(boost)
		qdel(boost)
	boost_ref = null
	return ..()

/datum/action/innate/inteq_renegade_ability/assault/adrenal_implant/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	var/datum/component/uplink/renegade/system = get_renegade_uplink_for_mind(owner_mob.mind)
	if(!system)
		return
	if(system.adrenal_charges <= 0)
		to_chat(owner_mob, span_warning("Адреналиновый имплант разряжен."))
		return
	if(!inject_adrenaline(owner_mob, 10))
		return
	system.adrenal_charges--
	to_chat(owner_mob, span_notice("Адреналин ускорил вас на 10 секунд. Осталось зарядов: [system.adrenal_charges]."))

/datum/action/innate/inteq_renegade_ability/assault/adrenaline_surge/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	if(inject_adrenaline(owner_mob, 12))
		to_chat(owner_mob, span_notice("Адреналин восстановил силы и ускорил вас на 10 секунд."))

/datum/action/innate/inteq_renegade_ability/assault/reinforced_jump/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	var/turf/current_turf = get_turf(owner_mob)
	var/turf/target_turf = current_turf
	for(var/i in 1 to 4)
		var/turf/next_turf = get_step(target_turf, owner_mob.dir)
		if(!next_turf || istype(next_turf, /turf/closed))
			break
		target_turf = next_turf
	if(target_turf == current_turf)
		to_chat(owner_mob, span_warning("Впереди препятствие."))
		return
	owner_mob.throw_at(target_turf, 4, 2)
	begin_cooldown(15 SECONDS)

/datum/action/innate/inteq_renegade_ability/assault/combat_stimulant
	var/stimulant_ticks = 0

/datum/action/innate/inteq_renegade_ability/assault/combat_stimulant/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	if(stimulant_ticks > 0)
		to_chat(owner_mob, span_warning("Стимулятор уже действует."))
		return
	stimulant_ticks = 10
	begin_cooldown(120 SECONDS)
	to_chat(owner_mob, span_notice("Боевой стимулятор: восстановление в течение 20 секунд."))
	addtimer(CALLBACK(src, PROC_REF(stimulant_tick)), 2 SECONDS)

/datum/action/innate/inteq_renegade_ability/assault/combat_stimulant/proc/stimulant_tick()
	stimulant_ticks--
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(owner_mob && isliving(owner_mob))
		owner_mob.adjustBruteLoss(-2)
		owner_mob.adjustFireLoss(-2)
		owner_mob.adjustOxyLoss(-2)
		owner_mob.adjustStaminaLoss(-10)
	if(stimulant_ticks > 0)
		addtimer(CALLBACK(src, PROC_REF(stimulant_tick)), 2 SECONDS)

/datum/action/innate/inteq_renegade_ability/assault/arm_weapon/proc/retract_weapons()
	var/retracted = FALSE
	for(var/datum/weakref/weapon_ref as anything in deployed_refs)
		var/obj/item/weapon = weapon_ref.resolve()
		if(weapon)
			qdel(weapon)
			retracted = TRUE
	deployed_refs.Cut()
	return retracted

/datum/action/innate/inteq_renegade_ability/assault/arm_weapon/Remove(mob/remove_from)
	retract_weapons()
	return ..()

/datum/action/innate/inteq_renegade_ability/assault/arm_weapon/proc/deploy_weapon(mob/living/carbon/owner_mob, weapon_type, hand_index)
	var/obj/item/weapon = new weapon_type(owner_mob)
	ADD_TRAIT(weapon, TRAIT_NODROP, IMPLANT_NODROP)
	weapon.item_flags |= DROPDEL
	if(!owner_mob.put_in_hand(weapon, hand_index))
		qdel(weapon)
		return FALSE
	deployed_refs += WEAKREF(weapon)
	return TRUE

/datum/action/innate/inteq_renegade_ability/assault/mantis_blade/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || retract_weapons() || on_cooldown())
		return
	var/left_hand = owner_mob.get_empty_held_index_for_side(BODY_ZONE_L_ARM)
	var/right_hand = owner_mob.get_empty_held_index_for_side(BODY_ZONE_R_ARM)
	if(!left_hand || !right_hand)
		to_chat(owner_mob, span_warning("Для клинков богомола освободите обе руки."))
		return
	if(!deploy_weapon(owner_mob, /obj/item/melee/implantarmblade/syndie, left_hand) || !deploy_weapon(owner_mob, /obj/item/melee/implantarmblade/syndie, right_hand))
		retract_weapons()
		to_chat(owner_mob, span_warning("Не удалось выдвинуть оба клинка."))
		return
	to_chat(owner_mob, span_notice("Клинки богомола выдвинуты."))
	begin_cooldown(ability_cooldown_seconds * (1 SECONDS))

/datum/action/innate/inteq_renegade_ability/assault/monowire/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || retract_weapons() || on_cooldown())
		return
	for(var/hand_index in owner_mob.get_empty_held_indexes())
		if(deploy_weapon(owner_mob, /obj/item/melee/implantmonostring, hand_index))
			to_chat(owner_mob, span_notice("Мономолекулярная струна готова."))
			begin_cooldown(ability_cooldown_seconds * (1 SECONDS))
			return
	to_chat(owner_mob, span_warning("Для струны нужна свободная рука."))

/datum/action/innate/inteq_renegade_ability/assault/berserker
	var/active_berserk = FALSE
	var/previous_brute_mod = 1
	var/previous_burn_mod = 1

/datum/action/innate/inteq_renegade_ability/assault/berserker/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob)
		return
	if(active_berserk)
		owner_mob.remove_movespeed_modifier(/datum/movespeed_modifier/inteq_berserker)
		if(ishuman(owner_mob))
			var/mob/living/carbon/human/human_owner = owner_mob
			human_owner.physiology.brute_mod = previous_brute_mod
			human_owner.physiology.burn_mod = previous_burn_mod
		active_berserk = FALSE
		to_chat(owner_mob, span_notice("Режим берсерка выключен."))
		return
	owner_mob.add_movespeed_modifier(/datum/movespeed_modifier/inteq_berserker)
	if(ishuman(owner_mob))
		var/mob/living/carbon/human/human_owner = owner_mob
		previous_brute_mod = human_owner.physiology.brute_mod
		previous_burn_mod = human_owner.physiology.burn_mod
		human_owner.physiology.brute_mod = 0.4
		human_owner.physiology.burn_mod = 0.4
	active_berserk = TRUE
	to_chat(owner_mob, span_notice("Режим берсерка включён: сопротивление урону и скорость повышены."))

/datum/action/innate/inteq_renegade_ability/assault/berserker/apply_passive(mob/living/carbon/owner_mob)
	if(active_berserk)
		return
	owner_mob.add_movespeed_modifier(/datum/movespeed_modifier/inteq_berserker)
	if(ishuman(owner_mob))
		var/mob/living/carbon/human/human_owner = owner_mob
		previous_brute_mod = human_owner.physiology.brute_mod
		previous_burn_mod = human_owner.physiology.burn_mod
		human_owner.physiology.brute_mod = 0.4
		human_owner.physiology.burn_mod = 0.4
	active_berserk = TRUE

/datum/action/innate/inteq_renegade_ability/assault/ballistic_processor/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	var/reloaded = FALSE
	for(var/obj/item/held_item in owner_mob.held_items.Copy())
		if(!istype(held_item, /obj/item/gun/ballistic))
			continue
		var/obj/item/gun/ballistic/gun = held_item
		if(gun.magazine)
			qdel(gun.magazine)
		gun.magazine = new gun.mag_type(gun)
		gun.chamber_round()
		gun.update_icon()
		reloaded = TRUE
	if(!reloaded)
		to_chat(owner_mob, span_warning("В руках нет баллистического оружия."))
		return
	to_chat(owner_mob, span_notice("Баллистический процессор мгновенно перезарядил оружие."))
	begin_cooldown(30 SECONDS)

// Очистка эффектов переключаемых способностей при переносе тела и снятии роли.
/datum/action/innate/inteq_renegade_ability/stealth/silent_footsteps/cleanup_effects(mob/living/carbon/owner_mob)
	REMOVE_TRAIT(owner_mob, TRAIT_SILENT_STEP, "inteq_renegade_ability")

/datum/action/innate/inteq_renegade_ability/stealth/xray_vision/cleanup_effects(mob/living/carbon/owner_mob)
	REMOVE_TRAIT(owner_mob, TRAIT_XRAY_VISION, "inteq_renegade_ability")
	owner_mob.update_sight()

/datum/action/innate/inteq_renegade_ability/deception/fake_mindshield/cleanup_effects(mob/living/carbon/owner_mob)
	REMOVE_TRAIT(owner_mob, TRAIT_FAKE_MINDSHIELD, "inteq_renegade_ability")
	owner_mob.sec_hud_set_implants()

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_liver/cleanup_effects(mob/living/carbon/owner_mob)
	if(active_biomorphed && ishuman(owner_mob))
		var/mob/living/carbon/human/human_owner = owner_mob
		human_owner.physiology.tox_mod = previous_tox_mod
		active_biomorphed = FALSE

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_lungs/cleanup_effects(mob/living/carbon/owner_mob)
	if(active_biomorphed && ishuman(owner_mob))
		var/mob/living/carbon/human/human_owner = owner_mob
		human_owner.physiology.oxy_mod = previous_oxy_mod
		active_biomorphed = FALSE

/datum/action/innate/inteq_renegade_ability/assault/berserker/cleanup_effects(mob/living/carbon/owner_mob)
	if(active_berserk)
		owner_mob.remove_movespeed_modifier(/datum/movespeed_modifier/inteq_berserker)
		if(ishuman(owner_mob))
			var/mob/living/carbon/human/human_owner = owner_mob
			human_owner.physiology.brute_mod = previous_brute_mod
			human_owner.physiology.burn_mod = previous_burn_mod
		active_berserk = FALSE

/datum/action/innate/inteq_renegade_ability/deception/deathrattle_signal/cleanup_effects(mob/living/carbon/owner_mob)
	if(armed)
		UnregisterSignal(owner_mob, COMSIG_LIVING_DEATH)
		armed = FALSE

/datum/action/innate/inteq_renegade_ability/deception/hidden_storage/cleanup_effects(mob/living/carbon/owner_mob)
	if(stored_item && !QDELETED(stored_item) && owner_mob)
		stored_item.forceMove(get_turf(owner_mob))
	stored_item = null

// Пассивные способности работают как постоянные баффы с момента выбора и не занимают кнопку действия.
/datum/action/innate/inteq_renegade_ability/stealth/silent_footsteps/apply_passive(mob/living/carbon/owner_mob)
	ADD_TRAIT(owner_mob, TRAIT_SILENT_STEP, "inteq_renegade_ability")

/datum/action/innate/inteq_renegade_ability/stealth/thermal_vision/apply_passive(mob/living/carbon/owner_mob)
	if(!active_thermal)
		var/datum/component/uplink/renegade/system = get_reputation_system()
		if(system)
			system.capture_see_infrared_baseline(owner_mob)
		else
			prev_see_infrared = owner_mob.see_infrared
		active_thermal = TRUE
		if(system)
			system.refresh_see_infrared(owner_mob)
		else
			owner_mob.see_infrared = TRUE

/datum/action/innate/inteq_renegade_ability/stealth/xray_vision/apply_passive(mob/living/carbon/owner_mob)
	ADD_TRAIT(owner_mob, TRAIT_XRAY_VISION, "inteq_renegade_ability")
	owner_mob.update_sight()

/datum/action/innate/inteq_renegade_ability/stealth/optical_suite/apply_passive(mob/living/carbon/owner_mob)
	if(!active_suite)
		var/datum/component/uplink/renegade/system = get_reputation_system()
		if(system)
			system.capture_see_infrared_baseline(owner_mob)
		else
			prev_see_infrared = owner_mob.see_infrared
		ADD_TRAIT(owner_mob, TRAIT_NIGHT_VISION, "inteq_optical_suite")
		ADD_TRAIT(owner_mob, TRAIT_MESON_VISION, "inteq_optical_suite")
		owner_mob.update_sight()
		active_suite = TRUE
		if(system)
			system.refresh_see_infrared(owner_mob)
		else
			owner_mob.see_infrared = TRUE

/datum/action/innate/inteq_renegade_ability/deception/fake_mindshield/apply_passive(mob/living/carbon/owner_mob)
	ADD_TRAIT(owner_mob, TRAIT_FAKE_MINDSHIELD, "inteq_renegade_ability")
	owner_mob.sec_hud_set_implants()

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_liver/apply_passive(mob/living/carbon/owner_mob)
	if(!active_biomorphed && ishuman(owner_mob))
		var/mob/living/carbon/human/human_owner = owner_mob
		previous_tox_mod = human_owner.physiology.tox_mod
		human_owner.physiology.tox_mod = 0.15
		active_biomorphed = TRUE

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_lungs/apply_passive(mob/living/carbon/owner_mob)
	if(!active_biomorphed && ishuman(owner_mob))
		var/mob/living/carbon/human/human_owner = owner_mob
		previous_oxy_mod = human_owner.physiology.oxy_mod
		human_owner.physiology.oxy_mod = 0.15
		active_biomorphed = TRUE
