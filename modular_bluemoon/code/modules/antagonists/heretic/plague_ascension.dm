#define HERETIC_PLAGUE_GROWTH_ATTEMPTS 30
#define HERETIC_PLAGUE_GROWTH_TRAINING_RANGE 4
#define HERETIC_PLAGUE_GROWTH_WASH "plague_wash"
#define HERETIC_PLAGUE_GROWTH_COLOR "#7a8c2e"
#define HERETIC_PLAGUE_HARVEST_BEAM_TIME (1 SECONDS)

/datum/eldritch_knowledge/final_eldritch/plague_final
	var/list/obj/structure/heretic_plague_growth/growths = list()
	var/growths_raised = FALSE
	var/growths_spent = FALSE
	/// Тело, которому вознесение подняло урон от огня.
	var/datum/weakref/fire_weak_ref
	var/harvest_failure
	var/growth_reports = 0
	COOLDOWN_DECLARE(swarm_heal)

/datum/eldritch_knowledge/final_eldritch/plague_final/proc/plague_of(mob/living/user)
	RETURN_TYPE(/datum/eldritch_knowledge/base_plague)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	return heretic?.get_knowledge(/datum/eldritch_knowledge/base_plague)

/datum/eldritch_knowledge/final_eldritch/plague_final/on_finished_recipe(mob/living/user, list/atoms, loc)
	. = ..()
	if(!.)
		return
	raise_growths(user)

/datum/eldritch_knowledge/final_eldritch/plague_final/on_body_gain(mob/living/user)
	. = ..()
	if(!finished || applied_body != user)
		return
	var/datum/eldritch_knowledge/base_plague/plague = plague_of(user)
	if(plague)
		plague.ascension_active = TRUE
		plague.gain_combat_resource(0)
	var/mob/living/carbon/human/human_body = user
	if(!fire_weak_ref && ishuman(human_body) && human_body.physiology)
		human_body.physiology.set_modifier(src, "plague_ascension", list("heat_mod" = HERETIC_PLAGUE_FIRE_MULT))
		fire_weak_ref = WEAKREF(human_body)
	RegisterSignal(user, COMSIG_LIVING_RUN_BLOCK, PROC_REF(on_body_block), override = TRUE)
	update_growth_alert()

/datum/eldritch_knowledge/final_eldritch/plague_final/on_body_lose(mob/living/user)
	var/mob/living/body = applied_body || user
	var/datum/eldritch_knowledge/base_plague/plague = plague_of(body)
	if(plague)
		plague.ascension_active = FALSE
		plague.gain_combat_resource(0)
	lift_fire_weakness()
	if(body)
		UnregisterSignal(body, COMSIG_LIVING_RUN_BLOCK)
		body.clear_alert(HERETIC_PLAGUE_GROWTH_ALERT)
	return ..()

/datum/eldritch_knowledge/final_eldritch/plague_final/proc/lift_fire_weakness()
	var/mob/living/carbon/human/weak = fire_weak_ref?.resolve()
	fire_weak_ref = null
	if(weak?.physiology)
		weak.physiology.remove_modifier(src, "plague_ascension")

/// Пока стоит нарост, носители стадии 3+ рядом лечат вознёсшегося.
/datum/eldritch_knowledge/final_eldritch/plague_final/on_life(mob/user)
	. = ..()
	var/mob/living/body = user
	if(!finished || applied_body != body || body.stat == DEAD || !standing_growths() || !COOLDOWN_FINISHED(src, swarm_heal))
		return
	COOLDOWN_START(src, swarm_heal, HERETIC_PLAGUE_SWARM_HEAL_PERIOD)
	var/heal = swarm_hosts(body) * HERETIC_PLAGUE_SWARM_HEAL
	if(heal > 0)
		heretic_heal_damage(body, heal, heal)

/datum/eldritch_knowledge/final_eldritch/plague_final/proc/swarm_hosts(mob/living/body)
	. = 0
	var/datum/eldritch_knowledge/base_plague/plague = plague_of(body)
	for(var/mob/living/carbon/human/host as anything in plague?.hosts)
		if(QDELETED(host) || host.stat == DEAD || host.z != body.z || get_dist(host, body) > HERETIC_PLAGUE_HARVEST_RANGE)
			continue
		if(plague.strain_of(host)?.stage >= HERETIC_PLAGUE_HARVEST_STAGE)
			.++
	. = min(., HERETIC_PLAGUE_SWARM_HEAL_CAP)

/// Рой мух ловит снаряды, пока стоит хоть один нарост и вознёсшийся не горит.
/datum/eldritch_knowledge/final_eldritch/plague_final/proc/on_body_block(mob/living/source, real_attack, atom/object, damage, attack_text, attack_type, armour_penetration, mob/living/attacker, def_zone, list/return_list, attack_direction)
	SIGNAL_HANDLER
	if(!real_attack || !return_list || return_list[HERETIC_BLOCK_ABSORBED] || damage <= 0 || source.stat == DEAD || source.on_fire || !(attack_type & ATTACK_TYPE_PROJECTILE) || !standing_growths())
		return BLOCK_NONE
	var/final_damage = block_calculate_resultant_damage(damage, return_list) * (1 - HERETIC_PLAGUE_SWARM_PROJECTILE_CUT / 100)
	return_list[BLOCK_RETURN_SET_DAMAGE_TO] = final_damage
	return_list[BLOCK_RETURN_MITIGATION_PERCENT] = max(0, 100 * (1 - final_damage / damage))
	return BLOCK_SHOULD_CHANGE_DAMAGE

/datum/eldritch_knowledge/final_eldritch/plague_final/on_death(mob/user)
	. = ..()
	if(growths_raised && !growths_spent)
		wither_growths()

/datum/eldritch_knowledge/final_eldritch/plague_final/on_lose(mob/user)
	. = ..()
	clear_growths()

/datum/eldritch_knowledge/final_eldritch/plague_final/Destroy()
	clear_growths()
	lift_fire_weakness()
	return ..()

/datum/eldritch_knowledge/final_eldritch/plague_final/on_ascended_body_deleted(mob/living/source)
	. = ..()
	if(growths_raised && !growths_spent)
		INVOKE_ASYNC(src, PROC_REF(wither_growths))

/datum/eldritch_knowledge/final_eldritch/plague_final/on_ascended_examine(datum/source, mob/examiner, list/examine_list)
	. = ..()
	var/standing = standing_growths()
	if(standing)
		examine_list += span_warning("Вокруг [source.ru_nego()] вьётся рой мух. Где-то на станции пульсируют Чумные наросты ([standing]): пока стоит хоть один, мухи ловят пули, а больные рядом [source.ru_ego()] лечат. Выжгите их или залейте космоочистителем.")
	examine_list += span_warning("Огонь жжёт [source.ru_ego()] в [replacetext("[HERETIC_PLAGUE_FIRE_MULT]", ".", ",")] раза сильнее, а горящего рой мух от пуль не прикрывает.")

/datum/eldritch_knowledge/final_eldritch/plague_final/proc/standing_growths()
	return growths_spent ? 0 : length(growths)

/// Вознесение роняет Чумные наросты в общие отсеки станции.
/datum/eldritch_knowledge/final_eldritch/plague_final/proc/raise_growths(mob/living/user)
	if(growths_raised)
		return FALSE
	growths_raised = TRUE
	var/list/area_names = list()
	var/list/spots = growth_spots(user)
	for(var/turf/spot as anything in spots)
		growths += new /obj/structure/heretic_plague_growth(spot, src)
		area_names += spots[spot]
	if(!length(growths))
		growths_spent = TRUE
		log_game("[key_name(user)]: Чумным наростам Мора не нашлось места.")
		return FALSE
	update_growth_alert()
	var/where = english_list(area_names)
	log_game("[key_name(user)] роняет Чумные наросты Мора: [where].")
	to_chat(user, span_eldritch("Чумные наросты упали: [where]. Пока стоит хоть один, мухи ловят пули, а носители стадии [HERETIC_PLAGUE_HARVEST_STAGE]+ рядом лечат вас."))
	if(!simulated)
		message_admins("[key_name_admin(user)] роняет Чумные наросты Мора: [where].")
		priority_announce("Вознёсшийся еретик Мора посеял на станции Чумные наросты: [where]. Раз в [HERETIC_PLAGUE_GROWTH_PULSE / (1 SECONDS)] секунд каждый выбрасывает облако заразы на [HERETIC_PLAGUE_GROWTH_RADIUS] клетки, а пока стоит хоть один, рой мух ловит пули вознёсшегося и больные мором лечат его. Наросты боятся огня: выжигайте их сваркой, огнемётом и зажигательными; лазер бьёт их как обычно, а пули и удары - вдвое слабее. Космоочиститель и стерилизин копятся на наросте: каждые [HERETIC_PLAGUE_GROWTH_SPLASH] единиц снимают [HERETIC_PLAGUE_GROWTH_SPLASH_DAMAGE] прочности. Удар вплотную выдавливает облако заразы, поэтому подходите в противогазе или стерильной маске, с включённым баллоном или в биокапюшоне.", "Чумные наросты", 'sound/misc/notice1.ogg')
	return TRUE

/datum/eldritch_knowledge/final_eldritch/plague_final/proc/growth_spots(mob/living/user)
	. = list()
	var/turf/origin = get_turf(user)
	var/training = istype(get_area(origin), /area/antag_training)
	var/list/turf/nearby = list()
	if(training)
		for(var/turf/open/place in range(HERETIC_PLAGUE_GROWTH_TRAINING_RANGE, origin))
			if(get_dist(place, origin) > 1)
				nearby += place
	var/list/area/used = list()
	for(var/attempt in 1 to HERETIC_PLAGUE_GROWTH_ATTEMPTS)
		if(length(.) >= HERETIC_PLAGUE_GROWTHS)
			break
		var/turf/place = training ? (length(nearby) ? pick_n_take(nearby) : null) : (find_heretic_hallway_turf() || find_heretic_station_turf(for_escape = TRUE))
		if(!growth_spot_valid(place, training, .))
			continue
		var/area/place_area = get_area(place)
		if(!training && (place_area in used) && attempt <= HERETIC_PLAGUE_GROWTH_ATTEMPTS / 2)
			continue
		.[place] = get_area_name(place, TRUE)
		used |= place_area

/// Нарост не встаёт вплотную к другому, у двери и в проходе шириной в клетку: рядом должно остаться 3 свободных стороны.
/datum/eldritch_knowledge/final_eldritch/plague_final/proc/growth_spot_valid(turf/place, training, list/chosen)
	var/area/place_area = get_area(place)
	if(!isopenturf(place) || isgroundlessturf(place) || !place_area || (place_area.area_flags & NOTELEPORT) || place.is_blocked_turf(exclude_mobs = TRUE))
		return FALSE
	if((locate(/obj/structure/heretic_plague_growth) in range(1, place)) || (locate(/obj/machinery/door) in range(1, place)))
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

/// Нарост уничтожен; how = null - тихо.
/datum/eldritch_knowledge/final_eldritch/plague_final/proc/growth_changed(obj/structure/heretic_plague_growth/growth, how)
	if(!how)
		return
	if(growths_spent)
		log_game("Засохший Чумной нарост Мора [how] в [AREACOORD(growth)], осталось [length(growths)].")
		return
	var/left = standing_growths()
	log_game("Чумной нарост Мора [how] в [AREACOORD(growth)], стоит ещё [left].")
	if(applied_body)
		to_chat(applied_body, span_userdanger(left ? "Чумной нарост в [get_area_name(growth, TRUE)] [how]. Стоит ещё: [left]." : "Последний Чумной нарост [how]: мухи больше не ловят пули, больные не лечат вас."))
	if(left && !simulated && growth_reports < HERETIC_PLAGUE_GROWTH_REPORTS)
		growth_reports++
		minor_announce("Чумной нарост в [get_area_name(growth, TRUE)] уничтожен, осталось [left].", "Чумные наросты")
	update_growth_alert()
	if(!left)
		growths_broken()

/datum/eldritch_knowledge/final_eldritch/plague_final/proc/growths_broken(by_death = FALSE)
	if(growths_spent)
		return FALSE
	growths_spent = TRUE
	update_growth_alert()
	log_game("Чумные наросты Мора пали[by_death ? " со смертью вознёсшегося" : ": экипаж уничтожил последний"].")
	if(simulated)
		return TRUE
	message_admins("Чумные наросты Мора пали[by_death ? " со смертью вознёсшегося" : ": экипаж уничтожил последний"].")
	priority_announce(by_death ? "Вознёсшийся еретик Мора пал, и его Чумные наросты засыхают: через минуту они рассыплются сами. Больных мором по-прежнему лечит медбей." : "Последний Чумной нарост уничтожен. Рой мух больше не ловит пули вознёсшегося еретика Мора, а больные не лечат его своей заразой.", "Чумные наросты пали", 'sound/misc/notice2.ogg')
	return TRUE

/datum/eldritch_knowledge/final_eldritch/plague_final/proc/wither_growths()
	growths_broken(by_death = TRUE)
	for(var/obj/structure/heretic_plague_growth/growth as anything in growths)
		growth.wither()

/datum/eldritch_knowledge/final_eldritch/plague_final/proc/clear_growths()
	for(var/obj/structure/heretic_plague_growth/growth as anything in growths.Copy())
		growth.finale_ref = null
		qdel(growth)
	growths.Cut()

/datum/eldritch_knowledge/final_eldritch/plague_final/proc/update_growth_alert()
	var/mob/living/body = applied_body
	if(!body)
		return
	var/standing = standing_growths()
	if(!standing)
		body.clear_alert(HERETIC_PLAGUE_GROWTH_ALERT)
		return
	var/atom/movable/screen/alert/heretic_plague_growths/alert = body.throw_alert(HERETIC_PLAGUE_GROWTH_ALERT, /atom/movable/screen/alert/heretic_plague_growths)
	alert?.desc = "Чумных наростов стоит: [standing]. Пока стоит хоть один, снаряды ранят вас на [HERETIC_PLAGUE_SWARM_PROJECTILE_CUT]% слабее (кроме как в огне), а раз в [HERETIC_PLAGUE_SWARM_HEAL_PERIOD / (1 SECONDS)] секунд носители стадии [HERETIC_PLAGUE_HARVEST_STAGE]+ рядом лечат вас. Экипаж выжигает их огнём и вымывает космоочистителем."

/// Жатва: носители стадии 3+ в прямой видимости получают урон по стадии, вознёсшийся лечится за каждого.
/datum/eldritch_knowledge/final_eldritch/plague_final/proc/harvest(mob/living/user)
	harvest_failure = null
	var/datum/eldritch_knowledge/base_plague/plague = plague_of(user)
	if(!plague?.can_use(user) || user != applied_body)
		harvest_failure = "Жатва доступна только вознёсшемуся в своём теле."
		return 0
	var/list/reaped = list()
	var/list/candidates = list()
	var/clogged = 0
	for(var/turf/spot in heretic_field_view(HERETIC_PLAGUE_HARVEST_RANGE, user))
		candidates += heretic_plague_breathers_on(spot)
		for(var/obj/vehicle/sealed/mecha/mech in spot)
			if(heretic_plague_clog_mech(mech, user, HERETIC_PLAGUE_HARVEST_CLOG_TIME))
				clogged++
	for(var/mob/living/carbon/human/victim as anything in candidates)
		var/datum/disease/heretic_plague/sick = plague.strain_of(victim)
		if(!sick || sick.stage < HERETIC_PLAGUE_HARVEST_STAGE || victim.stat == DEAD || !heretic_can_affect(user, victim, chargecost = 0, notify = FALSE))
			continue
		reaped[victim] = sick.stage
	if(!length(reaped) && !clogged)
		harvest_failure = "Рядом нет носителей стадии [HERETIC_PLAGUE_HARVEST_STAGE] и выше, и мехов тоже."
		return 0
	for(var/mob/living/carbon/human/victim as anything in reaped)
		victim.apply_damage(HERETIC_PLAGUE_HARVEST_DAMAGE * reaped[victim], BRUTE, BODY_ZONE_CHEST)
		var/atom/beam_from = isturf(victim.loc) ? victim : victim.loc
		beam_from.Beam(user, icon_state = "harvest", icon = HERETIC_PLAGUE_FX_ICON, time = HERETIC_PLAGUE_HARVEST_BEAM_TIME, maxdistance = HERETIC_PLAGUE_HARVEST_RANGE + 1)
		victim.visible_message(span_danger("Бубоны [victim] разом лопаются, и из ран вырывается рой мух!"), span_userdanger("Все бубоны разом рвутся изнутри: мор собирает урожай!"))
		log_combat(user, victim, "собирает Жатвой Мора", addition = "стадия [reaped[victim]]")
	heretic_heal_pool(user, min(length(reaped) * HERETIC_PLAGUE_HARVEST_HEAL, HERETIC_PLAGUE_HARVEST_HEAL_CAP))
	heretic_plague_sound(user, "harvest", 70, FALSE, 4)
	GLOB.heretic_sky.event(src)
	to_chat(user, span_notice("Жатва собрана: носителей [length(reaped)][clogged ? ", мехов с забитыми фильтрами [clogged]" : ""]."))
	return length(reaped) + clogged

/obj/effect/proc_holder/spell/self/heretic_plague/harvest/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/final_eldritch/plague_final/finale = heretic?.get_knowledge(/datum/eldritch_knowledge/final_eldritch/plague_final)
	if(!finale?.harvest(user))
		heretic_revert_cast(user, finale?.harvest_failure)

/atom/movable/screen/alert/heretic_plague_growths
	name = "Чумные наросты"
	desc = "Пока стоит хоть один Чумной нарост, снаряды ранят вас слабее, а больные рядом лечат вас."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "plague_growths"

/obj/effect/temp_visual/heretic_plague/growth_cloud
	icon_state = "miasma_cloud"
	duration = 1.2 SECONDS

/obj/effect/temp_visual/heretic_plague/growth_cloud/Initialize(mapload)
	. = ..()
	animate(src, alpha = 0, time = duration, easing = CUBIC_EASING | EASE_IN)

/// Чумной нарост вознесения: дышит заразой, горит, его разъедает чистящая химия.
/obj/structure/heretic_plague_growth
	name = "plague growth"
	desc = "Огромный гнойный нарыв, вросший в палубу. Он мерно пульсирует, сочится жёлтым, а над ним гудит туча жирных мух."
	icon = HERETIC_PLAGUE_LARGE_ICON
	icon_state = "growth"
	pixel_x = -16
	anchored = TRUE
	density = TRUE
	max_integrity = HERETIC_PLAGUE_GROWTH_INTEGRITY
	armor_type = /datum/armor/none
	resistance_flags = FLAMMABLE
	var/withered = FALSE
	/// Чем нарост добили, для логов и вознёсшегося.
	var/fate = "разбит"
	var/datum/weakref/finale_ref
	var/pulse_timer
	/// Чистящая химия копится на наросте, пока плески идут чаще распада.
	var/wash_dose = 0
	var/wash_reset_at = 0
	COOLDOWN_DECLARE(spurt_gap)

/obj/structure/heretic_plague_growth/Initialize(mapload, datum/eldritch_knowledge/final_eldritch/plague_final/finale)
	. = ..()
	if(QDELETED(finale))
		return INITIALIZE_HINT_QDEL
	finale_ref = WEAKREF(finale)
	RegisterSignal(src, COMSIG_ATOM_EXPOSE_REAGENTS, PROC_REF(on_exposed))
	pulse_timer = addtimer(CALLBACK(src, PROC_REF(pulse)), HERETIC_PLAGUE_GROWTH_PULSE, TIMER_STOPPABLE | TIMER_LOOP)
	heretic_plague_sound(src, "growth_land", 80, TRUE, 4)
	new /obj/effect/temp_visual/heretic_plague/burst(loc)
	heretic_vfx_burst(src, /particles/heretic_ascension/plague)
	heretic_vfx_flash(src, HERETIC_PLAGUE_GROWTH_COLOR, HERETIC_PLAGUE_GROWTH_RADIUS, 1.5)
	set_light(HERETIC_PLAGUE_GROWTH_LIGHT_RANGE, HERETIC_PLAGUE_GROWTH_LIGHT_POWER, HERETIC_PLAGUE_GROWTH_COLOR)

/obj/structure/heretic_plague_growth/Destroy()
	var/datum/eldritch_knowledge/final_eldritch/plague_final/finale = finale_ref?.resolve()
	finale_ref = null
	deltimer(pulse_timer)
	pulse_timer = null
	SSfire_burning.processing -= src
	if(finale)
		finale.growths -= src
		finale.growth_changed(src, fate)
	return ..()

/obj/structure/heretic_plague_growth/update_icon_state()
	. = ..()
	if(withered)
		icon_state = "growth_withered"
	else
		icon_state = (resistance_flags & ON_FIRE) ? "growth_burning" : "growth"

/obj/structure/heretic_plague_growth/proc/living_plague()
	RETURN_TYPE(/datum/eldritch_knowledge/base_plague)
	var/datum/eldritch_knowledge/final_eldritch/plague_final/finale = finale_ref?.resolve()
	var/mob/living/body = finale?.applied_body
	if(withered || !body || finale.growths_spent || body.stat == DEAD)
		return null
	return finale.plague_of(body)

/// Облако заразы: незащищённых заражает, носителям с шансом поднимает стадию. Возвращает, скольких задело.
/obj/structure/heretic_plague_growth/proc/pulse(radius = HERETIC_PLAGUE_GROWTH_RADIUS)
	var/datum/eldritch_knowledge/base_plague/plague = living_plague()
	var/turf/center = get_turf(src)
	if(!plague || !center)
		return 0
	plague.ensure_strain()
	. = 0
	var/list/victims = list()
	for(var/turf/open/spot in range(radius, center))
		if(!disease_air_spread_walk(center, spot))
			continue
		new /obj/effect/temp_visual/heretic_plague/growth_cloud(spot)
		victims += heretic_plague_breathers_on(spot)
		for(var/obj/vehicle/sealed/mecha/mech in spot)
			heretic_plague_clog_mech(mech, plague.plague_body)
	heretic_plague_sound(src, "growth_pulse", 50, TRUE, 3)
	for(var/mob/living/carbon/human/victim as anything in victims)
		if(victim.stat == DEAD || !heretic_plague_breathes_open(victim))
			continue
		var/datum/disease/heretic_plague/sick = plague.strain_of(victim)
		if(sick)
			if(prob(HERETIC_PLAGUE_GROWTH_RAISE_CHANCE) && sick.raise_stage(1))
				.++
			continue
		if(!plague.infection_block_reason(victim) && heretic_plague_breathe_in(victim, plague.strain))
			.++

/// Облако нароста не берёт того, кто в маске или биокапюшоне, на баллоне или не дышит.
/proc/heretic_plague_breathes_open(mob/living/carbon/target)
	return target.CanSpreadAirborneDisease() && !target.internal && !HAS_TRAIT(target, TRAIT_NOBREATH)

/obj/structure/heretic_plague_growth/proc/wither()
	if(withered)
		return
	withered = TRUE
	deltimer(pulse_timer)
	pulse_timer = null
	set_light(0)
	name = "withered plague growth"
	desc = "Сморщенный почерневший нарыв, вросший в палубу. Мухи над ним разлетелись, гной засох коркой: скоро он рассыплется."
	update_appearance()
	addtimer(CALLBACK(src, PROC_REF(crumble)), HERETIC_PLAGUE_GROWTH_WITHER_TIME)

/obj/structure/heretic_plague_growth/proc/crumble()
	visible_message(span_notice("[src] осыпается сухой бурой трухой."))
	fate = "засох"
	qdel(src)

/obj/structure/heretic_plague_growth/run_obj_armor(damage_amount, damage_type, damage_flag = 0, attack_dir, armour_penetration = 0)
	if(damage_flag == HERETIC_PLAGUE_GROWTH_WASH)
		fate = "вымыт"
		return damage_amount
	. = ..()
	switch(damage_type)
		if(BURN)
			fate = "выжжен"
			if(damage_flag == MELEE || damage_flag == FIRE)
				. *= HERETIC_PLAGUE_GROWTH_BURN_MULT
		if(BRUTE)
			fate = "разбит"
			. *= HERETIC_PLAGUE_GROWTH_BRUTE_MULT

/obj/structure/heretic_plague_growth/fire_act(exposed_temperature, exposed_volume)
	var/was_burning = resistance_flags & ON_FIRE
	. = ..()
	if(!was_burning && (resistance_flags & ON_FIRE) && !QDELETED(src))
		visible_message(span_danger("[src] вспыхивает и с треском лопается пузырями!"))
		heretic_plague_sound(src, "growth_burn", 60, TRUE)

/obj/structure/heretic_plague_growth/proc/on_exposed(atom/source, list/reagents, datum/reagents/holder, method, volume_modifier, show_message, from_gas)
	SIGNAL_HANDLER
	if(from_gas)
		return
	var/cleaner = 0
	for(var/datum/reagent/reagent as anything in reagents)
		if(istype(reagent, /datum/reagent/space_cleaner))
			cleaner += reagent.volume * (volume_modifier || 1)
	if(cleaner <= 0)
		return
	if(world.time >= wash_reset_at)
		wash_dose = 0
	wash_dose += cleaner
	wash_reset_at = world.time + HERETIC_PLAGUE_GROWTH_WASH_DECAY
	var/doses = FLOOR(wash_dose / HERETIC_PLAGUE_GROWTH_SPLASH, 1)
	if(!doses)
		visible_message(span_notice("[src] слабо шипит под чистящей химией: этого мало, нужно больше."))
		return
	wash_dose -= doses * HERETIC_PLAGUE_GROWTH_SPLASH
	visible_message(span_danger("[src] шипит и пузырится: чистящая химия разъедает гной."))
	heretic_plague_sound(src, "sterilize", 60, TRUE)
	INVOKE_ASYNC(src, TYPE_PROC_REF(/obj, take_damage), doses * HERETIC_PLAGUE_GROWTH_SPLASH_DAMAGE, BURN, HERETIC_PLAGUE_GROWTH_WASH, FALSE)

/// Удар вплотную выдавливает из живого нароста малое облако.
/obj/structure/heretic_plague_growth/attacked_by(obj/item/I, mob/living/user, attackchain_flags = NONE, damage_multiplier = 1)
	. = ..()
	if(QDELETED(src) || !I.force || !user?.Adjacent(src) || !COOLDOWN_FINISHED(src, spurt_gap) || !living_plague())
		return
	COOLDOWN_START(src, spurt_gap, HERETIC_PLAGUE_GROWTH_SPURT_GAP)
	visible_message(span_danger("Из пробитого нароста брызжет гной, и над ним вспухает облако заразы!"))
	pulse(HERETIC_PLAGUE_GROWTH_SPURT_RADIUS)

/obj/structure/heretic_plague_growth/deconstruct(disassembled = TRUE)
	var/turf/place = get_turf(src)
	if(place)
		visible_message(span_danger("[src] с мокрым хлопком лопается и растекается зловонной лужей."))
		heretic_plague_sound(place, "growth_die", 70, TRUE)
		new /obj/effect/temp_visual/heretic_plague/burst(place)
	return ..()

/obj/structure/heretic_plague_growth/examine(mob/user)
	. = ..()
	if(withered)
		return
	. += span_warning("Раз в [HERETIC_PLAGUE_GROWTH_PULSE / (1 SECONDS)] секунд нарост выбрасывает облако заразы на [HERETIC_PLAGUE_GROWTH_RADIUS] клетки, а удар вплотную выдавливает облако на [HERETIC_PLAGUE_GROWTH_SPURT_RADIUS] клетку: подходите в противогазе или стерильной маске, с включённым баллоном или в биокапюшоне. Мехам облако забивает фильтры, а пилота в открытой кабине или без воздуха меха берёт, как пешего.")
	. += span_notice("Огонь и сварка жгут его вдвое сильнее, лазер - как обычно, удары и пули - вдвое слабее. Космоочиститель и стерилизин копятся на нём: каждые [HERETIC_PLAGUE_GROWTH_SPLASH] единиц снимают [HERETIC_PLAGUE_GROWTH_SPLASH_DAMAGE]. Прочность: [round(obj_integrity / max_integrity * 100)]%.")

#undef HERETIC_PLAGUE_GROWTH_ATTEMPTS
#undef HERETIC_PLAGUE_GROWTH_TRAINING_RANGE
#undef HERETIC_PLAGUE_GROWTH_WASH
#undef HERETIC_PLAGUE_GROWTH_COLOR
#undef HERETIC_PLAGUE_HARVEST_BEAM_TIME
