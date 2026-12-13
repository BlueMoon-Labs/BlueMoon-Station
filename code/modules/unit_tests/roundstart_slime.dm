/datum/unit_test/roundstart_slime/species_change/Run()
	var/mob/living/carbon/human/slime = allocate(/mob/living/carbon/human)
	slime.set_species(/datum/species/jelly/roundstartslime)
	TEST_ASSERT(isstartjelly(slime), "Стартовый слайм должен проходить проверку вида.")
	TEST_ASSERT(!slime.needs_heart() && !slime.undergoing_cardiac_arrest(), "Слайм живёт без сердца.")
	slime.regenerate_organs()
	TEST_ASSERT_NULL(slime.getorganslot(ORGAN_SLOT_HEART), "Восстановление органов не должно создавать сердце.")
	TEST_ASSERT(istype(slime.getorganslot(ORGAN_SLOT_TONGUE), /obj/item/organ/tongue/jelly), "Язык должен быть желейным.")
	TEST_ASSERT(slime.intercept_zImpact(list(slime)) & FALL_INTERCEPTED, "Желейное тело смягчает падение.")
	var/start_key = slime.generate_icon_render_key()
	slime.set_species(/datum/species/jelly/slime)
	TEST_ASSERT(start_key != slime.generate_icon_render_key(), "Полупрозрачное и непрозрачное тела не должны делить кэш.")
	TEST_ASSERT(!isstartjelly(slime) && slime.needs_heart(), "У ксенобиологического слайма остаётся прежняя физиология.")
	TEST_ASSERT(istype(slime.getorganslot(ORGAN_SLOT_HEART), /obj/item/organ/heart/slime), "Должно вернуться сердце слайма.")
	TEST_ASSERT(!(slime.intercept_zImpact(list(slime)) & FALL_INTERCEPTED), "Мягкое приземление снимается вместе с видом.")
	slime.set_species(/datum/species/mammal)
	TEST_ASSERT(!isstartjelly(slime) && slime.needs_heart() && slime.getorganslot(ORGAN_SLOT_HEART), "У антропоморфа должно быть сердце.")
	TEST_ASSERT_NULL(slime.ability_actions?[INNATE_ABILITY_HUMANOID_CUSTOMIZATION], "Смена формы не должна переходить к антропоморфу.")

/datum/unit_test/roundstart_slime/jelly_volume/Run()
	var/mob/living/carbon/human/slime = allocate(/mob/living/carbon/human)
	slime.set_species(/datum/species/jelly/roundstartslime)
	slime.blood_volume = BLOOD_VOLUME_NORMAL - 5
	slime.nutrition = NUTRITION_LEVEL_FED
	var/old_nutrition = slime.nutrition
	slime.handle_blood(1, 1)
	TEST_ASSERT(slime.blood_volume > BLOOD_VOLUME_NORMAL - 5, "При наличии питания желе должно восстанавливаться.")
	TEST_ASSERT_EQUAL(slime.nutrition, old_nutrition, "Возле нормы регенерация не расходует питание.")
	slime.blood_volume = BLOOD_VOLUME_BAD - 20
	slime.integrating_blood = 25
	var/previous_losebreath = slime.losebreath
	slime.handle_blood(1, 2)
	TEST_ASSERT_EQUAL(slime.losebreath, previous_losebreath, "Переливание временно компенсирует дефицит желе.")
	slime.integrating_blood = 0
	slime.handle_blood(1, 3)
	TEST_ASSERT_EQUAL(slime.losebreath, previous_losebreath + 1, "Без переливания слайм задыхается.")
	TEST_ASSERT_EQUAL(length(slime.get_missing_limbs()), 0, "Стартовый слайм не поглощает собственные конечности.")
	var/obj/item/bodypart/arm = slime.get_bodypart(BODY_ZONE_L_ARM)
	arm.drop_limb()
	qdel(arm)
	slime.blood_volume = BLOOD_VOLUME_OKAY + 40
	var/datum/action/innate/ability/limb_regrowth/regrowth = slime.ability_actions[INNATE_ABILITY_LIMB_REGROWTH]
	TEST_ASSERT(regrowth?.IsAvailable(), "При достаточном запасе желе доступна регенерация.")
	regrowth.Activate()
	TEST_ASSERT(slime.get_bodypart(BODY_ZONE_L_ARM), "Слайм должен отрастить руку.")
	TEST_ASSERT_EQUAL(slime.blood_volume, BLOOD_VOLUME_OKAY, "Восстановление руки расходует 40 единиц желе.")

/datum/unit_test/roundstart_slime/character_form/Run()
	var/mob/living/carbon/human/slime = allocate(/mob/living/carbon/human)
	slime.set_species(/datum/species/jelly/roundstartslime)
	var/datum/preferences/profile = new
	allocated += profile
	profile.pref_species = new /datum/species/jelly/roundstartslime
	profile.all_quirks = list()
	profile.real_name = "Новый Облик"
	profile.features["mcolor2"] = "AACCEE"
	profile.features["ooc_notes"] = "закрытая заметка"
	var/previous_name = slime.real_name
	var/obj/item/organ/brain = slime.getorganslot(ORGAN_SLOT_BRAIN)
	slime.adjustBruteLoss(10)
	var/damage = slime.getBruteLoss()
	slime.apply_slime_character(profile)
	TEST_ASSERT_EQUAL(slime.dna.real_name, profile.real_name, "Превращение должно обновить имя в ДНК.")
	TEST_ASSERT_EQUAL(slime.dna.features["mcolor2"], "AACCEE", "Должен примениться второй цвет тела.")
	TEST_ASSERT(slime.dna.features["ooc_notes"] != profile.features["ooc_notes"], "Чужие заметки не переносятся.")
	TEST_ASSERT_EQUAL(slime.getBruteLoss(), damage, "Смена облика не лечит повреждения.")
	TEST_ASSERT_EQUAL(slime.getorganslot(ORGAN_SLOT_BRAIN), brain, "Смена облика в пределах вида не заменяет органы.")
	profile.real_name = "Следующий Облик"
	profile.pref_species = new /datum/species/human
	slime.setOrganLoss(ORGAN_SLOT_LUNGS, 10)
	slime.apply_slime_character(profile)
	TEST_ASSERT_EQUAL(slime.dna.species.type, /datum/species/human, "Превращение должно применить вид из слота.")
	TEST_ASSERT_EQUAL(slime.getOrganLoss(ORGAN_SLOT_LUNGS), 10, "Повреждение лёгких сохраняется при смене вида.")
	var/datum/status_effect/slime_transformed/effect = slime.has_status_effect(/datum/status_effect/slime_transformed)
	TEST_ASSERT_EQUAL(effect?.original_name, previous_name, "Повторное превращение сохраняет самое первое имя.")
