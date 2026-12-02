#define PARTY_COOLDOWN_LENGTH_MIN 6 MINUTES
#define PARTY_COOLDOWN_LENGTH_MAX 12 MINUTES


/datum/station_trait/lucky_winner
	name = "Lucky winner"
	metashop_name = "Главный приз"
	metashop_cost = 100
	trait_type = STATION_TRAIT_POSITIVE
	weight = 5
	show_in_report = TRUE
	report_message = "Ваша станция выиграла главный приз ежегодного благотворительного мероприятия. Бесплатные закуски будут доставляться в бар время от времени."
	trait_processes = TRUE
	COOLDOWN_DECLARE(party_cooldown)

/datum/station_trait/lucky_winner/on_round_start()
	. = ..()
	COOLDOWN_START(src, party_cooldown, rand(PARTY_COOLDOWN_LENGTH_MIN, PARTY_COOLDOWN_LENGTH_MAX))

/datum/station_trait/lucky_winner/process(delta_time)
	if(!COOLDOWN_FINISHED(src, party_cooldown))
		return

	COOLDOWN_START(src, party_cooldown, rand(PARTY_COOLDOWN_LENGTH_MIN, PARTY_COOLDOWN_LENGTH_MAX))

	var/area/area_to_spawn_in = pick(GLOB.bar_areas)
	var/turf/T = pick(area_to_spawn_in.contents)

	var/obj/structure/closet/supplypod/centcompod/toLaunch = new()
	var/obj/item/pizzabox/pizza_to_spawn = pick(list(/obj/item/pizzabox/margherita, /obj/item/pizzabox/mushroom, /obj/item/pizzabox/meat, /obj/item/pizzabox/vegetable, /obj/item/pizzabox/pineapple))
	new pizza_to_spawn(toLaunch)
	for(var/i in 1 to 6)
		if(prob(50))
			new /obj/item/reagent_containers/food/drinks/beer(toLaunch)
		else
			for(var/m in 1 to 2)
				var/obj/item/soda_to_spawn = pick(list(/obj/item/reagent_containers/food/drinks/soda_cans/sol_dry,
				/obj/item/reagent_containers/food/drinks/soda_cans/space_up,
				/obj/item/reagent_containers/food/drinks/soda_cans/starkist,
				/obj/item/reagent_containers/food/drinks/soda_cans/cola,
				/obj/item/reagent_containers/food/drinks/soda_cans/space_mountain_wind,
				/obj/item/reagent_containers/food/drinks/soda_cans/dr_gibb,
				/obj/item/reagent_containers/food/drinks/soda_cans/pwr_game))
				new soda_to_spawn(toLaunch)
	new /obj/effect/pod_landingzone(T, toLaunch)

/datum/station_trait/galactic_grant
	name = "Galactic grant"
	metashop_name = "Галактический грант"
	metashop_description = "В начале смены отдел снабжения получает от 10 000 до 20 000 кредитов."
	metashop_cost = 100
	trait_type = STATION_TRAIT_POSITIVE
	weight = 10
	show_in_report = TRUE
	report_message = "Your station has been selected for a special grant. Some extra funds has been made available to your cargo department."

/datum/station_trait/galactic_grant/on_round_start()
	var/datum/bank_account/cargo_bank = SSeconomy.get_dep_account(ACCOUNT_CAR)
	cargo_bank.credit(rand(10000, 20000), ECON_GRANT)

/datum/station_trait/premium_internals_box
	name = "Premium internals boxes"
	trait_type = STATION_TRAIT_POSITIVE
	weight = 10
	trait_flags = STATION_TRAIT_NO_LOBBY_PURCHASE // Boxes already placed on the map have populated their contents.
	show_in_report = TRUE
	report_message = "The internals boxes for your crew have been filled with bonus equipment."
	trait_to_give = STATION_TRAIT_PREMIUM_INTERNALS

/datum/station_trait/luxury_escape_pods
	name = "Luxury Escape Pods"
	trait_type = STATION_TRAIT_POSITIVE
	weight = 5
	trait_flags = STATION_TRAIT_NO_LOBBY_PURCHASE // Escape pod templates are selected when the map loads.
	show_in_report = TRUE
	report_message = "Due to good performance, we've provided your station with luxury escape pods."
	trait_to_give = STATION_TRAIT_BIGGER_PODS
	blacklist = list(/datum/station_trait/cramped_escape_pods)

/datum/station_trait/bountiful_bounties
	name = "Bountiful bounties"
	metashop_name = "Повышенные награды за поставки"
	metashop_description = "Отдел снабжения получает на 20% больше за выполнение заказов Центрального командования."
	metashop_cost = 100
	trait_type = STATION_TRAIT_POSITIVE
	weight = 5
	show_in_report = TRUE
	report_message = "It seems collectors in this system are extra keen to on bounties, and will pay more to see their completion."

/datum/station_trait/bountiful_bounties/on_round_start()
	SSeconomy.bounty_modifier *= 1.2

/datum/station_trait/strong_supply_lines
	name = "Strong supply lines"
	metashop_name = "Выгодные поставки"
	metashop_description = "Базовая стоимость грузовых заказов снижается на 20%."
	metashop_cost = 100
	trait_type = STATION_TRAIT_POSITIVE
	weight = 5
	show_in_report = TRUE
	report_message = "Prices are low in this system, BUY BUY BUY!"
	blacklist = list(/datum/station_trait/distant_supply_lines)


/datum/station_trait/strong_supply_lines/on_round_start()
	SSeconomy.pack_price_modifier *= 0.8

/datum/station_trait/scarves
	name = "Scarves"
	metashop_name = "Шарфы для экипажа"
	metashop_description = "При появлении на станции сотрудники получают случайные шарфы."
	metashop_cost = 25
	trait_type = STATION_TRAIT_POSITIVE
	weight = 25
	show_in_report = TRUE
	var/list/scarves

/datum/station_trait/scarves/New()
	. = ..()
	report_message = pick(
		"NanoTrasen проводит эксперимент, чтобы выяснить, улучшает ли тепло на шее моральное состояние сотрудников.",
		"После Недели космической моды шарфы - новый и особо горячий аксессуар",
		"Всем было совсем немного холодно, когда они собирались на станцию и это точно не связано с открытым холодильником.",
		"Станцию точно не атакуют пришельцы, хватающие за шею и маскирующиеся под шерсть. Определенно нет.",
		"Вы все получаете бесплатные шарфы. Не спрашивайте почему!",
		"На станцию правда была доставлена партия шарфов...",
	)
	scarves = typesof(/obj/item/clothing/neck/scarf) + list(
		/obj/item/clothing/neck/stripedredscarf,
		/obj/item/clothing/neck/stripedgreenscarf,
		/obj/item/clothing/neck/stripedbluescarf,
	)

	scarves -= /obj/item/clothing/neck/scarf/zomb // donator snowflake code--mayhaps we should make a glob for this or similar

	RegisterSignal(SSdcs, COMSIG_GLOB_JOB_AFTER_SPAWN, PROC_REF(on_job_after_spawn))


/datum/station_trait/scarves/proc/on_job_after_spawn(datum/source, datum/job/job, mob/living/spawned, client/player_client)
	SIGNAL_HANDLER
	var/scarf_type = pick(scarves)

	spawned.equip_to_slot_or_del(new scarf_type(spawned), ITEM_SLOT_NECK)


/datum/station_trait/filled_maint
	name = "Filled up maintenance"
	trait_type = STATION_TRAIT_POSITIVE
	weight = 5
	show_in_report = TRUE
	report_message = "Our workers accidentaly forgot more of their personal belongings in the maintenace areas."
	blacklist = list(/datum/station_trait/empty_maint)
	trait_to_give = STATION_TRAIT_FILLED_MAINT

	// This station trait is checked when loot drops initialize, so it's too late
	can_revert = FALSE

/datum/station_trait/quick_shuttle
	name = "Quick Shuttle"
	// metashop_name = "Быстрый грузовой шаттл"
	// metashop_description = "Время полёта грузового шаттла сокращается вдвое."
	// metashop_cost = 225
	trait_type = STATION_TRAIT_POSITIVE
	weight = 6
	show_in_report = TRUE
	report_message = "Due to proximity to our supply station, the cargo shuttle will have a quicker flight time to your cargo department."
	blacklist = list(/datum/station_trait/slow_shuttle)

/datum/station_trait/quick_shuttle/on_round_start()
	. = ..()
	SSshuttle.supply.callTime *= 0.5

/datum/station_trait/deathrattle_department
	name = "deathrattled department"
	metashop_description = "Сотрудники отдела получают импланты, которые сообщают коллегам по отделу о гибели носителя и передают координаты."
	trait_type = STATION_TRAIT_POSITIVE
	show_in_report = TRUE
	trait_flags = STATION_TRAIT_ABSTRACT
	blacklist = list(/datum/station_trait/deathrattle_all)

	var/department_to_apply_to
	var/department_name = "department"
	var/datum/deathrattle_group/deathrattle_group

/datum/station_trait/deathrattle_department/New()
	. = ..()
	deathrattle_group = new("[department_name] group")
	blacklist += subtypesof(/datum/station_trait/deathrattle_department) - type //All but ourselves
	report_message = "All members of [department_name] have received an implant to notify each other if one of them dies. This should help improve job-safety!"
	RegisterSignal(SSdcs, COMSIG_GLOB_JOB_AFTER_SPAWN, PROC_REF(on_job_after_spawn))

/datum/station_trait/deathrattle_department/proc/on_job_after_spawn(datum/source, datum/job/job, mob/living/living_mob, mob/M, joined_late)
	SIGNAL_HANDLER

	if(!(job.departments & department_to_apply_to))
		return

	var/obj/item/implant/deathrattle/implant_to_give = new()
	deathrattle_group.register(implant_to_give)
	implant_to_give.implant(living_mob, living_mob, TRUE, TRUE)


/datum/station_trait/deathrattle_department/service
	name = "deathrattled Service"
	metashop_name = "Импланты оповещения: сервисный отдел"
	metashop_cost = 100
	trait_flags = NONE
	weight = 1
	department_to_apply_to = DEPARTMENT_BITFLAG_SERVICE
	department_name = "Service"

/datum/station_trait/deathrattle_department/cargo
	name = "deathrattled Cargo"
	metashop_name = "Импланты оповещения: отдел снабжения"
	metashop_cost = 100
	trait_flags = NONE
	weight = 1
	department_to_apply_to = DEPARTMENT_BITFLAG_SUPPLY
	department_name = "Cargo"

/datum/station_trait/deathrattle_department/engineering
	name = "deathrattled Engineering"
	metashop_name = "Импланты оповещения: инженерный отдел"
	metashop_cost = 100
	trait_flags = NONE
	weight = 1
	department_to_apply_to = DEPARTMENT_BITFLAG_ENGINEERING
	department_name = "Engineering"

/datum/station_trait/deathrattle_department/command
	name = "deathrattled Command"
	metashop_name = "Импланты оповещения: командование"
	metashop_cost = 100
	trait_flags = NONE
	weight = 1
	department_to_apply_to = DEPARTMENT_BITFLAG_COMMAND
	department_name = "Command"

/datum/station_trait/deathrattle_department/science
	name = "deathrattled Science"
	metashop_name = "Импланты оповещения: научный отдел"
	metashop_cost = 100
	trait_flags = NONE
	weight = 1
	department_to_apply_to = DEPARTMENT_BITFLAG_SCIENCE
	department_name = "Science"

/datum/station_trait/deathrattle_department/security
	name = "deathrattled Security"
	metashop_name = "Импланты оповещения: служба безопасности"
	metashop_cost = 100
	trait_flags = NONE
	weight = 1
	department_to_apply_to = DEPARTMENT_BITFLAG_SECURITY
	department_name = "Security"

/datum/station_trait/deathrattle_department/medical
	name = "deathrattled Medical"
	metashop_name = "Импланты оповещения: медицинский отдел"
	metashop_cost = 100
	trait_flags = NONE
	weight = 1
	department_to_apply_to = DEPARTMENT_BITFLAG_MEDICAL
	department_name = "Medical"

/datum/station_trait/deathrattle_all
	name = "deathrattled station"
	metashop_name = "Импланты оповещения: вся станция"
	metashop_description = "Экипаж получает импланты, которые сообщают остальным носителям о гибели коллеги и передают координаты."
	metashop_cost = 500
	trait_type = STATION_TRAIT_POSITIVE
	show_in_report = TRUE
	weight = 45
	report_message = "All members of the station have received an implant to notify each other if one of them dies. This should help improve job-safety!"
	var/datum/deathrattle_group/deathrattle_group


/datum/station_trait/deathrattle_all/New()
	. = ..()
	deathrattle_group = new("station group")
	blacklist = subtypesof(/datum/station_trait/deathrattle_department)
	RegisterSignal(SSdcs, COMSIG_GLOB_JOB_AFTER_SPAWN, PROC_REF(on_job_after_spawn))

/datum/station_trait/deathrattle_all/proc/on_job_after_spawn(datum/source, datum/job/job, mob/living/living_mob, mob/M, joined_late)
	SIGNAL_HANDLER

	var/obj/item/implant/deathrattle/implant_to_give = new()
	deathrattle_group.register(implant_to_give)
	implant_to_give.implant(living_mob, living_mob, TRUE, TRUE)

/datum/station_trait/wallets
	name = "Cool Wallets!"
	metashop_name = "Блюспейс-бумажники"
	metashop_description = "Сотрудники с ID-картой при появлении на станции получают блюспейс-бумажник с их картой внутри."
	metashop_cost = 175
	trait_type = STATION_TRAIT_POSITIVE
	show_in_report = TRUE
	weight = 1
	report_message = "Пользоваться бумажником стало модно, поэтому каждому на станции выдали по особо крутому бумажнику!"

/datum/station_trait/wallets/New()
	. = ..()
	RegisterSignal(SSdcs, COMSIG_GLOB_JOB_AFTER_SPAWN, PROC_REF(on_job_after_spawn))

/datum/station_trait/wallets/proc/on_job_after_spawn(datum/source, datum/job/job, mob/living/living_mob, mob/M, joined_late)
	SIGNAL_HANDLER

	var/obj/item/card/id/id_card = living_mob.get_item_by_slot(ITEM_SLOT_ID)
	if(!istype(id_card))
		return

	living_mob.temporarilyRemoveItemFromInventory(id_card, force=TRUE)

	// "Doc, what's wrong with me?"
	var/obj/item/storage/wallet/bluespace/wallet = new(src)
	// "You've got a wallet embedded in your chest."
	wallet.add_fingerprint(living_mob, ignoregloves = TRUE)

	living_mob.equip_to_slot_if_possible(wallet, ITEM_SLOT_ID)

	id_card.forceMove(wallet)

	// Put our filthy fingerprints all over the contents
	for(var/obj/item/item in wallet)
		item.add_fingerprint(living_mob, ignoregloves = TRUE)
