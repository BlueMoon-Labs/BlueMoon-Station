/obj/item/ammo_box/magazine/internal/cylinder
	name = "revolver cylinder"
	ammo_type = /obj/item/ammo_casing/a357
	caliber = list("357","38")
	max_ammo = 7


/obj/item/ammo_box/magazine/internal/cylinder/proc/ammo_box_reload(obj/item/ammo_box/A, mob/user, params, silent = FALSE, replace_spent = 0)
	var/num_loaded = 0
	if(!can_load(user))
		return
	if(A.stored_ammo.len > 0)
		var/entry = A.stored_ammo[1]
		if(ispath(entry))
			entry = new entry(A)
			A.stored_ammo[1] = entry
		var/obj/item/ammo_casing/AC = entry
		var/did_load = give_round(AC, replace_spent)
		if(did_load)
			A.stored_ammo -= AC
			num_loaded++

	if(num_loaded)
		A.update_icon()
		update_icon()

	return num_loaded

/obj/item/ammo_box/magazine/internal/cylinder/ammo_count(countempties = 1)
	var/boolets = 0
	for(var/entry as anything in stored_ammo)
		if(ispath(entry))
			boolets++
			continue
		var/obj/item/ammo_casing/bullet = entry
		if(bullet && (bullet.BB || countempties))
			boolets++

	return boolets

/obj/item/ammo_box/magazine/internal/cylinder/ammo_list()
	var/list/no_nulls_ammo = ..()
	listclearnulls(no_nulls_ammo)
	return no_nulls_ammo

/obj/item/ammo_box/magazine/internal/cylinder/get_round(keep = 0)
	rotate()

	var/b = stored_ammo[1]
	if(ispath(b))
		b = new b(src)
		stored_ammo[1] = b
	if(!keep)
		stored_ammo[1] = null

	return b

/obj/item/ammo_box/magazine/internal/cylinder/proc/rotate()
	var/b = stored_ammo[1]
	stored_ammo.Cut(1,2)
	stored_ammo.Insert(0, b)

/obj/item/ammo_box/magazine/internal/cylinder/proc/spin()
	for(var/i in 1 to rand(0, max_ammo*2))
		rotate()

/obj/item/ammo_box/magazine/internal/cylinder/give_round(obj/item/ammo_casing/R, replace_spent = 0)
	#ifdef AMMO_DEBUG_LOGS
	log_ammo_debug("cylinder give_round IN [src] ([src.type]) casing=[R?.type] stored=[stored_ammo.len]/[max_ammo]")
	#endif
	if(!caliber_compatible(R))
		#ifdef AMMO_DEBUG_LOGS
		log_ammo_debug("cylinder give_round REJECT [src] ([src.type]) casing=[R?.type]")
		#endif
		return FALSE

	for(var/i in 1 to stored_ammo.len)
		var/entry = stored_ammo[i]
		if(ispath(entry)) // живой патрон, ещё не материализованный
			continue
		var/obj/item/ammo_casing/bullet = entry
		if(!bullet || !bullet.BB) // found a spent ammo
			stored_ammo[i] = R
			R.forceMove(src)

			if(bullet)
				bullet.forceMove(drop_location())
			#ifdef AMMO_DEBUG_LOGS
			log_ammo_debug("cylinder give_round OK [src] ([src.type]) casing=[R.type] slot=[i] stored=[stored_ammo.len]/[max_ammo]")
			#endif
			return TRUE

	#ifdef AMMO_DEBUG_LOGS
	log_ammo_debug("cylinder give_round NO_SLOT [src] ([src.type]) casing=[R.type] stored=[stored_ammo.len]/[max_ammo]")
	#endif
	return FALSE
