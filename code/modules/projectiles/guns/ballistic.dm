/obj/item/gun/ballistic
	desc = "Now comes in flavors like GUN. Uses 10mm ammo, for some reason."
	name = "projectile gun"
	icon_state = "pistol"
	w_class = WEIGHT_CLASS_NORMAL
	recoil = 0.25
	reskin_binding = COMSIG_CLICK_ALT
	var/spawnwithmagazine = TRUE
	var/mag_type = /obj/item/ammo_box/magazine/m10mm //Removes the need for max_ammo and caliber info
	var/obj/item/ammo_box/magazine/magazine
	var/casing_ejector = TRUE //whether the gun ejects the chambered casing
	var/magazine_wording = "magazine"
	var/sawn_item_state = "gun"
	/// Можно ли сменить магазин, пока внутри есть другой
	var/tactical_reload = FALSE
	var/load_sound = SFX_GUN_INSERT_FULL_MAGAZINE
	var/load_empty_sound = SFX_GUN_INSERT_EMPTY_MAGAZINE
	var/unlock_sound = SFX_GUN_SLIDE_LOCK
	var/eject_sound = 'sound/weapons/gun_magazine_remove_full.ogg'
	var/eject_empty_sound = SFX_GUN_REMOVE_EMPTY_MAGAZINE
	var/lock_back_sound ='sound/weapons/gun_chamber_round.ogg'

/obj/item/gun/ballistic/Initialize(mapload)
	. = ..()
	if(!spawnwithmagazine)
		update_icon()
		return
	if (!magazine)
		magazine = new mag_type(src)
	chamber_round()
	update_icon()

/// The magazine and the chambered casing live in our contents, so their `loc`
/// is a hard reference back to us. Without clearing them a qdeleted gun never
/// soft-GCs and every single one ends up hard-deleted. Cheap normally, brutal
/// for guns that delete themselves per shot (DROPDEL enchanted rifles - the
/// Arcane Barrage volley was the top hard-delete source in round logs).
/obj/item/gun/ballistic/Destroy()
	if(magazine)
		if(QDELING(magazine))
			magazine = null
		else
			QDEL_NULL(magazine)
	if(chambered)
		if(QDELING(chambered))
			chambered = null
		else
			QDEL_NULL(chambered)
	return ..()

/// Общий /obj/item/gun/handle_atom_del чистит pin, chambered, bayonet и gun_light, но не
/// magazine - а он тоже лежит в contents ствола. Удаление магазина внутри ствола (модкит,
/// разбор, админский del) оставляло висячую ссылку, и следующий attack_self делал forceMove
/// мертвецу: ровно те рантаймы "doMove qdel-нутого .../magazine/e45" из прод-раунда 9827.
/obj/item/gun/ballistic/handle_atom_del(atom/deleted_atom)
	if(deleted_atom == magazine)
		magazine = null
		update_icon()
	return ..()

/obj/item/gun/ballistic/update_icon_state()
	var/cur_state = current_skin ? unique_reskin[current_skin]["icon_state"] : initial(icon_state)
	icon_state = "[cur_state][suppressed ? "-suppressed" : ""][sawn_off ? "-sawn" : ""]"

/obj/item/gun/ballistic/process_chamber(mob/living/user, empty_chamber = 1)
	var/obj/item/ammo_casing/AC = chambered //Find chambered round
	if(istype(AC)) //there's a chambered round
		if(casing_ejector)
			AC.forceMove(drop_location()) //Eject casing onto ground.
			AC.bounce_away(TRUE)
			chambered = null
		else if(empty_chamber)
			chambered = null
	chamber_round()


/obj/item/gun/ballistic/proc/chamber_round()
	if (chambered || !magazine)
		return
	else if (magazine.ammo_count())
		chambered = magazine.get_round()
		chambered.forceMove(src)

/obj/item/gun/ballistic/can_shoot()
	if(!magazine || !magazine.ammo_count(0))
		return FALSE
	return TRUE

/obj/item/gun/ballistic/attackby(obj/item/A, mob/user, params)
	..()
	if(istype(A, /obj/item/ammo_box/magazine))
		return insert_mag(A, user)
	if(istype(A, /obj/item/suppressor))
		var/obj/item/suppressor/S = A
		if(!can_suppress)
			to_chat(user, "<span class='warning'>You can't seem to figure out how to fit [S] on [src]!</span>")
			return
		if(!user.is_holding(src))
			to_chat(user, "<span class='notice'>You need be holding [src] to fit [S] to it!</span>")
			return
		if(suppressed)
			to_chat(user, "<span class='warning'>[src] already has a suppressor!</span>")
			return
		if(user.transferItemToLoc(A, src))
			to_chat(user, "<span class='notice'>You screw [S] onto [src].</span>")
			install_suppressor(A)
			return
	return FALSE

/obj/item/gun/ballistic/proc/insert_mag(obj/item/ammo_box/magazine/AM, mob/user)
	if(!istype(AM, mag_type))
		return
	if(!magazine || tactical_reload)
		var/obj/item/ammo_box/magazine/oldmag = magazine
		if(user.transferItemToLoc(AM, src))
			magazine = AM
			if(oldmag)
				to_chat(user, span_notice("You perform a tactical reload on \the [src], replacing the [magazine_wording]."))
				user.put_in_hands(oldmag)
				oldmag.update_icon()
			else
				to_chat(user, span_notice("You load a new [magazine_wording] into \the [src]."))
			if(magazine.ammo_count())
				playsound(src, load_sound, 70, 1)
				if(!chambered)
					chamber_round()
					if(lock_back_sound)
						addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(playsound), src, lock_back_sound, 100, 1), 3)
			else
				playsound(src, load_empty_sound, 70, 1)
			magazine.update_icon()
			update_icon()
			if(user.is_holding(src))
				user.update_inv_hands()
			return TRUE
		else
			to_chat(user, span_warning("You cannot seem to get \the [src] out of your hands!"))
			return
	else
		to_chat(user, span_notice("There's already a [magazine_wording] in \the [src]."))

/obj/item/gun/ballistic/proc/install_suppressor(obj/item/suppressor/S)
	// this proc assumes that the suppressor is already inside src
	suppressed = S
	S.oldsound = fire_sound
	fire_sound = 'sound/weapons/gunshot_silenced.ogg'
	w_class += S.w_class //so pistols do not fit in pockets when suppressed
	update_icon()

/obj/item/gun/ballistic/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	if(loc == user)
		if(suppressed && can_unsuppress)
			var/obj/item/suppressor/S = suppressed
			if(!user.is_holding(src))
				return ..()
			to_chat(user, "<span class='notice'>You unscrew [suppressed] from [src].</span>")
			user.put_in_hands(suppressed)
			fire_sound = S.oldsound
			w_class -= S.w_class
			suppressed = null
			update_icon()
			return
	return ..()

/obj/item/gun/ballistic/attack_self(mob/living/user)
	var/obj/item/ammo_casing/AC = chambered //Find chambered round
	if(magazine)
		magazine.forceMove(drop_location())
		magazine.randomize_pixel_position(user)
		user.put_in_hands(magazine)
		magazine.update_icon()
		if(magazine.ammo_count())
			playsound(src, eject_sound, 70, 1)
		else
			playsound(src, eject_empty_sound, 70, 1)
		magazine = null
		to_chat(user, "<span class='notice'>You pull the magazine out of \the [src].</span>")
	else if(chambered)
		AC.forceMove(drop_location())
		AC.bounce_away()
		chambered = null
		to_chat(user, "<span class='notice'>You unload the round from \the [src]'s chamber.</span>")
		playsound(src, unlock_sound, 70, 1)
	else
		to_chat(user, "<span class='notice'>There's no magazine in \the [src].</span>")
	update_icon()
	return


/obj/item/gun/ballistic/examine(mob/user)
	. = ..()
	. += "It has [get_ammo()] round\s remaining."
	. += span_info("В боевом режиме у края проёма стреляйте по видимой цели внизу ЛКМ или ПКМ. Для обзора соседнего этажа удерживайте клавишу взгляда вверх или вниз.")

// Кнопка нужна при нажатии: события перетаскивания при автоогне могут не содержать button.
/mob/living/proc/vertical_fire_click(list/modifiers)
	if(!modifiers || modifiers[SHIFT_CLICK] || modifiers[CTRL_CLICK] || modifiers[ALT_CLICK] || modifiers[MIDDLE_CLICK] || modifiers["context_menu"])
		return FALSE
	var/button = modifiers["button"]
	if(modifiers[RIGHT_CLICK] || button == RIGHT_CLICK)
		if(modifiers[LEFT_CLICK] || (button && button != RIGHT_CLICK))
			return FALSE
	else if(button ? button != LEFT_CLICK : !modifiers[LEFT_CLICK])
		return FALSE
	return can_fire_vertically()

/mob/living/proc/can_fire_vertically()
	if(throw_mode || !isturf(loc) || !istype(get_active_held_item(), /obj/item/gun/ballistic))
		return FALSE
	if(looking_vertically)
		if(QDELETED(looking_holder) || looking_holder.z == z || (client && client.eye != looking_holder))
			return FALSE
	else if(!client || client.eye != src)
		return FALSE
	return SEND_SIGNAL(src, COMSIG_COMBAT_MODE_CHECK, COMBAT_MODE_ACTIVE)

// Прозрачный проём пропускает клик к полу под ним. При взгляде вверх целимся в эту же точку на этаже камеры.
/mob/living/proc/vertical_fire_target(atom/target)
	if(QDELETED(target) || (!isturf(target) && !isturf(target.loc)))
		return null
	if(!looking_vertically)
		// При обычном обзоре доступна только клетка непосредственно под прозрачным полом.
		if(target.z == z)
			return null
		var/turf/cover = GET_TURF_ABOVE(get_turf(target))
		if(cover?.z == z && cover.shows_level_below())
			return target
		return null
	if(QDELETED(looking_holder))
		return null
	if(target.z == looking_holder.z)
		return target
	if(looking_vertically == UP && target.z == z)
		var/turf/above = GET_TURF_ABOVE(get_turf(target))
		if(above?.z == looking_holder.z && above.shows_level_below())
			return above
	return null

// При взгляде используем проём камеры. При прямом клике вниз ищем край по направлению к цели.
/obj/item/gun/ballistic/proc/vertical_fire_origin(mob/living/user, atom/target)
	if(QDELETED(user) || !isturf(user.loc) || !user.is_holding(src) || user.incapacitated() || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return null
	if(!user.can_fire_vertically() || user.vertical_fire_target(target) != target)
		return null
	if(user.client && !in_view_range(user, target))
		return null
	var/direction = user.looking_vertically
	var/turf/entry
	var/turf/exit_turf
	if(direction)
		var/obj/effect/abstract/looking_holder/eye = user.looking_holder
		if(eye.owner != user || eye.look_direction != direction || !isturf(eye.loc))
			return null
		exit_turf = eye.loc
		entry = locate(exit_turf.x, exit_turf.y, user.z)
	else
		direction = DOWN
		entry = user.loc
		if(!entry.shows_level_below())
			entry = get_step_towards(entry, GET_TURF_ABOVE(get_turf(target)))
		exit_turf = GET_TURF_BELOW(entry)
	if(!entry || !exit_turf || exit_turf.z != target.z || !entry.Adjacent(user, mover = chambered?.BB))
		return null
	var/turf/opening = direction == UP ? exit_turf : entry
	// Снаряды заякорены, поэтому для проверки выхода используем оружие в руке.
	if(!opening.shows_level_below() || can_z_move(direction, entry, z_move_flags = NONE) != exit_turf)
		return null
	var/static/list/clear_objects = list(/obj/structure/railing)
	if(entry.is_blocked_turf(exclude_mobs = TRUE, ignore_atoms = clear_objects, type_list = TRUE) || exit_turf.is_blocked_turf(exclude_mobs = TRUE, ignore_atoms = clear_objects, type_list = TRUE))
		return null
	return exit_turf

/obj/item/gun/ballistic/proc/get_ammo(countchambered = 1)
	var/boolets = 0 //mature var names for mature people
	if (chambered && countchambered)
		boolets++
	if (magazine)
		boolets += magazine.ammo_count()
	return boolets

#define BRAINS_BLOWN_THROW_RANGE 3
#define BRAINS_BLOWN_THROW_SPEED 1
/obj/item/gun/ballistic/suicide_act(mob/living/user)
	var/obj/item/organ/brain/B = user.getorganslot(ORGAN_SLOT_BRAIN)
	if (B && chambered && chambered.BB && can_trigger_gun(user) && !chambered.BB.nodamage)
		user.visible_message("<span class='suicide'>[user] is putting the barrel of [src] in [user.ru_ego()] mouth.  It looks like [user.p_theyre()] trying to commit suicide!</span>")
		sleep(25)
		if(user.is_holding(src))
			var/turf/T = get_turf(user)
			if(!process_fire(user, user, FALSE, null, BODY_ZONE_HEAD))
				user.visible_message("<span class='suicide'>[user] panics and starts choking to death!</span>")
				return(OXYLOSS)
			user.visible_message("<span class='suicide'>[user] blows [user.ru_ego()] brain[user.p_s()] out with [src]!</span>")
			playsound(src, 'sound/weapons/dink.ogg', 30, 1)
			var/turf/target = get_ranged_target_turf(user, turn(user.dir, 180), BRAINS_BLOWN_THROW_RANGE)
			B.Remove()
			B.forceMove(T)
			if(iscarbon(user))
				var/mob/living/carbon/C = user
				B.add_blood_DNA(C.dna, C.diseases)
			var/datum/callback/gibspawner = CALLBACK(user, TYPE_PROC_REF(/mob/living, spawn_gibs), FALSE, B)
			B.throw_at(target, BRAINS_BLOWN_THROW_RANGE, BRAINS_BLOWN_THROW_SPEED, callback=gibspawner)
			return(BRUTELOSS)
		else
			user.visible_message("<span class='suicide'>[user] panics and starts choking to death!</span>")
			return(OXYLOSS)
	else
		user.visible_message("<span class='suicide'>[user] is pretending to blow [user.ru_ego()] brain[user.p_s()] out with [src]! It looks like [user.p_theyre()] trying to commit suicide!</b></span>")
		playsound(src, "gun_dry_fire", 30, 1)
		return (OXYLOSS)
#undef BRAINS_BLOWN_THROW_SPEED
#undef BRAINS_BLOWN_THROW_RANGE

/obj/item/gun/ballistic/proc/sawoff(mob/user)
	if(sawn_off)
		to_chat(user, "<span class='warning'>\The [src] is already shortened!</span>")
		return
	user.DelayNextAction(CLICK_CD_MELEE)
	user.visible_message("[user] begins to shorten \the [src].", "<span class='notice'>You begin to shorten \the [src]...</span>")

	//if there's any live ammo inside the gun, makes it go off
	if(blow_up(user))
		user.visible_message("<span class='danger'>\The [src] goes off!</span>", "<span class='danger'>\The [src] goes off in your face!</span>")
		return

	if(do_after(user, 30, target = src))
		if(sawn_off)
			return
		user.visible_message("[user] shortens \the [src]!", "<span class='notice'>You shorten \the [src].</span>")
		name = "sawn-off [src.name]"
		desc = sawn_desc
		w_class = WEIGHT_CLASS_NORMAL
		item_state = sawn_item_state
		slot_flags &= ~ITEM_SLOT_BACK	//you can't sling it on your back
		slot_flags |= ITEM_SLOT_BELT		//but you can wear it on your belt (poorly concealed under a trenchcoat, ideally)
		sawn_off = TRUE
		update_icon()
		return TRUE

/// is something supposed to happen here?
/obj/item/gun/ballistic/proc/on_sawoff(mob/user)
	return

// Sawing guns related proc
/obj/item/gun/ballistic/proc/blow_up(mob/user)
	. = 0
	for(var/obj/item/ammo_casing/AC as anything in magazine.ammo_list())
		if(AC.BB && process_fire(user, user, FALSE))
			. = 1


/obj/item/suppressor
	name = "suppressor"
	desc = "A syndicate small-arms suppressor for maximum espionage."
	icon = 'icons/obj/guns/projectile.dmi'
	icon_state = "suppressor"
	w_class = WEIGHT_CLASS_TINY
	var/oldsound = null


/obj/item/suppressor/specialoffer
	name = "cheap suppressor"
	desc = "A foreign knock-off suppressor, it feels flimsy, cheap, and brittle. Still fits some weapons."


/obj/item/gun/ballistic/proc/swarmer_unload(mob/living/victim)
	if(!magazine)
		return
	if(!istype(magazine, /obj/item/ammo_box/magazine/internal))
		var/obj/item/ammo_box/magazine/removed_magazine = magazine
		magazine = null
		removed_magazine.forceMove(get_turf(victim))
	else
		var/turf/drop_turf = get_turf(victim)
		while(magazine.ammo_count())
			var/obj/item/ammo_casing/round = magazine.get_round()
			if(!round)
				break
			round.forceMove(drop_turf)
	if(chambered)
		chambered.forceMove(get_turf(victim))
		chambered = null
	update_icon()
