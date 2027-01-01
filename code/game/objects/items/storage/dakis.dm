//////////////////////////////////
//dakimakuras
//////////////////////////////////

/obj/item/storage/daki
	name = "dakimakura"
	desc = "Большая подушка с изображением девушки в компрометирующей позе. У неё столько же измерений, сколько у вас."
	icon = 'icons/obj/daki.dmi'
	icon_state = "daki_base"
	slot_flags = ITEM_SLOT_BACK
	var/cooldowntime = 20
	var/static/list/dakimakura_options = list("Callie","Casca","Chaika","Elisabeth","Foxy Grandpa","Haruko","Holo","Ian","Jolyne","Kurisu","Marie","Mugi","Nar'Sie","Patchouli","Plutia","Rei","Reisen","Naga","Squid","Squigly","Tomoko","Toriel","Umaru","Yaranaika","Yoko") //Kurisu is the ideal girl." - Me, Logos.

/obj/item/storage/daki/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_w_class = WEIGHT_CLASS_SMALL
	STR.max_combined_w_class = 21
	STR.max_items = 3
	STR.cant_hold = typecacheof(list(/obj/item/disk/nuclear))

/obj/item/storage/daki/attack_self(mob/living/user)
	var/body_choice
	var/custom_name

	if(icon_state == "daki_base")
		body_choice = tgui_input_list(usr, "Выберите тело.", items = dakimakura_options)
		if(isnull(body_choice) || QDELETED(src) || QDELETED(user))
			return
		icon_state = "daki_[body_choice]"
		custom_name = stripped_input(user, "What's her name?")
		if(length(custom_name) > MAX_NAME_LEN)
			to_chat(user,"<span class='danger'>Name is too long!</span>")
			return FALSE
		if(custom_name)
			name = custom_name
			desc = "Большая подушка с изображением [custom_name] в компрометирующей позе. У неё столько же измерений, сколько у вас."
	else
		switch(user.a_intent)
			if(INTENT_HELP)
				user.visible_message("<span class='notice'>[user] hugs the [name].</span>")
				playsound(src, "rustle", 50, 1, -5)
			if(INTENT_DISARM)
				user.visible_message("<span class='notice'>[user] kisses the [name].</span>")
				playsound(src, "rustle", 50, 1, -5)
			if(INTENT_GRAB)
				user.visible_message("<span class='warning'>[user] holds the [name]!</span>")
				playsound(src, 'sound/items/bikehorn.ogg', 50, 1)
			if(INTENT_HARM)
				user.visible_message("<span class='danger'>[user] punches the [name]!</span>")
				playsound(src, 'sound/effects/shieldbash.ogg', 50, 1)
		user.DelayNextAction(CLICK_CD_MELEE)

////////////////////////////
