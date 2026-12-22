
/**

	Here is the big, bad function that broadcasts a message given the appropriate
	parameters.

	@param M:
		Reference to the mob/speaker, stored in signal.data["mob"]

	@param vmask:
		Boolean value if the mob is "hiding" its identity via voice mask, stored in
		signal.data["vmask"]

	@param vmessage:
		If specified, will display this as the message; such as "chimpering"
		for monkeys if the mob is not understood. Stored in signal.data["vmessage"].

	@param radio:
		Reference to the radio broadcasting the message, stored in signal.data["radio"]

	@param message:
		The actual string message to display to mobs who understood mob M. Stored in
		signal.data["message"]

	@param name:
		The name to display when a mob receives the message. signal.data["name"]

	@param job:
		The name job to display for the AI when it receives the message. signal.data["job"]

	@param realname:
		The "real" name associated with the mob. signal.data["realname"]

	@param vname:
		If specified, will use this name when mob M is not understood. signal.data["vname"]

	@param data:
		If specified:
				1 -- Will only broadcast to intercoms
				2 -- Will only broadcast to intercoms and station-bounced radios
				3 -- Broadcast to syndicate frequency
				4 -- AI can't track down this person. Useful for imitation broadcasts where you can't find the actual mob

	@param compression:
		If 0, the signal is audible
		If nonzero, the signal may be partially inaudible or just complete gibberish.

	@param level:
		The list of Z levels that the sending radio is broadcasting to. Having 0 in the list broadcasts on all levels

	@param freq
		The frequency of the signal

**/

// Subtype of /datum/signal with additional processing information.
/datum/signal/subspace
	transmission_method = TRANSMISSION_SUBSPACE
	var/server_type = /obj/machinery/telecomms/server
	var/datum/signal/subspace/original
	var/list/levels

/datum/signal/subspace/New(data)
	src.data = data || list()

/datum/signal/subspace/proc/copy()
	var/datum/signal/subspace/copy = new
	copy.original = src
	copy.source = source
	copy.levels = levels
	copy.frequency = frequency
	copy.server_type = server_type
	copy.transmission_method = transmission_method
	copy.data = data.Copy()
	return copy

/datum/signal/subspace/proc/mark_done()
	var/datum/signal/subspace/current = src
	while (current)
		current.data["done"] = TRUE
		current = current.original

/datum/signal/subspace/proc/send_to_receivers()
	for(var/obj/machinery/telecomms/receiver/R in GLOB.telecomms_list)
		R.receive_signal(src)
	for(var/obj/machinery/telecomms/allinone/R in GLOB.telecomms_list)
		R.receive_signal(src)

/datum/signal/subspace/proc/broadcast()
	set waitfor = FALSE

// Vocal transmissions (i.e. using saycode).
// Despite "subspace" in the name, these transmissions can also be RADIO
// (intercoms and SBRs) or SUPERSPACE (CentCom).
/datum/signal/subspace/vocal
	var/atom/movable/virtualspeaker/virt
	var/datum/language/language
	/// Сигнал с тренировочного полигона слышат только радио полигона, сигнал со станции - только радио вне его.
	var/from_antag_training = FALSE
	var/datum/polly_speech/polly_speech

/datum/signal/subspace/vocal/New(
	obj/source,  // the originating radio
	frequency,  // the frequency the signal is taking place on
	atom/movable/virtualspeaker/speaker,  // representation of the method's speaker
	datum/language/language,  // the language of the message
	message,  // the text content of the message
	spans  // the list of spans applied to the message
)
	src.source = source
	src.frequency = frequency
	src.language = language
	virt = speaker
	var/mob/living/simple_animal/parrot/Polly/bird = speaker?.source
	if(istype(bird))
		polly_speech = bird.current_speech
	var/datum/language/lang_instance = language ? GLOB.language_datum_instances[language] : null
	data = list(
		"name" = speaker?.name,
		"job" = speaker?.job,
		"message" = message,
		"compression" = rand(35, 65),
		"language" = lang_instance?.name,
		"spans" = spans
	)
	var/turf/T = get_turf(source)
	levels = T ? SSmapping.get_connected_levels(T).Copy() : list(0)
	from_antag_training = length(GLOB.antag_training_z) && is_antag_training_atom(source)

/datum/signal/subspace/vocal/copy()
	var/datum/signal/subspace/vocal/copy = new(source, frequency, virt, language)
	copy.original = src
	copy.data = data.Copy()
	copy.levels = levels
	copy.from_antag_training = from_antag_training
	copy.polly_speech = polly_speech
	return copy

/// Спаны вещания: при сжатии сигнала добавляет помехи, исходный список не мутирует.
/proc/radio_broadcast_spans(list/spans, compression)
	if(compression <= 0)
		return spans
	. = spans ? spans.Copy() : list()
	. |= SPAN_RADIO_STATIC

// This is the meat function for making radios hear vocal transmissions.
/datum/signal/subspace/vocal/broadcast()
	set waitfor = FALSE

	// Perform final composition steps on the message.
	var/message = copytext_char(data["message"], 1, MAX_BROADCAST_LEN)
	if(!message)
		return
	var/compression = data["compression"]
	if(compression > 0)
		message = Gibberish(message, compression + 40)

	// Assemble the list of radios
	var/list/radios = list()
	switch (transmission_method)
		if (TRANSMISSION_SUBSPACE)
			// Reaches any radios on the levels
			for(var/obj/item/radio/R in GLOB.all_radios["[frequency]"])
				if(R.can_receive(frequency, levels))
					radios += R

		if (TRANSMISSION_RADIO)
			// Only radios not currently in subspace mode
			for(var/obj/item/radio/R in GLOB.all_radios["[frequency]"])
				if(!R.subspace_transmission && R.can_receive(frequency, levels))
					radios += R

		if (TRANSMISSION_SUPERSPACE)
			// Only radios which are independent
			for(var/obj/item/radio/R in GLOB.all_radios["[frequency]"])
				if(R.independent && R.can_receive(frequency, levels))
					radios += R

	// Syndicate-compatible radios can hear all well-known radio channels.
	// This covers both subspace and mundane (backup) broadcasts, so channels like
	// Syndicate/InteQ/Pirate and DS-1/DS-2 keep working even without telecomms.
	if(transmission_method != TRANSMISSION_SUPERSPACE && (num2text(frequency) in GLOB.reverseradiochannels))
		var/list/radio_z = list(0) // reusable single-element list to avoid allocating new lists per radio
		for(var/obj/item/radio/R in GLOB.all_radios["[FREQ_SYNDICATE]"])
			radio_z[1] = R.z
			if(R.can_receive(FREQ_SYNDICATE, radio_z))
				radios |= R

		for(var/obj/item/radio/R in GLOB.all_radios["[FREQ_INTEQ]"])
			radio_z[1] = R.z
			if(R.can_receive(FREQ_INTEQ, radio_z))
				radios |= R

		for(var/obj/item/radio/R in GLOB.all_radios["[FREQ_PIRATE]"])
			radio_z[1] = R.z
			if(R.can_receive(FREQ_PIRATE, radio_z))
				radios |= R

		for(var/obj/item/radio/R in GLOB.all_radios["[FREQ_DS1]"])
			radio_z[1] = R.z
			if(R.can_receive(FREQ_DS1, radio_z))
				radios |= R

		for(var/obj/item/radio/R in GLOB.all_radios["[FREQ_DS2]"])
			radio_z[1] = R.z
			if(R.can_receive(FREQ_DS2, radio_z))
				radios |= R

	if(length(GLOB.antag_training_z))
		var/list/kept_radios = list()
		for(var/obj/item/radio/radio as anything in radios)
			if(is_antag_training_atom(radio) == from_antag_training)
				kept_radios += radio
		radios = kept_radios

	// Крупный текст получает только владелец гарнитуры, через которую пришёл сигнал.
	var/list/receive = list()
	var/list/amplified_receivers
	for(var/obj/item/radio/radio in radios)
		var/list/radio_hearers = get_hearers_in_view(radio.canhear_range, radio)
		receive |= radio_hearers
		var/obj/item/radio/headset/headset = radio
		if(istype(headset) && headset.amplified_frequencies && (frequency in headset.amplified_frequencies) && ismob(headset.loc) && (headset.loc in radio_hearers))
			LAZYOR(amplified_receivers, headset.loc)

	// Воображаемый друг слышит гарнитуру владельца: у гарнитуры canhear_range = 0,
	// и на её тайле друг обычно не стоит, хотя сидит буквально в голове владельца.
	var/list/friend_hearers
	for(var/mob/hearer in receive)
		if(!iscarbon(hearer))
			continue
		var/mob/living/carbon/carbon_hearer = hearer
		var/datum/brain_trauma/special/imaginary_friend/trauma = carbon_hearer.has_trauma_type(/datum/brain_trauma/special/imaginary_friend, TRAUMA_RESILIENCE_ABSOLUTE)
		if(trauma?.friend && !QDELETED(trauma.friend))
			LAZYADD(friend_hearers, trauma.friend)
	if(friend_hearers)
		receive |= friend_hearers

	// Cut out mobs with clients who are admins and have radio chatter disabled.
	for(var/mob/R in receive)
		if (R.client && R.client.holder && !(R.client.prefs.chat_toggles & CHAT_RADIO))
			receive -= R

	// Add observers who have ghost radio enabled.
	for(var/mob/dead/observer/M in GLOB.player_list)
		if(M.client && (M.client.prefs.chat_toggles & CHAT_GHOSTRADIO))
			receive |= M

	// Render the message and have everybody hear it.
	// Always call this on the virtualspeaker to avoid issues.
	var/list/spans = radio_broadcast_spans(data["spans"], compression)
	var/rendered = virt.compose_message(virt, language, message, frequency, spans)
	var/list/amplified_spans
	var/amplified_rendered
	for(var/atom/movable/hearer in receive)
		if(amplified_receivers && (hearer in amplified_receivers))
			if(!amplified_spans)
				amplified_spans = spans ? spans.Copy() : list()
				amplify_radio_spans(amplified_spans)
				amplified_rendered = virt.compose_message(virt, language, message, frequency, amplified_spans)
			hearer.Hear(amplified_rendered, virt, language, message, frequency, amplified_spans)
		else
			hearer.Hear(rendered, virt, language, message, frequency, spans)

	// Не раскрываем исходную фразу, если в эфир попал искажённый текст или шёпот со звёздочками.
	if(polly_speech && !compression && message == polly_speech.message && language == polly_speech.language)
		var/mob/living/simple_animal/parrot/Polly/bird = virt.source
		if(istype(bird))
			bird.queue_polly_voice(polly_speech, receive, TRUE)

	// This following recording is intended for research and feedback in the use of department radio channels
	if(length(receive))
		SSblackbox.LogBroadcast(frequency)

	var/spans_part = ""
	if(length(spans))
		spans_part = "(spans:"
		for(var/S in spans)
			spans_part = "[spans_part] [S]"
		spans_part = "[spans_part] ) "

	var/lang_name = data["language"]
	var/log_text = "\[[get_radio_name(frequency)]\] [spans_part]\"[message]\" (language: [lang_name])"

	var/mob/source_mob = virt.source
	if(istype(source_mob))
		source_mob.log_message(log_text, LOG_TELECOMMS)
	else
		log_telecomms("[virt.source] [log_text] [loc_name(get_turf(virt.source))]")

	QDEL_IN(virt, 50)  // Make extra sure the virtualspeaker gets qdeleted
