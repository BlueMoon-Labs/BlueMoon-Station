/datum/unit_test/hydroponics_cross_pollination/Run()
	var/turf/donor_turf = run_loc_floor_bottom_left
	var/turf/recipient_turf = get_step(donor_turf, EAST)
	var/obj/machinery/hydroponics/donor = allocate(/obj/machinery/hydroponics, donor_turf)
	var/obj/machinery/hydroponics/recipient = allocate(/obj/machinery/hydroponics, recipient_turf)
	donor.myseed = allocate(/obj/item/seeds/plum/plumb, donor)
	recipient.myseed = allocate(/obj/item/seeds/plum, recipient)
	donor.plant_health = donor.myseed.endurance
	recipient.plant_health = recipient.myseed.endurance
	donor.myseed.set_potency(80)
	recipient.myseed.set_potency(20)
	donor.myseed.set_yield(5)
	recipient.myseed.set_yield(3)
	donor.pollinate()
	TEST_ASSERT(donor.being_pollinated, "A live neighboring tray did not participate in pollination")
	TEST_ASSERT_EQUAL(recipient.myseed.potency, 26, "The recipient did not inherit part of the donor's potency")
	TEST_ASSERT_EQUAL(recipient.myseed.yield, 4, "The recipient did not inherit part of the donor's yield")
	TEST_ASSERT(recipient.myseed.accept_pollen(donor.myseed), "The recipient did not inherit a new reagent")
	TEST_ASSERT(recipient.myseed.reagents_add[/datum/reagent/iron] > 0, "The reagent gene was not applied to harvests")
	TEST_ASSERT_NOTEQUAL(recipient.myseed.genes, donor.myseed.genes, "The plants should retain independent gene lists")
	recipient.dead = TRUE
	donor.pollinate()
	TEST_ASSERT(!donor.being_pollinated, "A dead plant participated in pollination")
	TEST_ASSERT_EQUAL(recipient.myseed.potency, 26, "Pollination changed a dead plant's stats")
