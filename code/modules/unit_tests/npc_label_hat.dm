// Ищет копию надписи шляпы на заданной плоскости, заглядывая во вложенные оверлеи надетого предмета.
/proc/npc_label_hat_find_copy(list/images, label_state, true_plane)
	for(var/image/appearance as anything in images)
		if(appearance.icon_state == label_state && PLANE_TO_TRUE(appearance.plane) == true_plane)
			return appearance
		if(length(appearance.overlays))
			var/image/found = npc_label_hat_find_copy(appearance.overlays, label_state, true_plane)
			if(found)
				return found
	return null

// Надпись шляпы светится в темноте и рисуется поверх объектов: у неё есть эмиссивная копия
// и копия на надсветовой плоскости выше свечения флоры, обе обновляются при смене цвета.
/datum/unit_test/npc_label_hat_glows_above_objects/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/obj/item/clothing/head/donator/bm/npc_label_hat/hat = allocate(/obj/item/clothing/head/donator/bm/npc_label_hat)
	hat.set_display_color("#FF0000")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(hat, ITEM_SLOT_HEAD, disable_warning = TRUE), "test premise: шляпа должна надеться на голову")
	var/label_state = "[hat.icon_state]-1"

	var/image/above = npc_label_hat_find_copy(wearer.overlays, label_state, ABOVE_LIGHTING_PLANE)
	TEST_ASSERT(above, "надпись надетой шляпы должна лежать на надсветовой плоскости")
	TEST_ASSERT_EQUAL(uppertext(above.color), "#FF0000", "надсветовая копия должна краситься выбранным цветом")
	TEST_ASSERT(above.layer > ABOVE_LIGHTING_LAYER, "надпись должна рисоваться выше свечения объектов на надсветовой плоскости")

	var/image/glow = npc_label_hat_find_copy(wearer.overlays, label_state, EMISSIVE_PLANE)
	TEST_ASSERT(glow, "у надписи надетой шляпы должна быть эмиссивная копия для свечения в темноте")

	hat.set_display_color("#00FF00")
	above = npc_label_hat_find_copy(wearer.overlays, label_state, ABOVE_LIGHTING_PLANE)
	TEST_ASSERT(above, "надпись должна остаться на надсветовой плоскости после смены цвета")
	TEST_ASSERT_EQUAL(uppertext(above.color), "#00FF00", "надсветовая копия должна перекраситься вместе с надписью")

	TEST_ASSERT(wearer.dropItemToGround(hat), "test premise: шляпа должна сняться с головы")
	above = npc_label_hat_find_copy(hat.overlays, label_state, ABOVE_LIGHTING_PLANE)
	TEST_ASSERT(above, "надпись снятой шляпы должна лежать на надсветовой плоскости")
	TEST_ASSERT_EQUAL(uppertext(above.color), "#00FF00", "снятая шляпа должна сохранять выбранный цвет надписи")
