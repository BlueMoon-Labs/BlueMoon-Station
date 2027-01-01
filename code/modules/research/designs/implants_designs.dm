/////////////////////////////////////////
//////////Cybernetic Implants////////////
/////////////////////////////////////////
/datum/design/superheavy_dash
	name = "Superheavy Dash Implant"
	desc = "Короткий рывок для сверхтяжёлого тела. Поставляется в имплантере."
	id = "superheavy_dash"
	build_type = PROTOLATHE | MECHFAB
	build_path = /obj/item/implanter/superheavy_dash
	materials = list(/datum/material/iron = 6000, /datum/material/titanium = 4000, /datum/material/gold = 2000)
	construction_time = 10 SECONDS
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/superheavy_defense
	name = "Superheavy Defense Implant"
	desc = "Временное усиление защиты сверхтяжёлого тела. Поставляется в имплантере."
	id = "superheavy_defense"
	build_type = PROTOLATHE | MECHFAB
	build_path = /obj/item/implanter/superheavy_defense
	materials = list(/datum/material/iron = 6000, /datum/material/titanium = 4000, /datum/material/diamond = 2000)
	construction_time = 10 SECONDS
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/superheavy_leap
	name = "Superheavy Leap Implant"
	desc = "Короткий прыжок с предупреждением для сверхтяжёлого тела. Поставляется в имплантере."
	id = "superheavy_leap"
	build_type = PROTOLATHE | MECHFAB
	build_path = /obj/item/implanter/superheavy_leap
	materials = list(/datum/material/iron = 8000, /datum/material/titanium = 6000, /datum/material/gold = 3000)
	construction_time = 15 SECONDS
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/ai_link_implant
	name = "Neural AI Link Implant"
	id = "ai_link_implant"
	build_type = MECHFAB | PROTOLATHE
	build_path = /obj/item/organ/cyberimp/brain/ai_link
	materials = list(/datum/material/iron = 3000, /datum/material/glass = 1000, /datum/material/silver = 2000, /datum/material/gold = 1500, /datum/material/diamond = 1500)
	construction_time = 200
	category = list("Implants", "Biotech")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cyberimp_breather
	name = "Breathing Tube Implant"
	desc = "This simple implant adds an internals connector to your back, allowing you to use internals without a mask and protecting you from being choked."
	id = "ci-breather"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 35
	materials = list(/datum/material/iron = 600, /datum/material/glass = 250)
	build_path = /obj/item/organ/cyberimp/mouth/breathing_tube
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimp_claws
	name = "Claws implant"
	desc = "Набор из двух пар острых когтей, созданных из лёгких сплавов. Когда хочешь стать тем самым героем из старых фильмов."
	id = "ci_claws"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 6000, /datum/material/titanium = 4000, /datum/material/glass = 1000)
	build_path = /obj/item/organ/cyberimp/arm/razor_claws
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/cyberimp_surgical
	name = "Surgical Arm Implant"
	desc = "A set of surgical tools hidden behind a concealed panel on the user's arm."
	id = "ci-surgery"
	build_type = PROTOLATHE | MECHFAB
	materials = list (/datum/material/iron = 2500, /datum/material/glass = 1500, /datum/material/silver = 1500)
	construction_time = 200
	build_path = /obj/item/organ/cyberimp/arm/surgery
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cyberimp_toolset
	name = "Toolset Arm Implant"
	desc = "A stripped-down version of engineering cyborg toolset, designed to be installed on subject's arm."
	id = "ci-toolset"
	build_type = PROTOLATHE | MECHFAB
	materials = list (/datum/material/iron = 2500, /datum/material/glass = 1500, /datum/material/silver = 1500)
	construction_time = 200
	build_path = /obj/item/organ/cyberimp/arm/toolset
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/cyberimp_surgical_advanced
	name = "Advanced Surgical Arm Implant"
	desc = "A very advanced version of the regular surgical implant, has alien stuff!"
	id = "ci-surgery-adv"
	build_type = PROTOLATHE | MECHFAB
	materials = list (/datum/material/iron = 7500, /datum/material/glass = 4500, /datum/material/silver = 4500)
	construction_time = 200
	build_path = /obj/item/organ/cyberimp/arm/surgery/advanced
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cyberimp_toolset_advanced
	name = "Advanced Toolset Arm Implant"
	desc = "A very advanced version of the regular toolset implant, has alien stuff!"
	id = "ci-toolset-adv"
	build_type = PROTOLATHE | MECHFAB
	materials = list (/datum/material/iron = 7500, /datum/material/glass = 4500, /datum/material/silver = 4500)
	construction_time = 200
	build_path = /obj/item/organ/cyberimp/arm/toolset/advanced
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/cyberimp_shield
	name = "Corporate Riot Shield implant"
	desc = "An implanted riot shield, designed to be installed on subject's arm."
	id = "ci-shield"
	build_type = PROTOLATHE
	materials = list (/datum/material/iron = 8500, /datum/material/glass = 8500, /datum/material/silver = 1800, /datum/material/titanium = 600)
	construction_time = 200
	build_path = /obj/item/organ/cyberimp/arm/shield/sec_level
	category = list("Implants")
	departmental_flags =  DEPARTMENTAL_FLAG_SECURITY
	min_security_level = RIOT_SHIELD_SEC_LEVEL

/datum/design/cyberimp_shield/hack
	name = "Riot Shield implant"
	id = "ci-shield-hack"
	build_path = /obj/item/organ/cyberimp/arm/shield
	hacked_only = TRUE

/datum/design/cyberimp_bloodpump
	name = "Corporate Blood pump implant"
	desc = "An emergency blood pump that injects regenerative compounds into the bloodstream when critically injured."
	id = "ci-bloodpump"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 6000, /datum/material/glass = 4000, /datum/material/silver = 5000, /datum/material/gold = 1000)
	construction_time = 120
	build_path = /obj/item/organ/cyberimp/chest/blood_pump/sec_level
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = CHEM_SEQ_SEC_LEVEL

/datum/design/cyberimp_bloodpump/hack
	name = "Blood pump implant"
	id = "ci-bloodpump-hack"
	build_path = /obj/item/organ/cyberimp/chest/blood_pump
	hacked_only = TRUE

/datum/design/cyberimp_chem
	name = "Corporate chemical sequencer implant"
	desc = "An emergency blood pump that injects regenerative compounds into the bloodstream when critically injured."
	id = "ci-chemseq"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 6000, /datum/material/glass = 4000, /datum/material/silver = 5000, /datum/material/gold = 1000)
	construction_time = 120
	build_path = /obj/item/organ/cyberimp/chest/chem_implant/sec_level
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = CHEM_SEQ_SEC_LEVEL

/datum/design/cyberimp_chem/hack
	name = "Chemical sequencer implant"
	id = "ci-chemseq-hack"
	build_path = /obj/item/organ/cyberimp/chest/chem_implant
	hacked_only = TRUE

/datum/design/cyberimp_blood_pump_antag
	name = "Combat Blood pump implant"
	desc = "An emergency blood pump that injects advanced regenerative compounds into the bloodstream when critically injured."
	id = "ci-blood-pump-antag"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 100
	materials = list(/datum/material/iron = 8000, /datum/material/glass = 6000, /datum/material/silver = 4000, /datum/material/gold = 3000, /datum/material/uranium = 2000)
	build_path = /obj/item/organ/cyberimp/chest/blood_pump/antag
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY
	hacked_only = TRUE

/datum/design/cyberimp_janitor
	name = "Janitor Arm Implant"
	desc = "A set of janitor tools fitted into an arm implant, designed to be installed on subject's arm."
	id = "ci-janitor"
	build_type = PROTOLATHE | MECHFAB
	materials = list (/datum/material/iron = 3500, /datum/material/glass = 1500, /datum/material/silver = 1500)
	construction_time = 200
	build_path = /obj/item/organ/cyberimp/arm/janitor
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SERVICE

/datum/design/cyberimp_service
	name = "Service Arm Implant"
	desc = "Everything a cook or barkeep needs in an arm implant, designed to be installed on subject's arm."
	id = "ci-service"
	build_type = PROTOLATHE | MECHFAB
	materials = list (/datum/material/iron = 3500, /datum/material/glass = 1500, /datum/material/silver = 1500)
	construction_time = 200
	build_path = /obj/item/organ/cyberimp/arm/service
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SERVICE

/datum/design/cyberimp_civilian_hud
	name = "Civilian HUD Implant"
	desc = "Показывает значки должностей членов экипажа по их ID-картам."
	id = "ci-civhud"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 5 SECONDS
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/silver = 500, /datum/material/gold = 500)
	build_path = /obj/item/organ/cyberimp/eyes/hud/civilian
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cyberimp_medical_hud
	name = "Medical HUD Implant"
	desc = "These cybernetic eyes will display a medical HUD over everything you see. Wiggle eyes to control."
	id = "ci-medhud"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 50
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/silver = 500, /datum/material/gold = 500)
	build_path = /obj/item/organ/cyberimp/eyes/hud/medical
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cyberimp_security_hud
	name = "Security HUD Implant"
	desc = "These cybernetic eyes will display a security HUD over everything you see. Wiggle eyes to control."
	id = "ci-sechud"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 50
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/silver = 750, /datum/material/gold = 750)
	build_path = /obj/item/organ/cyberimp/eyes/hud/security
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/cyberimp_diagnostic_hud
	name = "Diagnostic HUD Implant"
	desc = "These cybernetic eyes will display a diagnostic HUD over everything you see. Wiggle eyes to control."
	id = "ci-diaghud"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 50
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/silver = 500, /datum/material/gold = 500)
	build_path = /obj/item/organ/cyberimp/eyes/hud/diagnostic
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cyberimp_antidrop
	name = "Corporate Anti-Drop Implant"
	desc = "This cybernetic brain implant will allow you to force your hand muscles to contract, preventing item dropping. Twitch ear to toggle."
	id = "ci-antidrop"
	build_type = PROTOLATHE
	construction_time = 60
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/silver = 400, /datum/material/gold = 400)
	build_path = /obj/item/organ/cyberimp/brain/anti_drop/sec_level
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = ANTI_DROP_SEC_LEVEL

/datum/design/cyberimp_antidrop/hack
	name = "Anti-Drop Implant"
	id = "ci-antidrop-hack"
	build_path = /obj/item/organ/cyberimp/brain/anti_drop
	hacked_only = TRUE

/datum/design/cyberimp_antistun
	name = "Corporate CNS Rebooter Implant"
	desc = "This implant will automatically give you back control over your central nervous system, reducing downtime when stunned."
	id = "ci-antistun"
	build_type = PROTOLATHE
	construction_time = 60
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/silver = 500, /datum/material/gold = 1000)
	build_path = /obj/item/organ/cyberimp/brain/anti_stun/sec_level
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = CNS_REBOOTER_SEC_LEVEL

/datum/design/cyberimp_antistun/hack
	name = "CNS Rebooter Implant"
	id = "ci-antistun-hack"
	build_path = /obj/item/organ/cyberimp/brain/anti_stun
	hacked_only = TRUE

/datum/design/cyberimp_robot_radshielding
	name = "ECC System Guard Implant"
	desc = "This implant can counteract the effects of harmful radiation in robots, effectively increasing their radiation tolerance significantly."
	id = "ci-robot-radshielding"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 500, /datum/material/glass = 400, /datum/material/silver = 350, /datum/material/gold = 1000, /datum/material/diamond = 100)
	build_path = /obj/item/organ/cyberimp/brain/robot_radshielding
	category = list("Cybernetics", "Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimp_nutriment
	name = "Nutriment Pump Implant"
	desc = "This implant with synthesize and pump into your bloodstream a small amount of nutriment when you are starving."
	id = "ci-nutriment"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500, /datum/material/gold = 500)
	build_path = /obj/item/organ/cyberimp/chest/nutriment
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimp_nutriment_plus
	name = "Nutriment Pump Implant PLUS"
	desc = "This implant with synthesize and pump into your bloodstream a small amount of nutriment when you are hungry."
	id = "ci-nutrimentplus"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 50
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/gold = 500, /datum/material/uranium = 750)
	build_path = /obj/item/organ/cyberimp/chest/nutriment/plus
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimp_reviver
	name = "Corporate Reviver Implant"
	desc = "This implant will attempt to revive you if you lose consciousness. For the faint of heart!"
	id = "ci-reviver"
	build_type = PROTOLATHE
	construction_time = 60
	materials = list(/datum/material/iron = 800, /datum/material/glass = 800, /datum/material/gold = 300, /datum/material/uranium = 500)
	build_path = /obj/item/organ/cyberimp/chest/reviver/sec_level
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = REVIVER_SEC_LEVEL

/datum/design/cyberimp_reviver/hack
	name = "Reviver Implant"
	id = "ci-reviver-hack"
	build_path = /obj/item/organ/cyberimp/chest/reviver
	hacked_only = TRUE

/datum/design/cyberimp_thrusters
	name = "Thrusters Set Implant"
	desc = "This implant will allow you to use gas from environment or your internals for propulsion in zero-gravity areas."
	id = "ci-thrusters"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 80
	materials = list(/datum/material/iron = 4000, /datum/material/glass = 2000, /datum/material/silver = 1000, /datum/material/diamond = 1000)
	build_path = /obj/item/organ/cyberimp/chest/thrusters
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimp_leg_tendons
	name = "Reinforced Tendons Implant"
	desc = "Synthetic tendon bundles for both legs that allow the user to perform a second jump in mid-air."
	id = "ci-leg-tendons"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 120
	materials = list(/datum/material/iron = 5000, /datum/material/titanium = 2500, /datum/material/silver = 1500)
	build_path = /obj/item/organ/cyberimp/leg/tendons
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimp_leg_ankles
	name = "Fortified Ankles Implant"
	desc = "Hydraulic pistons for both ankles that allow the user to charge and release a powerful forward leap."
	id = "ci-leg-ankles"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 150
	materials = list(/datum/material/iron = 5000, /datum/material/titanium = 3000, /datum/material/glass = 1000)
	build_path = /obj/item/organ/cyberimp/leg/ankles
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimp_leg_lynx_paws
	name = "Lynx Paws Implant"
	desc = "Sound-dampening pads for both feet that make the user's footsteps completely silent."
	id = "ci-leg-lynx-paws"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 80
	materials = list(/datum/material/iron = 2000, /datum/material/glass = 1000, /datum/material/silver = 1000)
	build_path = /obj/item/organ/cyberimp/leg/lynx_paws
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimp_sandevistan_corp
	name = "Corporate Sandevistan"
	desc = "A corporate-issued neural overclocking implant, tuned for security use. Offers a balanced burst of speed with a reasonable cooldown."
	id = "ci-sandevistan-corp"
	build_type = PROTOLATHE
	construction_time = 120
	materials = list(/datum/material/iron = 6000, /datum/material/glass = 4000, /datum/material/silver = 3000, /datum/material/gold = 2000)
	build_path = /obj/item/organ/cyberimp/brain/sandevistan/sec_level
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_RED

/datum/design/cyberimp_sandevistan_corp/hack
	name = "Sandevistan Implant"
	id = "ci-sandevistan-hack"
	build_path = /obj/item/organ/cyberimp/brain/sandevistan
	hacked_only = TRUE

/datum/design/cyberimp_berserker_corp
	name = "Corporate Berserker"
	desc = "A combat implant that floods the user's system with stimulants, greatly enhancing melee combat at the cost of temporarily disabling ranged weapon use. Mutually exclusive with the sandvistan."
	id = "ci-berserker-corp"
	build_type = PROTOLATHE
	construction_time = 100
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 3000, /datum/material/silver = 2000)
	build_path = /obj/item/organ/cyberimp/brain/berserker/sec_level
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER

/datum/design/cyberimp_berserker_corp/hack
	name = "Berserker Implant"
	id = "ci-berserker-hack"
	build_path = /obj/item/organ/cyberimp/brain/berserker
	hacked_only = TRUE

/datum/design/cyberimp_ballistic_processor
	name = "Ballistic Processor"
	desc = "A neural-linked ballistic processor that allows bullets to ricochet off of surfaces with high chance and home towards nearby targets."
	id = "ci-ballistic-processor"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 100
	materials = list(/datum/material/iron = 6000, /datum/material/glass = 4000, /datum/material/silver = 4000, /datum/material/gold = 2000)
	build_path = /obj/item/organ/cyberimp/arm/ballistic_processor
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/cyberimp_subdermal_armor
	name = "Subdermal Armor Implant"
	desc = "A lattice of composite plates woven beneath the skin that absorbs part of incoming melee, bullet and laser damage."
	id = "ci-subdermal-armor"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 150
	materials = list(/datum/material/iron = 6000, /datum/material/glass = 3000, /datum/material/silver = 4000, /datum/material/titanium = 3000)
	build_path = /obj/item/organ/cyberimp/chest/subdermal_armor
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/cyberimp_reinforced_skeleton
	name = "Reinforced Skeleton Implant"
	desc = "A carbon-composite endoskeleton grafted over the user's bones, raising the amount of trauma the body can take before collapsing."
	id = "ci-reinforced-skeleton"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 150
	materials = list(/datum/material/iron = 7000, /datum/material/glass = 2000, /datum/material/silver = 3000, /datum/material/titanium = 5000)
	build_path = /obj/item/organ/cyberimp/chest/reinforced_skeleton
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/cyberimp_monostring
	name = "Corporate Monowire Implant"
	desc = "A thin monomolecular filament concealed in the forearm, designed to deploy as a razor wire garrote. Occupies both arms when installed."
	id = "ci-monostring"
	build_type = PROTOLATHE
	construction_time = 120
	materials = list(/datum/material/iron = 4000, /datum/material/glass = 1500, /datum/material/silver = 2000, /datum/material/diamond = 500)
	build_path = /obj/item/organ/cyberimp/arm/monostring/sec_level
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = MANTIS_IMPLANT_SEC_LEVEL

/datum/design/cyberimp_monostring/hack
	name = "Monowire Implant"
	id = "ci-monostring-hack"
	build_path = /obj/item/organ/cyberimp/arm/monostring
	hacked_only = TRUE

/datum/design/cyberimp_gorilla_arms
	name = "Corporate Gorilla Arms Implant"
	desc = "Reinforced myomer actuators integrated into both arms. Passively enhances punch damage, allows forcing airlocks open with an alt-click, and stabilizes your arms to fully negate weapon recoil. Occupies both arms when installed."
	id = "ci-gorilla-arms"
	build_type = PROTOLATHE
	construction_time = 150
	materials = list(/datum/material/iron = 6000, /datum/material/glass = 2000, /datum/material/silver = 3000, /datum/material/gold = 2000)
	build_path = /obj/item/organ/cyberimp/arm/gorilla/sec_level
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/cyberimp_gorilla_arms/hack
	name = "Gorilla Arms Implant"
	id = "ci-gorilla-arms-hack"
	build_path = /obj/item/organ/cyberimp/arm/gorilla
	hacked_only = TRUE

/datum/design/cyberimp_handcannon
	name = "Corporate Integrated Hand Cannon Implant"
	desc = "A compact, arm-integrated explosive launcher. The barrel deploys from the forearm and retracts when not in use."
	id = "ci-handcannon"
	build_type = PROTOLATHE
	construction_time = 120
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 3000, /datum/material/silver = 3000, /datum/material/gold = 2000)
	build_path = /obj/item/organ/cyberimp/arm/handgun/sec_level
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = MANTIS_IMPLANT_SEC_LEVEL

/datum/design/cyberimp_handcannon/hacked_only
	name = "Integrated Hand Cannon Implant"
	id = "ci-handcannon-hack"
	build_path = /obj/item/organ/cyberimp/arm/handgun
	hacked_only = TRUE

/datum/design/cyberimp_kiroshi
	name = "Kiroshi Optics"
	desc = "A high-precision optical implant that grants a sniper scope-like zoom for long-range targeting."
	id = "ci-kiroshi-optics"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 80
	materials = list(/datum/material/iron = 4000, /datum/material/glass = 3000, /datum/material/silver = 2000)
	build_path = /obj/item/organ/cyberimp/eyes/optical/kiroshi
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/cyberimp_militech
	name = "Militech Optical Suite"
	desc = "A high-precision optical implant with integrated flash protection and sniper scope-like zoom for long-range targeting."
	id = "ci-militech-optics"
	build_type = PROTOLATHE
	construction_time = 100
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 4000, /datum/material/silver = 3000, /datum/material/gold = 2000)
	build_path = /obj/item/organ/cyberimp/eyes/optical/militech
	category = list("Implants")
	hacked_only = TRUE


/datum/design/cyberimp_mantis
	name = "Corporate Mantis Blade Implant"
	desc = "A long, sharp, mantis-like blade installed within the forearm, acting as a deadly self defense weapon."
	id = "ci-mantis"
	build_type = PROTOLATHE
	materials = list (/datum/material/iron = 3500, /datum/material/glass = 1500, /datum/material/silver = 1500)
	construction_time = 200
	build_path = /obj/item/organ/cyberimp/arm/mantis_blade/sec_level
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = MANTIS_IMPLANT_SEC_LEVEL

/datum/design/cyberimp_mantis/hack
	name = "Mantis Blade Implant"
	id = "ci-mantis-hack"
	build_path = /obj/item/organ/cyberimp/arm/mantis_blade
	hacked_only = TRUE

/datum/design/cyberimp_scanner
	name = "Internal Medical Analyzer"
	desc = "This implant interfaces with a host's body, sending detailed readouts of the vessel's condition on command via the mind."
	id = "ci-scanner"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 2500, /datum/material/silver = 2000, /datum/material/gold = 1500)
	build_path = /obj/item/organ/internal/cyberimp/chest/scanner
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimphealerext
	name = "External Healing Implant"
	desc = "This implant will slowly mend localized damage that it can find. This version mends only brute and fire injures!"
	id = "ci-healerext"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 10000, /datum/material/glass = 10000, /datum/material/silver = 6000, /datum/material/gold = 6000, /datum/material/diamond = 6000)
	build_path = /obj/item/organ/cyberimp/chest/healer/bruteburn
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/cyberimphealerint
	name = "Internal Healing Implant"
	desc = "This implant will slowly mend localized damage that it can find. This version filters out toxins, as well as considers any lack of oxygen in the bloodstream! "
	id = "ci-healerint"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 10000, /datum/material/glass = 10000, /datum/material/silver = 6000, /datum/material/gold = 6000, /datum/material/diamond = 6000)
	build_path = /obj/item/organ/cyberimp/chest/healer/toxoxy
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/cyberimphealercortex
	name = "Revitalizing Cortex Implant"
	desc = "This attachable to the torso cortex optimizes the body's processes in order to preserve the body. Provides overall basic mending."
	id = "ci-cortex"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 10000, /datum/material/glass = 10000, /datum/material/silver = 6000, /datum/material/gold = 6000, /datum/material/diamond = 6000, /datum/material/bluespace = 6000)
	build_path = /obj/item/organ/cyberimp/chest/healer/revitilzer
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/cyberimp_nutrimentpumpextreme
	name = "Nutriment pump implant EXTREME"
	desc = "This implant will synthesize and pump into your bloodstream a small amount of nutriment when you are hungry. This version of the pump also provides a proper water supply."
	id = "ci-pumpextreme"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 5000, /datum/material/silver = 5000, /datum/material/gold = 5000)
	build_path = /obj/item/organ/cyberimp/chest/nutrimentextreme
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

//DATA CHIP. Expensive stuff for good chips.
/datum/design/medicalbrainchip
	name = "Advanced Medical Data Chip"
	desc = "Special implant that was designed to help field operators with medical care for their fallen brethren. Allows advanced surgical procedures outside of the sterile conditions."
	id = "chip-medical"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 100
	materials = list(/datum/material/iron = 30000, /datum/material/glass = 30000, /datum/material/silver = 6000, /datum/material/gold = 6000, /datum/material/diamond = 6000, /datum/material/bluespace = 6000)
	build_path = /obj/item/organ/cyberimp/brainchip/medical
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/engibrainchip
	name = "Advanced Electrical Data Chip"
	desc = "Special implant that was designed to provide a quick learning for field engineers and inadept electricians."
	id = "chip-engi"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 100
	materials = list(/datum/material/iron = 30000, /datum/material/glass = 30000, /datum/material/silver = 6000, /datum/material/gold = 6000, /datum/material/diamond = 6000, /datum/material/bluespace = 6000)
	build_path = /obj/item/organ/cyberimp/brainchip/engi
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/roboticalbrainchip
	name = "Advanced Robotical Data Chip"
	desc = "Special implant that was designed to provide a quick learning for inadept roboticians and on-field crew."
	id = "chip-robotic"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 100
	materials = list(/datum/material/iron = 30000, /datum/material/glass = 30000, /datum/material/silver = 6000, /datum/material/gold = 6000, /datum/material/diamond = 6000, /datum/material/bluespace = 6000)
	build_path = /obj/item/organ/cyberimp/brainchip/robotic
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/////////////////////////////////////////
////////////Regular Implants/////////////
/////////////////////////////////////////

/datum/design/implanter
	name = "Implanter"
	desc = "A sterile automatic implant injector."
	id = "Implanter"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 600, /datum/material/glass = 200)
	build_path = /obj/item/implanter
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_SECURITY

/datum/design/implantcase
	name = "Implant Case"
	desc = "A glass case for containing an implant."
	id = "implantcase"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 500)
	build_path = /obj/item/implantcase
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_SECURITY

/datum/design/implant_sadtrombone
	name = "Sad Trombone Implant Case"
	desc = "Makes death amusing."
	id = "implant_trombone"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 500, /datum/material/bananium = 500)
	build_path = /obj/item/implantcase/sad_trombone
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL		//if you get bananium you get the sad trombones.

/datum/design/implant_chem
	name = "Chemical Implant Case"
	desc = "A glass case containing an implant."
	id = "implant_chem"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 700)
	build_path = /obj/item/implantcase/chem
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/implant_tracking
	name = "Tracking Implant Case"
	desc = "A glass case containing an implant."
	id = "implant_tracking"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/implantcase/track
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/implant_slave
	name = "Slave Implant Case"
	desc = "A glass case containing an implant."
	id = "implant_slave"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/implantcase/slave
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/implant_gfluid
	name = "Genital Fluid Implant Case"
	desc = "A glass case containing an implant"
	id = "implant_gfluid"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 500)
	build_path = /obj/item/implantcase/genital_fluid
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_MEDICAL

/datum/design/implant_hide_backpack
	name = "Storage Concealment Implant Case"
	desc = "A glass case containing an implant"
	id = "implant_hide_backpack"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 500)
	build_path = /obj/item/implantcase/hide_backpack
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/implantradio
	name = "Radio Implant Case"
	desc = "A glass case containing an implant"
	id = "impant_radio"
	build_path = /obj/item/implantcase/radio
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/nanite_pump_implant
	name = "Nanite Pump Implant Case"
	desc = "Стеклянный футляр с имплантом-насосом для нанитов"
	id = "implant_nanite_pump"
	build_type = PROTOLATHE
	materials = list(
		/datum/material/iron = 500,
		/datum/material/glass = 500,
		/datum/material/silver = 200,
		/datum/material/plastic = 300,
		/datum/material/diamond = 100
	)
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE
	build_path = /obj/item/implantcase/nanite_pump

/////////////////////
/////Synth Organs////
/////////////////////

/datum/design/cyberimp_power_cord
	name = "IPC power cord"
	desc = "A implant for Robots designed to siphon power from APCs to recharge their own cell."
	id = "ci-power-cord"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 75
	materials = list(/datum/material/iron = 4000, /datum/material/glass = 1500, /datum/material/silver = 1200, /datum/material/gold = 1600, /datum/material/plasma = 1000)
	build_path = /obj/item/organ/cyberimp/arm/power_cord
	category = list("Cybernetics", "Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL
