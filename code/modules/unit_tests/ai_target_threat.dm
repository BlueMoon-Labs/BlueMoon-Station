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

	controller.note_incoming_projectile(shooter, laser)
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
	var/list/threat_flags = scorer.collect_threat_flags(controller, list(victim, doctor, bystander), victim)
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
