/// Еретик Мора после вознесения на полигоне.
/datum/unit_test/proc/plague_test_ascended()
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	for(var/dx in -1 to 5)
		for(var/dy in -1 to 5)
			heretic_test_area(heretic_lead_test_spot(dx, dy), /area/antag_training)
	heretic.gain_knowledge(/datum/eldritch_knowledge/final_eldritch/plague_final)
	var/datum/eldritch_knowledge/final_eldritch/plague_final/finale = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/plague_final)
	heretic.ascended = TRUE
	finale.finished = TRUE
	finale.simulated = TRUE
	finale.on_body_gain(user)
	return list("heretic" = heretic, "user" = user, "plague" = plague_test_knowledge(heretic), "finale" = finale)

/// Нарост вознесения на клетке spot, как если бы он упал с обрядом.
/datum/unit_test/proc/plague_test_growth(datum/eldritch_knowledge/final_eldritch/plague_final/finale, turf/spot)
	var/obj/structure/heretic_plague_growth/growth = new(spot, finale)
	finale.growths += growth
	finale.growths_raised = TRUE
	finale.update_growth_alert()
	return growth

/datum/unit_test/proc/plague_test_splash(atom/target, reagent_type, amount)
	var/datum/reagents/holder = new(amount)
	holder.add_reagent(reagent_type, amount)
	holder.reaction(target, TOUCH)
	qdel(holder)

/// Левая рука становится протезом с ушибом и ожогом.
/datum/unit_test/proc/plague_test_robotic_arm(mob/living/carbon/human/user, brute, burn)
	var/obj/item/bodypart/arm = user.get_bodypart(BODY_ZONE_L_ARM)
	arm.change_bodypart_status(BODYPART_ROBOTIC, TRUE)
	arm.brute_dam = brute
	arm.burn_dam = burn
	user.updatehealth()
	return arm

/datum/unit_test/proc/plague_test_hold(mob/living/carbon/human/holder, obj/item/item)
	holder.drop_all_held_items()
	TEST_ASSERT(holder.put_in_active_hand(item), "[holder] берёт [item] в руку.")
	holder.a_intent = INTENT_HARM

/// Случайная травма от урона добавляет свой ушиб и ломает точные сравнения.
/proc/plague_test_no_wounds(mob/living/carbon/human/target)
	for(var/obj/item/bodypart/part as anything in target.bodyparts)
		part.wound_resistance = 1000
	return target

/proc/plague_test_clouds(turf/spot)
	return locate(/obj/effect/temp_visual/heretic_plague/growth_cloud) in spot

/// Обряд вознесения Мора на станции: наросты падают в общие отсеки не вплотную, сила пути растёт, Жатва в руках.
/datum/unit_test/heretic_plague_ascension_ritual/Run()
	allocate(/datum/heretic_test_station_level, run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	heretic.ascension_notice_sent = TRUE
	heretic.simulated = TRUE
	heretic.total_sacrifices = HERETIC_ASCENSION_SACRIFICES
	var/obj/effect/eldritch/rune = allocate(/obj/effect/eldritch/big, get_turf(user))
	heretic.gain_knowledge(/datum/eldritch_knowledge/final_eldritch/plague_final)
	var/datum/eldritch_knowledge/final_eldritch/plague_final/finale = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/plague_final)
	finale.ritual_time = 0
	for(var/body_index in 1 to HERETIC_ASCENSION_BODIES)
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, get_turf(user))
		body.last_mind = allocate_mind()
		body.stat = DEAD
	TEST_ASSERT(rune.do_ritual(user, finale), "Обряд Мора завершается вознесением.")
	TEST_ASSERT(plague.ascension_active, "Вознесение включает силу Мора.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/proc_holder/spell/self/heretic_plague/harvest) in user.mind.spell_list, "Вознёсшийся получает Жатву.")
	TEST_ASSERT(finale.growths_raised && length(finale.growths), "Обряд роняет Чумные наросты.")
	var/list/turf/placed = list()
	for(var/obj/structure/heretic_plague_growth/growth as anything in finale.growths)
		TEST_ASSERT(is_station_level(growth.z) && heretic_station_public_area(get_area(growth)), "Нарост падает в общий отсек станции: [AREACOORD(growth)].")
		for(var/turf/other as anything in placed)
			TEST_ASSERT(get_dist(other, growth) > 1, "Наросты не падают вплотную друг к другу.")
		placed += get_turf(growth)
	TEST_ASSERT(!finale.raise_growths(user), "Наросты падают один раз.")
	heretic_release_sky(finale)

/// Наросты не встают вплотную друг к другу, в проходе шириной в клетку и у двери.
/datum/unit_test/heretic_plague_growth_spots/Run()
	var/list/fixture = plague_test_ascended()
	var/datum/eldritch_knowledge/final_eldritch/plague_final/finale = fixture["finale"]
	var/turf/middle = heretic_lead_test_spot(2, 2)
	TEST_ASSERT(finale.growth_spot_valid(middle, TRUE, list()), "Посреди зала наросту место есть.")
	TEST_ASSERT(!finale.growth_spot_valid(middle, TRUE, list(heretic_lead_test_spot(3, 3))), "Вплотную к выбранной клетке второй не встаёт.")
	TEST_ASSERT(finale.growth_spot_valid(middle, TRUE, list(heretic_lead_test_spot(4, 2))), "Через клетку от выбранной - можно.")
	allocate(/datum/heretic_hammer_test_turf, heretic_lead_test_spot(1, 4), /turf/closed/wall)
	allocate(/datum/heretic_hammer_test_turf, heretic_lead_test_spot(3, 4), /turf/closed/wall)
	TEST_ASSERT(!finale.growth_spot_valid(heretic_lead_test_spot(2, 4), TRUE, list()), "В проход шириной в клетку нарост не встаёт.")
	allocate(/obj/machinery/door/firedoor, heretic_lead_test_spot(0, 1))
	TEST_ASSERT(!finale.growth_spot_valid(heretic_lead_test_spot(1, 1), TRUE, list()), "У двери нарост не встаёт.")
	TEST_ASSERT(finale.raise_growths(fixture["user"]), "На полигоне наросты падают рядом.")
	TEST_ASSERT_EQUAL(length(finale.growths), HERETIC_PLAGUE_GROWTHS, "Падают [HERETIC_PLAGUE_GROWTHS] нароста.")

/// Сила вознесения: запас и прибыль Миазм, предел носителей, быстрые стадии, огонь сильнее; облако нароста заражает открытых, биокостюм спасает.
/datum/unit_test/heretic_plague_ascension_buffs/Run()
	var/list/fixture = plague_test_ascended()
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_plague/plague = fixture["plague"]
	var/datum/eldritch_knowledge/final_eldritch/plague_final/finale = fixture["finale"]
	TEST_ASSERT(plague.ascension_active, "Вознесение включает силу Мора.")
	TEST_ASSERT_EQUAL(plague.combat_resource_max, HERETIC_PLAGUE_ASCENDED_CAPACITY, "Миазмы копятся до [HERETIC_PLAGUE_ASCENDED_CAPACITY].")
	plague.combat_resource = HERETIC_PLAGUE_CAPACITY
	COOLDOWN_RESET(plague, ascended_regen)
	plague.on_life(user)
	TEST_ASSERT_EQUAL(plague.combat_resource, HERETIC_PLAGUE_CAPACITY + 1, "Вознёсшийся копит Миазмы сам и выше обычного запаса.")
	plague.on_life(user)
	TEST_ASSERT_EQUAL(plague.combat_resource, HERETIC_PLAGUE_CAPACITY + 1, "Миазма прибывает раз в [HERETIC_PLAGUE_ASCENDED_REGEN / (1 SECONDS)] секунд.")
	TEST_ASSERT_EQUAL(plague.host_limit(), HERETIC_PLAGUE_HOSTS_ASCENDED, "Носителей до [HERETIC_PLAGUE_HOSTS_ASCENDED].")
	var/mob/living/carbon/human/host = heretic_lead_test_crew(heretic_lead_test_spot(4, 1))
	var/datum/disease/heretic_plague/sick = plague.infect_host(host, 3)
	TEST_ASSERT_EQUAL(sick.stage_rate(), HERETIC_PLAGUE_STAGE_PROB * HERETIC_PLAGUE_ASCENDED_STAGE_MULT, "Стадии растут в [HERETIC_PLAGUE_ASCENDED_STAGE_MULT] раза быстрее.")
	var/heat = user.physiology.heat_mod
	finale.on_body_lose(user)
	TEST_ASSERT_EQUAL(round(heat / user.physiology.heat_mod, 0.01), HERETIC_PLAGUE_FIRE_MULT, "Огонь бьёт вознёсшегося в [HERETIC_PLAGUE_FIRE_MULT] раза сильнее, без тела вознесения - как обычно.")
	TEST_ASSERT(!plague.ascension_active, "Без тела вознесения сила Мора спадает.")
	finale.on_body_gain(user)
	TEST_ASSERT_EQUAL(user.physiology.heat_mod, heat, "Новое тело снова уязвимо к огню, но не дважды.")
	var/obj/structure/heretic_plague_growth/growth = plague_test_growth(finale, heretic_lead_test_spot(3, 3))
	TEST_ASSERT_NOTNULL(user.alerts[HERETIC_PLAGUE_GROWTH_ALERT], "Вознёсшийся видит значок наростов.")
	TEST_ASSERT_EQUAL(LAZYLEN(growth.active_timers), 1, "Нарост дышит заразой по одному таймеру.")
	TEST_ASSERT_EQUAL(growth.light_range, HERETIC_PLAGUE_GROWTH_LIGHT_RANGE, "Нарост светится болотным светом.")
	var/mob/living/carbon/human/open = allocate(/mob/living/carbon/human, heretic_lead_test_spot(3, 1))
	var/mob/living/carbon/human/suited = allocate(/mob/living/carbon/human, heretic_lead_test_spot(5, 3))
	TEST_ASSERT(suited.equip_to_slot_if_possible(allocate(/obj/item/clothing/head/bio_hood), ITEM_SLOT_HEAD, disable_warning = TRUE), "Сосед надевает биокапюшон.")
	TEST_ASSERT(suited.equip_to_slot_if_possible(allocate(/obj/item/clothing/suit/bio_suit), ITEM_SLOT_OCLOTHING, disable_warning = TRUE), "Сосед надевает биокостюм.")
	var/start_stage = sick.stage
	host.forceMove(heretic_lead_test_spot(1, 3))
	for(var/pulse in 1 to 40)
		if(plague.strain_of(open) && sick.stage > start_stage)
			break
		growth.pulse()
	TEST_ASSERT_NOTNULL(plague.strain_of(open), "Облако нароста заражает человека без защиты.")
	TEST_ASSERT(sick.stage > start_stage, "Облако нароста поднимает стадию носителю.")
	TEST_ASSERT_NULL(plague.strain_of(suited), "Биокостюм не пускает облако нароста.")
	TEST_ASSERT(!plague.strain_of(user), "Сам вознёсшийся не болеет.")
	user.gender = FEMALE
	var/seen = jointext(user.examine(open), " ")
	TEST_ASSERT(findtext(seen, "Вокруг неё"), "Осмотр вознёсшейся говорит о ней в её роде.")
	TEST_ASSERT(findtext(seen, "Огонь жжёт её"), "Осмотр называет слабость к огню.")

/// Огонь и сварка жгут нарост вдвое, лазер как обычно, удары и пули вдвое слабее; чистящая химия копится от мензурки и распылителя и распадается; удар вплотную выдавливает малое облако.
/datum/unit_test/heretic_plague_growth_damage/Run()
	var/list/fixture = plague_test_ascended()
	var/datum/eldritch_knowledge/final_eldritch/plague_final/finale = fixture["finale"]
	var/obj/structure/heretic_plague_growth/growth = plague_test_growth(finale, heretic_lead_test_spot(3, 3))
	TEST_ASSERT_EQUAL(growth.obj_integrity, HERETIC_PLAGUE_GROWTH_INTEGRITY, "У нароста [HERETIC_PLAGUE_GROWTH_INTEGRITY] прочности.")
	growth.max_integrity = HERETIC_PLAGUE_GROWTH_INTEGRITY * 4
	growth.obj_integrity = growth.max_integrity
	var/mob/living/carbon/human/basher = heretic_lead_test_crew(heretic_lead_test_spot(2, 3))
	var/obj/item/storage/toolbox/toolbox = allocate(/obj/item/storage/toolbox)
	plague_test_hold(basher, toolbox)
	var/hit = toolbox.get_damage_to_obj(growth, basher)
	toolbox.melee_attack_chain(basher, growth)
	TEST_ASSERT(hit > 0 && growth.obj_integrity == growth.max_integrity - hit * HERETIC_PLAGUE_GROWTH_BRUTE_MULT, "Удар ящиком в руке бьёт нарост вдвое слабее: [growth.obj_integrity].")
	TEST_ASSERT_NOTNULL(plague_test_clouds(heretic_lead_test_spot(2, 3)), "Удар вплотную выдавливает облако на соседнюю клетку.")
	TEST_ASSERT_NULL(plague_test_clouds(heretic_lead_test_spot(1, 3)), "Облако от удара - только на [HERETIC_PLAGUE_GROWTH_SPURT_RADIUS] клетку.")
	var/mob/living/carbon/human/welder_hand = heretic_lead_test_crew(heretic_lead_test_spot(4, 3))
	var/obj/item/weldingtool/welder = allocate(/obj/item/weldingtool)
	plague_test_hold(welder_hand, welder)
	welder.attack_self(welder_hand)
	TEST_ASSERT(welder.welding, "Сварка зажжена.")
	var/integrity = growth.obj_integrity
	hit = welder.get_damage_to_obj(growth, welder_hand)
	welder.melee_attack_chain(welder_hand, growth)
	TEST_ASSERT(hit > 0 && growth.obj_integrity == integrity - hit * HERETIC_PLAGUE_GROWTH_BURN_MULT, "Сварка жжёт нарост вдвое сильнее: [integrity - growth.obj_integrity] из [hit].")
	TEST_ASSERT_NULL(plague_test_clouds(heretic_lead_test_spot(5, 3)), "Второй удар раньше [HERETIC_PLAGUE_GROWTH_SPURT_GAP / (1 SECONDS)] секунд облака не даёт.")
	welder.attack_self(welder_hand)
	var/mob/living/carbon/human/gunner = heretic_lead_test_crew(heretic_lead_test_spot(3, 2))
	integrity = growth.obj_integrity
	heretic_lead_test_shot(gunner, growth, /obj/item/projectile/beam/laser, 10)
	TEST_ASSERT_EQUAL(growth.obj_integrity, integrity - 10, "Лазер бьёт нарост как обычно.")
	integrity = growth.obj_integrity
	heretic_lead_test_shot(gunner, growth, /obj/item/projectile/bullet, 10)
	TEST_ASSERT_EQUAL(growth.obj_integrity, integrity - 10 * HERETIC_PLAGUE_GROWTH_BRUTE_MULT, "Пуля бьёт нарост вдвое слабее.")
	integrity = growth.obj_integrity
	var/obj/item/reagent_containers/glass/beaker/beaker = allocate(/obj/item/reagent_containers/glass/beaker)
	beaker.reagents.add_reagent(/datum/reagent/space_cleaner, HERETIC_PLAGUE_GROWTH_SPLASH - 10)
	plague_test_hold(basher, beaker)
	beaker.melee_attack_chain(basher, growth)
	TEST_ASSERT(!beaker.reagents.total_volume, "Мензурку выплёскивают на нарост.")
	TEST_ASSERT_EQUAL(growth.obj_integrity, integrity, "Меньше [HERETIC_PLAGUE_GROWTH_SPLASH] единиц очистителя нарост ещё не разъедают.")
	var/obj/item/reagent_containers/spray/cleaner/spray = allocate(/obj/item/reagent_containers/spray/cleaner)
	plague_test_hold(basher, spray)
	spray.attack_self(basher)
	for(var/puff in 1 to CEILING(10 / spray.amount_per_transfer_from_this, 1))
		spray.last_spray = 0
		spray.spray(growth, basher)
	TEST_ASSERT_EQUAL(growth.obj_integrity, integrity - HERETIC_PLAGUE_GROWTH_SPLASH_DAMAGE, "Пшики распылителя добирают дозу: каждые [HERETIC_PLAGUE_GROWTH_SPLASH] единиц снимают [HERETIC_PLAGUE_GROWTH_SPLASH_DAMAGE].")
	integrity = growth.obj_integrity
	plague_test_splash(growth, /datum/reagent/space_cleaner, HERETIC_PLAGUE_GROWTH_SPLASH - 10)
	growth.wash_reset_at = world.time
	plague_test_splash(growth, /datum/reagent/space_cleaner, 10)
	TEST_ASSERT_EQUAL(growth.obj_integrity, integrity, "Через [HERETIC_PLAGUE_GROWTH_WASH_DECAY / (1 SECONDS)] секунд без плеска накопленное распадается.")
	plague_test_splash(growth, /datum/reagent/space_cleaner/sterilizine, HERETIC_PLAGUE_GROWTH_SPLASH * 2)
	TEST_ASSERT_EQUAL(growth.obj_integrity, integrity - HERETIC_PLAGUE_GROWTH_SPLASH_DAMAGE * 2, "Стерилизин разъедает так же, большая доза - за каждые [HERETIC_PLAGUE_GROWTH_SPLASH] единиц.")
	integrity = growth.obj_integrity
	growth.fire_act(1000, 100)
	TEST_ASSERT(growth.resistance_flags & ON_FIRE, "Нарост загорается.")
	TEST_ASSERT_EQUAL(growth.icon_state, "growth_burning", "Горящий нарост виден по стейту.")
	TEST_ASSERT(growth.obj_integrity < integrity, "Огонь жжёт нарост.")
	integrity = growth.obj_integrity
	growth.take_damage(10, BURN, FIRE, FALSE)
	TEST_ASSERT_EQUAL(growth.obj_integrity, integrity - 10 * HERETIC_PLAGUE_GROWTH_BURN_MULT, "Тик горения жжёт нарост вдвое сильнее.")
	growth.extinguish()
	TEST_ASSERT_EQUAL(growth.icon_state, "growth", "Потушенный нарост снова пульсирует.")
	var/examined = jointext(growth.examine(fixture["user"]), " ")
	TEST_ASSERT(findtext(examined, "лазер - как обычно") && findtext(examined, "стерильной маске"), "Осмотр говорит, чем его уничтожать и как подходить.")
	growth.take_damage(growth.obj_integrity, BURN, FIRE, FALSE)
	TEST_ASSERT(QDELETED(growth), "Выжженный нарост уничтожен.")
	TEST_ASSERT(finale.growths_spent, "Последний уничтоженный нарост кончает их силу.")

/// Пока стоит нарост, носители рядом лечат вознёсшегося и протез тоже, а снаряды по нему слабее, если он не горит; станция слышит о каждом уничтоженном, кроме последнего.
/datum/unit_test/heretic_plague_growth_last/Run()
	var/list/fixture = plague_test_ascended()
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_plague/plague = fixture["plague"]
	var/datum/eldritch_knowledge/final_eldritch/plague_final/finale = fixture["finale"]
	var/obj/structure/heretic_plague_growth/first = plague_test_growth(finale, heretic_lead_test_spot(3, 3))
	var/obj/structure/heretic_plague_growth/second = plague_test_growth(finale, heretic_lead_test_spot(5, 5))
	for(var/index in 1 to 2)
		plague.infect_host(heretic_lead_test_crew(heretic_lead_test_spot(index + 1, 0)), HERETIC_PLAGUE_HARVEST_STAGE)
	plague.infect_host(heretic_lead_test_crew(heretic_lead_test_spot(4, 0)), HERETIC_PLAGUE_HARVEST_STAGE - 1)
	var/obj/item/bodypart/arm = plague_test_robotic_arm(user, 10, 10)
	COOLDOWN_RESET(finale, swarm_heal)
	finale.on_life(user)
	TEST_ASSERT_EQUAL(round(10 - arm.brute_dam, 0.1), 2 * HERETIC_PLAGUE_SWARM_HEAL, "Носители стадии [HERETIC_PLAGUE_HARVEST_STAGE]+ рядом лечат ушибы и протеза, по [HERETIC_PLAGUE_SWARM_HEAL] за каждого.")
	TEST_ASSERT_EQUAL(round(10 - arm.burn_dam, 0.1), 2 * HERETIC_PLAGUE_SWARM_HEAL, "И ожоги.")
	var/brute = user.getBruteLoss()
	finale.on_life(user)
	TEST_ASSERT_EQUAL(round(user.getBruteLoss() - brute, 0.1), 0, "Лечение роя - раз в [HERETIC_PLAGUE_SWARM_HEAL_PERIOD / (1 SECONDS)] секунд.")
	plague_test_robotic_arm(user, 0, 0)
	hammer_test_heal(user)
	plague_test_no_wounds(user)
	var/mob/living/carbon/human/gunner = heretic_lead_test_crew(heretic_lead_test_spot(0, 2))
	heretic_lead_test_shot(gunner, user, /obj/item/projectile/bullet, 20)
	var/swarmed = user.getBruteLoss()
	hammer_test_heal(user)
	user.on_fire = TRUE
	heretic_lead_test_shot(gunner, user, /obj/item/projectile/bullet, 20)
	user.on_fire = FALSE
	var/burning = user.getBruteLoss()
	hammer_test_heal(user)
	finale.simulated = FALSE
	qdel(first)
	finale.simulated = TRUE
	TEST_ASSERT_EQUAL(finale.growth_reports, 1, "Станция слышит об уничтоженном наросте.")
	TEST_ASSERT_EQUAL(finale.standing_growths(), 1, "Уничтоженный нарост уходит из счёта.")
	TEST_ASSERT(!finale.growths_spent && user.alerts[HERETIC_PLAGUE_GROWTH_ALERT], "Пока стоит один, сила наростов держится.")
	qdel(second)
	TEST_ASSERT(finale.growths_spent, "Последний уничтоженный нарост кончает их силу.")
	TEST_ASSERT_EQUAL(finale.growth_reports, 1, "О последнем станция слышит общим объявлением, а не малым.")
	TEST_ASSERT_NULL(user.alerts[HERETIC_PLAGUE_GROWTH_ALERT], "Значок наростов гаснет.")
	heretic_lead_test_shot(gunner, user, /obj/item/projectile/bullet, 20)
	var/bare = user.getBruteLoss()
	TEST_ASSERT(swarmed > 0 && abs(swarmed / bare - (100 - HERETIC_PLAGUE_SWARM_PROJECTILE_CUT) / 100) < 0.1, "Пока стоит нарост, пуля ранит на [HERETIC_PLAGUE_SWARM_PROJECTILE_CUT]% слабее: [swarmed] против [bare].")
	TEST_ASSERT(abs(burning - bare) < 0.1 * bare, "Горящего рой мух не прикрывает: [burning] против [bare].")
	user.adjustBruteLoss(10)
	brute = user.getBruteLoss()
	COOLDOWN_RESET(finale, swarm_heal)
	finale.on_life(user)
	TEST_ASSERT_EQUAL(round(user.getBruteLoss() - brute, 0.1), 0, "Без наростов носители не лечат.")

/// Смерть вознёсшегося сушит наросты, через минуту они рассыпаются; оживший их не поднимает; снятие роли убирает их.
/datum/unit_test/heretic_plague_growth_wither/Run()
	var/list/fixture = plague_test_ascended()
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/antagonist/heretic/heretic = fixture["heretic"]
	var/datum/eldritch_knowledge/base_plague/plague = fixture["plague"]
	var/datum/eldritch_knowledge/final_eldritch/plague_final/finale = fixture["finale"]
	var/list/obj/structure/heretic_plague_growth/growths = list(plague_test_growth(finale, heretic_lead_test_spot(3, 3)), plague_test_growth(finale, heretic_lead_test_spot(5, 5)))
	var/mob/living/carbon/human/open = allocate(/mob/living/carbon/human, heretic_lead_test_spot(3, 1))
	var/heat = user.physiology.heat_mod
	heretic.apply_innate_effects(user)
	user.death()
	TEST_ASSERT(finale.growths_spent && !finale.standing_growths(), "Со смертью вознёсшегося наросты теряют силу.")
	TEST_ASSERT(!plague.ascension_active, "Со смертью сила Мора спадает.")
	TEST_ASSERT_EQUAL(finale.growth_reports, 0, "О засохших наростах станция не слышит малых объявлений.")
	for(var/obj/structure/heretic_plague_growth/growth as anything in growths)
		TEST_ASSERT(growth.withered && growth.icon_state == "growth_withered", "Нарост засыхает.")
		TEST_ASSERT_EQUAL(LAZYLEN(growth.active_timers), 1, "У засохшего нароста один таймер - рассыпаться.")
		TEST_ASSERT(!growth.light_range, "Засохший нарост гаснет.")
		TEST_ASSERT(!findtext(jointext(growth.examine(open), " "), "облако"), "Засохший нарост не грозит облаком.")
	var/obj/structure/heretic_plague_growth/crumbling = growths[1]
	for(var/pulse in 1 to 10)
		crumbling.pulse()
	TEST_ASSERT_NULL(plague.strain_of(open), "Засохший нарост не заражает.")
	var/obj/item/storage/toolbox/toolbox = allocate(/obj/item/storage/toolbox)
	var/mob/living/carbon/human/basher = heretic_lead_test_crew(heretic_lead_test_spot(2, 3))
	plague_test_hold(basher, toolbox)
	toolbox.melee_attack_chain(basher, crumbling)
	TEST_ASSERT_NULL(plague_test_clouds(heretic_lead_test_spot(2, 3)), "Засохший нарост на удар облаком не отвечает.")
	user.revive(TRUE, TRUE)
	finale.on_life(user)
	TEST_ASSERT(plague.ascension_active, "Оживший вознёсшийся снова в силе.")
	TEST_ASSERT_EQUAL(user.physiology.heat_mod, heat, "Ожившего огонь бьёт так же, как до смерти.")
	TEST_ASSERT(finale.growths_spent && crumbling.withered, "Засохшие наросты с ним не оживают.")
	TEST_ASSERT_NULL(user.alerts[HERETIC_PLAGUE_GROWTH_ALERT], "Значка наростов у ожившего нет.")
	crumbling.crumble()
	TEST_ASSERT(QDELETED(crumbling), "Засохший нарост рассыпается.")
	TEST_ASSERT_EQUAL(length(finale.growths), 1, "Рассыпавшийся уходит из счёта.")
	qdel(heretic)
	TEST_ASSERT(QDELETED(growths[2]), "Снятие роли убирает наросты.")

/// Удалённое тело вознёсшегося сушит наросты и снимает слабость к огню.
/datum/unit_test/heretic_plague_growth_body_deleted/Run()
	var/list/fixture = plague_test_ascended()
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/final_eldritch/plague_final/finale = fixture["finale"]
	var/obj/structure/heretic_plague_growth/growth = plague_test_growth(finale, heretic_lead_test_spot(3, 3))
	qdel(user)
	TEST_ASSERT(growth.withered && finale.growths_spent, "Без тела наросты засыхают.")
	TEST_ASSERT_NULL(finale.applied_body, "Вознесение отпускает удалённое тело.")
	TEST_ASSERT_NULL(finale.fire_weak_ref, "Слабость к огню снята с удалённого тела.")

/// Жатва бьёт носителей стадии 3+ по 5 за стадию и лечит вознёсшегося по 8 за каждого, не больше 40: сначала ушибы, остаток - ожоги, протез тоже.
/datum/unit_test/heretic_plague_harvest/Run()
	var/list/fixture = plague_test_ascended()
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_plague/plague = fixture["plague"]
	var/datum/eldritch_knowledge/final_eldritch/plague_final/finale = fixture["finale"]
	var/obj/effect/proc_holder/spell/self/heretic_plague/harvest/spell = locate() in user.mind.spell_list
	TEST_ASSERT_NOTNULL(spell, "У вознёсшегося есть Жатва.")
	TEST_ASSERT(spell.can_cast(user, FALSE, TRUE), "Жатву можно применить.")
	TEST_ASSERT(!finale.harvest(user) && finale.harvest_failure, "Без носителей Жатва не собирается.")
	var/mob/living/carbon/human/ripe = plague_test_no_wounds(heretic_lead_test_crew(heretic_lead_test_spot(3, 2)))
	var/mob/living/carbon/human/rotten = plague_test_no_wounds(heretic_lead_test_crew(heretic_lead_test_spot(3, 3)))
	var/mob/living/carbon/human/green = plague_test_no_wounds(heretic_lead_test_crew(heretic_lead_test_spot(3, 1)))
	for(var/datum/disease/heretic_plague/sick as anything in list(plague.infect_host(ripe, HERETIC_PLAGUE_HARVEST_STAGE), plague.infect_host(rotten, HERETIC_PLAGUE_MAX_STAGE), plague.infect_host(green, HERETIC_PLAGUE_HARVEST_STAGE - 1)))
		// Без симптомов: ломота стадии не добавляет ушибов между замерами.
		sick.carrier = TRUE
	var/obj/item/bodypart/arm = plague_test_robotic_arm(user, 20, 20)
	user.adjustToxLoss(10)
	var/list/before = list(ripe.getBruteLoss(), rotten.getBruteLoss(), green.getBruteLoss())
	spell.cast(list(user), user)
	TEST_ASSERT(!finale.harvest_failure, "Жатва собрана заклинанием: [finale.harvest_failure].")
	TEST_ASSERT_EQUAL(round(ripe.getBruteLoss() - before[1], 0.1), HERETIC_PLAGUE_HARVEST_DAMAGE * HERETIC_PLAGUE_HARVEST_STAGE, "Стадия [HERETIC_PLAGUE_HARVEST_STAGE] - [HERETIC_PLAGUE_HARVEST_DAMAGE * HERETIC_PLAGUE_HARVEST_STAGE] урона.")
	TEST_ASSERT_EQUAL(round(rotten.getBruteLoss() - before[2], 0.1), HERETIC_PLAGUE_HARVEST_DAMAGE * HERETIC_PLAGUE_MAX_STAGE, "Стадия [HERETIC_PLAGUE_MAX_STAGE] - [HERETIC_PLAGUE_HARVEST_DAMAGE * HERETIC_PLAGUE_MAX_STAGE] урона.")
	TEST_ASSERT_EQUAL(round(green.getBruteLoss() - before[3], 0.1), 0, "Ранние стадии Жатва не трогает.")
	TEST_ASSERT_EQUAL(round(20 - arm.brute_dam, 0.1), 2 * HERETIC_PLAGUE_HARVEST_HEAL, "Вознёсшийся лечит [HERETIC_PLAGUE_HARVEST_HEAL] за каждого, и протез тоже.")
	TEST_ASSERT_EQUAL(arm.burn_dam, 20, "Пока есть ушибы, ожоги ждут.")
	TEST_ASSERT_EQUAL(user.getToxLoss(), 10, "Токсины Жатва не лечит.")
	for(var/index in 0 to 4)
		plague.infect_host(heretic_lead_test_crew(heretic_lead_test_spot(index, 4)), HERETIC_PLAGUE_HARVEST_STAGE)
	arm = plague_test_robotic_arm(user, 10, HERETIC_PLAGUE_HARVEST_HEAL_CAP)
	TEST_ASSERT_EQUAL(finale.harvest(user), 7, "Жатва берёт всех носителей в поле зрения.")
	TEST_ASSERT_EQUAL(arm.brute_dam, 0, "Ушибы залечены.")
	TEST_ASSERT_EQUAL(round(HERETIC_PLAGUE_HARVEST_HEAL_CAP - arm.burn_dam, 0.1), HERETIC_PLAGUE_HARVEST_HEAL_CAP - 10, "Остаток лечения уходит в ожоги, всего не больше [HERETIC_PLAGUE_HARVEST_HEAL_CAP].")

/// Жатва не берёт носителя за стеной, труп и слугу еретика, а без вознесения не собирается.
/datum/unit_test/heretic_plague_harvest_targets/Run()
	var/list/fixture = plague_test_ascended()
	var/datum/antagonist/heretic/heretic = fixture["heretic"]
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_plague/plague = fixture["plague"]
	var/datum/eldritch_knowledge/final_eldritch/plague_final/finale = fixture["finale"]
	for(var/dx in 0 to 2)
		allocate(/datum/heretic_hammer_test_turf, heretic_lead_test_spot(dx, 3), /turf/closed/wall)
	var/mob/living/carbon/human/walled = heretic_lead_test_crew(heretic_lead_test_spot(1, 4))
	var/mob/living/carbon/human/corpse = heretic_lead_test_crew(heretic_lead_test_spot(3, 2))
	var/mob/living/carbon/human/servant_body = heretic_lead_test_crew(heretic_lead_test_spot(3, 1))
	for(var/mob/living/carbon/human/host as anything in list(walled, corpse, servant_body))
		TEST_ASSERT_NOTNULL(plague.infect_host(host, HERETIC_PLAGUE_MAX_STAGE), "[host] заражён до последней стадии.")
	corpse.death()
	var/datum/antagonist/heretic_monster/servant = allocate(/datum/antagonist/heretic_monster)
	servant.owner = servant_body.mind
	LAZYADD(servant_body.mind.antag_datums, servant)
	servant.silent = TRUE
	servant.set_master(heretic)
	TEST_ASSERT(IS_HERETIC_MONSTER(servant_body), "Носитель стал слугой еретика.")
	var/list/before = list(walled.getBruteLoss(), servant_body.getBruteLoss())
	var/reaped = finale.harvest(user)
	TEST_ASSERT_EQUAL(walled.getBruteLoss(), before[1], "Носитель за стеной цел.")
	TEST_ASSERT_EQUAL(servant_body.getBruteLoss(), before[2], "Слуга еретика цел.")
	TEST_ASSERT(!reaped, "Носителей за стеной, мёртвых и слуг Жатва не собирает.")
	var/mob/living/carbon/human/ripe = heretic_lead_test_crew(heretic_lead_test_spot(2, 1))
	plague.infect_host(ripe, HERETIC_PLAGUE_HARVEST_STAGE)
	finale.on_body_lose(user)
	TEST_ASSERT(!finale.harvest(user) && findtext(finale.harvest_failure, "вознёсшемуся"), "Без тела вознесения Жатва не собирается: [finale.harvest_failure].")
	finale.on_body_gain(user)
	TEST_ASSERT_EQUAL(finale.harvest(user), 1, "С вознесением Жатва берёт только живого носителя в поле зрения.")
	LAZYREMOVE(servant_body.mind.antag_datums, servant)

/// Жатва забивает фильтры мехам в поле зрения и берёт пилота кабины без воздуха меха, как пешего.
/datum/unit_test/heretic_plague_harvest_mech/Run()
	var/list/fixture = plague_test_ascended()
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_plague/plague = fixture["plague"]
	var/datum/eldritch_knowledge/final_eldritch/plague_final/finale = fixture["finale"]
	var/mob/living/carbon/human/open_pilot = plague_test_no_wounds(heretic_lead_test_crew(heretic_lead_test_spot(3, 2)))
	var/mob/living/carbon/human/sealed_pilot = plague_test_no_wounds(heretic_lead_test_crew(heretic_lead_test_spot(3, 4)))
	for(var/mob/living/carbon/human/pilot as anything in list(open_pilot, sealed_pilot))
		var/datum/disease/heretic_plague/sick = plague.infect_host(pilot, HERETIC_PLAGUE_HARVEST_STAGE)
		sick.carrier = TRUE
	var/obj/vehicle/sealed/mecha/open_mech = plague_test_mech(heretic_lead_test_spot(3, 2), open_pilot)
	var/obj/vehicle/sealed/mecha/sealed_mech = plague_test_mech(heretic_lead_test_spot(3, 4), sealed_pilot)
	open_mech.use_internal_tank = FALSE
	sealed_mech.use_internal_tank = TRUE
	var/list/before = list(open_pilot.getBruteLoss(), sealed_pilot.getBruteLoss())
	TEST_ASSERT_EQUAL(finale.harvest(user), 3, "Жатва берёт пилота открытой кабины и забивает фильтры обоим мехам: [finale.harvest_failure].")
	TEST_ASSERT_EQUAL(round(open_pilot.getBruteLoss() - before[1], 0.1), HERETIC_PLAGUE_HARVEST_DAMAGE * HERETIC_PLAGUE_HARVEST_STAGE, "Пилот кабины без воздуха меха ранен Жатвой, как пеший.")
	TEST_ASSERT_EQUAL(sealed_pilot.getBruteLoss(), before[2], "Кабина на воздухе меха бережёт пилота от Жатвы.")
	var/datum/component/heretic_plague_clog/clog = sealed_mech.GetComponent(/datum/component/heretic_plague_clog)
	TEST_ASSERT(clog && abs(clog.clogged_until - world.time - HERETIC_PLAGUE_HARVEST_CLOG_TIME) <= world.tick_lag, "Рой Жатвы забивает фильтры на [HERETIC_PLAGUE_HARVEST_CLOG_TIME / (1 SECONDS)] секунд.")
	TEST_ASSERT_NOTNULL(open_mech.GetComponent(/datum/component/heretic_plague_clog), "Фильтры забиты и у открытого меха.")
	for(var/mob/living/carbon/human/pilot as anything in list(open_pilot, sealed_pilot))
		plague.strain_of(pilot).cure(FALSE)
	TEST_ASSERT_EQUAL(finale.harvest(user), 2, "Без носителей Жатва всё равно забивает фильтры мехам: [finale.harvest_failure].")

/// Сестринский случай Молота: Раскалённые наковальни лечат и протез вознёсшегося.
/datum/unit_test/heretic_hammer_anvil_heals_robotic/Run()
	var/list/fixture = hammer_test_ascended()
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/final_eldritch/hammer_final/finale = fixture["finale"]
	hammer_test_hammer(user, FALSE)
	var/obj/item/melee/sickly_blade/hammer/great/great = finale.forge_great(user)
	allocated += great
	TEST_ASSERT(finale.raise_anvils(user), "Вознесение роняет наковальни.")
	great.attack_self(user)
	TEST_ASSERT(ISWIELDED(great), "Великий Молот в двух руках.")
	var/obj/item/bodypart/arm = plague_test_robotic_arm(user, 10, 0)
	finale.on_life(user)
	TEST_ASSERT(arm.brute_dam < 10, "Наковальня затягивает и ушиб протеза: [arm.brute_dam].")

/// Нарост без вознесения не появляется; с ним создаётся и удаляется чисто.
/datum/unit_test/heretic_plague_growth_atoms/Run()
	var/turf/spot = heretic_lead_test_spot(2, 2)
	var/obj/structure/heretic_plague_growth/orphan = new(spot)
	TEST_ASSERT(QDELETED(orphan), "Нарост без вознесения не появляется.")
	var/list/fixture = plague_test_ascended()
	var/datum/eldritch_knowledge/final_eldritch/plague_final/finale = fixture["finale"]
	var/obj/structure/heretic_plague_growth/growth = plague_test_growth(finale, heretic_lead_test_spot(3, 3))
	TEST_ASSERT(!QDELETED(growth), "Нарост вознесения создаётся.")
	growth.fire_act(1000, 100)
	qdel(growth)
	TEST_ASSERT(QDELETED(growth) && !(growth in SSfire_burning.processing), "Горящий нарост удаляется и не остаётся в огне.")
	TEST_ASSERT(!length(finale.growths), "Удалённый нарост уходит из счёта.")
