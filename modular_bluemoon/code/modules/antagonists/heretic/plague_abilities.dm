#define HERETIC_PLAGUE_FEVER_CHECK (1 SECONDS)

/proc/heretic_plague_knowledge(mob/living/user, knowledge_type)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	return heretic?.get_knowledge(knowledge_type)

/// Отказ приёма возвращает Миазмы и при стерильности: запас не должен сгорать от того, что приём не состоялся.
/proc/heretic_plague_refund(datum/eldritch_knowledge/base_plague/plague, amount)
	if(QDELETED(plague) || amount <= 0)
		return
	plague.combat_resource = clamp(plague.combat_resource + amount, 0, plague.combat_resource_max)
	plague.notify_resource_changed()

/// Отрава приёмов Мора: слаймолюдей с TRAIT_TOXINLOVER не лечит, а бьёт ушибом, синтетикам портит систему.
/proc/heretic_plague_poison(mob/living/target, amount)
	if(QDELETED(target) || amount <= 0)
		return
	if(HAS_TRAIT(target, TRAIT_ROBOTIC_ORGANISM))
		target.adjustToxLoss(amount, toxins_type = TOX_SYSCORRUPT)
	else if(HAS_TRAIT(target, TRAIT_TOXINLOVER))
		target.adjustBruteLoss(amount)
	else
		target.adjustToxLoss(amount)

/// Спейсацилин или любой реагент лекарства штамма в крови сбивают бред.
/proc/heretic_plague_cure_in_blood(mob/living/victim, datum/disease/heretic_plague/sick)
	if(!victim?.reagents)
		return FALSE
	if(victim.reagents.has_reagent(/datum/reagent/medicine/spaceacillin))
		return TRUE
	for(var/cure in sick?.cures)
		if(victim.reagents.has_reagent(cure))
			return TRUE
	return FALSE

/datum/eldritch_knowledge/spell/plague_fever
	var/list/datum/status_effect/heretic_plague_fever/fevers = list()
	var/list/datum/status_effect/heretic_plague_fever_lure/lures = list()

/datum/eldritch_knowledge/spell/plague_fever/proc/fever_block_reason(mob/living/user, mob/living/target, check_cost = TRUE)
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_knowledge(user, /datum/eldritch_knowledge/base_plague)
	if(!plague?.can_use(user))
		return "Способность недоступна вашему пути или текущему телу."
	if(!ishuman(target))
		return "Лихорадочный бред берёт только носителя мора."
	var/reason = heretic_capture_block_reason(user, target, HERETIC_PLAGUE_CAPTURE)
	if(reason)
		return reason
	if(!isturf(target.loc) || target.z != user.z || get_dist(user, target) > HERETIC_PLAGUE_FEVER_RANGE)
		return "Цель должна быть не дальше [HERETIC_PLAGUE_FEVER_RANGE] клеток на вашем этаже."
	var/datum/disease/heretic_plague/sick = plague.strain_of(target)
	if(!sick)
		return "[target] не болеет вашим штаммом: сначала заразите."
	if(sick.stage < HERETIC_PLAGUE_FEVER_MIN_STAGE && plague.strain.strain_school != HERETIC_PLAGUE_SCHOOL_SEPTIC)
		return "Мор у [target] ещё в инкубации: бред берёт носителя со стадии [HERETIC_PLAGUE_FEVER_MIN_STAGE]."
	if(heretic_plague_cure_in_blood(target, sick))
		return "В крови [target] спейсацилин или лекарство: жар не поднимется."
	if(target.has_status_effect(/datum/status_effect/heretic_plague_fever))
		return "[target] уже в бреду."
	if(target.has_status_effect(/datum/status_effect/heretic_plague_fever_lure))
		return "[target] уже бредёт в жару."
	if(check_cost && plague.combat_resource < HERETIC_PLAGUE_FEVER_COST)
		return "Нужно [HERETIC_PLAGUE_FEVER_COST] Миазмы, сейчас [plague.combat_resource]."
	return null

/// Мухи кружат над носителем HERETIC_PLAGUE_FEVER_TELEGRAPH, затем он падает в бреду; null - приём пошёл, иначе причина отказа.
/datum/eldritch_knowledge/spell/plague_fever/proc/start_fever(mob/living/user, mob/living/target)
	var/reason = fever_block_reason(user, target)
	if(reason)
		return reason
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_knowledge(user, /datum/eldritch_knowledge/base_plague)
	if(!plague.spend_combat_resource(HERETIC_PLAGUE_FEVER_COST))
		return "Нужно [HERETIC_PLAGUE_FEVER_COST] Миазмы."
	new /obj/effect/temp_visual/heretic_plague/fever_flies(get_turf(target))
	heretic_plague_sound(target, "fever", 40, TRUE)
	to_chat(target, span_userdanger("Над вами гудят мухи, и по телу катится жар! Спейсацилин или лекарство от мора в крови собьют его."))
	addtimer(CALLBACK(src, PROC_REF(fever_land), WEAKREF(user), WEAKREF(target)), HERETIC_PLAGUE_FEVER_TELEGRAPH)
	return null

/datum/eldritch_knowledge/spell/plague_fever/proc/fever_land(datum/weakref/user_ref, datum/weakref/target_ref)
	var/mob/living/user = user_ref?.resolve()
	var/mob/living/target = target_ref?.resolve()
	if(QDELETED(user))
		return FALSE
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_knowledge(user, /datum/eldritch_knowledge/base_plague)
	var/reason = QDELETED(target) ? "Цели больше нет." : fever_block_reason(user, target, FALSE)
	var/datum/disease/heretic_plague/sick = reason ? null : plague.strain_of(target)
	var/lure = sick && sick.stage < HERETIC_PLAGUE_FEVER_MIN_STAGE
	var/datum/status_effect/fever = reason ? null : target.apply_status_effect(lure ? /datum/status_effect/heretic_plague_fever_lure : /datum/status_effect/heretic_plague_fever, plague, src)
	if(!fever)
		heretic_plague_refund(plague, HERETIC_PLAGUE_FEVER_COST)
		heretic_refund_capture(user, /obj/effect/proc_holder/spell/pointed/heretic_plague/fever, "Бред сорвался. [reason || "Жар не взял цель."] Миазмы возвращены.")
		return FALSE
	if(lure)
		to_chat(user, span_notice("Мор у [target] ещё в инкубации: жар ведёт носителя к вам, но с ног не валит. Сердце возьмёт его со стадии [HERETIC_PLAGUE_FEVER_MIN_STAGE] - Вскрытие метки поднимет стадию сразу."))
		log_combat(user, target, "ведёт жаром Лихорадочного бреда Мора", addition = "стадия [sick.stage], без падения")
		log_game("[key_name(user)] ведёт жаром Лихорадочного бреда Мора [key_name(target)] (стадия [sick.stage]) в [AREACOORD(target)].")
		return TRUE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	heretic?.advance_combat_deed(target, PATH_PLAGUE)
	log_combat(user, target, "валит Лихорадочным бредом Мора")
	plague.lesson_event("fever", target)
	return TRUE

/datum/eldritch_knowledge/spell/plague_fever/pocket_door(mob/living/user, mob/living/victim)
	if(!door_holds(user, victim))
		return null
	return list("name" = "в мор", "text" = "Мухи облепляют бредящего [victim] гудящим коконом и тянут в чумной лазарет изнанки.", "time" = HERETIC_POCKET_PULL_TIME, "check" = CALLBACK(src, PROC_REF(door_holds), user, victim))

/// Цель бредит от этого знания, еретик рядом.
/datum/eldritch_knowledge/spell/plague_fever/proc/door_holds(mob/living/user, mob/living/victim)
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_knowledge(user, /datum/eldritch_knowledge/base_plague)
	if(!plague?.can_use(user) || QDELETED(victim) || !isturf(victim.loc) || victim.z != user.z || get_dist(user, victim) > 1)
		return FALSE
	var/datum/status_effect/heretic_plague_fever/fever = victim.has_status_effect(/datum/status_effect/heretic_plague_fever)
	return fever?.fever_ref?.resolve() == src

/datum/eldritch_knowledge/spell/plague_fever/proc/end_fevers()
	for(var/datum/status_effect/fever as anything in fevers + lures)
		qdel(fever)
	fevers.Cut()
	lures.Cut()

/datum/eldritch_knowledge/spell/plague_fever/on_lose(mob/user)
	end_fevers()
	return ..()

/datum/eldritch_knowledge/spell/plague_fever/Destroy()
	end_fevers()
	return ..()

/obj/effect/proc_holder/spell/pointed/heretic_plague/fever/can_target(atom/target, mob/user, silent)
	var/datum/eldritch_knowledge/spell/plague_fever/fever = heretic_plague_knowledge(user, /datum/eldritch_knowledge/spell/plague_fever)
	var/reason = fever ? fever.fever_block_reason(user, target) : "Способность недоступна вашему пути или текущему телу."
	return heretic_check(user, !reason, silent, reason)

/obj/effect/proc_holder/spell/pointed/heretic_plague/fever/cast(list/targets, mob/living/user)
	var/datum/eldritch_knowledge/spell/plague_fever/fever = heretic_plague_knowledge(user, /datum/eldritch_knowledge/spell/plague_fever)
	var/reason = (fever && length(targets)) ? fever.start_fever(user, targets[1]) : "Способность недоступна вашему пути или текущему телу."
	if(reason)
		heretic_revert_cast(user, reason)

/datum/status_effect/heretic_plague_fever
	id = "heretic_plague_fever"
	duration = HERETIC_PLAGUE_FEVER_TIME
	tick_interval = HERETIC_PLAGUE_FEVER_CHECK
	status_type = STATUS_EFFECT_UNIQUE
	on_remove_on_mob_delete = TRUE
	alert_type = /atom/movable/screen/alert/status_effect/heretic_plague_fever
	examine_text = span_warning("SUBJECTPRONOUN мечется в жару и бормочет бессвязное, над телом кружат мухи. Укол спейсацилина или нулевой жезл сорвут бред, растолкать можно за 2 секунды.")
	var/datum/weakref/plague_ref
	var/datum/weakref/fever_ref
	var/mob/living/holder
	var/applied = FALSE
	var/held_since = 0
	var/next_cough = 0
	var/mutable_appearance/swirl
	/// Когда кончаются падение и обездвиживание бреда.
	var/stun_until = 0
	/// Когда кончались бы чужие падение и обездвиживание, бывшие до бреда.
	var/knockdown_before = 0
	var/immobilize_before = 0

/datum/status_effect/heretic_plague_fever/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_plague/plague, datum/eldritch_knowledge/spell/plague_fever/fever)
	plague_ref = WEAKREF(plague)
	fever_ref = WEAKREF(fever)
	holder = plague?.plague_body
	if(plague?.strain?.strain_school == HERETIC_PLAGUE_SCHOOL_SEPTIC)
		duration = HERETIC_PLAGUE_SEPTIC_FEVER_TIME
	return ..()

/datum/status_effect/heretic_plague_fever/on_apply()
	. = ..()
	var/datum/eldritch_knowledge/base_plague/plague = plague_ref?.resolve()
	var/datum/eldritch_knowledge/spell/plague_fever/fever = fever_ref?.resolve()
	if(!. || !plague || !fever || QDELETED(holder) || owner.stat == DEAD || !plague.strain_of(owner))
		return FALSE
	applied = TRUE
	held_since = world.time
	next_cough = world.time + HERETIC_PLAGUE_FEVER_COUGH_PERIOD
	fever.fevers += src
	RegisterSignal(owner, COMSIG_LIVING_HERETIC_CAPTURE_SHAKEN, PROC_REF(on_shaken))
	RegisterSignal(owner, COMSIG_LIVING_HERETIC_SACRIFICE_STARTING, PROC_REF(on_sacrifice_starting))
	RegisterSignal(owner, COMSIG_PARENT_ATTACKBY, PROC_REF(on_attackby))
	RegisterSignal(owner, COMSIG_ATOM_UPDATE_OVERLAYS, PROC_REF(on_overlays))
	RegisterSignal(owner, COMSIG_LIVING_DEATH, PROC_REF(on_death))
	RegisterSignal(owner, COMSIG_MOB_SAY, PROC_REF(on_say))
	RegisterSignal(holder, COMSIG_PARENT_QDELETING, PROC_REF(on_holder_deleted))
	heretic_capture_hold(owner, HERETIC_PLAGUE_CAPTURE)
	knockdown_before = world.time + owner.AmountKnockdown()
	immobilize_before = world.time + owner.AmountImmobilized()
	stun_until = world.time + duration
	owner.Knockdown(duration)
	owner.Immobilize(duration)
	swirl = mutable_appearance(HERETIC_PLAGUE_FX_ICON, "fever_swirl", ABOVE_MOB_LAYER)
	swirl.appearance_flags = RESET_COLOR | KEEP_APART
	owner.update_icon()
	owner.visible_message(span_danger("[owner] валится на пол в лихорадке и бормочет что-то бессвязное, над ним кружат мухи!"), span_userdanger("Жар валит вас с ног, вместо слов выходит бессвязный бред! Спейсацилин или лекарство от мора в крови, нулевой жезл или тот, кто растолкает вас за 2 секунды, собьют его."))
	return TRUE

/datum/status_effect/heretic_plague_fever/tick()
	var/reason = break_reason()
	if(reason)
		release(reason)
		return
	if(world.time < next_cough)
		return
	next_cough = world.time + HERETIC_PLAGUE_FEVER_COUGH_PERIOD
	var/datum/eldritch_knowledge/base_plague/plague = plague_ref?.resolve()
	var/datum/disease/heretic_plague/sick = plague?.strain_of(owner)
	sick?.fit(HERETIC_PLAGUE_FIT_COUGH)

/// Почему бред должен сорваться прямо сейчас, или null.
/datum/status_effect/heretic_plague_fever/proc/break_reason()
	var/datum/eldritch_knowledge/base_plague/plague = plague_ref?.resolve()
	return heretic_plague_fever_break_reason(owner, holder, plague?.strain_of(owner))

/// Общее для Бреда и жара в инкубации: почему жар у victim спадает прямо сейчас, или null.
/proc/heretic_plague_fever_break_reason(mob/living/victim, mob/living/holder, datum/disease/heretic_plague/sick)
	if(!sick)
		return "мор отступил"
	if(heretic_plague_cure_in_blood(victim, sick))
		return "лекарство в крови сбило жар"
	if(QDELETED(holder) || holder.stat == DEAD)
		return "лекарь мора мёртв"
	var/turf/holder_turf = get_turf(holder)
	var/turf/victim_turf = get_turf(victim)
	if(!holder_turf || !victim_turf || holder_turf.z != victim_turf.z || get_dist(holder_turf, victim_turf) > HERETIC_PLAGUE_FEVER_BREAK_RANGE)
		return "лекарь мора слишком далеко"
	if(!heretic_can_affect(holder, victim, chargecost = 0, notify = FALSE))
		return "защита от магии сбила жар"
	return null

/datum/status_effect/heretic_plague_fever/proc/on_attackby(datum/source, obj/item/item, mob/living/user, params)
	SIGNAL_HANDLER
	if(!istype(item, /obj/item/nullrod) || !isliving(user) || IS_HERETIC(user) || IS_HERETIC_MONSTER(user))
		return NONE
	release("нулевой жезл [user] разогнал мух")
	return COMPONENT_NO_AFTERATTACK

/// Вместо слов бредящий бормочет бессвязное; в логе речи остаётся сказанное.
/datum/status_effect/heretic_plague_fever/proc/on_say(datum/source, list/speech_args)
	SIGNAL_HANDLER
	speech_args[SPEECH_MESSAGE] = heretic_plague_fever_babble(speech_args[SPEECH_MESSAGE])

/datum/status_effect/heretic_plague_fever/proc/on_overlays(atom/source, list/overlays)
	SIGNAL_HANDLER
	if(swirl)
		overlays += swirl

/datum/status_effect/heretic_plague_fever/proc/on_shaken(datum/source)
	SIGNAL_HANDLER
	release("встряска привела в чувство")

/datum/status_effect/heretic_plague_fever/proc/on_sacrifice_starting(datum/source)
	SIGNAL_HANDLER
	stun_until = 0
	qdel(src)

/datum/status_effect/heretic_plague_fever/proc/on_death(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/datum/status_effect/heretic_plague_fever/proc/on_holder_deleted(datum/source)
	SIGNAL_HANDLER
	release("лекарь мора исчез")

/// reason - со строчной буквы, без точки: «Жар у X спадает: reason.»
/datum/status_effect/heretic_plague_fever/proc/release(reason)
	if(QDELETED(src))
		return
	if(reason)
		owner.visible_message(span_notice("Жар у [owner] спадает: [reason]."), span_notice("Жар отпускает, мысли проясняются."))
	heretic_plague_sound(owner, "fever_end", 40, TRUE)
	if(!QDELETED(holder) && reason)
		to_chat(holder, span_warning("Бред у [owner] сорван: [reason]."))
	qdel(src)

/// Снимает только свои падение и обездвиживание: чужие, бывшие до бреда или продлённые после, остаются.
/datum/status_effect/heretic_plague_fever/proc/drop_own_stuns()
	if(stun_until <= world.time)
		return
	if(world.time + owner.AmountKnockdown() <= stun_until)
		owner.SetKnockdown(max(knockdown_before - world.time, 0))
	if(world.time + owner.AmountImmobilized() <= stun_until)
		owner.SetImmobilized(max(immobilize_before - world.time, 0))
	stun_until = 0

/datum/status_effect/heretic_plague_fever/on_remove()
	if(applied)
		applied = FALSE
		UnregisterSignal(owner, list(COMSIG_LIVING_HERETIC_CAPTURE_SHAKEN, COMSIG_LIVING_HERETIC_SACRIFICE_STARTING, COMSIG_PARENT_ATTACKBY, COMSIG_ATOM_UPDATE_OVERLAYS, COMSIG_LIVING_DEATH, COMSIG_MOB_SAY))
		if(holder)
			UnregisterSignal(holder, COMSIG_PARENT_QDELETING)
		drop_own_stuns()
		swirl = null
		owner.update_icon()
		var/datum/eldritch_knowledge/spell/plague_fever/fever = fever_ref?.resolve()
		fever?.fevers -= src
		var/datum/eldritch_knowledge/base_plague/plague = plague_ref?.resolve()
		plague?.lesson_event("fever_end", owner)
		heretic_capture_unhold(owner, HERETIC_PLAGUE_CAPTURE)
		heretic_capture_release(owner, HERETIC_PLAGUE_CAPTURE, 0, heretic_capture_held_for(held_since))
	holder = null
	plague_ref = null
	fever_ref = null
	return ..()

/atom/movable/screen/alert/status_effect/heretic_plague_fever
	name = "Лихорадочный бред"
	desc = "Жар валит вас с ног, вместо слов выходит бессвязный бред, а каждые 2 секунды вас бьёт кашель. Бред сорвут спейсацилин или лекарство от мора в крови, нулевой жезл, тот, кто растолкает вас за 2 секунды, или отход от лекаря мора дальше 9 клеток."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "plague_fever"

/// Бессвязное бормотание в жару вместо сказанного: по обрывку на слово, не больше четырёх.
/proc/heretic_plague_fever_babble(message)
	var/static/list/mutters = list("м-мухи...", "жа-арко...", "ммм...", "пить...", "уйдите...", "гниёт...", "колокол...", "кха-а...", "мама...", "не трогайте...", "горит...", "кто там...")
	var/words = clamp(length(splittext(trim(message), " ")), 1, 4)
	var/list/said = list()
	for(var/index in 1 to words)
		said += pick(mutters)
	return jointext(said, " ")

/// Септический Бред на носителе в инкубации: не валит, а ведёт его к лекарю мора несколько шагов.
/datum/status_effect/heretic_plague_fever_lure
	id = "heretic_plague_fever_lure"
	duration = HERETIC_PLAGUE_FEVER_LURE_TIME
	tick_interval = HERETIC_PLAGUE_FEVER_LURE_STEP
	status_type = STATUS_EFFECT_UNIQUE
	on_remove_on_mob_delete = TRUE
	alert_type = /atom/movable/screen/alert/status_effect/heretic_plague_fever_lure
	examine_text = span_warning("SUBJECTPRONOUN бредёт в жару, будто на чей-то зов, и бормочет бессвязное. Встряска, укол спейсацилина или нулевой жезл приведут в чувство.")
	var/datum/weakref/plague_ref
	var/datum/weakref/fever_ref
	var/mob/living/holder
	var/applied = FALSE
	var/released = FALSE
	var/shied = FALSE
	var/steps_left = HERETIC_PLAGUE_FEVER_LURE_STEPS
	var/next_cough = 0
	var/mutable_appearance/swirl

/datum/status_effect/heretic_plague_fever_lure/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_plague/plague, datum/eldritch_knowledge/spell/plague_fever/fever)
	plague_ref = WEAKREF(plague)
	fever_ref = WEAKREF(fever)
	holder = plague?.plague_body
	. = ..()
	if(linked_alert)
		linked_alert.desc = "Жар туманит голову: ноги [HERETIC_PLAGUE_FEVER_LURE_TIME / (1 SECONDS)] секунды сами несут вас куда-то, а слова путаются. Раньше жар собьют спейсацилин или лекарство от мора в крови, нулевой жезл или встряска пустой рукой на «Помощи»."

/datum/status_effect/heretic_plague_fever_lure/on_apply()
	. = ..()
	var/datum/eldritch_knowledge/base_plague/plague = plague_ref?.resolve()
	var/datum/eldritch_knowledge/spell/plague_fever/fever = fever_ref?.resolve()
	if(!. || !plague || !fever || QDELETED(holder) || owner.stat == DEAD || !plague.strain_of(owner))
		return FALSE
	applied = TRUE
	next_cough = world.time + HERETIC_PLAGUE_FEVER_COUGH_PERIOD
	fever.lures += src
	ADD_TRAIT(owner, TRAIT_MOBILITY_NOMOVE, id)
	RegisterSignal(owner, COMSIG_LIVING_HERETIC_CAPTURE_SHAKEN, PROC_REF(on_shaken))
	RegisterSignal(owner, COMSIG_CARBON_PRE_MISC_HELP, PROC_REF(on_help))
	RegisterSignal(owner, COMSIG_PARENT_ATTACKBY, PROC_REF(on_attackby))
	RegisterSignal(owner, COMSIG_ATOM_UPDATE_OVERLAYS, PROC_REF(on_overlays))
	RegisterSignal(owner, COMSIG_LIVING_DEATH, PROC_REF(on_death))
	RegisterSignal(owner, COMSIG_MOB_SAY, PROC_REF(on_say))
	RegisterSignal(holder, COMSIG_PARENT_QDELETING, PROC_REF(on_holder_deleted))
	swirl = mutable_appearance(HERETIC_PLAGUE_FX_ICON, "fever_swirl", ABOVE_MOB_LAYER)
	swirl.appearance_flags = RESET_COLOR | KEEP_APART
	owner.update_icon()
	owner.visible_message(span_danger("[owner] вздрагивает в жару и бредёт куда-то, бормоча бессвязное!"), span_userdanger("Жар туманит голову, и ноги сами несут вас куда-то! Встряска, спейсацилин или лекарство от мора в крови собьют его."))
	step_toward_holder()
	return TRUE

/datum/status_effect/heretic_plague_fever_lure/tick()
	var/datum/eldritch_knowledge/base_plague/plague = plague_ref?.resolve()
	var/datum/disease/heretic_plague/sick = plague?.strain_of(owner)
	var/reason = heretic_plague_fever_break_reason(owner, holder, sick)
	if(reason)
		release(reason)
		return
	if(world.time >= next_cough)
		next_cough = world.time + HERETIC_PLAGUE_FEVER_COUGH_PERIOD
		sick.fit(HERETIC_PLAGUE_FIT_COUGH)
	step_toward_holder()

/// Ведомый идёт сам, только пока ничто его не держит, он на ногах и игрок не отключился.
/datum/status_effect/heretic_plague_fever_lure/proc/can_walk()
	if(owner.stat != CONSCIOUS || (owner.key && !GET_CLIENT(owner)) || !isturf(owner.loc) || owner.buckled || owner.pulledby || owner.lying || owner.resting || LAZYLEN(owner.targeted_by))
		return FALSE
	if(owner.incapacitated() || owner.IsImmobilized() || owner.IsKnockdown() || owner.IsSleeping() || HAS_TRAIT(owner, TRAIT_HERETIC_CAPTURE_HOLD))
		return FALSE
	var/mob/living/carbon/carbon_owner = owner
	return !istype(carbon_owner) || !carbon_owner.legcuffed

/datum/status_effect/heretic_plague_fever_lure/proc/step_toward_holder()
	if(steps_left <= 0 || QDELETED(holder) || !can_walk())
		return FALSE
	var/turf/here = get_turf(owner)
	var/turf/goal = get_turf(holder)
	if(!here || !goal || here.z != goal.z || get_dist(here, goal) <= 1)
		return FALSE
	var/direction = get_dir(here, goal)
	for(var/step_direction in list(direction, turn(direction, 45), turn(direction, -45)))
		var/turf/next = get_step(here, step_direction)
		if(!heretic_plague_lure_step_safe(here, next, step_direction) || get_dist(next, goal) >= get_dist(here, goal))
			continue
		var/hazard = heretic_step_hazard(here, next, step_direction, owner)
		if(hazard)
			if(!shied && hazard != HERETIC_HIDDEN_HAZARD)
				shied = TRUE
				owner.visible_message(span_warning("[owner] в жару шарахается от [hazard]."), span_warning("Ноги сами шарахаются от [hazard]."))
			continue
		owner.Move(next, step_direction)
		if(owner.loc != here)
			steps_left--
			return TRUE
	return FALSE

/datum/status_effect/heretic_plague_fever_lure/proc/on_help(datum/source, mob/living/helper)
	SIGNAL_HANDLER
	if(isliving(helper) && helper != owner && !IS_HERETIC(helper) && !IS_HERETIC_MONSTER(helper))
		log_game("[key_name(helper)] встряской сбивает жар Мора у [key_name(owner)] в [AREACOORD(owner)].")
		release("[helper] встряхивает [owner]")
	return NONE

/datum/status_effect/heretic_plague_fever_lure/proc/on_shaken(datum/source)
	SIGNAL_HANDLER
	release("встряска привела в чувство")

/datum/status_effect/heretic_plague_fever_lure/proc/on_attackby(datum/source, obj/item/item, mob/living/user, params)
	SIGNAL_HANDLER
	if(!istype(item, /obj/item/nullrod) || !isliving(user) || IS_HERETIC(user) || IS_HERETIC_MONSTER(user))
		return NONE
	release("нулевой жезл [user] разогнал мух")
	return COMPONENT_NO_AFTERATTACK

/datum/status_effect/heretic_plague_fever_lure/proc/on_say(datum/source, list/speech_args)
	SIGNAL_HANDLER
	speech_args[SPEECH_MESSAGE] = heretic_plague_fever_babble(speech_args[SPEECH_MESSAGE])

/datum/status_effect/heretic_plague_fever_lure/proc/on_overlays(atom/source, list/overlays)
	SIGNAL_HANDLER
	if(swirl)
		overlays += swirl

/datum/status_effect/heretic_plague_fever_lure/proc/on_death(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/datum/status_effect/heretic_plague_fever_lure/proc/on_holder_deleted(datum/source)
	SIGNAL_HANDLER
	release("лекарь мора исчез")

/// reason - со строчной буквы, без точки.
/datum/status_effect/heretic_plague_fever_lure/proc/release(reason)
	if(QDELETED(src))
		return
	released = TRUE
	if(reason)
		owner.visible_message(span_notice("Жар у [owner] спадает: [reason]."), span_notice("Жар отпускает, ноги снова слушаются."))
		if(!QDELETED(holder))
			to_chat(holder, span_warning("Жар у [owner] сорван: [reason]."))
	heretic_plague_sound(owner, "fever_end", 30, TRUE)
	qdel(src)

/datum/status_effect/heretic_plague_fever_lure/on_remove()
	if(applied)
		applied = FALSE
		UnregisterSignal(owner, list(COMSIG_LIVING_HERETIC_CAPTURE_SHAKEN, COMSIG_CARBON_PRE_MISC_HELP, COMSIG_PARENT_ATTACKBY, COMSIG_ATOM_UPDATE_OVERLAYS, COMSIG_LIVING_DEATH, COMSIG_MOB_SAY))
		if(holder)
			UnregisterSignal(holder, COMSIG_PARENT_QDELETING)
		REMOVE_TRAIT(owner, TRAIT_MOBILITY_NOMOVE, id)
		swirl = null
		owner.update_icon()
		var/datum/eldritch_knowledge/spell/plague_fever/fever = fever_ref?.resolve()
		fever?.lures -= src
		if(!released && owner.stat != DEAD)
			to_chat(owner, span_notice("Жар отпускает, ноги снова слушаются."))
	holder = null
	plague_ref = null
	fever_ref = null
	return ..()

/atom/movable/screen/alert/status_effect/heretic_plague_fever_lure
	name = "Жар зовёт"
	desc = "Жар туманит голову: ноги сами несут вас куда-то, а слова путаются."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "plague_fever"

/// Шаг ведомого жаром: только на открытую клетку с полом, без космоса, пропасти, лавы, закрытых дверей и окон. Проходимую опасность (огонь, поле, мины) отдельно проверяет heretic_step_hazard.
/proc/heretic_plague_lure_step_safe(turf/here, turf/next, direction)
	if(!here || !isopenturf(next) || isgroundlessturf(next) || next.is_blocked_turf(exclude_mobs = TRUE) || heretic_plague_tile_crowded(next))
		return FALSE
	return heretic_step_open(here, next) && heretic_diagonal_step_safe(here, direction)

/datum/eldritch_knowledge/plague_mark
	var/obj/effect/proc_holder/spell/self/heretic_plague/strain/strain_power

/datum/eldritch_knowledge/plague_mark/on_mansus_grasp(atom/target, mob/user, proximity_flag, click_parameters)
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_knowledge(user, /datum/eldritch_knowledge/base_plague)
	if(!proximity_flag || !plague?.can_use(user) || !isliving(target) || !heretic_can_affect(user, target, chargecost = 0, notify = FALSE))
		return FALSE
	var/mob/living/victim = target
	if(victim.stat == DEAD)
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(victim.apply_status_effect(/datum/status_effect/eldritch/plague, plague, victim.mind && heretic?.hunt_target == victim.mind))
		heretic_plague_sound(victim, "mark", 40, TRUE)
		plague.lesson_event("mark", victim)
	return TRUE

/datum/eldritch_knowledge/plague_mark/on_body_gain(mob/living/user)
	. = ..()
	refresh_strain_power(user)

/// До выбора штамма у еретика кнопка «Штамм»; выбор один на раунд, после него кнопка уходит.
/datum/eldritch_knowledge/plague_mark/proc/refresh_strain_power(mob/living/user)
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_knowledge(user, /datum/eldritch_knowledge/base_plague)
	if(!user?.mind || !plague)
		QDEL_NULL(strain_power)
		return
	plague.ensure_strain()
	if(plague.strain.strain_school)
		QDEL_NULL(strain_power)
		return
	if(QDELETED(strain_power))
		strain_power = new
		user.mind.AddSpell(strain_power)

/datum/eldritch_knowledge/plague_mark/proc/strain_block_reason(mob/living/user)
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_knowledge(user, /datum/eldritch_knowledge/base_plague)
	if(!plague?.can_use(user, TRUE))
		return "Способность недоступна вашему пути или текущему телу."
	plague.ensure_strain()
	var/school = plague.strain.strain_school
	if(school)
		return "Штамм уже [heretic_plague_school_name(school)]: выбор один на раунд."
	return null

/datum/eldritch_knowledge/plague_mark/proc/open_strain_menu(mob/living/user)
	var/reason = strain_block_reason(user)
	if(reason)
		return reason
	var/static/list/options = list(
		HERETIC_PLAGUE_SCHOOL_PNEUMONIC = "Лёгочный: кашель дальше, Выдох шире и чаще",
		HERETIC_PLAGUE_SCHOOL_BUBONIC = "Бубонный: Ланцет и Вскрытие сильнее, бубоны лопаются чаще",
		HERETIC_PLAGUE_SCHOOL_SEPTIC = "Септический: стадии быстрее, Бред длиннее, стадию 1 ведёт к вам",
	)
	var/list/choices = list()
	var/list/ids = list()
	for(var/school in options)
		choices[options[school]] = image(icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi', icon_state = "plague_strain_[school]")
		ids[options[school]] = school
	var/choice = show_radial_menu(user, user, choices, tooltips = TRUE)
	var/school = choice ? ids[choice] : null
	if(!school || tgui_alert(user, "Штамм «[heretic_plague_school_name(school)]» выбирается один раз на раунд. Выбрать?", "Штамм", list("Выбрать", "Подумать")) != "Выбрать")
		return "Штамм не выбран: кнопка «Штамм» подождёт."
	return choose_strain(user, school)

/// Школа пишется в образец штамма и сразу во всех носителей и заражённые вещи; null - выбрано.
/datum/eldritch_knowledge/plague_mark/proc/choose_strain(mob/living/user, school)
	var/reason = strain_block_reason(user)
	if(reason)
		return reason
	if(!heretic_plague_school_name(school))
		return "Такого штамма нет."
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_knowledge(user, /datum/eldritch_knowledge/base_plague)
	plague.set_school(school)
	new /obj/effect/temp_visual/heretic_plague/burst(get_turf(user))
	heretic_plague_sound(user, "mutation", 45)
	var/static/list/chosen_texts = list(
		HERETIC_PLAGUE_SCHOOL_PNEUMONIC = "Мор уходит в лёгкие: носители кашляют дальше, Выдох шире и чаще, а их приступы кормят вас чаще.",
		HERETIC_PLAGUE_SCHOOL_BUBONIC = "Мор уходит в лимфу: бубоны лопаются вдвое чаще, Ланцет и Вскрытие бьют сильнее, касание заразнее.",
		HERETIC_PLAGUE_SCHOOL_SEPTIC = "Мор уходит в кровь: стадии растут быстрее, Бред длиннее, а носителя стадии 1 не валит, но [HERETIC_PLAGUE_FEVER_LURE_TIME / (1 SECONDS)] секунды ведёт к вам; анализатор слеп до стадии [HERETIC_PLAGUE_SEPTIC_VISIBLE_STAGE].",
	)
	to_chat(user, span_eldritch(chosen_texts[school]))
	log_game("[key_name(user)] выбирает штамм Мора «[heretic_plague_school_name(school)]» в [AREACOORD(user)].")
	plague.lesson_event("strain", user, school)
	refresh_strain_power(user)
	return null

/datum/eldritch_knowledge/plague_mark/on_lose(mob/user)
	QDEL_NULL(strain_power)
	return ..()

/datum/eldritch_knowledge/plague_mark/Destroy()
	QDEL_NULL(strain_power)
	return ..()

/obj/effect/proc_holder/spell/self/heretic_plague/strain/can_cast(mob/user, skipcharge, silent)
	if(!..())
		return FALSE
	var/datum/eldritch_knowledge/plague_mark/mark = heretic_plague_knowledge(user, /datum/eldritch_knowledge/plague_mark)
	var/reason = mark ? mark.strain_block_reason(user) : "Штамм выбирается вместе с Меткой мора."
	return heretic_check(user, !reason, silent, reason)

/obj/effect/proc_holder/spell/self/heretic_plague/strain/cast(list/targets, mob/living/user)
	var/datum/eldritch_knowledge/plague_mark/mark = heretic_plague_knowledge(user, /datum/eldritch_knowledge/plague_mark)
	var/reason = mark ? mark.open_strain_menu(user) : "Штамм выбирается вместе с Меткой мора."
	if(reason)
		heretic_revert_cast(user, reason)

/datum/status_effect/eldritch/plague
	var/datum/weakref/plague_ref
	var/applied = FALSE
	COOLDOWN_DECLARE(magnet)

/datum/status_effect/eldritch/plague/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_plague/plague, hunted = FALSE)
	plague_ref = WEAKREF(plague)
	duration = hunted ? HERETIC_PLAGUE_MARK_HUNT_TIME : HERETIC_PLAGUE_MARK_TIME
	. = ..()
	if(linked_alert)
		linked_alert.desc = "Над вами вьются мухи: приступ больного мором в [HERETIC_PLAGUE_MARK_RANGE] клетках от вас бьёт и вас, не чаще раза в [HERETIC_PLAGUE_MARK_MAGNET_GAP / (1 SECONDS)] секунды. Удар ланцетом еретика вскроет метку. Держитесь подальше и от больных, и от него."

/datum/status_effect/eldritch/plague/on_apply()
	var/datum/eldritch_knowledge/base_plague/plague = plague_ref?.resolve()
	if(!plague || !..())
		return FALSE
	applied = TRUE
	RegisterSignal(plague, COMSIG_HERETIC_PLAGUE_FIT, PROC_REF(on_fit))
	return TRUE

/// Магнит миазм: приступ другого носителя рядом бьёт и меченого, не чаще раза в HERETIC_PLAGUE_MARK_MAGNET_GAP.
/datum/status_effect/eldritch/plague/proc/on_fit(datum/source, mob/living/carbon/host, kind)
	SIGNAL_HANDLER
	if(host == owner || owner.stat == DEAD || QDELETED(host) || host.z != owner.z || get_dist(host, owner) > HERETIC_PLAGUE_MARK_RANGE || !COOLDOWN_FINISHED(src, magnet))
		return
	COOLDOWN_START(src, magnet, HERETIC_PLAGUE_MARK_MAGNET_GAP)
	heretic_plague_poison(owner, HERETIC_PLAGUE_MARK_TOX)
	owner.adjustStaminaLoss(HERETIC_PLAGUE_MARK_STAMINA)
	new /obj/effect/temp_visual/heretic_plague/cough(get_turf(owner))
	to_chat(owner, span_danger("Мухи метки тянут к вам чужую заразу: от приступа больного мутит и вас."))

/// Вскрытие: урон, падение, кольцо заразной крови; не-носитель заражается сразу на стадии HERETIC_PLAGUE_VIVISECT_STAGE.
/datum/status_effect/eldritch/plague/on_effect()
	var/datum/eldritch_knowledge/base_plague/plague = plague_ref?.resolve()
	if(!plague || owner.stat == DEAD)
		return ..()
	var/mob/living/surgeon = plague.plague_body
	plague.ensure_strain()
	var/damage = plague.strain.strain_school == HERETIC_PLAGUE_SCHOOL_BUBONIC ? HERETIC_PLAGUE_BUBONIC_VIVISECT_DAMAGE : HERETIC_PLAGUE_VIVISECT_DAMAGE
	var/datum/disease/heretic_plague/sick = plague.strain_of(owner)
	if(ishuman(owner))
		sick ||= plague.infect_host(owner, HERETIC_PLAGUE_VIVISECT_STAGE)
		if(sick && sick.stage < HERETIC_PLAGUE_VIVISECT_STAGE)
			sick.set_stage(HERETIC_PLAGUE_VIVISECT_STAGE)
	var/turf/center = get_turf(owner)
	for(var/turf/open/spot in range(1, center))
		if(!disease_air_spread_walk(center, spot))
			continue
		owner.add_splatter_floor(spot)
		// Кровь, пролитая ударом до вскрытия, ещё чистая: заразной её делает вскрытый гнойник.
		var/obj/effect/decal/cleanable/blood/blood = locate() in spot
		if(sick && blood && !length(blood.GetComponents(/datum/component/infective)))
			blood.AddComponent(/datum/component/infective, sick.Copy())
	owner.apply_damage(damage, BRUTE, BODY_ZONE_CHEST)
	owner.Knockdown(HERETIC_PLAGUE_VIVISECT_KNOCKDOWN)
	owner.visible_message(span_danger("Язвы на [owner] лопаются под ланцетом, и заразная кровь брызжет кольцом!"), span_userdanger("Ланцет вскрывает вас, как гнойник!"))
	if(surgeon)
		log_combat(surgeon, owner, "вскрывает Метку мора", addition = "урон [damage]")
	var/datum/antagonist/heretic/heretic = plague.owner_heretic()
	heretic?.advance_combat_deed(owner, PATH_PLAGUE)
	plague.lesson_event("vivisect", owner, damage)
	return ..()

/datum/status_effect/eldritch/plague/on_remove()
	if(applied)
		applied = FALSE
		var/datum/eldritch_knowledge/base_plague/plague = plague_ref?.resolve()
		if(plague)
			UnregisterSignal(plague, COMSIG_HERETIC_PLAGUE_FIT)
	return ..()

/datum/status_effect/eldritch/plague/Destroy()
	plague_ref = null
	return ..()

/proc/heretic_plague_is_vent(atom/thing)
	return istype(thing, /obj/machinery/atmospherics/components/unary/vent_pump) || istype(thing, /obj/machinery/atmospherics/components/unary/vent_scrubber)

/proc/heretic_plague_vent_open(obj/machinery/atmospherics/components/unary/vent)
	if(QDELETED(vent) || !isturf(vent.loc))
		return FALSE
	if(istype(vent, /obj/machinery/atmospherics/components/unary/vent_pump))
		var/obj/machinery/atmospherics/components/unary/vent_pump/pump = vent
		return !pump.welded
	if(istype(vent, /obj/machinery/atmospherics/components/unary/vent_scrubber))
		var/obj/machinery/atmospherics/components/unary/vent_scrubber/scrubber = vent
		return !scrubber.welded
	return FALSE

/// Ближайшая к spot решётка в reach клетках, кроме exclude; with_welded - и заваренные.
/proc/heretic_plague_nearest_vent(turf/spot, reach, atom/exclude, with_welded = FALSE)
	if(!spot)
		return null
	var/obj/machinery/atmospherics/components/unary/best
	for(var/obj/machinery/atmospherics/components/unary/vent in range(reach, spot))
		if(vent == exclude || !heretic_plague_is_vent(vent) || !isturf(vent.loc) || (!with_welded && !heretic_plague_vent_open(vent)))
			continue
		if(!best || get_dist(vent, spot) < get_dist(best, spot))
			best = vent
	return best

/proc/heretic_plague_unhand(mob/living/user)
	user.pulledby?.stop_pulling()
	user.stop_pulling()
	user.buckled?.unbuckle_mob(user, TRUE)

/datum/eldritch_knowledge/spell/plague_pipes
	var/obj/effect/dummy/phased_mob/heretic_plague_pipes/swarm
	var/diving = FALSE
	/// Последняя решётка, из которой вылетел рой: выход изнанки.
	var/turf/last_exit
	COOLDOWN_DECLARE(free_pipes)

/datum/eldritch_knowledge/spell/plague_pipes/proc/entry_vent(mob/living/user)
	return heretic_plague_nearest_vent(get_turf(user), 1)

/// Решётка выхода: та, по которой кликнули, или ближайшая к клику, того же этажа, от HERETIC_PLAGUE_PIPES_MIN_RANGE до HERETIC_PLAGUE_PIPES_RANGE клеток; any_near - и ближе.
/datum/eldritch_knowledge/spell/plague_pipes/proc/exit_vent(mob/living/user, atom/target, atom/entry, with_welded = FALSE, any_near = FALSE)
	var/turf/spot = get_turf(target)
	if(!spot || spot.z != user.z)
		return null
	if(heretic_plague_is_vent(target) && target != entry && isturf(target.loc) && (with_welded || heretic_plague_vent_open(target)) && heretic_plague_exit_reach(user, target, any_near))
		return target
	var/obj/machinery/atmospherics/components/unary/best
	for(var/obj/machinery/atmospherics/components/unary/vent in range(1, spot))
		if(vent == entry || !heretic_plague_is_vent(vent) || !isturf(vent.loc) || (!with_welded && !heretic_plague_vent_open(vent)) || !heretic_plague_exit_reach(user, vent, any_near))
			continue
		if(!best || get_dist(vent, spot) < get_dist(best, spot))
			best = vent
	return best

/// Решётки, из которых рой вылетит прямо сейчас; пусто, если рядом нет решётки входа.
/datum/eldritch_knowledge/spell/plague_pipes/proc/exit_candidates(mob/living/user)
	. = list()
	var/turf/here = get_turf(user)
	var/atom/entry = entry_vent(user)
	if(!entry || !heretic_pocket_exit_allowed(here))
		return
	for(var/obj/machinery/atmospherics/components/unary/vent in range(HERETIC_PLAGUE_PIPES_RANGE, here))
		if(vent == entry || !heretic_plague_is_vent(vent) || !heretic_plague_vent_open(vent) || !heretic_plague_exit_reach(user, vent))
			continue
		var/turf/spot = get_turf(vent)
		if(heretic_pocket_exit_allowed(spot) && heretic_pocket_landable(spot))
			. += vent

/// Подсказка к промаху: где ближайшая к клику годная решётка, считая от еретика.
/datum/eldritch_knowledge/spell/plague_pipes/proc/exit_hint(mob/living/user, atom/target)
	var/turf/aim = get_turf(target) || get_turf(user)
	var/atom/best
	for(var/atom/vent as anything in exit_candidates(user))
		if(!best || get_dist(vent, aim) < get_dist(best, aim))
			best = vent
	if(!best)
		return "В [HERETIC_PLAGUE_PIPES_MIN_RANGE]-[HERETIC_PLAGUE_PIPES_RANGE] клетках подходящих решёток нет."
	return "Ближайшая подходящая - [GLOB.heretic_mansus_directions["[get_dir(user, best)]"]], в [get_dist(user, best)] клетках ([get_area_name(best, TRUE)])."

/proc/heretic_plague_exit_reach(mob/living/user, atom/vent, any_near = FALSE)
	var/distance = get_dist(user, vent)
	return distance <= HERETIC_PLAGUE_PIPES_RANGE && (any_near || distance >= HERETIC_PLAGUE_PIPES_MIN_RANGE)

/datum/eldritch_knowledge/spell/plague_pipes/proc/pipes_block_reason(mob/living/user, atom/target, check_cost = TRUE)
	var/containment = heretic_containment_reason(user)
	if(containment)
		return containment
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_knowledge(user, /datum/eldritch_knowledge/base_plague)
	if(!plague?.can_use(user, TRUE))
		return "Способность недоступна вашему пути или текущему телу."
	if(diving || swarm)
		return "Рой уже уходит в трубы."
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/turf/here = get_turf(user)
	if((heretic?.pocket?.active && heretic.pocket.contains(user)) || !heretic_pocket_exit_allowed(here) || HAS_TRAIT(user, TRAIT_NO_TELEPORT))
		return "Здесь трубы рою не служат: только на станции и не там, где запрещены телепорты."
	var/atom/entry = entry_vent(user)
	if(!entry)
		return dash_block_reason(user, target, check_cost)
	var/atom/exit = exit_vent(user, target, entry)
	if(!exit)
		var/atom/near = exit_vent(user, target, entry, TRUE, TRUE)
		var/hint = exit_hint(user, target)
		if(near && get_dist(user, near) < HERETIC_PLAGUE_PIPES_MIN_RANGE)
			return "Та решётка ближе [HERETIC_PLAGUE_PIPES_MIN_RANGE] клеток: до неё проще дойти, рой вылетает из решётки подальше. [hint]"
		return near ? "Та решётка заварена: мухам из неё не вылететь. [hint]" : "Укажите другую решётку того же этажа в [HERETIC_PLAGUE_PIPES_MIN_RANGE]-[HERETIC_PLAGUE_PIPES_RANGE] клетках от вас или клетку рядом с ней. [hint]"
	if(!heretic_pocket_exit_allowed(get_turf(exit)))
		return "Из той решётки рой не вылетит: там запрещены телепорты."
	if(!heretic_pocket_landable(get_turf(exit)))
		return "Ту решётку чем-то загородили: рою негде собраться."
	if(check_cost && !COOLDOWN_FINISHED(src, free_pipes) && plague.combat_resource < HERETIC_PLAGUE_PIPES_COST)
		return "Нужна [HERETIC_PLAGUE_PIPES_COST] Миазма: даром трубы пустят через [heretic_capture_seconds_left(free_pipes)] с."
	return null

/// Рой уходит в решётку рядом и через HERETIC_PLAGUE_PIPES_TRAVEL_TIME вылетает из другой; null - приём пошёл, иначе причина.
/datum/eldritch_knowledge/spell/plague_pipes/proc/start_pipes(mob/living/user, atom/target)
	var/reason = pipes_block_reason(user, target)
	if(reason)
		return reason
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_knowledge(user, /datum/eldritch_knowledge/base_plague)
	var/atom/entry = entry_vent(user)
	if(!entry)
		return start_dash(user, target)
	var/atom/exit = exit_vent(user, target, entry)
	var/free = COOLDOWN_FINISHED(src, free_pipes)
	if(free)
		COOLDOWN_START(src, free_pipes, HERETIC_PLAGUE_PIPES_FREE_COOLDOWN)
	else if(!plague.spend_combat_resource(HERETIC_PLAGUE_PIPES_COST))
		return "Нужна [HERETIC_PLAGUE_PIPES_COST] Миазма."
	diving = TRUE
	heretic_plague_unhand(user)
	user.Immobilize(HERETIC_PLAGUE_PIPES_ENTER_TIME)
	new /obj/effect/temp_visual/heretic_plague/pipes_swarm(get_turf(user))
	new /obj/effect/temp_visual/heretic_plague/pipes_swarm(get_turf(entry))
	heretic_plague_sound(user, "pipes_enter", 50, TRUE)
	user.visible_message(span_danger("[user] рассыпается гудящим роем мух, и рой втягивается в решётку!"), span_notice("Вы рассыпаетесь роем и уходите в трубы."))
	addtimer(CALLBACK(src, PROC_REF(dive), WEAKREF(user), WEAKREF(entry), WEAKREF(exit), free), HERETIC_PLAGUE_PIPES_ENTER_TIME)
	return null

/datum/eldritch_knowledge/spell/plague_pipes/proc/dive(datum/weakref/user_ref, datum/weakref/entry_ref, datum/weakref/exit_ref, free)
	diving = FALSE
	var/mob/living/user = user_ref?.resolve()
	if(QDELETED(user))
		return FALSE
	var/atom/entry = entry_ref?.resolve()
	var/atom/exit = exit_ref?.resolve()
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_knowledge(user, /datum/eldritch_knowledge/base_plague)
	var/reason = heretic_containment_reason(user)
	if(!reason && !plague?.can_use(user, TRUE))
		reason = "вы больше не можете действовать."
	if(!reason && (!heretic_plague_vent_open(entry) || entry.z != user.z || get_dist(user, entry) > 1))
		reason = "решётку рядом закрыли или вас оттащили от неё."
	if(!reason && !heretic_plague_vent_open(exit))
		reason = "решётку выхода заварили."
	if(reason)
		if(free)
			COOLDOWN_RESET(src, free_pipes)
		else
			heretic_plague_refund(plague, HERETIC_PLAGUE_PIPES_COST)
		heretic_refund_capture(user, /obj/effect/proc_holder/spell/pointed/heretic_plague/pipes, "Рой не ушёл в трубы: [reason] [free ? "Даровой уход возвращён." : "Миазма возвращена."]")
		return FALSE
	heretic_plague_unhand(user)
	var/turf/origin = get_turf(user)
	heretic_plague_vent_trail(entry)
	swarm = new(get_turf(exit))
	user.forceMove(swarm)
	log_game("[key_name(user)] уходит Сквозь трубы Мора из [AREACOORD(origin)] к [AREACOORD(exit)].")
	addtimer(CALLBACK(src, PROC_REF(emerge), WEAKREF(user), WEAKREF(exit), origin), HERETIC_PLAGUE_PIPES_TRAVEL_TIME)
	return TRUE

/// Рой вылетает из решётки выхода; если её заварили или загородили, пока он в трубах, - из той, куда ушёл.
/datum/eldritch_knowledge/spell/plague_pipes/proc/emerge(datum/weakref/user_ref, datum/weakref/exit_ref, turf/origin)
	var/mob/living/user = user_ref?.resolve()
	var/atom/exit = exit_ref?.resolve()
	var/exit_ok = heretic_plague_vent_open(exit) && heretic_pocket_landable(get_turf(exit))
	var/turf/landing = exit_ok ? get_turf(exit) : origin
	if(exit_ok)
		heretic_plague_vent_trail(exit)
	if(!QDELETED(user) && swarm && user.loc == swarm)
		user.forceMove(landing || get_turf(swarm))
	QDEL_NULL(swarm)
	if(QDELETED(user) || !isturf(user.loc))
		return FALSE
	landing = get_turf(user)
	last_exit = landing
	new /obj/effect/temp_visual/heretic_plague/pipes_puff(landing)
	heretic_plague_sound(user, "pipes_exit", 50, TRUE)
	user.visible_message(span_danger("Из решётки с гулом вырывается рой мух и собирается в [user]!"), span_notice((exit_ok ? "Вы вылетаете из решётки облачком миазмов." : "Решётку выхода заварили или загородили: рой вернулся туда, откуда ушёл.")))
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_knowledge(user, /datum/eldritch_knowledge/base_plague)
	if(!plague)
		return TRUE
	var/datum/disease/heretic_plague/strain = plague.ensure_strain()
	for(var/mob/living/carbon/human/neighbor in range(1, landing))
		if(neighbor == user || neighbor.stat == DEAD || !disease_air_spread_walk(landing, get_turf(neighbor)) || !prob(HERETIC_PLAGUE_PIPES_INFECT_CHANCE) || plague.infection_block_reason(neighbor))
			continue
		heretic_plague_breathe_in(neighbor, strain)
	plague.lesson_event("pipes", user)
	return TRUE

/datum/eldritch_knowledge/spell/plague_pipes/proc/dash_dir(mob/living/user, atom/target)
	var/turf/here = get_turf(user)
	var/turf/aim = get_turf(target)
	if(!here || !aim || aim == here || aim.z != here.z)
		return NONE
	return angle2dir(Get_Angle(here, aim))

/// Куда долетит рой без решётки: до HERETIC_PLAGUE_PIPES_DASH_RANGE клеток по прямой сквозь людей и столы, но не сквозь стены, двери и окна.
/datum/eldritch_knowledge/spell/plague_pipes/proc/dash_landing(mob/living/user, atom/target)
	var/direction = dash_dir(user, target)
	if(!direction)
		return null
	var/turf/current = get_turf(user)
	var/turf/crowded
	for(var/step in 1 to HERETIC_PLAGUE_PIPES_DASH_RANGE)
		var/turf/next = get_step(current, direction)
		if(!next || isgroundlessturf(next) || !heretic_tile_passable(next) || !heretic_step_open(current, next))
			break
		current = next
		if(!heretic_pocket_landable(next) || !heretic_pocket_exit_allowed(next))
			continue
		if(heretic_plague_tile_crowded(next))
			crowded = next
		else
			. = next
	return . || crowded

/proc/heretic_plague_tile_crowded(turf/spot)
	for(var/mob/living/other in spot)
		if(other.density)
			return TRUE
	return FALSE

/datum/eldritch_knowledge/spell/plague_pipes/proc/dash_block_reason(mob/living/user, atom/target, check_cost = TRUE)
	if(!dash_dir(user, target))
		return "Решётки рядом нет: укажите, в какую сторону рою рвануть, до [HERETIC_PLAGUE_PIPES_DASH_RANGE] клеток."
	if(!dash_landing(user, target))
		return "Рою некуда рвануть: в ту сторону до [HERETIC_PLAGUE_PIPES_DASH_RANGE] клеток нет свободного пола - мешают стена, дверь, окно, пропасть или загороженные клетки."
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_knowledge(user, /datum/eldritch_knowledge/base_plague)
	if(check_cost && plague.combat_resource < HERETIC_PLAGUE_PIPES_DASH_COST)
		return "Решётки рядом нет: рывок роя до [HERETIC_PLAGUE_PIPES_DASH_RANGE] клеток стоит [HERETIC_PLAGUE_PIPES_DASH_COST] [heretic_plague_miasma_word(HERETIC_PLAGUE_PIPES_DASH_COST)], сейчас [plague.combat_resource]."
	return null

/// Без решётки рой рвётся по прямой: хватка рвётся сразу, через HERETIC_PLAGUE_PIPES_DASH_TIME еретик собирается на месте посадки.
/datum/eldritch_knowledge/spell/plague_pipes/proc/start_dash(mob/living/user, atom/target)
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_knowledge(user, /datum/eldritch_knowledge/base_plague)
	var/turf/origin = get_turf(user)
	var/turf/landing = dash_landing(user, target)
	if(!landing)
		return "Рою некуда рвануть: в ту сторону до [HERETIC_PLAGUE_PIPES_DASH_RANGE] клеток нет свободного пола - мешают стена, дверь, окно, пропасть или загороженные клетки."
	if(!plague.spend_combat_resource(HERETIC_PLAGUE_PIPES_DASH_COST))
		return "Нужно [HERETIC_PLAGUE_PIPES_DASH_COST] [heretic_plague_miasma_word(HERETIC_PLAGUE_PIPES_DASH_COST)]."
	heretic_plague_unhand(user)
	new /obj/effect/temp_visual/heretic_plague/pipes_swarm(origin)
	var/obj/effect/temp_visual/heretic_plague/pipes_dash/flight = new(origin)
	animate(flight, pixel_x = (landing.x - origin.x) * world.icon_size, pixel_y = (landing.y - origin.y) * world.icon_size, time = HERETIC_PLAGUE_PIPES_DASH_TIME)
	heretic_plague_sound(user, "pipes_enter", 50, TRUE)
	user.visible_message(span_danger("[user] рассыпается гудящим роем мух, и рой рывком уносится прочь!"), span_notice("Решётки рядом нет: вы рассыпаетесь роем и рвётесь прочь."))
	swarm = new(landing)
	user.forceMove(swarm)
	log_game("[key_name(user)] рвётся роем Мора из [AREACOORD(origin)] к [AREACOORD(landing)].")
	addtimer(CALLBACK(src, PROC_REF(dash_emerge), WEAKREF(user), landing, origin), HERETIC_PLAGUE_PIPES_DASH_TIME)
	return null

/// Рой собирается на месте посадки; если её загородили, пока он летел, - там, откуда рванул.
/datum/eldritch_knowledge/spell/plague_pipes/proc/dash_emerge(datum/weakref/user_ref, turf/landing, turf/origin)
	var/mob/living/user = user_ref?.resolve()
	var/turf/spot = heretic_pocket_landable(landing) ? landing : origin
	if(!QDELETED(user) && swarm && user.loc == swarm)
		user.forceMove(spot || get_turf(swarm))
	QDEL_NULL(swarm)
	if(QDELETED(user) || !isturf(user.loc))
		return FALSE
	new /obj/effect/temp_visual/heretic_plague/pipes_puff(user.loc)
	heretic_plague_sound(user, "pipes_exit", 50, TRUE)
	user.visible_message(span_danger("Рой мух с гулом собирается в [user]!"), span_notice(spot == landing ? "Рой собирается обратно в вас." : "Посадку загородили, пока рой летел: он вернулся туда, откуда рванул."))
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_knowledge(user, /datum/eldritch_knowledge/base_plague)
	plague?.lesson_event("pipes_dash", user)
	return TRUE

/datum/eldritch_knowledge/spell/plague_pipes/pocket_exits(mob/living/user)
	if(!last_exit)
		return null
	. = list()
	heretic_add_pocket_exit(., "Решётка - [get_area_name(last_exit, TRUE)]", heretic_pocket_landing(last_exit))

/datum/eldritch_knowledge/spell/plague_pipes/on_lose(mob/user)
	QDEL_NULL(swarm)
	last_exit = null
	return ..()

/datum/eldritch_knowledge/spell/plague_pipes/Destroy()
	QDEL_NULL(swarm)
	last_exit = null
	return ..()

/obj/effect/proc_holder/spell/pointed/heretic_plague/pipes
	var/list/image/hint_images = list()
	var/datum/weakref/hinted_user
	/// Клиент, которому показана обводка: в Logout у моба его уже нет, а снять образы надо.
	var/client/hinted_client

/obj/effect/proc_holder/spell/pointed/heretic_plague/pipes/Destroy()
	clear_hints()
	return ..()

/obj/effect/proc_holder/spell/pointed/heretic_plague/pipes/on_activation(mob/user)
	show_hints(user)

/obj/effect/proc_holder/spell/pointed/heretic_plague/pipes/on_deactivation(mob/user)
	clear_hints()

/// Пока кнопка взведена, годные решётки выхода обведены; видит только сам еретик.
/obj/effect/proc_holder/spell/pointed/heretic_plague/pipes/proc/show_hints(mob/living/user)
	clear_hints()
	var/datum/eldritch_knowledge/spell/plague_pipes/pipes = heretic_plague_knowledge(user, /datum/eldritch_knowledge/spell/plague_pipes)
	if(!isliving(user) || !pipes)
		return
	hinted_user = WEAKREF(user)
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(on_hinted_moved), override = TRUE)
	RegisterSignal(user, list(COMSIG_MOB_LOGOUT, COMSIG_PARENT_QDELETING), PROC_REF(on_hinted_gone), override = TRUE)
	var/edge_icon = 'modular_bluemoon/icons/obj/heretic_oldpath_effects.dmi'
	var/list/tint = color_matrix_multiply(color_matrix_saturation(0), color_hex2color_matrix(HERETIC_PLAGUE_PIPES_HINT_COLOR))
	for(var/atom/vent as anything in pipes.exit_candidates(user))
		var/turf/spot = get_turf(vent)
		var/image/hint = image(edge_icon, spot, null, ABOVE_MOB_LAYER)
		hint.color = tint
		hint.alpha = HERETIC_PLAGUE_PIPES_HINT_ALPHA
		for(var/edge in list("space_protection_north", "space_protection_south", "space_protection_east", "space_protection_west"))
			hint.overlays += edge
			hint.overlays += emissive_appearance(edge_icon, edge, offset_spokesman = spot)
		hint_images += hint
	hinted_client = user.client
	hinted_client?.images += hint_images

/obj/effect/proc_holder/spell/pointed/heretic_plague/pipes/proc/clear_hints()
	var/mob/living/user = hinted_user?.hard_resolve()
	hinted_user = null
	if(user)
		UnregisterSignal(user, list(COMSIG_MOVABLE_MOVED, COMSIG_MOB_LOGOUT, COMSIG_PARENT_QDELETING))
	hinted_client?.images -= hint_images
	hinted_client = null
	hint_images.Cut()

/obj/effect/proc_holder/spell/pointed/heretic_plague/pipes/proc/on_hinted_moved(mob/living/source)
	SIGNAL_HANDLER
	if(active && ranged_ability_user == source)
		show_hints(source)
	else
		clear_hints()

/obj/effect/proc_holder/spell/pointed/heretic_plague/pipes/proc/on_hinted_gone(mob/living/source)
	SIGNAL_HANDLER
	clear_hints()

/obj/effect/proc_holder/spell/pointed/heretic_plague/pipes/can_target(atom/target, mob/user, silent)
	var/datum/eldritch_knowledge/spell/plague_pipes/pipes = heretic_plague_knowledge(user, /datum/eldritch_knowledge/spell/plague_pipes)
	var/reason = pipes ? pipes.pipes_block_reason(user, target) : "Способность недоступна вашему пути или текущему телу."
	return heretic_check(user, !reason, silent, reason)

/obj/effect/proc_holder/spell/pointed/heretic_plague/pipes/cast(list/targets, mob/living/user)
	var/datum/eldritch_knowledge/spell/plague_pipes/pipes = heretic_plague_knowledge(user, /datum/eldritch_knowledge/spell/plague_pipes)
	var/reason = (pipes && length(targets)) ? pipes.start_pipes(user, targets[1]) : "Способность недоступна вашему пути или текущему телу."
	if(reason)
		heretic_revert_cast(user, reason)

/// Рой в трубах: еретика не достать, пока он не вылетит из решётки.
/obj/effect/dummy/phased_mob/heretic_plague_pipes
	name = "swarm in the pipes"
	icon = 'icons/effects/effects.dmi'
	icon_state = "nothing"
	density = FALSE
	anchored = TRUE
	invisibility = INVISIBILITY_ABSTRACT
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF

/obj/effect/dummy/phased_mob/heretic_plague_pipes/relaymove(mob/user, direction)
	return

/obj/effect/dummy/phased_mob/heretic_plague_pipes/ex_act(severity, target, origin)
	return

/obj/effect/dummy/phased_mob/heretic_plague_pipes/wave_ex_act(power, datum/wave_explosion/explosion, dir)
	return power

/obj/effect/dummy/phased_mob/heretic_plague_pipes/bullet_act(obj/item/projectile/projectile)
	return BULLET_ACT_FORCE_PIERCE

/obj/effect/dummy/phased_mob/heretic_plague_pipes/singularity_act()
	return

/obj/effect/temp_visual/heretic_plague/fever_flies
	icon_state = "fever_flies"
	duration = HERETIC_PLAGUE_FEVER_TELEGRAPH

/obj/effect/temp_visual/heretic_plague/pipes_swarm
	icon_state = "pipes_swarm"
	duration = HERETIC_PLAGUE_PIPES_ENTER_TIME

/obj/effect/temp_visual/heretic_plague/pipes_puff
	icon_state = "pipes_puff"
	duration = 0.9 SECONDS

/obj/effect/temp_visual/heretic_plague/pipes_dash
	icon_state = "pipes_swarm"
	duration = HERETIC_PLAGUE_PIPES_DASH_TIME

/proc/heretic_plague_vent_trail(obj/machinery/atmospherics/components/unary/vent)
	if(QDELETED(vent) || !isturf(vent.loc))
		return null
	for(var/obj/effect/temp_visual/heretic_plague/vent_trail/old in vent.loc)
		qdel(old)
	return new /obj/effect/temp_visual/heretic_plague/vent_trail(vent.loc, vent)

/// След роя у решётки: мухи вьются, а из решётки тянет гнилью, пока не выветрится.
/obj/effect/temp_visual/heretic_plague/vent_trail
	icon_state = "host_flies"
	layer = ABOVE_OBJ_LAYER
	var/obj/machinery/atmospherics/components/unary/vent

/obj/effect/temp_visual/heretic_plague/vent_trail/Initialize(mapload, obj/machinery/atmospherics/components/unary/new_vent)
	duration = rand(HERETIC_PLAGUE_PIPES_TRAIL_MIN, HERETIC_PLAGUE_PIPES_TRAIL_MAX)
	. = ..()
	if(QDELETED(new_vent))
		return INITIALIZE_HINT_QDEL
	vent = new_vent
	RegisterSignal(vent, COMSIG_PARENT_EXAMINE, PROC_REF(on_vent_examine))
	RegisterSignal(vent, COMSIG_PARENT_QDELETING, PROC_REF(on_vent_deleted))

/obj/effect/temp_visual/heretic_plague/vent_trail/Destroy()
	if(vent)
		UnregisterSignal(vent, list(COMSIG_PARENT_EXAMINE, COMSIG_PARENT_QDELETING))
		vent = null
	return ..()

/obj/effect/temp_visual/heretic_plague/vent_trail/proc/on_vent_examine(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	examine_list += span_warning("Из решётки тянет сладковатой гнилью, над ней вьются мухи.")

/obj/effect/temp_visual/heretic_plague/vent_trail/proc/on_vent_deleted(datum/source)
	SIGNAL_HANDLER
	qdel(src)

#undef HERETIC_PLAGUE_FEVER_CHECK
