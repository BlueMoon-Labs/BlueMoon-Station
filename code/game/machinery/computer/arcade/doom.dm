/// Standalone cabinets share the PDA game's client engine and local saves.
#define DOOM_PRIZE_INTERVAL (3 MINUTES)
#define DOOM_PLAYING_PING_LIMIT (15 SECONDS)

/obj/machinery/computer/arcade/doom
	name = "DOOM"
	desc = "Игровой автомат с классическим шутером DOOM. Выдаёт приз за каждые три минуты игры."
	circuit = /obj/item/circuitboard/computer/arcade/doom
	light_color = LIGHT_COLOR_RED
	/// Weak player references map to independent reward progress and heartbeat times.
	var/list/play_sessions = list()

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
	var/datum/weakref/player_ref = WEAKREF(user)
	var/list/session = play_sessions[player_ref]
	if(!session)
		session = list("playtime" = 0, "last_ping" = null)
		play_sessions[player_ref] = session
	if(!isnull(session["last_ping"]))
		var/elapsed = world.time - session["last_ping"]
		// A stale window must not accumulate time while closed or disconnected.
		if(elapsed <= DOOM_PLAYING_PING_LIMIT)
			session["playtime"] += max(0, elapsed)
	session["last_ping"] = world.time
	if(session["playtime"] >= DOOM_PRIZE_INTERVAL)
		session["playtime"] -= DOOM_PRIZE_INTERVAL
		prizevend(user)
	return TRUE

/// Settle the final heartbeat interval once, without counting time while stopped.
/obj/machinery/computer/arcade/doom/proc/stop_playtime(mob/user)
	var/list/session = play_sessions[WEAKREF(user)]
	if(!session || isnull(session["last_ping"]))
		return
	record_playtime(user)
	session["last_ping"] = null

/obj/machinery/computer/arcade/doom/ui_close(mob/user)
	. = ..()
	stop_playtime(user)

/obj/machinery/computer/arcade/doom/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	switch(action)
		if("playing")
			return record_playtime(usr)
		if("stop_playing")
			stop_playtime(usr)
			return TRUE

#undef DOOM_PRIZE_INTERVAL
#undef DOOM_PLAYING_PING_LIMIT
