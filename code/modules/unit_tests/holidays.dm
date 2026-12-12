// test Jewish holiday
/datum/unit_test/hanukkah_2123/Run()
	var/datum/holiday/hebrew/hanukkah/hanukkah = new
	TEST_ASSERT(hanukkah.shouldCelebrate(14, DECEMBER, 2123, 2, TUESDAY), "December 14, 2123 was not Hanukkah.")

// test Islamic holiday
/datum/unit_test/ramadan_2165/Run()
	var/datum/holiday/islamic/ramadan/ramadan = new
	TEST_ASSERT(ramadan.shouldCelebrate(6, NOVEMBER, 2165, 1, WEDNESDAY), "November 6, 2165 was not Ramadan.")

// nth day of week
/datum/unit_test/thanksgiving_2020/Run()
	var/datum/holiday/nth_week/thanksgiving/thanksgiving = new
	TEST_ASSERT(thanksgiving.shouldCelebrate(26, NOVEMBER, 2020, 4, THURSDAY), "November 26, 2020 was not Thanksgiving.")

// another nth day of week
/datum/unit_test/indigenous_3683/Run()
	var/datum/holiday/nth_week/indigenous/indigenous = new
	TEST_ASSERT(indigenous.shouldCelebrate(11, OCTOBER, 3683, 2, MONDAY), "October 11, 3683 was not Indigenous Peoples' Day.")

// plain old simple holiday
/datum/unit_test/hello_2020/Run()
	var/datum/holiday/hello/hello = new
	TEST_ASSERT(hello.shouldCelebrate(21, NOVEMBER, 2020, 3, SATURDAY), "November 21, 2020 was not Hello day.")

// holiday which goes across months
/datum/unit_test/new_year_1983/Run()
	var/datum/holiday/new_year/new_year = new
	TEST_ASSERT(new_year.shouldCelebrate(2, JANUARY, 1983, 1, SUNDAY), "January 2, 1983 was not New Year.")

/datum/unit_test/moth_week_2020/Run()
	var/datum/holiday/moth/moth = new
	TEST_ASSERT(moth.shouldCelebrate(19, JULY, 2020, 3, SATURDAY), "July 19, 2020 was not Moth Week.")

/datum/unit_test/maslenitsa_dates/Run()
	var/datum/holiday/maslenitsa/holiday = allocate(/datum/holiday/maslenitsa)
	// Leap year, a week crossing February/March, and the subsystem's two-digit year.
	TEST_ASSERT(!holiday.shouldCelebrate(10, MARCH, 2024), "Maslenitsa began a day early in 2024.")
	TEST_ASSERT(holiday.shouldCelebrate(11, MARCH, 2024), "March 11, 2024 should begin Maslenitsa.")
	TEST_ASSERT(holiday.shouldCelebrate(17, MARCH, 2024), "March 17, 2024 should end Maslenitsa.")
	TEST_ASSERT(!holiday.shouldCelebrate(18, MARCH, 2024), "Maslenitsa lasted a day too long in 2024.")
	TEST_ASSERT(holiday.shouldCelebrate(24, FEBRUARY, 2025), "February 24, 2025 should begin Maslenitsa.")
	TEST_ASSERT(holiday.shouldCelebrate(2, MARCH, 2025), "March 2, 2025 should end Maslenitsa.")
	TEST_ASSERT(!holiday.shouldCelebrate(3, MARCH, 2025), "Maslenitsa lasted a day too long in 2025.")
	TEST_ASSERT(holiday.shouldCelebrate(16, FEBRUARY, 26), "The subsystem's year 26 should resolve to 2026.")
	TEST_ASSERT(holiday.shouldCelebrate(22, FEBRUARY, 26), "February 22, 2026 should end Maslenitsa.")
	TEST_ASSERT(!holiday.shouldCelebrate(23, FEBRUARY, 26), "Maslenitsa lasted a day too long in 2026.")
	holiday.always_celebrate = TRUE
	TEST_ASSERT(holiday.shouldCelebrate(1, JULY, 26), "Forced Maslenitsa should ignore its calendar dates.")

/datum/unit_test/holiday_decoration_selection/Run()
	TEST_ASSERT(!length(get_holiday_decoration_types(null)), "Disabled holidays should not spawn decorations.")
	TEST_ASSERT(!length(get_holiday_decoration_types(list(VALENTINES))), "Unrelated holidays should not spawn seasonal decorations.")
	var/list/winter = get_holiday_decoration_types(list(NEW_YEAR))
	var/list/overlapping_winter = get_holiday_decoration_types(list(NEW_YEAR, CHRISTMAS, FESTIVE_SEASON))
	TEST_ASSERT(length(winter) && length(winter) == length(overlapping_winter), "Overlapping winter holidays should not duplicate decorations.")
	TEST_ASSERT_EQUAL(length(winter), 1, "Winter holidays should use only garlands or only tinsel for the whole round.")
	var/winter_decoration = winter[1]
	TEST_ASSERT(winter_decoration in list(/obj/item/decoration/garland/new_year, /obj/item/decoration/tinsel/new_year), "Winter holidays selected an unrelated decoration.")
	TEST_ASSERT_EQUAL(overlapping_winter[1], winter_decoration, "Repeated calls should preserve the round's decoration choice.")
	var/list/halloween = get_holiday_decoration_types(list(HALLOWEEN))
	TEST_ASSERT_EQUAL(length(halloween), 1, "Halloween should use only one decoration family.")
	var/halloween_decoration = halloween[1]
	TEST_ASSERT_EQUAL(ispath(halloween_decoration, /obj/item/decoration/garland), ispath(winter_decoration, /obj/item/decoration/garland), "All holidays should share the round's garland-or-tinsel choice.")
	TEST_ASSERT(!(/obj/item/decoration/snowflake in halloween), "Halloween should not spawn winter decorations.")
	var/list/maslenitsa = get_holiday_decoration_types(list(MASLENITSA))
	TEST_ASSERT_EQUAL(length(maslenitsa), 1, "Maslenitsa should only spawn its flags.")
	TEST_ASSERT(/obj/item/decoration/tinsel/maslenitsa in maslenitsa, "Maslenitsa should spawn its flags.")
