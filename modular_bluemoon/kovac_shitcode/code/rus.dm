/// Uniforms

/obj/item/clothing/under/rank/security/officer/nri_military
	name = "nri military uniform"
	desc = "сохраняйте спокойствие и ждите русских."
	icon_state = "nri_soldier"
	item_state = "nri_soldier"
	can_adjust = FALSE
	icon = 'modular_bluemoon/kovac_shitcode/icons/rus/obj_rus.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/rus/mob_rus.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/kovac_shitcode/icons/rus/mob_rus_digi.dmi'
	alternate_screams = RUSSIAN_SCREAMS
	unique_reskin = list(
		"Spetsnaz" = list("icon_state" = "nri_soldier"),
		"PMC" = list("icon_state" = "nri_engineer")
	)

/// Suits

/obj/item/clothing/suit/armor/nri_coat
	name = "NRI Official Coat"
	desc = "Шинель с бронированными волокнами для защиты чиновников Империи."
	icon_state = "nri_coat"
	item_state = "nri_coat"
	icon = 'modular_bluemoon/kovac_shitcode/icons/rus/obj_rus.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/rus/mob_rus.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_screams = RUSSIAN_SCREAMS
	armor_type = /datum/armor/nri_and_solfed
	brc_mitigation_bonus = BRC_MITIGATION_20  // BLUEMOON ADD

/obj/item/clothing/suit/armor/nri_vest
	name = "NRI Officer Vest"
	desc = "Очень хорошо. А теперь пристрели меня, если сможешь, пидор."
	icon_state = "warden_jacket_newtg"
	item_state = "warden_jacket_newtg"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	armor_type = /datum/armor/nri_and_solfed
	brc_mitigation_bonus = 20  // BLUEMOON ADD

/obj/item/clothing/suit/armor/nri_coat/armorless
	desc = "Шинель без армированных волокон для косплея."
	armor_type = /datum/armor/none
	brc_mitigation_bonus = 0  // BLUEMOON ADD

// Cloaks
/obj/item/clothing/neck/cloak/nri_cape
	name = "new russian empire cape"
	desc = "Носили слуги НРИ."
	icon_state = "nri_cape"
	item_state = "nri_cape"
	icon = 'modular_bluemoon/kovac_shitcode/icons/rus/obj_rus.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/rus/mob_rus.dmi'

/obj/item/clothing/neck/cloak/nri_cloak
	name = "new russian empire cloak"
	desc = "Принадлежит к личному составу и командирам российской дипломатии."
	icon_state = "nri_cloak"
	item_state = "nri_cloak"
	icon = 'modular_bluemoon/kovac_shitcode/icons/rus/obj_rus.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/rus/mob_rus.dmi'

/// Hats and Headphones

/obj/item/clothing/head/HoS/beret/nri
	name = "nri military beret"
	desc = "Прочный берет для бойцов Новой Российской Империи."
	icon_state = "rus_beret"
	item_state = "rus_beret"
	alternate_screams = RUSSIAN_SCREAMS
	icon = 'modular_bluemoon/kovac_shitcode/icons/rus/obj_rus.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/rus/mob_rus.dmi'

/obj/item/clothing/head/HoS/beret/nri/security
	armor_type = /datum/armor/armored_headgear

/obj/item/clothing/head/HoS/beret/nri/cap
	name = "nri cap"
	desc = "Кепка NRI с армированными волокнами."
	icon_state = "admiral_cap"
	item_state = "admiral_cap"

/obj/item/clothing/head/HoS/beret/nri/cap/armorless
	desc = "Кепка NRI без какой-либо защиты."
	armor_type = /datum/armor/none

/obj/item/radio/headset/nri
	name = "NRI Headset"
	desc = "Зеленая гарнитура, используемая персоналом NRI."
	icon_state = "rus_headset"
	item_state = "rus_headset"
	icon = 'modular_bluemoon/kovac_shitcode/icons/rus/obj_rus.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/rus/mob_rus.dmi'
	radiosound = 'modular_bluemoon/kovac_shitcode/sound/radio_rus.ogg'
	freerange = FALSE
	freqlock = TRUE
	bowman = FALSE
	keyslot = new /obj/item/encryptionkey/headset_syndicate/nri
	keyslot2 = new /obj/item/encryptionkey/headset_com

/obj/item/radio/headset/nri/command
	name = "NRI Command Headset"
	desc = "Командирская гарнитура, позволяющая громко заткнуться."
	command = TRUE

/obj/item/radio/headset/nri/bowman
	name = "NRI Bowman Headset"
	desc = "Усовершенствованная гарнитура зеленого цвета, используемая NRI Military. Защищает ваши уши от светошумовых гранат."
	icon_state = "rus_headset_alt"
	item_state = "rus_headset_alt"
	bowman = TRUE

/obj/item/radio/headset/nri/bowman/command
	name = "NRI Bowman Command Headset"
	desc = "Усовершенствованная гарнитура зеленого цвета, используемая военными NRI. Защищает ваши уши от светошумовых гранат. Помогает вам командовать своими людьми."
	command = TRUE


// NRI Hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/ert/alert/nri
	name = "Ratnik-4 hardsuit helmet"
	desc = "Останься со мной, Цика!"
	icon_state = "hardsuit0-russian"
	item_state = "hardsuit0-russian"
	hardsuit_type = "russiansuit"
	armor_type = /datum/armor/ert_alert
	resistance_flags = FIRE_PROOF | ACID_PROOF
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	actions_types = list()
	//mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/space/hardsuit/ert/alert/nri
	rig_superheavy_pull_slowdown = -1
	name = "Ratnik-4 hardsuit"
	desc = "Усиленный зеленоватый скафандр, предназначенный для спецподразделений НРИ."
	icon_state = "russiansuit"
	item_state = "russiansuit"
	alternate_screams = RUSSIAN_SCREAMS
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/alert/nri
	armor_type = /datum/armor/ert_alert
	resistance_flags = FIRE_PROOF | ACID_PROOF
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT

//// NRI Hardsuit - Advanced - with healing (vox-like) feature
/obj/item/clothing/head/helmet/space/hardsuit/ert/alert/nri/adv
	name = "Ratnik-4M hardsuit helmet"
	icon_state = "hardsuit0-russians"
	item_state = "hardsuit0-russians"
	hardsuit_type = "russiansuits"
	armor_type = /datum/armor/nri_hardsuit_adv

/obj/item/clothing/suit/space/hardsuit/ert/alert/nri/adv
	name = "Ratnik-4M 'Voskhod' hardsuit"
	icon_state = "russiansuits"
	item_state = "russiansuits"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/alert/nri/adv
	armor_type = /datum/armor/nri_hardsuit_adv
	var/mob/living/carbon/human/wearer

/obj/item/clothing/suit/space/hardsuit/ert/alert/nri/adv/equipped(mob/user, slot)
	..()
	if(slot == ITEM_SLOT_OCLOTHING)
		wearer = user
		START_PROCESSING(SSobj, src)
		playsound(get_turf(src), 'sound/rig/shortbeep.ogg', 100, 1, 1)
		to_chat(wearer, "<span class='warning'>Медицинский интерфейс костюма загружен. Убедитесь, что шлем костюма экипирован.</span>")

/obj/item/clothing/suit/space/hardsuit/ert/alert/nri/adv/dropped(mob/user)
	wearer = null
	STOP_PROCESSING(SSobj, src)
	..()

/obj/item/clothing/suit/space/hardsuit/ert/alert/nri/adv/Destroy()
	STOP_PROCESSING(SSobj, src)
	wearer = null
	return ..()

/obj/item/clothing/suit/space/hardsuit/ert/alert/nri/adv/process(damage)
	if(!wearer)
		STOP_PROCESSING(SSobj, src)
		return
	if(wearer.stat == DEAD)
		STOP_PROCESSING(SSobj, src)
		return
	if(!istype(wearer.head, /obj/item/clothing/head/helmet/space/hardsuit/ert/alert/nri/adv))
		return
	if(damage > 9)
		wearer.adjustToxLoss(0.7) // this will kill the wearer after a while if the suit is not repaired or removed
	else if(wearer.reagents.get_reagent_amount(/datum/reagent/medicine/tricordrazine) > 5)
		return // safe tricordrazine injection
	if(damage > 19)
		wearer.adjustToxLoss(1) // this will kill the wearer much faster
	wearer.reagents.add_reagent(/datum/reagent/medicine/tricordrazine, REAGENTS_METABOLISM)

// green webbing
/obj/item/storage/belt/military/russianweb
	desc = "Комплект тактических лямок, которые носят бойцы спецназа НРИ."
	icon_state = "russianweb"
	item_state = "russianweb"

////////////////////////////////////////////////////////////////////

/// Outfits (ERT military suits were stored in ert.dm)

/datum/outfit/nri_diplomacy // WIP
	name = "NRI Diplomacy Worker"

	id = /obj/item/card/id/nri
	//belt =
	//glasses = /obj/item/clothing/glasses/sunglasses
	ears = /obj/item/radio/headset/nri
	//gloves =
	uniform =  /obj/item/clothing/under/rank/security/officer/nri_military
	suit = /obj/item/clothing/suit/armor/nri_coat
	back =	/obj/item/storage/backpack/satchel
	shoes = /obj/item/clothing/shoes/jackboots
	//head =
	r_hand = /obj/item/storage/briefcase/lawyer
	backpack_contents = list(/obj/item/melee/classic_baton/telescopic=1, /obj/item/poster/nri=5)

	//implants = list(/obj/item/implant/mindshield)

/datum/outfit/nri_diplomacy/post_equip(mob/living/carbon/human/H, visualsOnly = FALSE, client/preference_source)
	..()

	if(visualsOnly)
		return

	var/obj/item/radio/R = H.ears
	R.set_frequency(FREQ_NRI)
	R.freqlock = TRUE

	H.grant_language(/datum/language/modular_sand/technorussian, TRUE, TRUE)

/datum/outfit/nri_diplomacy/consul
	name = "NRI Consul"

	//glasses = /obj/item/clothing/glasses/hud/security/sunglasses/inteq
	ears = /obj/item/radio/headset/nri/command
	gloves = /obj/item/clothing/gloves/color/black
	//suit =
	neck = /obj/item/clothing/neck/cloak/nri_cape
	head = /obj/item/clothing/head/HoS/beret/nri/cap/armorless
	//r_hand = /obj/item/gun/ballistic/automatic/pistol/g22
	backpack_contents = list(/obj/item/melee/classic_baton/telescopic=1, /obj/item/poster/nri=5)

	implants = list(/obj/item/implant/mindshield)

/datum/outfit/nri_diplomacy/consul/admiral
	name = "NRI Fleet Admiral"

	glasses = /obj/item/clothing/glasses/hud/security/sunglasses
	head = /obj/item/clothing/head/HoS/beret/nri/cap
	belt = /obj/item/storage/belt/sabre/rapier
	ears = /obj/item/radio/headset/nri/bowman/command
	gloves = /obj/item/clothing/gloves/krav_maga/combatglovesplus
	neck = /obj/item/clothing/neck/cloak/nri_cloak
	r_hand = /obj/item/gun/ballistic/shotgun/automatic/rsh12
	backpack_contents = list(/obj/item/melee/classic_baton/telescopic=1, /obj/item/poster/nri=5, /obj/item/ammo_box/shotgun/loaded/buckshot=4)

/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////area

//NRI Antagonist clothes and stuff

/obj/item/clothing/under/syndicate/nri_drg
	name = "covert ops tactical uniform"
	desc = "Невзрачная и немного подозрительно выглядящая униформа."
	icon_state = "nri_drg"
	item_state = "nri_drg"
	icon = 'modular_bluemoon/kovac_shitcode/icons/rus/obj_drg.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/rus/mob_drg.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/kovac_shitcode/icons/rus/mob_drg_digi.dmi'
	can_adjust = FALSE
	unique_reskin = list(
		"Camo" = list("icon_state" = "nri_drg"),
		"Turtleneck" = list("icon_state" = "nri_drg_alt")
	)
