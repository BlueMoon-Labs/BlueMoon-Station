/datum/unit_test/vox_claws_wound/Run() // Bluemoon ADD
	var/mob/living/carbon/human/vox = allocate(/mob/living/carbon/human/species/mammal/vox)
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human)
	var/datum/species/vox_species = vox.dna.species
	TEST_ASSERT(!HAS_TRAIT(vox, TRAIT_RETRACTABLE_CLAWS), "The Vox does not need the claws quirk.")
	TEST_ASSERT_NULL(vox.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), "The Vox does not need a claws implant.")
	TEST_ASSERT_NULL(vox.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG), "Neither arm needs a claws implant.")

	// Aim reliably and force the top end of the existing damage range, without boosting the wound bonus.
	vox.dna.features["body_size"] = RESIZE_DEFAULT_SIZE
	vox.zone_selected = BODY_ZONE_R_ARM
	vox_species.punchdamagelow = vox_species.punchdamagehigh
	ADD_TRAIT(vox, TRAIT_PUGILIST, TRAIT_SOURCE_UNIT_TESTS)
	// The defender dispatches harm(), but its attack type must not turn the Vox cut into a burn.
	target.dna.species.attack_type = BURN
	target.dna.species.harm(vox, target)
	var/obj/item/bodypart/arm = target.get_bodypart(BODY_ZONE_R_ARM)
	TEST_ASSERT_EQUAL(arm.brute_dam, 10, "The strongest Vox claw hit still does 10 brute damage.")
	TEST_ASSERT_EQUAL(arm.burn_dam, 0, "The defender's damage type does not affect a Vox claw hit.")
	TEST_ASSERT_NOTNULL(arm.get_wound_type(/datum/wound/slash), "A natural claw hit can score a cut on a healthy unarmored limb.")
	TEST_ASSERT(arm.get_bleed_rate() > 0, "The cut bleeds through the normal wound system.")

/datum/unit_test/vox_claws_availability/Run() // Bluemoon ADD
	var/mob/living/carbon/human/vox = allocate(/mob/living/carbon/human/species/mammal/vox)
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/species/vox_species = vox.dna.species
	TEST_ASSERT_EQUAL(vox_species.get_unarmed_attack_sharpness(vox, ATTACK_EFFECT_CLAW), SHARP_EDGED, "Bare Vox claws are sharp from spawn.")
	TEST_ASSERT_EQUAL(vox_species.get_unarmed_attack_sharpness(vox, ATTACK_EFFECT_KICK), SHARP_NONE, "A kick is not a claw swipe.")
	TEST_ASSERT_EQUAL(human.dna.species.get_unarmed_attack_sharpness(human, ATTACK_EFFECT_CLAW), SHARP_NONE, "The animation alone does not make other species sharp.")
	var/obj/item/clothing/gloves/gloves = allocate(/obj/item/clothing/gloves/color/black)
	TEST_ASSERT(vox.equip_to_slot_if_possible(gloves, ITEM_SLOT_GLOVES, disable_warning = TRUE), "The Vox can still wear gloves.")
	TEST_ASSERT_EQUAL(vox_species.get_unarmed_attack_sharpness(vox, ATTACK_EFFECT_CLAW), SHARP_NONE, "Gloves cover the natural claws.")
	vox.dropItemToGround(gloves)
	var/obj/item/bodypart/arm = vox.get_active_hand()
	arm.change_bodypart_status(BODYPART_ROBOTIC)
	TEST_ASSERT_EQUAL(vox_species.get_unarmed_attack_sharpness(vox, ATTACK_EFFECT_CLAW), SHARP_NONE, "A robotic hand does not have the natural claws.")
