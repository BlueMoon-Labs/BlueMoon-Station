//CBRN gear

/obj/item/clothing/suit/hooded/cbrn
	name = "civilian CBRN suit"
	desc = "Костюм химической, биологической, радиационной и ядерной защиты для опасных условий, но не для вакуума. Гражданская расцветка."
	icon_state = "cbrnsuitciv"
	item_state = "cbrnsuitciv"
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/suit.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/suit_digi.dmi'
	w_class = WEIGHT_CLASS_BULKY
	gas_transfer_coefficient = 0.9
	permeability_coefficient = 0.5
	clothing_flags = THICKMATERIAL
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	allowed = list(
		/obj/item/flashlight,
		/obj/item/tank/internals/doubleoxygen,
		/obj/item/tank/internals/oxygen,
		/obj/item/tank/internals/emergency_oxygen,
		/obj/item/tank/internals/plasmaman,
		/obj/item/geiger_counter,
		/obj/item/tank/internals/emergency_nitrogen_ext
		)
	slowdown = 0.6
	armor_type = /datum/armor/cbrn
	strip_delay = 60
	equip_delay_other = 60
	flags_inv = HIDEJUMPSUIT
	resistance_flags = ACID_PROOF
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC
	brc_mitigation_bonus = 0  // BLUEMOON ADD
	hoodtype = /obj/item/clothing/head/helmet/cbrn
	no_t = TRUE

/obj/item/clothing/suit/hooded/cbrn/equipped(mob/user, slot)  // BLUEMOON ADD
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus
		brc_worn = TRUE

/obj/item/clothing/suit/hooded/cbrn/dropped(mob/user)  // BLUEMOON ADD
	. = ..()
	if(brc_worn && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)
		brc_worn = FALSE

/obj/item/clothing/suit/hooded/cbrn/engineering
	name = "engineering CBRN suit"
	desc = "Костюм химической, биологической, радиационной и ядерной защиты для опасных условий, но не для вакуума. Расцветка инженерного отдела; защищает от огня."
	armor_type = /datum/armor/cbrn_engineering
	icon_state = "cbrnsuiteng"
	item_state = "cbrnsuiteng"
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF
	slowdown = 0.4
	hoodtype = /obj/item/clothing/head/helmet/cbrn/eng

/obj/item/clothing/suit/hooded/cbrn/security
	name = "security CBRN suit"
	desc = "Костюм химической, биологической, радиационной и ядерной защиты для опасных условий, но не для вакуума. Расцветка службы безопасности и немного усиленная защита."
	armor_type = /datum/armor/suit_security
	brc_mitigation_bonus = 10  // BLUEMOON ADD
	icon_state = "cbrnsuitsec"
	item_state = "cbrnsuitsec"
	slowdown = 0.3
	hoodtype = /obj/item/clothing/head/helmet/cbrn/sec

/obj/item/clothing/suit/hooded/cbrn/medical
	name = "medical CBRN suit"
	desc = "Костюм химической, биологической, радиационной и ядерной защиты для опасных условий, но не для вакуума. Расцветка медицинского отдела; почти не замедляет владельца."
	icon_state = "cbrnsuitmed"
	item_state = "cbrnsuitmed"
	slowdown = 0.25
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/doubleoxygen, /obj/item/tank/internals/oxygen, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/geiger_counter, /obj/item/tank/internals/emergency_nitrogen_ext, /obj/item/gun/medbeam, /obj/item/healthanalyzer, /obj/item/stack/medical, /obj/item/storage/firstaid, /obj/item/analyzer, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray)
	hoodtype = /obj/item/clothing/head/helmet/cbrn/med

/obj/item/clothing/suit/hooded/cbrn/cargo
	name = "cargo CBRN suit"
	desc = "Костюм химической, биологической, радиационной и ядерной защиты для опасных условий, но не для вакуума. Расцветка отдела снабжения; меньше замедляет владельца и обеспечивает небольшую защиту от атак."
	icon_state = "cbrnsuitcargo"
	item_state = "cbrnsuitcargo"
	slowdown = 0.3
	hoodtype = /obj/item/clothing/head/helmet/cbrn/cargo

/obj/item/clothing/suit/hooded/cbrn/science
	name = "science CBRN suit"
	desc = "Костюм химической, биологической, радиационной и ядерной защиты для опасных условий, но не для вакуума. Расцветка научного отдела и мягкая подкладка."
	icon_state = "cbrnsuitsci"
	item_state = "cbrnsuitsci"
	slowdown = 0.4
	hoodtype = /obj/item/clothing/head/helmet/cbrn/sci

/obj/item/clothing/suit/hooded/cbrn/service
	name = "service CBRN suit"
	desc = "Костюм химической, биологической, радиационной и ядерной защиты для опасных условий, но не для вакуума. Расцветка сервисного отдела; меньше замедляет владельца."
	icon_state = "cbrnsuitserv"
	item_state = "cbrnsuitserv"
	slowdown = 0.5
	hoodtype = /obj/item/clothing/head/helmet/cbrn/serv

//MOPP gear and Advance MOPP gear

/obj/item/clothing/suit/hooded/cbrn/mopp
	name = "MOPP suit"
	desc = "Защитный костюм MOPP для опасных боевых условий, но не для вакуума. В костюм вшита броня."
	icon_state = "moppsuit"
	item_state = "moppsuit"
	allowed = list(/obj/item/flashlight, /obj/item/gun/ballistic/revolver, /obj/item/gun/ballistic/automatic, /obj/item/gun/ballistic/automatic/pistol, /obj/item/gun/energy, /obj/item/gun/ballistic/shotgun,  /obj/item/tank/internals/doubleoxygen, /obj/item/tank/internals/oxygen, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/geiger_counter)
	slowdown = 0.2
	armor_type = /datum/armor/suit_mopp
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	clothing_flags = STOPSPRESSUREDAMAGE | THICKMATERIAL
	heat_protection = CHEST|GROIN|LEGS|ARMS
	max_heat_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	cold_protection = CHEST|GROIN|LEGS|ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	unique_reskin = list(
		"Monolith" = list("icon_state" = "moppsuitaltm"),
		"Duty" = list("icon_state" = "moppsuitaltd"),
		"Volya" = list("icon_state" = "moppsuitaltv")
	)
	hoodtype = /obj/item/clothing/head/helmet/cbrn/mopp

/obj/item/clothing/suit/hooded/cbrn/mopp/advance
	name = "advance MOPP suit"
	desc = "Защитный костюм MOPP для опасных боевых условий, но не для вакуума. Усовершенствованная версия для сотрудников Центрального командования, не входящих в ОБР."
	slowdown = 0 // This is suppose to be advance, hopefully not too OP
	armor_type = /datum/armor/suit_advance //Scale with standard MOPP suits as this effects all ERT suits
	brc_mitigation_bonus = 20  // BLUEMOON ADD
	hoodtype = /obj/item/clothing/head/helmet/cbrn/mopp/advance

/obj/item/clothing/suit/hooded/cbrn/mopp/advance/commander
	name = "advance MOPP suit 'Commander'"
	desc = "Защитный костюм MOPP для опасных боевых условий, но не для вакуума. Усовершенствованная версия для командиров ОБР."
	icon_state = "moppsuitertcom"
	item_state = "moppsuitertcom"

/obj/item/clothing/suit/hooded/cbrn/mopp/advance/security
	name = "advance MOPP suit 'Security'"
	desc = "Защитный костюм MOPP для опасных боевых условий, но не для вакуума. Усовершенствованная версия для бойцов ОБР."
	icon_state = "moppsuitertsec"
	item_state = "moppsuitertsec"

/obj/item/clothing/suit/hooded/cbrn/mopp/advance/medical
	name = "advance MOPP suit 'Medical'"
	desc = "Защитный костюм MOPP для опасных боевых условий, но не для вакуума. Усовершенствованная версия для медиков ОБР."
	icon_state = "moppsuitertmed"
	item_state = "moppsuitertmed"
	allowed = list(/obj/item/flashlight, /obj/item/gun/ballistic/revolver, /obj/item/gun/ballistic/automatic, /obj/item/gun/ballistic/automatic/pistol, /obj/item/gun/energy, /obj/item/gun/ballistic/shotgun,  /obj/item/tank/internals/doubleoxygen, /obj/item/tank/internals/oxygen, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/geiger_counter, /obj/item/gun/medbeam, /obj/item/healthanalyzer, /obj/item/stack/medical, /obj/item/storage/firstaid, /obj/item/analyzer, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray)

/obj/item/clothing/suit/hooded/cbrn/mopp/advance/engi
	name = "advance MOPP suit 'Engineer'"
	desc = "Защитный костюм MOPP для опасных боевых условий, но не для вакуума. Усовершенствованная версия для инженеров ОБР."
	icon_state = "moppsuiterteng"
	item_state = "moppsuiterteng"

//CBRN/MOPP tanks

/obj/item/tank/internals/doubleoxygen
	name = "double oxygen tank"
	desc = "Два соединённых кислородных баллона. Вдвое больше кислорода — вдвое больше веселья!"
	icon_state = "oxygencbrn"
	icon = 'modular_splurt/icons/obj/items_and_weapons.dmi'
	lefthand_file = 'modular_splurt/icons/mob/inhands/items_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/items_righthand.dmi'
	distribute_pressure = TANK_DEFAULT_RELEASE_PRESSURE
	force = 10
	dog_fashion = null
	volume = 140

/obj/item/tank/internals/doubleoxygen/populate_gas()
	air_contents.set_moles(GAS_O2, (6*ONE_ATMOSPHERE)*volume/(R_IDEAL_GAS_EQUATION*T20C))
	return


/obj/item/tank/internals/plasmamandouble
	name = "double plasma internals tank"
	desc = "Сдвоенный баллон с плазмой для системы дыхания, предназначенный прежде всего для плазменных форм жизни. Если вы не плазмамен, вам, пожалуй, не стоит им пользоваться."
	icon_state = "plasmaman_tankcbrn"
	item_state = "plasmaman_tankcbrn"
	icon = 'modular_splurt/icons/obj/items_and_weapons.dmi'
	lefthand_file = 'modular_splurt/icons/mob/inhands/items_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/items_righthand.dmi'
	force = 10
	distribute_pressure = TANK_DEFAULT_RELEASE_PRESSURE
	dog_fashion = null
	volume = 140

/obj/item/tank/internals/plasmamandouble/populate_gas()
	air_contents.set_moles(GAS_PLASMA, (3*ONE_ATMOSPHERE)*volume/(R_IDEAL_GAS_EQUATION*T20C))
	return

/obj/item/tank/internals/doublenitrogen
	name = "double nitrogen tank"
	desc = "Два соединённых азотных баллона. Вдвое больше азота — вдвое больше веселья!"
	icon_state = "nitrogencbrn"
	icon = 'modular_splurt/icons/obj/items_and_weapons.dmi'
	lefthand_file = 'modular_splurt/icons/mob/inhands/items_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/items_righthand.dmi'
	distribute_pressure = TANK_DEFAULT_RELEASE_PRESSURE
	force = 10
	dog_fashion = null
	volume = 140

/obj/item/tank/internals/doublenitrogen/populate_gas()
	air_contents.set_moles(GAS_N2, (3*ONE_ATMOSPHERE)*volume/(R_IDEAL_GAS_EQUATION*T20C))
	return

//research nods

/datum/design/cbrn/cbrncivi
	name = "Civilian CBRN Suit"
	desc = "Гражданский костюм химической, биологической, радиационной и ядерной защиты."
	id = "cbrn_civi"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 500, /datum/material/uranium = 100, /datum/material/iron = 600)
	build_path = /obj/item/clothing/suit/hooded/cbrn
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/cbrn/cbrnsec
	name = "Security CBRN Suit"
	desc = "Костюм химической, биологической, радиационной и ядерной защиты службы безопасности."
	id = "cbrn_sec"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 2000, /datum/material/uranium = 500, /datum/material/iron = 600, /datum/material/titanium = 500)
	build_path = /obj/item/clothing/suit/hooded/cbrn/security
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/cbrn/cbrnengi
	name = "Engineering CBRN Suit"
	desc = "Костюм химической, биологической, радиационной и ядерной защиты инженерного отдела."
	id = "cbrn_engi"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 2000, /datum/material/uranium = 500, /datum/material/iron = 600, /datum/material/plasma = 500)
	build_path = /obj/item/clothing/suit/hooded/cbrn/engineering
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/cbrn/cbrnser
	name = "Service CBRN Suit"
	desc = "Костюм химической, биологической, радиационной и ядерной защиты сервисного отдела."
	id = "cbrn_serv"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 2000, /datum/material/uranium = 500, /datum/material/iron = 600)
	build_path = /obj/item/clothing/suit/hooded/cbrn/service
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/cbrn/cbrncargo
	name = "Cargo CBRN Suit"
	desc = "Костюм химической, биологической, радиационной и ядерной защиты отдела снабжения."
	id = "cbrn_cargo"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 2000, /datum/material/uranium = 500, /datum/material/iron = 600)
	build_path = /obj/item/clothing/suit/hooded/cbrn/cargo
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO

/datum/design/cbrn/cbrnsci
	name = "Science CBRN Suit"
	desc = "Костюм химической, биологической, радиационной и ядерной защиты научного отдела."
	id = "cbrn_sci"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 2000, /datum/material/uranium = 500, /datum/material/iron = 600)
	build_path = /obj/item/clothing/suit/hooded/cbrn/science
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/cbrn/cbrnmed
	name = "Medical CBRN Suit"
	desc = "Костюм химической, биологической, радиационной и ядерной защиты медицинского отдела."
	id = "cbrn_med"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 2000, /datum/material/uranium = 500, /datum/material/iron = 600, /datum/material/silver = 400)
	build_path = /obj/item/clothing/suit/hooded/cbrn/medical
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cbrn/moppsuit
	name = "MOPP Suit"
	desc = "Защитный костюм MOPP службы безопасности."
	id = "mopp_suit"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 4000, /datum/material/uranium = 1500, /datum/material/iron = 2000, /datum/material/titanium = 1000)
	build_path = /obj/item/clothing/suit/hooded/cbrn/mopp
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/cbrn/oxytank
	name = "Double Oxygen Tank"
	desc = "Сдвоенный кислородный баллон."
	id = "cbrn_oxy"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 200)
	build_path = /obj/item/tank/internals/doubleoxygen
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_ENGINEERING | DEPARTMENTAL_FLAG_SERVICE | DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cbrn/plasmatank
	name = "Double Plasma Tank"
	desc = "Капюшон химической, биологической, радиационной и ядерной защиты."
	id = "cbrn_plasma"
	build_type = PROTOLATHE
	materials = list( /datum/material/plasma = 200, /datum/material/iron = 200)
	build_path = /obj/item/tank/internals/plasmamandouble
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_ENGINEERING | DEPARTMENTAL_FLAG_SERVICE | DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cbrn/nitrotank
	name = "Double Nitrogen Tank"
	desc = "Сдвоенный азотный баллон."
	id = "cbrn_nitrogen"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 200)
	build_path = /obj/item/tank/internals/doublenitrogen
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_ENGINEERING | DEPARTMENTAL_FLAG_SERVICE | DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_MEDICAL

/datum/techweb_node/cbrn
	id = "cbrn"
	display_name = "CBRN gear"
	description = "Средства защиты от химических, биологических, радиологических и ядерных угроз"
	prereq_ids = list("engineering")
	design_ids = list("cbrn_civi", "cbrn_sec", "cbrn_engi", "cbrn_serv", "cbrn_cargo", "cbrn_sci", "cbrn_med", "cbrn_mask", "cbrn_boots", "cbrn_gloves", "cbrn_glovesengi", "cbrn_glovesmed", "cbrn_oxy", "cbrn_plasma","cbrn_nitrogen") // BLUEMOON ADD cbrn_glovesmed
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 2000)

/datum/techweb_node/mopp
	id = "mopp"
	display_name = "MOPP gear"
	description = "Снаряжение MOPP для защиты в опасных условиях, предназначено для охраны."
	prereq_ids = list("cbrn")
	design_ids = list("mopp_suit", "mopp_mask", "mopp_boots", "mopp_gloves")
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 3000)
