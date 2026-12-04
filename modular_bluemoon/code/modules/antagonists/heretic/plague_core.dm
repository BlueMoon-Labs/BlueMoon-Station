#define HERETIC_PLAGUE_CONTAMINATED_KEY "heretic_plague_contaminated"

/proc/heretic_plague_school_name(school)
	switch(school)
		if(HERETIC_PLAGUE_SCHOOL_PNEUMONIC)
			return "лёгочный"
		if(HERETIC_PLAGUE_SCHOOL_BUBONIC)
			return "бубонный"
		if(HERETIC_PLAGUE_SCHOOL_SEPTIC)
			return "септический"
	return null

/datum/eldritch_knowledge/base_plague
	var/mob/living/plague_body
	/// Образец штамма: из него копируются все заражения, его меняют Мутация и выбор школы.
	var/datum/disease/heretic_plague/strain
	var/list/mob/living/carbon/human/hosts = list()
	/// Заражённая вещь -> её компонент заразы.
	var/list/obj/item/contaminated = list()
	/// Разумы, уже засчитанные делу: каждый человек продвигает его один раз.
	var/list/infected_minds = list()
	/// Живые люди с игроком на станции, пересчёт не чаще раза в HERETIC_PLAGUE_CENSUS_TIME.
	var/crew_census = 0
	var/census_until = 0
	/// Порог видимых больных, о котором биомонитор уже сообщил медбею в этом поколении.
	var/outbreak_reported = 0
	var/sterile_until = 0
	var/ascension_active = FALSE
	/// Кого Хватка заразила прямо сейчас: Касание лекаря не поднимает ему стадию тем же касанием.
	var/datum/weakref/grasp_infected_ref
	COOLDOWN_DECLARE(blade_gain)
	COOLDOWN_DECLARE(fit_gain)
	COOLDOWN_DECLARE(host_gain)
	COOLDOWN_DECLARE(ascended_regen)

/datum/eldritch_knowledge/base_plague/on_gain(mob/user)
	. = ..()
	ensure_strain()
	heretic_path_lesson_notice(user, "plague")

/datum/eldritch_knowledge/base_plague/on_body_gain(mob/living/user)
	if(!user?.mind || plague_body == user)
		return
	if(plague_body)
		on_body_lose(plague_body)
	plague_body = user
	RegisterSignal(user, COMSIG_PARENT_QDELETING, PROC_REF(on_body_deleted))
	RegisterSignal(user, COMSIG_ATOM_EXPOSE_REAGENTS, PROC_REF(on_body_exposed))
	ensure_strain()
	grant_combat_power(user)
	for(var/obj/item/item as anything in contaminated)
		mark_contaminated(item)
	notify_resource_changed()

/datum/eldritch_knowledge/base_plague/on_body_lose(mob/living/user)
	if(plague_body)
		UnregisterSignal(plague_body, list(COMSIG_PARENT_QDELETING, COMSIG_ATOM_EXPOSE_REAGENTS))
		plague_body.remove_status_effect(/datum/status_effect/heretic_plague_sterile)
	for(var/obj/item/item as anything in contaminated)
		item.remove_alt_appearance(HERETIC_PLAGUE_CONTAMINATED_KEY)
	plague_body = null
	ascension_active = FALSE
	remove_combat_power()

/datum/eldritch_knowledge/base_plague/proc/on_body_deleted(datum/source)
	SIGNAL_HANDLER
	on_body_lose(plague_body)

/datum/eldritch_knowledge/base_plague/on_death(mob/user)
	combat_resource = 0
	notify_resource_changed()

/datum/eldritch_knowledge/base_plague/on_lose(mob/user)
	. = ..()
	clear_plague()

/datum/eldritch_knowledge/base_plague/Destroy()
	on_body_lose(plague_body)
	clear_plague()
	QDEL_NULL(strain)
	return ..()

/// Путь потерян: носители молча выздоравливают без иммунитета, заражённые вещи чистятся.
/datum/eldritch_knowledge/base_plague/proc/clear_plague()
	for(var/mob/living/carbon/human/host as anything in hosts.Copy())
		UnregisterSignal(host, COMSIG_PARENT_QDELETING)
		strain_of(host)?.cure(FALSE)
	hosts.Cut()
	for(var/obj/item/item as anything in contaminated.Copy())
		decontaminate(item)

/datum/eldritch_knowledge/base_plague/proc/can_use(mob/living/user, ignore_grab = FALSE)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(QDELETED(src) || !isliving(user) || user != plague_body || !isturf(user.loc) || heretic?.selected_path != PATH_PLAGUE || heretic.role_removed || heretic.get_knowledge(type) != src)
		return FALSE
	return !heretic_incapacitated(user, ignore_grab)

/datum/eldritch_knowledge/base_plague/proc/owner_heretic()
	RETURN_TYPE(/datum/antagonist/heretic)
	var/datum/antagonist/heretic/heretic = combat_resource_owner?.resolve()
	if(QDELETED(heretic) || heretic.role_removed || heretic.get_knowledge(type) != src)
		return null
	return heretic

/datum/eldritch_knowledge/base_plague/proc/knows(knowledge_type)
	var/datum/antagonist/heretic/heretic = owner_heretic()
	var/datum/eldritch_knowledge/known = heretic?.get_knowledge(knowledge_type)
	return !QDELETED(known)

/datum/eldritch_knowledge/base_plague/proc/ensure_strain()
	RETURN_TYPE(/datum/disease/heretic_plague)
	if(strain)
		return strain
	strain = new /datum/disease/heretic_plague()
	strain.strain_serial = ++GLOB.heretic_plague_strain_serial
	strain.owner_ref = combat_resource_owner
	strain.set_generation(1, pick(GLOB.heretic_plague_cure_pool))
	archive_strain()
	var/datum/antagonist/heretic/heretic = combat_resource_owner?.resolve()
	log_game("[heretic ? key_name(heretic.owner) : "Еретик без разума"] получает штамм мора [strain.strain_serial], лекарство: [strain.cure_text].")
	return strain

/// PanD.E.M.I.C называет штамм и его вакцину по архиву, иначе пишет «Unknown».
/datum/eldritch_knowledge/base_plague/proc/archive_strain()
	SSdisease.archive_diseases[strain.GetDiseaseID()] = strain.Copy()

/datum/eldritch_knowledge/base_plague/proc/strain_of(mob/living/target)
	RETURN_TYPE(/datum/disease/heretic_plague)
	if(!strain)
		return null
	for(var/datum/disease/heretic_plague/sick in target?.diseases)
		if(sick.strain_serial == strain.strain_serial)
			return sick
	return null

/datum/eldritch_knowledge/base_plague/proc/host_limit()
	var/crew = station_crew()
	if(ascension_active)
		return clamp(CEILING(crew * HERETIC_PLAGUE_HOSTS_ASCENDED_SHARE, 1), HERETIC_PLAGUE_HOSTS_MIN, HERETIC_PLAGUE_HOSTS_ASCENDED)
	var/datum/antagonist/heretic/heretic = owner_heretic()
	var/by_sacrifices = min(HERETIC_PLAGUE_HOSTS_BASE + HERETIC_PLAGUE_HOSTS_PER_SACRIFICE * (heretic?.total_sacrifices || 0), HERETIC_PLAGUE_HOSTS_MAX)
	return max(min(by_sacrifices, CEILING(crew * HERETIC_PLAGUE_HOSTS_CREW_SHARE, 1)), HERETIC_PLAGUE_HOSTS_MIN)

/datum/eldritch_knowledge/base_plague/proc/station_crew()
	if(world.time < census_until)
		return crew_census
	census_until = world.time + HERETIC_PLAGUE_CENSUS_TIME
	crew_census = 0
	for(var/mob/living/carbon/human/person as anything in GLOB.human_list)
		var/turf/spot = get_turf(person)
		if(person.stat != DEAD && GET_CLIENT(person) && spot && is_station_level(spot.z))
			crew_census++
	return crew_census

/// На полигоне учебные тела без игрока растят стадии и кормят Миазмами, как живые.
/datum/eldritch_knowledge/base_plague/proc/in_training()
	if(!plague_body?.ckey)
		return FALSE
	var/datum/antag_training_session/session = GLOB.antag_training_sessions[plague_body.ckey]
	return session?.current_body == plague_body

/datum/eldritch_knowledge/base_plague/proc/living_host_count()
	. = 0
	for(var/mob/living/carbon/human/host as anything in hosts)
		if(!QDELETED(host) && host.stat != DEAD)
			.++

/datum/eldritch_knowledge/base_plague/proc/has_room()
	return living_host_count() < host_limit()

/// Почему штамм не берёт цель прямо сейчас; null - берёт. С evict предел мешает, только если вытеснить некого.
/datum/eldritch_knowledge/base_plague/proc/infection_block_reason(mob/living/target, evict = FALSE)
	ensure_strain()
	if(strain_of(target))
		return "уже носитель"
	if(!heretic_plague_host_allowed(target) || !target.CanContractDisease(strain))
		return (strain.GetDiseaseID() in target.disease_resistances) ? "иммунитет к этому поколению штамма" : "тело невосприимчиво к болезням"
	if(has_room())
		return null
	if(!evict)
		return "штамм на пределе: носителей [living_host_count()] из [host_limit()]"
	if(!evictable_host())
		return "штамм на пределе, а вытеснить некого: все носители в бреду или это цель охоты"
	return null

/// Прямое заражение мимо одежды с подъёмом стадии; на пределе вытесняет слабейшего носителя. Возвращает болезнь носителя или null.
/datum/eldritch_knowledge/base_plague/proc/infect_host(mob/living/carbon/human/target, stage = 1)
	RETURN_TYPE(/datum/disease/heretic_plague)
	. = strain_of(target)
	if(. || infection_block_reason(target, TRUE))
		return
	if(has_room())
		target.ForceContractDisease(strain, TRUE, FALSE)
	else if(evict_host(target))
		strain.infect(target, TRUE)
	else
		return
	var/datum/disease/heretic_plague/sick = strain_of(target)
	if(sick && stage > sick.stage)
		sick.set_stage(stage)
	return sick

/// Носитель с наименьшей стадией, кроме цели охоты и бредящих.
/datum/eldritch_knowledge/base_plague/proc/evictable_host()
	RETURN_TYPE(/mob/living/carbon/human)
	var/datum/antagonist/heretic/heretic = owner_heretic()
	var/mob/living/carbon/human/weakest
	var/weakest_stage = INFINITY
	for(var/mob/living/carbon/human/host as anything in hosts)
		if(QDELETED(host) || host.stat == DEAD || (host.mind && host.mind == heretic?.hunt_target) || host.has_status_effect(/datum/status_effect/heretic_plague_fever) || host.has_status_effect(/datum/status_effect/heretic_plague_fever_lure))
			continue
		var/datum/disease/heretic_plague/sick = strain_of(host)
		if(sick && sick.stage < weakest_stage)
			weakest = host
			weakest_stage = sick.stage
	return weakest

/datum/eldritch_knowledge/base_plague/proc/evict_host(mob/living/carbon/human/newcomer)
	var/mob/living/carbon/human/evicted = evictable_host()
	var/datum/disease/heretic_plague/sick = strain_of(evicted)
	if(!sick)
		return FALSE
	log_virus("[key_name(evicted)] выздоравливает без иммунитета: штамм мора [strain.strain_serial] на пределе освобождает место для [key_name(newcomer)].")
	if(plague_body)
		to_chat(plague_body, span_notice("Штамм на пределе: мор отпускает [evicted] со стадией [sick.stage], чтобы взять новое тело."))
	sick.cure(FALSE)
	return TRUE

/datum/eldritch_knowledge/base_plague/proc/register_host(mob/living/carbon/human/host)
	hosts |= host
	RegisterSignal(host, COMSIG_PARENT_QDELETING, PROC_REF(on_host_deleted), override = TRUE)
	notify_resource_changed()

/datum/eldritch_knowledge/base_plague/proc/on_host_added(mob/living/carbon/human/host, datum/disease/heretic_plague/sick)
	register_host(host)
	log_virus("[key_name(host)] заражается мором штамма [sick.strain_serial] (стадия [sick.stage], носителей [length(hosts)]) в [AREACOORD(host)].")
	SEND_SIGNAL(src, COMSIG_HERETIC_PLAGUE_HOST_ADDED, host, sick)
	lesson_event("host", host)
	check_outbreak()
	if(!host.mind)
		return
	if(COOLDOWN_FINISHED(src, host_gain))
		COOLDOWN_START(src, host_gain, HERETIC_PLAGUE_HOST_GAIN_GAP)
		gain_combat_resource()
	var/mind_key = REF(host.mind)
	var/turf/place = get_turf(host)
	var/credited = !infected_minds[mind_key] && credit_deed(host, place)
	if(credited)
		infected_minds[mind_key] = TRUE
	if(!plague_body || plague_body.stat == DEAD)
		return
	var/sound_file = heretic_plague_sound(null, "infect")
	if(sound_file)
		plague_body.playsound_local(get_turf(plague_body), sound_file, 30, FALSE)
	to_chat(plague_body, span_notice("Мор нашёл нового носителя - [place ? get_area_name(place, TRUE) : "неизвестно где"].[credited ? " Отдел засчитан в дело." : ""]"))

/// Первое заражение живого игрока в станционном отделе продвигает дело пути.
/datum/eldritch_knowledge/base_plague/proc/credit_deed(mob/living/carbon/human/host, turf/place)
	var/datum/antagonist/heretic/heretic = owner_heretic()
	if(!heretic || !place || !is_station_level(place.z) || !GET_CLIENT(host) || !plague_body || plague_body.stat == DEAD)
		return FALSE
	var/deed_key = heretic.deed_key_for(place)
	if(heretic.deed_wait_reason(deed_key))
		return FALSE
	return heretic.advance_deed(deed_key, place, silent = TRUE)

/datum/eldritch_knowledge/base_plague/proc/on_host_removed(mob/living/carbon/human/host, datum/disease/heretic_plague/sick)
	if(!(host in hosts))
		return
	hosts -= host
	UnregisterSignal(host, COMSIG_PARENT_QDELETING)
	log_virus("[key_name(host)] избавляется от мора штамма [sick?.strain_serial] (носителей [length(hosts)]).")
	notify_resource_changed()

/datum/eldritch_knowledge/base_plague/proc/on_host_deleted(mob/living/carbon/human/host)
	SIGNAL_HANDLER
	hosts -= host
	notify_resource_changed()

/// Приступ носителя: еретик рядом получает Миазмы, слушатели сигнала - событие.
/datum/eldritch_knowledge/base_plague/proc/on_host_fit(mob/living/carbon/human/host, datum/disease/heretic_plague/sick, kind)
	. = gain_from_fit(host)
	SEND_SIGNAL(src, COMSIG_HERETIC_PLAGUE_FIT, host, kind)
	lesson_event("fit", host, kind)

/datum/eldritch_knowledge/base_plague/proc/gain_from_fit(mob/living/carbon/human/host)
	if(!plague_body || plague_body.stat == DEAD || plague_body.z != host.z || get_dist(plague_body, host) > HERETIC_PLAGUE_FIT_RANGE)
		return FALSE
	if(!GET_CLIENT(host) && !in_training())
		return FALSE
	if(!COOLDOWN_FINISHED(src, fit_gain))
		return FALSE
	COOLDOWN_START(src, fit_gain, strain?.strain_school == HERETIC_PLAGUE_SCHOOL_PNEUMONIC ? HERETIC_PLAGUE_PNEUMONIC_FIT_GAIN_GAP : HERETIC_PLAGUE_FIT_GAIN_GAP)
	gain_combat_resource()
	return TRUE

/// Новое поколение штамма: новый второй реагент лекарства у образца, носителей и заражённых вещей.
/datum/eldritch_knowledge/base_plague/proc/mutate()
	ensure_strain()
	var/new_cure = pick(GLOB.heretic_plague_cure_pool - strain.cure_reagent)
	strain.set_generation(strain.generation + 1, new_cure)
	for(var/mob/living/carbon/human/host as anything in hosts)
		strain_of(host)?.set_generation(strain.generation, new_cure)
	for(var/obj/item/item as anything in contaminated)
		var/datum/component/infective/infection = contaminated[item]
		for(var/datum/disease/heretic_plague/copy in infection.diseases)
			copy.set_generation(strain.generation, new_cure)
	archive_strain()
	outbreak_reported = 0
	notify_resource_changed()
	return strain.generation

/// Сколько носителей на станции уже видно анализатору.
/datum/eldritch_knowledge/base_plague/proc/visible_host_count()
	. = 0
	for(var/mob/living/carbon/human/host as anything in hosts)
		var/turf/spot = get_turf(host)
		var/datum/disease/heretic_plague/sick = strain_of(host)
		if(sick && host.stat != DEAD && spot && is_station_level(spot.z) && !(sick.visibility_flags & HIDDEN_SCANNER))
			.++

/// Пороги сводки не выше предела носителей: малой станции хватает и первого.
/datum/eldritch_knowledge/base_plague/proc/outbreak_thresholds()
	var/limit = host_limit()
	var/first = min(HERETIC_PLAGUE_OUTBREAK_FIRST, limit)
	var/second = min(HERETIC_PLAGUE_OUTBREAK_SECOND, limit)
	return second > first ? list(first, second) : list(first)

/// Биомонитор медбея сообщает о вспышке, когда видимых больных впервые за поколение становится столько, сколько в порогах сводки.
/datum/eldritch_knowledge/base_plague/proc/check_outbreak()
	var/list/thresholds = outbreak_thresholds()
	if(outbreak_reported >= thresholds[length(thresholds)])
		return FALSE
	var/sick_count = visible_host_count()
	var/threshold = 0
	for(var/step in thresholds)
		if(sick_count >= step)
			threshold = step
	if(threshold <= outbreak_reported || !heretic_plague_medical_ears())
		return FALSE
	var/message = "Биомонитор: у [sick_count] членов экипажа признаки одной и той же бактериальной инфекции. Лекарство назовёт анализатор здоровья у больного, спейсацилин сдерживает её рост."
	if(!paperwork_radio(message, RADIO_CHANNEL_MEDICAL))
		return FALSE
	outbreak_reported = threshold
	log_game("Биомонитор сообщает медбею о вспышке мора штамма [strain.strain_serial]: видимых больных [sick_count].")
	return TRUE

/proc/heretic_plague_medical_ears()
	for(var/mob/living/carbon/human/person as anything in GLOB.human_list)
		if(person.stat == DEAD || !GET_CLIENT(person))
			continue
		for(var/obj/item/radio/headset/headset in list(person.ears, person.ears_extra))
			if(headset.channels[RADIO_CHANNEL_MEDICAL])
				return TRUE
	for(var/mob/living/silicon/ai/ai as anything in GLOB.ai_list)
		if(ai.stat != DEAD && GET_CLIENT(ai))
			return TRUE
	return FALSE

/datum/eldritch_knowledge/base_plague/proc/set_school(school)
	ensure_strain()
	strain.set_school(school)
	for(var/mob/living/carbon/human/host as anything in hosts)
		strain_of(host)?.set_school(school)
	for(var/obj/item/item as anything in contaminated)
		var/datum/component/infective/infection = contaminated[item]
		for(var/datum/disease/heretic_plague/copy in infection.diseases)
			copy.set_school(school)
	notify_resource_changed()

/datum/eldritch_knowledge/base_plague/combat_resource_state()
	ensure_strain()
	. = "Носителей: [living_host_count()] из [host_limit()]."
	. += " Поколение штамма: [heretic_plague_roman(strain.generation)][strain.strain_school ? ", [heretic_plague_school_name(strain.strain_school)]" : ""]."
	. += " Лекарство медбея: [strain.cure_text]."
	if(length(contaminated))
		. += " Заражённых вещей: [length(contaminated)] из [HERETIC_PLAGUE_CONTAMINATE_LIMIT]."
	if(sterile_until > world.time)
		. += " Стерильно: Миазмы не копятся ещё [heretic_capture_seconds_left(sterile_until)] с."

/datum/eldritch_knowledge/base_plague/gain_combat_resource(amount = 1)
	if(amount > 0 && (sterile_until > world.time || !plague_body || plague_body.stat == DEAD))
		return
	combat_resource_max = ascension_active ? HERETIC_PLAGUE_ASCENDED_CAPACITY : HERETIC_PLAGUE_CAPACITY
	return ..()

/datum/eldritch_knowledge/base_plague/on_life(mob/user)
	if(user != plague_body)
		return
	if(plague_body.on_fire)
		sterilize("огонь")
	if(ascension_active && COOLDOWN_FINISHED(src, ascended_regen))
		COOLDOWN_START(src, ascended_regen, HERETIC_PLAGUE_ASCENDED_REGEN)
		gain_combat_resource()

/datum/eldritch_knowledge/base_plague/proc/on_body_exposed(atom/source, list/reagents, datum/reagents/holder, method, volume_modifier, show_message, from_gas)
	SIGNAL_HANDLER
	if(from_gas || (method != TOUCH && method != VAPOR))
		return
	for(var/datum/reagent/reagent as anything in reagents)
		if(istype(reagent, /datum/reagent/space_cleaner))
			sterilize("чистящая химия")
			return

/// Космоочиститель, стерилизин или огонь сжигают Миазмы; пока тело стерильно, новые не копятся.
/datum/eldritch_knowledge/base_plague/proc/sterilize(what)
	var/mob/living/body = plague_body
	if(!body || body.stat == DEAD)
		return FALSE
	var/fresh = sterile_until <= world.time
	sterile_until = world.time + HERETIC_PLAGUE_STERILE_TIME
	body.apply_status_effect(/datum/status_effect/heretic_plague_sterile)
	if(!fresh)
		return TRUE
	var/had = combat_resource
	gain_combat_resource(-HERETIC_PLAGUE_STERILE_DRAIN)
	notify_resource_changed()
	heretic_plague_sound(body, "sterilize", 40, TRUE)
	var/burnt = had - combat_resource
	var/loss = burnt ? "минус [burnt] [heretic_plague_miasma_word(burnt)]" : "Миазм и так не было"
	to_chat(body, span_userdanger("[capitalize(what)] выжигает заразу с кожи: [loss], [HERETIC_PLAGUE_STERILE_TIME / (1 SECONDS)] секунд новые не копятся."))
	lesson_event("sterilize", body, had)
	return TRUE

/datum/eldritch_knowledge/base_plague/on_mansus_grasp(atom/target, mob/user, proximity_flag, click_parameters)
	grasp_failure_reason = null
	grasp_infected_ref = null
	if(!proximity_flag || !can_use(user))
		return FALSE
	if(isitem(target))
		return user.a_intent == INTENT_HELP && contaminate(user, target)
	if(!isliving(target))
		return FALSE
	var/mob/living/victim = target
	if(victim.stat == DEAD || !heretic_can_affect(user, victim, chargecost = 0, notify = FALSE))
		return FALSE
	gain_combat_resource()
	if(ishuman(victim) && !strain_of(victim))
		var/reason = infection_block_reason(victim, TRUE)
		if(reason)
			to_chat(user, span_warning("Штамм не берёт [victim]: [reason]."))
		else if(infect_host(victim, knows(/datum/eldritch_knowledge/plague_grasp) ? HERETIC_PLAGUE_GRASP_STAGE : 1))
			grasp_infected_ref = WEAKREF(victim)
	lesson_event("grasp", victim)
	return TRUE

/datum/eldritch_knowledge/base_plague/proc/contaminable(obj/item/item)
	return istype(item, /obj/item/reagent_containers/food) || istype(item, /obj/item/reagent_containers/pill) || istype(item, /obj/item/reagent_containers/syringe) || istype(item, /obj/item/reagent_containers/glass)

/// Хватка в «Помощи» по еде, напитку, таблетке, шприцу или склянке: вещь заразна HERETIC_PLAGUE_CONTAMINATE_TIME.
/datum/eldritch_knowledge/base_plague/proc/contaminate(mob/living/user, obj/item/item)
	if(!contaminable(item))
		if(istype(item, /obj/item/reagent_containers))
			to_chat(user, span_warning("Это не заразить: годятся еда, напиток, таблетка, шприц, стакан или бутылка."))
		return FALSE
	if(contaminated[item])
		to_chat(user, span_warning("На этой вещи зараза уже есть."))
		return FALSE
	ensure_strain()
	while(length(contaminated) >= HERETIC_PLAGUE_CONTAMINATE_LIMIT)
		decontaminate(contaminated[1])
	var/datum/component/infective/infection = item.AddComponent(/datum/component/infective, strain.Copy(), HERETIC_PLAGUE_CONTAMINATE_TIME)
	if(QDELETED(infection))
		return FALSE
	contaminated[item] = infection
	RegisterSignal(infection, COMSIG_PARENT_QDELETING, PROC_REF(on_contamination_gone))
	RegisterSignal(item, COMSIG_PARENT_EXAMINE, PROC_REF(on_contaminated_examine))
	RegisterSignal(item, COMSIG_ATOM_EXPOSE_REAGENTS, PROC_REF(on_contaminated_exposed))
	RegisterSignal(item, COMSIG_ATOM_TAKE_DAMAGE, PROC_REF(on_contaminated_burned))
	if(!istype(item, /obj/item/reagent_containers/food/snacks))
		RegisterSignal(item, COMSIG_ITEM_PRE_ATTACK, PROC_REF(on_contaminated_used))
	mark_contaminated(item)
	to_chat(user, span_notice("Вы оставляете на вещи каплю заразы: [HERETIC_PLAGUE_CONTAMINATE_TIME / (1 MINUTES)] минут она заражает того, кто её съест, выпьет, вколет или возьмёт голой рукой. Заражённых вещей: [length(contaminated)] из [HERETIC_PLAGUE_CONTAMINATE_LIMIT]."))
	log_game("[key_name(user)] заражает [item] мором в [AREACOORD(item)].")
	lesson_event("contaminate", item)
	notify_resource_changed()
	return TRUE

/datum/eldritch_knowledge/base_plague/proc/mark_contaminated(obj/item/item)
	if(!plague_body)
		return
	item.remove_alt_appearance(HERETIC_PLAGUE_CONTAMINATED_KEY)
	var/image/drop = image(HERETIC_PLAGUE_FX_ICON, item, "contaminated")
	drop.appearance_flags = RESET_COLOR | RESET_ALPHA
	item.add_alt_appearance(/datum/atom_hud/alternate_appearance/basic/onePerson, HERETIC_PLAGUE_CONTAMINATED_KEY, drop, plague_body)

/datum/eldritch_knowledge/base_plague/proc/decontaminate(obj/item/item)
	var/datum/component/infective/infection = contaminated[item]
	forget_contaminated(item)
	qdel(infection)

/datum/eldritch_knowledge/base_plague/proc/forget_contaminated(obj/item/item)
	var/datum/component/infective/infection = contaminated[item]
	contaminated -= item
	if(infection)
		UnregisterSignal(infection, COMSIG_PARENT_QDELETING)
	UnregisterSignal(item, list(COMSIG_PARENT_EXAMINE, COMSIG_ATOM_EXPOSE_REAGENTS, COMSIG_ATOM_TAKE_DAMAGE, COMSIG_ITEM_PRE_ATTACK))
	item.remove_alt_appearance(HERETIC_PLAGUE_CONTAMINATED_KEY)
	notify_resource_changed()

/// Компонент заразы ушёл сам: истёк срок, уборка или вещь удалена.
/datum/eldritch_knowledge/base_plague/proc/on_contamination_gone(datum/component/infective/infection)
	SIGNAL_HANDLER
	for(var/obj/item/item as anything in contaminated)
		if(contaminated[item] == infection)
			forget_contaminated(item)
			return

/datum/eldritch_knowledge/base_plague/proc/on_contaminated_examine(obj/item/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(user == plague_body || get_dist(user, source) <= 1)
		examine_list += span_warning("На поверхности липкий зеленоватый налёт.")

/datum/eldritch_knowledge/base_plague/proc/on_contaminated_exposed(obj/item/source, list/reagents, datum/reagents/holder, method, volume_modifier, show_message, from_gas)
	SIGNAL_HANDLER
	for(var/datum/reagent/reagent as anything in reagents)
		if(istype(reagent, /datum/reagent/space_cleaner))
			decontaminate(source)
			return

/datum/eldritch_knowledge/base_plague/proc/on_contaminated_burned(obj/item/source, damage_amount, damage_type, damage_flag)
	SIGNAL_HANDLER
	if(damage_flag == FIRE)
		decontaminate(source)

/// Напиток, таблетка, шприц или склянка заражают того, на ком их применили.
/datum/eldritch_knowledge/base_plague/proc/on_contaminated_used(obj/item/source, atom/target, mob/user, params)
	SIGNAL_HANDLER
	var/datum/component/infective/infection = contaminated[source]
	if(!ishuman(target) || !infection)
		return
	var/mob/living/carbon/human/victim = target
	for(var/datum/disease/plague in infection.diseases)
		victim.ForceContractDisease(plague)

/datum/eldritch_knowledge/base_plague/on_eldritch_blade_damage(mob/living/target, mob/living/user, strike_damage)
	if(!istype(user.get_active_held_item(), /obj/item/melee/sickly_blade/plague) || !can_use(user) || target.stat == DEAD || !heretic_can_affect(user, target, chargecost = 0, notify = FALSE))
		return
	var/datum/disease/heretic_plague/sick = strain_of(target)
	if(sick)
		target.apply_damage(strain.strain_school == HERETIC_PLAGUE_SCHOOL_BUBONIC ? HERETIC_PLAGUE_BUBONIC_LANCET_BONUS : HERETIC_PLAGUE_LANCET_HOST_BONUS, BRUTE, user.zone_selected)
		if(COOLDOWN_FINISHED(src, blade_gain))
			COOLDOWN_START(src, blade_gain, HERETIC_PLAGUE_BLADE_GAIN_GAP)
			gain_combat_resource()
		lesson_event("lance", target)
		return
	if(ishuman(target) && prob(HERETIC_PLAGUE_LANCET_INFECT_CHANCE) && !infection_block_reason(target))
		var/mob/living/carbon/human/victim = target
		victim.ContactContractDisease(strain, user.zone_selected)

/datum/eldritch_knowledge/base_plague/proc/breath_block_reason(mob/living/user)
	if(!can_use(user))
		return "Способность недоступна вашему пути или текущему телу."
	if(combat_resource < HERETIC_PLAGUE_BREATH_COST)
		return "Не хватает Миазм: выдох стоит [HERETIC_PLAGUE_BREATH_COST]."
	return null

/// Чумной выдох: конус перед еретиком, кашель, выносливость и зараза по воздуху.
/datum/eldritch_knowledge/base_plague/proc/breath(mob/living/user)
	if(breath_block_reason(user) || !spend_combat_resource(HERETIC_PLAGUE_BREATH_COST))
		return FALSE
	ensure_strain()
	var/pneumonic = strain.strain_school == HERETIC_PLAGUE_SCHOOL_PNEUMONIC
	var/reach = pneumonic ? HERETIC_PLAGUE_PNEUMONIC_BREATH_RANGE : HERETIC_PLAGUE_BREATH_RANGE
	var/turf/origin = get_turf(user)
	var/facing = user.dir
	var/hit = 0
	for(var/mob/living/carbon/human/victim in range(reach, origin))
		if(victim == user || victim.stat == DEAD || !heretic_plague_in_cone(origin, victim, facing, reach))
			continue
		if(!disease_air_spread_walk(origin, get_turf(victim)) || !heretic_can_affect(user, victim, chargecost = 0, notify = FALSE))
			continue
		hit++
		victim.adjustStaminaLoss(HERETIC_PLAGUE_BREATH_STAMINA)
		var/datum/disease/heretic_plague/sick = strain_of(victim)
		if(sick)
			if(prob(HERETIC_PLAGUE_BREATH_RAISE_CHANCE))
				sick.raise_stage(1, HERETIC_PLAGUE_BREATH_RAISE_CAP)
			sick.fit(HERETIC_PLAGUE_FIT_COUGH)
			continue
		victim.emote("cough")
		if(!infection_block_reason(victim))
			heretic_plague_breathe_in(victim, strain)
	var/obj/effect/temp_visual/heretic_plague/breath/cloud = new(get_step(origin, facing) || origin)
	cloud.setDir(facing)
	heretic_plague_sound(user, "breath", 50, TRUE)
	user.visible_message(span_danger("[user] выдыхает густое зеленоватое облако."), span_notice("Вы выдыхаете мор."))
	log_combat(user, origin, "выдыхает Чумной выдох", addition = "задето: [hit]")
	lesson_event("breath", user, hit)
	return TRUE

/// Клетка цели в конусе 90 градусов перед источником и не дальше reach.
/proc/heretic_plague_in_cone(turf/origin, atom/target, facing, reach)
	var/turf/spot = get_turf(target)
	if(!origin || !spot || spot.z != origin.z || spot == origin || get_dist(origin, spot) > reach)
		return FALSE
	var/dx = spot.x - origin.x
	var/dy = spot.y - origin.y
	var/turf/ahead = get_step(origin, facing)
	if(!ahead)
		return FALSE
	var/fx = ahead.x - origin.x
	var/fy = ahead.y - origin.y
	return (dx * fx + dy * fy) >= 0.7 * sqrt(dx * dx + dy * dy) * sqrt(fx * fx + fy * fy)

/obj/effect/proc_holder/spell/self/heretic_plague/breath/can_cast(mob/user, skipcharge, silent)
	if(!..())
		return FALSE
	var/datum/eldritch_knowledge/base_plague/plague = plague_of(user)
	var/reason = plague.breath_block_reason(user)
	return heretic_check(user, !reason, silent, reason)

/obj/effect/proc_holder/spell/self/heretic_plague/breath/cast(list/targets, mob/living/user)
	var/datum/eldritch_knowledge/base_plague/plague = plague_of(user)
	if(!plague?.breath(user))
		heretic_revert_cast(user)
		return
	charge_max = plague.strain?.strain_school == HERETIC_PLAGUE_SCHOOL_PNEUMONIC ? HERETIC_PLAGUE_PNEUMONIC_BREATH_COOLDOWN : initial(charge_max)

/datum/eldritch_knowledge/plague_grasp/on_mansus_grasp(atom/target, mob/user, proximity_flag, click_parameters)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_plague/plague = heretic?.get_knowledge(/datum/eldritch_knowledge/base_plague)
	if(!proximity_flag || !ishuman(target) || !plague?.can_use(user) || !heretic_can_affect(user, target, chargecost = 0, notify = FALSE))
		return FALSE
	var/mob/living/carbon/human/victim = target
	if(victim.stat == DEAD)
		return FALSE
	if(plague.grasp_infected_ref?.resolve() == victim)
		plague.grasp_infected_ref = null
		return TRUE
	var/datum/disease/heretic_plague/sick = plague.strain_of(victim)
	if(!sick)
		return FALSE
	if(sick.stage >= HERETIC_PLAGUE_LANCE_STAGE)
		plague.lance_bubo(user, victim, sick)
		return TRUE
	sick.raise_stage(1, HERETIC_PLAGUE_GRASP_RAISE_CAP)
	sick.fit(HERETIC_PLAGUE_FIT_COUGH)
	plague.lesson_event("grasp_raise", victim, sick.stage)
	return TRUE

/// Вскрытый бубон: стадия не растёт, носитель ранен, брызги касанием заражают живых рядом или поднимают им стадию. Возвращает, скольких задело.
/datum/eldritch_knowledge/base_plague/proc/lance_bubo(mob/living/user, mob/living/carbon/human/victim, datum/disease/heretic_plague/sick)
	var/turf/center = get_turf(victim)
	victim.visible_message(span_danger("[user] вскрывает бубон на теле [victim], гной брызжет во все стороны!"), span_userdanger("Чужие пальцы вскрывают ваш бубон, горячий гной брызжет во все стороны!"))
	victim.apply_damage(HERETIC_PLAGUE_LANCE_BRUTE, BRUTE, BODY_ZONE_CHEST)
	sick.fit(HERETIC_PLAGUE_FIT_BURST)
	. = 0
	for(var/mob/living/carbon/human/neighbor in range(1, center))
		if(neighbor == victim || !disease_air_spread_walk(center, get_turf(neighbor)) || !heretic_can_affect(user, neighbor, chargecost = 0, notify = FALSE))
			continue
		var/datum/disease/heretic_plague/splashed = strain_of(neighbor)
		if(splashed)
			if(splashed.raise_stage(1, HERETIC_PLAGUE_GRASP_RAISE_CAP))
				.++
			continue
		if(infection_block_reason(neighbor))
			continue
		neighbor.ContactContractDisease(strain, BODY_ZONE_CHEST)
		if(strain_of(neighbor))
			.++
	log_combat(user, victim, "вскрывает бубон Касанием лекаря", addition = "стадия [sick.stage], брызги задели [.]")
	lesson_event("grasp_lance", victim, .)

/datum/status_effect/heretic_plague_sterile
	id = HERETIC_PLAGUE_STERILE_ALERT
	duration = HERETIC_PLAGUE_STERILE_TIME
	status_type = STATUS_EFFECT_REFRESH
	alert_type = /atom/movable/screen/alert/status_effect/heretic_plague_sterile

/atom/movable/screen/alert/status_effect/heretic_plague_sterile
	name = "Стерильно"
	desc = "Чистящая химия или огонь выжгли заразу с кожи: Миазмы не копятся, пока значок не пропадёт."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "plague_sterile"

/obj/item/melee/sickly_blade/plague
	name = "plague lancet"
	desc = "Длинный изогнутый ланцет: узкое лезвие в зеленоватой слизи и рыжих пятнах, а рукоять - мутный шприц, внутри которого шевелится муть. Им не лечат, им вскрывают."
	icon = 'modular_bluemoon/icons/obj/heretic_plague.dmi'
	icon_state = "plague_blade"
	item_state = "plague_blade"
	hitsound = HERETIC_PLAGUE_HIT_SFX
	attack_verb = list("slashed", "lanced", "pierced", "cut")
	route = PATH_PLAGUE
	mark_type = /datum/status_effect/eldritch/plague
	escape_noun = "Ланцет"
	escape_verb = "сломать"

/obj/item/melee/sickly_blade/plague/examine(mob/user)
	. = ..()
	if(!(IS_HERETIC(user) || IS_HERETIC_MONSTER(user)))
		return
	. += span_notice("По носителю Ланцет бьёт на [HERETIC_PLAGUE_LANCET_HOST_BONUS] сильнее (бубонный штамм - на [HERETIC_PLAGUE_BUBONIC_LANCET_BONUS]) и даёт Миазму не чаще раза в [HERETIC_PLAGUE_BLADE_GAIN_GAP / (1 SECONDS)] секунды, а здорового заражает с шансом [HERETIC_PLAGUE_LANCET_INFECT_CHANCE]%.")

#undef HERETIC_PLAGUE_CONTAMINATED_KEY
