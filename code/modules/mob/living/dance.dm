#define DANCE_STAGES 3
#define DANCE_ANIMATION "dance_step"
#define DANCE_COUNTDOWN (3 SECONDS)
#define DANCE_INVITE_TIME (15 SECONDS)
#define DANCE_INVITE_COOLDOWN (30 SECONDS)
#define DANCE_MAX_PING (0.3 SECONDS)
#define DANCE_CIRCLE "circle"
#define DANCE_EXCHANGE "exchange"
#define DANCE_PROMENADE "promenade"
#define DANCE_REVERSE "reverse"
#define DANCE_CHASE "chase"
#define DANCE_ROCK "rock"

// Точка фигуры: к партнёру, поперёк, высота, наклон, доля времени.
#define DANCE_POINT(X, Y, Z, ANGLE, PART) list("x" = X, "y" = Y, "z" = Z, "angle" = ANGLE, "part" = PART)
#define DANCE_PHRASE(BEATS, A, B, C, FIRST, SECOND) list("beats" = BEATS, "routes" = list(A, B, C), "moves" = list(FIRST, SECOND))
#define DANCE_MOVE(LABEL, TURN, A, B, C) list("label" = LABEL, "turn" = TURN, "points" = list(A, B, C))

/mob/living/var/datum/dance_session/dance_session
/mob/living/var/next_dance_invite = 0

/mob/living/proc/can_dance()
	return !QDELETED(src) && client && isturf(loc) && !stat && !incapacitated() && !restrained() && CHECK_MOBILITY(src, MOBILITY_USE) && !HAS_TRAIT(src, TRAIT_MOD_INVERTED) && !HAS_TRAIT(src, TRAIT_EMOTEMUTE)

/datum/dance_session
	var/mob/living/leader
	var/mob/living/partner
	// Первая связка определяет характер танца. Дальше шаги меняются по ходу раунда.
	var/static/list/styles = list(
		"Вальс" = list("level" = 1, "group" = "Бальные", "pattern" = "WDASAD", "description" = "Плавный шаг на три с подъёмом и мягким спуском."),
		"Фокстрот" = list("level" = 1, "group" = "Бальные", "pattern" = "WDAWSDSA", "description" = "Длинные скользящие шаги вперёд и назад."),
		"Бачата" = list("level" = 1, "group" = "Латиноамериканские", "pattern" = "AAAWDDDS", "description" = "Три шага в сторону и подъём на четвёртый счёт."),
		"Румба" = list("level" = 1, "group" = "Латиноамериканские", "pattern" = "WSADSWDA", "description" = "Мягкие короткие шаги с широким покачиванием в стороны."),
		"Диско" = list("level" = 1, "group" = "Клубные", "pattern" = "ADWSDAWS", "description" = "Высокие прыжки с пружинистым приземлением."),
		"Робот" = list("level" = 1, "group" = "Клубные", "pattern" = "WWDDSSAA", "description" = "Отрывистые прямые движения с коротким замиранием."),
		"Твист" = list("level" = 1, "group" = "Ретро и народные", "pattern" = "ADADWSDA", "description" = "Быстрые покачивания влево и вправо на месте."),
		"Полька" = list("level" = 1, "group" = "Ретро и народные", "pattern" = "AWADSD", "description" = "Два боковых шага и подскок с переносом веса."),

		"Танго" = list("level" = 2, "group" = "Бальные", "pattern" = "WWASDDSA", "description" = "Резкие выпады в стороны с быстрым переносом веса."),
		"Мазурка" = list("level" = 2, "group" = "Бальные", "pattern" = "AADDSW", "description" = "Боковые шаги и высокий подскок на третью долю."),
		"Сальса" = list("level" = 2, "group" = "Латиноамериканские", "pattern" = "ASDWDSAW", "description" = "Перекаты с ноги на ногу с покачиванием корпуса."),
		"Самба" = list("level" = 2, "group" = "Латиноамериканские", "pattern" = "WASDWDAS", "description" = "Пружинящие шаги с чередованием высоких и низких прыжков."),
		"Ча-ча-ча" = list("level" = 2, "group" = "Латиноамериканские", "pattern" = "ADAAWDSS", "description" = "Короткие приставные шаги с двойным притопом."),
		"Шаффл" = list("level" = 2, "group" = "Клубные", "pattern" = "AWSADWSD", "description" = "Скользящие шаги с попеременным выносом ноги вперёд."),
		"Хип-хоп" = list("level" = 2, "group" = "Клубные", "pattern" = "SSAWSDDW", "description" = "Низкая посадка и резкие подъёмы через шаг."),
		"Лунная походка" = list("level" = 2, "group" = "Клубные", "pattern" = "SSASSSDS", "description" = "Скольжение назад с лёгким подъёмом на носки."),

		"Квикстеп" = list("level" = 3, "group" = "Бальные", "pattern" = "WDDASAAW", "description" = "Лёгкие подскоки на каждом втором шаге."),
		"Венский вальс" = list("level" = 3, "group" = "Бальные", "pattern" = "DAWSDA", "description" = "Размашистые дуги с акцентом на первую долю."),
		"Пасодобль" = list("level" = 3, "group" = "Латиноамериканские", "pattern" = "WWDASDAD", "description" = "Уверенные выпады вперёд с резким отступлением."),
		"Тектоник" = list("level" = 3, "group" = "Клубные", "pattern" = "WADSDWAS", "description" = "Резкие диагональные смещения с чередованием сторон."),
		"Рок-н-ролл" = list("level" = 3, "group" = "Ретро и народные", "pattern" = "ADWDSAWA", "description" = "Размашистые махи в стороны с прыжком через шаг."),
		"Чарльстон" = list("level" = 3, "group" = "Ретро и народные", "pattern" = "WSWASWDS", "description" = "Поочерёдные выбросы ног вперёд и назад."),
		"Канкан" = list("level" = 3, "group" = "Ретро и народные", "pattern" = "AWDWAWSW", "description" = "Высокие взмахи через шаг с отклонением назад."),
		"Гопак" = list("level" = 3, "group" = "Ретро и народные", "pattern" = "SASDSAWW", "description" = "Присядки с широкими выпадами и прыжком на четвёртый счёт."),
	)
	var/static/list/levels = list("Легко", "Средне", "Сложно")
	var/static/list/durations = list(60 SECONDS, 75 SECONDS, 90 SECONDS)
	var/static/list/intervals = list(
		list(0.8 SECONDS, 0.7 SECONDS, 0.6 SECONDS),
		list(0.6 SECONDS, 0.5 SECONDS, 0.4 SECONDS),
		list(0.45 SECONDS, 0.375 SECONDS, 0.3 SECONDS),
	)
	var/static/list/windows = list(0.22 SECONDS, 0.16 SECONDS, 0.12 SECONDS)
	var/static/list/double_every = list(list(0, 0, 0), list(0, 8, 4), list(6, 4, 3))
	var/static/list/mirror = list("A" = "D", "D" = "A", "W" = "S", "S" = "W")
	var/static/list/directions = list("A" = WEST, "D" = EAST, "W" = NORTH, "S" = SOUTH)
	var/style
	var/level
	var/invite_until
	var/start_time
	var/list/stages = list()
	var/list/times = list()
	var/list/partial = list(0, 0)
	var/list/partial_error = list(0, 0)
	var/tolerance
	var/list/steps = list()
	var/list/leader_marks = list()
	var/list/partner_marks = list()
	var/travel = FALSE
	var/list/floor_tiles
	var/list/route
	var/route_step = 1
	var/route_number = 1
	var/list/sequence
	var/leader_corner = 1
	var/partner_corner
	// После основных шагов исполняем две связанные фигуры. Знак поворота задаёт направление вращения.
	var/static/list/figures = list(
		"Вальс" = DANCE_PHRASE(3, DANCE_CIRCLE, DANCE_EXCHANGE, DANCE_REVERSE,
			DANCE_MOVE("Подъём по дуге", 0, DANCE_POINT(4,-5,0,5,0.22), DANCE_POINT(8,0,4,12,0.26), DANCE_POINT(4,6,3,6,0.25)),
			DANCE_MOVE("Правый поворот", 1, DANCE_POINT(-4,6,2,-6,0.25), DANCE_POINT(-7,0,4,-11,0.25), DANCE_POINT(-3,-5,1,-4,0.25))),
		"Фокстрот" = DANCE_PHRASE(2, DANCE_PROMENADE, DANCE_CHASE, DANCE_CIRCLE,
			DANCE_MOVE("Перо", 0, DANCE_POINT(1,5,0,3,0.3), DANCE_POINT(4,9,1,6,0.25), DANCE_POINT(6,5,1,4,0.15)),
			DANCE_MOVE("Скользящий отход", 0, DANCE_POINT(3,-4,0,2,0.15), DANCE_POINT(1,-9,0,-4,0.35), DANCE_POINT(-4,-6,0,-7,0.2))),
		"Бачата" = DANCE_PHRASE(2, DANCE_PROMENADE, DANCE_ROCK, DANCE_EXCHANGE,
			DANCE_MOVE("Приставка с акцентом", 0, DANCE_POINT(2,4,0,-6,0.2), DANCE_POINT(3,8,0,-12,0.3), DANCE_POINT(4,8,3,8,0.2)),
			DANCE_MOVE("Волна корпусом", 0, DANCE_POINT(6,0,2,11,0.25), DANCE_POINT(8,-2,-2,2,0.25), DANCE_POINT(3,-4,0,-12,0.25))),
		"Румба" = DANCE_PHRASE(2, DANCE_ROCK, DANCE_CHASE, DANCE_PROMENADE,
			DANCE_MOVE("Веер", 0, DANCE_POINT(3,3,0,-7,0.2), DANCE_POINT(-2,8,0,-16,0.3), DANCE_POINT(-7,4,0,-20,0.2)),
			DANCE_MOVE("Медленное притяжение", 0, DANCE_POINT(-4,-2,0,-9,0.18), DANCE_POINT(4,0,1,9,0.37), DANCE_POINT(8,0,0,15,0.18))),
		"Диско" = DANCE_PHRASE(2, DANCE_EXCHANGE, DANCE_PROMENADE, DANCE_REVERSE,
			DANCE_MOVE("Диагональный взлёт", 0, DANCE_POINT(-3,0,-2,-8,0.2), DANCE_POINT(5,3,8,19,0.32), DANCE_POINT(7,3,0,12,0.26)),
			DANCE_MOVE("Разворот на носке", -1, DANCE_POINT(0,-4,3,-14,0.25), DANCE_POINT(-6,-3,4,-18,0.27), DANCE_POINT(-6,1,1,0,0.2))),
		"Робот" = DANCE_PHRASE(2, DANCE_ROCK, DANCE_PROMENADE, DANCE_ROCK,
			DANCE_MOVE("Угол", 0, DANCE_POINT(7,0,0,0,0.25), DANCE_POINT(7,6,0,0,0.25), DANCE_POINT(0,6,0,0,0.25)),
			DANCE_MOVE("Фиксация", 0, DANCE_POINT(0,0,-4,0,0.2), DANCE_POINT(0,0,-4,0,0.25), DANCE_POINT(0,0,-4,16,0.22))),
		"Твист" = DANCE_PHRASE(2, DANCE_ROCK, DANCE_EXCHANGE, DANCE_ROCK,
			DANCE_MOVE("Скрутка вниз", 0, DANCE_POINT(2,0,-1,14,0.22), DANCE_POINT(-2,0,-3,-14,0.28), DANCE_POINT(1,0,-5,12,0.25)),
			DANCE_MOVE("Раскрутка вверх", 0, DANCE_POINT(-2,0,-3,-12,0.2), DANCE_POINT(3,0,1,17,0.3), DANCE_POINT(-3,0,3,-10,0.3))),
		"Полька" = DANCE_PHRASE(2, DANCE_CHASE, DANCE_EXCHANGE, DANCE_PROMENADE,
			DANCE_MOVE("Галоп", 0, DANCE_POINT(2,4,4,8,0.22), DANCE_POINT(2,6,0,3,0.2), DANCE_POINT(2,9,5,13,0.25)),
			DANCE_MOVE("Поворот вприпрыжку", 1, DANCE_POINT(5,0,3,9,0.2), DANCE_POINT(4,-4,0,0,0.24), DANCE_POINT(0,-6,6,-11,0.26))),
		"Танго" = DANCE_PHRASE(2, DANCE_EXCHANGE, DANCE_ROCK, DANCE_CHASE,
			DANCE_MOVE("Корте", 0, DANCE_POINT(7,3,-2,18,0.22), DANCE_POINT(7,3,-2,18,0.35), DANCE_POINT(4,-1,0,5,0.2)),
			DANCE_MOVE("Очо", 0, DANCE_POINT(-3,-6,0,-14,0.25), DANCE_POINT(5,0,1,0,0.25), DANCE_POINT(-3,6,0,14,0.25))),
		"Мазурка" = DANCE_PHRASE(3, DANCE_PROMENADE, DANCE_CIRCLE, DANCE_EXCHANGE,
			DANCE_MOVE("Притоп с поклоном", 0, DANCE_POINT(4,3,2,6,0.18), DANCE_POINT(5,4,-3,14,0.19), DANCE_POINT(6,4,-2,19,0.3)),
			DANCE_MOVE("Взлёт на три", 1, DANCE_POINT(0,-4,0,3,0.25), DANCE_POINT(3,-7,-2,9,0.23), DANCE_POINT(4,-7,9,-8,0.26))),
		"Сальса" = DANCE_PHRASE(2, DANCE_EXCHANGE, DANCE_REVERSE, DANCE_CHASE,
			DANCE_MOVE("Перекрёстный выход", 0, DANCE_POINT(5,-4,0,12,0.22), DANCE_POINT(7,1,1,-6,0.26), DANCE_POINT(1,7,0,-14,0.25)),
			DANCE_MOVE("Внутренний поворот", -1, DANCE_POINT(-4,3,1,-11,0.2), DANCE_POINT(-5,-4,2,0,0.3), DANCE_POINT(4,-5,1,13,0.25))),
		"Самба" = DANCE_PHRASE(2, DANCE_CIRCLE, DANCE_CHASE, DANCE_ROCK,
			DANCE_MOVE("Ботафого", 0, DANCE_POINT(6,3,2,12,0.28), DANCE_POINT(3,6,-2,-6,0.2), DANCE_POINT(-2,5,3,-15,0.24)),
			DANCE_MOVE("Пружина", 0, DANCE_POINT(-3,0,5,-9,0.19), DANCE_POINT(0,0,-2,0,0.23), DANCE_POINT(4,0,8,13,0.28))),
		"Ча-ча-ча" = DANCE_PHRASE(2, DANCE_ROCK, DANCE_EXCHANGE, DANCE_PROMENADE,
			DANCE_MOVE("Тройная приставка", 0, DANCE_POINT(0,3,-1,6,0.16), DANCE_POINT(0,5,1,-3,0.16), DANCE_POINT(0,8,-1,9,0.22)),
			DANCE_MOVE("Раскрытие в сторону", 0, DANCE_POINT(3,-1,0,4,0.2), DANCE_POINT(-2,-6,1,-8,0.24), DANCE_POINT(-6,-7,0,-16,0.24))),
		"Шаффл" = DANCE_PHRASE(2, DANCE_CHASE, DANCE_PROMENADE, DANCE_EXCHANGE,
			DANCE_MOVE("Бег на месте", 0, DANCE_POINT(3,6,2,-7,0.26), DANCE_POINT(-2,-4,0,5,0.32), DANCE_POINT(-3,-7,3,9,0.17)),
			DANCE_MOVE("Т-шаг", 0, DANCE_POINT(0,6,0,0,0.22), DANCE_POINT(6,6,1,9,0.23), DANCE_POINT(-5,6,0,-7,0.32))),
		"Хип-хоп" = DANCE_PHRASE(2, DANCE_ROCK, DANCE_CHASE, DANCE_EXCHANGE,
			DANCE_MOVE("Низкий грув", 0, DANCE_POINT(-5,0,-4,-12,0.23), DANCE_POINT(0,0,-5,3,0.22), DANCE_POINT(6,0,-3,17,0.27)),
			DANCE_MOVE("Стоп-кадр", 0, DANCE_POINT(3,1,4,-12,0.22), DANCE_POINT(5,2,0,-19,0.18), DANCE_POINT(5,2,0,-19,0.32))),
		"Лунная походка" = DANCE_PHRASE(2, DANCE_PROMENADE, DANCE_REVERSE, DANCE_PROMENADE,
			DANCE_MOVE("Затяжное скольжение", 0, DANCE_POINT(6,0,2,10,0.18), DANCE_POINT(-2,0,1,10,0.27), DANCE_POINT(-10,0,0,10,0.27)),
			DANCE_MOVE("Зависание", 0, DANCE_POINT(3,0,1,8,0.18), DANCE_POINT(7,0,2,23,0.32), DANCE_POINT(7,0,2,23,0.2))),
		"Квикстеп" = DANCE_PHRASE(2, DANCE_CHASE, DANCE_CIRCLE, DANCE_PROMENADE,
			DANCE_MOVE("Шассе", 0, DANCE_POINT(2,4,2,4,0.2), DANCE_POINT(3,5,0,1,0.18), DANCE_POINT(5,9,4,8,0.27)),
			DANCE_MOVE("Лёгкий пробег", 0, DANCE_POINT(-3,-3,3,-7,0.2), DANCE_POINT(-6,-5,0,-4,0.19), DANCE_POINT(-8,-2,4,4,0.26))),
		"Венский вальс" = DANCE_PHRASE(3, DANCE_REVERSE, DANCE_CIRCLE, DANCE_EXCHANGE,
			DANCE_MOVE("Внешний круг", 1, DANCE_POINT(9,-3,1,13,0.24), DANCE_POINT(0,7,4,0,0.26), DANCE_POINT(-9,-3,1,-13,0.26)),
			DANCE_MOVE("Обратное вращение", -1, DANCE_POINT(-6,4,3,-9,0.25), DANCE_POINT(0,-7,1,0,0.25), DANCE_POINT(6,4,3,9,0.25))),
		"Пасодобль" = DANCE_PHRASE(2, DANCE_CHASE, DANCE_ROCK, DANCE_REVERSE,
			DANCE_MOVE("Вызов", 0, DANCE_POINT(-5,0,1,-9,0.24), DANCE_POINT(8,0,-2,15,0.3), DANCE_POINT(8,0,-2,15,0.2)),
			DANCE_MOVE("Взмах плаща", 1, DANCE_POINT(2,-7,0,-15,0.23), DANCE_POINT(-6,-3,2,-5,0.23), DANCE_POINT(-4,7,1,17,0.28))),
		"Тектоник" = DANCE_PHRASE(2, DANCE_REVERSE, DANCE_ROCK, DANCE_EXCHANGE,
			DANCE_MOVE("Ломаная диагональ", 0, DANCE_POINT(5,5,0,-14,0.23), DANCE_POINT(-4,4,0,9,0.24), DANCE_POINT(4,-4,0,-9,0.3)),
			DANCE_MOVE("Изоляция", 0, DANCE_POINT(0,0,2,17,0.25), DANCE_POINT(0,0,2,-13,0.31), DANCE_POINT(0,0,-3,-13,0.19))),
		"Рок-н-ролл" = DANCE_PHRASE(2, DANCE_EXCHANGE, DANCE_CIRCLE, DANCE_CHASE,
			DANCE_MOVE("Раскачка с отрывом", 0, DANCE_POINT(-6,0,-1,-16,0.23), DANCE_POINT(2,0,4,5,0.24), DANCE_POINT(7,0,7,20,0.25)),
			DANCE_MOVE("Нырок под руку", 1, DANCE_POINT(4,-4,-2,15,0.23), DANCE_POINT(7,0,-5,21,0.26), DANCE_POINT(3,5,2,0,0.28))),
		"Чарльстон" = DANCE_PHRASE(2, DANCE_PROMENADE, DANCE_EXCHANGE, DANCE_CHASE,
			DANCE_MOVE("Носки внутрь", 0, DANCE_POINT(4,-4,1,-11,0.24), DANCE_POINT(1,0,0,8,0.23), DANCE_POINT(4,4,1,-11,0.26)),
			DANCE_MOVE("Выброс назад", 0, DANCE_POINT(2,5,1,9,0.21), DANCE_POINT(-2,-4,2,-10,0.29), DANCE_POINT(-3,-8,4,-17,0.2))),
		"Канкан" = DANCE_PHRASE(2, DANCE_PROMENADE, DANCE_ROCK, DANCE_PROMENADE,
			DANCE_MOVE("Двойной взмах", 0, DANCE_POINT(2,0,6,-14,0.23), DANCE_POINT(3,0,1,0,0.2), DANCE_POINT(4,0,11,-25,0.29)),
			DANCE_MOVE("Боковой выпад", 0, DANCE_POINT(-3,0,-2,8,0.2), DANCE_POINT(-8,0,-6,17,0.27), DANCE_POINT(-8,0,-6,17,0.18))),
		"Гопак" = DANCE_PHRASE(2, DANCE_ROCK, DANCE_REVERSE, DANCE_CHASE,
			DANCE_MOVE("Присядка", 0, DANCE_POINT(-5,0,-5,-14,0.25), DANCE_POINT(0,0,-6,0,0.22), DANCE_POINT(5,0,-5,14,0.28)),
			DANCE_MOVE("Прыжок с разворотом", -1, DANCE_POINT(0,0,-4,0,0.2), DANCE_POINT(3,0,10,13,0.32), DANCE_POINT(4,0,-2,-5,0.28))),
	)
	// Углы площадки нумеруются по периметру. Каждая пара чисел — откуда и куда шагнуть.
	var/static/list/pair_routes = list(
		DANCE_EXCHANGE = list(1,4, 2,1, 4,3, 3,2),
		DANCE_CIRCLE = list(1,4, 2,1, 4,3, 1,4, 3,2, 4,3, 2,1, 3,2),
		DANCE_PROMENADE = list(1,4, 2,3, 4,1, 3,2),
		DANCE_REVERSE = list(2,3, 1,2, 3,4, 2,3, 4,1, 3,4, 1,2, 4,1),
		DANCE_CHASE = list(2,3, 1,2, 3,4, 4,1),
		DANCE_ROCK = list(1,4, 4,1, 2,3, 3,2),
	)

/datum/dance_session/New(mob/living/dancer)
	..()
	leader = dancer
	join_dance(leader)

/datum/dance_session/proc/join_dance(mob/living/dancer)
	dancer.dance_session = src
	RegisterSignal(dancer, list(COMSIG_PARENT_QDELETING, COMSIG_MOB_CLIENT_LOGOUT, COMSIG_LIVING_DEATH), PROC_REF(end_dance))

/datum/dance_session/proc/end_dance()
	SIGNAL_HANDLER
	qdel(src)

/datum/dance_session/Destroy()
	SStgui.close_uis(src)
	if(leader?.dance_session == src)
		if(start_time)
			animate(leader, tag = DANCE_ANIMATION, flags = ANIMATION_END_NOW)
		leader.dance_session = null
	if(partner?.dance_session == src)
		if(start_time)
			animate(partner, tag = DANCE_ANIMATION, flags = ANIMATION_END_NOW)
		partner.dance_session = null
	leader = null
	partner = null
	floor_tiles = null
	route = null
	return ..()

/datum/dance_session/proc/in_reach(mob/living/other)
	return other != leader && other?.can_dance() && leader.Adjacent(other) && (other in view(1, leader)) && (leader in view(1, other))

/datum/dance_session/ui_status(mob/user, datum/ui_state/state)
	if((user != leader && user != partner) || !leader?.can_dance() || (partner && !in_reach(partner)))
		return UI_CLOSE
	if(invite_until && world.time >= invite_until)
		return UI_CLOSE
	return UI_INTERACTIVE

/datum/dance_session/ui_close(mob/user, datum/tgui/ui)
	qdel(src)

/datum/dance_session/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui && !QDELETED(src))
		ui = new(user, src, "DanceFloor", "Танцпол")
		if(!ui.open() && !QDELETED(src))
			qdel(src)

/datum/dance_session/ui_static_data(mob/user)
	var/static/list/library
	if(!library)
		library = list()
		for(var/style_name in styles)
			var/list/entry = styles[style_name]
			var/list/moves = figures[style_name]["moves"]
			library[style_name] = list("group" = entry["group"], "level" = entry["level"], "description" = "[entry["description"]] Фигуры: «[moves[1]["label"]]» и «[moves[2]["label"]]».")
	return list("styles" = library, "levels" = levels, "durations" = durations)

/datum/dance_session/ui_data(mob/user)
	var/mob/living/other = user == leader ? partner : leader
	var/list/data = list(
		"music" = SSjukeboxes.dance_music(user),
		"partner" = other?.name,
		"style" = style,
		"level" = level,
		"travel" = travel,
	)
	if(invite_until)
		data["phase"] = user == leader ? "waiting" : "invite"
		data["seconds"] = CEILING((invite_until - world.time) / (1 SECONDS), 1)
	else if(start_time)
		var/elapsed = REALTIMEOFDAY - start_time
		data["phase"] = elapsed > times[times.len] + tolerance + DANCE_MAX_PING ? "results" : "play"
		data["elapsed"] = elapsed + clamp(user.client?.avgping / 200, 0, DANCE_MAX_PING / 2)
		data["stages"] = stages
		data["window"] = tolerance
		data["steps"] = steps
		data["marks"] = user == leader ? leader_marks : partner_marks
		data["otherMarks"] = user == leader ? partner_marks : leader_marks
	else
		data["phase"] = "menu"
		var/list/candidates = list()
		if(world.time >= leader.next_dance_invite)
			for(var/mob/living/candidate in oview(1, leader))
				if(!candidate.dance_session && world.time >= candidate.next_dance_invite && in_reach(candidate))
					candidates += list(list("id" = REF(candidate), "name" = candidate.name))
		data["candidates"] = candidates
		data["cooldown"] = max(0, CEILING((leader.next_dance_invite - world.time) / (1 SECONDS), 1))
	return data

/datum/dance_session/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || usr != ui.user || ui_status(usr, state) != UI_INTERACTIVE)
		return FALSE
	if(action == "leave")
		qdel(src)
		return FALSE
	if(start_time)
		if(action == "step")
			return perform_step(usr, params["index"], params["key"])
		return FALSE
	if(invite_until)
		if(action != "accept" || usr != partner)
			return FALSE
		begin_round()
		return TRUE
	if(action != "start" || usr != leader || !istext(params["style"]) || !styles[params["style"]])
		return FALSE
	style = params["style"]
	level = styles[style]["level"]
	var/target = params["partner"]
	if(target == "solo")
		begin_round()
		return TRUE
	if(!istext(target) || world.time < leader.next_dance_invite)
		return FALSE
	for(var/mob/living/candidate in oview(1, leader))
		if(REF(candidate) != target || candidate.dance_session || world.time < candidate.next_dance_invite || !in_reach(candidate))
			continue
		partner = candidate
		travel = TRUE
		join_dance(partner)
		partner.next_dance_invite = leader.next_dance_invite = world.time + DANCE_INVITE_COOLDOWN
		invite_until = world.time + DANCE_INVITE_TIME
		ui_interact(partner)
		return !QDELETED(src)
	to_chat(leader, span_warning("Партнёр уже недоступен."))
	return TRUE

/datum/dance_session/proc/begin_round()
	invite_until = null
	sequence = figures[style]
	if(partner && !prepare_floor())
		stop_travel()
	var/list/music = SSjukeboxes.dance_music(leader)
	var/beat
	start_time = REALTIMEOFDAY + DANCE_COUNTDOWN
	// Начинаем на доле трека. Каждая часть ускоряется и занимает целое число долей.
	if(music && music["bpm"] >= 60 && music["bpm"] <= 200)
		beat = (1 MINUTES) / music["bpm"]
		var/phase = music["phase"] + DANCE_COUNTDOWN
		start_time += CEILING(phase, beat) - phase
	tolerance = windows[level]
	var/elapsed = 0
	for(var/stage in 1 to DANCE_STAGES)
		var/interval = intervals[level][stage]
		var/target = durations[level] * stage / DANCE_STAGES - elapsed
		if(beat)
			interval = round(interval / beat, 0.125) * beat
		var/count = round(target / interval, 8)
		stages += list(list("start" = elapsed, "first" = steps.len, "interval" = interval, "count" = count))
		add_steps(stage, count, elapsed, interval)
		elapsed += count * interval
	leader.visible_message(span_notice("[leader] начинает танец «[style]»[partner ? " в паре с [partner]" : ""]."))

/datum/dance_session/proc/add_steps(stage, count, elapsed, interval)
	var/pattern = styles[style]["pattern"]
	var/double_period = double_every[level][stage]
	var/reverse = FALSE
	for(var/i in 1 to count)
		var/position = ((i - 1) % length(pattern)) + 1
		if(position == 1)
			reverse = steps.len && prob(50)
		var/key = copytext(pattern, position, position + 1)
		if(level == 1 && stage == 1)
			key = (key == "W" || key == "A") ? "A" : "D"
		else if((level == 3 && i % 4 == 0) || (stage == 3 && prob(25)))
			key = pick("A", "W", "S", "D")
		if(reverse)
			key = mirror[key]
		// Даём освоить первую связку до появления двойных шагов.
		if(double_period && steps.len >= length(pattern) && i % double_period == 0)
			var/second = (key == "A" || key == "D") ? pick("W", "S") : pick("A", "D")
			key += second
		steps += key
		times += elapsed + (i - 1) * interval

/datum/dance_session/proc/perform_step(mob/living/dancer, index, key)
	if(!isnum(index) || index != round(index) || index < 1 || index > steps.len || !istext(key) || !directions[key])
		return FALSE
	var/list/marks = dancer == leader ? leader_marks : partner_marks
	if(index <= marks.len)
		return FALSE
	// Компенсируем половину времени пути пакета. Клиент не задаёт время попадания.
	var/delta = REALTIMEOFDAY - start_time - clamp(dancer.client.avgping / 200, 0, DANCE_MAX_PING / 2) - times[index]
	var/interval = index < times.len ? times[index + 1] - times[index] : times[index] - times[index - 1]
	var/previous_interval = index > 1 ? times[index] - times[index - 1] : interval
	if(delta < -previous_interval / 2 || delta >= interval / 2)
		return FALSE
	var/expected = steps[index]
	var/error = abs(delta)
	if(!findtextEx(expected, key) || error > tolerance)
		marks.len = index
		marks[index] = "miss"
		return TRUE
	if(length(expected) == 2)
		// Знак индекса обозначает, какая из двух клавиш уже нажата.
		var/slot = dancer == leader ? 1 : 2
		var/pressed = key == copytext(expected, 1, 2) ? index : -index
		if(partial[slot] == pressed)
			return FALSE
		if(partial[slot] != -pressed)
			partial[slot] = pressed
			partial_error[slot] = error
			return FALSE
		error = max(error, partial_error[slot])
	marks.len = index
	marks[index] = error <= tolerance / 2 ? "perfect" : "good"
	var/beats = sequence["beats"]
	var/phase = (index - 1) % (4 * beats)
	if(phase >= 2 * beats)
		var/list/figure = sequence["moves"][phase < 3 * beats ? 1 : 2]
		animate_figure(dancer, index, figure, interval, marks, phase % beats, beats)
		return TRUE
	animate_basic(dancer, index, expected, interval)
	if(!partner || !travel)
		return TRUE
	// Переход выполняет только второе попадание по общей ноте.
	var/list/other_marks = dancer == leader ? partner_marks : leader_marks
	if(other_marks.len == index && other_marks[index] != "miss")
		travel_step()
	return TRUE

/datum/dance_session/proc/stop_travel()
	travel = FALSE
	floor_tiles = null
	route = null
	var/message = span_notice("Для переходов нужна свободная площадка 2×2. Продолжаем танец на месте.")
	to_chat(leader, message)
	to_chat(partner, message)

/datum/dance_session/proc/clear_floor(turf/open/floor/tile, list/ignore = null)
	if(!isfloorturf(tile) || tile.active_hotspot || tile.GetComponent(/datum/component/wet_floor))
		return FALSE
	return !tile.is_blocked_turf(ignore_atoms = ignore)

/datum/dance_session/proc/prepare_floor()
	var/list/dancers = list(leader, partner)
	for(var/direction in GLOB.cardinals)
		var/turf/second = get_step(leader, direction)
		var/turf/fourth = get_step(leader, turn(direction, 90))
		var/turf/third = get_step(leader, direction | turn(direction, 90))
		if(!second || !third || !fourth)
			continue
		var/list/corners = list(leader.loc, second, third, fourth)
		if(!(partner.loc in corners))
			continue
		var/clear = TRUE
		for(var/turf/tile as anything in corners)
			if(!clear_floor(tile, dancers))
				clear = FALSE
				break
		if(!clear)
			continue
		if(partner.loc == fourth)
			corners.Swap(2, 4)
		partner_corner = corners.Find(partner.loc)
		// Из общей клетки или с диагонали сначала выходим на соседнюю сторону.
		if(partner_corner != 2)
			route = list(partner_corner, 2)
		floor_tiles = corners
		return TRUE
	return FALSE

/datum/dance_session/proc/can_travel(mob/living/dancer)
	if(!dancer.can_dance() || !CHECK_ALL_MOBILITY(dancer, MOBILITY_MOVE | MOBILITY_STAND) || !dancer.has_gravity())
		return FALSE
	if(dancer.buckled || dancer.has_buckled_mobs() || dancer.pulling || dancer.pulledby || dancer.throwing || dancer.anchored)
		return FALSE
	if(dancer.remote_control || dancer.control_object || dancer.incorporeal_move || dancer.shifting || dancer.tilting || dancer.is_shifted || isAI(dancer))
		return FALSE
	return !dancer.get_confusion_movement_level()

/datum/dance_session/proc/travel_step()
	if(leader.loc != floor_tiles[leader_corner] || partner.loc != floor_tiles[partner_corner] || !can_travel(leader) || !can_travel(partner))
		stop_travel()
		return
	if(!route)
		var/list/order = sequence["routes"]
		var/figure = order[route_number]
		route = pair_routes[figure]
		route_number = route_number % order.len + 1
	var/origin = route[route_step]
	var/destination = route[route_step + 1]
	var/mob/living/mover = partner_corner == origin ? partner : leader
	var/turf/target = floor_tiles[destination]
	if(mover.loc != floor_tiles[origin] || !clear_floor(target) || !mover.Adjacent(target) || (locate(/mob/living) in target))
		stop_travel()
		return
	// Обычный клиентский шаг учитывает задержку, препятствия и эффекты пола.
	if(world.time < mover.client.move_delay)
		return
	mover.client.Move(target, get_dir(mover, target))
	if(QDELETED(src))
		return
	if(mover.loc != target)
		stop_travel()
		return
	if(mover == leader)
		leader_corner = destination
	else
		partner_corner = destination
	route_step += 2
	if(route_step > route.len)
		route_step = 1
		route = null

// Смещения в пикселях, наклон в градусах, время в долях шага. Партнёр отражает движение по полу.
#define DANCE_POSE(X, Y, Z, TILT, PART, CURVE) pixel_x = base_x + reach * (X), pixel_y = base_y + reach * (Y), pixel_z = base_z + amplitude * (Z), transform = turn(base, reach * (TILT)), time = interval * (PART), easing = CURVE
#define DANCE_START(X, Y, Z, TILT, PART, CURVE) animate(dancer, DANCE_POSE(X, Y, Z, TILT, PART, CURVE), flags = ANIMATION_END_NOW, tag = DANCE_ANIMATION)
#define DANCE_NEXT(X, Y, Z, TILT, PART, CURVE) animate(DANCE_POSE(X, Y, Z, TILT, PART, CURVE))

/datum/dance_session/proc/animate_figure(mob/living/dancer, index, list/figure, interval, list/marks, beat, beats)
	var/side = dancer == leader ? 1 : -1
	var/mob/living/other = dancer == leader ? partner : leader
	var/rotation = figure["turn"]
	if(rotation)
		dancer.setDir(turn(dancer.dir, 90 * side * rotation))
	else if(other && other.loc != dancer.loc && !beat)
		dancer.setDir(get_cardinal_dir(dancer, other))
	// Первая удачная доля запускает остаток фигуры. Не прерываем дугу повторными попаданиями.
	for(var/previous in (index - beat) to (index - 1))
		if(marks[previous] && marks[previous] != "miss")
			return
	var/amplitude = clamp(interval / (0.6 SECONDS), 0.75, 1)
	var/finish = min(times.len, index + beats - beat)
	var/duration = times[finish] - times[index]
	if(index + beats - beat > times.len)
		duration += times[times.len] - times[times.len - 1]
	var/base_x = dancer.pixel_x
	var/base_y = dancer.pixel_y
	var/base_z = dancer.pixel_z
	var/matrix/base = matrix(dancer.transform)
	var/toward_x = other ? SIGN(other.x - dancer.x) : 1
	var/toward_y = other ? SIGN(other.y - dancer.y) : 0
	if(!toward_x && !toward_y)
		toward_x = side
	if(toward_x && toward_y)
		toward_x /= SQRT_2
		toward_y /= SQRT_2
	var/curve = style == "Робот" || style == "Лунная походка" ? LINEAR_EASING : SINE_EASING
	var/remaining = 1
	for(var/list/point as anything in figure["points"])
		var/target_x = base_x + amplitude * (toward_x * point["x"] - toward_y * point["y"])
		var/target_y = base_y + amplitude * (toward_y * point["x"] + toward_x * point["y"])
		var/target_z = base_z + amplitude * point["z"]
		var/matrix/pose = turn(base, side * amplitude * point["angle"])
		var/part = point["part"]
		if(remaining == 1)
			animate(dancer, pixel_x = target_x, pixel_y = target_y, pixel_z = target_z, transform = pose, time = duration * part, easing = curve, flags = ANIMATION_END_NOW, tag = DANCE_ANIMATION)
		else
			animate(pixel_x = target_x, pixel_y = target_y, pixel_z = target_z, transform = pose, time = duration * part, easing = curve)
		remaining -= part
	animate(pixel_x = base_x, pixel_y = base_y, pixel_z = base_z, transform = base, time = duration * remaining, easing = curve)

/datum/dance_session/proc/animate_basic(mob/living/dancer, index, key, interval)
	var/side = dancer == leader ? 1 : -1
	var/stride = index % 2 ? 1 : -1
	var/lateral = findtextEx(key, "A") ? -1 : findtextEx(key, "D") ? 1 : stride
	var/forward = findtextEx(key, "W") ? 1 : findtextEx(key, "S") ? -1 : 0
	var/amplitude = clamp(interval / (0.8 SECONDS), 0.55, 1)
	var/matrix/base = matrix(dancer.transform)
	var/base_x = dancer.pixel_x
	var/base_y = dancer.pixel_y
	var/base_z = dancer.pixel_z
	var/reach = side * amplitude
	var/return_time = 0.35
	switch(style)
		if("Вальс")
			var/rise = index % 3 == 2 ? 5 : 2
			var/arc = (index - 1) % 6 < 3 ? 1 : -1
			DANCE_START(4 * arc, -2, 0, 6 * arc, 0.3, SINE_EASING)
			DANCE_NEXT(7 * arc, 2, rise, 12 * arc, 0.35, SINE_EASING)
		if("Венский вальс")
			DANCE_START(8 * stride, 1, 1, 15 * stride, 0.3, SINE_EASING)
			DANCE_NEXT(3 * stride, 6, index % 3 == 1 ? 3 : 1, 6 * stride, 0.35, SINE_EASING)
		if("Танго")
			DANCE_START(8 * lateral, 3 * forward, -2, 19 * lateral, 0.35, SINE_EASING)
			DANCE_NEXT(8 * lateral, 3 * forward, -2, 19 * lateral, 0.3, LINEAR_EASING)
		if("Фокстрот")
			var/slide = (index - 1) % 4 < 2 ? 9 : -5
			DANCE_START(3 * lateral, slide, 0, 5 * lateral, 0.6, SINE_EASING)
			return_time = 0.4
		if("Квикстеп")
			DANCE_START(6 * lateral, 2 * forward, index % 2 ? 1 : 7, 9 * lateral, 0.45, SINE_EASING)
			return_time = 0.55
		if("Мазурка")
			DANCE_START(5 * lateral, 0, -2, 12 * lateral, 0.3, SINE_EASING)
			DANCE_NEXT(7 * lateral, 0, index % 3 ? 1 : 8, -4 * lateral, 0.35, SINE_EASING)
		if("Сальса")
			DANCE_START(-2 * stride, -2, 0, 7 * stride, 0.25, SINE_EASING)
			DANCE_NEXT(5 * stride, 2, 1, -12 * stride, 0.4, SINE_EASING)
		if("Бачата")
			var/offset = index % 4 ? lateral * (3 + index % 4 * 2) : 0
			DANCE_START(offset, 0, index % 4 ? 0 : 5, -12 * lateral, 0.4, SINE_EASING)
			DANCE_NEXT(offset, 0, 0, 3 * lateral, 0.25, SINE_EASING)
		if("Румба")
			DANCE_START(7 * stride, 0, 0, -15 * stride, 0.5, SINE_EASING)
			return_time = 0.5
		if("Самба")
			DANCE_START(3 * lateral, 0, index % 2 ? 4 : 8, 11 * lateral, 0.35, SINE_EASING)
			DANCE_NEXT(5 * lateral, 0, -1, 0, 0.3, SINE_EASING)
		if("Ча-ча-ча")
			DANCE_START(3 * lateral, 0, -1, 6 * lateral, 0.25, SINE_EASING)
			DANCE_NEXT(4 * lateral, 0, 1, 4 * lateral, 0.2, SINE_EASING)
			DANCE_NEXT(5 * lateral, 0, -1, 6 * lateral, 0.2, SINE_EASING)
		if("Пасодобль")
			DANCE_START(2 * lateral, 8, 0, 13 * lateral, 0.4, SINE_EASING)
			DANCE_NEXT(0, -2, 0, -4 * lateral, 0.4, SINE_EASING)
			return_time = 0.2
		if("Диско")
			DANCE_START(2 * lateral, 0, 9, 17 * lateral, 0.4, SINE_EASING)
			DANCE_NEXT(4 * lateral, 0, -2, 0, 0.4, SINE_EASING)
			return_time = 0.2
		if("Робот")
			var/axis_x = forward ? 0 : 8 * lateral
			DANCE_START(axis_x, 8 * forward, 0, 0, 0.3, LINEAR_EASING)
			DANCE_NEXT(axis_x, 8 * forward, 0, 0, 0.35, LINEAR_EASING)
		if("Шаффл")
			DANCE_START(5 * stride, 3, 1, -6 * stride, 0.3, SINE_EASING)
			DANCE_NEXT(-3 * stride, -3, 0, 6 * stride, 0.45, SINE_EASING)
			return_time = 0.25
		if("Хип-хоп")
			DANCE_START(4 * lateral, 0, -4, 14 * lateral, 0.35, SINE_EASING)
			DANCE_NEXT(0, 0, index % 2 ? -2 : 4, -6 * lateral, 0.4, SINE_EASING)
			return_time = 0.25
		if("Тектоник")
			DANCE_START(6 * stride, 4, 0, -13 * stride, 0.35, SINE_EASING)
			DANCE_NEXT(4 * stride, -4, 0, 9 * stride, 0.3, SINE_EASING)
		if("Лунная походка")
			DANCE_START(2, 0, 2, 9, 0.2, SINE_EASING)
			DANCE_NEXT(-7, 0, 0, 9, 0.45, LINEAR_EASING)
		if("Твист")
			DANCE_START(2 * stride, 0, 0, 19 * stride, 0.5, SINE_EASING)
			return_time = 0.5
		if("Полька")
			DANCE_START(4 * lateral, 0, 2, 6 * lateral, 0.25, SINE_EASING)
			DANCE_NEXT(5 * lateral, 0, 0, 3 * lateral, 0.15, SINE_EASING)
			DANCE_NEXT(6 * lateral, 0, index % 3 ? 2 : 6, 10 * lateral, 0.25, SINE_EASING)
		if("Рок-н-ролл")
			DANCE_START(8 * stride, 0, index % 2 ? 7 : 1, 23 * stride, 0.5, SINE_EASING)
			return_time = 0.5
		if("Чарльстон")
			DANCE_START(3 * stride, -5 * stride, 1, 12 * stride, 0.3, SINE_EASING)
			DANCE_NEXT(3 * stride, 3 * stride, 0, -8 * stride, 0.45, SINE_EASING)
			return_time = 0.25
		if("Канкан")
			var/kick = index % 4 < 2 ? 1 : -1
			DANCE_START(5 * kick, 0, index % 2 ? 3 : 11, (index % 2 ? -8 : -26) * kick, 0.45, SINE_EASING)
			return_time = 0.55
		if("Гопак")
			DANCE_START(0, 0, -3, 0, 0.25, SINE_EASING)
			DANCE_NEXT(7 * stride, 0, index % 4 ? -3 : 8, -17 * stride, 0.4, SINE_EASING)
		else
			return
	animate(pixel_x = base_x, pixel_y = base_y, pixel_z = base_z, transform = base, time = interval * return_time, easing = SINE_EASING)

#undef DANCE_POSE
#undef DANCE_START
#undef DANCE_NEXT
#undef DANCE_STAGES
#undef DANCE_ANIMATION
#undef DANCE_COUNTDOWN
#undef DANCE_INVITE_TIME
#undef DANCE_INVITE_COOLDOWN
#undef DANCE_MAX_PING
#undef DANCE_CIRCLE
#undef DANCE_EXCHANGE
#undef DANCE_PROMENADE
#undef DANCE_REVERSE
#undef DANCE_CHASE
#undef DANCE_ROCK
#undef DANCE_POINT
#undef DANCE_PHRASE
#undef DANCE_MOVE
