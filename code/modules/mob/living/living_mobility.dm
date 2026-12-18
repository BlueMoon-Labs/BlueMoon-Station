
//Stuff like mobility flag updates, resting updates, etc.

//Force-set resting variable, without needing to resist/etc.
/mob/living/proc/set_resting(new_resting, silent = FALSE, updating = TRUE)
	if(new_resting && HAS_TRAIT(src, TRAIT_MOBILITY_NOREST)) //forcibly block resting from all sources - BE CAREFUL WITH THIS TRAIT
		return

	if(new_resting && HAS_TRAIT(src, TRAIT_FLOORED))
		return

	if(new_resting == resting)
		return

	. = resting
	resting = new_resting
	if(!silent)
		to_chat(src, "<span class='notice'>Вы [resting? "устало падаете" : "поднимаетесь"].</span>")
	if(resting) // Легли
		if(SSholidays.holidays && SSholidays.holidays[APRIL_FOOLS] && prob(10))
			emote("fart")
		SEND_SIGNAL(src, COMSIG_LIVING_RESTING)
	update_resting(updating)

/mob/living/proc/update_resting(update_mobility = TRUE)
	if(update_mobility)
		update_mobility()

	update_icon()
	update_rest_hud_icon()
	update_action_buttons()

//Force mob to rest, does NOT do stamina damage.
//It's really not recommended to use this proc to give feedback, hence why silent is defaulting to true.
/mob/living/proc/KnockToFloor(disarm_items = FALSE, silent = TRUE, updating = TRUE)
	if(!silent && !resting)
		to_chat(src, "<span class='warning'>You are knocked to the floor!</span>")
	set_resting(TRUE, TRUE, updating)
	if(disarm_items)
		drop_all_held_items()

/mob/living/proc/lay_down()
	set name = "Rest"
	set category = "IC"
	if(client?.prefs?.autostand)
		(combat_flags ^= COMBAT_FLAG_INTENTIONALLY_RESTING)
		to_chat(src, "<span class='notice'>You are now attempting to [(combat_flags & COMBAT_FLAG_INTENTIONALLY_RESTING) ? "[!resting ? "lay down and ": ""]stay down" : "[resting ? "get up and ": ""]stay up"].</span>")
		if((combat_flags & COMBAT_FLAG_INTENTIONALLY_RESTING) && !resting)
			set_resting(TRUE, FALSE)
		else
			resist_a_rest()
	else
		if(!resting)
			set_resting(TRUE, FALSE)
		else
			resist_a_rest()

/mob/living/proc/resist_a_rest(automatic = FALSE, ignoretimer = FALSE) //Lets mobs resist out of resting. Major QOL change with combat reworks.
	set_resting(FALSE, TRUE)
	return TRUE

//Машиночитаемое положение тела (в отличие от пиксельного lying). Вызывается
//только из update_mobility(): ранний выход при неизменном значении обязателен -
//иначе это налог на каждого карбона каждый тик Life.
/mob/living/proc/set_body_position(new_position)
	if(body_position == new_position)
		return
	body_position = new_position
	SEND_SIGNAL(src, COMSIG_LIVING_SET_BODY_POSITION)

//Updates canmove, lying and icons. Could perhaps do with a rename but I can't think of anything to describe it.
//Robots, animals and brains have their own version so don't worry about them
/mob/living/proc/update_mobility()
	if(HAS_TRAIT_FROM(src, TRAIT_MUTE, TIMESTOP_TRAIT)) //нельзя падать, будучи замороженным
		return
	var/stat_softcrit = stat == SOFT_CRIT
	var/stat_conscious = (stat == CONSCIOUS) || stat_softcrit

	var/conscious = !IsUnconscious() && stat_conscious && !HAS_TRAIT(src, TRAIT_DEATHCOMA)

	var/has_arms = get_num_arms()
	var/has_legs = get_num_supporting_limbs()
	var/ignore_legs = get_leg_ignore()
	var/stun = IsStun()
	var/paralyze = IsParalyzed()
	var/knockdown = IsKnockdown()
	var/daze = IsDazed()
	var/immobilize = IsImmobilized()

	var/chokehold = pulledby && pulledby.grab_state >= GRAB_NECK
	var/restrained = restrained()
	var/pinned = resting && pulledby && pulledby.grab_state >= GRAB_AGGRESSIVE // Cit change - adds pinning for aggressive-grabbing people on the ground
	var/has_limbs = has_arms || ignore_legs || has_legs
	var/canmove = !immobilize && !stun && conscious && !paralyze && (!stat_softcrit || !pulledby) && !chokehold && !IsFrozen() && has_limbs && !pinned && !(combat_flags & COMBAT_FLAG_HARD_STAMCRIT)
	var/canresist = !stun && conscious && !stat_softcrit && !paralyze && has_limbs && !(combat_flags & COMBAT_FLAG_HARD_STAMCRIT)

	if(canmove)
		mobility_flags |= MOBILITY_MOVE
	else
		mobility_flags &= ~MOBILITY_MOVE

	if(canresist)
		mobility_flags |= MOBILITY_RESIST
	else
		mobility_flags &= ~MOBILITY_RESIST

	var/canstand_involuntary = conscious && !stat_softcrit && !knockdown && !chokehold && !paralyze && (ignore_legs || has_legs) && !(buckled && buckled.buckle_lying) && !(combat_flags & COMBAT_FLAG_HARD_STAMCRIT)
	var/canstand = canstand_involuntary && !resting

//	var/should_be_lying = !canstand && !HAS_TRAIT(src, TRAIT_MOBILITY_NOREST) //SPLURT edit
	var/should_be_lying = HAS_TRAIT(src, TRAIT_FLOORED) || !(canstand || HAS_TRAIT(src, TRAIT_MOBILITY_NOREST))
	if(buckled)
		if(buckled.buckle_lying != -1)
			should_be_lying = buckled.buckle_lying

	if(HAS_TRAIT(src, TRAIT_FORCED_STANDING))
		should_be_lying = FALSE

	if(should_be_lying)
		set_body_position(LYING_DOWN)
		mobility_flags &= ~MOBILITY_STAND
		setMovetype(movement_type | CRAWLING)
		if(!lying) //force them on the ground
			// BLUEMOON EDIT START
			if(should_be_lying > 1)
				lying = should_be_lying
			else
				switch(dir)
					if(NORTH, SOUTH)
						lying = pick(90, 270)
					if(EAST)
						lying = 90
					else //West
						lying = 270
			// BLUEMOON EDIT END
			if(has_gravity() && !buckled)
				playsound(src, "bodyfall", 20, 1)
	else
		set_body_position(STANDING_UP)
		setMovetype(movement_type & ~CRAWLING)
		mobility_flags |= MOBILITY_STAND
		lying = 0

	var/new_body_position = should_be_lying ? LYING_DOWN : STANDING_UP
	if(body_position != new_body_position)
		body_position = new_body_position
		SEND_SIGNAL(src, COMSIG_LIVING_SET_BODY_POSITION)

	if(restrained || incapacitated())
		mobility_flags &= ~MOBILITY_UI
		if(should_be_lying)
			mobility_flags &= ~MOBILITY_PULL
	else
		mobility_flags |= MOBILITY_UI|MOBILITY_PULL

	var/canitem_general = !paralyze && !stun && conscious && !(stat_softcrit) && !chokehold && !restrained && has_arms && !HAS_TRAIT(src, TRAIT_HANDS_BLOCKED) && !(combat_flags & COMBAT_FLAG_HARD_STAMCRIT)
	if(canitem_general)
		mobility_flags |= (MOBILITY_USE | MOBILITY_PICKUP | MOBILITY_STORAGE | MOBILITY_HOLD)
	else
		mobility_flags &= ~(MOBILITY_USE | MOBILITY_PICKUP | MOBILITY_STORAGE | MOBILITY_HOLD)

	if(HAS_TRAIT(src, TRAIT_MOBILITY_NOMOVE))
		mobility_flags &= ~(MOBILITY_MOVE)
	if(HAS_TRAIT(src, TRAIT_MOBILITY_NOPICKUP))
		mobility_flags &= ~(MOBILITY_PICKUP)
	if(HAS_TRAIT(src, TRAIT_MOBILITY_NOUSE))
		mobility_flags &= ~(MOBILITY_USE)

	if(daze)
		mobility_flags &= ~(MOBILITY_USE)

	//Handle update-effects.
	// BLUEMOON EDIT - флаг mesa_no_disarm запрещает выбивание предметов из рук
	// при потере MOBILITY_HOLD (удар/камень танка Мезы: стан есть, оружие остаётся).
	if(!CHECK_MOBILITY(src, MOBILITY_HOLD) && !mesa_no_disarm)
		drop_all_held_items()
	if(!CHECK_MOBILITY(src, MOBILITY_PULL))
		if(pulling)
			stop_pulling()
	if(!CHECK_MOBILITY(src, MOBILITY_UI))
		unset_machine()

	if(isliving(pulledby))
		var/mob/living/L = pulledby
		L.update_pull_movespeed()

	//Handle lying down, voluntary or involuntary
	update_density()
	var/old_layer = layer
	if(lying)
		set_resting(TRUE, TRUE, FALSE)
		if(get_unshifted_layer() == initial(layer)) //to avoid special cases like hiding larvas.
			layer = LYING_MOB_LAYER //so mob lying always appear behind standing mobs
	else
		if(get_unshifted_layer() == LYING_MOB_LAYER)
			layer = initial(layer)
	if(layer != old_layer)
		if(isliving(pulledby))
			var/mob/living/puller = pulledby
			puller.update_pull_layer(src)
		if(isliving(pulling))
			update_pull_layer(pulling)
	update_transform()
	lying_prev = lying

	//Handle citadel autoresist
	//`resting` в гейте обязателен: resist_a_rest() первым делом возвращает FALSE,
	//если моб и так стоит, а BiologicalLife зовёт update_mobility() каждый тик -
	//то есть на каждого стоящего игрока с автовставанием ставился таймер-пустышка
	//(в проде ~70 аллокаций каждые 2с, чистый налог на SStimer).
	if(resting && CHECK_MOBILITY(src, MOBILITY_MOVE) && !(combat_flags & COMBAT_FLAG_INTENTIONALLY_RESTING) && canstand_involuntary && iscarbon(src) && client?.prefs?.autostand)//CIT CHANGE - adds autostanding as a preference
		addtimer(CALLBACK(src, PROC_REF(resist_a_rest), TRUE), 0, TIMER_DELETE_ME) //CIT CHANGE - ditto

	// Movespeed mods based on arms/legs quantity
	if(!get_leg_ignore())
		var/limbless_slowdown = 0
		// These checks for <2 should be swapped out for something else if we ever end up with a species with more than 2
		if(has_legs < 2)
			limbless_slowdown += 6 - (has_legs * 3)
			if(!has_legs && has_arms < 2)
				limbless_slowdown += 6 - (has_arms * 3)
		if(limbless_slowdown)
			add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/limbless, multiplicative_slowdown = limbless_slowdown)
		else
			remove_movespeed_modifier(/datum/movespeed_modifier/limbless)

	//Безусловного update_movespeed() здесь больше нет. Всё, что этот проц может
	//поменять в скорости, обновляет её само и только при реальном изменении:
	//setMovetype() (CRAWLING) выходит по isnull(.), add_or_update_variable_...
	//сравнивает значение, remove_movespeed_modifier - наличие ключа. Снятые с рук
	//предметы проходят через update_equipment_speed_mods(). Полный пересчёт кэша
	//модификаторов на каждого карбона каждый Life-тик был чистым налогом.
	return mobility_flags
