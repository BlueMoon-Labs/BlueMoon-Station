/datum/unit_test/inhand_sprites/Run()
	var/obj/item/toy/plush/teddybear/bear = allocate(/obj/item/toy/plush/teddybear)
	var/obj/item/grown/bananapeel/peel = allocate(/obj/item/grown/bananapeel)
	for(var/side in list("l", "r"))
		var/is_left = side == "l"
		var/peel_file = is_left ? peel.lefthand_file : peel.righthand_file
		var/mutable_appearance/held_peel = peel.build_worn_icon(default_icon_file = peel_file, isinhands = TRUE)
		TEST_ASSERT_EQUAL(held_peel.icon, peel_file, "Готовый рисунок кожуры должен иметь приоритет.")
		var/mutable_appearance/held_bear = bear.build_worn_icon(default_icon_file = is_left ? bear.lefthand_file : bear.righthand_file, isinhands = TRUE)
		TEST_ASSERT(held_bear.icon_state in icon_states(held_bear.icon), "Медведь отсутствует в руке [side].")
		for(var/facing in GLOB.cardinals)
			var/behind = facing == (is_left ? EAST : WEST)
			var/icon/hand = icon('icons/mob/human_parts_greyscale.dmi', "human_[side]_hand[behind ? "_behind" : ""]", facing, 1)
			var/icon/sprite = icon(held_bear.icon, held_bear.icon_state, facing, 1)
			var/touches_hand = FALSE
			for(var/x in 1 to 32)
				for(var/y in 1 to 32)
					if(hand.GetPixel(x, y) && sprite.GetPixel(x, y))
						touches_hand = TRUE
						break
				if(touches_hand)
					break
			TEST_ASSERT(touches_hand, "Медведь не касается кисти [side] при направлении [facing].")
