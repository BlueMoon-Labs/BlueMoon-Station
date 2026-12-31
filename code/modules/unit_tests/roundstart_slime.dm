/datum/unit_test/roundstart_slime
	abstract_type = /datum/unit_test/roundstart_slime

/datum/unit_test/roundstart_slime/species_change/Run()
	var/mob/living/carbon/human/slime = allocate(/mob/living/carbon/human)
	slime.set_species(/datum/species/jelly/roundstartslime)
	TEST_ASSERT(isstartjelly(slime), "Стартовый слайм должен проходить проверку вида.")
	TEST_ASSERT(!slime.needs_heart() && !slime.undergoing_cardiac_arrest(), "Слайму не нужно сердце.")
	slime.regenerate_organs()
	TEST_ASSERT_NULL(slime.getorganslot(ORGAN_SLOT_HEART), "У стартового слайма не должно быть сердца.")
	TEST_ASSERT(istype(slime.getorganslot(ORGAN_SLOT_BRAIN), /obj/item/organ/brain/slime), "Ядро слайма должно быть органом мозга.")
	TEST_ASSERT(istype(slime.getorganslot(ORGAN_SLOT_TONGUE), /obj/item/organ/tongue/jelly), "Язык слайма должен быть желейным.")
	TEST_ASSERT(istype(slime.getorganslot(ORGAN_SLOT_EYES), /obj/item/organ/eyes/roundstartslime), "Глазки слайма должны быть фотосенсорными.")
	TEST_ASSERT(istype(slime.getorganslot(ORGAN_SLOT_EARS), /obj/item/organ/ears/jelly), "Слуховые тельца слайма должны находиться в груди.")
	TEST_ASSERT(slime.intercept_zImpact(list(slime)) & FALL_INTERCEPTED, "Слайм должен мягко приземляться.")
	TEST_ASSERT(isnull(slime.ability_actions[INNATE_ABILITY_HUMANOID_CUSTOMIZATION]), "Старое меню смены формы не должно выдаваться слайму.")
	slime.set_species(/datum/species/human)
	TEST_ASSERT(!isstartjelly(slime) && slime.needs_heart() && slime.getorganslot(ORGAN_SLOT_HEART), "У человека должно быть сердце.")

/datum/unit_test/roundstart_slime/head_regrowth/Run()
	var/mob/living/carbon/human/slime = allocate(/mob/living/carbon/human)
	slime.set_species(/datum/species/jelly/roundstartslime)
	var/obj/item/organ/tongue/original_tongue = slime.getorganslot(ORGAN_SLOT_TONGUE)
	var/obj/item/bodypart/head/head = slime.get_bodypart(BODY_ZONE_HEAD)
	head.drop_limb()
	qdel(head)
	TEST_ASSERT(slime.regenerate_limb(BODY_ZONE_HEAD), "Голова слайма должна отрасти.")
	TEST_ASSERT_EQUAL(slime.getorganslot(ORGAN_SLOT_TONGUE), original_tongue, "Регенерация не должна заменять сохранившийся желейный язык.")

	slime.dna.species.mutanttongue = /obj/item/organ/tongue/lizard
	var/obj/item/organ/tongue/lizard/custom_tongue = new
	custom_tongue.Insert(slime, drop_if_replaced = FALSE)
	head = slime.get_bodypart(BODY_ZONE_HEAD)
	head.drop_limb()
	qdel(head)
	TEST_ASSERT_NULL(slime.getorganslot(ORGAN_SLOT_TONGUE), "Ящерский язык должен отделиться вместе с головой.")
	slime.blood_volume = BLOOD_VOLUME_NORMAL
	var/datum/action/innate/ability/limb_regrowth/regrowth = slime.ability_actions[INNATE_ABILITY_LIMB_REGROWTH]
	regrowth.Activate()
	TEST_ASSERT(slime.get_bodypart(BODY_ZONE_HEAD), "Способность слайма должна восстановить голову.")
	TEST_ASSERT(istype(slime.getorganslot(ORGAN_SLOT_TONGUE), /obj/item/organ/tongue/lizard), "Вместе с головой должен отрасти выбранный язык.")
	TEST_ASSERT(slime.can_speak_language(/datum/language/common), "После регенерации слайм должен снова говорить на общегалактическом.")
	var/list/scan = medical_scan_results(slime, slime)
	TEST_ASSERT_EQUAL(length(scan["missingOrgans"]), 0, "Анализатор не должен сообщать об отсутствии языка или сердца у восстановившегося слайма.")

/datum/unit_test/roundstart_slime/jelly_volume/Run()
	var/mob/living/carbon/human/slime = allocate(/mob/living/carbon/human)
	slime.set_species(/datum/species/jelly/roundstartslime)
	slime.blood_volume = BLOOD_VOLUME_NORMAL - 5
	slime.nutrition = NUTRITION_LEVEL_FED
	var/old_nutrition = slime.nutrition
	slime.handle_blood(1, 1)
	TEST_ASSERT(slime.blood_volume > BLOOD_VOLUME_NORMAL - 5, "Слайм должен восстанавливать желе при достаточном питании.")
	TEST_ASSERT_EQUAL(slime.nutrition, old_nutrition, "Восстановление желе до безопасного порога не должно тратить питание.")
	slime.blood_volume = BLOOD_VOLUME_BAD - 1
	slime.nutrition = 0
	slime.handle_blood(1, 2)
	TEST_ASSERT(length(slime.get_missing_limbs()) > 0, "При нехватке желе слайм должен втягивать конечность.")
	slime.blood_volume = BLOOD_VOLUME_NORMAL
	slime.nutrition = NUTRITION_LEVEL_FED
	var/obj/item/clothing/mask/breath/mask = allocate(/obj/item/clothing/mask/breath)
	var/obj/item/tank/internals/plasma/tank = allocate(/obj/item/tank/internals/plasma)
	slime.equip_to_slot(mask, ITEM_SLOT_MASK)
	slime.put_in_hands(tank)
	slime.internal = tank
	var/before_breath = slime.blood_volume
	slime.breathe()
	TEST_ASSERT(slime.blood_volume > before_breath, "Вдыхание плазмы должно восполнять запас желе.")

/datum/unit_test/roundstart_slime/silver_slices/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/reagent_containers/food/snacks/pizza/margherita/pizza = allocate(/obj/item/reagent_containers/food/snacks/pizza/margherita)
	var/obj/item/reagent_containers/food/snacks/pizzaslice/margherita/slice = allocate(pizza.slice_path)
	ADD_TRAIT(pizza, TRAIT_FOOD_SILVER, INNATE_TRAIT)
	slice.OnCreatedFromProcessing(user, null, list(TOOL_PROCESSING_AMOUNT = pizza.slices_num), pizza)
	TEST_ASSERT(HAS_TRAIT(slice, TRAIT_FOOD_SILVER), "Порция должна наследовать признак еды из серебряного экстракта.")
