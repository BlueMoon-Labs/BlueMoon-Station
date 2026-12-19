#define TRAITOR_REPUTATION_BASE_TC_CHANCE 50
#define TRAITOR_REPUTATION_CONTRACT_REWARD_DIVISOR 3

/datum/traitor_reputation_contract
	var/contract_id
	var/title
	var/description
	var/location = "Станция"
	var/dropoff_location
	var/reward_tc = 0
	var/reputation_reward = 0
	var/required_item
	var/completed = FALSE
	var/contract_type = "item_retrieval"
	var/datum/weakref/target_ref
	var/target_name
	var/target_species
	var/target_role
	var/datum/weakref/required_item_ref
	var/datum/weakref/delivery_item_ref
	var/delivery_received = FALSE
	var/datum/weakref/dropoff_area_ref
	var/datum/weakref/delivery_pod_ref
	var/datum/weakref/delivery_landing_zone_ref
	var/required_item_name
	var/required_item_owner_name
	var/datum/weakref/required_owner_ref
	var/datum/weakref/tracker_ref
	var/theft_completed = FALSE
	var/quality_grade = "Стандарт"
	var/required_zone
	var/required_damage_type
	var/required_damage = 0

/datum/traitor_reputation_contract/proc/Initialize(contract_id_input, title_input, description_input, required_item_input, reward_tc_input, reputation_reward_input)
	contract_id = contract_id_input
	title = title_input
	description = description_input
	required_item = required_item_input
	reward_tc = reward_tc_input
	reputation_reward = reputation_reward_input
	return src

GLOBAL_LIST_INIT(traitor_reputation_event_occurrences, list())
GLOBAL_LIST_INIT(traitor_reputation_pvp_objective_reservations, list())
GLOBAL_LIST_EMPTY(traitor_reputation_recruitment_offer_ckeys)
GLOBAL_LIST_EMPTY(traitor_reputation_agent_chat_messages)
GLOBAL_LIST_EMPTY(traitor_reputation_agent_chat_members)
GLOBAL_VAR_INIT(traitor_reputation_event_round, 0)
GLOBAL_VAR_INIT(traitor_reputation_dropoff_area, null)

/datum/action/innate/inteq_renegade_ability
	check_flags = AB_CHECK_CONSCIOUS
	icon_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	var/ability_branch
	var/ability_threshold = 150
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
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	var/datum/antagonist/inteq_renegade/renegade = owner_mob?.mind?.has_antag_datum(/datum/antagonist/inteq_renegade)
	return renegade?.reputation_system

/datum/action/innate/inteq_renegade_ability/proc/cleanup_effects(mob/living/carbon/owner_mob)

/datum/action/innate/inteq_renegade_ability/stealth/apc_shutdown
	name = "Отключение АПЦ"
	desc = "Способность ветки «Скрытность»: временно отключает выбранный АПЦ."
	icon_icon = 'icons/obj/grenade.dmi'
	button_icon_state = "emp"
	ability_branch = "stealth"
	ability_cooldown_seconds = 30

/datum/action/innate/inteq_renegade_ability/stealth/silent_footsteps
	name = "Бесшумный шаг"
	desc = "Способность ветки «Скрытность» уровня 300, вдохновлённая имплантом бесшумного передвижения."
	icon_icon = 'icons/obj/clothing/shoes.dmi'
	button_icon_state = "sneakboots"
	ability_branch = "stealth"
	ability_threshold = 300
	ability_kind = "passive"

/datum/action/innate/inteq_renegade_ability/stealth/thermal_vision
	name = "Тепловое зрение"
	desc = "Способность ветки «Скрытность» уровня 300, вдохновлённая имплантом термального зрения."
	icon_icon = 'icons/obj/clothing/glasses.dmi'
	button_icon_state = "thermal"
	ability_branch = "stealth"
	ability_threshold = 300
	ability_kind = "passive"

/datum/action/innate/inteq_renegade_ability/stealth/area_blackout
	name = "Затемнение зоны"
	desc = "Способность ветки «Скрытность»: временно отключает свет в выбранной зоне."
	icon_icon = 'icons/obj/lighting.dmi'
	button_icon_state = "flashlight"
	ability_branch = "stealth"
	ability_cooldown_seconds = 90

/datum/action/innate/inteq_renegade_ability/stealth/stealth_cocoon
	name = "Камуфляжный кокон"
	desc = "Способность ветки «Скрытность» уровня 600, вдохновлённая стелс-имплантом."
	icon_icon = 'icons/obj/device.dmi'
	button_icon_state = "shield0"
	ability_branch = "stealth"
	ability_threshold = 600
	ability_cooldown_seconds = 90

/datum/action/innate/inteq_renegade_ability/stealth/warp_recall
	name = "Возвратный скачок"
	desc = "Способность ветки «Скрытность» уровня 600, вдохновлённая варп-имплантом."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "warp"
	ability_branch = "stealth"
	ability_threshold = 600
	ability_cooldown_seconds = 60

/datum/action/innate/inteq_renegade_ability/stealth/xray_vision
	name = "Рентгеновское зрение"
	desc = "Способность ветки «Скрытность» уровня 1000, вдохновлённая имплантом рентгеновского зрения."
	icon_icon = 'icons/obj/clothing/glasses.dmi'
	button_icon_state = "meson"
	ability_branch = "stealth"
	ability_threshold = 1000
	ability_kind = "passive"

/datum/action/innate/inteq_renegade_ability/stealth/optical_suite
	name = "Оптический комплекс"
	desc = "Способность ветки «Скрытность» уровня 1000, вдохновлённая имплантом военной оптики."
	icon_icon = 'icons/obj/clothing/glasses.dmi'
	button_icon_state = "nvgmeson"
	ability_branch = "stealth"
	ability_threshold = 1000
	ability_kind = "passive"

/datum/action/innate/inteq_renegade_ability/deception/fake_mindshield
	name = "Поддельный майндшилд"
	desc = "Способность ветки «Афера»: временно имитирует наличие майндшилда."
	icon_icon = 'icons/obj/device.dmi'
	button_icon_state = "shield1"
	ability_branch = "deception"
	ability_kind = "passive"

/datum/action/innate/inteq_renegade_ability/deception/freedom_pulse
	name = "Срыв захвата"
	desc = "Способность ветки «Афера» уровня 300, вдохновлённая имплантом освобождения."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "freedom"
	ability_branch = "deception"
	ability_threshold = 300
	ability_cooldown_seconds = 60

/datum/action/innate/inteq_renegade_ability/deception/hidden_storage
	name = "Скрытое хранилище"
	desc = "Способность ветки «Афера» уровня 300, вдохновлённая имплантом хранилища."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "storage"
	ability_branch = "deception"
	ability_threshold = 300
	ability_cooldown_seconds = 2

/datum/action/innate/inteq_renegade_ability/deception/door_access
	name = "Обход проверки доступа"
	desc = "Способность ветки «Афера»: открывает соседнюю дверь без проверки доступа."
	icon_icon = 'icons/obj/tools.dmi'
	button_icon_state = "jaws_cutter"
	ability_branch = "deception"
	ability_cooldown_seconds = 20

/datum/action/innate/inteq_renegade_ability/deception/internal_radio
	name = "Внутреннее радио"
	desc = "Способность ветки «Афера» уровня 600, вдохновлённая имплантом внутренней связи."
	icon_icon = 'icons/obj/radio.dmi'
	button_icon_state = "headset"
	ability_branch = "deception"
	ability_threshold = 600
	ability_cooldown_seconds = 120

/datum/action/innate/inteq_renegade_ability/deception/deathrattle_signal
	name = "Сигнал напарнику"
	desc = "Способность ветки «Афера» уровня 600, вдохновлённая имплантом сигнала о гибели."
	icon_icon = 'icons/obj/device.dmi'
	button_icon_state = "headset_upgrade"
	ability_branch = "deception"
	ability_threshold = 600

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_liver
	name = "Биоморфная печень"
	desc = "Способность ветки «Афера» уровня 1000, вдохновлённая биоморфным имплантируемым органом."
	icon_icon = 'icons/obj/surgery.dmi'
	button_icon_state = "liver"
	ability_branch = "deception"
	ability_threshold = 1000
	ability_kind = "passive"

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_lungs
	name = "Биоморфные лёгкие"
	desc = "Способность ветки «Афера» уровня 1000, вдохновлённая биоморфным имплантируемым органом."
	icon_icon = 'icons/obj/surgery.dmi'
	button_icon_state = "lungs"
	ability_branch = "deception"
	ability_threshold = 1000
	ability_kind = "passive"

/datum/action/innate/inteq_renegade_ability/assault/adrenal_implant
	name = "Адреналиновый имплант"
	desc = "Способность ветки «Штурм»: имплант впрыскивает адреналин и восстанавливает выносливость. Заряда хватает на 5 применений за раунд."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "adrenal"
	ability_branch = "assault"
	ability_cooldown_seconds = 30

/datum/action/innate/inteq_renegade_ability/assault/adrenaline_surge
	name = "Адреналиновый рывок"
	desc = "Способность ветки «Штурм» уровня 300, вдохновлённая адреналиновым имплантом."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "adrenal"
	ability_branch = "assault"
	ability_threshold = 300
	ability_cooldown_seconds = 90

/datum/action/innate/inteq_renegade_ability/assault/reinforced_jump
	name = "Усиленный прыжок"
	desc = "Способность ветки «Штурм» уровня 300, вдохновлённая имплантом усиленных сухожилий."
	icon_icon = 'icons/obj/clothing/shoes.dmi'
	button_icon_state = "jetboots"
	ability_branch = "assault"
	ability_threshold = 300
	ability_cooldown_seconds = 15

/datum/action/innate/inteq_renegade_ability/assault/combat_stimulant
	name = "Боевой стимулятор"
	desc = "Способность ветки «Штурм»: постепенно восстанавливает здоровье и выносливость."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "reagents"
	ability_branch = "assault"
	ability_cooldown_seconds = 120

/datum/action/innate/inteq_renegade_ability/assault/mantis_blade
	name = "Клинок богомола"
	desc = "Способность ветки «Штурм» уровня 600, вдохновлённая имплантом клинка."
	icon_icon = 'icons/obj/items_and_weapons.dmi'
	button_icon_state = "sword0"
	ability_branch = "assault"
	ability_threshold = 600
	ability_cooldown_seconds = 120

/datum/action/innate/inteq_renegade_ability/assault/monowire
	name = "Мономолекулярная струна"
	desc = "Способность ветки «Штурм» уровня 600, вдохновлённая имплантом мононити."
	icon_icon = 'icons/obj/items_and_weapons.dmi'
	button_icon_state = "wiredrod"
	ability_branch = "assault"
	ability_threshold = 600
	ability_cooldown_seconds = 120

/datum/action/innate/inteq_renegade_ability/assault/berserker
	name = "Режим берсерка"
	desc = "Способность ветки «Штурм» уровня 1000, вдохновлённая боевым имплантом берсерка."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "explosive"
	ability_branch = "assault"
	ability_threshold = 1000
	ability_kind = "passive"

/datum/action/innate/inteq_renegade_ability/assault/ballistic_processor
	name = "Баллистический процессор"
	desc = "Способность ветки «Штурм» уровня 1000, вдохновлённая баллистическим имплантом."
	icon_icon = 'icons/obj/ammo.dmi'
	button_icon_state = ".50mag"
	ability_branch = "assault"
	ability_threshold = 1000
	ability_cooldown_seconds = 30

// Реализации способностей Renegade. Все эффекты построены на механиках форка: трейты, реагенты, APC, двери, физиология.

/datum/movespeed_modifier/inteq_berserker
	multiplicative_slowdown = -0.25

/obj/item/melee/transforming/energy/sword/monowire
	name = "мономолекулярная струна"
	desc = "Струна из мономолекулярного сплава, свёрнутая в катушку. Одно касание рассекает всё, что не прочнее брони."
	force = 30
	throwforce = 2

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
	addtimer(CALLBACK(src, PROC_REF(restore_apc), WEAKREF(target_apc)), 60 SECONDS)

/datum/action/innate/inteq_renegade_ability/stealth/apc_shutdown/proc/restore_apc(datum/weakref/apc_ref)
	var/obj/machinery/power/apc/apc = apc_ref?.resolve()
	if(apc && !apc.operating)
		apc.operating = TRUE
		apc.update()
		apc.update_appearance()

/datum/action/innate/inteq_renegade_ability/stealth/area_blackout/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	var/area/owner_area = get_area(owner_mob)
	if(!owner_area)
		return
	var/list/obj/machinery/light/affected = list()
	for(var/obj/machinery/light/light in GLOB.machines)
		if(get_area(light) == owner_area && light.on)
			affected += light
			light.seton(FALSE)
	if(!length(affected))
		to_chat(owner_mob, span_warning("В этой зоне нет включённого света."))
		return
	to_chat(owner_mob, span_notice("Свет в зоне погас."))
	begin_cooldown(90 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(restore_lights), affected.Copy()), 30 SECONDS)

/datum/action/innate/inteq_renegade_ability/stealth/area_blackout/proc/restore_lights(list/lights)
	for(var/obj/machinery/light/light in lights)
		if(!QDELETED(light))
			light.seton(TRUE)

/datum/action/innate/inteq_renegade_ability/stealth/silent_footsteps/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob)
		return
	if(toggle_owner_trait(TRAIT_SILENT_FOOTSTEPS))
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
	var/datum/traitor_reputation_system/system = get_reputation_system()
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
		var/datum/traitor_reputation_system/system = get_reputation_system()
		if(system)
			system.refresh_see_infrared(owner_mob)
		else
			owner_mob.see_infrared = prev_see_infrared

/datum/action/innate/inteq_renegade_ability/stealth/stealth_cocoon
	var/prev_invisibility = 0
	var/cocoon_active = FALSE

/datum/action/innate/inteq_renegade_ability/stealth/stealth_cocoon/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	prev_invisibility = owner_mob.invisibility
	owner_mob.invisibility = 20
	cocoon_active = TRUE
	to_chat(owner_mob, span_notice("Камуфляжный кокон скрыл вас на 10 секунд."))
	begin_cooldown(90 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(restore_invisibility)), 10 SECONDS)

/datum/action/innate/inteq_renegade_ability/stealth/stealth_cocoon/proc/restore_invisibility()
	if(!cocoon_active)
		return
	cocoon_active = FALSE
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(owner_mob && owner_mob.invisibility == 20)
		owner_mob.invisibility = prev_invisibility

/datum/action/innate/inteq_renegade_ability/stealth/stealth_cocoon/cleanup_effects(mob/living/carbon/owner_mob)
	if(cocoon_active && owner_mob.invisibility == 20)
		owner_mob.invisibility = prev_invisibility
	cocoon_active = FALSE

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
	var/prev_see_in_dark = 0
	var/prev_see_infrared = FALSE
	var/prev_see_turfs = FALSE

/datum/action/innate/inteq_renegade_ability/stealth/optical_suite/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob)
		return
	if(active_suite)
		deactivate_suite(owner_mob)
		to_chat(owner_mob, span_notice("Оптический комплекс выключен."))
		return
	prev_see_in_dark = owner_mob.see_in_dark
	prev_see_infrared = owner_mob.see_infrared
	prev_see_turfs = !!(owner_mob.sight & SEE_TURFS)
	owner_mob.see_in_dark = 8
	owner_mob.see_infrared = TRUE
	owner_mob.sight |= SEE_TURFS
	active_suite = TRUE
	to_chat(owner_mob, span_notice("Оптический комплекс включён: темнота, инфракрасное зрение и мезоны."))

// Снимаем только те эффекты зрения, которые добавил сам комплекс.
/datum/action/innate/inteq_renegade_ability/stealth/optical_suite/proc/deactivate_suite(mob/living/carbon/owner_mob)
	owner_mob.see_in_dark = prev_see_in_dark
	if(!prev_see_turfs)
		owner_mob.sight &= ~SEE_TURFS
	active_suite = FALSE
	var/datum/traitor_reputation_system/system = get_reputation_system()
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
	if(!owner_mob || on_cooldown())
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
	to_chat(owner_mob, span_notice("Дверь открыта в обход проверки доступа."))
	begin_cooldown(20 SECONDS)
	INVOKE_ASYNC(src, PROC_REF(open_door_temporary), WEAKREF(target_door))

// Временное открытие без постоянных эффектов emag: open_sesame вешает EMAGGED и блокировку навсегда.
/datum/action/innate/inteq_renegade_ability/deception/door_access/proc/open_door_temporary(datum/weakref/door_ref)
	set waitfor = FALSE
	var/obj/machinery/door/airlock/door = door_ref?.resolve()
	if(!door || QDELETED(door))
		return
	if(door.open())
		addtimer(CALLBACK(src, PROC_REF(close_door), door_ref), 6 SECONDS)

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
		if(owner_mob.put_in_hand(stored_item))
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
	stored_item = held_item
	held_item.forceMove(owner_mob)
	to_chat(owner_mob, span_notice("Предмет спрятан внутри тела."))
	begin_cooldown(2 SECONDS)

/datum/action/innate/inteq_renegade_ability/deception/internal_radio/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	var/obj/item/encryptionkey/inteq/key = new(get_turf(owner_mob))
	if(!owner_mob.put_in_hand(key))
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
		if(candidate_mind?.current && candidate_mind.current != source && candidate_mind.has_antag_datum(/datum/antagonist/inteq_renegade))
			to_chat(candidate_mind.current, span_danger(death_message))

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_liver
	var/active_biomorphed = FALSE

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_liver/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || !ishuman(owner_mob))
		return
	var/mob/living/carbon/human/human_owner = owner_mob
	if(active_biomorphed)
		human_owner.physiology.tox_mod = 1
		active_biomorphed = FALSE
		to_chat(owner_mob, span_notice("Биоморфная печень отключена."))
	else
		human_owner.physiology.tox_mod = 0.15
		active_biomorphed = TRUE
		to_chat(owner_mob, span_notice("Биоморфная печень включена: токсины почти не вредят."))

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_lungs
	var/active_biomorphed = FALSE

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_lungs/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || !ishuman(owner_mob))
		return
	var/mob/living/carbon/human/human_owner = owner_mob
	if(active_biomorphed)
		human_owner.physiology.oxy_mod = 1
		active_biomorphed = FALSE
		to_chat(owner_mob, span_notice("Биоморфные лёгкие отключены."))
	else
		human_owner.physiology.oxy_mod = 0.15
		active_biomorphed = TRUE
		to_chat(owner_mob, span_notice("Биоморфные лёгкие включены: кислородное голодание почти не вредит."))

/datum/action/innate/inteq_renegade_ability/assault/adrenal_implant/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	var/datum/antagonist/inteq_renegade/renegade = owner_mob.mind?.has_antag_datum(/datum/antagonist/inteq_renegade)
	var/datum/traitor_reputation_system/system = renegade?.reputation_system
	if(!system)
		return
	if(system.adrenal_implant_charges <= 0)
		to_chat(owner_mob, span_warning("Адреналиновый имплант разряжен."))
		return
	if(!owner_mob.reagents)
		to_chat(owner_mob, span_warning("Организм не принимает стимулятор."))
		return
	if(!owner_mob.reagents.add_reagent(/datum/reagent/medicine/epinephrine, 10))
		to_chat(owner_mob, span_warning("Имплант не смог впрыснуть адреналин: организм переполнен."))
		return
	system.adrenal_implant_charges--
	owner_mob.adjustStaminaLoss(-100)
	to_chat(owner_mob, span_notice("Имплант впрыснул адреналин. Осталось зарядов: [system.adrenal_implant_charges]."))
	begin_cooldown(ability_cooldown_seconds * (1 SECONDS))

/datum/action/innate/inteq_renegade_ability/assault/adrenaline_surge/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	if(!owner_mob.reagents)
		to_chat(owner_mob, span_warning("Организм не принимает стимулятор."))
		return
	owner_mob.reagents.add_reagent(/datum/reagent/medicine/epinephrine, 12)
	owner_mob.adjustStaminaLoss(-100)
	to_chat(owner_mob, span_notice("Адреналин: силы восстановлены."))
	begin_cooldown(90 SECONDS)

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

/datum/action/innate/inteq_renegade_ability/assault/mantis_blade/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	var/obj/item/melee/transforming/energy/sword/blade = new(get_turf(owner_mob))
	if(!owner_mob.put_in_hand(blade))
		qdel(blade)
		to_chat(owner_mob, span_warning("Руки заняты, клинок не помещается."))
		return
	to_chat(owner_mob, span_notice("Клинок богомола развёрнут."))
	begin_cooldown(120 SECONDS)

/datum/action/innate/inteq_renegade_ability/assault/monowire/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob || on_cooldown())
		return
	var/obj/item/melee/transforming/energy/sword/monowire/wire = new(get_turf(owner_mob))
	if(!owner_mob.put_in_hand(wire))
		qdel(wire)
		to_chat(owner_mob, span_warning("Руки заняты, струна не помещается."))
		return
	to_chat(owner_mob, span_notice("Мономолекулярная струна готова."))
	begin_cooldown(120 SECONDS)

/datum/action/innate/inteq_renegade_ability/assault/berserker
	var/active_berserk = FALSE

/datum/action/innate/inteq_renegade_ability/assault/berserker/Activate()
	var/mob/living/carbon/owner_mob = get_carbon_owner()
	if(!owner_mob)
		return
	if(active_berserk)
		owner_mob.remove_movespeed_modifier(/datum/movespeed_modifier/inteq_berserker)
		if(ishuman(owner_mob))
			var/mob/living/carbon/human/human_owner = owner_mob
			human_owner.physiology.brute_mod = 1
			human_owner.physiology.burn_mod = 1
		active_berserk = FALSE
		to_chat(owner_mob, span_notice("Режим берсерка выключен."))
		return
	owner_mob.add_movespeed_modifier(/datum/movespeed_modifier/inteq_berserker)
	if(ishuman(owner_mob))
		var/mob/living/carbon/human/human_owner = owner_mob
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
	REMOVE_TRAIT(owner_mob, TRAIT_SILENT_FOOTSTEPS, "inteq_renegade_ability")

/datum/action/innate/inteq_renegade_ability/stealth/xray_vision/cleanup_effects(mob/living/carbon/owner_mob)
	REMOVE_TRAIT(owner_mob, TRAIT_XRAY_VISION, "inteq_renegade_ability")

/datum/action/innate/inteq_renegade_ability/deception/fake_mindshield/cleanup_effects(mob/living/carbon/owner_mob)
	REMOVE_TRAIT(owner_mob, TRAIT_FAKE_MINDSHIELD, "inteq_renegade_ability")

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_liver/cleanup_effects(mob/living/carbon/owner_mob)
	if(active_biomorphed && ishuman(owner_mob))
		var/mob/living/carbon/human/human_owner = owner_mob
		human_owner.physiology.tox_mod = 1
		active_biomorphed = FALSE

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_lungs/cleanup_effects(mob/living/carbon/owner_mob)
	if(active_biomorphed && ishuman(owner_mob))
		var/mob/living/carbon/human/human_owner = owner_mob
		human_owner.physiology.oxy_mod = 1
		active_biomorphed = FALSE

/datum/action/innate/inteq_renegade_ability/assault/berserker/cleanup_effects(mob/living/carbon/owner_mob)
	if(active_berserk)
		owner_mob.remove_movespeed_modifier(/datum/movespeed_modifier/inteq_berserker)
		if(ishuman(owner_mob))
			var/mob/living/carbon/human/human_owner = owner_mob
			human_owner.physiology.brute_mod = 1
			human_owner.physiology.burn_mod = 1
		active_berserk = FALSE

/datum/action/innate/inteq_renegade_ability/deception/deathrattle_signal/cleanup_effects(mob/living/carbon/owner_mob)
	if(armed)
		UnregisterSignal(owner_mob, COMSIG_LIVING_DEATH)
		armed = FALSE

/datum/action/innate/inteq_renegade_ability/deception/hidden_storage/cleanup_effects(mob/living/carbon/owner_mob)
	if(stored_item && !QDELETED(stored_item))
		stored_item.forceMove(get_turf(owner_mob))
		stored_item = null

// Пассивные способности работают как постоянные баффы с момента выбора и не занимают кнопку действия.
/datum/action/innate/inteq_renegade_ability/stealth/silent_footsteps/apply_passive(mob/living/carbon/owner_mob)
	ADD_TRAIT(owner_mob, TRAIT_SILENT_FOOTSTEPS, "inteq_renegade_ability")

/datum/action/innate/inteq_renegade_ability/stealth/thermal_vision/apply_passive(mob/living/carbon/owner_mob)
	if(!active_thermal)
		var/datum/traitor_reputation_system/system = get_reputation_system()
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

/datum/action/innate/inteq_renegade_ability/stealth/optical_suite/apply_passive(mob/living/carbon/owner_mob)
	if(!active_suite)
		var/datum/traitor_reputation_system/system = get_reputation_system()
		if(system)
			system.capture_see_infrared_baseline(owner_mob)
		else
			prev_see_infrared = owner_mob.see_infrared
		prev_see_in_dark = owner_mob.see_in_dark
		prev_see_turfs = !!(owner_mob.sight & SEE_TURFS)
		owner_mob.see_in_dark = 8
		owner_mob.sight |= SEE_TURFS
		active_suite = TRUE
		if(system)
			system.refresh_see_infrared(owner_mob)
		else
			owner_mob.see_infrared = TRUE

/datum/action/innate/inteq_renegade_ability/deception/fake_mindshield/apply_passive(mob/living/carbon/owner_mob)
	ADD_TRAIT(owner_mob, TRAIT_FAKE_MINDSHIELD, "inteq_renegade_ability")

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_liver/apply_passive(mob/living/carbon/owner_mob)
	if(!active_biomorphed && ishuman(owner_mob))
		var/mob/living/carbon/human/human_owner = owner_mob
		human_owner.physiology.tox_mod = 0.15
		active_biomorphed = TRUE

/datum/action/innate/inteq_renegade_ability/deception/biomorphed_lungs/apply_passive(mob/living/carbon/owner_mob)
	if(!active_biomorphed && ishuman(owner_mob))
		var/mob/living/carbon/human/human_owner = owner_mob
		human_owner.physiology.oxy_mod = 0.15
		active_biomorphed = TRUE

/datum/antagonist/inteq_renegade
	name = "InteQ Renegade"
	roundend_category = "InteQ Renegades"
	antagpanel_category = "InteQ Renegade"
	job_rank = ROLE_INTEQ
	ui_name = "AntagInfoInteQ"
	ui_intro = FALSE
	antag_moodlet = /datum/mood_event/focused
	antag_hud_type = ANTAG_HUD_TRAITOR
	antag_hud_name = "traitor"
	threat = 5
	reminded_times_left = 2
	var/should_equip = TRUE
	var/datum/traitor_reputation_system/reputation_system
	var/datum/component/uplink/uplink
	var/static/list/ability_stub_types = list(
		/datum/action/innate/inteq_renegade_ability/stealth/apc_shutdown,
		/datum/action/innate/inteq_renegade_ability/stealth/silent_footsteps,
		/datum/action/innate/inteq_renegade_ability/stealth/thermal_vision,
		/datum/action/innate/inteq_renegade_ability/stealth/area_blackout,
		/datum/action/innate/inteq_renegade_ability/stealth/stealth_cocoon,
		/datum/action/innate/inteq_renegade_ability/stealth/warp_recall,
		/datum/action/innate/inteq_renegade_ability/stealth/xray_vision,
		/datum/action/innate/inteq_renegade_ability/stealth/optical_suite,
		/datum/action/innate/inteq_renegade_ability/deception/fake_mindshield,
		/datum/action/innate/inteq_renegade_ability/deception/freedom_pulse,
		/datum/action/innate/inteq_renegade_ability/deception/hidden_storage,
		/datum/action/innate/inteq_renegade_ability/deception/door_access,
		/datum/action/innate/inteq_renegade_ability/deception/internal_radio,
		/datum/action/innate/inteq_renegade_ability/deception/deathrattle_signal,
		/datum/action/innate/inteq_renegade_ability/deception/biomorphed_liver,
		/datum/action/innate/inteq_renegade_ability/deception/biomorphed_lungs,
		/datum/action/innate/inteq_renegade_ability/assault/adrenal_implant,
		/datum/action/innate/inteq_renegade_ability/assault/adrenaline_surge,
		/datum/action/innate/inteq_renegade_ability/assault/reinforced_jump,
		/datum/action/innate/inteq_renegade_ability/assault/combat_stimulant,
		/datum/action/innate/inteq_renegade_ability/assault/mantis_blade,
		/datum/action/innate/inteq_renegade_ability/assault/monowire,
		/datum/action/innate/inteq_renegade_ability/assault/berserker,
		/datum/action/innate/inteq_renegade_ability/assault/ballistic_processor,
	)

/datum/antagonist/inteq_renegade/on_gain()
	owner.special_role = job_rank
	reputation_system = new(src)
	forge_objectives()
	if(should_equip && ishuman(owner.current))
		// Имплант-аплинк не виден find_syndicate_uplink() (он не в contents): берём компонент из результата equip_traitor.
		var/atom/movable/uplink_holder = owner.equip_traitor(silent, src, 10, UPLINK_NUKE_OPS, FALSE, TRUE)
		uplink = uplink_holder?.GetComponent(/datum/component/uplink)
	return ..()

/datum/antagonist/inteq_renegade/proc/forge_objectives()
	var/objective_slots = CONFIG_GET(number/inteq_renegade_objectives_amount)
	var/list/required_objectives = list(
		/datum/objective/inteq/recruit_agent,
		/datum/objective/inteq/complete_contracts,
	)
	for(var/required_type in required_objectives)
		if(objective_slots <= 0)
			break
		var/datum/objective/required_objective = new required_type()
		required_objective.owner = owner
		required_objective.update_explanation_text()
		objectives += required_objective
		objective_slots--
	var/list/optional_objectives = list(
		/datum/objective/inteq/item_deliveries,
		/datum/objective/inteq/theft_contract,
		/datum/objective/inteq/action_contracts,
		/datum/objective/inteq/reputation,
		/datum/objective/inteq/quality,
	)
	if(GLOB.round_type in list(ROUNDTYPE_DYNAMIC_MEDIUM, ROUNDTYPE_DYNAMIC_HARD, ROUNDTYPE_DYNAMIC_TEAMBASED) && traitor_reputation_has_pvp_dossier_slot())
		optional_objectives += /datum/objective/inteq/pvp_contract
	while(objective_slots > 0 && length(optional_objectives))
		var/optional_type = pick_n_take(optional_objectives)
		var/datum/objective/optional_objective = new optional_type()
		if(istype(optional_objective, /datum/objective/inteq/pvp_contract))
			var/datum/objective/inteq/pvp_contract/pvp_objective = optional_objective
			if(!pvp_objective.reserve_dossier())
				qdel(optional_objective)
				continue
		optional_objective.owner = owner
		optional_objective.update_explanation_text()
		objectives += optional_objective
		objective_slots--
	if(!(locate(/datum/objective/escape) in objectives))
		var/datum/objective/escape/escape_objective = new
		escape_objective.owner = owner
		objectives += escape_objective

/datum/antagonist/inteq_renegade/proc/grant_ability_stub(ability_type)
	if(!(ability_type in ability_stub_types) || !owner?.current)
		return FALSE
	var/datum/action/innate/inteq_renegade_ability/ability = new ability_type()
	if(ability.ability_kind == "passive")
		// Пассивные способности — постоянные баффы без кнопки действия: применяем эффект сразу, иконка не нужна.
		ability.apply_passive(owner.current)
	else
		ability.Grant(owner.current)
	if(reputation_system)
		reputation_system.granted_ability_datums += ability
	return ability

/datum/antagonist/inteq_renegade/greet()
	// Интро Renegade: короткий фрагмент «Perturbator — Future Club», локальный файл из загрузок.
	owner.current.playsound_local(get_turf(owner.current), 'sound/ambience/antag/inteq_renegade.ogg', 100, FALSE, pressure_affected = FALSE)
	to_chat(owner.current, span_big("Вы — оперативник InteQ Renegade."))
	to_chat(owner.current, span_notice("Работайте самостоятельно: выполняйте контракты, повышайте личную репутацию и используйте её для доступа к снаряжению и способностям."))
	owner.announce_objectives()

/datum/antagonist/inteq_renegade/ui_static_data(mob/user)
	var/list/data = list()
	data["theme"] = "inteq"
	data["intro"] = "Вы — оперативник InteQ Renegade."
	data["allies"] = "Каждый оперативник действует самостоятельно."
	data["goal"] = "Выполняйте личные контракты и сохраняйте скрытность."
	data["show_codewords"] = FALSE
	data["has_uplink"] = uplink ? TRUE : FALSE
	if(uplink)
		data["uplink_intro"] = "Аплинк использует каталог InteQ."
		data["uplink_unlock_info"] = uplink.unlock_text
	data["objectives"] = get_objectives()
	return data

/datum/antagonist/inteq_renegade/apply_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/current = mob_override || owner?.current
	if(current)
		add_antag_hud(antag_hud_type, antag_hud_name, current)

/datum/antagonist/inteq_renegade/remove_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/current = mob_override || owner?.current
	if(current)
		remove_antag_hud(antag_hud_type, current)
		set_antag_hud(current, null)

/datum/antagonist/inteq_renegade/on_removal()
	for(var/datum/objective/inteq/pvp_contract/pvp_objective in objectives)
		pvp_objective.release_dossier_reservation()
	QDEL_NULL(reputation_system)
	if(uplink)
		SStgui.update_uis(uplink)
	uplink = null
	return ..()

/datum/antagonist/inteq_renegade/Destroy()
	for(var/datum/objective/inteq/pvp_contract/pvp_objective in objectives)
		pvp_objective.release_dossier_reservation()
	QDEL_NULL(reputation_system)
	return ..()

/datum/antagonist/inteq_recruit
	name = "InteQ Recruit"
	roundend_category = "InteQ Recruits"
	job_rank = ROLE_INTEQ
	ui_name = "AntagInfoInteQ"
	ui_intro = FALSE
	var/datum/component/uplink/uplink

/datum/antagonist/inteq_recruit/can_be_owned(datum/mind/new_owner)
	. = ..()
	if(!.)
		return FALSE
	var/datum/mind/candidate_mind = new_owner || owner
	if(!ishuman(candidate_mind?.current))
		return FALSE
	return !traitor_reputation_candidate_is_protected(candidate_mind, traitor_mode_antag_protected_jobs())

/datum/antagonist/inteq_recruit/on_gain()
	owner.special_role = job_rank
	if(ishuman(owner.current))
		owner.equip_traitor(silent, src, 10, UPLINK_TRAITORS, FALSE)
		uplink = owner.find_syndicate_uplink()
	var/datum/objective/inteq/recruit_support/support_objective = new
	support_objective.owner = owner
	objectives += support_objective
	return ..()

/datum/antagonist/inteq_recruit/greet()
	to_chat(owner.current, span_notice("Вы завербованы оперативником InteQ. Ваша задача — помогать только своему нанимателю. Аплинк содержит 10 ТК; отдельные репутация и досье недоступны."))
	owner.announce_objectives()

/datum/antagonist/inteq_recruit/ui_static_data(mob/user)
	return list(
		"theme" = "inteq",
		"intro" = "Вы завербованы в InteQ для поддержки своего нанимателя.",
		"allies" = "Сотрудничайте только со своим нанимателем.",
		"goal" = "Помогайте нанимателю выполнять его цели.",
		"show_codewords" = FALSE,
		"has_uplink" = uplink ? TRUE : FALSE,
		"objectives" = get_objectives(),
	)

/proc/traitor_mode_antag_protected_jobs()
	var/datum/game_mode/traitor/traitor_mode = new
	. = traitor_mode.restricted_jobs.Copy()
	if(CONFIG_GET(flag/protect_roles_from_antagonist))
		. += traitor_mode.protected_jobs
		var/datum/dynamic_ruleset/midround/autotraitor/traitor_ruleset = new
		. += traitor_ruleset.protected_roles
		qdel(traitor_ruleset)
	if(CONFIG_GET(flag/protect_assistant_from_antagonist))
		. += "Assistant"
	qdel(traitor_mode)

/proc/traitor_reputation_candidate_is_protected(datum/mind/candidate_mind, list/protected_jobs)
	if(!candidate_mind)
		return TRUE
	var/mob/living/current = candidate_mind.current
	if(!current || jobban_isbanned(current, ROLE_TRAITOR) || jobban_isbanned(current, ROLE_INTEQ))
		return TRUE
	if(candidate_mind.assigned_role in GLOB.command_positions || candidate_mind.assigned_role in GLOB.security_positions)
		return TRUE
	if(candidate_mind.assigned_role in protected_jobs || candidate_mind.unconvertable || candidate_mind.is_ghost_role())
		return TRUE
	return HAS_TRAIT(current, TRAIT_MINDSHIELD)

/proc/get_random_traitor_reputation_dropoff_area()
	var/list/candidate_areas = list()
	for(var/area/maintenance/maintenance_area as anything in GLOB.maintenance_areas)
		for(var/turf/open/floor/floor_turf in maintenance_area.contents)
			if(!is_station_level(floor_turf.z))
				continue
			candidate_areas += maintenance_area
			break
	return length(candidate_areas) ? pick(candidate_areas) : null

/proc/get_random_dropoff_location()
	var/list/candidate_areas = list()
	// Технические помещения (стандартное)
	for(var/area/maintenance/maintenance_area as anything in GLOB.maintenance_areas)
		for(var/turf/open/floor/floor_turf in maintenance_area.contents)
			if(!is_station_level(floor_turf.z))
				continue
			candidate_areas += maintenance_area
			break
	
	// Добавляем другие варианты для разнообразия
	// GLOB.the_station_areas хранит типы (пути); экземпляр берём через areas_by_type
	for(var/area_type as anything in GLOB.the_station_areas)
		var/area/station_area = GLOB.areas_by_type[area_type]
		if(!station_area)
			continue
		var/turf/first_turf = station_area.contents[1]
		if(!first_turf || !is_station_level(first_turf.z))
			continue
		if(istype(station_area, /area/maintenance))
			candidate_areas += station_area
		else if(prob(20)) // Шанс добавить нестандартную зону
			candidate_areas += station_area
	
	return length(candidate_areas) ? pick(candidate_areas) : null

/proc/prepare_traitor_reputation_round()
	if(GLOB.traitor_reputation_event_round == SSticker.round_start_time)
		return
	GLOB.traitor_reputation_event_round = SSticker.round_start_time
	GLOB.traitor_reputation_event_occurrences.Cut()
	GLOB.traitor_reputation_pvp_objective_reservations.Cut()
	GLOB.traitor_reputation_recruitment_offer_ckeys.Cut()
	GLOB.traitor_reputation_agent_chat_messages.Cut()
	GLOB.traitor_reputation_agent_chat_members.Cut()

/proc/traitor_reputation_has_pvp_dossier_slot(datum/objective/inteq/pvp_contract/reservation)
	prepare_traitor_reputation_round()
	var/issued_dossiers = GLOB.traitor_reputation_event_occurrences["pvp_contract"]
	if(isnull(issued_dossiers))
		issued_dossiers = 0
	var/reserved_dossiers = length(GLOB.traitor_reputation_pvp_objective_reservations)
	if(reservation?.dossier_reserved && (reservation in GLOB.traitor_reputation_pvp_objective_reservations))
		reserved_dossiers--
	return issued_dossiers + reserved_dossiers < TRAITOR_REPUTATION_EVENT_MAX_OCCURRENCES

// Финальные испытания Renegade: настоящие проверяемые цели вместо текстовых поручений.
// Зачёт финальной миссии возможен только в Dynamic Hard — во всех подтипах ниже.

// Захват шаттла как финальная операция: зачёт только в Dynamic Hard.
/datum/objective/hijack/inteq_final/check_completion()
	if(GLOB.round_type != ROUNDTYPE_DYNAMIC_HARD)
		return FALSE
	return ..()

// Подрыв боеголовки как финальная операция: зачёт только в Dynamic Hard.
/datum/objective/nuclear/inteq_final/check_completion()
	if(GLOB.round_type != ROUNDTYPE_DYNAMIC_HARD)
		return FALSE
	return ..()

// Кража диска как часть финальной операции: зачёт только в Dynamic Hard.
/datum/objective/steal/inteq_final/check_completion()
	if(GLOB.round_type != ROUNDTYPE_DYNAMIC_HARD)
		return FALSE
	return ..()
/datum/objective/inteq/final_mission_base
	completable = TRUE

/datum/objective/inteq/final_mission_base/final_heads
	var/list/datum/weakref/target_refs = list()

/datum/objective/inteq/final_mission_base/final_heads/proc/snapshot_command_heads()
	target_refs.Cut()
	for(var/mob/player_mob in GLOB.player_list)
		var/datum/mind/candidate_mind = player_mob.mind
		if(!candidate_mind || candidate_mind == owner)
			continue
		if(candidate_mind.assigned_role in GLOB.command_positions)
			target_refs += WEAKREF(candidate_mind)

/datum/objective/inteq/final_mission_base/final_heads/check_completion()
	if(GLOB.round_type != ROUNDTYPE_DYNAMIC_HARD)
		return FALSE
	var/mob/living/carbon/owner_mob = owner?.current
	if(!isliving(owner_mob))
		return FALSE
	var/list/obj/item/bodypart/head/carried_heads = list()
	for(var/obj/item/bodypart/head/head in owner_mob.GetAllContents())
		carried_heads += head
	var/list/obj/item/bodypart/head/matched_heads = list()
	for(var/datum/weakref/target_ref in target_refs)
		var/datum/mind/target_mind = target_ref.resolve()
		var/mob/living/target_mob = target_mind?.current
		if(!target_mob || target_mob.stat != DEAD)
			return FALSE
		if(ishuman(target_mob))
			var/mob/living/carbon/human/target_human = target_mob
			if(target_human.get_bodypart(BODY_ZONE_HEAD))
				return FALSE
		var/obj/item/bodypart/head/matched_head
		for(var/obj/item/bodypart/head/head in carried_heads)
			if(head in matched_heads)
				continue
			if(head.real_name && target_mob.real_name && head.real_name == target_mob.real_name)
				matched_head = head
				break
		if(!matched_head)
			for(var/obj/item/bodypart/head/head in carried_heads)
				if(!(head in matched_heads))
					matched_head = head
					break
		if(!matched_head)
			return FALSE
		matched_heads += matched_head
	return TRUE

/datum/objective/inteq/final_mission_base/final_reinforcement/check_completion()
	if(GLOB.round_type != ROUNDTYPE_DYNAMIC_HARD)
		return FALSE
	var/datum/traitor_reputation_system/system = get_reputation_system()
	if(!system?.final_mission_activated)
		return FALSE
	for(var/mob/player_mob in GLOB.player_list)
		var/datum/mind/candidate_mind = player_mob.mind
		if(!candidate_mind)
			continue
		if(candidate_mind.has_antag_datum(/datum/antagonist/nukeop) && isliving(candidate_mind.current) && is_station_level(candidate_mind.current.z))
			return TRUE
	return FALSE

/datum/objective/inteq/final_mission_base/final_crystal/check_completion()
	if(GLOB.round_type != ROUNDTYPE_DYNAMIC_HARD)
		return FALSE
	var/datum/traitor_reputation_system/system = get_reputation_system()
	return system?.cascade_started == TRUE

#define SUPERMATTER_CASCADE_PERCENT 80

// Порт каскада суперматерии с /tg/station (destabilizing_crystal, sm_delam/cascade, crystal_mass, cascade_portal).
// Адаптации под BlueMoon: нет системы delam-стратегий (кристалл запускает каскад сразу, как локальный explode()),
// mood-ивента cascade, флага шаттла supermatter_cascade и сигнала PRE_BULLET_ACT — эти места отмечены в коде.

/obj/item/destabilizing_crystal
	name = "дестабилизирующий кристалл"
	desc = "Кристалл, способный дестабилизировать суперматерию и запустить резонансный каскад. Аккуратно приложите его к полностью стабильной суперматерии и начните деламинацию. Не дайте никому вас остановить."
	icon = 'icons/obj/machines/engine/supermatter.dmi'
	icon_state = "destabilizing_crystal"
	w_class = WEIGHT_CLASS_NORMAL
	item_flags = NO_PIXEL_RANDOM_DROP
	throwforce = 5
	throw_speed = 1
	throw_range = 2

/obj/item/destabilizing_crystal/proc/use_on_supermatter(obj/machinery/power/supermatter_crystal/sm, mob/living/user)
	if(!sm.is_main_engine)
		to_chat(user, span_warning("Кристалл можно применять только к главной суперматерии."))
		return FALSE
	if(sm.get_integrity() < SUPERMATTER_CASCADE_PERCENT)
		to_chat(user, span_warning("Кристалл можно применять только к суперматерии с целостностью не ниже [SUPERMATTER_CASCADE_PERCENT]%."))
		return FALSE
	to_chat(user, span_warning("Вы начинаете прикреплять [src] к суперматерии..."))
	if(!do_after(user, 3 SECONDS, sm))
		return FALSE
	if(!sm || QDELETED(sm) || !sm.is_main_engine || sm.get_integrity() < SUPERMATTER_CASCADE_PERCENT)
		to_chat(user, span_warning("Суперматерия больше не подходит для дестабилизации."))
		return FALSE
	var/datum/antagonist/inteq_renegade/renegade = user.mind?.has_antag_datum(/datum/antagonist/inteq_renegade)
	var/datum/traitor_reputation_system/system = renegade?.reputation_system
	if(!system?.final_mission_activated || system.final_mission_type != "crystal" || GLOB.round_type != ROUNDTYPE_DYNAMIC_HARD)
		to_chat(user, span_warning("Командование InteQ не разрешало запуск каскада."))
		return FALSE
	message_admins("[key_name_admin(user)] прикрепил [src] к суперматерии в [ADMIN_VERBOSEJMP(sm)].")
	user.log_message("прикрепил [src] к суперматерии", LOG_GAME)
	user.investigate_log("прикрепил [src] к суперматерии.", INVESTIGATE_SUPERMATTER)
	to_chat(user, span_danger("[src] щёлкает и прилипает к суперматерии."))
	system.cascade_started = TRUE
	var/datum/sm_delam/cascade/cascade = new
	cascade.delaminate(sm)
	qdel(src)
	return TRUE

/datum/sm_delam/cascade

/datum/sm_delam/cascade/proc/delaminate(obj/machinery/power/supermatter_crystal/sm)
	set waitfor = FALSE
	var/turf/sm_turf = get_turf(sm)
	message_admins("[ADMIN_VERBOSEJMP(sm)] запустил резонансный каскад.")
	sm.investigate_log("запустил резонансный каскад.", INVESTIGATE_SUPERMATTER)
	sm.cascade_detonating = TRUE
	effect_explosion(sm)
	effect_emergency_state(sm)
	effect_cascade_demoralize()
	priority_announce("Произошло событие резонансного сдвига типа C в вашем секторе. Сканирование указывает на локальный колебательный флюс, влияющий на пространственную и гравитационную подструктуры. Образовалось несколько резонансных очагов. Просьба сохранять спокойствие.", "Ассоциация наблюдения НаноТрейзен", 'sound/announcer/alarm/airraid.ogg')
	sleep(2 SECONDS)
	effect_strand_shuttle()
	sleep(5 SECONDS)
	var/obj/cascade_portal/rift = effect_evac_rift_start()
	RegisterSignal(rift, COMSIG_QDELETING, PROC_REF(end_round_holder))
	SSsupermatter_cascade.can_fire = TRUE
	SSsupermatter_cascade.cascade_initiated = TRUE
	effect_crystal_mass(sm_turf, rift)
	qdel(sm)

/datum/sm_delam/cascade/proc/calculate_explosion(obj/machinery/power/supermatter_crystal/sm)
	return sm.explosion_power * clamp(sm.power / POWER_PENALTY_THRESHOLD, 0.205, 1)

/datum/sm_delam/cascade/proc/effect_explosion(obj/machinery/power/supermatter_crystal/sm)
	var/turf/sm_turf = get_turf(sm)
	var/calc = calculate_explosion(sm)
	explosion(sm_turf, calc * 0.5, calc + 2, calc + 4)

/datum/sm_delam/cascade/proc/effect_emergency_state(obj/machinery/power/supermatter_crystal/sm)
	make_maint_all_access()
	var/turf/sm_turf = get_turf(sm)
	for(var/obj/machinery/light/light_to_break in GLOB.machines)
		var/turf/light_turf = get_turf(light_to_break)
		if(sm_turf && light_turf && light_turf.z == sm_turf.z && prob(35))
			light_to_break.break_light_tube()

/datum/sm_delam/cascade/proc/effect_cascade_demoralize()
	for(var/mob/player in GLOB.player_list)
		if(!isdead(player))
			to_chat(player, span_bolddanger("Всё вокруг вас резонирует с мощной энергией. Это не к добру."))
			SEND_SIGNAL(player, COMSIG_ADD_MOOD_EVENT, "delam", /datum/mood_event/delam)
		SEND_SOUND(player, 'sound/magic/charge.ogg')

// Адаптация: в форке нет флага шаттла supermatter_cascade и hostile-environment регистрации,
// поэтому только бесконечный таймер шаттла.
/datum/sm_delam/cascade/proc/effect_strand_shuttle()
	SSshuttle.emergency.setTimer(INFINITY)
	if(SSshuttle.emergency.mode == SHUTTLE_ESCAPE)
		minor_announce("ОШИБКА: обнаружена коррупция навигационных протоколов. Соединение с транспондером потеряно. Калибровка резервного маршрута выхода...", "Аварийный шаттл", TRUE)
		var/area/escape_area = GLOB.areas_by_type[/area/shuttle/escape]
		if(escape_area)
			for(var/turf/escape_turf in escape_area.contents)
				for(var/mob/living/mob in escape_turf)
					if(mob.buckled)
						continue
					if(mob.client)
						shake_camera(mob, 3 SECONDS * 0.25, 1)
					mob.Paralyze(3 SECONDS, TRUE)

/datum/sm_delam/cascade/proc/effect_evac_rift_start()
	var/obj/cascade_portal/rift = new /obj/cascade_portal(pick(GLOB.generic_event_spawns))
	priority_announce("Нас поразил секторный электромагнитный импульс. Все системы тяжело повреждены, включая те, что нужны для навигации шаттла. Мы можем лишь заключить, что на станции или рядом с ней происходит каскад суперматерии.\n\nЭвакуация обычными средствами больше невозможна; однако нам удалось открыть разлом рядом с [get_area_name(rift)]. Весь персонал обязан войти в разлом любыми доступными средствами.\n\n[Gibberish("Спасение выживших будет проведено после восстановления необходимых средств.", FALSE, 5)] [Gibberish("Удачи--", FALSE, 25)]")
	return rift

/datum/sm_delam/cascade/proc/effect_crystal_mass(turf/sm_turf, avoid)
	new /obj/crystal_mass(sm_turf)
	var/list/possible_spawns = GLOB.generic_event_spawns.Copy()
	for(var/i in 1 to rand(4, 6))
		var/turf/spawn_location
		var/attempts = 0
		do
			spawn_location = pick_n_take(possible_spawns)
			attempts++
		while(spawn_location && get_dist(spawn_location, avoid) < 30 && attempts < 20)
		if(spawn_location)
			new /obj/crystal_mass(get_turf(spawn_location))

// Сигнальные обработчики не могут спать, поэтому уходим в асинхронный вызов.
/datum/sm_delam/cascade/proc/end_round_holder()
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(effect_evac_rift_end))

/datum/sm_delam/cascade/proc/effect_evac_rift_end()
	priority_announce("[Gibberish("Разлом уничтожен, мы больше не можем вам помочь.", FALSE, 5)]")
	sleep(25 SECONDS)
	priority_announce("Сообщается о формировании кристаллических семян после резонансного сдвига. Быстрое расширение кристаллической массы пропорционально росту гравитационной силы. Предвидится полный гравитационный коллапс материи.", "Ассоциация наблюдения НаноТрейзен")
	sleep(25 SECONDS)
	priority_announce("[Gibberish("Все попытки эвакуации прекращены, и все активы выведены из вашего сектора. Оставшимся выжившим [station_name()] — прощайте.", FALSE, 5)]")
	if(SSshuttle.emergency.mode == SHUTTLE_ESCAPE)
		var/shuttle_msg = "Навигационный протокол переведён на резервный маршрут. Переориентация блюспейс-корабля на вектор выхода. ETA 15 секунд."
		if(SSshuttle.emergency.is_hijacked())
			shuttle_msg = Gibberish(shuttle_msg, TRUE, 15)
		minor_announce(shuttle_msg, "Аварийный шаттл", TRUE)
		SSshuttle.emergency.setTimer(15 SECONDS)
		return
	sleep(10 SECONDS)
	SSticker.news_report = "supermatter_cascade"
	SSticker.force_ending = TRUE

/obj/crystal_mass
	name = "кристаллическая масса"
	desc = "Эта массивная кристаллическая масса нависает над вами, трескается и скрипит при каждом, казалось бы, случайном движении."
	icon = 'icons/turf/crystal_cascade.dmi'
	icon_state = "crystal_cascade_1"
	layer = AREA_LAYER
	opacity = FALSE
	density = TRUE
	anchored = TRUE
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF | FREEZE_PROOF
	light_power = 1
	light_range = 5
	light_color = "#ffff66"
	move_resist = INFINITY
	var/list/available_dirs = list(NORTH, SOUTH, EAST, WEST, UP, DOWN)
	COOLDOWN_DECLARE(sm_wall_cooldown)

/obj/crystal_mass/Initialize(mapload, dir_to_remove)
	. = ..()
	icon_state = "crystal_cascade_[rand(1, 6)]"
	START_PROCESSING(SSsupermatter_cascade, src)
	playsound(src, 'sound/misc/cracking_crystal.ogg', 45, TRUE)
	available_dirs -= dir_to_remove
	var/turf/our_turf = get_turf(src)
	if(our_turf)
		our_turf.opacity = FALSE

/obj/crystal_mass/process()
	if(!COOLDOWN_FINISHED(src, sm_wall_cooldown))
		return
	if(!available_dirs || !length(available_dirs))
		return PROCESS_KILL
	COOLDOWN_START(src, sm_wall_cooldown, rand(0, 3 SECONDS))
	var/picked_dir = pick_n_take(available_dirs)
	var/turf/next_turf = get_step_multiz(src, picked_dir)
	icon_state = "crystal_cascade_[rand(1, 6)]"
	if(!next_turf || locate(/obj/crystal_mass) in next_turf)
		return
	for(var/atom/movable/checked_atom as anything in next_turf)
		if(isliving(checked_atom))
			var/mob/living/checked_mob = checked_atom
			dust_checked_mob(checked_mob)
		else if(istype(checked_atom, /obj/cascade_portal))
			checked_atom.visible_message(span_userdanger("[checked_atom] с визгом закрывается, когда его задевает [src]! Слишком поздно!"))
			playsound(get_turf(checked_atom), 'sound/magic/charge.ogg', 50, TRUE)
			qdel(checked_atom)
		else if(isitem(checked_atom))
			playsound(get_turf(checked_atom), 'sound/effects/supermatter.ogg', 50, TRUE)
			qdel(checked_atom)
	new /obj/crystal_mass(next_turf, get_dir(next_turf, src))

// Адаптация: в форке нет компонента supermatter_crystal и сигнала PRE_BULLET_ACT,
// поэтому пыль — собственным проктом, а пули масса не ест.
/obj/crystal_mass/proc/dust_checked_mob(mob/living/nom)
	nom.visible_message(span_danger("[src] бросается на [nom], касаясь его... тело [nom.p_their()] начинает светиться ярким светом, кристаллизуясь изнутри и присоединяясь к [src]!"), span_userdanger("Кристаллическая масса бросается на вас и бьёт в грудь. Ваше зрение заполняет ослепительный свет, и вы думаете: «Вот и всё»."))
	playsound(get_turf(src), 'sound/effects/supermatter.ogg', 50, TRUE)
	nom.dust()

/obj/crystal_mass/singularity_act()
	return

/obj/crystal_mass/attack_tk(mob/user)
	if(!iscarbon(user))
		return
	var/mob/living/carbon/jedi = user
	to_chat(jedi, span_userdanger("Это была очень плотная идея."))
	jedi.ghostize()
	var/obj/item/organ/brain/rip_u = locate(/obj/item/organ/brain) in jedi.internal_organs
	if(rip_u)
		rip_u.Remove(jedi)
		qdel(rip_u)
	return COMPONENT_CANCEL_ATTACK_CHAIN

/obj/crystal_mass/Destroy()
	STOP_PROCESSING(SSsupermatter_cascade, src)
	return ..()

/obj/cascade_portal
	name = "разлом блюспейса"
	desc = "Ваш разум начинает вращаться, пытаясь постичь то, что он видит."
	icon = 'icons/effects/cascade_portal.dmi'
	icon_state = "reality"
	anchored = TRUE
	appearance_flags = LONG_GLIDE
	density = TRUE
	light_color = "#ff2222"
	light_power = 0.7
	light_range = 15
	move_resist = INFINITY
	pixel_x = -96
	pixel_y = -96
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF | FREEZE_PROOF

/obj/cascade_portal/Initialize(mapload)
	. = ..()
	var/turf/location = get_turf(src)
	var/area_name = get_area_name(src)
	message_admins("Разлом выхода создан в [area_name]. [ADMIN_VERBOSEJMP(location)]")
	log_game("Разлом выхода был создан в [area_name].")
	investigate_log("создан в [area_name].", INVESTIGATE_SUPERMATTER)

/obj/cascade_portal/Destroy(force, ...)
	var/turf/location = get_turf(src)
	var/area_name = get_area_name(src)
	message_admins("Разлом выхода в [area_name] удалён. [ADMIN_VERBOSEJMP(location)]")
	log_game("Разлом выхода в [area_name] был удалён.")
	investigate_log("был удалён.", INVESTIGATE_SUPERMATTER)
	return ..()

/obj/cascade_portal/Bumped(atom/movable/hit_object)
	consume(hit_object)
	new /obj/effect/particle_effect/sparks(loc)
	playsound(loc, 'sound/magic/charge.ogg', 50, TRUE)

/obj/cascade_portal/proc/consume(atom/movable/consumed_object)
	if(isliving(consumed_object))
		var/turf/arrival_turf
		var/attempts = 0
		do
			arrival_turf = get_random_station_turf()
			attempts++
		while((!arrival_turf || !is_safe_turf(arrival_turf)) && attempts < 50)
		if(!arrival_turf || !is_safe_turf(arrival_turf))
			to_chat(consumed_object, span_warning("Разлом нестабилен: безопасной точки выхода не нашлось, переход не состоялся."))
			return
		consumed_object.visible_message(span_danger("[consumed_object] входит в [src]... Ослепительный свет накрывает тело [consumed_object.p_their()], а затем полностью исчезает!"), span_userdanger("Вы входите в [src], и ваше тело омывает мощный синий свет. Вы размышляете об этом решении, прежде чем оказаться лицом на холодном твёрдом полу."), span_hear("Вы слышите громкий треск, когда мимо проходит искажение."))
		var/mob/living/consumed_mob = consumed_object
		message_admins("[key_name_admin(consumed_mob)] вошёл в [src] [ADMIN_VERBOSEJMP(src)].")
		investigate_log("вошёл в разлом ([key_name(consumed_mob)]).", INVESTIGATE_SUPERMATTER)
		consumed_mob.forceMove(arrival_turf)
		consumed_mob.Paralyze(100)
		consumed_mob.adjustBruteLoss(30)
		consumed_mob.flash_act(1, TRUE, TRUE)
		new /obj/effect/particle_effect/sparks(consumed_object)
		playsound(consumed_object, 'sound/magic/charge.ogg', 50, TRUE)
	else if(isitem(consumed_object))
		consumed_object.visible_message(span_danger("[consumed_object] врезается в [src] и исчезает из виду."), null, span_hear("Вы слышите громкий треск, когда мимо проходит искажение."))
		qdel(consumed_object)

/datum/traitor_reputation_system
	var/static/author = ""
	var/static/agent_chat_history_limit = 50
	var/datum/weakref/owner_ref
	var/datum/weakref/owner_mind_ref
	var/datum/weakref/owner_mob_ref
	var/reputation = 0
	var/earned_tc = 0
	var/spent_tc = 0
	var/completed_goals = 0
	var/recruited_agents = 0
	var/completed_item_contracts = 0
	var/completed_theft_contracts = 0
	var/completed_action_contracts = 0
	var/completed_pvp_contracts = 0
	var/quality_score = 0
	var/quality_contracts = 0
	var/threat_level = "neutral"
	var/passive_reputation_timer
	var/comms_restore_timer
	var/comms_pending_timer
	var/list/disabled_comms_machines
	var/list/pending_comms_restore = list()
	var/baseline_see_infrared = FALSE
	var/datum/weakref/baseline_ir_mob_ref
	var/next_reroll = 0
	var/next_item_contract = 0
	var/next_item_contract_timer
	var/next_action_contract = 0
	var/next_comms_perk = 0
	var/next_alert_perk = 0
	var/next_evac_perk = 0
	var/list/active_contracts = list()
	var/list/contract_pool = list()
	var/list/used_contracts_in_tier = list()
	var/datum/objective/final_mission
	var/final_mission_activated = FALSE
	var/final_mission_type = ""
	var/cascade_started = FALSE
	var/list/granted_ability_types = list()
	var/list/granted_ability_datums = list()
	var/adrenal_implant_charges = 5
	var/list/claimed_tier_thresholds = list()
	var/list/granted_abilities_ui = list()
	var/list/ability_unlocks_done = list()
	// Открытые выбором игрока пороги: unlock_key -> list("branch", "threshold"). Выдача abilities только после выбора в досье.
	var/list/pending_ability_choices = list()
	var/list/ability_choice_history = list()
	var/current_tier_index = 0
	var/static/list/final_mission_templates = list(
		list("type" = "reinforcement", "title" = "Операция «Подкрепление»", "description" = "Организуйте прибытие ядерных оперативников на станцию."),
		list("type" = "crystal", "title" = "Операция «Особый кристалл»", "description" = "Уничтожьте суперматерию, используя специальный кристалл InteQ: подойдите к ней вплотную и примените кристалл."),
		list("type" = "heads", "title" = "Операция «Коллекция»", "description" = "Убейте глав отделов, обезглавьте их и носите отрубленные головы при себе."),
		list("type" = "hijack", "title" = "Операция «Захват»", "description" = "Захватите аварийный шаттл, взломав консоль управления (ALT-ЛКМ по консоли), и уведите его от станции."),
		list("type" = "nuclear_finale", "title" = "Операция «Ядерный финал»", "description" = "Похитите диск ядерной аутентификации и взорвите ядерную боеголовку."),
	)
	var/static/list/reputation_tiers = list(
		list("threshold" = 150, "bonus_tc" = 4, "bonus_tc_chance" = 15, "threat_level" = "caution", "label" = "Повышенная настороженность"),
		list("threshold" = 300, "bonus_tc" = 6, "bonus_tc_chance" = 20, "threat_level" = "warning", "label" = "Подозрение подтверждено"),
		list("threshold" = 600, "bonus_tc" = 10, "bonus_tc_chance" = 25, "threat_level" = "high_alert", "label" = "Активная охота"),
		list("threshold" = 1000, "bonus_tc" = 13, "bonus_tc_chance" = 25, "threat_level" = "critical", "label" = "Критическая угроза"),
	)
	var/static/list/contract_templates = list(
		// === Низкий риск (min_rep = 0) — у офицеров СБ, в локерах, легко достать ===
		list("title" = "Бронежилет офицера", "description" = "Добудьте служебный бронежилет офицера безопасности и передайте через дроппод.", "location" = "Шкафчик безопасности", "item" = /obj/item/clothing/suit/armor/vest/alt, "tc" = 3, "rep" = 50, "min_rep" = 0),
		list("title" = "Шлем офицера", "description" = "Раздобудьте шлем офицера безопасности и передайте через дроппод.", "location" = "Шкафчик безопасности", "item" = /obj/item/clothing/head/helmet/sec, "tc" = 3, "rep" = 50, "min_rep" = 0),
		list("title" = "Боевой нож", "description" = "Добудьте боевой нож и передайте его InteQ.", "location" = "Пост безопасности", "item" = /obj/item/kitchen/knife/combat, "tc" = 3, "rep" = 50, "min_rep" = 0),
		list("title" = "Наручники", "description" = "Добудьте металлические наручники с поста безопасности и передайте InteQ.", "location" = "Пост безопасности", "item" = /obj/item/restraints/handcuffs, "tc" = 2, "rep" = 40, "min_rep" = 0),
		list("title" = "Скрытый бронежилет детектива", "description" = "Достаньте скрытый бронежилет детектива и передайте его InteQ.", "location" = "Кабинет детектива", "item" = /obj/item/clothing/suit/armor/vest/det_suit, "tc" = 3, "rep" = 50, "min_rep" = 0),
		list("title" = "Револьвер детектива", "description" = "Добудьте служебный револьвер детектива и передайте через дроппод.", "location" = "Кабинет детектива", "item" = /obj/item/gun/ballistic/revolver/detective, "tc" = 3, "rep" = 55, "min_rep" = 0),
		list("title" = "Дизейблер", "description" = "Изъмите дизейблер из поста безопасности и передайте InteQ.", "location" = "Пост безопасности", "item" = /obj/item/gun/energy/disabler, "tc" = 3, "rep" = 55, "min_rep" = 0),
		list("title" = "Пистолет Enforcer", "description" = "Добудьте служебный пистолет Enforcer офицера безопасности и передайте InteQ.", "location" = "Пост безопасности", "item" = /obj/item/gun/ballistic/automatic/pistol/enforcer, "tc" = 3, "rep" = 50, "min_rep" = 0),
		list("title" = "Флэшбанги", "description" = "Добудьте коробку со светошумовыми гранатами из оружейной и передайте InteQ.", "location" = "Оружейная", "item" = /obj/item/storage/box/flashbangs, "tc" = 3, "rep" = 50, "min_rep" = 0),
		list("title" = "Баллистический шлем", "description" = "Добудьте тактический шлем из оружейной и передайте InteQ.", "location" = "Оружейная", "item" = /obj/item/clothing/head/helmet/alt, "tc" = 4, "rep" = 60, "min_rep" = 0),

		// === Средний риск (min_rep = 150) — оружейная (ACCESS_WEAPONS), варден, тейзеры ===
		list("title" = "Дробовик оружейной", "description" = "Изъмите риот-дробовик из оружейной и передайте InteQ.", "location" = "Оружейная", "item" = /obj/item/gun/ballistic/shotgun/riot, "tc" = 4, "rep" = 65, "min_rep" = 150),
		list("title" = "Лазерный карабин", "description" = "Изъмите лазерный карабин из оружейной и передайте InteQ.", "location" = "Оружейная", "item" = /obj/item/gun/energy/laser/carbine, "tc" = 4, "rep" = 65, "min_rep" = 150),
		list("title" = "Энергопистолет охраны", "description" = "Изъмите энергетический пистолет из оружейной и передайте InteQ.", "location" = "Оружейная", "item" = /obj/item/gun/energy/e_gun, "tc" = 4, "rep" = 65, "min_rep" = 150),
		list("title" = "Риот-шлем", "description" = "Раздобудьте противоударный шлем из оружейной и передайте через дроппод.", "location" = "Оружейная", "item" = /obj/item/clothing/head/helmet/riot, "tc" = 4, "rep" = 65, "min_rep" = 150),
		list("title" = "Риот-броня", "description" = "Изъмите полный риот-костюм из оружейной и передайте InteQ.", "location" = "Оружейная", "item" = /obj/item/clothing/suit/armor/riot, "tc" = 5, "rep" = 85, "min_rep" = 150),
		list("title" = "Пуленепробиваемый бронежилет", "description" = "Изъмите усиленный бронежилет из арсенала и передайте InteQ.", "location" = "Оружейная", "item" = /obj/item/clothing/suit/armor/bulletproof, "tc" = 6, "rep" = 100, "min_rep" = 150),
		list("title" = "Дробовик-пистолет вардена", "description" = "Изъмите компактный дробовик вардена и передайте InteQ.", "location" = "Кабинет вардена", "item" = /obj/item/gun/energy/pumpaction/defender, "tc" = 5, "rep" = 90, "min_rep" = 150),
		list("title" = "Бронежилет вардена", "description" = "Добудьте бронированный жилет вардена и передайте через дроппод.", "location" = "Кабинет вардена", "item" = /obj/item/clothing/suit/armor/vest/warden/alt, "tc" = 5, "rep" = 90, "min_rep" = 150),
		list("title" = "Продвинутый тазер", "description" = "Добудьте продвинутый тазер офицера и передайте через дроппод.", "location" = "Пост безопасности", "item" = /obj/item/gun/energy/e_gun/advtaser, "tc" = 5, "rep" = 90, "min_rep" = 150),
		list("title" = "Телескопическая дубинка", "description" = "Добудьте телескопическую дубинку у офицера или вардена и передайте InteQ.", "location" = "Пост безопасности", "item" = /obj/item/melee/classic_baton/telescopic, "tc" = 4, "rep" = 75, "min_rep" = 150),

		// === Высокий риск (min_rep = 300) — командиры (HoS, капитан, Blueshield) ===
		list("title" = "Боевые перчатки HoS", "description" = "Добудьте боевые перчатки главы безопасности и передайте InteQ.", "location" = "Кабинет главы безопасности", "item" = /obj/item/clothing/gloves/combat, "tc" = 5, "rep" = 90, "min_rep" = 300),
		list("title" = "Бронежилет главы безопасности", "description" = "Изъмите фирменный тренчкот HoS и передайте через дроппод.", "location" = "Кабинет главы безопасности", "item" = /obj/item/clothing/suit/armor/hos/trenchcoat, "tc" = 8, "rep" = 130, "min_rep" = 300),
		list("title" = "Жилет HoS (стандарт)", "description" = "Изъмите базовый жилет главы безопасности и передайте InteQ.", "location" = "Кабинет главы безопасности", "item" = /obj/item/clothing/suit/armor/hos, "tc" = 7, "rep" = 120, "min_rep" = 300),
		list("title" = "Многофазный пистолет HoS", "description" = "Изымите служебный многофазный пистолет главы безопасности и передайте его InteQ.", "location" = "Кабинет главы безопасности", "item" = /obj/item/gun/energy/e_gun/hos, "tc" = 8, "rep" = 140, "min_rep" = 300),
		list("title" = "Бронежилет Blueshield", "description" = "Добудьте жилет личного охранника командования и передайте InteQ.", "location" = "Мостик", "item" = /obj/item/clothing/suit/armor/vest/blueshield, "tc" = 7, "rep" = 120, "min_rep" = 300),
		list("title" = "Ионная винтовка", "description" = "Добудьте ионную винтовку из оружейной и передайте InteQ.", "location" = "Оружейная", "item" = /obj/item/gun/energy/ionrifle, "tc" = 6, "rep" = 100, "min_rep" = 300),
		list("title" = "Ручной телепортатор", "description" = "Найдите ручной телепортатор и передайте его InteQ.", "location" = "Инженерный отдел", "item" = /obj/item/hand_tele, "tc" = 7, "rep" = 120, "min_rep" = 300),
		list("title" = "Лазерный пистолет капитана", "description" = "Изымите редкий лазерный пистолет капитана и передайте его InteQ.", "location" = "Капитанский мостик", "item" = /obj/item/gun/energy/laser/captain, "tc" = 8, "rep" = 140, "min_rep" = 300),
		list("title" = "Карапас капитана", "description" = "Раздобудьте броневой карапас капитана и передайте через дроппод.", "location" = "Капитанский мостик", "item" = /obj/item/clothing/suit/armor/vest/capcarapace, "tc" = 9, "rep" = 150, "min_rep" = 300),
		list("title" = "Plate carrier главы безопасности", "description" = "Добудьте усиленный plate carrier HoS и передайте InteQ.", "location" = "Кабинет главы безопасности", "item" = /obj/item/clothing/suit/armor/hos/platecarrier, "tc" = 9, "rep" = 150, "min_rep" = 300),

		// === Критический риск (min_rep = 600) — только лично с командиров ===
		list("title" = "Ядерный диск аутентификации", "description" = "Перехватите диск ядерной аутентификации и передайте через дроппод. Работайте незаметно.", "location" = "Капитанский мостик", "item" = /obj/item/disk/nuclear, "tc" = 12, "rep" = 200, "min_rep" = 600),
		list("title" = "Парадный мундир капитана", "description" = "Изъмите парадный мундир капитана с мостика и передайте InteQ.", "location" = "Капитанский мостик", "item" = /obj/item/clothing/suit/toggle/captains_parade, "tc" = 9, "rep" = 160, "min_rep" = 600),
		list("title" = "Шлем-берет HoS", "description" = "Добудьте фирменный берет главы безопасности и передайте InteQ.", "location" = "Кабинет главы безопасности", "item" = /obj/item/clothing/head/HoS/beret, "tc" = 8, "rep" = 150, "min_rep" = 600),
		list("title" = "Шляпа капитана", "description" = "Снимите шляпу капитана и передайте InteQ.", "location" = "Капитанский мостик", "item" = /obj/item/clothing/head/caphat, "tc" = 9, "rep" = 155, "min_rep" = 600),
		list("title" = "Элитный хардсьют инженера", "description" = "Изъмите элитный хардсьют главного инженера и передайте InteQ.", "location" = "Инженерный отдел", "item" = /obj/item/clothing/suit/space/hardsuit/engine/elite, "tc" = 10, "rep" = 170, "min_rep" = 600),
		list("title" = "Хардсьют капитана", "description" = "Добудьте космический хардсьют капитана и передайте InteQ.", "location" = "Капитанский мостик", "item" = /obj/item/clothing/suit/space/hardsuit/captain, "tc" = 11, "rep" = 180, "min_rep" = 600),
		list("title" = "Хардсьют HoS", "description" = "Добудьте боевой хардсьют главы безопасности и передайте InteQ.", "location" = "Кабинет главы безопасности", "item" = /obj/item/clothing/suit/space/hardsuit/security/hos, "tc" = 11, "rep" = 185, "min_rep" = 600),
		list("title" = "Хардсьют медика", "description" = "Добудьте медицинский хардсьют главврача и передайте InteQ.", "location" = "Медицинский отдел", "item" = /obj/item/clothing/suit/space/hardsuit/medical, "tc" = 9, "rep" = 155, "min_rep" = 600),
	)

/datum/traitor_reputation_system/New(datum/antagonist/inteq_renegade/owner_input)
	. = ..()
	prepare_traitor_reputation_round()
	if(owner_input)
		owner_ref = WEAKREF(owner_input)
		var/datum/mind/owner_mind = owner_input.owner
		if(owner_mind)
			owner_mind_ref = WEAKREF(owner_mind)
			RegisterSignal(owner_mind, COMSIG_MIND_TRANSFER, PROC_REF(on_owner_mind_transfer))
			set_owner_mob_watch(owner_mind.current)
		generate_contract_set()
		generate_action_contract_pool()
	schedule_passive_reputation()

/datum/traitor_reputation_system/Destroy()
	cleanup_granted_abilities(owner_mob_ref?.resolve())
	if(passive_reputation_timer)
		deltimer(passive_reputation_timer)
		passive_reputation_timer = null
	if(comms_restore_timer)
		deltimer(comms_restore_timer)
		comms_restore_timer = null
	if(comms_pending_timer)
		deltimer(comms_pending_timer)
		comms_pending_timer = null
	if(next_item_contract_timer)
		deltimer(next_item_contract_timer)
		next_item_contract_timer = null
	var/datum/mind/owner_mind = owner_mind_ref?.resolve()
	if(owner_mind)
		UnregisterSignal(owner_mind, COMSIG_MIND_TRANSFER)
	set_owner_mob_watch(null)
	owner_mob_ref = null
	restore_all_comms_immediately()
	clear_active_contracts()
	for(var/datum/traitor_reputation_contract/contract as anything in contract_pool.Copy())
		qdel(contract)
	contract_pool.Cut()
	owner_ref = null
	owner_mind_ref = null
	return ..()

/datum/traitor_reputation_system/proc/set_owner_mob_watch(mob/new_owner_mob)
	var/mob/old_owner_mob = owner_mob_ref?.resolve()
	if(old_owner_mob == new_owner_mob)
		return
	if(old_owner_mob)
		UnregisterSignal(old_owner_mob, COMSIG_MOVABLE_MOVED)
	owner_mob_ref = new_owner_mob ? WEAKREF(new_owner_mob) : null
	if(new_owner_mob)
		RegisterSignal(new_owner_mob, COMSIG_MOVABLE_MOVED, PROC_REF(on_owner_moved))

/datum/traitor_reputation_system/proc/on_owner_mind_transfer(datum/source, mob/new_character, mob/old_character)
	SIGNAL_HANDLER
	set_owner_mob_watch(new_character)
	var/datum/antagonist/inteq_renegade/owner = get_owner()
	cleanup_granted_abilities(old_character)
	if(owner)
		for(var/ability_type in granted_ability_types)
			owner.grant_ability_stub(ability_type)
	if(owner?.uplink)
		SStgui.update_uis(owner.uplink)

/datum/traitor_reputation_system/proc/on_owner_moved(datum/source, atom/old_loc, direction, forced)
	SIGNAL_HANDLER
	var/mob/owner_mob = source
	var/area/old_area = get_area(old_loc)
	var/area/new_area = get_area(owner_mob)
	if(old_area == new_area)
		return
	for(var/datum/traitor_reputation_contract/contract as anything in active_contracts)
		if(contract.contract_type != "item_retrieval" && contract.contract_type != "steal_item")
			continue
		var/area/dropoff_area = contract.dropoff_area_ref?.resolve()
		if(old_area != dropoff_area && new_area != dropoff_area)
			continue
		var/datum/antagonist/inteq_renegade/owner = get_owner()
		if(owner?.uplink)
			SStgui.update_uis(owner.uplink)
		return

/datum/traitor_reputation_system/proc/schedule_passive_reputation()
	if(passive_reputation_timer)
		deltimer(passive_reputation_timer)
	passive_reputation_timer = addtimer(CALLBACK(src, PROC_REF(passive_reputation_tick)), TRAITOR_REPUTATION_PASSIVE_INTERVAL, TIMER_STOPPABLE)

/datum/traitor_reputation_system/proc/passive_reputation_tick()
	passive_reputation_timer = null
	if(!owner_ref?.resolve())
		return
	add_reputation(TRAITOR_REPUTATION_PASSIVE_GAIN)
	schedule_passive_reputation()

/datum/traitor_reputation_system/proc/get_owner()
	var/datum/antagonist/inteq_renegade/owner = owner_ref?.resolve()
	return owner

/datum/traitor_reputation_system/proc/get_current_tier()
	var/list/current_tier
	for(var/list/tier as anything in reputation_tiers)
		if(reputation >= tier["threshold"])
			current_tier = tier
		else
			break
	return current_tier

/datum/traitor_reputation_system/proc/get_next_tier()
	for(var/list/tier as anything in reputation_tiers)
		if(reputation < tier["threshold"])
			return tier
	return null

/datum/traitor_reputation_system/proc/roll_contract_bonus_tc()
	var/list/current_tier = get_current_tier()
	var/bonus_chance = current_tier ? current_tier["bonus_tc_chance"] : 10
	if(!prob(bonus_chance))
		return 0
	return rand(1, 2)

/datum/traitor_reputation_system/proc/add_reputation(amount)
	if(amount < 0)
		CRASH("Reputation gain must be non-negative.")
	reputation += amount
	update_threat_level()
	var/datum/antagonist/inteq_renegade/owner = get_owner()
	if(owner?.uplink)
		SStgui.update_uis(owner.uplink)
	for(var/list/tier as anything in reputation_tiers)
		var/threshold = tier["threshold"]
		// Одноразовые награды и объявления выдаются только при первом достижении порога:
		// репутация может упасть и снова пересечь порог, повторной выдачи быть не должно.
		if(reputation < threshold || (threshold in claimed_tier_thresholds))
			continue
		claimed_tier_thresholds += threshold
		var/datum/antagonist/inteq_renegade/tier_owner = get_owner()
		if(tier_owner?.uplink)
			tier_owner.uplink.telecrystals += tier["bonus_tc"]
			earned_tc += tier["bonus_tc"]
			tier_owner.uplink.uplink_catalog_seed = rand(1, 999999)
			SStgui.update_uis(tier_owner.uplink)
		// Собираем данные агента для постепенного раскрытия
		var/mob/living/carbon/human/agent_mob = owner_mind_ref?.resolve()?.current
		var/agent_gender = "неустановленного"
		var/agent_dept = "неизвестного отдела"
		var/agent_species = "неизвестной расы"
		var/agent_job = "неустановленной должности"
		var/agent_name = "личность не установлена"
		if(ishuman(agent_mob))
			var/mob/living/carbon/human/H = agent_mob
			agent_gender = H.gender == MALE ? "мужского" : H.gender == FEMALE ? "женского" : "неопределённого"
			agent_species = H.dna?.species?.name || "неизвестной расы"
			if(H.mind?.assigned_role)
				var/datum/job/J = SSjob.GetJob(H.mind.assigned_role)
				agent_job = H.mind.assigned_role
				if(J)
					var/depts = J.departments
					if(depts & DEPARTMENT_BITFLAG_COMMAND)
						agent_dept = "командования"
					else if(depts & DEPARTMENT_BITFLAG_SECURITY)
						agent_dept = "службы безопасности"
					else if(depts & DEPARTMENT_BITFLAG_ENGINEERING)
						agent_dept = "инженерного отдела"
					else if(depts & DEPARTMENT_BITFLAG_MEDICAL)
						agent_dept = "медицинского отдела"
					else if(depts & DEPARTMENT_BITFLAG_SCIENCE)
						agent_dept = "научного отдела"
					else if(depts & DEPARTMENT_BITFLAG_SUPPLY)
						agent_dept = "отдела снабжения"
					else if(depts & DEPARTMENT_BITFLAG_SERVICE)
						agent_dept = "сервисного отдела"
			var/obj/item/card/id/card = agent_mob.wear_id?.GetID() || agent_mob.wear_neck?.GetID()
			agent_name = agent_mob.real_name || card?.registered_name || "личность не установлена"

		var/announce_text = ""
		switch(tier["threat_level"])
			if("caution")
				announce_text = "Уважаемый персонал! Центральному командованию стало известно о враждебной активности на борту станции. \
По предварительным данным, нарушитель является сотрудником [agent_dept] [agent_gender] пола. \
Отделу кадров и службе безопасности — повысить бдительность и проверить личный состав соответствующего отдела. \
Подлец будет найден — ожидайте дальнейших обновлений!"
			if("warning")
				announce_text = "Внимание, персонал! Угроза подтверждена и расследование продвигается. \
Вражеский агент предположительно является представителем расы «[agent_species]» из [agent_dept]. \
Пол: [agent_gender]. Служба безопасности — немедленно усилить патрулирование и проверить сотрудников по данным признакам. \
Дополнительные сведения будут переданы по мере поступления. Не расслабляться!"
			if("high_alert")
				announce_text = "ВНИМАНИЕ ВСЕМУ ПЕРСОНАЛУ! Режим повышенной угрозы. \
Вражеский агент идентифицирован как сотрудник должности «[agent_job]», раса «[agent_species]», [agent_gender] пол, из [agent_dept]. \
Служба безопасности — немедленно перейти в режим активного розыска и проверить всех лиц, соответствующих описанию. \
Гражданскому персоналу — сохранять спокойствие, немедленно сообщать о подозрительных действиях коллег!"
			if("critical")
				announce_text = "КРИТИЧЕСКАЯ УГРОЗА — ВСЕМ СЛУЖБАМ СТАНЦИИ! \
Личность вражеского агента установлена: [agent_name], должность «[agent_job]», раса «[agent_species]», [agent_gender] пол, [agent_dept]. \
Центральное командование требует немедленного задержания. Нейтрализация — приоритет номер один. \
Гражданскому персоналу — укрыться в безопасных зонах и не вступать в контакт с подозреваемым. Это не учения!"
		if(announce_text)
			minor_announce(announce_text, "Центральное командование", TRUE)
	if(reputation >= 1000 && !final_mission)
		roll_final_mission()
	check_ability_unlocks()
	return reputation

// Метки веток для сообщений игроку: ключи веток — программные идентификаторы.
/datum/traitor_reputation_system/proc/get_ability_branch_label(branch)
	switch(branch)
		if("stealth")
			return "Скрытность"
		if("deception")
			return "Афера"
		if("assault")
			return "Штурм"
	return branch

// Кандидаты одной ветки и порога: пара способностей, из которой выбирает игрок.
/datum/traitor_reputation_system/proc/get_ability_candidates(branch, threshold)
	var/list/candidates = list()
	var/datum/antagonist/inteq_renegade/owner = get_owner()
	if(!owner)
		return candidates
	for(var/datum/action/innate/inteq_renegade_ability/ability_type as anything in owner.ability_stub_types)
		if(initial(ability_type.ability_branch) == branch && initial(ability_type.ability_threshold) == threshold)
			candidates += ability_type
	return candidates

// На каждом пороге репутации открывается ОДИН выбор из трёх карточек: по одной случайной
// способности каждой ветки. Игрок выбирает ровно одну, остальные сгорают; ролл фиксируется
// в pending_ability_choices и не перебрасывается при повторном открытии досье.
// Выдача выбранной способности происходит в choose_granted_ability() и повторяется
// при переносе тела через granted_ability_types.
/datum/traitor_reputation_system/proc/check_ability_unlocks(silent = FALSE)
	var/datum/antagonist/inteq_renegade/owner = get_owner()
	if(!owner?.owner?.current)
		return
	for(var/threshold in list(150, 300, 600, 1000))
		if(reputation < threshold)
			continue
		var/unlock_key = "[threshold]"
		if(unlock_key in ability_unlocks_done || unlock_key in pending_ability_choices)
			continue
		// Страховка от пересоздания карточек, если ключ анлока потерян: уже выбранная способность порога видна в списке выданных.
		var/threshold_already_granted = FALSE
		for(var/list/granted_entry in granted_abilities_ui)
			if(granted_entry["threshold"] == threshold)
				threshold_already_granted = TRUE
				break
		if(threshold_already_granted)
			ability_unlocks_done += unlock_key
			continue
		var/list/rolled_candidates = list()
		for(var/branch in list("stealth", "deception", "assault"))
			var/list/branch_candidates = get_ability_candidates(branch, threshold)
			if(length(branch_candidates))
				rolled_candidates += pick(branch_candidates)
		if(!length(rolled_candidates))
			ability_unlocks_done += unlock_key
			continue
		pending_ability_choices[unlock_key] = list("threshold" = threshold, "candidates" = rolled_candidates)
		if(!silent)
			to_chat(owner.owner.current, span_notice("Доступен выбор способности (порог [threshold]): три случайные способности разных веток ждут в досье Renegade во вкладке «Способности» — выбрать можно только одну."))
			if(owner.uplink)
				SStgui.update_uis(owner.uplink)

// Выдаёт выбранную игроком способность из ролла порога. Все параметры от клиента перепроверяются по серверному списку rolled-кандидатов этого порога.
/datum/traitor_reputation_system/proc/choose_granted_ability(mob/user, threshold, ability_type_text)
	var/datum/antagonist/inteq_renegade/owner = get_owner()
	var/datum/mind/owner_mind = owner?.owner
	if(!owner || !user || !owner_mind || user.mind != owner_mind || owner_mind.current != user || !iscarbon(user))
		return FALSE
	if(istext(threshold))
		threshold = text2num(threshold)
	if(!isnum(threshold) || !istext(ability_type_text))
		to_chat(user, span_warning("Некорректный запрос выбора способности."))
		return FALSE
	threshold = round(threshold)
	var/unlock_key = "[threshold]"
	if(!(unlock_key in pending_ability_choices))
		to_chat(user, span_warning("Выбор для порога [threshold] больше недоступен."))
		return FALSE
	if(reputation < threshold)
		to_chat(user, span_warning("Репутация ниже порога [threshold]: выбор способности пока недоступен."))
		return FALSE
	var/list/pending_choice = pending_ability_choices[unlock_key]
	var/chosen_type = text2path(ability_type_text)
	if(!(chosen_type in pending_choice["candidates"]))
		to_chat(user, span_warning("Эта способность недоступна в текущем выборе."))
		return FALSE
	if(chosen_type in granted_ability_types)
		to_chat(user, span_warning("Способность уже выбрана."))
		return FALSE
	var/datum/action/innate/inteq_renegade_ability/granted = owner.grant_ability_stub(chosen_type)
	if(!granted)
		return FALSE
	granted_ability_types += chosen_type
	for(var/entry_index = length(granted_abilities_ui), entry_index >= 1, entry_index--)
		var/list/existing_entry = granted_abilities_ui[entry_index]
		if(existing_entry["threshold"] == threshold)
			granted_abilities_ui.Cut(entry_index, entry_index + 1)
	granted_abilities_ui += list(list("name" = granted.name, "branch" = granted.ability_branch, "threshold" = threshold, "type" = "[chosen_type]"))
	ability_choice_history[unlock_key] = pending_choice["candidates"]
	pending_ability_choices.Remove(unlock_key)
	ability_unlocks_done += unlock_key
	if(granted.ability_kind == "passive")
		to_chat(user, span_notice("Выбрана способность «[granted.name]» (ветка «[get_ability_branch_label(granted.ability_branch)]», порог [threshold]). Эффект уже действует и не требует кнопки действия."))
	else
		to_chat(user, span_notice("Выбрана способность «[granted.name]» (ветка «[get_ability_branch_label(granted.ability_branch)]», порог [threshold]). Способность добавлена в панель действий."))
	if(owner.uplink)
		SStgui.update_uis(owner.uplink)
	return TRUE

// Отмена сделанного выбора способности за штраф репутации: способность снимается,
// карточки порога возвращаются в досье с тем же роллом.
/datum/traitor_reputation_system/proc/cancel_granted_ability(mob/user, threshold)
	var/datum/antagonist/inteq_renegade/owner = get_owner()
	var/datum/mind/owner_mind = owner?.owner
	if(!owner || !user || !owner_mind || user.mind != owner_mind || owner_mind.current != user || !iscarbon(user))
		return FALSE
	if(istext(threshold))
		threshold = text2num(threshold)
	if(!isnum(threshold))
		return FALSE
	threshold = round(threshold)
	var/unlock_key = "[threshold]"
	var/list/granted_entry
	var/entry_index_to_remove = 0
	for(var/entry_index = 1, entry_index <= length(granted_abilities_ui), entry_index++)
		var/list/candidate_entry = granted_abilities_ui[entry_index]
		if(candidate_entry["threshold"] == threshold)
			granted_entry = candidate_entry
			entry_index_to_remove = entry_index
			break
	if(!granted_entry)
		return FALSE
	var/chosen_type = text2path(granted_entry["type"])
	if(iscarbon(user))
		var/mob/living/carbon/owner_carbon = user
		for(var/datum/action/innate/inteq_renegade_ability/granted_datum in granted_ability_datums.Copy())
			if(granted_datum.type == chosen_type)
				granted_datum.cleanup_effects(owner_carbon)
				granted_datum.Remove(owner_carbon)
				granted_ability_datums -= granted_datum
				qdel(granted_datum)
	granted_ability_types -= chosen_type
	granted_abilities_ui.Cut(entry_index_to_remove, entry_index_to_remove + 1)
	var/cancel_penalty = 50
	reputation = max(0, reputation - cancel_penalty)
	update_threat_level()
	if(unlock_key in ability_choice_history)
		pending_ability_choices[unlock_key] = list("threshold" = threshold, "candidates" = ability_choice_history[unlock_key])
		ability_unlocks_done -= unlock_key
	to_chat(user, span_warning("Выбор способности порога [threshold] отменён. Штраф: −[cancel_penalty] репутации."))
	if(owner.uplink)
		SStgui.update_uis(owner.uplink)
	return TRUE

// Базовое ИК-зрение тела до эффектов способностей: фиксируем один раз на тело,
// чтобы источники (тепловое зрение и оптический комплекс) не затирали снимки друг друга.
/datum/traitor_reputation_system/proc/capture_see_infrared_baseline(mob/living/carbon/owner_mob)
	if(baseline_ir_mob_ref?.resolve() != owner_mob)
		baseline_ir_mob_ref = WEAKREF(owner_mob)
		baseline_see_infrared = owner_mob.see_infrared

// Итоговое ИК-зрение = базовое или любой активный источник способностей.
/datum/traitor_reputation_system/proc/refresh_see_infrared(mob/living/carbon/owner_mob)
	if(baseline_ir_mob_ref?.resolve() != owner_mob)
		return
	var/ir_active = baseline_see_infrared
	for(var/datum/action/innate/inteq_renegade_ability/granted_datum in granted_ability_datums)
		if(istype(granted_datum, /datum/action/innate/inteq_renegade_ability/stealth/thermal_vision))
			var/datum/action/innate/inteq_renegade_ability/stealth/thermal_vision/thermal_datum = granted_datum
			if(thermal_datum.active_thermal)
				ir_active = TRUE
		else if(istype(granted_datum, /datum/action/innate/inteq_renegade_ability/stealth/optical_suite))
			var/datum/action/innate/inteq_renegade_ability/stealth/optical_suite/suite_datum = granted_datum
			if(suite_datum.active_suite)
				ir_active = TRUE
	owner_mob.see_infrared = ir_active

// Пересчёт зрения от очков не должен сбрасывать оптический комплекс: переприменяем его после базового пересчёта.
/mob/living/carbon/proc/update_sight(forced = TRUE)
	..()
	var/datum/antagonist/inteq_renegade/renegade = mind?.has_antag_datum(/datum/antagonist/inteq_renegade)
	var/datum/traitor_reputation_system/system = renegade?.reputation_system
	if(!system)
		return
	for(var/datum/action/innate/inteq_renegade_ability/granted_datum in system.granted_ability_datums)
		if(istype(granted_datum, /datum/action/innate/inteq_renegade_ability/stealth/optical_suite))
			var/datum/action/innate/inteq_renegade_ability/stealth/optical_suite/suite_datum = granted_datum
			if(suite_datum.active_suite)
				see_in_dark = 8
				sight |= SEE_TURFS
	system.refresh_see_infrared(src)

// Снимает выданные способности с тела и удаляет датумы действий: при переносе разума и при снятии роли.
/datum/traitor_reputation_system/proc/cleanup_granted_abilities(mob/living/carbon/mob_to_clean)
	for(var/datum/action/innate/inteq_renegade_ability/ability in granted_ability_datums.Copy())
		if(mob_to_clean)
			ability.cleanup_effects(mob_to_clean)
		ability.Remove(mob_to_clean)
		qdel(ability)
	granted_ability_datums.Cut()

/datum/traitor_reputation_system/proc/roll_final_mission()
	if(final_mission)
		return final_mission
	var/datum/antagonist/inteq_renegade/renegade = get_owner()
	if(!renegade?.owner)
		return FALSE
	var/list/mission_template = pick(final_mission_templates)
	final_mission_type = mission_template["type"]
	var/datum/objective/mission
	switch(final_mission_type)
		if("reinforcement")
			mission = new /datum/objective/inteq/final_mission_base/final_reinforcement
		if("crystal")
			mission = new /datum/objective/inteq/final_mission_base/final_crystal
		if("heads")
			var/datum/objective/inteq/final_mission_base/final_heads/heads_mission = new
			heads_mission.snapshot_command_heads()
			mission = heads_mission
		if("hijack")
			mission = new /datum/objective/hijack/inteq_final
		if("nuclear_finale")
			var/datum/objective/steal/inteq_final/disk_mission = new
			disk_mission.steal_target = /obj/item/disk/nuclear
			disk_mission.targetinfo = new /datum/objective_item/steal/nukedisc
			disk_mission.name = "Операция «Ядерный финал»: диск"
			disk_mission.objective_name = "Финальная операция"
			disk_mission.explanation_text = "Похитите диск ядерной аутентификации и держите его при себе."
			disk_mission.owner = renegade.owner
			renegade.objectives += disk_mission
			mission = new /datum/objective/nuclear/inteq_final
		else
			mission = new /datum/objective/custom
	mission.owner = renegade.owner
	mission.name = mission_template["title"]
	mission.objective_name = "Финальная операция"
	mission.explanation_text = mission_template["description"]
	renegade.objectives += mission
	final_mission = mission
	if(renegade.uplink)
		SStgui.update_uis(renegade.uplink)
	return final_mission

// Кристалл выдаётся на руки при активации миссии «Особый кристалл» в Dynamic Hard.
/datum/traitor_reputation_system/proc/grant_destabilizing_crystal(datum/antagonist/inteq_renegade/renegade)
	var/mob/living/carbon/owner_mob = renegade.owner?.current
	var/obj/item/destabilizing_crystal/crystal = new(get_turf(owner_mob))
	if(isliving(owner_mob) && owner_mob.put_in_hands(crystal))
		to_chat(owner_mob, span_notice("InteQ передан особый кристалл. Примените его к суперматерии вплотную."))
	else if(owner_mob)
		to_chat(owner_mob, span_notice("Особый кристалл InteQ оставлен у ваших ног. Примените его к суперматерии вплотную."))

/datum/traitor_reputation_system/proc/activate_final_mission(mob/user)
	var/datum/antagonist/inteq_renegade/renegade = get_owner()
	if(!isliving(user) || user.stat == DEAD || user != renegade?.owner?.current || reputation < 1000 || !final_mission)
		return FALSE
	if(GLOB.round_type != ROUNDTYPE_DYNAMIC_HARD)
		to_chat(user, span_warning("Командование InteQ не санкционировало испытание: текущий уровень угрозы станции недостаточен для его проведения."))
		return FALSE
	if(final_mission_activated)
		return TRUE
	final_mission_activated = TRUE
	message_admins("WARNING: Player [key_name_admin(user)] activated The Last Mission.")
	log_admin("Player [key_name(user)] activated The Last Mission.")
	to_chat(user, span_warning("ВНИМАНИЕ: вы активировали последнюю миссию InteQ — «[final_mission.name]»."))
	if(final_mission_type == "crystal")
		grant_destabilizing_crystal(renegade)
	return TRUE

/datum/traitor_reputation_system/proc/update_threat_level()
	var/list/current_tier = get_current_tier()
	threat_level = current_tier ? current_tier["threat_level"] : "neutral"
	return threat_level

/datum/traitor_reputation_system/proc/has_perk(perk_name)
	switch(perk_name)
		if("agent_chat", "comms_blackout", "crew_recruit")
			return reputation >= 300
		if("false_alert")
			return reputation >= 600
		if("evac_priority")
			return reputation >= 1000
	return FALSE

/datum/traitor_reputation_system/proc/get_agent_chat_member_ckey(mob/user)
	var/datum/antagonist/inteq_renegade/owner = get_owner()
	var/datum/mind/owner_mind = owner?.owner
	if(!user?.mind || user.mind != owner_mind || owner_mind?.current != user || !owner_mind.key || !user.ckey)
		return null
	var/datum/antagonist/inteq_renegade/current_antag = owner_mind.has_antag_datum(/datum/antagonist/inteq_renegade)
	if(current_antag != owner || current_antag.reputation_system != src)
		return null
	var/member_ckey = ckey(owner_mind.key)
	if(!length(member_ckey) || ckey(user.ckey) != member_ckey)
		return null
	return member_ckey

/datum/traitor_reputation_system/proc/is_agent_chat_member(mob/user)
	var/member_ckey = get_agent_chat_member_ckey(user)
	return member_ckey && (member_ckey in GLOB.traitor_reputation_agent_chat_members)

/datum/traitor_reputation_system/proc/open_agent_chat(mob/user)
	if(!has_perk("agent_chat"))
		return FALSE
	var/member_ckey = get_agent_chat_member_ckey(user)
	if(!member_ckey)
		return FALSE
	if(!(member_ckey in GLOB.traitor_reputation_agent_chat_members))
		GLOB.traitor_reputation_agent_chat_members += member_ckey
		update_agent_chat_uis()
	ui_interact(user)
	return TRUE

/datum/traitor_reputation_system/proc/send_agent_chat(mob/user, message)
	if(!has_perk("agent_chat") || !is_agent_chat_member(user))
		return FALSE
	var/member_ckey = get_agent_chat_member_ckey(user)
	if(!istext(message))
		return FALSE
	message = trim(sanitize(copytext_char(message, 1, 201)))
	if(!length(message))
		return FALSE
	var/chat_history_length = length(GLOB.traitor_reputation_agent_chat_messages)
	GLOB.traitor_reputation_agent_chat_messages += list(list(
		"sender_ckey" = member_ckey,
		"message" = message,
	))
	if(chat_history_length >= agent_chat_history_limit)
		GLOB.traitor_reputation_agent_chat_messages.Cut(1, chat_history_length - agent_chat_history_limit + 2)
	update_agent_chat_uis()
	return TRUE

// Действующие системы репутации участников агентского чата по реестру ключей.
// Роли Renegade нет в SSticker.mode.traitors, поэтому список собираем по реестру и проверяем роль.
/datum/traitor_reputation_system/proc/get_agent_chat_systems()
	var/list/systems = list()
	for(var/mob/player_mob in GLOB.player_list)
		var/datum/mind/candidate_mind = player_mob.mind
		if(!candidate_mind?.key)
			continue
		var/member_ckey = ckey(candidate_mind.key)
		if(!(member_ckey in GLOB.traitor_reputation_agent_chat_members))
			continue
		var/datum/antagonist/inteq_renegade/renegade = candidate_mind.has_antag_datum(/datum/antagonist/inteq_renegade)
		if(renegade?.reputation_system)
			systems[member_ckey] = renegade.reputation_system
	return systems

/datum/traitor_reputation_system/proc/update_agent_chat_uis()
	var/list/member_systems = get_agent_chat_systems()
	for(var/member_ckey in member_systems)
		var/datum/traitor_reputation_system/member_system = member_systems[member_ckey]
		member_system.ui_update()

/datum/traitor_reputation_system/ui_state(mob/user)
	return GLOB.always_state

/datum/traitor_reputation_system/ui_status(mob/user, datum/ui_state/state)
	if(!is_agent_chat_member(user))
		return UI_CLOSE
	return UI_INTERACTIVE

/datum/traitor_reputation_system/ui_interact(mob/user, datum/tgui/ui)
	if(!is_agent_chat_member(user))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AgentChat", "Агентская сеть")
		ui.open()

/datum/traitor_reputation_system/ui_data(mob/user)
	if(!is_agent_chat_member(user))
		return list()
	var/list/members = list()
	for(var/member_ckey in get_agent_chat_systems())
		members += member_ckey
	return list(
		"messages" = GLOB.traitor_reputation_agent_chat_messages.Copy(),
		"members" = members,
		"can_send" = has_perk("agent_chat"),
		"member_ckey" = get_agent_chat_member_ckey(user),
	)

/datum/traitor_reputation_system/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(!is_agent_chat_member(usr))
		return TRUE
	if(action == "send_message")
		send_agent_chat(usr, params["message"])
		return TRUE
	return FALSE

/datum/traitor_reputation_system/proc/activate_comms_blackout(mob/living/user)
	if(!user || !has_perk("comms_blackout"))
		return FALSE
	if(world.time < next_comms_perk)
		return FALSE
	var/turf/user_turf = get_turf(user)
	if(!user_turf || !is_station_level(user_turf.z))
		to_chat(user, span_warning("Отключить связь можно только на станции."))
		return FALSE
	var/list/disabled = list()
	for(var/machine_entry as anything in GLOB.telecomms_list)
		if(!istype(machine_entry, /obj/machinery/telecomms))
			continue
		var/obj/machinery/telecomms/machine = machine_entry
		if(QDELETED(machine) || !is_station_level(machine.z))
			continue
		if(machine.toggled && !(machine.machine_stat & (BROKEN|NOPOWER)))
			disabled += machine
	if(!length(disabled))
		return FALSE
	// Остатки предыдущего отключения уходят в отдельный ожидающий список:
	// новый таймер восстановления не должен их терять или трогать раньше срока.
	if(length(disabled_comms_machines))
		pending_comms_restore |= disabled_comms_machines
	disabled_comms_machines = disabled
	for(var/obj/machinery/telecomms/machine as anything in disabled_comms_machines)
		RegisterSignal(machine, COMSIG_TELECOMMS_MANUAL_TOGGLE, PROC_REF(on_comms_machine_manual_toggle))
		if(istype(machine, /obj/machinery/telecomms/message_server))
			RegisterSignal(machine, COMSIG_MESSAGE_SERVER_PROCESS_FAILURE, PROC_REF(on_comms_machine_failure))
	comms_restore_timer = addtimer(CALLBACK(src, PROC_REF(restore_comms)), 90 SECONDS, TIMER_STOPPABLE)
	next_comms_perk = world.time + TRAITOR_REPUTATION_COMMS_COOLDOWN
	for(var/obj/machinery/telecomms/machine as anything in disabled_comms_machines)
		if(QDELETED(machine))
			continue
		machine.toggled = FALSE
		machine.update_power()
	to_chat(user, span_notice("Защищённый канал отключит телекоммуникации на 90 секунд."))
	minor_announce("Кратковременное нарушение работы телекоммуникационной сети.", "Система связи")
	return TRUE

/datum/traitor_reputation_system/proc/on_comms_machine_manual_toggle(datum/source, mob/user, new_state)
	SIGNAL_HANDLER
	disabled_comms_machines -= source
	UnregisterSignal(source, list(
		COMSIG_TELECOMMS_MANUAL_TOGGLE,
		COMSIG_MESSAGE_SERVER_PROCESS_FAILURE,
	))

/datum/traitor_reputation_system/proc/on_comms_machine_failure(datum/source)
	SIGNAL_HANDLER
	disabled_comms_machines -= source
	UnregisterSignal(source, list(COMSIG_MESSAGE_SERVER_PROCESS_FAILURE, COMSIG_TELECOMMS_MANUAL_TOGGLE))

// Восстанавливает машины из списка, возвращает оставшиеся без питания. Сломанные выпадают.
/datum/traitor_reputation_system/proc/process_comms_restore_list(list/machines)
	var/list/still_disabled = list()
	for(var/machine_entry as anything in machines)
		if(!istype(machine_entry, /obj/machinery/telecomms))
			continue
		var/obj/machinery/telecomms/machine = machine_entry
		if(QDELETED(machine))
			continue
		if(machine.machine_stat & BROKEN)
			UnregisterSignal(machine, list(
				COMSIG_TELECOMMS_MANUAL_TOGGLE,
				COMSIG_MESSAGE_SERVER_PROCESS_FAILURE,
			))
			continue
		if(machine.machine_stat & NOPOWER)
			// Питания ещё нет: сохраняем намерение включить узел и повторяем позже.
			// update_power() сам не восстанавливает toggled при возврате питания.
			still_disabled += machine
			continue
		UnregisterSignal(machine, list(
			COMSIG_TELECOMMS_MANUAL_TOGGLE,
			COMSIG_MESSAGE_SERVER_PROCESS_FAILURE,
		))
		machine.toggled = TRUE
		machine.update_power()
	return still_disabled

/datum/traitor_reputation_system/proc/restore_comms()
	comms_restore_timer = null
	pending_comms_restore |= process_comms_restore_list(disabled_comms_machines)
	disabled_comms_machines = null
	pending_comms_restore = process_comms_restore_list(pending_comms_restore)
	if(length(pending_comms_restore))
		comms_pending_timer = addtimer(CALLBACK(src, PROC_REF(restore_pending_comms)), 10 SECONDS, TIMER_STOPPABLE)

/datum/traitor_reputation_system/proc/restore_pending_comms()
	comms_pending_timer = null
	pending_comms_restore = process_comms_restore_list(pending_comms_restore)
	if(length(pending_comms_restore))
		comms_pending_timer = addtimer(CALLBACK(src, PROC_REF(restore_pending_comms)), 10 SECONDS, TIMER_STOPPABLE)

// Немедленное восстановление при удалении системы: намерение включить возвращаем сразу,
// update_power() сам удержит узел выключенным до возврата питания.
/datum/traitor_reputation_system/proc/restore_all_comms_immediately()
	if(comms_pending_timer)
		deltimer(comms_pending_timer)
		comms_pending_timer = null
	for(var/list/machine_list in list(disabled_comms_machines, pending_comms_restore))
		for(var/machine_entry as anything in machine_list)
			if(!istype(machine_entry, /obj/machinery/telecomms))
				continue
			var/obj/machinery/telecomms/machine = machine_entry
			if(QDELETED(machine))
				continue
			UnregisterSignal(machine, list(
				COMSIG_TELECOMMS_MANUAL_TOGGLE,
				COMSIG_MESSAGE_SERVER_PROCESS_FAILURE,
			))
			if(!(machine.machine_stat & BROKEN))
				machine.toggled = TRUE
				machine.update_power()
	disabled_comms_machines = null
	pending_comms_restore = list()

/datum/traitor_reputation_system/proc/send_false_head_alert(mob/living/user)
	if(!has_perk("false_alert"))
		return FALSE
	if(world.time < next_alert_perk)
		return FALSE
	var/list/heads = list()
	for(var/datum/mind/head as anything in SSjob.get_living_heads())
		if(head?.current && head.current.stat != DEAD)
			heads += head
	if(!length(heads))
		return FALSE
	next_alert_perk = world.time + TRAITOR_REPUTATION_ALERT_COOLDOWN
	for(var/datum/mind/head as anything in heads)
		to_chat(head.current, span_warning("В документах отдела обнаружено несоответствие штатному составу. Проверьте кадровые записи."))
	to_chat(user, span_notice("Канал InteQ отправил руководителям ложное кадровое уведомление."))
	return TRUE

/datum/traitor_reputation_system/proc/recruit_crew(mob/living/user, target_ref)
	if(!has_perk("crew_recruit"))
		return FALSE
	var/datum/antagonist/inteq_renegade/owner = get_owner()
	var/datum/mind/owner_mind = owner?.owner
	var/recruiter_ckey = owner_mind?.key ? ckey(owner_mind.key) : null
	if(!recruiter_ckey || !user?.mind || user.mind != owner_mind || owner_mind?.current != user || !user.ckey || ckey(user.ckey) != recruiter_ckey)
		return FALSE
	if(recruiter_ckey in GLOB.traitor_reputation_recruitment_offer_ckeys)
		return FALSE
	if(!istext(target_ref))
		return FALSE
	var/mob/living/carbon/human/target = locate(target_ref)
	if(!ishuman(target) || QDELETED(target) || target.stat == DEAD || !target.client || !target.mind || target.mind.antag_datums.len)
		return FALSE
	var/list/protected_jobs = traitor_mode_antag_protected_jobs()
	if(traitor_reputation_candidate_is_protected(target.mind, protected_jobs))
		return FALSE
	GLOB.traitor_reputation_recruitment_offer_ckeys += recruiter_ckey
	INVOKE_ASYNC(src, PROC_REF(offer_recruitment), user, target)
	return TRUE

/datum/traitor_reputation_system/proc/offer_recruitment(mob/living/user, mob/living/carbon/human/target)
	if(QDELETED(target))
		return
	var/datum/mind/invitee_mind = target.mind
	var/invitee_ckey = target.ckey ? ckey(target.ckey) : null
	if(!invitee_mind || QDELETED(invitee_mind) || invitee_mind.current != target || !invitee_ckey || !target.client || target.stat == DEAD || invitee_mind.antag_datums.len)
		return
	var/list/protected_jobs = traitor_mode_antag_protected_jobs()
	if(traitor_reputation_candidate_is_protected(invitee_mind, protected_jobs))
		return
	to_chat(target, span_warning("Вам поступило предложение скрытого сотрудничества с InteQ."))
	if(tgui_alert(target, "Присоединиться к агентам InteQ?", "Канал InteQ", list("Принять", "Отказаться")) != "Принять")
		return
	if(QDELETED(src) || !get_owner() || QDELETED(target) || target.mind != invitee_mind || QDELETED(invitee_mind) || invitee_mind.current != target || !target.client || ckey(target.ckey) != invitee_ckey || ckey(invitee_mind.key) != invitee_ckey || target.stat == DEAD || invitee_mind.antag_datums.len || traitor_reputation_candidate_is_protected(invitee_mind, protected_jobs))
		return
	var/datum/antagonist/inteq_recruit/recruited_agent = new
	if(recruited_agent.is_banned(target))
		qdel(recruited_agent)
		to_chat(target, span_warning("Вы не можете принять роль InteQ из-за действующего запрета."))
		return
	recruited_agent = invitee_mind.add_antag_datum(recruited_agent)
	if(!recruited_agent)
		return
	recruited_agents++
	to_chat(user, span_notice("Контакт [target.real_name] принял предложение InteQ."))

/datum/objective/inteq/recruit_support
	completable = FALSE
	explanation_text = "Ролевая задача: помогайте своему нанимателю из InteQ выполнять его цели."

/datum/traitor_reputation_system/proc/activate_evac_priority(mob/living/user)
	if(!has_perk("evac_priority"))
		return FALSE
	if(world.time < next_evac_perk)
		return FALSE
	var/obj/docking_port/mobile/emergency/shuttle = SSshuttle.emergency
	if(!shuttle || shuttle.mode != SHUTTLE_CALL)
		to_chat(user, span_warning("Экстренное ускорение доступно только после вызова эвакуационного шаттла."))
		return FALSE
	next_evac_perk = world.time + TRAITOR_REPUTATION_EVAC_COOLDOWN
	shuttle.setTimer(min(shuttle.timeLeft(1), 2 MINUTES))
	minor_announce("В эвакуационной программе обнаружено вмешательство. Отправление ускорено.", "Система эвакуации")
	to_chat(user, span_notice("InteQ ускорил отправление эвакуационного шаттла."))
	return TRUE

/datum/traitor_reputation_system/proc/minimum_reputation_for_item(datum/uplink_item/item)
	if(!item || !(item.purchasable_from & UPLINK_NUKE_OPS))
		return 0
	var/item_cost = initial(item.cost)
	if(item_cost >= 25)
		return 1000
	if(item_cost >= 15)
		return 600
	if(item_cost >= 8)
		return 300
	if(item_cost >= 3)
		return 150
	return 0

/datum/traitor_reputation_system/proc/generate_contract_set()
	clear_active_contracts(TRUE, TRUE)
	var/list/template = pick_available_contract_template()
	if(template)
		generate_contract(template)

/datum/traitor_reputation_system/proc/generate_next_item_contract()
	next_item_contract_timer = null
	next_item_contract = 0
	if(QDELETED(src))
		return
	var/list/template = pick_available_contract_template()
	if(template)
		generate_contract(template)
	var/datum/antagonist/inteq_renegade/owner = get_owner()
	if(owner?.uplink)
		SStgui.update_uis(owner.uplink)

/datum/traitor_reputation_system/proc/get_current_tier_index()
	var/current_tier = 0
	if(reputation >= 1000)
		current_tier = 4
	else if(reputation >= 600)
		current_tier = 3
	else if(reputation >= 300)
		current_tier = 2
	else if(reputation >= 150)
		current_tier = 1
	else
		current_tier = 0
	return current_tier

// Возвращает максимальный допустимый min_rep для шаблонов данного тира.
// Тир 0 → 0, тир 1 → 150, тир 2 → 300, тир 3 и выше → 600.
/datum/traitor_reputation_system/proc/get_tier_threshold(tier_index)
	switch(tier_index)
		if(0)
			return 0
		if(1)
			return 150
		if(2)
			return 300
		else
			return 600

/datum/traitor_reputation_system/proc/pick_available_contract_template()
	var/current_tier = get_current_tier_index()

	if(current_tier != current_tier_index)
		current_tier_index = current_tier
		used_contracts_in_tier.Cut()

	var/tier_min_rep = get_tier_threshold(current_tier)

	// Собираем шаблоны строго текущего тира (min_rep совпадает с порогом тира).
	var/list/available_in_tier = list()
	for(var/list/template as anything in contract_templates)
		var/min_rep = template["min_rep"] || 0
		if(min_rep != tier_min_rep)
			continue
		var/template_id = "[template["title"]]-[template["item"]]"
		if(!(template_id in used_contracts_in_tier))
			available_in_tier += list(template)

	// Если все шаблоны тира использованы — сбрасываем историю и берём снова.
	if(!length(available_in_tier))
		used_contracts_in_tier.Cut()
		for(var/list/template as anything in contract_templates)
			var/min_rep = template["min_rep"] || 0
			if(min_rep != tier_min_rep)
				continue
			available_in_tier += list(template)

	// Крайний случай: в шаблонах нет ни одного для этого тира — берём тир 0.
	if(!length(available_in_tier))
		for(var/list/template as anything in contract_templates)
			if((template["min_rep"] || 0) == 0)
				available_in_tier += list(template)

	if(!length(available_in_tier))
		return contract_templates[1]

	var/list/selected_template = pick(available_in_tier)
	var/template_id = "[selected_template["title"]]-[selected_template["item"]]"
	used_contracts_in_tier += template_id

	return selected_template

/datum/traitor_reputation_system/proc/mark_contract_used(datum/traitor_reputation_contract/contract)
	if(!contract || contract.contract_type != "item_retrieval")
		return
	
	var/list/found_template = null
	for(var/list/template as anything in contract_templates)
		if(template["title"] == contract.title && template["item"] == contract.required_item)
			found_template = template
			break
	
	if(found_template)
		var/template_id = "[found_template["title"]]-[found_template["item"]]"
		if(!(template_id in used_contracts_in_tier))
			used_contracts_in_tier += template_id

/datum/traitor_reputation_system/proc/clear_active_contracts(preserve_pvp = FALSE, preserve_delivery_pods = FALSE)
	var/list/contracts_to_clear = list()
	for(var/datum/traitor_reputation_contract/contract as anything in active_contracts)
		if(preserve_pvp && contract.contract_type == "pvp_contract")
			continue
		if(preserve_delivery_pods && (contract.contract_type == "item_retrieval" || contract.contract_type == "steal_item") && contract.delivery_pod_ref?.resolve())
			continue
		contracts_to_clear += contract
	for(var/datum/traitor_reputation_contract/contract as anything in contracts_to_clear)
		active_contracts -= contract
		delete_delivery_pod(contract)
		var/datum/tracker = contract.tracker_ref?.resolve()
		if(tracker)
			qdel(tracker)
		contract.tracker_ref = null
		qdel(contract)

/datum/traitor_reputation_system/proc/delete_delivery_pod(datum/traitor_reputation_contract/contract)
	if(!contract)
		return
	var/obj/effect/pod_landingzone/landing_zone = contract.delivery_landing_zone_ref?.resolve()
	if(landing_zone)
		landing_zone.cancel_launch()
	var/obj/structure/closet/supplypod/extractionpod/inteq/pod = contract.delivery_pod_ref?.resolve()
	if(pod)
		qdel(pod)
	contract.delivery_landing_zone_ref = null
	contract.delivery_pod_ref = null
	contract.delivery_item_ref = null

/datum/traitor_reputation_system/proc/decline_delivery(mob/living/user, contract_id)
	if(!user || user.stat == DEAD || !istext(contract_id))
		return FALSE
	var/datum/antagonist/inteq_renegade/owner = get_owner()
	if(!owner || owner.owner?.current != user)
		return FALSE
	// Силовые заказы можно отменить: цель могла уйти, а слот занят до конца.
	for(var/datum/traitor_reputation_contract/action_contract as anything in active_contracts)
		if(action_contract.contract_id != contract_id || (action_contract.contract_type != "injure_zone" && action_contract.contract_type != "knock_out"))
			continue
		active_contracts -= action_contract
		var/datum/action_tracker = action_contract.tracker_ref?.resolve()
		if(action_tracker)
			qdel(action_tracker)
		action_contract.tracker_ref = null
		qdel(action_contract)
		next_action_contract = world.time + TRAITOR_REPUTATION_ACTION_CONTRACT_COOLDOWN
		to_chat(user, span_notice("Силовой контракт отменён."))
		if(owner.uplink)
			SStgui.update_uis(owner.uplink)
		return TRUE
	for(var/datum/traitor_reputation_contract/contract as anything in active_contracts)
		if(contract.contract_id != contract_id || (contract.contract_type != "item_retrieval" && contract.contract_type != "steal_item"))
			continue
		var/obj/structure/closet/supplypod/extractionpod/inteq/pod = contract.delivery_pod_ref?.resolve()
		if(contract.delivery_received && pod)
			to_chat(user, span_warning("Груз уже принят; отменить контракт нельзя."))
			return FALSE
		if(!pod)
			// Без действующей капсулы снимаем контракт, в том числе если предмет утрачен.
			active_contracts -= contract
			var/datum/tracker = contract.tracker_ref?.resolve()
			if(tracker)
				qdel(tracker)
			contract.tracker_ref = null
			qdel(contract)
			to_chat(user, span_notice("Контракт снят."))
			if(owner.uplink)
				SStgui.update_uis(owner.uplink)
			return TRUE
		if(pod.delivery_received)
			to_chat(user, span_warning("Груз уже принят; отменить возвратный рейс нельзя."))
			return FALSE
		active_contracts -= contract
		delete_delivery_pod(contract)
		var/datum/tracker = contract.tracker_ref?.resolve()
		if(tracker)
			qdel(tracker)
		contract.tracker_ref = null
		qdel(contract)
		to_chat(user, span_notice("Доставка отменена. Дроппод и контракт отозваны."))
		if(owner.uplink)
			SStgui.update_uis(owner.uplink)
		return TRUE
	return FALSE

/datum/traitor_reputation_system/proc/generate_action_contract_pool()
	for(var/datum/traitor_reputation_contract/old_contract as anything in contract_pool)
		qdel(old_contract)
	contract_pool.Cut()
	var/datum/antagonist/inteq_renegade/owning_antag = get_owner()
	var/list/targets = list()
	for(var/mob/living/carbon/human/target as anything in GLOB.human_list)
		if(QDELETED(target) || target.stat == DEAD || !target.mind || !target.client)
			continue
		if(target.mind == owning_antag?.owner)
			continue
		if(target.mind.antag_datums.len)
			continue
		if(!antag_opt_in_allows(target.mind, ANTAG_OPT_IN_TEMPORARY))
			continue
		targets += target
	if(!length(targets))
		return
	var/list/generated_contracts = list()
	var/list/body_zones = list(
		list("zone" = BODY_ZONE_HEAD, "name" = "головы"),
		list("zone" = BODY_ZONE_CHEST, "name" = "груди"),
		list("zone" = BODY_ZONE_PRECISE_GROIN, "name" = "паха"),
		list("zone" = BODY_ZONE_L_ARM, "name" = "левой руки"),
		list("zone" = BODY_ZONE_R_ARM, "name" = "правой руки"),
		list("zone" = BODY_ZONE_L_LEG, "name" = "левой ноги"),
		list("zone" = BODY_ZONE_R_LEG, "name" = "правой ноги"),
	)
	var/list/damage_profiles = list(
		list("type" = BRUTE, "label" = "Удар", "name" = "ударного урона"),
		list("type" = BURN, "label" = "Ожог", "name" = "ожогового урона"),
		list("type" = STAMINA, "label" = "Выносливость", "name" = "урона выносливости"),
	)
	var/list/damage_thresholds = list(5, 10, 15)
	var/contract_index = 0
	for(var/mob/living/carbon/human/target as anything in shuffle(targets))
		var/datum/job/target_job = SSjob.GetJob(target.mind.assigned_role)
		var/target_role = target_job?.title || target.mind.assigned_role || "экипаж"
		var/target_species = target.dna?.custom_species || target.dna?.species?.name || "не установлена"
		for(var/obj/item/item in target.GetAllContents())
			if(QDELETED(item))
				continue
			contract_index++
			var/datum/traitor_reputation_contract/theft_contract = new
			theft_contract.contract_id = REF(src) + "-pool-[world.time]-[contract_index]-[rand(1, 999999)]"
			theft_contract.contract_type = "steal_item"
			theft_contract.target_ref = WEAKREF(target)
			theft_contract.target_name = target.real_name
			theft_contract.target_species = target_species
			theft_contract.target_role = target_role
			theft_contract.required_item_ref = WEAKREF(item)
			theft_contract.required_item_name = item.name
			theft_contract.required_item_owner_name = target.real_name
			theft_contract.required_owner_ref = WEAKREF(target)
			theft_contract.title = "Изъятие: [item.name]"
			theft_contract.description = "Незаметно заберите [item.name] у [target.real_name] и доставьте её дропподом."
			theft_contract.reward_tc = 3
			theft_contract.reputation_reward = scale_contract_reputation_reward(55)
			var/area/theft_area = get_area(target)
			theft_contract.location = theft_area ? theft_area.name : "Местоположение цели неизвестно"
			if(assign_dropoff_location(theft_contract))
				generated_contracts += theft_contract
			else
				qdel(theft_contract)

		for(var/list/body_zone as anything in body_zones)
			for(var/list/damage_profile as anything in damage_profiles)
				for(var/damage_threshold in damage_thresholds)
					contract_index++
					var/datum/traitor_reputation_contract/damage_contract = new
					damage_contract.contract_id = REF(src) + "-pool-[world.time]-[contract_index]-[rand(1, 999999)]"
					damage_contract.contract_type = "injure_zone"
					damage_contract.target_ref = WEAKREF(target)
					damage_contract.target_name = target.real_name
					damage_contract.target_species = target_species
					damage_contract.target_role = target_role
					damage_contract.required_zone = body_zone["zone"]
					damage_contract.required_damage_type = damage_profile["type"]
					damage_contract.required_damage = damage_threshold
					damage_contract.title = "[damage_profile["label"]]: [body_zone["name"]] — [damage_threshold]"
					damage_contract.description = "Нанесите [damage_threshold] единиц [damage_profile["name"]] в область [body_zone["name"]] персонажа [target.real_name]. Урон суммируется только от агента."
					damage_contract.reward_tc = 3 + round(damage_threshold / 10)
					damage_contract.reputation_reward = scale_contract_reputation_reward(45 + (damage_threshold * 3))
					damage_contract.location = "Станция"
					generated_contracts += damage_contract

		contract_index++
		var/datum/traitor_reputation_contract/knockout_contract = new
		knockout_contract.contract_id = REF(src) + "-pool-[world.time]-[contract_index]-[rand(1, 999999)]"
		knockout_contract.contract_type = "knock_out"
		knockout_contract.target_ref = WEAKREF(target)
		knockout_contract.target_name = target.real_name
		knockout_contract.target_species = target_species
		knockout_contract.target_role = target_role
		knockout_contract.title = "Вывести из строя: [target.real_name]"
		knockout_contract.description = "Оглушите [target.real_name] в прямом столкновении, не убивая цель."
		knockout_contract.reward_tc = 5
		knockout_contract.reputation_reward = scale_contract_reputation_reward(85)
		knockout_contract.location = "Станция"
		generated_contracts += knockout_contract

	shuffle_inplace(generated_contracts)
	var/selected_contracts = 0
	for(var/datum/traitor_reputation_contract/contract as anything in generated_contracts)
		if(selected_contracts < 50)
			contract_pool += contract
			selected_contracts++
		else
			qdel(contract)

/datum/traitor_reputation_system/proc/activate_contract(contract_id)
	var/active_action_contracts = 0
	for(var/datum/traitor_reputation_contract/active_contract as anything in active_contracts)
		if(active_contract.contract_type != "item_retrieval" && active_contract.contract_type != "pvp_contract")
			active_action_contracts++
	if(active_action_contracts >= 1)
		return FALSE
	if(world.time < next_action_contract)
		return FALSE
	var/datum/traitor_reputation_contract/contract
	for(var/datum/traitor_reputation_contract/candidate as anything in contract_pool)
		if(candidate.contract_id == contract_id)
			contract = candidate
			break
	if(!contract)
		return FALSE
	var/mob/living/carbon/human/target = contract.target_ref?.resolve()
	var/required_opt_in_level = contract.contract_type == "pvp_contract" ? ANTAG_OPT_IN_KILL : ANTAG_OPT_IN_TEMPORARY
	if(!target || target.stat == DEAD || !antag_opt_in_allows(target.mind, required_opt_in_level))
		return FALSE
	if(contract.contract_type == "steal_item")
		var/obj/item/required_item = contract.required_item_ref?.resolve()
		var/mob/living/carbon/human/required_owner = contract.required_owner_ref?.resolve()
		if(!required_item || !required_owner || !(required_item in required_owner.GetAllContents()))
			return FALSE
	contract_pool -= contract
	active_contracts += contract
	var/datum/traitor_reputation_action_tracker/tracker = new(contract, src)
	contract.tracker_ref = WEAKREF(tracker)
	if(uplink_owner())
		SStgui.update_uis(uplink_owner())
	return TRUE

/datum/traitor_reputation_system/proc/uplink_owner()
	var/datum/antagonist/inteq_renegade/owner = get_owner()
	return owner?.uplink

/datum/traitor_reputation_system/proc/assign_dropoff_location(datum/traitor_reputation_contract/contract)
	if(!contract)
		return FALSE
	var/area/dropoff_area = get_random_dropoff_location()
	if(!dropoff_area)
		return FALSE
	contract.dropoff_area_ref = WEAKREF(dropoff_area)
	contract.dropoff_location = dropoff_area.name
	return TRUE

/datum/traitor_reputation_system/proc/get_contract_source_location(datum/traitor_reputation_contract/contract)
	if(contract?.contract_type == "steal_item")
		var/mob/living/carbon/human/target = contract.target_ref?.resolve()
		if(target)
			var/area/target_area = get_area(target)
			if(target_area)
				return "[target.real_name] · [target_area.name]"
		return "Местоположение цели неизвестно"
	return contract?.location || "Местоположение неизвестно"

/datum/traitor_reputation_system/proc/is_valid_delivery_item(obj/item/item, datum/traitor_reputation_contract/contract)
	if(!item || !contract)
		return FALSE
	if(contract.contract_type == "steal_item")
		var/obj/item/required_item = contract.required_item_ref?.resolve()
		if(item != required_item)
			return FALSE
	else if(!contract.required_item || !istype(item, contract.required_item))
		return FALSE
	if(contract.required_item == /obj/item/restraints/handcuffs && istype(item, /obj/item/restraints/handcuffs/cable))
		return FALSE
	if(contract.required_item == /obj/item/storage/box/flashbangs)
		for(var/obj/item/grenade/flashbang/flashbang in item.contents)
			return TRUE
		return FALSE
	return TRUE

/datum/traitor_reputation_system/proc/find_delivery_item(mob/living/user, datum/traitor_reputation_contract/contract)
	if(!user || !contract)
		return null
	if(contract.contract_type == "steal_item")
		if(!contract.theft_completed)
			return null
		var/obj/item/required_item = contract.required_item_ref?.resolve()
		return required_item && (required_item in user.GetAllContents()) && is_valid_delivery_item(required_item, contract) ? required_item : null
	for(var/obj/item/item as anything in user.GetAllContents())
		if(is_valid_delivery_item(item, contract))
			return item
	return null

/datum/traitor_reputation_system/proc/can_call_delivery_pod(mob/living/user, datum/traitor_reputation_contract/contract)
	if(!user || user.stat == DEAD || !contract || !(contract in active_contracts))
		return FALSE
	if(contract.contract_type != "item_retrieval" && contract.contract_type != "steal_item")
		return FALSE
	var/area/dropoff_area = contract.dropoff_area_ref?.resolve()
	if(!dropoff_area || get_area(user) != dropoff_area || contract.delivery_pod_ref?.resolve())
		return FALSE
	return !!find_delivery_item(user, contract)

/datum/traitor_reputation_system/proc/call_delivery_pod(mob/living/user, contract_id)
	if(!user || user.stat == DEAD)
		return FALSE
	var/datum/antagonist/inteq_renegade/owner = get_owner()
	if(!owner || owner.owner?.current != user)
		return FALSE
	var/datum/traitor_reputation_contract/contract
	for(var/datum/traitor_reputation_contract/active_contract as anything in active_contracts)
		if(active_contract.contract_id == contract_id)
			contract = active_contract
			break
	if(!contract || (contract.contract_type != "item_retrieval" && contract.contract_type != "steal_item"))
		return FALSE
	var/area/dropoff_area = contract.dropoff_area_ref?.resolve()
	if(!dropoff_area || get_area(user) != dropoff_area)
		to_chat(user, span_warning("Доставьте предмет в зону передачи InteQ: [contract.dropoff_location]."))
		return FALSE
	if(contract.delivery_pod_ref?.resolve())
		to_chat(user, span_warning("Дроппод для этого контракта уже вызван."))
		return FALSE
	var/obj/item/delivery_item = find_delivery_item(user, contract)
	if(!delivery_item)
		to_chat(user, span_warning("У вас нет требуемого предмета для передачи."))
		return FALSE
	contract.delivery_item_ref = WEAKREF(delivery_item)
	var/turf/delivery_origin_turf = get_turf(user)
	var/obj/structure/closet/supplypod/extractionpod/inteq/pod = new
	pod.system_ref = WEAKREF(src)
	pod.contract_ref = WEAKREF(contract)
	pod.delivery_item_ref = WEAKREF(delivery_item)
	pod.delivery_origin_turf_ref = delivery_origin_turf ? WEAKREF(delivery_origin_turf) : null
	pod.owner_ckey = user.ckey
	contract.delivery_pod_ref = WEAKREF(pod)
	var/obj/effect/pod_landingzone/landing_zone = new(get_turf(user), pod)
	contract.delivery_landing_zone_ref = WEAKREF(landing_zone)
	to_chat(user, span_notice("Дроппод вызван. Поместите [delivery_item.name] внутрь после приземления."))
	if(owner.uplink)
		SStgui.update_uis(owner.uplink)
	return TRUE

/datum/traitor_reputation_system/proc/generate_contract(list/template)
	var/datum/traitor_reputation_contract/contract = new
	contract.Initialize(
		REF(src) + "-[world.time]-[rand(1, 999999)]",
		template["title"],
		template["description"],
		template["item"],
		template["tc"],
		scale_contract_reputation_reward(template["rep"]),
	)
	contract.location = template["location"] || "Станция"
	assign_dropoff_location(contract)
	active_contracts += contract
	return contract

/datum/traitor_reputation_system/proc/scale_contract_reputation_reward(amount)
	return max(round(amount / TRAITOR_REPUTATION_CONTRACT_REWARD_DIVISOR), 1)

/datum/traitor_reputation_system/proc/reroll_contract()
	if(world.time < next_reroll)
		return FALSE
	for(var/datum/traitor_reputation_contract/active_contract as anything in active_contracts)
		if(active_contract.contract_type != "item_retrieval" && active_contract.contract_type != "pvp_contract")
			return FALSE
	if(next_item_contract_timer)
		deltimer(next_item_contract_timer)
		next_item_contract_timer = null
	next_item_contract = 0
	next_reroll = world.time + TRAITOR_REPUTATION_CONTRACT_REROLL_COOLDOWN
	generate_contract_set()
	generate_action_contract_pool()
	return TRUE

/datum/traitor_reputation_system/proc/can_spawn_repeated_event(event_type)
	prepare_traitor_reputation_round()
	if(!(event_type in GLOB.traitor_reputation_event_occurrences))
		GLOB.traitor_reputation_event_occurrences[event_type] = 0
	return GLOB.traitor_reputation_event_occurrences[event_type] < TRAITOR_REPUTATION_EVENT_MAX_OCCURRENCES

/datum/traitor_reputation_system/proc/register_repeated_event(event_type)
	prepare_traitor_reputation_round()
	if(!(event_type in GLOB.traitor_reputation_event_occurrences))
		GLOB.traitor_reputation_event_occurrences[event_type] = 0
	GLOB.traitor_reputation_event_occurrences[event_type]++

/datum/traitor_reputation_system/proc/pvp_events_enabled()
	if(GLOB.round_type == ROUNDTYPE_DYNAMIC_MEDIUM)
		return TRUE
	if(GLOB.round_type == ROUNDTYPE_DYNAMIC_HARD)
		return TRUE
	if(GLOB.round_type == ROUNDTYPE_DYNAMIC_TEAMBASED)
		return TRUE
	return FALSE

/datum/traitor_reputation_system/proc/spawn_pvp_contract()
	var/datum/antagonist/inteq_renegade/owner = get_owner()
	var/datum/mind/owner_mind = owner?.owner
	var/mob/living/owner_mob = owner_mind?.current
	if(!owner_mob)
		return FALSE
	if(!pvp_events_enabled())
		to_chat(owner_mob, span_warning("PVP-досье недоступно в текущем режиме."))
		return FALSE
	var/datum/objective/inteq/pvp_contract/pvp_objective = locate(/datum/objective/inteq/pvp_contract) in owner.objectives
	var/is_replacement_dossier = pvp_objective?.dossier_reissue_allowed
	if(!is_replacement_dossier && !traitor_reputation_has_pvp_dossier_slot(pvp_objective))
		to_chat(owner_mob, span_warning("Лимит PVP-досье на эту смену исчерпан или зарезервирован для другой цели."))
		return FALSE
	for(var/datum/traitor_reputation_contract/active_contract as anything in active_contracts)
		if(active_contract.contract_type == "pvp_contract")
			to_chat(owner_mob, span_warning("Активное PVP-досье уже получено."))
			return FALSE
	var/list/targets = list()
	for(var/mob/living/carbon/human/target as anything in GLOB.human_list)
		if(QDELETED(target) || target.stat == DEAD || !target.mind || !target.client)
			continue
		if(target.mind == owner.owner)
			continue
		if(target.mind.antag_datums.len)
			continue
		if(!antag_opt_in_allows(target.mind, ANTAG_OPT_IN_KILL))
			continue
		targets += target
	if(!length(targets))
		to_chat(owner_mob, span_warning("Для PVP-досье сейчас нет подходящей цели."))
		return FALSE
	var/mob/living/carbon/human/target = pick(targets)
	if(!antag_opt_in_allows(target.mind, ANTAG_OPT_IN_KILL))
		return FALSE
	var/target_species_name = target.dna?.custom_species || target.dna?.species?.name || "не установлена"
	var/datum/job/target_job = SSjob.GetJob(target.mind.assigned_role)
	var/target_role_name = target_job?.title || target.mind.assigned_role || "экипаж"
	var/datum/traitor_reputation_contract/contract = new
	contract.contract_id = REF(src) + "-pvp-[world.time]-[rand(1, 999999)]"
	contract.contract_type = "pvp_contract"
	contract.title = "Ликвидация цели"
	contract.description = "Ликвидируйте [target.real_name]. Кража предмета оформляется отдельным контрактом."
	contract.target_ref = WEAKREF(target)
	contract.target_name = target.real_name
	contract.target_species = target_species_name
	contract.target_role = target_role_name
	var/area/pvp_area = get_area(target)
	contract.location = pvp_area ? pvp_area.name : "Станция"
	contract.reward_tc = 6
	contract.reputation_reward = scale_contract_reputation_reward(120)
	active_contracts += contract
	if(!is_replacement_dossier)
		register_repeated_event("pvp_contract")
	if(pvp_objective)
		pvp_objective.dossier_reissue_allowed = FALSE
		pvp_objective.release_dossier_reservation()
	var/datum/traitor_reputation_kill_tracker/tracker = new(target, src, contract)
	contract.tracker_ref = WEAKREF(tracker)
	to_chat(owner_mob, span_notice("Цель PVP-досье получена: [contract.target_name], [contract.target_role]."))
	owner_mob.playsound_local(owner_mob, 'sound/machines/uplinkpurchase.ogg', 50, FALSE)
	SStgui.update_uis(owner.uplink)
	return TRUE

/datum/traitor_reputation_system/proc/complete_item_delivery(mob/user, datum/traitor_reputation_contract/contract, obj/item/delivered_item)
	if(!contract || !(contract in active_contracts) || !delivered_item)
		return FALSE
	if(contract.delivery_item_ref?.resolve() != delivered_item)
		return FALSE
	if(contract.contract_type == "steal_item" && !contract.theft_completed)
		return FALSE
	if(contract.contract_type != "item_retrieval" && contract.contract_type != "steal_item")
		return FALSE
	if(!is_valid_delivery_item(delivered_item, contract))
		return FALSE
	contract.completed = TRUE
	completed_item_contracts++
	if(contract.contract_type == "steal_item")
		completed_theft_contracts++
	var/quality_grade = contract.contract_type == "item_retrieval" ? get_contract_quality(delivered_item) : "Надёжно"
	var/quality_multiplier = 1
	var/quality_bonus_tc = 0
	switch(quality_grade)
		if("Безупречно")
			quality_multiplier = 1.25
			quality_bonus_tc = 1
		if("Обычно")
			quality_multiplier = 0.75
	contract.quality_grade = quality_grade
	var/reputation_reward = round(contract.reputation_reward * quality_multiplier)
	add_reputation(reputation_reward)
	var/datum/antagonist/inteq_renegade/owner = get_owner()
	var/base_tc_awarded = owner?.uplink && prob(TRAITOR_REPUTATION_BASE_TC_CHANCE)
	var/bonus_tc = base_tc_awarded ? roll_contract_bonus_tc() : 0
	var/tc_reward = base_tc_awarded ? contract.reward_tc + quality_bonus_tc + bonus_tc : 0
	completed_goals += 1
	quality_contracts += 1
	var/quality_value = quality_grade == "Безупречно" ? 100 : quality_grade == "Надёжно" ? 75 : 50
	quality_score += quality_value
	var/turf/evidence_turf
	if(user)
		evidence_turf = get_turf(user)
	if(!evidence_turf)
		evidence_turf = get_turf(delivered_item)
	// Улика появляется с задержкой — агент успевает покинуть место передачи.
	var/mob/living/agent
	if(isliving(user))
		agent = user
	var/datum/weakref/system_weakref = WEAKREF(src)
	var/datum/weakref/agent_weakref = agent ? WEAKREF(agent) : null

	var/saved_title = contract.title
	addtimer(CALLBACK(GLOBAL_PROC, /proc/spawn_inteq_evidence_delayed, system_weakref, agent_weakref, evidence_turf?.x, evidence_turf?.y, evidence_turf?.z, saved_title), 1 MINUTES)
	if(owner?.uplink)
		owner.uplink.telecrystals += tc_reward
		earned_tc += tc_reward
	active_contracts -= contract
	if(contract.contract_type == "item_retrieval")
		if(next_item_contract_timer)
			deltimer(next_item_contract_timer)
		next_item_contract = world.time + TRAITOR_REPUTATION_CONTRACT_REROLL_COOLDOWN
		next_item_contract_timer = addtimer(CALLBACK(src, PROC_REF(generate_next_item_contract)), TRAITOR_REPUTATION_CONTRACT_REROLL_COOLDOWN, TIMER_STOPPABLE)
	else
		next_action_contract = world.time + TRAITOR_REPUTATION_ACTION_CONTRACT_COOLDOWN
	var/completed_title = contract.title
	if(user)
		var/bonus_reward_message = bonus_tc ? " (бонус: +[bonus_tc] CR)" : ""
		var/base_tc_message = owner?.uplink && !base_tc_awarded ? " Базовая выплата не выпала (шанс [TRAITOR_REPUTATION_BASE_TC_CHANCE]%)." : ""
		to_chat(user, span_notice("Дроппод доставил предмет. Контракт «[completed_title]» выполнен с оценкой «[quality_grade]». Начислено [reputation_reward] репутации и [tc_reward] CR[bonus_reward_message].[base_tc_message]"))
	qdel(contract)
	if(owner?.uplink)
		SStgui.update_uis(owner.uplink)
	return TRUE

/datum/traitor_reputation_system/proc/get_contract_quality(obj/item/item)
	if(!item)
		return "Обычно"
	if(istype(item, /obj/item/stack))
		var/obj/item/stack/stack = item
		if(stack.amount >= 20)
			return "Безупречно"
		if(stack.amount >= 10)
			return "Надёжно"
		return "Обычно"
	if(item.max_integrity > 0 && item.obj_integrity >= item.max_integrity)
		return "Безупречно"
	if(item.max_integrity > 0 && item.obj_integrity >= item.max_integrity * 0.75)
		return "Надёжно"
	return "Обычно"

/datum/traitor_reputation_system/proc/record_purchase(amount)
	if(amount > 0)
		spent_tc += amount

/datum/traitor_reputation_system/proc/build_tgui_payload(available_tc = 0, mob/user)
	var/list/contracts = list()
	var/list/contract_pool = list()
	for(var/datum/traitor_reputation_contract/contract as anything in active_contracts)
		var/obj/structure/closet/supplypod/extractionpod/inteq/delivery_pod = contract.delivery_pod_ref?.resolve()
		var/pod_inbound = !!delivery_pod
		var/dropoff_dir = ""
		if(user && (contract.contract_type == "item_retrieval" || contract.contract_type == "steal_item"))
			var/area/dropoff_area = contract.dropoff_area_ref?.resolve()
			if(dropoff_area)
				var/turf/user_turf = get_turf(user)
				// Ищем ближайший тайл зоны к игроку, а не первый попавшийся.
				var/turf/closest_turf = null
				var/closest_dist = INFINITY
				for(var/turf/open/floor/floor_turf in dropoff_area.contents)
					if(!is_station_level(floor_turf.z))
						continue
					var/d = get_dist(user_turf, floor_turf)
					if(d < closest_dist)
						closest_dist = d
						closest_turf = floor_turf
				if(user_turf && closest_turf)
					var/raw_dir = get_dir(user_turf, closest_turf)
					dropoff_dir = dir2text(raw_dir) || ""
		contracts += list(list(
			"contract_id" = contract.contract_id,
			"title" = contract.title,
			"description" = contract.description,
			"location" = get_contract_source_location(contract),
			"dropoff_location" = contract.dropoff_location,
			"dropoff_direction" = dropoff_dir,
			"reward_tc" = contract.reward_tc,
			"reward_tc_chance" = TRAITOR_REPUTATION_BASE_TC_CHANCE,
			"reputation_reward" = contract.reputation_reward,
			"contract_type" = contract.contract_type,
			"target_name" = contract.target_name,
			"target_species" = contract.target_species,
			"target_role" = contract.target_role,
			"required_item_name" = contract.required_item_name,
			"required_item_owner_name" = contract.required_item_owner_name,
			"theft_completed" = contract.theft_completed,
			"quality_grade" = contract.quality_grade,
			"can_call_drop_pod" = can_call_delivery_pod(user, contract),
			"delivery_pending" = pod_inbound,
			"delivery_received" = contract.delivery_received || !!delivery_pod?.delivery_received,
		))
	for(var/datum/traitor_reputation_contract/contract as anything in src.contract_pool)
		contract_pool += list(list(
			"contract_id" = contract.contract_id,
			"title" = contract.title,
			"description" = contract.description,
			"contract_type" = contract.contract_type,
			"target_name" = contract.target_name,
			"target_role" = contract.target_role,
			"location" = get_contract_source_location(contract),
			"dropoff_location" = contract.dropoff_location,
			"required_item_name" = contract.required_item_name,
			"reward_tc" = contract.reward_tc,
			"reward_tc_chance" = TRAITOR_REPUTATION_BASE_TC_CHANCE,
			"reputation_reward" = contract.reputation_reward,
		))
	var/list/current_tier = get_current_tier()
	var/list/next_tier = get_next_tier()
	var/list/recruit_candidates = list()
	if(has_perk("crew_recruit"))
		var/list/nearby_candidates = list()
		if(user?.client)
			for(var/mob/living/carbon/human/nearby_candidate in view(user.client.view, user))
				nearby_candidates[nearby_candidate] = TRUE
		var/list/protected_jobs = traitor_mode_antag_protected_jobs()
		for(var/mob/living/carbon/human/candidate as anything in GLOB.human_list)
			if(QDELETED(candidate) || candidate.stat == DEAD || !candidate.mind || !candidate.client)
				continue
			if(candidate.mind.antag_datums.len || traitor_reputation_candidate_is_protected(candidate.mind, protected_jobs))
				continue
			var/datum/job/candidate_job = SSjob.GetJob(candidate.mind.assigned_role)
			recruit_candidates += list(list(
				"ref" = REF(candidate),
				"name" = candidate.real_name,
				"role" = candidate_job?.title || candidate.mind.assigned_role || "экипаж",
				"nearby" = !!nearby_candidates[candidate],
			))
	var/threat_label = "Нет подтверждённых признаков"
	if(current_tier)
		threat_label = current_tier["label"]
	var/datum/antagonist/inteq_renegade/owner = get_owner()
	var/datum/mind/owner_mind = owner?.owner
	var/recruit_offer_used = FALSE
	if(owner_mind?.key)
		recruit_offer_used = ckey(owner_mind.key) in GLOB.traitor_reputation_recruitment_offer_ckeys
	var/owner_name = "Агент"
	if(owner)
		if(owner_mind)
			owner_name = owner_mind.name
	// Лениво открываем выборы по текущей репутации: прямой прирост репутации в обход add_reputation() не должен терять способности.
	check_ability_unlocks(TRUE)
	var/list/pending_ability_choices_ui = list()
	for(var/unlock_key in pending_ability_choices)
		var/list/pending_choice = pending_ability_choices[unlock_key]
		var/list/candidates_ui = list()
		for(var/datum/action/innate/inteq_renegade_ability/candidate_type as anything in pending_choice["candidates"])
			candidates_ui += list(list(
				"name" = initial(candidate_type.name),
				"desc" = initial(candidate_type.desc),
				"type" = "[candidate_type]",
				"branch" = initial(candidate_type.ability_branch),
				"kind" = initial(candidate_type.ability_kind),
				"cooldown_seconds" = initial(candidate_type.ability_cooldown_seconds),
			))
		pending_ability_choices_ui += list(list(
			"threshold" = pending_choice["threshold"],
			"candidates" = candidates_ui,
		))
	return list(
		"name" = owner_name,
		"author" = author,
		"reputation" = reputation,
		"available_tc" = available_tc,
		"earned_tc" = earned_tc,
		"spent_tc" = spent_tc,
		"completed_goals" = completed_goals,
		"quality_score" = quality_contracts ? round(quality_score / quality_contracts) : 0,
		"quality_contracts" = quality_contracts,
		"threat_level" = threat_level,
		"threat_label" = threat_label,
		"current_threshold" = current_tier ? current_tier["threshold"] : 0,
		"next_threshold" = next_tier ? next_tier["threshold"] : 0,
		"granted_abilities" = granted_abilities_ui,
		"pending_ability_choices" = pending_ability_choices_ui,
		"final_mission_unlocked" = reputation >= 1000,
		"final_mission_blocked_medium" = GLOB.round_type != ROUNDTYPE_DYNAMIC_HARD,
		"final_mission_activated" = final_mission_activated,
		"final_mission_type" = final_mission_type,
		"final_mission" = final_mission ? list(
			"title" = final_mission.name,
			"description" = final_mission.explanation_text,
		) : null,
		"contracts" = contracts,
		"contract_pool" = contract_pool,
		"reroll_ready" = world.time >= next_reroll,
		"reroll_ready_in" = next_reroll > world.time ? round((next_reroll - world.time) / (1 SECONDS)) : 0,
		"next_item_contract_in" = next_item_contract > world.time ? round((next_item_contract - world.time) / (1 SECONDS)) : 0,
		"next_action_contract_in" = next_action_contract > world.time ? round((next_action_contract - world.time) / (1 SECONDS)) : 0,
		"pvp_enabled" = pvp_events_enabled(),
		"recruit_offer_used" = recruit_offer_used,
		"perks" = list(
			"agent_chat" = has_perk("agent_chat"),
			"comms_blackout" = has_perk("comms_blackout"),
			"crew_recruit" = has_perk("crew_recruit"),
			"false_alert" = has_perk("false_alert"),
			"evac_priority" = has_perk("evac_priority"),
		),
		"perk_cooldowns" = list(
			"comms" = round(max(next_comms_perk - world.time, 0) / (1 SECONDS)),
			"alert" = round(max(next_alert_perk - world.time, 0) / (1 SECONDS)),
			"evac" = round(max(next_evac_perk - world.time, 0) / (1 SECONDS)),
		),
		"recruit_candidates" = recruit_candidates,
	)

/datum/traitor_reputation_action_tracker
	var/datum/weakref/target_ref
	var/datum/weakref/system_ref
	var/datum/weakref/contract_ref
	var/datum/weakref/required_item_ref
	var/last_attacker_ckey
	var/last_attacker_timer
	var/pending_knockout_attacker_ckey
	var/pending_knockout_timer
	var/damage_progress = 0

/datum/traitor_reputation_action_tracker/New(datum/traitor_reputation_contract/contract, datum/traitor_reputation_system/system)
	. = ..()
	contract_ref = WEAKREF(contract)
	system_ref = WEAKREF(system)
	var/mob/living/carbon/human/target = contract.target_ref?.resolve()
	target_ref = WEAKREF(target)
	if(target)
		RegisterSignal(target, COMSIG_MOB_APPLY_DAMAGE, PROC_REF(on_target_damage))
		RegisterSignal(target, COMSIG_LIVING_ATTACKER_SET, PROC_REF(on_target_attacker_set))
		RegisterSignal(target, COMSIG_LIVING_STATUS_UNCONSCIOUS, PROC_REF(on_target_unconscious))
		RegisterSignal(target, COMSIG_LIVING_DEATH, PROC_REF(on_target_death))
		RegisterSignal(target, COMSIG_PARENT_QDELETING, PROC_REF(on_target_deleted))
	var/obj/item/required_item = contract.required_item_ref?.resolve()
	if(required_item)
		required_item_ref = WEAKREF(required_item)
		RegisterSignal(required_item, COMSIG_MOVABLE_MOVED, PROC_REF(on_required_item_moved))
		RegisterSignal(required_item, COMSIG_ITEM_STRIPPED, PROC_REF(on_required_item_stripped))

/datum/traitor_reputation_action_tracker/Destroy()
	if(last_attacker_timer)
		deltimer(last_attacker_timer)
		last_attacker_timer = null
	if(pending_knockout_timer)
		deltimer(pending_knockout_timer)
		pending_knockout_timer = null
	var/mob/living/carbon/human/target = target_ref?.resolve()
	if(target)
		UnregisterSignal(target, COMSIG_MOB_APPLY_DAMAGE)
		UnregisterSignal(target, COMSIG_LIVING_ATTACKER_SET)
		UnregisterSignal(target, COMSIG_LIVING_STATUS_UNCONSCIOUS)
		UnregisterSignal(target, list(COMSIG_LIVING_DEATH, COMSIG_PARENT_QDELETING))
	var/obj/item/required_item = required_item_ref?.resolve()
	if(required_item)
		UnregisterSignal(required_item, list(COMSIG_MOVABLE_MOVED, COMSIG_ITEM_STRIPPED))
	target_ref = null
	system_ref = null
	contract_ref = null
	required_item_ref = null
	last_attacker_ckey = null
	pending_knockout_attacker_ckey = null
	return ..()

/datum/traitor_reputation_action_tracker/proc/on_target_attacker_set(datum/source, mob/living/attacker)
	SIGNAL_HANDLER
	if(last_attacker_timer)
		deltimer(last_attacker_timer)
	last_attacker_ckey = attacker?.ckey
	last_attacker_timer = addtimer(CALLBACK(src, PROC_REF(clear_last_attacker)), 0, TIMER_STOPPABLE)

/datum/traitor_reputation_action_tracker/proc/on_target_damage(datum/source, damage, damagetype, def_zone)
	SIGNAL_HANDLER
	var/attacker_ckey = last_attacker_ckey
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	var/datum/antagonist/inteq_renegade/owner = system?.get_owner()
	var/datum/mind/owner_mind = owner?.owner
	var/owner_ckey = owner_mind?.key ? ckey(owner_mind.key) : null
	if(pending_knockout_timer && attacker_ckey && attacker_ckey != pending_knockout_attacker_ckey)
		deltimer(pending_knockout_timer)
		pending_knockout_timer = null
		pending_knockout_attacker_ckey = null
	if(system && contract && (contract in system.active_contracts) && contract.contract_type == "knock_out" && damagetype == STAMINA && damage > 0 && owner_ckey && attacker_ckey == owner_ckey)
		if(pending_knockout_timer)
			deltimer(pending_knockout_timer)
		pending_knockout_attacker_ckey = attacker_ckey
		pending_knockout_timer = addtimer(CALLBACK(src, PROC_REF(clear_pending_knockout_attacker)), 0, TIMER_STOPPABLE)
	if(!system || !contract || !(contract in system.active_contracts) || !owner_ckey || attacker_ckey != owner_ckey)
		return
	if(contract.contract_type == "injure_zone")
		var/damage_zone = def_zone
		if(istype(def_zone, /obj/item/bodypart))
			var/obj/item/bodypart/bodypart = def_zone
			damage_zone = bodypart.body_zone
		if(damage_zone != contract.required_zone || damagetype != contract.required_damage_type || damage <= 0)
			return
		damage_progress += damage
		if(damage_progress >= contract.required_damage)
			complete_action()
		return
	if(damagetype != BRUTE)
		return
	if(damage <= 0)
		return
	if(contract.contract_type == "break_arm" && damage >= 15 && (def_zone == BODY_ZONE_L_ARM || def_zone == BODY_ZONE_R_ARM))
		complete_action()
	if(contract.contract_type == "break_leg" && damage >= 15 && (def_zone == BODY_ZONE_L_LEG || def_zone == BODY_ZONE_R_LEG))
		complete_action()

/datum/traitor_reputation_action_tracker/proc/clear_last_attacker()
	last_attacker_ckey = null
	last_attacker_timer = null

/datum/traitor_reputation_action_tracker/proc/clear_pending_knockout_attacker()
	pending_knockout_attacker_ckey = null
	pending_knockout_timer = null

/datum/traitor_reputation_action_tracker/proc/on_target_unconscious(datum/source, amount, updating, ignore_canstun)
	SIGNAL_HANDLER
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	var/datum/antagonist/inteq_renegade/owner = system?.get_owner()
	var/datum/mind/owner_mind = owner?.owner
	var/attacker_ckey = pending_knockout_attacker_ckey
	var/owner_ckey = owner_mind?.key ? ckey(owner_mind.key) : null
	if(pending_knockout_timer)
		deltimer(pending_knockout_timer)
		pending_knockout_timer = null
	pending_knockout_attacker_ckey = null
	if(system && contract && (contract in system.active_contracts) && contract.contract_type == "knock_out" && amount >= 30 && owner_ckey && attacker_ckey == owner_ckey)
		complete_action()

/datum/traitor_reputation_action_tracker/proc/on_target_death(mob/living/target, gibbed)
	SIGNAL_HANDLER
	expire_contract()

/datum/traitor_reputation_action_tracker/proc/on_target_deleted(datum/source)
	SIGNAL_HANDLER
	expire_contract()

/datum/traitor_reputation_action_tracker/proc/expire_contract()
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	if(system && contract && (contract in system.active_contracts))
		system.active_contracts -= contract
		contract.tracker_ref = null
		qdel(contract)
		system.next_action_contract = world.time + TRAITOR_REPUTATION_ACTION_CONTRACT_COOLDOWN
		var/datum/antagonist/inteq_renegade/owner = system.get_owner()
		if(owner?.uplink)
			SStgui.update_uis(owner.uplink)
	qdel(src)

/datum/traitor_reputation_action_tracker/proc/on_required_item_moved(datum/source, atom/old_loc, direction, forced)
	SIGNAL_HANDLER
	record_required_item_transfer()

/datum/traitor_reputation_action_tracker/proc/on_required_item_stripped(datum/source, mob/previous_owner, mob/living/stripper)
	SIGNAL_HANDLER
	record_required_item_transfer(previous_owner, stripper)

/datum/traitor_reputation_action_tracker/proc/record_required_item_transfer(mob/previous_owner = null, mob/living/stripper = null)
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	var/datum/antagonist/inteq_renegade/owner = system?.get_owner()
	var/datum/mind/owner_mind = owner?.owner
	var/mob/living/carbon/human/required_owner = contract?.required_owner_ref?.resolve()
	var/obj/item/required_item = required_item_ref?.resolve()
	if(!system || !contract || !(contract in system.active_contracts) || contract.theft_completed || !owner_mind?.key || !required_owner || (previous_owner && previous_owner != required_owner) || required_owner.stat == DEAD || !required_item || (required_item in required_owner.GetAllContents()))
		return
	var/mob/living/owner_mob = owner_mind.current
	var/item_in_agent_inventory = owner_mob && (required_item in owner_mob.GetAllContents())
	if(!item_in_agent_inventory && (!stripper || stripper != owner_mob))
		return
	contract.theft_completed = TRUE
	var/area/dropoff_area = contract.dropoff_area_ref?.resolve()
	if(owner_mob)
		to_chat(owner_mob, span_notice("Предмет изъят. Доставьте его в точку передачи InteQ: [dropoff_area?.name || contract.dropoff_location], затем вызовите дроппод."))
	if(owner.uplink)
		SStgui.update_uis(owner.uplink)
	qdel(src)

/datum/traitor_reputation_action_tracker/proc/complete_action()
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	if(!system || !contract || !(contract in system.active_contracts))
		qdel(src)
		return
	system.active_contracts -= contract
	contract.tracker_ref = null
	system.completed_goals += 1
	system.completed_action_contracts++
	system.quality_contracts += 1
	system.quality_score += 85
	system.add_reputation(contract.reputation_reward)
	system.next_action_contract = world.time + TRAITOR_REPUTATION_ACTION_CONTRACT_COOLDOWN
	var/datum/antagonist/inteq_renegade/owner = system.get_owner()
	var/base_tc_awarded = owner?.uplink && prob(TRAITOR_REPUTATION_BASE_TC_CHANCE)
	var/bonus_tc = base_tc_awarded ? system.roll_contract_bonus_tc() : 0
	var/tc_reward = base_tc_awarded ? contract.reward_tc + bonus_tc : 0
	system.earned_tc += tc_reward
	var/datum/mind/owner_mind = owner?.owner
	if(owner?.uplink)
		owner.uplink.telecrystals += tc_reward
	var/mob/living/owner_mob = owner_mind?.current
	if(owner_mob)
		var/bonus_reward_message = bonus_tc ? " (бонус: +[bonus_tc] CR)" : ""
		var/base_tc_message = owner?.uplink && !base_tc_awarded ? " Базовая выплата не выпала (шанс [TRAITOR_REPUTATION_BASE_TC_CHANCE]%)." : ""
		to_chat(owner_mob, span_notice("Контракт «[contract.title]» выполнен: [contract.reputation_reward] репутации и [tc_reward] CR[bonus_reward_message].[base_tc_message]"))
		var/turf/evidence_turf = get_turf(owner_mob)
		// Улика появляется с задержкой — агент успевает покинуть место.
		var/datum/weakref/sys_ref = WEAKREF(system)
		var/datum/weakref/mob_ref = WEAKREF(owner_mob)

		var/saved_title = contract.title
		addtimer(CALLBACK(GLOBAL_PROC, /proc/spawn_inteq_evidence_delayed, sys_ref, mob_ref, evidence_turf?.x, evidence_turf?.y, evidence_turf?.z, saved_title), 1 MINUTES)
	qdel(contract)
	if(owner?.uplink)
		SStgui.update_uis(owner.uplink)
	qdel(src)

/obj/item/traitor_reputation_evidence
	name = "аномальная служебная улика"
	desc = "Запечатанный предмет с клеймом канала InteQ. На поверхности сохраняются следы прикосновения. Приложите к консоли учёта экипажа для криминалистического анализа."
	icon = 'icons/obj/card.dmi'
	icon_state = "fingerprint0"
	w_class = WEIGHT_CLASS_TINY
	var/datum/weakref/agent_ref
	var/datum/weakref/system_ref
	var/datum/weakref/contract_ref
	var/event_description
	var/analyzed = FALSE
	var/analysis_cooldown = 0

/obj/item/traitor_reputation_evidence/proc/configure(datum/traitor_reputation_system/system, datum/traitor_reputation_contract/contract, mob/living/agent)
	system_ref = WEAKREF(system)
	contract_ref = WEAKREF(contract)
	if(agent)
		agent_ref = WEAKREF(agent)
	event_description = contract?.title || "неизвестное задание"
	if(agent)
		add_fingerprint(agent)
		add_hiddenprint(agent)
	icon_state = "fingerprint1"
	// С шансом 30% — анонимный факс в СБ о подозрительной активности
	if(prob(30))
		send_evidence_fax_to_security()

/obj/item/traitor_reputation_evidence/proc/send_evidence_fax_to_security()
	var/obj/item/paper/fax_paper = new()
	fax_paper.name = "Анонимное уведомление службы безопасности"
	var/location_hint = ""
	var/turf/T = get_turf(src)
	if(T)
		var/area/A = get_area(T)
		if(A)
			location_hint = " Предполагаемое место активности: [A.name]."
	var/fax_text = jointext(list(
		"<b>АНОНИМНОЕ УВЕДОМЛЕНИЕ</b><br><br>",
		"В ходе мониторинга зафиксирована подозрительная активность, связанная с операцией InteQ.<br>",
		"Категория инцидента: <b>[event_description]</b>.[location_hint]<br><br>",
		"Вещественные улики оставлены на месте. Рекомендуется криминалистический анализ через консоль учёта экипажа.<br><br>",
		"<i>Источник сигнала не установлен.</i>"
	), "")
	fax_paper.add_raw_text(fax_text)
	fax_paper.update_appearance()
	send_fax_to_area(fax_paper, /area/security, "Анонимный источник")

/obj/item/traitor_reputation_evidence/examine(mob/user)
	. = ..()
	var/mob/living/agent = agent_ref?.resolve()
	. += span_notice("Тип события: [event_description].")
	if(analyzed)
		. += span_green("Улика уже проанализирована. Следы агента идентифицированы.")
	else
		. += span_warning("Криминалистический анализ может связать улику с отпечатком или ДНК агента.")
	if(!agent)
		. += span_warning("Источник отпечатка уже недоступен для сопоставления.")

/obj/item/traitor_reputation_evidence/attackby(obj/item/item, mob/user, params)
	return ..()

/obj/item/traitor_reputation_evidence/proc/analyze_evidence(mob/user)
	if(analyzed)
		to_chat(user, span_warning("Эта улика уже проанализирована."))
		return FALSE
	
	if(world.time < analysis_cooldown)
		to_chat(user, span_warning("Анализ уже проводился недавно."))
		return FALSE
	
	analysis_cooldown = world.time + 30 SECONDS
	
	var/mob/living/agent = agent_ref?.resolve()
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	
	if(!system)
		to_chat(user, span_warning("Не удалось связать улику с системой репутации."))
		return FALSE

	var/hint_message = ""
	
	if(agent && ishuman(agent))
		var/mob/living/carbon/human/human_agent = agent
		
		var/species_hint = human_agent.dna?.species?.name || "неизвестная раса"
		var/gender_hint = human_agent.gender == MALE ? "мужской" : human_agent.gender == FEMALE ? "женский" : "неопределённый"
		var/dept_hint = "неизвестный отдел"
		
		if(human_agent.mind?.assigned_role)
			var/datum/job/agent_job = SSjob.GetJob(human_agent.mind.assigned_role)
			if(agent_job)
				var/job_depts = agent_job.departments
				if(job_depts & DEPARTMENT_BITFLAG_COMMAND)
					dept_hint = "командование"
				else if(job_depts & DEPARTMENT_BITFLAG_SECURITY)
					dept_hint = "отдел безопасности"
				else if(job_depts & DEPARTMENT_BITFLAG_ENGINEERING)
					dept_hint = "инженерный отдел"
				else if(job_depts & DEPARTMENT_BITFLAG_MEDICAL)
					dept_hint = "медицинский отдел"
				else if(job_depts & DEPARTMENT_BITFLAG_SCIENCE)
					dept_hint = "научный отдел"
				else if(job_depts & DEPARTMENT_BITFLAG_SUPPLY)
					dept_hint = "отдел снабжения"
				else if(job_depts & DEPARTMENT_BITFLAG_SERVICE)
					dept_hint = "сервисный отдел"
				else
					dept_hint = "неизвестный отдел"
		
		hint_message = "Анализ улики InteQ: агент [gender_hint] пола, раса [species_hint], вероятно из [dept_hint]."
		to_chat(user, span_green(hint_message))

		// Снижение репутации через отдельную операцию с нижней границей 0
		var/new_rep = max(0, system.reputation - 75)
		var/delta = system.reputation - new_rep
		if(delta > 0)
			system.reputation = new_rep
			system.update_threat_level()
			var/datum/antagonist/inteq_renegade/owner = system.get_owner()
			if(owner?.uplink)
				SStgui.update_uis(owner.uplink)
			if(owner?.owner?.current)
				var/mob/living/owner_mob = owner.owner.current
				to_chat(owner_mob, span_warning("Ваши следы обнаружены на улике InteQ. Репутация понижена на [delta]."))

		analyzed = TRUE
		icon_state = "fingerprint2"
		
		if(ishuman(user))
			var/mob/living/carbon/human/human_user = user
			var/datum/job/user_job = SSjob.GetJob(human_user.mind?.assigned_role)
			if(user_job && (ACCESS_SECURITY in user_job.access || ACCESS_FORENSICS_LOCKERS in user_job.access))
				if(SSeconomy.record_work(ACCOUNT_SEC, WORK_SEC_CONTRABAND, 2, user, "Анализ улики InteQ"))
					// record_work возвращает выплату отделу, а не личную премию: лимит в час может быть исчерпан.
					to_chat(user, span_notice("За анализ улики начислена выплата отделу безопасности."))
		
		for(var/mob/living/carbon/human/sec_officer in GLOB.human_list)
			if(sec_officer.stat == DEAD || !sec_officer.client || sec_officer == user)
				continue
			var/datum/job/officer_job = SSjob.GetJob(sec_officer.mind?.assigned_role)
			if(officer_job && (ACCESS_SECURITY in officer_job.access))
				to_chat(sec_officer, span_info("[hint_message]"))
	else
		hint_message = "Анализ улики InteQ: отпечатки повреждены или устарели."
		to_chat(user, span_warning(hint_message))
	
	return TRUE

/datum/traitor_reputation_kill_tracker
	var/datum/weakref/target_ref
	var/datum/weakref/system_ref
	var/datum/weakref/contract_ref

/datum/traitor_reputation_kill_tracker/New(mob/living/carbon/human/target, datum/traitor_reputation_system/system, datum/traitor_reputation_contract/contract)
	. = ..()
	target_ref = WEAKREF(target)
	system_ref = WEAKREF(system)
	contract_ref = WEAKREF(contract)
	RegisterSignal(target, COMSIG_LIVING_DEATH, PROC_REF(on_target_death))
	RegisterSignal(target, COMSIG_PARENT_QDELETING, PROC_REF(on_target_deleted))

/datum/traitor_reputation_kill_tracker/Destroy()
	var/mob/living/carbon/human/target = target_ref?.resolve()
	if(target)
		UnregisterSignal(target, list(COMSIG_LIVING_DEATH, COMSIG_PARENT_QDELETING))
	system_ref = null
	contract_ref = null
	target_ref = null
	return ..()

/datum/traitor_reputation_kill_tracker/proc/on_target_death(mob/living/carbon/human/target, gibbed)
	SIGNAL_HANDLER
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	if(!system || !contract || !(contract in system.active_contracts))
		qdel(src)
		return
	var/datum/antagonist/inteq_renegade/owner = system.get_owner()
	var/datum/mind/owner_mind = owner?.owner
	var/mob/living/owner_mob = owner_mind?.current
	if(!owner_mind?.key || !owner_mob || target.lastattackerckey != ckey(owner_mind.key))
		system.active_contracts -= contract
		contract.tracker_ref = null
		qdel(contract)
		var/datum/objective/inteq/pvp_contract/pvp_objective = locate(/datum/objective/inteq/pvp_contract) in owner?.objectives
		if(pvp_objective)
			pvp_objective.dossier_reissue_allowed = TRUE
		if(owner?.uplink)
			SStgui.update_uis(owner.uplink)
		qdel(src)
		return
	system.active_contracts -= contract
	contract.tracker_ref = null
	system.completed_goals += 1
	system.completed_pvp_contracts++
	var/witness_free = TRUE
	var/turf/event_turf = get_turf(target)
	for(var/mob/living/carbon/human/witness as anything in GLOB.human_list)
		if(QDELETED(witness) || witness == target || witness == owner_mob || witness.stat == DEAD || !witness.client)
			continue
		if(event_turf && get_dist(witness, event_turf) <= 7)
			witness_free = FALSE
			break
	var/quality_reputation = contract.reputation_reward
	var/quality_bonus_tc = 0
	var/quality_grade = "Надёжно"
	if(witness_free)
		quality_reputation = round(quality_reputation * 1.25)
		quality_bonus_tc = 2
		quality_grade = "Безупречно"
	contract.quality_grade = quality_grade
	system.add_reputation(quality_reputation)
	var/base_tc_awarded = owner?.uplink && prob(TRAITOR_REPUTATION_BASE_TC_CHANCE)
	var/bonus_tc = base_tc_awarded ? system.roll_contract_bonus_tc() : 0
	var/quality_tc = base_tc_awarded ? contract.reward_tc + quality_bonus_tc + bonus_tc : 0
	system.quality_contracts += 1
	system.quality_score += (witness_free ? 100 : 75)
	system.earned_tc += quality_tc
	if(owner?.uplink)
		owner.uplink.telecrystals += quality_tc
		SStgui.update_uis(owner.uplink)
	if(owner_mob)
		owner_mob.playsound_local(owner_mob, 'sound/machines/uplinkpurchase.ogg', 50, FALSE)
		var/bonus_reward_message = bonus_tc ? " (бонус: +[bonus_tc] CR)" : ""
		var/base_tc_message = owner?.uplink && !base_tc_awarded ? " Базовая выплата не выпала (шанс [TRAITOR_REPUTATION_BASE_TC_CHANCE]%)." : ""
		to_chat(owner_mob, span_notice("Заказ на устранение выполнен с оценкой «[quality_grade]»: [quality_reputation] репутации и [quality_tc] CR[bonus_reward_message].[base_tc_message]"))
	// Улика появляется с задержкой — агент успевает уйти с места.
	var/datum/weakref/sys_ref = WEAKREF(system)
	var/datum/weakref/mob_ref = owner_mob ? WEAKREF(owner_mob) : null

	var/saved_title = contract.title
	addtimer(CALLBACK(GLOBAL_PROC, /proc/spawn_inteq_evidence_delayed, sys_ref, mob_ref, event_turf?.x, event_turf?.y, event_turf?.z, saved_title), 1 MINUTES)
	qdel(contract)
	if(owner?.uplink)
		SStgui.update_uis(owner.uplink)
	qdel(src)

// Цель удалена до завершения — контракт снимается без награды.
/datum/traitor_reputation_kill_tracker/proc/on_target_deleted(datum/source)
	SIGNAL_HANDLER
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	if(system && contract && (contract in system.active_contracts))
		system.active_contracts -= contract
		contract.tracker_ref = null
		qdel(contract)
		var/datum/antagonist/inteq_renegade/owner = system.get_owner()
		var/datum/objective/inteq/pvp_contract/pvp_objective = locate(/datum/objective/inteq/pvp_contract) in owner?.objectives
		if(pvp_objective)
			pvp_objective.dossier_reissue_allowed = TRUE
		if(owner?.uplink)
			SStgui.update_uis(owner.uplink)
	qdel(src)

/obj/structure/closet/supplypod/extractionpod/inteq
	name = "InteQ Extraction Pod"
	desc = "Скрытый дроппод InteQ. Положите внутрь указанный предмет — капсула заберёт его."
	var/datum/weakref/system_ref
	var/datum/weakref/contract_ref
	var/datum/weakref/delivery_item_ref
	var/datum/weakref/delivery_origin_turf_ref
	var/datum/weakref/return_landing_zone_ref
	var/owner_ckey
	var/timeout_timer
	var/return_landing_zone_id
	var/delivery_received = FALSE

/obj/structure/closet/supplypod/extractionpod/inteq/Initialize(mapload)
	. = ..()
	name = initial(name)
	desc = initial(desc)
	reversing = TRUE
	stay_after_drop = TRUE
	explosionSize = list(0, 0, 0, 0)
	damage = 0
	RegisterSignal(src, COMSIG_ATOM_ENTERED, PROC_REF(on_item_entered))
	timeout_timer = addtimer(CALLBACK(src, PROC_REF(expire_if_unloaded)), 2 MINUTES, TIMER_STOPPABLE)

/obj/structure/closet/supplypod/extractionpod/inteq/attackby(obj/item/item, mob/living/user, params)
	if(!istype(item))
		return
	var/obj/item/expected = delivery_item_ref?.resolve()
	if(!expected)
		to_chat(user, span_warning("Капсула не ожидает груза."))
		return
	if(item != expected)
		to_chat(user, span_warning("Капсула принимает только: [expected.name]."))
		return
	user.transferItemToLoc(item, src)

/obj/structure/closet/supplypod/extractionpod/inteq/proc/recover_delivered_item()
	if(!delivery_received)
		return FALSE
	var/obj/item/delivered_item = delivery_item_ref?.resolve()
	if(!delivered_item || delivered_item.loc != src)
		return FALSE
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	var/turf/recovery_turf = delivery_origin_turf_ref?.resolve()
	if(!recovery_turf || !is_station_level(recovery_turf.z))
		var/turf/current_turf = get_turf(src)
		if(current_turf && is_station_level(current_turf.z))
			recovery_turf = current_turf
	if(!recovery_turf || !is_station_level(recovery_turf.z))
		var/datum/antagonist/inteq_renegade/owner = system?.get_owner()
		var/turf/owner_turf = get_turf(owner?.owner?.current)
		if(owner_turf && is_station_level(owner_turf.z))
			recovery_turf = owner_turf
	if(!recovery_turf || !is_station_level(recovery_turf.z))
		var/area/dropoff_area = contract?.dropoff_area_ref?.resolve()
		if(dropoff_area)
			for(var/turf/open/floor/floor_turf in dropoff_area.contents)
				if(!is_station_level(floor_turf.z))
					continue
				recovery_turf = floor_turf
				break
	if(!recovery_turf || !is_station_level(recovery_turf.z))
		log_game("Капсула InteQ не смогла вернуть принятый груз на станцию.")
		return FALSE
	delivered_item.forceMove(recovery_turf)
	delivery_received = FALSE
	if(system && contract && (contract in system.active_contracts) && IS_WEAKREF_OF(src, contract.delivery_pod_ref))
		contract.delivery_received = FALSE
		contract.delivery_pod_ref = null
		contract.delivery_item_ref = null
		var/datum/antagonist/inteq_renegade/owner = system.get_owner()
		if(owner?.uplink)
			SStgui.update_uis(owner.uplink)
	return TRUE

/obj/structure/closet/supplypod/extractionpod/inteq/Destroy()
	var/delivery_recovered = recover_delivered_item()
	if(timeout_timer)
		deltimer(timeout_timer)
		timeout_timer = null
	UnregisterSignal(src, COMSIG_ATOM_ENTERED)
	var/obj/effect/pod_landingzone/return_landing_zone = return_landing_zone_ref?.resolve()
	if(return_landing_zone)
		return_landing_zone.cancel_launch()
	return_landing_zone_ref = null
	return_landing_zone_id = null
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	var/contract_was_active = system && contract && (contract in system.active_contracts)
	var/contract_was_linked = IS_WEAKREF_OF(src, contract?.delivery_pod_ref)
	if(contract_was_linked)
		// Рейс окончен в любом случае: сбрасываем признак принятого груза,
		// иначе контракт навсегда останется без капсулы и без отмены.
		contract.delivery_received = FALSE
		contract.delivery_pod_ref = null
		contract.delivery_item_ref = null
	if(contract_was_active && contract_was_linked && !delivery_recovered)
		var/datum/antagonist/inteq_renegade/owner = system.get_owner()
		if(owner?.uplink)
			SStgui.update_uis(owner.uplink)
	system_ref = null
	contract_ref = null
	delivery_item_ref = null
	delivery_origin_turf_ref = null
	owner_ckey = null
	delivery_received = FALSE
	return ..()

/obj/structure/closet/supplypod/extractionpod/inteq/handleReturnAfterDeparting(atom/movable/holder = src)
	. = ..()
	if(!reverse_dropoff_coords || length(reverse_dropoff_coords) < 3)
		return
	var/turf/return_turf = locate(reverse_dropoff_coords[1], reverse_dropoff_coords[2], reverse_dropoff_coords[3])
	if(!return_turf)
		return
	for(var/obj/effect/pod_landingzone/landing_zone in return_turf)
		if(landing_zone.pod != src)
			continue
		return_landing_zone_ref = WEAKREF(landing_zone)
		return_landing_zone_id = REF(landing_zone)
		return

/obj/structure/closet/supplypod/extractionpod/inteq/proc/on_item_entered(datum/source, atom/movable/entered)
	SIGNAL_HANDLER
	if(!istype(entered, /obj/item))
		addtimer(CALLBACK(src, PROC_REF(reject_contents), entered), 0)
		return
	var/obj/item/item = entered
	if(item != delivery_item_ref?.resolve())
		addtimer(CALLBACK(src, PROC_REF(reject_contents), item), 0)
		return
	addtimer(CALLBACK(src, PROC_REF(confirm_item_received), item), 0)

/obj/structure/closet/supplypod/extractionpod/inteq/proc/confirm_item_received(obj/item/item)
	if(QDELETED(src) || QDELETED(item) || item.loc != src)
		return
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	var/datum/antagonist/inteq_renegade/owner = system?.get_owner()
	var/mob/living/owner_mob = owner?.owner?.current
	if(!system || !contract || !(contract in system.active_contracts) || contract.delivery_item_ref?.resolve() != item || !system.is_valid_delivery_item(item, contract) || !owner_mob || owner_mob.ckey != owner_ckey)
		reject_contents(item)
		return
	delivery_received = TRUE
	contract.delivery_received = TRUE
	if(timeout_timer)
		deltimer(timeout_timer)
		timeout_timer = null
	to_chat(owner_mob, span_notice("Груз принят. Дроппод отправляет его на базу InteQ."))
	if(owner.uplink)
		SStgui.update_uis(owner.uplink)
	startExitSequence(src)

/obj/structure/closet/supplypod/extractionpod/inteq/open_pod(atom/movable/holder, broken = FALSE, forced = FALSE, landing_zone_id = null)
	var/obj/item/delivered_item = delivery_item_ref?.resolve()
	// Настоящее возвратное прибытие: посадочная зона совпадает, груз принят, капсула летит обратно.
	var/actual_return = holder && landing_zone_id && landing_zone_id == return_landing_zone_id && bluespace && !reversing && delivery_received && !broken
	if(delivery_received && !actual_return)
		if(broken)
			recover_delivered_item()
			return ..()
		return
	if(actual_return)
		return_landing_zone_ref = null
		return_landing_zone_id = null
	. = ..()
	if(!actual_return)
		return
	// Груза нет — снимаем контракт без награды, капсула всё равно чистится через ..().
	if(!delivered_item)
		var/datum/traitor_reputation_system/system = system_ref?.resolve()
		var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
		var/datum/antagonist/inteq_renegade/owner = system?.get_owner()
		var/mob/owner_mob = owner?.owner?.current
		if(system && contract && (contract in system.active_contracts))
			var/lost_contract_type = contract.contract_type
			system.active_contracts -= contract
			contract.tracker_ref = null
			qdel(contract)
			// Расписание зависит от типа утраченного контракта, награды за утрату нет.
			if(lost_contract_type == "item_retrieval")
				if(system.next_item_contract_timer)
					deltimer(system.next_item_contract_timer)
				system.next_item_contract = world.time + TRAITOR_REPUTATION_CONTRACT_REROLL_COOLDOWN
				system.next_item_contract_timer = addtimer(CALLBACK(system, TYPE_PROC_REF(/datum/traitor_reputation_system, generate_next_item_contract)), TRAITOR_REPUTATION_CONTRACT_REROLL_COOLDOWN, TIMER_STOPPABLE)
			else
				system.next_action_contract = world.time + TRAITOR_REPUTATION_ACTION_CONTRACT_COOLDOWN
		if(owner_mob?.ckey == owner_ckey)
			to_chat(owner_mob, span_warning("Груз не обнаружен в капсуле при возврате. Контракт снят без награды."))
		if(owner?.uplink)
			SStgui.update_uis(owner.uplink)
		return
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	var/datum/antagonist/inteq_renegade/owner = system?.get_owner()
	var/mob/owner_mob = owner?.owner?.current
	if(!system || !contract || contract.delivery_pod_ref?.resolve() != src || !system.complete_item_delivery(owner_mob, contract, delivered_item))
		if(owner_mob?.ckey == owner_ckey)
			to_chat(owner_mob, span_warning("Возврат груза не подтверждён. Контракт остаётся активным."))

/obj/structure/closet/supplypod/extractionpod/inteq/proc/reject_contents(atom/movable/entered)
	if(entered && entered.loc == src)
		entered.forceMove(get_turf(src))
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/antagonist/inteq_renegade/owner = system?.get_owner()
	var/mob/living/owner_mob = owner?.owner?.current
	if(owner_mob?.ckey == owner_ckey)
		to_chat(owner_mob, span_warning("Капсула принимает только назначенный предмет."))

/obj/structure/closet/supplypod/extractionpod/inteq/proc/expire_if_unloaded()
	timeout_timer = null
	if(QDELETED(src) || !reversing)
		return
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/datum/traitor_reputation_contract/contract = contract_ref?.resolve()
	var/contract_is_active = FALSE
	if(contract && system)
		contract_is_active = contract in system.active_contracts
	if(contract?.delivery_pod_ref?.resolve() == src)
		contract.delivery_pod_ref = null
		contract.delivery_item_ref = null
	for(var/atom/movable/entered in contents)
		entered.forceMove(get_turf(src))
	var/datum/antagonist/inteq_renegade/owner = system?.get_owner()
	var/mob/living/owner_mob = owner?.owner?.current
	if(contract_is_active && owner_mob?.ckey == owner_ckey)
		to_chat(owner_mob, span_warning("Дроппод ушёл без груза. Контракт остаётся активным."))
		if(owner.uplink)
			SStgui.update_uis(owner.uplink)
	startExitSequence(src)

/datum/objective/inteq
	name = "Задание InteQ"

/datum/objective/inteq/proc/get_reputation_system()
	var/datum/antagonist/inteq_renegade/agent = owner?.has_antag_datum(/datum/antagonist/inteq_renegade)
	return agent?.reputation_system

/datum/objective/inteq/complete_contracts
	name = "Выполнить контракты"
	explanation_text = "Выполните контракты InteQ."

/datum/objective/inteq/complete_contracts/New()
	target_amount = rand(10, 20)
	return ..()

/datum/objective/inteq/complete_contracts/update_explanation_text()
	explanation_text = "Выполните [target_amount] контрактов InteQ."

/datum/objective/inteq/complete_contracts/check_completion()
	var/datum/traitor_reputation_system/system = get_reputation_system()
	if(!system)
		return FALSE
	return system.completed_goals >= target_amount

/datum/objective/inteq/recruit_agent
	name = "Завербовать агента"
	explanation_text = "Завербуйте одного члена экипажа в InteQ."
	target_amount = 1

/datum/objective/inteq/recruit_agent/update_explanation_text()
	explanation_text = "Завербуйте одного члена экипажа в InteQ."

/datum/objective/inteq/recruit_agent/check_completion()
	var/datum/traitor_reputation_system/system = get_reputation_system()
	if(!system)
		return FALSE
	return system.recruited_agents >= target_amount

/datum/objective/inteq/item_deliveries
	name = "Передать предметы InteQ"
	target_amount = 3

/datum/objective/inteq/item_deliveries/update_explanation_text()
	explanation_text = "Передайте дропподом не менее [target_amount] предметов по контрактам InteQ."

/datum/objective/inteq/item_deliveries/check_completion()
	var/datum/traitor_reputation_system/system = get_reputation_system()
	return system && system.completed_item_contracts >= target_amount

/datum/objective/inteq/theft_contract
	name = "Изъятие имущества"
	target_amount = 1

/datum/objective/inteq/theft_contract/update_explanation_text()
	explanation_text = "Завершите поручение по изъятию предмета у члена экипажа."

/datum/objective/inteq/theft_contract/check_completion()
	var/datum/traitor_reputation_system/system = get_reputation_system()
	return system && system.completed_theft_contracts >= target_amount

/datum/objective/inteq/action_contracts
	name = "Силовые поручения"
	target_amount = 3

/datum/objective/inteq/action_contracts/update_explanation_text()
	explanation_text = "Выполните не менее [target_amount] силовых поручений InteQ, не убивая цель."

/datum/objective/inteq/action_contracts/check_completion()
	var/datum/traitor_reputation_system/system = get_reputation_system()
	return system && system.completed_action_contracts >= target_amount

/datum/objective/inteq/pvp_contract
	name = "Заказ на устранение"
	target_amount = 1
	var/dossier_reserved = FALSE
	var/dossier_reissue_allowed = FALSE

/datum/objective/inteq/pvp_contract/proc/reserve_dossier()
	if(dossier_reserved && (src in GLOB.traitor_reputation_pvp_objective_reservations))
		return TRUE
	dossier_reserved = FALSE
	if(!traitor_reputation_has_pvp_dossier_slot())
		return FALSE
	dossier_reserved = TRUE
	GLOB.traitor_reputation_pvp_objective_reservations += src
	return TRUE

/datum/objective/inteq/pvp_contract/proc/release_dossier_reservation()
	if(!dossier_reserved)
		return
	GLOB.traitor_reputation_pvp_objective_reservations -= src
	dossier_reserved = FALSE

/datum/objective/inteq/pvp_contract/Destroy()
	release_dossier_reservation()
	return ..()

/datum/objective/inteq/pvp_contract/update_explanation_text()
	explanation_text = "Выполните заказ на устранение по досье InteQ."

/datum/objective/inteq/pvp_contract/check_completion()
	var/datum/traitor_reputation_system/system = get_reputation_system()
	return system && system.completed_pvp_contracts >= target_amount

/datum/objective/inteq/reputation
	name = "Укрепить влияние"
	target_amount = 600

/datum/objective/inteq/reputation/update_explanation_text()
	explanation_text = "Накопите [target_amount] репутации InteQ."

/datum/objective/inteq/reputation/check_completion()
	var/datum/traitor_reputation_system/system = get_reputation_system()
	return system && system.reputation >= target_amount

/datum/objective/inteq/quality
	name = "Безупречная работа"
	target_amount = 3

/datum/objective/inteq/quality/update_explanation_text()
	explanation_text = "Завершите не менее [target_amount] контрактов со средней оценкой не ниже 85."

/datum/objective/inteq/quality/check_completion()
	var/datum/traitor_reputation_system/system = get_reputation_system()
	return system && system.quality_contracts >= target_amount && system.quality_score >= 85 * system.quality_contracts


// Уликой по консоли мониторинга экипажа — attack_obj перехватывает удар улики по консоли.
/obj/item/traitor_reputation_evidence/attack_obj(obj/O, mob/living/user)
	if(!istype(O, /obj/machinery/computer/crew))
		return ..()
	var/obj/machinery/computer/crew/console = O
	if(!user || user.stat == DEAD || !isliving(user))
		return ..()
	if(console.machine_stat & (BROKEN|NOPOWER))
		to_chat(user, span_warning("Консоль неисправна и не может провести анализ."))
		return DISCARD_LAST_ACTION
	if(analyzed)
		to_chat(user, span_warning("Эта улика уже была проанализирована ранее."))
		return DISCARD_LAST_ACTION
	to_chat(user, span_notice("Начинается криминалистический анализ улики... Не прерывайте процесс."))
	user.visible_message(
		span_notice("[user] вставляет улику в [console]."),
		span_notice("Идёт сканирование улики через консоль...")
	)
	if(!do_after(user, 6 SECONDS, target = console))
		to_chat(user, span_warning("Анализ прерван."))
		return DISCARD_LAST_ACTION
	if(QDELETED(console) || QDELETED(src) || (console.machine_stat & (BROKEN|NOPOWER)))
		return DISCARD_LAST_ACTION
	if(analyzed)
		to_chat(user, span_warning("Анализ этой улики уже выполнен."))
		return DISCARD_LAST_ACTION
	analyze_evidence(user)
	return DISCARD_LAST_ACTION

// ���������� ����� ����� InteQ � ���������� ����� 1 ������ ����� ���������� ���������.
// � ����� ������� contract � system ����� ���� ��� �������, ������� ��������� ������ weakref-�.
/proc/spawn_inteq_evidence_delayed(datum/weakref/system_ref, datum/weakref/agent_ref, spawn_x, spawn_y, spawn_z, event_title)
	// Координаты turf передаём явно — ChangeTurf заменяет объект и weakref протухает.
	var/turf/spawn_turf = locate(spawn_x, spawn_y, spawn_z)
	if(!spawn_turf || !isturf(spawn_turf) || !is_station_level(spawn_turf.z))
		return
	var/datum/traitor_reputation_system/system = system_ref?.resolve()
	var/mob/living/agent = agent_ref?.resolve()
	var/obj/item/traitor_reputation_evidence/evidence = new(spawn_turf)
	if(system)
		evidence.system_ref = WEAKREF(system)
	if(agent)
		evidence.agent_ref = WEAKREF(agent)
		evidence.add_fingerprint(agent)
		evidence.add_hiddenprint(agent)
	evidence.event_description = event_title || "����������� �������"
	evidence.icon_state = "fingerprint1"
	if(prob(30))
		evidence.send_evidence_fax_to_security()
