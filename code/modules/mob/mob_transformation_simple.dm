
//This proc is the most basic of the procs. All it does is make a new mob on the same tile and transfer over a few variables.
//Returns the new mob
//Note that this proc does NOT do MMI related stuff!
/mob/proc/change_mob_type(new_type = null, turf/location = null, new_name = null as text, delete_old_mob = 0 as num)

	if(isnewplayer(src))
		to_chat(usr, "<span class='danger'>Cannot convert players who have not entered yet.</span>")
		return

	var/datum/mind/person = mind
	if(!new_type)
		new_type = tgui_input_text(usr, "Путь типа моба:", "Тип моба", trim_input = FALSE)

	if(istext(new_type))
		new_type = text2path(new_type)

	if(QDELETED(src) || mob_transforming || mind != person)
		return
	if(!ispath(new_type, /mob))
		to_chat(usr, "Invalid type path (new_type = [new_type]) in change_mob_type(). Contact a coder.")
		return

	if(ispath(new_type, /mob/dead/new_player))
		to_chat(usr, "<span class='danger'>Cannot convert into a new_player mob type.</span>")
		return

	// Сохраняем снарягу, органы, импланты, квирки — как при genetics/changeling (не сырой new+qdel).
	if(ishuman(src) && new_type == /mob/living/carbon/monkey)
		var/mob/living/carbon/human/H = src
		H.monkeyize(TR_KEEPITEMS | TR_KEEPIMPLANTS | TR_KEEPORGANS | TR_KEEPDAMAGE | TR_KEEPVIRUS | TR_KEEPSE | TR_DEFAULTMSG)
		return null
	if(ismonkey(src) && new_type == /mob/living/carbon/human)
		var/mob/living/carbon/monkey/Mo = src
		return Mo.humanize(TR_KEEPITEMS | TR_KEEPIMPLANTS | TR_KEEPORGANS | TR_KEEPDAMAGE | TR_KEEPVIRUS | TR_KEEPSE | TR_DEFAULTMSG)

	var/mob/M
	if(isturf(location))
		M = new new_type( location )
	else
		M = new new_type( src.loc )

	if(!M || !ismob(M))
		to_chat(usr, "Type path is not a mob (new_type = [new_type]) in change_mob_type(). Contact a coder.")
		qdel(M)
		return

	if( istext(new_name) )
		M.name = new_name
		M.real_name = new_name
	else
		M.name = src.name
		M.real_name = src.real_name

	if(has_dna() && M.has_dna())
		var/mob/living/carbon/C = src
		var/mob/living/carbon/D = M
		if(!C.dna.transfer_identity(D))
			if(!QDELETED(D) && !D.mind && !D.key && !D.client)
				qdel(D)
			return
		D.updateappearance(mutcolor_update=1, mutations_overlay_update=1)
	else if(ishuman(M))
		var/mob/living/carbon/human/H = M
		client?.prefs.copy_to(H)
		H.dna.update_dna_identity()

	if(!try_transformation_transfer(M, isliving(M), force_key_move = TRUE))
		return

	if(delete_old_mob && !QDELETED(src))
		addtimer(CALLBACK(src, PROC_REF(discard_replaced_mob), isliving(M) ? null : person), 1)
	return M

/mob/proc/discard_replaced_mob(datum/mind/previous)
	if(!QDELETED(src) && !key && !client && mind == previous)
		qdel(src)
