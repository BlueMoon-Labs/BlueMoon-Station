//funniest shit i've ever seen

/mob/living/simple_animal/pickle
	name = "pickle"
	desc = "It's a pickle. It might just be the funniest thing you have ever seen."
	health = 100
	maxHealth = 100
	icon = 'icons/mob/32x64.dmi'
	icon_state = "pickle"
	deathmessage = "The pickle implodes into its own existential dread and disappears!"
	friendly_verb_continuous = "tickles"
	friendly_verb_simple = "tickle"
	del_on_death = TRUE
	var/mob/living/original_body

/mob/living/simple_animal/pickle/UnarmedAttack(atom/A)
	..() //we want the tickle emote to go before the laugh
	if(ismob(A))
		var/mob/laugher = A
		laugher.emote("laugh")

/mob/living/simple_animal/pickle/proc/can_restore(mob/living/body)
	SHOULD_NOT_SLEEP(TRUE)
	return !QDELETED(src) && !QDELETED(body) && body == original_body && body.loc == src && !body.mind && !body.key && !body.client

/mob/living/simple_animal/pickle/proc/restore_body()
	var/mob/living/body = original_body
	if(!can_restore(body))
		return
	var/datum/callback/validate = CALLBACK(src, PROC_REF(can_restore), body)
	if(mind)
		if(!mind.try_transfer_from(src, body, validate = validate))
			return
	else if(key && !transfer_ckey(body, validate = validate))
		return
	original_body = null
	body.forceMove(get_turf(src))
	return body

/mob/living/simple_animal/pickle/death(gibbed)
	if(original_body)
		var/mob/living/body = restore_body()
		if(!QDELETED(body))
			body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 200)
		else if(mind || key || client)
			// При запрете возврата сохраняем обе формы и возможность повторить перенос.
			del_on_death = FALSE
	return ..()

/mob/living/simple_animal/pickle/wabbajack_act(mob/living/new_mob)
	if(!QDELETED(original_body))
		real_name = original_body.real_name
	return ..()

/mob/living/simple_animal/pickle/Destroy()
	if(!QDELETED(original_body) && original_body.loc == src && (original_body.mind || original_body.key || original_body.client))
		original_body.forceMove(drop_location())
	original_body = null
	return ..()
