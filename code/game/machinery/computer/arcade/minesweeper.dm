/obj/machinery/computer/arcade/minesweeper
	name = "Сапёр"
	desc = "Классический «Сапёр» с тремя размерами минного поля. Разминируйте поле и выиграйте приз!"
	circuit = /obj/item/circuitboard/computer/arcade/minesweeper
	var/datum/minesweeper/game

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
	return game.get_ui_data()

/obj/machinery/computer/arcade/minesweeper/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	var/was_active = game.game_active
	. = game.handle_action(action, params)
	if(!.)
		return
	add_fingerprint(usr)
	if(was_active && !game.game_active)
		playsound(src, game.game_won ? 'sound/arcade/win.ogg' : 'sound/arcade/lose.ogg', 50, TRUE)
		if(game.game_won && usr?.client)
			prizevend(usr)
