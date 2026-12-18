/// The cabinet runs the same server-side Snake game as the NT Software Hub app.
/obj/machinery/computer/arcade/snake
	name = "Змейка"
	desc = "Игровой автомат с классической «Змейкой». После партии можно получить приз за каждые 10 очков, до трёх призов."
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
	/// A finished round can only be redeemed once, regardless of how many UIs are open.
	var/prize_claimed = FALSE
	var/points_per_prize = 10
	var/max_prizes = 3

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
	data["points_per_prize"] = points_per_prize
	data["max_prizes"] = max_prizes
	data["prize_count"] = get_prize_count()
	return data

/datum/computer_file/program/snake/arcade/start_game()
	prize_claimed = FALSE
	return ..()

/datum/computer_file/program/snake/arcade/proc/get_prize_count()
	if(game_active || prize_claimed)
		return 0
	return clamp(FLOOR(score / points_per_prize, 1), 0, max_prizes)

/datum/computer_file/program/snake/arcade/proc/claim_prize(mob/user)
	var/prizes = get_prize_count()
	if(!prizes || !user || !arcade_host?.is_operational)
		return FALSE
	prize_claimed = TRUE
	arcade_host.prizevend(user, prizes)
	return TRUE

/datum/computer_file/program/snake/arcade/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	if(action == "claim_prize")
		return claim_prize(usr)
