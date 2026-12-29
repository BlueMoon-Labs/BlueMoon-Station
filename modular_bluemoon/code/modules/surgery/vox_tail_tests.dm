/// The tail is a real targetable limb, but losing it does not remove either leg.
/datum/unit_test/vox_tail_anatomy/Run() // Bluemoon ADD
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/vox = allocate(/mob/living/carbon/human/species/mammal/vox)
	var/obj/item/bodypart/vox_tail/tail = vox.get_bodypart(BODY_ZONE_TAIL)
	TEST_ASSERT_NULL(surgeon.get_bodypart(BODY_ZONE_TAIL), "У обычного человека нет отдельной конечности для хвоста вокса.")
	TEST_ASSERT_NOTNULL(tail, "Вокс начинает с хвостом.")
	allocated += tail
	TEST_ASSERT_EQUAL(vox.get_vox_tail_hud_state(), "voxtail0", "Целый здоровый хвост отображается на кукле.")

	var/legs_before = vox.get_num_legs()
	var/hud_style = 'icons/mob/screen_midnight.dmi'
	var/healthy_doll_key = vox.get_healthdoll_cache_key(hud_style)
	var/obj/item/bodypart/chest = vox.get_bodypart(BODY_ZONE_CHEST)
	var/chest_damage = chest.brute_dam
	vox.apply_damage(8, BRUTE, BODY_ZONE_TAIL, wound_bonus = CANT_WOUND)
	TEST_ASSERT(tail.brute_dam > 0, "Удар по зоне хвоста повреждает хвост.")
	TEST_ASSERT_EQUAL(chest.brute_dam, chest_damage, "Удар по хвосту не перенаправляется в грудь.")
	TEST_ASSERT_NOTEQUAL(vox.get_vox_tail_hud_state(), "voxtail0", "Урон обновляет состояние хвоста на кукле.")
	TEST_ASSERT_NOTEQUAL(vox.get_healthdoll_cache_key(hud_style), healthy_doll_key, "Кэш куклы различает здоровый и повреждённый хвост.")
	var/damaged_tail_state = vox.get_vox_tail_hud_state()
	var/damage_before_amputation = tail.brute_dam

	surgeon.zone_selected = BODY_ZONE_TAIL
	var/datum/surgery/amputation/vox_tail/removal = allocate(/datum/surgery/amputation/vox_tail, vox, BODY_ZONE_TAIL, tail)
	TEST_ASSERT(removal.can_start(surgeon, vox, null), "Ампутация доступна на отдельной зоне.")
	var/datum/surgery_step/sever_limb/amputate = allocate(/datum/surgery_step/sever_limb)
	TEST_ASSERT(amputate.success(surgeon, vox, BODY_ZONE_TAIL, null, removal), "Штатный хирургический шаг отделяет хвост.")
	TEST_ASSERT_NULL(vox.get_bodypart(BODY_ZONE_TAIL), "Отделённый хвост больше не часть тела.")
	TEST_ASSERT_NULL(vox.get_vox_tail_hud_state(), "Отделённый хвост исчезает с куклы.")
	TEST_ASSERT_EQUAL(vox.get_num_legs(), legs_before, "Ампутация хвоста не влияет на ноги.")
	TEST_ASSERT(!tail.attach_limb(surgeon), "Чужой вид не получает анатомию вокса от хвоста.")
	var/damage_without_tail = vox.getBruteLoss()
	vox.apply_damage(8, BRUTE, BODY_ZONE_TAIL, wound_bonus = CANT_WOUND)
	TEST_ASSERT_EQUAL(vox.getBruteLoss(), damage_without_tail, "Удар по отсутствующему хвосту не повреждает другие конечности.")

	vox.set_species(/datum/species/mammal/vox)
	TEST_ASSERT_NULL(vox.get_bodypart(BODY_ZONE_TAIL), "Повторное применение той же расы не отращивает хвост.")
	var/datum/surgery/prosthetic_replacement/vox_tail/reattachment = allocate(/datum/surgery/prosthetic_replacement/vox_tail, vox, BODY_ZONE_TAIL)
	TEST_ASSERT(reattachment.can_start(surgeon, vox, tail), "Пришивание доступно, когда хвоста нет.")
	TEST_ASSERT(surgeon.put_in_active_hand(tail), "Хвост помещается в руку хирурга.")
	var/datum/surgery_step/replace_limb/add_prosthetic/vox_tail/reattach = allocate(/datum/surgery_step/replace_limb/add_prosthetic/vox_tail)
	TEST_ASSERT(reattach.success(surgeon, vox, BODY_ZONE_TAIL, tail, reattachment), "Хирургический шаг пришивает именно принесённый хвост.")
	TEST_ASSERT_EQUAL(vox.get_bodypart(BODY_ZONE_TAIL), tail, "В слот возвращается тот же предмет, а не новый хвост.")
	TEST_ASSERT_EQUAL(tail.brute_dam, damage_before_amputation, "Урон хвоста сохраняется после пришивания.")
	TEST_ASSERT_EQUAL(vox.get_vox_tail_hud_state(), damaged_tail_state, "Пришитый хвост снова отображается с правильным уроном.")

	vox.set_species(/datum/species/human)
	TEST_ASSERT_NULL(vox.get_bodypart(BODY_ZONE_TAIL), "При смене вида хвост вокса убирается.")

/datum/unit_test/vox_tail_targeting_and_icons/Run() // Bluemoon ADD
	var/atom/movable/screen/zone_sel/zones = allocate(/atom/movable/screen/zone_sel)
	TEST_ASSERT_EQUAL(zones.get_zone_at(26, 6), BODY_ZONE_TAIL, "На кукле прицеливания можно выбрать хвост.")
	TEST_ASSERT_EQUAL(zones.get_zone_at(19, 6), BODY_ZONE_L_LEG, "Новая зона не перекрывает ногу.")
	var/list/doll_states = icon_states('modular_bluemoon/icons/mob/hud/vox_tail_health.dmi')
	for(var/state in list("voxtail0", "voxtail1", "voxtail2", "voxtail3", "voxtail4", "voxtail5", "voxtail7", "voxtail_DEAD"))
		TEST_ASSERT(state in doll_states, "HUD хвоста имеет спрайт [state].")

/datum/unit_test/vox_tail_wagging/Run() // Bluemoon ADD
	var/mob/living/carbon/human/vox = allocate(/mob/living/carbon/human/species/mammal/vox)
	var/datum/species/species = vox.dna.species
	var/obj/item/bodypart/vox_tail/tail = vox.get_bodypart(BODY_ZONE_TAIL)
	TEST_ASSERT_NOTNULL(tail, "Вокс начинает с хвостом.")
	allocated += tail
	vox.dna.features["body_model"] = MALE
	vox.dna.features["color_scheme"] = ADVANCED_CHARACTER_COLORING
	vox.dna.features["vox_tail_color"] = "123456"
	vox.dna.features -= "tail_primary"
	vox.update_body()
	vox.update_mutant_bodyparts()
	TEST_ASSERT(has_tail_color(vox, "m_tail_vox_tail_BEHIND", "#123456") && !("tail_primary" in vox.dna.features), "Для неподвижного хвоста изменён цвет или добавлен ключ в ДНК.")
	var/obj/item/bodypart/chest = vox.get_bodypart(BODY_ZONE_CHEST)
	var/list/chest_icons = chest.get_limb_icon()
	var/image/torso = chest_icons[1]
	TEST_ASSERT_EQUAL(torso.icon, 'modular_bluemoon/icons/mob/human/vox_tailless.dmi', "На торсе больше нет второго хвоста.")
	TEST_ASSERT(has_tail_state(vox, BODY_BEHIND_LAYER, "m_tail_vox_tail_BEHIND"), "Неподвижный хвост рисуется отдельно от торса.")
	TEST_ASSERT(species.can_wag_tail(vox), "Вокс с хвостом может использовать эмоут wag.")

	species.start_wagging_tail(vox)
	TEST_ASSERT(species.is_wagging_tail(), "Виляние включено.")
	vox.update_body()
	vox.update_mutant_bodyparts()
	TEST_ASSERT(has_tail_color(vox, "m_tailwag_vox_tail_BEHIND", "#123456") && !("tail_primary" in vox.dna.features), "Анимация хвоста потеряла цвет или дописала резервную окраску в ДНК.")
	TEST_ASSERT(has_tail_state(vox, BODY_BEHIND_LAYER, "m_tailwag_vox_tail_BEHIND"), "Анимация сбоку и спереди рисуется за телом.")
	TEST_ASSERT(has_tail_state(vox, BODY_FRONT_LAYER, "m_tailwag_vox_tail_FRONT"), "Анимация со спины рисуется поверх тела.")
	TEST_ASSERT(!has_tail_state(vox, BODY_BEHIND_LAYER, "m_tail_vox_tail_BEHIND"), "При вилянии неподвижного хвоста нет.")

	species.stop_wagging_tail(vox)
	TEST_ASSERT(!species.is_wagging_tail(), "Виляние выключено.")
	TEST_ASSERT(has_tail_state(vox, BODY_BEHIND_LAYER, "m_tail_vox_tail_BEHIND"), "Неподвижный хвост возвращается после остановки.")
	TEST_ASSERT(!has_tail_state(vox, BODY_FRONT_LAYER, "m_tailwag_vox_tail_FRONT"), "Анимированный слой очищен.")

	species.start_wagging_tail(vox)
	tail.drop_limb(special = TRUE)
	TEST_ASSERT(!species.is_wagging_tail() && !species.can_wag_tail(vox), "Отделение останавливает анимацию и блокирует эмоут.")
	species.start_wagging_tail(vox)
	TEST_ASSERT(!species.is_wagging_tail(), "Даже прямой вызов не запускает виляние без хвоста.")
	TEST_ASSERT(!has_tail_state(vox, BODY_BEHIND_LAYER, "m_tail_vox_tail_BEHIND"), "Без конечности неподвижный слой не возвращается.")
	TEST_ASSERT(!has_tail_state(vox, BODY_BEHIND_LAYER, "m_tailwag_vox_tail_BEHIND"), "После отделения анимация сбоку убрана.")
	TEST_ASSERT(!has_tail_state(vox, BODY_FRONT_LAYER, "m_tailwag_vox_tail_FRONT"), "После отделения анимация со спины убрана.")

	vox.dna.features["body_model"] = FEMALE
	TEST_ASSERT(tail.attach_limb(vox, special = TRUE), "Хвост можно вернуть.")
	TEST_ASSERT(species.can_wag_tail(vox) && !species.is_wagging_tail(), "Пришитым хвостом можно вилять, но он не начинает сам.")
	TEST_ASSERT(has_tail_state(vox, BODY_BEHIND_LAYER, "f_tail_vox_tail_BEHIND"), "Вторая модель тела получает свой неподвижный хвост.")

/datum/unit_test/vox_tail_wagging/proc/has_tail_color(mob/living/carbon/human/vox, state, expected)
	for(var/mutable_appearance/overlay as anything in vox.overlays_standing[BODY_BEHIND_LAYER])
		if(overlay.icon_state == state && overlay.color == expected)
			return TRUE
	return FALSE

/datum/unit_test/vox_tail_wagging/proc/has_tail_state(mob/living/carbon/human/vox, layer, state)
	for(var/mutable_appearance/overlay as anything in vox.overlays_standing[layer])
		if(overlay.icon_state == state)
			return TRUE
	return FALSE

/datum/unit_test/vox_tail_wagging/bubber/Run() // Bluemoon ADD
	var/list/styles = list("Vox (Bubber)", "Vox Primalis Tail")
	var/list/states = icon_states('modular_bluemoon/icons/mob/vox_tails_bubber.dmi')
	for(var/style in styles)
		var/datum/sprite_accessory/tails/mam_tails/vox/bubber/standing = GLOB.mam_tails_list[style]
		var/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/bubber/animated = GLOB.mam_tails_animated_list[style]
		TEST_ASSERT(istype(standing) && istype(animated), "[style] has both Vox tail variants registered.")
		TEST_ASSERT_EQUAL(standing.icon_state, animated.icon_state, "[style] selects the matching animation.")
		for(var/layer in list("BEHIND", "FRONT"))
			TEST_ASSERT("m_tail_[standing.icon_state]_[layer]" in states, "[style] has a stationary [layer] state.")
			TEST_ASSERT("m_tailwag_[animated.icon_state]_[layer]" in states, "[style] has an animated [layer] state.")
	for(var/removed_style in list("Vox Primalis Albino Tail", "Vox Primalis Brown Tail", "Vox Primalis Darkteal Tail", "Vox Primalis Yellow Tail"))
		TEST_ASSERT_NULL(GLOB.mam_tails_list[removed_style], "[removed_style] has been removed.")
		TEST_ASSERT_NULL(GLOB.mam_tails_animated_list[removed_style], "[removed_style] animation has been removed.")
	TEST_ASSERT(!("m_tail_primalis_albino_BEHIND" in states), "Removed Primalis palette states are gone.")
	TEST_ASSERT(!("m_tailwag_primalis_yellow_FRONT" in states), "Removed animated Primalis palette states are gone.")

	var/datum/preferences/navigation_test/prefs = allocate(/datum/preferences/navigation_test)
	prefs.pref_species = new /datum/species/mammal/vox
	var/datum/character_setup/editor = allocate(/datum/character_setup, prefs)
	prefs.features["mam_tail"] = "None"
	TEST_ASSERT_EQUAL(editor.mutant_part_value("mam_tail"), "Vox", "Old preferences fall back to the original Vox tail.")
	var/chosen_style = "Vox Primalis Tail"
	prefs.features["mam_tail"] = chosen_style
	TEST_ASSERT_EQUAL(editor.mutant_part_value("mam_tail"), chosen_style, "Character setup keeps the selected Bubber style.")
	prefs.features["mam_tail"] = "Vox Primalis Albino Tail"
	TEST_ASSERT_EQUAL(editor.mutant_part_value("mam_tail"), chosen_style, "Removed Primalis palettes fall back to the recolourable tail.")
	prefs.features["mam_tail"] = chosen_style

	var/mob/living/carbon/human/vox = allocate(/mob/living/carbon/human)
	prefs.copy_to(vox, icon_updates = FALSE, roundstart_checks = FALSE)
	vox.update_body()
	TEST_ASSERT_EQUAL(vox.dna.features["mam_tail"], chosen_style, "Applying a character does not reset the chosen Vox tail.")
	TEST_ASSERT(has_tail_state(vox, BODY_BEHIND_LAYER, "m_tail_primalis_BEHIND"), "The configured tail renders at rest.")
	var/datum/species/species = vox.dna.species
	species.start_wagging_tail(vox)
	TEST_ASSERT(has_tail_state(vox, BODY_FRONT_LAYER, "m_tailwag_primalis_FRONT"), "Wagging uses the chosen tail rather than the default.")

	var/obj/item/bodypart/vox_tail/tail = vox.get_bodypart(BODY_ZONE_TAIL)
	TEST_ASSERT_NOTNULL(tail, "The Bubber style still has a real Vox tail limb.")
	allocated += tail
	var/obj/item/bodypart/left = vox.get_bodypart(BODY_ZONE_L_LEG)
	var/obj/item/bodypart/right = vox.get_bodypart(BODY_ZONE_R_LEG)
	TEST_ASSERT(left.use_digitigrade && right.use_digitigrade, "При загрузке стиля не применились пальцеходящие ноги вокса.")
	tail.drop_limb(special = TRUE)
	vox.update_body()
	vox.update_mutant_bodyparts()
	TEST_ASSERT_NULL(vox.get_bodypart(BODY_ZONE_TAIL), "Перерисовка вернула отделённый хвост.")
	TEST_ASSERT_EQUAL(vox.dna.features["mam_tail"], chosen_style, "При ампутации утерян выбранный стиль хвоста.")
	TEST_ASSERT(!species.can_wag_tail(vox), "Перерисовка разрешила вилять отсутствующим хвостом.")
	TEST_ASSERT(!has_tail_state(vox, BODY_BEHIND_LAYER, "m_tail_primalis_BEHIND"), "При повторной отрисовке появился неподвижный хвост.")
	TEST_ASSERT(!has_tail_state(vox, BODY_FRONT_LAYER, "m_tailwag_primalis_FRONT"), "An amputated Bubber tail stops rendering.")
	TEST_ASSERT(tail.attach_limb(vox, special = TRUE), "The limb can be attached again.")
	vox.regenerate_icons()
	TEST_ASSERT_EQUAL(vox.get_bodypart(BODY_ZONE_TAIL), tail, "Полная перерисовка подменила пришитый хвост.")
	TEST_ASSERT_EQUAL(vox.dna.features["mam_tail"], chosen_style, "Пришивание сбросило стиль хвоста в ДНК.")
	TEST_ASSERT(species.can_wag_tail(vox) && !species.is_wagging_tail(), "Пришивание должно вернуть возможность виляния без запуска анимации.")
	TEST_ASSERT(vox.get_bodypart(BODY_ZONE_L_LEG) == left && vox.get_bodypart(BODY_ZONE_R_LEG) == right, "Замена хвоста подменила ноги вокса.")
	TEST_ASSERT(left.use_digitigrade && right.use_digitigrade && (DIGITIGRADE in species.species_traits), "После пересадки хвоста изменился тип ног вокса.")
	TEST_ASSERT(has_tail_state(vox, BODY_BEHIND_LAYER, "m_tail_primalis_BEHIND"), "Reattachment restores the same style at rest.")

/datum/unit_test/vox_tail_recolor/Run() // Bluemoon ADD
	var/datum/species/species = new /datum/species/mammal/vox
	var/list/features = list(
		"vox_body_model" = "Paradise",
		"vox_body_color" = VOX_BODY_COLOR_DEFAULT,
		"vox_limb_color" = VOX_LIMB_COLOR_DEFAULT,
		"vox_tail_color" = VOX_TAIL_COLOR_DEFAULT,
	)
	TEST_ASSERT(can_dye_vox_body(species, "Paradise"), "Модель Paradise окрашивается цветом чешуи.")
	TEST_ASSERT(can_dye_vox_body(species, "BlueMoon"), "Модель BlueMoon сохраняет окраску цветом чешуи.")
	TEST_ASSERT(!can_dye_vox_body(species, "Bubber Station"), "У модели Bubber остаётся запечённая палитра.")
	TEST_ASSERT(can_dye_vox_limbs(species, "Paradise"), "У модели Paradise есть отдельный цвет конечностей.")
	TEST_ASSERT(!can_dye_vox_limbs(species, "BlueMoon") && !can_dye_vox_limbs(species, "Bubber Station"), "У остальных моделей отдельного цвета конечностей нет.")
	TEST_ASSERT(can_dye_vox_tail(species), "Хвост вокса перекрашивается независимо от модели тела.")
	TEST_ASSERT_NULL(get_vox_body_dye(features), "Цвет по умолчанию оставляет оригинальную палитру Paradise.")
	TEST_ASSERT_NULL(get_vox_limb_dye(features), "Цвет конечностей по умолчанию оставляет оригинальную окраску Paradise.")
	TEST_ASSERT("vox_chest_m" in icon_states('modular_bluemoon/icons/mob/human/vox_model_paradise_tint.dmi'), "У маски Paradise есть состояния тела.")
	TEST_ASSERT("vox_digitigrade_1_l_leg_behind" in icon_states('modular_bluemoon/icons/mob/human/vox_model_paradise_tint.dmi'), "У маски Paradise есть состояния ног.")
	TEST_ASSERT_EQUAL(get_vox_body_display_color(features), "808D11", "Поле чешуи показывает естественный цвет модели Paradise.")
	TEST_ASSERT_EQUAL(get_vox_limb_display_color(features), "808D11", "Поле конечностей показывает естественный цвет модели Paradise.")
	TEST_ASSERT_EQUAL(get_vox_tail_color(features, FALSE), "808D11", "Хвост Paradise по умолчанию совпадает с естественной окраской модели.")
	features["vox_body_color"] = "C94A6E"
	TEST_ASSERT_EQUAL(get_vox_body_dye(features), "C94A6E", "Пользовательский цвет уходит в краситель чешуи.")
	TEST_ASSERT_NULL(get_vox_limb_dye(features), "Цвет чешуи не перекрашивает конечности.")
	TEST_ASSERT_EQUAL(get_vox_tail_color(features, FALSE), "808D11", "Цвет чешуи не перекрашивает хвост.")
	features["vox_limb_color"] = "445566"
	TEST_ASSERT_EQUAL(get_vox_limb_dye(features), "445566", "Конечности Paradise перекрашиваются своим цветом.")
	TEST_ASSERT_EQUAL(get_vox_body_dye(features), "C94A6E", "Цвет конечностей не меняет цвет тела.")
	TEST_ASSERT(is_vox_limb_zone(BODY_ZONE_L_ARM) && is_vox_limb_zone(BODY_ZONE_R_LEG), "Руки и ноги относятся к конечностям.")
	TEST_ASSERT(!is_vox_limb_zone(BODY_ZONE_CHEST) && !is_vox_limb_zone(BODY_ZONE_HEAD), "Голова и грудь не относятся к конечностям.")
	features["vox_tail_color"] = "112233"
	TEST_ASSERT_EQUAL(get_vox_tail_color(features, FALSE), "112233", "Хвост перекрашивается своим цветом без продвинутой раскраски.")
	TEST_ASSERT_EQUAL(get_vox_tail_color(features, TRUE), "112233", "Продвинутая раскраска использует тот же цвет хвоста.")
	features["vox_body_color"] = VOX_BODY_COLOR_DEFAULT
	features["vox_body_model"] = "BlueMoon"
	TEST_ASSERT_EQUAL(get_vox_body_display_color(features), VOX_BODY_COLOR_DEFAULT, "Поле чешуи показывает естественный цвет BlueMoon.")
	TEST_ASSERT_EQUAL(get_vox_tail_color(features, FALSE), "112233", "Хвост остаётся своего цвета при смене модели и чешуи.")
	features["vox_tail_color"] = VOX_TAIL_COLOR_DEFAULT
	TEST_ASSERT_EQUAL(get_vox_tail_color(features, FALSE), VOX_BODY_COLOR_DEFAULT, "Сброс цвета возвращает естественную окраску хвоста.")

	var/datum/sprite_accessory/tails/mam_tails/vox/resting_tail = GLOB.mam_tails_list["Vox"]
	var/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/animated_tail = GLOB.mam_tails_animated_list["Vox"]
	TEST_ASSERT(resting_tail?.do_colouration && resting_tail.color_src == MUTCOLORS, "Неподвижный хвост Vox перекрашивается.")
	TEST_ASSERT(animated_tail?.do_colouration && animated_tail.color_src == MUTCOLORS, "Анимация хвоста Vox перекрашивается.")
	var/datum/sprite_accessory/tails/mam_tails/vox/bubber/bubber_tail = GLOB.mam_tails_list["Vox (Bubber)"]
	var/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/bubber/bubber_animated = GLOB.mam_tails_animated_list["Vox (Bubber)"]
	TEST_ASSERT(bubber_tail?.do_colouration && bubber_tail.color_src == MUTCOLORS, "Серый хвост Vox (Bubber) тоже перекрашивается.")
	TEST_ASSERT(bubber_animated?.do_colouration && bubber_animated.color_src == MUTCOLORS, "Анимация Vox (Bubber) тоже перекрашивается.")
	var/datum/sprite_accessory/tails/mam_tails/vox/bubber/primalis/primalis_tail = GLOB.mam_tails_list["Vox Primalis Tail"]
	var/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/bubber/primalis/primalis_animated = GLOB.mam_tails_animated_list["Vox Primalis Tail"]
	TEST_ASSERT(primalis_tail?.do_colouration && primalis_tail.color_src == MUTCOLORS, "Серый хвост Primalis перекрашивается.")
	TEST_ASSERT(primalis_animated?.do_colouration && primalis_animated.color_src == MUTCOLORS, "Анимация хвоста Primalis перекрашивается.")
	TEST_ASSERT_EQUAL(resolve_vox_tail_style("Vox Primalis Albino Tail"), "Vox Primalis Tail", "Старые варианты Primalis переносятся на перекрашиваемый хвост.")
