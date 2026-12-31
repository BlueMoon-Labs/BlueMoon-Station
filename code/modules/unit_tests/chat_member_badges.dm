// Значки BYOND-членства для OOC/AOOC лежат в чат-листе в исходном разрешении.
/datum/unit_test/chat_member_badges

/datum/unit_test/chat_member_badges/Run()
	var/datum/asset/spritesheet_batched/chat/sheet = get_asset_datum(/datum/asset/spritesheet_batched/chat)
	TEST_ASSERT(sheet.fully_generated, "чат-лист не собран")
	var/list/badge_sizes = list("member-ooc" = "32x32", "member-aooc" = "28x28")
	for(var/sprite_name in badge_sizes)
		var/size_id = badge_sizes[sprite_name]
		TEST_ASSERT_EQUAL(sheet.icon_tag(sprite_name), "<span class=\"chat[size_id] [sprite_name]\"></span>", "значок [sprite_name] не в листе или не [size_id]")
	for(var/icon_id in GLOB.ooc_profile_icons)
		var/sprite_name = "ooc-profile-[icon_id]"
		TEST_ASSERT_EQUAL(sheet.icon_tag(sprite_name), "<span class=\"chat32x32 [sprite_name]\"></span>", "донатерский значок [icon_id] не в листе или не 32x32")
