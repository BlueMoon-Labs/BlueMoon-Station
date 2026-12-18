/// Count dispensing calls without spawning random items or requiring a connected client.
/obj/machinery/computer/arcade/minesweeper/prize_test
	var/prizes_vended = 0

/obj/machinery/computer/arcade/minesweeper/prize_test/prizevend(mob/user, prizes = 1)
	prizes_vended += prizes

/obj/machinery/computer/arcade/snake/prize_test
	var/prizes_vended = 0

/obj/machinery/computer/arcade/snake/prize_test/prizevend(mob/user, prizes = 1)
	prizes_vended += prizes

/obj/machinery/computer/arcade/doom/prize_test
	var/prizes_vended = 0

/obj/machinery/computer/arcade/doom/prize_test/prizevend(mob/user, prizes = 1)
	prizes_vended += prizes

/datum/unit_test/arcade_minesweeper_prizes/Run()
	var/obj/machinery/computer/arcade/minesweeper/prize_test/cabinet = allocate(/obj/machinery/computer/arcade/minesweeper/prize_test)
	cabinet.set_machine_stat(cabinet.machine_stat & ~NOPOWER)
	var/mob/living/carbon/human/player = allocate(/mob/living/carbon/human)
	var/datum/minesweeper/game = cabinet.game
	var/list/rewards = list("easy" = 1, "medium" = 2, "hard" = 3)
	for(var/difficulty in rewards)
		cabinet.play_action("start", list("difficulty" = difficulty), player)
		// A deterministic board with one last safe cell left to reveal.
		game.first_click = FALSE
		game.grid_w = 2
		game.grid_h = 1
		game.mine_count = 1
		game.grid_data = list(list(1, -1))
		game.cell_state = list(list(0, 0))
		var/before = cabinet.prizes_vended
		cabinet.play_action("reveal", list("x" = "1", "y" = "1", "game_id" = game.game_id), player)
		TEST_ASSERT(game.game_won, "The final safe cell must win the game")
		TEST_ASSERT_EQUAL(cabinet.prizes_vended - before, rewards[difficulty], "Victory must reward the selected difficulty")
		cabinet.play_action("reveal", list("x" = "1", "y" = "1", "game_id" = game.game_id), player)
		cabinet.play_action("flag", list("x" = "2", "y" = "1", "game_id" = game.game_id), player)
		TEST_ASSERT_EQUAL(cabinet.prizes_vended - before, rewards[difficulty], "Actions after victory must not dispense again")
		game.game_active = TRUE
		game.game_won = FALSE
		cabinet.play_action("reveal", list("x" = "2", "y" = "1", "game_id" = game.game_id), player)
		TEST_ASSERT_EQUAL(cabinet.prizes_vended - before, rewards[difficulty], "Losing must not dispense prizes")
	cabinet.set_machine_stat(cabinet.machine_stat | NOPOWER)
	TEST_ASSERT(!cabinet.play_action("start", list("difficulty" = "easy"), player), "An unpowered cabinet must reject game actions")

/datum/unit_test/arcade_snake_prizes/Run()
	var/obj/machinery/computer/arcade/snake/prize_test/cabinet = allocate(/obj/machinery/computer/arcade/snake/prize_test)
	cabinet.set_machine_stat(cabinet.machine_stat & ~NOPOWER)
	var/mob/living/carbon/human/player = allocate(/mob/living/carbon/human)
	var/datum/computer_file/program/snake/arcade/game = cabinet.game
	var/list/rewards = list("9" = 0, "10" = 1, "19" = 1, "20" = 2, "30" = 3, "297" = 3)
	for(var/score_text in rewards)
		game.start_game()
		game.stop_timer()
		game.score = text2num(score_text)
		TEST_ASSERT(!game.claim_prize(player), "An active game must not be redeemable")
		game.game_over("Test round ended")
		var/before = cabinet.prizes_vended
		game.claim_prize(player)
		TEST_ASSERT_EQUAL(cabinet.prizes_vended - before, rewards[score_text], "Only complete groups of ten points earn prizes, capped at three")
		game.game_over("Duplicate ending")
		TEST_ASSERT(!game.claim_prize(player), "Repeating an ending must not allow a second claim")
		TEST_ASSERT_EQUAL(cabinet.prizes_vended - before, rewards[score_text], "A round can only dispense once")
	game.start_game()
	game.stop_timer()
	game.score = 10
	game.game_over("No power")
	cabinet.set_machine_stat(cabinet.machine_stat | NOPOWER)
	TEST_ASSERT(!game.claim_prize(player), "An unpowered cabinet must not dispense")
	TEST_ASSERT(!game.prize_claimed, "A rejected claim must preserve the reward")
	cabinet.set_machine_stat(cabinet.machine_stat & ~NOPOWER)
	TEST_ASSERT(game.claim_prize(player), "Restoring power must allow the pending claim")

/datum/unit_test/arcade_doom_prizes/Run()
	var/obj/machinery/computer/arcade/doom/prize_test/cabinet = allocate(/obj/machinery/computer/arcade/doom/prize_test)
	cabinet.set_machine_stat(cabinet.machine_stat & ~NOPOWER)
	var/mob/living/carbon/human/player = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/other_player = allocate(/mob/living/carbon/human)
	cabinet.record_playtime(player)
	var/list/session = cabinet.play_sessions[WEAKREF(player)]
	for(var/i in 1 to 17)
		session["last_ping"] = world.time - 10 SECONDS
		cabinet.record_playtime(player)
	TEST_ASSERT_EQUAL(cabinet.prizes_vended, 0, "Less than three minutes must not earn a prize")
	cabinet.record_playtime(other_player)
	var/list/other_session = cabinet.play_sessions[WEAKREF(other_player)]
	TEST_ASSERT_EQUAL(other_session["playtime"], 0, "Another player must not inherit accumulated playtime")
	TEST_ASSERT_EQUAL(session["playtime"], 170 SECONDS, "Another player's heartbeat must preserve the first player's progress")
	other_session["last_ping"] = world.time - 5 SECONDS
	cabinet.record_playtime(other_player)
	TEST_ASSERT_EQUAL(other_session["playtime"], 5 SECONDS, "A second player must accumulate independent playtime")
	session["last_ping"] = world.time - 10 SECONDS
	cabinet.record_playtime(player)
	TEST_ASSERT_EQUAL(cabinet.prizes_vended, 1, "Three minutes must earn one prize")
	cabinet.record_playtime(player)
	TEST_ASSERT_EQUAL(cabinet.prizes_vended, 1, "Repeated requests cannot accelerate server time")
	session["last_ping"] = world.time - 5 MINUTES
	cabinet.record_playtime(player)
	TEST_ASSERT_EQUAL(session["playtime"], 0, "A stale window must not accumulate time")
	session["playtime"] = 170 SECONDS
	session["last_ping"] = world.time - 9 SECONDS
	cabinet.ui_close(player)
	TEST_ASSERT_EQUAL(session["playtime"], 179 SECONDS, "Closing must settle the final active interval")
	TEST_ASSERT_NULL(session["last_ping"], "Closing must stop the heartbeat")
	cabinet.ui_close(player)
	TEST_ASSERT_EQUAL(session["playtime"], 179 SECONDS, "Repeated closes must not count the interval twice")
	cabinet.record_playtime(player)
	TEST_ASSERT_EQUAL(session["playtime"], 179 SECONDS, "Reopening must not count time spent with the UI closed")
	session["last_ping"] = world.time - 1 SECONDS
	cabinet.stop_playtime(player)
	TEST_ASSERT_EQUAL(cabinet.prizes_vended, 2, "Stopping must award a prize earned during the final interval")
	TEST_ASSERT_NULL(session["last_ping"], "Stopping must clear the heartbeat")
	TEST_ASSERT_EQUAL(other_session["playtime"], 5 SECONDS, "Closing or stopping one player must preserve the other player's progress")
	cabinet.record_playtime(player)
	session["last_ping"] = world.time - 5 MINUTES
	cabinet.stop_playtime(player)
	TEST_ASSERT_EQUAL(session["playtime"], 0, "Stopping a stale session must not count disconnected time")
	cabinet.record_playtime(player)
	session["last_ping"] = world.time - 10 SECONDS
	cabinet.set_machine_stat(cabinet.machine_stat | NOPOWER)
	TEST_ASSERT(!cabinet.record_playtime(player), "An unpowered cabinet must not reward playtime")
	cabinet.stop_playtime(player)
	TEST_ASSERT_EQUAL(cabinet.prizes_vended, 2, "An unpowered cabinet must not dispense")
	cabinet.set_machine_stat(cabinet.machine_stat & ~NOPOWER)
	cabinet.record_playtime(other_player)
	TEST_ASSERT_EQUAL(other_session["playtime"], 5 SECONDS, "Returning to a player must preserve their own progress")
	TEST_ASSERT_EQUAL(cabinet.prizes_vended, 2, "Switching players must not dispense")
