/// Keep return destinations inside the test arena while exercising real rooms and cleanup.
/datum/voidwalker_abduction/unit_test
	var/turf/test_return_turf

/datum/voidwalker_abduction/unit_test/choose_return_turf()
	return test_return_turf

/datum/unit_test/voidwalker_abduction_cleanup/Run()
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	var/datum/voidwalker_abduction/unit_test/abduction = allocate(/datum/voidwalker_abduction/unit_test)
	abduction.test_return_turf = run_loc_floor_bottom_left
	TEST_ASSERT(abduction.prepare(), "A void room can be reserved.")
	var/datum/turf_reservation/room = abduction.reservation
	TEST_ASSERT(abduction.take(victim), "A living victim can enter the wisp.")
	TEST_ASSERT_EQUAL(victim.loc, abduction.wisp, "The victim is inside the wisp.")
	TEST_ASSERT(HAS_TRAIT(victim, TRAIT_NODEATH), "The victim is protected during the trip.")
	TEST_ASSERT_EQUAL(victim.remote_control, abduction.wisp, "The injured victim can drive the wisp.")
	qdel(abduction.wisp)
	TEST_ASSERT(QDELETED(abduction), "Deleting the wisp ends the abduction.")
	TEST_ASSERT(QDELETED(room), "The room is released.")
	TEST_ASSERT_EQUAL(get_turf(victim), run_loc_floor_bottom_left, "The victim returns before room cleanup.")
	TEST_ASSERT(!HAS_TRAIT(victim, TRAIT_NODEATH), "The abduction's death protection is removed.")
	TEST_ASSERT(!HAS_TRAIT(victim, TRAIT_STASIS), "The victim is no longer in stasis.")
	TEST_ASSERT_NULL(victim.remote_control, "Remote control does not retain a deleted wisp.")
	TEST_ASSERT(victim.has_trauma_type(/datum/brain_trauma/voided), "The curse remains after the trip.")

/datum/unit_test/voidwalker_reservation_cleanup/Run()
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	ADD_TRAIT(victim, TRAIT_NODEATH, TRAIT_SOURCE_UNIT_TESTS)
	var/datum/voidwalker_abduction/unit_test/abduction = allocate(/datum/voidwalker_abduction/unit_test)
	abduction.test_return_turf = run_loc_floor_bottom_left
	TEST_ASSERT(abduction.prepare(), "A void room can be reserved.")
	TEST_ASSERT(abduction.take(victim), "The victim enters the void.")
	qdel(abduction.reservation)
	TEST_ASSERT(!QDELETED(victim), "Reservation cleanup cannot delete its living occupant.")
	TEST_ASSERT_EQUAL(get_turf(victim), run_loc_floor_bottom_left, "Deleting the reservation returns its occupant.")
	TEST_ASSERT(HAS_TRAIT_FROM(victim, TRAIT_NODEATH, TRAIT_SOURCE_UNIT_TESTS), "Unrelated death protection survives cleanup.")
	TEST_ASSERT(!HAS_TRAIT(victim, TRAIT_HANDS_BLOCKED), "The victim can use their hands again.")

/datum/unit_test/voidwalker_stare_interrupt/Run()
	var/mob/living/simple_animal/voidwalker/walker = allocate(/mob/living/simple_animal/voidwalker)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(walker, NORTH))
	var/datum/action/cooldown/voidwalker/unsettle/stare = locate() in walker.actions
	TEST_ASSERT_NOTNULL(stare, "The walker has Unsettle.")
	var/serial = walker.combat_serial
	TEST_ASSERT(stare.check_stare(victim, serial), "A visible living target is valid before combat.")
	walker.adjustBruteLoss(1)
	TEST_ASSERT(!stare.check_stare(victim, serial), "Taking damage interrupts an ongoing stare.")
	TEST_ASSERT(stare.check_stare(victim, walker.combat_serial), "A fresh stare can be started after interruption.")

/datum/unit_test/voidwalker_curse_cleanup/Run()
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	var/original_brute_mod = victim.physiology.brute_mod
	ADD_TRAIT(victim, TRAIT_MUTE, TRAIT_SOURCE_UNIT_TESTS)
	victim.gain_trauma(/datum/brain_trauma/voided)
	TEST_ASSERT(HAS_TRAIT(victim, TRAIT_PACIFISM), "The curse grants pacifism.")
	victim.cure_trauma_type(/datum/brain_trauma/voided, TRAUMA_RESILIENCE_ABSOLUTE)
	TEST_ASSERT(!HAS_TRAIT(victim, TRAIT_PACIFISM), "Curing the trauma removes pacifism.")
	TEST_ASSERT(HAS_TRAIT_FROM(victim, TRAIT_MUTE, TRAIT_SOURCE_UNIT_TESTS), "Curing preserves unrelated muteness.")
	TEST_ASSERT_EQUAL(victim.physiology.brute_mod, original_brute_mod, "Curing restores damage resistance.")
	victim.gain_trauma(/datum/brain_trauma/voided/stable)
	TEST_ASSERT(!HAS_TRAIT(victim, TRAIT_PACIFISM), "The stable curse does not grant pacifism.")
	TEST_ASSERT(HAS_TRAIT(victim, TRAIT_RESISTLOWPRESSURE), "The stable curse protects from vacuum.")
	victim.cure_trauma_type(/datum/brain_trauma/voided, TRAUMA_RESILIENCE_ABSOLUTE)
	TEST_ASSERT(!HAS_TRAIT(victim, TRAIT_RESISTLOWPRESSURE), "Curing removes the stable curse's pressure resistance.")
	var/datum/action/cooldown/voided_glass/phase = locate() in victim.actions
	TEST_ASSERT_NULL(phase, "Curing removes the glass ability.")
