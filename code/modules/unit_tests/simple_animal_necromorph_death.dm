/datum/unit_test/simple_animal_necromorph_death/Run()
	var/datum/round_event/portal_storm/portal_storm_necros/storm = new(FALSE)
	var/list/invader_types = storm.hostile_types | storm.boss_types
	storm.kill()
	qdel(storm)

	var/list/expected_meat = list(
		/mob/living/simple_animal/hostile/brute = 3,
		/mob/living/simple_animal/hostile/brute/leaper = 2,
		/mob/living/simple_animal/hostile/brute/uber = 3,
		/mob/living/simple_animal/hostile/grunt = 2,
		/mob/living/simple_animal/hostile/spider = 1,
	)
	TEST_ASSERT_EQUAL(length(invader_types), length(expected_meat), "Тест должен охватывать все разновидности некроморфов портального шторма")
	var/turf/drop_turf = run_loc_floor_bottom_left
	for(var/invader_type in invader_types)
		TEST_ASSERT(invader_type in expected_meat, "Для [invader_type] не задана проверка лута")
		var/meat_before = 0
		var/biomass_before = 0
		for(var/obj/item/reagent_containers/food/snacks/meat/slab/xeno/meat in drop_turf)
			meat_before++
		for(var/obj/item/broken/necromorph_biomass/dense/biomass in drop_turf)
			biomass_before++

		var/mob/living/simple_animal/hostile/victim = allocate(invader_type, drop_turf)
		victim.adjustHealth(victim.maxHealth)
		TEST_ASSERT(QDELETED(victim), "[invader_type] оставил труп после смертельного урона")

		var/meat_after = 0
		var/biomass_after = 0
		for(var/obj/item/reagent_containers/food/snacks/meat/slab/xeno/meat in drop_turf)
			meat_after++
		for(var/obj/item/broken/necromorph_biomass/dense/biomass in drop_turf)
			biomass_after++
		TEST_ASSERT_EQUAL(meat_after - meat_before, expected_meat[invader_type], "[invader_type] должен оставить мясо на клетке смерти")
		if(invader_type == /mob/living/simple_animal/hostile/brute/uber)
			TEST_ASSERT_EQUAL(biomass_after - biomass_before, 1, "Ubermorph должен сохранить гарантированный дроп плотной биоматерии")
