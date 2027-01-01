/////////////////////////////////////////
//////////Cybernetic Implants////////////
/////////////////////////////////////////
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
	desc = "Этот простой имплант добавляет на спину разъём для подключения дыхательного баллона, позволяя дышать из него без маски и защищая от удушения."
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
	desc = "Набор хирургических инструментов, спрятанный за скрытой панелью на руке пользователя."
	id = "ci-surgery"
	build_type = PROTOLATHE | MECHFAB
	materials = list (/datum/material/iron = 2500, /datum/material/glass = 1500, /datum/material/silver = 1500)
	construction_time = 200
	build_path = /obj/item/organ/cyberimp/arm/surgery
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cyberimp_toolset
	name = "Toolset Arm Implant"
	desc = "Урезанная версия набора инструментов инженерного киборга, предназначенная для установки на руку субъекта."
	id = "ci-toolset"
	build_type = PROTOLATHE | MECHFAB
	materials = list (/datum/material/iron = 2500, /datum/material/glass = 1500, /datum/material/silver = 1500)
	construction_time = 200
	build_path = /obj/item/organ/cyberimp/arm/toolset
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/cyberimp_surgical_advanced
	name = "Advanced Surgical Arm Implant"
	desc = "Очень продвинутая версия обычного хирургического имплантата с инопланетными инструментами!"
	id = "ci-surgery-adv"
	build_type = PROTOLATHE | MECHFAB
	materials = list (/datum/material/iron = 7500, /datum/material/glass = 4500, /datum/material/silver = 4500)
	construction_time = 200
	build_path = /obj/item/organ/cyberimp/arm/surgery/advanced
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cyberimp_toolset_advanced
	name = "Advanced Toolset Arm Implant"
	desc = "Очень продвинутая версия обычного имплантата с набором инструментов, включающая инопланетные инструменты!"
	id = "ci-toolset-adv"
	build_type = PROTOLATHE | MECHFAB
	materials = list (/datum/material/iron = 7500, /datum/material/glass = 4500, /datum/material/silver = 4500)
	construction_time = 200
	build_path = /obj/item/organ/cyberimp/arm/toolset/advanced
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/cyberimp_shield
	name = "Corporate Riot Shield implant"
	desc = "Имплантированный защитный щит, предназначенный для установки на руку субъекта."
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
	desc = "Аварийный насос крови, который вводит регенеративные соединения в кровоток при критических ранениях."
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
	desc = "Аварийный насос крови, который вводит регенеративные соединения в кровоток при критических ранениях."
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
	desc = "Аварийный кровеносный насос, который впрыскивает в кровоток передовые регенеративные соединения при критических ранениях."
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
	desc = "Набор инструментов уборщика, встроенный в имплантат руки, предназначенный для установки на руку субъекта."
	id = "ci-janitor"
	build_type = PROTOLATHE | MECHFAB
	materials = list (/datum/material/iron = 3500, /datum/material/glass = 1500, /datum/material/silver = 1500)
	construction_time = 200
	build_path = /obj/item/organ/cyberimp/arm/janitor
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SERVICE

/datum/design/cyberimp_service
	name = "Service Arm Implant"
	desc = "Все, что нужно повару или бармену, содержится в имплантате руки, предназначенном для установки на руку субъекта."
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
	desc = "Эти кибернетические глаза будут отображать медицинский HUD поверх всего, что вы видите. Для управления шевелите глазами."
	id = "ci-medhud"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 50
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/silver = 500, /datum/material/gold = 500)
	build_path = /obj/item/organ/cyberimp/eyes/hud/medical
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cyberimp_security_hud
	name = "Security HUD Implant"
	desc = "Эти кибернетические глаза будут отображать HUD службы безопасности поверх всего, что вы видите. Для управления шевелите глазами."
	id = "ci-sechud"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 50
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/silver = 750, /datum/material/gold = 750)
	build_path = /obj/item/organ/cyberimp/eyes/hud/security
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/cyberimp_diagnostic_hud
	name = "Diagnostic HUD Implant"
	desc = "Эти кибернетические глаза будут отображать диагностический HUD поверх всего, что вы видите. Для управления шевелите глазами."
	id = "ci-diaghud"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 50
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/silver = 500, /datum/material/gold = 500)
	build_path = /obj/item/organ/cyberimp/eyes/hud/diagnostic
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cyberimp_antidrop
	name = "Corporate Anti-Drop Implant"
	desc = "Этот кибернетический мозговой имплантат заставляет мышцы рук сокращаться, не давая выпустить предметы. Для включения и выключения дёрните ухом."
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
	desc = "Этот имплант автоматически вернёт вам контроль над центральной нервной системой, сокращая длительность оглушения."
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
	desc = "Этот имплант может противодействовать воздействию вредного излучения на роботов, значительно повышая их устойчивость к радиации."
	id = "ci-robot-radshielding"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 500, /datum/material/glass = 400, /datum/material/silver = 350, /datum/material/gold = 1000, /datum/material/diamond = 100)
	build_path = /obj/item/organ/cyberimp/brain/robot_radshielding
	category = list("Cybernetics", "Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimp_nutriment
	name = "Nutriment Pump Implant"
	desc = "Этот имплант синтезирует и перекачивает в кровоток небольшое количество питательных веществ, когда вы голодаете."
	id = "ci-nutriment"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500, /datum/material/gold = 500)
	build_path = /obj/item/organ/cyberimp/chest/nutriment
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimp_nutriment_plus
	name = "Nutriment Pump Implant PLUS"
	desc = "Этот имплантат синтезирует и перекачивает в кровоток небольшое количество питательных веществ, когда вы голодны."
	id = "ci-nutrimentplus"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 50
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/gold = 500, /datum/material/uranium = 750)
	build_path = /obj/item/organ/cyberimp/chest/nutriment/plus
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimp_reviver
	name = "Corporate Reviver Implant"
	desc = "Этот имплант попытается привести вас в чувство при потере сознания. Для слабонервных!"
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
	desc = "Этот имплантат позволит вам использовать газ из окружающей среды или дыхательного баллона для движения в невесомости."
	id = "ci-thrusters"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 80
	materials = list(/datum/material/iron = 4000, /datum/material/glass = 2000, /datum/material/silver = 1000, /datum/material/diamond = 1000)
	build_path = /obj/item/organ/cyberimp/chest/thrusters
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimp_leg_tendons
	name = "Reinforced Tendons Implant"
	desc = "Синтетические сухожилия для обеих ног, позволяющие пользователю выполнить второй прыжок в воздухе."
	id = "ci-leg-tendons"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 120
	materials = list(/datum/material/iron = 5000, /datum/material/titanium = 2500, /datum/material/silver = 1500)
	build_path = /obj/item/organ/cyberimp/leg/tendons
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimp_leg_ankles
	name = "Fortified Ankles Implant"
	desc = "Гидравлические поршни для обеих лодыжек, позволяющие пользователю накопить усилие и совершить мощный прыжок вперёд."
	id = "ci-leg-ankles"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 150
	materials = list(/datum/material/iron = 5000, /datum/material/titanium = 3000, /datum/material/glass = 1000)
	build_path = /obj/item/organ/cyberimp/leg/ankles
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimp_leg_lynx_paws
	name = "Lynx Paws Implant"
	desc = "Звукопоглощающие накладки для обеих ног, которые делают шаги пользователя абсолютно бесшумными."
	id = "ci-leg-lynx-paws"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 80
	materials = list(/datum/material/iron = 2000, /datum/material/glass = 1000, /datum/material/silver = 1000)
	build_path = /obj/item/organ/cyberimp/leg/lynx_paws
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimp_sandevistan_corp
	name = "Corporate Sandevistan"
	desc = "Корпоративный нейронный имплантат для разгона, настроенный для службы безопасности. Обеспечивает сбалансированный кратковременный прирост скорости с разумным временем восстановления."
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
	desc = "Боевой имплант, насыщающий организм пользователя стимуляторами и значительно повышающий эффективность ближнего боя ценой временной невозможности стрелять. Несовместим с сандевистаном."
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
	desc = "Баллистический процессор с нейронной связью, позволяющий пулям с высокой вероятностью рикошетить от поверхностей и направляться к ближайшим целям."
	id = "ci-ballistic-processor"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 100
	materials = list(/datum/material/iron = 6000, /datum/material/glass = 4000, /datum/material/silver = 4000, /datum/material/gold = 2000)
	build_path = /obj/item/organ/cyberimp/arm/ballistic_processor
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/cyberimp_subdermal_armor
	name = "Subdermal Armor Implant"
	desc = "Решетка из композитных пластин, вплетенных под кожу, поглощает часть входящего урона в ближнем бою, от пуль и лазеров."
	id = "ci-subdermal-armor"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 150
	materials = list(/datum/material/iron = 6000, /datum/material/glass = 3000, /datum/material/silver = 4000, /datum/material/titanium = 3000)
	build_path = /obj/item/organ/cyberimp/chest/subdermal_armor
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/cyberimp_reinforced_skeleton
	name = "Reinforced Skeleton Implant"
	desc = "Эндоскелет из углеродного композита, привитый к костям пользователя, увеличивает количество травм, которые тело может выдержать, прежде чем рухнет."
	id = "ci-reinforced-skeleton"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 150
	materials = list(/datum/material/iron = 7000, /datum/material/glass = 2000, /datum/material/silver = 3000, /datum/material/titanium = 5000)
	build_path = /obj/item/organ/cyberimp/chest/reinforced_skeleton
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/cyberimp_monostring
	name = "Corporate Monowire Implant"
	desc = "Тонкая мономолекулярная нить, спрятанная в предплечье и разворачивающаяся в острую как бритва гарроту. При установке занимает обе руки."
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
	desc = "Усиленные миомерные приводы, встроенные в обе руки. Пассивно увеличивают урон от ударов кулаками, позволяют силой открывать шлюзы щелчком с зажатой клавишей Alt и стабилизируют руки, полностью компенсируя отдачу оружия. При установке занимают обе руки."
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
	desc = "Компактный гранатомёт, встроенный в руку. Ствол выдвигается из предплечья и убирается, когда не используется."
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
	desc = "Высокоточный оптический имплантат с увеличением как у снайперского прицела для стрельбы на большие расстояния."
	id = "ci-kiroshi-optics"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 80
	materials = list(/datum/material/iron = 4000, /datum/material/glass = 3000, /datum/material/silver = 2000)
	build_path = /obj/item/organ/cyberimp/eyes/optical/kiroshi
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/cyberimp_militech
	name = "Militech Optical Suite"
	desc = "Высокоточный оптический имплантат со встроенной защитой от вспышек и увеличением как у снайперского прицела для стрельбы на большие расстояния."
	id = "ci-militech-optics"
	build_type = PROTOLATHE
	construction_time = 100
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 4000, /datum/material/silver = 3000, /datum/material/gold = 2000)
	build_path = /obj/item/organ/cyberimp/eyes/optical/militech
	category = list("Implants")
	hacked_only = TRUE


/datum/design/cyberimp_mantis
	name = "Corporate Mantis Blade Implant"
	desc = "Длинный острый клинок, напоминающий переднюю конечность богомола, встроенный в предплечье и служащий смертоносным оружием самообороны."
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
	desc = "Этот имплантат взаимодействует с организмом носителя, предоставляя подробные данные о состоянии тела по мысленной команде."
	id = "ci-scanner"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 2500, /datum/material/silver = 2000, /datum/material/gold = 1500)
	build_path = /obj/item/organ/internal/cyberimp/chest/scanner
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/cyberimphealerext
	name = "External Healing Implant"
	desc = "Этот имплантат медленно устраняет обнаруженные локальные повреждения. Эта версия лечит только механические повреждения и ожоги!"
	id = "ci-healerext"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 10000, /datum/material/glass = 10000, /datum/material/silver = 6000, /datum/material/gold = 6000, /datum/material/diamond = 6000)
	build_path = /obj/item/organ/cyberimp/chest/healer/bruteburn
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/cyberimphealerint
	name = "Internal Healing Implant"
	desc = "Этот имплантат медленно устраняет обнаруженные локальные повреждения. Эта версия отфильтровывает токсины и восполняет недостаток кислорода в крови! "
	id = "ci-healerint"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 10000, /datum/material/glass = 10000, /datum/material/silver = 6000, /datum/material/gold = 6000, /datum/material/diamond = 6000)
	build_path = /obj/item/organ/cyberimp/chest/healer/toxoxy
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/cyberimphealercortex
	name = "Revitalizing Cortex Implant"
	desc = "Этот устанавливаемый в торс управляющий модуль оптимизирует процессы организма для сохранения тела. Обеспечивает базовое общее лечение."
	id = "ci-cortex"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 40
	materials = list(/datum/material/iron = 10000, /datum/material/glass = 10000, /datum/material/silver = 6000, /datum/material/gold = 6000, /datum/material/diamond = 6000, /datum/material/bluespace = 6000)
	build_path = /obj/item/organ/cyberimp/chest/healer/revitilzer
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/cyberimp_nutrimentpumpextreme
	name = "Nutriment pump implant EXTREME"
	desc = "Этот имплант синтезирует и вводит в кровоток небольшое количество питательных веществ, когда вы голодны. Эта версия насоса также обеспечивает организм водой."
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
	desc = "Специальный имплантат для помощи полевым оперативникам в лечении раненых товарищей. Позволяет проводить сложные хирургические операции вне стерильных условий."
	id = "chip-medical"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 100
	materials = list(/datum/material/iron = 30000, /datum/material/glass = 30000, /datum/material/silver = 6000, /datum/material/gold = 6000, /datum/material/diamond = 6000, /datum/material/bluespace = 6000)
	build_path = /obj/item/organ/cyberimp/brainchip/medical
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/engibrainchip
	name = "Advanced Electrical Data Chip"
	desc = "Специальный имплантат, разработанный для быстрого обучения полевых инженеров и неопытных электриков."
	id = "chip-engi"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 100
	materials = list(/datum/material/iron = 30000, /datum/material/glass = 30000, /datum/material/silver = 6000, /datum/material/gold = 6000, /datum/material/diamond = 6000, /datum/material/bluespace = 6000)
	build_path = /obj/item/organ/cyberimp/brainchip/engi
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/roboticalbrainchip
	name = "Advanced Robotical Data Chip"
	desc = "Специальный имплантат, разработанный для быстрого обучения неопытных робототехников и полевых бригад."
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
	desc = "Стерильный автоматический инжектор имплантатов."
	id = "Implanter"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 600, /datum/material/glass = 200)
	build_path = /obj/item/implanter
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_SECURITY

/datum/design/implantcase
	name = "Implant Case"
	desc = "Стеклянный футляр для имплантата."
	id = "implantcase"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 500)
	build_path = /obj/item/implantcase
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_SECURITY

/datum/design/implant_sadtrombone
	name = "Sad Trombone Implant Case"
	desc = "Делает смерть забавной."
	id = "implant_trombone"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 500, /datum/material/bananium = 500)
	build_path = /obj/item/implantcase/sad_trombone
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL		//if you get bananium you get the sad trombones.

/datum/design/implant_chem
	name = "Chemical Implant Case"
	desc = "Стеклянный футляр с имплантатом."
	id = "implant_chem"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 700)
	build_path = /obj/item/implantcase/chem
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/implant_tracking
	name = "Tracking Implant Case"
	desc = "Стеклянный футляр с имплантатом."
	id = "implant_tracking"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/implantcase/track
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/implant_slave
	name = "Slave Implant Case"
	desc = "Стеклянный футляр с имплантатом."
	id = "implant_slave"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/implantcase/slave
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/implant_gfluid
	name = "Genital Fluid Implant Case"
	desc = "Стеклянный футляр с имплантатом"
	id = "implant_gfluid"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 500)
	build_path = /obj/item/implantcase/genital_fluid
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_MEDICAL

/datum/design/implant_hide_backpack
	name = "Storage Concealment Implant Case"
	desc = "Стеклянный футляр с имплантатом"
	id = "implant_hide_backpack"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 500)
	build_path = /obj/item/implantcase/hide_backpack
	category = list("Implants")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/implantradio
	name = "Radio Implant Case"
	desc = "Стеклянный футляр с имплантатом"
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
	desc = "Имплантат для роботов, предназначенный для забора энергии из ЛКП для подзарядки собственного аккумулятора."
	id = "ci-power-cord"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 75
	materials = list(/datum/material/iron = 4000, /datum/material/glass = 1500, /datum/material/silver = 1200, /datum/material/gold = 1600, /datum/material/plasma = 1000)
	build_path = /obj/item/organ/cyberimp/arm/power_cord
	category = list("Cybernetics", "Implants")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL
