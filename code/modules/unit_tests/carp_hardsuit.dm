/// Folding the carp helmet must revoke its effects without destroying its reusable action.
/datum/unit_test/carp_hardsuit_reequip

/datum/unit_test/carp_hardsuit_reequip/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/datum/hud/hud = new(wearer)
	wearer.set_hud_used(hud)
	var/obj/item/clothing/suit/space/hardsuit/carp/rig = allocate(/obj/item/clothing/suit/space/hardsuit/carp)
	var/obj/item/clothing/head/helmet/space/hardsuit/carp/helmet = rig.helmet
	var/datum/action/innate/lesser_carp_rift/teleport = helmet.teleport
	TEST_ASSERT(wearer.equip_to_slot_if_possible(rig, ITEM_SLOT_OCLOTHING), "Carp suit must equip")
	TEST_ASSERT(HAS_TRAIT(wearer, TRAIT_SPACEWALK), "Worn carp suit must grant spacewalking")
	TEST_ASSERT(!(teleport in wearer.actions), "Folded carp helmet must not grant teleportation")
	TEST_ASSERT(!HAS_TRAIT(wearer, TRAIT_HEALS_FROM_CARP_RIFTS), "Folded carp helmet must not grant rift healing")
	COOLDOWN_START(teleport, rift_cooldown, 15 SECONDS)
	var/cooldown_end = teleport.rift_cooldown

	for(var/cycle in 1 to 3)
		rig.ToggleHelmet(FALSE)
		TEST_ASSERT_EQUAL(wearer.head, helmet, "Carp helmet must deploy on cycle [cycle]")
		TEST_ASSERT(teleport in wearer.actions, "Carp teleportation must return on cycle [cycle]")
		TEST_ASSERT_EQUAL(teleport.owner, wearer, "Carp teleportation must belong to the wearer")
		var/atom/movable/screen/movable/action_button/button = teleport.viewers[hud]
		TEST_ASSERT(button && !QDELETED(button), "Carp teleport button must return on cycle [cycle]")
		TEST_ASSERT(button in hud.listed_actions.actions, "Carp teleport button must be in the visible action list on cycle [cycle]")
		TEST_ASSERT(button.screen_loc, "Carp teleport button must have a screen position on cycle [cycle]")
		teleport.UpdateButtons()
		TEST_ASSERT_EQUAL(button.button_icon_state, "rift", "Carp teleport button must display the rift icon on cycle [cycle]")
		TEST_ASSERT(HAS_TRAIT(wearer, TRAIT_HEALS_FROM_CARP_RIFTS), "Deployed carp helmet must grant rift healing")
		TEST_ASSERT("carp" in wearer.faction, "Deployed carp helmet must grant the carp faction")
		TEST_ASSERT_EQUAL(teleport.rift_cooldown, cooldown_end, "Deploying the helmet must preserve the teleport cooldown")

		rig.RemoveHelmet(FALSE)
		TEST_ASSERT_NULL(wearer.head, "Carp helmet must fold")
		TEST_ASSERT(!QDELETED(teleport), "Folding the helmet must preserve its action")
		TEST_ASSERT_NULL(teleport.owner, "Folded helmet action must have no owner")
		TEST_ASSERT(QDELETED(button), "Folding the helmet must delete the old HUD button")
		TEST_ASSERT(!teleport.viewers[hud], "Folding the helmet must clear its HUD button reference")
		TEST_ASSERT(!(teleport in wearer.actions), "Folding the helmet must revoke teleportation")
		TEST_ASSERT(!HAS_TRAIT(wearer, TRAIT_HEALS_FROM_CARP_RIFTS), "Folding the helmet must revoke rift healing")
		TEST_ASSERT(!("carp" in wearer.faction), "Folding the helmet must revoke its carp faction")
		TEST_ASSERT(HAS_TRAIT(wearer, TRAIT_SPACEWALK), "Folding the helmet must preserve the suit's spacewalking")

	rig.ToggleHelmet(FALSE)
	TEST_ASSERT(wearer.dropItemToGround(rig), "Carp suit must be removable with its helmet deployed")
	TEST_ASSERT(!(teleport in wearer.actions), "Removing the suit must revoke teleportation")
	TEST_ASSERT(!HAS_TRAIT(wearer, TRAIT_HEALS_FROM_CARP_RIFTS), "Removing the suit must revoke rift healing")
	TEST_ASSERT(!HAS_TRAIT(wearer, TRAIT_SPACEWALK), "Removing the suit must revoke spacewalking")
	TEST_ASSERT(!("carp" in wearer.faction), "Removing the suit must revoke its carp faction")

	var/mob/living/carbon/human/next_wearer = allocate(/mob/living/carbon/human)
	TEST_ASSERT(next_wearer.equip_to_slot_if_possible(rig, ITEM_SLOT_OCLOTHING), "Another wearer must be able to equip the same suit")
	rig.ToggleHelmet(FALSE)
	TEST_ASSERT(teleport in next_wearer.actions, "Carp teleportation must transfer to the next wearer")
	TEST_ASSERT_EQUAL(teleport.owner, next_wearer, "Carp teleportation must belong to the next wearer")
	TEST_ASSERT("carp" in next_wearer.faction, "The next wearer must gain the carp faction")
	TEST_ASSERT_EQUAL(teleport.rift_cooldown, cooldown_end, "Transferring the suit must preserve the teleport cooldown")

	qdel(rig)
	TEST_ASSERT(QDELETED(teleport), "Deleting the suit must delete its helmet's action")
	TEST_ASSERT(!(teleport in next_wearer.actions), "Deleting the suit must revoke teleportation")
	TEST_ASSERT(!HAS_TRAIT(next_wearer, TRAIT_HEALS_FROM_CARP_RIFTS), "Deleting the suit must revoke rift healing")
	TEST_ASSERT(!("carp" in next_wearer.faction), "Deleting the suit must revoke its carp faction")

/// Helmet removal must leave carp effects from other sources intact.
/datum/unit_test/carp_hardsuit_existing_effects

/datum/unit_test/carp_hardsuit_existing_effects/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	wearer.faction |= "carp"
	ADD_TRAIT(wearer, TRAIT_HEALS_FROM_CARP_RIFTS, INNATE_TRAIT)
	var/obj/item/clothing/suit/space/hardsuit/carp/rig = allocate(/obj/item/clothing/suit/space/hardsuit/carp)
	TEST_ASSERT(wearer.equip_to_slot_if_possible(rig, ITEM_SLOT_OCLOTHING), "Carp suit must equip")
	rig.ToggleHelmet(FALSE)
	rig.RemoveHelmet(FALSE)
	TEST_ASSERT("carp" in wearer.faction, "Folding the helmet must preserve a pre-existing carp faction")
	TEST_ASSERT(HAS_TRAIT_FROM(wearer, TRAIT_HEALS_FROM_CARP_RIFTS, INNATE_TRAIT), "Folding the helmet must preserve innate rift healing")
