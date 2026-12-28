/// Передняя половина ноги рисуется поверх груди, задняя - под ней: низ груди не наезжает на ноги.
/datum/unit_test/bodypart_leg_layers

/datum/unit_test/bodypart_leg_layers/Run()
	var/mob/living/carbon/human/moth = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	moth.set_species(/datum/species/insect)
	moth.dna.species.mutant_bodyparts["limbs_id"] = "moth"
	moth.update_body_parts()
	check_leg_layers(moth, "moth")

	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	human.update_body_parts()
	check_leg_layers(human, "human")

/datum/unit_test/bodypart_leg_layers/proc/check_leg_layers(mob/living/carbon/human/body, limbs_id)
	var/image/chest
	var/image/leg_front
	var/image/leg_behind
	for(var/image/limb as anything in body.overlays_standing[BODYPARTS_LAYER])
		var/state = limb.icon_state
		if(!state || !findtext(state, "[limbs_id]_", 1, length(limbs_id) + 2))
			continue
		if(findtext(state, "_chest_"))
			chest = limb
		else if(findtext(state, "_l_leg") && findtext(state, "_front"))
			leg_front = limb
		else if(findtext(state, "_l_leg") && findtext(state, "_behind"))
			leg_behind = limb
	TEST_ASSERT_NOTNULL(chest, "[limbs_id]: в наборе конечностей нет груди")
	TEST_ASSERT_NOTNULL(leg_front, "[limbs_id]: в наборе конечностей нет передней половины левой ноги")
	TEST_ASSERT_NOTNULL(leg_behind, "[limbs_id]: в наборе конечностей нет задней половины левой ноги")
	TEST_ASSERT(leg_front.layer > chest.layer, "[limbs_id]: грудь ([chest.layer]) рисуется поверх передней половины ноги ([leg_front.layer])")
	TEST_ASSERT(leg_behind.layer < chest.layer, "[limbs_id]: задняя половина ноги ([leg_behind.layer]) рисуется поверх груди ([chest.layer])")

// Выбор вырезов зависит от реальных ног, а старые формы сохраняют прежний предел.
/datum/unit_test/testicles_leg_sprite_selection/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/list/cases = list(
		list(SPECIES_HUMAN, null, NOT_DIGITIGRADE, "human"),
		list(SPECIES_MAMMAL, null, NOT_DIGITIGRADE, "mammal_planti"),
		list(SPECIES_MAMMAL, "digitigrade", FULL_DIGITIGRADE, "mammal_digi1"),
		list(SPECIES_MAMMAL, "digitigrade", SQUISHED_DIGITIGRADE, "mammal_digi2"),
		list(SPECIES_MAMMAL, "avian", FULL_DIGITIGRADE, "mammal_avian1"),
		list(SPECIES_MAMMAL, "avian", SQUISHED_DIGITIGRADE, "mammal_avian2"),
		list("sergal", "digitigrade", FULL_DIGITIGRADE, "sergal_digi1"),
	)
	for(var/accessory_type in list(/datum/sprite_accessory/genitals/testicles/single_new, /datum/sprite_accessory/genitals/testicles/sheath_new))
		var/datum/sprite_accessory/genitals/testicles/accessory = allocate(accessory_type)
		for(var/list/entry as anything in cases)
			configure_legs(human, entry[1], entry[2], entry[3])
			for(var/size in list(BALLS_SIZE_8, BALLS_SIZE_9, BALLS_SIZE_NEW_MAX))
				for(var/use_skintone in list(FALSE, TRUE))
					var/state = accessory.get_visible_sprite_state(size, FALSE, use_skintone, FALSE, "FRONT", ORGAN_SLOT_TESTICLES, human)
					var/expected = "testicles_[accessory.icon_state]_[size]_[entry[4]][use_skintone ? "_s" : ""]_0_FRONT"
					TEST_ASSERT_EQUAL(state, expected, "Выбран неверный вариант ног")
					TEST_ASSERT(icon_exists(accessory.icon, state), "Отсутствует спрайт [state]")
					var/icon/frame = icon(accessory.icon, state, EAST)
					TEST_ASSERT_EQUAL(frame.Height(), BALLS_SPRITE_HEIGHT, "Крупный спрайт обрезан до тайла")
					// Вид спереди закрывает ноги: боковой вырез не должен проходить через массу.
					var/icon/front_frame = icon(accessory.icon, state, SOUTH)
					var/front_state = "testicles_[accessory.icon_state]_[size][use_skintone ? "_s" : ""]_0_FRONT"
					var/icon/front_reference = icon(accessory.icon, front_state, SOUTH)
					TEST_ASSERT(front_frame.GetPixel(14, 14), "В виде спереди остался вырез под ногу: [state]")
					for(var/pixel_x in 1 to 32)
						for(var/pixel_y in 1 to BALLS_SPRITE_HEIGHT)
							TEST_ASSERT_EQUAL(front_frame.GetPixel(pixel_x, pixel_y), front_reference.GetPixel(pixel_x, pixel_y), "Вид спереди зависит от маски ног: [state]")
		var/obj/item/bodypart/right_leg = human.get_bodypart(BODY_ZONE_R_LEG)
		right_leg.use_digitigrade = NOT_DIGITIGRADE
		var/fallback = accessory.get_visible_sprite_state(BALLS_SIZE_NEW_MAX, FALSE, FALSE, FALSE, "FRONT", ORGAN_SLOT_TESTICLES, human)
		TEST_ASSERT_EQUAL(fallback, "testicles_[accessory.icon_state]_[BALLS_SIZE_NEW_MAX]_0_FRONT", "Разные ноги получили общую маску диги")
		TEST_ASSERT(icon_exists(accessory.icon, fallback), "Отсутствует запасной спрайт для неизвестного сочетания ног")
		var/oversize = accessory.get_visible_sprite_state(BALLS_SIZE_NEW_MAX + 1, FALSE, FALSE, FALSE, "FRONT", ORGAN_SLOT_TESTICLES)
		TEST_ASSERT_EQUAL(oversize, fallback, "Размер больше десяти не ограничен")
	var/datum/sprite_accessory/genitals/testicles/old_accessory = allocate(/datum/sprite_accessory/genitals/testicles/single)
	var/old_state = old_accessory.get_visible_sprite_state(BALLS_SIZE_NEW_MAX, FALSE, FALSE, FALSE, "FRONT", ORGAN_SLOT_TESTICLES, human)
	TEST_ASSERT_EQUAL(old_state, "testicles_single_[BALLS_SIZE_DEF_MAX]_0_FRONT", "Старые формы потеряли прежний предел размера")
	TEST_ASSERT_EQUAL(old_accessory.sprite_offset_y, 0, "Старые формы получили смещение высокого DMI")

/datum/unit_test/testicles_leg_sprite_selection/proc/configure_legs(mob/living/carbon/human/human, species_id, leg_type, digi_mode)
	for(var/zone in list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))
		var/obj/item/bodypart/leg = human.get_bodypart(zone)
		leg.species_id = species_id
		leg.base_bp_icon = DEFAULT_BODYPART_ICON_ORGANIC
		leg.digitigrade_type = leg_type
		leg.use_digitigrade = digi_mode

// Обычная отрисовка и редактор должны сохранять положение паха при высоте кадра 40.
/datum/unit_test/testicles_tall_sprite_alignment/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/obj/item/organ/genital/testicles/balls = human.give_genital(/obj/item/organ/genital/testicles)
	TEST_ASSERT_NOTNULL(balls, "Не удалось создать орган для примерки")
	balls.size = BALLS_SIZE_NEW_MAX
	for(var/shape in list("Single (New Tg)", "Sheath (New Tg)"))
		balls.shape = shape
		var/list/editable = list()
		human.render_genital_overlays(balls, editable)
		TEST_ASSERT(length(editable), "Редактор не получил слои [shape]")
		for(var/image/layer as anything in editable)
			TEST_ASSERT_EQUAL(layer.pixel_y, BALLS_SPRITE_OFFSET_Y, "Высокий кадр сместил орган относительно тела")
			var/icon/frame = icon(layer.icon, layer.icon_state, SOUTH)
			TEST_ASSERT_EQUAL(frame.Height(), BALLS_SPRITE_HEIGHT, "Редактор обрезал высокий кадр")
