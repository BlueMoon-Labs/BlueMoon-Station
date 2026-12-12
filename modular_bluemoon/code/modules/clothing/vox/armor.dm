// Bluemoon ADD: Paradise Vox protection suits, fitted to the local helmet and armor systems.

/obj/item/clothing/suit/space/hardsuit/vox // Bluemoon ADD
	name = "Vox raider hardsuit"
	desc = "Герметичный рейдерский скафандр воксов со встроенным шлемом."
	icon = 'modular_bluemoon/icons/obj/clothing/vox/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/suit.dmi'
	icon_state = "vox-raider"
	species_restricted = list("Vox")
	mutantrace_variation = STYLE_NO_ANTHRO_ICON
	tail_state = ""
	slowdown = 0.7
	resistance_flags = FIRE_PROOF | ACID_PROOF
	armor_type = /datum/armor/vox_raider
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/vox
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/gun, /obj/item/ammo_box, /obj/item/ammo_casing)

/obj/item/clothing/head/helmet/space/hardsuit/vox // Bluemoon ADD
	name = "Vox raider helmet"
	desc = "Герметичный шлем рейдеров-воксов с налобным фонарём."
	icon = 'modular_bluemoon/icons/obj/clothing/vox/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/head.dmi'
	icon_state = "vox-raider"
	species_restricted = list("Vox")
	mutantrace_variation = STYLE_NO_ANTHRO_ICON
	resistance_flags = FIRE_PROOF | ACID_PROOF
	armor_type = /datum/armor/vox_raider

/obj/item/clothing/head/helmet/space/hardsuit/vox/update_icon_state() // Bluemoon ADD
	icon_state = on ? "[initial(icon_state)]_light" : initial(icon_state)

/datum/armor/vox_raider // Bluemoon ADD
	melee = 75
	bullet = 50
	laser = 30
	energy = 20
	bomb = 25
	fire = 80
	acid = 100

/obj/item/clothing/suit/space/hardsuit/vox/trooper // Bluemoon ADD
	name = "Vox raider trooper hardsuit"
	icon_state = "vox-raider-trooper"
	slowdown = 1
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/vox/trooper

/obj/item/clothing/head/helmet/space/hardsuit/vox/trooper // Bluemoon ADD
	name = "Vox raider trooper helmet"
	icon_state = "vox-raider-trooper"

/obj/item/clothing/suit/space/hardsuit/vox/scout // Bluemoon ADD
	name = "Vox raider scout hardsuit"
	icon_state = "vox-raider-scout"
	slowdown = 0
	armor_type = /datum/armor/vox_raider/scout
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/vox/scout

/obj/item/clothing/head/helmet/space/hardsuit/vox/scout // Bluemoon ADD
	name = "Vox raider scout helmet"
	icon_state = "vox-raider-scout"
	armor_type = /datum/armor/vox_raider/scout

/datum/armor/vox_raider/scout // Bluemoon ADD
	melee = 10
	bullet = 20
	energy = 30
	bomb = 15

/obj/item/clothing/suit/space/hardsuit/vox/medic // Bluemoon ADD
	name = "Vox raider medic hardsuit"
	icon_state = "vox-raider-medic"
	armor_type = /datum/armor/vox_raider/medic
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/vox/medic
	allowed = list(/obj/item/tank/internals, /obj/item/storage/firstaid, /obj/item/healthanalyzer, /obj/item/stack/medical, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray)

/obj/item/clothing/head/helmet/space/hardsuit/vox/medic // Bluemoon ADD
	name = "Vox raider medic helmet"
	icon_state = "vox-raider-medic"
	armor_type = /datum/armor/vox_raider/medic

/datum/armor/vox_raider/medic // Bluemoon ADD
	melee = 10
	laser = 50
	energy = 50
	bomb = 10
	fire = 100

/obj/item/clothing/suit/space/hardsuit/vox/mechanic // Bluemoon ADD
	name = "Vox raider mechanic hardsuit"
	icon_state = "vox-raider-mechanic"
	slowdown = 2
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	armor_type = /datum/armor/vox_raider/mechanic
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/vox/mechanic
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/t_scanner, /obj/item/construction/rcd, /obj/item/pipe_dispenser)

/obj/item/clothing/head/helmet/space/hardsuit/vox/mechanic // Bluemoon ADD
	name = "Vox raider mechanic helmet"
	icon_state = "vox-raider-mechanic"
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	armor_type = /datum/armor/vox_raider/mechanic

/datum/armor/vox_raider/mechanic // Bluemoon ADD
	melee = 20
	bullet = 20
	laser = 75
	energy = 50
	bomb = 85
	fire = 100

/obj/item/clothing/suit/space/hardsuit/vox/heavy // Bluemoon ADD
	name = "Vox raider heavy hardsuit"
	icon_state = "vox-raider-heavy"
	w_class = WEIGHT_CLASS_HUGE
	slowdown = 3
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	armor_type = /datum/armor/vox_raider/heavy
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/vox/heavy

/obj/item/clothing/head/helmet/space/hardsuit/vox/heavy // Bluemoon ADD
	name = "Vox raider heavy helmet"
	icon_state = "vox-raider-heavy"
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	armor_type = /datum/armor/vox_raider/heavy

/datum/armor/vox_raider/heavy // Bluemoon ADD
	melee = 85
	bullet = 65
	laser = 85
	energy = 70
	bomb = 90
	fire = 100

/obj/item/clothing/suit/armor/vox_merc // Bluemoon ADD
	name = "Vox mercenary armor"
	desc = "Броня воксов-наёмников. Не заменяет герметичный скафандр."
	icon = 'modular_bluemoon/icons/obj/clothing/vox/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/suit.dmi'
	icon_state = "vox-merc"
	species_restricted = list("Vox")
	mutantrace_variation = STYLE_NO_ANTHRO_ICON
	tail_state = ""
	body_parts_covered = CHEST | GROIN | ARMS | LEGS
	armor_type = /datum/armor/vox_raider
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/gun, /obj/item/ammo_box, /obj/item/ammo_casing)

/obj/item/clothing/head/helmet/vox_merc // Bluemoon ADD
	name = "Vox mercenary helmet"
	desc = "Бронешлем, сделанный под клюв и перья вокса."
	icon = 'modular_bluemoon/icons/obj/clothing/vox/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/head.dmi'
	icon_state = "vox-merc"
	species_restricted = list("Vox")
	mutantrace_variation = STYLE_NO_ANTHRO_ICON
	armor_type = /datum/armor/vox_raider

/obj/item/clothing/suit/armor/vox_merc/stormtrooper // Bluemoon ADD
	name = "Vox stormtrooper armor"
	icon_state = "vox-merc-stormtrooper"
	armor_type = /datum/armor/vox_raider/heavy
	slowdown = 1.5

/obj/item/clothing/head/helmet/vox_merc/stormtrooper // Bluemoon ADD
	name = "Vox stormtrooper helmet"
	icon_state = "vox-merc-stormtrooper"
	armor_type = /datum/armor/vox_raider/heavy

/obj/item/clothing/suit/armor/vox_merc/fieldmedic // Bluemoon ADD
	name = "Vox field medic armor"
	icon_state = "vox-merc-fieldmedic"
	armor_type = /datum/armor/vox_raider/medic
	allowed = list(/obj/item/tank/internals, /obj/item/storage/firstaid, /obj/item/healthanalyzer, /obj/item/stack/medical, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray)

/obj/item/clothing/head/helmet/vox_merc/fieldmedic // Bluemoon ADD
	name = "Vox field medic helmet"
	icon_state = "vox-merc-fieldmedic"
	armor_type = /datum/armor/vox_raider/medic

/obj/item/clothing/suit/armor/vox_merc/bomber // Bluemoon ADD
	name = "Vox bomber armor"
	icon_state = "vox-merc-bomber"
	armor_type = /datum/armor/vox_raider/mechanic
	slowdown = 2

/obj/item/clothing/head/helmet/vox_merc/bomber // Bluemoon ADD
	name = "Vox bomber helmet"
	icon_state = "vox-merc-bomber"
	armor_type = /datum/armor/vox_raider/mechanic

/obj/item/clothing/suit/armor/vox_merc/laminar // Bluemoon ADD
	name = "Vox laminar armor"
	icon_state = "vox-merc-laminar"

/obj/item/clothing/head/helmet/vox_merc/laminar // Bluemoon ADD
	name = "Vox laminar helmet"
	icon_state = "vox-merc-laminar"

/obj/item/clothing/suit/armor/vox_merc/laminar/scout // Bluemoon ADD
	name = "Vox laminar scout armor"
	armor_type = /datum/armor/vox_raider/scout

/obj/item/clothing/suit/armor/vox_merc/stealth // Bluemoon ADD
	name = "Vox reconnaissance armor"
	icon_state = "vox-merc-stealth"
	armor_type = /datum/armor/vox_raider/scout

/obj/item/clothing/head/helmet/vox_merc/stealth // Bluemoon ADD
	name = "Vox reconnaissance helmet"
	icon_state = "vox-merc-stealth"
	armor_type = /datum/armor/vox_raider/scout

/obj/item/clothing/suit/space/vox/pressure // Bluemoon ADD
	name = "Vox pressure suit"
	desc = "Лёгкий герметичный скафандр для работы в вакууме."
	icon = 'modular_bluemoon/icons/obj/clothing/vox/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/suit.dmi'
	icon_state = "vox-pressure"
	mutantrace_variation = STYLE_NO_ANTHRO_ICON
	w_class = WEIGHT_CLASS_BULKY
	brc_mitigation_bonus = 0

/obj/item/clothing/head/helmet/space/vox/pressure // Bluemoon ADD
	name = "Vox pressure helmet"
	desc = "Шлем от герметичного скафандра воксов."
	icon = 'modular_bluemoon/icons/obj/clothing/vox/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/head.dmi'
	icon_state = "vox-pressure"
	mutantrace_variation = STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/space/vox/carapace // Bluemoon ADD
	name = "Vox carapace suit"
	desc = "Герметичный панцирь из шарнирно соединённых пластин."
	icon = 'modular_bluemoon/icons/obj/clothing/vox/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/suit.dmi'
	icon_state = "vox-carapace"
	mutantrace_variation = STYLE_NO_ANTHRO_ICON
	w_class = WEIGHT_CLASS_BULKY
	armor_type = /datum/armor/hardsuit_vox

/obj/item/clothing/head/helmet/space/vox/carapace // Bluemoon ADD
	name = "Vox carapace helmet"
	desc = "Панцирный шлем воксов."
	icon = 'modular_bluemoon/icons/obj/clothing/vox/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/head.dmi'
	icon_state = "vox-carapace"
	mutantrace_variation = STYLE_NO_ANTHRO_ICON
	armor_type = /datum/armor/hardsuit_vox

/obj/item/clothing/suit/space/vox/stealth/paradise // Bluemoon ADD
	name = "Vox stealth suit"
	icon = 'modular_bluemoon/icons/obj/clothing/vox/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/suit.dmi'
	mutantrace_variation = STYLE_NO_ANTHRO_ICON

/obj/item/clothing/head/helmet/space/vox/stealth/paradise // Bluemoon ADD
	name = "Vox stealth helmet"
	icon = 'modular_bluemoon/icons/obj/clothing/vox/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/head.dmi'
	mutantrace_variation = STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/space/vox/medic/paradise // Bluemoon ADD
	name = "Vox medical suit"
	icon = 'modular_bluemoon/icons/obj/clothing/vox/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/suit.dmi'
	mutantrace_variation = STYLE_NO_ANTHRO_ICON

/obj/item/clothing/head/helmet/space/vox/medic/paradise // Bluemoon ADD
	name = "Vox medical helmet"
	icon = 'modular_bluemoon/icons/obj/clothing/vox/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/head.dmi'
	mutantrace_variation = STYLE_NO_ANTHRO_ICON
