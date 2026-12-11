/// Concealment follows the worn cloak, and never removes an implant's concealment.
/datum/unit_test/cloak_concealment_backwear/Run()
	check_cloak(/obj/item/clothing/neck/cloak, ITEM_SLOT_NECK)
	check_cloak(/obj/item/clothing/suit/hooded/cloak/david, ITEM_SLOT_OCLOTHING)

/datum/unit_test/cloak_concealment_backwear/proc/check_cloak(cloak_type, slot)
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/obj/item/storage/backpack/backpack = allocate(/obj/item/storage/backpack)
	var/obj/item/clothing/cloak = allocate(cloak_type)
	var/datum/action/item_action/cloak_concealment/back/toggle = locate() in cloak.actions
	TEST_ASSERT_NOTNULL(toggle, "Cloak has no backwear toggle.")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(backpack, ITEM_SLOT_BACK), "Cannot equip backpack.")
	TEST_ASSERT(wearer.put_in_hands(cloak), "Cannot hold cloak.")
	TEST_ASSERT_NULL(toggle.owner, "Holding a cloak grants its concealment action.")
	TEST_ASSERT(!toggle.Trigger(), "A cloak in hand can toggle concealment.")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(cloak, slot), "Cannot equip [cloak_type].")
	TEST_ASSERT_EQUAL(toggle.owner, wearer, "Worn cloak did not grant its action.")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[BACK_LAYER], "Backpack is hidden by default.")
	TEST_ASSERT(toggle.Trigger(), "Backwear toggle failed.")
	TEST_ASSERT_NULL(wearer.overlays_standing[BACK_LAYER], "Backpack remains visible under cloak.")
	wearer.update_inv_back()
	TEST_ASSERT_NULL(wearer.overlays_standing[BACK_LAYER], "Redrawing backwear reveals it.")
	TEST_ASSERT(wearer.dropItemToGround(cloak), "Cannot remove cloak.")
	TEST_ASSERT_NULL(toggle.owner, "Removed cloak retains its action owner.")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[BACK_LAYER], "Removing cloak did not reveal backpack.")
	TEST_ASSERT(!HAS_TRAIT(wearer, TRAIT_HIDE_BACKPACK), "Cloak left an implant trait on wearer.")

	var/mob/living/carbon/human/next_wearer = allocate(/mob/living/carbon/human)
	var/obj/item/storage/backpack/next_backpack = allocate(/obj/item/storage/backpack)
	TEST_ASSERT(next_wearer.equip_to_slot_if_possible(next_backpack, ITEM_SLOT_BACK), "Cannot equip next wearer's backpack.")
	TEST_ASSERT(next_wearer.equip_to_slot_if_possible(cloak, slot), "Cannot transfer cloak.")
	TEST_ASSERT_EQUAL(toggle.owner, next_wearer, "Transferred cloak retained its previous action owner.")
	TEST_ASSERT_NULL(next_wearer.overlays_standing[BACK_LAYER], "Transferred cloak lost its concealment setting.")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[BACK_LAYER], "Transferring cloak concealed previous wearer's backpack.")
	TEST_ASSERT(next_wearer.dropItemToGround(cloak), "Next wearer cannot remove cloak.")
	TEST_ASSERT_NOTNULL(next_wearer.overlays_standing[BACK_LAYER], "Removing transferred cloak left backpack hidden.")

	TEST_ASSERT(wearer.equip_to_slot_if_possible(cloak, slot), "Cannot re-equip cloak.")
	TEST_ASSERT_NULL(wearer.overlays_standing[BACK_LAYER], "Re-equipped cloak lost its setting.")
	ADD_TRAIT(wearer, TRAIT_HIDE_BACKPACK, "cloak_concealment_test")
	TEST_ASSERT(toggle.Trigger(), "Cannot disable cloak concealment.")
	TEST_ASSERT_NULL(wearer.overlays_standing[BACK_LAYER], "Disabling cloak reveals implant-hidden backpack.")
	TEST_ASSERT(wearer.dropItemToGround(cloak), "Cannot remove cloak with implant active.")
	TEST_ASSERT(HAS_TRAIT(wearer, TRAIT_HIDE_BACKPACK), "Removing cloak removed implant concealment.")
	REMOVE_TRAIT(wearer, TRAIT_HIDE_BACKPACK, "cloak_concealment_test")
	wearer.update_inv_back()
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[BACK_LAYER], "Backpack did not reappear after both sources stopped concealing it.")

	TEST_ASSERT(wearer.equip_to_slot_if_possible(cloak, slot), "Cannot equip cloak for deletion check.")
	TEST_ASSERT(toggle.Trigger(), "Cannot conceal backpack before deletion.")
	qdel(cloak)
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[BACK_LAYER], "Deleting worn cloak left backpack hidden.")

/// Exercise real rendered overlays for all tail and wing families, including animation.
/datum/unit_test/cloak_concealment_bodyparts/Run()
	check_cloak(/obj/item/clothing/neck/cloak/alt/boatcloak/polychromic, ITEM_SLOT_NECK)
	check_cloak(/obj/item/clothing/suit/hooded/cloak/david, ITEM_SLOT_OCLOTHING)

/datum/unit_test/cloak_concealment_bodyparts/proc/check_cloak(cloak_type, slot)
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	wearer.set_species(/datum/species/mammal)
	var/obj/item/clothing/cloak = allocate(cloak_type)
	TEST_ASSERT(wearer.equip_to_slot_if_possible(cloak, slot), "Cannot equip [cloak_type].")
	var/datum/action/item_action/cloak_concealment/tail/tail_toggle = locate() in cloak.actions
	var/datum/action/item_action/cloak_concealment/wings/wing_toggle = locate() in cloak.actions
	TEST_ASSERT_NOTNULL(tail_toggle, "Cloak subtype has no tail toggle.")
	TEST_ASSERT_NOTNULL(wing_toggle, "Cloak subtype has no wing toggle.")
	var/list/tail_parts = list("tail_lizard", "waggingtail_lizard", "mam_tail", "mam_waggingtail", "xenotail", "spines", "waggingspines")
	var/list/wing_parts = list("wings", "wingsopen", "deco_wings", "insect_wings", "xenodorsal")
	for(var/part in tail_parts + wing_parts)
		var/feature = GLOB.mutant_transform_list[part] || part
		wearer.dna.species.mutant_bodyparts = list()
		wearer.dna.features["wings"] = "None"
		var/list/choices = GLOB.mutant_reference_list[part]
		var/datum/sprite_accessory/accessory
		for(var/style in choices)
			var/datum/sprite_accessory/candidate = choices[style]
			if(!length(candidate.relevant_layers) || !candidate.icon_state || lowertext(candidate.icon_state) == "none")
				continue
			wearer.dna.features[feature] = style
			if(candidate.is_not_visible(wearer, FALSE))
				continue
			accessory = candidate
			break
		TEST_ASSERT_NOTNULL(accessory, "No visible accessory found for [part].")
		wearer.dna.species.mutant_bodyparts[part] = wearer.dna.features[feature]
		wearer.update_mutant_bodyparts()
		TEST_ASSERT(has_accessory(wearer, accessory, part), "[part] is not visible before concealment.")
		var/datum/action/item_action/cloak_concealment/toggle = (part in tail_parts) ? tail_toggle : wing_toggle
		TEST_ASSERT(toggle.Trigger(), "Cannot conceal [part].")
		TEST_ASSERT(!has_accessory(wearer, accessory, part), "[part] remains rendered under cloak.")
		wearer.update_mutant_bodyparts()
		TEST_ASSERT(!has_accessory(wearer, accessory, part), "Redrawing reveals concealed [part].")
		TEST_ASSERT_EQUAL(wearer.dna.features[feature], accessory.name, "Concealment changed the selected [part].")
		TEST_ASSERT(!cloak.conceal_back, "Hiding [part] also hides backwear.")
		TEST_ASSERT(!((part in tail_parts) ? cloak.conceal_wings : cloak.conceal_tail), "Tail and wing toggles are coupled.")
		TEST_ASSERT(wearer.dropItemToGround(cloak), "Cannot remove cloak hiding [part].")
		TEST_ASSERT(has_accessory(wearer, accessory, part), "Removing cloak did not reveal [part].")
		TEST_ASSERT(wearer.equip_to_slot_if_possible(cloak, slot), "Cannot re-equip cloak hiding [part].")
		TEST_ASSERT(!has_accessory(wearer, accessory, part), "Re-equipping cloak lost concealment of [part].")
		TEST_ASSERT(toggle.Trigger(), "Cannot show [part].")
		TEST_ASSERT(has_accessory(wearer, accessory, part), "Toggling did not show [part].")

/datum/unit_test/cloak_concealment_bodyparts/proc/has_accessory(mob/living/carbon/human/wearer, datum/sprite_accessory/accessory, part)
	var/part_string = accessory.mutant_part_string || part
	for(var/layer in accessory.relevant_layers)
		for(var/mutable_appearance/overlay as anything in wearer.overlays_standing[layer])
			if(overlay.icon == accessory.icon && findtext(overlay.icon_state, "_[part_string]_[accessory.icon_state]_"))
				return TRUE
	return FALSE

/// Suit cloaks retain their hood action; unrelated outerwear gains no concealment.
/datum/unit_test/cloak_concealment_suit_actions/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/list/cloak_types = list(
		/obj/item/clothing/suit/hooded/cloak/david,
		/obj/item/clothing/suit/hooded/cloak/goliath,
		/obj/item/clothing/suit/hooded/cloak/drake,
		/obj/item/clothing/suit/hooded/cloak/zuliecloak,
		/obj/item/clothing/suit/hooded/teshari,
		/obj/item/clothing/suit/hooded/teshari/beltcloak,
		/obj/item/clothing/suit/armor/hos/trenchcoat/cloak,
		/obj/item/clothing/suit/bm/sergal_leather_cape,
		/obj/item/clothing/suit/bm/sergal_red_cape,
		/obj/item/clothing/suit/donator/bm/agentcape,
	)
	for(var/cloak_type in cloak_types)
		var/obj/item/clothing/cloak = allocate(cloak_type)
		var/count = 0
		for(var/datum/action/item_action/cloak_concealment/action in cloak.actions)
			count++
			TEST_ASSERT(!cloak.item_action_slot_check(ITEM_SLOT_HANDS, wearer, action), "[cloak_type] grants concealment from hands.")
			TEST_ASSERT(cloak.item_action_slot_check(ITEM_SLOT_OCLOTHING, wearer, action), "[cloak_type] does not grant concealment from outerwear slot.")
		TEST_ASSERT_EQUAL(count, 3, "[cloak_type] does not have all three concealment actions.")

	var/obj/item/clothing/suit/hooded/cloak/red_cloak = allocate(/obj/item/clothing/suit/hooded/cloak/david)
	TEST_ASSERT(wearer.equip_to_slot_if_possible(red_cloak, ITEM_SLOT_OCLOTHING), "Cannot equip red cloak.")
	var/datum/action/item_action/toggle_hood/hood_toggle = locate() in red_cloak.actions
	TEST_ASSERT_NOTNULL(hood_toggle, "Red cloak lost its hood action.")
	for(var/datum/action/item_action/cloak_concealment/action in red_cloak.actions)
		TEST_ASSERT(action.Trigger(), "Red cloak concealment toggle failed.")
	TEST_ASSERT_NULL(wearer.head, "Concealment buttons unexpectedly raised the hood.")
	TEST_ASSERT(hood_toggle.Trigger(), "Original hood toggle failed.")
	TEST_ASSERT_EQUAL(wearer.head, red_cloak.hood, "Original hood button did not raise the hood.")
	for(var/datum/action/item_action/cloak_concealment/action in red_cloak.actions)
		TEST_ASSERT(action.Trigger(), "Concealment does not work with hood raised.")
	TEST_ASSERT_EQUAL(wearer.head, red_cloak.hood, "Concealment buttons unexpectedly lowered the hood.")

	var/obj/item/clothing/suit/hooded/wintercoat/coat = allocate(/obj/item/clothing/suit/hooded/wintercoat)
	TEST_ASSERT(!(locate(/datum/action/item_action/cloak_concealment) in coat.actions), "Unrelated winter coat gained cloak actions.")

/// Both slots contribute concealment until the last active source is removed.
/datum/unit_test/cloak_concealment_both_slots/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/obj/item/storage/backpack/backpack = allocate(/obj/item/storage/backpack)
	var/obj/item/clothing/neck/cloak/neck_cloak = allocate(/obj/item/clothing/neck/cloak)
	var/obj/item/clothing/suit/hooded/cloak/suit_cloak = allocate(/obj/item/clothing/suit/hooded/cloak/david)
	TEST_ASSERT(wearer.equip_to_slot_if_possible(backpack, ITEM_SLOT_BACK), "Cannot equip backpack.")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(neck_cloak, ITEM_SLOT_NECK), "Cannot equip neck cloak.")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(suit_cloak, ITEM_SLOT_OCLOTHING), "Cannot equip suit cloak.")
	var/datum/action/item_action/cloak_concealment/back/neck_toggle = locate() in neck_cloak.actions
	var/datum/action/item_action/cloak_concealment/back/suit_toggle = locate() in suit_cloak.actions
	TEST_ASSERT(neck_toggle.Trigger(), "Cannot conceal backpack with neck cloak.")
	TEST_ASSERT(suit_toggle.Trigger(), "Cannot conceal backpack with suit cloak.")
	TEST_ASSERT(neck_toggle.Trigger(), "Cannot disable neck cloak concealment.")
	TEST_ASSERT_NULL(wearer.overlays_standing[BACK_LAYER], "Neck cloak revealed backwear still concealed by suit cloak.")
	TEST_ASSERT(wearer.dropItemToGround(suit_cloak), "Cannot remove suit cloak.")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[BACK_LAYER], "Removing last active source did not reveal backwear.")
	TEST_ASSERT(neck_toggle.Trigger(), "Cannot re-enable neck cloak concealment.")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(suit_cloak, ITEM_SLOT_OCLOTHING), "Cannot re-equip suit cloak.")
	TEST_ASSERT(wearer.dropItemToGround(neck_cloak), "Cannot remove neck cloak.")
	TEST_ASSERT_NULL(wearer.overlays_standing[BACK_LAYER], "Removing neck cloak revealed backwear concealed by suit cloak.")
	TEST_ASSERT(suit_toggle.Trigger(), "Cannot disable last active source.")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[BACK_LAYER], "Disabling last active source did not reveal backwear.")
