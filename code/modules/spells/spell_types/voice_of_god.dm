/obj/effect/proc_holder/spell/voice_of_god
	name = "Voice of God"
	desc = "Говорите невероятно убедительным голосом, заставляя слушателей подчиняться вашим командам."
	charge_max = 1200 //variable
	cooldown_min = 0
	level_max = 1
	clothes_req = NONE
	antimagic_allowed = TRUE
	action_icon = 'icons/mob/actions/actions_items.dmi'
	action_icon_state = "voice_of_god"
	var/command
	var/cooldown_mod = 1
	var/power_mod = 1
	var/list/spans = list("colossus","yell")
	var/speech_sound = 'sound/magic/clockwork/invoke_general.ogg'

/obj/effect/proc_holder/spell/voice_of_god/can_cast(mob/user = usr, skipcharge = FALSE, silent = TRUE)
	if(!user.can_speak())
		if(!silent)
			to_chat(user, "<span class='warning'>You are unable to speak!</span>")
		return FALSE
	return TRUE

/obj/effect/proc_holder/spell/voice_of_god/choose_targets(mob/user = usr)
	perform(user=user)
/obj/effect/proc_holder/spell/voice_of_god/perform(list/targets, recharge = 1, mob/user = usr)
	command = tgui_input_text(user, "Произнесите слова голосом Бога.", "Повеление", trim_input = FALSE)
	if(QDELETED(src) || QDELETED(user))
		return
	if(!command)
		revert_cast(user)
		return
	..()

/obj/effect/proc_holder/spell/voice_of_god/cast(list/targets, mob/user = usr)
	playsound(get_turf(user), speech_sound, 300, 1, 5)
	var/cooldown = voice_of_god(uppertext(command), user, spans, base_multiplier = power_mod)
	charge_max = (cooldown * cooldown_mod)

/obj/effect/proc_holder/spell/voice_of_god/clown
	name = "Voice of Clown"
	desc = "Говорите невероятно забавным голосом, заставляя людей на короткое время подчиняться вам."
	power_mod = 0.1
	cooldown_mod = 0.5
	spans = list("clown")
	speech_sound = 'sound/spookoween/scary_horn2.ogg'
