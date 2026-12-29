/// Маска 64x64 не меняет размер проекции и не обрезает большие части тела.
/datum/unit_test/mod_hardlight_icon_bounds/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/overlay_effect/effect = allocate(/datum/overlay_effect)
	var/icon/mask = icon('icons/effects/effects.dmi', "nothing")
	mask.Scale(64, 64)
	mask.DrawBox("#ffffff", 1, 1, 64, 64)
	effect.pre_build_icon = mask
	for(var/size in list(32, 96))
		var/icon/source = icon('icons/blanks/32x32.dmi', "nothing")
		source.Scale(size, size)
		for(var/direction in GLOB.cardinals)
			var/icon/frame = icon('icons/blanks/32x32.dmi', "nothing")
			frame.Scale(size, size)
			frame.DrawBox("#808080", size - 1, size - 1, size - 1, size - 1)
			source.Insert(frame, "", direction, 1, FALSE)
		var/icon/projection = human.get_overlayed_icon(source, effect)
		TEST_ASSERT_EQUAL(projection.Width(), size, "Маска изменила ширину части тела [size]x[size]")
		TEST_ASSERT_EQUAL(projection.Height(), size, "Маска изменила высоту части тела [size]x[size]")
		for(var/direction in GLOB.cardinals)
			TEST_ASSERT_EQUAL(projection.GetPixel(size - 1, size - 1, "", direction), "#ffffff", "Маска не покрыла край крупной части тела")
			var/outside = projection.GetPixel(1, 1, "", direction)
			TEST_ASSERT(!outside || copytext(outside, 8) == "00", "Проекция вышла за силуэт части тела")
	TEST_ASSERT_EQUAL(mask.Width(), 64, "Пересборка проекции изменила общую маску эффекта")
	TEST_ASSERT_EQUAL(mask.Height(), 64, "Пересборка проекции изменила общую маску эффекта")

/// Проекция сохраняет локальную геометрию, даже при повторном использовании кэша.
/datum/unit_test/mod_hardlight_part_geometry/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/overlay_effect/effect = allocate(/datum/overlay_effect)
	var/mutable_appearance/source = mutable_appearance('icons/mob/human_parts.dmi', "default_human_chest")
	var/matrix/source_transform = matrix()
	source_transform.Scale(1.25, 0.75)
	source_transform.Translate(3, -2)
	source.transform = source_transform
	source.pixel_x = -16
	source.pixel_y = 4
	source.pixel_w = 2
	source.pixel_z = -3
	source.dir = WEST
	var/list/params = list(BODY_ZONE_CHEST, null, effect)
	var/mutable_appearance/projection = human.use_effect_by_params(source, params, BODY_HARDLIGHT_LAYER)
	check_transform(projection.transform, source.transform)
	TEST_ASSERT_EQUAL(projection.pixel_x, source.pixel_x, "Проекция потеряла горизонтальное смещение")
	TEST_ASSERT_EQUAL(projection.pixel_y, source.pixel_y, "Проекция потеряла вертикальное смещение")
	TEST_ASSERT_EQUAL(projection.pixel_w, source.pixel_w, "Проекция потеряла pixel_w")
	TEST_ASSERT_EQUAL(projection.pixel_z, source.pixel_z, "Проекция потеряла pixel_z")
	TEST_ASSERT_EQUAL(projection.dir, source.dir, "Проекция потеряла направление")

	source.transform = matrix().Scale(0.5, 1.5)
	source.pixel_y = -7
	var/mutable_appearance/cached_projection = human.use_effect_by_params(source, params, BODY_HARDLIGHT_LAYER)
	TEST_ASSERT_EQUAL(cached_projection.icon, projection.icon, "Одинаковые спрайты не используют общий кэш")
	check_transform(cached_projection.transform, source.transform)
	TEST_ASSERT_EQUAL(cached_projection.pixel_y, -7, "Кэш оставил смещение предыдущей проекции")
	human.clear_bodypart_overlays()

/datum/unit_test/mod_hardlight_part_geometry/proc/check_transform(matrix/actual, matrix/expected)
	var/list/actual_values = list(actual.a, actual.b, actual.c, actual.d, actual.e, actual.f)
	var/list/expected_values = list(expected.a, expected.b, expected.c, expected.d, expected.e, expected.f)
	for(var/index in 1 to length(expected_values))
		TEST_ASSERT_EQUAL(actual_values[index], expected_values[index], "Проекция потеряла элемент [index] матрицы части тела")

/// Скрытые ноги тавра не должны вновь появляться при включении hardlight.
/datum/unit_test/mod_hardlight_hidden_legs/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/overlay_effect/effect = allocate(/datum/overlay_effect)
	human.set_species(/datum/species/mammal)
	human.dna.features["taur"] = /datum/sprite_accessory/taur/naga::name
	human.dna.species.mutant_bodyparts["taur"] = human.dna.features["taur"]
	human.apply_bodypart_overlays(list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG), effect_datum = effect)
	TEST_ASSERT(!length(human.overlays_standing[BODY_HARDLIGHT_LAYER]), "Проекция нарисовала скрытые ноги наги")
	human.dna.features["taur"] = /datum/sprite_accessory/taur/none::name
	human.update_body_hardlight()
	TEST_ASSERT(length(human.overlays_standing[BODY_HARDLIGHT_LAYER]), "Проекция обычных ног пропала после смены тела")
	human.clear_bodypart_overlays()

/// Масштабирование предпросмотра сохраняет рост, размер и опору персонажа.
/datum/unit_test/mod_hardlight_preview_height/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/overlay_effect/effect = allocate(/datum/overlay_effect)
	human.dna.features["character_height"] = "Tallest"
	human.update_sprite_height()
	var/matrix/pose = matrix(human.transform)
	var/atom/movable/screen/map_view/mod_hardlight/preview = allocate(/atom/movable/screen/map_view/mod_hardlight)
	preview.snapshot(human, effect)
	preview.set_view(WEST, 2)
	var/matrix/actual = preview.body.transform
	TEST_ASSERT_EQUAL(actual.a, pose.a * 2, "Превью сбросило ширину персонажа")
	TEST_ASSERT_EQUAL(actual.e, pose.e * 2, "Превью сбросило рост персонажа")
	TEST_ASSERT_EQUAL(actual.f, pose.f * 2, "Превью сместило опору персонажа")
	preview.set_view(SOUTH, 1)
	actual = preview.body.transform
	TEST_ASSERT_EQUAL(actual.a, pose.a, "Горизонтальный масштаб превью накапливается")
	TEST_ASSERT_EQUAL(actual.e, pose.e, "Вертикальный масштаб превью накапливается")
	TEST_ASSERT_EQUAL(actual.f, pose.f, "Смещение превью накапливается")

/datum/unit_test/mod_hardlight_preview_pose/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/overlay_effect/effect = allocate(/datum/overlay_effect)
	effect.apply_color(COLOR_WHITE)
	human.dna.features["character_height"] = "Tallest"
	human.update_sprite_height()
	human.lying = 90
	human.update_transform(FALSE)
	human.lying_prev = human.lying
	var/atom/movable/screen/map_view/mod_hardlight/preview = allocate(/atom/movable/screen/map_view/mod_hardlight)
	preview.snapshot(human, effect)

	human.lying = 0
	human.update_transform(FALSE)
	human.lying_prev = human.lying
	var/matrix/standing_transform = matrix(human.transform)
	TEST_ASSERT(preview.update_preview(human, effect.color, effect.type, WEST, 2), "Не удалось обновить превью после вставания")
	check_transform(preview.body.transform, matrix(standing_transform).Scale(2))
	TEST_ASSERT(preview.update_preview(human, effect.color, effect.type, SOUTH, 1), "Не удалось сбросить масштаб превью после вставания")
	check_transform(preview.body.transform, standing_transform)
	check_transform(human.transform, standing_transform)

	human.lying = 270
	human.update_transform(FALSE)
	human.lying_prev = human.lying
	TEST_ASSERT(preview.update_preview(human, effect.color, effect.type, NORTH, 1), "Не удалось обновить превью после смены позы")
	check_transform(preview.body.transform, human.transform)

/datum/unit_test/mod_hardlight_preview_pose/proc/check_transform(matrix/actual, matrix/expected)
	var/list/actual_values = list(actual.a, actual.b, actual.c, actual.d, actual.e, actual.f)
	var/list/expected_values = list(expected.a, expected.b, expected.c, expected.d, expected.e, expected.f)
	for(var/index in 1 to length(expected_values))
		TEST_ASSERT_EQUAL(actual_values[index], expected_values[index], "Превью сохранило устаревший элемент [index] матрицы позы")

/// Два отдельных пикселя сохраняются при всех четырёх направлениях, включая спрайты 32px.
/// Маска покрывает широкий или высокий спрайт без изменения его размеров.
/datum/unit_test/hardlight_mask_tiled_coverage/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/overlay_effect/effect = allocate(/datum/overlay_effect)
	var/icon/mask = icon('icons/effects/effects.dmi', "nothing")
	mask.Scale(64, 64)
	mask.DrawBox("#ffffff", 1, 1, 64, 64)
	// Отличающийся пиксель проверяет повторение маски без растягивания.
	mask.DrawBox("#000000", 2, 2)
	effect.pre_build_icon = mask
	for(var/list/dims as anything in list(list(32, 32), list(64, 64), list(96, 32), list(32, 96), list(96, 96), list(128, 64)))
		var/w = dims[1]
		var/h = dims[2]
		var/icon/source = new
		for(var/direction in GLOB.cardinals)
			var/icon/frame = icon('icons/effects/effects.dmi', "nothing")
			frame.Scale(w, h)
			frame.DrawBox("#808080", 2, 2)
			frame.DrawBox("#808080", w - 1, h - 1)
			if(w > 64)
				frame.DrawBox("#808080", 66, 2)
			if(h > 64)
				frame.DrawBox("#808080", 2, 66)
			source.Insert(frame, "", direction, 1, FALSE)
		var/icon/projection = human.get_overlayed_icon(source, effect)
		TEST_ASSERT_EQUAL(projection.Width(), w, "Hardlight changed source width")
		TEST_ASSERT_EQUAL(projection.Height(), h, "Hardlight changed source height")
		for(var/direction in GLOB.cardinals)
			TEST_ASSERT_EQUAL(projection.GetPixel(2, 2, "", direction), "#808080", "Hardlight changed the original mask pixel")
			TEST_ASSERT_EQUAL(projection.GetPixel(w - 1, h - 1, "", direction), "#ffffff", "Hardlight lost the far side of a sprite")
			if(w > 64)
				TEST_ASSERT_EQUAL(projection.GetPixel(66, 2, "", direction), "#808080", "Horizontal tile pattern is wrong")
			if(h > 64)
				TEST_ASSERT_EQUAL(projection.GetPixel(2, 66, "", direction), "#808080", "Vertical tile pattern is wrong")
			var/outside = projection.GetPixel(1, 1, "", direction)
			TEST_ASSERT(!outside || copytext(outside, 8) == "00", "Hardlight escaped the source silhouette")
	TEST_ASSERT_EQUAL(mask.Width(), 64, "Shared mask was resized")
	TEST_ASSERT_EQUAL(mask.Height(), 64, "Shared mask was resized")
	TEST_ASSERT_EQUAL(mask.GetPixel(2, 2), "#000000", "Shared mask was modified")

/// При одинаковом визуальном слое передняя часть рисуется после груди и живота.
/datum/unit_test/hardlight_genital_layer_order/Run()
	TEST_ASSERT(PENIS_LAYER_INDEX > BREASTS_LAYER_INDEX && PENIS_LAYER_INDEX > BELLY_LAYER_INDEX, "Передний слой должен идти после груди и живота")
	TEST_ASSERT_EQUAL(GENITAL_LAYER_INDEX_LENGTH, 8, "Перестановка не должна менять длину массива")

/datum/unit_test/hardlight_preview_source_isolation/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/overlay_effect/rig_effect = allocate(/datum/overlay_effect)
	var/datum/overlay_effect/mod_effect = allocate(/datum/overlay_effect)
	rig_effect.apply_color("#ff0000")
	mod_effect.apply_color("#00ff00")
	human.set_rig_hardlight(list(BODY_ZONE_L_ARM), rig_effect)
	human.apply_bodypart_overlays(list(BODY_ZONE_R_ARM), effect_datum = mod_effect)
	var/atom/movable/screen/map_view/mod_hardlight/preview = allocate(/atom/movable/screen/map_view/mod_hardlight)
	preview.snapshot(human, rig_effect)
	var/own_count = 0
	var/foreign_count = 0
	for(var/index in 1 to length(preview.base_overlays))
		var/mutable_appearance/projection = preview.base_overlays[index]
		if(!istype(projection))
			continue
		if(projection.used_effect_datum == rig_effect)
			own_count++
			TEST_ASSERT(index in preview.source_positions, "Предпросмотр должен изменять проекции RIG")
		else if(projection.used_effect_datum == mod_effect)
			foreign_count++
			TEST_ASSERT(!(index in preview.source_positions), "Проекция MOD не должна перекрашиваться редактором RIG")
	TEST_ASSERT(own_count && foreign_count, "Предпросмотр должен содержать оба источника")
	TEST_ASSERT_EQUAL(length(preview.sources), own_count, "Редактор должен менять только собственные проекции")
	TEST_ASSERT(preview.update_preview(human, "#0000ff", rig_effect.type, SOUTH, 1), "Не удалось обновить цвет предпросмотра")
	TEST_ASSERT_EQUAL(mod_effect.color, "#00ff00", "Редактор RIG не должен менять эффект MOD")
	human.clear_rig_hardlight(rig_effect)
	human.clear_bodypart_overlays()

/datum/unit_test/hardlight_hidden_hair/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	human.hair_style = "Afro"
	var/obj/item/clothing/head/helmet/space/hardsuit/captain/helmet = allocate(/obj/item/clothing/head/helmet/space/hardsuit/captain)
	TEST_ASSERT(human.equip_to_slot_if_possible(helmet, ITEM_SLOT_HEAD, disable_warning = TRUE, bypass_equip_delay_self = TRUE), "Шлем должен надеваться")
	var/datum/overlay_effect/effect = allocate(/datum/overlay_effect)
	human.set_rig_hardlight(list("hair"), effect)
	var/found = FALSE
	for(var/mutable_appearance/projection as anything in human.overlays_standing[BODY_HARDLIGHT_LAYER])
		if(projection.used_effect_datum == effect && projection.hardlight_state == "hair_afro")
			found = TRUE
	TEST_ASSERT(found, "Закрытый шлем не должен скрывать проекцию причёски")
	for(var/mutable_appearance/hair as anything in human.overlays_standing[HAIR_LAYER])
		TEST_ASSERT(hair.icon_state != "hair_afro", "Обычные волосы не должны пробиваться через шлем")
	TEST_ASSERT(helmet.flags_inv & HIDEHAIR, "Проекция не должна менять флаги одежды")
	human.clear_rig_hardlight(effect)

/// Приоритет MOD в совпадающих полях сохраняется и при анимации хвоста.
/datum/unit_test/hardlight_wagging_tail_key/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/overlay_effect/rig_effect = allocate(/datum/overlay_effect)
	var/datum/overlay_effect/mod_effect = allocate(/datum/overlay_effect)
	human.set_rig_hardlight(list("tail"), rig_effect)
	var/list/params = human.get_bodypart_effect_params("tailwag")
	TEST_ASSERT_NOTNULL(params, "Анимированный хвост должен использовать поле RIG")
	TEST_ASSERT_EQUAL(params[3], rig_effect, "Анимированный хвост должен использовать эффект RIG")
	human.apply_bodypart_overlays(list("tail"), effect_datum = mod_effect)
	params = human.get_bodypart_effect_params("tailwag")
	TEST_ASSERT_NOTNULL(params, "Анимированный хвост должен использовать поле MOD")
	TEST_ASSERT_EQUAL(params[3], mod_effect, "MOD сохраняет приоритет для анимированного хвоста")
	human.clear_bodypart_overlays()
	human.clear_rig_hardlight(rig_effect)
