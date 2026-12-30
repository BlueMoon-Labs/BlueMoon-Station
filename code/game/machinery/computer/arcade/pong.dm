/obj/machinery/computer/arcade/pong
	name = "Pong"
	desc = "Классический пинг-понг против компьютера. Победите в матче до 7 очков и получите 1, 2 или 3 приза в зависимости от сложности."
	circuit = /obj/item/circuitboard/computer/arcade/pong
	var/datum/computer_file/program/pong/arcade/game

/obj/machinery/computer/arcade/pong/Initialize(mapload)
	. = ..()
	game = new
	game.arcade_host = src

/obj/machinery/computer/arcade/pong/Destroy()
	QDEL_NULL(game)
	return ..()

/obj/machinery/computer/arcade/pong/ui_interact(mob/user, datum/tgui/ui)
	if(!isliving(user))
		return
	game.ui_interact(user, ui)

// Автомат использует ту же игру, но выдаёт призы только за завершённую победу.
/datum/computer_file/program/pong/arcade
	available_on_ntnet = FALSE
	program_state = PROGRAM_STATE_ACTIVE
	var/obj/machinery/computer/arcade/pong/arcade_host

/datum/computer_file/program/pong/arcade/Destroy()
	arcade_host = null
	return ..()

/datum/computer_file/program/pong/arcade/ui_host()
	return arcade_host

/datum/computer_file/program/pong/arcade/ui_status(mob/user, datum/ui_state/state)
	if(!arcade_host?.is_operational)
		return UI_CLOSE
	return ..(user, state)

/datum/computer_file/program/pong/arcade/ui_data(mob/user)
	var/list/data = ..()
	data["arcade"] = TRUE
	return data

/datum/computer_file/program/pong/arcade/finish_pong(won)
	. = ..()
	if(!. || !won || !arcade_host?.is_operational)
		return
	var/mob/player = player_ref?.resolve()
	if(player)
		arcade_host.prizevend(player, prizes_by_difficulty[difficulty])
