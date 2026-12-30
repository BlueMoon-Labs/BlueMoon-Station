
GLOBAL_LIST_INIT(dwarf_first, world.file2list("strings/names/dwarf_first.txt")) //Textfiles with first
GLOBAL_LIST_INIT(dwarf_last, world.file2list("strings/names/dwarf_last.txt")) //textfiles with last

/datum/species/dwarf //not to be confused with the genetic manlets
	name = "Dwarf"
	id = SPECIES_DWARF //Also called Homo sapiens pumilionis
	default_color = "FFFFFF"
	species_traits = list(EYECOLOR,HAIR,FACEHAIR,LIPS,HAS_FLESH,HAS_BONE)
	inherent_traits = list(TRAIT_DWARF,TRAIT_SNOB)
	species_signals = list(COMSIG_MOB_SAY = PROC_REF(handle_speech))
	limbs_id = "human"
	use_skintones = USE_SKINTONES_GRAYSCALE_CUSTOM
	say_mod = "bellows" //high energy, EXTRA BIOLOGICAL FUEL
	damage_overlay_type = "human"
	skinned_type = /obj/item/stack/sheet/animalhide/human
	liked_food = ALCOHOL | MEAT | DAIRY //Dwarves like alcohol, meat, and dairy products.
	disliked_food = JUNKFOOD | FRIED //Dwarves hate foods that have no nutrition other than alcohol.
	species_language_holder = /datum/language_holder/dwarf
	species_category = SPECIES_CATEGORY_BASIC //a kind of human

	family_heirlooms = list(
		// Dwarves get a dwarf mug as their heirloom (normal container but has manly dorf icon)
		/obj/item/reagent_containers/food/drinks/dwarf_mug
	)

	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue),
			),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart),
			ORGAN_SLOT_LUNGS = new /datum/organ_socket/organ(/obj/item/organ/lungs),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/dwarf),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach),
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_APPENDIX = new /datum/organ_socket/organ(/obj/item/organ/appendix),
			),
			ORGAN_SLOT_DWARF_GLAND = new /datum/organ_socket/organ(/obj/item/organ/dwarfgland, regenerates = FALSE),
		),
	)
/mob/living/carbon/human/species/dwarf //species admin spawn path
	race = /datum/species/dwarf //and the race the path is set to.

/datum/species/dwarf/check_roundstart_eligible()
	if(SSholidays.holidays && SSholidays.holidays[HALLOWEEN])
		return TRUE
	return ..()

/datum/species/dwarf/on_species_gain(mob/living/carbon/C, datum/species/old_species)
	. = ..()
	if(!is_active_on(C))
		return
	var/mob/living/carbon/human/H = C
	H.AddElement(/datum/element/dwarfism, COMSIG_SPECIES_LOSS, src)

/datum/species/dwarf/random_name(gender,unique,lastname)
	return "[pick(GLOB.dwarf_first)] [pick(GLOB.dwarf_last)]"

//Dwarf Speech handling - Basically a filter/forces them to say things. The IC helper
/datum/species/dwarf/proc/handle_speech(mob/living/carbon/source, list/speech_args)
	SIGNAL_HANDLER
	if(!is_active_on(source))
		return
	var/message = speech_args[SPEECH_MESSAGE]
	if(speech_args[SPEECH_LANGUAGE] != /datum/language/dwarf && message[1] != "*" && message[1] != "!") // No accent if they speak their language
		message = " [message]" //Credits to goonstation for the strings list.
		var/list/dwarf_words = strings("dwarf_replacement.json", "dwarf") //thanks to regex too.
		for(var/word in splittext(message," "))
			var/value = dwarf_words[word] //Thus they will always be in character.
			if(!value)
				continue
			if(islist(value)) //Whether they like it or not.
				value = pick(value) //This could be drastically reduced if needed though.
			message = replacetextEx(message, " [uppertext(word)]", " [uppertext(value)]")
			message = replacetextEx(message, " [capitalize(word)]", " [capitalize(value)]")
			message = replacetextEx(message, " [word]", " [value]") //Also its scottish.

	if(prob(3))
		message += ". Во Славу Армока!!"
	speech_args[SPEECH_MESSAGE] = trim(message)

//This mostly exists because my testdwarf's liver died while trying to also not die due to no alcohol.
/obj/item/organ/liver/dwarf
	name = "dwarf liver"
	icon_state = "liver"
	desc = "A dwarven liver, theres something magical about seeing one of these up close."
	alcohol_tolerance = 0 //dwarves really shouldn't be dying to alcohol.
	toxTolerance = 5 //Shrugs off 5 units of toxins damage.
	maxHealth = 150 //More health than the average liver, as you aren't going to be replacing this.
	//If it does need replaced with a standard human liver, prepare for hell.

//alcohol gland
/obj/item/organ/dwarfgland
	name = "dwarf alcohol gland"
	slot = ORGAN_SLOT_DWARF_GLAND
	icon_state = "plasma" //Yes this is a actual icon in icons/obj/surgery.dmi
	desc = "A genetically engineered gland which is hopefully a step forward for humanity."
	w_class = WEIGHT_CLASS_NORMAL
	var/stored_alcohol = 250 //They start with 250 units, that ticks down and eventaully bad effects occur
	var/max_alcohol = 500 //Max they can attain, easier than you think to OD on alcohol.
	var/heal_rate = 0.5 //The rate they heal damages over 400 alcohol stored. Default is 0.5 so we times 3 since 3 seconds.
	var/alcohol_rate = 0.25 //The rate the alcohol ticks down per each iteration of dwarf_eth_ticker completing.
	//These count in on_life ticks which should be 2 seconds per every increment of 1 in a perfect world.
	var/dwarf_eth_ticker = 0 //Currently set =< 1, that means this will fire the proc around every 2 seconds
	var/last_alcohol_spam
	food_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/ethanol = 10)

/obj/item/organ/dwarfgland/on_life() //Primary loop to hook into to start delayed loops for other loops..
	. = ..()
	if(owner && owner.stat != DEAD)
		dwarf_eth_ticker++
		if(dwarf_eth_ticker >= 1) //Alcohol reagent check should be around 2 seconds, since a tick is around 2 seconds.
			dwarf_eth_cycle()
			dwarf_eth_ticker = 0

//Handles the dwarf alcohol cycle tied to on_life, it ticks in dwarf_cycle_ticker.
/obj/item/organ/dwarfgland/proc/dwarf_eth_cycle()
	//BOOZE POWER
	var/init_stored_alcohol = stored_alcohol
	for(var/datum/reagent/R in owner.reagents.reagent_list)
		if(istype(R, /datum/reagent/consumable/ethanol))
			var/datum/reagent/consumable/ethanol/E = R
			stored_alcohol = clamp(stored_alcohol + E.boozepwr / 50, 0, max_alcohol)
	var/heal_amt = heal_rate
	stored_alcohol -= alcohol_rate //Subtracts alcohol_Rate from stored alcohol so EX: 250 - 0.25 per each loop that occurs.
	if(stored_alcohol > 400) //If they are over 400 they start regenerating
		owner.adjustBruteLoss(-heal_amt) //But its alcohol, there will be other issues here.
		owner.adjustFireLoss(-heal_amt) //Unless they drink casually all the time.
		owner.adjustOxyLoss(-heal_amt)
		owner.adjustCloneLoss(-heal_amt) //Also they will probably get brain damage if thats a thing here.
	if(init_stored_alcohol + 0.5 < stored_alcohol) //recovering stored alcohol at a steady rate of +0.75, no spam.
		return
	switch(stored_alcohol)
		if(0 to 24)
			if(last_alcohol_spam + 8 SECONDS < world.time)
				to_chat(owner, "<span class='userdanger'>ПРОКЛЯТЬЕ, ЭТА СУХОСТЬ В ГОРЛЕ МЕНЯ УБЬЕТ! МНЕ НУЖНО ВЫПИТЬ.</span>")
				last_alcohol_spam = world.time
			owner.adjustToxLoss(10)
		if(25 to 50)
			if(last_alcohol_spam + 20 SECONDS < world.time)
				to_chat(owner, "<span class='danger'>Ох, ЧЁРТ, мне нужна выпивка!</span>")
				last_alcohol_spam = world.time
		if(51 to 75)
			if(last_alcohol_spam + 35 SECONDS < world.time)
				to_chat(owner, "<span class='warning'>Ваше тело побаливает, вам бы пропустить пару кружек бухла...</span>")
				last_alcohol_spam = world.time
		if(76 to 100)
			if(last_alcohol_spam + 40 SECONDS < world.time)
				to_chat(owner, "<span class='notice'>Пинта с алкогольным напитком сейчас была бы как никогда кстати.</span>")
				last_alcohol_spam = world.time
		if(101 to 150)
			if(last_alcohol_spam + 50 SECONDS < world.time)
				to_chat(owner, "<span class='notice'>Вы ощущаете желание отведать хорошей выпивки.</span>")
				last_alcohol_spam = world.time
