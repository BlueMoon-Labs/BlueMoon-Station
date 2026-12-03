#define PLAGUE_LESSON_GRASP 1
#define PLAGUE_LESSON_BREATH 2
#define PLAGUE_LESSON_FIT 3
#define PLAGUE_LESSON_FEVER 4
#define PLAGUE_LESSON_MEDIC 5
#define PLAGUE_LESSON_PIPES 6
#define PLAGUE_LESSON_STERILIZE 7
#define PLAGUE_LESSON_CONTAMINATE 8
#define PLAGUE_LESSON_HELPER_DELAY (2 SECONDS)
#define PLAGUE_LESSON_COUGH_DELAY (4 SECONDS)
#define PLAGUE_LESSON_INJECT 5

/// Урок Мора: заражение Хваткой, Чумной выдох, Миазма от приступа носителя, Лихорадочный бред и укол медика, Сквозь трубы, космоочиститель и заражённая вещь.
/datum/heretic_path_lesson/plague
	path_id = PATH_PLAGUE
	base_type = /datum/eldritch_knowledge/base_plague
	title = "Урок Мора"
	icon = "biohazard"
	knowledge_types = list(/datum/eldritch_knowledge/plague_grasp, /datum/eldritch_knowledge/spell/plague_pipes, /datum/eldritch_knowledge/spell/plague_fever)
	step_names = list("Заражение Хваткой", "Чумной выдох", "Приступ носителя", "Лихорадочный бред", "Укол медика", "Сквозь трубы", "Стерилизация", "Заражённая вещь")
	var/datum/weakref/helper_ref
	var/list/datum/weakref/vents = list()

/datum/heretic_path_lesson/plague/setup(datum/antagonist/heretic/heretic, datum/eldritch_knowledge/base_plague/plague, mob/living/student, mob/living/target)
	plague.ensure_strain()
	var/datum/disease/heretic_plague/old = plague.strain_of(target)
	old?.cure(FALSE)
	if(target)
		target.disease_resistances -= plague.strain.GetDiseaseID()
	refill(plague)

/datum/heretic_path_lesson/plague/proc/refill(datum/eldritch_knowledge/base_plague/plague, amount)
	plague.sterile_until = 0
	plague.plague_body?.remove_status_effect(/datum/status_effect/heretic_plague_sterile)
	plague.combat_resource = isnull(amount) ? plague.combat_resource_max : amount
	COOLDOWN_RESET(plague, fit_gain)
	var/datum/antagonist/heretic/heretic = plague.owner_heretic()
	var/datum/eldritch_knowledge/spell/plague_pipes/pipes = heretic?.get_knowledge(/datum/eldritch_knowledge/spell/plague_pipes)
	if(pipes)
		COOLDOWN_RESET(pipes, free_pipes)
	plague.notify_resource_changed()

/datum/heretic_path_lesson/plague/stage_text(for_stage)
	switch(for_stage)
		if(PLAGUE_LESSON_GRASP)
			return "Коснитесь мишени Хваткой Мансуса: штамм Чёрного мора берёт её мимо одежды, а с Касанием лекаря - сразу на стадии [HERETIC_PLAGUE_GRASP_STAGE]. Касание живого даёт вам Миазму. Носитель на стадии 1 ничем не выдаёт заразу."
		if(PLAGUE_LESSON_BREATH)
			return "Повернитесь к мишени и нажмите «Чумной выдох»: за [HERETIC_PLAGUE_BREATH_COST] Миазму конус в [HERETIC_PLAGUE_BREATH_RANGE] клетки перед вами отнимает [HERETIC_PLAGUE_BREATH_STAMINA] выносливости, носителей заставляет кашлять, а здоровых без маски и баллона заражает."
		if(PLAGUE_LESSON_FIT)
			return "Миазмы на нуле. Стойте рядом с носителем, не дальше [HERETIC_PLAGUE_FIT_RANGE] клеток: его кашель, рвота и лопнувший бубон дают вам Миазму, не чаще раза в [HERETIC_PLAGUE_FIT_GAIN_GAP / (1 SECONDS)] секунд. На полигоне мишень раскашляется сама через несколько секунд."
		if(PLAGUE_LESSON_FEVER)
			return "Нажмите «Лихорадочный бред» и укажите носителя: за [HERETIC_PLAGUE_FEVER_COST] Миазмы носитель со стадии [HERETIC_PLAGUE_FEVER_MIN_STAGE] в [HERETIC_PLAGUE_FEVER_RANGE] клетках падает на [HERETIC_PLAGUE_FEVER_TIME / (1 SECONDS)] секунд: бормочет бред, кашляет, а сердце может увести его в изнанку. Септический штамм носителя стадии 1 не валит: [HERETIC_PLAGUE_FEVER_LURE_TIME / (1 SECONDS)] секунды ведёт его к вам, и сердце такого не берёт."
		if(PLAGUE_LESSON_MEDIC)
			return "Рядом встал учебный медик со шприцем. Посмотрите, как экипаж срывает бред: укол спейсацилина или лекарства от мора, нулевой жезл или встряска за [HERETIC_CAPTURE_SHAKE_TIME / (1 SECONDS)] секунды."
		if(PLAGUE_LESSON_PIPES)
			return "Рядом с вами решётка вентиляции, поодаль - вторая. Встаньте у первой, нажмите «Сквозь трубы» - годные решётки выхода обведутся рамкой - и укажите вторую: рой мух уходит в трубы и вылетает из решётки в [HERETIC_PLAGUE_PIPES_MIN_RANGE]-[HERETIC_PLAGUE_PIPES_RANGE] клетках от вас. Раз в [HERETIC_PLAGUE_PIPES_FREE_COOLDOWN / (1 SECONDS)] секунд уход даром, иначе [HERETIC_PLAGUE_PIPES_COST] Миазма; он рвёт даже крепкую хватку. Без решётки рядом рой за [HERETIC_PLAGUE_PIPES_DASH_COST] Миазмы рвётся лишь на [HERETIC_PLAGUE_PIPES_DASH_RANGE] клетки по прямой."
		if(PLAGUE_LESSON_STERILIZE)
			return "Учебный медик брызнет на вас космоочистителем. Посмотрите, что чистящая химия делает с Миазмами."
		if(PLAGUE_LESSON_CONTAMINATE)
			return "Рядом лежит пончик. Переключитесь в намерение «Помощь» и коснитесь его Хваткой Мансуса: [HERETIC_PLAGUE_CONTAMINATE_TIME / (1 MINUTES)] минут он заражает того, кто его съест. Так же заражаются напитки, таблетки, шприцы и склянки, до [HERETIC_PLAGUE_CONTAMINATE_LIMIT] вещей сразу."
	return "Урок пройден. Против Мора: спейсацилин останавливает рост болезни, до стадии [HERETIC_PLAGUE_FROZEN_FIT_STAGE] глушит кашель и срывает бред, а лекарство - спейсацилин и второй реагент штамма - видно в анализаторе; маски, противогазы и баллоны глушат заразу по воздуху, биокостюм и перчатки - касание; вылеченный получает иммунитет, и его кровь в PanD.E.M.I.C даёт вакцину до следующей Мутации; огонь и космоочиститель жгут Миазмы и чистят заражённые вещи; заваренные вентиляции оставляют рою лишь рывок до [HERETIC_PLAGUE_PIPES_DASH_RANGE] клеток; мех в Поветрии вязнет; трупы носителей прячут в мешки и морг, жгут, кропят святой водой, отмывают мылом или касаются нулевым жезлом и библией."

/datum/heretic_path_lesson/plague/prepare_stage(for_stage)
	var/mob/living/student = student_ref?.resolve()
	var/datum/eldritch_knowledge/base_plague/plague = base_ref?.resolve()
	var/mob/living/carbon/human/target = target_ref?.resolve()
	if(!student || !plague || stage != for_stage)
		return
	switch(for_stage)
		if(PLAGUE_LESSON_FIT)
			refill(plague, 0)
			addtimer(CALLBACK(src, PROC_REF(nudge_cough), for_stage), PLAGUE_LESSON_COUGH_DELAY)
			return
		if(PLAGUE_LESSON_CONTAMINATE)
			var/turf/spot = free_spot_near(student) || get_turf(student)
			add_prop(new /obj/item/reagent_containers/food/snacks/donut(spot))
			return
	refill(plague)
	switch(for_stage)
		if(PLAGUE_LESSON_FEVER)
			ready_host(plague, target)
		if(PLAGUE_LESSON_MEDIC)
			if(ready_helper(student))
				addtimer(CALLBACK(src, PROC_REF(inject), for_stage), PLAGUE_LESSON_HELPER_DELAY)
		if(PLAGUE_LESSON_PIPES)
			place_vents(student)
		if(PLAGUE_LESSON_STERILIZE)
			if(ready_helper(student))
				addtimer(CALLBACK(src, PROC_REF(spray), for_stage), PLAGUE_LESSON_HELPER_DELAY)

/// Мишень шага бреда - носитель нужной стадии без лекарства в крови.
/datum/heretic_path_lesson/plague/proc/ready_host(datum/eldritch_knowledge/base_plague/plague, mob/living/carbon/human/target)
	if(!ishuman(target) || target.stat == DEAD)
		return
	target.reagents?.remove_reagent(/datum/reagent/medicine/spaceacillin, target.reagents.get_reagent_amount(/datum/reagent/medicine/spaceacillin))
	var/datum/disease/heretic_plague/sick = plague.strain_of(target) || plague.infect_host(target, HERETIC_PLAGUE_FEVER_MIN_STAGE)
	if(sick && sick.stage < HERETIC_PLAGUE_FEVER_MIN_STAGE)
		sick.set_stage(HERETIC_PLAGUE_FEVER_MIN_STAGE)

/// На полигоне приступ не заставляет ждать: мишень кашляет, пока шаг не засчитан.
/datum/heretic_path_lesson/plague/proc/nudge_cough(for_stage)
	var/datum/eldritch_knowledge/base_plague/plague = base_ref?.resolve()
	var/mob/living/target = target_ref?.resolve()
	if(stage != for_stage || !plague || !target || target.stat == DEAD)
		return
	var/datum/disease/heretic_plague/sick = plague.strain_of(target)
	if(!sick)
		say("мишень уже не носитель: заразите её Хваткой снова, и она раскашляется.")
	else
		sick.fit(HERETIC_PLAGUE_FIT_COUGH)
	if(stage == for_stage)
		addtimer(CALLBACK(src, PROC_REF(nudge_cough), for_stage), PLAGUE_LESSON_COUGH_DELAY)

/datum/heretic_path_lesson/plague/proc/ready_helper(mob/living/student)
	var/mob/living/carbon/human/helper = helper_ref?.resolve()
	if(helper)
		return helper
	var/mob/living/target = target_ref?.resolve()
	var/turf/spot = free_spot_near(target || student) || free_spot_near(student)
	if(!spot)
		say("учебному медику негде встать: освободите клетку рядом с мишенью или с собой, и шаг продолжится.")
		addtimer(CALLBACK(src, PROC_REF(prepare_stage), stage), PLAGUE_LESSON_HELPER_DELAY * 2)
		return null
	helper = call_extra(student, spot, "Учебный медик")
	if(helper)
		helper_ref = WEAKREF(helper)
	return helper

/datum/heretic_path_lesson/plague/proc/inject(for_stage)
	var/mob/living/carbon/human/helper = helper_ref?.resolve()
	var/mob/living/target = target_ref?.resolve()
	if(stage != for_stage || !helper || !target)
		return
	if(!target.has_status_effect(/datum/status_effect/heretic_plague_fever))
		advance("мишень уже не бредит. Экипаж срывает бред уколом спейсацилина, нулевым жезлом или встряской.")
		return
	var/obj/item/reagent_containers/syringe/syringe = locate() in helper.held_items
	if(!syringe)
		syringe = add_prop(new /obj/item/reagent_containers/syringe(get_turf(helper)))
		helper.put_in_hands(syringe)
	syringe.reagents.add_reagent(/datum/reagent/medicine/spaceacillin, PLAGUE_LESSON_INJECT)
	helper.visible_message(span_warning("[helper] колет [target] спейсацилином!"))
	syringe.reagents.trans_to(target, PLAGUE_LESSON_INJECT)

/datum/heretic_path_lesson/plague/proc/spray(for_stage)
	var/mob/living/student = student_ref?.resolve()
	var/mob/living/carbon/human/helper = helper_ref?.resolve()
	if(stage != for_stage || !student || !helper)
		return
	var/obj/item/reagent_containers/spray/cleaner/bottle = locate() in helper.held_items
	if(!bottle)
		bottle = add_prop(new /obj/item/reagent_containers/spray/cleaner(get_turf(helper)))
		helper.put_in_hands(bottle)
	helper.visible_message(span_warning("[helper] брызгает на [student] космоочистителем!"))
	var/datum/reagents/cleaner = new(10)
	cleaner.add_reagent(/datum/reagent/space_cleaner, 10)
	cleaner.reaction(student, TOUCH)
	qdel(cleaner)

/// Две решётки: одна вплотную к ученику, вторая в нескольких клетках по прямой.
/datum/heretic_path_lesson/plague/proc/place_vents(mob/living/student)
	if(length(vents))
		return
	var/turf/entry = free_spot_near(student)
	var/turf/exit
	for(var/distance in list(HERETIC_PLAGUE_PIPES_MIN_RANGE + 2, HERETIC_PLAGUE_PIPES_MIN_RANGE + 1, HERETIC_PLAGUE_PIPES_MIN_RANGE))
		exit = spot_in_line(student, distance)
		if(exit && exit != entry)
			break
		exit = null
	if(!exit)
		var/mob/living/target = target_ref?.resolve()
		exit = target ? free_spot_near(target, list(entry)) : null
		if(exit && !heretic_plague_exit_reach(student, exit))
			exit = null
	if(!entry || !exit)
		say("решёткам негде встать: нужна свободная клетка рядом с вами и ещё одна в [HERETIC_PLAGUE_PIPES_MIN_RANGE]-[HERETIC_PLAGUE_PIPES_MIN_RANGE + 2] клетках по прямой. Выйдите на открытое место, и шаг продолжится.")
		addtimer(CALLBACK(src, PROC_REF(prepare_stage), stage), PLAGUE_LESSON_HELPER_DELAY * 2)
		return
	vents += WEAKREF(add_prop(new /obj/machinery/atmospherics/components/unary/vent_pump(entry)))
	vents += WEAKREF(add_prop(new /obj/machinery/atmospherics/components/unary/vent_scrubber(exit)))

/datum/heretic_path_lesson/plague/handle_event(event, atom/subject, value)
	var/mob/living/student = student_ref?.resolve()
	var/mob/living/target = target_ref?.resolve()
	var/datum/eldritch_knowledge/base_plague/plague = base_ref?.resolve()
	switch(stage)
		if(PLAGUE_LESSON_GRASP)
			if(event == "grasp" && subject == target && plague?.strain_of(target))
				advance("мишень - носитель, стадия [plague.strain_of(target).stage]. Иммунные, синтетики, КПБ и плазмены мором не болеют.")
		if(PLAGUE_LESSON_BREATH)
			if(event == "breath")
				advance("выдох задел: [value]. Маска режет заразу по воздуху на [HERETIC_PLAGUE_MASK_BLOCK]%, а баллон спасает всегда.")
		if(PLAGUE_LESSON_FIT)
			if(event == "fit" && subject == target)
				if(student && student.z == target.z && get_dist(student, target) <= HERETIC_PLAGUE_FIT_RANGE)
					advance("носитель зашёлся кашлем, Миазм теперь [plague?.combat_resource]. Чем больше носителей вокруг, тем быстрее копится запас.")
				else
					say("приступ прошёл слишком далеко: подойдите к носителю не дальше [HERETIC_PLAGUE_FIT_RANGE] клеток.")
		if(PLAGUE_LESSON_FEVER)
			if(event == "fever" && subject == target)
				advance("носитель в бреду. Отойдёте дальше [HERETIC_PLAGUE_FEVER_BREAK_RANGE] клеток - бред спадёт.")
		if(PLAGUE_LESSON_MEDIC)
			if(event == "fever_end" && subject == target)
				if(target.reagents?.has_reagent(/datum/reagent/medicine/spaceacillin))
					advance("укол спейсацилина сорвал бред. Пока лекарство в крови, бред носителя не возьмёт, а мор замирает.")
				else
					advance("бред кончился. Экипаж срывает его уколом спейсацилина, нулевым жезлом или встряской.")
		if(PLAGUE_LESSON_PIPES)
			if(event == "pipes")
				advance("рой вылетел из решётки и может заразить стоящих рядом. Заваренную решётку мухам не пройти.")
			else if(event == "pipes_dash")
				say("без решётки рой рванул не дальше [HERETIC_PLAGUE_PIPES_DASH_RANGE] клеток за [HERETIC_PLAGUE_PIPES_DASH_COST] Миазмы. Встаньте у решётки и укажите вторую: так дальше и даром раз в [HERETIC_PLAGUE_PIPES_FREE_COOLDOWN / (1 SECONDS)] секунд.")
		if(PLAGUE_LESSON_STERILIZE)
			if(event == "sterilize")
				advance("Миазмы сгорели: было [value], стало [plague?.combat_resource], и [HERETIC_PLAGUE_STERILE_TIME / (1 SECONDS)] секунд новые не копятся. Огонь делает то же самое.")
		if(PLAGUE_LESSON_CONTAMINATE)
			if(event == "contaminate")
				advance("на вещи капля заразы. Её видите вы, а экипаж замечает налёт только вблизи; уборка, космоочиститель и огонь её смывают.")

#undef PLAGUE_LESSON_GRASP
#undef PLAGUE_LESSON_BREATH
#undef PLAGUE_LESSON_FIT
#undef PLAGUE_LESSON_FEVER
#undef PLAGUE_LESSON_MEDIC
#undef PLAGUE_LESSON_PIPES
#undef PLAGUE_LESSON_STERILIZE
#undef PLAGUE_LESSON_CONTAMINATE
#undef PLAGUE_LESSON_HELPER_DELAY
#undef PLAGUE_LESSON_COUGH_DELAY
#undef PLAGUE_LESSON_INJECT
