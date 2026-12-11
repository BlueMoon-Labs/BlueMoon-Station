/datum/computer_file/program/minesweeper
	filename = "ntsweeper"
	filedesc = "Сапёр"
	extended_desc = "Классический «Сапёр»: поля 9×9 (10 мин), 16×16 (40 мин) и 20×14 (60 мин). Первый ход всегда безопасен."
	program_icon_state = "arcade"
	requires_ntnet = FALSE
	size = 4
	tgui_id = "NtosMinesweeper"
	program_icon = "bomb"
	category = PROGRAM_CATEGORY_MISC
	available_on_ntnet = TRUE
	usage_flags = PROGRAM_ALL
	var/datum/minesweeper/game

/datum/computer_file/program/minesweeper/New(obj/item/modular_computer/comp = null)
	..()
	game = new

/datum/computer_file/program/minesweeper/Destroy()
	QDEL_NULL(game)
	return ..()

/datum/computer_file/program/minesweeper/ui_data(mob/user)
	var/list/data = get_header_data()
	data += game.get_ui_data()
	return data

/datum/computer_file/program/minesweeper/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	var/was_active = game.game_active
	. = game.handle_action(action, params)
	if(. && was_active && !game.game_active && computer)
		playsound(computer, game.game_won ? 'sound/arcade/win.ogg' : 'sound/arcade/lose.ogg', 50, TRUE)
