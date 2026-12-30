/// Проверяем реальный перенос моба, в том числе внутри контейнера, и независимые источники пацифизма.
/datum/unit_test/sky_event_pacifism
	var/datum/space_level/station_level
	var/datum/space_level/away_level
	var/list/station_traits
	var/list/away_traits

/datum/unit_test/sky_event_pacifism/Destroy()
	if(station_level)
		station_level.traits = station_traits
	if(away_level)
		away_level.traits = away_traits
	return ..()

/datum/unit_test/sky_event_pacifism/Run()
	var/turf/station_floor = run_loc_floor_bottom_left
	var/turf/away_floor
	for(var/z_index in 1 to world.maxz)
		if(z_index != station_floor.z)
			away_floor = locate(1, 1, z_index)
			if(away_floor)
				break
	TEST_ASSERT_NOTNULL(away_floor, "Для проверки выхода со станции нужен второй z-уровень")
	station_level = SSmapping.get_level(station_floor.z)
	away_level = SSmapping.get_level(away_floor.z)
	station_traits = station_level.traits
	away_traits = away_level.traits
	station_level.traits = station_traits.Copy()
	away_level.traits = away_traits.Copy()
	station_level.traits[ZTRAIT_STATION] = TRUE
	away_level.traits -= ZTRAIT_STATION

	var/mob/living/carbon/human/resident = allocate(/mob/living/carbon/human, station_floor)
	var/mob/living/carbon/human/visitor = allocate(/mob/living/carbon/human, away_floor)
	var/datum/round_event/comet_belt/comet = allocate(/datum/round_event/comet_belt, FALSE)
	var/datum/round_event/aurora_caelus/aurora = allocate(/datum/round_event/aurora_caelus, FALSE)
	comet.pacifism = new("comet_belt")
	aurora.pacifism = new("aurora_caelus")
	TEST_ASSERT(HAS_TRAIT_FROM(resident, TRAIT_PACIFISM, "comet_belt") && HAS_TRAIT_FROM(resident, TRAIT_PACIFISM, "aurora_caelus"), "Оба события должны выдать пацифизм мобу без клиента на станции")
	TEST_ASSERT(!HAS_TRAIT(visitor, TRAIT_PACIFISM), "События выдали пацифизм за пределами станции")

	resident.forceMove(away_floor)
	TEST_ASSERT(!HAS_TRAIT(resident, TRAIT_PACIFISM), "Пацифизм не снялся немедленно после выхода со станции")
	visitor.forceMove(station_floor)
	TEST_ASSERT(HAS_TRAIT_FROM(visitor, TRAIT_PACIFISM, "comet_belt") && HAS_TRAIT_FROM(visitor, TRAIT_PACIFISM, "aurora_caelus"), "Прибывший на станцию не получил оба эффекта")
	visitor.moveToNullspace()
	TEST_ASSERT(!HAS_TRAIT(visitor, TRAIT_PACIFISM), "Пацифизм сохранился в nullspace")
	visitor.forceMove(station_floor)
	var/obj/structure/closet/closet = allocate(/obj/structure/closet, station_floor)
	visitor.forceMove(closet)
	closet.forceMove(away_floor)
	TEST_ASSERT(!HAS_TRAIT(visitor, TRAIT_PACIFISM), "Перемещение внутри контейнера сохранило пацифизм за пределами станции")
	closet.forceMove(station_floor)
	TEST_ASSERT(HAS_TRAIT(visitor, TRAIT_PACIFISM), "Возвращение в контейнере не вернуло пацифизм")

	var/mob/living/carbon/human/latecomer = allocate(/mob/living/carbon/human, station_floor)
	comet.pacifism.sync_mobs()
	aurora.pacifism.sync_mobs()
	TEST_ASSERT(HAS_TRAIT(latecomer, TRAIT_PACIFISM), "Созданный во время события моб пропущен при синхронизации")
	ADD_TRAIT(visitor, TRAIT_PACIFISM, TRAIT_SOURCE_UNIT_TESTS)
	comet.kill()
	TEST_ASSERT(!HAS_TRAIT_FROM(visitor, TRAIT_PACIFISM, "comet_belt") && HAS_TRAIT_FROM(visitor, TRAIT_PACIFISM, "aurora_caelus"), "Завершение кометного пояса затронуло сияние или оставило свой эффект")
	qdel(aurora)
	TEST_ASSERT(!HAS_TRAIT_FROM(visitor, TRAIT_PACIFISM, "aurora_caelus"), "Удаление сияния оставило пацифизм")
	TEST_ASSERT(HAS_TRAIT_FROM(visitor, TRAIT_PACIFISM, TRAIT_SOURCE_UNIT_TESTS), "Очистка события сняла пацифизм другого источника")
