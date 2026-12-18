#define ECHO_LESSON_RELEASE 1
#define ECHO_LESSON_TAP 2
#define ECHO_LESSON_LISTEN 3
#define ECHO_LESSON_RING 4
#define ECHO_LESSON_LULLABY 5
#define ECHO_LESSON_CALL 6
#define ECHO_LESSON_ETHER 7

/datum/eldritch_knowledge/base_echo/on_gain(mob/user)
	. = ..()
	heretic_path_lesson_notice(user, "echo")

/// Урок Эха: Последний удар, прослушка и Прислушаться, звон Хваткой, Колыбельная до сна, зов по имени Чужим голосом и уход в эфир.
/datum/heretic_path_lesson/echo
	path_id = PATH_ECHO
	base_type = /datum/eldritch_knowledge/base_echo
	title = "Урок Эха"
	icon = "volume-up"
	knowledge_types = list(/datum/eldritch_knowledge/echo_grasp, /datum/eldritch_knowledge/spell/echo_lullaby, /datum/eldritch_knowledge/spell/echo_voice, /datum/eldritch_knowledge/spell/echo_ether)
	step_names = list("Последний удар", "Прослушка", "Прислушаться", "Остаточный звон", "Колыбельная", "Зов по имени", "Уход в эфир")
	var/datum/weakref/intercom_ref
	var/datum/weakref/exit_ref

/datum/heretic_path_lesson/echo/setup(datum/antagonist/heretic/heretic, datum/eldritch_knowledge/base_echo/echo, mob/living/student, mob/living/target)
	hunt_target(student, target)
	refill(echo)

/datum/heretic_path_lesson/echo/proc/refill(datum/eldritch_knowledge/base_echo/echo)
	echo.combat_resource = echo.combat_resource_max
	echo.notify_resource_changed()

/datum/heretic_path_lesson/echo/stage_text(for_stage)
	var/mob/living/target = target_ref?.resolve()
	switch(for_stage)
		if(ECHO_LESSON_RELEASE)
			return "Подойдите к мишени на две клетки и нажмите «Последний удар»: за единицу резонанса звук сразу бьёт всю область вокруг вас, а через миг повторяется крестом по отмеченным клеткам. Из отмеченных клеток можно уйти, стены и преграды гасят волну. Резонанс - на значке Эха."
		if(ECHO_LESSON_TAP)
			return "Рядом встал интерком. Коснитесь его Хваткой Мансуса: он станет вашей прослушкой и будет передавать вам речь рядом с собой. Прослушек до [HERETIC_ECHO_TAP_LIMIT], новая вытесняет старейшую."
		if(ECHO_LESSON_LISTEN)
			return "Мишень встала у прослушанного интеркома. Нажмите «Прислушаться»: на [HERETIC_ECHO_LISTEN_TIME / (1 SECONDS)] секунды вы увидите силуэты живых в [HERETIC_ECHO_LISTEN_RANGE] клетках от каждой прослушки, а в чат придёт сводка, где цель охоты."
		if(ECHO_LESSON_RING)
			return "Подойдите к мишени и коснитесь её Хваткой Мансуса: на ней повиснет ваш Остаточный звон, её рация замолчит, а вы получите резонанс."
		if(ECHO_LESSON_LULLABY)
			return "Нажмите «Колыбельная» и укажите на звенящую мишень не дальше пяти клеток: [HERETIC_ECHO_LULLABY_DROWSE / (1 SECONDS)] секунды напева она идёт на [HERETIC_ECHO_LULLABY_SLOWDOWN * 100]% медленнее, потом спит [HERETIC_ECHO_LULLABY_SLEEP / (1 SECONDS)] секунд. Держитесь рядом: дальше пяти клеток напев рвётся. Звон спал - коснитесь мишени Хваткой снова."
		if(ECHO_LESSON_CALL)
			return "Мишень проснулась у интеркома и стала целью охоты. Нажмите «Чужой голос», выберите прослушанный интерком и скажите фразу с её именем[target ? " - «[target.real_name]»" : ""]: услышав своё имя из динамика, цель зазвенит, и Колыбельную можно петь без касания. Зов стоит [HERETIC_ECHO_CALL_COST] резонанса."
		if(ECHO_LESSON_ETHER)
			return "Рядом встал второй интерком. Коснитесь его Хваткой, затем встаньте вплотную к первому и нажмите «Уйти в эфир»: через [HERETIC_ECHO_ETHER_TIME / (1 SECONDS)] секунды вы выйдете у второго, а его динамик захрипит. Эфир стоит [HERETIC_ECHO_ETHER_COST] резонанса, на другую палубу - [HERETIC_ECHO_ETHER_DECK_COST]."
	return "Урок пройден. Против Эха: прослушанный динамик глухо повторяет последние слова, а отвёртка или нулевой жезл снимают прослушку; голос из интеркома с пометкой «(сквозь помехи)» - не человек. Колыбельную слышно рядом, её срывают удар от [HERETIC_ECHO_LULLABY_WAKE_DAMAGE] урона, «растолкать» за [HERETIC_CAPTURE_SHAKE_TIME / (1 SECONDS)] секунды и уход дальше пяти клеток; глухих и защищённых от магии она не берёт. Эфир из крепкой хватки не уводит, а уход виден рябью и помехами; наручники и щит разума держат Эхо целиком. Партия Колыбели поёт цели охоты через прослушку - открутите или заглушите интерком, и она проснётся."

/datum/heretic_path_lesson/echo/prepare_stage(for_stage)
	var/mob/living/student = student_ref?.resolve()
	var/datum/eldritch_knowledge/base_echo/echo = base_ref?.resolve()
	var/mob/living/target = target_ref?.resolve()
	if(!student || !echo || stage != for_stage)
		return
	refill(echo)
	switch(for_stage)
		if(ECHO_LESSON_TAP)
			var/obj/item/radio/intercom/intercom = place_intercom(student, 2)
			if(intercom)
				intercom_ref = WEAKREF(intercom)
		if(ECHO_LESSON_LISTEN)
			move_target_to_intercom()
		if(ECHO_LESSON_CALL)
			if(target)
				target.SetSleeping(0)
				qdel(target.has_status_effect(/datum/status_effect/heretic_echo_ringing))
				hunt_target(student, target)
			move_target_to_intercom()
		if(ECHO_LESSON_ETHER)
			var/obj/item/radio/intercom/exit = place_intercom(student, 4)
			if(exit)
				exit_ref = WEAKREF(exit)

/datum/heretic_path_lesson/echo/proc/place_intercom(mob/living/student, distance)
	var/turf/spot = spot_in_line(student, distance) || free_spot_near(student)
	if(!spot)
		say("для интеркома нет места: отойдите на свободный пол и начните урок заново.")
		return null
	return add_prop(new /obj/item/radio/intercom(spot))

/datum/heretic_path_lesson/echo/proc/move_target_to_intercom()
	var/mob/living/target = target_ref?.resolve()
	var/obj/item/radio/intercom/intercom = intercom_ref?.resolve()
	if(!target || !intercom)
		return
	var/turf/spot = free_spot_near(intercom)
	if(spot)
		target.forceMove(spot)

/datum/heretic_path_lesson/echo/handle_event(event, atom/subject, value)
	var/mob/living/target = target_ref?.resolve()
	switch(stage)
		if(ECHO_LESSON_RELEASE)
			if(event == "release")
				advance("звук разошёлся. Сначала бьёт вся область, потом крест; из креста можно уйти - и вам, и экипажу.")
		if(ECHO_LESSON_TAP)
			if(event == "tap" && subject == intercom_ref?.resolve())
				advance("интерком слушает для вас. На станции прослушка в отделе идёт в дело пути, а сам динамик глухо повторяет последние слова - это видно экипажу.")
		if(ECHO_LESSON_LISTEN)
			if(event == "listen" && value)
				advance("силуэты видны сквозь стены. Так Эхо ищет цель охоты по всей станции, не выходя из техтоннелей.")
		if(ECHO_LESSON_RING)
			if(event == "ring" && subject == target)
				advance("мишень звенит: её голос слышен только рядом, рация молчит. Звон дают Хватка и волна Последнего удара.")
		if(ECHO_LESSON_LULLABY)
			if(event == "lullaby_sleep" && subject == target)
				advance("мишень уснула. На станции спящую цель охоты сердце уводит в изнанку, пока её не растолкали.")
		if(ECHO_LESSON_CALL)
			if(event == "call" && subject == target)
				advance("цель услышала своё имя и звенит. Так Эхо готовит Колыбельную издали, не подходя для Хватки.")
		if(ECHO_LESSON_ETHER)
			if(event == "ether" && subject == exit_ref?.resolve())
				advance("вы вышли из второго интеркома. Эфир - ваш уход: держите прослушки по пути отхода.")

#undef ECHO_LESSON_RELEASE
#undef ECHO_LESSON_TAP
#undef ECHO_LESSON_LISTEN
#undef ECHO_LESSON_RING
#undef ECHO_LESSON_LULLABY
#undef ECHO_LESSON_CALL
#undef ECHO_LESSON_ETHER
