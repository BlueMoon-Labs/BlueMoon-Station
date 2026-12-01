/datum/unit_test/metashop_station_trait/Run()
	var/old_state = SSticker.current_state
	var/old_mapvote_restart = SSticker.mapvote_restarter_in_progress
	SSticker.current_state = GAME_STATE_PREGAME
	SSticker.mapvote_restarter_in_progress = FALSE
	var/open_in_pregame = SSstation.trait_purchases_open()
	SSticker.mapvote_restarter_in_progress = TRUE
	var/open_during_restart = SSstation.trait_purchases_open()
	SSticker.current_state = GAME_STATE_SETTING_UP
	SSticker.mapvote_restarter_in_progress = FALSE
	var/open_during_setup = SSstation.trait_purchases_open()
	SSticker.current_state = old_state
	SSticker.mapvote_restarter_in_progress = old_mapvote_restart

	TEST_ASSERT(open_in_pregame, "Аспекты должны продаваться в предраундовом лобби.")
	TEST_ASSERT(!open_during_restart, "Лобби, ожидающее перезапуска, не должно продавать аспекты.")
	TEST_ASSERT(!open_during_setup, "Продажа аспектов должна закрываться до подготовки раунда.")
	TEST_ASSERT(!SSstation.can_purchase_trait(/datum/station_trait/overflow_job_bureaucracy), "Черты, зависящие от инициализации подсистем, продавать поздно.")
	TEST_ASSERT(!SSstation.can_purchase_trait(/datum/station_trait/deathrattle_department), "Абстрактные черты не должны быть доступны для покупки.")
	TEST_ASSERT(SSstation.can_purchase_trait(/datum/station_trait/strong_supply_lines), "Доступную черту без конфликтов можно купить.")
	var/datum/metadollar_shop/shop = new(null)
	allocated += shop
	var/list/aspects = shop.build_aspect_list()
	TEST_ASSERT(length(aspects), "Каталог должен содержать доступные аспекты.")
	var/regex/cyrillic = regex(@"[А-ЯЁа-яё]")
	for(var/list/aspect as anything in aspects)
		TEST_ASSERT(cyrillic.Find(aspect["name"], 1), "У аспекта [aspect["id"]] нет русского названия.")
		TEST_ASSERT(cyrillic.Find(aspect["desc"], 1), "У аспекта [aspect["id"]] нет русского описания.")
		TEST_ASSERT(length(aspect["sprite"]), "У аспекта [aspect["id"]] нет спрайта в метамагазине.")

	var/datum/station_trait/active_trait = allocate(/datum/station_trait/strong_supply_lines)
	SSstation.station_traits += active_trait
	TEST_ASSERT(!SSstation.can_purchase_trait(active_trait.type), "Активная черта не должна продаваться повторно.")
	TEST_ASSERT(!SSstation.can_purchase_trait(/datum/station_trait/distant_supply_lines), "Несовместимая черта не должна продаваться.")
	TEST_ASSERT(SSstation.can_purchase_trait(/datum/station_trait/bountiful_bounties), "Другие совместимые черты должны оставаться доступны.")
