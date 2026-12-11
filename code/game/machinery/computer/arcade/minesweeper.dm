/obj/machinery/computer/arcade/minesweeper
	name = "Сапёр"
	desc = "Классический «Сапёр» с тремя размерами минного поля. Разминируйте поле и выиграйте приз!"
	circuit = /obj/item/circuitboard/computer/arcade/minesweeper
	var/datum/minesweeper/game
	var/static/list/prizes_by_difficulty = list("easy" = 1, "medium" = 2, "hard" = 3)

/obj/machinery/computer/arcade/minesweeper/Initialize(mapload)
	. = ..()
	game = new

/obj/machinery/computer/arcade/minesweeper/Destroy()
	QDEL_NULL(game)
	return ..()

/obj/machinery/computer/arcade/minesweeper/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ArcadeMinesweeper", name)
		ui.open()

/obj/machinery/computer/arcade/minesweeper/ui_data(mob/user)
	var/list/data = game.get_ui_data()
	data["prize_count"] = prizes_by_difficulty[game.difficulty]
	return data

/obj/machinery/computer/arcade/minesweeper/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	return play_action(action, params, usr)

/obj/machinery/computer/arcade/minesweeper/proc/play_action(action, list/params, mob/user)
	if(!is_operational)
		return FALSE
	var/was_active = game.game_active
	. = game.handle_action(action, params)
	if(!.)
		return
	add_fingerprint(user)
	if(was_active && !game.game_active)
		playsound(src, game.game_won ? 'sound/arcade/win.ogg' : 'sound/arcade/lose.ogg', 50, TRUE)
		if(game.game_won && user)
			prizevend(user, prizes_by_difficulty[game.difficulty])
