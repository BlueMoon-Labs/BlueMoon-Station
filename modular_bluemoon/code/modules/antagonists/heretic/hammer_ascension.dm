#define HERETIC_HAMMER_ANVIL_DOUSE_GAP (1.5 SECONDS)
#define HERETIC_HAMMER_DEAD_ANVIL_CRUMBLE (60 SECONDS)
#define HERETIC_HAMMER_ANVIL_ATTEMPTS 30
#define HERETIC_HAMMER_ANVIL_TRAINING_RANGE 4
#define HERETIC_HAMMER_ANVIL_LIGHT_RANGE 3
#define HERETIC_HAMMER_ANVIL_LIGHT_POWER 1.2

/datum/eldritch_knowledge/final_eldritch/hammer_final
	name = "Последняя ковка"
	summary = "Великий Молот и 3 Раскалённые наковальни: пока стоят, вы лечитесь и зовёте их, а раз в 90 секунд бьёт Набат."
	details = list(
		"Нужны 3 назначенные души и 3 человеческих трупа на руне станции; станция узнаёт место обряда.",
		"Молот становится Великим: в двух руках удар бьёт соседей цели на 12 и отбрасывает их, мехи и борги - вчетверо.",
		"Пока Великий Молот в двух руках, пули и лучи ранят на 45% слабее, прочие снаряды - на 35%; Накал до 12 не стынет.",
		"В 3 общих отсеках падают Раскалённые наковальни, станции объявят где; со смертью вознёсшегося они гаснут.",
		"Пока стоит хоть одна, Молот в двух руках лечит 2 ушиба в секунду, а «Зов наковальни» переносит к горячей.",
		"Раз в 90 секунд Набат: этаж наковальни слышит удар, а люди в 2 клетках от горячей падают на секунду.",
		"Горячую наковальню не разбить, касание обжигает; 3 струи воды или пены или ведро воды её остужают, затем 200 прочности.",
	)
	role = HERETIC_ROLE_ASCENSION
	gain_text = "Я поднял Молот, и станция подо мной зазвенела, как заготовка. Теперь я знаю, что из неё выкую."
	route = PATH_HAMMER
	required_atoms = list(/mob/living/carbon/human, /mob/living/carbon/human, /mob/living/carbon/human)
	ascension_spells = list(/obj/effect/proc_holder/spell/self/heretic_hammer/anvil_call)
	var/list/obj/structure/heretic_hammer_hot_anvil/hot_anvils = list()
	var/anvils_raised = FALSE
	var/anvils_spent = FALSE
	var/toll_timer
	var/call_failure
	/// Последний Зов успел начать канал: провал оставляет короткий откат.
	var/call_channeled = FALSE

/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/hammer_of(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	return heretic?.get_knowledge(/datum/eldritch_knowledge/base_hammer)

/datum/eldritch_knowledge/final_eldritch/hammer_final/on_finished_recipe(mob/living/user, list/atoms, loc)
	. = ..()
	if(!.)
		return
	forge_great(user)
	raise_anvils(user)

/datum/eldritch_knowledge/final_eldritch/hammer_final/on_body_gain(mob/living/user)
	. = ..()
	if(!finished || applied_body != user)
		return
	var/datum/eldritch_knowledge/base_hammer/hammer = hammer_of(user)
	if(hammer)
		hammer.ascension_active = TRUE
		hammer.refresh_stamina_guard()
		hammer.anvils_hot = standing_anvils() > 0
		hammer.gain_combat_resource(0)
	update_anvil_alert()

/datum/eldritch_knowledge/final_eldritch/hammer_final/on_body_lose(mob/living/user)
	var/mob/living/body = applied_body || user
	var/datum/eldritch_knowledge/base_hammer/hammer = hammer_of(body)
	if(hammer)
		hammer.ascension_active = FALSE
		hammer.refresh_stamina_guard()
		hammer.anvils_hot = FALSE
		hammer.gain_combat_resource(0)
	body?.clear_alert(HERETIC_HAMMER_ANVIL_ALERT)
	return ..()

/datum/eldritch_knowledge/final_eldritch/hammer_final/on_life(mob/user)
	. = ..()
	var/mob/living/body = user
	if(!finished || applied_body != body || body.stat == DEAD || !standing_anvils() || !heretic_hammer_held(body, TRUE))
		return
	heretic_heal_damage(body, HERETIC_HAMMER_HOT_ANVIL_HEAL * SSprocessing.wait / (1 SECONDS))

/datum/eldritch_knowledge/final_eldritch/hammer_final/on_death(mob/user)
	. = ..()
	if(anvils_raised && !anvils_spent)
		cool_anvils()

/datum/eldritch_knowledge/final_eldritch/hammer_final/on_lose(mob/user)
	. = ..()
	clear_anvils()

/datum/eldritch_knowledge/final_eldritch/hammer_final/Destroy()
	clear_anvils()
	return ..()

/datum/eldritch_knowledge/final_eldritch/hammer_final/on_ascended_body_deleted(mob/living/source)
	. = ..()
	if(anvils_raised && !anvils_spent)
		INVOKE_ASYNC(src, PROC_REF(cool_anvils))

/datum/eldritch_knowledge/final_eldritch/hammer_final/on_ascended_examine(datum/source, mob/examiner, list/examine_list)
	. = ..()
	var/standing = standing_anvils()
	if(standing)
		examine_list += span_warning("Где-то на станции стоят Раскалённые наковальни ([standing]): пока стоит хоть одна, [source.ru_ego()] раны затягиваются окалиной. Остудите их водой или пеной и разбейте.")

/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/standing_anvils()
	return anvils_spent ? 0 : length(hot_anvils)

/// Все Молоты при еретике становятся Великими; нет ни одного - кузня даёт новый.
/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/forge_great(mob/living/user)
	var/datum/eldritch_knowledge/base_hammer/hammer = hammer_of(user)
	if(!hammer)
		return null
	var/obj/item/melee/sickly_blade/hammer/great/forged
	for(var/obj/item/melee/sickly_blade/hammer/old in user.GetAllContents())
		if(old.great)
			forged = old
			continue
		var/atom/holder = old.loc
		var/was_held = user.is_holding(old)
		var/slot = (holder == user && !was_held) ? old.current_equipped_slot : null
		qdel(old)
		forged = new(get_turf(user))
		hammer.track_blade(forged, user)
		if(was_held)
			user.put_in_hands(forged)
		else if(slot)
			user.equip_to_slot_if_possible(forged, slot, disable_warning = TRUE)
		else if(holder != user && !QDELETED(holder))
			SEND_SIGNAL(holder, COMSIG_TRY_STORAGE_INSERT, forged, user, TRUE, TRUE)
		if(isturf(forged.loc) && !user.put_in_hands(forged))
			to_chat(user, span_warning("Руки заняты: Великий Молот лёг у ваших ног."))
	if(!forged)
		forged = new(get_turf(user))
		hammer.track_blade(forged, user)
		user.put_in_hands(forged)
	heretic_vfx_burst(user, /particles/heretic_ascension/hammer)
	to_chat(user, span_eldritch("Молот в руках раскаляется добела и тяжелеет: теперь это Великий Молот."))
	return forged

/// Вознесение роняет Раскалённые наковальни в общие отсеки станции.
/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/raise_anvils(mob/living/user)
	if(anvils_raised)
		return FALSE
	anvils_raised = TRUE
	var/list/area_names = list()
	var/list/spots = anvil_spots(user)
	for(var/turf/spot as anything in spots)
		hot_anvils += new /obj/structure/heretic_hammer_hot_anvil(spot, src)
		area_names += spots[spot]
	if(!length(hot_anvils))
		anvils_spent = TRUE
		log_game("[key_name(user)]: Раскалённым наковальням Молота не нашлось места.")
		return FALSE
	var/datum/eldritch_knowledge/base_hammer/hammer = hammer_of(user)
	hammer?.anvils_hot = TRUE
	hammer?.notify_resource_changed()
	toll_timer = addtimer(CALLBACK(src, PROC_REF(toll)), HERETIC_HAMMER_TOLL_PERIOD, TIMER_STOPPABLE)
	update_anvil_alert()
	var/where = english_list(area_names)
	log_game("[key_name(user)] роняет Раскалённые наковальни Молота: [where].")
	to_chat(user, span_eldritch("Раскалённые наковальни упали: [where]. Пока стоит хоть одна, вы лечитесь с Молотом в двух руках и переноситесь к горячей «Зовом наковальни», а станцию раз в [HERETIC_HAMMER_TOLL_PERIOD / (1 SECONDS)] секунд бьёт Набат."))
	if(!simulated)
		message_admins("[key_name_admin(user)] роняет Раскалённые наковальни Молота: [where].")
		priority_announce("Вознёсшийся еретик Молота обрушил на станцию Раскалённые наковальни: [where]. Пока стоит хоть одна, его раны затягиваются и он может явиться к ней, а раз в [HERETIC_HAMMER_TOLL_PERIOD / (1 SECONDS)] секунд станцию сотрясает Набат и сбивает с ног людей рядом с наковальнями. Горячую наковальню не разбить, а касание обжигает: остудите каждую [HERETIC_HAMMER_HOT_ANVIL_DOUSES] струями воды или пены из огнетушителя или ведром воды, затем разбейте.", "Раскалённые наковальни", 'sound/misc/notice1.ogg')
	return TRUE

/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/anvil_spots(mob/living/user)
	. = list()
	var/turf/origin = get_turf(user)
	var/training = istype(get_area(origin), /area/antag_training)
	var/list/turf/nearby = list()
	if(training)
		for(var/turf/open/place in range(HERETIC_HAMMER_ANVIL_TRAINING_RANGE, origin))
			if(get_dist(place, origin) > 1)
				nearby += place
	var/list/area/used = list()
	for(var/attempt in 1 to HERETIC_HAMMER_ANVIL_ATTEMPTS)
		if(length(.) >= HERETIC_HAMMER_HOT_ANVILS)
			break
		var/turf/place = training ? (length(nearby) ? pick_n_take(nearby) : null) : (find_heretic_hallway_turf() || find_heretic_station_turf(for_escape = TRUE))
		if(!anvil_spot_valid(place, training, .))
			continue
		var/area/place_area = get_area(place)
		if(!training && (place_area in used) && attempt <= HERETIC_HAMMER_ANVIL_ATTEMPTS / 2)
			continue
		.[place] = get_area_name(place, TRUE)
		used |= place_area

/// Наковальня не встаёт вплотную к другой, у двери и в проходе шириной в клетку: рядом должно остаться 3 свободных стороны.
/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/anvil_spot_valid(turf/place, training, list/chosen)
	var/area/place_area = get_area(place)
	if(!isopenturf(place) || isgroundlessturf(place) || !place_area || (place_area.area_flags & NOTELEPORT) || place.is_blocked_turf(exclude_mobs = TRUE))
		return FALSE
	if((locate(/obj/structure/heretic_hammer_hot_anvil) in range(1, place)) || (locate(/obj/machinery/door) in range(1, place)))
		return FALSE
	for(var/turf/other as anything in chosen)
		if(get_dist(other, place) <= 1)
			return FALSE
	var/free_sides = 0
	for(var/direction in GLOB.cardinals)
		var/turf/side = get_step(place, direction)
		if(isopenturf(side) && !isgroundlessturf(side) && !side.is_blocked_turf(exclude_mobs = TRUE))
			free_sides++
	if(free_sides < 3)
		return FALSE
	return training ? istype(place_area, /area/antag_training) : (is_station_level(place.z) && heretic_station_public_area(place_area))

/// Набат: экипаж на этажах наковальни чувствует удар молота по станции.
/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/toll()
	toll_timer = null
	if(anvils_spent || !length(hot_anvils))
		return
	var/list/levels = list()
	for(var/obj/structure/heretic_hammer_hot_anvil/anvil as anything in hot_anvils)
		levels |= anvil.z
	var/sound_file = heretic_hammer_sound(null, "toll", 0)
	for(var/mob/living/listener in GLOB.player_list)
		if(listener == applied_body || !(listener.z in levels) || listener.stat == DEAD)
			continue
		shake_camera(listener, 2, 1)
		listener.playsound_local(get_turf(listener), sound_file, 40, FALSE)
		to_chat(listener, span_warning("Пол вздрагивает: станцию бьёт молот. Где-то рядом гудит Раскалённая наковальня."))
	var/felled = toll_knockdown()
	log_game("Набат Молота: этажей [length(levels)], наковален [length(hot_anvils)], сбито у наковален [felled].")
	toll_timer = addtimer(CALLBACK(src, PROC_REF(toll)), HERETIC_HAMMER_TOLL_PERIOD, TIMER_STOPPABLE)

/// Набат у горячей наковальни валит людей рядом; вознёсшегося и слуг пути не трогает.
/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/toll_knockdown()
	var/list/mob/living/felled = list()
	for(var/obj/structure/heretic_hammer_hot_anvil/anvil as anything in hot_anvils)
		if(!anvil.hot)
			continue
		for(var/mob/living/carbon/human/victim in range(HERETIC_HAMMER_TOLL_RANGE, anvil))
			if((victim in felled) || victim.stat == DEAD || !heretic_hammer_reaches(anvil, victim) || !heretic_can_affect(applied_body, victim, chargecost = 0, notify = FALSE))
				continue
			felled += victim
			victim.Knockdown(HERETIC_HAMMER_TOLL_KNOCKDOWN)
			shake_camera(victim, 3, 2)
			to_chat(victim, span_userdanger("Набат бьёт прямо в наковальню рядом: пол уходит из-под ног!"))
	return length(felled)

/// Наковальня остыла или разбита; how = null - тихо.
/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/anvil_changed(obj/structure/heretic_hammer_hot_anvil/anvil, how)
	if(!how)
		return
	if(anvils_spent)
		log_game("Остывшая наковальня Молота [how] в [AREACOORD(anvil)], осталось [length(hot_anvils)].")
		return
	var/left = standing_anvils()
	log_game("Раскалённая наковальня Молота [how] в [AREACOORD(anvil)], стоит ещё [left].")
	if(applied_body)
		to_chat(applied_body, span_userdanger((left ? "Раскалённая наковальня в [get_area_name(anvil, TRUE)] [how]. Стоит ещё: [left]." : "Последняя Раскалённая наковальня [how]: кузня больше не лечит вас.")))
	update_anvil_alert()
	if(!left)
		anvils_broken()

/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/anvils_broken(by_death = FALSE)
	if(anvils_spent)
		return FALSE
	anvils_spent = TRUE
	deltimer(toll_timer)
	toll_timer = null
	var/datum/eldritch_knowledge/base_hammer/hammer = hammer_of(applied_body)
	if(hammer)
		hammer.anvils_hot = FALSE
		hammer.notify_resource_changed()
	update_anvil_alert()
	log_game("Раскалённые наковальни Молота пали[by_death ? " со смертью вознёсшегося" : ": экипаж разбил последнюю"].")
	if(simulated)
		return TRUE
	message_admins("Раскалённые наковальни Молота пали[by_death ? " со смертью вознёсшегося" : ": экипаж разбил последнюю"].")
	priority_announce(by_death ? "Раскалённые наковальни остыли вместе с вознёсшимся еретиком Молота." : "Последняя Раскалённая наковальня разбита. Набат стих, а раны вознёсшегося еретика Молота больше не затягиваются сами.", "Раскалённые наковальни пали", 'sound/misc/notice2.ogg')
	return TRUE

/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/cool_anvils()
	anvils_broken(by_death = TRUE)
	for(var/obj/structure/heretic_hammer_hot_anvil/anvil as anything in hot_anvils)
		anvil.forge_died()

/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/clear_anvils()
	deltimer(toll_timer)
	toll_timer = null
	for(var/obj/structure/heretic_hammer_hot_anvil/anvil as anything in hot_anvils.Copy())
		anvil.finale_ref = null
		qdel(anvil)
	hot_anvils.Cut()

/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/update_anvil_alert()
	var/mob/living/body = applied_body
	if(!body)
		return
	var/standing = standing_anvils()
	if(!standing)
		body.clear_alert(HERETIC_HAMMER_ANVIL_ALERT)
		return
	var/atom/movable/screen/alert/heretic_hammer_anvils/alert = body.throw_alert(HERETIC_HAMMER_ANVIL_ALERT, /atom/movable/screen/alert/heretic_hammer_anvils)
	alert?.desc = "Раскалённых наковален стоит: [standing]. Пока стоит хоть одна, вы лечите ушибы по [HERETIC_HAMMER_HOT_ANVIL_HEAL] в секунду с Молотом в двух руках и переноситесь к горячей «Зовом наковальни», а раз в [HERETIC_HAMMER_TOLL_PERIOD / (1 SECONDS)] секунд станцию бьёт Набат. Экипаж остужает их водой и пеной и разбивает."

/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/hot_anvils_left()
	. = list()
	if(anvils_spent)
		return
	for(var/obj/structure/heretic_hammer_hot_anvil/anvil as anything in hot_anvils)
		if(!QDELETED(anvil) && anvil.hot)
			. += anvil

/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/anvil_call_reason(mob/living/user, obj/structure/heretic_hammer_hot_anvil/anvil)
	var/datum/eldritch_knowledge/base_hammer/hammer = hammer_of(user)
	if(!finished || applied_body != user || !hammer?.can_use(user))
		return "Зов наковальни - сила вознёсшегося Кузнеца в его теле."
	var/list/left = hot_anvils_left()
	if(!length(left))
		return "Горячих наковален нет: все остужены или разбиты, звать некуда."
	if(anvil && !(anvil in left))
		return "Эта наковальня остыла или разбита."
	if(anvil && !anvil_call_landing(user, anvil))
		return "У наковальни нет свободного пола: встать некуда."
	return null

/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/anvil_call_holds(mob/living/user, obj/structure/heretic_hammer_hot_anvil/anvil)
	return !anvil_call_reason(user, anvil)

/// Свободная клетка пола вплотную к наковальне: сначала по сторонам, потом по углам.
/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/anvil_call_landing(mob/living/user, obj/structure/heretic_hammer_hot_anvil/anvil)
	var/turf/user_turf = get_turf(user)
	for(var/direction in GLOB.cardinals + GLOB.diagonals)
		var/turf/spot = get_step(anvil, direction)
		if(spot == user_turf)
			return spot
		if(isopenturf(spot) && !isgroundlessturf(spot) && !spot.is_blocked_turf(source_atom = user))
			return spot
	return null

/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/pick_call_anvil(mob/living/user)
	var/list/left = hot_anvils_left()
	if(length(left) == 1)
		return left[1]
	var/list/choices = list()
	var/list/by_label = list()
	for(var/obj/structure/heretic_hammer_hot_anvil/anvil as anything in left)
		var/label = "[get_area_name(anvil, TRUE)] ([length(by_label) + 1])"
		choices[label] = image(icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi', icon_state = "hammer_anvil_call")
		by_label[label] = anvil
	var/choice = show_radial_menu(user, user, choices, custom_check = CALLBACK(src, PROC_REF(anvil_call_holds), user, null), tooltips = TRUE)
	return choice ? by_label[choice] : null

/// Зов наковальни: канал с жаром и звоном, перенос к горячей наковальне и удар по округе.
/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/anvil_call(mob/living/user, obj/structure/heretic_hammer_hot_anvil/anvil)
	call_channeled = FALSE
	call_failure = anvil_call_reason(user)
	if(call_failure)
		return FALSE
	anvil = anvil || pick_call_anvil(user)
	if(!anvil)
		call_failure = "Наковальня не выбрана."
		return FALSE
	call_failure = anvil_call_reason(user, anvil)
	if(call_failure)
		return FALSE
	var/turf/origin = get_turf(user)
	heretic_hammer_sound(origin, "toll", 60, TRUE, 2)
	heretic_hammer_sound(anvil, "toll", 60, TRUE, 2)
	heretic_vfx_burst(user, /particles/heretic_ascension/hammer)
	heretic_vfx_flash(anvil, LIGHT_COLOR_FIRE, 3, 2)
	new /obj/effect/temp_visual/heretic_hammer/rage(origin)
	user.add_filter("heretic_hammer_anvil_call", 2, list("type" = "outline", "color" = LIGHT_COLOR_FIRE, "size" = 1))
	user.visible_message(span_danger("От [user] пышет жаром горна, и где-то вдали звенит наковальня!"), span_notice("Наковальня зовёт: 1,5 секунды стойте на месте."))
	call_channeled = TRUE
	var/held = do_after(user, HERETIC_HAMMER_ANVIL_CALL_CHANNEL, target = user, timed_action_flags = IGNORE_HELD_ITEM | IGNORE_INCAPACITATED, extra_checks = CALLBACK(src, PROC_REF(anvil_call_holds), user, anvil))
	if(!QDELETED(user))
		user.remove_filter("heretic_hammer_anvil_call")
	call_failure = anvil_call_reason(user, anvil)
	if(!held && !call_failure)
		call_failure = "Зов прерван: 1,5 секунды стойте на месте."
	if(call_failure)
		return FALSE
	var/turf/landing = anvil_call_landing(user, anvil)
	if(!do_teleport(user, landing, channel = TELEPORT_CHANNEL_MAGIC) || get_turf(user) != landing)
		call_failure = "Кузня не пропустила: что-то мешает переходу."
		return FALSE
	heretic_hammer_drop_bulwark(user)
	anvil_call_strike(user, landing)
	log_game("[key_name(user)] уходит Зовом наковальни из [AREACOORD(origin)] к наковальне в [AREACOORD(landing)].")
	return TRUE

/datum/eldritch_knowledge/final_eldritch/hammer_final/proc/anvil_call_strike(mob/living/user, turf/landing)
	heretic_hammer_sound(landing, "hot_anvil_land", 80, TRUE, 3)
	new /obj/effect/temp_visual/heretic_hammer/great_shockwave(landing)
	shake_camera(user, 2, 1)
	user.visible_message(span_danger("[user] вырастает из жара у наковальни и обрушивает молот в пол!"))
	for(var/mob/living/victim in range(HERETIC_HAMMER_ANVIL_CALL_RANGE, landing))
		if(victim == user || victim.stat == DEAD || !heretic_hammer_reaches(landing, victim) || !heretic_can_affect(user, victim, chargecost = 0, notify = FALSE))
			continue
		victim.apply_damage(HERETIC_HAMMER_ANVIL_CALL_DAMAGE, BRUTE)
		victim.Knockdown(HERETIC_HAMMER_ANVIL_CALL_KNOCKDOWN)
		shake_camera(victim, 3, 2)
		log_combat(user, victim, "бьёт Зовом наковальни")
	for(var/obj/vehicle/sealed/mecha/mech in range(HERETIC_HAMMER_ANVIL_CALL_RANGE, landing))
		if(!heretic_hammer_reaches(landing, mech) || heretic_hammer_mech_allied(mech))
			continue
		mech.take_damage(HERETIC_HAMMER_ANVIL_CALL_MECH_DAMAGE, BRUTE, MELEE, TRUE, null, 100)
		for(var/mob/living/pilot in mech.occupants)
			log_combat(user, pilot, "бьёт Зовом наковальни мех с пилотом")

/obj/effect/proc_holder/spell/self/heretic_hammer/anvil_call
	name = "Зов наковальни"
	desc = "Сила вознёсшегося Кузнеца. Выберите горячую Раскалённую наковальню, если их несколько: 1,5 секунды вокруг вас пышет жар и звенит наковальня, стойте на месте: оглушение и хватка канал не срывают, а шаг с места срывает, и Зов ждёт 5 секунд. Затем вы встаёте рядом с ней и бьёте в пол: все в 2 клетках падают на 1,5 секунды и получают 15 урона, мехам - до 40, мех со своими внутри цел. Остуженные и разбитые наковальни не зовут. Перезарядка 60 секунд с переноса."
	summary = "Через 1,5 секунды вы у горячей наковальни: в 2 клетках падение и 15 урона, мехам до 40."
	charge_max = HERETIC_HAMMER_ANVIL_CALL_COOLDOWN
	action_icon_state = "hammer_anvil_call"

/obj/effect/proc_holder/spell/self/heretic_hammer/anvil_call/proc/finale_of(mob/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	return heretic?.get_knowledge(/datum/eldritch_knowledge/final_eldritch/hammer_final)

/obj/effect/proc_holder/spell/self/heretic_hammer/anvil_call/can_cast(mob/user, skipcharge, silent)
	if(!..())
		return FALSE
	var/datum/eldritch_knowledge/final_eldritch/hammer_final/finale = finale_of(user)
	var/reason = finale ? finale.anvil_call_reason(user) : "Зов наковальни - сила вознёсшегося Кузнеца в его теле."
	return heretic_check(user, !reason, silent, reason)

/obj/effect/proc_holder/spell/self/heretic_hammer/anvil_call/cast(list/targets, mob/living/user)
	var/datum/eldritch_knowledge/final_eldritch/hammer_final/finale = finale_of(user)
	if(finale?.anvil_call(user))
		charge_counter = 0
		start_recharge()
		action?.UpdateButtons()
		return
	heretic_revert_cast(user, finale?.call_failure)
	if(finale?.call_channeled)
		charge_counter = charge_max - HERETIC_HAMMER_ANVIL_CALL_RETRY
		start_recharge()
		action?.UpdateButtons()

/datum/eldritch_knowledge/base_hammer/on_finished_recipe(mob/living/user, list/atoms, loc)
	if(!ascension_active)
		return ..()
	var/limit_reason = blade_limit_reason(user)
	if(limit_reason)
		finish_failure_reason = limit_reason
		return FALSE
	track_blade(new /obj/item/melee/sickly_blade/hammer/great(loc), user)
	return TRUE

/obj/item/melee/sickly_blade/hammer/great
	name = "great hammer of the last forging"
	desc = "Огромный молот, раскалённый добела: по бойку бегут огненные швы, от рукояти пышет жаром горна. Каждый удар им отдаётся гулом в стенах."
	icon_state = "hammer_great"
	item_state = "hammer_great"
	base_state = "hammer_great"
	wielded_state = null
	great = TRUE

/atom/movable/screen/alert/heretic_hammer_anvils
	name = "Раскалённые наковальни"
	desc = "Пока стоит хоть одна Раскалённая наковальня, вы лечитесь с Молотом в двух руках и переноситесь к горячей «Зовом наковальни», а станцию раз в 90 секунд бьёт Набат."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "hammer_anvils"

/datum/looping_sound/heretic_hammer_anvil
	mid_sounds = list('modular_bluemoon/sound/heretic/hammer_heat.ogg' = 1)
	mid_length = 4 SECONDS
	volume = 25
	extra_range = -5

/// Раскалённая наковальня вознесения: горячую не разбить, вода и пена остужают, затем её разбивают.
/obj/structure/heretic_hammer_hot_anvil
	name = "white-hot anvil"
	desc = "Огромная наковальня, раскалённая докрасна, вросла в палубу. Воздух над ней дрожит от жара, а изнутри доносится далёкий звон. Пока стоит хоть одна такая, вознёсшийся еретик Молота залечивает раны и может явиться к ней, а станцию раз в 90 секунд бьёт Набат и валит с ног людей рядом. Горячую её не разбить, а касание обжигает: остудите тремя струями воды или пены из огнетушителя или ведром воды, затем разбейте."
	icon = HERETIC_HAMMER_LARGE_ICON
	icon_state = "hot_anvil"
	pixel_x = -16
	anchored = TRUE
	density = TRUE
	max_integrity = HERETIC_HAMMER_HOT_ANVIL_INTEGRITY
	resistance_flags = FIRE_PROOF | LAVA_PROOF | ACID_PROOF
	var/hot = TRUE
	var/douses = 0
	/// Вознёсшийся погиб: остывшая наковальня скоро рассыпется.
	var/forge_dead = FALSE
	/// Что стало с наковальней, для логов: разбита или рассыпалась.
	var/fate = "разбита"
	var/datum/weakref/finale_ref
	var/datum/looping_sound/heretic_hammer_anvil/hum
	COOLDOWN_DECLARE(douse_gap)

/obj/structure/heretic_hammer_hot_anvil/Initialize(mapload, datum/eldritch_knowledge/final_eldritch/hammer_final/finale)
	. = ..()
	if(QDELETED(finale))
		return INITIALIZE_HINT_QDEL
	finale_ref = WEAKREF(finale)
	RegisterSignal(src, COMSIG_ATOM_EXPOSE_REAGENTS, PROC_REF(on_exposed))
	hum = new(src, TRUE)
	update_anvil()
	heretic_hammer_sound(src, "hot_anvil_land", 80, TRUE, 4)
	new /obj/effect/temp_visual/heretic_hammer/great_shockwave(loc)
	heretic_vfx_burst(src, /particles/heretic_ascension/hammer)
	heretic_vfx_flash(src, LIGHT_COLOR_FIRE, HERETIC_HAMMER_ANVIL_LIGHT_RANGE, HERETIC_HAMMER_ANVIL_LIGHT_POWER * 2)
	for(var/mob/living/nearby in range(1, src))
		shake_camera(nearby, 3, 2)

/obj/structure/heretic_hammer_hot_anvil/Destroy()
	var/datum/eldritch_knowledge/final_eldritch/hammer_final/finale = finale_ref?.resolve()
	finale_ref = null
	QDEL_NULL(hum)
	if(finale)
		finale.hot_anvils -= src
		finale.anvil_changed(src, fate)
	return ..()

/obj/structure/heretic_hammer_hot_anvil/proc/update_anvil()
	cut_overlays()
	icon_state = hot ? "hot_anvil" : "hot_anvil_quenched"
	if(hot)
		name = initial(name)
		desc = "Огромная наковальня, раскалённая докрасна, вросла в палубу. Воздух над ней дрожит от жара, а изнутри доносится далёкий звон. Пока стоит хоть одна такая, вознёсшийся еретик Молота залечивает раны и может явиться к ней, а станцию раз в [HERETIC_HAMMER_TOLL_PERIOD / (1 SECONDS)] секунд бьёт Набат и валит с ног людей в [HERETIC_HAMMER_TOLL_RANGE] клетках. Горячую её не разбить, а касание обжигает: остудите [HERETIC_HAMMER_HOT_ANVIL_DOUSES] струями воды или пены из огнетушителя или ведром воды, затем разбейте."
		set_light(HERETIC_HAMMER_ANVIL_LIGHT_RANGE, HERETIC_HAMMER_ANVIL_LIGHT_POWER * (HERETIC_HAMMER_HOT_ANVIL_DOUSES - douses) / HERETIC_HAMMER_HOT_ANVIL_DOUSES, LIGHT_COLOR_FIRE)
		return
	name = "cooled anvil"
	desc = forge_dead ? "Почерневшая наковальня, вросшая в палубу. Кузня за ней погасла, это просто железо: скоро она рассыпется окалиной." : "Почерневшая наковальня, вросшая в палубу: вода остудила её, и теперь её можно разбить."
	set_light(0)

/// Наковальня остыла: теперь её можно разбить; how - для еретика и логов, null - тихо.
/obj/structure/heretic_hammer_hot_anvil/proc/quench(how)
	if(!hot)
		return FALSE
	hot = FALSE
	QDEL_NULL(hum)
	update_anvil()
	heretic_vfx_burst(src, /particles/heretic_ascension/steam)
	if(how)
		visible_message(span_notice("[src] с шипением чернеет и остывает: теперь её можно разбить."))
		heretic_hammer_sound(src, "quench", 60, TRUE)
		var/datum/eldritch_knowledge/final_eldritch/hammer_final/finale = finale_ref?.resolve()
		finale?.anvil_changed(src, how)
	return TRUE

/// Вознёсшийся погиб: наковальня гаснет молча и через минуту рассыпается.
/obj/structure/heretic_hammer_hot_anvil/proc/forge_died()
	if(forge_dead)
		return
	forge_dead = TRUE
	if(!quench(null))
		update_anvil()
	addtimer(CALLBACK(src, PROC_REF(crumble)), HERETIC_HAMMER_DEAD_ANVIL_CRUMBLE)

/obj/structure/heretic_hammer_hot_anvil/proc/crumble()
	visible_message(span_notice("[src] рассыпается грудой окалины."))
	fate = "рассыпалась"
	qdel(src)

/obj/structure/heretic_hammer_hot_anvil/proc/on_exposed(atom/source, list/reagents, datum/reagents/holder, method, volume_modifier, show_message, from_gas)
	SIGNAL_HANDLER
	if(!hot || from_gas)
		return
	var/water = 0
	for(var/datum/reagent/reagent as anything in reagents)
		if(istype(reagent, /datum/reagent/water) || istype(reagent, /datum/reagent/firefighting_foam))
			water += reagent.volume * (volume_modifier || 1)
	if(water <= 0)
		return
	if(water >= HERETIC_HAMMER_HOT_ANVIL_BUCKET)
		douses = HERETIC_HAMMER_HOT_ANVIL_DOUSES
		quench("остужена")
		return
	douse()

/// Струя воды или пены: третья остужает наковальню; брызги одной струи считаются за одну.
/obj/structure/heretic_hammer_hot_anvil/proc/douse(ignore_gap = FALSE)
	if(!hot || (!ignore_gap && !COOLDOWN_FINISHED(src, douse_gap)))
		return FALSE
	COOLDOWN_START(src, douse_gap, HERETIC_HAMMER_ANVIL_DOUSE_GAP)
	douses++
	heretic_vfx_burst(src, /particles/heretic_ascension/steam)
	heretic_hammer_sound(src, "quench", 50, TRUE)
	var/left = HERETIC_HAMMER_HOT_ANVIL_DOUSES - douses
	if(left > 0)
		update_anvil()
		visible_message(span_notice("[src] шипит и окутывается паром, металл темнеет. Ещё струй до остывания: [left]."))
		return TRUE
	quench("остужена")
	return TRUE

/obj/structure/heretic_hammer_hot_anvil/take_damage(damage_amount, damage_type = BRUTE, damage_flag = 0, sound_effect = 1, attack_dir, armour_penetration = 0)
	if(hot)
		return 0
	return ..()

/// Взрыв горячую наковальню не разбивает: жар сбивает, как одна струя.
/obj/structure/heretic_hammer_hot_anvil/ex_act(severity, target, origin)
	if(!hot)
		return ..()
	douse(ignore_gap = TRUE)

/obj/structure/heretic_hammer_hot_anvil/wave_ex_act(power, datum/wave_explosion/explosion, dir)
	if(!hot)
		return ..()
	douse(ignore_gap = TRUE)
	return power

/obj/structure/heretic_hammer_hot_anvil/attackby(obj/item/item, mob/living/user, params)
	if(hot && !(IS_HERETIC(user) || IS_HERETIC_MONSTER(user)) && !istype(item, /obj/item/reagent_containers) && !istype(item, /obj/item/extinguisher))
		to_chat(user, span_warning("[item] отскакивает от раскалённого металла: горячую наковальню не разбить."))
	return ..()

/obj/structure/heretic_hammer_hot_anvil/attack_hand(mob/living/user, act_intent, attackchain_flags)
	. = ..()
	if(. || !hot || !istype(user) || IS_HERETIC(user) || IS_HERETIC_MONSTER(user))
		return
	user.apply_damage(HERETIC_HAMMER_HOT_ANVIL_BURN, BURN, (user.active_hand_index % 2) ? BODY_ZONE_L_ARM : BODY_ZONE_R_ARM)
	to_chat(user, span_userdanger("Вы касаетесь раскалённой наковальни и отдёргиваете обожжённую руку!"))
	return TRUE

/obj/structure/heretic_hammer_hot_anvil/deconstruct(disassembled = TRUE)
	var/turf/place = get_turf(src)
	if(place)
		visible_message(span_danger("[src] раскалывается пополам и осыпается окалиной."))
		heretic_hammer_sound(place, "anvil_break", 70, TRUE)
		new /obj/effect/temp_visual/heretic_hammer/anvil_land(place)
	return ..()

/obj/structure/heretic_hammer_hot_anvil/examine(mob/user)
	. = ..()
	if(!hot)
		. += span_notice("Наковальня остыла: теперь её можно разбить. Прочность: [round(obj_integrity / max_integrity * 100)]%.")
		return
	. += span_warning("Металл раскалён. До остывания струй воды или пены: [HERETIC_HAMMER_HOT_ANVIL_DOUSES - douses]; ведро воды остудит сразу.")

#undef HERETIC_HAMMER_ANVIL_DOUSE_GAP
#undef HERETIC_HAMMER_DEAD_ANVIL_CRUMBLE
#undef HERETIC_HAMMER_ANVIL_ATTEMPTS
#undef HERETIC_HAMMER_ANVIL_TRAINING_RANGE
#undef HERETIC_HAMMER_ANVIL_LIGHT_RANGE
#undef HERETIC_HAMMER_ANVIL_LIGHT_POWER
