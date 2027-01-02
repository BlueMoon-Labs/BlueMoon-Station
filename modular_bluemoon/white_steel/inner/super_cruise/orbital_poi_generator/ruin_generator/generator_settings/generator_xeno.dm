/datum/generator_settings/xeno
	probability = 2
	floor_break_prob = 4
	structure_damage_prob = 20
	signal_name = "Сигнал улья"
	expedition_enemy_tiers = list(
		list(/mob/living/simple_animal/hostile/alien/drone/vanguard = 1),
		list(/mob/living/simple_animal/hostile/alien/vanguard = 1),
		list(/mob/living/simple_animal/hostile/alien/sentinel/vanguard = 1),
		list(/mob/living/simple_animal/hostile/alien/queen/expedition = 1),
	)
	expedition_excluded_trash = list(/obj/structure/alien/egg)
	// Шансы усиления каждого юнита и отдельного короля за миссию по сложности I–IV.
	var/list/expedition_elite_chances = list(0, 0, 25, 50)
	var/list/expedition_king_chances = list(0, 0, 0, 20)

/datum/generator_settings/xeno/customize_expedition_spawn_plan(list/spawn_plan, datum/expedition_difficulty/difficulty)
	. = ..()
	var/elite_chance = expedition_elite_chances[difficulty.level]
	var/list/royal_entries = list()
	for(var/list/entry as anything in spawn_plan)
		if(entry["type"] == /mob/living/simple_animal/hostile/alien/sentinel/vanguard)
			if(prob(elite_chance))
				entry["type"] = /mob/living/simple_animal/hostile/alien/sentinel/cube/expedition
		else if(entry["type"] == /mob/living/simple_animal/hostile/alien/queen/expedition)
			royal_entries += list(entry)
			if(prob(elite_chance))
				entry["type"] = /mob/living/simple_animal/hostile/alien/queen/large/expedition
	// Один бросок на всю миссию: король занимает существующее место T4, а не добавляет юнита.
	if(length(royal_entries) && prob(expedition_king_chances[difficulty.level]))
		var/list/king_entry = pick(royal_entries)
		king_entry["type"] = /mob/living/simple_animal/hostile/alien/queen/king/expedition

/mob/living/simple_animal/hostile/alien/sentinel/cube/expedition
	desc = "Матёрый страж улья с утолщённым панцирем."
	loot = list(/obj/effect/gibspawner/xeno)
	random_loot = list(
		/obj/item/broken/xenotail = 45,
		/obj/item/broken/xenochest = 15,
		null = 40,
	)

/mob/living/simple_animal/hostile/alien/queen/expedition
	desc = "Бесплодная королева, защищающая остатки улья."
	loot = list(/obj/effect/gibspawner/xeno)
	sterile = TRUE
	plants_off = TRUE

/mob/living/simple_animal/hostile/alien/queen/large/expedition
	desc = "Бесплодная императрица, защищающая остатки улья."
	loot = list(/obj/effect/gibspawner/xeno)
	sterile = TRUE
	plants_off = TRUE

/mob/living/simple_animal/hostile/alien/queen/king/expedition
	desc = "Массивный защитник улья с рогатым гребнем и тяжёлым хвостом."
	loot = list(/obj/effect/gibspawner/xeno)
	sterile = TRUE
	plants_off = TRUE
	// Король не стреляет: профиль королевы заменяем преследованием для ближнего боя.
	ai_profile_type = /datum/ai_controller/hostile_adapter/melee_chaser

/datum/generator_settings/xeno/get_floortrash()
	. = list(
		/obj/effect/decal/cleanable/dirt = 3,
		/obj/effect/decal/cleanable/blood/old = 6,
		/obj/effect/decal/cleanable/oil = 2,
		/obj/effect/decal/cleanable/robot_debris/old = 1,
		/obj/effect/decal/cleanable/vomit/old = 4,
		/obj/effect/decal/cleanable/blood/gibs/old = 6,
		/obj/effect/decal/cleanable/greenglow = 3,
		/obj/effect/spawner/lootdrop/glowstick = 1,
		/obj/effect/spawner/lootdrop/maintenance = 3,
		/obj/item/ammo_casing/c9mm = 4,
		/obj/item/gun/ballistic/automatic/pistol/no_mag = 0.1,
		/mob/living/simple_animal/hostile/alien/drone/vanguard = 0.75,
		/mob/living/simple_animal/hostile/alien/sentinel/vanguard = 0.75,
		/mob/living/simple_animal/hostile/alien/vanguard = 0.75,
		/obj/structure/alien/egg = 1,
		/obj/structure/alien/weeds/node = 8,
		/obj/structure/alien/gelpod = 4,
		/obj/effect/mob_spawn/human/corpse/nanotrasensoldier = 1,
		/obj/effect/mob_spawn/human/corpse/assistant = 1,
		/obj/effect/mob_spawn/human/corpse/cargo_tech = 1,
		/obj/effect/mob_spawn/human/corpse/damaged = 1,
		null = 70
	)
	. += get_broken_stuff()
	for(var/trash in subtypesof(/obj/item/trash))
		.[trash] = 0.33

/datum/generator_settings/xeno/get_directional_walltrash()
	return list(
		/obj/machinery/light/built = 1,
		/obj/machinery/light/broken = 8,
		/obj/machinery/light/small = 1,
		/obj/machinery/light/small/broken = 6,
		null = 75,
	)

/datum/generator_settings/xeno/get_non_directional_walltrash()
	return list(
		/obj/item/radio/intercom = 1,
		/obj/structure/sign/poster/ripped = 2,
		/obj/machinery/newscaster = 1,
		/obj/structure/extinguisher_cabinet = 3,
		null = 30
	)

/mob/living/simple_animal/hostile/alien/vanguard
	random_loot = list(
		/obj/item/broken/xenotail = 45,
		/obj/item/broken/xenochest = 15,
		null = 40
	)

/mob/living/simple_animal/hostile/alien/drone/vanguard
	random_loot = list(
		/obj/item/broken/xenotail = 45,
		/obj/item/broken/xenochest = 15,
		null = 40
	)

/mob/living/simple_animal/hostile/alien/sentinel/vanguard
	random_loot = list(
		/obj/item/broken/xenotail = 45,
		/obj/item/broken/xenochest = 15,
		null = 40
	)
