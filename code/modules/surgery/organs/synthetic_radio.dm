/obj/item/organ/synthetic_radio
	name = "synthetic radio module"
	desc = "Модуль встроенной радиосистемы с панелью для ключей шифрования в голове синтетика."
	icon_state = "brain_implant"
	slot = ORGAN_SLOT_SYNTH_RADIO
	zone = BODY_ZONE_HEAD
	status = ORGAN_ROBOTIC
	organ_flags = ORGAN_SYNTHETIC
	w_class = WEIGHT_CLASS_TINY
	ru_name = "встроенный радиомодуль"
	decay_factor = 0.02

	var/obj/item/radio/internal/synthetic/radio
	var/emp_damage = 0

	var/datum/service_panel/radio/panel
	var/static/list/radio_events = list(
		COMSIG_CARBON_OUTFIT_EQUIPPED = PROC_REF(migrate_headset_keys),
		COMSIG_CARBON_RADIO_CAPABILITIES = PROC_REF(on_radio_query),
		COMSIG_CARBON_RADIO_TRANSMIT = PROC_REF(on_transmit),
		COMSIG_CARBON_RADIO_HEARD = PROC_REF(on_radio_heard),
		COMSIG_CARBON_POST_ORGAN_EMP = PROC_REF(on_chassis_emp),
	)

/datum/body_modification/organ_synthetic_radio
	item_type = /obj/item/organ/synthetic_radio
	group = list(
		"base" = /obj/item/organ/synthetic_radio,
		"label" = "Встроенное радио",
		"additional" = TRUE,
		"requires" = list(ORGAN_SLOT_POWER_CELL = /datum/organ_socket/item/cell),
		"options" = list(list(
			"id" = "stock",
			"label" = "Штатное",
			"cost" = 0,
		), list(
			"id" = "none",
			"label" = "Без радиомодуля",
			"cost" = 0,
			"remove" = TRUE,
		)),
	)
	option = list("id" = "radio", "label" = "Радиомодуль в голове", "cost" = 0, "path" = /obj/item/organ/synthetic_radio)

/obj/item/organ/synthetic_radio/on_life(seconds, times_fired)
	var/was_emped = !!(organ_flags & ORGAN_SYNTHETIC_EMP)
	var/before = damage
	. = ..()
	if(was_emped)
		emp_damage += damage - before

/obj/item/organ/synthetic_radio/Insert(mob/living/carbon/M, special = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(!. || QDELETED(src) || owner != M || !ishuman(M) || QDELETED(M))
		return
	var/mob/living/carbon/human/body = M
	radio = new /obj/item/radio/internal/synthetic(body)
	radio.organ = src
	RegisterSignal(radio, COMSIG_PARENT_QDELETING, PROC_REF(on_radio_removed))
	panel = new(body, slot)
	for(var/event in radio_events)
		RegisterSignal(body, event, radio_events[event])
	if(body.ears || body.ears_extra)
		migrate_headset_keys(body)
	else
		radio.recalculateChannels()

/obj/item/organ/synthetic_radio/Remove(special = FALSE)
	if(radio)
		qdel(radio)
	return ..()

/obj/item/organ/synthetic_radio/proc/on_radio_removed(obj/item/radio/internal/synthetic/old)
	SIGNAL_HANDLER
	if(old != radio)
		return
	QDEL_NULL(panel)
	if(owner)
		UnregisterSignal(owner, radio_events)
	radio = null
	old.organ = null
	var/mob/living/carbon/body = owner
	var/list/keys = old.keyslots
	old.keyslots = null
	for(var/obj/item/encryptionkey/key as anything in keys)
		if(!QDELETED(key) && key.loc == body)
			key.forceMove(get_turf(body))

/obj/item/organ/synthetic_radio/proc/on_radio_query(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(!QDELETED(src) && owner == body && !QDELETED(radio))
		return COMPONENT_RADIO_INSTALLED | (radio.translate_binary ? COMPONENT_RADIO_BINARY : NONE)

/obj/item/organ/synthetic_radio/proc/on_transmit(mob/living/carbon/body, message, channel, list/spans, datum/language/language)
	SIGNAL_HANDLER
	if(!QDELETED(src) && owner == body && !QDELETED(radio))
		radio.talk_into(body, message, channel, spans, language)
		return COMPONENT_RADIO_TRANSMITTED

/obj/item/organ/synthetic_radio/proc/on_radio_heard(mob/living/carbon/body, list/transmission)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != owner || QDELETED(radio) || !isrobotic(body) || !radio.has_interference())
		return
	transmission[RADIO_HEARD_TEXT] = radio.corrupt_message(transmission[RADIO_HEARD_TEXT])
	var/list/spans = transmission[RADIO_HEARD_SPANS]
	transmission[RADIO_HEARD_SPANS] = (spans ? spans.Copy() : list()) | SPAN_RADIO_STATIC

/obj/item/organ/synthetic_radio/proc/on_chassis_emp(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(!QDELETED(src) && body == owner && !QDELETED(radio) && isrobotic(body))
		to_chat(body, span_danger("ВНИМАНИЕ: радиопомехи! Встроенная радиосистема искажает сигнал."))

/obj/item/organ/synthetic_radio/proc/migrate_headset_keys(mob/living/carbon/human/H, datum/outfit/outfit, visuals_only, nested)
	SIGNAL_HANDLER
	if(nested || QDELETED(src) || QDELETED(radio) || H != owner)
		return
	for(var/obj/item/radio/headset/HS in list(H.ears, H.ears_extra))
		if(QDELETED(HS) || QDELETED(radio) || owner != H)
			continue
		// BLUEMOON ADD - громкоговоритель доступен только если он был у стартовой гарнитуры
		if(HS.command)
			radio.command = TRUE
			radio.commandspan = HS.commandspan
		if(HS.use_command)
			radio.use_command = TRUE
		for(var/obj/item/encryptionkey/K in list(HS.keyslot, HS.keyslot2))
			if(QDELETED(K))
				continue
			var/duplicate = FALSE
			for(var/obj/item/encryptionkey/existing in radio.keyslots)
				if(existing.type == K.type)
					duplicate = TRUE
					break
			if(duplicate)
				continue
			K.forceMove(H)
			if(QDELETED(radio) || owner != H || QDELETED(HS))
				return
			if(!QDELETED(K) && K.loc == H)
				radio.keyslots += K
		HS.keyslot = null
		HS.keyslot2 = null
		if(H.ears == HS)
			H.ears = null
		if(H.ears_extra == HS)
			H.ears_extra = null
		qdel(HS)
		H.update_inv_ears()
		H.update_inv_ears_extra()
	if(!QDELETED(radio))
		radio.recalculateChannels()

/datum/service_panel/radio
	label = "связи на голове"

/datum/service_panel/radio/describe_contents(list/lines)
	var/obj/item/organ/synthetic_radio/module = body.getorganslot(slot)
	var/obj/item/radio/internal/synthetic/radio = module?.radio
	if(QDELETED(radio))
		return
	if(length(radio.keyslots))
		var/list/key_names = list()
		for(var/obj/item/encryptionkey/K in radio.keyslots)
			var/list/tokens = list()
			for(var/ch in K.channels)
				var/token = GLOB.channel_tokens[ch]
				if(token)
					tokens += token
			if(K.translate_binary && GLOB.channel_tokens[MODE_BINARY])
				tokens += GLOB.channel_tokens[MODE_BINARY]
			key_names += "[K.name][length(tokens) ? " ([tokens.Join(", ")])" : ""]"
		lines += span_info("Ключи шифрования ([length(radio.keyslots)]): [key_names.Join(", ")].\n")
	else
		lines += span_info("Ключи шифрования не установлены.\n")

/datum/service_panel/radio/accepts_tool(obj/item/tool)
	var/obj/item/organ/synthetic_radio/module = body.getorganslot(slot)
	if(!istype(module) || QDELETED(module.radio))
		return FALSE
	return tool ? istype(tool, /obj/item/encryptionkey) : open && length(module.radio.keyslots)

/datum/service_panel/radio/use_panel(obj/item/tool, mob/user)
	if(!accepts_tool(tool))
		return
	var/obj/item/organ/synthetic_radio/module = body.getorganslot(slot)
	if(!tool)
		module.radio.remove_keys(body, user)
		return
	if(!(SEND_SIGNAL(body, COMSIG_CARBON_PANEL_STATUS) & COMPONENT_PANEL_OPEN))
		to_chat(user, span_warning("Сначала откройте панель синтетика отвёрткой."))
		return
	module.radio.install_key(body, tool, user)

/obj/item/radio/internal/synthetic/proc/install_key(mob/living/carbon/body, obj/item/encryptionkey/new_key, mob/user)
	for(var/obj/item/encryptionkey/existing as anything in keyslots)
		if(existing.type == new_key.type)
			to_chat(user, span_warning("Ключ [new_key.name] уже установлен в голове [body]."))
			return
	if(!user.transferItemToLoc(new_key, body) || QDELETED(new_key) || new_key.loc != body)
		return
	if(QDELETED(src) || organ?.owner != body || !(SEND_SIGNAL(body, COMSIG_CARBON_PANEL_STATUS) & COMPONENT_PANEL_OPEN))
		if(QDELETED(user) || !user.put_in_active_hand(new_key))
			new_key.forceMove(get_turf(body))
		return
	keyslots += new_key
	recalculateChannels()
	body.visible_message(span_notice("[user] вставляет [new_key] в панель на голове [body]."), span_notice("[user] устанавливает вам [new_key]."))

/obj/item/radio/internal/synthetic/proc/remove_keys(mob/living/carbon/body, mob/user)
	while(length(keyslots) && !QDELETED(user) && organ?.owner == body)
		var/obj/item/encryptionkey/key = keyslots[length(keyslots)]
		keyslots -= key
		if(!QDELETED(key) && key.loc == body && !user.put_in_active_hand(key))
			key.forceMove(get_turf(body))
	if(!QDELETED(src) && organ?.owner == body)
		recalculateChannels()
		body.visible_message(span_notice("[user] извлекает ключи шифрования из панели на голове [body]."), span_notice("[user] извлекает ваши ключи шифрования."))

/obj/item/organ/synthetic_radio/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF || !owner)
		return
	var/before = damage
	applyOrganDamage(0.25 * severity)
	emp_damage += damage - before
	if(prob(30))
		organ_flags |= ORGAN_SYNTHETIC_EMP
	if(radio)
		radio.start_jamming()
		radio.recalculateChannels()
	to_chat(owner, span_warning("Встроенная радиосистема повреждена ЭМИ!"))

// Полное восстановление органа сбрасывает и накопленное ЭМИ-повреждение.
/obj/item/organ/synthetic_radio/setOrganDamage(d)
	if(d <= 0)
		emp_damage = 0
	return ..()

/obj/item/organ/synthetic_radio/fully_heal_organ(admin_revive)
	. = ..()
	if(admin_revive && !QDELETED(radio))
		radio.fully_heal_organ(admin_revive)
		radio.jammed_until = 0

/obj/item/organ/synthetic_radio/clear_emp_damage()
	if(QDELETED(src))
		return
	if(emp_damage)
		applyOrganDamage(-emp_damage)
		emp_damage = 0
	if(damage < maxHealth)
		organ_flags &= ~ORGAN_FAILING
	..()

/obj/item/organ/synthetic_radio/scan_damage(datum/medical_scan/scan)
	if(organ_flags & ORGAN_FAILING)
		return span_alert("Отказ встроенной радиосистемы. Связь недоступна. Требуется ремонт в голове.")
	if(damage > high_threshold)
		return span_alert("Радиомодуль сильно повреждён. Связь искажается. Требуется ремонт.")
	if(damage && scan.advanced)
		return span_info("Радиомодуль повреждён. Возможны помехи.")
	return ..()

/obj/item/organ/synthetic_radio/scan_notes(datum/medical_scan/scan)
	if(scan.advanced && !damage && !(organ_flags & ORGAN_FAILING))
		return span_info("Встроенная радиосистема исправна.")
