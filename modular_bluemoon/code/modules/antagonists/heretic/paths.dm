GLOBAL_LIST_INIT(heretic_start_knowledge, list(
	/datum/eldritch_knowledge/spell/basic,
	/datum/eldritch_knowledge/spell/summon/heart,
	/datum/eldritch_knowledge/spell/summon/book,
	/datum/eldritch_knowledge/living_heart,
	/datum/eldritch_knowledge/codex_cicatrix,
))
GLOBAL_LIST_INIT(heretic_paths, init_heretic_paths())
GLOBAL_VAR_INIT(heretic_threat_warning_until, 0)
GLOBAL_LIST_INIT(heretic_side_knowledge, list(
	/datum/eldritch_knowledge/spell/silence = 1,
	/datum/eldritch_knowledge/eldritch_coin = 1,
	/datum/eldritch_knowledge/prophet_greaves = 1,
	/datum/eldritch_knowledge/armor = 2,
	/datum/eldritch_knowledge/ashen_eyes = 2,
	/datum/eldritch_knowledge/spell/mansus_whisper = 2,
	/datum/eldritch_knowledge/amber_focus = 2,
	/datum/eldritch_knowledge/essence = 3,
	/datum/eldritch_knowledge/void_cloak = 3,
	/datum/eldritch_knowledge/spell/wave_of_desperation = 3,
	/datum/eldritch_knowledge/newborn_ether = 3,
	/datum/eldritch_knowledge/spell/rust_wave = 4,
	/datum/eldritch_knowledge/spell/mansus_veil = 4,
	/datum/eldritch_knowledge/rune_carver = 4,
	/datum/eldritch_knowledge/backdoor_keys = 4,
	/datum/eldritch_knowledge/curse/corrosion = 5,
	/datum/eldritch_knowledge/curse/paralysis = 5,
	/datum/eldritch_knowledge/spell/lights_out = 5,
	/datum/eldritch_knowledge/spell/blood_siphon = 6,
	/datum/eldritch_knowledge/crucible = 6,
	/datum/eldritch_knowledge/unshielded_mind = 6,
	/datum/eldritch_knowledge/spell/space_phase = 6,
	/datum/eldritch_knowledge/summon/ashy = 7,
	/datum/eldritch_knowledge/summon/rusty = 7,
	/datum/eldritch_knowledge/rust_sower = 7,
	/datum/eldritch_knowledge/spell/cleave = 8,
))

/proc/init_heretic_paths()
	var/list/paths = list()
	// subtypesof() идёт по порядку инклюдов, а порядок вкладок кодекса от него не зависит.
	var/list/path_types = list(
		/datum/heretic_path/ash,
		/datum/heretic_path/rust,
		/datum/heretic_path/flesh,
		/datum/heretic_path/void,
		/datum/heretic_path/blade,
		/datum/heretic_path/moon,
		/datum/heretic_path/cosmic,
		/datum/heretic_path/lock,
		/datum/heretic_path/blood,
		/datum/heretic_path/echo,
		/datum/heretic_path/glass,
		/datum/heretic_path/tide,
		/datum/heretic_path/sand,
		/datum/heretic_path/spirit,
		/datum/heretic_path/wax,
		/datum/heretic_path/dance,
		/datum/heretic_path/lead,
		/datum/heretic_path/dusk,
		/datum/heretic_path/hammer,
		/datum/heretic_path/plague,
	)
	path_types |= subtypesof(/datum/heretic_path)
	for(var/datum/heretic_path/path_type as anything in path_types)
		if(!initial(path_type.id))
			continue
		var/datum/heretic_path/path = new path_type
		paths[path.id] = path
	return paths

/datum/heretic_path
	var/id
	var/name
	var/desc
	var/strengths
	var/weaknesses
	/// Одна строка шапки пути в кодексе.
	var/tagline
	var/craft_summary
	var/capture_summary
	var/escape_summary
	var/list/strength_points
	var/list/weakness_points
	var/list/knowledge = list()

/datum/heretic_path/New()
	. = ..()
	desc ||= tagline
	if(!strengths && length(strength_points))
		strengths = jointext(strength_points, " ")
	if(!weaknesses && length(weakness_points))
		weaknesses = jointext(weakness_points, " ")

/datum/heretic_path/ash
	id = PATH_ASH
	deed_type = /datum/heretic_deed/ash
	name = "Пепел"
	tagline = "Поджигает хваткой и клинком, запекает сбитых в пепельный саван и уходит сквозь стены."
	craft_summary = "Хваткой гасите огонь станции на полу: дело пути, уголёк и тлеющий отпечаток - выход из изнанки."
	capture_summary = "Взрыв метки по горящей сбитой цели запекает её в саван на 10 секунд; из 3 клеток за 1 секунду - в изнанку."
	escape_summary = "Пепельный переход на 1,5 секунды проводит сквозь стены даже из хватки; из изнанки - к своему отпечатку."
	strength_points = list(
		"Хватка, клинок, Угасание и потоки поджигают, а горящие враги кормят вас угольками.",
		"Пепельный саван держит горящую сбитую цель 10 секунд, увести её можно из 3 клеток.",
		"Угасание за уголёк тушит вас, лечит и оставляет огонь на пути погони.",
		"Пепельный переход проводит сквозь стены; со Власти Пепла жар вас не ранит.",
		"Метка Пепла перескакивает по толпе и выматывает всех по очереди.",
		"Возрождение ночного дозорного лечит вас за счёт до 4 горящих врагов в 4 клетках.",
	)
	weakness_points = list(
		"Хватка, клинок и метка бьют только вплотную.",
		"Огнетушитель и вода тушат поджоги и смывают саван, а мокрая цель не загорается и угольков не даёт.",
		"Защита от магии не даёт поджечь цель хваткой и потоками.",
		"Вознёсшегося гасят вода и пена на 7 секунд, а его Пепельный фонарь можно залить или разбить.",
		"До вознесения оглушение и стамкрит глушат заклинания пути; из крепкой хватки уводит только Пепельный переход.",
		"Тряпка, швабра и нулевой жезл стирают тлеющие отпечатки.",
	)
	knowledge = list(
		/datum/eldritch_knowledge/base_ash,
		/datum/eldritch_knowledge/ashen_grasp,
		/datum/eldritch_knowledge/spell/ashen_shift,
		/datum/eldritch_knowledge/ash_mark,
		/datum/eldritch_knowledge/mad_mask,
		/datum/eldritch_knowledge/ash_blade_upgrade,
		/datum/eldritch_knowledge/spell/flame_birth,
		/datum/eldritch_knowledge/flame_immunity,
		/datum/eldritch_knowledge/spell/nightwatchers_rite,
		/datum/eldritch_knowledge/final_eldritch/ash_final,
	)

/datum/heretic_path/rust
	id = PATH_RUST
	deed_type = /datum/heretic_deed/rust
	name = "Ржавчина"
	tagline = "Ржавит станцию, ломает и ставит стены, приковывает врагов к своему полу и лечится на нём."
	craft_summary = "Хваткой ржавьте пол в новых отделах - это дело пути; свежая ржавчина даёт нарост раз в 15 секунд."
	capture_summary = "Ржавые корни держат сбитую цель на ржавчине очага до 10 секунд; в изнанку за 1 секунду из любой клетки очага."
	escape_summary = "Ржавая формация ставит стену за спиной, хватка ломает шлюз и стену; из изнанки выходите к своему очагу."
	strength_points = list(
		"Хватка ломает обычные шлюзы и рушит обычную стену, а Ржавая формация поднимает стену, сквозь которую идёте вы.",
		"Ржавый пол разъедает чужаков, а на нём вы лечитесь и хуже поддаётесь дубинкам; очаг лечит и свиту.",
		"Ржавые корни приковывают сбитую цель к полу очага, а Хватка распада цепью тащит её туда издалека.",
		"Метка и клинок разъедают тело коррозией, метка ржавит вещи в руках и одежду.",
		"Энтропийное облако слепит врагов и стравливает их друг с другом.",
		"Мерзкая хватка ржавит пол 3×3 под врагом: плацдарм для лечения даже вдали от очага.",
	)
	weakness_points = list(
		"Вне своей ржавчины вы заметно слабее и не бросите цепь, поэтому вас выманивают с неё.",
		"Ржавчина видна всем и выдаёт вашу территорию; лом, сварка и нулевой жезл рвут корни и стены.",
		"Укреплённые стены поддаются хватке лишь с шансом 50%.",
		"Ржавое сердце вознёсшегося разбивается оружием, и ржавый пол теряет силу вознесения.",
		"До вознесения оглушение, стамкрит и крепкая хватка глушат заклинания пути; с Подковой формация бьёт из хватки.",
	)
	knowledge = list(
		/datum/eldritch_knowledge/base_rust,
		/datum/eldritch_knowledge/spell/rust_formation,
		/datum/eldritch_knowledge/spell/area_conversion,
		/datum/eldritch_knowledge/spell/rust_roots,
		/datum/eldritch_knowledge/rust_mark,
		/datum/eldritch_knowledge/rust_regen,
		/datum/eldritch_knowledge/spell/entropic_plume,
		/datum/eldritch_knowledge/rust_fist_upgrade,
		/datum/eldritch_knowledge/spell/grasp_of_decay,
		/datum/eldritch_knowledge/final_eldritch/rust_final,
	)

/datum/heretic_path/flesh
	id = PATH_FLESH
	deed_type = /datum/heretic_deed/flesh
	name = "Плоть"
	tagline = "Поднимает свиту из мёртвых и органов, шьёт её раны, а слуги держат сбитую цель жилами."
	craft_summary = "Хватка поглощает органы ради биомассы и на «Разоружении» вынимает орган из трупа; новый вид - дело пути."
	capture_summary = "Касание безумия валит на 3 секунды, слуга рядом держит цель до 10 секунд; из 7 клеток её уводят в изнанку."
	escape_summary = "Сбросить кожу уводит в слугу в 7 клетках даже из хватки; из изнанки - к живому гулю, мертвецу или ползуну."
	strength_points = list(
		"Свита до 4 слуг: гули, мертвецы, пророк, преследователь и ползун; без призрака слуга встаёт пустым.",
		"Касание безумия валит цель, а слуга в 3 клетках вцепляется в неё и держит до 10 секунд.",
		"Живой шов бьёт врага на 5 клеток, натравливает слуг или вытаскивает раненого слугу из боя.",
		"Сшивание и игла лечат свиту и возвращают слугам руки и ноги.",
		"Сбросить кожу за секунду уводит вас в своего слугу за 7 клеток даже из хватки, а он встаёт на ваше место.",
		"Вознёсшийся червь пожирает трупы, лечится и растёт до 16 сегментов.",
	)
	weakness_points = list(
		"Пустой слуга без призрака вдвое слабее и только бьёт цель шва; потерянную свиту приходится собирать заново.",
		"Щит разума, синтетику и истощённый труп не поднять, а вскрытый хваткой труп и сброшенная кожа выдают вас.",
		"Без слуги нет ни ухода, ни увода; увод срывается, если слугу оглушат или скуют или цель оттащат от него.",
		"Хватку слуги рвут острое на «Помощи», нулевой жезл, «растолкать» и сбитый или скованный слуга.",
		"Червь огромен и заметен, сегменты рубятся по одному, и с каждым отпадает хвост.",
		"До вознесения оглушение, стамкрит и крепкая чужая хватка глушат заклинания пути.",
	)
	knowledge = list(
		/datum/eldritch_knowledge/base_flesh,
		/datum/eldritch_knowledge/flesh_grasp,
		/datum/eldritch_knowledge/spell/touch_of_madness,
		/datum/eldritch_knowledge/flesh_mark,
		/datum/eldritch_knowledge/flesh_ghoul,
		/datum/eldritch_knowledge/summon/raw_prophet,
		/datum/eldritch_knowledge/flesh_blade_upgrade,
		/datum/eldritch_knowledge/summon/stalker,
		/datum/eldritch_knowledge/flesh_blade_upgrade_2,
		/datum/eldritch_knowledge/final_eldritch/flesh_final,
	)

/datum/heretic_path/void
	id = PATH_VOID
	deed_type = /datum/heretic_deed/void
	name = "Пустота"
	tagline = "Гасит свет, сковывает холодом, вмораживает врага в лёд и прыгает сквозь пустоту."
	craft_summary = "Клинок из ножа на руне: на холоде даром, в тепле за осколок зимы. Лампы в инее от хватки - ваш холод."
	capture_summary = "Темница на 10 секунд вмораживает сбитого или скованного врага; из шара сердце уводит в изнанку за 1 секунду."
	escape_summary = "Пустотный сдвиг переносит на 3-7 клеток даже из хватки, Аплодисменты меняют местами с кем-то вдали."
	strength_points = list(
		"Хватка, метка, Ищущий клинок, поля и заклинания замедляют врага, каждое попадание обновляет срок.",
		"Хватка, метка и Зимний предел ненадолго лишают врага голоса.",
		"Сдвиг, Аплодисменты и Ищущий клинок дают выбрать дистанцию боя.",
		"Ледяная темница держит цель 10 секунд немой и неуязвимой, а сердце уводит её из шара в изнанку.",
		"В холоде и у своих ламп в инее вы лечитесь; вы не дышите и не мёрзнете.",
		"Буря вознёсшегося разворачивает часть пуль назад.",
	)
	weakness_points = list(
		"Скованность спадает через 4 секунды без новых попаданий или поля.",
		"Защита от магии спасает от холода, молчания и сдвига Ищущего клинка.",
		"В тепле без своих ламп в инее осколки копятся лишь до 2, а лечат только ваши поля.",
		"Огонь, сварка и зажигалка растапливают Ледяную темницу, нулевой жезл раскалывает её сразу.",
		"Тепло глушит вознёсшегося: горящим или разогретым он не отклоняет пули и не сковывает врагов.",
		"До вознесения оглушение и стамкрит глушат заклинания пути; из крепкой хватки уводит только Пустотный сдвиг.",
	)
	knowledge = list(
		/datum/eldritch_knowledge/base_void,
		/datum/eldritch_knowledge/void_grasp,
		/datum/eldritch_knowledge/spell/void_phase,
		/datum/eldritch_knowledge/spell/void_prison,
		/datum/eldritch_knowledge/void_mark,
		/datum/eldritch_knowledge/void_blade_upgrade,
		/datum/eldritch_knowledge/spell/voidpull,
		/datum/eldritch_knowledge/spell/boogiewoogie,
		/datum/eldritch_knowledge/spell/domain_expansion,
		/datum/eldritch_knowledge/final_eldritch/void_final,
	)

/datum/heretic_path/blade
	id = PATH_BLADE
	deed_type = /datum/heretic_deed/blade
	name = "Клинок"
	tagline = "Вызывает на дуэль, бьёт в спину, держит клинок у горла заложника, отбивает пули вбок."
	craft_summary = "Вызов человеку рядом: принявший бьётся с вами в изнанке, проигравшего 12 секунд держит клятва."
	capture_summary = "Клинок у горла держит сбитого Хваткой или Выпадом соседа до 12 секунд, а цель охоты уводит разрезом в изнанку."
	escape_summary = "Выжидание гасит выстрелы и отбивает пули вбок; из изнанки выводит разрез в 5-9 клетках от входа."
	strength_points = list(
		"Парирование гасит удары и даёт ответ на 18 ушибов; с «Ошибкой противника» клинок раз в 20 с отбивает сам.",
		"Хватка со спины парализует на 1,5 секунды, метка с третьей ступени выматывает и даёт Темп.",
		"Ответ и взрыв метки выбивают оружие, щит или дубинку из руки, Выпад сближает на 5 клеток и сбивает с ног.",
		"Клинок у горла держит заложника 12 секунд, а цель охоты вы за 1,5 секунды уводите разрезом в изнанку.",
		"Выжидание гасит выстрелы с любой стороны, пули и лазеры спереди уходят вбок.",
		"Проигравшего дуэль сердце сразу берёт целью охоты, а отказ рядом идёт в дело и валит с ног.",
	)
	weakness_points = list(
		"Для Выжидания нужна пустая вторая рука, а блоков всего 3-4 на 2-3 секунды.",
		"Каждый выстрел тратит блок Выжидания, так что очередь или картечь быстро его пробивают.",
		"Заложника отпускают удар по вам на 15+, оглушение, шаг дальше клетки и жезл; растолкать можно за 2 секунды.",
		"Вызванный видит ваше имя, а Хватка или чужая магия в дуэли - поражение: Темп в ноль и порез на шее на 5 минут.",
		"Орбиту вознесённого сдирает один выстрел картечи.",
		"Последний выпад полсекунды тянет по полу видимую линию: шаг в сторону - и Темп сгорает впустую.",
	)
	knowledge = list(
		/datum/eldritch_knowledge/base_blade,
		/datum/eldritch_knowledge/spell/blade_lunge,
		/datum/eldritch_knowledge/blade_mark,
		/datum/eldritch_knowledge/spell/blade_throat,
		/datum/eldritch_knowledge/blade_disarm,
		/datum/eldritch_knowledge/blade_guard,
		/datum/eldritch_knowledge/spell/blade_dance,
		/datum/eldritch_knowledge/spell/blade_last_thrust,
		/datum/eldritch_knowledge/blade_riposte,
		/datum/eldritch_knowledge/final_eldritch/blade_final,
	)

/datum/heretic_path/moon
	id = PATH_MOON
	deed_type = /datum/heretic_deed/moon
	name = "Луна"
	tagline = "Ставит двойника-алиби, уводит жертву во сне к своей копии и уходит в своё отражение."
	craft_summary = "Хватка в «Помощи» ставит двойника-алиби на 10 минут; отдел поста, где его увидит экипаж, засчитывается в дело."
	capture_summary = "Сомнамбула: цель 10 секунд спит на ходу, а когда дойдёт до вашей копии, вы уводите её в изнанку откуда угодно."
	escape_summary = "Возвращение в отражение за 2 секунды меняет вас с двойником на посту; из изнанки выходите к нему или к копии."
	strength_points = list(
		"Отражения изматывают, гонятся за целью клинка и ловят за вас выстрелы.",
		"Двойник на посту - алиби: выглядит как вы, бродит на месте и повторяет вашу речь.",
		"Помутнение вешают Хватка, удары копий и огонёк; Сомнамбула ведёт помутнённую к копии, к вам или к двойнику.",
		"Спящую у копии или двойника цель охоты вы уводите в изнанку с любого места уровня.",
		"Возвращение в отражение уводит из чужой хватки к двойнику в другом конце уровня.",
		"Обмен и Затмение путают, кто настоящий; Лунное безумие бросает помутнённого с кулаками на своих.",
	)
	weakness_points = list(
		"Копии хрупкие: 30 урона, пара ударов или выстрелов их разбивает.",
		"Двойник не моргает и запаздывает в стекле; нулевой жезл или вспышка рядом его рассеивают.",
		"Сомнамбула и безумие берут только помутнённых; спящую выдаёт шкатулка, безумного - хохот.",
		"Спящего или безумного будит вспышка в 3 клетках или нулевой жезл; спящую можно растолкать за 2 секунды.",
		"Без двойника на посту уходить некуда; наручники и зоны без телепортации держат вас.",
		"Силу вознёсшегося держит Лунное зеркало в общем отсеке, а чужая вспышка в 3 клетках разбивает его копии.",
	)
	knowledge = list(
		/datum/eldritch_knowledge/base_moon,
		/datum/eldritch_knowledge/moon_grasp,
		/datum/eldritch_knowledge/spell/moon_sleepwalk,
		/datum/eldritch_knowledge/moon_mark,
		/datum/eldritch_knowledge/moon_shroud,
		/datum/eldritch_knowledge/spell/moon_exchange,
		/datum/eldritch_knowledge/spell/moon_madness,
		/datum/eldritch_knowledge/moon_refraction,
		/datum/eldritch_knowledge/spell/moon_eclipse,
		/datum/eldritch_knowledge/final_eldritch/moon_final,
	)

/datum/heretic_path/cosmic
	id = PATH_COSMIC
	deed_type = /datum/heretic_deed/cosmic
	name = "Космос"
	tagline = "Тянет жертву звёздной привязью, жжёт нитями, держит на орбите, уходит к путеводной звезде."
	craft_summary = "Хваткой в «Помощи» по полу зажгите путеводную звезду: до 4, по одной на отдел; любопытных она уносит."
	capture_summary = "Орбита 10 секунд держит у вашей звезды сбитую или скованную звёздами цель, а сердце уводит её в изнанку."
	escape_summary = "Звёздная дорога за 2 секунды уводит к путеводной звезде на уровне, даже из чужой хватки."
	strength_points = list(
		"Пара звёзд с нитью ставится одним нажатием; нить сама жжёт, валит и замедляет всех на ней.",
		"Притяжение вешает привязь: через 4 секунды жертву швыряет к вашим ногам.",
		"Треугольник из трёх звёзд даёт поле: враги в нём вязнут и годятся для Орбиты.",
		"Орбита держит цель 10 секунд, а у путеводной звезды сердце уводит готовую цель и без Орбиты.",
		"К путеводным звёздам можно уйти с любого места уровня, даже из чужой хватки; любопытных они уносят.",
		"Схлопывание бьёт по площади и стягивает всех поражённых к звёздам.",
	)
	weakness_points = list(
		"Звёзды видны и разбиваются, нулевой жезл гасит их касанием.",
		"Без своих звёзд рядом пульс, схлопывание и Орбита не работают.",
		"Орбита рвётся, если разбить звезду, коснуться жезлом звезды или пленника или растолкать пленника за 2 секунды.",
		"Привязь рвут стена, дверь или окно на линии, отход дальше 5 клеток, нулевой жезл и оглушение еретика.",
		"Дорогу к путеводной звезде срывает любой сдвиг: 2 секунды нужно стоять на месте.",
		"Путеводную звезду экипаж замечает по холодной точке света без тени.",
	)
	knowledge = list(
		/datum/eldritch_knowledge/base_cosmic,
		/datum/eldritch_knowledge/cosmic_grasp,
		/datum/eldritch_knowledge/spell/cosmic_step,
		/datum/eldritch_knowledge/spell/cosmic_orbit,
		/datum/eldritch_knowledge/cosmic_expansion,
		/datum/eldritch_knowledge/cosmic_mark,
		/datum/eldritch_knowledge/spell/cosmic_pulse,
		/datum/eldritch_knowledge/cosmic_resonance,
		/datum/eldritch_knowledge/spell/cosmic_collapse,
		/datum/eldritch_knowledge/final_eldritch/cosmic_final,
	)

/datum/antagonist/heretic/proc/research_error(knowledge_type)
	if(role_removed || !ispath(knowledge_type, /datum/eldritch_knowledge))
		return "Это знание недоступно."
	if(researched_knowledge[knowledge_type])
		return "Знание уже изучено."
	var/datum/heretic_path/path = GLOB.heretic_paths[selected_path]
	if(!path)
		var/is_start = FALSE
		for(var/path_id in GLOB.heretic_paths)
			var/datum/heretic_path/candidate = GLOB.heretic_paths[path_id]
			if(candidate.knowledge[1] == knowledge_type)
				is_start = TRUE
				break
		if(!is_start)
			return "Сначала выберите путь."
	else if(knowledge_type in GLOB.heretic_side_knowledge)
		if(path_stage < GLOB.heretic_side_knowledge[knowledge_type])
			return "Сначала изучите ступень [GLOB.heretic_side_knowledge[knowledge_type]] своего пути."
	else if(path_stage >= length(path.knowledge) || path.knowledge[path_stage + 1] != knowledge_type)
		return "Сначала изучите предыдущую ступень выбранного пути."
	var/datum/eldritch_knowledge/knowledge = knowledge_type
	if(total_sacrifices < initial(knowledge.sacs_needed))
		return "Не хватает назначенных душ: нужно [initial(knowledge.sacs_needed)]."
	var/available_points = knowledge_points
	if(knowledge_type in GLOB.heretic_side_knowledge)
		available_points += side_knowledge_points
	if(available_points < initial(knowledge.cost))
		return "Не хватает очков знаний: нужно [initial(knowledge.cost)]."
	return null

/datum/antagonist/heretic
	var/ascension_notice_sent = FALSE
	var/ascension_ready_at = 0

/proc/heretic_ascension_happened()
	for(var/datum/antagonist/heretic/heretic in GLOB.antagonists)
		if(heretic.ascended && !heretic.simulated)
			return TRUE
	return FALSE

/// Что экипажу делать с подтверждённой угрозой: кто перед ними, как спасать похищенных и как держать задержанного.
/proc/heretic_threat_announcement_text()
	var/ascension = heretic_ascension_happened() ? "Один из них уже разорвал завесу, остальные могут последовать за ним." : "Вознесения пока не было: еретики остаются смертными людьми, их можно задержать обычными средствами."
	return "Угроза подтверждена: последователи запретных путей (еретики) уже приносят членов экипажа в жертву. [ascension] Если начнётся заключительный обряд, станция получит отдельное оповещение, но не раньше чем через [DisplayTimeText(HERETIC_THREAT_WARNING_TIME)]. Сообщайте службе безопасности о кругах из чёрной смолы, разрывах в воздухе и пропавших людях. Нулевой жезл или Библия стирают круги и закрывают разрывы, а разрыв можно и разорвать руками за [DisplayTimeText(HERETIC_POCKET_TEAR_TIME)]: за ним держат похищенного. Задержанного держите в смирительной рубашке или наручниках: так он не колдует и не уходит через разбитый клинок; наручники еретик может раз сорвать волной, рубашку - нет. Имплант защиты разума глушит большинство еретиков, но не вознёсшихся и не тех, кто изучил защиту от него, поэтому одного импланта мало: держите задержанного скованным."

/datum/antagonist/heretic/proc/announce_threat()
	if(ascension_notice_sent)
		return FALSE
	ascension_notice_sent = TRUE
	if(world.time < GLOB.heretic_threat_warning_until)
		ascension_ready_at = GLOB.heretic_threat_warning_until
		return FALSE
	GLOB.heretic_threat_warning_until = world.time + HERETIC_THREAT_WARNING_TIME
	ascension_ready_at = GLOB.heretic_threat_warning_until
	priority_announce(heretic_threat_announcement_text(), "Предупреждение об оккультной активности", 'sound/misc/notice1.ogg')
	return TRUE

/datum/antagonist/heretic/proc/research_knowledge(knowledge_type, mob/living/user)
	if(!user || user.mind != owner || IS_HERETIC(user) != src || heretic_incapacitated(user))
		return FALSE
	var/error_message = research_error(knowledge_type)
	if(error_message)
		to_chat(user, span_warning(error_message))
		return FALSE
	var/datum/eldritch_knowledge/knowledge = knowledge_type
	var/side_payment = 0
	if(knowledge_type in GLOB.heretic_side_knowledge)
		side_payment = min(side_knowledge_points, initial(knowledge.cost))
	side_knowledge_points -= side_payment
	knowledge_points -= initial(knowledge.cost) - side_payment
	var/announce_start = !selected_path
	if(!selected_path)
		for(var/path_id in GLOB.heretic_paths)
			var/datum/heretic_path/path = GLOB.heretic_paths[path_id]
			if(path.knowledge[1] == knowledge_type)
				selected_path = path.id
				break
		path_selected_at = world.time
		create_deed()
	if(!(knowledge_type in GLOB.heretic_side_knowledge))
		path_stage++
		sync_path_stage()
		path_spent_knowledge += initial(knowledge.cost)
		var/datum/heretic_path/current_path = GLOB.heretic_paths[selected_path]
		if(path_stage == length(current_path.knowledge) - 1)
			announce_threat()
	gain_knowledge(knowledge_type)
	if(announce_start)
		announce_path_start(user)
	attune_books(user)
	attune_robes(user)
	attune_amulets(user)
	refresh_book_ui()
	log_game("[key_name(user)] изучает [initial(knowledge.name)] на пути [selected_path].")
	return TRUE

/datum/antagonist/heretic/proc/get_researchable_knowledge()
	var/list/researchable = list()
	if(!selected_path)
		for(var/path_id in GLOB.heretic_paths)
			var/datum/heretic_path/path = GLOB.heretic_paths[path_id]
			researchable += path.knowledge[1]
		return researchable
	var/datum/heretic_path/path = GLOB.heretic_paths[selected_path]
	if(path_stage < length(path.knowledge))
		researchable += path.knowledge[path_stage + 1]
	for(var/knowledge_type in GLOB.heretic_side_knowledge)
		if(!researched_knowledge[knowledge_type] && path_stage >= GLOB.heretic_side_knowledge[knowledge_type])
			researchable += knowledge_type
	return researchable

/datum/antagonist/heretic/proc/announce_path_start(mob/living/user)
	var/datum/heretic_path/path = GLOB.heretic_paths[selected_path]
	if(!user || !path)
		return
	var/datum/eldritch_knowledge/base_knowledge = get_knowledge(path.knowledge[1])
	var/datum/heretic_innate/innate = path.innate_type
	to_chat(user, span_notice("Врождённая черта «[initial(innate.name)]»: [initial(innate.desc)]"))
	if(base_knowledge?.combat_resource_desc)
		to_chat(user, span_notice("[base_knowledge.combat_resource_name]: [base_knowledge.combat_resource_desc]"))
	if(deed)
		to_chat(user, span_notice("Дело пути «[deed.name]»: [deed.desc] Каждая ступень даёт очко знаний."))
