/obj/item/dildo/flared/gigantic
	name 				= "Bitch Breaker"
	desc 				= "Вы едва сможете унести эту штуку! Предназначена для... \"продвинутых\" методов допроса."
	dildo_size 			= 5
	force				= 20
	attack_verb 		= list("penetrated", "slapped", "gaped", "prolapsed", "inseminated", "destroyed", "broke", "demolished", "whacked")
	hitsound 			= 'sound/weapons/klonk.ogg'

/obj/item/dildo/flared/gigantic/suicide_act(mob/living/user)
	if(do_after(user, 45, target=src))
		user.visible_message(span_suicide("[user] tears-up and gags as they try to deepthroat the [src]! WHY WOULD THEY DO THAT? It looks like [user.p_theyre()] trying to commit suicide!!"))
		playsound(loc, 'sound/weapons/gagging.ogg', 50, 2, -1)
		user.Stun(400)
		user.adjust_blurriness(24)
		user.adjustOxyLoss(15)
	return MANUAL_SUICIDE
