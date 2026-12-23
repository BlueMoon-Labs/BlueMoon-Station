// Очередь принадлежит SSorbits; груз не является покупкой и не проходит списание денег.
/datum/expedition_reward
	var/pack_type
	var/crate_type
	var/mission_name
	var/mission_id
	var/difficulty_level
	var/vanguard_bonus = FALSE

/datum/expedition_reward/New(datum/orbital_objective/objective, bonus = FALSE)
	. = ..()
	mission_name = objective.name
	mission_id = objective.id
	difficulty_level = objective.difficulty_level
	vanguard_bonus = bonus
	var/datum/expedition_difficulty/difficulty = SSorbits.expedition_difficulties[difficulty_level]
	if(bonus)
		pack_type = pick(difficulty.bonus_packs)
	else if(length(difficulty.reward_crates))
		crate_type = pick(difficulty.reward_crates)
	else
		pack_type = pick(difficulty.reward_packs)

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
	econ_mark_imported(crate)
	crate.econ_imported = TRUE
	var/obj/item/paper/notice = new(crate)
	notice.name = "Expedition reward manifest"
	notice.add_raw_text("<h3>Награда за экспедицию</h3>Контракт №[mission_id]: [mission_name].<br>Уровень сложности: [difficulty_level].<br>[vanguard_bonus ? "Дополнительное снабжение Авангарда. Доступ: гейтвэй." : "Основная награда станции."]<br>Поставка бесплатная: кредиты и очки за миссию не начисляются.")
	notice.update_appearance()
	crate.set_manifest(notice)
	crate.update_appearance()
	log_game("Награда экспедиции #[mission_id], сложность [difficulty_level], бонус [vanguard_bonus]: [crate.type] доставлен на шаттл снабжения.")
	return TRUE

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
