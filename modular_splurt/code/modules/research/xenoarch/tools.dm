/obj/item/xenoarch
	name = "Parent Xenoarch"
	desc = "Для отладки. Базовый тип инструмента очистки."
	icon = 'modular_splurt/code/modules/research/xenoarch/tools.dmi'

/obj/item/xenoarch/clean/hammer
	name = "Parent hammer"
	desc = "Для отладки. Базовый тип молотка."
	var/cleandepth = 15
	var/cleanspeed = 15
	usesound = list('sound/effects/picaxe1.ogg', 'sound/effects/picaxe2.ogg', 'sound/effects/picaxe3.ogg')

/obj/item/xenoarch/clean/hammer/cm1
	name = "mining hammer cm1"
	desc = "удаляет 1 см материала."
	icon_state = "pick1"
	cleandepth = 1
	cleanspeed = 5

/obj/item/xenoarch/clean/hammer/cm2
	name = "mining hammer cm2"
	desc = "удаляет 2 см материала."
	icon_state = "pick2"
	cleandepth = 2
	cleanspeed = 10

/obj/item/xenoarch/clean/hammer/cm3
	name = "mining hammer cm3"
	desc = "удаляет 3 см материала."
	icon_state = "pick3"
	cleandepth = 3
	cleanspeed = 15

/obj/item/xenoarch/clean/hammer/cm4
	name = "mining hammer cm4"
	desc = "удаляет 4 см материала."
	icon_state = "pick4"
	cleandepth = 4
	cleanspeed = 20

/obj/item/xenoarch/clean/hammer/cm5
	name = "mining hammer cm5"
	desc = "удаляет 5 см материала."
	icon_state = "pick5"
	cleandepth = 5
	cleanspeed = 25

/obj/item/xenoarch/clean/hammer/cm6
	name = "mining hammer cm6"
	desc = "удаляет 6 см материала."
	icon_state = "pick6"
	cleandepth = 6
	cleanspeed = 30

/obj/item/xenoarch/clean/hammer/cm15
	name = "mining hammer cm15"
	desc = "удаляет 15 см материала."
	icon_state = "pick_hand"
	cleandepth = 15
	cleanspeed = 75

/obj/item/xenoarch/clean/hammer/advanced
	name = "advanced hammer"
	desc = "Удаляет слой породы заданной толщины."
	icon_state = "advpick"
	cleandepth = 30
	cleanspeed = 30
	usesound = 'sound/weapons/drill.ogg'

/obj/item/xenoarch/clean/hammer/advanced/attack_self(mob/living/carbon/user)
	var/depthchoice = input(user, "What depth would you like to mine with? (1-30)", "Change Dig Depth") as null|num
	if(depthchoice && (depthchoice > 0 && depthchoice <= 30))
		cleandepth = depthchoice
		cleanspeed = depthchoice
		desc = "Удаляет слой породы заданной толщины. Глубина выемки: [cleandepth] сантиметров."
		to_chat(user, "<span class='notice'>You set the dig depth of the hammer to [cleandepth] centimeters.</span>")
//

/obj/item/xenoarch/clean/brush
	name = "mining brush"
	desc = "счищает оставшуюся каменную крошку."
	icon_state = "pick_brush"
	var/brushspeed = 100
	usesound = 'sound/items/towelwipe.ogg'

/obj/item/xenoarch/clean/brush/basic
	brushspeed = 50

/obj/item/xenoarch/clean/brush/adv
	name = "advanced mining brush"
	icon_state = "advbrush"
	brushspeed = 10

//

/obj/item/xenoarch/help/scanner
	name = "mining scanner"
	desc = "Сканирует толщу камня с низкой точностью."
	icon_state = "scanner"
	usesound = 'sound/machines/chime.ogg'

/obj/item/xenoarch/help/scanneradv
	name = "advanced mining scanner"
	desc = "Сканирует толщу камня с высокой точностью."
	icon_state = "adv_scanner"
	usesound = 'sound/machines/chime.ogg'

/obj/item/xenoarch/help/measuring
	name = "measuring tape"
	desc = "Измеряет глубину выемки в камне."
	icon_state = "measuring"
	usesound = 'sound/items/poster_ripped.ogg'

/obj/item/xenoarch/help/research
	name = "research analyzer"
	desc = "Разбирает артефакты для исследования."
	icon_state = "researchscanner"
	usesound = 'sound/weapons/resonator_blast.ogg'

/obj/item/xenoarch/help/plant
	name = "fossil seed extractor"
	desc = "Берет окаменелости флоры и извлекает доисторические семена."
	icon_state = "plantscanner"
	usesound = 'sound/weapons/resonator_blast.ogg'

// Eventually, make it work on afterattack(atom/target, mob/user , proximity)
// I dont want to take more time currently though.
// Would have to create a list and then check if the item is in the list.

/obj/item/xenoarch/help/cargo
	name = "dimensional cargo scanner"
	desc = "Телепортирует предметы на продажу. Выручка за находки ксеноархеологии идёт бюджету науки, за всё остальное - карго."
	icon_state = "cargoscanner"
	usesound = 'sound/weapons/resonator_blast.ogg'
	/// Бюджет аванпоста, в который продаёт сканер; у станционного - нет
	var/budget_id
	/// Сколько стоять на месте, пока сканер аванпоста телепортирует вещь
	var/sell_delay = 0

/obj/item/xenoarch/help/cargo/afterattack(atom/target, mob/user , proximity)
	if(!proximity)
		return
	if(!istype(target,/obj/item))
		return
	if(!do_after(user, 300, target=target))
		to_chat(user,"You need to stand still to export items.")
		return
	export_target(target, user)

/obj/item/xenoarch/help/cargo/proc/export_target(obj/item/target, mob/user, apply_elastic = TRUE)
	var/datum/export_report/ex = new
	export_item_and_contents(target, EXPORT_CARGO, apply_elastic, dry_run = FALSE, external_report = ex)
	ex.settle_market()
	var/export_value = 0
	var/artifact_value = 0
	for(var/datum/export/E in ex.total_amount)
		var/export_text = E.total_printout(ex)
		if(!export_text)
			continue
		if(istype(E, /datum/export/artifacts))
			artifact_value += ex.total_value[E]
		else
			export_value += ex.total_value[E]
	if(artifact_value)
		SSeconomy.record_work(ACCOUNT_SCI, WORK_SCI_ARTIFACT, artifact_value, user, memo = "Артефакт: [target]")
	if(export_value)
		var/datum/bank_account/D = SSeconomy.get_dep_account(ACCOUNT_CAR)
		D?.credit(export_value, ECON_EXPORT, user, "Экспорт находки: [target]")
	to_chat(user,"The [target] disappears!")

//Bluemoon edit start:

/obj/item/xenoarch/help/cargo/ds
	name = "Syndicate cargo scanner"
	desc = "Телепортирует предметы на рынок сектора, выручка идёт в бюджет Deep Space. Подходящее под заказ аванпоста или открытый спецзаказ партнёра засчитывается в него."
	icon_state = "cargoscanner"
	usesound = 'sound/weapons/resonator_blast.ogg'
	budget_id = ACCOUNT_DS
	sell_delay = 3 SECONDS

/obj/item/xenoarch/help/cargo/ds/afterattack(atom/target, mob/user , proximity)
	scan_offstation(target, user, proximity)

/// Сдача сканером аванпоста: сразу подсказывает, куда уйдёт вещь, и телепортирует её, если постоять на месте.
/obj/item/xenoarch/help/cargo/proc/scan_offstation(atom/target, mob/user, proximity)
	if(!proximity || !isitem(target))
		return
	target.balloon_alert(user, econ_outpost_scan_destination(target, budget_id))
	if(!do_after(user, sell_delay, target = target))
		to_chat(user, "Тебе нужно стоять на месте, чтобы телепортировать предмет.")
		return
	sell_offstation(target, user, budget_id)

/obj/item/xenoarch/help/cargo/examine(mob/user)
	. = ..()
	. += span_notice("Продаёт по ценам рынка сектора: чем больше одного товара уже продано, тем дешевле его берут, спрос возвращается со временем.")
	if(!budget_id)
		return
	var/datum/bank_account/budget = SSeconomy.get_dep_account(budget_id)
	var/list/contracts = econ_outpost_contracts_examine(budget_id)
	. += span_notice("Перед телепортацией сканер подсказывает, куда уйдёт вещь: под заказ, под спецзаказ или на рынок. Экипаж станции платит со своей доли обычный налог.")
	. += span_notice(length(contracts) ? "Заказы аванпоста, награда идёт в [econ_budget_name(budget)], сдавшим - [SSeconomy.settings.contract_team_share]% от неё:<br>[jointext(contracts, "<br>")]" : "Заказов аванпоста сейчас нет, новые появятся с ротацией доски.")
	. += span_notice("Предмет под открытый спецзаказ партнёра сканер сдаёт в спецзаказ: оплата за штуки и маржа за них при выполнении - в [econ_budget_name(budget)], тебе лично [SSeconomy.settings.contract_team_share]% оплаты. Первая сдача берёт спецзаказ и запускает срок [SSmarket.offer_deadline_minutes] мин., не успеешь - маржи не будет. Купленное не засчитывается.")
	var/list/offers = list()
	for(var/datum/market_offer/offer as anything in SSmarket.all_offers())
		if(offer.pad_open())
			var/time_text = offer.accepted ? "взят, осталось [offer.time_left_text()]." : "до снятия [offer.time_left_text()], после первой сдачи срок станет [SSmarket.offer_deadline_minutes] мин."
			offers += "[offer.partner_name()]: [offer.requirement_text()], принято [offer.delivered] из [offer.quantity], [offer.unit_price] кр. за штуку сразу и [offer.unit_reward() - offer.unit_price] кр. за штуку при выполнении; [time_text]"
	. += span_notice(length(offers) ? "Открытые спецзаказы:<br>[jointext(offers, "<br>")]" : "Открытых спецзаказов партнёров сейчас нет.")

/// Продажа с аванпоста в бюджет account_id: сначала открытые спецзаказы партнёров, затем заказы аванпоста, остальное - на тот же рынок сектора, что у снабжения станции, цена падает от объёма продаж. Возвращает выручку рынка.
/obj/item/xenoarch/help/cargo/proc/sell_offstation(obj/item/target, mob/user, account_id)
	if(QDELETED(target))
		return 0
	var/target_name = "[target]"
	var/datum/bank_account/budget = SSeconomy.get_dep_account(account_id)
	var/offer_text = ""
	if(budget)
		var/datum/economy_ledger/ledger = SSeconomy.ledger
		var/income_before = ledger.outpost_flow(account_id)["in"]
		var/offer_units = econ_offers_ship(target, user, budget)
		ledger.note_outpost_income(account_id, "offers", ledger.outpost_flow(account_id)["in"] - income_before)
		if(offer_units)
			offer_text += " По спецзаказам партнёров принято [offer_units] шт., оплата - в [econ_budget_name(budget)]."
		var/list/contract_lines = QDELETED(target) ? null : econ_outpost_contracts_ship(target, user, account_id)
		if(length(contract_lines))
			offer_text += " Заказы аванпоста: [jointext(contract_lines, "; ")]."
	if(QDELETED(target))
		to_chat(user, "Ух ты, [target_name] пропало![offer_text]")
		return 0
	var/datum/export_report/ex = new
	export_item_and_contents(target, EXPORT_CARGO, dry_run = FALSE, external_report = ex)
	ex.settle_market()
	var/export_value = 0
	for(var/datum/export/E in ex.total_amount)
		var/export_text = E.total_printout(ex)
		if(!export_text)
			continue
		export_value += ex.total_value[E]
	if(budget?.credit(export_value, ECON_EXPORT, user, "Экспорт находки: [target_name]"))
		SSeconomy.ledger.note_outpost_income(account_id, "market", round(export_value))
	to_chat(user, "Ух ты, [target_name] пропало![offer_text] [export_value ? "Выручка рынка: [round(export_value)] кр." : "Покупателя на рынке не нашлось, выручки нет."]")
	return export_value

/// Строка приветствия гост-роли аванпоста о доходе бюджета account_id; только если у бюджета есть экспресс-консоль на уровне спавна.
/proc/econ_offstation_income_hint(mob/living/new_spawn, account_id)
	var/turf/spawn_turf = get_turf(new_spawn)
	if(!spawn_turf)
		return FALSE
	for(var/obj/machinery/computer/cargo/express/console in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/cargo/express))
		if(console.department_account == account_id && console.z == spawn_turf.z)
			to_chat(new_spawn, span_notice("Деньги в [econ_budget_name(SSeconomy.get_dep_account(account_id))] приносит сканер продажи: находки он продаёт на рынок, а заказы аванпоста и спецзаказы партнёров сдаёт с долей награды лично тебе. Что сейчас просят - в окне экспресс-консоли аванпоста, с неё же бюджет тратится на заказы."))
			return TRUE
	return FALSE

/obj/item/xenoarch/help/cargo/tarkoff
	name = "Experimental cargo scanner"
	desc = "Телепортирует предметы на рынок сектора, выручка идёт в бюджет Тарков Индастриз. Подходящее под заказ аванпоста или открытый спецзаказ партнёра засчитывается в него."
	icon_state = "cargoscanner"
	usesound = 'sound/weapons/resonator_blast.ogg'
	budget_id = ACCOUNT_TAR
	sell_delay = 4.5 SECONDS

/obj/item/xenoarch/help/cargo/tarkoff/afterattack(atom/target, mob/user , proximity)
	scan_offstation(target, user, proximity)

//Bluemoon edit end.

// Storage: Belt and Locker and Bag

/obj/item/storage/bag/strangerock
	name = "strange rock bag"
	desc = "Мешок для странных камней."
	icon = 'modular_splurt/code/modules/research/xenoarch/tools.dmi'
	icon_state = "rockbag"
	w_class = WEIGHT_CLASS_TINY
	resistance_flags = FLAMMABLE
	var/mob/listeningTo
	var/range = null

	var/spam_protection = FALSE //If this is TRUE, the holder won't receive any messages when they fail to pick up ore through crossing it

/obj/item/storage/bag/strangerock/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_w_class = WEIGHT_CLASS_GIGANTIC
	STR.allow_quick_empty = TRUE
	STR.max_combined_w_class = 200
	STR.max_items = 10
	STR.display_numerical_stacking = FALSE
	STR.can_hold = typecacheof(list(/obj/item/strangerock))


/obj/item/storage/bag/strangerock/equipped(mob/user)
	. = ..()
	if(listeningTo == user)
		return
	if(listeningTo)
		UnregisterSignal(listeningTo, COMSIG_MOVABLE_MOVED)
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(Pickup_rocks))
	listeningTo = user

/obj/item/storage/bag/strangerock/dropped(mob/user)
	. = ..()
	if(listeningTo)
		UnregisterSignal(listeningTo, COMSIG_MOVABLE_MOVED)
	listeningTo = null

/obj/item/storage/bag/strangerock/proc/Pickup_rocks(mob/living/user)
	var/show_message = FALSE
	var/turf/tile = user.loc
	if (!isturf(tile))
		return

	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	if(STR)
		for(var/A in tile)
			if (!is_type_in_typecache(A, STR.can_hold))
				continue
			else if(SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, A, user, TRUE))
				show_message = TRUE
			else
				if(!spam_protection)
					to_chat(user, "<span class='warning'>Your [name] is full and can't hold any more!</span>")
					spam_protection = TRUE
					continue
	if(show_message)
		playsound(user, "rustle", 50, TRUE)
		user.visible_message("<span class='notice'>[user] scoops up the rocks beneath [user.p_them()].</span>", \
			"<span class='notice'>You scoop up the rocks beneath you with your [name].</span>")
	spam_protection = FALSE

/obj/item/storage/bag/strangerockadv
	name = "bluespace strange rock bag"
	desc = "Мешок для странных камней."
	icon = 'modular_splurt/code/modules/research/xenoarch/tools.dmi'
	icon_state = "rockbagadv"
	w_class = WEIGHT_CLASS_TINY
	resistance_flags = FIRE_PROOF | ACID_PROOF
	var/mob/listeningTo
	var/range = null

	var/spam_protection = FALSE //If this is TRUE, the holder won't receive any messages when they fail to pick up ore through crossing it

/obj/item/storage/bag/strangerockadv/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_w_class = WEIGHT_CLASS_GIGANTIC
	STR.allow_quick_empty = TRUE
	STR.max_combined_w_class = 1000
	STR.max_items = 50
	STR.display_numerical_stacking = FALSE
	STR.can_hold = typecacheof(list(/obj/item/strangerock))

/obj/item/storage/bag/strangerockadv/equipped(mob/user)
	. = ..()
	if(listeningTo == user)
		return
	if(listeningTo)
		UnregisterSignal(listeningTo, COMSIG_MOVABLE_MOVED)
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(Pickup_rocks))
	listeningTo = user

/obj/item/storage/bag/strangerockadv/dropped(mob/user)
	. = ..()
	if(listeningTo)
		UnregisterSignal(listeningTo, COMSIG_MOVABLE_MOVED)
	listeningTo = null

/obj/item/storage/bag/strangerockadv/proc/Pickup_rocks(mob/living/user)
	var/show_message = FALSE
	var/turf/tile = user.loc
	if (!isturf(tile))
		return

	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	if(STR)
		for(var/A in tile)
			if (!is_type_in_typecache(A, STR.can_hold))
				continue
			else if(SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, A, user, TRUE))
				show_message = TRUE
			else
				if(!spam_protection)
					to_chat(user, "<span class='warning'>Your [name] is full and can't hold any more!</span>")
					spam_protection = TRUE
					continue
	if(show_message)
		playsound(user, "rustle", 50, TRUE)
		user.visible_message("<span class='notice'>[user] scoops up the rocks beneath [user.p_them()].</span>", \
			"<span class='notice'>You scoop up the rocks beneath you with your [name].</span>")
	spam_protection = FALSE

//

/obj/item/storage/belt/xenoarch
	name = "xenoarchaeologist belt"
	desc = "используется для хранения инструментов для ксеноархеологии."
	icon = 'modular_splurt/code/modules/research/xenoarch/tools.dmi'
	icon_state = "miningbelt"

/obj/item/storage/belt/xenoarch/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	var/static/list/can_hold = typecacheof(list(
		/obj/item/xenoarch/help,
		/obj/item/xenoarch/clean,
		/obj/item/t_scanner/adv_mining_scanner,
		/obj/item/gps
		))
	STR.can_hold = can_hold
	STR.max_items = 12
	STR.max_w_class = WEIGHT_CLASS_BULKY
	STR.max_combined_w_class = 200

/obj/item/storage/belt/xenoarch/full/PopulateContents()
	new /obj/item/xenoarch/help/measuring(src)
	new /obj/item/xenoarch/help/scanner(src)
	new /obj/item/xenoarch/clean/brush/basic(src)
	new /obj/item/xenoarch/clean/hammer/cm15(src)
	new /obj/item/xenoarch/clean/hammer/cm6(src)
	new /obj/item/xenoarch/clean/hammer/cm5(src)
	new /obj/item/xenoarch/clean/hammer/cm4(src)
	new /obj/item/xenoarch/clean/hammer/cm3(src)
	new /obj/item/xenoarch/clean/hammer/cm2(src)
	new /obj/item/xenoarch/clean/hammer/cm1(src)
	new /obj/item/t_scanner/adv_mining_scanner/lesser(src)
	new /obj/item/gps(src)
	return

/obj/structure/closet/wardrobe/xenoarch
	name = "xenoarchaeologist wardrobe"
	icon_state = "science"
	icon_door = "science"

/obj/structure/closet/wardrobe/xenoarch/PopulateContents()
	new /obj/item/xenoarch/help/measuring(src)
	new /obj/item/xenoarch/help/scanner(src)
	new /obj/item/xenoarch/clean/brush/basic(src)
	new /obj/item/xenoarch/clean/hammer/cm15(src)
	new /obj/item/xenoarch/clean/hammer/cm6(src)
	new /obj/item/xenoarch/clean/hammer/cm5(src)
	new /obj/item/xenoarch/clean/hammer/cm4(src)
	new /obj/item/xenoarch/clean/hammer/cm3(src)
	new /obj/item/xenoarch/clean/hammer/cm2(src)
	new /obj/item/xenoarch/clean/hammer/cm1(src)
	new /obj/item/pickaxe(src)
	new /obj/item/t_scanner/adv_mining_scanner/lesser(src)
	new /obj/item/gps(src)
	new /obj/item/storage/belt/xenoarch(src)
	new /obj/item/storage/bag/strangerock(src)
	return

//

//Research WEB

/datum/techweb_node/xenoarchtools
	id = "xenoarchtools"
	display_name = "Xenoarchaeology Tools"
	description = "Инструменты ксеноархеологии, которые используются для ксеноархеологии — кто бы мог подумать."
	prereq_ids = list("base")
	design_ids = list("hammercm1","hammercm2","hammercm3","hammercm4","hammercm5","hammercm6","hammercm15","hammerbrush","xenoscanner","xenomeasure","xenobelt","xenorockback")
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 750)

/datum/techweb_node/portxenoarch
	id = "portxenoarch"
	display_name = "Portable Xenoarchaeology Tools"
	description = "Инструменты для извлечения семян и получения очков исследований."
	prereq_ids = list("xenoarchtools")
	design_ids = list("xenoresearch","xenoplant")
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 1000)

/datum/techweb_node/advportcargo
	id = "advportcargo"
	display_name = "Advanced Cargo Technology"
	description = "Инструмент для продажи вещей без шаттла. Осторожно с его использованием."
	prereq_ids = list("portxenoarch")
	design_ids = list("advcargoscanner")
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 5000)

/datum/techweb_node/advxenoarch
	id = "advxenoarch"
	display_name = "Advanced Xenoarchaeology Tools"
	description = "Инструменты, которые облегчат раскопки и извлечение артефактов."
	prereq_ids = list("xenoarchtools")
	design_ids = list("advxenoscanner","hammercmadv","hammerbrushadv","xenorockbackadv")
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 3000)

//Research DESIGNS

/datum/design/hammercm1
	name = "Hammer cm1"
	desc = "Молоток, разрушающий слой породы толщиной 1 см."
	id = "hammercm1"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 500)
	build_path = /obj/item/xenoarch/clean/hammer/cm1
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/hammercm2
	name = "Hammer cm2"
	desc = "Молоток, разрушающий слой породы толщиной 2 см."
	id = "hammercm2"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 500)
	build_path = /obj/item/xenoarch/clean/hammer/cm2
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/hammercm3
	name = "Hammer cm3"
	desc = "Молоток, разрушающий слой породы толщиной 3 см."
	id = "hammercm3"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 500)
	build_path = /obj/item/xenoarch/clean/hammer/cm3
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/hammercm4
	name = "Hammer cm4"
	desc = "Молоток, разрушающий слой породы толщиной 4 см."
	id = "hammercm4"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 500)
	build_path = /obj/item/xenoarch/clean/hammer/cm4
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/hammercm5
	name = "Hammer cm5"
	desc = "Молоток, разрушающий слой породы толщиной 5 см."
	id = "hammercm5"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 500)
	build_path = /obj/item/xenoarch/clean/hammer/cm5
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/hammercm6
	name = "Hammer cm6"
	desc = "Молоток, разрушающий слой породы толщиной 6 см."
	id = "hammercm6"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 500)
	build_path = /obj/item/xenoarch/clean/hammer/cm6
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/hammercm15
	name = "Hammer cm15"
	desc = "Молоток, разрушающий слой породы толщиной 15 см."
	id = "hammercm15"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 500)
	build_path = /obj/item/xenoarch/clean/hammer/cm15
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/hammercmadv
	name = "Advanced Hammer"
	desc = "Молоток, разрушающий слой породы толщиной до 30 см."
	id = "hammercmadv"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 1500)
	build_path = /obj/item/xenoarch/clean/hammer/advanced
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/cleanbrush
	name = "Brush"
	desc = "Щётка для удаления каменной крошки."
	id = "hammerbrush"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 500)
	build_path = /obj/item/xenoarch/clean/brush/basic
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/cleanbrushadv
	name = "Advanced Brush"
	desc = "Щётка для удаления каменной крошки."
	id = "hammerbrushadv"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 1500)
	build_path = /obj/item/xenoarch/clean/brush/adv
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

// Designs for tools

/datum/design/xenoscanner
	name = "Mining Scanner"
	desc = "Инструмент, сканирующий глубину горных пород."
	id = "xenoscanner"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 500)
	build_path = /obj/item/xenoarch/help/scanner
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/advxenoscanner
	name = "Advanced Mining Scanner"
	desc = "Инструмент, сканирующий глубину горных пород."
	id = "advxenoscanner"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 1500)
	build_path = /obj/item/xenoarch/help/scanneradv
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/xenomeasure
	name = "Measuring Tape"
	desc = "Инструмент для измерения глубины выемки в камне."
	id = "xenomeasure"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 500)
	build_path = /obj/item/xenoarch/help/measuring
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/xenoresearch
	name = "Research Scanner"
	desc = "Инструмент, используемый для получения очков исследования из артефактов."
	id = "xenoresearch"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 1000)
	build_path = /obj/item/xenoarch/help/research
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/xenoplant
	name = "Fossil Seed Extractor"
	desc = "Инструмент для извлечения семян из доисторических окаменелостей."
	id = "xenoplant"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 1000)
	build_path = /obj/item/xenoarch/help/plant
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/advcargoscanner
	name = "Cargo Scanner"
	desc = "Инструмент, используемый для виртуальной продажи предметов."
	id = "advcargoscanner"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 1000, /datum/material/bluespace = 1000)
	build_path = /obj/item/xenoarch/help/cargo
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_CARGO

/datum/design/xenobelt
	name = "Xenoarchaeology Belt"
	desc = "Пояс, используемый для хранения некоторых инструментов ксеноархов."
	id = "xenobelt"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 2000)
	build_path = /obj/item/storage/belt/xenoarch
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/xenorockback
	name = "Xenoarchaeology Strange Rock Bag"
	desc = "Сумка для хранения 10 странных камней."
	id = "xenorockback"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 2000)
	build_path = /obj/item/storage/bag/strangerock
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_CARGO

/datum/design/xenorockbackadv
	name = "Xenoarchaeology Bluespace Strange Rock Bag"
	desc = "Блюспейс-сумка для хранения 50 странных камней."
	id = "xenorockbackadv"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 2000, /datum/material/bluespace = 1000)
	build_path = /obj/item/storage/bag/strangerockadv
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_CARGO

