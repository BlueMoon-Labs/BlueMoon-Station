/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/knight/mission_noghost
	ai_playercontrol_allowtype = 0
	expedition_noghost = TRUE

/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/lurker/mission_noghost
	ai_playercontrol_allowtype = 0
	expedition_noghost = TRUE

/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/healer/mission_noghost
	ai_playercontrol_allowtype = 0
	expedition_noghost = TRUE

/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/healer/strong/mission_noghost
	ai_playercontrol_allowtype = 0
	expedition_noghost = TRUE

/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/reaper/mission_noghost
	ai_playercontrol_allowtype = 0
	expedition_noghost = TRUE

/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/builder/mission_noghost
	ai_playercontrol_allowtype = 0
	expedition_noghost = TRUE

/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/widow/mission_noghost
	ai_playercontrol_allowtype = 0
	expedition_noghost = TRUE

/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/guardian/mission_noghost
	ai_playercontrol_allowtype = 0
	expedition_noghost = TRUE

/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/destroyer/mission_noghost
	ai_playercontrol_allowtype = 0
	expedition_noghost = TRUE

/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/defiler/mission_noghost
	ai_playercontrol_allowtype = 0
	expedition_noghost = TRUE

/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/prince/mission_noghost
	ai_playercontrol_allowtype = 0
	expedition_noghost = TRUE

/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/mother/mission_noghost
	ai_playercontrol_allowtype = 0
	expedition_noghost = TRUE

/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/queen/princess/mission_noghost
	ai_playercontrol_allowtype = 0
	expedition_noghost = TRUE

/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/queen/mission_noghost
	ai_playercontrol_allowtype = 0
	expedition_noghost = TRUE

/datum/generator_settings/abandoned
	probability = 6
	floor_break_prob = 4
	structure_damage_prob = 2
	signal_name = "Шипящий сигнал"
	expedition_enemy_tiers = list(
		list(
			/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/knight/mission_noghost = 1,
			/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/lurker/mission_noghost = 1,
			/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/healer/mission_noghost = 1,
			/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/healer/strong/mission_noghost = 1,
			/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/reaper/mission_noghost = 1,
			/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/builder/mission_noghost = 1,
		),
		list(
			/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/widow/mission_noghost = 1,
			/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/guardian/mission_noghost = 1,
			/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/destroyer/mission_noghost = 1,
		),
		list(
			/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/defiler/mission_noghost = 1,
			/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/prince/mission_noghost = 1,
			/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/mother/mission_noghost = 1,
			/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/queen/princess/mission_noghost = 1,
		),
		list(/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/queen/mission_noghost = 1),
	)
	expedition_diverse_enemies = TRUE
	expedition_compositions = list(
		list("min" = list(12, 2, 0, 0), "max" = list(12, 3, 0, 0), "chance" = list(100, 100, 100, 100)),
		list("min" = list(18, 8, 1, 0), "max" = list(18, 8, 1, 0), "chance" = list(100, 100, 15, 100)),
		list("min" = list(0, 24, 2, 0), "max" = list(0, 24, 3, 0), "chance" = list(100, 100, 100, 100)),
		list("min" = list(0, 36, 3, 1), "max" = list(0, 36, 5, 1), "chance" = list(100, 100, 100, 5)),
	)

/datum/generator_settings/abandoned/get_floortrash()
	. = list(
		/obj/effect/decal/cleanable/dirt = 6,
		/obj/effect/decal/cleanable/blood/old = 3,
		/obj/effect/decal/cleanable/oil = 2,
		/obj/effect/decal/cleanable/robot_debris/old = 1,
		/obj/effect/decal/cleanable/vomit/old = 4,
		/obj/effect/decal/cleanable/blood/gibs/old = 1,
		/obj/effect/decal/cleanable/greenglow = 1,
		/obj/effect/spawner/lootdrop/glowstick = 4,
		/obj/effect/spawner/lootdrop/maintenance = 3,
		/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/knight/mission_noghost = 0.75,
		/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/lurker/mission_noghost = 0.75,
		/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/healer/mission_noghost = 0.75,
		/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/builder/mission_noghost = 0.75,
		null = 90,
	)
	. += get_broken_stuff()
	for(var/trash in subtypesof(/obj/item/trash))
		.[trash] = 0.33
	var/total_weight = 0
	for(var/key in .)
		total_weight += .[key]
	.[/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/widow/mission_noghost] = total_weight / 99

/datum/generator_settings/abandoned/get_directional_walltrash()
	return list(
		/obj/machinery/light/built = 5,
		/obj/machinery/light = 1,
		/obj/machinery/light/broken = 4,
		/obj/machinery/light/small = 2,
		/obj/machinery/light/small/broken = 5,
		null = 75,
	)

/datum/generator_settings/abandoned/get_non_directional_walltrash()
	return list(
		/obj/item/radio/intercom = 1,
		/obj/structure/sign/poster/random = 1,
		/obj/structure/sign/poster/ripped = 2,
		/obj/machinery/newscaster = 1,
		/obj/structure/extinguisher_cabinet = 3,
		null = 30
	)
