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
	var/datum/action/cooldown/voided_glass/phase = locate() in victim.actions
	TEST_ASSERT_NOTNULL(phase, "The stable curse grants the glass ability.")
	victim.cure_trauma_type(/datum/brain_trauma/voided, TRAUMA_RESILIENCE_ABSOLUTE)
	TEST_ASSERT(!HAS_TRAIT(victim, TRAIT_RESISTLOWPRESSURE), "Curing removes the stable curse's pressure resistance.")
	phase = locate(/datum/action/cooldown/voided_glass) in victim.actions
	TEST_ASSERT_NULL(phase, "Curing removes the glass ability.")

/// Exercise rejected movement without depending on a whole training arena.
/mob/living/carbon/human/voidwalker_move_denied/forceMove(atom/destination)
	if(istype(destination, /obj/effect/wisp_mobile))
		return FALSE
	return ..()

/datum/unit_test/voidwalker_abduction_move_denied/Run()
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human/voidwalker_move_denied)
	victim.adjustBruteLoss(10)
	var/original_damage = victim.getBruteLoss()
	var/atom/original_location = victim.loc
	var/datum/voidwalker_abduction/unit_test/abduction = allocate(/datum/voidwalker_abduction/unit_test)
	abduction.test_return_turf = run_loc_floor_bottom_left
	TEST_ASSERT(abduction.prepare(), "A void room can be reserved.")
	TEST_ASSERT(!abduction.take(victim), "A refused move cannot count as an abduction.")
	TEST_ASSERT_EQUAL(victim.loc, original_location, "A rejected victim stays in place.")
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), original_damage, "A rejected victim is not healed.")
	TEST_ASSERT(!victim.has_trauma_type(/datum/brain_trauma/voided), "A rejected victim is not cursed.")
	TEST_ASSERT(!HAS_TRAIT(victim, TRAIT_STASIS) && !HAS_TRAIT(victim, TRAIT_NODEATH), "A rejected victim has no abduction traits.")
	TEST_ASSERT_NULL(victim.remote_control, "A rejected victim does not control a wisp.")
	TEST_ASSERT_NULL(abduction.return_timer, "A rejected abduction has no return timer.")
	TEST_ASSERT_NULL(abduction.wisp, "The unused wisp is cleaned up.")

/datum/unit_test/voidwalker_glass_deformation/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/turf/destination = get_step(origin, EAST)
	var/obj/structure/window/window = allocate(/obj/structure/window, origin)
	window.setDir(EAST)
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human, origin)
	TEST_ASSERT(!origin.Exit(human, destination), "The side window initially blocks exit.")
	var/datum/component/voidwalker_glass/deformation = window.AddComponent(/datum/component/voidwalker_glass, 5 SECONDS)
	TEST_ASSERT(origin.Exit(human, destination), "A deformed side window allows exit without PASSGLASS.")
	TEST_ASSERT(human.Move(destination), "A human can walk out through a deformed side window.")
	TEST_ASSERT(human.Move(origin), "A human can also walk back through the deformed window.")
	var/original_expiry = deformation.restore_at
	window.AddComponent(/datum/component/voidwalker_glass, 2 SECONDS)
	TEST_ASSERT_EQUAL(deformation.restore_at, original_expiry, "A shorter reapplication cannot shorten deformation.")
	window.AddComponent(/datum/component/voidwalker_glass, 10 SECONDS)
	TEST_ASSERT(deformation.restore_at > original_expiry, "A longer reapplication extends deformation.")
	qdel(deformation)
	TEST_ASSERT(window.density, "Removing deformation restores window density.")
	TEST_ASSERT(!origin.Exit(human, destination), "Removing deformation restores side-window exit blocking.")

/datum/unit_test/voidwalker_pull_through_window_shutter/Run()
	var/turf/start = get_step(run_loc_floor_bottom_left, EAST)
	var/turf/window_tile = get_step(start, EAST)
	var/turf/beyond = get_step(window_tile, EAST)
	var/obj/machinery/door/firedoor/window/shutter = allocate(/obj/machinery/door/firedoor/window, window_tile)
	shutter.close(manual = TRUE)
	TEST_ASSERT(shutter.density, "Оконная заслонка должна быть закрыта перед проверкой.")
	allocate(/obj/structure/window/fulltile, window_tile)
	allocate(/obj/structure/grille, window_tile)
	var/mob/living/simple_animal/voidwalker/walker = allocate(/mob/living/simple_animal/voidwalker, start)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	walker.start_pulling(victim, supress_message = TRUE)
	TEST_ASSERT(walker.Move(window_tile, EAST), "Войд не смог войти в окно с закрытой заслонкой.")
	TEST_ASSERT_EQUAL(victim.loc, start, "Тело не последовало за Войдом к окну.")
	TEST_ASSERT(!shutter.CanPass(victim, start), "Захват позволил жертве самостоятельно пройти через заслонку.")
	TEST_ASSERT(walker.Move(beyond, EAST), "Войд не смог выйти из окна.")
	TEST_ASSERT_EQUAL(victim.loc, window_tile, "Закрытая заслонка задержала тело, которое тащит Войд.")
	TEST_ASSERT(walker.Move(get_step(beyond, EAST), EAST), "Войд не смог отойти от окна.")
	TEST_ASSERT_EQUAL(victim.loc, beyond, "Тело осталось в окне.")
	TEST_ASSERT_EQUAL(walker.pulling, victim, "При проходе через окно сорвался захват.")
	TEST_ASSERT(shutter.density && !shutter.CanPass(victim, beyond), "После прохода заслонка должна по-прежнему преграждать путь.")

/datum/unit_test/voidwalker_skull_hands/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	human.gain_trauma(/datum/brain_trauma/voided/stable)
	var/obj/item/clothing/head/helmet/skull/cosmic/skull = allocate(/obj/item/clothing/head/helmet/skull/cosmic)
	var/obj/item/tool = allocate(/obj/item)
	TEST_ASSERT(human.put_in_active_hand(skull), "The human holds the skull.")
	TEST_ASSERT(human.put_in_inactive_hand(tool), "The other hand is occupied.")
	skull.attack_self(human)
	TEST_ASSERT_EQUAL(skull.uses, 1, "Full hands do not consume the skull's charge.")
	TEST_ASSERT_EQUAL(skull.icon_state, "cosmic_skull_charged", "A rejected use leaves the skull charged.")
	TEST_ASSERT(!human.is_holding_item_of_type(/obj/item/void_eater), "A rejected use does not issue a weapon.")
	human.dropItemToGround(tool)
	skull.attack_self(human)
	TEST_ASSERT_EQUAL(skull.uses, 0, "Successful weapon delivery consumes the charge.")
	TEST_ASSERT(human.is_holding_item_of_type(/obj/item/void_eater), "A free hand receives the weapon.")

/datum/unit_test/voidwalker_dive_entry_removed/Run()
	var/mob/living/simple_animal/voidwalker/walker = allocate(/mob/living/simple_animal/voidwalker)
	var/turf/origin = get_turf(walker)
	var/obj/effect/decal/cleanable/vomit/nebula/decal = allocate(/obj/effect/decal/cleanable/vomit/nebula, origin)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(qdel), decal), 0.5 SECONDS)
	var/datum/action/cooldown/voidwalker/dive/dive = locate() in walker.actions
	TEST_ASSERT(!dive.Activate(origin), "Removing the entry decal interrupts a dive through the turf.")
	TEST_ASSERT_EQUAL(walker.loc, origin, "A cancelled dive leaves the walker on the floor.")
	TEST_ASSERT_EQUAL(dive.next_use_time, 0, "A cancelled dive does not start its cooldown.")

/datum/unit_test/voidwalker_surface_blocked/Run()
	var/mob/living/simple_animal/voidwalker/walker = allocate(/mob/living/simple_animal/voidwalker)
	var/turf/origin = get_turf(walker)
	var/turf/destination = get_step(origin, EAST)
	allocate(/obj/effect/decal/cleanable/vomit/nebula, destination)
	var/obj/effect/dummy/phased_mob/spell_jaunt/voidwalker/holder = allocate(/obj/effect/dummy/phased_mob/spell_jaunt/voidwalker, origin)
	walker.forceMove(holder)
	var/datum/action/cooldown/voidwalker/vomit_jump/jump = locate() in walker.actions
	TEST_ASSERT(jump.IsAvailable(), "A submerged walker can choose a trail.")
	addtimer(CALLBACK(src, PROC_REF(block_exit), holder, jump, destination), 0.5 SECONDS)
	holder.surface(walker, destination)
	TEST_ASSERT_EQUAL(walker.loc, holder, "A blocked exit cannot release the walker.")
	TEST_ASSERT(!holder.surfacing, "A failed surface permits another attempt.")
	destination.flags_1 &= ~NOJAUNT_1
	TEST_ASSERT(jump.IsAvailable(), "A failed surface does not disable trail selection.")

/datum/unit_test/voidwalker_surface_blocked/proc/block_exit(obj/effect/dummy/phased_mob/spell_jaunt/voidwalker/holder, datum/action/cooldown/voidwalker/vomit_jump/jump, turf/destination)
	TEST_ASSERT(holder.surfacing, "The walker is still surfacing during the delay.")
	TEST_ASSERT(!jump.IsAvailable(), "Trail jumps are unavailable during surfacing.")
	destination.flags_1 |= NOJAUNT_1

/datum/unit_test/voidwalker_glass_action_cured/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/atom/origin = human.loc
	var/obj/structure/window/window = allocate(/obj/structure/window, get_step(human, EAST))
	human.gain_trauma(/datum/brain_trauma/voided/stable)
	var/datum/action/cooldown/voided_glass/phase = locate() in human.actions
	TEST_ASSERT_NOTNULL(phase, "The stable curse grants the glass action.")
	addtimer(CALLBACK(human, TYPE_PROC_REF(/mob/living/carbon, cure_trauma_type), /datum/brain_trauma/voided, TRAUMA_RESILIENCE_ABSOLUTE), 0.5 SECONDS)
	TEST_ASSERT(!phase.Activate(window), "Curing the curse during the delay cancels phasing.")
	TEST_ASSERT_EQUAL(human.loc, origin, "A cured human does not move through the window.")

/datum/unit_test/voidwalker_dash_blocked_exit/Run()
	var/mob/living/simple_animal/voidwalker/walker = allocate(/mob/living/simple_animal/voidwalker)
	var/turf/origin = get_turf(walker)
	var/turf/next = get_step(origin, EAST)
	var/turf/destination = get_step(next, EAST)
	destination = destination.ChangeTurf(/turf/open/space)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, next)
	var/obj/structure/exit_blocker_probe/blocker = allocate(/obj/structure/exit_blocker_probe, origin)
	blocker.deny = TRUE
	var/datum/action/cooldown/voidwalker/dash/dash = locate() in walker.actions
	dash.Activate(destination)
	TEST_ASSERT_EQUAL(walker.loc, origin, "A rejected exit keeps the walker on its starting tile.")
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "A dash cannot damage a victim on an unreached tile.")
	TEST_ASSERT(!victim.has_status_effect(/datum/status_effect/void_chomped), "An unreached victim is not marked by the dash.")
