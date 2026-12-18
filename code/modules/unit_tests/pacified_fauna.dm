/// Пацифицированная фауна маяков: ручная, без урона и без размножения; на ручном
/// голиафе (маяк, воскрешённый инжектором) можно кататься. В списках маяков нет
/// людей, боссов, тендрилов и элиток.
/datum/unit_test/pacified_fauna_beacons

/datum/unit_test/pacified_fauna_beacons/Run()
	var/turf/test_turf = run_loc_floor_bottom_left
	var/mob/living/carbon/human/rider = allocate(/mob/living/carbon/human, test_turf)
	rider.update_size(0.3)

	// списки маяков: только пацифицируемая фауна, без запрещённых категорий
	var/obj/item/choice_beacon/fauna/space_beacon = allocate(/obj/item/choice_beacon/fauna/space, test_turf)
	var/list/space_fauna = space_beacon.generate_display_names()
	TEST_ASSERT_NOTNULL(space_fauna["Космический карп"], "в космическом маяке обязан быть карп")
	var/list/forbidden_space = list(
		/mob/living/simple_animal/hostile/syndicate,
		/mob/living/simple_animal/hostile/inteq,
		/mob/living/simple_animal/hostile/alien/queen,
		/mob/living/simple_animal/hostile/megafauna)
	for(var/forbidden_path in forbidden_space)
		var/found_forbidden_space = FALSE
		for(var/fauna_name in space_fauna)
			if(space_fauna[fauna_name] == forbidden_path)
				found_forbidden_space = TRUE
		TEST_ASSERT(!found_forbidden_space, "космический маяк не должен призывать [forbidden_path]")

	var/obj/item/choice_beacon/fauna/lavaland_beacon = allocate(/obj/item/choice_beacon/fauna/lavaland, test_turf)
	var/list/lavaland_fauna = lavaland_beacon.generate_display_names()
	TEST_ASSERT_NOTNULL(lavaland_fauna["Голиаф"], "в лавлендском маяке обязан быть голиаф")
	TEST_ASSERT_EQUAL(lavaland_fauna["Легион"], /mob/living/simple_animal/hostile/asteroid/hivelord/legion, "легион обязан быть в лавлендском маяке")
	var/list/forbidden_lavaland = list(
		/mob/living/simple_animal/hostile/asteroid/goliath/beast/tendril,
		/mob/living/simple_animal/hostile/asteroid/hivelord/legion/tendril,
		/mob/living/simple_animal/hostile/asteroid/basilisk/watcher/tendril,
		/mob/living/simple_animal/hostile/asteroid/goliath/beast/ancient,
		/mob/living/simple_animal/hostile/asteroid/miner,
		/mob/living/simple_animal/hostile/asteroid/elite,
		/mob/living/simple_animal/hostile/megafauna)
	for(var/forbidden_path in forbidden_lavaland)
		var/found_forbidden_lavaland = FALSE
		for(var/fauna_name in lavaland_fauna)
			if(lavaland_fauna[fauna_name] == forbidden_path)
				found_forbidden_lavaland = TRUE
		TEST_ASSERT(!found_forbidden_lavaland, "лавлендский маяк не должен призывать [forbidden_path]")

	// пацифицированный голиаф: ручной, без урона, не атакует и не бьёт щупальцами
	var/turf/goliath_turf = get_step(test_turf, NORTH)
	var/mob/living/simple_animal/hostile/asteroid/goliath/beast/goliath = allocate(/mob/living/simple_animal/hostile/asteroid/goliath/beast, goliath_turf)
	goliath.pacify_fauna()
	TEST_ASSERT(goliath.is_tame_for_riding(), "пацифицированный голиаф обязан считаться ручным")
	TEST_ASSERT(HAS_TRAIT(goliath, TRAIT_PACIFISM), "пацифицированный голиаф обязан быть пацифистом")
	TEST_ASSERT_EQUAL(goliath.melee_damage_upper, 0, "пацифицированный голиаф не должен наносить урона")
	TEST_ASSERT(!goliath.CanAttack(rider), "пацифицированный голиаф не должен атаковать")
	goliath.GiveTarget(rider)
	goliath.OpenFire()
	var/found_tentacle = FALSE
	for(var/obj/effect/temp_visual/goliath_tentacle/tentacle in goliath_turf)
		found_tentacle = TRUE
	TEST_ASSERT(!found_tentacle, "ручной голиаф не должен выпускать щупальца")

	goliath.MouseDrop_T(rider, rider)
	TEST_ASSERT_EQUAL(rider.buckled, goliath, "на пацифицированного голиафа обязаны садиться верхом")
	rider.forceMove(goliath_turf)
	goliath.unbuckle_mob(rider, TRUE)

	// пацифицированный легион не размножается смертью, хайвлорд не отколовшивает брудов
	var/turf/legion_turf = get_step(goliath_turf, NORTH)
	var/mob/living/simple_animal/hostile/asteroid/hivelord/legion/legion = allocate(/mob/living/simple_animal/hostile/asteroid/hivelord/legion, legion_turf)
	legion.pacify_fauna()
	legion.adjustBruteLoss(legion.maxHealth * 2)
	TEST_ASSERT_EQUAL(legion.stat, DEAD, "предпосылка: легион должен умереть")
	var/found_infested_corpse = FALSE
	for(var/obj/effect/mob_spawn/human/corpse/damaged/legioninfested/corpse in legion_turf)
		found_infested_corpse = TRUE
	TEST_ASSERT(!found_infested_corpse, "пацифицированный легион не должен оставлять заражённый труп")

	var/mob/living/simple_animal/hostile/asteroid/hivelord/hivelord = allocate(/mob/living/simple_animal/hostile/asteroid/hivelord, legion_turf)
	hivelord.pacify_fauna()
	hivelord.OpenFire(rider)
	var/found_brood = FALSE
	for(var/mob/living/simple_animal/hostile/asteroid/hivelordbrood/brood in legion_turf)
		found_brood = TRUE
	TEST_ASSERT(!found_brood, "пацифицированный хайвлорд не должен отколовшивать брудов")

	// воскрешённый инжектором голиаф становится ручным скакуном
	var/turf/revived_turf = get_step(legion_turf, NORTH)
	var/mob/living/simple_animal/hostile/asteroid/goliath/beast/revived_goliath = allocate(/mob/living/simple_animal/hostile/asteroid/goliath/beast, revived_turf)
	revived_goliath.adjustBruteLoss(revived_goliath.maxHealth * 2)
	TEST_ASSERT_EQUAL(revived_goliath.stat, DEAD, "предпосылка: голиаф должен умереть")
	var/obj/item/lazarus_injector/injector = allocate(/obj/item/lazarus_injector, revived_turf)
	injector.afterattack(revived_goliath, rider, TRUE)
	TEST_ASSERT_EQUAL(revived_goliath.stat, CONSCIOUS, "инжектор обязан оживить голиафа")
	TEST_ASSERT(revived_goliath.is_tame_for_riding(), "оживлённый голиаф обязан считаться ручным")
	revived_goliath.MouseDrop_T(rider, rider)
	TEST_ASSERT_EQUAL(rider.buckled, revived_goliath, "на оживлённого голиафа обязаны садиться верхом")
