/datum/keybinding/client/communication
	category = CATEGORY_COMMUNICATION

/datum/keybinding/living/speech_manner
	category = CATEGORY_SPEECH_MANNER
	var/datum/speech_manner/manner

// Бинды создаются из реестра манер в init_keybindings(). Без манеры бинд снимает текущую.
/datum/keybinding/living/speech_manner/New(datum/speech_manner/manner)
	. = ..()
	src.manner = manner
	if(!manner)
		name = "speech_manner_clear"
		full_name = "Обычная речь"
		description = "Снять текущую манеру. Это можно сделать и повторным нажатием её клавиши."
		return
	name = "speech_manner_[manner.id]"
	full_name = manner.name

/datum/keybinding/living/speech_manner/down(client/user)
	var/mob/living/speaker = user.mob
	speaker.toggle_speech_manner(manner)
	return TRUE

/datum/keybinding/client/communication/say
	hotkey_keys = list("CtrlT")
	classic_keys = list("Unbound")
	name = "Say"
	full_name = "Сказать (в роли)"
	clientside = "Say"
	clientside_byond = "Say "

/datum/keybinding/client/communication/say_with_indicator
	hotkey_keys = list("T")
	name = "say_with_indicator"
	full_name = "Сказать с индикатором набора"
	clientside = "Say (Indicator)"

/datum/keybinding/client/communication/whisper
	hotkey_keys = list("CtrlY")
	classic_keys = list("Unbound")
	name = "Whisper"
	full_name = "Шёпот"
	clientside = "Whisper"
	clientside_byond = "Whisper "

/datum/keybinding/client/communication/whisper_with_indicator
	hotkey_keys = list("Y")
	name = "whisper_with_indicator"
	full_name = "Шёпот с индикатором набора"
	clientside = "Whisper (Indicator)"

/datum/keybinding/client/communication/looc
	hotkey_keys = list("L")
	name = "LOOC"
	full_name = "Локальный OOC-чат"
	clientside = "looc"

/datum/keybinding/client/communication/ooc
	hotkey_keys = list("O")
	name = "OOC"
	full_name = "Сказать вне роли (OOC)"
	clientside = "ooc"

////////////////////////// ME LOGS //////////////////////////
/datum/keybinding/client/communication/me
	hotkey_keys = list("CtrlM")
	classic_keys = list("Unbound")
	name = "Me"
	full_name = "Me (эмоция)"
	clientside = "Me"
	clientside_byond = "Me "

/datum/keybinding/client/communication/me_with_indicator
	hotkey_keys = list("M")
	name = "me_with_indicator"
	full_name = "Me (эмоция) с индикатором набора"
	clientside = "Me (Indicator)"

////////////////////////// ACTIVITY //////////////////////////
/datum/keybinding/client/communication/set_activity
	hotkey_keys = list("ShiftM")
	name = "set_activity"
	full_name = "Деятельность (задать/сбросить)"
	clientside = "Деятельность"

////////////////////////// NARRATE //////////////////////////
//А тут ничего нету ¯\_(ツ)_/¯

////////////////////////// SUBTLERS //////////////////////////
/datum/keybinding/client/communication/subtler
	hotkey_keys = list("Ctrl6")
	classic_keys = list("Unbound")
	name = "subtler"
	full_name = "Тихая эмоция (призраки не видят)"
	clientside = "Subtler Anti-Ghost"
	clientside_byond = "Subtler Anti-Ghost "

/datum/keybinding/client/communication/subtler_indicatored
	hotkey_keys = list("6")
	classic_keys = list("Unbound")
	name = "subtler_indicatored"
	full_name = "Тихая эмоция (призраки не видят, с индикатором)"
	clientside = "Subtler Anti-Ghost (Indicator)"

/datum/keybinding/client/communication/subtler_target
	hotkey_keys = list("Ctrl5")
	classic_keys = list("Unbound")
	name = "subtler_target"
	full_name = "Тихая эмоция выбранному игроку (только он видит)"
	clientside = "Subtler Target"
	clientside_byond = "Subtler Target "

/datum/keybinding/client/communication/subtler_target_indicatored
	hotkey_keys = list("5")
	classic_keys = list("Unbound")
	name = "subtler_target_indicatored"
	full_name = "Тихая эмоция выбранному игроку (только он видит, с индикатором)"
	clientside = "Subtler Target (Indicator)"
