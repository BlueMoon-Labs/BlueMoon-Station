/// Standalone cabinets share the PDA game's client engine and local saves.
#define DOOM_PRIZE_INTERVAL (3 MINUTES)
#define DOOM_PLAYING_PING_LIMIT (15 SECONDS)

/obj/machinery/computer/arcade/doom
	name = "DOOM"
	desc = "Игровой автомат с классическим шутером DOOM. Выдаёт приз за каждые три минуты игры."
	circuit = /obj/item/circuitboard/computer/arcade/doom
	light_color = LIGHT_COLOR_RED
	var/datum/weakref/prize_player
	var/last_playing_ping
	var/prize_playtime = 0

/obj/machinery/computer/arcade/doom/ui_interact(mob/user, datum/tgui/ui)
	if(!isliving(user))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "NtosDoom", name)
		ui.open()

/obj/machinery/computer/arcade/doom/ui_status(mob/user)
	if(!is_operational)
		return UI_CLOSE
	return ..()

/obj/machinery/computer/arcade/doom/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/simple/ntos_doom),
		get_asset_datum(/datum/asset/simple/ntos_doom_shareware),
	)

/obj/machinery/computer/arcade/doom/ui_data(mob/user)
	return list("arcade" = TRUE, "prize_interval" = DOOM_PRIZE_INTERVAL / (1 SECONDS))

/// The engine runs locally, so reward time at the cabinet rather than client-reported scores.
/obj/machinery/computer/arcade/doom/proc/record_playtime(mob/user)
	if(!is_operational || !isliving(user))
		return FALSE
	if(prize_player?.resolve() != user)
		prize_player = WEAKREF(user)
		prize_playtime = 0
		last_playing_ping = null
	if(!isnull(last_playing_ping))
		var/elapsed = world.time - last_playing_ping
		// A stale window must not accumulate time while closed or disconnected.
		if(elapsed <= DOOM_PLAYING_PING_LIMIT)
			prize_playtime += max(0, elapsed)
	last_playing_ping = world.time
	if(prize_playtime >= DOOM_PRIZE_INTERVAL)
		prize_playtime -= DOOM_PRIZE_INTERVAL
		prizevend(user)
	return TRUE

/obj/machinery/computer/arcade/doom/ui_close(mob/user)
	. = ..()
	if(prize_player?.resolve() == user)
		last_playing_ping = null

/obj/machinery/computer/arcade/doom/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	switch(action)
		if("playing")
			return record_playtime(usr)
		if("stop_playing")
			if(prize_player?.resolve() == usr)
				last_playing_ping = null
			return TRUE

#undef DOOM_PRIZE_INTERVAL
#undef DOOM_PLAYING_PING_LIMIT
