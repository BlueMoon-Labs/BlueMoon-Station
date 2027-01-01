GLOBAL_VAR_INIT(OOC_COLOR, null)//If this is null, use the CSS for OOC. Otherwise, use a custom colour.
GLOBAL_VAR_INIT(normal_ooc_colour, "#002eb8")

/client/verb/ooc()
	set name = "OOC" //Gave this shit a shorter name so you only have to time out "ooc" rather than "ooc message" to use it --NeoFite
	set category = "OOC"

	var/vibe_check = SSdiscord?.check_login(usr)
	if(isnull(vibe_check))
		to_chat(usr, span_notice("The server is still starting up. Please wait... "))
		return
	else if(vibe_check == FALSE) //Dirty but I guess we gotta tell when the subsystem hasn't started
		to_chat(usr, span_warning("You must link your discord account to your ckey in order to join the game. Join our <a style=\"color: #ff00ff;\" href=\"[CONFIG_GET(string/discordurl)]\">discord</a> and use the <span style=\"color: #ff00ff;\">[CONFIG_GET(string/discordbotcommandprefix)][CONFIG_GET(string/verification_command)]</span> command [CONFIG_GET(string/verification_channel) ? "as indicated in #[CONFIG_GET(string/verification_channel)] " : ""]. It won't take you more than two minutes :)<br>Ahelp or ask staff in the discord if this is an error."))
		return

	if(GLOB.say_disabled)	//This is here to try to identify lag problems
		to_chat(usr, "<span class='danger'>Speech is currently admin-disabled.</span>")
		return

	if(!mob)
		return

	if(!holder)
		if(!GLOB.ooc_allowed)
			to_chat(src, "<span class='danger'>OOC is globally muted.</span>")
			return
		if(!GLOB.dooc_allowed && (mob.stat == DEAD))
			to_chat(usr, "<span class='danger'>OOC for dead mobs has been turned off.</span>")
			return
		if(prefs.muted & MUTE_OOC)
			to_chat(src, "<span class='danger'>You cannot use OOC (muted).</span>")
			return
	if(jobban_isbanned(src.mob, "OOC"))
		to_chat(src, "<span class='danger'>You have been banned from OOC.</span>")
		return
	if(QDELETED(src))
		return

	var/message = ""
	if(prefs.tgui_input_verbs)
		message = tgui_input_text(src, "", "OOC", "", MAX_MESSAGE_LEN, encode = TRUE)
	else
		message = stripped_input(mob, "", "OOC", strict_byond = TRUE)

	if(QDELETED(src) || !length(message))
		return

	var/raw_msg = message

	GLOB.bot_ooc_sending_que += list(list("author" = holder && holder.fakekey ? holder.fakekey : key, "message" = message))

	message = emoji_parse(message)

	if((message[1] in list(".",";",":","#")) || findtext_char(message, "say", 1, 5))
		if(tgui_alert(usr, "Сообщение \"[raw_msg]\" похоже на внутриигровую речь. Отправить его в OOC?", "Сообщение для OOC?", list("No", "Yes"), strict_byond = !prefs.tgui_input_verbs) != "Yes")
			return

	if(!holder)
		if(handle_spam_prevention(message,MUTE_OOC))
			return
		if(findtext(message, "byond://"))
			to_chat(src, "<B>Advertising other servers is not allowed.</B>")
			log_admin("[key_name(src)] has attempted to advertise in OOC: [message]")
			message_admins("[key_name_admin(src)] has attempted to advertise in OOC: [message]")
			return

	if(!(prefs.chat_toggles & CHAT_OOC))
		to_chat(src, "<span class='danger'>You have OOC muted.</span>")
		return

	mob.log_talk(raw_msg, LOG_OOC, tag="(OOC)")

	var/keyname = get_ooc_keyname(src)

	//The linkify span classes and linkify=TRUE below make ooc text get clickable chat href links if you pass in something resembling a url
	for(var/client/C in GLOB.clients)
		if(C.prefs.chat_toggles & CHAT_OOC)
			if(holder)
				if(!holder.fakekey || C.holder)
					if(check_rights_for(src, R_ADMIN))
						to_chat(C, "<span class='adminooc'>[CONFIG_GET(flag/allow_admin_ooccolor) && prefs.ooccolor && (prefs.custom_colors & CUSTOM_OOC) ? "<font color=[prefs.ooccolor]>" :"" ]<span class='prefix'>OOC:</span> <EM>[keyname][holder.fakekey ? "/([holder.fakekey])" : ""]:</EM> <span class='message linkify'>[message]</span></span></font>")
					else
						to_chat(C, "<span class='adminobserverooc'><span class='prefix'>OOC:</span> <EM>[keyname][holder.fakekey ? "/([holder.fakekey])" : ""]:</EM> <span class='message linkify'>[message]</span></span>")
				else
					if(GLOB.OOC_COLOR)
						to_chat(C, "<font color='[GLOB.OOC_COLOR]'><b><span class='prefix'>OOC:</span> <EM>[holder.fakekey ? holder.fakekey : key]:</EM> <span class='message linkify'>[message]</span></b></font>")
					else
						to_chat(C, "<span class='ooc'><span class='prefix'>OOC:</span> <EM>[holder.fakekey ? holder.fakekey : key]:</EM> <span class='message linkify'>[message]</span></span>")
			else if(!(key in C.prefs.ignoring))
				if(GLOB.OOC_COLOR)
					to_chat(C, "<font color='[GLOB.OOC_COLOR]'><b><span class='prefix'>OOC:</span> <EM>[keyname]:</EM> <span class='message linkify'>[message]</span></b></font>")
				else
					to_chat(C, "<span class='ooc'><span class='prefix'>OOC:</span> <EM>[keyname]:</EM> <span class='message linkify'>[message]</span></span>")

/proc/toggle_ooc(toggle = null)
	if(toggle != null) //if we're specifically en/disabling ooc
		if(toggle != GLOB.ooc_allowed)
			GLOB.ooc_allowed = toggle
		else
			return
	else //otherwise just toggle it
		GLOB.ooc_allowed = !GLOB.ooc_allowed
	to_chat(world, "<B>The OOC channel has been globally [GLOB.ooc_allowed ? "enabled" : "disabled"].</B>")

/proc/toggle_looc(toggle = null)
	if(toggle != null)
		if(toggle != GLOB.looc_allowed)
			GLOB.looc_allowed = toggle
		else
			return
	else
		GLOB.looc_allowed = !GLOB.looc_allowed


/proc/toggle_dooc(toggle = null)
	if(toggle != null)
		if(toggle != GLOB.dooc_allowed)
			GLOB.dooc_allowed = toggle
		else
			return
	else
		GLOB.dooc_allowed = !GLOB.dooc_allowed

/client/proc/set_ooc()
	set name = "Set Player OOC Color"
	set desc = "Изменяет цвет OOC игрока."
	set category = "Admin.Fun"
	if(IsAdminAdvancedProcCall())
		return
	var/newColor = tgui_input_color(src, "Please select the new player OOC color.", "OOC color")
	if(isnull(newColor))
		return
	if(!check_rights(R_FUN))
		message_admins("[usr.key] has attempted to use the Set Player OOC Color verb!")
		log_admin("[key_name(usr)] tried to set player ooc color without authorization.")
		return
	var/new_color = sanitize_ooccolor(newColor)
	message_admins("[key_name_admin(usr)] has set the players' ooc color to [new_color].")
	log_admin("[key_name_admin(usr)] has set the player ooc color to [new_color].")
	GLOB.OOC_COLOR = new_color

/client/proc/reset_ooc()
	set name = "Reset Player OOC Color"
	set desc = "Возвращает цвет OOC игрока по умолчанию"
	set category = "Admin.Fun"
	if(IsAdminAdvancedProcCall())
		return
	if(tgui_alert(usr, "Сбросить цвет OOC у всех игроков?", "Сброс цвета OOC", list("Yes", "No")) != "Yes")
		return
	if(!check_rights(R_FUN))
		message_admins("[usr.key] has attempted to use the Reset Player OOC Color verb!")
		log_admin("[key_name(usr)] tried to reset player ooc color without authorization.")
		return
	message_admins("[key_name_admin(usr)] has reset the players' ooc color.")
	log_admin("[key_name_admin(usr)] has reset player ooc color.")
	GLOB.OOC_COLOR = null

/client/verb/colorooc() //this is admin and people who bought byond.
	set name = "Set Your OOC Color"
	set category = "Preferences.OOC"

	if(!holder || check_rights_for(src, R_ADMIN) && IS_CKEY_DONATOR_GROUP(key, DONATOR_GROUP_TIER_1))
		if(!is_content_unlocked())
			return

	var/new_ooccolor = tgui_input_color(src, "Please select your OOC color.", "OOC color", prefs.ooccolor)
	if(isnull(new_ooccolor))
		return
	new_ooccolor = sanitize_ooccolor(new_ooccolor)
	prefs.ooccolor = new_ooccolor
	prefs.save_pref_var("ooccolor")
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Set OOC Color") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/verb/resetcolorooc()
	set name = "Reset Your OOC Color"
	set desc = "Возвращает цвет OOC по умолчанию."
	set category = "Preferences.OOC"

	if(!holder || check_rights_for(src, R_ADMIN))
		if(!is_content_unlocked())
			return

		prefs.ooccolor = initial(prefs.ooccolor)
		prefs.save_pref_var("ooccolor")

//Checks admin notice
/client/verb/admin_notice()
	set name = "Adminnotice"
	set category = "Admin"
	set desc ="Проверьте уведомление администратора, если оно было установлено."

	if(GLOB.admin_notice)
		to_chat(src, "<span class='boldnotice'>Admin Notice:</span>\n \t [GLOB.admin_notice]")
	else
		to_chat(src, "<span class='notice'>There are no admin notices at the moment.</span>")


/client/verb/motd()
	set name = "MOTD"
	set category = "OOC"
	set desc ="Проверьте сообщение дня"

	var/motd = global.config.motd
	if(motd)
		to_chat(src, "<div class=\"motd\">[motd]</div>", handle_whitespace=FALSE)
	else
		to_chat(src, "<span class='notice'>The Message of the Day has not been set.</span>")

/client/proc/self_notes()
	set name = "View Admin Remarks"
	set category = "OOC"
	set desc = "Просмотр заметок, которые администраторы написали о вас"

	if(!CONFIG_GET(flag/see_own_notes))
		to_chat(usr, "<span class='notice'>Sorry, that function is not enabled on this server.</span>")
		return

	browse_messages(null, usr.ckey, null, TRUE)

/client/proc/self_playtime()
	set name = "View tracked playtime"
	set category = "OOC"
	set desc = "Просмотр количества игрового времени для ролей, отслеживаемых сервером."

	if(!CONFIG_GET(flag/use_exp_tracking))
		to_chat(usr, "<span class='notice'>Sorry, tracking is currently disabled.</span>")
		return

	new /datum/job_report_menu(src, usr)

/client/proc/ignore_key(client)
	var/client/C = client
	if(C.key in prefs.ignoring)
		prefs.ignoring -= C.key
	else
		prefs.ignoring |= C.key
	to_chat(src, "You are [(C.key in prefs.ignoring) ? "now" : "no longer"] ignoring [C.key] on the OOC channel.")
	prefs.save_pref_var("ignoring")

/client/verb/select_ignore()
	set name = "Ignore"
	set category = "OOC"
	set desc ="Игнорировать сообщения игрока на канале OOC"


	var/see_ghost_names = isobserver(mob)
	var/list/choices = list()
	for(var/client/C in GLOB.clients)
		if(isobserver(C.mob) && see_ghost_names)
			choices["[C]"] = C //NONMODULARITY NOTE: Removes the ability to link CKEYs to Characters. Always reapply for privacy reasons.
		else
			choices[C] = C
	choices = sort_list(choices)
	var/selection = tgui_input_list(usr, "Выберите игрока!", "Игнорирование", choices)
	if(!selection || !(selection in choices))
		return
	selection = choices[selection]
	if(selection == src)
		to_chat(src, "You can't ignore yourself.")
		return
	ignore_key(selection)

/client/proc/show_previous_roundend_report()
	set name = "Your Last Round"
	set category = "OOC"
	set desc = "Просмотрите последний отчет об окончании раунда, который вы видели"

	SSticker.show_roundend_report(src, report_type = PERSONAL_LAST_ROUND)

/client/proc/show_servers_last_roundend_report()
	set name = "Server's Last Round"
	set category = "OOC"
	set desc = "Посмотреть отчет об окончании последнего раунда с этого сервера"

	SSticker.show_roundend_report(src, report_type = SERVER_LAST_ROUND)

/// Сколько раз подряд уточнять положение сплиттера. Каждая итерация - это winget,
/// то есть ожидание ответа скина клиента. По прод-логам сходимость почти всегда
/// наступает за нулевую или первую итерацию, а недосошедшийся сплиттер - это лишь
/// пара лишних пикселей у карты, за которые не стоит держать клиента на линии.
#define FIT_VIEWPORT_MAX_CORRECTIONS 3
/// Через сколько после запроса подгонять вьюпорт: на логине и при смене вида окно
/// клиента ещё перестраивается, а winget в этот момент ждёт дольше всего.
#define FIT_VIEWPORT_DELAY (1 SECONDS)

/**
 * Одна подгонка вьюпорта на клиента.
 *
 * Логин, смена вида и полноэкранный режим просили подгонку каждый своим таймером: на
 * входе в игру два-три прохода шли одновременно (по прод-логам - парные winget
 * mapwindow.size в одном тике) и тянули сплиттер друг у друга. Здесь запросы
 * склеиваются в один таймер, а запрос во время идущей подгонки откладывается до её конца.
 */
/datum/viewport_fit_queue
	var/client/owner
	var/timer_id
	var/running = FALSE
	var/requested_while_running = FALSE

/datum/viewport_fit_queue/New(client/owner)
	src.owner = owner

/datum/viewport_fit_queue/Destroy()
	deltimer(timer_id)
	timer_id = null
	owner = null
	return ..()

/datum/viewport_fit_queue/proc/request()
	if(running)
		requested_while_running = TRUE
		return
	timer_id = addtimer(CALLBACK(src, PROC_REF(run_fit)), FIT_VIEWPORT_DELAY, TIMER_UNIQUE | TIMER_STOPPABLE)

/datum/viewport_fit_queue/proc/run_fit()
	if(running)
		requested_while_running = TRUE
		return
	// Подгонка читает размеры в момент запуска, так что отложенный запрос ею уже исполнен.
	deltimer(timer_id)
	timer_id = null
	running = TRUE
	fit()
	running = FALSE
	if(requested_while_running && !QDELETED(src))
		requested_while_running = FALSE
		request()

/datum/viewport_fit_queue/proc/fit()
	owner?.do_fit_viewport()

/client/proc/get_viewport_fit_queue()
	if(!viewport_fit_queue)
		viewport_fit_queue = new(src)
	return viewport_fit_queue

/client/proc/queue_fit_viewport()
	var/datum/viewport_fit_queue/queue = get_viewport_fit_queue()
	queue.request()

/client/verb/fit_viewport()
	set name = "Fit Viewport"
	set category = "OOC"
	set desc = "Установите ширину окна карты в соответствии с окном просмотра."

	var/datum/viewport_fit_queue/queue = get_viewport_fit_queue()
	queue.run_fit()

/client/proc/do_fit_viewport()
	// Fetch aspect ratio
	var/view_size = getviewsize(view)
	var/aspect_ratio = view_size[1] / view_size[2]

	// Calculate desired pixel width using window size and aspect ratio
	var/list/sizes = params2list(tracked_winget(src, "mainwindow.split;mapwindow", "size"))

	if(!sizes["mapwindow.size"])
		return

	var/list/map_size = splittext(sizes["mapwindow.size"], "x")

	if(length(map_size) != 2)
		return

	var/height = text2num(map_size[2])
	if(height <= 0)
		return
	var/desired_width = round(height * aspect_ratio)
	if (text2num(map_size[1]) == desired_width)
		// Nothing to do
		return

	if(!sizes["mainwindow.split.size"])
		return
	var/split_size = splittext(sizes["mainwindow.split.size"], "x")
	if(length(split_size) != 2)
		return
	var/split_width = text2num(split_size[1])
	if(split_width <= 300)
		return

	// Avoid auto-resizing the statpanel and chat into nothing.
	desired_width = min(desired_width, split_width - 300)
	if(desired_width <= 0)
		return

	// Calculate and apply a best estimate
	// +4 pixels are for the width of the splitter's handle
	var/pct = 100 * (desired_width + 4) / split_width
	winset(src, "mainwindow.split", "splitter=[pct]")

	// Apply an ever-lowering offset until we finish or fail
	var/delta
	for(var/safety in 1 to FIT_VIEWPORT_MAX_CORRECTIONS)
		var/after_size = tracked_winget(src, "mapwindow", "size")
		map_size = splittext(after_size, "x")
		if(length(map_size) != 2)
			return
		var/got_width = text2num(map_size[1])

		if (got_width == desired_width)
			// success
			return
		else if (isnull(delta))
			// calculate a probable delta value based on the difference
			delta = 100 * (desired_width - got_width) / split_width
		else if ((delta > 0 && got_width > desired_width) || (delta < 0 && got_width < desired_width))
			// if we overshot, halve the delta and reverse direction
			delta = -delta/2

		pct += delta
		winset(src, "mainwindow.split", "splitter=[pct]")

#undef FIT_VIEWPORT_MAX_CORRECTIONS
#undef FIT_VIEWPORT_DELAY

/client/verb/fix_stat_panel()
	set name = "Fix Stat Panel"
	set hidden = TRUE

	acquire_dpi()
	normalize_ui_layout()
	fit_viewport()
	init_verbs()

/client/verb/fix_ui_layout()
	set name = "Fix UI Layout"
	set category = "OOC"
	set desc = "Сбрасывает разделители и расположение панелей для корректного отображения при высоком DPI."

	acquire_dpi()
	normalize_ui_layout()
	fit_viewport()
	to_chat(src, span_notice("UI layout has been reset to safe defaults."))

/client/verb/who_visibility()
	set name = "Toggle Ckey Visibility"
	set category = "OOC"
	set desc = "Переключение отображения вашего ckey в списке игроков."

	if(!prefs)
		return

	prefs.show_in_who = !prefs.show_in_who
	prefs.save_pref_var("show_in_who")

	SSwho.who.update_data()

	if(prefs.show_in_who)
		to_chat(src, span_notice("Ваш ckey теперь виден в списке игроков."))
	else
		to_chat(src, span_notice("Ваш ckey теперь скрыт из списка игроков."))
