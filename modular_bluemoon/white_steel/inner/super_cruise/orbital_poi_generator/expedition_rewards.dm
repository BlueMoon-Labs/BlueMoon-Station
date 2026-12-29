// Очередь принадлежит SSorbits; груз не является покупкой и не проходит списание денег.
/datum/expedition_reward
	var/pack_type
	var/crate_type
	var/mission_name
	var/mission_id
	var/difficulty_level
	var/vanguard_bonus = FALSE
	var/reward_department
	var/department_title
	var/list/trophy_types
	var/delivery_note

/datum/expedition_reward/New(datum/orbital_objective/objective, bonus = FALSE)
	. = ..()
	mission_name = objective.name
	mission_id = objective.id
	difficulty_level = objective.difficulty_level
	vanguard_bonus = bonus
	reward_department = objective.reward_department
	trophy_types = objective.reward_trophy_types.Copy()
	var/datum/expedition_difficulty/difficulty = SSorbits.expedition_difficulties[difficulty_level]
	var/list/department = difficulty.department_details[reward_department]
	department_title = LAZYACCESS(department, "title")
	var/reward_type
	if(bonus)
		reward_type = length(difficulty.bonus_rewards) ? pickweight(difficulty.bonus_rewards) : /obj/structure/closet/crate/secure/expedition_vanguard
	else
		var/list/pool = difficulty.department_reward_pools[reward_department]
		reward_type = length(pool) ? pickweight(pool) : /obj/structure/closet/crate/expedition_department
	if(ispath(reward_type, /datum/supply_pack))
		pack_type = reward_type
	else if(ispath(reward_type, /obj/structure/closet/crate))
		crate_type = reward_type

/datum/expedition_reward/proc/deliver(turf/destination)
	if(!isopenturf(destination) || is_blocked_turf(destination))
		return FALSE
	var/obj/structure/closet/crate/crate
	if(pack_type)
		var/datum/supply_pack/pack = new pack_type()
		// Бонус адресован Авангарду: не наследуем недоступный ему замок отдела.
		if(vanguard_bonus)
			pack.crate_type = /obj/structure/closet/crate/secure
			pack.access = ACCESS_GATEWAY
			pack.access_any = FALSE
		crate = pack.generate(destination)
		qdel(pack)
	else if(crate_type)
		crate = new crate_type(destination)
	if(!crate)
		return FALSE
	if(istype(crate, /obj/structure/closet/crate/secure/expedition_vanguard))
		var/obj/structure/closet/crate/secure/expedition_vanguard/bonus_crate = crate
		bonus_crate.fill_expedition_reward(src)
	else if(istype(crate, /obj/structure/closet/crate/expedition_department))
		crate.name = "[department_title] — expedition reward T[difficulty_level]"
		delivery_note = "Пул наград отдела «[department_title]» для тира [difficulty_level] ещё не заполнен. Этот ящик — пустой шаблон."
	econ_mark_imported(crate)
	crate.econ_imported = TRUE
	var/obj/item/paper/notice = new(crate)
	notice.name = "Expedition reward manifest"
	notice.add_raw_text("<h3>Награда за экспедицию</h3>Контракт №[mission_id]: [mission_name].<br>Уровень сложности: [difficulty_level].<br>[vanguard_bonus ? "Дополнительное снабжение Авангарда. Доступ: гейтвэй." : "Основная награда станции. Выбранный отдел: [department_title]."]<br>Поставка бесплатная: кредиты и очки за миссию не начисляются.[delivery_note ? "<br>[delivery_note]" : ""]")
	notice.update_appearance()
	crate.set_manifest(notice)
	crate.update_appearance()
	log_game("Награда экспедиции #[mission_id], сложность [difficulty_level], бонус [vanguard_bonus]: [crate.type] доставлен на шаттл снабжения.")
	return TRUE

// Сохраняем допустимые трофеи фактически созданных врагов, включая редкие замены.
/datum/orbital_objective/proc/record_reward_trophies(mob/living/enemy)
	if(!istype(enemy, /mob/living/simple_animal/hostile))
		return
	var/mob/living/simple_animal/hostile/hostile = enemy
	for(var/item_type in hostile.random_loot)
		if(ispath(item_type, /obj/item/broken) && hostile.random_loot[item_type] > 0)
			reward_trophy_types |= item_type
	if(istype(hostile, /mob/living/simple_animal/hostile/retaliate/poison/terror_spider))
		var/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/spider = hostile
		switch(spider.spider_tier)
			if(TS_TIER_1)
				reward_trophy_types |= /obj/item/broken/terror_spider_egg/tier1
			if(TS_TIER_2)
				reward_trophy_types |= /obj/item/broken/terror_spider_egg/tier2
			if(TS_TIER_3)
				reward_trophy_types |= /obj/item/broken/terror_spider_egg/tier3
			else
				reward_trophy_types |= /obj/item/broken/terror_spider_egg/tier4
	if(istype(hostile, /mob/living/simple_animal/hostile/brute) || istype(hostile, /mob/living/simple_animal/hostile/grunt) || istype(hostile, /mob/living/simple_animal/hostile/spider))
		reward_trophy_types |= /obj/item/broken/necromorph_biomass
		if(istype(hostile, /mob/living/simple_animal/hostile/brute))
			reward_trophy_types |= /obj/item/broken/necromorph_biomass/dense

/obj/structure/closet/crate/expedition_department
	name = "department expedition reward crate"
	desc = "Шаблон снабжения выбранного отдела. Таблица содержимого пока не задана."

/obj/structure/closet/crate/secure/expedition_vanguard
	name = "vanguard expedition reward crate"
	desc = "Дополнительное снабжение Авангарда. Таблица содержимого этого тира пока не задана."
	req_access = list(ACCESS_GATEWAY)

/obj/structure/closet/crate/secure/expedition_vanguard/proc/fill_expedition_reward(datum/expedition_reward/reward)
	reward.delivery_note = "Таблица бонусов Авангарда для тира [reward.difficulty_level] ещё не заполнена. Этот ящик — пустой шаблон."

/obj/structure/closet/crate/secure/expedition_vanguard/research
	name = "vanguard research disk crate"
	desc = "Диски с технологиями, которые станция ещё не изучила на момент отправки груза."
	var/minimum_disks = 3
	var/maximum_disks = 7

/obj/structure/closet/crate/secure/expedition_vanguard/research/fill_expedition_reward(datum/expedition_reward/reward)
	var/list/valid_nodes = list()
	for(var/node_id in SSresearch.techweb_nodes)
		if(node_id == "ERROR" || SSresearch.techweb_nodes_starting[node_id] || SSresearch.techweb_nodes_experimental[node_id])
			continue
		if(!SSresearch.science_tech.isNodeResearchedID(node_id))
			valid_nodes += node_id
	var/requested_count = rand(minimum_disks, maximum_disks)
	var/delivered_count = min(requested_count, length(valid_nodes))
	for(var/index in 1 to delivered_count)
		var/node_id = pick_n_take(valid_nodes)
		new /obj/item/disk/tech_disk/research(src, node_id)
		SSorbits.generated_research_nodes[node_id] = TRUE
	if(delivered_count < requested_count)
		reward.delivery_note = "Доступных неизученных технологий недостаточно: дисков выдано [delivered_count] из [requested_count]. Изученные технологии и дубликаты не добавлены."

/obj/structure/closet/crate/secure/expedition_vanguard/trophies
	name = "vanguard mission trophy crate"
	desc = "Трофеи противников, встреченных в завершённой экспедиции."
	var/minimum_trophies = 5
	var/maximum_trophies = 8

/obj/structure/closet/crate/secure/expedition_vanguard/trophies/fill_expedition_reward(datum/expedition_reward/reward)
	if(!length(reward.trophy_types))
		reward.delivery_note = "У созданных противников этой миссии нет настроенных трофеев. Замена другой наградой пока не задана."
		return
	for(var/index in 1 to rand(minimum_trophies, maximum_trophies))
		var/item_type = pick(reward.trophy_types)
		new item_type(src)

/obj/structure/closet/crate/secure/expedition_vanguard/resources
	name = "vanguard resource crate"
	desc = "По 100 единиц стандартных ресурсов и 10 блюспейс-кристаллов."
	var/resource_amount = 100
	var/bluespace_amount = 10
	var/static/list/resource_types = list(
		/obj/item/stack/sheet/metal,
		/obj/item/stack/sheet/glass,
		/obj/item/stack/sheet/plasteel,
		/obj/item/stack/sheet/plastic,
		/obj/item/stack/sheet/mineral/silver,
		/obj/item/stack/sheet/mineral/gold,
		/obj/item/stack/sheet/mineral/diamond,
		/obj/item/stack/sheet/mineral/uranium,
		/obj/item/stack/sheet/mineral/plasma,
		/obj/item/stack/sheet/mineral/titanium,
		/obj/item/stack/sheet/mineral/plastitanium,
		/obj/item/stack/sheet/mineral/bananium,
	)

/obj/structure/closet/crate/secure/expedition_vanguard/resources/fill_expedition_reward(datum/expedition_reward/reward)
	// Стек сам делит количество на стопки в пределах max_amount.
	for(var/resource_type in resource_types)
		new resource_type(src, resource_amount, FALSE)
	new /obj/item/stack/sheet/bluespace_crystal(src, bluespace_amount, FALSE)

/obj/structure/closet/crate/secure/expedition_vanguard/weapons
	name = "vanguard class weapon crate"
	desc = "По одному образцу оружия из классовых наборов Авангарда. Состав временный."
	var/list/weapon_types = list(
		/obj/item/gun/ballistic/automatic/laser/vanguard,
		/obj/item/gun/ballistic/automatic/pistol/sigsauer,
		/obj/item/gun/microfusion/mcr01/advanced/vanguard_sniper,
		/obj/item/melee/sabre/proton_cutter,
		/obj/item/melee/tomahawk,
		/obj/item/kitchen/knife/combat/marksman,
		/obj/item/grenade/exploration,
	)

/obj/structure/closet/crate/secure/expedition_vanguard/weapons/fill_expedition_reward(datum/expedition_reward/reward)
	for(var/weapon_type in weapon_types)
		new weapon_type(src)

// Эти ящики намеренно не являются supply_pack и отсутствуют во всех каталогах карго.
// Наполнение каждого шаблона задаётся отдельно через reward_contents.
/obj/structure/closet/crate/secure/expedition_elite
	name = "elite expedition reward crate"
	desc = "Уникальная награда за экспедицию IV уровня. Это пока пустой шаблон: содержимое будет добавлено позднее."
	req_access = list(ACCESS_GATEWAY)
	var/list/reward_contents = list()

/obj/structure/closet/crate/secure/expedition_elite/PopulateContents()
	. = ..()
	for(var/item_type in reward_contents)
		new item_type(src)

/obj/structure/closet/crate/secure/expedition_elite/assault
	name = "elite expedition assault crate"
	reward_contents = list()

/obj/structure/closet/crate/secure/expedition_elite/support
	name = "elite expedition support crate"
	reward_contents = list()

/obj/structure/closet/crate/secure/expedition_elite/research
	name = "elite expedition research crate"
	reward_contents = list()
