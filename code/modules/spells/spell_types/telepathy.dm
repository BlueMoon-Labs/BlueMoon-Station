/obj/effect/proc_holder/spell/targeted/telepathy
	name = "Telepathy"
	desc = "Telepathically transmits a message to the target."
	charge_max = 0
	clothes_req = NONE
	range = 7
	include_user = 0
	action_icon = 'icons/mob/actions/actions_revenant.dmi'
	action_icon_state = "r_transmit"
	action_background_icon_state = "bg_spell"
	antimagic_allowed = TRUE
	var/notice = "telepathy"
	var/boldnotice = "telepathybold"
	var/magic_check = FALSE
	var/holy_check = FALSE
	var/tinfoil_check = TRUE

/obj/effect/proc_holder/spell/targeted/telepathy/cast(list/targets, mob/living/user = usr)
	for(var/mob/living/M in targets)
		var/msg = stripped_input(usr, "What do you wish to tell [M]?", null, "")
		if(!msg)
			charge_counter = charge_max
			return
		log_directed_talk(user, M, msg, LOG_SAY, "[name]")
		msg = span_speech(msg)
		to_chat(user, "<span class='[boldnotice]'>You transmit to [M]:</span> <span class='[notice]'>[msg]</span>")
		if(!M.anti_magic_check(magic_check, holy_check, tinfoil_check, 0)) //hear no evil
			M.balloon_alert(M, "Голос в голове")
			SEND_SOUND(M, sound('sound/effects/ghost2.ogg'))
			to_chat(M, "<span class='[boldnotice]'>You hear something behind you talking...</span> <span class='[notice]'>[msg]</span>")
		for(var/mob/observer in GLOB.dead_mob_list)
			if(!observer.client || !isobserver(observer) || !antag_training_observer_hears(observer, user))
				continue
			if(get_dist(observer, user) > 7 || observer.z != user.z)
				if(!(observer.client.prefs.chat_toggles & CHAT_GHOSTEARS)) //they're talking normally and we have hearing at any range off
					continue
			to_chat(observer, "[FOLLOW_LINK(observer, user)] <span class='[boldnotice]'>[span_speech_name("[user]")] [name]:</span> <span class='[notice]'>\"[msg]\" для</span> [FOLLOW_LINK(observer, M)] <span class='name'>[M]</span>")
