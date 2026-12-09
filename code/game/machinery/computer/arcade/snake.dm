/// The cabinet runs the same server-side Snake game as the NT Software Hub app.
/obj/machinery/computer/arcade/snake
	name = "Змейка"
	desc = "Игровой автомат с классической «Змейкой». Собирайте еду и не врезайтесь в стены или в себя!"
	circuit = /obj/item/circuitboard/computer/arcade/snake
	var/datum/computer_file/program/snake/arcade/game

/obj/machinery/computer/arcade/snake/Initialize(mapload)
	. = ..()
	game = new
	game.arcade_host = src

/obj/machinery/computer/arcade/snake/Destroy()
	QDEL_NULL(game)
	return ..()

/obj/machinery/computer/arcade/snake/ui_interact(mob/user, datum/tgui/ui)
	if(!isliving(user))
		return
	game.ui_interact(user, ui)

/// Adapt the app's UI host to a cabinet while keeping game state and timers local.
/datum/computer_file/program/snake/arcade
	available_on_ntnet = FALSE
	program_state = PROGRAM_STATE_ACTIVE
	var/obj/machinery/computer/arcade/snake/arcade_host

/datum/computer_file/program/snake/arcade/Destroy()
	arcade_host = null
	return ..()

/datum/computer_file/program/snake/arcade/ui_host()
	return arcade_host

/datum/computer_file/program/snake/arcade/ui_status(mob/user, datum/ui_state/state)
	if(!arcade_host?.is_operational)
		return UI_CLOSE
	return ..(user, state)

/datum/computer_file/program/snake/arcade/ui_data(mob/user)
	var/list/data = ..()
	data["arcade"] = TRUE
	return data
