GLOBAL_VAR_INIT(terrorism, FALSE)
/client/proc/ak47s() // For when you just can't summon guns worthy of a firefight
	if(!check_rights(0))
		return
	var/datum/admins/action_holder = holder
	if(!SSticker.HasRoundStarted())
		tgui_alert(usr, "Игра ещё не началась!", null, list("Ok"))
		return

//BLUEMOON CHANGES BEGIN
	var/choice = tgui_alert(src, "Только для арены или для всех?", "Подумай дважды", list("Всех", "Арены"))
	if(isnull(choice) || !action_holder?.can_continue_admin_action(src, 0))
		return
	GLOB.terrorism = TRUE
	message_admins("[key_name_admin(holder)] активирует AK-47s для [choice]!")
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		if(H.stat == DEAD || !(H.client))
			continue
		if(choice != "Всех" && !istype(get_area(H), /area/centcom/evac))
			continue
		H.make_terrorism()

/mob/living/carbon/human/proc/make_terrorism()
	var/obj/item/gun/energy/laser/LaserAK/AK = new(src)
	if(!GLOB.terrorism)
		AK.flags_1 |= ADMIN_SPAWNED_1 //To prevent announcing
	SEND_SOUND(src, 'sound/misc/ak47s.ogg')
	to_chat(src, "<span class='boldannounce'><font size=6>МАТУШКА РОССИЯ ВООРУЖАЕТ ТОЛПУ!</font></span>")
//BLUEMOON CHANGES END
	put_in_hands(AK)
	AK.pickup(src) //For the stun shielding
