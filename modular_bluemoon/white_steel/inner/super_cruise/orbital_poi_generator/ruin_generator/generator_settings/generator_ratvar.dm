/datum/generator_settings/ratvar
	probability = 2
	floor_break_prob = 8
	structure_damage_prob = 6
	signal_name = "Окультный сигнал"
	expedition_enemy_tiers = list(
		list(/mob/living/simple_animal/hostile/clockcultistmelee = 1),
		list(/mob/living/simple_animal/hostile/clockcultistranged = 1),
		list(/mob/living/simple_animal/hostile/clockwork/marauder = 2, /mob/living/simple_animal/hostile/clockwork/clocktank = 1),
		list(/mob/living/simple_animal/hostile/boss/clockcultistboss = 1),
	)
	expedition_excluded_trash = list(
		/obj/effect/clockwork/sigil/transgression,
		/obj/structure/destructible/clockwork/ocular_warden,
		/obj/structure/destructible/clockwork/powered/mania_motor,
		/obj/structure/destructible/clockwork/heralds_beacon,
	)
	// Со II сложности сокращаем массовые тиры, сохраняя двух механиков на IV.
	expedition_compositions = list(
		list("min" = list(12, 0, 0, 0), "max" = list(12, 0, 0, 0), "chance" = list(100, 100, 100, 100)),
		list("min" = list(12, 4, 0, 0), "max" = list(12, 4, 0, 0), "chance" = list(100, 100, 100, 100)),
		list("min" = list(10, 8, 3, 0), "max" = list(10, 8, 3, 0), "chance" = list(100, 100, 100, 100)),
		list("min" = list(8, 10, 4, 2), "max" = list(8, 10, 4, 2), "chance" = list(100, 100, 100, 100)),
	)

/datum/generator_settings/ratvar/get_floortrash()
	. = list(
		/obj/effect/decal/cleanable/dirt = 6,
		/obj/effect/decal/cleanable/blood/old = 3,
		/obj/effect/decal/cleanable/oil = 2,
		/obj/effect/decal/cleanable/robot_debris/old = 1,
		/obj/effect/decal/cleanable/vomit/old = 4,
		/obj/effect/decal/cleanable/blood/gibs/old = 1,
		/obj/effect/decal/cleanable/greenglow = 1,
		/obj/effect/spawner/lootdrop/maintenance = 3,
		null = 50,
		/obj/effect/clockwork/sigil/transgression = 2,
		/obj/structure/destructible/clockwork/wall_gear/displaced = 1,
		/mob/living/simple_animal/hostile/clockwork/marauder = 2,
		/obj/structure/destructible/clockwork/ocular_warden = 2,
		/obj/structure/destructible/clockwork/powered/mania_motor = 2,
		/obj/structure/destructible/clockwork/heralds_beacon = 1,
		/mob/living/simple_animal/hostile/clockcultistmelee = 3,
		/mob/living/simple_animal/hostile/clockcultistranged = 2,
		/mob/living/simple_animal/hostile/clockwork/clocktank = 0.5,
		/mob/living/simple_animal/hostile/boss/clockcultistboss = 0.25,
	)
	. += get_broken_stuff()
	for(var/trash in subtypesof(/obj/item/trash))
		.[trash] = 0.33
	//WHITE-STEEL PORT: детали Ратвара (stock_parts с rating = 6) — редко, 5% (0.05) от общего
	//веса мусора на появление любой из них.
	var/list/ratvar_parts = list()
	for(var/obj/item/stock_parts/part as() in subtypesof(/obj/item/stock_parts))
		if(initial(part.rating) != 6)
			continue
		//Вортекс-батарейку в спавн деталей не кладём.
		if(ispath(part, /obj/item/stock_parts/cell))
			continue
		ratvar_parts += part
	if(length(ratvar_parts))
		var/total_weight = 0
		for(var/key in .)
			total_weight += .[key]
		var/per_part = total_weight * 0.05 / length(ratvar_parts)
		for(var/part in ratvar_parts)
			.[part] = per_part


	//WHITE-STEEL PORT: матрigrass — шанс ровно MATRIGRASS_SPAWN_CHANCE (1/1000) от общего
	//веса мусора руины. add_rare_salvage() добавляет обломки сверху (доля
	//RARELY_SALVAGE_SHARE от суммы весов), поэтому итоговая сумма весов умножается на
	//salvage_factor - его и учитываем в формуле.
	var/salvage_factor = 1
	if(length(subtypesof(/obj/structure/salvage)))
		salvage_factor = 1 + RARELY_SALVAGE_SHARE
	var/trash_weight = 0
	for(var/trash_key in .)
		trash_weight += .[trash_key]
	var/existing_matrigrass_weight = .[/obj/item/seeds/matrigrass]
	if(existing_matrigrass_weight)
		trash_weight -= existing_matrigrass_weight
	if(trash_weight > 0)
		.[/obj/item/seeds/matrigrass] = trash_weight * salvage_factor * MATRIGRASS_SPAWN_CHANCE / (1 - MATRIGRASS_SPAWN_CHANCE * salvage_factor)

/datum/generator_settings/ratvar/get_directional_walltrash()
	return list(
		/obj/machinery/light/broken = 4,
		/obj/machinery/light/small = 1,
		null = 75,
	)

/datum/generator_settings/ratvar/get_non_directional_walltrash()
	return list(
		/obj/item/radio/intercom = 2,
		/obj/structure/sign/poster/random = 1,
		/obj/machinery/newscaster = 2,
		/obj/structure/extinguisher_cabinet = 3,
		null = 30
	)
