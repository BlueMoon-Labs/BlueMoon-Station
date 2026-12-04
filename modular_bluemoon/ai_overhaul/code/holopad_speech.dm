/** Голос голограммы берётся у ИИ, а не у декоративного объекта. */
/obj/effect/overlay/holo_pad_hologram
	var/mob/living/silicon/ai/holo_voice

/obj/effect/overlay/holo_pad_hologram/GetVoice()
	return QDELETED(holo_voice) ? ..() : holo_voice.GetVoice()

/** Рунчат и барки ИИ над голограммой голопада, не меняя общий чат. */
/mob/living/silicon/ai/send_speech(message, message_range = 6, atom/movable/source = src, bubble_type = bubble_icon, list/spans, datum/language/message_language = null, message_mode)
	var/obj/machinery/holopad/pad = istype(source, /obj/machinery/holopad) ? source : current
	var/obj/effect/overlay/holo_pad_hologram/hologram
	if(istype(source, /obj/machinery/holopad) && source == current)
		hologram = LAZYACCESS(pad.masters, src)
	else if(istype(source, /obj/effect/overlay/holo_pad_hologram))
		hologram = source
	if(QDELETED(hologram))
		return ..()

	// Голопад не должен ретранслировать ИИ его же реплику с голограммы.
	var/list/original_masters = pad?.masters
	if(original_masters)
		pad.masters = original_masters.Copy()
		pad.masters -= src

	var/list/use_spans = spans ? spans.Copy() : get_speech_spans(message_language, MODE_HOLOPAD)
	var/old_name = hologram.name
	var/old_speech_span = hologram.speech_span
	var/old_verb_say = hologram.verb_say
	var/old_verb_ask = hologram.verb_ask
	var/old_verb_exclaim = hologram.verb_exclaim
	var/old_verb_yell = hologram.verb_yell

	hologram.holo_voice = src
	hologram.name = name
	hologram.speech_span = speech_span
	hologram.verb_say = verb_say
	hologram.verb_ask = verb_ask
	hologram.verb_exclaim = verb_exclaim
	hologram.verb_yell = verb_yell
	hologram.vocal_bark = vocal_bark
	hologram.vocal_bark_id = vocal_bark_id
	hologram.vocal_pitch = vocal_pitch
	hologram.vocal_pitch_range = vocal_pitch_range
	hologram.vocal_speed = vocal_speed
	hologram.vocal_volume = vocal_volume

	hologram.send_speech(message, message_range, hologram, bubble_type, use_spans, message_language, MODE_HOLOPAD)
	if(client?.prefs.chat_on_map)
		create_chat_message(hologram, message_language, message, use_spans, MODE_HOLOPAD)

	hologram.name = old_name
	hologram.speech_span = old_speech_span
	hologram.verb_say = old_verb_say
	hologram.verb_ask = old_verb_ask
	hologram.verb_exclaim = old_verb_exclaim
	hologram.verb_yell = old_verb_yell
	if(original_masters)
		pad.masters = original_masters
