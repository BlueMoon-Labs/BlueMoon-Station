// =============================================================================
// NIHILANTH - финальный босс Black Mesa
// Летающий ксено-босс-турель: циклом чередует атаки - залп метеоритов
// (benrey slug x3), разряд по линии (как shock plant), спиральный ксеновый
// шторм и веерные залпы (как spiral_shoot/blast колосса), кардинально-
// диагональную канонаду и вращающуюся ксено-плеть (по мотивам zweispin
// гладиатора: бьёт только не-ксено мобов, щиты и кристаллы Mesa не
// задевает). По HP-порогам 75/50/30% уходит в неуязвимое испытание -
// портал на арене переносит игроков к особому aegis-пилону, после его
// разрушения открывается обратный разлом. Периодически призывает фауну зена
// и активирует ксено-пилон. Со смертью оставляет два односторонних разлома.
// =============================================================================

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth
	name = "nihilanth"
	desc = "Повелитель ксено-измерения. Само пространство трещит рядом с ним."
	icon = 'modular_bluemoon/icons/mob/nihilanth.dmi'
	icon_state = "nihilanth"
	icon_living = "nihilanth"
	icon_dead = "nihilanth"
	icon_gib = "nihilanth"
	SET_BASE_PIXEL(-32, -32)
	bound_height = 64
	bound_width = 64
	mob_biotypes = MOB_ORGANIC|MOB_BEAST|MOB_EPIC
	faction = list(FACTION_XEN)
	// Босс-профиль: boss_legacy_ranged стреляет на любой дистанции (max_range
	// = INFINITY), иначе ranged_skirmisher резал огонь до 7 тайлов, а босс
	// стоять на месте не может сместиться ближе. Снос окружения глушится
	// ENVIRONMENT_SMASH_NONE - сабтри destroy_surroundings смотрит на флаг.
	ai_profile_type = /datum/ai_controller/hostile_adapter/boss
	environment_smash = ENVIRONMENT_SMASH_NONE
	footstep_type = FOOTSTEP_MOB_HEAVY
	speed = 3
	turns_per_move = 1
	// Агро-радиус ~20 тайлов: и холодное зрение, и боевой радиус поиска
	// (get_aggro_range берёт min(профиля, vision/aggro_vision)).
	vision_range = 20
	aggro_vision_range = 20
	maxHealth = 10000
	health = 10000
	obj_damage = 50
	harm_intent_damage = 50
	melee_damage_lower = 30
	melee_damage_upper = 40
	attack_verb_continuous = "lathes"
	attack_verb_simple = "lathe"
	attack_sound = 'sound/weapons/bite.ogg'
	movement_type = FLYING
	ranged = TRUE
	ranged_message = "hurls"
	rapid = 3
	ranged_cooldown_time = 50
	minimum_distance = 4
	retreat_distance = 6
	// Метеоритный залп - снаряд benrey-босса, rapid=3 даёт залп из трёх.
	projectiletype = /obj/item/projectile/bullet/shotgun_meteorslug/nihilanth_blast
	projectilesound = 'sound/weapons/flashbang.ogg'
	status_flags = NONE
	del_on_death = FALSE
	wander = FALSE
	robust_searching = TRUE
	loot = list(/obj/effect/gibspawner/xeno, /obj/item/stack/sheet/bluespace_crystal/fifty, /obj/item/key/gateway, /obj/item/uber_teleporter)
	// var'ы alert_cooldown/alert_cooldown_time унаследованы от
	// /mob/living/simple_animal/hostile/blackmesa - здесь только переопределение.
	alert_cooldown = 60 SECONDS
	death_sound = 'modular_bluemoon/sound/creatures/mesa/nihilanth/nihilanth_death01.ogg'

	// --- Бой ---
	/// Цикл атак: "meteor" - залп метеоритов, "tesla" - разряд по ряду,
	/// "spiral" - спиральный ксеновый шторм, "dir" - канонада по 4 направлениям,
	/// "fan" - дробовый веер в цель, "whip" - вращающаяся ксено-плеть.
	// Взвешенный цикл: bullet-hell паттерны (spiral/dir/fan) и плеть
	// встречаются чаще за счёт дублей - DM-список не умеет веса,
	// поэтому частота задаётся повторением записей.
	var/list/attack_cycle = list("meteor", "tesla", "spiral", "spiral", "dir", "dir", "fan", "fan", "whip", "whip")
	/// DM-списки 1-индексированы: pos всегда в диапазоне 1..attack_cycle.len.
	var/attack_cycle_pos = 1
	/// Идёт ли сейчас ксено-плеть (затяжная атака, OpenFire молчит).
	var/whip_active = FALSE
	/// Кулдаун плети: реже остальных атак, иначе она выпадала бы каждый цикл.
	var/next_whip_time = 0
	/// Радиус плети в тайлах: у zweispin гладиатора speenrange = 4,
	/// у Нихиланте радиус заметно больше - 10.
	var/whip_reach = 10
	var/whip_damage = 35

	// --- Состояние спирального шторма (таймерная серия выстрелов) ---
	var/spiral_timer
	var/spiral_shots_left = 0
	var/spiral_angle = 0
	var/spiral_angle_step = 22.5

	// --- Фазовые испытания (пороги HP) ---
	var/trial_active = FALSE
	var/last_trial_attempt = 0
	var/obj/structure/xen_pylon/nihilanth/trial_pylon
	var/turf/trial_site
	var/turf/trial_pylon_turf
	var/turf/boss_home
	/// Активный триальный разлом у босса. Портал permanent и без явного
	/// удаления наслаивался: обратный разлом вёл на турф, где всё ещё стоял
	/// старый, и игрока перекидывало по цепочке чужих hard_target'ов.
	var/obj/effect/portal/trial_portal
	var/list/trial_thresholds = list(0.75, 0.50, 0.30)
	var/list/trial_done = list(FALSE, FALSE, FALSE)

	// --- Призыв фауны / пилонов ---
	// Только заражённая фауна Mesa: ксено-мобы (houndeye, vortigaunt)
	// убраны по запросу - вместо них инфицированные люди. modular идёт
	// чаще как основная масса, bruiser - реже как тяжёлый юнит.
	var/list/minion_types = list(
		/mob/living/simple_animal/hostile/infected/modular,
		/mob/living/simple_animal/hostile/infected/modular,
		/mob/living/simple_animal/hostile/infected/bruiser,
	)
	var/list/alive_minions = list()
	var/max_minions = 8
	/// Потолок спайренных Nihilanth'ом aegis-столбов - без капа каждый
	/// minion_tick добавлял новый пилон и арена зарастала структурами.
	var/list/spawned_add_pylons = list()
	var/max_add_pylons = 5

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(minion_tick)), 30 SECONDS)

// Босс - стационарная турель: ИИ-лупы, увороты, сайдстепы и блуждание
// ходят через Move()/step(), поэтому вето здесь глушит всё добровольное
// движение разом. forceMove()/doMove() (броски, телепорты, админка) этот
// прок не проходит - физику не трогаем. Пока loc пуст (спавн через new),
// решение остаётся за родителем.
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/Move(atom/newloc, direct = 0, glide_size_override = 0)
	if(loc && !QDELETED(src))
		return FALSE
	return ..()

/obj/item/stack/sheet/bluespace_crystal/fifty
	amount = 50

// =============================================================================
// АТАКИ
// =============================================================================

// Шесть атак по кругу: "meteor" - залп xen blast (копия benrey-метеорита),
// "tesla" - разряд xen shock, который на попадании бьёт током несколько целей,
// "spiral"/"dir"/"fan" - ксеновые болты паттернами колосса, "whip" -
// вращающаяся ксено-плеть (длительная атака, OpenFire на её время замолкает).
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/OpenFire(atom/A)
	if(trial_active || stat == DEAD || QDELETED(A) || whip_active)
		return FALSE
	// Страховка от рассинхрона attack_cycle/attack_cycle_pos: списки в DM
	// 1-индексированы, поэтому pos обязан быть целым в 1..len - иначе
	// attack_cycle[pos] падал с "list index out of bounds" и глушил боссу
	// весь огонь. Проверка != round() отсекает и дробные, и NaN значения.
	if(!islist(attack_cycle) || !attack_cycle.len)
		attack_cycle = list("meteor", "tesla", "spiral", "dir", "fan", "whip")
	if(!isnum(attack_cycle_pos) || attack_cycle_pos != round(attack_cycle_pos))
		attack_cycle_pos = 1
	attack_cycle_pos = clamp(attack_cycle_pos, 1, attack_cycle.len)
	var/style = attack_cycle[attack_cycle_pos]
	attack_cycle_pos = attack_cycle_pos % attack_cycle.len + 1
	// Плеть - редкая затяжная атака: на кулдауне цикл идёт обычным залпом,
	// не срывая ритм боя и не пропуская ход.
	if(style == "whip" && world.time < next_whip_time)
		style = "meteor"
	switch(style)
		if("tesla")
			projectiletype = /obj/item/projectile/energy/tesla/xen_shock
			projectilesound = 'sound/magic/lightningbolt.ogg'
			ranged_message = "discharges a xen shock"
			rapid = 1
			return ..()
		if("spiral")
			ranged_cooldown = world.time + 120
			INVOKE_ASYNC(src, PROC_REF(spiral_volley))
			return TRUE
		if("dir")
			ranged_cooldown = world.time + 90
			INVOKE_ASYNC(src, PROC_REF(dir_barrage))
			return TRUE
		if("fan")
			ranged_cooldown = world.time + 70
			INVOKE_ASYNC(src, PROC_REF(fan_barrage), A)
			return TRUE
		if("whip")
			if(start_whip())
				return TRUE
			style = "meteor" // плеть не встала - обычный залп
	// "meteor" (и fallback с "whip")
	projectiletype = /obj/item/projectile/bullet/shotgun_meteorslug/nihilanth_blast
	projectilesound = 'modular_bluemoon/sound/weapons/mesa/sweetvoice.ogg'
	ranged_message = "hurls nihilanth blasts"
	rapid = 3
	return ..()

// Босс может стрелять, только пока жив, не в испытании и не занят плетью.
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/can_attack_now()
	return !QDELETED(src) && stat != DEAD && !trial_active && istype(get_turf(src), /turf)

// Телеграф тяжёлой атаки: красная вспышка и тряска камеры игрокам рядом,
// как telegraph() колосса перед спиралью.
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/telegraph()
	for(var/mob/M in range(12, src))
		if(M.client)
			flash_color(M.client, "#C80000", 1)
			shake_camera(M, 4, 3)
	playsound(src, 'sound/magic/lightningbolt.ogg', 100, FALSE)

// Один ксеновый болт nihilanth blast. mark - атом/турф, в который целится
// preparePixelProjectile (original для логов); set_angle - явный угол
// (спираль/веер), перебивает прицел.
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/shoot_bolt(atom/mark, set_angle)
	if(!can_attack_now())
		return FALSE
	var/turf/startloc = get_turf(src)
	if(!istype(startloc))
		return FALSE
	var/obj/item/projectile/P = new /obj/item/projectile/bullet/shotgun_meteorslug/nihilanth_blast(startloc)
	if(QDELETED(P))
		return FALSE
	P.firer = src
	P.fired_from = src
	P.starting = startloc
	// Спавним болт из центра тайла босса, а не из его угла.
	P.pixel_x = world.icon_size >> 1
	P.pixel_y = world.icon_size >> 1
	if(istype(mark) && !QDELETED(mark))
	{
		P.original = mark
		P.preparePixelProjectile(mark, src)
	}
	else if(istype(target) && !QDELETED(target))
		P.original = target
	if(isnum(set_angle))
		P.fire(set_angle)
	else
		P.fire()
	return TRUE

// Спиральный шторм (spiral_shoot колосса): болты разлетаются по спирали
// во все стороны - угрозой становится всё пространство вокруг босса.
// Серия идёт через addtimer, а не sleep в async-проке: бой длится
// ~28с, и живой спящий прок столько держать не нужно - таймер
// останавливается сам по can_attack_now() и через stop_spiral().
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/spiral_volley(negative = FALSE)
	var/turf/startloc = get_turf(src)
	if(!istype(startloc) || !can_attack_now() || spiral_timer)
		return
	telegraph()
	visible_message("<span class='boldwarning'>[src] начинает ксено-вихрь!</span>")
	spiral_shots_left = 56
	spiral_angle = rand(0, 359)
	spiral_angle_step = negative ? -22.5 : 22.5
	spiral_shot()

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/schedule_spiral_shot(delay = 3)
	if(spiral_timer)
		deltimer(spiral_timer)
	// Пауза ~0.6с между болтами (2 -> 2.6 -> 3 тика): спираль остаётся
	// самой плотной bullet-hell атакой, но с читаемым ритмом.
	spiral_timer = addtimer(CALLBACK(src, PROC_REF(spiral_shot)), delay, TIMER_STOPPABLE)

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/spiral_shot()
	spiral_timer = null
	var/turf/startloc = get_turf(src)
	if(!can_attack_now() || !spiral_shots_left)
	{
		spiral_shots_left = 0
		return
	}
	shoot_bolt(null, spiral_angle)
	spiral_angle += spiral_angle_step
	spiral_shots_left--
	playsound(startloc, 'sound/magic/lightningbolt.ogg', 25, 1)
	if(spiral_shots_left > 0)
		schedule_spiral_shot()
	else
		spiral_shots_left = 0

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/stop_spiral()
	if(spiral_timer)
		deltimer(spiral_timer)
		spiral_timer = null
	spiral_shots_left = 0

// Канонада по четырём диагоналям, затем по кардиналам (alternating_dir_shots
// колосса) - закрывает прямые лучи по линии арен.
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/dir_barrage()
	var/turf/startloc = get_turf(src)
	if(!istype(startloc) || !can_attack_now())
		return
	telegraph()
	visible_message("<span class='boldwarning'>[src] наводит ксеновые лучи!</span>")
	sleep(10)
	if(!can_attack_now())
		return
	dir_barrage_pass(GLOB.diagonals)
	sleep(10)
	if(!can_attack_now())
		return
	dir_barrage_pass(GLOB.cardinals)

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/dir_barrage_pass(list/dirs)
	var/turf/startloc = get_turf(src)
	if(!istype(startloc))
		return
	for(var/d in dirs)
	{
		if(!can_attack_now())
			return
		var/turf/E = get_step(src, d)
		if(istype(E))
			shoot_bolt(E)
		playsound(startloc, 'sound/magic/lightningbolt.ogg', 40, 1)
		sleep(2)
	}

// Дробовый веер в цель (blast колосса): веер из 7 болтов с разбросом по
// дуге вокруг линии на цель - наказывает стоящего на месте.
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/fan_barrage(atom/mark)
	var/turf/startloc = get_turf(src)
	var/turf/MT = get_turf(mark)
	if(!istype(startloc) || !istype(MT) || MT.z != startloc.z || !can_attack_now())
		return
	telegraph()
	visible_message("<span class='boldwarning'>[src] собирает ксеновый залп!</span>")
	sleep(10)
	if(!can_attack_now())
		return
	var/base_angle = get_projectile_angle(startloc, MT)
	var/static/list/fan_offsets = list(-15, -10, -5, 0, 5, 10, 15)
	for(var/off in fan_offsets)
	{
		if(!can_attack_now())
			return
		shoot_bolt(MT, base_angle + off)
		playsound(startloc, 'sound/magic/lightningbolt.ogg', 40, 1)
		sleep(1)
	}

// Ксено-плеть - точный порт zweispin гладиатора, но ксеновая и с бо́льшим
// радиусом (whip_reach = 10 против speenrange = 4): телеграф, раскрутка
// ~2.5с, затем луч-плеть проходит по спирали вокруг босса, на каждом шаге
// бьёт getline до кольца радиуса. Урон получают ТОЛЬКО мобы вне фракции
// Нихиланта и не из ксено-фауны Mesa; объекты не задеваются вовсе -
// apply_damage зовётся исключительно на /mob/living.
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/start_whip()
	if(whip_active || world.time < next_whip_time || !can_attack_now())
		return FALSE
	whip_active = TRUE
	// Оборот по кольцу радиуса 10 - ~50с; кулдаун 100 тиков (~50с) даёт
	// плети выпадать не чаще, чем раз в полтора цикла атак.
	next_whip_time = world.time + 100
	ranged_cooldown = world.time + 60
	visible_message("<span class='boldwarning'>[src] взмахивает ксено-плетью - реальность рассекается по часовой!</span>")
	INVOKE_ASYNC(src, PROC_REF(whip_spin))
	return TRUE

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/whip_spin()
	// Раскрутка - один в один как у zweispin: красная вспышка и пауза.
	animate(src, color = "#ff6666", 10)
	sleep(5)
	if(!whip_active || !can_attack_now())
	{
		whip_active = FALSE
		if(!QDELETED(src) && istype(loc))
			animate(src, color = initial(color), 3)
		return
	}
	var/turf/CT = get_turf(src)
	if(!istype(CT))
	{
		stop_whip()
		return
	}
	var/list/whipturfs = list()
	var/list/temp = (view(whip_reach, src) - view(whip_reach - 1, src))
	whipturfs.len = temp.len
	var/woop = FALSE
	var/start = 0
	// Спиральная раскладка турфов кольца - копия speenturfs гладиатора,
	// но координаты берём с турфа босса (он летающий, x/y - пиксели).
	if(whipturfs.len > (start + whip_reach))
		for(var/i in 0 to whip_reach)
			whipturfs[1 + i] = locate(CT.x - i, CT.y - whip_reach, CT.z)
			start = i
	if(whipturfs.len > (start + (whip_reach * 2)))
		for(var/i in 1 to (whip_reach * 2))
			var/turf/T = whipturfs[start]
			if(!istype(T))
				break
			whipturfs[start + i] = locate(T.x, T.y + i, T.z)
			if(i == (whip_reach * 2))
				start = (start + i)
	if(whipturfs.len > (start + (whip_reach * 2)))
		for(var/i in 1 to (whip_reach * 2))
			var/turf/T = whipturfs[start]
			if(!istype(T))
				break
			whipturfs[start + i] = locate(T.x + i, T.y, T.z)
			if(i == (whip_reach * 2))
				start = (start + i)
	if(whipturfs.len > (start + (whip_reach * 2)))
		for(var/i in 1 to (whip_reach * 2))
			var/turf/T = whipturfs[start]
			if(!istype(T))
				break
			whipturfs[start + i] = locate(T.x, T.y - i, T.z)
			if(i == (whip_reach * 2))
				start = (start + i)
	if(whipturfs.len > (start + whip_reach))
		for(var/i in 1 to whip_reach)
			var/turf/T = whipturfs[start]
			if(!istype(T))
				break
			whipturfs[start + i] = locate(T.x - i, T.y, T.z)
	var/list/hit_things = list()
	for(var/turf/T in whipturfs)
	{
		if(!whip_active || !can_attack_now())
			break
		// Босс «смотрит» на текущий луч - спрайт крутится вместе с плетью.
		src.dir = get_dir(src, T)
		for(var/turf/U in (getline(src, T) - get_turf(src)))
		{
			var/obj/effect/temp_visual/small_smoke/S = new /obj/effect/temp_visual/small_smoke(U)
			QDEL_IN(S, 1.25)
			for(var/mob/living/M in U)
			{
				if(M == src || QDELETED(M) || M.stat == DEAD || isxenmob(M))
					continue
				if(faction_check(faction, M.faction) || (M in hit_things))
					continue
				playsound(src, 'sound/weapons/slash.ogg', 75, 0)
				if(M.apply_damage(whip_damage, BRUTE, BODY_ZONE_CHEST, M.run_armor_check(BODY_ZONE_CHEST), null, null, CANT_WOUND))
					M.visible_message("<span class='danger'>Ксено-плеть [src] прошивает [M]!</span>", "<span class='userdanger'>Ксено-плеть [src] прошивает тебя!</span>")
				else
				{
					M.visible_message("<span class='danger'>Плеть [src] отскакивает от [M]!</span>", "<span class='userdanger'>Плеть [src] отскакивает от тебя!</span>")
					woop = TRUE
				}
				hit_things += M
			}
		}
		if(woop)
			break
		sleep(1.25)
	}
	animate(src, color = initial(color), 3)
	sleep(3)
	whip_active = FALSE

// Снять плеть (испытание/смерть босса): whip_spin сам выйдет на ближайшей
// проверке в цикле, но флаг и цвет сбрасываем сразу.
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/stop_whip()
	whip_active = FALSE
	if(!QDELETED(src) && istype(loc))
		animate(src, color = initial(color), 3)

// Во время испытания босс не атакует - ни в ближнем, ни в дальнем бою.
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/AttackingTarget()
	if(trial_active)
		return
	return ..()

// Неуязвимость на время испытания. forced-урон (админка) пробивает.
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/apply_damage(damage = 0, damagetype = BRUTE, def_zone = null, blocked = FALSE, forced = FALSE, spread_damage = FALSE, wound_bonus = 0, bare_wound_bonus = 0, sharpness = NONE, attack_direction = null, attacking_item)
	if(trial_active && !forced)
		balloon_alert_to_viewers("ineffective!")
		return FALSE
	. = ..()
	if(. && stat != DEAD)
		check_trial_thresholds()
	return .

// =============================================================================
// ФАЗОВЫЕ ИСПЫТАНИЯ
// =============================================================================

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/check_trial_thresholds()
	if(trial_active || stat == DEAD)
		return
	// Неудачная попытка (пилоны кончились) не сжигает порог - ретрайм
	// с кулдауном, иначе каждый тычок регенил бы спам видимым сообщением.
	if(world.time - last_trial_attempt < 30 SECONDS)
		return
	var/frac = health / maxHealth
	for(var/i in 1 to trial_thresholds.len)
		if(trial_done[i] || frac > trial_thresholds[i])
			continue
		last_trial_attempt = world.time
		if(start_trial())
			trial_done[i] = TRUE
		return

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/start_trial()
	// Портал встаёт в небольшом радиусе вокруг босса, но не ровно под ним:
	// get_turf(src) у летающего моба - турф прямо под спрайтом.
	// Увеличенный радиус: разлом не должен вставать вплотную под боссом -
	// игроки выходили бы прямо под ним и подставлялись под следующий залп.
	var/turf/home = rift_turf_near(src, 8)
	// Свободных турфов в радиусе может не оказаться - тогда обычный поиск.
	// free_turf_near не проверяет порталы и турф под боссом: разлом на них
	// встанет «фантомом» (Move() портала вернёт FALSE) или под ногами босса.
	if(!istype(home))
		home = free_turf_near(src, 8)
	if(istype(home) && (home == get_turf(src) || turf_has_portal(home)))
		home = null
	if(!istype(home) || !isopenturf(home) || home.density)
		return FALSE
	// Сначала ищем площадку - без неё испытание не начинаем,
	// иначе босс застрял бы в неуязвимости навсегда.
	var/list/site_and_pylon = pick_trial_site()
	if(!islist(site_and_pylon) || length(site_and_pylon) < 2)
	{
		visible_message("<span class='warning'>Пространство вокруг [src] искажается, но разлом не стабилизируется...</span>")
		return FALSE
	}
	if(!istype(site_and_pylon[1], /turf) || !istype(site_and_pylon[2], /obj/structure/xen_pylon/nihilanth))
	{
		visible_message("<span class='warning'>Пространство вокруг [src] искажается, но разлом не стабилизируется...</span>")
		return FALSE
	}
	var/site_landmark_raw = length(site_and_pylon) >= 3 ? site_and_pylon[3] : null
	var/turf/site = site_and_pylon[1]
	var/obj/structure/xen_pylon/nihilanth/pylon = site_and_pylon[2]
	// Портал ставим ДО включения неуязвимости: если он не встанет, босс
	// остался бы в trial_active без единого пути к пилону - softlock.
	var/obj/effect/portal/P = new /obj/effect/portal/mesa_rift/nihilanth_rift(home)
	if(!istype(P))
	{
		visible_message("<span class='warning'>Пространство вокруг [src] искажается, но разлом не стабилизируется...</span>")
		return FALSE
	}
	P.hard_target = site
	P.hardlinked = FALSE
	trial_portal = P
	pylon.trial_portal = P
	var/turf/pylon_turf = get_turf(pylon)
	log_world("NIHILANTH: start_trial portal=([home.x],[home.y],[home.z]) hard_target=([site.x],[site.y],[site.z]) pylon=([pylon_turf.x],[pylon_turf.y],[pylon_turf.z])")

	trial_pylon = pylon
	trial_pylon.used = TRUE
	trial_pylon.trial_active = TRUE
	trial_pylon.nihilanth_boss = src
	trial_pylon.trial_home = home
	trial_pylon.set_linked_site(site_landmark_raw)

	trial_active = TRUE
	trial_site = site
	trial_pylon_turf = get_turf(trial_pylon)
	boss_home = home
	cancel_rapid_fire_sequence()
	cancel_rapid_melee_sequence()
	// Плеть и спираль - боевые атаки: на время испытания босс не
	// атакует, эффекты гасим.
	stop_whip()
	stop_spiral()

	playsound(home, 'sound/effects/space_wind.ogg', 90, FALSE, -4)
	visible_message("<span class='boldannounce'>[src] вспыхивает невыносимым светом! Оно неуязвимо - разлом на арене ведёт к источнику его силы!</span>")
	playsound(src, 'modular_bluemoon/sound/creatures/mesa/nihilanth/nihilanth_iamthelast01.ogg', 100, FALSE)
	return TRUE

// Выбирает случайную свободную пару испытания: лендмарк nihilanth_pylon_site
// (точка ПРИБЫТИЯ портала) + особый пилон (цель). Пара связывается по ID
// (site_id) или авто-привязкой к ближайшему свободному лендмарку на том же
// z-уровне. При уничтожении пилона его лендмарк деактивируется (site_used =
// TRUE) и больше не выбирается - следующий разлом ведёт к остальным парам.
// Возвращает list(турф прибытия, пилон, лендмарк|null).
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/pick_trial_site()
	// Свободные пилоны берём из реестра GLOB.nihilanth_pylons (пилоны
	// саморегистрируются в Initialize) - без прохода по world.
	var/list/free_pylons = list()
	for(var/obj/structure/xen_pylon/nihilanth/P in GLOB.nihilanth_pylons)
		if(P && !QDELETED(P) && !P.used)
			free_pylons += P
	// Активные лендмарки: не деактивированные и стоящие на валидном турфе.
	var/list/site_landmarks = list()
	for(var/obj/effect/landmark/awaymission/blackmesa/L in GLOB.nihilanth_sites)
		if(GLOB.nihilanth_site_used[L] || !get_turf(L))
			continue
		site_landmarks += L
	var/list/options = list()
	var/list/claimed = list()
	var/branch = "site+pylon"
	for(var/obj/structure/xen_pylon/nihilanth/P in free_pylons)
		var/obj/effect/landmark/L = find_site_for_pylon(P, site_landmarks, claimed)
		if(!istype(L) || !get_turf(L))
			continue
		var/turf/T = get_turf(L)
		if(!istype(T) || !isopenturf(T))
			continue
		claimed += L
		options += list(list(T, P, L))
	if(!options.len)
		branch = "pylon-only"
		for(var/obj/structure/xen_pylon/nihilanth/P in free_pylons)
			var/turf/T = get_turf(P)
			if(istype(T))
				options += list(list(T, P, null))
	if(!options.len)
		// Особых пилонов на карте меньше, чем HP-порогов - ставим новый
		// рядом с точкой испытания, иначе третий разлом никогда не откроется.
		branch = "landmark+new-pylon"
		for(var/obj/effect/landmark/awaymission/blackmesa/L in site_landmarks)
			var/turf/T = get_turf(L)
			if(!istype(T) || !isopenturf(T))
				continue
			var/turf/PT = free_turf_near(T, 6)
			if(!istype(PT))
				continue
			var/obj/structure/xen_pylon/nihilanth/P = new /obj/structure/xen_pylon/nihilanth(PT)
			if(istype(P) && !QDELETED(P))
			{
				options += list(list(T, P, L))
				break
			}
	if(!options.len)
		// Совсем без лендмарков - пилон рядом с самим боссом.
		branch = "near-boss"
		var/turf/PT = free_turf_near(src, 8)
		if(istype(PT))
			var/obj/structure/xen_pylon/nihilanth/P = new /obj/structure/xen_pylon/nihilanth(PT)
			if(istype(P) && !QDELETED(P))
				options += list(list(PT, P, null))
	if(!options.len)
		log_world("NIHILANTH: pick_trial_site: NO options. pylons=[length(GLOB.nihilanth_pylons)] free=[free_pylons.len] sites=[site_landmarks.len] landmarks_total=[length(GLOB.landmarks_list)]")
		return null
	var/list/picked = pick(options)
	var/raw_s = picked[1]
	var/raw_p = picked[2]
	var/turf/s = istype(raw_s, /turf) ? raw_s : null
	var/atom/pylon_t = istype(raw_p, /atom) ? raw_p : null
	var/turf/pt = istype(pylon_t) ? get_turf(pylon_t) : null
	var/site_str = s ? "([s.x],[s.y],[s.z])" : "null"
	var/pylon_str = pt ? "([pt.x],[pt.y],[pt.z])" : "null"
	log_world("NIHILANTH: pick_trial_site branch=[branch] site=[site_str] pylon_turf=[pylon_str] pylons=[length(GLOB.nihilanth_pylons)] free=[free_pylons.len] sites=[site_landmarks.len]")
	return picked

// Находит лендмарк, привязанный к пилону: по явному site_id, иначе -
// ближайший свободный лендмарк на том же z-уровне. claimed не даёт двум
// пилонам занять один и тот же лендмарк в рамках одного выбора.
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/find_site_for_pylon(obj/structure/xen_pylon/nihilanth/P, list/site_landmarks, list/claimed)
	if(P.site_id)
		for(var/obj/effect/landmark/awaymission/blackmesa/L in site_landmarks)
			if(GLOB.nihilanth_site_ids[L] == P.site_id && !(L in claimed))
				return L
		return null
	var/turf/PT = get_turf(P)
	if(!istype(PT))
		return null
	var/obj/effect/landmark/best = null
	var/best_dist = 999999
	for(var/obj/effect/landmark/awaymission/blackmesa/L in site_landmarks)
		if(L in claimed)
			continue
		var/turf/T = get_turf(L)
		if(!istype(T) || T.z != PT.z || !isopenturf(T))
			continue
		var/d = get_dist(T, PT)
		if(d < best_dist)
			best_dist = d
			best = L
	return best

// Вызывается особым пилоном при своём Destroy: открывает обратный разлом
// на арене босса и возвращает ему уязвимость.
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/end_trial()
	if(!trial_active)
		return
	trial_active = FALSE
	var/turf/site = trial_site
	var/turf/return_turf = trial_pylon_turf
	var/turf/home = boss_home
	trial_site = null
	trial_pylon = null
	trial_pylon_turf = null
	boss_home = null
	// Триальный разлом permanent - снимаем его до возврата, иначе он
	// остаётся на арене и следующая телепортация на его турф запускает
	// цепочку чужих hard_target'ов.
	if(istype(trial_portal) && !QDELETED(trial_portal))
		qdel(trial_portal)
	trial_portal = null
	// Обратный разлом ставим у уничтоженного пилона (точка Б) - игроки
	// возвращаются сразу после его разрушения, без возврата к точке А.
	if(!istype(return_turf) || !isopenturf(return_turf))
		return_turf = site
	// home мог быть стеной/плотным турфом на момент старта - валидируем,
	// иначе обратный разлом телепортирует игроков внутрь геометрии.
	if(!istype(home) || !isopenturf(home))
		home = free_turf_near(home, 4)
	if(istype(return_turf) && isopenturf(return_turf) && istype(home) && isopenturf(home))
		var/obj/effect/portal/R = new /obj/effect/portal/mesa_rift/nihilanth_rift(return_turf)
		if(istype(R))
			R.hard_target = home
			R.hardlinked = FALSE
			playsound(return_turf, 'sound/effects/space_wind.ogg', 90, FALSE, -4)
	visible_message("<span class='boldwarning'>Пилон разрушен! Разлом у его останков ведёт обратно на арену [src]!</span>")
	check_trial_thresholds()

// =============================================================================
// ПРИЗЫВ ФАУНЫ И ПИЛОНОВ
// =============================================================================

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/minion_tick()
	if(QDELETED(src) || stat == DEAD)
		return
	addtimer(CALLBACK(src, PROC_REF(minion_tick)), rand(12, 20) SECONDS)
	if(trial_active || !target || QDELETED(target))
		return
	// Список чистим свипом, а не только сигналом parent_qdeleting: если
	// регистрацию на миньоне перезапишет чужая система, кап минионов
	// навсегда встанет на мёртвых рефах.
	for(var/mob/living/dead_minion as anything in alive_minions.Copy())
		if(QDELETED(dead_minion) || dead_minion.stat == DEAD)
			alive_minions -= dead_minion
	if(prob(60))
		spawn_xen_fauna()
	else
		spawn_aegis_pylon()

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/spawn_xen_fauna()
	var/spawned = 0
	for(var/i in 1 to 3)
		if(alive_minions.len >= max_minions)
			break
		var/turf/T = free_turf_near(src)
		if(!istype(T))
			continue
		var/minion_type = pick(minion_types)
		var/mob/living/simple_animal/hostile/M = new minion_type(T)
		if(QDELETED(M))
			continue
		// Copy(): общий list с боссом - любая правка фракции миньона
		// (мозг, скрипты) портила бы faction босса и проверки плети/барьера.
		M.faction = faction.Copy()
		if(isliving(target))
			M.GiveTarget(target)
		alive_minions += M
		RegisterSignal(M, COMSIG_PARENT_QDELETING, PROC_REF(remove_minion), override = TRUE)
		spawned++
	if(spawned)
		visible_message("<span class='danger'>[src] рвёт пространство - из разломов выходят заражённые!</span>")
		playsound(get_turf(src), 'sound/magic/blink.ogg', 80, FALSE)

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/spawn_aegis_pylon()
	// Кап на живые спайры: иначе каждый тик добавлял новый плотный
	// anchored-пилон и за долгий бой арена зарастала структурами.
	for(var/obj/structure/xen_pylon/nihilanth_add/P as anything in spawned_add_pylons.Copy())
		if(QDELETED(P))
			spawned_add_pylons -= P
	if(spawned_add_pylons.len >= max_add_pylons)
		return
	var/turf/T = free_turf_near(src, 5)
	if(!istype(T))
		return
	var/obj/structure/xen_pylon/nihilanth_add/new_pylon = new /obj/structure/xen_pylon/nihilanth_add(T)
	if(!istype(new_pylon) || QDELETED(new_pylon))
		return
	spawned_add_pylons += new_pylon
	visible_message("<span class='warning'>[src] активирует ксено-пилон - его поле окутывает союзников щитом!</span>")
	playsound(T, 'sound/magic/lightningbolt.ogg', 80, FALSE)

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/remove_minion(datum/source, forced)
	alive_minions -= source

// Тот же фильтр, что в free_turf_near: открытый турф, но не хасма/космос
// и не плотный - isopenturf() их пропускает, а стоять на них нельзя.
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/valid_rift_turf(turf/T)
	return istype(T) && istype(T, /turf/open) && !istype(T, /turf/open/chasm) && !istype(T, /turf/open/space) && !T.density

// На турфе уже стоит портал - Move() нового портала вернёт FALSE, и объект
// останется без лока (невидимый «фантом»).
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/turf_has_portal(turf/T)
	for(var/atom/movable/AM in T)
		if(istype(AM, /obj/effect/portal) && !QDELETED(AM))
			return TRUE
	return FALSE

// Тот же фильтр, что у free_turf_near, но исключает турф под самим мобом
// и турфы с уже стоящим порталом: разлом не должен вставать под боссом
// или накладываться на чужой.
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/rift_turf_near(atom/center, range = 4)
	if(!center || QDELETED(center))
		return null
	var/turf/CT = get_turf(center)
	if(!istype(CT))
		return null
	var/list/turfs = list()
	for(var/turf/T in view(range, CT))
		if(T == CT || T.z != CT.z)
			continue
		if(!valid_rift_turf(T) || turf_has_portal(T))
			continue
		turfs += T
	return pick(turfs)

// Свободный открытый турф рядом с мобом (не космос/бездна, не сквозь стену).
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/free_turf_near(atom/center, range = 4)
	if(!center || QDELETED(center))
		return null
	var/turf/CT = get_turf(center)
	if(!istype(CT))
		return null
	var/list/turfs = list()
	for(var/turf/T in view(range, CT))
		if(T == CT || T.z != CT.z)
			continue
		if(!istype(T, /turf/open) || istype(T, /turf/open/chasm) || istype(T, /turf/open/space))
			continue
		if(T.density)
			continue
		turfs += T
	return pick(turfs)

// =============================================================================
// РЕПЛИКИ / СМЕРТЬ
// =============================================================================

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/voice_lines()
	var/frac = health / maxHealth
	if(frac <= 0.33)
		return list('modular_bluemoon/sound/creatures/mesa/nihilanth/nihilanth_freeeemmaan01.ogg')
	if(frac <= 0.66)
		return list('modular_bluemoon/sound/creatures/mesa/nihilanth/nihilanth_foryouhewaits01.ogg', 'modular_bluemoon/sound/creatures/mesa/nihilanth/nihilanth_deceiveyou01.ogg')
	return list('modular_bluemoon/sound/creatures/mesa/nihilanth/nihilanth_iamthelast01.ogg', 'modular_bluemoon/sound/creatures/mesa/nihilanth/nihilanth_deceiveyou01.ogg')

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/Aggro()
	. = ..()
	// alert_cooldown_time унаследован и изначально null: прямое
	// "alert_cooldown_time <= world.time" на null даёт FALSE и голосовые
	// реплики не играли бы никогда. Отрицание как у родителя blackmesa.
	if(!(world.time <= alert_cooldown_time))
		alert_cooldown_time = world.time + alert_cooldown
		playsound(src, pick(voice_lines()), 80, FALSE)

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/death(gibbed)
	// Точку смерти берём ДО родительского death(): при гибе моб удаляется
	// вместе с привязкой к турфу, и get_turf(src) после ..() возвращал null -
	// без boss_home (триала не было) spawn_death_portals просто выходил,
	// и разломов на выход не появлялось.
	var/turf/death_turf = get_turf(src)
	mesa_boss_zone_reward(src)
	// Триальный разлом не должен переживать босса - иначе он остаётся
	// на арене и шлёт игроков на точку уже пройденного испытания.
	if(istype(trial_portal) && !QDELETED(trial_portal))
		qdel(trial_portal)
	trial_portal = null
	// Активная плеть не должна бить послемортально - whip_spin сам
	// выходит по can_attack_now(), но останавливаем её сразу.
	stop_whip()
	stop_spiral()
	. = ..()
	spawn_death_portals(death_turf)
	// Босс не оставляет труп: добиваем гибом (gib() сам вызовет death(1)
	// только если stat ещё не DEAD - здесь он уже DEAD, рекурсии нет).
	if(!gibbed)
		gib()

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/Destroy()
	if(istype(trial_portal) && !QDELETED(trial_portal))
		qdel(trial_portal)
	trial_portal = null
	// Плеть гасим сразу: whip_spin сам заметит смерть/удаление босса
	// на ближайшей проверке в цикле, но до тех пор он бил бы мобов.
	stop_whip()
	stop_spiral()
	// Босс удалён посреди испытания без death() (рестарт/админка): игроки
	// на точке испытания иначе останутся без обратного разлома - end_trial()
	// уже не вызовется. Ставим разлом у турфа пилона обратно на арену.
	if(trial_active)
		var/turf/rt = trial_pylon_turf
		var/turf/hm = boss_home
		if(!istype(rt) || !isopenturf(rt))
			rt = trial_site
		if(istype(hm) && !isopenturf(hm))
			hm = free_turf_near(hm, 4)
		if(istype(rt) && isopenturf(rt) && istype(hm) && isopenturf(hm))
			var/obj/effect/portal/R = new /obj/effect/portal/mesa_rift/nihilanth_rift(rt)
			if(istype(R))
				R.hard_target = hm
				R.hardlinked = FALSE
				// Разлом поставлен: помечаем испытание пилона отработанным,
				// иначе его Destroy() позже увидит was_trial и наставит
				// второй такой же обратный разлом на том же турфе. Если
				// портал не встал - не трогаем: fallback пилона ещё может
				// спасти игроков.
				if(istype(trial_pylon) && !QDELETED(trial_pylon))
					trial_pylon.trial_active = FALSE
	return ..()

// Два односторонних разлома под трупом: один к выходу из комплекса
// (лендмарк nihilanth_exit), второй - в другую часть комплекса
// (лендмарк nihilanth_complex). Обратного пути нет.
/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/spawn_death_portals(turf/death_turf = null)
	var/turf/T = death_turf
	if(!istype(T))
		T = get_turf(src)
	if(!istype(T))
		T = boss_home
	if(!istype(T))
		return
	var/list/used_turfs = list()
	spawn_death_portal(T, /obj/effect/landmark/awaymission/blackmesa/nihilanth_exit, used_turfs)
	spawn_death_portal(T, /obj/effect/landmark/awaymission/blackmesa/nihilanth_complex, used_turfs)

/mob/living/simple_animal/hostile/blackmesa/xen/nihilanth/proc/spawn_death_portal(turf/near_turf, landmark_type, list/used_turfs)
	var/turf/dest = null
	for(var/obj/effect/landmark/L in GLOB.landmarks_list)
		if(istype(L, landmark_type))
			var/turf/DT = get_turf(L)
			if(istype(DT))
				dest = DT
				break
	if(!istype(dest))
		log_world("[src] spawn_death_portal: landmark [landmark_type] not found in GLOB.landmarks_list")
		visible_message("<span class='warning'>Разлом не смог стабилизироваться - точка назначения не найдена.</span>")
		return
	if(!valid_rift_turf(dest))
		dest = free_turf_near(dest, 4)
	if(!valid_rift_turf(dest))
		log_world("[src] spawn_death_portal: landmark [landmark_type] has no open destination turf")
		visible_message("<span class='warning'>Разлом не смог стабилизироваться - точка назначения недоступна.</span>")
		return
	// Кандидаты на установку: сначала турф под трупом, затем случайные
	// рядом. Турфы с уже стоящим порталом пропускаем - Move() портала
	// вернёт FALSE, и разлом «родится» невидимым объектом без привязки.
	var/list/candidates = list()
	var/turf/T = near_turf
	if(istype(T) && !(T in used_turfs) && valid_rift_turf(T))
		// Труп может быть плотным - портал под ним будет недостижим.
		var/blocked = FALSE
		for(var/atom/movable/AM in T)
			if(AM.density)
				blocked = TRUE
				break
		if(!blocked && !turf_has_portal(T))
			candidates += T
	for(var/attempt in 1 to 12)
		if(candidates.len >= 4)
			break
		var/turf/cand = free_turf_near(near_turf, 3)
		if(!istype(cand) || (cand in used_turfs) || (cand in candidates) || !valid_rift_turf(cand) || turf_has_portal(cand))
			continue
		candidates += cand
	var/portal_type = /obj/effect/portal/mesa_rift/nihilanth_rift
	if(landmark_type == /obj/effect/landmark/awaymission/blackmesa/nihilanth_exit)
		portal_type = /obj/effect/portal/mesa_rift/nihilanth_rift/exit
	else if(landmark_type == /obj/effect/landmark/awaymission/blackmesa/nihilanth_complex)
		portal_type = /obj/effect/portal/mesa_rift/nihilanth_rift/complex
	var/obj/effect/portal/P = null
	for(var/turf/cand in candidates)
		var/obj/effect/portal/try_P = new portal_type(cand)
		// new на турф с уже стоящим порталом не падает, а оставляет объект
		// без лока - проверяем, что портал реально встал на кандидат.
		if(istype(try_P) && get_turf(try_P) == cand)
			P = try_P
			T = cand
			break
		if(istype(try_P))
			qdel(try_P)
	if(!istype(P))
		log_world("[src] spawn_death_portal: no placeable turf near [near_turf] for [landmark_type]")
		return
	used_turfs += T
	P.hard_target = dest
	P.hardlinked = FALSE
	playsound(T, 'sound/effects/space_wind.ogg', 90, FALSE, -4)

// =============================================================================
// СНАРЯДЫ НИХИЛАНТА
// =============================================================================

// "nihilanth blast" - бывший "xen blast" (копия benrey-метеорита: тот же
// урон/иконка), но без нокдауна - попадание лишь швыряет цель в сторону.
// У benrey свой снаряд "deadly mesa sweet voice" с knockdown - не тронут.
/obj/item/projectile/bullet/shotgun_meteorslug/nihilanth_blast
	name = "nihilanth blast"
	desc = "Сгусток концентрированной энергии Зена."
	knockdown = 0
	// Залп проходит сквозь барьер арены и кристаллы-питатели - они
	// плотные, но помечены PASSNIHILANTH именно для снарядов босса.
	pass_flags = PASSTABLE | PASSNIHILANTH

// "xen shock" - разряд на манер удара xen shockplant: при попадании
// tesla_zap прыгает на несколько целей вокруг точки удара.
/obj/item/projectile/energy/tesla/xen_shock
	name = "xen shock"
	desc = "Заряд чистой энергии Зена, перескакивающий между целями."
	power = 30000
	pass_flags = PASSTABLE | PASSNIHILANTH
	zap_range = 6
	zap_flags = ZAP_MOB_DAMAGE | ZAP_OBJ_DAMAGE | ZAP_MOB_STUN
