// Тесты портированных малых событий (Market Crash, Shipping Error, Shuttle Insurance).
// Проверяются экономические примитивы и интеграции - визуальные/спавн-события
// (почта, парковка, космоцвета, конденсат) покрываются штатными контрактными
// тестами директора и create_and_destroy.

/// Обвал рынка: множитель влияет на price_index(), kill() гарантированно
/// откатывает цены даже в обход end() (админ снял событие).
/datum/unit_test/market_crash_price_surge/Run()
	var/old_mult = SSeconomy.price_surge_mult
	var/list/saved_market = econ_test_swap_market()
	SSeconomy.price_surge_mult = 1
	var/base_inflation = SSeconomy.price_index()

	var/datum/round_event/market_crash/crash = new(FALSE)
	crash.start()
	TEST_ASSERT(SSeconomy.price_surge_mult >= 2, "Market crash start() must raise the price surge multiplier (got [SSeconomy.price_surge_mult])")
	TEST_ASSERT(SSeconomy.price_index() >= base_inflation * 2, "Inflation value must reflect the surge multiplier (base [base_inflation], surged [SSeconomy.price_index()])")

	crash.kill()
	TEST_ASSERT_EQUAL(SSeconomy.price_surge_mult, 1, "Market crash kill() must reset the price surge multiplier")
	qdel(crash)
	SSeconomy.price_surge_mult = old_mult
	econ_test_restore_market(saved_market)

/// Ошибка отгрузки: start() ставит ровно один валидный заказ в очередь карго.
/datum/unit_test/shipping_error_queues_order/Run()
	TEST_ASSERT(length(SSshuttle.supply_packs), "Premise broken: SSshuttle.supply_packs must be populated in CI")
	var/before = length(SSshuttle.shoppinglist)

	var/datum/round_event/shipping_error/event_stub = new(FALSE)
	event_stub.start()
	TEST_ASSERT_EQUAL(length(SSshuttle.shoppinglist), before + 1, "Shipping error must queue exactly one order")

	var/datum/supply_order/order = SSshuttle.shoppinglist[length(SSshuttle.shoppinglist)]
	TEST_ASSERT(!order.pack.hidden && !order.pack.contraband && !order.pack.special && !order.pack.DropPodOnly, "Shipping error must not order hidden/contraband/special packs (got [order.pack.name])")
	TEST_ASSERT(order.pack.cost >= 200 && order.pack.cost <= 3000, "Shipping error pack cost must stay within the nuisance band (got [order.pack.cost] for [order.pack.name])")
	TEST_ASSERT_NULL(order.paying_account, "Shipping error orders must be paid by the department budget, not a personal account")

	SSshuttle.shoppinglist -= order
	qdel(order)
	event_stub.kill()
	qdel(event_stub)

/// Страховка шаттла: застрахованная катастрофа не подменяет шаттл и не съедает
/// слот покупки, а лишь выплачивает премию с ЦК.
/datum/unit_test/shuttle_insurance_covers_catastrophe/Run()
	var/old_insurance = SSshuttle.shuttle_insurance
	var/old_purchased = SSshuttle.shuttle_purchased
	var/datum/bank_account/cargo_account = SSeconomy.get_dep_account(ACCOUNT_CAR)
	var/old_balance = cargo_account ? cargo_account.account_balance : 0

	SSshuttle.shuttle_insurance = TRUE
	// setup() зовётся из New(): со страховкой шаттл-замена не выбирается вовсе
	var/datum/round_event/shuttle_catastrophe/catastrophe = new(FALSE)
	TEST_ASSERT_NULL(catastrophe.new_shuttle, "Insured catastrophe must not roll a replacement shuttle in setup()")

	catastrophe.start()
	TEST_ASSERT_EQUAL(SSshuttle.shuttle_purchased, old_purchased, "Insured catastrophe must not consume the shuttle purchase slot")
	if(cargo_account)
		TEST_ASSERT(cargo_account.account_balance > old_balance, "Insured catastrophe must award a cargo bonus")
		econ_test_set_balance(cargo_account, old_balance)

	catastrophe.kill()
	qdel(catastrophe)
	SSshuttle.shuttle_insurance = old_insurance
	SSshuttle.shuttle_purchased = old_purchased

/// False Alarm invokes announce(TRUE) directly, before an anomaly's start()
/// chooses its real spawn turf. The fake announcement still needs an area and
/// must not runtime on impact_area.name.
/datum/unit_test/false_alarm_anomaly_resolves_impact_area/Run()
	var/datum/round_event/anomaly/fake_anomaly = new(FALSE)
	TEST_ASSERT_NULL(fake_anomaly.impact_area, "premise broken: a fresh anomaly unexpectedly chose an impact area before start()")
	fake_anomaly.announce(TRUE)
	TEST_ASSERT_NOTNULL(fake_anomaly.impact_area, "a fake anomaly announcement did not resolve an impact area")
	fake_anomaly.kill()
	qdel(fake_anomaly)

/// Earthquake damage must remain local and hit survivors of earlier explosions.
/obj/effect/earthquake_damage_test
	var/received_severity

/obj/effect/earthquake_damage_test/ex_act(severity, target, origin)
	received_severity = severity

/datum/unit_test/earthquake_damage_is_local/Run()
	var/turf/target = run_loc_floor_bottom_left
	var/obj/effect/earthquake_damage_test/inside = allocate(/obj/effect/earthquake_damage_test, target)
	var/obj/effect/earthquake_damage_test/outside = allocate(/obj/effect/earthquake_damage_test, get_step(target, EAST))
	var/old_explosion_id = target.explosion_id
	target.explosion_id = "earthquake_test_previous_blast"
	inside.acted_explosions = list(target.explosion_id)

	var/datum/round_event/earthquake/quake = new(FALSE)
	quake.epicenter = target
	quake.damage_turf(target, EXPLODE_LIGHT)
	var/restored_explosion_id = target.explosion_id
	target.explosion_id = old_explosion_id
	quake.kill()
	qdel(quake)

	TEST_ASSERT_EQUAL(inside.received_severity, EXPLODE_LIGHT, "Earthquake must damage contents even if they survived a previous blast")
	TEST_ASSERT_NULL(outside.received_severity, "Earthquake must not propagate a blast to neighboring tiles")
	TEST_ASSERT_EQUAL(restored_explosion_id, "earthquake_test_previous_blast", "Earthquake must preserve the previous explosion bookkeeping")

/// Fault generation must tolerate epicenters at the edge of the world.
/datum/unit_test/earthquake_fault_at_world_edge/Run()
	var/datum/round_event/earthquake/quake = new(FALSE)
	TEST_ASSERT(!length(quake.turfs_to_shred), "Fault must be prepared after admin options, not during New()")
	quake.epicenter = run_loc_floor_bottom_left
	quake.prepare_fault()
	TEST_ASSERT(quake.epicenter in quake.turfs_to_shred, "Fault must include its epicenter when it is solid ground")
	var/list/overlap = quake.turfs_to_shred & quake.edges
	for(var/turf/fault_turf as anything in quake.turfs_to_shred)
		TEST_ASSERT_EQUAL(fault_turf.z, quake.epicenter.z, "Fault must stay on its epicenter's z-level")
		TEST_ASSERT(!isspaceturf(fault_turf), "Fault must not include space")
		TEST_ASSERT(!isopenspaceturf(fault_turf), "Fault must not include existing holes")
	TEST_ASSERT(!length(overlap), "Fault and lightly damaged edges must not overlap")
	TEST_ASSERT(!(null in quake.underbelly), "A bottom-level fault must not add null turfs below itself")
	quake.epicenter = locate(1, 1, run_loc_floor_bottom_left.z)
	quake.prepare_fault()
	quake.kill()
	qdel(quake)

/// Only planetary stations with a station event landmark are eligible.
/datum/unit_test/earthquake_requires_planetary_map/Run()
	var/datum/round_event_control/earthquake/control = new
	control.earliest_start = 0
	control.min_players = 0
	control.wizardevent = SSdirector.wizardmode
	var/datum/director_signals/signals = new
	var/was_planetary = SSmapping.config.planetary
	var/list/old_spawns = GLOB.generic_event_spawns
	var/datum/space_level/test_level = SSmapping.get_level(run_loc_floor_bottom_left.z)
	var/list/old_traits = test_level.traits
	test_level.traits = old_traits.Copy()
	test_level.traits[ZTRAIT_STATION] = TRUE
	GLOB.generic_event_spawns = list()
	var/obj/effect/landmark/event_spawn/spawn_point = new(run_loc_floor_bottom_left)

	SSmapping.config.planetary = TRUE
	var/planet_eligible = control.can_fire(signals)
	SSmapping.config.planetary = FALSE
	var/space_eligible = control.can_fire(signals)
	SSmapping.config.planetary = TRUE
	test_level.traits[ZTRAIT_STATION] = FALSE
	var/away_eligible = control.can_fire(signals)
	qdel(spawn_point)
	test_level.traits[ZTRAIT_STATION] = TRUE
	var/empty_eligible = control.can_fire(signals)

	test_level.traits = old_traits
	GLOB.generic_event_spawns = old_spawns
	SSmapping.config.planetary = was_planetary
	qdel(control)
	qdel(signals)
	TEST_ASSERT(planet_eligible, "Earthquake must be available on a planetary station with an event landmark")
	TEST_ASSERT(!space_eligible, "Earthquake must not run naturally on a space station")
	TEST_ASSERT(!away_eligible, "An away mission event landmark must not enable a station earthquake")
	TEST_ASSERT(!empty_eligible, "Earthquake must not run without an event landmark")
