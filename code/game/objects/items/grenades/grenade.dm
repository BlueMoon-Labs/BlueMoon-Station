/obj/item/grenade
	name = "grenade"
	desc = "С настраиваемым таймером взвода."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/grenade.dmi'
	icon_state = "grenade"
	item_state = "flashbang"
	lefthand_file = 'icons/mob/inhands/equipment/security_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/security_righthand.dmi'
	throw_speed = 3
	throw_range = 7
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BELT
	resistance_flags = FLAMMABLE
	max_integrity = 40
	var/active = 0
	var/det_time = 50
	var/display_timer = 1
	var/clumsy_check = GRENADE_CLUMSY_FUMBLE
	var/sticky = FALSE
	// I moved the explosion vars and behavior to base grenades because we want all grenades to call [/obj/item/grenade/proc/prime] so we can send COMSIG_GRENADE_PRIME
	///how big of a devastation explosion radius on prime
	var/ex_dev = 0
	///how big of a heavy explosion radius on prime
	var/ex_heavy = 0
	///how big of a light explosion radius on prime
	var/ex_light = 0
	///how big of a flame explosion radius on prime
	var/ex_flame = 0
	///who primed/activated this grenade — passed to explosion for combat logging
	var/mob/living/primed_by

	// dealing with creating a [/datum/component/pellet_cloud] on prime
	/// if set, will spew out projectiles of this type
	var/shrapnel_type
	/// the higher this number, the more projectiles are created as shrapnel
	var/shrapnel_radius
	var/shrapnel_initialized

/obj/item/grenade/suicide_act(mob/living/carbon/user)
	user.visible_message(span_suicide("[user] взводит [src], а затем глотает! Похоже что [user.ru_who()] пытается покончить с собой!"))
	if(shrapnel_type && shrapnel_radius)
		shrapnel_initialized = TRUE
		AddComponent(/datum/component/pellet_cloud, projectile_type=shrapnel_type, magnitude=shrapnel_radius)
	playsound(src, 'sound/items/eatfood.ogg', 50, 1)
	preprime(user, det_time)
	user.transferItemToLoc(src, user, TRUE)//>eat a grenade set to 5 seconds >rush captain
	sleep(det_time)//so you dont die instantly
	return BRUTELOSS

/obj/item/grenade/deconstruct(disassembled = TRUE)
	if(!disassembled)
		prime()
	if(!QDELETED(src))
		qdel(src)

/obj/item/grenade/proc/botch_check(mob/living/carbon/human/user)
	var/clumsy = HAS_TRAIT(user, TRAIT_CLUMSY)
	if(clumsy)
		if(clumsy_check == GRENADE_CLUMSY_FUMBLE && prob(50))
			to_chat(user, span_warning("Хм? Как эта штуковина работает?"))
			preprime(user, 5, FALSE)
			return TRUE
	else if(clumsy_check == GRENADE_NONCLUMSY_FUMBLE && !(user.mind && HAS_TRAIT(user.mind, TRAIT_CLOWN_MENTALITY)))
		to_chat(user, span_warning("Вы дёрнули чеку [src]. Прикреплённая розовая лента говорит вам: [span_clown("HONK")]."))
		preprime(user, 5, FALSE)
		return TRUE

	else if(sticky && prob(50)) // to add risk to sticky tape grenade cheese, no return cause we still prime as normal after
		to_chat(user, span_warning("Какого... [src] прилипла к вашей руке!"))
		ADD_TRAIT(src, TRAIT_NODROP, STICKY_NODROP)

/obj/item/grenade/examine(mob/user)
	. = ..()
	if(display_timer)
		if(det_time > 1)
			. += "Таймер настроен на [DisplayTimeText(det_time)]."
		else
			. += "Таймер [src] настроен на мгновенную детонацию."


/obj/item/grenade/attack_self(mob/user)
	if(HAS_TRAIT(src, TRAIT_NODROP))
		to_chat(user, span_notice("Вы отдираете [src] со своей руки..."))
		if(do_after(user, 70, target=src))
			to_chat(user, span_notice("Вам удалось отлепить [src] от своей руки."))
			REMOVE_TRAIT(src, TRAIT_NODROP, STICKY_NODROP)

		return

	if(!active)
		if(!botch_check(user)) // if they botch the prime, it'll be handled in botch_check
			preprime(user)

/obj/item/grenade/proc/log_grenade(mob/user, turf/T)
	log_game("[key_name(user)] has primed \a [src] for detonation at [AREACOORD(T)].")
	if(is_antag_training_atom(src))
		return
	var/message = "[ADMIN_LOOKUPFLW(user)]) has primed \a [src] for detonation at [ADMIN_VERBOSEJMP(T)]"
	add_bomber_message(message)
	message_admins(message)

/obj/item/grenade/proc/preprime(mob/user, delayoverride, msg = TRUE, volume = 60)
	var/turf/T = get_turf(src)
	log_grenade(user, T) //Inbuilt admin procs already handle null users
	primed_by = user
	if(user)
		add_fingerprint(user)
		if(iscarbon(user))
			var/mob/living/carbon/C = user
			C.throw_mode_on()
		if(msg)
			to_chat(user, span_warning("Вы взвели [src]! [DisplayTimeText(det_time)]!"))
	playsound(src, 'sound/weapons/armbomb.ogg', volume, 1)
	active = TRUE
	icon_state = initial(icon_state) + "_active"
	var/fuse = isnull(delayoverride) ? det_time : delayoverride
	addtimer(CALLBACK(src, PROC_REF(prime)), fuse)
	SEND_SIGNAL(src, COMSIG_GRENADE_ARMED, fuse)
	GLOB.ai_hazards.add_hazard(src, fuse, ai_hazard_radius())

/obj/item/grenade/proc/prime(mob/living/lanced_by)
	var/turf/T = get_turf(src)
	log_game("Grenade detonation at [AREACOORD(T)], location <b>[loc]</b>")

	if(shrapnel_type && shrapnel_radius && !shrapnel_initialized) // add a second check for adding the component in case whatever triggered the grenade went straight to prime (badminnery for example)
		shrapnel_initialized = TRUE
		AddComponent(/datum/component/pellet_cloud, projectile_type=shrapnel_type, magnitude=shrapnel_radius)

	SEND_SIGNAL(src, COMSIG_GRENADE_PRIME, lanced_by)
	if(ex_dev || ex_heavy || ex_light || ex_flame)
		explosion(loc, ex_dev, ex_heavy, ex_light, flame_range = ex_flame, attacker = primed_by)

/obj/item/grenade/proc/update_mob()
	if(ismob(loc))
		var/mob/M = loc
		M.dropItemToGround(src)
	else if(isitem(loc))
		var/obj/item/I = loc
		I.grenade_prime_react(src)

/obj/item/grenade/screwdriver_act(mob/living/user, obj/item/I, tool_behaviour)
	switch(det_time)
		if(1)
			det_time = 3 SECONDS
			to_chat(user, span_notice("Вы настроили время взведения [name] на 3 секунды."))
		if(3 SECONDS)
			det_time = 5 SECONDS
			to_chat(user, span_notice("Вы настроили время взведения [name] на 5 секунд."))
		if(5 SECONDS)
			det_time = 1
			to_chat(user, span_notice("Вы настроили [name] на мгновенный взвод детонатора."))
	add_fingerprint(user)

/obj/item/grenade/attack_paw(mob/user)
	return attack_hand(user)

/obj/item/grenade/attack_hand(mob/user)
	if(HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, span_notice("Я не хочу держать [src]... Вдруг это приведёт к катастрофическим последствиям?"))
		return
	. = ..()

/obj/item/grenade/run_block(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, final_block_chance, list/block_return)
	if(attack_type & ATTACK_TYPE_PROJECTILE)
		var/obj/item/projectile/P = object
		if(damage && !P.nodamage && (P.damage_type != STAMINA) && prob(15))
			owner.visible_message(span_danger("[attack_text] попадает в [src] в руке [owner], взводя детонатор! В яблочко!"))
			prime()
			return BLOCK_SUCCESS | BLOCK_PHYSICAL_EXTERNAL
	return ..()

/obj/item/proc/grenade_prime_react(obj/item/grenade/nade)
	return
