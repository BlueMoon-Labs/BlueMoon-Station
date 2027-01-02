/mob/living/carbon/human/say_mod(input, message_mode)
	verb_say = dna.species.say_mod
	. = ..()
	if(message_mode != MODE_CUSTOM_SAY && message_mode != MODE_WHISPER_CRIT)
		switch(slurring)
			if(10 to 25)
				return "jumbles"
			if(25 to 50)
				return "slurs"
			if(50 to INFINITY)
				return "garbles"

/mob/living/carbon/human/GetVoice()
	if(istype(wear_mask, /obj/item/clothing/mask/chameleon))
		var/obj/item/clothing/mask/chameleon/V = wear_mask
		if(V.voice_change && (wear_id || wear_neck))
			var/obj/item/card/id/idcard = wear_id?.GetID()
			if(!idcard)
				idcard = wear_neck?.GetID()
			if(istype(idcard))
				return idcard.registered_name
			else
				return real_name
		else
			return real_name
	if(istype(wear_mask, /obj/item/clothing/mask/infiltrator))
		var/obj/item/clothing/mask/infiltrator/V = wear_mask
		if(V.voice_unknown)
			return ("Unknown")
		else
			return real_name
	if(mind)
		var/datum/antagonist/changeling/changeling = mind.has_antag_datum(/datum/antagonist/changeling)
		if(changeling && changeling.mimicing )
			return changeling.mimicing
	if(GetSpecialVoice())
		return GetSpecialVoice()
	return real_name

/mob/living/carbon/human/IsVocal()
	// how do species that don't breathe talk? magic, that's what.
	if(!HAS_TRAIT_FROM(src, TRAIT_NOBREATH, SPECIES_TRAIT) && !getorganslot(ORGAN_SLOT_LUNGS))
		return FALSE
	if(mind)
		return !mind.miming
	return TRUE

/mob/living/carbon/human/proc/SetSpecialVoice(new_voice)
	if(new_voice)
		special_voice = new_voice
	return

/mob/living/carbon/human/proc/UnsetSpecialVoice()
	special_voice = ""
	return

/mob/living/carbon/human/proc/GetSpecialVoice()
	return special_voice

// (ADD) Pe4henika Bluemoon -- start
/mob/living/carbon/human/binarycheck()
	if(has_status_effect(/datum/status_effect/malf_protocol_breach))
		return TRUE

	var/obj/item/organ/cyberimp/brain/ai_link/I = getorganslot("brain_ai_link")
	if(istype(I) && I.linked_ai)
		return TRUE

	if(ears)
		var/obj/item/radio/headset/dongle = ears
		if(istype(dongle) && dongle.translate_binary)
			return TRUE
	if(SEND_SIGNAL(src, COMSIG_CARBON_RADIO_CAPABILITIES) & COMPONENT_RADIO_BINARY)
		return TRUE
	return ..()
// (ADD) Pe4henika Bluemoon -- end
/mob/living/carbon/human/radio(message, message_mode, list/spans, language)
	. = ..()
	if(.)
		return

	var/obj/item/radio/used_radio = astype(ears, /obj/item/radio)
	if(!used_radio)
		used_radio = astype(ears_extra, /obj/item/radio)
	var/direct = message_mode == MODE_HEADSET || message_mode == MODE_DEPARTMENT
	if(direct || (message_mode in GLOB.radiochannels))
		var/channel = message_mode == MODE_HEADSET ? null : message_mode
		if(used_radio)
			used_radio.talk_into(src, message, channel, spans, language)
			return ITALICS | REDUCE_RANGE
		var/result = SEND_SIGNAL(src, COMSIG_CARBON_RADIO_TRANSMIT, message, channel, spans, language)
		if(direct || (result & COMPONENT_RADIO_TRANSMITTED))
			return ITALICS | REDUCE_RANGE
	return FALSE

/mob/living/carbon/human/show_heard_speech(atom/movable/speaker, datum/language/message_language, raw_message, radio_freq, list/spans, message_mode, atom/movable/source)
	if(radio_freq)
		SEND_SIGNAL(src, COMSIG_CARBON_RADIO_HEARD, args)
		return ..(speaker, message_language, args[RADIO_HEARD_TEXT], radio_freq, args[RADIO_HEARD_SPANS], message_mode, source)
	return ..()

/mob/living/carbon/human/get_alt_name()
	if(name != GetVoice())
		return " (как [get_id_name("неизвестный")])"

/mob/living/carbon/human/proc/forcesay(list/append) //this proc is at the bottom of the file because quote fuckery makes notepad++ cri
	set waitfor = FALSE		// WINGET IS A SLEEP. DO. NOT. SLEEP.
	if(stat == CONSCIOUS)
		if(client)
			var/temp = tracked_winget(client, "input", "text")
			var/say_starter = "Say \"" //"
			if(findtextEx(temp, say_starter, 1, length(say_starter) + 1) && length(temp) > length(say_starter))	//case sensitive means

				temp = trim_left(copytext(temp, length(say_starter) + 1))
				temp = replacetext(temp, ";", "", 1, 2)	//general radio
				while(trim_left(temp)[1] == ":")	//dept radio again (necessary)
					temp = copytext_char(trim_left(temp), 3)

				if(temp[1] == "*")	//emotes
					return

				var/trimmed = trim_left(temp)
				if(length(trimmed))
					if(append)
						trimmed += pick(append)

					say(trimmed)
				winset(client, "input", "text=[null]")
