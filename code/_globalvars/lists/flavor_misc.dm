//Preferences stuff
	//Character Directory
GLOBAL_LIST_INIT(char_directory_tags, list("Pred", "Pred-Pref", "Prey", "Prey-Pref", "Switch", "Non-Vore", "Unset"))
GLOBAL_LIST_INIT(char_directory_erptags, list("Top", "Top-Pref", "Bottom", "Bottom-Pref", "Submissive Top", "Dominant Bottom", "Switch", "No ERP", "Unset"))
GLOBAL_LIST_INIT(char_directory_gendertags, list("Female", "Futa", "Male", "MtF", "FtM", "N/B", "Unset"))
/// Initialized sprite accessory lists, registered by reference for whitelist cache warming.
GLOBAL_LIST_EMPTY(sprite_accessory_lists)
	//Hairstyles
GLOBAL_LIST_EMPTY(hair_styles_list)			//stores /datum/sprite_accessory/hair indexed by name
GLOBAL_LIST_EMPTY(hair_styles_male_list)		//stores only hair names
GLOBAL_LIST_EMPTY(hair_styles_female_list)	//stores only hair names
GLOBAL_LIST_EMPTY(facial_hair_styles_list)	//stores /datum/sprite_accessory/facial_hair indexed by name
GLOBAL_LIST_EMPTY(facial_hair_styles_male_list)	//stores only hair names
GLOBAL_LIST_EMPTY(facial_hair_styles_female_list)	//stores only hair names
GLOBAL_LIST_EMPTY(hair_gradients_list) //stores /datum/sprite_accessory/hair_gradient indexed by name
	//Underwear
GLOBAL_LIST_EMPTY_TYPED(underwear_list, /datum/sprite_accessory/underwear/bottom)		//stores bottoms indexed by name
GLOBAL_LIST_EMPTY(underwear_m)	//stores only underwear name
GLOBAL_LIST_EMPTY(underwear_f)	//stores only underwear name
	//Undershirts
GLOBAL_LIST_EMPTY_TYPED(undershirt_list, /datum/sprite_accessory/underwear/top) 	//stores tops indexed by name
GLOBAL_LIST_EMPTY(undershirt_m)	 //stores only undershirt name
GLOBAL_LIST_EMPTY(undershirt_f)	 //stores only undershirt name
	//Socks
GLOBAL_LIST_EMPTY_TYPED(socks_list, /datum/sprite_accessory/underwear/socks)		//stores socks indexed by name
	//Lizard Bits (all datum lists indexed by name)
GLOBAL_LIST_EMPTY(tails_list_lizard)
GLOBAL_LIST_EMPTY(animated_tails_list_lizard)
GLOBAL_LIST_EMPTY(snouts_list)
GLOBAL_LIST_EMPTY(horns_list)
GLOBAL_LIST_EMPTY(frills_list)
GLOBAL_LIST_EMPTY(spines_list)
GLOBAL_LIST_EMPTY(legs_list)
GLOBAL_LIST_EMPTY(animated_spines_list)

	//Mutant Human bits
GLOBAL_LIST_EMPTY(tails_list_human)
GLOBAL_LIST_EMPTY(animated_tails_list_human)
GLOBAL_LIST_EMPTY(ears_list)
GLOBAL_LIST_EMPTY(wings_list)
GLOBAL_LIST_EMPTY(wings_open_list)
GLOBAL_LIST_EMPTY(deco_wings_list)
GLOBAL_LIST_EMPTY(r_wings_list)
GLOBAL_LIST_EMPTY(insect_wings_list)
GLOBAL_LIST_EMPTY(insect_fluffs_list)
GLOBAL_LIST_EMPTY(insect_markings_list)
GLOBAL_LIST_EMPTY(arachnid_legs_list)
GLOBAL_LIST_EMPTY(arachnid_spinneret_list)
GLOBAL_LIST_EMPTY(arachnid_mandibles_list)
GLOBAL_LIST_EMPTY(caps_list)

	//Bark bits
GLOBAL_LIST_EMPTY(bark_list)
GLOBAL_LIST_EMPTY(bark_datums)
GLOBAL_LIST_EMPTY(bark_random_list)

//a way to index the right bodypart list given the type of bodypart
GLOBAL_LIST_INIT(mutant_reference_list, list(
	"tail_lizard" = GLOB.tails_list_lizard,
	"waggingtail_lizard" = GLOB.animated_tails_list_lizard,
	"spines" = GLOB.spines_list,
	"waggingspines" = GLOB.animated_spines_list,
	"snout" = GLOB.snouts_list,
	"frills" = GLOB.frills_list,
	"horns" = GLOB.horns_list,
	"ears" = GLOB.ears_list,
	"wings" = GLOB.wings_list,
	"wingsopen" = GLOB.wings_open_list,
	"deco_wings" = GLOB.deco_wings_list,
	"legs" = GLOB.legs_list,
	"insect_wings" = GLOB.insect_wings_list,
	"insect_fluff" = GLOB.insect_fluffs_list,
	"insect_markings" = GLOB.insect_markings_list,
	"arachnid_legs" = GLOB.arachnid_legs_list,
	"arachnid_spinneret" = GLOB.arachnid_spinneret_list,
	"arachnid_mandibles" = GLOB.arachnid_mandibles_list,
	"caps" = GLOB.caps_list,
	"ipc_screen" = GLOB.ipc_screens_list,
	"ipc_antenna" = GLOB.ipc_antennas_list,
	"mam_tail" = GLOB.mam_tails_list,
	"mam_waggingtail" = GLOB.mam_tails_animated_list,
	"mam_body_markings" = GLOB.mam_body_markings_list,
	"mam_ears" = GLOB.mam_ears_list,
	"mam_snouts" = GLOB.mam_snouts_list,
	"taur" = GLOB.taur_list,
	"xenodorsal" = GLOB.xeno_dorsal_list,
	"xenohead" = GLOB.xeno_head_list,
	"xenotail" = GLOB.xeno_tail_list))

//references wag types to regular types, wings open to wings, etc
GLOBAL_LIST_INIT(mutant_transform_list, list("wingsopen" = "wings",
	"waggingtail_lizard" = "tail_lizard",
	"waggingspines" = "spines",
	"mam_waggingtail" = "mam_tail"))

GLOBAL_LIST_INIT(head_mutant_parts_for_severed_head, list(
	"snout",
	"mam_snouts",
	"frills",
	"horns",
	"ears",
	"mam_ears",
	"caps",
	"ipc_screen",
	"ipc_antenna",
	"xenohead",
	"arachnid_mandibles",
	"insect_fluff",
))

GLOBAL_LIST_INIT(ghost_forms_with_directions_list, list(
	"ghost",
	"ghostian",
	"ghostian2",
	"ghostking",
	"ghost_red",
	"ghost_black",
	"ghost_blue",
	"ghost_yellow",
	"ghost_green",
	"ghost_pink",
	"ghost_cyan",
	"ghost_dblue",
	"ghost_dred",
	"ghost_dgreen",
	"ghost_dcyan",
	"ghost_grey",
	"ghost_dyellow",
	"ghost_dpink",
	"skeleghost",
	"ghost_purpleswirl",
	"ghost_rainbow",
	"ghost_fire",
	"ghost_funkypurp",
	"ghost_pinksherbert",
	"ghost_blazeit",
	"ghost_mellow",
	"ghost_camo",
	"catghost")) //stores the ghost forms that support directional sprites
GLOBAL_LIST_INIT(ghost_forms_with_accessories_list, list("ghost")) //stores the ghost forms that support hair and other such things

GLOBAL_LIST_INIT(ai_core_display_screens, list(
	":thinking:",
	"Alien",
	"Angel",
	"Angryface",
	"AtlantisCZE",
	"Banned",
	"Bliss",
	"Blue",
	"Boy",
	"Boy-Malf",
	"Girl",
	"Girl-Malf",
	"Database",
	"Dorf",
	"Firewall",
	"Fuzzy",
	"Gentoo",
	"Glitchman",
	"Gondola",
	"Goon",
	"Hades",
	"Heartline",
	"Helios",
	"Hotdog",
	"Hourglass",
	"House",
	"Inverted",
	"Jack",
	"Matrix",
	"Monochrome",
	"Mothman",
	"Murica",
	"Nanotrasen",
	"Not Malf",
	"Patriot",
	"Pirate",
	"Portrait",
	"President",
	"Rainbow",
	"Clown",
	"Random",
	"Ravensdale",
	"Red October",
	"Red",
	"Royal",
	"Searif",
	"Serithi",
	"SilveryFerret",
	"Smiley",
	"Static",
	"Syndicat Meow",
	"TechDemon",
	"Terminal",
	"Text",
	"Too Deep",
	"Triumvirate",
	"Triumvirate-M",
	"Wasp",
	"Weird",
	"Xerxes",
	"Yes-Man",
	"Anon",
	"Cheese",
	"Voiddonut",
	"Darkmatter",
	"Nadburn",
	"Rainbowslime",
	"Catamari",
	"Hippy"
	))

/proc/resolve_ai_icon(input, radial_preview = FALSE, client/C, dead = FALSE)
	if(!input)
		return "ai"

	if(C)
		for(var/datum/ai_donator_screen/donor_screen in GLOB.ai_donator_screens)
			if(donor_screen.name == input && donor_screen.is_allowed_for(C.key))
				if(dead && donor_screen.icon_state_dead)
					return donor_screen.icon_state_dead
				return donor_screen.icon_state

	if(!(input in GLOB.ai_core_display_screens))
		return "ai"

	if(radial_preview)
		return "ai-[lowertext(input)]"

	if(input == "Random")
		input = pick(GLOB.ai_core_display_screens - "Random")
	if(input == "Portrait")
		var/datum/portrait_picker/tgui = new(usr)
		tgui.ui_interact(usr)
		return "ai-portrait"

	return "ai-[lowertext(input)]"

GLOBAL_LIST_INIT(security_depts_prefs, list(SEC_DEPT_RANDOM, SEC_DEPT_NONE, SEC_DEPT_ENGINEERING, SEC_DEPT_MEDICAL, SEC_DEPT_SCIENCE, SEC_DEPT_SUPPLY))

//Backpacks
#define DBACKPACK "Department Backpack"
#define DSATCHEL "Department Satchel"
#define DDUFFELBAG "Department Duffel Bag"
GLOBAL_LIST_INIT(backbaglist, list(DBACKPACK, DSATCHEL, DDUFFELBAG, //everything after this point is a non-department backpack
		"Grey Backpack" = 		/obj/item/storage/backpack,
		"Grey Satchel" = 		/obj/item/storage/backpack/satchel,
		"Grey Duffel Bag" = 	/obj/item/storage/backpack/duffelbag,
		"Leather Satchel" = 	/obj/item/storage/backpack/satchel/leather,
		"Black Pocketbook" = 	/obj/item/storage/backpack/pocketbook, //A new fancy bag - Gardelin0 adoon
		"Brown Pocketbook" = 	/obj/item/storage/backpack/pocketbook/brown,
		"Auburn Pocketbook" = 	/obj/item/storage/backpack/pocketbook/reddish,
		"Snail Shell" = 		/obj/item/storage/backpack/snail,
		"Sloog Shell" = 		/obj/item/storage/backpack/sloogshell,
		"Hipbag" = 				/obj/item/storage/backpack/hipbag,
		"Tan Hipbag" = 			/obj/item/storage/backpack/hipbag/tan,
		"Green Hipbag" = 		/obj/item/storage/backpack/hipbag/green,
	))

//Suit/Skirt
#define PREF_SUIT "Jumpsuit"
#define PREF_SKIRT "Jumpskirt"
GLOBAL_LIST_INIT(jumpsuitlist, list(PREF_SUIT, PREF_SKIRT))

//Uplink spawn loc
#define UPLINK_PDA		"PDA"
#define UPLINK_RADIO	"Radio"
#define UPLINK_PEN		"Pen" //like a real spy!
#define UPLINK_IMPLANT "Implant"
#define UPLINK_IMPLANT_WITH_PRICE "[UPLINK_IMPLANT] (-[UPLINK_IMPLANT_TELECRYSTAL_COST] CR)"
// What we show to the user
GLOBAL_LIST_INIT(uplink_spawn_loc_list, list(UPLINK_PDA, UPLINK_RADIO, UPLINK_PEN, UPLINK_IMPLANT_WITH_PRICE))
// What is actually saved; if the uplink implant price changes, it won't affect save files then
GLOBAL_LIST_INIT(uplink_spawn_loc_list_save, list(UPLINK_PDA, UPLINK_RADIO, UPLINK_PEN, UPLINK_IMPLANT))


//List of cached alpha masked icons.
GLOBAL_LIST_EMPTY(alpha_masked_worn_icons)

	//radical shit
GLOBAL_LIST_INIT(hit_appends, list("-OOF", "-ACK", "-UGH", "-HRNK", "-HURGH", "-GLORF"))

GLOBAL_LIST_INIT(scarySounds, list('sound/weapons/thudswoosh.ogg','sound/weapons/taser.ogg','sound/weapons/armbomb.ogg','sound/voice/hiss1.ogg','sound/voice/hiss2.ogg','sound/voice/hiss3.ogg','sound/voice/hiss4.ogg','sound/voice/hiss5.ogg','sound/voice/hiss6.ogg','sound/effects/glassbr1.ogg','sound/effects/glassbr2.ogg','sound/effects/glassbr3.ogg','sound/items/welder.ogg','sound/items/welder2.ogg','sound/machines/airlock.ogg','sound/effects/clownstep1.ogg','sound/effects/clownstep2.ogg'))


// Reference list for disposal sort junctions. Set the sortType variable on disposal sort junctions to
// the index of the sort department that you want. For example, sortType set to 2 will reroute all packages
// tagged for the Cargo Bay.

/* List of sortType codes for mapping reference
0 Waste
1 Disposals - All unwrapped items and untagged parcels get picked up by a junction with this sortType. Usually leads to the recycler.
2 Cargo Bay
3 QM Office
4 Engineering
5 CE Office
6 Atmospherics
7 Security
8 HoS Office
9 Medbay
10 CMO Office
11 Chemistry
12 Research
13 RD Office
14 Robotics
15 HoP Office
16 Library
17 Chapel
18 Theatre
19 Bar
20 Kitchen
21 Hydroponics
22 Janitor
23 Genetics
24 Circuitry
25 Toxins
26 Dormitories
27 Virology
28 Xenobiology
29 Law Office
30 Detective's Office
*/

//The whole system for the sorttype var is determined based on the order of this list,
//disposals must always be 1, since anything that's untagged will automatically go to disposals, or sorttype = 1 --Superxpdude

//If you don't want to fuck up disposals, add to this list, and don't change the order.
//If you insist on changing the order, you'll have to change every sort junction to reflect the new order. --Pete

GLOBAL_LIST_INIT(TAGGERLOCATIONS, list("Disposals",
	"Cargo Bay", "QM Office", "Engineering", "CE Office",
	"Atmospherics", "Security", "HoS Office", "Medbay",
	"CMO Office", "Chemistry", "Research", "RD Office",
	"Robotics", "HoP Office", "Library", "Chapel", "Theatre",
	"Bar", "Kitchen", "Hydroponics", "Janitor Closet","Genetics",
	"Circuitry", "Toxins", "Dormitories", "Virology",
	"Xenobiology", "Law Office","Detective's Office"))

GLOBAL_LIST_INIT(station_prefixes, world.file2list("strings/station_prefixes.txt") + "")

GLOBAL_LIST_INIT(station_names, world.file2list("strings/station_names.txt" + ""))

GLOBAL_LIST_INIT(station_suffixes, world.file2list("strings/station_suffixes.txt"))

GLOBAL_LIST_INIT(server_taglines, world.file2list("[global.config.directory]/server_taglines.txt"))

GLOBAL_LIST_INIT(greek_letters, world.file2list("strings/greek_letters.txt"))

GLOBAL_LIST_INIT(phonetic_alphabet, world.file2list("strings/phonetic_alphabet.txt"))

GLOBAL_LIST_INIT(numbers_as_words, world.file2list("strings/numbers_as_words.txt"))

/proc/generate_number_strings()
	var/list/L[198]
	for(var/i in 1 to 99)
		L += "[i]"
		L += "\Roman[i]"
	return L

GLOBAL_LIST_INIT(station_numerals, greek_letters + phonetic_alphabet + numbers_as_words + generate_number_strings())

GLOBAL_LIST_INIT(admiral_messages, list("Do you know how expensive these stations are?","Stop wasting my time.","I was sleeping, thanks a lot.","Stand and fight you cowards!","You knew the risks coming in.","Stop being paranoid.","Whatever's broken just build a new one.","No.", "<i>null</i>","<i>Error: No comment given.</i>", "It's a good day to die!"))

GLOBAL_LIST_INIT(redacted_strings, list("\[REDACTED\]", "\[CLASSIFIED\]", "\[ARCHIVED\]", "\[EXPLETIVE DELETED\]", "\[EXPUNGED\]", "\[INFORMATION ABOVE YOUR SECURITY CLEARANCE\]", "\[MOVE ALONG CITIZEN\]", "\[NOTHING TO SEE HERE\]", "\[ACCESS DENIED\]"))

GLOBAL_LIST_INIT(wisdoms, world.file2list("strings/wisdoms.txt"))

//LANGUAGE CHARACTER CUSTOMIZATION
GLOBAL_LIST_INIT(speech_verbs, list("default", "says", "gibbers", "states", "chitters", "chimpers", "declares", "bellows", "buzzes" ,"beeps", "chirps", "clicks", "hisses" ,"poofs" , "puffs", "rattles", "mewls" ,"barks", "blorbles", "squeaks", "squawks", "flutters", "warbles", "caws", "gekkers", "clucks", "mumbles", "crackles", "rawrs", "merps", "roars", "rustles", "shrieks"))
GLOBAL_LIST_INIT(speech_verbs_ru, list("Обычный", "говорит", "лепечет", "констатирует", "стрекочет", "обезьянит", "объявляет", "ревёт", "жужжит" ,"сигналит", "чирикает", "кликает", "шипит" ,"ухает" , "пыхтит", "гремит", "мяучит" ,"гавкает", "блорпает", "пищит", "взвизгивает", "трепещет", "поёт", "каркает", "тявкает", "кудахчет", "бормочет", "потрескивает", "рявкает", "мерпает", "рычит", "шелестит", "визжит"))
GLOBAL_LIST_INIT(roundstart_tongues, list("default", "human tongue" = /obj/item/organ/tongue, "lizard tongue" = /obj/item/organ/tongue/lizard, "canine tongue" = /obj/item/organ/tongue/canine, "feline tongue" = /obj/item/organ/tongue/feline, "bird tongue" = /obj/item/organ/tongue/bird, "skeleton tongue" = /obj/item/organ/tongue/bone, "fly tongue" = /obj/item/organ/tongue/fly, "IPC tongue" = /obj/item/organ/tongue/robot/ipc, "xeno tongue" = /obj/item/organ/tongue/alien/hybrid))
GLOBAL_LIST_INIT(roundstart_tongues_ru, list("Обычный", "Человеческий" = /obj/item/organ/tongue, "Ящерский" = /obj/item/organ/tongue/lizard, "Псовый" = /obj/item/organ/tongue/canine, "Кошачий" = /obj/item/organ/tongue/feline, "Птичий" = /obj/item/organ/tongue/bird, "Скелетный" = /obj/item/organ/tongue/bone, "Мушиный" = /obj/item/organ/tongue/fly, "КПБ/IPC" = /obj/item/organ/tongue/robot/ipc, "Ксеноморфный" = /obj/item/organ/tongue/alien/hybrid))
GLOBAL_LIST_INIT(mob_laughs, list("Default", "Male", "Female", "Felinid", "Insect", "Vox", "Slime Cat", "Slime Male", "Slime Female"))
GLOBAL_LIST_INIT(mob_laughs_ru, list("Обычный", "Мужской", "Женский", "Фелинидский", "Инсектоидный", "Воксовый", "Слаймокошачьий", "Слаймовый мужской", "Слаймовый женский"))

//SPECIES BODYPART LISTS
//locked parts are those that your picked species requires to have
//unlocked parts are those that anyone can choose on customisation regardless
//parts not in unlocked, but in all, are thus locked
GLOBAL_LIST_INIT(all_mutant_parts, list("tail_lizard" = "Tail", "mam_tail" = "Tail", "snout" = "Snout", "frills" = "Frills", "spines" = "Spines", "mam_body_markings" = "Species Markings" , "mam_ears" = "Ears", "ears" = "Ears", "mam_snouts" = "Snout", "legs" = "Legs", "deco_wings" = "Decorative Wings", "insect_wings" = "Insect Wings", "insect_fluff" = "Neck And Spine", "taur" = "Tauric Body", "insect_markings" = "Insect Markings", "wings" = "Wings", "arachnid_legs" = "Arachnid Legs", "arachnid_spinneret" = "Spinneret", "arachnid_mandibles" = "Mandibles", "xenohead" = "Caste Head", "xenotail" = "Tail", "xenodorsal" = "Dorsal Spines", "ipc_screen" = "Screen", "ipc_antenna" = "Antenna", "meat_type" = "Meat Type", "horns" = "Horns"))
GLOBAL_LIST_INIT(unlocked_mutant_parts, list("horns", "insect_fluff"))
GLOBAL_LIST_INIT(mismatched_toggle_parts, list("xenohead", "xenodorsal"))

//parts in either of the above two lists that require a second option that allows them to be coloured
GLOBAL_LIST_INIT(colored_mutant_parts, list("insect_wings" = "wings_color", "deco_wings" = "wings_color", "insect_fluff" = "insect_fluff_color", "insect_markings" = "insect_markings_color", "horns" = "horns_color"))

//body ids that have greyscale sprites
GLOBAL_LIST_INIT(greyscale_limb_types, list("human","moth","lizard","pod","plant","jelly","slime","golem","slimelumi","stargazer","mush","ethereal","snail","c_golem","b_golem","mammal","xeno","ipc","insect","synthliz","avian","sergal","sergal2","aquatic", "vox", "shadekin", "nucleation", "teshari"))

//body ids that have prosthetic sprites
GLOBAL_LIST_INIT(prosthetic_limb_types, list("xion","bishop","cybersolutions","grayson","hephaestus","nanotrasen","talon","veymed","morpheus")) //I don't know if i can module this to splurt

//body ids that have non-gendered bodyparts
GLOBAL_LIST_INIT(nongendered_limb_types, list("fly", "zombie" ,"synth", "shadow", "cultgolem", "agent", "plasmaman", "clockgolem", "clothgolem"))

//list of eye types, corresponding to a respective left and right icon state for the set of eyes
GLOBAL_LIST_INIT(eye_types, list("normal", "wide", "far", "big", "insect", "moth", "double", "double2", "double3", "dragon", "spider", "cyclops", "bigcyclops", "skrell", "slime", "third", "thirdbig", "spectre", "vox", "shadekin", "teshari", "noodle", "none"))

//стили моргания и подписи к ним
GLOBAL_LIST_INIT(blink_styles, list(
	BLINK_STYLE_NORMAL = "Обычное (горизонтальное)",
	BLINK_STYLE_VERTICAL = "Вертикальное",
	BLINK_STYLE_FLICKER = "Мерцающее",
	BLINK_STYLE_WINK_LEFT = "Подмигивание левым глазом",
	BLINK_STYLE_WINK_RIGHT = "Подмигивание правым глазом",
	BLINK_STYLE_ALTERNATING = "Попеременное",
	BLINK_STYLE_DOUBLE = "Двойное",
))

//доступные скорости моргания (проценты от базовой)
GLOBAL_LIST_INIT(blink_speeds, alist(
	BLINK_SPEED_MIN = "Очень медленно (0.5×)",
	75 = "Медленно (0.75×)",
	BLINK_SPEED_NORMAL = "Обычно (1×)",
	150 = "Быстро (1.5×)",
	BLINK_SPEED_MAX = "Очень быстро (2×)",
))

//list linking bodypart bitflags to their actual names
GLOBAL_LIST_INIT(bodypart_names, list(num2text(HEAD) = "Head", num2text(CHEST) = "Chest", num2text(LEG_LEFT) = "Left Leg", num2text(LEG_RIGHT) = "Right Leg", num2text(ARM_LEFT) = "Left Arm", num2text(ARM_RIGHT) = "Right Arm"))
// list linking bodypart names back to the bitflags
GLOBAL_LIST_INIT(bodypart_values, list("Head" = num2text(HEAD), "Chest" = num2text(CHEST), "Left Leg" = num2text(LEG_LEFT), "Right Leg" = num2text(LEG_RIGHT), "Left Arm" = num2text(ARM_LEFT), "Right Arm" = num2text(ARM_RIGHT)))

GLOBAL_LIST_INIT(junkmail_messages, world.file2list("strings/junkmail.txt"))
