/datum/unit_test/laser_burns_blood/Run()
	for(var/target_type in list(/mob/living/carbon/human, /mob/living/carbon/monkey))
		var/mob/living/carbon/target = allocate(target_type)
		var/obj/item/projectile/beam/laser = allocate(/obj/item/projectile/beam)
		laser.wound_bonus = CANT_WOUND
		target.blood_volume = BLOOD_VOLUME_NORMAL
		var/blood_before = target.blood_volume
		var/burn_before = target.getFireLoss()
		target.bullet_act(laser, BODY_ZONE_CHEST)
		var/burn_received = target.getFireLoss() - burn_before
		TEST_ASSERT(burn_received > 0, "Лазер должен нанести ожоговый урон [target_type]")
		TEST_ASSERT_EQUAL(blood_before - target.blood_volume, round(burn_received), "Попадание лазера должно выжигать кровь пропорционально фактически полученным ожогам у [target_type]")

/datum/unit_test/burn_blood_protection/Run()
	for(var/target_type in list(/mob/living/carbon/human, /mob/living/carbon/monkey))
		var/mob/living/carbon/target = allocate(target_type)
		target.blood_volume = BLOOD_VOLUME_NORMAL
		target.apply_damage(20, BURN, BODY_ZONE_CHEST, blocked = 100, wound_bonus = CANT_WOUND)
		TEST_ASSERT_EQUAL(target.blood_volume, BLOOD_VOLUME_NORMAL, "Полностью заблокированный ожог не должен выжигать кровь у [target_type]")

		target.status_flags |= GODMODE
		target.apply_damage(20, BURN, BODY_ZONE_CHEST, wound_bonus = CANT_WOUND)
		TEST_ASSERT_EQUAL(target.blood_volume, BLOOD_VOLUME_NORMAL, "Неуязвимость должна предотвращать выжигание крови у [target_type]")
		target.status_flags &= ~GODMODE

		var/burn_before = target.getFireLoss()
		target.apply_damage(20, BURN, BODY_ZONE_CHEST, blocked = 50, wound_bonus = CANT_WOUND)
		var/burn_received = target.getFireLoss() - burn_before
		TEST_ASSERT(burn_received > 0, "Частично заблокированный ожог должен наносить урон [target_type]")
		TEST_ASSERT_EQUAL(BLOOD_VOLUME_NORMAL - target.blood_volume, round(burn_received), "Броня должна уменьшать выжигание крови вместе с ожоговым уроном у [target_type]")

		var/blood_before = target.blood_volume
		target.apply_damage(-20, BURN, BODY_ZONE_CHEST, wound_bonus = CANT_WOUND)
		TEST_ASSERT_EQUAL(target.blood_volume, blood_before, "Лечение ожогов не должно менять количество крови у [target_type]")
		target.apply_damage(20, BRUTE, BODY_ZONE_CHEST, wound_bonus = CANT_WOUND)
		TEST_ASSERT_EQUAL(target.blood_volume, blood_before, "Механический урон не должен выжигать кровь у [target_type]")

		target.blood_volume = 1
		target.apply_damage(20, BURN, BODY_ZONE_CHEST, wound_bonus = CANT_WOUND)
		TEST_ASSERT_EQUAL(target.blood_volume, 0, "Выжигание крови не должно уменьшать её запас ниже нуля у [target_type]")

/datum/unit_test/burn_blood_spread_damage/Run()
	for(var/target_type in list(/mob/living/carbon/human, /mob/living/carbon/monkey))
		var/mob/living/carbon/target = allocate(target_type)
		target.blood_volume = BLOOD_VOLUME_NORMAL
		var/burn_before = target.getFireLoss()
		target.apply_damage(20, BURN, spread_damage = TRUE, wound_bonus = CANT_WOUND)
		var/burn_received = target.getFireLoss() - burn_before
		TEST_ASSERT(burn_received > 0, "Распределённый ожог должен нанести урон [target_type]")
		TEST_ASSERT_EQUAL(BLOOD_VOLUME_NORMAL - target.blood_volume, round(burn_received), "Путь без выбранной конечности должен выжигать кровь ровно один раз у [target_type]")

/datum/unit_test/burn_blood_limb_damage_cap/Run()
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human)
	var/obj/item/bodypart/chest = target.get_bodypart(BODY_ZONE_CHEST)
	chest.burn_dam = chest.max_damage - 2
	target.blood_volume = BLOOD_VOLUME_NORMAL
	var/burn_before = target.getFireLoss()
	target.apply_damage(20, BURN, BODY_ZONE_CHEST, wound_bonus = CANT_WOUND)
	var/burn_received = target.getFireLoss() - burn_before
	TEST_ASSERT(burn_received > 0 && burn_received <= 2, "Ожог должен ограничиваться оставшейся прочностью груди")
	TEST_ASSERT_EQUAL(BLOOD_VOLUME_NORMAL - target.blood_volume, round(burn_received), "Выжигание крови не должно превышать реально добавленный урон")
	var/blood_before = target.blood_volume
	target.apply_damage(20, BURN, BODY_ZONE_CHEST, wound_bonus = CANT_WOUND)
	TEST_ASSERT_EQUAL(target.blood_volume, blood_before, "Удар по полностью повреждённой груди не должен выжигать кровь без новых ожогов")

/datum/unit_test/burn_blood_species_modifiers/Run()
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human)
	target.blood_volume = BLOOD_VOLUME_NORMAL
	target.dna.species.burnmod = 0.5
	target.physiology.set_modifier(src, "test_external", list("burn_mod" = 0.5))
	var/burn_before = target.getFireLoss()
	target.apply_damage(20, BURN, BODY_ZONE_CHEST, wound_bonus = CANT_WOUND)
	var/burn_received = target.getFireLoss() - burn_before
	TEST_ASSERT(burn_received > 0, "Устойчивый к ожогам персонаж должен получить ослабленный урон")
	TEST_ASSERT_EQUAL(BLOOD_VOLUME_NORMAL - target.blood_volume, round(burn_received), "Выжигание крови должно учитывать модификаторы вида и физиологии")

	var/blood_before = target.blood_volume
	target.dna.species.burnmod = 0
	target.apply_damage(20, BURN, BODY_ZONE_CHEST, wound_bonus = CANT_WOUND)
	TEST_ASSERT_EQUAL(target.blood_volume, blood_before, "Иммунитет к ожогам должен предотвращать выжигание крови")

	target.dna.species.burnmod = 1
	ADD_TRAIT(target, TRAIT_NOBLOOD, TRAIT_SOURCE_UNIT_TESTS)
	target.apply_damage(20, BURN, BODY_ZONE_CHEST, wound_bonus = CANT_WOUND)
	TEST_ASSERT_EQUAL(target.blood_volume, blood_before, "Отсутствие крови должно предотвращать её выжигание")
	REMOVE_TRAIT(target, TRAIT_NOBLOOD, TRAIT_SOURCE_UNIT_TESTS)
	target.set_species(/datum/species/skeleton)
	target.blood_volume = BLOOD_VOLUME_NORMAL
	target.apply_damage(20, BURN, BODY_ZONE_CHEST, wound_bonus = CANT_WOUND)
	TEST_ASSERT_EQUAL(target.blood_volume, BLOOD_VOLUME_NORMAL, "У бескровного вида не должен уменьшаться технический запас крови")
