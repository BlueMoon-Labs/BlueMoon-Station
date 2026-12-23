/////////////////////////////////////////
//////////Cybernetic Implants////////////
/////////////////////////////////////////
/datum/design/cyberimp_welding
	name = "Welding Shield Eyes"
	desc = "Эти реагирующие на свет микрощитки защитят вас от сварки и вспышек, не закрывая обзор."
	id = "ci-welding"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 600, /datum/material/glass = 400)
	build_path = /obj/item/organ/eyes/robotic/toggled/w_shield
	category = list("Cybernetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/cyberimp_gloweyes
	name = "Luminescent Eyes"
	desc = "Пара кибернетических глаз, способных излучать разноцветный свет."
	id = "ci-gloweyes"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 600, /datum/material/glass = 1000)
	build_path = /obj/item/organ/eyes/robotic/toggled/glow
	category = list("Cybernetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

// Derivative of glow eyes
/datum/design/cyberimp_gloweyes/cyberimp_hypnoeyes
	name = "Mesmer Eyes"
	desc = "Кибернетические глаза со встроенными меметическими подсистемами."
	id = "ci-hypnoeyes"
	build_path = /obj/item/organ/eyes/robotic/hypno

/datum/design/cyberimp_thermals
	name = "Corporate Thermal Eyes"
	desc = "Эти кибернетические глаза дадут вам тепловое зрение. В комплект входит вертикальный щелевой зрачок."
	id = "ci-thermals"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 60
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/silver = 600, /datum/material/gold = 600, /datum/material/plasma = 1000, /datum/material/diamond = 2000)
	build_path = /obj/item/organ/eyes/robotic/toggled/thermals/sec_level
	category = list("Cybernetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/cyberimp_thermals/hack
	name = "Thermal Eyes"
	id = "ci-thermals-hack"
	build_path = /obj/item/organ/eyes/robotic/toggled/thermals
	hacked_only = TRUE

/////////////////////
//Cybernetic organs//
/////////////////////

/datum/design/cybernetic_liver
	name = "Basic Cybernetic Liver"
	desc = "Базовая кибернетическая печень."
	id = "cybernetic_liver"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/organ/liver/cybernetic
	category = list("Cybernetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cybernetic_liver/tier2
	name = "Cybernetic Liver"
	desc = "Кибернетическая печень."
	id = "cybernetic_liver_tier2"
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/organ/liver/cybernetic/tier2

/datum/design/cybernetic_liver/tier3
	name = "Upgraded Cybernetic Liver"
	desc = "Модернизированная кибернетическая печень."
	id = "cybernetic_liver_tier3"
	construction_time = 50
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500, /datum/material/silver = 600, /datum/material/gold = 600, /datum/material/plasma = 1000, /datum/material/diamond = 2000)
	build_path = /obj/item/organ/liver/cybernetic/tier3

/datum/design/cybernetic_heart
	name = "Basic Cybernetic Heart"
	desc = "Базовое кибернетическое сердце."
	id = "cybernetic_heart"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/organ/heart/cybernetic
	category = list("Cybernetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cybernetic_heart/tier2
	name = "Cybernetic Heart"
	desc = "Кибернетическое сердце."
	id = "cybernetic_heart_tier2"
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/organ/heart/cybernetic/tier2

/datum/design/cybernetic_heart/tier3
	name = "Upgraded Cybernetic Heart"
	desc = "Модернизированное кибернетическое сердце."
	id = "cybernetic_heart_tier3"
	construction_time = 50
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500, /datum/material/silver = 600, /datum/material/gold = 600, /datum/material/plasma = 1000, /datum/material/diamond = 2000)
	build_path = /obj/item/organ/heart/cybernetic/tier3

/datum/design/cybernetic_lungs
	name = "Basic Cybernetic Lungs"
	desc = "Базовая пара кибернетических легких."
	id = "cybernetic_lungs"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/organ/lungs/cybernetic
	category = list("Cybernetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cybernetic_lungs/tier2
	name = "Cybernetic Lungs"
	desc = "Пара кибернетических легких."
	id = "cybernetic_lungs_tier2"
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/organ/lungs/cybernetic/tier2

/datum/design/cybernetic_lungs/tier3
	name = "Upgraded Cybernetic Lungs"
	desc = "Пара модернизированных кибернетических легких."
	id = "cybernetic_lungs_tier3"
	construction_time = 50
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500, /datum/material/silver = 600, /datum/material/gold = 600, /datum/material/plasma = 1000, /datum/material/diamond = 2000)
	build_path = /obj/item/organ/lungs/cybernetic/tier3

/datum/design/cybernetic_stomach
	name = "Basic Cybernetic Stomach"
	desc = "Базовый кибернетический желудок."
	id = "cybernetic_stomach"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/organ/stomach/cybernetic
	category = list("Cybernetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cybernetic_stomach/tier2
	name = "Cybernetic Stomach"
	desc = "Кибернетический желудок."
	id = "cybernetic_stomach_tier2"
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/organ/stomach/cybernetic/tier2

/datum/design/cybernetic_stomach/tier3
	name = "Upgraded Cybernetic Stomach"
	desc = "Модернизированный кибернетический желудок."
	id = "cybernetic_stomach_tier3"
	construction_time = 50
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500, /datum/material/silver = 600, /datum/material/gold = 600, /datum/material/plasma = 1000, /datum/material/diamond = 2000)
	build_path = /obj/item/organ/stomach/cybernetic/tier3

/datum/design/cybernetic_tongue
	name = "Cybernetic tongue"
	desc = "Причудливый кибернетический язык."
	id = "cybernetic_tongue"
	build_type = PROTOLATHE | MECHFAB
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/organ/tongue/cybernetic
	category = list("Cybernetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cybernetic_ears
	name = "Cybernetic Ears"
	desc = "Пара кибернетических ушей."
	id = "cybernetic_ears"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 30
	materials = list(/datum/material/iron = 250, /datum/material/glass = 400)
	build_path = /obj/item/organ/ears/cybernetic
	category = list("Cybernetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cybernetic_ears_u
	name = "Upgraded Cybernetic Ears"
	desc = "Пара модернизированных кибернетических ушей."
	id = "cybernetic_ears_u"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500, /datum/material/silver = 500)
	build_path = /obj/item/organ/ears/cybernetic/upgraded
	category = list("Cybernetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/////////////////////
/////Synth Organs////
/////////////////////

/////////////////////////////////////////
////////////Medical Prosthetics//////////
/////////////////////////////////////////

/datum/design/basic_l_arm
	name = "Surplus prosthetic left arm"
	desc = "Базовый устаревший и хрупкий протез левой руки."
	id = "basic_l_arm"
	build_type = PROTOLATHE | MECHFAB
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 2500)
	construction_time = 20
	build_path = /obj/item/bodypart/l_arm/robot/surplus
	category = list("Prosthetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/basic_r_arm
	name = "Surplus prosthetic right arm"
	desc = "Базовый устаревший и хрупкий протез левой руки."
	id = "basic_r_arm"
	build_type = PROTOLATHE | MECHFAB
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 2500)
	construction_time = 20
	build_path = /obj/item/bodypart/r_arm/robot/surplus
	category = list("Prosthetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/basic_l_leg
	name = "Surplus prosthetic left leg"
	desc = "Базовый устаревший и хрупкий протез левой ноги."
	id = "basic_l_leg"
	build_type = PROTOLATHE | MECHFAB
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 2500)
	construction_time = 20
	build_path = /obj/item/bodypart/l_leg/robot/surplus
	category = list("Prosthetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/basic_r_leg
	name = "Surplus prosthetic right leg"
	desc = "Базовый устаревший и хрупкий протез правой ноги."
	id = "basic_r_leg"
	build_type = PROTOLATHE | MECHFAB
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 2500)
	construction_time = 20
	build_path = /obj/item/bodypart/r_leg/robot/surplus
	category = list("Prosthetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/adv_r_leg
	name = "Advanced prosthetic right leg"
	desc = "Усиленный протез правой ноги."
	id = "adv_r_leg"
	build_type = PROTOLATHE | MECHFAB
	materials = list(/datum/material/iron = 6000, /datum/material/glass = 3500, /datum/material/gold = 500, /datum/material/titanium = 800)
	construction_time = 40
	build_path = /obj/item/bodypart/r_leg/robot/surplus_upgraded
	category = list("Prosthetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/adv_l_leg
	name = "Advanced prosthetic left leg"
	desc = "Усиленный протез левой ноги."
	id = "adv_l_leg"
	build_type = PROTOLATHE | MECHFAB
	materials = list(/datum/material/iron = 6000, /datum/material/glass = 3500, /datum/material/gold = 500, /datum/material/titanium = 800)
	construction_time = 40
	build_path = /obj/item/bodypart/l_leg/robot/surplus_upgraded
	category = list("Prosthetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/adv_l_arm
	name = "Advanced prosthetic left arm"
	desc = "Усиленный протез левой руки."
	id = "adv_l_arm"
	build_type = PROTOLATHE | MECHFAB
	materials = list(/datum/material/iron = 6000, /datum/material/glass = 3500, /datum/material/gold = 500, /datum/material/titanium = 800)
	construction_time = 40
	build_path = /obj/item/bodypart/l_arm/robot/surplus_upgraded
	category = list("Prosthetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/adv_r_arm
	name = "Advanced prosthetic right arm"
	desc = "Усиленный протез правой руки."
	id = "adv_r_arm"
	build_type = PROTOLATHE | MECHFAB
	materials = list(/datum/material/iron = 6000, /datum/material/glass = 3500, /datum/material/gold = 500, /datum/material/titanium = 800)
	construction_time = 40
	build_path = /obj/item/bodypart/r_arm/robot/surplus_upgraded
	category = list("Prosthetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL


/////////////////////////////////////////
//////////////Organic Designs////////////
/////////////////////////////////////////
//Xeno organs for hand-made hives and stuff//
/datum/design/plasmavessel
	name = "Plasma Vessel"
	id = "plasmavessel"
	desc = "Проект ксенохимерного плазменного сосуда."
	build_type = PROTOLATHE
	construction_time = 150
	reagents_list = list(/datum/reagent/consumable/organicprecursor/xenochimeric = 200)
	build_path = /obj/item/organ/alien/plasmavessel/large/queen
	category = list("Organic Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE
	materials = list (/datum/material/glass = 30000, /datum/material/plasma = 10000)
	min_security_level = SEC_LEVEL_RED

/datum/design/resinspinner
	name = "Resin Spinner"
	id = "resinspinner"
	desc = "Проект ксенохимерной железы, вырабатывающей смолу."
	build_type = PROTOLATHE
	construction_time = 150
	reagents_list = list(/datum/reagent/consumable/organicprecursor/xenochimeric = 200)
	build_path = /obj/item/organ/alien/resinspinner
	category = list("Organic Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE
	materials = list (/datum/material/glass = 30000, /datum/material/plasma = 10000)
	min_security_level = SEC_LEVEL_RED

/datum/design/acidgland
	name = "Acid Gland"
	id = "acidgland"
	desc = "Проект ксенохимерной кислотной железы."
	build_type = PROTOLATHE
	construction_time = 150
	reagents_list = list(/datum/reagent/consumable/organicprecursor/xenochimeric = 200)
	build_path = /obj/item/organ/alien/acid
	category = list("Organic Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE
	materials = list (/datum/material/glass = 30000, /datum/material/plasma = 10000)
	min_security_level = SEC_LEVEL_RED

/datum/design/neurotoxingland
	name = "Neurotoxin Gland"
	id = "neurotoxin"
	desc = "Дизайн ксенохимерной нейротоксиновой железы."
	build_type = PROTOLATHE
	construction_time = 150
	reagents_list = list(/datum/reagent/consumable/organicprecursor/xenochimeric = 200)
	build_path = /obj/item/organ/alien/neurotoxin
	category = list("Organic Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE
	materials = list (/datum/material/glass = 30000, /datum/material/plasma = 10000)
	min_security_level = SEC_LEVEL_RED

/datum/design/eggsac
	name = "Egg Sac"
	id = "eggsac"
	desc = "Дизайн ксенохимерного яйцевого мешка."
	build_type = PROTOLATHE
	construction_time = 150
	reagents_list = list(/datum/reagent/consumable/organicprecursor/xenochimeric = 200)
	build_path = /obj/item/organ/alien/eggsac
	category = list("Organic Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE
	materials = list (/datum/material/glass = 30000, /datum/material/plasma = 10000)
	min_security_level = SEC_LEVEL_RED

/datum/design/hivenode
	name = "Hive node"
	id = "hivenode"
	desc = "Проект ксенохимерного узла улья."
	build_type = PROTOLATHE
	construction_time = 150
	reagents_list = list(/datum/reagent/consumable/organicprecursor/xenochimeric = 200)
	build_path = /obj/item/organ/alien/hivenode
	category = list("Organic Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE
	materials = list (/datum/material/glass = 30000, /datum/material/plasma = 10000)
	min_security_level = SEC_LEVEL_RED

/datum/design/alientongue
	name = "Alien Tongue"
	id = "alientongue"
	desc = "Проект ксенохимерного языка ксеноморфа."
	build_type = PROTOLATHE
	construction_time = 150
	reagents_list = list(/datum/reagent/consumable/organicprecursor/xenochimeric = 200)
	build_path = /obj/item/organ/tongue/alien
	category = list("Organic Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE
	materials = list (/datum/material/glass = 30000, /datum/material/plasma = 10000)
	min_security_level = SEC_LEVEL_RED
