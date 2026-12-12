/datum/unit_test/dualsaber_reflection/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/projectile/beam/laser = allocate(/obj/item/projectile/beam)
	var/obj/item/projectile/bullet/bullet = allocate(/obj/item/projectile/bullet)
	for(var/weapon_type in list(/obj/item/dualsaber, /obj/item/plasmascythe))
		var/obj/item/dualsaber/weapon = allocate(weapon_type)
		TEST_ASSERT_EQUAL(weapon.block_chance, 75, "У [weapon_type] должен быть шанс отражения 75%")
		var/list/block_return = list()
		TEST_ASSERT_EQUAL(weapon.run_block(user, laser, 20, "лазер", ATTACK_TYPE_PROJECTILE, 0, null, BODY_ZONE_CHEST, 100, block_return), BLOCK_NONE, "Выключенное оружие не должно отражать лазеры")

		weapon.wielded = TRUE
		weapon.block_chance = 0
		TEST_ASSERT_EQUAL(weapon.run_block(user, laser, 20, "лазер", ATTACK_TYPE_PROJECTILE, 0, null, BODY_ZONE_CHEST, 100, block_return), BLOCK_NONE, "Провал отражения не должен давать дополнительную попытку обычного блока")
		TEST_ASSERT_NULL(block_return[BLOCK_RETURN_REDIRECT_METHOD], "Провал отражения не должен перенаправлять снаряд")

		weapon.block_chance = 100
		var/result = weapon.run_block(user, laser, 20, "лазер", ATTACK_TYPE_PROJECTILE, 0, null, BODY_ZONE_CHEST, 0, block_return)
		TEST_ASSERT(result & BLOCK_SUCCESS, "Отражение с шансом 100% должно блокировать лазер")
		TEST_ASSERT(result & BLOCK_SHOULD_REDIRECT, "Успешное отражение должно перенаправлять лазер")
		TEST_ASSERT_EQUAL(block_return[BLOCK_RETURN_REDIRECT_METHOD], REDIRECT_METHOD_RETURN_TO_SENDER, "Лазер должен возвращаться отправителю")

		block_return = list()
		weapon.can_reflect = FALSE
		TEST_ASSERT_EQUAL(weapon.run_block(user, laser, 20, "лазер", ATTACK_TYPE_PROJECTILE, 0, null, BODY_ZONE_CHEST, 100, block_return), BLOCK_NONE, "Отключённое отражение не должно заменяться обычным блоком лазера")
		weapon.can_reflect = TRUE
		TEST_ASSERT_EQUAL(weapon.run_block(user, bullet, 20, "пулю", ATTACK_TYPE_PROJECTILE, 0, null, BODY_ZONE_CHEST, 100, block_return), BLOCK_NONE, "Оружие не должно автоматически блокировать неотражаемые снаряды")
		weapon.wielded = FALSE

	for(var/toy_type in list(/obj/item/dualsaber/toy, /obj/item/plasmascythe/toy))
		var/obj/item/dualsaber/toy = allocate(toy_type)
		toy.wielded = TRUE
		toy.block_chance = 100
		TEST_ASSERT_EQUAL(toy.run_block(user, laser, 20, "лазер", ATTACK_TYPE_PROJECTILE, 0, null, BODY_ZONE_CHEST, 100, list()), BLOCK_NONE, "Игрушечное оружие не должно отражать лазеры")
		toy.wielded = FALSE

/datum/unit_test/plasmascythe_wield_cycle/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/plasmascythe/weapon = allocate(/obj/item/plasmascythe)
	TEST_ASSERT(user.put_in_active_hand(weapon, forced = TRUE), "Не удалось взять плазменную косу")
	var/datum/component/two_handed/component = weapon.GetComponent(/datum/component/two_handed)
	TEST_ASSERT_NOTNULL(component, "У плазменной косы отсутствует двуручный компонент")
	TEST_ASSERT_EQUAL(weapon.light_color, "#FF3900", "Родительский Initialize изменил цвет плазмы")
	TEST_ASSERT_EQUAL(component.wieldsound, 'modular_bluemoon/Ren/Sound/2.1.ogg', "Коса должна сохранять звук включения")

	var/list/blade_sprites = list(
		"plasma_axealt_on" = "plasma_axealt",
		"plasma_axe_on" = "plasma_axe",
		"plasma_scythe_on" = "plasma_scythe",
		"plasma_scythe_blue_on" = "plasma_scythe",
		"plasma_scythe_green_on" = "plasma_scythe",
	)
	for(var/blade_sprite in blade_sprites)
		weapon.icon_state_on = blade_sprite
		component.wield(user)
		TEST_ASSERT(weapon.wielded, "Унаследованный обработчик не включил косу")
		TEST_ASSERT_EQUAL(weapon.force, 45, "Включение косы должно устанавливать боевой урон")
		TEST_ASSERT_EQUAL(weapon.icon_state, blade_sprite, "Включённая коса получила спрайт двойного меча")
		TEST_ASSERT_EQUAL(weapon.heat, 3800, "Включение косы должно нагревать плазму")
		TEST_ASSERT_EQUAL(weapon.hitsound, weapon.hitsound_on, "Коса должна сохранять звук удара")
		TEST_ASSERT(weapon.item_flags & ITEM_CAN_BLOCK, "Включённая коса должна поддерживать активный блок")

		component.unwield(user)
		TEST_ASSERT(!weapon.wielded, "Унаследованный обработчик не выключил косу")
		TEST_ASSERT_EQUAL(weapon.force, 3, "Выключение косы должно восстанавливать урон рукояти")
		TEST_ASSERT_EQUAL(weapon.icon_state, blade_sprites[blade_sprite], "Выключение косы не восстановило выбранный спрайт")
		TEST_ASSERT_EQUAL(weapon.heat, initial(weapon.heat), "Выключение косы не восстановило температуру")
		TEST_ASSERT(!(weapon.item_flags & ITEM_CAN_BLOCK), "Выключенная коса не должна поддерживать активный блок")
