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

/datum/unit_test/hydroponics_early_mutation/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/machinery/hydroponics/tray = allocate(/obj/machinery/hydroponics)
	tray.yieldmod = 1
	for(var/seed_type in list(/obj/item/seeds/tower, /obj/item/seeds/tomato))
		var/obj/item/seeds/plant = allocate(seed_type, tray)
		tray.myseed = plant
		plant.set_yield(1)
		plant.instability = 300 // Guarantee the early mutation roll without relying on randomness.
		plant.locked_mutation = plant.mutatelist[1]
		var/obj/item/seeds/mutant_type = plant.locked_mutation
		var/list/harvest = plant.harvest(user)
		TEST_ASSERT_EQUAL(length(harvest), 1, "Early mutation must preserve the harvest count")
		var/obj/item/product = harvest[1]
		allocated += product
		TEST_ASSERT(istype(product, initial(mutant_type.product)), "Early mutation produced [product.type] instead of [initial(mutant_type.product)]")
