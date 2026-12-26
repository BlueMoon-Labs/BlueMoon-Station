/* Parrots!
 * Contains
 * 		Defines
 *		Inventory (headset stuff)
 *		Attack responces
 *		AI
 *		Procs / Verbs (usable by players)
 *		Sub-types
 *		Hear & say (the things we do for gimmicks)
 */

/*
 * Defines
 */

//Only a maximum of one action and one intent should be active at any given time.
//Actions
#define PARROT_PERCH	(1<<0)	//Sitting/sleeping, not moving
#define PARROT_SWOOP	(1<<1)	//Moving towards or away from a target
#define PARROT_WANDER	(1<<2)	//Moving without a specific target in mind

//Intents
#define PARROT_STEAL	(1<<3)	//Flying towards a target to steal it/from it
#define PARROT_ATTACK	(1<<4)	//Flying towards a target to attack it
#define PARROT_RETURN	(1<<5)	//Flying towards its perch
#define PARROT_FLEE		(1<<6)	//Flying away from its attacker

// Poly's memory, hoarding and haunting behaviour.
/// Maximum number of player phrases Poly can remember.
#define MAX_SPEECH_BUFFER_SIZE 500
/// Chance to ignore radio chatter while memorising phrases.
#define RADIO_IGNORE_CHANCE 10
/// Cooldown between forced phrases (pet / injury).
#define FORCED_SPEECH_COOLDOWN_DURATION 5 SECONDS
/// How far from the nest Poly looks for loot and a place to stash it.
#define POLY_HOARD_RANGE 9

#define POLY_DEFAULT "default"
#define POLY_LONGEST_SURVIVAL "longest_survival"
#define POLY_BEATING_DEATHSTREAK "longest_deathstreak"
#define POLY_CONSECUTIVE_ROUND "consecutive_round"
#define POLY_POSSESS_FILTER "poly_possess_filter"
#define POLY_POSSESS_GLOW "#522059"


/mob/living/simple_animal/parrot
	name = "parrot"
	desc = "Попугай пищит: \"Это попугай! БАВВК!\"" //'
	icon = 'icons/mob/animal.dmi'
	icon_state = "parrot_fly"
	icon_living = "parrot_fly"
	icon_dead = "parrot_dead"
	var/icon_sit = "parrot_sit"
	density = FALSE
	health = 80
	maxHealth = 80
	pass_flags = PASSTABLE | PASSMOB

	speak = list("Hi!","Hello!","Cracker?","BAWWWWK george mellons griffing me!")
	speak_emote = list("squawks","says","yells")
	emote_hear = list("squawks.","bawks!")
	emote_see = list("flutters its wings.")

	vocal_bark_id = "banjoc4"
	vocal_pitch = 1.4
	vocal_pitch_range = 0.4

	speak_chance = 1 //1% (1 in 100) chance every tick; So about once per 150 seconds, assuming an average tick is 1.5s
	turns_per_move = 5
	butcher_results = list(/obj/item/reagent_containers/food/snacks/cracker/ = 1)
	melee_damage_upper = 10
	melee_damage_lower = 5

	response_help_continuous = "pets"
	response_help_simple = "pet"
	response_disarm_continuous = "gently moves aside"
	response_disarm_simple = "gently move aside"
	response_harm_continuous = "swats"
	response_harm_simple = "swat"
	stop_automated_movement = 1
	a_intent = INTENT_HARM //parrots now start "aggressive" since only player parrots will nuzzle.
	attack_verb_continuous = "chomps"
	attack_verb_simple = "chomp"
	friendly_verb_continuous = "grooms"
	friendly_verb_simple = "groom"
	mob_size = MOB_SIZE_SMALL
	movement_type = FLYING

	var/parrot_damage_upper = 10
	var/parrot_state = PARROT_WANDER //Hunt for a perch when created
	var/parrot_sleep_max = 25 //The time the parrot sits while perched before looking around. Mosly a way to avoid the parrot's AI in life() being run every single tick.
	var/parrot_sleep_dur = 25 //Same as above, this is the var that physically counts down
	var/parrot_dam_zone = list(BODY_ZONE_CHEST, BODY_ZONE_HEAD, BODY_ZONE_L_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_ARM, BODY_ZONE_R_LEG) //For humans, select a bodypart to attack

	var/parrot_speed = 5 //"Delay in world ticks between movement." according to byond. Yeah, that's BS but it does directly affect movement. Higher number = slower.
	var/parrot_lastmove = null //Updates/Stores position of the parrot while it's moving
	var/parrot_stuck = 0	//If parrot_lastmove hasnt changed, this will increment until it reaches parrot_stuck_threshold
	var/parrot_stuck_threshold = 10 //if this == parrot_stuck, it'll force the parrot back to wandering

	var/list/speech_buffer = list()
	var/speech_shuffle_rate = 20
	var/list/available_channels = list()

	//Headset for Polly to yell at engineers :)
	var/obj/item/radio/headset/ears = null
	/// spawns with headset
	var/spawns_with_headset = FALSE

	//The thing the parrot is currently interested in. This gets used for items the parrot wants to pick up, mobs it wants to steal from,
	//mobs it wants to attack or mobs that have attacked it
	var/atom/movable/parrot_interest = null

	//Parrots will generally sit on their perch unless something catches their eye.
	//These vars store their preffered perch and if they dont have one, what they can use as a perch
	var/obj/parrot_perch = null
	var/obj/desired_perches = list(/obj/structure/frame/computer, 		/obj/structure/displaycase, \
									/obj/structure/filingcabinet,		/obj/machinery/teleport, \
									/obj/machinery/computer,			/obj/machinery/clonepod, \
									/obj/machinery/dna_scannernew,		/obj/machinery/telecomms, \
									/obj/machinery/nuclearbomb,			/obj/machinery/particle_accelerator, \
									/obj/machinery/recharge_station,	/obj/machinery/smartfridge, \
									/obj/machinery/suit_storage_unit)

	//Parrots are kleptomaniacs. This variable ... stores the item a parrot is holding.
	var/obj/item/held_item = null

	/// Items a parrot will never bother picking up. Radios just cause trouble.
	var/static/list/ignore_items = typecacheof(list(/obj/item/radio))

	/// Mobs that befriended us with crackers - friends don't get robbed.
	var/list/poly_allies = list()

	/// Prevents petting/injury speech from being abused to flood chat.
	COOLDOWN_DECLARE(forced_speech_cooldown)


/mob/living/simple_animal/parrot/Initialize(mapload)
	. = ..()
	if(spawns_with_headset)
		if(!ears)
			var/headset = pick(/obj/item/radio/headset/headset_sec, \
							/obj/item/radio/headset/headset_eng, \
							/obj/item/radio/headset/headset_med, \
							/obj/item/radio/headset/headset_sci, \
							/obj/item/radio/headset/headset_cargo)
			ears = new headset(src)

	parrot_sleep_dur = parrot_sleep_max //In case someone decides to change the max without changing the duration var

	add_verb(src, list(/mob/living/simple_animal/parrot/proc/steal_from_ground, \
			  /mob/living/simple_animal/parrot/proc/steal_from_mob, \
			  /mob/living/simple_animal/parrot/verb/drop_held_item_player, \
			  /mob/living/simple_animal/parrot/proc/perch_player, \
			  /mob/living/simple_animal/parrot/proc/toggle_mode, \
			  /mob/living/simple_animal/parrot/proc/perch_mob_player, \
			  /mob/living/proc/lay_down))

/mob/living/simple_animal/parrot/Destroy()
	if(ears)
		QDEL_NULL(ears)
	return ..()

/mob/living/simple_animal/parrot/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/mob_holder, worn_state = "parrot_fly", inv_slots = mob_size <= MOB_SIZE_SMALL ? (ITEM_SLOT_HEAD | ITEM_SLOT_NECK) : NONE)
	AddElement(/datum/element/strippable, GLOB.strippable_parrot_items)

/mob/living/simple_animal/parrot/examine(mob/user)
	. = ..()
	if(stat)
		. += pick("This parrot is no more.", "This is a late parrot.", "This is an ex-parrot.")

/mob/living/simple_animal/parrot/death(gibbed)
	if(held_item)
		held_item.forceMove(drop_location())
		held_item = null
	walk(src,0)

	if(buckled)
		buckled.unbuckle_mob(src,force=1)
	buckled = null
	pixel_x = initial(pixel_x)
	pixel_y = initial(pixel_y)

	..(gibbed)

/mob/living/simple_animal/parrot/get_status_tab_items()
	. = ..()
	. += ""
	. += "Held Item: [held_item]"
	. += "Mode: [a_intent]"

/mob/living/simple_animal/parrot/Hear(message, atom/movable/speaker, message_langs, raw_message, radio_freq, list/spans, message_mode, atom/movable/source)
	. = ..()
	if(speaker == src) //If a parrot squawks in the woods and no one is around to hear it, does it make a sound? This code says yes!
		if(!client)
			return message
		return

	if(radio_freq && prob(RADIO_IGNORE_CHANCE)) // Skip a small slice of radio chatter.
		return

	if(prob(50))
		if(speech_buffer.len >= MAX_SPEECH_BUFFER_SIZE)
			speech_buffer -= pick(speech_buffer)
		speech_buffer |= html_decode(raw_message)

/mob/living/simple_animal/parrot/radio(message, message_mode, list/spans, language) //literally copied from human/radio(), but there's no other way to do this. at least it's better than it used to be.
	. = ..()
	if(. != 0)
		return .

	switch(message_mode)
		if(MODE_HEADSET)
			if (ears)
				ears.talk_into(src, message, , spans, language)
			return ITALICS | REDUCE_RANGE

		if(MODE_DEPARTMENT)
			if (ears)
				ears.talk_into(src, message, message_mode, spans, language)
			return ITALICS | REDUCE_RANGE

	if(message_mode in GLOB.radiochannels)
		if(ears)
			ears.talk_into(src, message, message_mode, spans, language)
			return ITALICS | REDUCE_RANGE

	return FALSE

GLOBAL_LIST_INIT(strippable_parrot_items, create_strippable_list(list(
	/datum/strippable_item/parrot_headset,
)))

/datum/strippable_item/parrot_headset
	key = STRIPPABLE_ITEM_PARROT_HEADSET

/datum/strippable_item/parrot_headset/get_item(atom/source)
	var/mob/living/simple_animal/parrot/parrot_source = source
	return istype(parrot_source) ? parrot_source.ears : null

/datum/strippable_item/parrot_headset/try_equip(atom/source, obj/item/equipping, mob/user)
	. = ..()
	if (!.)
		return FALSE

	if (!istype(equipping, /obj/item/radio/headset))
		to_chat(user, "<span class='warning'>[equipping] won't fit!</span>")
		return FALSE

	return TRUE

// There is no delay for putting a headset on a parrot.
/datum/strippable_item/parrot_headset/start_equip(atom/source, obj/item/equipping, mob/user)
	if(get_obscuring(source) == STRIPPABLE_OBSCURING_COMPLETELY)
		return FALSE
	return TRUE

/datum/strippable_item/parrot_headset/finish_equip(atom/source, obj/item/equipping, mob/user)
	if(!..())
		return FALSE
	var/obj/item/radio/headset/radio = equipping
	if (!istype(radio))
		return FALSE

	var/mob/living/simple_animal/parrot/parrot_source = source
	if (!istype(parrot_source))
		return FALSE

	if (!user.transferItemToLoc(radio, source))
		return FALSE

	parrot_source.ears = radio

	to_chat(user, "<span class='notice'>You fit [radio] onto [source].</span>")

	parrot_source.update_available_channels()


/mob/living/simple_animal/parrot/proc/update_available_channels()
	available_channels.Cut()

	if(!ears)
		return

	for(var/channel in ears.channels)
		var/channel_to_add

		switch(channel)
			if(RADIO_CHANNEL_ENGINEERING)
				channel_to_add = RADIO_TOKEN_ENGINEERING
			if(RADIO_CHANNEL_COMMAND)
				channel_to_add = RADIO_TOKEN_COMMAND
			if(RADIO_CHANNEL_SECURITY)
				channel_to_add = RADIO_TOKEN_SECURITY
			if(RADIO_CHANNEL_SCIENCE)
				channel_to_add = RADIO_TOKEN_SCIENCE
			if(RADIO_CHANNEL_MEDICAL)
				channel_to_add = RADIO_TOKEN_MEDICAL
			if(RADIO_CHANNEL_SUPPLY)
				channel_to_add = RADIO_TOKEN_SUPPLY
			if(RADIO_CHANNEL_SERVICE)
				channel_to_add = RADIO_TOKEN_SERVICE

		if(channel_to_add)
			available_channels += channel_to_add

	if(ears.translate_binary)
		available_channels.Add(MODE_TOKEN_BINARY)


/mob/living/simple_animal/parrot/proc/get_available_channels()
	return available_channels

/datum/strippable_item/parrot_headset/start_unequip(atom/source, mob/user)
	. = ..()
	if (!.)
		return FALSE

	var/mob/living/simple_animal/parrot/parrot_source = source
	if (!istype(parrot_source))
		return

	if (!parrot_source.stat)
		parrot_source.say("[parrot_source.available_channels.len ? "[pick(parrot_source.available_channels)] " : null]BAWWWWWK LEAVE THE HEADSET BAWKKKKK!")

	return TRUE

/datum/strippable_item/parrot_headset/finish_unequip(atom/source, mob/user)
	..()
	var/mob/living/simple_animal/parrot/parrot_source = source
	if (!istype(parrot_source))
		return

	finish_unequip_mob(parrot_source.ears, parrot_source, user)
	parrot_source.ears = null
	parrot_source.update_available_channels()

/*
 * Attack responces
 */
//Humans, monkeys, aliens
/mob/living/simple_animal/parrot/on_attack_hand(mob/living/carbon/M)
	..()
	if(client)
		return
	if(!stat && M.a_intent == INTENT_HARM)

		icon_state = icon_living //It is going to be flying regardless of whether it flees or attacks

		if(parrot_state == PARROT_PERCH)
			parrot_sleep_dur = parrot_sleep_max //Reset it's sleep timer if it was perched

		parrot_interest = M
		parrot_state = PARROT_SWOOP //The parrot just got hit, it WILL move, now to pick a direction..

		if(health > 30) //Let's get in there and squawk it up!
			parrot_state |= PARROT_ATTACK
		else
			parrot_state |= PARROT_FLEE		//Otherwise, fly like a bat out of hell!
			drop_held_item(0)
			speak_on_injury()
	if(stat != DEAD && M.a_intent == INTENT_HELP)
		var/phrase = get_phrase() // assured, freshly remembered phrase
		if(!isnull(phrase))
			say(phrase, forced = "parrot oneliner on pet")
	return

/mob/living/simple_animal/parrot/attack_paw(mob/living/carbon/monkey/M)
	return attack_hand(M)

/mob/living/simple_animal/parrot/attack_alien(mob/living/carbon/alien/M)
	return attack_hand(M)

//Simple animals
/mob/living/simple_animal/parrot/attack_animal(mob/living/simple_animal/M)
	. = ..() //goodbye immortal parrots

	if(client)
		return

	if(parrot_state == PARROT_PERCH)
		parrot_sleep_dur = parrot_sleep_max //Reset it's sleep timer if it was perched

	if(M.melee_damage_upper > 0 && !stat)
		parrot_interest = M
		parrot_state = PARROT_SWOOP | PARROT_ATTACK //Attack other animals regardless
		icon_state = icon_living

//Mobs with objects
/mob/living/simple_animal/parrot/attackby(obj/item/O, mob/living/user, params)
	if(!stat && !client && !istype(O, /obj/item/stack/medical) && !istype(O, /obj/item/reagent_containers/food/snacks/cracker))
		if(O.force)
			if(parrot_state == PARROT_PERCH)
				parrot_sleep_dur = parrot_sleep_max //Reset it's sleep timer if it was perched

			parrot_interest = user
			parrot_state = PARROT_SWOOP
			if(health > 30) //Let's get in there and squawk it up!
				parrot_state |= PARROT_ATTACK
			else
				parrot_state |= PARROT_FLEE
			icon_state = icon_living
			drop_held_item(0)
			if(health <= 30)
				speak_on_injury()
	else if(istype(O, /obj/item/reagent_containers/food/snacks/cracker)) //Polly wants a cracker.
		qdel(O)
		consume_cracker(user)
		return // the cracker was deleted
	return ..()

//Bullets
/mob/living/simple_animal/parrot/bullet_act(obj/item/projectile/Proj)
	. = ..()
	if(QDELETED(src)) //on_hit внутри ..() мог уничтожить цель
		return
	if(!stat && !client)
		if(parrot_state == PARROT_PERCH)
			parrot_sleep_dur = parrot_sleep_max //Reset it's sleep timer if it was perched

		parrot_interest = null
		parrot_state = PARROT_WANDER | PARROT_FLEE //Been shot and survived! RUN LIKE HELL!
		//parrot_been_shot += 5
		icon_state = icon_living
		drop_held_item(0)
		speak_on_injury()


/*
 * AI - Not really intelligent, but I'm calling it AI anyway.
 */
/mob/living/simple_animal/parrot/BiologicalLife(delta_time, times_fired)
	if(!(. = ..()))
		return
	//Sprite update for when a parrot gets pulled
	if(pulledby && !stat && parrot_state != PARROT_WANDER)
		if(buckled)
			buckled.unbuckle_mob(src, TRUE)
			buckled = null
		icon_state = icon_living
		parrot_state = PARROT_WANDER
		pixel_x = initial(pixel_x)
		pixel_y = initial(pixel_y)
		update_icon_state()

/mob/living/simple_animal/parrot/update_mobility(value_otherwise = MOBILITY_FLAGS_DEFAULT)
	. = ..()
	update_icon_state()

/mob/living/simple_animal/parrot/update_icon_state()
	if(stat == DEAD)
		icon_state = corpse_icon_state()
	else if(resting || !CHECK_MOBILITY(src, MOBILITY_STAND) || buckled || parrot_state == PARROT_PERCH)
		icon_state = icon_sit
	else
		icon_state = icon_living
	return ..()

//-----SPEECH
	/* Parrot speech mimickry!
	   Phrases that the parrot Hear()s get added to speach_buffer.
	   Every once in a while, the parrot picks one of the lines from the buffer and replaces an element of the 'speech' list. */
/mob/living/simple_animal/parrot/handle_automated_speech()
	..()
	if(speech_buffer.len && prob(speech_shuffle_rate)) //shuffle out a phrase and add in a new one
		shuffle_in_memory_phrase()


/mob/living/simple_animal/parrot/handle_automated_movement()
	if(client)
		return
	if(!isturf(loc) || !CHECK_MOBILITY(src, MOBILITY_MOVE)  || buckled)
		return //If it can't move, dont let it move. (The buckled check probably isn't necessary thanks to canmove)

//-----SLEEPING
	if(parrot_state == PARROT_PERCH)
		if(parrot_perch && parrot_perch.loc != src.loc) //Make sure someone hasnt moved our perch on us
			if(parrot_perch in view(src))
				parrot_state = PARROT_SWOOP | PARROT_RETURN
				icon_state = icon_living
				return
			else
				parrot_state = PARROT_WANDER
				icon_state = icon_living
				return

		if(--parrot_sleep_dur) //Zzz
			return

		else
			//This way we only call the stuff below once every [sleep_max] ticks.
			parrot_sleep_dur = parrot_sleep_max

			//Cycle through message modes for the headset
			if(speak.len)
				var/list/channels = get_available_channels()
				var/list/newspeak = list()
				for(var/possible_phrase in speak)
					//50/50 chance to not use the radio at all
					var/useradio = prob(50) && channels.len
					if((possible_phrase[1] in GLOB.department_radio_prefixes) && (copytext_char(possible_phrase, 2, 3) in GLOB.department_radio_keys))
						possible_phrase = "[useradio ? pick(channels) : ""][copytext_char(possible_phrase, 3)]" //crop out the channel prefix
					else
						possible_phrase = "[useradio ? pick(channels) : ""][possible_phrase]"
					newspeak.Add(possible_phrase)
				speak = newspeak

			INVOKE_ASYNC(src, PROC_REF(attempt_item_theft))
			return

//-----WANDERING - This is basically a 'I dont know what to do yet' state
	else if(parrot_state == PARROT_WANDER)
		//Stop movement, we'll set it later
		walk(src, 0)
		parrot_interest = null

		//Wander around aimlessly. This will help keep the loops from searches down
		//and possibly move the mob into a new are in view of something they can use
		if(prob(90))
			step(src, pick(GLOB.cardinals))
			return

		if(!held_item && !parrot_perch) //If we've got nothing to do.. look for something to do.
			var/atom/movable/AM = search_for_perch_and_item() //This handles checking through lists so we know it's either a perch or stealable item
			if(AM)
				if(istype(AM, /obj/item) || isliving(AM))	//If stealable item
					parrot_interest = AM
					emote("me", EMOTE_VISIBLE, "turns and flies towards [parrot_interest].")
					parrot_state = PARROT_SWOOP | PARROT_STEAL
					return
				else	//Else it's a perch
					parrot_perch = AM
					parrot_state = PARROT_SWOOP | PARROT_RETURN
					return
			return

		if(parrot_interest && (parrot_interest in view(src)))
			parrot_state = PARROT_SWOOP | PARROT_STEAL
			return

		if(parrot_perch && (parrot_perch in view(src)))
			parrot_state = PARROT_SWOOP | PARROT_RETURN
			return

		else //Have an item but no perch? Find one!
			parrot_perch = search_for_perch()
			if(parrot_perch)
				parrot_state = PARROT_SWOOP | PARROT_RETURN
				return
//-----STEALING
	else if(parrot_state == (PARROT_SWOOP | PARROT_STEAL))
		walk(src,0)
		if(!parrot_interest || held_item)
			parrot_state = PARROT_SWOOP | PARROT_RETURN
			return

		if(!(parrot_interest in view(src)))
			parrot_state = PARROT_SWOOP | PARROT_RETURN
			return

		if(Adjacent(parrot_interest))

			if(isliving(parrot_interest))
				steal_from_mob(parrot_interest)

			else //This should ensure that we only grab the item we want, and make sure it's not already collected on our perch
				if(!parrot_perch || parrot_interest.loc != parrot_perch.loc)
					held_item = parrot_interest
					parrot_interest.forceMove(src)
					visible_message("[src] grabs [held_item]!", "<span class='notice'>You grab [held_item]!</span>", "<span class='italics'>You hear the sounds of wings flapping furiously.</span>")

			parrot_interest = null
			parrot_state = PARROT_SWOOP | PARROT_RETURN
			return

		walk_to(src, parrot_interest, 1, parrot_speed)
		if(isStuck())
			return

		return

//-----RETURNING TO PERCH
	else if(parrot_state == (PARROT_SWOOP | PARROT_RETURN))
		walk(src, 0)
		if(!parrot_perch || !isturf(parrot_perch.loc)) //Make sure the perch exists and somehow isnt inside of something else.
			parrot_perch = null
			parrot_state = PARROT_WANDER
			return

		if(Adjacent(parrot_perch))
			forceMove(parrot_perch.loc)
			drop_held_item()
			parrot_state = PARROT_PERCH
			icon_state = icon_sit
			return

		walk_to(src, parrot_perch, 1, parrot_speed)
		if(isStuck())
			return

		return

//-----FLEEING
	else if(parrot_state == (PARROT_SWOOP | PARROT_FLEE))
		walk(src,0)
		if(!parrot_interest || !isliving(parrot_interest)) //Sanity
			parrot_state = PARROT_WANDER

		walk_away(src, parrot_interest, 1, parrot_speed)
		if(isStuck())
			return

		return

//-----ATTACKING
	else if(parrot_state == (PARROT_SWOOP | PARROT_ATTACK))

		//If we're attacking a nothing, an object, a turf or a ghost for some stupid reason, switch to wander
		if(!parrot_interest || !isliving(parrot_interest))
			parrot_interest = null
			parrot_state = PARROT_WANDER
			return

		var/mob/living/L = parrot_interest
		if(melee_damage_upper == 0)
			melee_damage_upper = parrot_damage_upper
			a_intent = INTENT_HARM

		//If the mob is close enough to interact with
		if(Adjacent(parrot_interest))

			//If the mob we've been chasing/attacking dies or falls into crit, check for loot!
			if(L.stat)
				parrot_interest = null
				if(!held_item)
					held_item = steal_from_ground()
					if(!held_item)
						held_item = steal_from_mob() //Apparently it's possible for dead mobs to hang onto items in certain circumstances.
				if(parrot_perch in view(src)) //If we have a home nearby, go to it, otherwise find a new home
					parrot_state = PARROT_SWOOP | PARROT_RETURN
				else
					parrot_state = PARROT_WANDER
				return

			if(prob(50))
				attack_verb_continuous = "claws at"
				attack_verb_simple = "claw_at"
			else
				attack_verb_continuous = "chomps"
				attack_verb_simple = "chomp"
			L.attack_animal(src)//Time for the hurt to begin!
		//Otherwise, fly towards the mob!
		else
			walk_to(src, parrot_interest, 1, parrot_speed)
			if(isStuck())
				return

		return
//-----STATE MISHAP
	else //This should not happen. If it does lets reset everything and try again
		walk(src,0)
		parrot_interest = null
		parrot_perch = null
		drop_held_item()
		parrot_state = PARROT_WANDER
		return

/*
 * Procs
 */

/mob/living/simple_animal/parrot/proc/isStuck()
	//Check to see if the parrot is stuck due to things like windows or doors or windowdoors
	if(parrot_lastmove)
		if(parrot_lastmove == src.loc)
			if(parrot_stuck_threshold >= ++parrot_stuck) //If it has been stuck for a while, go back to wander.
				parrot_state = PARROT_WANDER
				parrot_stuck = 0
				parrot_lastmove = null
				return TRUE
		else
			parrot_lastmove = null
	else
		parrot_lastmove = src.loc
	return FALSE

/// Swaps one of the phrases we currently use for a phrase heard from a player.
/mob/living/simple_animal/parrot/proc/shuffle_in_memory_phrase()
	if(!speech_buffer.len || !speak.len)
		return FALSE

	speak.Remove(pick(speak))
	speak.Add(pick(speech_buffer))
	return TRUE

/// Returns a phrase to say on pet/injury, or null while on cooldown.
/mob/living/simple_animal/parrot/proc/get_phrase()
	if(client || stat || !speak.len)
		return null
	if(!COOLDOWN_FINISHED(src, forced_speech_cooldown))
		return null

	shuffle_in_memory_phrase() // prefer a freshly remembered player phrase
	COOLDOWN_START(src, forced_speech_cooldown, FORCED_SPEECH_COOLDOWN_DURATION)
	return pick(speak)

/// Squawks a remembered phrase when badly hurt, with the same flood protection as petting.
/mob/living/simple_animal/parrot/proc/speak_on_injury()
	if(stat == DEAD)
		return
	var/phrase = get_phrase()
	if(!isnull(phrase))
		say(phrase, forced = "parrot oneliner on attack")

// Крекер немного лечит попугая, делает его разговорчивее и помогает с ним подружиться.
/mob/living/simple_animal/parrot/proc/consume_cracker(mob/living/user)
	playsound(src, 'sound/items/eatfood.ogg', rand(10, 50), TRUE)
	if(health < maxHealth)
		adjustBruteLoss(-10)
	speak_chance *= 1.27 // 20 crackers to go from 1% to 100%
	speech_shuffle_rate += 10
	if(iscarbon(user))
		poly_allies |= "[REF(user)]"
	if(user)
		to_chat(user, span_notice("[src] с аппетитом съедает крекер."))

/// Hoard spot: an open, unblocked, non-space tile close to the parrot.
/mob/living/simple_animal/parrot/proc/is_valid_hoard_turf(turf/candidate, list/ignore_atoms)
	if(!istype(candidate, /turf/open) || isspaceturf(candidate))
		return FALSE
	if(candidate.is_blocked_turf(source_atom = src, ignore_atoms = ignore_atoms))
		return FALSE
	return get_dist(src, candidate) <= POLY_HOARD_RANGE

/// True when the target befriended us - friends don't get robbed.
/mob/living/simple_animal/parrot/proc/parrot_is_ally(mob/living/carbon/target)
	return "[REF(target)]" in poly_allies

/mob/living/simple_animal/parrot/proc/attempt_item_theft()
	//Search for item to steal
	parrot_interest = search_for_item()
	if(parrot_interest)
		emote("me", EMOTE_VISIBLE, "looks in [parrot_interest]'s direction and takes flight.")
		parrot_state = PARROT_SWOOP | PARROT_STEAL
		icon_state = icon_living

/// Loot filter: small, useful, not ours, not a radio and not already on the nest.
/mob/living/simple_animal/parrot/proc/is_stealable_item(obj/item/I)
	if(!istype(I) || I.w_class > WEIGHT_CLASS_SMALL)
		return FALSE
	if(is_type_in_typecache(I, ignore_items))
		return FALSE
	if(I.loc == src || (parrot_perch && I.loc == parrot_perch.loc))
		return FALSE
	return TRUE

/// Finds a small item on the floor or in someone's hands. Friends are left alone.
/mob/living/simple_animal/parrot/proc/get_stealable_from_carbon(mob/living/carbon/C)
	if(!parrot_is_ally(C))
		for(var/obj/item/I in C.held_items)
			if(is_stealable_item(I))
				return I
	return null

/mob/living/simple_animal/parrot/proc/search_for_item()
	for(var/atom/movable/AM in view(src))
		if(is_stealable_item(AM) || (iscarbon(AM) && get_stealable_from_carbon(AM)))
			if(get_path_to(src, AM))
				return AM

	return null

/mob/living/simple_animal/parrot/proc/search_for_perch()
	for(var/obj/O in view(src))
		for(var/path in desired_perches)
			if(istype(O, path) && is_valid_hoard_turf(get_turf(O), list(O)))
				return O
	return null

//This proc was made to save on doing two 'in view' loops seperatly
/mob/living/simple_animal/parrot/proc/search_for_perch_and_item()
	for(var/atom/movable/AM in view(src))
		for(var/perch_path in desired_perches)
			if(istype(AM, perch_path) && is_valid_hoard_turf(get_turf(AM), list(AM)))
				return AM

		if(is_stealable_item(AM))
			return AM

		if(iscarbon(AM) && get_stealable_from_carbon(AM))
			return AM
	return null


/*
 * Verbs - These are actually procs, but can be used as verbs by player-controlled parrots.
 */
/mob/living/simple_animal/parrot/proc/steal_from_ground()
	set name = "Steal from ground"
	set category = "Parrot"
	set desc = "Хватает ближайший предмет."

	if(stat)
		return -1

	if(held_item)
		to_chat(src, "<span class='warning'>You are already holding [held_item]!</span>")
		return TRUE

	for(var/obj/item/I in view(1,src))
		//Make sure we're not already holding it and it's small enough
		if(is_stealable_item(I))

			//If we have a perch and the item is sitting on it, continue
			if(!client && parrot_perch && I.loc == parrot_perch.loc)
				continue

			held_item = I
			I.forceMove(src)
			visible_message("[src] grabs [held_item]!", "<span class='notice'>You grab [held_item]!</span>", "<span class='italics'>You hear the sounds of wings flapping furiously.</span>")
			return held_item

	to_chat(src, "<span class='warning'>There is nothing of interest to take!</span>")
	return FALSE

/mob/living/simple_animal/parrot/proc/steal_from_mob(mob/living/carbon/target = null)
	set name = "Steal from mob"
	set category = "Parrot"
	set desc = "Крадет предмет прямо из рук человека!"

	if(stat)
		return -1

	if(held_item)
		to_chat(src, "<span class='warning'>You are already holding [held_item]!</span>")
		return TRUE

	var/obj/item/stolen_item = null
	var/list/candidates = target ? list(target) : view(1, src)

	for(var/mob/living/carbon/C in candidates)
		if(parrot_is_ally(C))
			continue
		for(var/obj/item/I in C.held_items)
			if(is_stealable_item(I))
				stolen_item = I
				break

		if(stolen_item)
			C.transferItemToLoc(stolen_item, src, TRUE)
			held_item = stolen_item
			visible_message("[src] grabs [held_item] out of [C]'s hand!", "<span class='notice'>You snag [held_item] out of [C]'s hand!</span>", "<span class='italics'>You hear the sounds of wings flapping furiously.</span>")
			return held_item

	to_chat(src, "<span class='warning'>There is nothing of interest to take!</span>")
	return FALSE

/mob/living/simple_animal/parrot/verb/drop_held_item_player()
	set name = "Drop held item"
	set category = "Parrot"
	set desc = "Брось предмет, который ты держишь."

	if(stat)
		return

	src.drop_held_item()

	return

/mob/living/simple_animal/parrot/proc/drop_held_item(drop_gently = 1)
	set name = "Drop held item"
	set category = "Parrot"
	set desc = "Брось предмет, который ты держишь."

	if(stat)
		return -1

	if(!held_item)
		if(src == usr) //So that other mobs wont make this message appear when they're bludgeoning you.
			to_chat(src, "<span class='danger'>You have nothing to drop!</span>")
		return FALSE


//parrots will eat crackers instead of dropping them
	if(istype(held_item, /obj/item/reagent_containers/food/snacks/cracker) && (drop_gently))
		playsound(src, 'sound/items/eatfood.ogg', rand(10, 50), TRUE)
		qdel(held_item)
		held_item = null
		if(health < maxHealth)
			adjustBruteLoss(-10)
		emote("me", EMOTE_VISIBLE, "[src] с аппетитом съедает крекер." )
		return TRUE


	if(!drop_gently)
		if(istype(held_item, /obj/item/grenade))
			var/obj/item/grenade/G = held_item
			G.forceMove(drop_location())
			G.prime()
			to_chat(src, "You let go of [held_item]!")
			held_item = null
			return TRUE

	to_chat(src, "You drop [held_item].")

	held_item.forceMove(drop_location())
	held_item = null
	return TRUE

/mob/living/simple_animal/parrot/proc/perch_player()
	set name = "Sit"
	set category = "Parrot"
	set desc = "Сядьте на красивую и удобную жердочку."

	if(stat || !client)
		return

	if(icon_state == icon_living)
		for(var/atom/movable/AM in view(src,1))
			for(var/perch_path in desired_perches)
				if(istype(AM, perch_path))
					src.forceMove(AM.loc)
					icon_state = icon_sit
					parrot_state = PARROT_PERCH
					return
	to_chat(src, "<span class='warning'>There is no perch nearby to sit on!</span>")
	return

/mob/living/simple_animal/parrot/Moved(oldLoc, dir)
	. = ..()
	if(. && !stat && !buckled && parrot_state == PARROT_PERCH)
		parrot_state = PARROT_WANDER
		pixel_x = initial(pixel_x)
		pixel_y = initial(pixel_y)
	update_icon_state()

/mob/living/simple_animal/parrot/MouseDrop(atom/movable/target as mob|obj)
	if(usr == src && client && ishuman(target) && perch_on_human(target))
		return
	return ..()

/mob/living/simple_animal/parrot/proc/perch_mob_player()
	set name = "Сесть на плечо"
	set category = "Parrot"
	set desc = "Сесть на плечо соседнего персонажа или слезть с него."

	if(stat || !client)
		return

	if(!buckled)
		for(var/mob/living/carbon/human/target in view(1, src))
			if(perch_on_human(target))
				return
		to_chat(src, span_warning("Рядом нет никого, кому можно сесть на плечо!"))
	else
		parrot_state = PARROT_WANDER
		to_chat(src, span_notice("Вы слезаете с плеча [buckled]."))
		buckled.unbuckle_mob(src, TRUE)
		pixel_x = initial(pixel_x)
		pixel_y = initial(pixel_y)



/mob/living/simple_animal/parrot/proc/perch_on_human(mob/living/carbon/human/target)
	if(QDELETED(target) || stat || resting || buckled || !isturf(loc) || !Adjacent(target))
		return FALSE
	if(target.buckled || LAZYLEN(target.buckled_mobs) >= target.max_buckled_mobs)
		return FALSE
	if(!target.buckle_mob(src, TRUE))
		return FALSE
	pulledby?.stop_pulling()
	walk(src, 0)
	parrot_state = PARROT_PERCH
	pixel_y = 9
	pixel_x = pick(-8, 8)
	var/datum/component/riding/human/riding = target.GetComponent(/datum/component/riding/human)
	riding.set_riding_offsets(RIDING_OFFSET_ALL, list(
		TEXT_NORTH = list(pixel_x, pixel_y),
		TEXT_SOUTH = list(pixel_x, pixel_y),
		TEXT_EAST = list(pixel_x, pixel_y),
		TEXT_WEST = list(pixel_x, pixel_y),
	))
	update_icon_state()
	to_chat(src, span_notice("Вы садитесь на плечо [target]."))
	return TRUE


/mob/living/simple_animal/parrot/proc/toggle_mode()
	set name = "Toggle mode"
	set category = "Parrot"
	set desc = "Пора выпустить когти!"

	if(stat || !client)
		return

	if(a_intent != INTENT_HELP)
		melee_damage_upper = 0
		a_intent = INTENT_HELP
	else
		melee_damage_upper = parrot_damage_upper
		a_intent = INTENT_HARM
	to_chat(src, "You will now [a_intent] others.")
	return

/*
 * Sub-types
 */
/mob/living/simple_animal/parrot/Polly
	name = "Polly"
	desc = "Попугай Полли. Эксперт по теории квантовых крекеров."
	gold_core_spawnable = NO_SPAWN
	speak_chance = 20
	spawns_with_headset = TRUE
	playable_by_ghost = TRUE // как у станционных питомцев: призрак может вселиться через контекстное меню
	active_without_players = TRUE
	vocal_bark_id = null
	/// Callback to save our memory at the end of the round.
	var/datum/callback/roundend_callback = null
	var/memory_saved = FALSE
	var/rounds_survived = 0
	var/longest_survival = 0
	var/longest_deathstreak = 0
	var/tts_voice
	var/tts_pending = FALSE
	COOLDOWN_DECLARE(tts_cooldown)
	COOLDOWN_DECLARE(tts_retry)
	var/datum/polly_speech/current_speech

/mob/living/simple_animal/parrot/Polly/Initialize(mapload)
	. = ..() // сначала регистрация в GLOB.simple_animals и выдача вербов, иначе Поли не получает AI
	// Родитель уже выбрал случайный пол. Вселение игрока голос не меняет.
	// Призрак Полли тоже озвучивается через TTS.
	tts_voice = gender == FEMALE ? "ru_ekaterina" : "ru_igor"
	RegisterSignal(src, COMSIG_MOVABLE_QUEUE_BARK, PROC_REF(on_polly_speech))
	ears = new /obj/item/radio/headset/headset_eng(src)
	available_channels = list(":e")
	Read_Memory()
	speak = get_static_list_of_phrases()
	apply_special_poly_status()

	if(!memory_saved)
		roundend_callback = CALLBACK(src, PROC_REF(Write_Memory), FALSE)
		SSticker.OnRoundend(roundend_callback)

/mob/living/simple_animal/parrot/Polly/Destroy()
	current_speech = null
	if(roundend_callback)
		SSticker.round_end_events -= roundend_callback
		roundend_callback = null
	return ..()

/mob/living/simple_animal/parrot/Polly/sentience_act()
	// Пул уже пропускает мобов с ckey. После освобождения роли Поли снова нужен ИИ.
	if(active_without_players && ckey)
		return
	return ..()

// Встроенные и запомненные фразы звучат голосом текущего Поли.
/mob/living/simple_animal/parrot/Polly/proc/get_static_list_of_phrases()
	// Не static: память Поли перечитывается каждый раунд, кэш первого раунда её перезаписывал бы.
	var/list/phrases_to_return = list()

	phrases_to_return += speech_buffer.Copy() // must come first!!!
	phrases_to_return += list(
		":e Проверьте кристалл, долбоёбы!",
		":e О БОЖЕ, ОН ВОТ-ВОТ РАССЛОИТСЯ, ВЫЗЫВАЙТЕ ШАТТЛ!",
		":e КТО ЗАБРАЛ ЭТИ ЧЕРТОВЫ МОДСЬЮТЫ?",
		":e Подключите соляры, бездельники!",
		"Поли хочет крекер!",
	)
	switch(determine_special_poly())
		if(POLY_DEFAULT)
			phrases_to_return += pick("...живой?", "Это не рай для попугаев!", "Я живу, я умираю, я снова живу!", "Пустота отступает!")
		if(POLY_LONGEST_SURVIVAL)
			phrases_to_return += pick("...[longest_survival].", "Вещи, которые я видел...!", "Я прожил множество жизней!", "Да кто вы по сравнению со мной?!")
		if(POLY_BEATING_DEATHSTREAK)
			phrases_to_return += pick("Чего вы ждёте?!", "Насилие порождает насилие!", "Кровь! Кровь!!!", "Ну попробуйте меня трахнуть, да я вас сам трахну, ублюдки, онанисты чертовы, будь вы прокляты!")
		if(POLY_CONSECUTIVE_ROUND)
			phrases_to_return += pick("...опять?", "Нет, это же был конец!", "Выпустите меня!!!", "Это никогда не закончится!!!")

	return phrases_to_return

/// Which flavour of Poly we have, based on the statistics from memory.
/mob/living/simple_animal/parrot/Polly/proc/determine_special_poly()
	if(rounds_survived == longest_survival)
		return POLY_LONGEST_SURVIVAL
	else if(rounds_survived == longest_deathstreak)
		return POLY_BEATING_DEATHSTREAK
	else if(rounds_survived > 0)
		return POLY_CONSECUTIVE_ROUND
	return POLY_DEFAULT

/// Description, colour and chattiness for the current Poly incarnation.
/mob/living/simple_animal/parrot/Polly/proc/apply_special_poly_status()
	switch(determine_special_poly())
		if(POLY_LONGEST_SURVIVAL)
			desc += " Стар, как грех, но такой же крикливый, как и всегда. Утверждается, что он прожил [rounds_survived] смен(-ы)."
			speak_chance = 20 //His hubris has made him more annoying/easier to justify killing
			if(!color)
				add_atom_colour("#EEEE22", FIXED_COLOUR_PRIORITY)
		if(POLY_BEATING_DEATHSTREAK)
			desc += " Визги [-rounds_survived] мёртвых попугаев раздаются звоном в ваших ушах..."
			if(!color)
				add_atom_colour("#BB7777", FIXED_COLOUR_PRIORITY)
		if(POLY_CONSECUTIVE_ROUND)
			desc += " Более [rounds_survived] смен(-ы) без \"ужасающих\" \"инцидентов\"!"

/mob/living/simple_animal/parrot/Polly/say(message, bubble_type,var/list/spans = list(), sanitize = TRUE, datum/language/language = null, ignore_spam = FALSE, forced = null)
	. = ..()
	if(. && !client && prob(5) && prob(5) && CONFIG_GET(string/chat_squawk_tag)) //Only the one true bird may speak across dimensions.
		send2chat(new /datum/tgs_message_content("Поли опять что-то кричит... \"[message]\""), CONFIG_GET(string/chat_squawk_tag))

#define POLLY_TTS_URL "http://127.0.0.1:17843/polly"
#define POLLY_TTS_TIMEOUT (2 SECONDS)
#define POLLY_TTS_BACKOFF (30 SECONDS)
#define POLLY_TTS_MAX_CHARS 160
#define POLLY_TTS_MAX_BYTES (256 * 1024)
#define POLLY_TTS_MAX_DURATION (10 SECONDS)
#define POLLY_TTS_PLAYBACK_RATE 1.4

// Одна реплика на местную речь и все копии радиосигнала. Радио может прийти даже после синтеза.
/datum/polly_speech
	var/message
	var/language
	var/turf/origin
	var/distance
	var/whisper
	var/yell
	var/list/recipients = list()
	var/list/radio_clients
	var/list/played
	var/started = FALSE
	var/ready = FALSE
	var/audio

// radio() вызывается до send_speech(), ещё до создания виртуального говорящего.
/mob/living/simple_animal/parrot/Polly/radio(message, message_mode, list/spans, language)
	current_speech = null
	if(tts_voice && !tts_pending && COOLDOWN_FINISHED(src, tts_cooldown) && length(message))
		if(!COOLDOWN_FINISHED(src, tts_retry) || length_char(html_decode(message)) <= POLLY_TTS_MAX_CHARS)
			current_speech = new
			current_speech.message = message
			current_speech.language = language
	return ..()

/mob/living/simple_animal/parrot/Polly/proc/on_polly_speech(mob/living/speaker, list/hearers, list/speech_args)
	SIGNAL_HANDLER
	var/datum/polly_speech/speech = current_speech
	current_speech = null
	if(!speech || speech.message != speech_args[BARK_SPEECH_MESSAGE] || speech.language != speech_args[BARK_SPEECH_LANGUAGE])
		return NONE
	speech.origin = get_turf(src)
	if(!speech.origin)
		return NONE
	var/mode = speech_args[BARK_SPEECH_MODE]
	speech.whisper = mode == MODE_WHISPER || mode == MODE_WHISPER_CRIT
	speech.yell = !speech.whisper && say_test(speech.message) == "2"
	speech.distance = speech_args[BARK_SPEECH_RANGE] * (speech.yell ? BARK_YELL_RANGE_MULTIPLIER : 1)
	queue_polly_voice(speech, hearers, FALSE)
	return NONE

/mob/living/simple_animal/parrot/Polly/proc/queue_polly_voice(datum/polly_speech/speech, list/hearers, via_radio)
	if(stat == DEAD || (!speech.started && (tts_pending || !COOLDOWN_FINISHED(src, tts_cooldown))))
		return
	for(var/mob/listener in hearers)
		if(!polly_hearing_range(listener, speech, via_radio))
			continue
		var/datum/weakref/client_ref = WEAKREF(listener.client)
		if(LAZYFIND(speech.played, client_ref))
			continue
		speech.recipients[client_ref] = WEAKREF(listener)
		if(via_radio)
			LAZYOR(speech.radio_clients, client_ref)
	// При синхронном вещании местные слушатели добавятся в конце send_speech().
	if(!speech.origin || !length(speech.recipients))
		return
	if(speech.ready)
		play_polly_voice(speech)
		return
	if(speech.started)
		return
	speech.started = TRUE
	if(!COOLDOWN_FINISHED(src, tts_retry))
		speech.ready = TRUE
		play_polly_voice(speech)
		return
	tts_pending = TRUE
	INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(request_polly_speech), WEAKREF(src), tts_voice, speech)

/mob/living/simple_animal/parrot/Polly/proc/polly_hearing_range(mob/listener, datum/polly_speech/speech, via_radio)
	if(QDELETED(listener) || !listener.client || listener.audiovisual_redirect)
		return FALSE
	if(isobserver(listener))
		// Радио призраки слышат по настройке чата, а местную речь — как обычный слушатель в hearers.
		if(via_radio && !(listener.client.prefs.chat_toggles & CHAT_GHOSTRADIO))
			return FALSE
	else if(!isliving(listener) || listener.stat == DEAD || listener.stat == UNCONSCIOUS)
		return FALSE
	else if(via_radio && listener.client.holder && !(listener.client.prefs.chat_toggles & CHAT_RADIO))
		return FALSE
	if(!client_allows_sound_category(listener.client, "bark") || !resolve_sound_volume(listener.client, "bark"))
		return FALSE
	// Отдельный тумблер TTS: игрок может выключить озвучку Поли, оставив обычные барки.
	if(!client_allows_sound_category(listener.client, "tts"))
		return FALSE
	if(!listener.can_hear() || listener.get_hearing_deprivation_strength() || (speech.language && !listener.has_language(speech.language)))
		return FALSE
	if(via_radio || isobserver(listener))
		return TRUE
	var/turf/target = get_turf(listener)
	if(!target || target.z != speech.origin.z)
		return FALSE
	// На краю шёпота в hearers есть и те, кому достались только звёздочки.
	var/distance = speech.whisper ? clear_whisper_range(listener, speech.distance) : speech.distance
	return get_dist(speech.origin, target) <= distance ? distance : 0

/datum/http_request/polly/build_options()
	// Ограничиваем сам запрос в rust-g, чтобы после таймаута не осталось фоновой записи в файл.
	return json_encode(list("output_filename" = output_file, "timeout_seconds" = POLLY_TTS_TIMEOUT / (1 SECONDS)))

// Запрос завершается и временный файл удаляется, даже если птицу уже удалили.
/proc/request_polly_speech(datum/weakref/bird_ref, voice, datum/polly_speech/speech)
	var/path = "tmp/polly_[rustg_generate_uuid_v4()].ogg"
	var/datum/http_request/polly/request = new
	request.prepare(RUSTG_HTTP_METHOD_POST, POLLY_TTS_URL, json_encode(list("voice" = voice, "text" = html_decode(speech.message))), list("Content-Type" = "application/json"), path)
	request.begin_async()
	while(!request.is_complete())
		stoplag()
	var/datum/http_response/response = request.into_response()
	var/audio
	var/duration
	if(fexists(path))
		var/size = length(file(path))
		if(!response.errored && response.status_code == 200 && size > 0 && size <= POLLY_TTS_MAX_BYTES)
			var/list/headers = list()
			for(var/header in response.headers)
				headers[lowertext(header)] = response.headers[header]
			duration = text2num(headers["x-duration-ms"]) MILLISECONDS
			if(headers["content-type"] == "audio/ogg" && duration > 0 && duration <= POLLY_TTS_MAX_DURATION && size == text2num(headers["content-length"]))
				audio = fcopy_rsc(file(path))
		fdel(path)
	var/mob/living/simple_animal/parrot/Polly/bird = bird_ref.resolve()
	if(!bird)
		return
	bird.tts_pending = FALSE
	// 204 означает, что конкретная фраза не подходит для синтеза, но сервис работает.
	if(response.status_code == 204)
		return
	if(audio)
		COOLDOWN_START(bird, tts_cooldown, duration / POLLY_TTS_PLAYBACK_RATE)
	else
		COOLDOWN_START(bird, tts_retry, POLLY_TTS_BACKOFF)
	speech.audio = audio
	speech.ready = TRUE
	bird.play_polly_voice(speech)

/mob/living/simple_animal/parrot/Polly/proc/play_polly_voice(datum/polly_speech/speech)
	if(!speech.origin || stat == DEAD)
		return
	var/sound/clip
	if(speech.audio)
		clip = sound(speech.audio)
		// В BYOND частота одновременно меняет высоту тона и скорость воспроизведения.
		clip.frequency = POLLY_TTS_PLAYBACK_RATE
	else
		if(!CONFIG_GET(flag/enable_global_barks))
			return
		// Локальный звук не меняет vocal_bark и не запускает барки при восстановлении TTS.
		var/datum/bark/fallback = /datum/bark/banjoc4
		clip = sound(initial(fallback.soundpath))
		clip.frequency = BARK_DO_VARY(vocal_pitch, vocal_pitch_range)
	var/volume = min(100, vocal_volume * (speech.yell ? BARK_YELL_VOLUME_MULTIPLIER : 1))
	// playsound_local меняет координаты звука, поэтому у радио и призраков отдельная копия без позиции.
	var/sound/radio_clip = LAZYLEN(speech.radio_clients) ? sound(clip) : null
	var/sound/observer_clip
	for(var/datum/weakref/client_ref as anything in speech.recipients)
		var/datum/weakref/listener_ref = speech.recipients[client_ref]
		var/mob/listener = listener_ref.resolve()
		if(!listener || listener.client != client_ref.resolve())
			continue
		var/via_radio = LAZYFIND(speech.radio_clients, client_ref)
		var/audible_range = polly_hearing_range(listener, speech, via_radio)
		if(!audible_range)
			continue
		if(via_radio)
			listener.playsound_local(null, vol = volume, S = radio_clip, sound_id = "bark")
		else if(isobserver(listener))
			if(!observer_clip)
				observer_clip = sound(clip)
			listener.playsound_local(null, vol = volume, S = observer_clip, sound_id = "bark")
		else
			listener.playsound_local(speech.origin, vol = volume, S = clip, max_distance = audible_range + 1, distance_multiplier = 1, sound_id = "bark")
		LAZYADD(speech.played, client_ref)
	speech.recipients.Cut()

#undef POLLY_TTS_URL
#undef POLLY_TTS_TIMEOUT
#undef POLLY_TTS_BACKOFF
#undef POLLY_TTS_MAX_CHARS
#undef POLLY_TTS_MAX_BYTES
#undef POLLY_TTS_MAX_DURATION
#undef POLLY_TTS_PLAYBACK_RATE

/mob/living/simple_animal/parrot/Polly/death(gibbed)
	if(!memory_saved)
		Write_Memory(TRUE)
	memory_saved = TRUE
	var/special_status = determine_special_poly()
	if(special_status == POLY_LONGEST_SURVIVAL || special_status == POLY_BEATING_DEATHSTREAK || prob(0.666))
		var/mob/living/simple_animal/parrot/Polly/ghost/G = new(loc)
		if(mind)
			mind.transfer_to(G)
		else
			transfer_ckey(G)
	..(gibbed)

/// Reads the memory of the parrot and updates the necessary variables.
/mob/living/simple_animal/parrot/Polly/proc/Read_Memory()
	var/saved_color
	if(fexists("data/npc_saves/Poly.sav")) //legacy compatability to convert old format to new
		var/savefile/S = new /savefile("data/npc_saves/Poly.sav")
		S["phrases"] 			>> speech_buffer
		S["roundssurvived"]		>> rounds_survived
		S["longestsurvival"]	>> longest_survival
		S["longestdeathstreak"] >> longest_deathstreak
		fdel("data/npc_saves/Poly.sav")
	else
		var/json_file = "data/npc_saves/Poly.json"
		if(!fexists(json_file))
			return
		var/json_text = file2text(json_file)
		if(!rustg_json_is_valid(json_text)) // don't crash on a truncated/tampered save
			return
		var/list/json = json_decode(json_text)
		speech_buffer = json["phrases"]
		rounds_survived = json["roundssurvived"]
		longest_survival = json["longestsurvival"]
		longest_deathstreak = json["longestdeathstreak"]
		saved_color = json["color"]
	if(!islist(speech_buffer))
		speech_buffer = list()
	if(!isnull(saved_color))
		add_atom_colour(json_decode(saved_color), FIXED_COLOUR_PRIORITY)

/// Writes remembered phrases and survival statistics to disk exactly once.
/mob/living/simple_animal/parrot/Polly/proc/Write_Memory(dead)
	if(memory_saved) // no second write after death or a round-end callback
		return FALSE

	var/json_file = "data/npc_saves/Poly.json"
	var/list/file_data = list()
	if(islist(speech_buffer))
		file_data["phrases"] = speech_buffer
	if(dead)
		file_data["roundssurvived"] = max(rounds_survived - 1, 0)
		file_data["longestsurvival"] = longest_survival
		if(rounds_survived - 1 < longest_deathstreak)
			file_data["longestdeathstreak"] = rounds_survived - 1
		else
			file_data["longestdeathstreak"] = longest_deathstreak
		file_data["color"] = null
	else
		file_data["roundssurvived"] = rounds_survived + 1
		if(rounds_survived + 1 > longest_survival)
			file_data["longestsurvival"] = rounds_survived + 1
		else
			file_data["longestsurvival"] = longest_survival
		file_data["longestdeathstreak"] = longest_deathstreak
		if(color)
			file_data["color"] = json_encode(color)
		else
			file_data["color"] = null
	rustg_file_write(json_encode(file_data), json_file)
	memory_saved = TRUE
	return TRUE

/mob/living/simple_animal/parrot/Polly/ratvar_act()
	playsound(src, 'sound/magic/clockwork/fellowship_armory.ogg', 75, TRUE)
	var/mob/living/simple_animal/parrot/clock_hawk/H = new(loc)
	H.setDir(dir)
	qdel(src)

/mob/living/simple_animal/parrot/Polly/ghost
	name = "The Ghost of Polly"
	desc = "Обречён скитаться по Земле с криками."
	color = "#FFFFFF"
	alpha = 77
	speak_chance = 20
	sentience_type = SENTIENCE_BOSS // players must not mindswap into a literal god-bird
	status_flags = GODMODE
	incorporeal_move = INCORPOREAL_MOVE_BASIC
	butcher_results = list(/obj/item/ectoplasm = 1)

/mob/living/simple_animal/parrot/Polly/ghost/Initialize(mapload)
	memory_saved = TRUE //At this point nothing is saved
	. = ..()

/mob/living/simple_animal/parrot/Polly/ghost/handle_automated_speech()
	if(ismob(loc))
		return
	..()

/mob/living/simple_animal/parrot/Polly/ghost/handle_automated_movement()
	if(isliving(parrot_interest))
		if(!ishuman(parrot_interest))
			parrot_interest = null
		else if(parrot_state == (PARROT_SWOOP | PARROT_ATTACK) && Adjacent(parrot_interest))
			walk_to(src, parrot_interest, 0, parrot_speed)
			Possess(parrot_interest)
	..()

/mob/living/simple_animal/parrot/Polly/ghost/proc/Possess(mob/living/carbon/human/H)
	if(!ishuman(H) || H.stat == DEAD || LAZYLEN(H.buckled_mobs) >= H.max_buckled_mobs)
		return
	var/datum/disease/parrot_possession/P = new
	P.parrot = src
	forceMove(H)
	H.ForceContractDisease(P)
	parrot_interest = null
	H.add_filter(POLY_POSSESS_FILTER, 2, list("type" = "outline", "color" = POLY_POSSESS_GLOW, "size" = 2))
	var/filter = H.get_filter(POLY_POSSESS_FILTER)
	if(filter)
		animate(filter, alpha = 200, time = 2 SECONDS, loop = -1)
		animate(alpha = 60, time = 2 SECONDS)
	H.visible_message("<span class='danger'>[src] dive bombs into [H]'s chest and vanishes!</span>", "<span class='userdanger'>[src] dive bombs into your chest, vanishing! This can't be good!</span>")

/// Removes the possession outline when the ghost leaves its host.
/mob/living/simple_animal/parrot/Polly/ghost/proc/cleanup_possession_filter(mob/living/carbon/human/host)
	if(host)
		host.remove_filter(POLY_POSSESS_FILTER)


/mob/living/simple_animal/parrot/clock_hawk
	name = "clock hawk"
	desc = "Cbyl jnaan penpxre! Fdhnnnjx!"
	icon_state = "clock_hawk_fly"
	icon_living = "clock_hawk_fly"
	icon_sit = "clock_hawk_sit"
	speak = list("Penpxre!", "Ratvar vf n qhzo anzr naljnl!")
	speak_emote = list("squawks rustily", "says crassly", "yells brassly")
	emote_hear = list("squawks rustily.", "bawks metallically!")
	emote_see = list("flutters its metal wings.")
	faction = list("ratvar")
	gold_core_spawnable = NO_SPAWN
	del_on_death = TRUE
	death_sound = 'sound/magic/clockwork/anima_fragment_death.ogg'

/mob/living/simple_animal/parrot/clock_hawk/ratvar_act()
	return

// Different Parrot Breeds

/mob/living/simple_animal/parrot/kea
	name = "Kea"
	icon_state = "kea-flap"
	icon_living = "kea-flap"
	icon_dead = "kea-dead"
	icon_sit = "kea_sit"

/mob/living/simple_animal/parrot/eclectusr
	name = "Eclectus"
	icon_state = "eclectusr-flap"
	icon_living = "eclectusr-flap"
	icon_sit = "eclectusr_sit"

/mob/living/simple_animal/parrot/eclectus
	name = "Eclectus"
	icon_state = "eclectus-flap"
	icon_living = "eclectus-flap"
	icon_dead = "eclectus-dead"
	icon_sit = "eclectus_sit"

/mob/living/simple_animal/parrot/eclectusf
	name = "Eclectus"
	icon_state = "eclectusf-flap"
	icon_living = "eclectusf-flap"
	icon_dead = "eclectusf-dead"
	icon_sit = "eclectusf_sit"

/mob/living/simple_animal/parrot/greybird
	name = "Grey Bird"
	icon_state = "agrey-flap"
	icon_living = "agrey-flap"
	icon_dead = "agrey-dead"
	icon_sit = "agrey_sit"

/mob/living/simple_animal/parrot/blue_caique
	name = "Blue Caique "
	icon_state = "bcaique-flap"
	icon_living = "bcaique-flap"
	icon_dead = "bcaique-dead"
	icon_sit = "bcaique_sit"

/mob/living/simple_animal/parrot/white_caique
	name = "White caique"
	icon_state = "wcaique-flap"
	icon_living = "wcaique-flap"
	icon_dead = "wcaique-dead"
	icon_sit = "wcaique_sit"

/mob/living/simple_animal/parrot/green_budgerigar
	name = "Green Budgerigar"
	icon_state = "gbudge-flap"
	icon_living = "gbudge-flap"
	icon_dead = "gbudge-dead"
	icon_sit = "gbudge_sit"

/mob/living/simple_animal/parrot/blue_Budgerigar
	name = "Blue Budgerigar"
	icon_state = "bbudge-flap"
	icon_living = "bbudge-flap"
	icon_dead = "bbudge-dead"
	icon_sit = "bbudge_sit"

/mob/living/simple_animal/parrot/bluegreen_Budgerigar
	name = "Bluegreen Budgerigar"
	icon_state = "bgbudge-flap"
	icon_living = "bgbudge-flap"
	icon_dead = "bgbudge-dead"
	icon_sit = "bgbudge_sit"

/mob/living/simple_animal/parrot/commonblackbird
	name = "Black Bird"
	icon_state = "commonblackbird"
	icon_living = "commonblackbird"
	icon_dead = "commonblackbird-dead"
	icon_sit = "commonblackbird_sit"

/mob/living/simple_animal/parrot/azuretit
	name = "Azure Tit"
	icon_state = "azuretit"
	icon_living = "azuretit"
	icon_dead = "azuretit-dead"
	icon_sit = "azuretit_sit"

/mob/living/simple_animal/parrot/europeanrobin
	name = "European Robin"
	icon_state = "europeanrobin"
	icon_living = "europeanrobin"
	icon_dead = "europeanrobin-dead"
	icon_sit = "europeanrobin_sit"

/mob/living/simple_animal/parrot/goldcrest
	name = "Goldcrest"
	icon_state = "goldcrest"
	icon_living = "goldcrest"
	icon_dead = "goldcrest-dead"
	icon_sit = "goldcrest_sit"

/mob/living/simple_animal/parrot/ringneckdove
	name = "Ringneck Dove"
	icon_state = "ringneckdove"
	icon_living = "ringneckdove"
	icon_dead = "ringneckdove-dead"
	icon_sit = "ringneckdove_sit"

/mob/living/simple_animal/parrot/cockatiel
	name = "Cockatiel"
	icon_state = "tiel-flap"
	icon_living = "tiel-flap"
	icon_dead = "tiel-dead"
	icon_sit = "tiel_sit"

/mob/living/simple_animal/parrot/white_cockatiel
	name = "White Cockatiel"
	icon_state = "wtiel-flap"
	icon_living = "wtiel-flap"
	icon_dead = "wtiel-dead"
	icon_sit = "wtiel_sit"

/mob/living/simple_animal/parrot/yellowish_cockatiel
	name = "Yellowish Cockatiel"
	icon_state = "luttiel-flap"
	icon_living = "luttiel-flap"
	icon_dead = "luttiel-dead"
	icon_sit = "luttiel_sit"

/mob/living/simple_animal/parrot/grey_cockatiel
	name = "Grey Cockatiel"
	icon_state = "blutiel-flap"
	icon_living = "blutiel-flap"
	icon_dead = "bluetiel-dead"
	icon_sit = "blutiel_sit"

/mob/living/simple_animal/parrot/too
	name = "Too"
	icon_state = "too-flap"
	icon_living = "too-flap"
	icon_dead = "too-dead"
	icon_sit = "too_sit"

/mob/living/simple_animal/parrot/hooded_too
	name = "Utoo"
	icon_state = "utoo-flap"
	icon_living = "utoo-flap"
	icon_dead = "utoo-dead"
	icon_sit = "utoo_sit"

/mob/living/simple_animal/parrot/pink_too
	name = "Mtoo"
	icon_state = "mtoo-flap"
	icon_living = "mtoo-flap"
	icon_dead = "mtoo-dead"
	icon_sit = "mtoo_sit"
