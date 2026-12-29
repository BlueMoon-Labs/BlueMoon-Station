// Раса слаймов, перенесённая из WhiteMoon-Station.

/datum/species/jelly/roundstartslime/get_species_description()
	return list(
		"Слаймы появились в результате многолетних ксенобиологических экспериментов Нанотрейзен. Их текучее тело по строению напоминает одну большую клетку. Слаймы чувствительны к холоду, а токсины помогают им восстановиться.",
		"Вместо крови у слаймов циркулирует желе. Оно позволяет отращивать утраченные конечности. При нехватке желе слайм начинает расходовать собственные конечности, пока не останется лишь ядро. Вдыхая плазму, слайм восполняет запасы желе.",
	)

/datum/species/jelly/roundstartslime/get_species_lore()
	return list(
		"В секторе C7 учёные Нанотрейзен наделили разумом выращенных в лаборатории слаймов. С тех пор небольшие общины слаймов появились по всей Вселенной, хотя большинство по-прежнему связано с корпорацией.",
		"Простые органы слайма сосредоточены в центре тела. Тело слайма податливо и не имеет единого облика, однако полностью сойти за представителя другого вида им трудно.",
		"Для общения слаймы придумали сложный язык жестов и танцев. Они меняют очертания тела и подсвечивают мембрану изнутри благодаря биолюминесценции. Известны случаи, когда человек буквально растворялся в слайме и сам становился слаймом, сохраняя разум. Некоторые исследователи Нанотрейзен добровольно прошли через это превращение.",
	)

// --- Ядро слайма ---

/obj/item/organ/brain/slime
	name = "core"
	ru_name = "ядро"
	ru_name_capital = "Ядро"
	desc = "Центральное ядро слайма, по сути его «экстракт», из которого образуются цитоплазма, мембрана и органеллы. Возможно, это ещё и митохондрия?"
	zone = BODY_ZONE_CHEST
	icon = 'modular_bluemoon/icons/obj/slime_surgery.dmi'
	icon_state = "slime_core"
	/// Визуальный эффект, когда тело слайма растекается после смерти.
	var/obj/effect/death_melt_type = /obj/effect/temp_visual/wizard/out
	/// Цвет ядра слайма, по умолчанию белый.
	var/core_color = COLOR_WHITE
	/// Ядро уже было выброшено из тела после смерти.
	var/core_ejected = FALSE
	/// Микросхема GPS в ядре активна.
	var/gps_active = FALSE
	throw_range = 9
	throw_speed = 0.5
	resistance_flags = INDESTRUCTIBLE | FIRE_PROOF | LAVA_PROOF | UNACIDABLE | ACID_PROOF | FREEZE_PROOF

/obj/item/organ/brain/slime/Initialize(mapload)
	. = ..()
	colorize()

/obj/item/organ/brain/slime/Insert(mob/living/carbon/C, special = 0, no_id_transfer = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(!.)
		return
	name = "core"
	colorize()
	core_ejected = FALSE
	RegisterSignal(C, COMSIG_LIVING_DEATH, PROC_REF(on_slime_death))

/obj/item/organ/brain/slime/Remove(special = FALSE, no_id_transfer = FALSE)
	var/mob/living/carbon/old_owner = owner
	if(old_owner)
		UnregisterSignal(old_owner, COMSIG_LIVING_DEATH)
	return ..()

/obj/item/organ/brain/slime/examine(mob/user)
	. = ..()
	if(gps_active)
		. += span_notice("Из центра ядра медленно пульсирует тусклый свет: микросхема передаёт исходящий сигнал.")
		. += span_red("Вы, вероятно, могли бы его заглушить.")
	. += span_hypnophrase("Вы помните: если залить невоплощённое ядро плазмой, оно отрастит новое тело.")

/// Окрашивает ядро в цвет тела слайма.
/obj/item/organ/brain/slime/proc/colorize()
	if(owner && isjellyperson(owner))
		var/mob/living/carbon/human/H = owner
		if(H.dna?.features["mcolor"])
			core_color = "#[H.dna.features["mcolor"]]"
			add_atom_colour(core_color, FIXED_COLOUR_PRIORITY)

/obj/item/organ/brain/slime/attack_self(mob/living/user)
	if(!gps_active)
		return
	user.visible_message(
		span_warning("[user] начинает с усилием вонзать руку в ядро слайма! Слизь разлетается вокруг!"),
		span_notice("Вы вонзаете руку в ядро, нащупывая самый плотный участок! Рука покрывается слизью."),
		span_notice("Вы слышите непристойное чавканье."),
	)
	playsound(user, 'sound/effects/blobattack.ogg', 80, TRUE)
	if(!do_after(user, 30 SECONDS, src))
		user.visible_message(
			span_warning("Рука [user] выскальзывает из ядра прежде, чем [user.p_they()] успевает что-либо повредить!"),
			span_warning("Рука выскальзывает из мягкого ядра раньше, чем вы находите его самый плотный участок."),
			span_notice("Вы слышите громкий шлепок."),
		)
		return
	if(QDELETED(src) || !gps_active)
		return
	user.visible_message(
		span_warning("[user] с хрустом что-то сжимает глубоко в ядре слайма! Свечение постепенно угасает..."),
		span_notice("Вы находите самый плотный участок и раздавливаете его в ладони. Мигающий огонёк в ядре постепенно гаснет."),
		span_notice("Вы слышите влажный хрустящий звук."),
	)
	playsound(user, 'sound/effects/wounds/crackandbleed.ogg', 80, TRUE)
	gps_active = FALSE
	var/datum/component/gps/gps = GetComponent(/datum/component/gps)
	if(gps)
		qdel(gps)

/obj/item/organ/brain/slime/proc/on_slime_death(mob/living/victim, gibbed)
	SIGNAL_HANDLER
	if(owner != victim)
		return
	if(gibbed)
		qdel(src)
		return
	// Сигнал приходит до установки DEAD. Подписку снимает Remove() при фактическом извлечении.
	addtimer(CALLBACK(src, PROC_REF(core_ejection), victim), 0, TIMER_UNIQUE)

// Ядро выталкивается из тела после смерти, а сама оболочка растекается.
/obj/item/organ/brain/slime/proc/core_ejection(mob/living/carbon/victim)
	if(QDELETED(src) || core_ejected || QDELETED(victim) || owner != victim || victim.stat != DEAD)
		return FALSE
	var/atom/death_loc = victim.drop_location()
	if(!death_loc)
		return FALSE
	// Пока перенос можно запретить, оставляем ядро в его слоте и не трогаем вещи.
	var/datum/mind/person = victim.mind
	if(person)
		if(decoy_override || brainmob)
			return FALSE
		var/old_name = name
		transfer_identity(victim)
		if(QDELETED(src) || QDELETED(victim) || owner != victim)
			return FALSE
		if(QDELETED(brainmob) || brainmob.mind != person || person.current != brainmob)
			name = old_name
			return FALSE
	if(victim.mind || victim.client || (!person && victim.key))
		return FALSE
	Remove(special = TRUE, no_id_transfer = !!person)
	core_ejected = TRUE
	forceMove(death_loc)
	victim.visible_message(span_warning("Тело [victim] полностью растекается, разваливаясь наружу!"), blind_message = span_notice("Вы слышите, как что-то растекается."))
	if(person)
		to_chat(brainmob, span_notice("Ваше тело полностью растекается, разваливаясь наружу!"))
	victim.unequip_everything()
	// Принудительно выбрасываем оставшиеся предметы, включая TRAIT_NODROP: иначе qdel тела уничтожит их.
	var/list/remaining_items = victim.get_equipped_items(TRUE)
	remaining_items |= victim.held_items
	for(var/entry in remaining_items)
		if(!istype(entry, /obj/item))
			continue
		var/obj/item/remaining = entry
		if(QDELETED(remaining) || remaining.loc != victim)
			continue
		victim.dropItemToGround(remaining, force = TRUE)
	clean_blood()
	new death_melt_type(death_loc, victim.dir)
	var/turf/death_turf = get_turf(victim)
	if(death_turf)
		do_steam_effects(death_turf)
	playsound(victim, 'sound/effects/blobattack.ogg', 80, TRUE)
	if(gps_active)
		AddComponent(/datum/component/gps, "ядро слайма ([victim])")
	qdel(victim)
	return TRUE

/// Пар от растекающегося слайма.
/obj/item/organ/brain/slime/proc/do_steam_effects(turf/loc)
	var/datum/effect_system/steam_spread/steam = new()
	steam.set_up(10, FALSE, loc)
	steam.start()

/// Заливание ядра плазмой создаёт слайму новое тело.
/obj/item/organ/brain/slime/check_for_repair(obj/item/item, mob/user)
	if(!item || !item.is_drainable() || !item.reagents || item.reagents.get_reagent_amount(/datum/reagent/toxin/plasma) < 100)
		return FALSE
	var/mob/living/brain/resident = brainmob
	user.visible_message(
		span_notice("[user] начинает медленно выливать содержимое [item] на [src]. Оно пузырится и переливается, начиная вытягивать наружу мембрану..."),
		span_notice("Вы начинаете медленно выливать содержимое [item] на [src]. Оно пузырится, и его мембрана начинает растягиваться..."),
	)
	if(brainmob)
		to_chat(brainmob, span_notice("Вас пытаются вернуть к жизни!"))
	if(!do_after(user, 60 SECONDS, src))
		to_chat(user, span_warning("Вам не удалось вылить содержимое [item] на [src]!"))
		return TRUE
	if(QDELETED(src) || QDELETED(user) || QDELETED(item))
		return TRUE
	if(!item.is_drainable() || !item.reagents || item.reagents.get_reagent_amount(/datum/reagent/toxin/plasma) < 100)
		to_chat(user, span_warning("В [item] недостаточно плазмы, чтобы восстановить ядро!"))
		return TRUE
	if(owner || QDELETED(resident) || brainmob != resident)
		user.balloon_alert(user, "ядро не годится для восстановления!")
		return TRUE
	brainmob.grab_ghost()
	if(isnull(brainmob.stored_dna))
		user.balloon_alert(user, "в ядре нет ДНК!")
		return TRUE
	if(isnull(brainmob.client))
		user.balloon_alert(user, "в ядре нет разума!")
		return TRUE
	if(!regenerate())
		user.balloon_alert(user, "ядро не смогло восстановить тело!")
		return TRUE
	user.visible_message(
		span_notice("[user] выливает содержимое [item] на [src], и оно образует полноценную цитоплазму и внешнюю мембрану."),
		span_notice("Вы выливаете содержимое [item] на [src], и оно образует полноценную цитоплазму и внешнюю мембрану."),
	)
	item.reagents.clear_reagents()
	return TRUE

/obj/item/organ/brain/slime/proc/regenerate()
	if(QDELETED(src) || owner || QDELETED(brainmob) || !brainmob.stored_dna)
		return FALSE
	var/mob/living/brain/resident = brainmob
	var/client/owner_client = resident.client
	var/turf/body_turf = get_turf(src)
	if(!body_turf)
		return FALSE
	var/datum/dna/stored_dna = resident.stored_dna
	var/mob/living/carbon/human/new_body = new /mob/living/carbon/human(body_turf)
	if(owner_client?.prefs)
		owner_client.prefs.copy_to(new_body, icon_updates = FALSE, roundstart_checks = FALSE)
	var/old_body_size = new_body.dna.features["body_size"]
	if(stored_dna?.species)
		if(!stored_dna.copy_dna(new_body.dna))
			if(!QDELETED(new_body) && !new_body.mind && !new_body.key && !new_body.client)
				qdel(new_body)
			return FALSE
		new_body.real_name = new_body.dna.real_name
		new_body.name = new_body.real_name
	new_body.underwear = "Nude"
	new_body.undershirt = "Nude"
	new_body.socks = "Nude"
	new_body.updateappearance(mutcolor_update = 1)
	new_body.domutcheck()
	var/body_size = new_body.dna.features["body_size"]
	if(isnum(body_size) && body_size > 0)
		new_body.update_size(body_size, old_body_size || RESIZE_DEFAULT_SIZE)
	new_body.update_body()
	new_body.update_hair()
	new_body.update_body_parts()
	new_body.forceMove(body_turf)
	new_body.blood_volume = min(BLOOD_VOLUME_NORMAL, BLOOD_VOLUME_SAFE + 60)
	if(QDELETED(src) || owner || QDELETED(resident) || brainmob != resident || !Insert(new_body, special = TRUE, drop_if_replaced = FALSE))
		if(!QDELETED(new_body) && !new_body.mind && !new_body.key && !new_body.client)
			qdel(new_body)
		return FALSE
	setOrganDamage(0)
	if(gps_active)
		gps_active = FALSE
		var/datum/component/gps/gps = GetComponent(/datum/component/gps)
		if(gps)
			qdel(gps)
	if(owner_client)
		SSquirks.AssignQuirks(new_body, owner_client, TRUE, TRUE, null, FALSE, new_body, spawn_items = FALSE, creating_character = TRUE)
	for(var/obj/item/bodypart/bodypart as anything in new_body.bodyparts.Copy())
		if(istype(bodypart, /obj/item/bodypart/chest))
			continue
		bodypart.drop_limb(special = TRUE)
		qdel(bodypart)
	new_body.visible_message(span_warning("Торс [new_body] формируется из ядра, но остальные части тела ещё не образованы."))
	to_chat(new_body, span_purple("Ваш торс полностью формируется из ядра, но остальные части тела ещё не образованы."))
	return TRUE

// --- Поглощение/выделение крови и органов слайма ---

/obj/item/organ/brain/slime/transfer_identity(mob/living/L)
	. = ..()
	name = "[L.name]'s core"
