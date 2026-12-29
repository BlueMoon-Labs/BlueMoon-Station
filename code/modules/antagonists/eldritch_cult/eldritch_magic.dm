/obj/effect/proc_holder/spell/targeted/ethereal_jaunt/shift/ash
	heretic_stun_check = TRUE
	usable_while_grabbed = TRUE
	name = "Пепельный переход"
	desc = "Ненадолго обратитесь в пепел, чтобы пройти сквозь стены. Работает в чужой хватке, но до вознесения не под оглушением."
	summary = "1,5 секунды идёте пеплом сквозь стены, затем 2,5 секунды проявляетесь на месте."
	school = "transmutation"
	invocation = "DULK'ES PRE'ZIMAS"
	invocation_type = "whisper"
	charge_max = 150
	range = -1
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "ash_shift"
	action_background_icon_state = "bg_ecult"
	jaunt_in_time = 20
	jaunt_duration = 15
	jaunt_in_type = /obj/effect/temp_visual/dir_setting/ash_shift
	jaunt_out_type = /obj/effect/temp_visual/dir_setting/ash_shift/out

/obj/effect/proc_holder/spell/targeted/ethereal_jaunt/shift/ash/long
	summary = "7,5 секунды идёте пеплом сквозь стены, затем 2,5 секунды проявляетесь на месте."
	jaunt_duration = 75

/obj/effect/proc_holder/spell/targeted/ethereal_jaunt/shift/ash/play_sound(type, mob/living/target)
	playsound(target, type == "enter" ? 'modular_bluemoon/sound/heretic/ash_shift_in.ogg' : 'modular_bluemoon/sound/heretic/ash_shift_out.ogg', 55, TRUE)
	new /obj/effect/temp_visual/heretic_oldpath/ash/trail(get_turf(target))
	if(type != "enter" && heretic_subpath_of(target) == HERETIC_SUBPATH_ASH_SMOKE)
		heretic_ash_smoke(target)

/obj/effect/proc_holder/spell/targeted/ethereal_jaunt/shift/ash/cast(list/targets, mob/user)
	charge_max = shift_cooldown(user)
	return ..()

/obj/effect/proc_holder/spell/targeted/ethereal_jaunt/shift/ash/proc/shift_cooldown(mob/user)
	return heretic_subpath_of(user) == HERETIC_SUBPATH_ASH_SMOKE ? HERETIC_ASH_SMOKE_SHIFT_COOLDOWN : initial(charge_max)

/obj/effect/temp_visual/dir_setting/ash_shift
	name = "ash trail"
	icon = 'modular_bluemoon/icons/obj/heretic_effects.dmi'
	icon_state = "ash_shift_out"
	duration = 20

/obj/effect/temp_visual/dir_setting/ash_shift/out
	icon_state = "ash_shift_in"
	duration = 12

/obj/effect/proc_holder/spell/targeted/touch/mansus_grasp
	name = "Хватка Мансуса"
	desc = "Хватка наносит 10 ушибов и 60 урона выносливости, оглушает на 1 секунду и не даёт встать 2 секунды. Знания пути добавляют эффекты и метку, которую активирует ваш клинок."
	summary = "10 ушибов, 60 выносливости и 2 секунды на полу; знания пути добавляют эффекты."
	hand_path = /obj/item/melee/touch_attack/mansus_fist
	school = "evocation"
	charge_max = 12 SECONDS
	clothes_req = FALSE
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "mansus_grasp"
	action_background_icon_state = "bg_ecult"

/obj/effect/proc_holder/spell/targeted/touch/mansus_grasp/cancel_cast(mob/user)
	var/obj/item/melee/touch_attack/mansus_fist/hand = attached_hand
	if(!istype(hand) || !hand.grasp_in_progress)
		return ..()
	attached_hand = null
	if(!QDELETED(hand))
		qdel(hand)
	if(!QDELETED(src))
		charge_counter = 0
		start_recharge()
		action?.UpdateButtons()
	if(!ismob(user))
		user = action?.owner
	if(!QDELETED(user))
		to_chat(user, span_notice("Хватка рассеяна. Уже начатый удар расходует заряд."))
	return TRUE

/obj/item/melee/touch_attack/mansus_fist
	name = "Mansus Grasp"
	desc = "Искажает пространство вокруг ладони. Хватка наносит ушибы, истощает и сбивает с ног. Изученные знания добавляют эффекты вашего пути. Касание руны трансмутации стирает её, касание разлома исследует его при кодексе в инвентаре; заряд не тратится."
	icon = 'modular_bluemoon/icons/obj/heretic_oldpath_items.dmi'
	icon_state = "mansus_grasp"
	item_state = "mansus"
	catchphrase = "T'IESA SIE'KTI VISATA"
	var/grasp_in_progress = FALSE
	COOLDOWN_DECLARE(rejected_grasp_log)

/obj/item/melee/touch_attack/mansus_fist/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	if(QDELETED(src) || QDELETED(user) || QDELETED(target) || grasp_in_progress || charges <= 0 || target == user)
		return
	if(!proximity_flag)
		if(ranged_grasp(target, user, click_parameters) && !QDELETED(src))
			charges--
			charges_check()
		return
	// Эффекты знаний могут уступить выполнение до расходования руки.
	grasp_in_progress = TRUE
	var/use_charge = try_grasp(target, user, proximity_flag, click_parameters)
	if(QDELETED(src))
		return
	if(use_charge)
		return ..()
	grasp_in_progress = FALSE

/// Ремесло по вещам и полу идёт молча: заклинание звучит только при касании живого.
/obj/item/melee/touch_attack/mansus_fist/speaks_on(atom/target)
	return isliving(target)

/obj/item/melee/touch_attack/mansus_fist/charges_check()
	if(QDELETED(src))
		return
	return ..()

/obj/item/melee/touch_attack/mansus_fist/proc/try_grasp(atom/target, mob/user, proximity_flag, click_parameters)
	var/datum/antagonist/heretic/heretic = user.mind?.has_antag_datum(/datum/antagonist/heretic)
	if(!heretic)
		qdel(src)
		return
	if(istype(target, /obj/effect/eldritch))
		INVOKE_ASYNC(target, TYPE_PROC_REF(/obj/effect/eldritch, erase_by), user, src)
		return FALSE
	var/obj/effect/reality_smash/rift = heretic_rift_at(target, user)
	if(rift)
		rift.touch_by(user)
		return FALSE
	if(isliving(target))
		var/mob/living/victim = target
		if(victim.alerts["antag_training_safe"])
			to_chat(user, span_notice("Цель в безопасном центре: урон и оглушение отключены. Перейдите на боевую площадку. Заряд хватки сохранён."))
			reject_grasp(victim, user, "Безопасный центр полигона; заряд сохранён.")
			return FALSE
		if(heretic_mansus_ally(user, victim))
			reject_grasp(victim, user, "Союзник Мансуса; заряд сохранён.")
			return
		var/datum/protection = heretic_magic_ward(user, victim)
		if(protection)
			to_chat(user, span_warning("Защита от магии отталкивает хватку."))
			victim.balloon_alert(user, "защита от магии")
			reject_grasp(victim, user, "Защита от магии ([protection.type]); заряд потрачен.")
			return TRUE
	var/use_charge = FALSE
	var/failure_reason
	var/grasp_sound = 'sound/items/welder.ogg'
	var/grasp_visual
	if(isliving(target))
		var/mob/living/victim = target
		if(victim.stat != DEAD)
			use_charge = TRUE
			var/brute_before = victim.getBruteLoss()
			var/stamina_before = victim.getStaminaLoss()
			victim.adjustBruteLoss(10)
			if(iscarbon(victim))
				victim.Stun(1 SECONDS)
				victim.Knockdown(2 SECONDS)
				victim.adjustStaminaLoss(60)
				victim.apply_status_effect(/datum/status_effect/heretic_grasp_hold, user)
			log_combat(user, victim, "поражает хваткой Мансуса", addition = "базовый урон: [victim.getBruteLoss() - brute_before] ушибов, [victim.getStaminaLoss() - stamina_before] выносливости")
			heretic.hint_hunt_claim(user, victim)
	var/list/knowledge = heretic.get_all_knowledge()
	for(var/knowledge_type in knowledge)
		if(QDELETED(src) || QDELETED(user) || QDELETED(target))
			break
		var/datum/eldritch_knowledge/entry = knowledge[knowledge_type]
		if(entry.grasp_visual)
			grasp_visual = entry.grasp_visual
			grasp_sound = entry.grasp_sound
			catchphrase = entry.grasp_catchphrase || initial(catchphrase)
		entry.grasp_failure_reason = null
		if(entry.on_mansus_grasp(target, user, proximity_flag, click_parameters))
			use_charge = TRUE
		else if(!QDELETED(entry) && entry.grasp_failure_reason)
			failure_reason = entry.grasp_failure_reason
	if(use_charge && !QDELETED(src) && !QDELETED(user))
		if(isliving(target))
			playsound(user, grasp_sound, 60, TRUE)
		else
			playsound(user, grasp_sound, 25, TRUE, extrarange = SILENCED_SOUND_EXTRARANGE)
		if(grasp_visual && !QDELETED(target))
			new grasp_visual(get_turf(target))
	else if(!use_charge && !QDELETED(src) && !QDELETED(user) && !QDELETED(target))
		if(failure_reason)
			to_chat(user, span_warning("[failure_reason] Заряд хватки сохранён."))
		reject_grasp(target, user, "[failure_reason || "Цель не приняла ни одного эффекта."] Заряд сохранён.")
	return use_charge

/obj/item/melee/touch_attack/mansus_fist/proc/ranged_grasp(atom/target, mob/user, click_parameters)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/list/knowledge = heretic?.get_all_knowledge()
	for(var/knowledge_type in knowledge)
		var/datum/eldritch_knowledge/entry = knowledge[knowledge_type]
		if(entry.on_mansus_grasp_ranged(target, user, click_parameters))
			return TRUE
	return FALSE

/obj/item/melee/touch_attack/mansus_fist/proc/reject_grasp(atom/target, mob/user, reason)
	if(!COOLDOWN_FINISHED(src, rejected_grasp_log))
		return
	COOLDOWN_START(src, rejected_grasp_log, 5 SECONDS)
	user.log_message("не поражает хваткой Мансуса [key_name(target)]: [reason]", LOG_ATTACK)

/obj/effect/proc_holder/spell/self/heretic_summon
	action_icon = 'icons/obj/eldritch.dmi'
	action_background_icon_state = "bg_ecult"
	charge_max = 100
	clothes_req = FALSE
	var/obj/item/summon_type // istype
	var/missing_item_hint
	var/summon_sound = 'modular_bluemoon/sound/heretic/book_summon.ogg'
	var/hide_sound = 'modular_bluemoon/sound/heretic/book_hide.ogg'

/obj/effect/proc_holder/spell/self/heretic_summon/heart
	name = "Призвать живое сердце"
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "living_heart"
	summon_type = /obj/item/living_heart
	summon_sound = HERETIC_HEART_SUMMON_SFX
	hide_sound = HERETIC_HEART_HIDE_SFX

/obj/effect/proc_holder/spell/self/heretic_summon/book
	name = "Призвать кодекс"
	desc = "Достаёт кодекс в руку из-за завесы, из вашей сумки или кармана и сразу открывает его. Кодекс, который уже в руке, прячется за завесу. Если руки заняты, призванная книга ляжет в карман или рюкзак. Потерянный личный кодекс возвращается после 20 секунд неподвижности, из шкафа или брошенной сумки - после 60 секунд. Работает и под щитом разума: в кодексе можно изучить «Разум за завесой»."
	summary = "Достаёт кодекс в руку и открывает его; кодекс в руке прячет за завесу."
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "heretic_codex"
	summon_type = /obj/item/forbidden_book
	heretic_ignores_mindshield = TRUE
	var/recovery_in_progress = FALSE
	var/recovery_time = 20 SECONDS
	var/container_recovery_time = 1 MINUTES
	var/recovery_failure
	var/last_notice

/obj/effect/proc_holder/spell/self/heretic_summon/book/can_cast(mob/user, skipcharge, silent)
	return heretic_check(user, !recovery_in_progress, silent, "Возвращение кодекса уже началось. Не двигайтесь.") && ..()

/obj/effect/proc_holder/spell/self/heretic_summon/book/hide_item(obj/item/item, datum/antagonist/heretic/heretic)
	. = ..()
	if(!heretic.personal_codex?.resolve())
		heretic.personal_codex = WEAKREF(item)

/obj/effect/proc_holder/spell/self/heretic_summon/book/announce_hidden(obj/item/item, mob/living/user)
	notify(user, "Кодекс спрятан за завесой - нажмите ещё раз, чтобы достать.")

/obj/effect/proc_holder/spell/self/heretic_summon/book/summon_item(obj/item/item, mob/living/carbon/human/user)
	. = ..()
	if(!.)
		return
	if(!user.is_holding(item))
		notify(user, "Руки заняты, поэтому кодекс теперь [carried_place(item, user)]. Освободите руку и нажмите «Призвать кодекс» ещё раз.")
		return
	open_in_hand(item, user)

/obj/effect/proc_holder/spell/self/heretic_summon/book/take_carried_item(obj/item/item, mob/living/user, datum/antagonist/heretic/heretic)
	var/place = carried_place(item, user)
	if(!length(user.get_empty_held_indexes()))
		heretic_revert_cast(user, "Кодекс [place], но обе руки заняты. Освободите руку и нажмите ещё раз.")
		return
	if(item.loc == user && !user.temporarilyRemoveItemFromInventory(item))
		heretic_revert_cast(user, "Кодекс [place] не снимается. Достаньте его вручную.")
		return
	if(!user.put_in_hands(item))
		heretic_revert_cast(user, "Кодекс [place] не удалось взять в руку.")
		return
	if(summon_sound)
		playsound(user, summon_sound, 60, TRUE, -SOUND_RANGE+2, SOUND_FALLOFF_EXPONENT*4, falloff_distance = 0)
	open_in_hand(item, user)

/obj/effect/proc_holder/spell/self/heretic_summon/book/proc/open_in_hand(obj/item/item, mob/living/user)
	notify(user, "Кодекс в руке - используйте его (Z), чтобы открыть.")
	if(user.client)
		item.ui_interact(user)

/obj/effect/proc_holder/spell/self/heretic_summon/book/proc/carried_place(obj/item/item, mob/living/user)
	var/atom/container = item.loc
	while(container && container.loc != user && container != user)
		container = container.loc
	if(!ishuman(user) || !container)
		return "при вас"
	var/mob/living/carbon/human/human_user = user
	if(container == user)
		if(item == human_user.l_store || item == human_user.r_store)
			return "в кармане"
		if(item == human_user.belt)
			return "на поясе"
		return "на вас"
	if(container == human_user.back)
		return "в рюкзаке"
	if(container == human_user.l_store || container == human_user.r_store)
		return "в кармане, в [container.name]"
	if(container == human_user.belt)
		return "на поясе, в [container.name]"
	return "в [container.name]"

/obj/effect/proc_holder/spell/self/heretic_summon/book/proc/notify(mob/living/user, text)
	last_notice = text
	to_chat(user, span_notice(text))

/obj/effect/proc_holder/spell/self/heretic_summon/book/proc/recovery_allowed(mob/living/user, datum/antagonist/heretic/heretic, datum/weakref/original_ref)
	recovery_failure = null
	if(QDELETED(user) || QDELETED(heretic) || heretic.role_removed || IS_HERETIC(user) != heretic || heretic.owner?.current != user || heretic_incapacitated(user) || !isturf(user.loc) || !(src in user.mind.spell_list) || heretic.personal_codex != original_ref)
		recovery_failure = "Для возвращения кодекса нужно оставаться в сознании, в своём теле и вне контейнера."
		return FALSE
	var/obj/item/forbidden_book/book = original_ref?.resolve()
	if(!book)
		return TRUE
	if(GLOB.heretic_ritual_reservations[book])
		recovery_failure = "Кодекс занят незавершённым обрядом. Завершите или отмените этот обряд."
		return FALSE
	if(isturf(book.loc))
		return TRUE
	var/atom/container = book.loc
	while(container && !isturf(container))
		if(ismob(container))
			recovery_failure = "Кодекс находится в инвентаре существа. Для возвращения книгу нужно освободить и положить на пол."
			return FALSE
		container = container.loc
	return TRUE

/obj/effect/proc_holder/spell/self/heretic_summon/book/recover_missing_item(mob/living/user, datum/antagonist/heretic/heretic)
	if(recovery_in_progress)
		return TRUE
	var/datum/weakref/original_ref = heretic.personal_codex
	if(!recovery_allowed(user, heretic, original_ref))
		heretic_revert_cast(user, "[recovery_failure] Запасной кодекс можно изготовить на уже начерченной руне из библии, человеческой кожи, ручки и пары глаз.")
		return TRUE
	recovery_in_progress = TRUE
	var/obj/item/forbidden_book/locked_book = original_ref?.resolve()
	var/atom/movable/container = locked_book && !isturf(locked_book.loc) ? get_atom_on_turf(locked_book) : null
	var/delay = container ? container_recovery_time : recovery_time
	if(container)
		to_chat(user, span_notice("Кодекс заперт в [container]. Мансус вытянет его оттуда: не двигайтесь [DisplayTimeText(delay)]."))
	else
		to_chat(user, span_notice("Вы зовёте личный кодекс. Не двигайтесь [DisplayTimeText(delay)]."))
	var/completed = do_after(user, delay, target = user, timed_action_flags = IGNORE_HELD_ITEM | IGNORE_INCAPACITATED, extra_checks = CALLBACK(src, PROC_REF(recovery_allowed), user, heretic, original_ref))
	if(QDELETED(src))
		return TRUE
	recovery_in_progress = FALSE
	if(!completed || !recovery_allowed(user, heretic, original_ref))
		heretic_revert_cast(user, "Возвращение кодекса прервано: [recovery_failure || "вы сошли с места."]")
		return TRUE
	var/obj/item/forbidden_book/book = original_ref?.resolve()
	if(book && !isturf(book.loc))
		var/atom/movable/holder = get_atom_on_turf(book)
		holder.visible_message(span_warning("Из [holder] сыплется пепел: что-то внутри рассыпалось."))
	if(!book)
		var/datum/heretic_path/path = GLOB.heretic_paths[heretic.selected_path]
		var/book_type = path?.book_type || /obj/item/forbidden_book
		book = new book_type(null)
		heretic.personal_codex = WEAKREF(book)
	hide_item(book, heretic)
	if(summon_item(book, user))
		heretic.summon_items -= book
		heretic.on_codex_summoned()
		to_chat(user, span_notice("Личный кодекс вернулся. Знания сохранены."))
	else
		to_chat(user, span_notice("Кодекс ждёт за завесой. Освободите руку и призовите его снова."))
	log_game("[key_name(user)] возвращает личный кодекс в [AREACOORD(user)].")
	return TRUE

/obj/effect/proc_holder/spell/self/heretic_summon/can_cast(mob/user, skipcharge, silent)
	. = ..()
	if(!.)
		return
	if(heretic_incapacitated(user))
		if(!silent)
			to_chat(user, span_warning("Вы не можете этого сделать в нынешнем состоянии!"))
		return FALSE

/obj/effect/proc_holder/spell/self/heretic_summon/cast(list/targets, mob/user)
	. = ..()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!heretic) // Такого быть не должно, но вдруг
		heretic_revert_cast(user)
		return
	var/obj/item/I
	for(var/obj/item/candidate in heretic.summon_items)
		if(can_summon_item(candidate, user))
			I = candidate
			break
	if(I)
		if(summon_item(I, user))
			heretic.summon_items -= I
			if(istype(I, /obj/item/forbidden_book))
				heretic.on_codex_summoned()
		else
			heretic_revert_cast(user, "Не удалось призвать предмет!")
		return

	for(var/obj/item/candidate in user.held_items)
		if(can_summon_item(candidate, user))
			stash_item(candidate, user, heretic)
			return
	for(var/obj/item/candidate in user.GetAllContents(summon_type))
		if(can_summon_item(candidate, user))
			take_carried_item(candidate, user, heretic)
			return
	var/list/nearby = list()
	nearby |= user.loc?.contents
	var/turf/user_turf = get_turf(user)
	if(user_turf != user.loc)
		nearby |= user_turf?.contents
	for(var/obj/item/candidate in nearby)
		if(can_summon_item(candidate, user))
			stash_item(candidate, user, heretic)
			return
	if(recover_missing_item(user, heretic))
		return

	heretic_revert_cast(user, missing_item_hint || "Вы не ощущаете [initial(summon_type.name)] ни поблизости, ни за завесой.")

/obj/effect/proc_holder/spell/self/heretic_summon/proc/can_summon_item(obj/item/item, mob/user)
	return !QDELETED(item) && istype(item, summon_type) && !GLOB.heretic_ritual_reservations[item]

/obj/effect/proc_holder/spell/self/heretic_summon/proc/recover_missing_item(mob/living/user, datum/antagonist/heretic/heretic)
	return FALSE

/obj/effect/proc_holder/spell/self/heretic_summon/proc/take_carried_item(obj/item/item, mob/living/user, datum/antagonist/heretic/heretic)
	stash_item(item, user, heretic)

/obj/effect/proc_holder/spell/self/heretic_summon/proc/stash_item(obj/item/item, mob/living/user, datum/antagonist/heretic/heretic)
	hide_item(item, heretic)
	announce_hidden(item, user)

/obj/effect/proc_holder/spell/self/heretic_summon/proc/announce_hidden(obj/item/item, mob/living/user)
	return

/obj/effect/proc_holder/spell/self/heretic_summon/proc/hide_item(obj/item/I, datum/antagonist/heretic/heretic)
	var/mob/living/M = heretic.owner.current
	if(hide_sound)
		playsound(M, hide_sound, 60, TRUE, -SOUND_RANGE+2, SOUND_FALLOFF_EXPONENT*4, falloff_distance = 0)
	var/obj/old_loc = I.loc
	// Да, это магия, клей тут не поможет
	if(ismob(I.loc))
		var/mob/living/Mob = I.loc
		Mob.transferItemToLoc(I, null, TRUE)
	else
		I.moveToNullspace()
	heretic.summon_items += I
	if(istype(old_loc) && old_loc.GetComponent(/datum/component/storage) && (!ismob(old_loc.loc) || (old_loc in M?.GetAllContents())))
		SEND_SIGNAL(old_loc, COMSIG_TRY_STORAGE_SHOW, M)

/obj/effect/proc_holder/spell/self/heretic_summon/proc/summon_item(obj/item/I, mob/living/carbon/human/user)
	if(!istype(user))
		return
	if(summon_sound)
		playsound(user, summon_sound, 60, TRUE, -SOUND_RANGE+2, SOUND_FALLOFF_EXPONENT*4, falloff_distance = 0)
	if(user.put_in_hands(I))
		return TRUE

	var/static/list/slots = list(
		"left pocket" = ITEM_SLOT_LPOCKET,
		"right pocket" = ITEM_SLOT_RPOCKET,
		"backpack" = ITEM_SLOT_BACKPACK
	)

	var/where = user.equip_in_one_of_slots(I, slots, qdel_on_fail = FALSE, critical = TRUE)
	if(where == "backpack")
		SEND_SIGNAL(user.back, COMSIG_TRY_STORAGE_SHOW, user)
	if(!where)
		I.moveToNullspace()
	return where

/obj/effect/proc_holder/spell/aoe_turf/rust_conversion
	heretic_stun_check = TRUE
	name = "Буйное разрастание"
	desc = "Покройте ржавчиной поверхности вокруг себя."
	summary = "Ржавчина на полах и стенах в 6 клетках вокруг вас."
	school = "transmutation"
	charge_max = 300 //twice as long as mansus grasp
	clothes_req = FALSE
	invocation = "PLI'STI MINO DOMI'KA"
	invocation_type = "whisper"
	range = 6
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "corrode"
	action_background_icon_state = "bg_ecult"

/obj/effect/proc_holder/spell/aoe_turf/rust_conversion/cast(list/targets, mob/user = usr)
	playsound(user, pick(GLOB.heretic_rust_root_sounds), 75, TRUE)
	var/changed_surfaces = 0
	for(var/turf/T in targets)
		///What we want is the 3 tiles around the user and the tile under him to be rusted, so min(dist,1)-1 causes us to get 0 for these tiles, rest of the tiles are based on chance
		var/chance = 100 - (max(get_dist(T,user),1)-1)*100/(range+1)
		if(!prob(chance))
			continue
		var/previous_type = T.type
		var/surface_x = T.x
		var/surface_y = T.y
		var/surface_z = T.z
		T.rust_heretic_act()
		var/turf/changed = locate(surface_x, surface_y, surface_z)
		if(changed.type == previous_type)
			continue
		changed_surfaces++
		if(get_dist(changed, user) <= 3)
			new /obj/effect/temp_visual/heretic_oldpath/rust(changed)
	log_game("[key_name(user)] применяет [name]: изменено поверхностей [changed_surfaces]/[length(targets)] в [AREACOORD(user)].")
	if(!changed_surfaces)
		user.balloon_alert(user, "нет новых поверхностей")

/obj/effect/proc_holder/spell/aoe_turf/rust_conversion/small
	name = "Обращение ржавчины"
	desc = "Покройте ржавчиной поверхности вокруг себя."
	summary = "Ржавчина на полах и стенах в 4 клетках вокруг вас."
	range = 4

/obj/effect/proc_holder/spell/pointed/blood_siphon
	heretic_stun_check = TRUE
	name = "Кровавый сифон"
	desc = "Вытяните кровь из выбранного врага: нанесите 20 ушибов и вылечите столько же себе. Каждая ваша рана с вероятностью 50% перейдёт на соответствующую конечность цели."
	summary = "Наносит врагу в 6 клетках 20 ушибов и снимает с вас столько же; часть ваших ран переходит к нему."
	school = "evocation"
	charge_max = 150
	clothes_req = FALSE
	invocation = "FL'MS O'ET'RN'ITY"
	invocation_type = "whisper"
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "blood_siphon"
	action_background_icon_state = "bg_ecult"
	range = 6

/obj/effect/proc_holder/spell/pointed/blood_siphon/cast(list/targets, mob/user)
	if(!length(targets) || !can_target(targets[1], user, TRUE))
		heretic_revert_cast(user)
		return
	if(!heretic_can_affect(user, targets[1]))
		return
	var/mob/living/victim = targets[1]
	playsound(user, HERETIC_SIPHON_SFX, 65, TRUE)
	victim.Beam(user, icon_state = "siphon_vein", icon = 'modular_bluemoon/icons/obj/heretic_effects.dmi', time = 10)
	new /obj/effect/temp_visual/heretic_oldpath/flesh(get_turf(victim))
	new /obj/effect/temp_visual/heretic_oldpath/flesh/mend(get_turf(user))
	victim.adjustBruteLoss(20)
	var/mob/living/living_user = user
	heretic_heal_damage(living_user, 20)
	if(!iscarbon(user) || !iscarbon(victim))
		return
	var/mob/living/carbon/carbon_user = user
	var/mob/living/carbon/carbon_victim = victim
	for(var/obj/item/bodypart/limb as anything in carbon_user.bodyparts)
		var/obj/item/bodypart/target_limb = locate(limb.type) in carbon_victim.bodyparts
		if(!target_limb)
			continue
		for(var/datum/wound/wound as anything in limb.wounds?.Copy())
			if(prob(50))
				wound.remove_wound()
				wound.apply_wound(target_limb)
	if(!carbon_victim.get_blood_id() || !carbon_user.get_blood_id())
		return
	var/transferred_blood = min(20, max(0, carbon_victim.blood_volume))
	carbon_victim.blood_volume -= transferred_blood
	if(carbon_user.blood_volume < BLOOD_VOLUME_MAXIMUM)
		carbon_user.adjust_integration_blood(min(transferred_blood, BLOOD_VOLUME_MAXIMUM - carbon_user.blood_volume))

/obj/effect/proc_holder/spell/pointed/blood_siphon/can_target(atom/target, mob/user, silent)
	return ..() && heretic_can_affect(user, target, chargecost = 0)

/obj/effect/proc_holder/spell/aimed/rust_wave
	heretic_stun_check = TRUE
	name = "Длань покровителя"
	desc = "Выпустите заряд ржавчины на 15 клеток: первый на пути получает 30 отравления, а закрытый мех на 3 секунды замирает - не ходит, не поворачивается и не стреляет. За зарядом местами ржавеет полоса шириной до 5 клеток. Защита от магии гасит заряд. Перезарядка 35 секунд."
	summary = "Заряд ржавчины на 15 клеток: 30 отравления, мех замирает на 3 секунды."
	projectile_type = /obj/item/projectile/magic/spell/rust_wave
	charge_max = 350
	clothes_req = FALSE
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	base_icon_state = "rust_wave"
	action_icon_state = "rust_wave"
	action_background_icon_state = "bg_ecult"
	sound = HERETIC_RUST_PATRON_CAST_SOUND
	active_msg = "Вы протягиваете руку, готовясь выпустить волну ржавчины."
	deactive_msg = "Вы позволяете собранной силе угаснуть."
	invocation = "RUD'ZI VAR'ZTAS"
	invocation_type = "whisper"

/obj/item/projectile/magic/spell/rust_wave
	name = "rust bolt"
	icon = 'modular_bluemoon/icons/obj/heretic_effects.dmi'
	icon_state = "rust_bolt"
	damage = 30
	damage_type = TOX
	nodamage = 0
	hitsound = HERETIC_RUST_PATRON_HIT_SOUND
	range = 15

/obj/item/projectile/magic/spell/rust_wave/prehit_pierce(atom/target)
	if(!isliving(target))
		return ..()
	var/mob/living/victim = target
	if(heretic_magic_ward(firer, victim))
		victim.visible_message(span_warning("Заряд ржавчины рассыпается хлопьями, едва коснувшись [victim]."))
		return PROJECTILE_DELETE_WITHOUT_HITTING
	return ..()

/obj/item/projectile/magic/spell/rust_wave/on_hit(atom/target, blocked = FALSE, pierce_hit)
	. = ..()
	if(ismecha(target))
		var/obj/vehicle/sealed/mecha/mech = target
		mech.heretic_patron_jam(firer)

/obj/item/projectile/magic/spell/rust_wave/Moved(atom/OldLoc, Dir)
	. = ..()
	var/list/turflist = list()
	var/turf/T1
	turflist += get_turf(src)
	T1 = get_step(src,turn(dir,90))
	turflist += T1
	turflist += get_step(T1,turn(dir,90))
	T1 = get_step(src,turn(dir,-90))
	turflist += T1
	turflist += get_step(T1,turn(dir,-90))
	for(var/X in turflist)
		if(!X || prob(25))
			continue
		var/turf/T = X
		T.rust_heretic_act()

/obj/effect/proc_holder/spell/aimed/rust_wave/short
	name = "Малая длань покровителя"
	desc = "Выпустите заряд ржавчины на 7 клеток: первый на пути получает 30 отравления, а закрытый мех на 3 секунды замирает. За зарядом местами ржавеет полоса шириной до 5 клеток. Защита от магии гасит заряд. Перезарядка 35 секунд."
	summary = "Заряд ржавчины на 7 клеток: 30 отравления, мех замирает на 3 секунды."
	projectile_type = /obj/item/projectile/magic/spell/rust_wave/short

/obj/item/projectile/magic/spell/rust_wave/short
	range = 7

/obj/effect/proc_holder/spell/pointed/cleave
	heretic_stun_check = TRUE
	name = "Рассечение"
	desc = "Нанесите 20 ушибов выбранному живому существу и врагам в одной клетке от него; людям ещё резаная рана и кровотечение."
	summary = "20 ушибов цели и врагам рядом, людям ещё рана и кровотечение."
	school = "transmutation"
	charge_max = 350
	clothes_req = FALSE
	invocation = "PLES'TI VI'RIBUS"
	invocation_type = "whisper"
	range = 7
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "cleave"
	action_background_icon_state = "bg_ecult"

/obj/effect/proc_holder/spell/pointed/cleave/cast(list/targets, mob/user)
	if(!length(targets) || !can_target(targets[1], user))
		heretic_revert_cast(user, heretic_failure_reason || "Выберите живое существо.")
		return FALSE
	var/attempted_hit = FALSE
	for(var/mob/living/victim in view(1, targets[1]))
		if(victim.stat == DEAD || victim == user || heretic_mansus_ally(user, victim))
			continue
		attempted_hit = TRUE
		if(!heretic_can_affect(user, victim))
			continue
		var/mob/living/carbon/human/person = victim
		if(istype(person) && length(person.bodyparts))
			var/obj/item/bodypart/limb = pick(person.bodyparts)
			var/datum/wound/slash/moderate/wound = new
			wound.apply_wound(limb)
			limb.generic_bleedstacks += 3
		victim.adjustBruteLoss(20)
		new /obj/effect/temp_visual/cleave(victim.drop_location())
	if(!attempted_hit)
		heretic_revert_cast(user, "В месте удара не осталось живых противников.")

/obj/effect/proc_holder/spell/pointed/cleave/can_target(atom/target, mob/user, silent)
	. = ..()
	if(!.)
		return FALSE
	if(!heretic_check(user, isliving(target), silent, "Рассечение режет живых существ: укажите саму цель, а не предмет или пол."))
		return FALSE
	var/mob/living/victim = target
	return heretic_check(user, victim.stat != DEAD, silent, "Мёртвых Рассечение не режет.")

/obj/effect/proc_holder/spell/pointed/cleave/long
	charge_max = 650

/obj/effect/proc_holder/spell/targeted/touch/mad_touch
	heretic_stun_check = TRUE
	name = "Касание безумия"
	desc = "Коснитесь врага: падение на 3 секунды, 20 секунд спутанных шагов и фобия на 5 минут. Ваш гуль, мертвец или ползун в 3 клетках вцепится в цель и продержит её до 10 секунд. Перезарядка 45 секунд. У Ловчего слуга бросается с 5 клеток и держит до 14 секунд, а перезарядка 35 секунд."
	summary = "Касание валит на 3 секунды, а слуга рядом держит цель до 10 секунд."
	hand_path = /obj/item/melee/touch_attack/mad_touch
	school = "evocation"
	charge_max = HERETIC_FLESH_MADNESS_COOLDOWN
	clothes_req = FALSE
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "mad_touch"
	action_background_icon_state = "bg_ecult"

/obj/item/melee/touch_attack/mad_touch
	name = "Touch of Madness"
	desc = "Зловещая аура, от которой трескается чужой рассудок."
	icon = 'modular_bluemoon/icons/obj/heretic_oldpath_items.dmi'
	icon_state = "mad_touch"
	item_state = "madness"
	catchphrase = "SUNA'IKINTI PROTA"

/obj/item/melee/touch_attack/mad_touch/afterattack(atom/target, mob/user, proximity_flag, click_parameters)

	if(!proximity_flag || target == user)
		return
	if(ishuman(target))
		var/mob/living/carbon/human/tar = target
		if(tar.check_magic_resistance())
			tar.visible_message(span_danger("Заклинание отскакивает от [target]!"), span_danger("Заклинание отскакивает от вас!"))
			return ..()

	if(iscarbon(target))
		playsound(user, 'modular_bluemoon/sound/heretic/flesh_madness.ogg', 60, TRUE)
		var/mob/living/carbon/C = target
		C.Knockdown(HERETIC_FLESH_MADNESS_KNOCKDOWN)
		C.confused = max(C.confused, HERETIC_FLESH_MADNESS_CONFUSION)
		C.apply_status_effect(/datum/status_effect/heretic_flesh_phobia)
		heretic_flesh_madness_fx(C)
		C.visible_message(span_danger("[user] касается [C], и над головой [C] вспыхивает пурпурный надлом безумия!"), span_userdanger("Касание [user] надламывает рассудок: перед глазами вспыхивает пурпур, пол уходит из-под ног!"), ignored_mobs = user)
		to_chat(user, span_warning("На [target.name] наложено проклятие!"))
		SEND_SIGNAL(target, COMSIG_ADD_MOOD_EVENT, "gates_of_mansus", /datum/mood_event/gates_of_mansus)
		var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
		var/datum/eldritch_knowledge/base_flesh/flesh = heretic?.get_knowledge(/datum/eldritch_knowledge/base_flesh)
		flesh?.start_latch(user, C)
		return ..()

/obj/effect/proc_holder/spell/targeted/touch/grasp_of_decay
	heretic_stun_check = TRUE
	name = "Хватка распада"
	desc = "Подготовьте руку и коснитесь врага или, стоя на ржавом полу, укажите его на виду до 7 клеток: через 0,8 секунды цепь подтащит его к вам, ржавя путь. Цель падает на 2 секунды и 20 секунд гниёт: ушибы, головокружение, органы. Цепь рвётся, если вы сошли с ржавчины (с Подковой можно стоять вплотную к ней) или цель скрылась из виду; пристёгнутую или удерживаемую товарищем цель она не сдёрнет, а через пропасть, лаву и провал на нижний уровень не протащит - рывок кончится у края. Защита от магии гасит хватку. Перезарядка 2 минуты."
	summary = "Цепь с ржавчины тянет врага из 7 клеток к вам: 2 секунды на полу и 20 секунд распада."
	hand_path = /obj/item/melee/touch_attack/grasp_of_decay
	school = "evocation"
	charge_max = HERETIC_RUST_CHAIN_COOLDOWN
	clothes_req = FALSE
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "rust_grasp_chain"
	action_background_icon_state = "bg_ecult"

/obj/item/melee/touch_attack/grasp_of_decay
	name = "Grasp of Decay"
	desc = "Ржавая гниющая ладонь, разлагающая чужую плоть изнутри. Коснитесь врага или, стоя на ржавом полу, укажите его издалека: цепь подтащит его к вам."
	icon = 'modular_bluemoon/icons/obj/heretic_rust_fx.dmi'
	icon_state = "decay_grasp"
	item_state = "decay_grasp"
	lefthand_file = 'modular_bluemoon/icons/obj/heretic_rust_fx_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/obj/heretic_rust_fx_righthand.dmi'
	catchphrase = "SKILI'EDUONIS"

/obj/item/melee/touch_attack/grasp_of_decay/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	if(target == user || chain_target)
		return
	if(!proximity_flag)
		start_chain(target, user)
		return
	if(!iscarbon(target))
		if(isliving(target))
			to_chat(user, span_warning("Распад берёт только людей и других существ из плоти и крови. Хватка сохранена."))
		return
	var/mob/living/carbon/victim = target
	if(heretic_mansus_ally(user, victim))
		to_chat(user, span_warning("Распад не тронет своих. Хватка сохранена."))
		return
	if(victim.alerts["antag_training_safe"])
		to_chat(user, span_notice("Цель в безопасном центре полигона. Хватка сохранена."))
		return
	if(!heretic_can_affect(user, target))
		return ..()
	playsound(user, 'modular_bluemoon/sound/heretic/rust_decay.ogg', 70, TRUE)
	new /obj/effect/temp_visual/heretic_oldpath/rust(get_turf(victim))
	victim.Knockdown(HERETIC_RUST_CHAIN_KNOCKDOWN)
	victim.apply_status_effect(/datum/status_effect/corrosion_curse/lesser)
	log_combat(user, victim, "коснулся хваткой распада")
	return ..()

/obj/effect/proc_holder/spell/pointed/nightwatchers_rite
	heretic_stun_check = TRUE
	name = "Обряд ночного дозора"
	desc = "Выпустите 5 расходящихся потоков огня в выбранном направлении."
	summary = "5 потоков огня веером на 15 клеток: 8 ожогов и поджог."
	school = "transmutation"
	invocation = "IGNIS'INTI"
	invocation_type = "whisper"
	charge_max = 300
	range = 15
	clothes_req = FALSE
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "flames"
	action_background_icon_state = "bg_ecult"

/obj/effect/proc_holder/spell/pointed/nightwatchers_rite/cast(list/targets, mob/user)
	playsound(user, 'modular_bluemoon/sound/heretic/ash_rite.ogg', 80, TRUE)
	var/list/magic_checks = list()
	for(var/X in targets)
		var/T
		T = line_target(-25, range, X, user)
		INVOKE_ASYNC(src, PROC_REF(fire_line), user, T, magic_checks)
		T = line_target(10, range, X, user)
		INVOKE_ASYNC(src, PROC_REF(fire_line), user, T, magic_checks)
		T = line_target(0, range, X, user)
		INVOKE_ASYNC(src, PROC_REF(fire_line), user, T, magic_checks)
		T = line_target(-10, range, X, user)
		INVOKE_ASYNC(src, PROC_REF(fire_line), user, T, magic_checks)
		T = line_target(25, range, X, user)
		INVOKE_ASYNC(src, PROC_REF(fire_line), user, T, magic_checks)
	return ..()

/obj/effect/proc_holder/spell/pointed/nightwatchers_rite/proc/line_target(offset, range, atom/at , atom/user)
	if(!at)
		return
	var/angle = ATAN2(at.x - user.x, at.y - user.y) + offset
	var/turf/T = get_turf(user)
	for(var/i in 1 to range)
		var/turf/check = locate(user.x + cos(angle) * i, user.y + sin(angle) * i, user.z)
		if(!check)
			break
		T = check
	return (getline(user, T) - get_turf(user))

/obj/effect/proc_holder/spell/pointed/nightwatchers_rite/proc/fire_line(atom/source, list/turfs, list/magic_checks = list())
	var/list/hit_list = list()
	for(var/turf/T in turfs)
		if(QDELETED(src) || QDELETED(source) || istype(T, /turf/closed))
			break

		for(var/mob/living/L in T.contents)
			if(L in hit_list)
				continue
			hit_list += L
			if(!(L in magic_checks))
				magic_checks[L] = heretic_can_affect(source, L)
			if(!magic_checks[L])
				continue
			L.adjustFireLoss(8)
			L.adjust_fire_stacks(1)
			L.IgniteMob()

		new /obj/effect/temp_visual/heretic_ash_flame(T)
		T.hotspot_expose(700,50,1)
		// deals damage to mechs
		for(var/obj/vehicle/sealed/mecha/M in T.contents)
			if(M in hit_list)
				continue
			hit_list += M
			M.take_damage(45, BURN, MELEE, 1)
		sleep(1.5)

/obj/effect/proc_holder/spell/targeted/shapeshift/eldritch
	name = "Сменить облик"
	desc = "Примите облик мыши, корги, карпа, секбота, лисы или кошки и пользуйтесь его природными способностями. Выбор делается один раз."
	invocation_type = "none"
	clothes_req = FALSE
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "flesh_shapeshift"
	action_background_icon_state = "bg_ecult"
	sound = 'modular_bluemoon/sound/heretic/common/shapeshift.ogg'
	possible_shapes = list(/mob/living/simple_animal/mouse,\
		/mob/living/simple_animal/pet/dog/corgi,\
		/mob/living/simple_animal/hostile/carp,\
		/mob/living/simple_animal/bot/secbot,\
		/mob/living/simple_animal/pet/fox,\
		/mob/living/simple_animal/pet/cat )

/obj/effect/proc_holder/spell/targeted/emplosion/eldritch
	name = "Энергетический импульс"
	desc = "Визг сшитой плоти бьёт электромагнитным импульсом по технике в 4 клетках вокруг выбранной цели."
	invocation_type = "none"
	clothes_req = FALSE
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "flesh_emp"
	action_background_icon_state = "bg_ecult"
	range = -1
	include_user = TRUE
	charge_max = 300
	range = 14
	sound = 'modular_bluemoon/sound/heretic/flesh_screech.ogg'

/obj/effect/proc_holder/spell/aoe_turf/fire_cascade
	name = "Огненный каскад"
	desc = "Выпустите расширяющуюся волну пламени: она поджигает врагов и наносит 15 ожогов."
	summary = "Огненная волна на 8 клеток: 15 ожогов и поджог."
	school = "transmutation"
	charge_max = 300 //twice as long as mansus grasp
	clothes_req = FALSE
	invocation = "IGNIS'SAVARIN"
	invocation_type = "whisper"
	range = 8
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "fire_ring"
	action_background_icon_state = "bg_ecult"

/obj/effect/proc_holder/spell/aoe_turf/fire_cascade/cast(list/targets, mob/user = usr)
	INVOKE_ASYNC(src, PROC_REF(fire_cascade), user,range)

/obj/effect/proc_holder/spell/aoe_turf/fire_cascade/proc/fire_cascade(atom/centre,max_range)
	var/turf/origin = get_turf(centre)
	cascade_opening(origin, centre)
	for(var/radius in 1 to max_range)
		if(QDELETED(src) || QDELETED(centre))
			return
		for(var/turf/open/floor/floor in heretic_field_view(radius, origin))
			if(get_dist(origin, floor) != radius)
				continue
			new /obj/effect/temp_visual/heretic_ash_flame(floor)
			floor.hotspot_expose(700, 50, TRUE)
			for(var/mob/living/victim in floor)
				if(!heretic_can_affect(centre, victim))
					continue
				victim.adjustFireLoss(15)
				victim.adjust_fire_stacks(1)
				victim.IgniteMob()
		sleep(0.3 SECONDS)

/obj/effect/proc_holder/spell/aoe_turf/fire_cascade/proc/cascade_opening(turf/origin, atom/centre)
	playsound(origin, 'modular_bluemoon/sound/heretic/ash_burst.ogg', 75, TRUE)

/obj/effect/proc_holder/spell/aoe_turf/fire_cascade/big
	desc = "Выпустите волну пламени на 10 клеток вокруг себя: она поджигает врагов и наносит им 15 ожогов. Перезарядка 30 секунд."
	summary = "Огненная волна на 10 клеток: 15 ожогов и поджог."
	range = HERETIC_ASH_CASCADE_RANGE

/obj/effect/proc_holder/spell/targeted/telepathy/eldritch
	name = "Телепатия"
	desc = "Мысленно передайте сообщение выбранному существу в 7 клетках."
	invocation = ""
	invocation_type = "whisper"
	clothes_req = FALSE
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "flesh_telepathy"
	action_background_icon_state = "bg_ecult"

/obj/effect/proc_holder/spell/targeted/fire_sworn
	name = "Клятва огня"
	desc = "60 секунд вокруг вас горит кольцо огня: оно поджигает врагов на соседних клетках и непрерывно их обжигает. Перезарядка 2 минуты."
	summary = "60 секунд кольцо огня жжёт врагов рядом с вами."
	invocation = "IGNIS'AISTRA'LISTRE"
	invocation_type = "whisper"
	clothes_req = FALSE
	action_background_icon_state = "bg_ecult"
	range = -1
	include_user = TRUE
	charge_max = HERETIC_ASH_FIRE_SWORN_COOLDOWN
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "fire_oath"
	///how long it lasts
	var/duration = HERETIC_ASH_FIRE_SWORN_DURATION
	///who casted it right now
	var/mob/current_user
	///Determines if you get the fire ring effect
	var/has_fire_ring = FALSE
	var/obj/effect/abstract/heretic_fire_ring/ring_visual
	COOLDOWN_DECLARE(flame_visual_cooldown)

/obj/effect/proc_holder/spell/targeted/fire_sworn/cast(list/targets, mob/user)
	. = ..()
	current_user = user
	has_fire_ring = TRUE
	drop_ring_visual()
	ring_visual = new(null)
	user.add_vis_on_floor(ring_visual)
	playsound(user, HERETIC_ASH_OATH_SOUND, 60, TRUE)
	START_PROCESSING(SSfastprocess, src)
	addtimer(CALLBACK(src, PROC_REF(remove), user), duration, TIMER_OVERRIDE|TIMER_UNIQUE)

/obj/effect/proc_holder/spell/targeted/fire_sworn/proc/remove()
	has_fire_ring = FALSE
	current_user = null
	drop_ring_visual()

/obj/effect/proc_holder/spell/targeted/fire_sworn/proc/drop_ring_visual()
	ring_visual?.fade_out()
	ring_visual = null

/obj/effect/proc_holder/spell/targeted/fire_sworn/Destroy()
	QDEL_NULL(ring_visual)
	current_user = null
	return ..()

/obj/effect/proc_holder/spell/targeted/fire_sworn/process()
	. = ..()
	if(!has_fire_ring || QDELETED(current_user) || current_user.stat == DEAD || !IS_HERETIC(current_user))
		has_fire_ring = FALSE
		current_user = null
		drop_ring_visual()
		return
	// Действующее кольцо обрабатывается и после завершения перезарядки.
	. = null
	var/show_flames = COOLDOWN_FINISHED(src, flame_visual_cooldown)
	if(show_flames)
		COOLDOWN_START(src, flame_visual_cooldown, 0.6 SECONDS)
	for(var/turf/open/floor/floor in range(1, current_user))
		if(show_flames)
			new /obj/effect/temp_visual/heretic_ash_flame(floor)
		floor.hotspot_expose(700, 50, TRUE)
		for(var/mob/living/victim in floor)
			if(!heretic_can_affect(current_user, victim, chargecost = 0))
				continue
			victim.adjust_fire_stacks(1)
			victim.IgniteMob()
			victim.adjustFireLoss(2)

/obj/effect/proc_holder/spell/targeted/worm_contract
	name = "Сжаться"
	desc = "Стяните сегменты своего тела на одну клетку."
	invocation_type = "none"
	clothes_req = FALSE
	action_background_icon_state = "bg_ecult"
	range = -1
	include_user = TRUE
	charge_max = 300
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "worm_contract"

/obj/effect/proc_holder/spell/targeted/worm_contract/cast(list/targets, mob/user)
	. = ..()
	if(!istype(user,/mob/living/simple_animal/hostile/eldritch/armsy))
		to_chat(user, span_userdanger("Вы напрягаете мышцы, но ничего не происходит..."))
		return
	var/mob/living/simple_animal/hostile/eldritch/armsy/armsy = user
	armsy.contract_next_chain_into_single_tile()

/obj/effect/temp_visual/cleave
	icon = 'modular_bluemoon/icons/obj/heretic_feedback.dmi'
	icon_state = "cleave"
	duration = 12

/obj/effect/temp_visual/eldritch_smoke
	icon = 'modular_bluemoon/icons/obj/heretic_feedback.dmi'
	icon_state = "blade_shatter"
	duration = 9
	randomdir = FALSE

/obj/effect/proc_holder/spell/targeted/fiery_rebirth
	heretic_stun_check = TRUE
	name = "Возрождение ночного дозорного"
	desc = "Погасите огонь на себе и вытяните жар из горящих врагов в пределах 4 клеток, но не больше чем из четырёх (с Палом - из пяти). Каждый получает 15 ожогов и восстанавливает вам по 10 ушибов и ожогов."
	summary = "Гасит огонь на вас и лечит, вытягивая жар из горящих врагов в 4 клетках, до 4 врагов за раз."
	invocation = "PETHRO'MINO'IGNI"
	invocation_type = "whisper"
	clothes_req = FALSE
	action_background_icon_state = "bg_ecult"
	range = -1
	include_user = TRUE
	charge_max = 600
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "smoke"

/// Горящие враги в 4 клетках, из которых можно вытянуть жар, не больше четырёх.
/obj/effect/proc_holder/spell/targeted/fiery_rebirth/proc/drainable_victims(mob/user, notify = TRUE)
	. = list()
	for(var/mob/living/victim in view(4, user))
		if(!victim.on_fire || victim.stat == DEAD || victim == user || heretic_mansus_ally(user, victim))
			continue
		if(!heretic_can_affect(user, victim, chargecost = 0, notify = notify))
			continue
		. += victim
		if(length(.) >= (heretic_subpath_of(user) == HERETIC_SUBPATH_ASH_PYRE ? HERETIC_ASH_PYRE_REBIRTH_TARGETS : 4))
			return

/// Без огня шёпот заклинания не звучит впустую.
/obj/effect/proc_holder/spell/targeted/fiery_rebirth/can_cast(mob/user, skipcharge, silent)
	if(!..())
		return FALSE
	var/mob/living/living_user = user
	return heretic_check(user, living_user.on_fire || length(drainable_victims(user, notify = FALSE)), silent, "Рядом нет доступного пламени, из которого можно вытянуть жар.")

/obj/effect/proc_holder/spell/targeted/fiery_rebirth/cast(list/targets, mob/user)
	var/mob/living/living_user = user
	var/was_on_fire = living_user.on_fire
	living_user.ExtinguishMob()
	var/victims_drained = 0
	for(var/mob/living/victim as anything in drainable_victims(user))
		victim.adjustFireLoss(15)
		heretic_ash_drain(victim, living_user)
		victims_drained++
	if(!was_on_fire && !victims_drained)
		heretic_revert_cast(user, "Рядом нет доступного пламени, из которого можно вытянуть жар.")
		return
	heretic_heal_damage(living_user, 10 * victims_drained, 10 * victims_drained)
	heretic_ash_rebirth_flare(living_user)
	playsound(user, 'modular_bluemoon/sound/heretic/ash_rebirth.ogg', 60, TRUE)

/obj/effect/proc_holder/spell/pointed/manse_link
	name = "Связь Мансуса"
	desc = "Соедините разумы сквозь Мансус. Выбранные участники смогут обмениваться сообщениями на любом расстоянии."
	school = "transmutation"
	charge_max = 300
	clothes_req = FALSE
	invocation = "SUSEI' METO MIN'TIS"
	invocation_type = "whisper"
	range = 12
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "mansus_link"
	action_background_icon_state = "bg_ecult"

/obj/effect/proc_holder/spell/pointed/manse_link/can_target(atom/target, mob/user, silent)
	if(!isliving(target))
		return FALSE
	return TRUE

/obj/effect/proc_holder/spell/pointed/manse_link/cast(list/targets, mob/user)
	var/mob/living/simple_animal/hostile/eldritch/raw_prophet/originator = user

	var/mob/living/target = targets[1]

	to_chat(originator, span_notice("Вы начинаете связывать разум [target] со своим..."))
	to_chat(target, span_warning("Что-то тянет ваш разум... соединяет его с чужим... вплетает в саму ткань реальности..."))
	if(!do_after(originator, 6 SECONDS, target))
		return
	if(!originator.link_mob(target))
		to_chat(originator, span_warning("Не удаётся связать разум [target] со своим..."))
		to_chat(target, span_warning("Чужое присутствие покидает ваш разум."))
		return
	to_chat(originator, span_notice("Разум [target] присоединился к вашей связи Мансуса!"))


/datum/action/innate/mansus_speech
	name = "Связь Мансуса"
	desc = "Отправьте мысленное сообщение всем участникам вашей связи Мансуса."
	button_icon_state = "mansus_speech"
	icon_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	background_icon_state = "bg_ecult"
	var/mob/living/simple_animal/hostile/eldritch/raw_prophet/originator

/datum/action/innate/mansus_speech/New(_originator)
	. = ..()
	originator = _originator

/datum/action/innate/mansus_speech/Activate()
	var/mob/living/living_owner = owner
	if(!originator?.linked_mobs[living_owner])
		CRASH("Uh oh the mansus link got somehow activated without it being linked to a raw prophet or the mob not being in a list of mobs that should be able to do it.")

	var/message = sanitize(tgui_input_text(usr, "Сообщение:", "Телепатия Мансуса", trim_input = FALSE))

	if(QDELETED(living_owner))
		return

	if(!originator?.linked_mobs[living_owner])
		to_chat(living_owner, span_warning("Связь оборвалась..."))
		Remove(living_owner)
		return
	if(message)
		var/msg = "<i><font color=#568b00>\[Связь Мансуса\] <b>[living_owner]:</b> [message]</font></i>"
		log_directed_talk(living_owner, originator, msg, LOG_SAY, "Mansus Link")
		for(var/mob/recipient as anything in originator.linked_mobs)
			if(recipient.training_origin == living_owner.training_origin)
				to_chat(recipient, msg)

		for(var/mob/dead_mob as anything in GLOB.dead_mob_list)
			if(isobserver(dead_mob) ? !antag_training_observer_hears(dead_mob, living_owner) : dead_mob.training_origin != living_owner.training_origin)
				continue
			var/link = FOLLOW_LINK(dead_mob, living_owner)
			to_chat(dead_mob, "[link] [msg]")

/obj/effect/proc_holder/spell/pointed/trigger/blind/eldritch
	name = "Ослепление"
	desc = "Ненадолго ослепляет выбранную цель в 10 клетках."
	message = "<span class='notice'>Глаза пронзает боль!</span>"
	active_msg = "Вы готовитесь ослепить цель..."
	deactive_msg = "Вы опускаете взгляд."
	range = 10
	invocation = "AK'LIS"
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "flesh_blind"
	action_background_icon_state = "bg_ecult"

/obj/effect/proc_holder/spell/pointed/trigger/mute/eldritch
	name = "Безмолвие"
	desc = "Сила Мансуса лишает выбранную цель голоса на тридцать секунд."
	summary = "Цель немеет на 30 секунд."
	school = "transmutation"
	charge_max = 1800
	clothes_req = FALSE
	invocation = "VIS'TIEK TAVO'LIZUVIS"
	invocation_type = "whisper"
	message = "<span class='userdanger'>Невидимая сила словно удерживает ваш язык!</span>"
	starting_spells = list("/obj/effect/proc_holder/spell/targeted/genetic/mute")
	ranged_mousepointer = 'icons/effects/mouse_pointers/mute_target.dmi'
	action_background_icon_state = "bg_ecult"
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "mute"
	active_msg = "Вы готовитесь лишить цель голоса..."

/obj/effect/proc_holder/spell/targeted/genetic/mute
	name = "Безмолвие"
	mutations = list(MUT_MUTE)
	duration = 30 SECONDS
	charge_max = 1200 // needs to be higher than the duration or it'll be permanent
	sound = 'modular_bluemoon/sound/heretic/common/mute_cast.ogg'

/obj/effect/proc_holder/spell/pointed/trigger/mute/can_target(atom/target, mob/user, silent)
	. = ..()
	if(!.)
		return FALSE
	if(!isliving(target))
		if(!silent)
			to_chat(user, span_warning("Лишить голоса можно только живое существо!"))
		return FALSE
	return TRUE


/obj/effect/temp_visual/dir_setting/entropic
	icon = 'modular_bluemoon/icons/obj/heretic_plume.dmi'
	icon_state = "entropic_plume"
	duration = 1.6 SECONDS

/// Холст 160x128 нарисован на юг и поворачивается вокруг своего центра, поэтому смещения у сторон разные.
/obj/effect/temp_visual/dir_setting/entropic/setDir(dir)
	. = ..()
	switch(dir)
		if(NORTH)
			pixel_x = -64
			pixel_y = 8
			transform = matrix(180, MATRIX_ROTATE)
		if(SOUTH)
			pixel_x = -64
			pixel_y = -104
		if(EAST)
			pixel_x = -8
			pixel_y = -48
			transform = matrix(-90, MATRIX_ROTATE)
		if(WEST)
			pixel_x = -120
			pixel_y = -48
			transform = matrix(90, MATRIX_ROTATE)

/obj/effect/temp_visual/glowing_rune
	icon = 'modular_bluemoon/icons/obj/heretic_oldpath_items.dmi'
	icon_state = "small_rune_1"
	duration = 1 MINUTES
	layer = LOW_SIGIL_LAYER
	/// Стейты small_rune_1..N в heretic_oldpath_items.dmi.
	var/rune_variants = 12

/obj/effect/temp_visual/glowing_rune/Initialize(mapload)
	. = ..()
	pixel_y = rand(-6,6)
	pixel_x = rand(-6,6)
	icon_state = "small_rune_[rand(1, rune_variants)]"
	update_icon()

/obj/effect/proc_holder/spell/cone/staggered/entropic_plume
	heretic_stun_check = TRUE
	name = "Энтропийное облако"
	desc = "Выпустите облако, которое ослепляет врагов, сводит их с ума и разъедает коррозией. Вдали ослепление сильнее, а коррозия слабее."
	summary = "Конус ржавчины: врагов слепит, сводит с ума и разъедает коррозией."
	school = "illusion"
	invocation = "RU'KAS NU'DYTI"
	invocation_type = "whisper"
	clothes_req = FALSE
	action_background_icon_state = "bg_ecult"
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "entropic_plume"
	charge_max = 300
	cone_levels = 5
	respect_density = TRUE
	sound = HERETIC_RUST_PLUME_SOUND

/obj/effect/proc_holder/spell/cone/staggered/entropic_plume/playMagSound()
	playsound(get_turf(usr), sound, 60, TRUE)

/obj/effect/proc_holder/spell/cone/staggered/entropic_plume/cast(list/targets,mob/user = usr)
	. = ..()
	new /obj/effect/temp_visual/dir_setting/entropic(get_step(user,user.dir), user.dir)

/obj/effect/proc_holder/spell/cone/staggered/entropic_plume/do_turf_cone_effect(turf/target_turf, level)
	. = ..()
	target_turf.rust_heretic_act()

/obj/effect/proc_holder/spell/cone/staggered/entropic_plume/do_mob_cone_effect(mob/living/victim, level)
	. = ..()
	if(IS_HERETIC(victim) || IS_HERETIC_MONSTER(victim) || victim.check_magic_resistance())
		return
	victim.apply_status_effect(STATUS_EFFECT_AMOK)
	victim.apply_status_effect(STATUS_EFFECT_CLOUDSTRUCK, (level*10))
	heretic_corrosion(victim, 2 * max(1, cone_levels + 1 - level))

/obj/effect/proc_holder/spell/cone/staggered/entropic_plume/calculate_cone_shape(current_level)
	if(current_level == cone_levels)
		return 5
	else if(current_level == cone_levels-1)
		return 3
	else
		return 2

/obj/effect/proc_holder/spell/targeted/shed_human_form
	name = "Сбросить облик"
	desc = "Смените человеческий облик на форму Повелителя Ночи или обратно. Убитый червь выбрасывает вас человеком, и облик вернётся только через 2 минуты. Превращение с шансом 1 к 4 травмирует мозг людям в 9 клетках; защита от магии и шапочка из фольги спасают."
	summary = "Превращает вас в червя и обратно; поедая трупы головой, червь лечится и растёт."
	invocation_type = "shout"
	invocation = "РЕАЛЬНОСТЬ, РАЗВЕРНИСЬ!"
	clothes_req = FALSE
	action_background_icon_state = "bg_ecult"
	range = -1
	include_user = TRUE
	charge_max = 10 SECONDS
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "worm_ascend"
	var/segment_length = 10

/obj/effect/proc_holder/spell/targeted/shed_human_form/cast(list/targets, mob/user)
	. = ..()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/final_eldritch/flesh_final/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/final_eldritch/flesh_final)
	if(!knowledge?.finished || !isturf(user.loc))
		return
	var/mob/living/target = user
	var/mob/living/mob_inside = locate() in target.contents - target

	if(!mob_inside)
		var/human_look = target.appearance
		var/mob/living/simple_animal/hostile/eldritch/armsy/prime/outside = new(user.loc, !length(knowledge.shed_form_health), segment_length)
		outside.allow_pulling = TRUE
		var/mob/living/simple_animal/hostile/eldritch/armsy/previous
		var/index = 0
		for(var/saved_health in knowledge.shed_form_health)
			var/mob/living/simple_animal/hostile/eldritch/armsy/segment = outside
			if(previous)
				segment = new /mob/living/simple_animal/hostile/eldritch/armsy/prime(user.loc, FALSE)
				segment.front = previous
				previous.back = segment
				segment.icon_state = segment.mid_phases[index % length(segment.mid_phases) + 1]
				segment.icon_living = segment.icon_state
			segment.adjustBruteLoss(max(0, segment.maxHealth - saved_health))
			previous = segment
			index++
		if(previous?.front)
			previous.icon_state = "armsy_end"
			previous.icon_living = previous.icon_state
		target.mind.transfer_to(outside, TRUE)
		target.forceMove(outside)
		target.apply_status_effect(STATUS_EFFECT_STASIS,STASIS_ASCENSION_EFFECT)
		for(var/mob/living/carbon/human/humie in view(9,outside)-target)
			if(!heretic_can_affect(user, humie, chargecost = 0, tinfoil = TRUE))
				continue
			SEND_SIGNAL(humie, COMSIG_ADD_MOOD_EVENT, "gates_of_mansus", /datum/mood_event/gates_of_mansus)
			///They see the very reality uncoil before their eyes.
			if(prob(25))
				var/trauma = pick(subtypesof(BRAIN_TRAUMA_MILD) + subtypesof(BRAIN_TRAUMA_SEVERE))
				humie.gain_trauma(new trauma(), TRAUMA_RESILIENCE_LOBOTOMY)
		GLOB.heretic_sky.event(knowledge)
		heretic_flesh_shed_fx(outside, human_look)
		return

	if(iscarbon(mob_inside) && istype(target, /mob/living/simple_animal/hostile/eldritch/armsy/prime))
		var/mob/living/simple_animal/hostile/eldritch/armsy/prime/armsy = target
		var/list/worm_shape = armsy.flesh_shape()
		if(mob_inside.remove_status_effect(STATUS_EFFECT_STASIS,STASIS_ASCENSION_EFFECT))
			mob_inside.forceMove(armsy.loc)
		armsy.mind.transfer_to(mob_inside, TRUE)
		qdel(armsy)
		heretic_flesh_expel_fx(mob_inside, worm_shape)
		return

/obj/effect/proc_holder/spell/pointed/void_blink
	heretic_stun_check = TRUE
	usable_while_grabbed = TRUE
	name = "Пустотный сдвиг"
	desc = "Переместитесь на открытую клетку в поле зрения в 3–7 клетках от вас; щелчок ближе переносит по той же линии на 3 клетки. Враги возле точек выхода и входа получают 20 ушибов и замедляются на 4 секунды. Работает в чужой хватке, но до вознесения не под оглушением. На ЦентКоме и в других зонах без телепортации не работает."
	summary = "Прыжок на 3-7 клеток: удар и замедление врагам у входа и выхода."
	invocation_type = "whisper"
	invocation = "PAS'VEIK"
	clothes_req = FALSE
	range = HERETIC_VOID_BLINK_RANGE
	action_background_icon_state = "bg_ecult"
	charge_max = 300
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "voidblink"
	selection_type = "range"
	active_msg = "Укажите свободную клетку в поле зрения не дальше 7 клеток: ближе 3 сдвиг всё равно перенесёт на 3 клетки по той же линии."
	deactive_msg = "Вы отпускаете пустоту."

/// Щелчок ближе предела переносит по той же линии на минимальную дальность.
/obj/effect/proc_holder/spell/pointed/void_blink/proc/blink_destination(mob/user, atom/target)
	var/turf/origin = get_turf(user)
	var/turf/clicked = get_turf(target)
	if(!origin || !clicked || clicked.z != origin.z)
		return clicked
	var/distance = get_dist(origin, clicked)
	if(!distance || distance >= HERETIC_VOID_BLINK_MIN_RANGE)
		return clicked
	var/scale = HERETIC_VOID_BLINK_MIN_RANGE / distance
	return locate(origin.x + round((clicked.x - origin.x) * scale, 1), origin.y + round((clicked.y - origin.y) * scale, 1), origin.z)

/obj/effect/proc_holder/spell/pointed/void_blink/can_target(atom/target, mob/user, silent)
	if(!..())
		return FALSE
	var/turf/destination = blink_destination(user, target)
	if(!heretic_check(user, destination && user.z == destination.z, silent, "Укажите клетку на своём уровне."))
		return FALSE
	if(!heretic_check(user, get_dist(user, destination) >= HERETIC_VOID_BLINK_MIN_RANGE, silent, "Укажите клетку в стороне от себя: сдвиг переносит на [HERETIC_VOID_BLINK_MIN_RANGE]–[HERETIC_VOID_BLINK_RANGE] клеток."))
		return FALSE
	var/extended = destination != get_turf(target) ? " Ближе [HERETIC_VOID_BLINK_MIN_RANGE] клеток сдвиг переносит дальше по той же линии, а там пути нет." : ""
	if(!heretic_check(user, destination in view(HERETIC_VOID_BLINK_RANGE, user), silent, "Укажите видимую клетку не дальше [HERETIC_VOID_BLINK_RANGE] клеток.[extended]"))
		return FALSE
	if(!heretic_check(user, isopenturf(destination) && !is_blocked_turf(destination, TRUE), silent, "Точка выхода должна быть свободным полом без преград.[extended]"))
		return FALSE
	var/lock = heretic_void_teleport_lock(user, destination, user)
	return heretic_check(user, !lock, silent, lock)

/obj/effect/proc_holder/spell/pointed/void_blink/cast(list/targets, mob/user)
	if(!length(targets) || !can_target(targets[1], user, TRUE))
		heretic_revert_cast(user)
		return
	var/turf/departure = get_turf(user)
	var/turf/destination = blink_destination(user, targets[1])
	if(!do_teleport(user, destination, channel = TELEPORT_CHANNEL_MAGIC))
		heretic_revert_cast(user, "Пространство здесь закреплено: телепортация не работает.")
		return
	playsound(departure, HERETIC_VOID_BLINK_OUT_SFX, 80, TRUE)
	playsound(destination, HERETIC_VOID_BLINK_IN_SFX, 80, TRUE)
	new /obj/effect/temp_visual/voidin(departure)
	new /obj/effect/temp_visual/voidout(destination)
	new /obj/effect/temp_visual/heretic_oldpath/void(departure)
	new /obj/effect/temp_visual/heretic_oldpath/void(destination)
	var/list/victims = list()
	for(var/mob/living/victim in heretic_field_view(1, departure))
		victims |= victim
	for(var/mob/living/victim in heretic_field_view(1, destination))
		victims |= victim
	for(var/mob/living/victim as anything in victims)
		if(heretic_can_affect(user, victim))
			victim.adjustBruteLoss(HERETIC_VOID_BLINK_DAMAGE)
			victim.apply_status_effect(/datum/status_effect/heretic_void_chill)

/obj/effect/temp_visual/voidin
	icon = 'modular_bluemoon/icons/obj/heretic_void.dmi'
	icon_state = "void_blink_in"
	duration = 6
	pixel_x = -32
	pixel_y = -32

/obj/effect/temp_visual/voidout
	icon = 'modular_bluemoon/icons/obj/heretic_void.dmi'
	icon_state = "void_blink_out"
	duration = 6
	pixel_x = -32
	pixel_y = -32

/obj/effect/proc_holder/spell/targeted/void_pull
	heretic_stun_check = TRUE
	name = "Притяжение пустоты"
	desc = "Притяните видимых врагов в пределах трёх клеток на два шага к себе и замедлите на 4 секунды. Те, кто уже стоит вплотную, получают 20 ушибов и падают на 2 секунды. Буран тянет с четырёх клеток."
	summary = "Тянет к вам врагов в 3 клетках, а тех, кто стоит вплотную, валит с ног."
	invocation_type = "whisper"
	invocation = "VISA'GALIS TRAUK'IMAS"
	clothes_req = FALSE
	action_background_icon_state = "bg_ecult"
	range = -1
	include_user = TRUE
	charge_max = 400
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "voidpull"

/obj/effect/proc_holder/spell/targeted/void_pull/cast(list/targets, mob/user)
	playsound(user, HERETIC_VOID_PULL_SOUND, 55, TRUE)
	new /obj/effect/temp_visual/voidin(user.drop_location())
	var/reach = heretic_subpath_of(user) == HERETIC_SUBPATH_VOID_BLIZZARD ? HERETIC_VOID_BLIZZARD_PULL_RANGE : 3
	for(var/mob/living/victim in view(reach, user))
		if(!isturf(victim.loc) || victim.anchored || victim.buckled || !heretic_can_affect(user, victim))
			continue
		victim.apply_status_effect(/datum/status_effect/heretic_void_chill)
		if(get_turf(victim) != get_turf(user))
			var/turf/departure = get_turf(victim)
			departure.Beam(get_turf(user), icon_state = "slingbeam", icon = 'modular_bluemoon/icons/obj/heretic_shadows.dmi', time = 0.8 SECONDS, maxdistance = 4, beam_type = /obj/effect/ebeam/heretic_void)
		if(get_dist(user, victim) <= 1)
			victim.adjustBruteLoss(20)
			victim.AdjustKnockdown(2 SECONDS)
			victim.AdjustParalyzed(0.5 SECONDS)
		for(var/i in 1 to 2)
			if(get_dist(user, victim) <= 1)
				break
			step_towards(victim, user)

/obj/effect/proc_holder/spell/pointed/boogie_woogie
	heretic_stun_check = TRUE
	name = "Аплодисменты пустоты"
	desc = "Хлопните в ладоши и поменяйтесь местами с выбранной целью в 15 клетках. После успешного обмена враждебная цель замедляется на 4 секунды. Перезарядка 30 секунд. На ЦентКоме и в других зонах без телепортации не работает. Вальс: нажмите на себя, чтобы менять местами двух других - укажите первого, затем за 20 секунд второго, пока оба на виду."
	summary = "Обмен местами с живым существом в поле зрения раз в 30 секунд."
	school = "transmutation"
	charge_max = HERETIC_VOID_APPLAUSE_COOLDOWN
	clothes_req = FALSE
	invocation_type = "none"
	range = HERETIC_VOID_APPLAUSE_RANGE
	message = "Мир вокруг вас внезапно меняется!"
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "void_applause"
	action_background_icon_state = "bg_ecult"
	self_castable = TRUE
	/// Вальс: обмен двух других вместо себя с целью.
	var/swap_others = FALSE
	var/datum/weakref/first_partner

/obj/effect/proc_holder/spell/pointed/boogie_woogie/cast(list/targets, mob/user)
	if(!length(targets) || !can_target(targets[1], user, TRUE))
		heretic_revert_cast(user)
		return
	if(heretic_subpath_of(user) == HERETIC_SUBPATH_VOID_WALTZ && waltz_cast(targets[1], user))
		return
	var/mob/living/victim = targets[1]
	var/turf/victim_turf = get_turf(victim)
	var/turf/user_turf = get_turf(user)
	if(!do_teleport(victim, user_turf, channel = TELEPORT_CHANNEL_MAGIC))
		heretic_revert_cast(user, "Пространство здесь закреплено: телепортация не работает.")
		return
	if(!do_teleport(user, victim_turf, channel = TELEPORT_CHANNEL_MAGIC))
		do_teleport(victim, victim_turf, channel = TELEPORT_CHANNEL_MAGIC)
		heretic_revert_cast(user, "Пространство здесь закреплено: телепортация не работает.")
		return
	user.emote("clap1")
	playsound(user, HERETIC_VOID_APPLAUSE_SOUND, 60, TRUE)
	playsound(victim, HERETIC_VOID_APPLAUSE_SOUND, 40, TRUE)
	new /obj/effect/temp_visual/heretic_void_swap(user_turf)
	new /obj/effect/temp_visual/heretic_void_swap(victim_turf)
	if(heretic_can_affect(user, victim, chargecost = 0))
		victim.apply_status_effect(/datum/status_effect/heretic_void_chill)

/obj/effect/proc_holder/spell/pointed/boogie_woogie/can_target(atom/target, mob/user, silent)
	if(!..())
		return FALSE
	if(target == user && heretic_subpath_of(user) == HERETIC_SUBPATH_VOID_WALTZ)
		return TRUE
	if(!heretic_check(user, isliving(target) && target != user, silent, "Выберите другое живое существо."))
		return FALSE
	var/mob/living/victim = target
	if(!heretic_check(user, victim.stat != DEAD, silent, "С мёртвым телом обмен не работает."))
		return FALSE
	if(!heretic_check(user, isturf(victim.loc) && isturf(user.loc), silent, "Вы и цель должны стоять на полу, а не в контейнере."))
		return FALSE
	if(!heretic_check(user, !victim.anchored && !victim.buckled, silent, "Цель закреплена или пристёгнута."))
		return FALSE
	if(!heretic_check(user, !victim.check_magic_resistance(chargecost = 0), silent, "Цель защищена от магии."))
		return FALSE
	if(!heretic_check(user, !is_blocked_turf(get_turf(victim), TRUE) && !is_blocked_turf(get_turf(user), TRUE), silent, "Одну из клеток занимает преграда."))
		return FALSE
	var/lock = heretic_void_teleport_lock(user, get_turf(victim), user) || heretic_void_teleport_lock(victim, get_turf(user), user)
	return heretic_check(user, !lock, silent, lock)

/obj/effect/proc_holder/spell/aoe_turf/domain_expansion
	heretic_stun_check = TRUE
	name = "Бесконечная пустота"
	desc = "После 3 секунд сосредоточения создайте домен 7×7 на 20 секунд. Он замедляет врагов и ставит им Метки Пустоты, союзники проходят свободно."
	summary = "Домен 7×7 на 20 секунд: замедление и Метки Пустоты врагам."
	charge_max = 60 SECONDS
	clothes_req = FALSE
	invocation_type = "none"
	range = 0
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "void_domain_expand"
	action_background_icon_state = "bg_ecult"
	var/obj/effect/domain_expansion/active_domain

/obj/effect/proc_holder/spell/aoe_turf/domain_expansion/cast(list/targets, mob/user = usr)
	var/obj/effect/temp_visual/heretic_void_gather/gather = new(get_turf(user))
	var/completed = do_mob(user, user, 3 SECONDS)
	if(!completed || QDELETED(src) || !IS_HERETIC(user))
		gather.dissolve()
		if(!QDELETED(src))
			heretic_revert_cast(user, "Сосредоточение прервано: 3 секунды нужно стоять на месте, не получая оглушения.")
		return
	QDEL_NULL(active_domain)
	user.emote("clap1")
	playsound(user, HERETIC_VOID_DOMAIN_SOUND, 75, TRUE)
	active_domain = new(get_turf(user), 3, 20 SECONDS, list(user))
	RegisterSignal(active_domain, COMSIG_PARENT_QDELETING, PROC_REF(on_domain_deleted))

/obj/effect/proc_holder/spell/aoe_turf/domain_expansion/proc/on_domain_deleted(datum/source)
	SIGNAL_HANDLER
	UnregisterSignal(source, COMSIG_PARENT_QDELETING)
	if(active_domain == source)
		active_domain = null

/obj/effect/proc_holder/spell/aoe_turf/domain_expansion/Destroy()
	QDEL_NULL(active_domain)
	return ..()
