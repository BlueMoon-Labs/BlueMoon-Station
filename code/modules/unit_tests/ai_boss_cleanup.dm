// ===== Чистка легаси-кода боссов =====
//
// Легион, колосс, баблгам и база мегафауны держали по два определения одних
// процов; здесь закреплено поведение, оставшееся после схлопывания.

/obj/structure/necropolis_gate/legion_gate/unit_test
	var/toggles = 0

/obj/structure/necropolis_gate/legion_gate/unit_test/toggle_the_gate(mob/user, legion_damaged)
	toggles++

/obj/structure/necropolis_gate/legion_gate/unit_test/Destroy(force)
	return ..(TRUE)

/mob/living/simple_animal/hostile/megafauna/legion/unit_test_loot
	var/list/dropped_loot

/mob/living/simple_animal/hostile/megafauna/legion/unit_test_loot/drop_loot()
	dropped_loot = loot?.Copy() || list()

///Урон по ненастоящему легиону (виртуальный, админский) не трогает ворота Некрополя
/datum/unit_test/ai_boss_cleanup_legion_gate_true_spawn/Run()
	var/obj/structure/necropolis_gate/legion_gate/previous_gate = GLOB.necropolis_gate
	var/obj/structure/necropolis_gate/legion_gate/unit_test/gate = allocate(/obj/structure/necropolis_gate/legion_gate/unit_test, run_loc_floor_top_right)
	TEST_ASSERT(GLOB.necropolis_gate == gate, "Sanity: test gate must register itself")
	var/mob/living/simple_animal/hostile/megafauna/legion/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/legion)

	boss_mob.true_spawn = FALSE
	boss_mob.adjustHealth(10)
	TEST_ASSERT_EQUAL(gate.toggles, 0, "Damage to a legion without true_spawn must not touch the necropolis gate")

	boss_mob.true_spawn = TRUE
	boss_mob.adjustHealth(10)
	TEST_ASSERT_EQUAL(gate.toggles, 1, "Damage to a true legion must toggle the gate exactly once")
	GLOB.necropolis_gate = previous_gate

///Админский легион не открывает ворота Некрополя, и его осколки тоже
/datum/unit_test/ai_boss_cleanup_legion_gate_admin_spawn/Run()
	var/obj/structure/necropolis_gate/legion_gate/previous_gate = GLOB.necropolis_gate
	var/obj/structure/necropolis_gate/legion_gate/unit_test/gate = allocate(/obj/structure/necropolis_gate/legion_gate/unit_test, run_loc_floor_top_right)
	var/mob/living/simple_animal/hostile/megafauna/legion/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/legion)
	var/turf/boss_turf = get_turf(boss_mob)
	boss_mob.flags_1 |= ADMIN_SPAWNED_1
	TEST_ASSERT(boss_mob.true_spawn, "Sanity: an admin legion keeps true_spawn")

	boss_mob.adjustHealth(10)
	TEST_ASSERT_EQUAL(gate.toggles, 0, "Damage to an admin-spawned legion must not touch the necropolis gate")

	boss_mob.size = 2
	boss_mob.health = 0
	boss_mob.death()
	var/mob/living/simple_animal/hostile/megafauna/legion/child
	for(var/mob/living/simple_animal/hostile/megafauna/legion/other in boss_turf)
		if(other != boss_mob)
			child = other
	TEST_ASSERT_NOTNULL(child, "Sanity: the admin legion must split")
	TEST_ASSERT(child.flags_1 & ADMIN_SPAWNED_1, "A split of an admin legion must stay admin-spawned")
	child.adjustHealth(10)
	TEST_ASSERT_EQUAL(gate.toggles, 0, "Damage to a split of an admin legion must not touch the necropolis gate")
	qdel(child)
	GLOB.necropolis_gate = previous_gate

///Виртуальный легион отдаёт ящик-цель домена последним осколком, а не ящик легиона
/datum/unit_test/ai_boss_cleanup_legion_virtual_loot/Run()
	var/mob/living/simple_animal/hostile/megafauna/legion/unit_test_loot/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/legion/unit_test_loot)
	var/list/legions_before = list()
	for(var/mob/living/simple_animal/hostile/megafauna/legion/other in GLOB.mob_living_list)
		legions_before += other
	boss_mob.make_virtual_megafauna()
	boss_mob.size = 2
	boss_mob.health = 0
	boss_mob.death()
	var/mob/living/simple_animal/hostile/megafauna/legion/split
	for(var/mob/living/simple_animal/hostile/megafauna/legion/other in GLOB.mob_living_list)
		if(!(other in legions_before))
			split = other
	legions_before.Cut()
	TEST_ASSERT_NOTNULL(split, "Sanity: the virtual legion must split")
	TEST_ASSERT(split.last_legion_loot?.Find(/obj/structure/closet/crate/secure/bitrunning/encrypted), "A split of a virtual legion must carry the domain crate on")
	qdel(split)

	boss_mob.health = 0
	boss_mob.death()
	TEST_ASSERT(islist(boss_mob.dropped_loot), "Sanity: the last legion must reach drop_loot")
	TEST_ASSERT(boss_mob.dropped_loot.Find(/obj/structure/closet/crate/secure/bitrunning/encrypted), "The last virtual legion must drop the domain crate, got [english_list(boss_mob.dropped_loot)]")
	TEST_ASSERT(!boss_mob.dropped_loot.Find(/obj/structure/closet/crate/necropolis/legion/hard), "A virtual legion must not drop the real legion crate")

///Чужой живой легион не отнимает ящик у последнего осколка: страж Некрополя не мешает
///виртуальному, виртуальный - стражу
/datum/unit_test/ai_boss_cleanup_legion_last_ignores_strangers/Run()
	var/mob/living/simple_animal/hostile/megafauna/legion/unit_test_loot/virtual_legion = allocate(/mob/living/simple_animal/hostile/megafauna/legion/unit_test_loot)
	var/mob/living/simple_animal/hostile/megafauna/legion/guardian = allocate(/mob/living/simple_animal/hostile/megafauna/legion, run_loc_floor_top_right)
	TEST_ASSERT(guardian.is_true_legion(), "Sanity: the other legion is the necropolis guardian")
	virtual_legion.make_virtual_megafauna()
	virtual_legion.size = 1
	virtual_legion.health = 0
	virtual_legion.death()
	TEST_ASSERT(islist(virtual_legion.dropped_loot), "Sanity: the virtual legion must reach drop_loot")
	TEST_ASSERT(virtual_legion.dropped_loot.Find(/obj/structure/closet/crate/secure/bitrunning/encrypted), "A live guardian elsewhere must not take the domain crate from the last virtual legion, got [english_list(virtual_legion.dropped_loot)]")

	var/mob/living/simple_animal/hostile/megafauna/legion/unit_test_loot/true_legion = allocate(/mob/living/simple_animal/hostile/megafauna/legion/unit_test_loot)
	guardian.make_virtual_megafauna()
	true_legion.size = 1
	true_legion.health = 0
	true_legion.death()
	TEST_ASSERT(islist(true_legion.dropped_loot), "Sanity: the true legion must reach drop_loot")
	TEST_ASSERT(true_legion.dropped_loot.Find(/obj/structure/closet/crate/necropolis/legion/hard), "A live virtual legion must not take the legion crate from the true one, got [english_list(true_legion.dropped_loot)]")

///Легион делится надвое до size 1, дети наследуют true_spawn; последний роняет ящик легиона
/datum/unit_test/ai_boss_cleanup_legion_split_and_loot/Run()
	var/mob/living/simple_animal/hostile/megafauna/legion/unit_test_loot/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/legion/unit_test_loot)
	var/turf/boss_turf = get_turf(boss_mob)
	boss_mob.true_spawn = FALSE
	boss_mob.size = 2
	boss_mob.health = 0
	boss_mob.death()

	TEST_ASSERT_EQUAL(boss_mob.stat, CONSCIOUS, "A legion above size 1 must split instead of dying")
	TEST_ASSERT_EQUAL(boss_mob.size, 1, "Splitting must shrink the legion")
	var/expected_health = round(initial(boss_mob.maxHealth) * 0.6, DAMAGE_PRECISION)
	TEST_ASSERT_EQUAL(boss_mob.maxHealth, expected_health, "Split halves keep 60% of max health")
	TEST_ASSERT_EQUAL(boss_mob.health, expected_health, "Split halves start at full health")
	var/list/children = list()
	for(var/mob/living/simple_animal/hostile/megafauna/legion/other in boss_turf)
		if(other != boss_mob)
			children += other
	TEST_ASSERT_EQUAL(length(children), 1, "A split must create exactly one more legion")
	var/mob/living/simple_animal/hostile/megafauna/legion/child = children[1]
	TEST_ASSERT_EQUAL(child.size, 1, "The new half must share the reduced size")
	TEST_ASSERT_EQUAL(child.maxHealth, expected_health, "The new half must share the reduced max health")
	TEST_ASSERT(!child.true_spawn, "A fake legion must not split into true legions")
	qdel(child)
	child = null
	children.Cut()

	boss_mob.health = 0
	boss_mob.death()
	TEST_ASSERT(islist(boss_mob.dropped_loot), "Sanity: the last legion must reach drop_loot")
	TEST_ASSERT(boss_mob.dropped_loot.Find(/obj/structure/closet/crate/necropolis/legion/hard), "The last legion must drop the legion crate, got [english_list(boss_mob.dropped_loot)]")
	TEST_ASSERT_EQUAL(length(boss_mob.dropped_loot), 1, "The legion crate replaces the bone loot")

///Атака по chosen_attack - путь игрока; таблица AI сюда не ходит
/datum/unit_test/ai_boss_cleanup_legion_chosen_attack/Run()
	var/mob/living/simple_animal/hostile/megafauna/legion/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/legion)
	var/turf/boss_turf = get_turf(boss_mob)

	boss_mob.chosen_attack = 1
	boss_mob.OpenFire()
	TEST_ASSERT_EQUAL(count_legion_skulls(boss_turf), 1, "chosen_attack 1 must spawn one skull")
	TEST_ASSERT_EQUAL(count_legion_turrets(boss_turf), 0, "chosen_attack 1 must not place turrets")

	boss_mob.chosen_attack = 3
	boss_mob.OpenFire()
	TEST_ASSERT(count_legion_turrets(boss_turf) >= 1, "chosen_attack 3 must place turrets")
	TEST_ASSERT_EQUAL(count_legion_skulls(boss_turf), 1, "chosen_attack 3 must not spawn skulls")
	TEST_ASSERT(!boss_mob.charging, "chosen_attack 3 must not charge")

	boss_mob.chosen_attack = 2
	boss_mob.OpenFire()
	TEST_ASSERT(boss_mob.charging, "chosen_attack 2 must charge")
	TEST_ASSERT_EQUAL(count_legion_skulls(boss_turf), 1, "chosen_attack 2 must not spawn skulls")

/datum/unit_test/ai_boss_cleanup_legion_chosen_attack/proc/count_legion_skulls(turf/center)
	. = 0
	for(var/mob/living/simple_animal/hostile/asteroid/hivelordbrood/legion/skull in center)
		.++

/datum/unit_test/ai_boss_cleanup_legion_chosen_attack/proc/count_legion_turrets(turf/center)
	. = 0
	for(var/obj/structure/legionturret/turret in range(5, center))
		.++

///Взрыв бьёт мегафауну по числам modular_sand (единственное определение ex_act)
/datum/unit_test/ai_boss_cleanup_megafauna_explosion_damage/Run()
	var/mob/living/simple_animal/hostile/megafauna/legion/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/legion)
	boss_mob.true_spawn = FALSE
	var/start_health = boss_mob.health
	boss_mob.ex_act(EXPLODE_LIGHT)
	TEST_ASSERT_EQUAL(boss_mob.health, start_health - 40, "A light explosion must deal 40 brute to megafauna")
	boss_mob.ex_act(EXPLODE_HEAVY)
	TEST_ASSERT_EQUAL(boss_mob.health, start_health - 120, "A heavy explosion must deal 80 brute to megafauna")
	boss_mob.ex_act(EXPLODE_DEVASTATE)
	TEST_ASSERT_EQUAL(boss_mob.health, start_health - 320, "A devastating explosion must deal 200 brute to megafauna")
