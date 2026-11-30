/datum/unit_test/cluwne_mask_spawn_gate/Run()
	var/saved_round_type = GLOB.round_type
	for(var/mask_type in list(/obj/item/clothing/mask/gas/cluwne, /obj/item/clothing/mask/gas/cluwne/happy_cluwne))
		GLOB.round_type = ROUNDTYPE_EXTENDED
		var/obj/item/extended_mask = allocate(mask_type)
		GLOB.round_type = ROUNDTYPE_DYNAMIC_LIGHT
		var/obj/item/dynamic_mask = allocate(mask_type)
		GLOB.round_type = saved_round_type

		TEST_ASSERT(QDELETED(extended_mask), "[mask_type] must not spawn in Extended")
		TEST_ASSERT(!QDELETED(dynamic_mask), "[mask_type] must still spawn in Dynamic Light")

/datum/unit_test/cluwne_mutation_keeps_mask_in_extended/Run()
	var/mob/living/carbon/human/subject = allocate(/mob/living/carbon/human)
	var/obj/item/clothing/mask/gas/mask = allocate(/obj/item/clothing/mask/gas)
	TEST_ASSERT(subject.equip_to_slot_or_del(mask, ITEM_SLOT_MASK, TRUE), "Failed to equip the original mask")

	var/saved_round_type = GLOB.round_type
	GLOB.round_type = ROUNDTYPE_EXTENDED
	subject.dna.add_mutation(CLUWNEMUT)
	GLOB.round_type = saved_round_type

	TEST_ASSERT(subject.dna.check_mutation(CLUWNEMUT), "The Cluwne mutation must still apply in Extended")
	TEST_ASSERT_EQUAL(subject.wear_mask, mask, "The Cluwne mutation must not replace the original mask in Extended")
