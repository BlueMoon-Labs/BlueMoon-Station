#define NUKESCALINGMODIFIER 1

GLOBAL_LIST_INIT(possible_uplinker_IDs, list("Alfa","Bravo","Charlie","Delta","Echo","Foxtrot","Zero", "Niner"))

/obj/machinery/computer/telecrystals
	name = "\improper Credit assignment station"
	desc = "Устройство, используемое для управления телекристаллами во время групповых операций. Не стоит смотреть именно на это..."
	icon_state = "tcstation"
	icon_keyboard = "tcstation_key"
	icon_screen = "syndie"
	clockwork = TRUE //it'd look weird, at least if ratvar ever got there
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF

	light_color = LIGHT_COLOR_RED

/////////////////////////////////////////////
/obj/machinery/computer/telecrystals/uplinker
	name = "\improper Credit upload/receive station"
	desc = "Устройство для распределения кредитов во время групповых операций. Для использования просто вставьте свой аплинк. После установки аплинка \
			вы сможете переводить кредиты в общий фонд группы через консоль или получать дополнительные кредиты от своего лейтенанта."
	var/obj/item/uplinkholder = null
	var/obj/machinery/computer/telecrystals/boss/linkedboss = null

/obj/machinery/computer/telecrystals/uplinker/Initialize(mapload)
	. = ..()

	var/ID = pick_n_take(GLOB.possible_uplinker_IDs)
	if(!ID)
		ID = rand(1,999)
	name = "[name] [ID]"

/obj/machinery/computer/telecrystals/uplinker/attackby(obj/item/I, mob/user, params)
	if(uplinkholder)
		to_chat(user, "<span class='notice'>[src] already has an uplink in it.</span>")
		return
	var/datum/component/uplink/hidden_uplink = I.GetComponent(/datum/component/uplink)
	if(hidden_uplink)
		if(!user.transferItemToLoc(I, src))
			return
		uplinkholder = I
		I.add_fingerprint(user)
		update_icon()
		updateUsrDialog()
	else
		to_chat(user, "<span class='notice'>[I] doesn't appear to be an uplink...</span>")

/obj/machinery/computer/telecrystals/uplinker/update_overlays()
	. = ..()
	if(uplinkholder)
		add_overlay("[initial(icon_state)]-closed")

/obj/machinery/computer/telecrystals/uplinker/proc/ejectuplink()
	if(uplinkholder)
		uplinkholder.forceMove(drop_location())
		uplinkholder = null
		update_icon()

/obj/machinery/computer/telecrystals/uplinker/proc/donateTC(amt, addLog = 1)
	if(uplinkholder && linkedboss)
		var/datum/component/uplink/hidden_uplink = uplinkholder.GetComponent(/datum/component/uplink)
		if(amt < 0)
			linkedboss.storedcrystals += hidden_uplink.telecrystals
			if(addLog)
				linkedboss.logTransfer("[src] donated [hidden_uplink.telecrystals] credits to [linkedboss].")
			hidden_uplink.telecrystals = 0
		else if(amt <= hidden_uplink.telecrystals)
			hidden_uplink.telecrystals -= amt
			linkedboss.storedcrystals += amt
			if(addLog)
				linkedboss.logTransfer("[src] donated [amt] credits to [linkedboss].")

/obj/machinery/computer/telecrystals/uplinker/proc/giveTC(amt, addLog = 1)
	if(uplinkholder && linkedboss)
		var/datum/component/uplink/hidden_uplink = uplinkholder.GetComponent(/datum/component/uplink)
		if(amt < 0)
			hidden_uplink.telecrystals += linkedboss.storedcrystals
			if(addLog)
				linkedboss.logTransfer("[src] received [linkedboss.storedcrystals] credits from [linkedboss].")
			linkedboss.storedcrystals = 0
		else if(amt <= linkedboss.storedcrystals)
			hidden_uplink.telecrystals += amt
			linkedboss.storedcrystals -= amt
			if(addLog)
				linkedboss.logTransfer("[src] received [amt] credits from [linkedboss].")

///////

/obj/machinery/computer/telecrystals/uplinker/ui_interact(mob/user, datum/tgui/ui)
	open_simple_menu(user, ui, name)

/obj/machinery/computer/telecrystals/uplinker/ui_data(mob/user)
	var/datum/component/uplink/uplink = uplinkholder?.GetComponent(/datum/component/uplink)
	return list("sections" = list(tgui_menu_section("Передача телекристаллов", list(
		tgui_menu_row("Общий резерв", linkedboss ? "[linkedboss.storedcrystals] ТК" : "Нет связи с управляющей консолью"),
		tgui_menu_row("Аплинк", uplink ? "[uplink.telecrystals] ТК" : "Не установлен", list(tgui_menu_button("Извлечь", "eject", disabled = !uplinkholder))),
		tgui_menu_row("Передать в резерв", null, list(
			tgui_menu_button("1 ТК", "donate", list("amount" = 1), !uplink || !linkedboss),
			tgui_menu_button("5 ТК", "donate", list("amount" = 5), !uplink || !linkedboss),
			tgui_menu_button("Все", "donate", list("amount" = -1), !uplink || !linkedboss)
		))
	))))

/obj/machinery/computer/telecrystals/uplinker/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	if(!can_interact(usr) || !usr.canUseTopic(src))
		return
	if(action == "donate" && (params["amount"] in list(1, 5, -1)))
		if(!QDELETED(linkedboss) && uplinkholder?.GetComponent(/datum/component/uplink))
			donateTC(params["amount"])
	if(action == "eject")
		ejectuplink()
	return TRUE


/////////////////////////////////////////
/obj/machinery/computer/telecrystals/boss
	name = "team credit management console"
	desc = "Устройство, используемое для управления кредитами во время групповых операций. Чтобы использовать, просто инициализируйте машину, просканировав близлежащие станции аплинк. \
	После подключения консолей вы сможете распределять среди оперативников любые кредиты: как пожертвованные агентами, так и выделенные отряду \
	в зависимости от рейтинга опасности миссии."
	icon_state = "computer"
	icon_screen = "tcboss"
	icon_keyboard = "syndie_key"
	var/virgin = 1
	var/scanrange = 10
	var/storedcrystals = 0
	var/list/TCstations = list()
	var/list/transferlog = list()

/obj/machinery/computer/telecrystals/boss/proc/logTransfer(logmessage)
	transferlog += ("<b>[STATION_TIME_TIMESTAMP("hh:mm:ss", world.time)]</b> [logmessage]")

/obj/machinery/computer/telecrystals/boss/proc/scanUplinkers()
	for(var/obj/machinery/computer/telecrystals/uplinker/A in urange(scanrange, src.loc))
		if(!A.linkedboss)
			TCstations += A
			A.linkedboss = src
	if(virgin)
		getDangerous()
		virgin = 0

/obj/machinery/computer/telecrystals/boss/proc/getDangerous()//This scales the TC assigned with the round population.
	var/list/nukeops = get_antag_minds(/datum/antagonist/nukeop)
	var/danger = GLOB.joined_player_list.len - nukeops.len
	danger = CEILING(danger, 10)
	scaleTC(danger)

/obj/machinery/computer/telecrystals/boss/proc/scaleTC(amt)//Its own proc, since it'll probably need a lot of tweaks for balance, use a fancier algorhithm, etc.
	storedcrystals += amt * NUKESCALINGMODIFIER

/////////

/obj/machinery/computer/telecrystals/boss/ui_interact(mob/user, datum/tgui/ui)
	open_simple_menu(user, ui, name)

/obj/machinery/computer/telecrystals/boss/ui_data(mob/user)
	var/list/rows = list(tgui_menu_row("Общий резерв", "[storedcrystals] ТК", list(tgui_menu_button("Найти станции", "scan"), tgui_menu_button("Распределить поровну", "distrib", disabled = !length(TCstations) || !storedcrystals))))
	for(var/obj/machinery/computer/telecrystals/uplinker/station as anything in TCstations)
		if(QDELETED(station) || station.linkedboss != src)
			continue
		var/datum/component/uplink/uplink = station.uplinkholder?.GetComponent(/datum/component/uplink)
		var/list/buttons = list()
		for(var/amount in list(1, 5, 10, -1))
			buttons += list(tgui_menu_button(amount == -1 ? "Все" : "[amount] ТК", "give", list("target" = REF(station), "amount" = amount), !uplink || !storedcrystals))
		rows += list(tgui_menu_row(station.name, uplink ? "[uplink.telecrystals] ТК" : "Аплинк не установлен", buttons))
	var/list/log_rows = list()
	for(var/entry in transferlog)
		log_rows += list(tgui_menu_row("", html_decode(strip_html(entry, 0))))
	return list("sections" = list(tgui_menu_section("Управление резервом", rows), tgui_menu_section("Журнал переводов", log_rows)))

/obj/machinery/computer/telecrystals/boss/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	if(!can_interact(usr) || !usr.canUseTopic(src))
		return

	if(action == "scan")
		scanUplinkers()

	if(action == "give" && (params["amount"] in list(1, 5, 10, -1)))
		var/tcamt = params["amount"]
		if(TCstations.len) // sanity
			var/obj/machinery/computer/telecrystals/uplinker/A = locate(params["target"]) in TCstations
			if(!QDELETED(A) && A.linkedboss == src && A.uplinkholder?.GetComponent(/datum/component/uplink))
				A.giveTC(tcamt)

	if(action == "distrib")
		var/sanity = 0
		while(storedcrystals && sanity < 100)
			for(var/obj/machinery/computer/telecrystals/uplinker/A in TCstations)
				if(!QDELETED(A) && A.linkedboss == src && A.uplinkholder?.GetComponent(/datum/component/uplink))
					A.giveTC(1,0)
			sanity++
		logTransfer("[src] evenly distributed credits.")

	return TRUE

#undef NUKESCALINGMODIFIER
