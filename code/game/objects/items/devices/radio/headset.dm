// Used for translating channels to tokens on examination
GLOBAL_LIST_INIT(channel_tokens, list(
	RADIO_CHANNEL_COMMON = RADIO_KEY_COMMON,
	RADIO_CHANNEL_SCIENCE = RADIO_TOKEN_SCIENCE,
	RADIO_CHANNEL_COMMAND = RADIO_TOKEN_COMMAND,
	RADIO_CHANNEL_MEDICAL = RADIO_TOKEN_MEDICAL,
	RADIO_CHANNEL_ENGINEERING = RADIO_TOKEN_ENGINEERING,
	RADIO_CHANNEL_SECURITY = RADIO_TOKEN_SECURITY,
	RADIO_CHANNEL_LAW = RADIO_TOKEN_LAW,
	RADIO_CHANNEL_CENTCOM = RADIO_TOKEN_CENTCOM,
	RADIO_CHANNEL_SYNDICATE = RADIO_TOKEN_SYNDICATE,
	RADIO_CHANNEL_DS1 = RADIO_TOKEN_DS1,
	RADIO_CHANNEL_DS2 = RADIO_TOKEN_DS2,
	RADIO_CHANNEL_TARKOFF = RADIO_TOKEN_TARKOFF,
	RADIO_CHANNEL_PIRATE = RADIO_TOKEN_PIRATE,
	RADIO_CHANNEL_INTEQ = RADIO_TOKEN_INTEQ,
	RADIO_CHANNEL_SUPPLY = RADIO_TOKEN_SUPPLY,
	RADIO_CHANNEL_SERVICE = RADIO_TOKEN_SERVICE,
	RADIO_CHANNEL_HOTEL = RADIO_TOKEN_HOTEL, //SPLURT EDIT ADDITION
	MODE_BINARY = MODE_TOKEN_BINARY,
	RADIO_CHANNEL_AI_PRIVATE = RADIO_TOKEN_AI_PRIVATE
))

/obj/item/radio/headset
	name = "radio headset"
	desc = "Современное модульное переговорное устройство, надеваемое на голову. Поддерживает установку ключей шифрования."
	icon_state = "headset"
	item_state = "headset"
	custom_materials = list(/datum/material/iron=75)
	subspace_transmission = TRUE
	canhear_range = 0 // can't hear headsets from very far away

	slot_flags = ITEM_SLOT_EARS
	dog_fashion = null

	// headset is too small to display overlays
	overlay_speaker_idle = null
	overlay_speaker_active = null
	overlay_mic_idle = null
	overlay_mic_active = null

	var/obj/item/encryptionkey/keyslot2 = null
	var/bowman = FALSE
	var/list/amplified_frequencies

/obj/item/radio/headset/suicide_act(mob/living/carbon/user)
	user.visible_message("<span class='suicide'>[user] begins putting \the [src]'s antenna up [user.ru_ego()] nose! It looks like [user.ru_who()] trying to give себя cancer!</span>")
	return TOXLOSS

/obj/item/radio/headset/examine(mob/user)
	. = ..()

	if(item_flags & IN_INVENTORY && loc == user)
		// construction of frequency description
		var/list/avail_chans = list("Use [RADIO_KEY_COMMON] for the currently tuned frequency")
		if(translate_binary)
			avail_chans += "use [MODE_TOKEN_BINARY] for [MODE_BINARY]"
		if(length(channels))
			for(var/i in 1 to length(channels))
				if(i == 1)
					avail_chans += "use [MODE_TOKEN_DEPARTMENT] or [GLOB.channel_tokens[channels[i]]] for [lowertext(channels[i])]"
				else
					avail_chans += "use [GLOB.channel_tokens[channels[i]]] for [lowertext(channels[i])]"
		. += "<span class='notice'>A small screen on the headset displays the following available frequencies:\n[english_list(avail_chans)]."

		if(command)
			. += "<span class='info'>CtrlShift-click to toggle the high-volume mode.</span>"
	else
		. += "<span class='notice'>A small screen on the headset flashes, it's too small to read without holding or wearing the headset.</span>"

/obj/item/radio/headset/ComponentInitialize()
	. = ..()
	if (bowman)
		AddComponent(/datum/component/wearertargeting/earprotection, list(ITEM_SLOT_EARS_LEFT, ITEM_SLOT_EARS_RIGHT))

/obj/item/radio/headset/Initialize(mapload)
	. = ..()
	recalculateChannels()

/obj/item/radio/headset/Destroy()
	QDEL_NULL(keyslot2)
	amplified_frequencies = null
	return ..()

/obj/item/radio/headset/ui_data(mob/user)
	. = ..()
	.["amplifiedFrequency"] = (frequency in amplified_frequencies)
	var/list/amplified_channels = list()
	if(amplified_frequencies)
		for(var/channel in channels)
			if(GLOB.radiochannels[channel] in amplified_frequencies)
				amplified_channels[channel] = TRUE
	.["amplifiedChannels"] = amplified_channels

/obj/item/radio/headset/proc/toggle_receive_amplification(list/params)
	var/target_frequency = frequency
	var/channel = params["channel"]
	if(!isnull(channel))
		if(!istext(channel) || !(channel in channels))
			return
		target_frequency = GLOB.radiochannels[channel]
	else if(params["frequency"] != frequency)
		return
	if(!target_frequency)
		return
	if(target_frequency in amplified_frequencies)
		LAZYREMOVE(amplified_frequencies, target_frequency)
	else
		LAZYADD(amplified_frequencies, target_frequency)
	return TRUE

/obj/item/radio/headset/proc/amplify_department_channel()
	if(!length(channels))
		return
	// Первый канал ключа используется для связи со своим отделом через :р.
	var/department_frequency = GLOB.radiochannels[channels[1]]
	if(department_frequency)
		LAZYOR(amplified_frequencies, department_frequency)

/obj/item/radio/headset/talk_into(mob/living/M, message, channel, list/spans,datum/language/language)
	if (!listening)
		return ITALICS | REDUCE_RANGE
	if (!language || !initial(language.visual_language))
		return ..()

/obj/item/radio/headset/can_receive(freq, level, AIuser)
	if(ishuman(src.loc))
		var/mob/living/carbon/human/H = src.loc
		if(H.ears == src)
			return ..(freq, level)
		//skyrat edit
		else if(H.ears_extra == src)
			return ..(freq, level)
		//
	else if(AIuser)
		return ..(freq, level)
	return FALSE

/obj/item/radio/headset/MouseDrop(mob/over, src_location, over_location)
	var/mob/headset_user = usr
	if((headset_user == over) && headset_user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK))
		return attack_self(headset_user)
	return ..()

/obj/item/radio/headset/syndicate //disguised to look like a normal headset for stealth ops

/obj/item/radio/headset/syndicate/alt //undisguised bowman with flash protection
	name = "Syndicate Headset"
	desc = "Боевые наушники Синдиката, способные прослушивать рацию всех ближайших используемых диапазонов. Защищает уши от громких звуков."
	icon_state = "syndie_headset"
	item_state = "syndie_headset"
	bowman = TRUE

/obj/item/radio/headset/syndicate/alt/leader
	name = "Team Leader Syndicate Headset"
	command = TRUE

/obj/item/radio/headset/syndicate/Initialize(mapload)
	. = ..()
	make_syndie()

/obj/item/radio/headset/pirate

/obj/item/radio/headset/pirate/Initialize(mapload)
	. = ..()
	make_pirate()

/obj/item/radio/headset/inteq //disguised to look like a normal headset for stealth ops

/obj/item/radio/headset/inteq/alt //undisguised bowman with flash protection
	name = "InteQ Headset"
	desc = "Боевые наушники InteQ, способные прослушивать рацию всех ближайших используемых диапазонов. Защищает уши от громких звуков."
	icon_state = "inteq_headset_alt"
	item_state = "inteq_headset_alt"
	//freqlock = TRUE
	bowman = TRUE
	icon = 'modular_bluemoon/kovac_shitcode/icons/solfed/obj_sol_head.dmi'
	//mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/solfed/mob_sol_head.dmi'
	radiosound = 'modular_bluemoon/kovac_shitcode/sound/radio.ogg'

/obj/item/radio/headset/inteq/alt/leader
	name = "Team Leader InteQ Headset"
	command = TRUE

/obj/item/radio/headset/inteq/Initialize(mapload)
	. = ..()
	make_inteq()

/obj/item/radio/headset/binary

/obj/item/radio/headset/binary/Initialize(mapload)
	. = ..()
	qdel(keyslot)
	keyslot = new /obj/item/encryptionkey/binary
	recalculateChannels()

/obj/item/radio/headset/headset_prisoner
	name = "prison radio headset"
	desc = "Современное модульное переговорное устройство, надеваемое на голову. Поддерживает установку ключей шифрования. Похоже, его модифицировали, отключив передачу."
	icon_state = "prisoner_headset"
	prison_radio = TRUE

/obj/item/radio/headset/headset_sec
	name = "security radio headset"
	desc = "Это используется вашей элитной службой безопасности."
	icon_state = "sec_headset"
	keyslot = new /obj/item/encryptionkey/headset_sec


/obj/item/radio/headset/headset_sec/alt
	name = "security bowman headset"
	desc = "Это используется вашей элитной службой безопасности. Защищает уши от светошумовых гранат."
	icon_state = "sec_headset_alt"
	item_state = "sec_headset_alt"
	bowman = TRUE

/obj/item/radio/headset/headset_law
	name = "law radio headset"
	desc = "Этим пользуется ваш местный дешёвый адвокат."
	icon = 'modular_bluemoon/icons/obj/radio.dmi'
	icon_state = "law_headset"
	keyslot = new /obj/item/encryptionkey/headset_law

/obj/item/radio/headset/headset_law/equipped(mob/user, slot)
	..()
	if((slot == ITEM_SLOT_EARS_LEFT) || (slot == ITEM_SLOT_EARS_RIGHT))
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator/additional/law
	else
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator

/obj/item/radio/headset/headset_eng
	name = "engineering radio headset"
	desc = "Когда инженеры хотят пообщаться как девчонки."
	icon_state = "eng_headset"
	keyslot = new /obj/item/encryptionkey/headset_eng

/obj/item/radio/headset/headset_med
	name = "medical radio headset"
	desc = "Гарнитура для обученного персонала медотсека."
	icon_state = "med_headset"
	keyslot = new /obj/item/encryptionkey/headset_med

/obj/item/radio/headset/headset_sci
	name = "science radio headset"
	desc = "Научная гарнитура. Как обычно."
	icon_state = "sci_headset"
	keyslot = new /obj/item/encryptionkey/headset_sci

/obj/item/radio/headset/headset_medsci
	name = "medical research radio headset"
	desc = "Гарнитура, ставшая результатом слияния медицины и науки."
	icon_state = "medsci_headset"
	keyslot = new /obj/item/encryptionkey/headset_medsci

/obj/item/radio/headset/headset_com
	name = "command radio headset"
	desc = "Гарнитура с командным каналом.\nДля доступа к командному каналу используйте :c."
	icon_state = "com_headset"
	keyslot = new /obj/item/encryptionkey/headset_com

/obj/item/radio/headset/heads
	command = TRUE

/obj/item/radio/headset/heads/captain
	name = "\proper the captain's headset"
	desc = "Гарнитура короля."
	icon_state = "com_headset"
	keyslot = new /obj/item/encryptionkey/heads/captain

/obj/item/radio/headset/heads/captain/equipped(mob/user, slot)
	..()
	if((slot == ITEM_SLOT_EARS_LEFT) || (slot == ITEM_SLOT_EARS_RIGHT))
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator/additional/cap
	else
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator



/obj/item/radio/headset/heads/captain/alt
	name = "\proper the captain's bowman headset"
	desc = "Гарнитура босса. Защищает уши от светошумовых гранат."
	icon_state = "com_headset_alt"
	item_state = "com_headset_alt"
	bowman = TRUE

/obj/item/radio/headset/heads/rd
	name = "\proper the research director's headset"
	desc = "Гарнитура человека, который заставляет общество двигаться к технологической сингулярности."
	icon_state = "com_headset"
	keyslot = new /obj/item/encryptionkey/heads/rd

/obj/item/radio/headset/heads/rd/equipped(mob/user, slot)
	..()
	if((slot == ITEM_SLOT_EARS_LEFT) || (slot == ITEM_SLOT_EARS_RIGHT))
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator/additional/rd
	else
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator

/obj/item/radio/headset/heads/hos
	name = "\proper the head of security's headset"
	desc = "Гарнитура человека, отвечающего за порядок и охрану станции."
	icon_state = "com_headset"
	keyslot = new /obj/item/encryptionkey/heads/hos

/obj/item/radio/headset/heads/hos/equipped(mob/user, slot)
	..()
	if((slot == ITEM_SLOT_EARS_LEFT) || (slot == ITEM_SLOT_EARS_RIGHT))
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator/additional/law
	else
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator

/obj/item/radio/headset/heads/hos/alt
	name = "\proper the head of security's bowman headset"
	desc = "Гарнитура человека, отвечающего за порядок и охрану станции. Защищает уши от светошумовых гранат."
	icon_state = "com_headset_alt"
	item_state = "com_headset_alt"
	bowman = TRUE

/obj/item/radio/headset/heads/ce
	name = "\proper the chief engineer's headset"
	desc = "Гарнитура парня, отвечающего за поддержание электропитания и исправности станции."
	icon_state = "com_headset"
	keyslot = new /obj/item/encryptionkey/heads/ce

/obj/item/radio/headset/heads/ce/equipped(mob/user, slot)
	..()
	if((slot == ITEM_SLOT_EARS_LEFT) || (slot == ITEM_SLOT_EARS_RIGHT))
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator/additional/ce
	else
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator

/obj/item/radio/headset/heads/cmo
	name = "\proper the chief medical officer's headset"
	desc = "Гарнитура высококвалифицированного главного врача."
	icon_state = "com_headset"
	keyslot = new /obj/item/encryptionkey/heads/cmo

/obj/item/radio/headset/heads/cmo/equipped(mob/user, slot)
	..()
	if((slot == ITEM_SLOT_EARS_LEFT) || (slot == ITEM_SLOT_EARS_RIGHT))
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator/additional/cmo
	else
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator

/obj/item/radio/headset/heads/hop
	name = "\proper the head of personnel's headset"
	desc = "Гарнитура парня, который однажды станет капитаном."
	icon_state = "com_headset"
	keyslot = new /obj/item/encryptionkey/heads/hop

/obj/item/radio/headset/heads/qm
	name = "\proper the quartermaster's headset"
	desc = "Гарнитура короля (или королевы) делопроизводства."
	icon_state = "com_headset"
	keyslot = new /obj/item/encryptionkey/heads/qm

/obj/item/radio/headset/heads/qm/equipped(mob/user, slot)
	..()
	if((slot == ITEM_SLOT_EARS_LEFT) || (slot == ITEM_SLOT_EARS_RIGHT))
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator/additional/qm
	else
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator

/obj/item/radio/headset/headset_cargo
	name = "supply radio headset"
	desc = "Гарнитура, используемая квартирмейстером и его рабами."
	icon_state = "cargo_headset"
	keyslot = new /obj/item/encryptionkey/headset_cargo

/obj/item/radio/headset/headset_cargo/mining
	name = "mining radio headset"
	desc = "Гарнитура, используемая шахтерами."
	icon_state = "mine_headset"
	keyslot = new /obj/item/encryptionkey/headset_mining

/obj/item/radio/headset/headset_srv
	name = "service radio headset"
	desc = "Гарнитура обслуживающего персонала, которому поручено поддерживать станцию сытой, счастливой и чистой."
	icon_state = "srv_headset"
	keyslot = new /obj/item/encryptionkey/headset_service

/obj/item/radio/headset/headset_clown
	name = "clown's headset"
	desc = "Гарнитура для клоуна. Наконец-то. Мегафон, который не отнимешь."
	icon_state = "srv_headset"
	keyslot = new /obj/item/encryptionkey/headset_service
	command = TRUE
	commandspan = SPAN_CLOWN

/obj/item/radio/headset/headset_clown/equipped(mob/user, slot)
	..()
	if((slot == ITEM_SLOT_EARS_LEFT) || (slot == ITEM_SLOT_EARS_RIGHT))
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator/additional/clown
	else
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator

/obj/item/radio/headset/headset_cent
	name = "\improper CentCom headset"
	desc = "Гарнитура, используемая высшими эшелонами НаноТрейзен."
	icon_state = "cent_headset"
	command = TRUE
	keyslot = new /obj/item/encryptionkey/headset_com
	keyslot2 = new /obj/item/encryptionkey/headset_cent

/obj/item/radio/headset/headset_cent/empty
	keyslot = null
	keyslot2 = null

/obj/item/radio/headset/headset_cent/commander
	keyslot = new /obj/item/encryptionkey/heads/captain

/obj/item/radio/headset/headset_cent/alt
	name = "\improper CentCom bowman headset"
	desc = "Гарнитура специально для сотрудников служб экстренной помощи. Защищает уши от светошумовых гранат."
	icon_state = "cent_headset_alt"
	item_state = "cent_headset_alt"
	bowman = TRUE

/obj/item/radio/headset/headset_cent/ntr //BLUEMOON add
	name = "\proper the NanoTrasen Representative headset"
	desc = "Гарнитура ведущего судьи станции."
	icon_state = "ntr_headset"
	keyslot = new /obj/item/encryptionkey/headset_ntr
	command = TRUE

/obj/item/radio/headset/headset_cent/ntr/equipped(mob/user, slot)
	..()
	if((slot == ITEM_SLOT_EARS_LEFT) || (slot == ITEM_SLOT_EARS_RIGHT))
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator/additional/law
	else
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator

/obj/item/radio/headset/headset_cent/ntr/alt //BLUEMOON add
	name = "\improper the NanoTrasen Representative bowman headset"
	desc = "Гарнитура специально для сотрудников служб экстренной помощи. Защищает уши от светошумовых гранат."
	icon_state = "ntr_headset_alt"
	item_state = "ntr_headset_alt"
	bowman = TRUE
	command = TRUE

/obj/item/radio/headset/headset_cent/ntr/alt/equipped(mob/user, slot)
	..()
	if((slot == ITEM_SLOT_EARS_LEFT) || (slot == ITEM_SLOT_EARS_RIGHT))
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator/additional/law
	else
		user.typing_indicator_state = /obj/effect/overlay/typing_indicator

/obj/item/radio/headset/silicon/pai
	name = "\proper mini Integrated Subspace Transceiver "
	subspace_transmission = FALSE

/obj/item/radio/headset/silicon/pai/emp_act(severity)
	. = ..()
	return EMP_PROTECT_SELF

/obj/item/radio/headset/silicon/pai/inteq
	name = "\proper mini InteQ Subspace Transceiver"

/obj/item/radio/headset/silicon/pai/inteq/Initialize(mapload)
	. = ..()
	make_inteq()

/obj/item/radio/headset/silicon/ai
	name = "\proper Integrated Subspace Transceiver "
	keyslot2 = new /obj/item/encryptionkey/ai
	command = TRUE

/obj/item/radio/headset/silicon/can_receive(freq, level)
	return ..(freq, level, TRUE)

/obj/item/radio/headset/attackby(obj/item/W, mob/user, params)
	user.set_machine(src)
	if (istype(W,/obj/item/headsetupgrader))
		if (!bowman)
			to_chat(user,"<span class='notice'>You upgrade [src].</span>")
			bowmanize()
			qdel(W)
	if(W.tool_behaviour == TOOL_SCREWDRIVER)
		if(keyslot || keyslot2)
			clearChannelConnections()

			if(keyslot)
				user.put_in_hands(keyslot)
				keyslot = null
			if(keyslot2)
				user.put_in_hands(keyslot2)
				keyslot2 = null

			recalculateChannels()
			to_chat(user, "<span class='notice'>You pop out the encryption keys in the headset.</span>")

		else
			to_chat(user, "<span class='warning'>This headset doesn't have any unique encryption keys!  How useless...</span>")

	else if(istype(W, /obj/item/encryptionkey))
		if(keyslot && keyslot2)
			to_chat(user, "<span class='warning'>The headset can't hold another key!</span>")
			return

		if(!keyslot)
			if(!user.transferItemToLoc(W, src))
				return
			keyslot = W

		else
			if(!user.transferItemToLoc(W, src))
				return
			keyslot2 = W


		recalculateChannels()
	else
		return ..()


/obj/item/radio/headset/recalculateChannels()
	..()
	if(keyslot2)
		for(var/ch_name in keyslot2.channels)
			if(!(ch_name in src.channels))
				channels[ch_name] = keyslot2.channels[ch_name]

		if(keyslot2.translate_binary)
			translate_binary = TRUE
		if(keyslot2.syndie)
			syndie = TRUE
			if(!syndie_freq) //the first antagonist key decides which net the headset listens to
				syndie_freq = keyslot2.syndie_freq
		if (keyslot2.independent)
			independent = TRUE

	for(var/ch_name in channels)
		secure_radio_connections[ch_name] = add_radio(src, GLOB.radiochannels[ch_name])

/obj/item/radio/headset/CtrlShiftClick(mob/living/user)
	. = ..()
	if(!istype(user) || !Adjacent(user) || user.incapacitated())
		return
	if(command)
		use_command = !use_command
		user.balloon_alert(user, "Громкоговоритель [use_command ? "включен" : "выключен"]")
		return TRUE

/obj/item/radio/headset/proc/bowmanize()
	cut_overlays()
	var/icon/yeas = icon(icon,icon_state)
	icon_state = "antenna_alt"
	var/mutable_appearance/center = mutable_appearance(icon,"center_alt")
	center.color = yeas.GetPixel(15,18)
	var/mutable_appearance/centeralt = mutable_appearance(icon,"centeralt_alt")
	centeralt.color = yeas.GetPixel(14,22)
	var/mutable_appearance/centercenter = mutable_appearance(icon,"centercenter_alt")
	centercenter.color = yeas.GetPixel(13,19)
	var/mutable_appearance/centerpixel = mutable_appearance(icon,"centerpixel_alt")
	centerpixel.color = yeas.GetPixel(13,21)
	add_overlay(center)
	add_overlay(centeralt)
	add_overlay(centercenter)
	add_overlay(centerpixel)
	name = replacetext(name,"headset", "bowman headset")
	desc = "[desc] Защищает уши от светошумовых гранат."
	bowman = TRUE
	AddComponent(/datum/component/wearertargeting/earprotection, list(ITEM_SLOT_EARS_LEFT, ITEM_SLOT_EARS_RIGHT))
