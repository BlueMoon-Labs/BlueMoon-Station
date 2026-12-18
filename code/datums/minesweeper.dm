/// Shared, server-authoritative Minesweeper game for NTOS and arcade machines.

// Состояния клетки
#define MINE_HIDDEN   0  // Скрытая
#define MINE_REVEALED 1  // Открытая
#define MINE_FLAGGED  2  // Флажок

/datum/minesweeper
	/// Ширина поля
	var/grid_w = 9
	/// Высота поля
	var/grid_h = 9
	/// Кол-во мин
	var/mine_count = 10
	/// Название сложности
	var/difficulty = "easy"

	/// Сетка мин: grid_data[y][x] = число мин вокруг, -1 = мина
	var/list/grid_data = list()
	/// Состояние клеток: cell_state[y][x] = MINE_HIDDEN / MINE_REVEALED / MINE_FLAGGED
	var/list/cell_state = list()

	/// Игра идёт?
	var/game_active = FALSE
	/// Первый ход? (мины генерируются после первого клика)
	var/first_click = TRUE
	/// Победа?
	var/game_won = FALSE
	/// Время старта
	var/start_time = 0
	/// Время окончания
	var/end_time = 0
	/// Поставлено флагов
	var/flags_placed = 0
	/// Number of safe cells revealed; avoids scanning the board for every cell.
	var/revealed_count = 0
	/// Changes on every restart so queued moves cannot affect a replacement board.
	var/game_id = 0

/datum/minesweeper/proc/start_game(diff)
	game_id++
	switch(diff)
		if("easy")
			grid_w = 9
			grid_h = 9
			mine_count = 10
			difficulty = "easy"
		if("medium")
			grid_w = 16
			grid_h = 16
			mine_count = 40
			difficulty = "medium"
		if("hard")
			grid_w = 20
			grid_h = 14
			mine_count = 60
			difficulty = "hard"
		else
			grid_w = 9
			grid_h = 9
			mine_count = 10
			difficulty = "easy"

	// Инициализация пустого поля
	grid_data = list()
	cell_state = list()
	for(var/y in 1 to grid_h)
		var/list/row_data = list()
		var/list/row_state = list()
		for(var/x in 1 to grid_w)
			row_data += 0
			row_state += MINE_HIDDEN
		grid_data += list(row_data)
		cell_state += list(row_state)

	game_active = TRUE
	first_click = TRUE
	game_won = FALSE
	flags_placed = 0
	revealed_count = 0
	start_time = 0
	end_time = 0

/datum/minesweeper/proc/place_mines(safe_x, safe_y)
	// Расставляем мины, оставляя зону 3x3 вокруг первого клика безопасной
	var/list/candidates = list()
	for(var/y in 1 to grid_h)
		for(var/x in 1 to grid_w)
			if(abs(x - safe_x) <= 1 && abs(y - safe_y) <= 1)
				continue
			candidates += (y - 1) * grid_w + x
	for(var/i in 1 to mine_count)
		var/index = pick_n_take(candidates)
		var/mx = (index - 1) % grid_w + 1
		var/my = FLOOR((index - 1) / grid_w, 1) + 1
		grid_data[my][mx] = -1

	// Вычисляем числа
	for(var/y in 1 to grid_h)
		for(var/x in 1 to grid_w)
			if(grid_data[y][x] == -1)
				continue
			var/count = 0
			for(var/dy in -1 to 1)
				for(var/dx in -1 to 1)
					if(dx == 0 && dy == 0)
						continue
					var/nx = x + dx
					var/ny = y + dy
					if(nx >= 1 && nx <= grid_w && ny >= 1 && ny <= grid_h)
						if(grid_data[ny][nx] == -1)
							count++
			grid_data[y][x] = count

/datum/minesweeper/proc/reveal_cell(x, y)
	if(!game_active || x < 1 || x > grid_w || y < 1 || y > grid_h)
		return
	if(cell_state[y][x] != MINE_HIDDEN)
		return

	cell_state[y][x] = MINE_REVEALED

	// Если мина — проигрыш
	if(grid_data[y][x] == -1)
		game_over_lose()
		return

	revealed_count++
	// Iterative flood fill: each cell is queued once, with no recursive calls.
	var/list/pending = list((y - 1) * grid_w + x)
	var/next = 1
	while(next <= length(pending))
		var/index = pending[next++]
		var/cx = (index - 1) % grid_w + 1
		var/cy = FLOOR((index - 1) / grid_w, 1) + 1
		if(grid_data[cy][cx] != 0)
			continue
		for(var/ny in max(1, cy - 1) to min(grid_h, cy + 1))
			for(var/nx in max(1, cx - 1) to min(grid_w, cx + 1))
				if(cell_state[ny][nx] != MINE_HIDDEN)
					continue
				cell_state[ny][nx] = MINE_REVEALED
				revealed_count++
				pending += (ny - 1) * grid_w + nx

	// Проверяем победу
	check_win()

/datum/minesweeper/proc/chord_reveal(x, y)
	if(cell_state[y][x] != MINE_REVEALED)
		return
	var/value = grid_data[y][x]
	if(value <= 0)
		return

	var/flag_count = 0
	for(var/dy in -1 to 1)
		for(var/dx in -1 to 1)
			if(dx == 0 && dy == 0)
				continue
			var/nx = x + dx
			var/ny = y + dy
			if(nx >= 1 && nx <= grid_w && ny >= 1 && ny <= grid_h)
				if(cell_state[ny][nx] == MINE_FLAGGED)
					flag_count++

	if(flag_count == value)
		for(var/dy in -1 to 1)
			for(var/dx in -1 to 1)
				if(dx == 0 && dy == 0)
					continue
				var/nx = x + dx
				var/ny = y + dy
				if(nx >= 1 && nx <= grid_w && ny >= 1 && ny <= grid_h)
					if(cell_state[ny][nx] == MINE_HIDDEN)
						reveal_cell(nx, ny)
						if(!game_active)
							return

/datum/minesweeper/proc/check_win()
	if(!game_active || revealed_count != grid_w * grid_h - mine_count)
		return
	game_won = TRUE
	game_active = FALSE
	end_time = world.time

/datum/minesweeper/proc/game_over_lose()
	game_active = FALSE
	game_won = FALSE
	end_time = world.time
	// Показываем все мины и снимаем с них флажки, синхронизируя счётчик
	for(var/y in 1 to grid_h)
		for(var/x in 1 to grid_w)
			if(grid_data[y][x] == -1)
				if(cell_state[y][x] == MINE_FLAGGED)
					flags_placed--
				cell_state[y][x] = MINE_REVEALED

/datum/minesweeper/proc/get_ui_data()
	var/list/data = list()
	data["game_active"] = game_active
	data["game_id"] = game_id
	data["game_won"] = game_won
	data["first_click"] = first_click
	data["grid_w"] = grid_w
	data["grid_h"] = grid_h
	data["mine_count"] = mine_count
	data["flags_placed"] = flags_placed
	data["difficulty"] = difficulty

	// Время
	if(first_click)
		data["elapsed"] = 0
	else if(game_active)
		data["elapsed"] = round((world.time - start_time) / 10)
	else if(end_time > 0)
		data["elapsed"] = round((end_time - start_time) / 10)
	else
		data["elapsed"] = 0

	// Сериализуем поле — отправляем только видимое
	if(!length(cell_state))
		data["grid"] = list()
		return data
	var/list/rows = list()
	for(var/y in 1 to grid_h)
		var/list/row = list()
		for(var/x in 1 to grid_w)
			var/st = cell_state[y][x]
			if(st == MINE_REVEALED)
				row += grid_data[y][x]
			else if(st == MINE_FLAGGED)
				row += "F"
			else
				row += "H" // Hidden
		rows += list(row)
	data["grid"] = rows
	return data

/datum/minesweeper/proc/handle_action(action, list/params)
	if(action == "start")
		start_game(params["difficulty"])
		return TRUE
	if(!(action in list("reveal", "flag", "chord")))
		return FALSE
	if(params["game_id"] != game_id)
		return FALSE
	var/cx = text2num(params["x"])
	var/cy = text2num(params["y"])
	if(isnull(cx) || isnull(cy) || cx != round(cx) || cy != round(cy))
		return FALSE
	if(cx < 1 || cx > grid_w || cy < 1 || cy > grid_h)
		return FALSE
	if(!game_active)
		return FALSE
	switch(action)
		if("reveal")
			if(cell_state[cy][cx] != MINE_HIDDEN)
				return FALSE
			if(first_click)
				place_mines(cx, cy)
				first_click = FALSE
				start_time = world.time
			reveal_cell(cx, cy)
		if("flag")
			var/st = cell_state[cy][cx]
			if(st == MINE_HIDDEN)
				cell_state[cy][cx] = MINE_FLAGGED
				flags_placed++
			else if(st == MINE_FLAGGED)
				cell_state[cy][cx] = MINE_HIDDEN
				flags_placed--
		if("chord")
			chord_reveal(cx, cy)
	return TRUE

#undef MINE_HIDDEN
#undef MINE_REVEALED
#undef MINE_FLAGGED
