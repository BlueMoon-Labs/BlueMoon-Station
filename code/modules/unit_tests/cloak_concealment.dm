/// Select a radial entry without a client, exercising the real action and choice mapping.
/datum/action/item_action/cloak_concealment/test_menu
	var/menu_choice = 1
	var/remove_during_menu = FALSE
	var/mob/transfer_during_menu
	var/disguise_during_menu
	var/list/last_choices

/datum/action/item_action/cloak_concealment/test_menu/choose_concealment(mob/user, list/choices)
	last_choices = choices.Copy()
	if(transfer_during_menu)
		var/obj/item/clothing/cloak = target
		var/slot = cloak.current_equipped_slot
		user.dropItemToGround(cloak)
		transfer_during_menu.equip_to_slot_if_possible(cloak, slot)
	else if(remove_during_menu)
		user.dropItemToGround(target)
	else if(disguise_during_menu)
		var/obj/item/clothing/cloak = target
		var/datum/action/item_action/chameleon/change/change = locate() in cloak.actions
		change.update_look(user, disguise_during_menu)
	return menu_choice ? choices[menu_choice] : null

/datum/unit_test/proc/mock_cloak_menu(obj/item/clothing/cloak)
	var/datum/action/item_action/cloak_concealment/original = locate() in cloak.actions
	qdel(original)
	return new /datum/action/item_action/cloak_concealment/test_menu(cloak)

/// The implant retains its standalone button and controls backwear without a cloak.
/datum/unit_test/cloak_concealment_backwear/Run()
	check_cloak(/obj/item/clothing/neck/cloak, ITEM_SLOT_NECK)
	check_cloak(/obj/item/clothing/suit/hooded/cloak/david, ITEM_SLOT_OCLOTHING)

/datum/unit_test/cloak_concealment_backwear/proc/check_cloak(cloak_type, slot)
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/obj/item/storage/backpack/backpack = allocate(/obj/item/storage/backpack)
	var/obj/item/clothing/cloak = allocate(cloak_type)
	var/datum/action/item_action/cloak_concealment/test_menu/menu = mock_cloak_menu(cloak)
	TEST_ASSERT(wearer.equip_to_slot_if_possible(backpack, ITEM_SLOT_BACK), "Cannot equip backpack.")
	TEST_ASSERT(wearer.put_in_hands(cloak), "Cannot hold cloak.")
	TEST_ASSERT_NULL(menu.owner, "Holding a cloak grants its concealment action.")
	TEST_ASSERT(!menu.Trigger(), "A cloak in hand can toggle concealment.")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(cloak, slot), "Cannot equip [cloak_type].")
	TEST_ASSERT_EQUAL(menu.owner, wearer, "Worn cloak did not grant its action.")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[BACK_LAYER], "Backpack is hidden by default.")
	TEST_ASSERT(!cloak.toggle_cloak_concealment(wearer, "back"), "Cloak can still conceal backwear.")
	var/obj/item/implant/hide_backpack/implant = allocate(/obj/item/implant/hide_backpack)
	TEST_ASSERT(implant.implant(wearer, null, TRUE), "Cannot implant storage concealment.")
	var/datum/action/item_action/hide_backpack/toggle = locate() in implant.actions
	TEST_ASSERT_NOTNULL(toggle, "Implant lost its standalone action.")
	TEST_ASSERT_EQUAL(toggle.owner, wearer, "Implant did not grant its standalone action.")
	TEST_ASSERT(toggle in wearer.actions, "Implant button is missing from wearer actions.")
	TEST_ASSERT_EQUAL(toggle.target, implant, "Backwear button is bound to clothing instead of implant.")
	toggle.cooldown = 0
	TEST_ASSERT_NULL(wearer.overlays_standing[BACK_LAYER], "Implant did not conceal backpack.")
	toggle.Trigger()
	TEST_ASSERT(!toggle.ability_active, "Standalone implant button did not disable concealment.")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[BACK_LAYER], "Cloak prevents implant from revealing backpack.")
	for(var/choice in 1 to 2)
		menu.menu_choice = choice
		TEST_ASSERT(menu.Trigger(), "Cannot select cloak menu entry.")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[BACK_LAYER], "Cloak menu hides backpack despite disabled implant.")
	toggle.Trigger()
	TEST_ASSERT_NULL(wearer.overlays_standing[BACK_LAYER], "Implant button cannot conceal backpack while wearing cloak.")
	TEST_ASSERT(wearer.dropItemToGround(cloak), "Cannot remove cloak with implant active.")
	TEST_ASSERT_NULL(menu.owner, "Removed cloak retains its menu.")
	TEST_ASSERT_EQUAL(toggle.owner, wearer, "Removing cloak removed implant button.")
	TEST_ASSERT(toggle in wearer.actions, "Implant button disappears after removing cloak.")
	TEST_ASSERT(toggle.IsAvailable(TRUE), "Implant button is unavailable without cloak.")
	TEST_ASSERT_NULL(wearer.overlays_standing[BACK_LAYER], "Removing cloak disabled implant concealment.")
	toggle.Trigger()
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[BACK_LAYER], "Implant button cannot reveal backpack after removing cloak.")
	qdel(cloak)
	TEST_ASSERT_EQUAL(toggle.owner, wearer, "Deleting cloak removed implant button.")
	toggle.Trigger()
	TEST_ASSERT_NULL(wearer.overlays_standing[BACK_LAYER], "Implant button cannot conceal backpack without cloak.")
	qdel(implant)
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[BACK_LAYER], "Removing implant left backpack hidden.")

/// Exercise real rendered overlays for all tail and wing families, including animation.
/datum/unit_test/cloak_concealment_bodyparts/Run()
	check_cloak(/obj/item/clothing/neck/cloak/alt/boatcloak/polychromic, ITEM_SLOT_NECK)
	check_cloak(/obj/item/clothing/suit/hooded/cloak/david, ITEM_SLOT_OCLOTHING)

/datum/unit_test/cloak_concealment_bodyparts/proc/check_cloak(cloak_type, slot)
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	wearer.set_species(/datum/species/mammal)
	var/obj/item/clothing/cloak = allocate(cloak_type)
	var/datum/action/item_action/cloak_concealment/test_menu/toggle = mock_cloak_menu(cloak)
	var/obj/item/storage/backpack/backpack = allocate(/obj/item/storage/backpack)
	TEST_ASSERT(wearer.equip_to_slot_if_possible(backpack, ITEM_SLOT_BACK), "Cannot equip backpack.")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(cloak, slot), "Cannot equip [cloak_type].")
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
		toggle.menu_choice = (part in tail_parts) ? 1 : 2
		TEST_ASSERT(toggle.Trigger(), "Cannot conceal [part].")
		TEST_ASSERT(!has_accessory(wearer, accessory, part), "[part] remains rendered under cloak.")
		wearer.update_mutant_bodyparts()
		TEST_ASSERT(!has_accessory(wearer, accessory, part), "Redrawing reveals concealed [part].")
		TEST_ASSERT_EQUAL(wearer.dna.features[feature], accessory.name, "Concealment changed the selected [part].")
		TEST_ASSERT_NOTNULL(wearer.overlays_standing[BACK_LAYER], "Hiding [part] also hides backwear.")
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
		TEST_ASSERT_EQUAL(count, 1, "[cloak_type] must have exactly one concealment menu action.")

	var/obj/item/clothing/suit/hooded/cloak/red_cloak = allocate(/obj/item/clothing/suit/hooded/cloak/david)
	var/datum/action/item_action/cloak_concealment/test_menu/menu = mock_cloak_menu(red_cloak)
	TEST_ASSERT(wearer.equip_to_slot_if_possible(red_cloak, ITEM_SLOT_OCLOTHING), "Cannot equip red cloak.")
	var/datum/action/item_action/toggle_hood/hood_toggle = locate() in red_cloak.actions
	TEST_ASSERT_NOTNULL(hood_toggle, "Red cloak lost its hood action.")
	for(var/choice in 1 to 2)
		menu.menu_choice = choice
		TEST_ASSERT(menu.Trigger(), "Red cloak concealment menu selection failed.")
	TEST_ASSERT_NULL(wearer.head, "Concealment buttons unexpectedly raised the hood.")
	TEST_ASSERT(hood_toggle.Trigger(), "Original hood toggle failed.")
	TEST_ASSERT_EQUAL(wearer.head, red_cloak.hood, "Original hood button did not raise the hood.")
	for(var/choice in 1 to 2)
		menu.menu_choice = choice
		TEST_ASSERT(menu.Trigger(), "Concealment does not work with hood raised.")
	TEST_ASSERT_EQUAL(wearer.head, red_cloak.hood, "Concealment buttons unexpectedly lowered the hood.")

	var/obj/item/clothing/suit/hooded/wintercoat/coat = allocate(/obj/item/clothing/suit/hooded/wintercoat)
	TEST_ASSERT(!(locate(/datum/action/item_action/cloak_concealment) in coat.actions), "Unrelated winter coat gained cloak actions.")

/// Both slots contribute concealment until the last active source is removed.
/datum/unit_test/cloak_concealment_both_slots/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	wearer.set_species(/datum/species/mammal)
	wearer.dna.species.mutant_bodyparts = list("mam_tail" = "Cat")
	wearer.dna.features["mam_tail"] = "Cat"
	var/obj/item/clothing/neck/cloak/neck_cloak = allocate(/obj/item/clothing/neck/cloak)
	var/obj/item/clothing/suit/hooded/cloak/suit_cloak = allocate(/obj/item/clothing/suit/hooded/cloak/david)
	var/datum/action/item_action/cloak_concealment/test_menu/neck_toggle = mock_cloak_menu(neck_cloak)
	var/datum/action/item_action/cloak_concealment/test_menu/suit_toggle = mock_cloak_menu(suit_cloak)
	TEST_ASSERT(wearer.equip_to_slot_if_possible(neck_cloak, ITEM_SLOT_NECK), "Cannot equip neck cloak.")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(suit_cloak, ITEM_SLOT_OCLOTHING), "Cannot equip suit cloak.")
	TEST_ASSERT(length(wearer.overlays_standing[BODY_BEHIND_LAYER]), "Tail is not visible initially.")
	TEST_ASSERT(neck_toggle.Trigger(), "Cannot conceal tail with neck cloak.")
	TEST_ASSERT(suit_toggle.Trigger(), "Cannot conceal tail with suit cloak.")
	TEST_ASSERT(neck_toggle.Trigger(), "Cannot disable neck cloak concealment.")
	TEST_ASSERT_EQUAL(length(wearer.overlays_standing[BODY_BEHIND_LAYER]), 0, "Neck cloak revealed tail still concealed by suit cloak.")
	TEST_ASSERT(wearer.dropItemToGround(suit_cloak), "Cannot remove suit cloak.")
	TEST_ASSERT(length(wearer.overlays_standing[BODY_BEHIND_LAYER]), "Removing last active source did not reveal tail.")
	TEST_ASSERT(neck_toggle.Trigger(), "Cannot re-enable neck cloak concealment.")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(suit_cloak, ITEM_SLOT_OCLOTHING), "Cannot re-equip suit cloak.")
	TEST_ASSERT(wearer.dropItemToGround(neck_cloak), "Cannot remove neck cloak.")
	TEST_ASSERT_EQUAL(length(wearer.overlays_standing[BODY_BEHIND_LAYER]), 0, "Removing neck cloak revealed tail concealed by suit cloak.")
	TEST_ASSERT(suit_toggle.Trigger(), "Cannot disable last active source.")
	TEST_ASSERT(length(wearer.overlays_standing[BODY_BEHIND_LAYER]), "Disabling last active source did not reveal tail.")

/// Cancelling, removing or transferring the cloak during a radial selection must not apply it.
/datum/unit_test/cloak_concealment_radial_menu/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/obj/item/clothing/neck/cloak/cloak = allocate(/obj/item/clothing/neck/cloak)
	var/datum/action/item_action/cloak_concealment/test_menu/menu = mock_cloak_menu(cloak)
	TEST_ASSERT(wearer.equip_to_slot_if_possible(cloak, ITEM_SLOT_NECK), "Cannot equip cloak.")
	menu.menu_choice = 0
	TEST_ASSERT(!menu.Trigger(), "Cancelling the menu applied a selection.")
	TEST_ASSERT_EQUAL(length(menu.last_choices), 2, "Radial menu must offer only tail and wings.")
	TEST_ASSERT(!("Спрятать снаряжение на спине" in menu.last_choices), "Implant control is still present in cloak menu.")
	TEST_ASSERT("Спрятать хвост" in menu.last_choices, "Missing tail entry.")
	TEST_ASSERT("Спрятать крылья" in menu.last_choices, "Missing wings entry.")
	TEST_ASSERT(!cloak.conceal_tail && !cloak.conceal_wings, "Cancelling changed concealment.")
	menu.menu_choice = 1
	TEST_ASSERT(menu.Trigger(), "Cannot select tail concealment.")
	TEST_ASSERT(cloak.conceal_tail && !cloak.conceal_wings, "Tail selection changed other settings.")
	menu.menu_choice = 0
	TEST_ASSERT(!menu.Trigger(), "Cancelling changed an existing setting.")
	TEST_ASSERT("Показать хвост" in menu.last_choices, "Menu does not reflect tail concealment.")
	TEST_ASSERT(cloak.conceal_tail, "Cancelling revealed the tail.")
	menu.menu_choice = 2
	menu.remove_during_menu = TRUE
	TEST_ASSERT(!menu.Trigger(), "Selection applied after removing cloak during menu.")
	TEST_ASSERT(!cloak.conceal_wings, "Removed cloak changed wings setting.")
	TEST_ASSERT_NULL(menu.owner, "Removed cloak retained the menu action.")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(cloak, ITEM_SLOT_NECK), "Cannot re-equip cloak.")
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	menu.remove_during_menu = FALSE
	menu.transfer_during_menu = recipient
	TEST_ASSERT(!menu.Trigger(), "Previous wearer applied a menu choice after transferring cloak.")
	TEST_ASSERT_EQUAL(menu.owner, recipient, "Cloak menu did not transfer to its new wearer.")
	TEST_ASSERT(!cloak.conceal_wings, "Transferring cloak applied the previous wearer's selection.")

/// A chameleon scarf/tie or suit gets one menu only while disguised as a cloak.
/datum/unit_test/cloak_concealment_chameleon/Run()
	check_disguise(/obj/item/clothing/neck/cloak/chameleon, /obj/item/clothing/neck/scarf, /obj/item/clothing/neck/cloak, /obj/item/clothing/neck/cloak/hos, ITEM_SLOT_NECK)
	check_disguise(/obj/item/clothing/suit/chameleon, /obj/item/clothing/suit/hooded/wintercoat, /obj/item/clothing/suit/hooded/cloak/david, /obj/item/clothing/suit/hooded/cloak/goliath, ITEM_SLOT_OCLOTHING)

/datum/unit_test/cloak_concealment_chameleon/proc/check_disguise(chameleon_type, ordinary_disguise, cloak_disguise, next_cloak_disguise, slot)
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	wearer.set_species(/datum/species/mammal)
	wearer.dna.species.mutant_bodyparts = list("mam_tail" = "Cat", "deco_wings" = "Bat")
	wearer.dna.features["mam_tail"] = "Cat"
	wearer.dna.features["deco_wings"] = "Bat"
	wearer.dna.features["wings"] = "None"
	wearer.update_mutant_bodyparts()
	var/obj/item/storage/backpack/backpack = allocate(/obj/item/storage/backpack)
	TEST_ASSERT(wearer.equip_to_slot_if_possible(backpack, ITEM_SLOT_BACK), "Cannot equip backpack.")
	var/obj/item/clothing/chameleon = allocate(chameleon_type)
	TEST_ASSERT(!chameleon.can_conceal, "[chameleon_type] conceals things before selecting a cloak disguise.")
	TEST_ASSERT(!(locate(/datum/action/item_action/cloak_concealment) in chameleon.actions), "Non-cloak default disguise has a cloak menu.")
	var/datum/action/item_action/chameleon/change/change = locate() in chameleon.actions
	TEST_ASSERT_NOTNULL(change, "Missing chameleon action.")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(chameleon, slot), "Cannot equip chameleon clothing.")
	change.update_look(wearer, cloak_disguise)
	var/datum/action/item_action/cloak_concealment/menu = locate() in chameleon.actions
	TEST_ASSERT_NOTNULL(menu, "Cloak disguise did not gain a menu.")
	TEST_ASSERT_EQUAL(menu.owner, wearer, "Worn cloak disguise did not immediately grant its menu.")
	for(var/part in list("tail", "wings"))
		TEST_ASSERT(chameleon.toggle_cloak_concealment(wearer, part), "Cloak disguise cannot conceal [part].")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[BACK_LAYER], "Chameleon cloak hides backpack without implant.")
	TEST_ASSERT_EQUAL(length(wearer.overlays_standing[BODY_BEHIND_LAYER]), 0, "Chameleon cloak did not hide tail and wings.")
	change.update_look(wearer, next_cloak_disguise)
	TEST_ASSERT_EQUAL(locate(/datum/action/item_action/cloak_concealment) in chameleon.actions, menu, "Switching cloak disguises replaced the menu.")
	TEST_ASSERT(chameleon.conceal_tail && chameleon.conceal_wings, "Switching cloak disguises lost concealment settings.")
	// Direct update_item covers randomisation as well as manual disguise changes.
	change.update_item(ordinary_disguise)
	TEST_ASSERT(!chameleon.can_conceal, "Ordinary disguise retained concealment capability.")
	TEST_ASSERT(QDELETED(menu), "Ordinary disguise retained its cloak menu.")
	TEST_ASSERT(!(locate(/datum/action/item_action/cloak_concealment) in chameleon.actions), "Ordinary disguise still exposes the cloak menu.")
	TEST_ASSERT(!chameleon.conceal_tail && !chameleon.conceal_wings, "Ordinary disguise retained active concealment.")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[BACK_LAYER], "Ordinary disguise left backpack hidden.")
	TEST_ASSERT(length(wearer.overlays_standing[BODY_BEHIND_LAYER]) >= 2, "Ordinary disguise left tail or wings hidden.")
	TEST_ASSERT_EQUAL(change.owner, wearer, "Changing disguise removed the appearance action.")
	TEST_ASSERT(wearer.dropItemToGround(chameleon), "Cannot remove chameleon clothing.")
	TEST_ASSERT(wearer.put_in_hands(chameleon), "Cannot hold chameleon clothing.")
	change.update_look(wearer, cloak_disguise)
	menu = locate() in chameleon.actions
	TEST_ASSERT_NOTNULL(menu, "Cloak disguise in hands did not prepare its menu.")
	TEST_ASSERT_NULL(menu.owner, "Cloak disguise in hands granted its menu.")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(chameleon, slot), "Cannot wear cloak disguise after changing it in hands.")
	TEST_ASSERT_EQUAL(menu.owner, wearer, "Cloak disguise did not grant its menu on equip.")
	change.update_look(wearer, cloak_disguise)
	var/menu_count = 0
	for(var/datum/action/item_action/cloak_concealment/action in chameleon.actions)
		menu_count++
	TEST_ASSERT_EQUAL(menu_count, 1, "Repeated cloak disguise creates duplicate menus.")

	var/datum/action/item_action/cloak_concealment/test_menu/pending_menu = mock_cloak_menu(chameleon)
	pending_menu.Grant(wearer)
	pending_menu.disguise_during_menu = ordinary_disguise
	TEST_ASSERT(!pending_menu.Trigger(), "Pending menu applied a choice after changing to an ordinary disguise.")
	TEST_ASSERT(!chameleon.can_conceal && !chameleon.conceal_tail && !chameleon.conceal_wings, "Stale menu enabled concealment for an ordinary disguise.")
