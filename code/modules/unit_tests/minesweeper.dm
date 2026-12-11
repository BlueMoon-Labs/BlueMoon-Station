/datum/unit_test/minesweeper_generation/Run()
	var/list/presets = list("easy" = list(9, 9, 10), "medium" = list(16, 16, 40), "hard" = list(20, 14, 60))
	var/datum/minesweeper/game = allocate(/datum/minesweeper)
	for(var/difficulty in presets)
		var/list/preset = presets[difficulty]
		for(var/at_corner in list(FALSE, TRUE))
			game.start_game(difficulty)
			TEST_ASSERT_EQUAL(game.grid_w, preset[1], "Preset width")
			TEST_ASSERT_EQUAL(game.grid_h, preset[2], "Preset height")
			TEST_ASSERT_EQUAL(game.mine_count, preset[3], "Preset mine count")
			var/safe_x = at_corner ? 1 : 5
			var/safe_y = at_corner ? 1 : 5
			TEST_ASSERT(game.handle_action("reveal", list("x" = "[safe_x]", "y" = "[safe_y]", "game_id" = game.game_id)), "First reveal must succeed")
			TEST_ASSERT(!game.first_click, "First reveal must generate the board")
			TEST_ASSERT_EQUAL(game.grid_data[safe_y][safe_x], 0, "The first click must have no adjacent mines")
			var/mines = 0
			var/list/data = game.get_ui_data()
			var/list/visible_grid = data["grid"]
			for(var/y in 1 to game.grid_h)
				for(var/x in 1 to game.grid_w)
					if(game.grid_data[y][x] == -1)
						mines++
						TEST_ASSERT(abs(x - safe_x) > 1 || abs(y - safe_y) > 1, "The first click's neighborhood must be safe")
						TEST_ASSERT_EQUAL(visible_grid[y][x], "H", "Unrevealed mines must not be sent to the client")
						continue
					var/adjacent = 0
					for(var/ny in max(1, y - 1) to min(game.grid_h, y + 1))
						for(var/nx in max(1, x - 1) to min(game.grid_w, x + 1))
							if(game.grid_data[ny][nx] == -1)
								adjacent++
					TEST_ASSERT_EQUAL(game.grid_data[y][x], adjacent, "Each number must count neighboring mines")
			TEST_ASSERT_EQUAL(mines, preset[3], "All mines must be placed exactly once")

/datum/unit_test/minesweeper_actions/Run()
	var/datum/minesweeper/game = allocate(/datum/minesweeper)
	game.start_game("easy")
	TEST_ASSERT(game.handle_action("flag", list("x" = "1", "y" = "1", "game_id" = game.game_id)), "Flags may be placed before the first reveal")
	TEST_ASSERT_EQUAL(game.flags_placed, 1, "Placing a flag increments the counter")
	TEST_ASSERT(!game.handle_action("reveal", list("x" = "1", "y" = "1", "game_id" = game.game_id)), "Flagged cells cannot be revealed")
	TEST_ASSERT(game.first_click, "Clicking a flag must not generate mines or start the timer")
	var/list/data = game.get_ui_data()
	TEST_ASSERT_EQUAL(data["elapsed"], 0, "The timer waits for a valid reveal")
	for(var/invalid_x in list("0", "-1", "10", "1.5", "invalid", ""))
		TEST_ASSERT(!game.handle_action("reveal", list("x" = invalid_x, "y" = "1", "game_id" = game.game_id)), "Invalid coordinates must be rejected")
	TEST_ASSERT(game.handle_action("flag", list("x" = "1", "y" = "1", "game_id" = game.game_id)), "Flags can be removed")
	TEST_ASSERT_EQUAL(game.flags_placed, 0, "Removing a flag decrements the counter")
	game.handle_action("reveal", list("x" = "1", "y" = "1", "game_id" = game.game_id))
	var/previous_game_id = game.game_id
	game.handle_action("start", list("difficulty" = "medium"))
	TEST_ASSERT_EQUAL(game.grid_w, 16, "Changing difficulty replaces the board")
	TEST_ASSERT_EQUAL(game.revealed_count, 0, "Restart clears revealed cells")
	TEST_ASSERT(game.first_click && game.game_active && !game.game_won, "Restart resets game state")
	for(var/action in list("reveal", "flag", "chord"))
		TEST_ASSERT(!game.handle_action(action, list("x" = "1", "y" = "1", "game_id" = previous_game_id)), "Queued actions from an old game must be rejected")
		TEST_ASSERT(!game.handle_action(action, list("x" = "1", "y" = "1")), "Moves without a game ID must be rejected")
	TEST_ASSERT(game.first_click && game.flags_placed == 0 && game.revealed_count == 0, "Rejected moves must leave the replacement board untouched")
	data = game.get_ui_data()
	TEST_ASSERT_EQUAL(data["game_id"], game.game_id, "The UI must receive the replacement game's ID")
	TEST_ASSERT(game.handle_action("flag", list("x" = "1", "y" = "1", "game_id" = data["game_id"])), "Current-game moves must still succeed")
	game.start_game("invalid")
	TEST_ASSERT_EQUAL(game.difficulty, "easy", "Unknown difficulties fall back to a bounded preset")

/datum/unit_test/minesweeper_endings/Run()
	var/datum/minesweeper/game = allocate(/datum/minesweeper)
	game.start_game("easy")
	game.grid_w = 3
	game.grid_h = 2
	game.mine_count = 1
	game.first_click = FALSE
	game.grid_data = list(list(0, 1, -1), list(0, 1, 1))
	game.cell_state = list(list(0, 0, 0), list(0, 0, 0))
	game.handle_action("reveal", list("x" = "1", "y" = "1", "game_id" = game.game_id))
	TEST_ASSERT_EQUAL(game.revealed_count, 4, "Flood fill opens connected empty cells and their numbered boundary once")
	TEST_ASSERT(game.game_active, "The last safe cell is still hidden")
	game.handle_action("reveal", list("x" = "3", "y" = "2", "game_id" = game.game_id))
	TEST_ASSERT(game.game_won && !game.game_active, "Opening all safe cells wins the game")
	TEST_ASSERT(!game.handle_action("reveal", list("x" = "3", "y" = "1", "game_id" = game.game_id)), "An ended game cannot be lost or rewarded again")
	TEST_ASSERT(game.game_won, "Clicks after victory cannot change the result")

	// A wrong flag next to a number must lose immediately and stop the chord.
	game.game_active = TRUE
	game.game_won = FALSE
	game.revealed_count = 1
	game.cell_state = list(list(0, 0, 0), list(2, 1, 0))
	game.flags_placed = 1
	game.handle_action("chord", list("x" = "2", "y" = "2", "game_id" = game.game_id))
	TEST_ASSERT(!game.game_active && !game.game_won, "Chording with an incorrect flag loses")
	var/list/data = game.get_ui_data()
	var/list/grid = data["grid"]
	TEST_ASSERT_EQUAL(grid[1][3], -1, "Defeat reveals mines")
	TEST_ASSERT_EQUAL(grid[2][3], "H", "The chord must stop opening safe cells after defeat")
	game.check_win()
	TEST_ASSERT(!game.game_won, "A completed loss must not turn into victory")
