// ===== Выбор цели по опасности (targeting/threat_priority.dm) =====

///Счёт кандидата с флагами опасности всего пула, как в одном проходе скорера
/proc/ai_threat_test_score(datum/ai_controller/controller, datum/target_scorer/scorer, atom/candidate, list/candidates, atom/current_target)
	var/list/threat_flags = scorer.collect_threat_flags(controller, candidates, current_target)
	return scorer.score(controller, candidate, current_target, get_dist(controller.pawn, candidate), threat_flags)

///Вооружённый на ногах важнее лежачего; без опасности рядом падальщик снова берёт лежачего
/datum/unit_test/ai_target_threat_armed_over_downed/Run()
	var/turf/pawn_turf = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, pawn_turf)
	var/mob/living/carbon/human/lying = allocate(/mob/living/carbon/human, get_step(pawn_turf, EAST))
	var/mob/living/carbon/human/stander = allocate(/mob/living/carbon/human, get_step(pawn_turf, WEST))
	var/obj/item/gun/ballistic/automatic/pistol/gun = allocate(/obj/item/gun/ballistic/automatic/pistol)
	var/datum/ai_controller/unit_test_hunter/controller = new(pawn)
	var/datum/target_scorer/scorer = GET_TARGET_SCORER(/datum/target_scorer/prefer_vulnerable)
	var/list/pool = list(lying, stander)

	lying.Paralyze(20 SECONDS)
	TEST_ASSERT(!(lying.mobility_flags & MOBILITY_STAND), "Paralyzed human must be down for the test")
	TEST_ASSERT(ai_threat_test_score(controller, scorer, lying, pool) > ai_threat_test_score(controller, scorer, stander, pool), "A scavenger must prefer a downed target while nobody nearby is dangerous")

	TEST_ASSERT(stander.put_in_hands(gun), "Stander must hold the gun")
	TEST_ASSERT(ai_threat_test_score(controller, scorer, stander, pool) > ai_threat_test_score(controller, scorer, lying, pool), "An armed standing enemy must outscore a downed one")
	TEST_ASSERT_EQUAL(scorer.select(controller, pool, null), stander, "Fresh pick must go for the armed standing enemy")

	qdel(controller)

///Стрелявший издалека важнее ближнего безоружного; живой обидчик снимает моба с беспомощного
/datum/unit_test/ai_target_threat_shooter_over_near/Run()
	var/turf/pawn_turf = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, pawn_turf)
	var/turf/far_turf = locate(pawn_turf.x + 4, pawn_turf.y, pawn_turf.z)
	var/mob/living/carbon/human/shooter = allocate(/mob/living/carbon/human, far_turf)
	var/mob/living/carbon/human/near = allocate(/mob/living/carbon/human, get_step(pawn_turf, NORTH))
	var/obj/item/projectile/beam/laser = allocate(/obj/item/projectile/beam, far_turf)
	var/datum/ai_controller/unit_test_hunter/controller = new(pawn)
	var/datum/target_scorer/scorer = GET_TARGET_SCORER(/datum/target_scorer)

	pawn.maxHealth = 1000
	pawn.health = 1000
	laser.firer = shooter
	pawn.bullet_act(laser)
	TEST_ASSERT(controller.knows_target_shoots(shooter), "Setup: a real hit must reach the threat model")
	TEST_ASSERT(ai_threat_test_score(controller, scorer, shooter, list(shooter, near)) > ai_threat_test_score(controller, scorer, near, list(shooter, near)), "A fresh shooter must outscore a nearer unarmed stranger")
	TEST_ASSERT_EQUAL(scorer.select(controller, list(shooter, near), null), shooter, "Fresh pick must go for the one shooting at us")

	//беспомощная текущая цель уступает тому, кто бьёт моба прямо сейчас
	var/datum/target_scorer/scavenger = GET_TARGET_SCORER(/datum/target_scorer/prefer_vulnerable)
	near.set_stat(UNCONSCIOUS)
	controller.note_attacker(shooter)
	TEST_ASSERT_EQUAL(scavenger.select(controller, list(near, shooter), near), shooter, "A helpless current target must yield to a standing active attacker")

	//обида протухла из окна активной угрозы - добиваем дальше
	var/list/grudges = controller.blackboard[BB_AI_GRUDGE_LIST]
	grudges[shooter] = world.time - AI_THREAT_ACTIVE_WINDOW - 1
	controller.threat_pass_flag_memory = null
	TEST_ASSERT_EQUAL(scavenger.select(controller, list(near, shooter), near), near, "Without an active threat the scavenger must keep finishing its victim")

	qdel(controller)

///Обидчик союзника рядом получает бонус перед равным незнакомцем
/datum/unit_test/ai_target_threat_ally_attacker/Run()
	var/turf/pawn_turf = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, pawn_turf)
	var/mob/living/simple_animal/hostile/ally = allocate(/mob/living/simple_animal/hostile, get_step(pawn_turf, EAST))
	var/mob/living/carbon/human/brawler = allocate(/mob/living/carbon/human, locate(pawn_turf.x + 2, pawn_turf.y, pawn_turf.z))
	var/mob/living/carbon/human/stranger = allocate(/mob/living/carbon/human, locate(pawn_turf.x, pawn_turf.y + 2, pawn_turf.z))
	var/datum/ai_controller/unit_test_hunter/controller = new(pawn)
	var/datum/ai_controller/unit_test_hunter/ally_controller = new(ally)
	var/datum/target_scorer/scorer = GET_TARGET_SCORER(/datum/target_scorer)
	var/list/pool = list(brawler, stranger)

	ally_controller.note_attacker(brawler)
	var/list/threat_flags = scorer.collect_threat_flags(controller, pool, null)
	TEST_ASSERT(threat_flags[brawler] & AI_THREAT_FLAG_ALLY_ATTACKER, "The one beating an ally nearby must be marked")
	TEST_ASSERT(ai_threat_test_score(controller, scorer, brawler, pool) > ai_threat_test_score(controller, scorer, stranger, pool), "An ally's attacker must outscore an equally distant stranger")

	qdel(ally_controller)
	qdel(controller)

///Медик, утаскивающий или лечащий жертву, становится целью
/datum/unit_test/ai_target_threat_rescuer/Run()
	var/turf/pawn_turf = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, pawn_turf)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(pawn_turf, EAST))
	var/mob/living/carbon/human/medic = allocate(/mob/living/carbon/human, locate(pawn_turf.x + 2, pawn_turf.y, pawn_turf.z))
	var/mob/living/carbon/human/bystander = allocate(/mob/living/carbon/human, get_step(pawn_turf, NORTH))
	var/datum/ai_controller/unit_test_hunter/controller = new(pawn)
	var/datum/target_scorer/scorer = GET_TARGET_SCORER(/datum/target_scorer)
	var/datum/target_scorer/scavenger = GET_TARGET_SCORER(/datum/target_scorer/prefer_vulnerable)

	victim.set_stat(UNCONSCIOUS)
	medic.start_pulling(victim, GRAB_PASSIVE, MOVE_FORCE_OVERPOWERING, TRUE)
	TEST_ASSERT_EQUAL(medic.pulling, victim, "Medic must start dragging the victim")
	TEST_ASSERT(ai_threat_test_score(controller, scorer, medic, list(medic, bystander)) > ai_threat_test_score(controller, scorer, bystander, list(medic, bystander)), "The one dragging a downed enemy must outscore a nearer bystander")
	TEST_ASSERT_EQUAL(scorer.select(controller, list(medic, bystander), null), medic, "Fresh pick must go for the rescuer")
	TEST_ASSERT_EQUAL(scavenger.select(controller, list(victim, medic), victim), medic, "A scavenger must switch from the carried body to its carrier")

	//лечит без таскания: аптечка в руках вплотную к жертве моба
	medic.stop_pulling()
	var/mob/living/carbon/human/doctor = allocate(/mob/living/carbon/human, locate(pawn_turf.x + 1, pawn_turf.y + 1, pawn_turf.z))
	var/obj/item/stack/medical/bruise_pack/kit = allocate(/obj/item/stack/medical/bruise_pack)
	TEST_ASSERT(doctor.put_in_hands(kit), "Doctor must hold the kit")
	var/list/threat_flags = scorer.collect_threat_flags(controller, list(victim, doctor, medic, bystander), victim)
	TEST_ASSERT(threat_flags[doctor] & AI_THREAT_FLAG_RESCUER, "A medic with a kit next to our victim must count as a rescuer")
	TEST_ASSERT(!(threat_flags[medic] & AI_THREAT_FLAG_RESCUER), "Empty hands next to the victim without a pull are not a rescue")

	qdel(controller)

///Гистерезис: равные по опасности кандидаты и вооружённый новичок не сбивают текущую цель
/datum/unit_test/ai_target_threat_sticky/Run()
	var/turf/pawn_turf = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, pawn_turf)
	var/mob/living/carbon/human/first = allocate(/mob/living/carbon/human, get_step(pawn_turf, EAST))
	var/mob/living/carbon/human/second = allocate(/mob/living/carbon/human, get_step(pawn_turf, WEST))
	var/mob/living/carbon/human/unarmed = allocate(/mob/living/carbon/human, get_step(pawn_turf, NORTH))
	var/datum/ai_controller/unit_test_hunter/controller = new(pawn)
	var/datum/target_scorer/scorer = GET_TARGET_SCORER(/datum/target_scorer)
	TEST_ASSERT(first.put_in_hands(allocate(/obj/item/gun/ballistic/automatic/pistol)), "First must hold a gun")
	TEST_ASSERT(second.put_in_hands(allocate(/obj/item/gun/ballistic/automatic/pistol)), "Second must hold a gun")

	for(var/i in 1 to 10)
		TEST_ASSERT_EQUAL(scorer.select(controller, list(first, second, unarmed), first), first, "Equal threats must not flip the current target")
		TEST_ASSERT_EQUAL(scorer.select(controller, list(first, second, unarmed), second), second, "Equal threats must not flip the current target")
		TEST_ASSERT_EQUAL(scorer.select(controller, list(first, unarmed), unarmed), unarmed, "A gun alone must not pull the mob off its current target")
		var/list/ranked = scorer.rank(controller, list(first, second, unarmed), first)
		TEST_ASSERT_EQUAL(ranked[1], first, "Ranking must keep the current target first among equals")

	qdel(controller)

///Опт-аут: боссы и выключенный контроллер считают как раньше
/datum/unit_test/ai_target_threat_opt_out/Run()
	var/turf/pawn_turf = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, pawn_turf)
	var/mob/living/carbon/human/lying = allocate(/mob/living/carbon/human, get_step(pawn_turf, EAST))
	var/mob/living/carbon/human/stander = allocate(/mob/living/carbon/human, get_step(pawn_turf, WEST))
	var/datum/ai_controller/unit_test_hunter/controller = new(pawn)
	var/datum/target_scorer/scorer = GET_TARGET_SCORER(/datum/target_scorer/prefer_vulnerable)
	TEST_ASSERT(stander.put_in_hands(allocate(/obj/item/gun/ballistic/automatic/pistol)), "Stander must hold a gun")
	lying.Paralyze(20 SECONDS)

	controller.threat_priority = FALSE
	TEST_ASSERT_NULL(scorer.collect_threat_flags(controller, list(lying, stander), null), "An opted-out controller must not collect threat flags")
	TEST_ASSERT(ai_threat_test_score(controller, scorer, lying, list(lying, stander)) > ai_threat_test_score(controller, scorer, stander, list(lying, stander)), "An opted-out scavenger must keep its old vulnerable preference")

	var/datum/ai_controller/hostile_adapter/boss/boss_type = /datum/ai_controller/hostile_adapter/boss
	TEST_ASSERT(!initial(boss_type.threat_priority), "Boss profiles must keep their own targeting")

	qdel(controller)

///Спасатель - и тот, кто несёт на плечах или катит каталку с пристёгнутым, и медик со шприцем
/datum/unit_test/ai_target_threat_rescue_carry/Run()
	var/turf/pawn_turf = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, pawn_turf)
	var/turf/carrier_turf = locate(pawn_turf.x + 2, pawn_turf.y, pawn_turf.z)
	var/mob/living/carbon/human/carrier = allocate(/mob/living/carbon/human, carrier_turf)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, carrier_turf)
	var/mob/living/carbon/human/bystander = allocate(/mob/living/carbon/human, get_step(pawn_turf, NORTH))
	var/datum/ai_controller/unit_test_hunter/controller = new(pawn)
	var/datum/target_scorer/scorer = GET_TARGET_SCORER(/datum/target_scorer)
	body.set_stat(UNCONSCIOUS)

	carrier.buckle_mob(body, TRUE, TRUE, buckle_type = RIDING_FIREMAN, auto_by_type = TRUE)
	TEST_ASSERT_EQUAL(body.buckled, carrier, "Setup: the body must ride on the carrier's shoulders")
	var/list/threat_flags = scorer.collect_threat_flags(controller, list(carrier, bystander), null)
	TEST_ASSERT(threat_flags[carrier] & AI_THREAT_FLAG_RESCUER, "Carrying a downed enemy on the shoulders is a rescue")
	TEST_ASSERT(ai_target_being_rescued(body), "A body on someone's shoulders is being carried off")
	carrier.unbuckle_mob(body, TRUE)

	var/obj/structure/bed/roller/roller = allocate(/obj/structure/bed/roller, carrier_turf)
	roller.buckle_mob(body, TRUE, FALSE)
	TEST_ASSERT_EQUAL(body.buckled, roller, "Setup: the body must be strapped to the roller")
	TEST_ASSERT(!ai_target_being_rescued(body), "A body merely strapped to a bed is not being carried off")
	carrier.start_pulling(roller, GRAB_PASSIVE, MOVE_FORCE_OVERPOWERING, TRUE)
	TEST_ASSERT_EQUAL(carrier.pulling, roller, "Setup: the carrier must pull the roller")
	threat_flags = scorer.collect_threat_flags(controller, list(carrier, bystander), null)
	TEST_ASSERT(threat_flags[carrier] & AI_THREAT_FLAG_RESCUER, "Wheeling a strapped enemy away is a rescue")
	TEST_ASSERT(ai_target_being_rescued(body), "A body on a pulled roller is being carried off")

	carrier.stop_pulling()
	roller.unbuckle_mob(body, TRUE)
	var/mob/living/carbon/human/doctor = allocate(/mob/living/carbon/human, locate(pawn_turf.x + 3, pawn_turf.y, pawn_turf.z))
	TEST_ASSERT(doctor.put_in_hands(allocate(/obj/item/reagent_containers/syringe)), "Setup: the doctor must hold a syringe")
	threat_flags = scorer.collect_threat_flags(controller, list(body, doctor, bystander), body)
	TEST_ASSERT(threat_flags[doctor] & AI_THREAT_FLAG_RESCUER, "A syringe next to our victim must count as a rescue tool")

	qdel(controller)

///Туша зверя - не спасение, труп человека - спасение; давняя жертва медика не делает спасателем
/datum/unit_test/ai_target_threat_false_rescuer/Run()
	var/turf/pawn_turf = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, pawn_turf)
	var/mob/living/carbon/human/cook = allocate(/mob/living/carbon/human, locate(pawn_turf.x + 2, pawn_turf.y, pawn_turf.z))
	var/mob/living/simple_animal/cow/carcass = allocate(/mob/living/simple_animal/cow, locate(pawn_turf.x + 3, pawn_turf.y, pawn_turf.z))
	var/mob/living/carbon/human/bystander = allocate(/mob/living/carbon/human, get_step(pawn_turf, NORTH))
	var/datum/ai_controller/unit_test_hunter/controller = new(pawn)
	var/datum/target_scorer/scorer = GET_TARGET_SCORER(/datum/target_scorer)

	carcass.death()
	cook.start_pulling(carcass, GRAB_PASSIVE, MOVE_FORCE_OVERPOWERING, TRUE)
	TEST_ASSERT_EQUAL(cook.pulling, carcass, "Setup: the cook must drag the carcass")
	var/list/threat_flags = scorer.collect_threat_flags(controller, list(cook, bystander), null)
	TEST_ASSERT(!(threat_flags[cook] & AI_THREAT_FLAG_RESCUER), "Dragging a mindless animal carcass is not a rescue")

	cook.stop_pulling()
	var/mob/living/carbon/human/corpse = allocate(/mob/living/carbon/human, locate(pawn_turf.x + 3, pawn_turf.y + 1, pawn_turf.z))
	corpse.death()
	cook.start_pulling(corpse, GRAB_PASSIVE, MOVE_FORCE_OVERPOWERING, TRUE)
	TEST_ASSERT_EQUAL(cook.pulling, corpse, "Setup: the cook must drag the corpse")
	threat_flags = scorer.collect_threat_flags(controller, list(cook, bystander), null)
	TEST_ASSERT(threat_flags[cook] & AI_THREAT_FLAG_RESCUER, "Hauling a dead crewmate away for cloning is a rescue")
	cook.stop_pulling()

	var/mob/living/carbon/human/wounded = allocate(/mob/living/carbon/human, locate(pawn_turf.x, pawn_turf.y + 3, pawn_turf.z))
	var/mob/living/carbon/human/doctor = allocate(/mob/living/carbon/human, locate(pawn_turf.x + 1, pawn_turf.y + 3, pawn_turf.z))
	TEST_ASSERT(doctor.put_in_hands(allocate(/obj/item/stack/medical/bruise_pack)), "Setup: the doctor must hold a kit")
	wounded.Paralyze(20 SECONDS)
	controller.note_melee_attempt(wounded)
	controller.blackboard[BB_AI_TARGET_HEALTH_AT] = world.time - AI_THREAT_ACTIVE_WINDOW - 1
	threat_flags = scorer.collect_threat_flags(controller, list(doctor, bystander), null)
	TEST_ASSERT(!(threat_flags[doctor] & AI_THREAT_FLAG_RESCUER), "A victim from a long-finished fight must not make its medic a rescuer")
	//новая цель или полученный удар - это обмен уроном, но не свежий удар по давней жертве
	controller.note_combat_exchange()
	threat_flags = scorer.collect_threat_flags(controller, list(doctor, bystander), null)
	TEST_ASSERT(!(threat_flags[doctor] & AI_THREAT_FLAG_RESCUER), "Taking a hit or a new target must not refresh an old victim")
	controller.note_melee_attempt(wounded)
	threat_flags = scorer.collect_threat_flags(controller, list(doctor, bystander), null)
	TEST_ASSERT(threat_flags[doctor] & AI_THREAT_FLAG_RESCUER, "A fresh victim's medic must be a rescuer")

	qdel(controller)

///Уносимую жертву пересчитывают сразу, не дожидаясь каданса обновления цели
/datum/unit_test/ai_target_threat_rescue_refresh/Run()
	var/turf/pawn_turf = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, pawn_turf)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(pawn_turf, EAST))
	var/mob/living/carbon/human/medic = allocate(/mob/living/carbon/human, locate(pawn_turf.x + 2, pawn_turf.y, pawn_turf.z))
	var/datum/ai_controller/unit_test_hunter/controller = new(pawn)
	var/datum/ai_behavior/find_potential_targets/finder = GET_AI_BEHAVIOR(/datum/ai_behavior/find_potential_targets)
	pawn.robust_searching = TRUE
	pawn.stat_attack = UNCONSCIOUS
	victim.set_stat(UNCONSCIOUS)
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, victim)
	controller.blackboard[BB_AI_TARGET_REFRESH_AT] = world.time + 10 SECONDS

	finder.perform(0.5, controller, BB_AI_CURRENT_TARGET, BB_AI_TARGETING_STRATEGY, BB_AI_TARGET_HIDING_LOCATION)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_CURRENT_TARGET], victim, "Setup: a lying victim nobody touches keeps the mob")
	medic.start_pulling(victim, GRAB_PASSIVE, MOVE_FORCE_OVERPOWERING, TRUE)
	finder.perform(0.5, controller, BB_AI_CURRENT_TARGET, BB_AI_TARGETING_STRATEGY, BB_AI_TARGET_HIDING_LOCATION)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_CURRENT_TARGET], medic, "A victim being dragged away must trigger an immediate rescore onto the rescuer")

	qdel(controller)

///Стрелявший по нам остаётся вооружённым и после окна активной угрозы, даже без пушки в руках
/datum/unit_test/ai_target_threat_armed_by_memory/Run()
	var/turf/pawn_turf = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, pawn_turf)
	var/turf/far_turf = locate(pawn_turf.x + 3, pawn_turf.y, pawn_turf.z)
	var/mob/living/carbon/human/gunner = allocate(/mob/living/carbon/human, far_turf)
	var/mob/living/carbon/human/stranger = allocate(/mob/living/carbon/human, locate(pawn_turf.x, pawn_turf.y + 3, pawn_turf.z))
	var/obj/item/projectile/beam/laser = allocate(/obj/item/projectile/beam, far_turf)
	var/datum/ai_controller/unit_test_hunter/controller = new(pawn)
	var/datum/target_scorer/scorer = GET_TARGET_SCORER(/datum/target_scorer)
	pawn.maxHealth = 1000
	pawn.health = 1000

	laser.firer = gunner
	pawn.bullet_act(laser)
	var/list/shot = controller.threat_pass_flag_memory?[REF(gunner)]
	TEST_ASSERT_NOTNULL(shot, "Setup: a real hit must reach the threat model")
	shot[2] = world.time - AI_THREAT_ACTIVE_WINDOW - 1
	var/list/grudges = controller.blackboard[BB_AI_GRUDGE_LIST]
	if(grudges?[gunner])
		grudges[gunner] = world.time - AI_THREAT_ACTIVE_WINDOW - 1
	var/list/threat_flags = scorer.collect_threat_flags(controller, list(gunner, stranger), null)
	TEST_ASSERT(!(threat_flags[gunner] & AI_THREAT_FLAG_ACTIVE), "Setup: the shot must be older than the active window")
	TEST_ASSERT(threat_flags[gunner] & AI_THREAT_FLAG_ARMED, "One who shot us with a holstered gun must stay armed in memory")
	TEST_ASSERT(!(threat_flags[stranger] & AI_THREAT_FLAG_ARMED), "An unarmed stranger must not be marked armed")

	qdel(controller)

///Стая делит цели: цель, которую уже держат двое, проигрывает свободной
/datum/unit_test/ai_target_threat_pack_spreads/Run()
	var/turf/pawn_turf = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, pawn_turf)
	var/mob/living/simple_animal/hostile/first_mate = allocate(/mob/living/simple_animal/hostile, get_step(pawn_turf, NORTH))
	var/mob/living/simple_animal/hostile/second_mate = allocate(/mob/living/simple_animal/hostile, locate(pawn_turf.x + 1, pawn_turf.y + 1, pawn_turf.z))
	var/mob/living/carbon/human/busy = allocate(/mob/living/carbon/human, locate(pawn_turf.x + 2, pawn_turf.y, pawn_turf.z))
	var/mob/living/carbon/human/free = allocate(/mob/living/carbon/human, locate(pawn_turf.x, pawn_turf.y + 4, pawn_turf.z))
	var/datum/ai_controller/unit_test_hunter/controller = new(pawn)
	var/datum/ai_controller/unit_test_hunter/first_controller = new(first_mate)
	var/datum/ai_controller/unit_test_hunter/second_controller = new(second_mate)
	var/datum/target_scorer/scorer = GET_TARGET_SCORER(/datum/target_scorer)
	var/list/pool = list(busy, free)

	TEST_ASSERT(ai_threat_test_score(controller, scorer, busy, pool) > ai_threat_test_score(controller, scorer, free, pool), "Setup: the nearer enemy must lead while nobody holds it")
	first_controller.set_blackboard_key(BB_AI_CURRENT_TARGET, busy)
	second_controller.set_blackboard_key(BB_AI_CURRENT_TARGET, busy)
	var/list/threat_flags = scorer.collect_threat_flags(controller, pool, null)
	TEST_ASSERT(threat_flags[busy] & AI_THREAT_FLAG_CROWDED, "A target two packmates already hold must be marked crowded")
	TEST_ASSERT(!(threat_flags[free] & AI_THREAT_FLAG_CROWDED), "A free target must not be marked crowded")
	TEST_ASSERT(ai_threat_test_score(controller, scorer, free, pool) > ai_threat_test_score(controller, scorer, busy, pool), "A free hunter must prefer the enemy nobody holds")
	var/list/lone_flags = scorer.collect_threat_flags(controller, list(busy), null)
	TEST_ASSERT(!(lone_flags[busy] & AI_THREAT_FLAG_CROWDED), "A lone target must not be shunned")

	busy.set_stat(UNCONSCIOUS)
	threat_flags = scorer.collect_threat_flags(controller, pool, null)
	TEST_ASSERT(!(threat_flags[busy] & AI_THREAT_FLAG_CROWDED), "A helpless target is not shared out")
	busy.set_stat(CONSCIOUS)

	controller.pack_spreads_targets = FALSE
	threat_flags = scorer.collect_threat_flags(controller, pool, null)
	TEST_ASSERT(!(threat_flags[busy] & AI_THREAT_FLAG_CROWDED), "An opted-out controller must not share targets")
	controller.pack_spreads_targets = TRUE

	first_controller.clear_blackboard_key(BB_AI_CURRENT_TARGET)
	second_controller.clear_blackboard_key(BB_AI_CURRENT_TARGET)
	first_controller.join_pack_focus(free)
	second_controller.join_pack_focus(free)
	threat_flags = scorer.collect_threat_flags(controller, pool, null)
	TEST_ASSERT(threat_flags[free] & AI_THREAT_FLAG_CROWDED, "Encircling packmates must count as holding their target")
	TEST_ASSERT(!(threat_flags[busy] & AI_THREAT_FLAG_CROWDED), "A released target must not stay crowded")

	first_controller.release_pack_focus()
	second_controller.release_pack_focus()
	qdel(second_controller)
	qdel(first_controller)
	qdel(controller)

///Скорер, считающий сборы флагов опасности
/datum/target_scorer/unit_test_counting
	var/collect_calls = 0

/datum/target_scorer/unit_test_counting/collect_threat_flags(datum/ai_controller/controller, list/candidates, atom/current_target)
	collect_calls++
	return ..()

///Скрытый лидер: ранжирование берёт уже собранные флаги, а не обходит стаю второй раз
/datum/unit_test/ai_target_threat_single_collect/Run()
	var/turf/pawn_turf = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, pawn_turf)
	var/mob/living/carbon/human/hidden = allocate(/mob/living/carbon/human, locate(pawn_turf.x + 2, pawn_turf.y, pawn_turf.z))
	var/mob/living/carbon/human/visible = allocate(/mob/living/carbon/human, locate(pawn_turf.x, pawn_turf.y + 3, pawn_turf.z))
	allocate(/obj/effect/ai_unit_test_opaque_blocker, get_step(pawn_turf, EAST))
	TEST_ASSERT(hidden.put_in_hands(allocate(/obj/item/gun/ballistic/automatic/pistol)), "Setup: the hidden one must be armed to lead")
	var/datum/ai_controller/unit_test_hunter/controller = new(pawn)
	var/datum/target_scorer/unit_test_counting/scorer = new
	var/datum/ai_behavior/find_potential_targets/finder = GET_AI_BEHAVIOR(/datum/ai_behavior/find_potential_targets)
	var/datum/targeting_strategy/strategy = GET_TARGETING_STRATEGY(/datum/targeting_strategy/hostile_legacy)

	var/atom/picked = finder.select_visible_target(controller, scorer, list(hidden, visible), null, FALSE, pawn, pawn, strategy, 14)
	TEST_ASSERT_EQUAL(picked, visible, "A hidden leader must yield to the visible runner-up")
	TEST_ASSERT_EQUAL(scorer.collect_calls, 1, "One target pass must collect threat flags once")

	qdel(scorer)
	qdel(controller)
