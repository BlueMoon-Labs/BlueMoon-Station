//Dead mobs can exist whenever. This is needful

INITIALIZE_IMMEDIATE(/mob/dead)

/mob/dead
	sight = SEE_TURFS | SEE_MOBS | SEE_OBJS | SEE_SELF
	move_resist = INFINITY
	throwforce = 0

/mob/dead/Initialize(mapload)
	SHOULD_CALL_PARENT(FALSE)
	if(flags_1 & INITIALIZED_1)
		stack_trace("Warning: [src]([type]) initialized multiple times!")
	flags_1 |= INITIALIZED_1
	tag = "mob_[next_mob_id++]"
	add_to_mob_list()
	//Родитель пропущен, а гост, созданный на нижнем этаже, обязан встать на его плоскости, как любое движимое.
	if(SSmapping.max_plane_offset)
		SET_PLANE_IMPLICIT(src, PLANE_TO_TRUE(plane))

	//дальний слух мёртвых ведёт dead-chat путь say() с префами, но потребители
	//get_hearers_in_view (LOOC, его рунчат) находят слушателей только через грид,
	//а до порта грида view() с турфа-источника видел призраков несмотря на
	//invisibility. Пропуск родителя теряет общий хук - регистрируем слух сами;
	//в CLIENTS-канал обсерверов с клиентом кладёт Login. new_player (flags_1 =
	//NONE) сюда не попадает
	if(flags_1 & HEAR_1)
		become_hearing_sensitive(INNATE_TRAIT)

	prepare_huds()

	if(length(CONFIG_GET(keyed_list/cross_server)))
		add_verb(src, /mob/dead/proc/server_hop)
	set_focus(src)
	return INITIALIZE_HINT_NORMAL

/mob/dead/canUseStorage()
	return FALSE

/mob/dead/dust(just_ash, drop_items, force)	//ghosts can't be vaporised.
	return

/mob/dead/gib()		//ghosts can't be gibbed.
	return

/mob/dead/ConveyorMove()	//lol
	return

/mob/dead/forceMove(atom/destination)
	if(ANTAG_TRAINING_MOVE_GATED(src, destination) && !training_move_allowed(destination))
		return FALSE
	var/turf/old_turf = get_turf(src)
	var/turf/new_turf = get_turf(destination)
	var/oldloc = loc
	loc = destination
	//onTransitZ после присвоения loc, как в doMove(): обработчики читают get_turf(src).
	if (old_turf?.z != new_turf?.z)
		onTransitZ(old_turf?.z, new_turf?.z)
	Moved(oldloc, NONE, TRUE)

/mob/dead/get_status_tab_items()
	. = ..()
	. += ""
	//. += "Game Mode: [SSticker.hide_mode ? "Secret" : "[GLOB.master_mode]"]"

	if(SSticker.HasRoundStarted())
		return

	var/time_remaining = SSticker.GetTimeLeft()
	if(time_remaining > 0)
		. += "Time To Start: [round(time_remaining/10)]s"
	else if(time_remaining == -10)
		. += "Time To Start: DELAYED"
	else
		. += "Time To Start: SOON"

	. += "Players: [SSticker.totalPlayers]"
	if(client.holder)
		. += "Players Ready: [SSticker.totalPlayersReady]"

/mob/dead/proc/server_hop()
	set category = "OOC"
	set name = "Server Hop!"
	set desc= "Jump to the other server"
	if(mob_transforming)
		return
	var/list/our_id = CONFIG_GET(string/cross_comms_name)
	var/list/csa = CONFIG_GET(keyed_list/cross_server) - our_id
	var/pick
	switch(csa.len)
		if(0)
			remove_verb(src, /mob/dead/proc/server_hop)
			to_chat(src, "<span class='notice'>Server Hop has been disabled.</span>")
		if(1)
			pick = csa[1]
		else
			pick = tgui_input_list(src, "Выберите сервер для перехода.", "Переход на другой сервер", csa)

	if(!pick)
		return

	var/addr = csa[pick]

	if(tgui_alert(src, "Перейти на сервер [pick] ([addr])?", "Переход на другой сервер", list("Да", "Нет")) != "Да")
		return

	var/client/hopper = client
	to_chat(hopper, "<span class='notice'>Sending you to [pick].</span>")
	//Заставка заводится с alpha 0 (visible = FALSE) и Fade() ей никто не зовёт,
	//то есть удалять её было некому: каждый переход на другой сервер оставлял
	//бессмертный экранный объект в client.screen.
	var/atom/movable/screen/splash/hop_splash = new /atom/movable/screen/splash(null, src, hopper, FALSE)
	QDEL_IN(hop_splash, 3 SECONDS)

	mob_transforming = TRUE
	sleep(2.9 SECONDS)	//let the animation play
	mob_transforming = FALSE

	if(!hopper)
		return

	winset(src, null, "command=.options") //other wise the user never knows if byond is downloading resources

	hopper << link("[addr]")

/mob/dead/proc/update_z(new_z) // 1+ to register, null to unregister
	if (registered_z != new_z)
		if (registered_z)
			SSmobs.dead_players_by_zlevel[registered_z] -= src
		if (client)
			if (new_z)
				SSmobs.dead_players_by_zlevel[new_z] += src
				// Счётчик простоя обнуляется ВСЕГДА, а не только при подъёме: посещение уже
				// поднятого уровня иначе не оставляет следа между сканами сноса. См.
				// SSlighting.note_zlevel_visit().
				for(var/visible_z in SSmapping.get_levels_visible_from(new_z))
					SSlighting.note_zlevel_visit(visible_z)
					request_ghost_lighting_init(visible_z)
			registered_z = new_z
		else
			registered_z = null

/// Заявка на отложенный подъём света под гостом (см. LIGHTING_GHOST_INIT_DEBOUNCE); общая для смены z
/// и включения темноты, чтобы ключ уникальности таймера совпадал. Возвращает, взведена ли она.
/mob/dead/proc/request_ghost_lighting_init(z_level)
	if(!z_level || !ghost_holds_zlevel_lighting(src) || !should_ondemand_init_zlevel(z_level))
		return FALSE
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(ondemand_init_zlevel_for_ghost), z_level), \
		LIGHTING_GHOST_INIT_DEBOUNCE, TIMER_UNIQUE|TIMER_OVERRIDE)
	return TRUE

/mob/dead/Login()
	. = ..()
	var/turf/T = get_turf(src)
	if (isturf(T))
		update_z(T.z)

/mob/dead/auto_deadmin_on_login()
	return

/mob/dead/Logout()
	update_z(null)
	return ..()

/mob/dead/onTransitZ(old_z,new_z)
	. = ..()
	update_z(new_z)
