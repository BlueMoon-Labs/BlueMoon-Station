/// The subsystem used to play ambience to users every now and then, makes them real excited.
SUBSYSTEM_DEF(ambience)
	name = "Ambience"
	flags = SS_BACKGROUND|SS_NO_INIT
	priority = FIRE_PRIORITY_AMBIENCE
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME
	wait = 1 SECONDS
	///Assoc list of listening client - next ambience time
	var/list/ambience_listening_clients = list()
	var/list/client_old_areas = list()
	///Cache for sanic speed :D
	var/list/currentrun = list()

/datum/controller/subsystem/ambience/fire(resumed)
	if(!resumed)
		currentrun = ambience_listening_clients.Copy()
	var/list/cached_clients = currentrun

	while(cached_clients.len)
		var/client/client_iterator = cached_clients[cached_clients.len]
		cached_clients.len--

		//Check to see if the client exists and isn't held by a new player
		var/mob/client_mob = client_iterator?.mob
		if(isnull(client_iterator) || !client_mob || isnewplayer(client_mob))
			ambience_listening_clients -= client_iterator
			client_old_areas -= client_iterator
			continue

		//Check to see if the client-mob is in a valid area
		var/area/current_area = get_area(client_mob)
		if(!current_area) //Something's gone horribly wrong
			stack_trace("[key_name(client_mob)] has somehow ended up in nullspace. WTF did you do")
			ambience_listening_clients -= client_iterator
			continue

		if(ambience_listening_clients[client_iterator] > world.time)
			if(!(current_area.forced_ambience && (client_old_areas?[client_iterator] != current_area) && prob(0.25)))
				continue

		var/list/ambient_tracks = current_area.ambientsounds
		if(current_area.area_flags & VIRTUAL_AREA)
			var/datum/component/avatar_connection/avatar_connection = client_mob.GetComponent(/datum/component/avatar_connection)
			var/obj/machinery/quantum_server/server = avatar_connection?.server_ref?.resolve()
			var/datum/lazy_template/virtual_domain/domain = server?.generated_domain
			var/list/domain_tracks = domain?.ambient_sounds
			if(istype(domain_tracks, /list) && domain_tracks.len)
				ambient_tracks = domain_tracks

		//Run play_ambience() on the client-mob and set a cooldown
		ambience_listening_clients[client_iterator] = world.time + current_area.play_ambience(client_mob, istype(ambient_tracks, /list) && ambient_tracks.len ? pick(ambient_tracks) : null)

		//We REALLY don't want runtimes in SSambience
		if(client_iterator)
			client_old_areas[client_iterator] = current_area

		if(MC_TICK_CHECK)
			return

///Attempts to play an ambient sound to a mob, returning the cooldown in deciseconds
/area/proc/play_ambience(mob/M, sound/override_sound, volume = 27)
	var/sound/new_sound = override_sound || (istype(ambientsounds, /list) && ambientsounds.len ? pick(ambientsounds) : null)
	var/pref_vol = M.client?.prefs?.get_sound_volume("ambience")
	if(isnull(pref_vol))
		pref_vol = volume
	new_sound = sound(new_sound, repeat = 0, wait = 0, volume = pref_vol, channel = CHANNEL_AMBIENCE)
	new_sound.environment = SOUND_ENVIRONMENT_GENERIC
	new_sound.echo = M.client ? M.client.get_reverb_echo(M) : sound_echo_for(0, 0)
	if(M.client)
		M.client.play_ambience_crossfade(M, new_sound, pref_vol, 6 SECONDS)
	else
		SEND_SOUND(M, new_sound)

	// Кроссфейд эмбиента, он короче намного проще чем в джубоксах.
	return max(rand(min_ambience_cooldown, max_ambience_cooldown), 7 SECONDS)

/datum/controller/subsystem/ambience/proc/remove_ambience_client(client/to_remove)
	to_remove?.stop_ambience_channels()
	ambience_listening_clients -= to_remove
	client_old_areas -= to_remove
	currentrun -= to_remove
