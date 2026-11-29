#define HERETIC_PLAGUE_INK "#7a8c2e"
#define HERETIC_PLAGUE_PUS "#c9b458"
#define HERETIC_PLAGUE_CLIMAX_INK "#3d4a1a"
#define HERETIC_MANSUS_PLAGUE_CYCLE (4 SECONDS)
#define HERETIC_MANSUS_PLAGUE_TELEGRAPH (1.2 SECONDS)
#define HERETIC_MANSUS_PLAGUE_SPREAD 2
#define HERETIC_MANSUS_PLAGUE_PATCHES 5

GLOBAL_LIST_INIT(heretic_plague_sounds, list(
	"hit" = list('modular_bluemoon/sound/heretic/plague_hit_1.ogg', 'modular_bluemoon/sound/heretic/plague_hit_2.ogg', 'modular_bluemoon/sound/heretic/plague_hit_3.ogg'),
	"grasp" = list('modular_bluemoon/sound/heretic/plague_grasp.ogg'),
	"learn" = list('modular_bluemoon/sound/heretic/plague_learn.ogg'),
	"cough" = list('modular_bluemoon/sound/heretic/plague_cough_1.ogg', 'modular_bluemoon/sound/heretic/plague_cough_2.ogg', 'modular_bluemoon/sound/heretic/plague_cough_3.ogg'),
	"vomit" = list('modular_bluemoon/sound/heretic/plague_vomit.ogg'),
	"burst" = list('modular_bluemoon/sound/heretic/plague_burst.ogg'),
	"breath" = list('modular_bluemoon/sound/heretic/plague_breath.ogg'),
	"pipes_enter" = list('modular_bluemoon/sound/heretic/plague_pipes_enter.ogg'),
	"pipes_exit" = list('modular_bluemoon/sound/heretic/plague_pipes_exit.ogg'),
	"fever" = list('modular_bluemoon/sound/heretic/plague_fever.ogg'),
	"fever_end" = list('modular_bluemoon/sound/heretic/plague_fever_end.ogg'),
	"mark" = list('modular_bluemoon/sound/heretic/plague_mark.ogg'),
	"vivisect" = list('modular_bluemoon/sound/heretic/plague_vivisect.ogg'),
	"mutation" = list('modular_bluemoon/sound/heretic/plague_mutation.ogg'),
	"miasma_swell" = list('modular_bluemoon/sound/heretic/plague_miasma_swell.ogg'),
	"miasma_burst" = list('modular_bluemoon/sound/heretic/plague_miasma_burst.ogg'),
	"sterilize" = list('modular_bluemoon/sound/heretic/plague_sterilize.ogg'),
	"infect" = list('modular_bluemoon/sound/heretic/plague_infect.ogg'),
	"growth_land" = list('modular_bluemoon/sound/heretic/plague_growth_land.ogg'),
	"growth_pulse" = list('modular_bluemoon/sound/heretic/plague_growth_pulse.ogg'),
	"growth_burn" = list('modular_bluemoon/sound/heretic/plague_growth_burn.ogg'),
	"growth_die" = list('modular_bluemoon/sound/heretic/plague_growth_die.ogg'),
	"harvest" = list('modular_bluemoon/sound/heretic/plague_harvest.ogg'),
	"cart_bell" = list('modular_bluemoon/sound/heretic/plague_cart_bell.ogg'),
))

/// Играет звук события Мора из его набора и возвращает выбранный файл.
/proc/heretic_plague_sound(atom/source, kind, volume, vary = FALSE, extrarange = 0)
	var/list/options = GLOB.heretic_plague_sounds[kind]
	if(!length(options))
		return null
	. = pick(options)
	if(volume > 0 && source)
		playsound(source, ., volume, vary, extrarange)

/datum/sound_effect/heretic_plague_hit
	key = HERETIC_PLAGUE_HIT_SFX
	file_paths = list(
		'modular_bluemoon/sound/heretic/plague_hit_1.ogg',
		'modular_bluemoon/sound/heretic/plague_hit_2.ogg',
		'modular_bluemoon/sound/heretic/plague_hit_3.ogg',
	)

/datum/sound_effect/heretic_plague_grasp
	key = HERETIC_PLAGUE_GRASP_SFX
	file_paths = list(
		'modular_bluemoon/sound/heretic/plague_grasp.ogg',
	)

/datum/sound_effect/heretic_plague_cough
	key = HERETIC_PLAGUE_COUGH_SFX
	file_paths = list(
		'modular_bluemoon/sound/heretic/plague_cough_1.ogg',
		'modular_bluemoon/sound/heretic/plague_cough_2.ogg',
		'modular_bluemoon/sound/heretic/plague_cough_3.ogg',
	)

/datum/heretic_path/plague
	id = PATH_PLAGUE
	deed_type = /datum/heretic_deed/plague
	innate_type = /datum/heretic_innate/plague
	name = "Мор"
	tagline = "Чумной лекарь изнанки: свой штамм, кашель больных кормит Миазмы, медбей - главный враг."
	craft_summary = "Заражайте людей с разумом по станции: первый носитель в незачтённом отделе продвигает дело."
	capture_summary = "Лихорадочный бред за 2 Миазмы валит носителя на 10 секунд, вместо слов он бормочет; сердце уводит."
	escape_summary = "Сквозь трубы: рой уходит в вентиляцию и вылетает из другой в 9 клетках, без решётки - рывок до 3; рвёт хватку."
	strength_points = list(
		"Хватка заражает сквозь любую одежду, а заражённая еда, таблетка или шприц разносят мор без вас.",
		"Носители сами кашляют, рвут и лопают бубоны: заражают соседей и кормят вас Миазмами.",
		"Чумной выдох конусом бьёт по выносливости и заражает тех, кто без маски.",
		"Лихорадочный бред валит носителя на 10 секунд, Сквозь трубы уводит из любой хватки.",
		"Мутация меняет лекарство штамма, а иммунитет вылеченных и вакцины медбея пропадают.",
		"Поветрие и Вскрытие добивают ослабших, Касание вскрывает бубоны, а трупы носителей сами разносят мор.",
	)
	weakness_points = list(
		"Спейсацилин сдерживает мор, лекарство видно в анализаторе, а о вспышке медбею сообщает биомонитор.",
		"Маски, противогазы и баллоны глушат кашель, биокостюм и перчатки - касание и кровь.",
		"Мор сам не убивает, бред срывает укол лекарства; вылеченный получает иммунитет, а его кровь - вакцину.",
		"Огонь и космоочиститель жгут Миазмы, чистят вещи и гасят Поветрие; мех в облаке вязнет - объезжайте.",
		"Заваренная решётка оставляет рою лишь рывок до 3 клеток; синтетики, КПБ и плазмены не болеют.",
		"Трупы носителей заражают соседей без маски; держат и гасят их мешок, морг, огонь, святая вода, мыло и жезл.",
	)
	knowledge = list(
		/datum/eldritch_knowledge/base_plague,
		/datum/eldritch_knowledge/plague_grasp,
		/datum/eldritch_knowledge/spell/plague_pipes,
		/datum/eldritch_knowledge/spell/plague_fever,
		/datum/eldritch_knowledge/plague_mark,
		/datum/eldritch_knowledge/plague_relic,
		/datum/eldritch_knowledge/spell/plague_mutation,
		/datum/eldritch_knowledge/plague_flesh,
		/datum/eldritch_knowledge/spell/plague_miasma,
		/datum/eldritch_knowledge/final_eldritch/plague_final,
	)
	rune_inscription_icon = 'modular_bluemoon/icons/obj/ritual_inscriptions_extended.dmi'
	rune_cast_icon = 'modular_bluemoon/icons/obj/ritual_casts_extended.dmi'
	book_type = /obj/item/forbidden_book/plague
	book_name = "Liber Pestis"
	book_title = "Чёрный лазарет"
	book_subtitle = "Всякое дыхание - чьё-то последнее"
	book_desc = "Разбухшая книга в потрескавшейся коже с нарывами. На крышке тиснёная клювастая маска, застёжка - костяная игла, а от страниц тянет гнилью и камфорой."
	book_cover = "plague"
	book_ink = HERETIC_PLAGUE_INK
	book_rune = "sigil_plague"
	rune_inscription = "plague_bubo"
	book_open_sound = 'modular_bluemoon/sound/heretic/book_plague_open.ogg'
	book_page_sound = 'modular_bluemoon/sound/heretic/book_plague_page.ogg'
	learn_sound = 'modular_bluemoon/sound/heretic/plague_learn.ogg'
	vfx_particles = /particles/heretic_ascension/plague
	vfx_accent = HERETIC_PLAGUE_PUS
	climax_ink = HERETIC_PLAGUE_CLIMAX_INK
	ascension_title = "Тот, Кто Приносит Мор"
	ascension_message = "Над станцией гудит рой, а вдали звонит колокол чумной телеги. Лекарь изнанки больше не лечит: каждое дыхание на борту теперь принадлежит ему."
	ascension_omen = "В горле першит, в воздухе висит сладковатый запах гнили, а где-то рядом жужжит муха, хотя мух здесь быть не должно."
	ascension_sound = 'modular_bluemoon/sound/heretic/ascend_plague.ogg'
	ascension_climax_sound = 'modular_bluemoon/sound/heretic/ascend_plague_climax.ogg'
	ascension_aura_icon = 'modular_bluemoon/icons/obj/heretic_ascension_plague.dmi'
	ascension_aura_state = "plague_aura"
	sky_icon = 'modular_bluemoon/icons/effects/heretic_sky/plague.dmi'
	sky_tint = "#1f2410"
	sky_dim = 140
	sky_particles = /particles/heretic_sky/plague
	sky_texture_states = list("plague_fog_far", "plague_fog_near")
	sky_texture_drift = 180 SECONDS
	sky_texture_angle = 0
	sky_loop = 'modular_bluemoon/sound/heretic/sky/plague_loop.ogg'
	sky_event_sound = 'modular_bluemoon/sound/heretic/sky/plague_event.ogg'
	robe_state = "plague_armor"
	robe_worn_icon = 'modular_bluemoon/icons/obj/heretic_robes_plague_worn.dmi'
	hood_worn_icon = 'modular_bluemoon/icons/obj/heretic_hoods_plague_worn.dmi'
	difficulty = 2
	playstyle = list("territory", "stealth")
	first_steps = list(
		"Хватайте людей: Хватка заражает мором, а в «Помощи» по еде или шприцу заражает вещь.",
		"Заражайте людей в разных отделах: первый носитель с разумом в отделе продвигает дело.",
		"Носителя со стадии 2 валите Лихорадочным бредом: 10 секунд он ваш, сердце уводит его.",
	)
	evolution_examine = list(
		list(HERETIC_EVOLUTION_HANDS = "На ладонях мокнут мелкие язвы, а бинты на пальцах в жёлтых пятнах."),
		list(HERETIC_EVOLUTION_HANDS = "Кисти в гнойных язвах и грязных бинтах, под ногтями чернеет запёкшееся.", HERETIC_EVOLUTION_FACE = "На шее вздулись чёрные бубоны, а у лица вьются мухи."),
		list(HERETIC_EVOLUTION_ANY = "Плоть местами сгнила до кости, сквозь язвы белеют рёбра и пальцы, а рой мух не отстаёт ни на шаг: мор живёт в этом теле."),
	)
	combat_practice = "Коснитесь напарника Хваткой Мансуса: он заражается Чёрным мором, а вы получаете Миазму. Нажмите «Чумной выдох»: конус в 3 клетки перед вами отнимает 15 выносливости, заставляет кашлять и заражает тех, кто без маски и баллона. Стойте рядом с носителем: его кашель, рвота и лопнувший бубон тоже дают Миазмы. Носителя со стадии 2 валите «Лихорадочным бредом»: 10 секунд он лежит и бредит, а укол спейсацилина от напарника срывает бред. Пусть напарник брызнет на вас космоочистителем: Миазмы сгорают, и 5 секунд новые не копятся. Хватка в намерении «Помощь» по еде, таблетке или шприцу оставляет на вещи заразу. Пошагово главные приёмы ведёт кнопка «Урок Мора» среди упражнений полигона."

/obj/item/forbidden_book/plague
	book_path = PATH_PLAGUE

/particles/heretic_ascension/plague
	icon = 'modular_bluemoon/icons/obj/heretic_plague_fx.dmi'
	icon_state = list("plague_p_fly" = 3, "plague_p_spore" = 2, "plague_p_drip" = 1)
	velocity = generator("circle", 1, 3)
	gravity = list(0, -0.1)
	friction = 0.08
	spin = generator("num", -20, 20)
	lifespan = 1.6 SECONDS

/particles/heretic_sky/plague
	icon = 'modular_bluemoon/icons/obj/heretic_plague_fx.dmi'
	icon_state = list("plague_p_spore" = 3, "plague_p_fly" = 1)
	velocity = generator("circle", 0.05, 0.15)
	gravity = list(0, -0.01)

/datum/eldritch_knowledge/base_plague
	name = "Первый кашель"
	summary = "Хватка заражает Чёрным мором; приступы носителей кормят Миазмы; нож и шприц дают Ланцет мора."
	details = list(
		"Нож и шприц дают Ланцет: по носителю он бьёт на 6 сильнее, по здоровому заражает с шансом 35%.",
		"Хватка и Вскрытие заражают сквозь одежду, на пределе вытесняя носителя с низшей стадией; стадия 1 незаметна.",
		"Носителей не больше 8, +2 за каждую жертву, до 14, но не больше 40% живых игроков станции и не меньше 3.",
		"Хватка в «Помощи» заражает еду, напиток, таблетку или шприц на 5 минут, до 4 вещей; опасно и взять их рукой.",
		"«Чумной выдох» за 1 Миазму: конус в 3 клетки, 15 выносливости, кашель и зараза; маска пропускает её в 10%.",
		"Стадии растут сами, пока в теле игрок: кашель, жар, бубоны, бред; ниже 10 здоровья мор сам не опускает.",
		"Спейсацилин держит стадии, но мор съедает его по 0,15 ед. за 2 секунды; с реагентом штамма лечит и даёт иммунитет.",
	)
	role = HERETIC_ROLE_CRAFT
	gain_text = "Я вдохнул то, что выдыхают умирающие, и оно стало моим. Теперь я выдыхаю его в ответ."
	route = PATH_PLAGUE
	required_atoms = list(/obj/item/kitchen/knife, /obj/item/reagent_containers/syringe)
	result_atoms = list(/obj/item/melee/sickly_blade/plague)
	combat_resource = HERETIC_PLAGUE_START
	combat_resource_max = HERETIC_PLAGUE_CAPACITY
	combat_resource_name = "Миазмы"
	resource_rules = list(
		"Начальный запас 2 из 6; смерть обнуляет Миазмы.",
		"Хватка по живому врагу и взрыв метки - по единице; Ланцет по носителю - единица, не чаще раза в 3 секунды.",
		"Приступ носителя-игрока в 9 клетках от вас - кашель, рвота, бубон - единица, не чаще раза в 6 секунд.",
		"Новый носитель с разумом - единица, где бы он ни заразился, не чаще раза в 10 секунд; шаг дела - тоже.",
		"Космоочиститель или стерилизин на теле и огонь сжигают 2 Миазмы и 5 секунд не дают копить.",
		"Цены: Выдох 1, Сквозь трубы 1 или даром раз в 45 секунд, Бред 2, Мутация 3, Поветрие 4; рывок роя 2.",
		"После вознесения Миазмы копятся до 10 и сами прибывают раз в 5 секунд.",
	)
	combat_resource_action = /obj/effect/proc_holder/spell/self/heretic_plague/breath
	grasp_visual = /obj/effect/temp_visual/heretic_plague/grasp
	grasp_sound = HERETIC_PLAGUE_GRASP_SFX
	grasp_catchphrase = "PES'TIS NIG'RA"

/datum/eldritch_knowledge/plague_grasp
	name = "Касание лекаря"
	summary = "Хватка поднимает носителю стадию и вызывает кашель, со стадии 3 вскрывает бубон; здоровый - сразу стадия 2."
	details = list(
		"Новый носитель сразу на стадии 2: кашляет, виден анализатору и не ждёт инкубации.",
		"Носителю стадии 1-2 Хватка поднимает стадию на 1 и вызывает кашель: он заражает соседей без маски.",
		"Со стадии 3 Хватка вскрывает бубон: стадия не растёт, носитель получает 10 ушибов.",
		"Брызги бубона касанием заражают соседей на стадии 1, больным поднимают стадию на 1, до 4; биокостюм бережёт.",
	)
	role = HERETIC_ROLE_GRASP
	gain_text = "Лекарь касается больного, чтобы облегчить его муки. Мои пальцы делают обратное."
	cost = 1
	route = PATH_PLAGUE

/datum/eldritch_knowledge/spell/plague_pipes
	name = "Сквозь трубы"
	summary = "Рой мух уходит в вентиляцию рядом и вылетает из другой в 9 клетках; без решётки рвётся до 3 клеток."
	details = list(
		"Нужна незаваренная вентиляция или скруббер в клетке от вас; цель - другая решётка того же этажа.",
		"Стены не мешают: мухи летят по трубам. Решётку выхода нельзя загораживать.",
		"1 Миазма или даром раз в 45 секунд, перезарядка 12 секунд; работает в хватке, но не в наручниках.",
		"Секунду вы рассыпаетесь роем мух, через 1,5 секунды вылетаете из другой решётки облачком миазмов.",
		"Соседи у выхода без маски заражаются с шансом 50%; заваренная решётка не пускает и не принимает.",
		"Без открытой решётки рядом рой за 2 Миазмы рвётся до 3 клеток по прямой: сквозь людей, не сквозь стены и двери.",
		"У обеих решёток потом 30-60 секунд вьются мухи и тянет гнилью: след виден при осмотре.",
	)
	role = HERETIC_ROLE_ESCAPE
	gain_text = "Мухи знают дорогу в любое тело. По трубам станции им ещё проще."
	cost = 1
	route = PATH_PLAGUE
	spell_to_add = /obj/effect/proc_holder/spell/pointed/heretic_plague/pipes

/datum/eldritch_knowledge/spell/plague_fever
	name = "Лихорадочный бред"
	summary = "За 2 Миазмы носитель стадии 2+ в 7 клетках падает в бреду на 10 секунд: бормочет, кашляет; сердце уводит."
	details = list(
		"0,8 секунды над целью кружат мухи, затем приступ: 10 секунд она лежит, не двигается и вместо слов бормочет бред.",
		"Каждые 2 секунды бредящий кашляет и заражает соседей без маски. Перезарядка 30 секунд.",
		"Срывают встряска за 2 секунды, нулевой жезл, спейсацилин или лекарство штамма в крови и отход дальше 9 клеток.",
		"Ваша смерть тоже срывает бред.",
		"Живое сердце уводит бредящего в изнанку; цель охоты в бреду продвигает боевое дело.",
	)
	role = HERETIC_ROLE_CAPTURE
	gain_text = "Жар ломает волю лучше любых цепей. Больной сам ляжет туда, куда я укажу."
	cost = 2
	route = PATH_PLAGUE
	spell_to_add = /obj/effect/proc_holder/spell/pointed/heretic_plague/fever

/datum/eldritch_knowledge/plague_mark
	name = "Метка мора"
	summary = "Хватка вешает метку на 15 секунд: приступы носителей рядом бьют меченого; Ланцет взрывает её Вскрытием."
	details = list(
		"Меченый - магнит миазм: приступ другого носителя в 4 клетках - 6 токсинов и 10 выносливости, раз в 2 секунды.",
		"Удар Ланцетом взрывает метку: Вскрытие - 18 урона и падение на 2 секунды, вокруг брызжет заразная кровь.",
		"Не-носитель от Вскрытия сразу заражается на стадии 2. На цели охоты метка держится 25 секунд.",
		"Кнопка «Штамм» - разовый выбор на раунд: лёгочный, бубонный или септический.",
		"Лёгочный: кашель дальше на клетку, Выдох шире и чаще, Миазмы с приступов раз в 4 секунды.",
		"Бубонный: Ланцет по носителю +10, Вскрытие 28, бубоны лопаются вдвое чаще, касание заразнее.",
		"Септический: стадии растут в 1,6 раза быстрее, Бред 12 секунд на любом носителе, анализатор слеп до стадии 3.",
	)
	role = HERETIC_ROLE_MARK
	gain_text = "Болезнь ищет, куда течь. Я показываю ей русло."
	cost = 2
	route = PATH_PLAGUE

/datum/eldritch_knowledge/plague_relic
	name = "Клюв чумного доктора"
	summary = "Противогаз и кожа дают маску-клюв: на вашем лице она показывает носителей сквозь стены и их лекарство."
	details = list(
		"На вашем лице маска показывает носителей сквозь стены в 9 клетках со значком стадии; видите только вы.",
		"Носителя за краем экрана выдаёт стрелка со стадией у края.",
		"Держит газ и дым как противогаз; осмотр носителя называет его стадию и лекарство.",
		"Чужой, надевший маску, заражается. Реликвия одна: новую можно сделать, только если прежняя уничтожена.",
	)
	role = HERETIC_ROLE_RELIC
	gain_text = "Клюв набивают травами, чтобы лекарь не вдыхал мор. Мой набит другим: чтобы я его чуял."
	cost = 1
	route = PATH_PLAGUE
	required_atoms = list(/obj/item/clothing/mask/gas, /obj/item/stack/sheet/leather)
	result_atoms = list(/obj/item/clothing/mask/gas/heretic_plague)

/datum/eldritch_knowledge/spell/plague_mutation
	name = "Мутация"
	summary = "За 3 Миазмы штамм мутирует: новое лекарство, а старые иммунитеты и вакцины больше не действуют."
	details = list(
		"Поколение штамма +1: новое имя и новый второй реагент лекарства, не прежний.",
		"У всех носителей лекарство меняется сразу: старое в крови больше не лечит.",
		"Иммунитет вылеченных и вакцины прошлых поколений бесполезны. Перезарядка 150 секунд.",
		"Вы узнаёте новый рецепт и видите вспышку над носителями в поле зрения; вспышку и звук замечаете только вы.",
		"Носители чувствуют, что жар накатывает по-новому и прежнее лекарство не берёт.",
	)
	role = HERETIC_ROLE_SUPPORT
	gain_text = "Они нашли лекарство. Как мило. Мор не спорит - он просто становится другим."
	cost = 1
	route = PATH_PLAGUE
	spell_to_add = /obj/effect/proc_holder/spell/self/heretic_plague/mutation

/datum/eldritch_knowledge/plague_flesh
	name = "Гнилая плоть"
	summary = "Ушибы слабее, долгие падения короче на 25%, бьющий голой рукой заражается, а трупы носителей гниют мором."
	details = list(
		"Ушибы по вам слабее на 10 / 15 / 20% по ступени, а падение и паралич дольше 2 секунд короче на 25%.",
		"Кто бьёт вас голыми руками или хватает без перчаток, может заразиться касанием.",
		"Ваша кровь заразна: пятна и брызги разносят штамм.",
		"Труп носителя через 60 секунд вздувается, над ним вьются мухи; раз в 20 секунд заражает живых рядом без маски и баллона.",
		"Рассадник гасят огонь, святая вода, космоочиститель, мыло, швабра, душ, нулевой жезл и библия.",
		"Мешок, ящик морга, бальзам и холод держат мор внутри; о трупе, заразившем живого, медбей узнаёт отсек.",
		"Вылеченный до смерти рассадником не станет, а труп догнивает через 5 минут. Предел носителей действует и тут.",
	)
	role = HERETIC_ROLE_DEFENSE
	gain_text = "Гнилое не болит. Гнилое не ломается - оно просто расползается под ударом."
	cost = 2
	route = PATH_PLAGUE
	passive_values = list(10, 15, 20)
	passive_desc = "Урон ушибами по вам слабее на 10 / 15 / 20%."

/datum/eldritch_knowledge/spell/plague_miasma
	name = "Моровое поветрие"
	summary = "За 4 Миазмы через секунду облако 5x5 на 12 секунд в 7 клетках: носителей рвёт по стадии."
	details = list(
		"В миг удара носитель в облаке получает 12 урона и ещё 4 за стадию, здоровый - 10 токсинов и заразу.",
		"Каждые 2 секунды враги в облаке теряют 8 выносливости и кашляют, носитель с шансом 20% набирает стадию.",
		"Здорового в противогазе, стерильной маске, с баллоном или в биокапюшоне облако не травит и не выматывает.",
		"Стоя в облаке, вы лечите 3 за каждый пульс. Перезарядка 40 секунд.",
		"Облако не проходит стены; огонь, пена или космоочиститель в облаке гасят его.",
		"Мех в облаке забивает фильтры: пока он в нём и ещё до 4 секунд, ход, оборудование и манипуляторы вдвое медленнее.",
		"Пилот в кабине без воздуха меха или в открытой дышит облаком, как пеший.",
	)
	role = HERETIC_ROLE_ATTACK
	gain_text = "Один кашель - случайность. Сотня - погода."
	cost = 2
	route = PATH_PLAGUE
	sacs_needed = HERETIC_PENULTIMATE_SACRIFICES
	spell_to_add = /obj/effect/proc_holder/spell/pointed/heretic_plague/miasma

/datum/eldritch_knowledge/final_eldritch/plague_final
	name = "Тот, Кто Приносит Мор"
	summary = "Чумные наросты в 3 общих отсеках, Жатва по носителям и до 24 носителей; огонь бьёт вас в 1,5 раза."
	details = list(
		"Нужны 3 назначенные души и 3 человеческих трупа на руне станции; станция узнаёт место обряда.",
		"Миазмы до 10, сами прибывают раз в 5 секунд, стадии в 1,5 раза быстрее; носителей до 24, но не больше 70% живых игроков.",
		"В 3 общих отсеках падают светящиеся Чумные наросты: раз в 15 секунд облако на 3 клетки, удар вплотную - на 1.",
		"Пока стоит нарост, пули и лучи по вам слабее на 45%, а раз в 10 секунд больные стадии 3+ рядом лечат вас.",
		"Жатва: носители стадии 3+ в 9 клетках получают 5 урона за стадию, вы лечите 8 за каждого, до 40; мехи вязнут 8 секунд.",
		"Наросты: 250 прочности, огонь и сварка вдвое сильнее, удары и пули вдвое слабее; очиститель от 30 единиц - 60 урона.",
		"Огонь бьёт вас в 1,5 раза сильнее, а горящего рой не прикрывает. Со смертью наросты засыхают за 60 секунд.",
	)
	role = HERETIC_ROLE_ASCENSION
	gain_text = "Я перестал лечить и начал собирать урожай. Колокол телеги звонит по каждому, кто ещё дышит."
	route = PATH_PLAGUE
	required_atoms = list(/mob/living/carbon/human, /mob/living/carbon/human, /mob/living/carbon/human)
	ascension_spells = list(/obj/effect/proc_holder/spell/self/heretic_plague/harvest)

/obj/effect/proc_holder/spell/self/heretic_plague
	clothes_req = FALSE
	invocation_type = "none"
	heretic_stun_check = TRUE
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_background_icon_state = "bg_ecult"

/obj/effect/proc_holder/spell/self/heretic_plague/proc/plague_of(mob/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	return heretic?.get_knowledge(/datum/eldritch_knowledge/base_plague)

/obj/effect/proc_holder/spell/self/heretic_plague/can_cast(mob/user, skipcharge, silent)
	var/datum/eldritch_knowledge/base_plague/plague = plague_of(user)
	return ..() && heretic_check(user, plague?.can_use(user, usable_while_grabbed), silent, "Способность недоступна вашему пути или текущему телу.")

/obj/effect/proc_holder/spell/self/heretic_plague/cast(list/targets, mob/living/user)
	heretic_revert_cast(user, "Этот приём мора ещё не изучен.")

/obj/effect/proc_holder/spell/pointed/heretic_plague
	clothes_req = FALSE
	invocation_type = "none"
	selection_type = "view"
	aim_assist = FALSE
	heretic_stun_check = TRUE
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_background_icon_state = "bg_ecult"
	active_msg = "Наведите прицел."
	deactive_msg = "Вы опускаете руку."

/obj/effect/proc_holder/spell/pointed/heretic_plague/proc/plague_of(mob/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	return heretic?.get_knowledge(/datum/eldritch_knowledge/base_plague)

/obj/effect/proc_holder/spell/pointed/heretic_plague/can_cast(mob/user, skipcharge, silent)
	var/datum/eldritch_knowledge/base_plague/plague = plague_of(user)
	return ..() && heretic_check(user, plague?.can_use(user, usable_while_grabbed), silent, "Способность недоступна вашему пути или текущему телу.")

/obj/effect/proc_holder/spell/pointed/heretic_plague/cast(list/targets, mob/living/user)
	heretic_revert_cast(user, "Этот приём мора ещё не изучен.")

/obj/effect/proc_holder/spell/self/heretic_plague/breath
	name = "Чумной выдох"
	desc = "За 1 Миазму вы выдыхаете чумное облако на 3 клетки перед собой. Каждый человек в конусе теряет 15 выносливости, заходится кашлем и вдыхает заразу: без маски наверняка, сквозь противогаз, стерильную маску или биокапюшон - с шансом 10%, а баллон спасает всегда. Носитель в конусе с шансом 30% набирает стадию, но не выше 3. Перезарядка 8 секунд."
	summary = "За 1 Миазму конус в 3 клетки: 15 выносливости, кашель и зараза; маска пропускает её в 10%."
	charge_max = HERETIC_PLAGUE_BREATH_COOLDOWN
	action_icon_state = "plague_breath"

/obj/effect/proc_holder/spell/pointed/heretic_plague/pipes
	name = "Сквозь трубы"
	desc = "Встаньте у незаваренной вентиляции или скруббера и укажите другую решётку того же этажа не дальше 9 клеток или клетку рядом с ней, хоть за стеной - мухи летят по трубам. Секунду вы рассыпаетесь роем мух и уходите в трубы, срывая любую хватку, даже крепкую; через 1,5 секунды вылетаете из другой решётки облачком миазмов, и соседи без маски заражаются с шансом 50%. У обеих решёток потом полминуты-минуту вьются мухи и тянет гнилью. Стоит 1 Миазму или даром раз в 45 секунд. Заваренная или загороженная решётка выхода не принимает. Без открытой решётки рядом укажите сторону: за 2 Миазмы рой сразу рвёт хватку и за 0,6 секунды уносит вас до 3 клеток по прямой - сквозь людей и столы, но не сквозь стены, двери и окна. Наручники не пускают. Перезарядка 12 секунд."
	summary = "Рой мух уходит в вентиляцию и вылетает из другой в 9 клетках, без решётки - рывок до 3; рвёт крепкую хватку."
	charge_max = HERETIC_PLAGUE_PIPES_COOLDOWN
	range = HERETIC_PLAGUE_PIPES_RANGE
	selection_type = "range"
	usable_while_grabbed = TRUE
	action_icon_state = "plague_pipes"

/obj/effect/proc_holder/spell/pointed/heretic_plague/fever
	name = "Лихорадочный бред"
	desc = "За 2 Миазмы укажите носителя стадии 2 и выше не дальше 7 клеток; септический штамм берёт любого носителя. 0,8 секунды над ним кружат мухи, затем он падает в бреду на 10 секунд (септический - на 12): не встаёт, не двигается и вместо слов бормочет бессвязное, а каждые 2 секунды кашляет на соседей. Бред срывают встряска за 2 секунды, нулевой жезл, спейсацилин или лекарство штамма в крови, отход дальше 9 клеток и ваша смерть. Живое сердце уводит бредящего. Перезарядка 30 секунд."
	summary = "За 2 Миазмы носитель в 7 клетках падает в бреду на 10 секунд: бормочет бред и кашляет."
	charge_max = HERETIC_PLAGUE_FEVER_COOLDOWN
	range = HERETIC_PLAGUE_FEVER_RANGE
	action_icon_state = "plague_fever"

/obj/effect/proc_holder/spell/self/heretic_plague/strain
	name = "Штамм"
	desc = "Разовый выбор на раунд. Лёгочный: кашель носителей дальше, Выдох шире и чаще, Миазмы с приступов чаще. Бубонный: Ланцет и Вскрытие бьют сильнее, бубоны лопаются вдвое чаще, касание заразнее. Септический: стадии растут быстрее, Бред длиннее и берёт любого носителя, анализатор не видит штамм до стадии 3."
	summary = "Разовый выбор штамма на раунд: лёгочный, бубонный или септический."
	charge_max = 1 SECONDS
	action_icon_state = "plague_strain"

/obj/effect/proc_holder/spell/self/heretic_plague/mutation
	name = "Мутация"
	desc = "За 3 Миазмы штамм мутирует: новое поколение, новое имя и новый второй реагент лекарства. У всех носителей лекарство меняется сразу, а иммунитет вылеченных и вакцины прошлых поколений больше не действуют. Вы узнаёте новый рецепт и видите вспышку над носителями в поле зрения, а сами носители чувствуют, что жар накатывает по-новому. Перезарядка 150 секунд."
	summary = "За 3 Миазмы новое поколение штамма: другое лекарство, старые иммунитеты и вакцины бесполезны."
	charge_max = HERETIC_PLAGUE_MUTATION_COOLDOWN
	action_icon_state = "plague_mutation"

/obj/effect/proc_holder/spell/pointed/heretic_plague/miasma
	name = "Моровое поветрие"
	desc = "За 4 Миазмы укажите видимую клетку не дальше 7. Секунду там вздувается зелёный пузырь, затем облако 5x5 держится 12 секунд и не проходит стены. В миг удара носитель в облаке получает 12 урона и ещё 4 за каждую стадию, здоровый - 10 токсинов и заразу. Каждые 2 секунды враги внутри теряют 8 выносливости и кашляют, носитель с шансом 20% набирает стадию, а вы внутри лечите 3. Здорового в противогазе, стерильной маске, с баллоном или в биокапюшоне облако не травит и не выматывает. Мех в облаке забивает фильтры: пока он внутри и ещё до 4 секунд после, ход, перезарядка оборудования и удары манипуляторами вдвое медленнее, а пилот в кабине без воздуха меха или в открытой дышит облаком, как пеший. Огонь, пена или космоочиститель гасят облако. Перезарядка 40 секунд."
	selection_type = "range"
	summary = "За 4 Миазмы облако 5x5 на 12 секунд: носителей рвёт по стадии, здоровых травит и заражает."
	charge_max = HERETIC_PLAGUE_MIASMA_COOLDOWN
	range = HERETIC_PLAGUE_MIASMA_RANGE
	action_icon_state = "plague_miasma"

/obj/effect/proc_holder/spell/self/heretic_plague/harvest
	name = "Жатва"
	desc = "Носители стадии 3 и выше в 9 клетках в прямой видимости получают по 5 урона за каждую стадию, а вы лечите 8 за каждого, но не больше 40 за раз: сначала ушибы, остаток - ожоги, протезы тоже. Пилота в кабине без воздуха меха или в открытой Жатва берёт, как пешего, а мехам в поле зрения рой забивает фильтры на 8 секунд: ход и перезарядка вдвое медленнее. Перезарядка 45 секунд."
	summary = "Носители стадии 3+ в 9 клетках получают 5 урона за стадию, вы лечите 8 за каждого; мехи вязнут."
	charge_max = HERETIC_PLAGUE_HARVEST_COOLDOWN
	action_icon_state = "plague_harvest"

/datum/status_effect/eldritch/plague
	id = "plague_mark"
	duration = HERETIC_PLAGUE_MARK_TIME
	mark_name = "Метка мора"
	mark_alert_state = "sigil_plague"
	effect_sprite_icon = HERETIC_PLAGUE_FX_ICON
	effect_sprite = "mark"
	effect_sprite_layer = ABOVE_MOB_LAYER
	detonation_sound = 'modular_bluemoon/sound/heretic/plague_vivisect.ogg'
	detonation_visual = /obj/effect/temp_visual/heretic_plague/vivisect
	examine_text = span_warning("Над телом кружат жирные мухи, а кожа лоснится от испарины. Держитесь подальше от больных: каждый их приступ бьёт и по меченому.")

/obj/item/clothing/mask/gas/heretic_plague
	name = "plague doctor's beak"
	desc = "Тяжёлая маска с длинным изогнутым клювом из потрескавшейся тёмной кожи. Мутные зеленоватые окуляры тускло светятся, а по шву клюва сочится что-то жёлтое."
	icon = HERETIC_PLAGUE_ICON
	icon_state = "plague_mask"
	mob_overlay_icon = 'modular_bluemoon/icons/obj/heretic_plague_mask_worn.dmi'
	mutantrace_variation = NONE

/obj/effect/temp_visual/heretic_plague
	icon = HERETIC_PLAGUE_FX_ICON
	icon_state = "cough_puff"
	duration = 0.6 SECONDS
	randomdir = FALSE
	layer = ABOVE_MOB_LAYER

/obj/effect/temp_visual/heretic_plague/grasp
	icon_state = "cough_puff"

/obj/effect/temp_visual/heretic_plague/cough
	icon_state = "cough_puff"

/obj/effect/temp_visual/heretic_plague/burst
	icon_state = "burst"
	duration = 0.8 SECONDS

/obj/effect/temp_visual/heretic_plague/breath
	icon_state = "breath_cone"
	duration = 1 SECONDS

/obj/effect/temp_visual/heretic_plague/vivisect
	icon_state = "vivisect"
	duration = 0.8 SECONDS

/datum/heretic_deed/plague
	name = "Нулевые пациенты"
	next_step = "Заразите человека с разумом в ещё не зачтённом отделе: Хваткой, Ланцетом, вещью или кашлем носителя."
	desc = "Ваш штамм должен пустить корни по всей станции. Дело продвигает первое заражение человека с разумом в отделе, который ещё не засчитан: засчитывается отдел, где он заразился, каждый отдел один раз."
	craft_wait = "заражение пройдёт, но в дело не пойдёт"
	craft_wait_place = "в ещё не зачтённом отделе"
	hint = "Годится любой путь заразы: Хватка, Ланцет, заражённая еда или шприц, кашель носителя. Каждый человек засчитывается один раз. Синтетики, КПБ и плазмены не болеют."
	trace_name = "pulex pestilens"
	trace_desc = "На полу темнеет мокрое пятно, над ним вьются мухи. Пахнет гнилью и камфорой."
	trace_state = "plague_trace"
	combat_hint = "Повалите назначенную цель Лихорадочным бредом или вскройте её метку Ланцетом."

/datum/heretic_innate/plague
	name = "Носитель"
	desc = "Вы не болеете ничем, даже заразой трупов, а токсины ранят вас вдвое слабее. От вас пахнет лазаретом."
	var/tox_cut_applied = FALSE

/datum/heretic_innate/plague/bind(mob/living/user)
	. = ..()
	if(!body)
		return
	ADD_TRAIT(body, TRAIT_VIRUSIMMUNE, REF(src))
	RegisterSignal(body, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine))
	var/mob/living/carbon/human/human_body = body
	if(ishuman(human_body) && human_body.physiology)
		human_body.physiology.tox_mod *= 0.5
		tox_cut_applied = TRUE

/datum/heretic_innate/plague/unbind()
	if(body)
		REMOVE_TRAIT(body, TRAIT_VIRUSIMMUNE, REF(src))
		UnregisterSignal(body, COMSIG_PARENT_EXAMINE)
		var/mob/living/carbon/human/human_body = body
		if(tox_cut_applied && ishuman(human_body) && human_body.physiology)
			human_body.physiology.tox_mod /= 0.5
	tox_cut_applied = FALSE
	return ..()

/datum/heretic_innate/plague/proc/on_examine(atom/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(get_dist(user, source) <= 1)
		examine_list += span_notice("Рядом пахнет лазаретом: камфорой, карболкой и чем-то сладковато-гнилым.")

/datum/heretic_mansus_rule/plague
	hint = "Это Чумной лазарет изнанки. Раз в несколько секунд у ваших ног вспухает зелёный туман, а через секунду он становится ядовитым. Кто стоит в ядовитом тумане, того травит. Держитесь чистого пола."
	reminder = "Держитесь чистого пола."
	var/list/turf/fogged = list()

/datum/heretic_mansus_rule/plague/on_danger()
	schedule(CALLBACK(src, PROC_REF(swell)), HERETIC_MANSUS_PLAGUE_CYCLE)

/// Туман вспухает под жертвой и на нескольких клетках рядом.
/datum/heretic_mansus_rule/plague/proc/swell()
	if(!active())
		return FALSE
	fogged.Cut()
	var/turf/position = get_turf(visit.victim)
	if(visit.contains(position) && !visit.is_safe(position))
		fogged += position
	var/list/turf/around = list()
	for(var/turf/open/spot in range(HERETIC_MANSUS_PLAGUE_SPREAD, position))
		if(spot != position && visit.contains(spot) && !visit.is_safe(spot))
			around += spot
	while(length(around) && length(fogged) < HERETIC_MANSUS_PLAGUE_PATCHES)
		fogged += pick_n_take(around)
	for(var/turf/spot as anything in fogged)
		new /obj/effect/temp_visual/heretic_mansus_plague_fog_warn(spot)
	playsound(visit.victim, visit.theme["warning"], 40, FALSE)
	schedule(CALLBACK(src, PROC_REF(poison)), HERETIC_MANSUS_PLAGUE_TELEGRAPH)
	return TRUE

/datum/heretic_mansus_rule/plague/proc/poison()
	if(!active())
		return FALSE
	schedule(CALLBACK(src, PROC_REF(swell)), HERETIC_MANSUS_PLAGUE_CYCLE)
	for(var/turf/spot as anything in fogged)
		new /obj/effect/temp_visual/heretic_mansus_plague_fog(spot)
	playsound(visit.victim, visit.theme["hit"], 50, FALSE)
	var/hit = (get_turf(visit.victim) in fogged)
	fogged.Cut()
	if(!hit)
		return FALSE
	to_chat(visit.victim, span_warning("Ядовитый туман лезет в горло! Сойдите на чистый пол."))
	visit.suffer_hazard(visit.victim)
	return TRUE

/datum/heretic_mansus_rule/plague/cleanup()
	fogged.Cut()

/obj/effect/temp_visual/heretic_mansus_plague_fog_warn
	icon = HERETIC_MANSUS_RULES_ICON
	icon_state = "plague_fog_warn"
	duration = HERETIC_MANSUS_PLAGUE_TELEGRAPH
	randomdir = FALSE
	layer = BELOW_MOB_LAYER

/obj/effect/temp_visual/heretic_mansus_plague_fog
	icon = HERETIC_MANSUS_RULES_ICON
	icon_state = "plague_fog"
	duration = 0.8 SECONDS
	randomdir = FALSE
	layer = ABOVE_MOB_LAYER

#undef HERETIC_PLAGUE_INK
#undef HERETIC_PLAGUE_PUS
#undef HERETIC_PLAGUE_CLIMAX_INK
#undef HERETIC_MANSUS_PLAGUE_CYCLE
#undef HERETIC_MANSUS_PLAGUE_TELEGRAPH
#undef HERETIC_MANSUS_PLAGUE_SPREAD
#undef HERETIC_MANSUS_PLAGUE_PATCHES
