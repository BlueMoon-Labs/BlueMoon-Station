/datum/unit_test/metashop_station_trait/Run()
	var/old_state = SSticker.current_state
	var/old_mapvote_restart = SSticker.mapvote_restarter_in_progress
	var/list/old_buyers = SSstation.metashop_aspect_buyers
	SSstation.metashop_aspect_buyers = list()
	SSticker.current_state = GAME_STATE_PREGAME
	SSticker.mapvote_restarter_in_progress = FALSE
	var/open_in_pregame = SSstation.trait_purchases_open()
	var/first_purchase = SSstation.metashop_aspect_purchase_block("aspectbuyer")
	SSstation.metashop_aspect_buyers += "aspectbuyer"
	var/repeat_purchase = SSstation.metashop_aspect_purchase_block("aspectbuyer")
	for(var/index in 2 to METASHOP_ASPECT_ROUND_LIMIT)
		SSstation.metashop_aspect_buyers += "aspectbuyer[index]"
	var/extra_purchase = SSstation.metashop_aspect_purchase_block("anotherbuyer")
	SSticker.mapvote_restarter_in_progress = TRUE
	var/open_during_restart = SSstation.trait_purchases_open()
	SSticker.current_state = GAME_STATE_SETTING_UP
	SSticker.mapvote_restarter_in_progress = FALSE
	var/open_during_setup = SSstation.trait_purchases_open()
	SSticker.current_state = old_state
	SSticker.mapvote_restarter_in_progress = old_mapvote_restart
	SSstation.metashop_aspect_buyers = old_buyers

	TEST_ASSERT(open_in_pregame, "Аспекты должны продаваться в предраундовом лобби.")
	TEST_ASSERT(!open_during_restart, "Лобби, ожидающее перезапуска, не должно продавать аспекты.")
	TEST_ASSERT(!open_during_setup, "Продажа аспектов должна закрываться до подготовки раунда.")
	TEST_ASSERT_NULL(first_purchase, "Игрок должен иметь возможность купить первый аспект в лобби.")
	TEST_ASSERT(repeat_purchase, "Один игрок не должен покупать больше одного аспекта.")
	TEST_ASSERT(extra_purchase, "Достигнутый лимит смены должен блокировать новых покупателей.")
	TEST_ASSERT(!SSstation.can_purchase_trait(/datum/station_trait/overflow_job_bureaucracy), "Черты, зависящие от инициализации подсистем, продавать поздно.")
	TEST_ASSERT(!SSstation.can_purchase_trait(/datum/station_trait/deathrattle_department), "Абстрактные черты не должны быть доступны для покупки.")
	TEST_ASSERT(SSstation.can_purchase_trait(/datum/station_trait/strong_supply_lines), "Доступную черту без конфликтов можно купить.")
	var/datum/metadollar_shop/shop = new(null)
	allocated += shop
	var/list/aspects = shop.build_aspect_list()
	TEST_ASSERT(length(aspects), "Каталог должен содержать доступные аспекты.")
	var/regex/cyrillic = regex(@"[А-ЯЁа-яё]")
	var/list/prices = list()
	for(var/list/aspect as anything in aspects)
		TEST_ASSERT(cyrillic.Find(aspect["name"], 1), "У аспекта [aspect["id"]] нет русского названия.")
		TEST_ASSERT(cyrillic.Find(aspect["desc"], 1), "У аспекта [aspect["id"]] нет русского описания.")
		TEST_ASSERT(length(aspect["sprite"]), "У аспекта [aspect["id"]] нет спрайта в метамагазине.")
		var/cost = aspect["cost"]
		TEST_ASSERT(isnum(cost) && cost >= 25 && cost <= 500, "Цена аспекта [aspect["id"]] должна быть от 25 до 500 М$.")
		var/datum/station_trait/trait_path = text2path(aspect["id"])
		TEST_ASSERT_EQUAL(cost, initial(trait_path.metashop_cost), "Цена аспекта должна совпадать с каталогом.")
		prices[aspect["id"]] = cost
	TEST_ASSERT_EQUAL(prices["/datum/station_trait/scarves"], 25, "Шарфы должны стоить 25 М$.")
	TEST_ASSERT_EQUAL(prices["/datum/station_trait/radiation_contamination"], 500, "Утечка должна стоить 500 М$.")

	var/datum/station_trait/active_trait = allocate(/datum/station_trait/strong_supply_lines)
	SSstation.station_traits += active_trait
	TEST_ASSERT(!SSstation.can_purchase_trait(active_trait.type), "Активная черта не должна продаваться повторно.")
	TEST_ASSERT(!SSstation.can_purchase_trait(/datum/station_trait/distant_supply_lines), "Несовместимая черта не должна продаваться.")
	TEST_ASSERT(SSstation.can_purchase_trait(/datum/station_trait/bountiful_bounties), "Другие совместимые черты должны оставаться доступны.")

	var/datum/station_trait/blackout/active_hazard = allocate(/datum/station_trait/blackout)
	SSstation.station_traits += active_hazard
	TEST_ASSERT(SSstation.metashop_aspect_hazard_block(/datum/station_trait/radiation_contamination), "Активное осложнение должно блокировать покупку другого опасного аспекта.")
	TEST_ASSERT_NULL(SSstation.metashop_aspect_hazard_block(/datum/station_trait/scarves), "Активное осложнение не должно блокировать косметику.")

	var/datum/round_event_control/carp_migration/carp_event = allocate(/datum/round_event_control/carp_migration)
	TEST_ASSERT_EQUAL(carp_event.signal_procs?[SSticker]?[COMSIG_TICKER_ROUND_STARTING], TYPE_PROC_REF(/datum/round_event_control/carp_migration, apply_station_trait), "Миграция карпов должна применять аспект по сигналу старта раунда от тикера.")
	var/base_weight = carp_event.weight
	var/base_max_occurrences = carp_event.max_occurrences
	var/base_earliest_start = carp_event.earliest_start

	carp_event.apply_station_trait()
	TEST_ASSERT_EQUAL(carp_event.weight, base_weight, "Без аспекта вес события не должен меняться.")
	TEST_ASSERT_EQUAL(carp_event.max_occurrences, base_max_occurrences, "Без аспекта лимит появлений не должен меняться.")
	TEST_ASSERT_EQUAL(carp_event.earliest_start, base_earliest_start, "Без аспекта время первого появления не должно меняться.")

	var/datum/station_trait/carp_infestation/carp_trait = allocate(/datum/station_trait/carp_infestation)
	carp_event.apply_station_trait()
	carp_trait.revert()
	TEST_ASSERT_EQUAL(carp_event.weight, base_weight * 3, "Нашествие карпов должно усиливать событие при старте смены.")
	TEST_ASSERT_EQUAL(carp_event.max_occurrences, base_max_occurrences * 2, "Нашествие карпов должно удваивать лимит появлений.")
	TEST_ASSERT_EQUAL(carp_event.earliest_start, base_earliest_start * 0.5, "Нашествие карпов должно позволять событию начаться вдвое раньше.")
