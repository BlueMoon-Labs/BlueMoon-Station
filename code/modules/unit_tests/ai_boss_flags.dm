// ===== Разметка таблиц атак боссов =====
//
// Флаги ключевых записей, бонус атак по осям и sand-версии рывка и варпа бабблгама.

///Ключевые записи каждого босса несут свои флаги, атаки по осям - свой тип
/datum/unit_test/ai_boss_flags_tables/Run()
	var/list/expected = list(
		/mob/living/simple_animal/hostile/megafauna/wendigo = list(
			"heavy stomp" = BOSS_ATTACK_AOE,
			"teleport" = BOSS_ATTACK_GAP_CLOSER,
			"disorienting scream" = BOSS_ATTACK_AOE,
		),
		/mob/living/simple_animal/hostile/megafauna/colossus = list(
			"judgement spiral" = BOSS_ATTACK_AOE,
			"final judgement" = BOSS_ATTACK_AOE,
			"random shots" = BOSS_ATTACK_AOE,
			"directed blast" = BOSS_ATTACK_NEEDS_LANE,
			"alternating shots" = /datum/boss_attack/axis/all_dirs,
		),
		/mob/living/simple_animal/hostile/megafauna/dragon = list(
			"fire rain" = BOSS_ATTACK_AOE,
			"meteor swoop" = BOSS_ATTACK_GAP_CLOSER,
			"swoop" = BOSS_ATTACK_GAP_CLOSER,
			"triple swoop" = BOSS_ATTACK_GAP_CLOSER,
			"fire walls" = /datum/boss_attack/axis/fire_walls,
		),
		/mob/living/simple_animal/hostile/megafauna/dragon/glaurung = list(
			"fire stream" = BOSS_ATTACK_NEEDS_LANE,
			"fire rain" = BOSS_ATTACK_AOE,
			"fire walls" = /datum/boss_attack/axis/fire_walls,
		),
		/mob/living/simple_animal/hostile/megafauna/bubblegum = list(
			"charge" = BOSS_ATTACK_GAP_CLOSER,
			"triple charge" = BOSS_ATTACK_GAP_CLOSER,
		),
		/mob/living/simple_animal/hostile/megafauna/legion = list(
			"charge" = BOSS_ATTACK_GAP_CLOSER,
		),
		/mob/living/simple_animal/hostile/megafauna/demonic_frost_miner = list(
			"snowball machine gun" = BOSS_ATTACK_NEEDS_LANE,
			"ice shotgun" = BOSS_ATTACK_NEEDS_LANE,
			"shotgun barrage" = BOSS_ATTACK_AOE,
			"lattice shotgun" = BOSS_ATTACK_AOE,
		),
		/mob/living/simple_animal/hostile/asteroid/elite/herald = list(
			"trishot" = BOSS_ATTACK_NEEDS_LANE,
			"directional barrage" = /datum/boss_attack/axis/all_dirs,
			"teleshot" = BOSS_ATTACK_GAP_CLOSER,
		),
		/mob/living/simple_animal/hostile/asteroid/elite/legionnaire = list(
			"charge" = BOSS_ATTACK_GAP_CLOSER,
			"smoke spew" = BOSS_ATTACK_AOE,
		),
		/mob/living/simple_animal/hostile/asteroid/elite/pandora = list(
			"singular shot" = /datum/boss_attack/axis/pandora_line,
			"magic box" = BOSS_ATTACK_AOE,
			"teleport" = BOSS_ATTACK_GAP_CLOSER,
			"aoe squares" = BOSS_ATTACK_AOE,
		),
		/mob/living/simple_animal/hostile/asteroid/elite/broodmother = list(
			"tentacle patch" = BOSS_ATTACK_AOE,
			"rage" = BOSS_ATTACK_GAP_CLOSER,
		),
	)
	for(var/boss_type in expected)
		var/mob/living/simple_animal/hostile/boss_mob = allocate(boss_type, run_loc_floor_bottom_left)
		boss_mob.toggle_ai(AI_OFF)
		var/list/by_name = list()
		for(var/datum/boss_attack/entry as anything in boss_mob.build_ai_attack_table())
			by_name[entry.name] = entry
		var/list/wanted = expected[boss_type]
		for(var/entry_name in wanted)
			var/datum/boss_attack/entry = by_name[entry_name]
			var/marking = wanted[entry_name]
			TEST_ASSERT_NOTNULL(entry, "[boss_type] must have the entry \"[entry_name]\"")
			if(ispath(marking))
				TEST_ASSERT(istype(entry, marking), "[boss_type] \"[entry_name]\" must be [marking], got [entry.type]")
			else
				TEST_ASSERT((entry.attack_flags & marking) == marking, "[boss_type] \"[entry_name]\" must carry flags [marking], got [entry.attack_flags]")
		qdel(boss_mob)

///Стены огня бьют по четырём осям: цель на оси в пределах досягаемости и на
///открытой линии - с бонусом, вне осей, за стеной или дальше луча - без него
/datum/unit_test/ai_boss_fire_walls_axis/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/megafauna/dragon/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/dragon, start)
	boss_mob.toggle_ai(AI_OFF)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(start.x + 3, start.y, start.z))
	var/datum/boss_attack/axis/fire_walls/walls
	for(var/datum/boss_attack/entry as anything in boss_mob.build_ai_attack_table())
		if(entry.name == "fire walls")
			walls = entry
	TEST_ASSERT(istype(walls), "Sanity: the drake must have fire walls")
	var/plain = walls.weight
	var/datum/boss_attack/axis/all_dirs/star = new("star", null, 1 SECONDS, plain)
	var/datum/boss_attack/axis/pandora_line/blasts = new("blasts", null, 1 SECONDS, plain)

	TEST_ASSERT_EQUAL(walls.score(boss_mob, prey), plain + AI_BOSS_AXIS_BONUS, "A target on the east axis must draw the fire walls")
	prey.forceMove(locate(start.x, start.y + 4, start.z))
	TEST_ASSERT_EQUAL(walls.score(boss_mob, prey), plain + AI_BOSS_AXIS_BONUS, "A target on the north axis must draw the fire walls")

	prey.forceMove(locate(start.x + 2, start.y + 3, start.z))
	TEST_ASSERT_EQUAL(walls.score(boss_mob, prey), plain, "A target off every axis must not draw the fire walls")
	TEST_ASSERT_EQUAL(star.score(boss_mob, prey), plain, "A target off every axis must not draw an eight-way burst")

	prey.forceMove(locate(start.x + 3, start.y + 3, start.z))
	TEST_ASSERT_EQUAL(walls.score(boss_mob, prey), plain, "The fire walls do not reach a diagonal")
	TEST_ASSERT_EQUAL(star.score(boss_mob, prey), plain + AI_BOSS_AXIS_BONUS, "An eight-way burst must reach a diagonal")

	prey.forceMove(locate(start.x + 3, start.y, start.z))
	var/obj/effect/ai_unit_test_opaque_blocker/blocker = allocate(/obj/effect/ai_unit_test_opaque_blocker, locate(start.x + 1, start.y, start.z))
	TEST_ASSERT_EQUAL(walls.score(boss_mob, prey), plain, "A wall on the axis must stop the fire walls")
	TEST_ASSERT_EQUAL(blasts.score(boss_mob, prey), plain + AI_BOSS_AXIS_BONUS, "Pandora's blasts go through walls")
	qdel(blocker)

	walls.axis_range = 2
	TEST_ASSERT_EQUAL(walls.score(boss_mob, prey), plain, "A target past the end of the flame must not draw the fire walls")

///Рывок и варп бабблгама - sand-версии: рывок и без цели бьёт руками из крови,
///варп не уходит из тонкого мазка
/datum/unit_test/ai_boss_bubblegum_sand_procs/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/turf/prey_turf = locate(start.x + 4, start.y, start.z)
	var/mob/living/simple_animal/hostile/megafauna/bubblegum/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/bubblegum, start)
	boss_mob.toggle_ai(AI_OFF)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, prey_turf)
	var/obj/effect/decal/cleanable/blood/home_pool = allocate(/obj/effect/decal/cleanable/blood, start)
	var/obj/effect/decal/cleanable/blood/prey_pool = allocate(/obj/effect/decal/cleanable/blood, prey_turf)
	prey_pool.bloodiness = 50

	boss_mob.target = null
	boss_mob.charge()
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/bubblegum_hands) in prey_turf, "A charge must rend whoever stands in blood, even without a target")
	TEST_ASSERT(!boss_mob.charging, "A charge without a target must not leave Bubblegum charging")

	boss_mob.GiveTarget(prey)
	home_pool.bloodiness = 10
	boss_mob.blood_warp()
	TEST_ASSERT_EQUAL(boss_mob.loc, start, "A thin smear of blood must not carry Bubblegum")
	home_pool.bloodiness = 50
	boss_mob.blood_warp()
	TEST_ASSERT_EQUAL(boss_mob.loc, prey_turf, "A deep pool must carry Bubblegum to the pool by its target")
	sleep(1 SECONDS)
