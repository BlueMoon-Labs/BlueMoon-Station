#define PONG_FIELD_WIDTH 100
#define PONG_FIELD_HEIGHT 70
#define PONG_PADDLE_X 5
#define PONG_PADDLE_WIDTH 2
#define PONG_PADDLE_HEIGHT 14
#define PONG_BALL_RADIUS 1
#define PONG_WIN_SCORE 7
#define PONG_TICK_INTERVAL (0.1 SECONDS)
#define PONG_PLAYER_SPEED 4
#define PONG_BALL_SPEED 3
#define PONG_MAX_BALL_SPEED 4.5
#define PONG_MAX_VERTICAL_SPEED 3.6
#define PONG_BALL_ACCELERATION 0.15
#define PONG_MIN_VERTICAL_SPEED 0.75
#define PONG_SERVE_DELAY (1 SECONDS)

/datum/computer_file/program/pong
	filename = "ntpong"
	filedesc = "Пинг-понг"
	extended_desc = "Классический пинг-понг против компьютера. Три уровня сложности, матч до 7 очков. Управление мышью или клавишами W/S и стрелками вверх/вниз."
	program_icon_state = "arcade"
	requires_ntnet = FALSE
	size = 4
	tgui_id = "NtosPong"
	program_icon = "table-tennis"
	category = PROGRAM_CATEGORY_MISC
	available_on_ntnet = TRUE
	usage_flags = PROGRAM_ALL
	var/game_active = FALSE
	var/game_won = FALSE
	var/paused = FALSE
	var/difficulty = "easy"
	var/player_score = 0
	var/opponent_score = 0
	var/player_y = PONG_FIELD_HEIGHT / 2
	var/opponent_y = PONG_FIELD_HEIGHT / 2
	var/ball_x = PONG_FIELD_WIDTH / 2
	var/ball_y = PONG_FIELD_HEIGHT / 2
	var/ball_velocity_x = PONG_BALL_SPEED
	var/ball_velocity_y = 1
	var/move_direction = 0
	var/move_target
	var/serve_at = 0
	var/step_timer
	var/datum/weakref/player_ref
	var/static/list/opponent_speeds = list("easy" = 1.3, "medium" = 1.9, "hard" = 2.5)
	var/static/list/prizes_by_difficulty = list("easy" = 1, "medium" = 2, "hard" = 3)

/datum/computer_file/program/pong/Destroy()
	stop_pong_timer()
	player_ref = null
	return ..()

/datum/computer_file/program/pong/kill_program(forced = FALSE)
	game_active = FALSE
	paused = FALSE
	move_direction = 0
	move_target = null
	player_ref = null
	stop_pong_timer()
	return ..()

/datum/computer_file/program/pong/ui_close(mob/user, datum/tgui/ui)
	. = ..()
	if(game_active && player_ref?.resolve() == user)
		pause_pong()

/datum/computer_file/program/pong/proc/stop_pong_timer()
	if(step_timer)
		deltimer(step_timer)
		step_timer = null

/datum/computer_file/program/pong/proc/pause_pong()
	paused = TRUE
	move_direction = 0
	move_target = null
	stop_pong_timer()

/datum/computer_file/program/pong/proc/schedule_pong_step()
	stop_pong_timer()
	if(game_active && !paused)
		step_timer = addtimer(CALLBACK(src, PROC_REF(pong_tick)), PONG_TICK_INTERVAL, TIMER_STOPPABLE)

/datum/computer_file/program/pong/proc/can_start_pong(mob/user)
	if(!isliving(user) || !user.client)
		return FALSE
	if(!game_active)
		return TRUE
	var/mob/player = player_ref?.resolve()
	if(!player?.client)
		return TRUE
	var/datum/tgui/ui = SStgui.get_open_ui(player, src)
	return !ui || ui_status(player, ui.state) != UI_INTERACTIVE

/datum/computer_file/program/pong/proc/start_pong(mob/user, selected_difficulty)
	if(!can_start_pong(user) || !(selected_difficulty in opponent_speeds))
		return FALSE
	stop_pong_timer()
	player_ref = WEAKREF(user)
	difficulty = selected_difficulty
	player_score = 0
	opponent_score = 0
	game_active = TRUE
	game_won = FALSE
	paused = FALSE
	move_direction = 0
	serve_pong(pick(-1, 1))
	schedule_pong_step()
	return TRUE

/datum/computer_file/program/pong/proc/serve_pong(direction)
	player_y = PONG_FIELD_HEIGHT / 2
	opponent_y = PONG_FIELD_HEIGHT / 2
	ball_x = PONG_FIELD_WIDTH / 2
	ball_y = PONG_FIELD_HEIGHT / 2
	ball_velocity_x = PONG_BALL_SPEED * direction
	ball_velocity_y = pick(-2, -1, 1, 2)
	move_target = null
	serve_at = world.time + PONG_SERVE_DELAY

/datum/computer_file/program/pong/proc/pong_tick()
	step_timer = null
	if(!game_active || paused)
		return
	var/mob/player = player_ref?.resolve()
	var/datum/tgui/ui = player ? SStgui.get_open_ui(player, src) : null
	if(!player?.client || !ui || ui_status(player, ui.state) != UI_INTERACTIVE)
		pause_pong()
		SStgui.update_uis(src)
		return
	step_pong()
	SStgui.update_uis(src)
	schedule_pong_step()

/datum/computer_file/program/pong/proc/step_pong()
	if(!game_active || paused)
		return
	var/half_paddle = PONG_PADDLE_HEIGHT / 2
	var/player_step = isnull(move_target) ? move_direction * PONG_PLAYER_SPEED : clamp(move_target - player_y, -PONG_PLAYER_SPEED, PONG_PLAYER_SPEED)
	player_y = clamp(player_y + player_step, half_paddle, PONG_FIELD_HEIGHT - half_paddle)
	var/opponent_target = ball_velocity_x > 0 ? ball_y : PONG_FIELD_HEIGHT / 2
	var/opponent_speed = opponent_speeds[difficulty]
	opponent_y = clamp(opponent_y + clamp(opponent_target - opponent_y, -opponent_speed, opponent_speed), half_paddle, PONG_FIELD_HEIGHT - half_paddle)
	if(world.time < serve_at)
		return

	var/previous_x = ball_x
	ball_x += ball_velocity_x
	ball_y += ball_velocity_y
	if(ball_y < PONG_BALL_RADIUS)
		ball_y = 2 * PONG_BALL_RADIUS - ball_y
		ball_velocity_y = abs(ball_velocity_y)
	else if(ball_y > PONG_FIELD_HEIGHT - PONG_BALL_RADIUS)
		ball_y = 2 * (PONG_FIELD_HEIGHT - PONG_BALL_RADIUS) - ball_y
		ball_velocity_y = -abs(ball_velocity_y)

	var/left_boundary = PONG_PADDLE_X + PONG_PADDLE_WIDTH / 2 + PONG_BALL_RADIUS
	var/right_boundary = PONG_FIELD_WIDTH - left_boundary
	if(ball_velocity_x < 0 && previous_x >= left_boundary && ball_x <= left_boundary && abs(ball_y - player_y) <= half_paddle + PONG_BALL_RADIUS)
		ball_x = 2 * left_boundary - ball_x
		bounce_pong(player_y, 1)
	else if(ball_velocity_x > 0 && previous_x <= right_boundary && ball_x >= right_boundary && abs(ball_y - opponent_y) <= half_paddle + PONG_BALL_RADIUS)
		ball_x = 2 * right_boundary - ball_x
		bounce_pong(opponent_y, -1)

	if(ball_x < -PONG_BALL_RADIUS)
		opponent_score++
		if(opponent_score >= PONG_WIN_SCORE)
			finish_pong(FALSE)
		else
			serve_pong(1)
	else if(ball_x > PONG_FIELD_WIDTH + PONG_BALL_RADIUS)
		player_score++
		if(player_score >= PONG_WIN_SCORE)
			finish_pong(TRUE)
		else
			serve_pong(-1)

/datum/computer_file/program/pong/proc/bounce_pong(paddle_y, direction)
	ball_velocity_x = min(abs(ball_velocity_x) + PONG_BALL_ACCELERATION, PONG_MAX_BALL_SPEED) * direction
	var/offset = (ball_y - paddle_y) / (PONG_PADDLE_HEIGHT / 2)
	ball_velocity_y = clamp(offset * PONG_MAX_VERTICAL_SPEED, -PONG_MAX_VERTICAL_SPEED, PONG_MAX_VERTICAL_SPEED)
	// Небольшой уклон исключает бесконечный горизонтальный обмен ударами.
	if(abs(ball_velocity_y) < PONG_MIN_VERTICAL_SPEED)
		ball_velocity_y = ball_velocity_y < 0 ? -PONG_MIN_VERTICAL_SPEED : PONG_MIN_VERTICAL_SPEED

/datum/computer_file/program/pong/proc/finish_pong(won)
	if(!game_active)
		return FALSE
	game_active = FALSE
	game_won = won
	paused = FALSE
	move_direction = 0
	move_target = null
	stop_pong_timer()
	var/atom/host = ui_host()
	if(host)
		playsound(host, won ? 'sound/arcade/win.ogg' : 'sound/arcade/lose.ogg', 50, TRUE)
	return TRUE

/datum/computer_file/program/pong/ui_data(mob/user)
	var/list/data = get_header_data()
	data["game_active"] = game_active
	data["game_won"] = game_won
	data["has_result"] = !game_active && !isnull(player_ref)
	data["paused"] = paused
	data["difficulty"] = difficulty
	data["player_score"] = player_score
	data["opponent_score"] = opponent_score
	data["win_score"] = PONG_WIN_SCORE
	data["field_width"] = PONG_FIELD_WIDTH
	data["field_height"] = PONG_FIELD_HEIGHT
	data["paddle_x"] = PONG_PADDLE_X
	data["paddle_width"] = PONG_PADDLE_WIDTH
	data["paddle_height"] = PONG_PADDLE_HEIGHT
	data["ball_radius"] = PONG_BALL_RADIUS
	data["player_y"] = player_y
	data["opponent_y"] = opponent_y
	data["ball_x"] = ball_x
	data["ball_y"] = ball_y
	data["is_player"] = player_ref?.resolve() == user
	data["can_start"] = can_start_pong(user)
	data["prize_count"] = prizes_by_difficulty[difficulty]
	return data

/datum/computer_file/program/pong/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(!isliving(usr) || ui_status(usr, state) != UI_INTERACTIVE)
		return FALSE
	if(action == "start")
		return start_pong(usr, params["difficulty"])
	if(!game_active || player_ref?.resolve() != usr)
		return FALSE
	switch(action)
		if("pause")
			if(paused)
				paused = FALSE
				serve_at = max(serve_at, world.time + PONG_SERVE_DELAY)
				schedule_pong_step()
			else
				pause_pong()
			return TRUE
		if("move")
			if(paused)
				return FALSE
			var/target = params["target"]
			if(!isnum(target) || target < 0 || target > PONG_FIELD_HEIGHT)
				return FALSE
			move_target = target
			move_direction = 0
			return TRUE
		if("direction")
			var/direction = params["direction"]
			if(paused || !isnum(direction) || (direction != -1 && direction != 0 && direction != 1))
				return FALSE
			move_direction = direction
			move_target = null
			return TRUE
		if("surrender")
			return finish_pong(FALSE)

#undef PONG_FIELD_WIDTH
#undef PONG_FIELD_HEIGHT
#undef PONG_PADDLE_X
#undef PONG_PADDLE_WIDTH
#undef PONG_PADDLE_HEIGHT
#undef PONG_BALL_RADIUS
#undef PONG_WIN_SCORE
#undef PONG_TICK_INTERVAL
#undef PONG_PLAYER_SPEED
#undef PONG_BALL_SPEED
#undef PONG_MAX_BALL_SPEED
#undef PONG_MAX_VERTICAL_SPEED
#undef PONG_BALL_ACCELERATION
#undef PONG_MIN_VERTICAL_SPEED
#undef PONG_SERVE_DELAY
