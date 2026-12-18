#define DANCE_GRASP_STAMINA 10
#define DANCE_BLADE_LIFESTEAL 3
#define DANCE_BLADE_CHAIN 3
#define DANCE_TRAIL_TIME (0.6 SECONDS)
#define DANCE_TRAIL_ALPHA 170
#define DANCE_TRAIL_DRIFT 12
#define DANCE_LEAD_CAPTURE "dance_lead"
#define DANCE_INVITE_CAPTURE "dance_invite"

/datum/eldritch_knowledge/dance_grasp
	name = "Хватка в долю"
	summary = "Хватка крадёт у врага 10 выносливости, в долю - 20, и отдаёт её вам; открывает Танго."
	details = list(
		"Танго: доля 0,75 с, удары в долю +6 ушибов, акцент валит цель на 1,5 секунды, фигура - выпад с 2 клеток.",
		"Номер «Па-де-де»: квадрат Вальса, связка в Танго и очо - ведомый 3 с ваш партнёр, цель охоты 6 с, сердце уведёт её.",
		"Стиль меняет клик по барабану справа; смена в сильную долю - связка.",
	)
	role = HERETIC_ROLE_GRASP
	gain_text = "Я взял чужую руку, и её сила перешла ко мне вместе с ритмом."
	cost = 1
	route = PATH_DANCE

/datum/eldritch_knowledge/dance_grasp/on_gain(mob/user)
	. = ..()
	heretic_dance_style_unlocked(user, HERETIC_DANCE_STYLE_TANGO)

/datum/eldritch_knowledge/dance_grasp/on_mansus_grasp(atom/target, mob/user, proximity_flag, click_parameters)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_dance/dance = heretic?.get_knowledge(/datum/eldritch_knowledge/base_dance)
	if(!proximity_flag || user.a_intent == INTENT_HELP || !dance?.can_use(user) || !isliving(target) || !user.Adjacent(target) || !heretic_can_affect(user, target, chargecost = 0))
		return FALSE
	var/mob/living/victim = target
	var/stolen = dance.timing(user) == HERETIC_DANCE_MISS ? DANCE_GRASP_STAMINA : DANCE_GRASP_STAMINA * 2
	victim.adjustStaminaLoss(stolen)
	var/mob/living/living_user = user
	living_user.adjustStaminaLoss(-stolen)
	return TRUE

/datum/eldritch_knowledge/spell/dance_invite
	name = "Приглашение"
	summary = "Заражённый человек, который слышит музыку, против воли идёт к вам шаг в долю."
	details = list(
		"Вальс, Тарантелла и Канкан: из 7 клеток, до 8 долей, по пути в обход стен.",
		"Танго: через 2 доли цель из 3 клеток одним рывком оказывается рядом и падает на секунду.",
		"Пляска смерти: из 12 клеток, медленно, до 10 долей.",
		"Дошедший 6 секунд замирает вашим партнёром: живое сердце уведёт цель охоты в изнанку, Вальс поведёт за собой.",
		"Срывают: схватить, повалить, пристегнуть, растолкать за 2 секунды, заглушки, нулевой жезл, святая вода.",
		"Сорвалось на первой доле - перезарядка возвращается. Перезарядка 45 секунд.",
	)
	role = HERETIC_ROLE_CAPTURE
	gain_text = "Я не звал их. Я только начал играть, и они пришли сами."
	cost = 1
	route = PATH_DANCE
	spell_to_add = /obj/effect/proc_holder/spell/pointed/heretic_dance/invite

/datum/eldritch_knowledge/dance_mark
	name = "Метка пляски"
	summary = "Хватка ставит метку; удар шпилькой взрывает её двойным акцентом текущего стиля и даёт 1 Такт."
	details = list(
		"Двойной акцент работает в любую долю: Вальс переставляет и путает цель, Танго валит на 2,5 секунды.",
		"Тарантелла взрывает тарантизм вдвое сильнее, Канкан отбрасывает на 3 клетки, Пляска смерти бьёт колоколом дважды.",
	)
	role = HERETIC_ROLE_MARK
	gain_text = "Каждый, кого я коснулся, теперь должен мне танец."
	cost = 2
	route = PATH_DANCE

/datum/eldritch_knowledge/dance_mark/on_mansus_grasp(atom/target, mob/user, proximity_flag, click_parameters)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_dance/dance = heretic?.get_knowledge(/datum/eldritch_knowledge/base_dance)
	if(!proximity_flag || user.a_intent == INTENT_HELP || !dance?.can_use(user) || !isliving(target) || !user.Adjacent(target) || !heretic_can_affect(user, target, chargecost = 0))
		return FALSE
	var/mob/living/victim = target
	victim.apply_status_effect(/datum/status_effect/eldritch/dance)
	return TRUE

/datum/status_effect/eldritch/dance
	id = "dance_mark"
	mark_name = "Метка пляски"
	mark_alert_state = "sigil_dance"
	effect_sprite_icon = 'modular_bluemoon/icons/obj/heretic_dance_marks.dmi'
	effect_sprite = "dance_mark"
	detonation_sound = 'modular_bluemoon/sound/heretic/dance_cast.ogg'

/datum/eldritch_knowledge/spell/dance_drum
	name = "Барабан из кожи"
	summary = "Кожа и сердце дают барабан: раз в 4 доли он бьёт акцентом стиля по заражённым рядом; открывает Тарантеллу."
	details = list(
		"Кнопка «Ударить в барабан» бьёт из руки или кармана; удар в долю не даёт Такту таять, вне доли - лишь 5 выносливости.",
		"Заражённые в 7 клетках, которые слышат, получают ослабленный акцент, а вы 3 секунды видите их сердца сквозь стены.",
		"Тарантелла: доля 0,5 с, самый трудный темп; точные действия лечат 2, удары в долю копят тарантизм.",
		"Стак отнимает 4 выносливости в сильную долю; пять стаков срывают цель в пляску на 3 секунды. Фигура - 4 точных удара.",
		"Номер «Танго смерти»: очо, связка в Тарантеллу и 4 точных укуса - 6 секунд пляски и взрыв тарантизма на 32 ушиба.",
		"Попурри: три разных стиля связками за 20 секунд боя - вход каждого стиля срабатывает вдвойне.",
	)
	role = HERETIC_ROLE_RELIC
	ritual_hint = "Кожу даёт кожевенный станок или шкура животного; сердце - любое извлечённое сердце."
	gain_text = "Кожа помнила каждый удар сердца, которое под ней билось. Теперь она помнит мои."
	cost = 1
	route = PATH_DANCE
	spell_to_add = /obj/effect/proc_holder/spell/self/heretic_dance/drum
	required_atoms = list(/obj/item/stack/sheet/leather, /obj/item/organ/heart)
	result_atoms = list(/obj/item/heretic_path_relic/dance)

/datum/eldritch_knowledge/spell/dance_drum/on_gain(mob/user)
	. = ..()
	heretic_dance_style_unlocked(user, HERETIC_DANCE_STYLE_TARANTELLA)

/datum/eldritch_knowledge/spell/dance_drum/recipe_snowflake_check(list/atoms, loc, list/selected_atoms, mob/living/user)
	return new_path_relic_available()

/datum/eldritch_knowledge/spell/dance_drum/on_finished_recipe(mob/living/user, list/atoms, loc)
	return make_new_path_relic(user, get_turf(loc), /obj/item/heretic_path_relic/dance)

/datum/eldritch_knowledge/dance_blade_upgrade
	name = "Шпилька в доле"
	summary = "Удары шпилькой в долю лечат 3, а третий подряд удар в долю по одной цели сразу взрывает на ней метку."
	details = list(
		"Серия рвётся от удара мимо доли или по другой цели.",
		"Метка от серии взрывается тем же третьим ударом: двойной акцент стиля, как у Метки пляски.",
		"Солист вместо метки делает финт стиля: разворот, выбитый предмет, 3 яда, пинок на 2 клетки или 2 доли в трясине.",
	)
	role = HERETIC_ROLE_ATTACK
	gain_text = "Сталь научилась ждать сильной доли."
	cost = 2
	route = PATH_DANCE
	var/datum/weakref/chain_target
	var/chain = 0

/datum/eldritch_knowledge/dance_blade_upgrade/on_eldritch_blade_damage(mob/living/target, mob/living/user, strike_damage)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_dance/dance = heretic?.get_knowledge(/datum/eldritch_knowledge/base_dance)
	if(!dance?.can_use(user))
		return
	var/accuracy = dance.pending_at == world.time ? dance.pending_accuracy : dance.timing(user)
	if(accuracy == HERETIC_DANCE_MISS)
		chain = 0
		chain_target = null
		return
	heretic_heal_pool(user, DANCE_BLADE_LIFESTEAL)
	if(chain_target?.resolve() != target)
		chain_target = WEAKREF(target)
		chain = 0
	if(++chain >= DANCE_BLADE_CHAIN)
		chain = 0
		if(dance.subpath_is(HERETIC_SUBPATH_DANCE_SOLOIST))
			dance.solo_finisher(user, target)
		else if(!target.has_status_effect(/datum/status_effect/eldritch/dance))
			target.apply_status_effect(/datum/status_effect/eldritch/dance)

/datum/eldritch_knowledge/spell/dance_masquerade
	name = "Маскарад"
	summary = "6 секунд вы и до 4 заражённых в 7 клетках - одинаковые танцоры в масках; открывает Канкан."
	details = list(
		"Имена скрыты, заражённые под масками переминаются каждую долю; вы вырываетесь из хватки и быстрее.",
		"Попадание разбивает маску того, в кого попали; работает и в чужой хватке. В сильную долю маскарад длится 8 секунд.",
		"Канкан: доля 0,6 с, столы вас не задерживают, акцент отбрасывает на 2 клетки.",
		"Фигура Канкана - два шага вперёд и два назад: ленты слепят всех в 2 клетках, а вы проходите 3 клетки сквозь толпу.",
		"В Болеро каждая маска - сперва заражённых, потом ваша - принимает на себя один выстрел в вас. Перезарядка 60 секунд.",
		"Маскарадник: перезарядка 45 секунд, до 5 заражённых, и маски ловят выстрелы и без Болеро.",
	)
	role = HERETIC_ROLE_ESCAPE
	gain_text = "На балу у всех одно лицо. Попробуй найди среди них того, кто пришёл с ножом."
	cost = 1
	route = PATH_DANCE
	spell_to_add = /obj/effect/proc_holder/spell/self/heretic_dance/masquerade

/datum/eldritch_knowledge/spell/dance_masquerade/on_gain(mob/user)
	. = ..()
	heretic_dance_style_unlocked(user, HERETIC_DANCE_STYLE_CANCAN)

/datum/eldritch_knowledge/dance_heart
	name = "Сердце не останавливается"
	summary = "Сердце не встаёт, Такт тает медленнее, с 4 Такта вы быстрее встаёте; открывает Амплуа."
	details = list(
		"Остановка сердца вам не грозит.",
		"Уровни: Такт тает раз в 1,5 / 2 / 3 секунды, сбивание с ног короче на 25 / 40 / 50%.",
		"Амплуа выбирается кнопкой «Выбрать амплуа» один раз и до конца раунда.",
		"Солист: удар шпилькой в долю, если в 5 клетках не видно других врагов, на 3 сильнее, серия из 3 таких даёт финт стиля.",
		"Маскарадник: Маскарад раз в 45 секунд на 5 заражённых, маски ловят выстрелы в вас и без Болеро.",
		"Балетмейстер: 7 схем по 2 заражения; в бою шаг на свою схему сразу исполняет её фигуру, схема тратится.",
	)
	role = HERETIC_ROLE_PASSIVE
	gain_text = "Оно билось, пока играла музыка. А музыка не кончится никогда."
	cost = 2
	route = PATH_DANCE
	passive_values = list(1.5 SECONDS, 2 SECONDS, 3 SECONDS)
	passive_desc = "Такт тает раз в 1,5 / 2 / 3 секунды; сбивание с ног с 4 Такта короче на 25 / 40 / 50%."
	var/mob/living/heart_body
	var/reentry = FALSE

/datum/eldritch_knowledge/dance_heart/on_body_gain(mob/living/user)
	if(heart_body == user)
		return
	on_body_lose(heart_body)
	heart_body = user
	ADD_TRAIT(user, TRAIT_STABLEHEART, REF(src))
	RegisterSignal(user, COMSIG_LIVING_STATUS_KNOCKDOWN, PROC_REF(shorten_knockdown))

/datum/eldritch_knowledge/dance_heart/on_body_lose(mob/living/user)
	if(!heart_body)
		return
	REMOVE_TRAIT(heart_body, TRAIT_STABLEHEART, REF(src))
	UnregisterSignal(heart_body, COMSIG_LIVING_STATUS_KNOCKDOWN)
	heart_body = null

/datum/eldritch_knowledge/dance_heart/on_lose(mob/user)
	on_body_lose(heart_body)
	return ..()

/datum/eldritch_knowledge/dance_heart/Destroy()
	on_body_lose(heart_body)
	return ..()

/datum/eldritch_knowledge/dance_heart/proc/knockdown_share()
	return list(0.75, 0.6, 0.5)[clamp(passive_level, 1, 3)]

/datum/eldritch_knowledge/dance_heart/proc/shorten_knockdown(datum/source, amount, updating, ignore_canstun)
	SIGNAL_HANDLER
	var/datum/antagonist/heretic/heretic = IS_HERETIC(heart_body)
	var/datum/eldritch_knowledge/base_dance/dance = heretic?.get_knowledge(/datum/eldritch_knowledge/base_dance)
	if(reentry || amount <= 0 || !dance || dance.combat_resource < HERETIC_DANCE_PASSIVE_TAKT)
		return NONE
	reentry = TRUE
	heart_body.Knockdown(amount * knockdown_share(), updating, ignore_canstun)
	reentry = FALSE
	return COMPONENT_NO_STUN

/datum/eldritch_knowledge/spell/dance_bell
	name = "Пляска смерти"
	summary = "Колокол за 4 Такта: враги в 3 клетках 5 секунд повторяют ваши шаги и выматываются; открывает стиль."
	details = list(
		"Лежачих, сидящих, пристёгнутых, схваченных, глухих, в заглушках и с защитой от магии хоровод не берёт.",
		"Хоровод отнимает не больше 42 выносливости; лечь, сесть или схватить втянутого - танец отпустит. Перезарядка 40 секунд.",
		"Стиль Пляска смерти: доля 1,2 с, заражённые видят вместо вас скелет, враги в 5 клетках вязнут на каждой доле.",
		"Акцент - колокол: каждый заражённый в 7 клетках делает шаг к вам; фигура - 4 шага прямо, хоровод на 3 секунды.",
		"Номер «Пляска мертвецов»: линия Канкана, связка в Пляску смерти и процессия - хоровод до 6 врагов из 4 клеток на 6 с.",
		"Номер «Исчезновение»: процессия, связка в Канкан и линия - рывок на 6 клеток, маска на 4 секунды и скорость.",
	)
	role = HERETIC_ROLE_ATTACK
	gain_text = "Колокол ударил один раз, и все, кто его слышал, взялись за руки."
	cost = 2
	sacs_needed = HERETIC_PENULTIMATE_SACRIFICES
	route = PATH_DANCE
	spell_to_add = /obj/effect/proc_holder/spell/self/heretic_dance/bell

/datum/eldritch_knowledge/spell/dance_bell/on_gain(mob/user)
	. = ..()
	heretic_dance_style_unlocked(user, HERETIC_DANCE_STYLE_MACABRE)

/datum/heretic_dance_style/tango
	unlock = /datum/eldritch_knowledge/dance_grasp

/datum/heretic_dance_style/tarantella
	unlock = /datum/eldritch_knowledge/spell/dance_drum

/datum/heretic_dance_style/cancan
	unlock = /datum/eldritch_knowledge/spell/dance_masquerade

/datum/heretic_dance_style/macabre
	unlock = /datum/eldritch_knowledge/spell/dance_bell

/datum/eldritch_knowledge/base_dance/proc/invite_block_reason(mob/living/user, atom/target)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/required = heretic?.get_knowledge(/datum/eldritch_knowledge/spell/dance_invite)
	if(!can_use(user) || QDELETED(required))
		return "Способность недоступна вашему пути или текущему телу."
	var/reason = heretic_capture_block_reason(user, target, DANCE_INVITE_CAPTURE)
	if(reason)
		return reason
	var/mob/living/victim = target
	var/datum/status_effect/heretic_dance_earworm/earworm = victim.has_status_effect(/datum/status_effect/heretic_dance_earworm)
	if(earworm?.dance_ref?.resolve() != src)
		return "[victim] не слышит вашей мелодии: сначала коснитесь человека Хваткой или заведите его на схему шагов. Над заражёнными видна нота."
	if(!heretic_dance_can_hear(victim))
		return "[victim] не слышит музыку: глухота или наушники-заглушки."
	if(victim.has_status_effect(/datum/status_effect/heretic_dance/invited) || victim.has_status_effect(/datum/status_effect/heretic_dance/partner))
		return "[victim] уже танцует с вами."
	var/range = invite_range()
	if(!isturf(victim.loc) || victim.z != user.z || get_dist(user, victim) > range)
		var/datum/heretic_dance_style/style = current_style()
		return "В стиле «[style.name]» Приглашение зовёт [invite_reach_text()]: цель должна стоять на полу не дальше [range] клеток."
	return null

/// Почему Приглашению сейчас некого звать: ни одного заражённого в радиусе стиля.
/datum/eldritch_knowledge/base_dance/proc/invite_idle_reason(mob/living/user)
	if(!length(earworms))
		return "Заражённых вашей мелодией нет: коснитесь человека Хваткой Мансуса или заведите его на схему шагов."
	var/range = invite_range()
	for(var/datum/status_effect/heretic_dance_earworm/earworm as anything in earworms)
		if(earworm.owner.z == user.z && get_dist(earworm.owner, user) <= range)
			return null
	var/datum/heretic_dance_style/style = current_style()
	return "Ближе [range] клеток нет заражённых: в стиле «[style.name]» Приглашение зовёт [invite_reach_text()]. Заражённых видно по ноте над головой; их [length(earworms)] из [HERETIC_DANCE_EARWORM_LIMIT]."

/datum/eldritch_knowledge/base_dance/proc/invite_range(id = style_id)
	switch(id)
		if(HERETIC_DANCE_STYLE_TANGO)
			return HERETIC_DANCE_INVITE_TANGO_RANGE
		if(HERETIC_DANCE_STYLE_MACABRE)
			return HERETIC_DANCE_INVITE_MACABRE_RANGE
	return HERETIC_DANCE_INVITE_RANGE

/// Дальность Приглашения в стиле словами: она зависит от танца.
/datum/eldritch_knowledge/base_dance/proc/invite_reach_text(id = style_id)
	switch(id)
		if(HERETIC_DANCE_STYLE_TANGO)
			return "одним рывком из [HERETIC_DANCE_INVITE_TANGO_RANGE] клеток"
		if(HERETIC_DANCE_STYLE_MACABRE)
			return "медленно из [HERETIC_DANCE_INVITE_MACABRE_RANGE] клеток"
	return "из [HERETIC_DANCE_INVITE_RANGE] клеток"

/datum/eldritch_knowledge/base_dance/proc/invite(mob/living/user, mob/living/victim)
	dance_failure = invite_block_reason(user, victim)
	if(dance_failure)
		return FALSE
	last_combat_at = world.time
	if(!victim.apply_status_effect(/datum/status_effect/heretic_dance/invited, src, style_id))
		dance_failure = "Мелодия не подхватила [victim]."
		return FALSE
	to_chat(user, span_eldritch("Вы приглашаете [victim] на танец. Ждите: со следующей доли цель пойдёт к вам."))
	return TRUE

/// Кого подхватит квадрат Вальса: последний, по кому вы ударили, затем партнёр, затем любой сосед.
/datum/eldritch_knowledge/base_dance/proc/lead_candidate(mob/living/user)
	var/mob/living/preferred = last_struck?.resolve()
	var/mob/living/choice
	for(var/mob/living/carbon/candidate in orange(1, user))
		if(!heretic_dance_can_sway(user, candidate) || heretic_capture_block_reason(user, candidate, DANCE_LEAD_CAPTURE))
			continue
		if(candidate == preferred)
			return candidate
		if(!choice || candidate.has_status_effect(/datum/status_effect/heretic_dance/partner))
			choice = candidate
	return choice

/// Фигура Вальса: соседний враг 4 секунды повторяет ваши шаги.
/datum/eldritch_knowledge/base_dance/proc/start_lead(mob/living/user)
	var/mob/living/partner = lead_candidate(user)
	if(!partner)
		return FALSE
	if(!partner.apply_status_effect(/datum/status_effect/heretic_dance/lead, src))
		return FALSE
	partner.remove_status_effect(/datum/status_effect/heretic_dance/partner)
	partner.visible_message(span_danger("[user] подхватывает [partner] в вальс, и [partner] кружится следом, шаг в шаг!"), span_userdanger("Вас подхватили в вальс: вы повторяете каждый шаг партнёра!"))
	partner.balloon_alert(partner, "пусть вас растолкают или схватят")
	log_combat(user, partner, "ведёт в вальсе")
	return TRUE

/// Фигура Канкана: ленты слепят соседей, еретик рывком проходит сквозь толпу.
/datum/eldritch_knowledge/base_dance/proc/cancan_dash(mob/living/user, distance = 3)
	for(var/mob/living/carbon/victim in orange(2, user))
		if(heretic_can_affect(user, victim, chargecost = 0, notify = FALSE))
			victim.blur_eyes(4)
			victim.confused = max(victim.confused, 2)
	new /obj/effect/temp_visual/heretic_dance/confetti(get_turf(user))
	user.pulledby?.stop_pulling()
	var/datum/heretic_dance_style/style = current_style()
	for(var/step_index in 1 to distance)
		var/turf/next = get_step(user, user.dir)
		if(!next || isgroundlessturf(next) || !heretic_tile_passable(next) || !heretic_step_open(get_turf(user), next))
			break
		heretic_dance_trail(user, get_turf(user), user.dir, style.color)
		user.forceMove(next)
	return TRUE

/// Шлейф рывка в цвете стиля: копия танцора тает, уплывая вслед за ним.
/proc/heretic_dance_trail(mob/living/dancer, turf/from, direction, ink)
	var/obj/effect/temp_visual/heretic_vfx/ghost/trail = heretic_vfx_ghost(dancer, from, heretic_vfx_ink_tint(ink), DANCE_TRAIL_TIME, TRUE)
	if(!trail)
		return null
	trail.alpha = trail.model_share(DANCE_TRAIL_ALPHA)
	var/drift_x = ((direction & EAST) ? 1 : (direction & WEST) ? -1 : 0) * DANCE_TRAIL_DRIFT
	var/drift_y = ((direction & NORTH) ? 1 : (direction & SOUTH) ? -1 : 0) * DANCE_TRAIL_DRIFT
	animate(trail, pixel_x = trail.pixel_x + drift_x, pixel_y = trail.pixel_y + drift_y, alpha = 0, time = DANCE_TRAIL_TIME, easing = SINE_EASING | EASE_IN)
	return trail

/datum/eldritch_knowledge/base_dance/proc/start_horovod(mob/living/user, time, limit, range)
	var/count = 0
	for(var/mob/living/carbon/victim in range(range, user))
		if(count >= limit)
			break
		if(!heretic_edge_line_clear(user, victim))
			continue
		if(victim.has_status_effect(/datum/status_effect/heretic_dance_horovod_rest) || victim.has_status_effect(/datum/status_effect/heretic_dance/horovod))
			continue
		if(!heretic_dance_can_sway(user, victim))
			continue
		if(victim.apply_status_effect(/datum/status_effect/heretic_dance/horovod, src, time, count < HERETIC_DANCE_HOROVOD_VOICES))
			count++
			log_combat(user, victim, "втягивает в хоровод")
	if(count)
		new /obj/effect/temp_visual/heretic_dance/horovod(get_turf(user), user, time)
	return count > 0

/datum/eldritch_knowledge/base_dance/proc/horovod_failure_reason(mob/living/user, range)
	for(var/mob/living/carbon/victim in range(range, user))
		if(victim != user && victim.has_status_effect(/datum/status_effect/heretic_dance_horovod_rest) && heretic_edge_line_clear(user, victim))
			return "Прошлый хоровод отпустил [victim] меньше [DisplayTimeText(HERETIC_DANCE_HOROVOD_REST)] назад: новый пока не возьмёт."
	return "Рядом нет никого, кого хоровод мог бы подхватить: лежачие, схваченные и глухие не пляшут."

/datum/eldritch_knowledge/base_dance/proc/toll_bell(mob/living/user, steps = 1)
	new /obj/effect/temp_visual/heretic_dance/bell(get_turf(user))
	playsound(user, HERETIC_DANCE_BELL_SOUND, 70, FALSE)
	for(var/datum/status_effect/heretic_dance_earworm/earworm as anything in earworms)
		var/mob/living/victim = earworm.owner
		if(victim.z != user.z || get_dist(victim, user) > HERETIC_DANCE_BELL_RANGE || !heretic_dance_can_sway(user, victim))
			continue
		victim.setDir(get_dir(victim, user))
		heretic_dance_hop(victim, TRUE, TRUE)
		for(var/step_index in 1 to steps)
			heretic_dance_step_toward(victim, user)

/datum/eldritch_knowledge/base_dance/proc/ring_bell(mob/living/user)
	if(!can_use(user))
		return FALSE
	if(combat_resource < HERETIC_DANCE_BELL_COST)
		dance_failure = "Колоколу нужно [HERETIC_DANCE_BELL_COST] Такта, сейчас [combat_resource]."
		return FALSE
	if(!start_horovod(user, HERETIC_DANCE_HOROVOD_TIME, INFINITY, HERETIC_DANCE_HOROVOD_RANGE))
		dance_failure = horovod_failure_reason(user, HERETIC_DANCE_HOROVOD_RANGE)
		return FALSE
	spend_combat_resource(HERETIC_DANCE_BELL_COST)
	passive_held_to_bar = passive_active
	update_passive()
	last_combat_at = world.time
	new /obj/effect/temp_visual/heretic_dance/bell(get_turf(user))
	playsound(user, HERETIC_DANCE_BELL_SOUND, 80, FALSE)
	user.visible_message(span_danger("Где-то бьёт погребальный колокол, и все вокруг [user] берутся за руки в хоровод!"))
	return TRUE

/datum/eldritch_knowledge/base_dance/proc/start_masquerade(mob/living/user)
	if(!can_use(user, ignore_grab = TRUE))
		dance_failure = "Вы не можете действовать: дождитесь конца оглушения и выйдите на пол."
		return FALSE
	if(!QDELETED(masquerade))
		dance_failure = "Маскарад уже идёт."
		return FALSE
	var/accuracy = timing(user)
	var/time = HERETIC_DANCE_MASQUERADE_TIME + (accuracy != HERETIC_DANCE_MISS && last_timing_strong ? 2 SECONDS : 0)
	if(!user.apply_status_effect(/datum/status_effect/heretic_dance/masquerade, src, time))
		dance_failure = "Маски не легли."
		return FALSE
	last_combat_at = world.time
	log_game("[key_name(user)] начинает Маскарад в [AREACOORD(user)].")
	return TRUE

/datum/eldritch_knowledge/base_dance/proc/drum_pulse(mob/living/user)
	var/accuracy = timing(user)
	var/datum/heretic_dance_style/style = current_style()
	playsound(user, pick('modular_bluemoon/sound/heretic/dance/drum_1.ogg', 'modular_bluemoon/sound/heretic/dance/drum_2.ogg', 'modular_bluemoon/sound/heretic/dance/drum_3.ogg'), 70, TRUE)
	new /obj/effect/temp_visual/heretic_dance/ring(get_turf(user), accuracy == HERETIC_DANCE_PERFECT)
	var/list/hearts = list()
	for(var/datum/status_effect/heretic_dance_earworm/earworm as anything in earworms.Copy())
		var/mob/living/victim = earworm.owner
		if(victim.z != user.z || get_dist(victim, user) > HERETIC_DANCE_DRUM_RANGE || !heretic_dance_can_hear(victim) || !heretic_can_affect(user, victim, chargecost = 0, notify = FALSE))
			continue
		hearts += victim
		if(accuracy == HERETIC_DANCE_MISS)
			victim.adjustStaminaLoss(5)
			continue
		style.accent(src, user, victim, 0.5)
	if(accuracy != HERETIC_DANCE_MISS)
		last_combat_at = world.time
		beat_fx(user, accuracy)
	show_heartbeats(user, hearts)
	return TRUE

/datum/eldritch_knowledge/base_dance/proc/show_heartbeats(mob/living/user, list/hearts)
	hide_heartbeats()
	for(var/mob/living/victim as anything in hearts)
		heartbeats += new /atom/movable/screen/heretic_dance_heartbeat(null, user, victim)
	if(length(heartbeats))
		heartbeat_timer = addtimer(CALLBACK(src, PROC_REF(hide_heartbeats)), HERETIC_DANCE_HEARTBEAT_TIME, TIMER_STOPPABLE)

/datum/eldritch_knowledge/base_dance/proc/hide_heartbeats()
	deltimer(heartbeat_timer)
	heartbeat_timer = null
	QDEL_LIST(heartbeats)

/datum/eldritch_knowledge/base_dance/proc/heartbeat_of(mob/living/victim)
	for(var/atom/movable/screen/heretic_dance_heartbeat/heart as anything in heartbeats)
		if(heart.victim_ref?.resolve() == victim)
			return heart
	return null

/// Сердце заражённого на экране еретика: экранный значок не прячется за стенами, а за краем обзора прижимается к краю.
/atom/movable/screen/heretic_dance_heartbeat
	name = "сердцебиение"
	icon = 'modular_bluemoon/icons/obj/heretic_dance_marks.dmi'
	icon_state = "dance_heartbeat"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	animate_movement = NO_STEPS
	var/datum/weakref/viewer_ref
	var/datum/weakref/victim_ref

/atom/movable/screen/heretic_dance_heartbeat/Initialize(mapload, mob/living/viewer, mob/living/victim)
	. = ..(mapload)
	if(QDELETED(viewer) || QDELETED(victim))
		return INITIALIZE_HINT_QDEL
	viewer_ref = WEAKREF(viewer)
	victim_ref = WEAKREF(victim)
	RegisterSignal(viewer, COMSIG_MOVABLE_MOVED, PROC_REF(place))
	RegisterSignal(victim, COMSIG_MOVABLE_MOVED, PROC_REF(place))
	place()
	viewer.client?.screen += src

/atom/movable/screen/heretic_dance_heartbeat/Destroy()
	var/mob/living/viewer = viewer_ref?.resolve()
	var/mob/living/victim = victim_ref?.resolve()
	if(viewer)
		UnregisterSignal(viewer, COMSIG_MOVABLE_MOVED)
		viewer.client?.screen -= src
	if(victim)
		UnregisterSignal(victim, COMSIG_MOVABLE_MOVED)
	viewer_ref = null
	victim_ref = null
	return ..()

/atom/movable/screen/heretic_dance_heartbeat/proc/place()
	SIGNAL_HANDLER
	if(QDELETED(src))
		return
	var/mob/living/viewer = viewer_ref?.resolve()
	var/turf/here = get_turf(viewer)
	var/turf/there = get_turf(victim_ref?.resolve())
	if(!here || !there || here.z != there.z)
		alpha = 0
		return
	alpha = 255
	var/list/view_size = getviewsize(viewer.client?.view || world.view)
	var/reach_x = round((view_size[1] - 1) / 2)
	var/reach_y = round((view_size[2] - 1) / 2)
	var/dx = clamp(there.x - here.x, -reach_x, reach_x)
	var/dy = clamp(there.y - here.y, -reach_y, reach_y)
	var/lift = dy < reach_y ? HERETIC_DANCE_HEARTBEAT_LIFT : 0
	screen_loc = "CENTER[dx < 0 ? "" : "+"][dx],CENTER[dy < 0 ? "" : "+"][dy]:[lift]"

/obj/effect/temp_visual/heretic_dance/horovod
	icon_state = "dance_horovod"
	duration = 5 SECONDS
	var/datum/weakref/leader_ref

/obj/effect/temp_visual/heretic_dance/horovod/Initialize(mapload, mob/living/leader, time)
	if(time)
		duration = time
	. = ..()
	if(!leader)
		return
	leader_ref = WEAKREF(leader)
	RegisterSignal(leader, COMSIG_MOVABLE_MOVED, PROC_REF(follow_leader))

/obj/effect/temp_visual/heretic_dance/horovod/proc/follow_leader(atom/movable/source)
	SIGNAL_HANDLER
	if(QDELETED(src))
		return
	var/turf/place = get_turf(source)
	if(place)
		forceMove(place)

/obj/effect/temp_visual/heretic_dance/horovod/Destroy()
	var/mob/living/leader = leader_ref?.resolve()
	if(leader)
		UnregisterSignal(leader, COMSIG_MOVABLE_MOVED)
	leader_ref = null
	return ..()

/datum/action/spell_action/spell/heretic_dance

/// Подсказка кнопки начинается с того, что меняет текущий танец: дальности Приглашения и секунд перезарядок в долях.
/datum/action/spell_action/spell/heretic_dance/format_tooltip(mob/viewer, base_description)
	. = ..()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(viewer)
	var/datum/eldritch_knowledge/base_dance/dance = heretic?.get_knowledge(/datum/eldritch_knowledge/base_dance)
	if(viewer != owner || !dance)
		return
	var/now
	if(istype(target, /obj/effect/proc_holder/spell/pointed/heretic_dance/invite))
		now = "Приглашение зовёт [dance.invite_reach_text()]"
	else if(istype(target, /obj/effect/proc_holder/spell/self/heretic_dance/drum))
		now = "барабан бьёт раз в [heretic_dance_seconds(HERETIC_DANCE_DRUM_BEATS * dance.beat_ds)] с"
	else if(istype(target, /obj/effect/proc_holder/spell/self/heretic_dance/style))
		now = "доля [heretic_dance_seconds(dance.beat_ds)] с, фигура остывает [heretic_dance_seconds(dance.figure_cooldown_ds())] с, Приглашение [dance.invite_reach_text()]"
	if(!now)
		return
	var/datum/heretic_dance_style/style = dance.current_style()
	. = "<b>Сейчас, [style.name]:</b> [now].<br>[.]"

/obj/effect/proc_holder/spell/self/heretic_dance
	clothes_req = FALSE
	invocation_type = "none"
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_background_icon_state = "bg_ecult"
	base_action = /datum/action/spell_action/spell/heretic_dance

/obj/effect/proc_holder/spell/self/heretic_dance/can_cast(mob/user, skipcharge, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_dance/dance = heretic?.get_knowledge(/datum/eldritch_knowledge/base_dance)
	return ..() && heretic_check(user, dance?.can_use(user, ignore_grab = usable_while_grabbed), silent, "Способность недоступна вашему пути или текущему телу.")

/obj/effect/proc_holder/spell/self/heretic_dance/proc/dance_of(mob/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	return heretic?.get_knowledge(/datum/eldritch_knowledge/base_dance)

/obj/effect/proc_holder/spell/self/heretic_dance/style
	name = "Сменить стиль"
	desc = "Выберите танец из выученных. Смена в сильную долю сохраняет Такт и удваивает следующий акцент, мимо неё стиль вступит со следующей сильной доли; выбор его ещё раз меняет сразу, деля Такт пополам. Ctrl+клик по барабану возвращает прошлый стиль, клавиши стилей - в настройках управления."
	summary = "Выбор танца; в сильную долю - связка, мимо - вступит со следующей сильной доли."
	action_icon_state = "dance_style"
	charge_max = 1 SECONDS
	usable_while_grabbed = TRUE

/obj/effect/proc_holder/spell/self/heretic_dance/style/cast(list/targets, mob/living/user)
	var/datum/eldritch_knowledge/base_dance/dance = dance_of(user)
	if(!dance?.open_style_menu(user))
		revert_cast(user)

/obj/effect/proc_holder/spell/self/heretic_dance/drum
	name = "Ударить в барабан"
	desc = "Ударьте в барабан из кожи, если он у вас в руке, кармане или сумке. Раз в 4 доли: заражённые в 7 клетках получают ослабленный акцент стиля, а вы видите их сердца сквозь стены. Вне доли - только сердцебиение и 5 выносливости."
	summary = "Барабан из руки или кармана: ослабленный акцент стиля по заражённым в 7 клетках."
	action_icon_state = "dance_drum"
	charge_max = 1 SECONDS

/obj/effect/proc_holder/spell/self/heretic_dance/drum/cast(list/targets, mob/living/user)
	var/obj/item/heretic_path_relic/dance/drum = locate() in user.GetAllContents()
	if(!drum)
		heretic_revert_cast(user, "Барабана из кожи нет при вас: положите на руну кожу и извлечённое сердце.")
		return
	if(!drum.beat(user))
		if(drum.refusal)
			heretic_revert_cast(user, drum.refusal)
		else
			revert_cast(user)
		return
	var/datum/eldritch_knowledge/base_dance/dance = dance_of(user)
	// Кнопка остывает на долю раньше барабана: ранний удар в окне доли решает сам барабан.
	charge_max = max(initial(charge_max), (HERETIC_DANCE_DRUM_BEATS - 1) * dance.beat_ds - HERETIC_DANCE_BEAT_WINDOW)

/obj/effect/proc_holder/spell/self/heretic_dance/masquerade
	name = "Маскарад"
	desc = "На 6 секунд вы и до 4 заражённых в 7 клетках выглядите одинаковыми танцорами в масках, имена скрыты. Вы вырываетесь из хватки и становитесь быстрее. Попадание разбивает маску. В сильную долю маскарад длится 8 секунд. В Болеро каждая маска принимает на себя один выстрел в вас. Перезарядка 60 секунд. Маскарадник: перезарядка 45 секунд, до 5 заражённых, маски ловят выстрелы и без Болеро."
	summary = "6 секунд вы и до 4 заражённых - одинаковые танцоры в масках."
	action_icon_state = "dance_masquerade"
	charge_max = HERETIC_DANCE_MASQUERADE_COOLDOWN
	usable_while_grabbed = TRUE

/obj/effect/proc_holder/spell/self/heretic_dance/masquerade/cast(list/targets, mob/living/user)
	var/datum/eldritch_knowledge/base_dance/dance = dance_of(user)
	charge_max = dance?.subpath_is(HERETIC_SUBPATH_DANCE_MASKER) ? HERETIC_DANCE_MASKER_COOLDOWN : initial(charge_max)
	if(!dance?.start_masquerade(user))
		heretic_revert_cast(user, dance?.dance_failure)

/obj/effect/proc_holder/spell/self/heretic_dance/bell
	name = "Колокол"
	desc = "За 4 Такта враги в 3 клетках 5 секунд повторяют каждый ваш шаг и теряют 6 выносливости за шаг, всего не больше 42. Пассивка стиля после звона держится до следующей сильной доли. Лежачих, сидящих, пристёгнутых, схваченных, глухих, в заглушках и под защитой от магии хоровод не берёт. Перезарядка 40 секунд."
	summary = "За 4 Такта враги в 3 клетках 5 секунд повторяют ваши шаги."
	action_icon_state = "dance_bell"
	charge_max = HERETIC_DANCE_BELL_COOLDOWN

/obj/effect/proc_holder/spell/self/heretic_dance/bell/cast(list/targets, mob/living/user)
	var/datum/eldritch_knowledge/base_dance/dance = dance_of(user)
	if(!dance?.ring_bell(user))
		heretic_revert_cast(user, dance?.dance_failure)

/obj/effect/proc_holder/spell/pointed/heretic_dance/invite
	name = "Приглашение"
	desc = "Заражённый человек, который слышит музыку, против воли идёт к вам шаг в долю: в Вальсе, Тарантелле и Канкане из 7 клеток, в Танго одним рывком из 3, в Пляске смерти медленно из 12. Дошедший 6 секунд стоит замерев - ваш партнёр. Схватить, повалить, пристегнуть, растолкать, заглушки, нулевой жезл и святая вода срывают танец. Перезарядка 45 секунд."
	summary = "Заражённый идёт к вам шаг в долю и становится партнёром."
	clothes_req = FALSE
	invocation_type = "none"
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "dance_invite"
	action_background_icon_state = "bg_ecult"
	base_action = /datum/action/spell_action/spell/heretic_dance
	range = HERETIC_DANCE_INVITE_MACABRE_RANGE
	selection_type = "range"
	aim_assist = FALSE
	charge_max = HERETIC_DANCE_INVITE_COOLDOWN
	active_msg = "Укажите заражённого, которого пригласите на танец."
	deactive_msg = "Музыка стихает."

/obj/effect/proc_holder/spell/pointed/heretic_dance/invite/Trigger(mob/user, skip_can_cast = TRUE)
	if(!active && isliving(user))
		var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
		var/datum/eldritch_knowledge/base_dance/dance = heretic?.get_knowledge(/datum/eldritch_knowledge/base_dance)
		var/reason = dance?.invite_idle_reason(user)
		if(reason)
			heretic_check(user, FALSE, FALSE, reason)
			return
	return ..()

/obj/effect/proc_holder/spell/pointed/heretic_dance/invite/can_target(atom/target, mob/user, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_dance/dance = heretic?.get_knowledge(/datum/eldritch_knowledge/base_dance)
	var/reason = dance ? dance.invite_block_reason(user, target) : "Способность недоступна вашему пути."
	return heretic_check(user, !reason, silent, reason, target = target)

/obj/effect/proc_holder/spell/pointed/heretic_dance/invite/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_dance/dance = heretic?.get_knowledge(/datum/eldritch_knowledge/base_dance)
	if(!length(targets) || !isliving(targets[1]) || !dance?.invite(user, targets[1]))
		heretic_revert_cast(user, dance?.dance_failure)

#undef DANCE_GRASP_STAMINA
#undef DANCE_BLADE_LIFESTEAL
#undef DANCE_BLADE_CHAIN
#undef DANCE_TRAIL_TIME
#undef DANCE_TRAIL_ALPHA
#undef DANCE_TRAIL_DRIFT
#undef DANCE_LEAD_CAPTURE
#undef DANCE_INVITE_CAPTURE
