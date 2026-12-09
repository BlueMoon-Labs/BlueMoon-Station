/datum/unit_test/arcade_snake/Run()
	var/obj/machinery/computer/arcade/snake/cabinet = allocate(/obj/machinery/computer/arcade/snake)
	var/datum/computer_file/program/snake/arcade/game = cabinet.game
	TEST_ASSERT_NOTNULL(game, "The cabinet must create a game")
	TEST_ASSERT_EQUAL(game.ui_host(), cabinet, "The game must use the cabinet for interaction range and sound")
	TEST_ASSERT(!game.available_on_ntnet, "The cabinet adapter must not duplicate the app in NT Software Hub")
	TEST_ASSERT_EQUAL(game.program_state, PROGRAM_STATE_ACTIVE, "The cabinet game must be available without a modular computer")
	var/list/data = game.ui_data(null)
	TEST_ASSERT(data["arcade"], "The cabinet must select the arcade window")
	TEST_ASSERT(!data["game_active"], "A new cabinet waits for a player")

	game.start_game()
	TEST_ASSERT_NOTNULL(game.step_timer, "Starting the game must schedule movement")
	game.stop_timer()
	var/list/head = game.body[length(game.body)]
	game.food_pos = list("x" = head["x"] + 1, "y" = head["y"])
	game.step_game()
	TEST_ASSERT_EQUAL(game.score, 1, "Eating food must increase the score on the server")
	TEST_ASSERT_EQUAL(length(game.body), 4, "Eating food must grow the snake")
	game.paused = TRUE
	game.step_game()
	TEST_ASSERT_EQUAL(length(game.body), 4, "Pausing must stop movement")
	game.paused = FALSE
	game.schedule_step()
	TEST_ASSERT_NOTNULL(game.step_timer, "Resuming must schedule movement")

	TEST_ASSERT_EQUAL(game.ui_status(null, GLOB.always_state), UI_INTERACTIVE, "A powered cabinet must keep its UI interactive")
	cabinet.set_machine_stat(cabinet.machine_stat | NOPOWER)
	TEST_ASSERT_EQUAL(game.ui_status(null, GLOB.always_state), UI_CLOSE, "A cabinet without power must close its UI")
	qdel(cabinet)
	TEST_ASSERT(QDELETED(game), "Removing the cabinet must delete its game")
	TEST_ASSERT_NULL(game.step_timer, "Deleting a game must cancel its movement timer")

	var/datum/computer_file/program/snake/app = allocate(/datum/computer_file/program/snake)
	app.start_game()
	app.kill_program()
	TEST_ASSERT(!app.game_active, "Closing the NTOS app must still stop its game")
	TEST_ASSERT_NULL(app.step_timer, "Closing the NTOS app must cancel its timer")
