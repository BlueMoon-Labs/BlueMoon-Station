/// Видовой набор одежды (тешари) рисует вещь своим спрайтом только там, где он есть.
/// Без спрайта BYOND показывает безымянный стейт файла: каску, бронежилет, комбинезон или ботинки.
/datum/unit_test/species_worn_icons
	var/list/states_by_file = list()

/datum/unit_test/species_worn_icons/proc/has_state(icon_file, state)
	var/key = "[icon_file]"
	var/list/states = states_by_file[key]
	if(!states)
		states = list()
		for(var/existing in icon_states(icon_file))
			states[existing] = TRUE
		states_by_file[key] = states
	return !isnull(state) && states[state]

/datum/unit_test/species_worn_icons/proc/teshari()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	wearer.set_species(/datum/species/mammal/teshari)
	wearer.dna.features["body_model"] = MALE
	return wearer

/datum/unit_test/species_worn_icons/Run()
	var/mob/living/carbon/human/wearer = teshari()
	var/datum/species/teshari = wearer.dna.species
	TEST_ASSERT(teshari.icon_uniform && teshari.icon_head && teshari.icon_feet, "test premise: у тешари свой набор одежды")

	var/list/missing = list(
		/obj/item/clothing/under/pants/jeans = list(ITEM_SLOT_ICLOTHING, UNIFORM_LAYER, teshari.icon_uniform),
		/obj/item/clothing/head/beanie = list(ITEM_SLOT_HEAD, HEAD_LAYER, teshari.icon_head),
		/obj/item/clothing/shoes/roman = list(ITEM_SLOT_FEET, SHOES_LAYER, teshari.icon_feet),
	)
	for(var/path in missing)
		var/list/spec = missing[path]
		var/obj/item/worn = allocate(path)
		TEST_ASSERT(!has_state(spec[3], worn.icon_state), "test premise: у [path] нет тешарьского спрайта")
		TEST_ASSERT(wearer.equip_to_slot_if_possible(worn, spec[1], disable_warning = TRUE), "test premise: [path] должен надеться")
		var/mutable_appearance/overlay = wearer.overlays_standing[spec[2]]
		TEST_ASSERT_NOTNULL(overlay, "[path] на тешари не нарисован")
		TEST_ASSERT_EQUAL(overlay.icon_state, worn.icon_state, "[path] на тешари рисуется чужим стейтом")
		TEST_ASSERT(has_state(overlay.icon, overlay.icon_state), "[path] на тешари берёт стейт [overlay.icon_state] из [overlay.icon], где его нет: виден безымянный стейт файла")

	var/obj/item/clothing/shoes/jackboots/boots = allocate(/obj/item/clothing/shoes/jackboots)
	wearer.dropItemToGround(wearer.shoes, TRUE)
	TEST_ASSERT(wearer.equip_to_slot_if_possible(boots, ITEM_SLOT_FEET, disable_warning = TRUE), "test premise: берцы должны надеться")
	var/mutable_appearance/boots_overlay = wearer.overlays_standing[SHOES_LAYER]
	TEST_ASSERT_EQUAL("[boots_overlay.icon]", "[teshari.icon_feet]", "нарисованный для тешари спрайт берцев должен остаться")

	var/mob/living/carbon/human/hooded = teshari()
	var/obj/item/clothing/suit/hooded/teshari/cloak = allocate(/obj/item/clothing/suit/hooded/teshari)
	TEST_ASSERT(hooded.equip_to_slot_if_possible(cloak, ITEM_SLOT_OCLOTHING, disable_warning = TRUE), "test premise: плащ должен надеться")
	cloak.ui_action_click(hooded)
	TEST_ASSERT_EQUAL(hooded.head, cloak.hood, "test premise: капюшон должен натянуться")
	var/mutable_appearance/hood_overlay = hooded.overlays_standing[HEAD_LAYER]
	TEST_ASSERT(has_state(hood_overlay.icon, hood_overlay.icon_state), "капюшон тешари берёт стейт [hood_overlay.icon_state] из [hood_overlay.icon], где его нет")
	var/mutable_appearance/cloak_overlay = hooded.overlays_standing[SUIT_LAYER]
	TEST_ASSERT(has_state(cloak_overlay.icon, cloak_overlay.icon_state), "плащ тешари с капюшоном берёт стейт [cloak_overlay.icon_state] из [cloak_overlay.icon], где его нет")

	sweep(teshari())

/// Каждая вещь каждого слота проходит ту же пересборку оверлея, что при надевании.
/// Поля берутся из типа и кладутся в болванку слота: Initialize и equipped() тысяч вещей тут не нужны.
/datum/unit_test/species_worn_icons/proc/sweep(mob/living/carbon/human/wearer)
	var/datum/species/species = wearer.dna.species
	var/list/slots = list(
		list(ITEM_SLOT_HEAD, /obj/item/clothing/head, species.icon_head),
		list(ITEM_SLOT_OCLOTHING, /obj/item/clothing/suit, species.icon_suit),
		list(ITEM_SLOT_ICLOTHING, /obj/item/clothing/under, species.icon_uniform),
		list(ITEM_SLOT_FEET, /obj/item/clothing/shoes, species.icon_feet),
		list(ITEM_SLOT_GLOVES, /obj/item/clothing/gloves, species.icon_hands),
		list(ITEM_SLOT_EYES, /obj/item/clothing/glasses, species.icon_eyes),
		list(ITEM_SLOT_MASK, /obj/item/clothing/mask, species.icon_mask),
		list(ITEM_SLOT_EARS_LEFT, /obj/item/clothing/ears, species.icon_ears),
		list(ITEM_SLOT_NECK, /obj/item/clothing/neck, species.icon_neck),
		list(ITEM_SLOT_BACK, /obj/item, species.icon_back),
		list(ITEM_SLOT_BELT, /obj/item, species.icon_belt),
	)
	var/species_drawn = 0
	var/fallback = 0
	var/fallback_broken_for_all = 0
	var/list/wrong = list()
	var/own_sprite_shadowed = 0
	for(var/list/slot as anything in slots)
		var/obj/item/dummy = allocate(slot[2])
		var/species_file = slot[3]
		for(var/obj/item/path as anything in typesof(/obj/item))
			if(!(initial(path.slot_flags) & slot[1]) || !initial(path.icon_state))
				continue
			dummy.icon_state = initial(path.icon_state)
			dummy.item_state = initial(path.item_state)
			dummy.mob_overlay_icon = initial(path.mob_overlay_icon)
			dummy.anthro_mob_worn_overlay = initial(path.anthro_mob_worn_overlay)
			dummy.taur_mob_worn_overlay = initial(path.taur_mob_worn_overlay)
			dummy.mutantrace_variation = initial(path.mutantrace_variation)
			var/mutable_appearance/overlay = redraw(wearer, slot[1], dummy)
			if(!overlay)
				continue
			if("[overlay.icon]" == "[species_file]")
				species_drawn++
				if(!has_state(overlay.icon, overlay.icon_state))
					wrong += "[path] -> [overlay.icon_state]"
				else if(dummy.mob_overlay_icon && has_state(dummy.mob_overlay_icon, overlay.icon_state))
					own_sprite_shadowed++
			else
				fallback++
				if(!has_state(overlay.icon, overlay.icon_state))
					fallback_broken_for_all++
	log_test("species_worn_icons: тешарьским спрайтом [species_drawn] (из них поверх своего файла вещи [own_sprite_shadowed]), обычным спрайтом [fallback] (из них без спрайта у всех видов [fallback_broken_for_all])")
	TEST_ASSERT(species_drawn > 0, "test premise: обход не нашёл ни одной вещи с тешарьским спрайтом")
	if(length(wrong))
		TEST_FAIL("[length(wrong)] вещей на тешари берут отсутствующий стейт из видового файла и показывают его безымянный стейт: [jointext(wrong.Copy(1, min(length(wrong), 15) + 1), ", ")]")

/datum/unit_test/species_worn_icons/proc/redraw(mob/living/carbon/human/wearer, slot, obj/item/dummy)
	. = null
	switch(slot)
		if(ITEM_SLOT_HEAD)
			wearer.head = dummy
			wearer.update_inv_head()
			. = wearer.overlays_standing[HEAD_LAYER]
			wearer.head = null
		if(ITEM_SLOT_OCLOTHING)
			wearer.wear_suit = dummy
			wearer.update_inv_wear_suit()
			. = wearer.overlays_standing[SUIT_LAYER]
			wearer.wear_suit = null
		if(ITEM_SLOT_ICLOTHING)
			wearer.w_uniform = dummy
			wearer.update_inv_w_uniform()
			. = wearer.overlays_standing[UNIFORM_LAYER]
			wearer.w_uniform = null
		if(ITEM_SLOT_FEET)
			wearer.shoes = dummy
			wearer.update_inv_shoes()
			. = wearer.overlays_standing[SHOES_LAYER]
			wearer.shoes = null
		if(ITEM_SLOT_GLOVES)
			wearer.gloves = dummy
			wearer.update_inv_gloves()
			. = wearer.overlays_standing[GLOVES_LAYER]
			wearer.gloves = null
		if(ITEM_SLOT_EYES)
			wearer.glasses = dummy
			wearer.update_inv_glasses()
			. = wearer.overlays_standing[GLASSES_LAYER]
			wearer.glasses = null
		if(ITEM_SLOT_MASK)
			wearer.wear_mask = dummy
			wearer.update_inv_wear_mask()
			. = wearer.overlays_standing[FACEMASK_LAYER]
			wearer.wear_mask = null
		if(ITEM_SLOT_EARS_LEFT)
			wearer.ears = dummy
			wearer.update_inv_ears()
			. = wearer.overlays_standing[EAR_LEFT_LAYER]
			wearer.ears = null
		if(ITEM_SLOT_NECK)
			wearer.wear_neck = dummy
			wearer.update_inv_neck()
			. = wearer.overlays_standing[NECK_LAYER]
			wearer.wear_neck = null
		if(ITEM_SLOT_BACK)
			wearer.back = dummy
			wearer.update_inv_back()
			. = wearer.overlays_standing[BACK_LAYER]
			wearer.back = null
		if(ITEM_SLOT_BELT)
			wearer.belt = dummy
			wearer.update_inv_belt()
			. = wearer.overlays_standing[BELT_LAYER]
			wearer.belt = null

/datum/unit_test/species_body_form
	abstract_type = /datum/unit_test/species_body_form

/datum/unit_test/species_body_form/proc/mammal(legs = "Plantigrade", taur = "None")
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.dna.features["legs"] = legs
	body.dna.features["taur"] = taur
	body.dna.features["innate_features"] = list()
	body.set_species(/datum/species/mammal)
	return body

// При создании персонажа одежду выдают до первой полной отрисовки.
/datum/unit_test/species_body_form/clothing/Run()
	var/mob/living/carbon/human/body = mammal()
	var/obj/item/bodypart/left = body.get_bodypart(BODY_ZONE_L_LEG)
	var/obj/item/bodypart/right = body.get_bodypart(BODY_ZONE_R_LEG)
	ADD_TRAIT(body, TRAIT_HUMAN_NO_RENDER, REF(src))
	body.dna.features["legs"] = "Digitigrade"
	body.sync_innate_features()
	TEST_ASSERT(DIGITIGRADE in body.dna.species.species_traits, "Без отрисовки вид не получил признак пальцеходящих ног.")
	TEST_ASSERT(left.use_digitigrade == FULL_DIGITIGRADE && right.use_digitigrade == FULL_DIGITIGRADE, "Не применена форма обеих ног.")

	var/obj/item/clothing/under/pants/jeans/uniform = allocate(/obj/item/clothing/under/pants/jeans)
	uniform.mutantrace_variation = NONE
	TEST_ASSERT(body.equip_to_slot_if_possible(uniform, ITEM_SLOT_ICLOTHING, disable_warning = TRUE), "Не удалось надеть несовместимый с пальцеходящими ногами комбинезон.")
	TEST_ASSERT(left.use_digitigrade == SQUISHED_DIGITIGRADE && right.use_digitigrade == SQUISHED_DIGITIGRADE, "Неподходящая одежда не прижала ноги.")
	var/obj/item/clothing/suit/armor/vest/suit = allocate(/obj/item/clothing/suit/armor/vest)
	suit.mutantrace_variation = STYLE_DIGITIGRADE
	TEST_ASSERT(body.equip_to_slot_if_possible(suit, ITEM_SLOT_OCLOTHING, disable_warning = TRUE), "Не удалось надеть верхний слой.")
	TEST_ASSERT_EQUAL(left.use_digitigrade, FULL_DIGITIGRADE, "Не учтён приоритет совместимого верхнего слоя.")
	body.dropItemToGround(suit, TRUE)
	TEST_ASSERT_EQUAL(left.use_digitigrade, SQUISHED_DIGITIGRADE, "После снятия верхнего слоя не учтена оставшаяся одежда.")
	body.dropItemToGround(uniform, TRUE)
	TEST_ASSERT(left.use_digitigrade == FULL_DIGITIGRADE && right.use_digitigrade == FULL_DIGITIGRADE, "После снятия одежды ноги остались прижатыми.")
	REMOVE_TRAIT(body, TRAIT_HUMAN_NO_RENDER, REF(src))
	body.regenerate_icons()
	TEST_ASSERT_EQUAL(body.get_bodypart(BODY_ZONE_L_LEG), left, "После отрисовки подменена левая нога.")
	TEST_ASSERT_EQUAL(right.digitigrade_type, "digitigrade", "Отрисовка изменила форму правой ноги.")

/datum/unit_test/species_body_form/donor_leg/Run()
	var/mob/living/carbon/human/body = mammal()
	var/obj/item/bodypart/native = body.get_bodypart(BODY_ZONE_L_LEG)
	var/obj/item/bodypart/other = body.get_bodypart(BODY_ZONE_R_LEG)
	allocated += native
	native.drop_limb(special = TRUE)
	var/obj/item/bodypart/l_leg/digitigrade/donor = allocate(/obj/item/bodypart/l_leg/digitigrade)
	TEST_ASSERT(donor.attach_limb(body, special = TRUE), "Не удалось пришить пальцеходящую ногу.")
	TEST_ASSERT(DIGITIGRADE in body.dna.species.species_traits, "Установка единственной пальцеходящей ноги не обновила признак.")
	body.dna.features["legs"] = "Avian"
	body.sync_innate_features()
	body.update_body()
	body.update_mutant_bodyparts()
	TEST_ASSERT_EQUAL(other.digitigrade_type, "avian", "Выбранная форма не применилась к собственной ноге.")
	TEST_ASSERT_EQUAL(donor.digitigrade_type, "digitigrade", "Пересаженная нога потеряла исходную форму при смене внешности.")
	body.dna.features["legs"] = "Plantigrade"
	body.sync_innate_features()
	TEST_ASSERT_EQUAL(other.use_digitigrade, NOT_DIGITIGRADE, "Собственная нога осталась пальцеходящей.")
	donor.drop_limb(special = TRUE)
	TEST_ASSERT(!(DIGITIGRADE in body.dna.species.species_traits), "После удаления последней пальцеходящей ноги остался признак.")
	TEST_ASSERT(donor.attach_limb(body, special = TRUE), "Не удалось вернуть пересаженную ногу.")
	TEST_ASSERT(body.get_bodypart(BODY_ZONE_L_LEG) == donor && (DIGITIGRADE in body.dna.species.species_traits), "Возврат того же предмета не восстановил признак ног.")

/datum/unit_test/species_body_form/taur/Run()
	var/mob/living/carbon/human/body = mammal("Plantigrade", /datum/sprite_accessory/taur/horse::name)
	TEST_ASSERT_EQUAL(body.physiology.footstep_type, FOOTSTEP_MOB_SHOE, "У копытного тавра неверный звук шага.")
	// ДНК уже изменена, но механическое событие ещё не отправлено. Отрисовка не должна его заменять.
	body.dna.features["taur"] = /datum/sprite_accessory/taur/naga::name
	body.update_body()
	body.update_mutant_bodyparts()
	TEST_ASSERT_EQUAL(body.physiology.footstep_type, FOOTSTEP_MOB_SHOE, "Перерисовка сама сменила тип шагов.")
	TEST_ASSERT_NULL(locate(/datum/action/innate/ability/coiling) in body.actions, "Перерисовка сама выдала действие обвивания.")
	body.sync_innate_features()
	TEST_ASSERT_EQUAL(body.physiology.footstep_type, FOOTSTEP_MOB_CRAWL, "Не применён тип перемещения змеи.")
	var/datum/action/innate/ability/coiling/coil = locate() in body.actions
	TEST_ASSERT_NOTNULL(coil, "Змеиная форма не получила обвивание.")
	body.sync_innate_features()
	body.regenerate_icons()
	TEST_ASSERT_EQUAL(locate(/datum/action/innate/ability/coiling) in body.actions, coil, "Повторная синхронизация заменила действие обвивания.")
	body.dna.features["taur"] = /datum/sprite_accessory/taur/none::name
	body.sync_innate_features()
	TEST_ASSERT(QDELETED(coil) && !(locate(/datum/action/innate/ability/coiling) in body.actions), "После смены формы осталось действие обвивания.")
	TEST_ASSERT_NULL(body.physiology.footstep_type, "У тела без таврической формы остался звук шагов тавра.")

/datum/unit_test/species_body_form/naga/Run()
	var/mob/living/carbon/human/body = mammal("Plantigrade", /datum/sprite_accessory/taur/naga::name)
	body.dna.features["innate_features"] = list(INNATE_NAGA_TAIL)
	body.sync_innate_features()
	var/obj/item/bodypart/l_leg/naga_tail/tail = body.get_bodypart(BODY_ZONE_L_LEG)
	TEST_ASSERT(istype(tail), "Не создан опорный хвост наги.")
	allocated += tail
	var/datum/action/innate/ability/coiling/coil = locate() in body.actions
	TEST_ASSERT_NOTNULL(coil, "Нага с хвостом не получила обвивание.")
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	body.start_pulling(victim, GRAB_PASSIVE, MOVE_FORCE_OVERPOWERING, TRUE)
	TEST_ASSERT_EQUAL(body.pulling, victim, "Не удалось начать захват.")
	coil.coil_mob(victim)
	TEST_ASSERT(HAS_TRAIT(body, TRAIT_TAIL_COILED), "Хвост не обвил цель.")
	body.update_body()
	body.update_mutant_bodyparts()
	TEST_ASSERT_EQUAL(body.dna.features["taur"], /datum/sprite_accessory/taur/naga::name, "Поза обвивания перезаписала форму в ДНК.")
	TEST_ASSERT_EQUAL(coil.currently_coiled, victim, "Отрисовка прервала захват.")
	tail.drop_limb(special = TRUE)
	TEST_ASSERT(QDELETED(coil) && !HAS_TRAIT(body, TRAIT_TAIL_COILED), "Потеря опоры не прервала обвивание.")
	body.update_body()
	TEST_ASSERT_NULL(locate(/datum/action/innate/ability/coiling) in body.actions, "Отрисовка вернула действие без хвоста.")
	TEST_ASSERT(tail.attach_limb(body, special = TRUE), "Не удалось вернуть опорный хвост.")
	var/datum/action/innate/ability/coiling/restored = locate() in body.actions
	TEST_ASSERT(restored && !restored.currently_coiled && restored.owner == body, "Пришивание не вернуло свободное действие обвивания.")
	TEST_ASSERT_EQUAL(body.get_bodypart(BODY_ZONE_R_LEG), tail, "Пришивание потеряло общую опору обеих ног.")

/datum/unit_test/species_body_form/redraw/Run()
	var/mob/living/carbon/human/body = mammal()
	var/datum/species/form = body.dna.species
	var/obj/item/bodypart/l_leg/robot/prosthesis = allocate(/obj/item/bodypart/l_leg/robot)
	var/obj/item/bodypart/original = body.get_bodypart(BODY_ZONE_L_LEG)
	allocated += original
	TEST_ASSERT(prosthesis.replace_limb(body, TRUE), "Не удалось установить механическую ногу.")
	var/obj/item/bodypart/native = body.get_bodypart(BODY_ZONE_R_LEG)
	var/list/organs = body.internal_organs.Copy()
	var/datum/action/innate/ability/coiling/external = new
	allocated += external
	external.Grant(body)
	body.dna.features["legs"] = "Avian"
	body.dna.features["taur"] = /datum/sprite_accessory/taur/naga::name
	var/features = json_encode(body.dna.features)
	for(var/i in 1 to 3)
		body.update_body()
		form.handle_mutant_bodyparts(body)
		body.update_body_parts()
	TEST_ASSERT_EQUAL(json_encode(body.dna.features), features, "Обычная перерисовка изменила ДНК.")
	TEST_ASSERT(!length(organs ^ body.internal_organs) && body.get_bodypart(BODY_ZONE_R_LEG) == native && body.get_bodypart(BODY_ZONE_L_LEG) == prosthesis, "Отрисовка заменила орган или конечность.")
	TEST_ASSERT(!(DIGITIGRADE in form.species_traits) && !native.use_digitigrade && !prosthesis.use_digitigrade && prosthesis.status == BODYPART_ROBOTIC, "Перерисовка сама изменила форму или статус ног.")
	TEST_ASSERT(external.owner == body && !(locate(/datum/action/innate/ability/coiling) in form.species_actions), "Перерисовка подменила источник действия.")
	SEND_SIGNAL(body, COMSIG_HUMAN_BODY_FORM_CHANGED, TRUE)
	var/datum/action/innate/ability/coiling/owned = locate() in form.species_actions
	TEST_ASSERT(owned && owned != external && owned.owner == body && external.owner == body, "Один источник обвивания присвоил действие другого.")
	TEST_ASSERT(native.digitigrade_type == "avian" && native.use_digitigrade == FULL_DIGITIGRADE && (DIGITIGRADE in form.species_traits) && !prosthesis.use_digitigrade && prosthesis.status == BODYPART_ROBOTIC, "Событие формы не отделило собственную ногу от протеза.")
	body.dna.features["taur"] = /datum/sprite_accessory/taur/none::name
	body.dna.features["legs"] = "Plantigrade"
	SEND_SIGNAL(body, COMSIG_HUMAN_BODY_FORM_CHANGED, TRUE)
	TEST_ASSERT(QDELETED(owned) && !QDELETED(external) && external.owner == body && !(DIGITIGRADE in form.species_traits), "Снятие формы затронуло независимый источник или оставило признак ног.")
