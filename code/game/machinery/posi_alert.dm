/obj/machinery/posialert
	name = "automated positronic alert console"
	desc = "Консоль, которая будет сигнализировать, когда позитронная личность станет доступна для загрузки."
	icon = 'icons/obj/machines/terminals.dmi'
	icon_state = "posialert"
	var/inuse = FALSE
	var/online = TRUE

	var/obj/item/radio/radio
	var/radio_key = /obj/item/encryptionkey/headset_sci
	var/science_channel = RADIO_CHANNEL_SCIENCE
	/// Семь вариантов звука оповещения, чтобы консоль не надоедала одним и тем же писком.
	var/list/bleep_sounds = list(
		'sound/machines/posialert_bleep_1.ogg',
		'sound/machines/posialert_bleep_2.ogg',
		'sound/machines/posialert_bleep_3.ogg',
		'sound/machines/posialert_bleep_4.ogg',
		'sound/machines/posialert_bleep_5.ogg',
		'sound/machines/posialert_bleep_6.ogg',
		'sound/machines/posialert_bleep_7.ogg'
	)

/obj/machinery/posialert/Initialize(mapload, ndir, building)
	. = ..()
	radio = new(src)
	radio.keyslot = new radio_key
	radio.listening = 0
	radio.recalculateChannels()
	if(building)
		setDir(ndir)
		pixel_x = (dir & 3)? 0 : (dir == 4 ? -32 : 32)
		pixel_y = (dir & 3)? (dir ==1 ? -32 : 32) : 0


/obj/machinery/posialert/Destroy()
	QDEL_NULL(radio)
	return ..()

/obj/item/wallframe/posialert
	name = "automated positronic alert console frame"
	desc = "Используется для создания позитронных пультов оповещения, просто крепится к стене."
	icon_state = "newscaster"
	custom_materials = list(/datum/material/iron=14000, /datum/material/glass=8000)
	result_path = /obj/machinery/posialert

/obj/machinery/posialert/attack_hand(mob/living/user)
	online = !online
	to_chat(user, "<span class='warning'>You turn the posi-alert system [online ? "on" : "off"]!</span>")
	return

/obj/machinery/posialert/attack_ghost(mob/user)
	. = ..()
	if(!online)
		return
	if(inuse)
		return
	inuse = TRUE
	flick("posialertflash",src)
	var/alert_text = "There are positronic personalities available!"
	var/bold_alert = "<b>" + alert_text + "</b>"
	visible_message(bold_alert)
	radio.talk_into(src, bold_alert, science_channel)
	notify_roboticists(bold_alert)
	playsound(loc, pick(bleep_sounds), 50)
	addtimer(CALLBACK(src, PROC_REF(liftcooldown)), 300)

/// Отправляет жирное оповещение на ПДА всех робототехников через мессенджер.
/obj/machinery/posialert/proc/notify_roboticists(message)
	var/list/datum/computer_file/program/messenger/targets = list()
	for(var/obj/item/modular_computer/pda/pda_device in GLOB.PDAs)
		if(pda_device.hidden || pda_device.toff)
			continue
		if(pda_device.ownjob != "Roboticist")
			continue
		var/datum/computer_file/program/messenger/messenger = locate(/datum/computer_file/program/messenger) in pda_device.get_all_files()
		if(!messenger || messenger.invisible || !messenger.sending_and_receiving)
			continue
		targets += messenger
	if(!length(targets))
		return FALSE

	var/datum/signal/subspace/messaging/tablet_message/signal = new(src, list(
		"ref" = null,
		"message" = message,
		"targets" = targets,
		"rigged" = FALSE,
		"everyone" = FALSE,
		"photo" = null,
		"automated" = TRUE,
		"fakename" = "Posi-Alert",
		"fakejob" = "Автоматический монитор"
	))
	signal.data["done"] = FALSE
	signal.data["reject"] = FALSE
	signal.send_to_receivers()
	if(!signal.data["done"])
		signal.broadcast()
		signal.mark_done()
	return TRUE

/obj/machinery/posialert/proc/liftcooldown()
	inuse = FALSE
