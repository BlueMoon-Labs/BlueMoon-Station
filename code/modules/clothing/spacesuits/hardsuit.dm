	//Baseline hardsuits
/obj/item/clothing/head/helmet/space/hardsuit
	name = "hardsuit helmet"
	desc = "Специальный шлем, предназначенный для работы в опасной среде с низким давлением. Имеет радиационную защиту."
	icon_state = "hardsuit0-engineering"
	item_state = "eng_helm"
	max_integrity = 300
	armor_type = /datum/armor/hardsuit_standard
	var/basestate = "hardsuit"
	var/brightness_on = 4 //luminosity when on
	var/on = FALSE
	var/obj/item/clothing/suit/space/hardsuit/suit
	var/hardsuit_type = "engineering" //Determines used sprites: hardsuit[on]-[type]
	actions_types = list(/datum/action/item_action/toggle_helmet_light)

	var/rad_count = 0
	var/rad_record = 0
	var/grace_count = 0
	var/datum/looping_sound/geiger/soundloop

/obj/item/clothing/head/helmet/space/hardsuit/Initialize(mapload)
	. = ..()
	soundloop = new(src, FALSE, TRUE)
	soundloop.volume = 5
	START_PROCESSING(SSobj, src)

/obj/item/clothing/head/helmet/space/hardsuit/Destroy()
	. = ..()
	if(!QDELETED(suit))
		qdel(suit)
	suit = null
	QDEL_NULL(soundloop)
	STOP_PROCESSING(SSobj, src)

/obj/item/clothing/head/helmet/space/hardsuit/attack_self(mob/user)
	on = !on
	update_icon() //the mob overlay update is already done by the update_icon_updates_onmob element.
	if(on)
		set_light(brightness_on)
	else
		set_light(0)

/obj/item/clothing/head/helmet/space/hardsuit/update_icon_state()
	icon_state = "[basestate][on]-[hardsuit_type]"

/obj/item/clothing/head/helmet/space/hardsuit/dropped(mob/user)
	..()
	if(suit && !ismob(loc)) //equipped() will handle mob cases, so it doesn't disengage twice.
		suit.RemoveHelmet()
		soundloop.stop(user)

/obj/item/clothing/head/helmet/space/hardsuit/item_action_slot_check(slot, mob/user, datum/action/A)
	if(slot == ITEM_SLOT_HEAD)
		return TRUE

/obj/item/clothing/head/helmet/space/hardsuit/equipped(mob/user, slot)
	..()
	if(slot != ITEM_SLOT_HEAD)
		if(suit)
			suit.RemoveHelmet()
			soundloop.stop(user)
		else
			qdel(src)
	else
		soundloop.start(user)

/obj/item/clothing/head/helmet/space/hardsuit/proc/display_visor_message(msg, observer_msg)
	SHOULD_NOT_SLEEP(TRUE)
	if(!msg)
		return
	var/mob/living/carbon/human/wearer = loc
	if(!ishuman(wearer))
		return

	var/hud_text = "<span style='color: #5cf; font-weight: bold'>[html_encode(msg)]</span>"

	if(wearer.is_blind())
		wearer.show_message("[icon2html(src, wearer)]<b><span class='robot'>[msg]</span></b>", MSG_VISUAL)
		return

	if(observer_msg)
		wearer.balloon_alert_to_viewers(observer_msg, hud_text)
	else
		wearer.balloon_alert(wearer, hud_text)

/obj/item/clothing/head/helmet/space/hardsuit/rad_act(severity)
	. = ..()
	rad_count += severity
	START_PROCESSING(SSobj, src) //гейгер спит вне радиации - будим на счёт

/obj/item/clothing/head/helmet/space/hardsuit/process()
	if(!rad_count)
		grace_count++
		if(grace_count >= 2)
			soundloop.last_radiation = 0
			return PROCESS_KILL //декэить нечего: спим до следующего rad_act
		return

	grace_count = 0
	rad_record -= rad_record/5
	rad_record += rad_count/5
	rad_count = 0

	soundloop.last_radiation = rad_record

/obj/item/clothing/head/helmet/space/hardsuit/emp_act(severity)
	. = ..()
	display_visor_message("[severity > 1 ? "Light" : "Strong"] electromagnetic pulse detected!")


/obj/item/clothing/suit/space/hardsuit
	name = "hardsuit"
	desc = "Специальный костюм, защищающий от опасных сред низкого давления. Имеет радиационную защиту."
	icon_state = "hardsuit-engineering"
	item_state = "eng_hardsuit"
	tail_state = "atmos"
	max_integrity = 300
	armor_type = /datum/armor/hardsuit_standard
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/t_scanner, /obj/item/construction/rcd, /obj/item/pipe_dispenser)
	siemens_coefficient = 0
	var/obj/item/clothing/head/helmet/space/hardsuit/helmet
	actions_types = list(/datum/action/item_action/toggle_helmet)
	var/helmettype = /obj/item/clothing/head/helmet/space/hardsuit
	var/obj/item/tank/jetpack/suit/jetpack = null
	var/hardsuit_type
	/// Negative means no assisted pull. Nonnegative is the weight slowdown for a superheavy target.
	var/rig_superheavy_pull_slowdown = -1
	/// No pull modifiers for one passively grabbed living patient, never for a chain or aggressive grab.
	var/rig_patient_transport = FALSE
	var/rig_bulwark = FALSE
	var/rig_water_grip = FALSE
	var/mob/living/carbon/human/rig_support_wearer
	brc_mitigation_bonus = 0  // BLUEMOON ADD - BRC бонус брони хардсьюта
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC //bluemood add

/obj/item/clothing/suit/space/hardsuit/Initialize(mapload)
	if(jetpack && ispath(jetpack))
		jetpack = new jetpack(src)
	allowed += list(/obj/item/device/cooler) // BLUEMOON ADD - на все скафандры есть возможность повесить ПОУ
	return ..()

/obj/item/clothing/suit/space/hardsuit/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/tank/jetpack/suit))
		if(jetpack)
			to_chat(user, "<span class='warning'>[src] уже имеет реактивный ранец.</span>")
			return
		if(src == user.get_item_by_slot(ITEM_SLOT_OCLOTHING)) //Make sure the player is not wearing the suit before applying the upgrade.
			to_chat(user, "<span class='warning'>Вы не можете улучшить [src], пока носите его.</span>")
			return

		if(user.transferItemToLoc(I, src))
			jetpack = I
			to_chat(user, "<span class='notice'>Вы успешно установили реактивный ранец на [src].</span>")
			return
	else if(I.tool_behaviour == TOOL_SCREWDRIVER)
		if(!jetpack)
			to_chat(user, "<span class='warning'>[src] не имеет реактивного ранца.</span>")
			return
		if(src == user.get_item_by_slot(ITEM_SLOT_OCLOTHING))
			to_chat(user, "<span class='warning'>Вы не можете снять реактивный ранец с [src], пока носите его.</span>")
			return

		jetpack.turn_off(user)
		jetpack.forceMove(drop_location())
		jetpack = null
		to_chat(user, "<span class='notice'>Вы успешно сняли реактивный ранец с [src].</span>")
		return
	return ..()


/obj/item/clothing/suit/space/hardsuit/equipped(mob/user, slot)
	..()
	if(slot == ITEM_SLOT_OCLOTHING && ishuman(user))
		apply_rig_support(user)
	else if(rig_support_wearer)
		clear_rig_support()
	// BLUEMOON ADD START
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus
		brc_worn = TRUE
	// BLUEMOON ADD END
	if(jetpack)
		if(slot == ITEM_SLOT_OCLOTHING)
			for(var/X in jetpack.actions)
				var/datum/action/A = X
				A.Grant(user)

/obj/item/clothing/suit/space/hardsuit/dropped(mob/user)
	clear_rig_support()
	..()
	// BLUEMOON ADD START
	if(brc_worn && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)
		brc_worn = FALSE
	// BLUEMOON ADD END
	if(jetpack)
		for(var/X in jetpack.actions)
			var/datum/action/A = X
			A.Remove(user)

/obj/item/clothing/suit/space/hardsuit/proc/apply_rig_support(mob/living/carbon/human/user)
	if(QDELETED(user) || user.wear_suit != src || loc != user || rig_support_wearer == user)
		return
	clear_rig_support()
	if(!rig_bulwark && !rig_water_grip && rig_superheavy_pull_slowdown < 0 && !rig_patient_transport)
		return
	rig_support_wearer = user
	if(rig_bulwark)
		apply_bulwark_protection(user)
	if(rig_water_grip)
		ADD_TRAIT(user, TRAIT_NOSLIPWATER, REF(src))
	RegisterSignal(src, COMSIG_MOVABLE_MOVED, PROC_REF(on_rig_support_moved), override = TRUE)
	user.update_pull_movespeed()

/obj/item/clothing/suit/space/hardsuit/proc/on_rig_support_moved(datum/source)
	SIGNAL_HANDLER
	if(rig_support_wearer && loc != rig_support_wearer)
		clear_rig_support()

/obj/item/clothing/suit/space/hardsuit/proc/clear_rig_support()
	var/mob/living/carbon/human/user = rig_support_wearer
	if(!user)
		return
	rig_support_wearer = null
	UnregisterSignal(src, COMSIG_MOVABLE_MOVED)
	if(QDELETED(user))
		return
	if(rig_bulwark)
		remove_bulwark_protection(user)
	if(rig_water_grip)
		REMOVE_TRAIT(user, TRAIT_NOSLIPWATER, REF(src))
	var/mob/target = user.pulling
	if(rig_superheavy_pull_slowdown >= 0 && ismob(target) && target.mob_weight > MOB_WEIGHT_HEAVY && !user.can_pull_superheavy_mob())
		user.stop_pulling()
	else
		user.update_pull_movespeed()

/obj/item/clothing/suit/space/hardsuit/item_action_slot_check(slot, mob/user, datum/action/A)
	if(slot == ITEM_SLOT_OCLOTHING) //we only give the mob the ability to toggle the helmet if he's wearing the hardsuit.
		return TRUE

	//Engineering
/obj/item/clothing/head/helmet/space/hardsuit/engine
	name = "engineering hardsuit helmet"
	desc = "Специальный шлем, предназначенный для работы в опасной среде с низким давлением. Имеет радиационную защиту."
	icon_state = "hardsuit0-engineering"
	item_state = "eng_helm"
	armor_type = /datum/armor/engine
	hardsuit_type = "engineering"
	resistance_flags = FIRE_PROOF

/obj/item/clothing/suit/space/hardsuit/engine
	name = "engineering hardsuit"
	desc = "Легкий костюм, защищающий от опасных сред низкого давления. Имеет радиационную защиту и крепления для инструментов."
	icon_state = "hardsuit-engineering"
	item_state = "eng_hardsuit"
	tail_state = "engineer"
	slowdown = 0.25
	armor_type = /datum/armor/engine
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/engine
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/t_scanner, /obj/item/construction/rcd, /obj/item/pipe_dispenser, /obj/item/multitool, /obj/item/weldingtool, /obj/item/analyzer)
	resistance_flags = FIRE_PROOF
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC

	//Atmospherics
/obj/item/clothing/head/helmet/space/hardsuit/engine/atmos
	name = "atmospherics hardsuit helmet"
	desc = "Специальный шлем, предназначенный для работы в опасной среде с низким давлением. Имеет термозащиту."
	icon_state = "hardsuit0-atmospherics"
	item_state = "atmo_helm"
	hardsuit_type = "atmospherics"
	armor_type = /datum/armor/hardsuit_atmos
	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/suit/space/hardsuit/engine/atmos
	resistance_flags = FIRE_PROOF | ACID_PROOF
	rig_water_grip = TRUE
	name = "atmospherics hardsuit"
	desc = "Специальный костюм, защищающий от опасных сред низкого давления. Имеет термозащиту, кислотостойкую оболочку и нескользящую подошву."
	icon_state = "hardsuit-atmospherics"
	item_state = "atmo_hardsuit"
	tail_state = "atmos"
	armor_type = /datum/armor/hardsuit_atmos
	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/engine/atmos

	//Chief Engineer's hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/engine/elite
	brightness_on = 7
	resistance_flags = FIRE_PROOF | ACID_PROOF
	var/mob/living/carbon/human/meson_wearer
	name = "advanced hardsuit helmet"
	desc = "Усовершенствованный шлем, предназначенный для работы в опасной среде с низким давлением. Блестит полировкой. Имеет мезонную оптику и мощную лампу."
	icon_state = "hardsuit0-white"
	item_state = "ce_helm"
	hardsuit_type = "white"
	armor_type = /datum/armor/elite
	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT

/obj/item/clothing/head/helmet/space/hardsuit/engine/elite/equipped(mob/user, slot)
	clear_rig_mesons()
	. = ..()
	if(slot == ITEM_SLOT_HEAD && ishuman(user))
		meson_wearer = user
		ADD_TRAIT(user, TRAIT_MESON_VISION, REF(src))
		RegisterSignal(src, COMSIG_MOVABLE_MOVED, PROC_REF(on_meson_helmet_moved), override = TRUE)
		user.update_sight()

/obj/item/clothing/head/helmet/space/hardsuit/engine/elite/dropped(mob/user)
	clear_rig_mesons()
	return ..()

/obj/item/clothing/head/helmet/space/hardsuit/engine/elite/Destroy()
	clear_rig_mesons()
	return ..()

/obj/item/clothing/head/helmet/space/hardsuit/engine/elite/proc/on_meson_helmet_moved(datum/source)
	SIGNAL_HANDLER
	if(meson_wearer && loc != meson_wearer)
		clear_rig_mesons()

/obj/item/clothing/head/helmet/space/hardsuit/engine/elite/proc/clear_rig_mesons()
	var/mob/living/carbon/human/user = meson_wearer
	if(!user)
		return
	meson_wearer = null
	UnregisterSignal(src, COMSIG_MOVABLE_MOVED)
	if(!QDELETED(user))
		REMOVE_TRAIT(user, TRAIT_MESON_VISION, REF(src))
		user.update_sight()

/obj/item/clothing/suit/space/hardsuit/engine/elite
	resistance_flags = FIRE_PROOF | ACID_PROOF
	rig_superheavy_pull_slowdown = 1.5
	icon_state = "hardsuit-white"
	name = "advanced hardsuit"
	desc = "Усовершенствованный костюм, защищающий от опасных сред низкого давления. Блестит полировкой. Усиленная рама помогает при спасении тяжелых грузов."
	item_state = "ce_hardsuit"
	tail_state = "ce"
	slowdown = 0
	armor_type = /datum/armor/elite
	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/engine/elite
	jetpack = /obj/item/tank/jetpack/suit

	//Mining hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/mining
	name = "mining hardsuit helmet"
	desc = "Специальный шлем, предназначенный для работы в опасной среде с низким давлением. Имеет усиленную обшивку для встреч с дикой природой и двойные прожекторы."
	icon_state = "hardsuit0-mining"
	item_state = "mining_helm"
	hardsuit_type = "mining"
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF
	heat_protection = HEAD
	armor_type = /datum/armor/mining_suit
	brightness_on = 7
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/resonator, /obj/item/mining_scanner, /obj/item/t_scanner/adv_mining_scanner, /obj/item/gun/energy/kinetic_accelerator)

/obj/item/clothing/head/helmet/space/hardsuit/mining/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/armor_plate)
	RegisterSignal(src, COMSIG_ARMOR_PLATED, PROC_REF(upgrade_icon))

/obj/item/clothing/head/helmet/space/hardsuit/mining/proc/upgrade_icon(datum/source, amount, maxamount)
	SIGNAL_HANDLER

	if(amount)
		name = "reinforced [initial(name)]"
		hardsuit_type = "mining_goliath"
		if(amount == maxamount)
			hardsuit_type = "mining_goliath_full"
	icon_state = "hardsuit[on]-[hardsuit_type]"
	if(ishuman(loc))
		var/mob/living/carbon/human/wearer = loc
		if(wearer.head == src)
			wearer.update_inv_head()

/obj/item/clothing/suit/space/hardsuit/mining
	icon_state = "hardsuit-mining"
	name = "mining hardsuit"
	desc = "Легкий костюм, защищающий от опасных сред низкого давления. Имеет усиленную обшивку для встреч с дикими животными, при необходимости дополнительно усиленную шкурами голиафов."
	item_state = "mining_hardsuit"
	hardsuit_type = "mining"
	tail_state = "engineer"
	slowdown = 0.25
	flags_inv = HIDEGLOVES | HIDEJUMPSUIT | HIDESHOES | HIDETAUR | HIDETAIL
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF
	armor_type = /datum/armor/mining_suit
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/storage/bag/ore, /obj/item/pickaxe, /obj/item/resonator, /obj/item/gun/energy/kinetic_accelerator)
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/mining
	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC

/obj/item/clothing/suit/space/hardsuit/mining/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/armor_plate)
	RegisterSignal(src, COMSIG_ARMOR_PLATED, PROC_REF(upgrade_icon))

/obj/item/clothing/suit/space/hardsuit/mining/proc/upgrade_icon(datum/source, amount, maxamount)
	SIGNAL_HANDLER

	if(amount)
		name = "reinforced [initial(name)]"
		hardsuit_type = "mining_goliath"
		if(amount == maxamount)
			hardsuit_type = "mining_goliath_full"
			tail_state = "ert-alert"
	icon_state = "hardsuit-[hardsuit_type]"
	tail_state = "ert-alert"
	if(ishuman(loc))
		var/mob/living/carbon/human/wearer = loc
		if(wearer.wear_suit == src)
			wearer.update_inv_wear_suit()

	//Syndicate hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/syndi
	name = "blood-red hardsuit helmet"
	desc = "Двухрежимный усовершенствованный шлем, предназначенный для работы в специальных операциях. Он находится в режиме выхода в открытый космос. Собственность Горлекс Мародеров."
	alt_desc = "A dual-mode advanced helmet designed for work in special operations. It is in combat mode. Property of Gorlex Marauders."
	icon_state = "hardsuit1-syndi"
	item_state = "syndie_helm"
	hardsuit_type = "syndi"
	armor_type = /datum/armor/hardsuit_syndi
	on = TRUE
	/// Whether the EVA penalty is already included in this helmet and its linked suit.
	var/eva_armor_penalty_applied = FALSE
	var/obj/item/clothing/suit/space/hardsuit/syndi/linkedsuit = null
	actions_types = list(/datum/action/item_action/toggle_helmet_mode)
	visor_flags_inv = HIDEMASK|HIDEEYES|HIDEFACE|HIDEFACIALHAIR
	visor_flags = STOPSPRESSUREDAMAGE
	flags_inv = HIDEEARS|HIDEEYES|HIDEHAIR // BLUEMOON ADD enabling visibility of snouts, faces and beards in combat mode

/obj/item/clothing/head/helmet/space/hardsuit/syndi/update_icon_state()
	icon_state = "hardsuit[on]-[hardsuit_type]"

/obj/item/clothing/head/helmet/space/hardsuit/syndi/Initialize(mapload)
	. = ..()
	if(istype(loc, /obj/item/clothing/suit/space/hardsuit/syndi))
		linkedsuit = loc
	update_mode_armor()

/obj/item/clothing/head/helmet/space/hardsuit/syndi/Destroy()
	linkedsuit = null
	return ..()

/obj/item/clothing/head/helmet/space/hardsuit/syndi/attack_self(mob/user) //Toggle Helmet
	if(!isturf(user.loc))
		to_chat(user, "<span class='warning'>You cannot toggle your helmet while in this [user.loc]!</span>" )
		return
	on = !on
	if(on || force)
		to_chat(user, "<span class='notice'>You switch your hardsuit to EVA mode, sacrificing speed and 20 points of bullet armor for space protection.</span>")
		name = initial(name)
		desc = initial(desc)
		set_light(brightness_on)
		clothing_flags |= visor_flags
		flags_cover |= HEADCOVERSEYES | HEADCOVERSMOUTH
		flags_inv |= visor_flags_inv
		cold_protection |= HEAD
	else
		to_chat(user, "<span class='notice'>You switch your hardsuit to combat mode, restoring full bullet armor and movement speed.</span>")
		name += " (combat)"
		desc = alt_desc
		set_light(0)
		clothing_flags &= ~visor_flags
		flags_cover &= ~(HEADCOVERSEYES | HEADCOVERSMOUTH)
		flags_inv &= ~visor_flags_inv
		cold_protection &= ~HEAD
	update_icon()
	playsound(src.loc, 'sound/mecha/mechmove03.ogg', 50, 1)
	toggle_hardsuit_mode(user)
	user.update_inv_head()
	if(iscarbon(user))
		var/mob/living/carbon/C = user
		C.head_update(src, forced = 1)
	for(var/X in actions)
		var/datum/action/A = X
		A.UpdateButtons()

/obj/item/clothing/head/helmet/space/hardsuit/syndi/proc/toggle_hardsuit_mode(mob/user) //Helmet Toggles Suit Mode
	update_mode_armor()
	if(linkedsuit)
		if(on)
			linkedsuit.name = initial(linkedsuit.name)
			linkedsuit.desc = initial(linkedsuit.desc)
			linkedsuit.slowdown = 0.5
			linkedsuit.clothing_flags |= STOPSPRESSUREDAMAGE
			linkedsuit.cold_protection |= CHEST | GROIN | LEGS | FEET | ARMS | HANDS
		else
			linkedsuit.name += " (combat)"
			linkedsuit.desc = linkedsuit.alt_desc
			linkedsuit.slowdown = 0
			linkedsuit.clothing_flags &= ~STOPSPRESSUREDAMAGE
			linkedsuit.cold_protection &= ~(CHEST | GROIN | LEGS | FEET | ARMS | HANDS)

		linkedsuit.icon_state = "hardsuit[on]-[hardsuit_type]"
		linkedsuit.update_icon()
		user.update_inv_wear_suit()
		user.update_inv_w_uniform()
		user.update_equipment_speed_mods()

/obj/item/clothing/head/helmet/space/hardsuit/syndi/proc/update_mode_armor()
	if(on == eva_armor_penalty_applied)
		return
	var/bullet_modifier = on ? -20 : 20
	normal_set_armor(armor.modifyRating(bullet = bullet_modifier))
	if(linkedsuit)
		linkedsuit.normal_set_armor(linkedsuit.armor.modifyRating(bullet = bullet_modifier))
	eva_armor_penalty_applied = on

/obj/item/clothing/suit/space/hardsuit/syndi
	name = "blood-red hardsuit"
	desc = "Двухрежимный усовершенствованный скафандр, предназначенный для работы в специальных операциях. Он находится в режиме выхода в открытый космос. Собственность Горлекс Мародеров."
	alt_desc = "A dual-mode advanced hardsuit designed for work in special operations. It is in combat mode. Property of Gorlex Marauders."
	icon_state = "hardsuit1-syndi"
	item_state = "syndie_hardsuit"
	tail_state = "syndicate-blood"
	hardsuit_type = "syndi"
	slowdown = 0.5
	w_class = WEIGHT_CLASS_NORMAL
	armor_type = /datum/armor/hardsuit_syndi
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	allowed = list(/obj/item/gun, /obj/item/ammo_box,/obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/melee/transforming/energy/sword/saber, /obj/item/restraints/handcuffs, /obj/item/tank/internals)
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/syndi
	jetpack = /obj/item/tank/jetpack/suit
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC

//Elite Syndie suit
/obj/item/clothing/head/helmet/space/hardsuit/syndi/elite
	name = "elite syndicate hardsuit helmet"
	desc = "Элитная версия шлема синдиката, с улучшенной броней и огнезащитой. Он находится в режиме выхода в открытый космос. Собственность Горлекс Мародеров."
	alt_desc = "An elite version of the syndicate helmet, with improved armour and fireproofing. It is in combat mode. Property of Gorlex Marauders."
	icon_state = "hardsuit0-syndielite"
	hardsuit_type = "syndielite"
	armor_type = /datum/armor/syndicate_elite
	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/debug

/obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/debug/Initialize(mapload)
	. = ..()
	soundloop.volume = 0

/obj/item/clothing/suit/space/hardsuit/syndi/elite
	name = "Elite Syndicate Hardsuit"
	desc = "Элитная версия скафандра синдиката, с улучшенной броней и огнезащитой. Он находится в режиме путешествия."
	alt_desc = "An elite version of the syndicate hardsuit, with improved armour and fireproofing. It is in combat mode."
	icon_state = "hardsuit0-syndielite"
	tail_state = "syndicate-elite"
	hardsuit_type = "syndielite"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/syndi/elite
	armor_type = /datum/armor/syndicate_elite
	brc_mitigation_bonus = 20  // BLUEMOON ADD
	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC

/obj/item/clothing/suit/space/hardsuit/syndi/elite/debug
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/debug
	slowdown = 0

/obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/winter
	name = "Winter Elite Syndicate Hardsuit Helmet"
	desc = "Зимняя элитная версия шлема синдиката, с улучшенной броней и огнезащитой. Он находится в режиме выхода в открытый космос. Собственность Горлекс Мародеров."
	alt_desc = "An elite version of the syndicate helmet, with improved armour and fireproofing. It is in combat mode. Property of Gorlex Marauders."
	icon_state = "hardsuit0-syndi-winter"
	hardsuit_type = "syndi-winter"
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT // BLUEMOON ADD enabling hiding 'cause helmet sprite does not truly opening

/obj/item/clothing/suit/space/hardsuit/syndi/elite/winter
	name = "Winter Elite Syndicate Hardsuit"
	desc = "Зимняя элитная версия синдикатного скафандра, с улучшенной броней и огнезащитой. Он находится в режиме путешествия."
	alt_desc = "An elite version of the syndicate hardsuit, with improved armour and fireproofing. It is in combat mode."
	icon_state = "hardsuit0-syndi-winter"
	tail_state = "syndicate-winter"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/winter
	hardsuit_type = "syndi-winter"

/obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/wintertas
	name = "Winter Elite Syndicate Hardsuit Helmet V2"
	desc = "Зимняя элитная версия шлема синдиката, с улучшенной броней и огнезащитой. Он находится в режиме выхода в открытый космос. Собственность Горлекс Мародеров."
	alt_desc = "An elite version of the syndicate helmet, with improved armour and fireproofing. It is in combat mode. Property of Gorlex Marauders."
	icon_state = "hardsuit0-syndi-wintertas"
	hardsuit_type = "syndi-wintertas"

/obj/item/clothing/suit/space/hardsuit/syndi/elite/wintertas
	name = "Winter Elite Syndicate Hardsuit V2"
	desc = "Зимняя элитная версия синдикатного скафандра, с улучшенной броней и огнезащитой. Он находится в режиме путешествия."
	alt_desc = "An elite version of the syndicate hardsuit, with improved armour and fireproofing. It is in combat mode."
	icon_state = "hardsuit0-syndi-wintertas"
	tail_state = "syndicate-winter"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/wintertas
	hardsuit_type = "syndi-wintertas"

//The Owl Hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/syndi/owl
	name = "owl hardsuit helmet"
	desc = "Усовершенствованный двухрежимный шлем, предназначенный для любой ситуации борьбы с преступностью. Он находится в режиме путешествия."
	alt_desc = "A dual-mode advanced helmet designed for any crime-fighting situation. It is in combat mode."
	icon_state = "hardsuit1-owl"
	item_state = "s_helmet"
	hardsuit_type = "owl"
	visor_flags_inv = 0
	visor_flags = 0
	on = FALSE

/obj/item/clothing/suit/space/hardsuit/syndi/owl
	name = "owl hardsuit"
	desc = "Усовершенствованный двухрежимный скафандр, предназначенный для любых ситуаций, связанных с борьбой с преступностью. Он находится в режиме путешествия."
	alt_desc = "A dual-mode advanced hardsuit designed for any crime-fighting situation. It is in combat mode."
	icon_state = "hardsuit1-owl"
	item_state = "s_suit"
	tail_state = "syndicate-winter"
	hardsuit_type = "owl"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/syndi/owl
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC

	//Wizard hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/wizard
	name = "gem-encrusted hardsuit helmet"
	desc = "Причудливый инкрустированный драгоценными камнями шлем, излучающий магическую энергию."
	icon_state = "hardsuit0-wiz"
	item_state = "wiz_helm"
	hardsuit_type = "wiz"
	resistance_flags = FIRE_PROOF | ACID_PROOF //No longer shall our kind be foiled by lone chemists with spray bottles!
	armor_type = /datum/armor/wizard
	var/magic_flags = SPELL_WIZARD_HAT|SPELL_CULT_HELMET

	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/head/helmet/space/hardsuit/wizard/ComponentInitialize()
	. = ..()
	if(magic_flags)
		AddElement(/datum/element/spellcasting, magic_flags, ITEM_SLOT_HEAD)

/obj/item/clothing/suit/space/hardsuit/wizard
	icon_state = "hardsuit-wiz"
	name = "gem-encrusted hardsuit"
	desc = "Причудливый инкрустированный драгоценными камнями костюм, излучающий магическую энергию. Зачарованные застежки позволяют держать под рукой книгу заклинаний или палочку."
	item_state = "wiz_hardsuit"
	tail_state = "wizard"
	slowdown = -0.5
	w_class = WEIGHT_CLASS_NORMAL
	armor_type = /datum/armor/wizard
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	allowed = list(/obj/item/teleportation_scroll, /obj/item/tank/internals, /obj/item/spellbook, /obj/item/gun/magic/wand)
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/wizard
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC
	var/magic_flags = SPELL_WIZARD_ROBE|SPELL_CULT_ARMOR

	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/suit/space/hardsuit/wizard/ComponentInitialize()
	. = ..()
	if(magic_flags)
		AddElement(/datum/element/spellcasting, magic_flags, ITEM_SLOT_OCLOTHING)

	//Medical hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/medical
	equip_delay_other = 3 SECONDS
	name = "medical hardsuit helmet"
	desc = "Специальный шлем, предназначенный для работы в опасной среде с низким давлением. Изготовлен из легких материалов для дополнительного комфорта, но не защищает глаза от яркого света."
	icon_state = "hardsuit0-medical"
	item_state = "medical_helm"
	hardsuit_type = "medical"
	flash_protect = 0
	armor_type = /datum/armor/hardsuit_medical
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR
	clothing_flags = STOPSPRESSUREDAMAGE | THICKMATERIAL | BLOCK_GAS_SMOKE_EFFECT | ALLOWINTERNALS | SCAN_REAGENTS

/obj/item/clothing/head/helmet/space/hardsuit/medical/equipped(mob/living/carbon/human/user, slot)
	..()
	if (slot == ITEM_SLOT_HEAD)
		var/datum/atom_hud/DHUD = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
		DHUD.add_hud_to(user)

/obj/item/clothing/head/helmet/space/hardsuit/medical/dropped(mob/living/carbon/human/user)
	..()
	if (user.head == src)
		var/datum/atom_hud/DHUD = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
		DHUD.remove_hud_from(user)

/obj/item/clothing/suit/space/hardsuit/medical
	rig_superheavy_pull_slowdown = 5
	rig_patient_transport = TRUE
	equip_delay_other = 3 SECONDS
	icon_state = "hardsuit-medical"
	name = "medical hardsuit"
	desc = "Специальный костюм, защищающий от опасных сред низкого давления. Изготовлен из легких материалов, быстросъемных креплений и сервоприводов, позволяющих легко перемещать даже самых тяжелых пациентов."
	item_state = "medical_hardsuit"
	tail_state = "syndicate-winter"
	slowdown = 0.25
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/storage/firstaid, /obj/item/healthanalyzer, /obj/item/stack/medical, /obj/item/gun/medbeam)
	armor_type = /datum/armor/hardsuit_medical
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/medical
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC

	//Research Director hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/rd
	name = "prototype hardsuit helmet"
	desc = "Прототип шлема, предназначенный для исследований в опасной среде с низким давлением. На визоре мелькают научные данные."
	icon_state = "hardsuit0-rd"
	hardsuit_type = "rd"
	resistance_flags = ACID_PROOF | FIRE_PROOF
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT
	armor_type = /datum/armor/hardsuit_rd
	var/obj/machinery/doppler_array/integrated/bomb_radar
	clothing_flags = STOPSPRESSUREDAMAGE | THICKMATERIAL | BLOCK_GAS_SMOKE_EFFECT | ALLOWINTERNALS | SCAN_REAGENTS
	actions_types = list(/datum/action/item_action/toggle_helmet_light, /datum/action/item_action/toggle_research_scanner)

/obj/item/clothing/head/helmet/space/hardsuit/rd/Initialize(mapload)
	. = ..()
	bomb_radar = new /obj/machinery/doppler_array/integrated(src)

/obj/item/clothing/head/helmet/space/hardsuit/rd/Destroy()
	QDEL_NULL(bomb_radar)
	return ..()

/obj/item/clothing/head/helmet/space/hardsuit/rd/equipped(mob/living/carbon/human/user, slot)
	..()
	if (slot == ITEM_SLOT_HEAD)
		var/datum/atom_hud/DHUD = GLOB.huds[DATA_HUD_DIAGNOSTIC_BASIC]
		DHUD.add_hud_to(user)

/obj/item/clothing/head/helmet/space/hardsuit/rd/dropped(mob/living/carbon/human/user)
	..()
	if (user.head == src)
		var/datum/atom_hud/DHUD = GLOB.huds[DATA_HUD_DIAGNOSTIC_BASIC]
		DHUD.remove_hud_from(user)

/obj/item/clothing/suit/space/hardsuit/rd
	icon_state = "hardsuit-rd"
	name = "prototype hardsuit"
	desc = "Легкий прототип костюма, защищающий от опасных сред низкого давления. Оснащен обширной обшивкой для работы со взрывчатыми веществами и опасными исследовательскими материалами."
	item_state = "hardsuit-rd"
	tail_state = "rd"
	slowdown = 0.25
	resistance_flags = ACID_PROOF | FIRE_PROOF
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT //Same as an emergency firesuit. Not ideal for extended exposure.
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/gun/energy/wormhole_projector,
	/obj/item/hand_tele, /obj/item/aicard)
	armor_type = /datum/armor/hardsuit_rd
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/rd

	//Blue Shield hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/blue_shield
	name = "Blue Shield hardsuit helmet"
	desc = "Специальный шлем, предназначенный для легкого боевого костюма."
	icon_state = "hardsuit0-blueshield"
	item_state = "hardsuit0-blueshield"
	hardsuit_type = "blueshield"
	armor_type = /datum/armor/hardsuit_blueshield_and_captain
	unique_reskin = null

/obj/item/clothing/suit/space/hardsuit/blue_shield
	rig_bulwark = TRUE
	rig_superheavy_pull_slowdown = 0.75
	name = "Blue Shield hardsuit"
	desc = "Специальный костюм, защищающий от опасных сред низкого давления. Изготовлен из легких материалов со слоем брони и стабилизирующим каркасом для эвакуации."
	icon_state = "hardsuit-blueshield"
	item_state = "hardsuit-blueshield"
	hardsuit_type = "blueshield"
	tail_state = "hos"
	slowdown = 0.5
	w_class = WEIGHT_CLASS_NORMAL
	jetpack = /obj/item/tank/jetpack/suit
	armor_type = /datum/armor/hardsuit_blueshield_and_captain
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/blue_shield
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	unique_reskin = null

/obj/item/clothing/suit/space/hardsuit/blue_shield/Initialize()
	. = ..()
	allowed = GLOB.security_hardsuit_allowed

	//Security hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/security
	name = "security hardsuit helmet"
	desc = "Специальный шлем, предназначенный для работы в опасной среде с низким давлением. Имеет дополнительный слой брони."
	icon_state = "hardsuit0-sec"
	item_state = "sec_helm"
	hardsuit_type = "sec"
	armor_type = /datum/armor/hardsuit_security
	// BLUEMOON ADD START - RESKINS-ICON-FILE-ADDITION - ACRADORS - версия шлема для ушей акрадоров
	unique_reskin = list(
		"Acrador/Long-Eared" = list(
			RESKIN_ICON_STATE = "hardsuit0-sec_acrador",
			RESKIN_ITEM_STATE = "hardsuit0-sec_acrador",
			RESKIN_ICON_STATE_FILE = 'modular_bluemoon/icons/obj/clothing/hats.dmi',
			RESKIN_WORN_STATE_FILE = 'modular_bluemoon/icons/mob/clothing/hats.dmi',
			RESKIN_ANTHRO_WORN_STATE_FILE = 'modular_bluemoon/icons/mob/clothing/hats.dmi'
		)
	)

/obj/item/clothing/head/helmet/space/hardsuit/security/reskin_obj(mob/user)
	if(current_skin == "Acrador/Long-Eared")
		hardsuit_type = "sec_acrador"
	//BLUEMOON ADD END

/obj/item/clothing/suit/space/hardsuit/security
	icon_state = "hardsuit-sec"
	name = "security hardsuit"
	desc = "Специальный костюм, защищающий от опасных сред низкого давления. Имеет дополнительный слой брони и стабилизирующую раму для перемещения тяжелых задержанных."
	item_state = "sec_hardsuit"
	tail_state = "sec"
	armor_type = /datum/armor/hardsuit_security
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/security
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC
	//BLUEMOON ADD вариация хардсьюта сб
	unique_reskin = list(
		"Alt" = list(RESKIN_ICON_STATE = "hardsuit-sec2"),
		"Blue Variation" = list(RESKIN_ICON_STATE = "hardsuit-sec3")
	)
	rig_bulwark = TRUE
	rig_superheavy_pull_slowdown = 1.5

/obj/item/clothing/suit/space/hardsuit/security/reskin_obj(mob/user)
	if(current_skin == "Alt")
		mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC
		tail_state = "sec2"
		if(helmet)
			var/obj/item/clothing/head/helmet/space/hardsuit/Helm = helmet
			Helm.hardsuit_type = "sec2"
			Helm.update_icon_state()
	if(current_skin == "Blue Variation")
		mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC
		tail_state = "ert-commander"
		if(helmet)
			var/obj/item/clothing/head/helmet/space/hardsuit/Helm = helmet
			Helm.hardsuit_type = "sec3"
			Helm.update_icon_state()
	//BLUEMOON ADD END

/obj/item/clothing/suit/space/hardsuit/security/Initialize(mapload)
	. = ..()
	allowed = GLOB.security_hardsuit_allowed

	//Head of Security hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/security/hos
	name = "Head of Security's Hardsuit Helmet"
	desc = "Специальный объемный шлем, предназначенный для работы в опасной среде с низким давлением. Имеет дополнительный слой брони."
	icon_state = "hardsuit0-hos"
	hardsuit_type = "hos"
	armor_type = /datum/armor/hardsuit_ert_and_hos

/obj/item/clothing/suit/space/hardsuit/security/hos
	name = "Head of Security's Hardsuit"
	desc = "Специальный громоздкий костюм, защищающий от опасных сред низкого давления. Имеет дополнительный слой брони и усиленную стабилизирующую раму для перевозки тяжелых задержанных."
	icon_state = "hardsuit-hos"
	tail_state = "hos"
	armor_type = /datum/armor/hardsuit_ert_and_hos
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/security/hos
	jetpack = /obj/item/tank/jetpack/suit
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	unique_reskin = list(
		"Standart Variation" = list(RESKIN_ICON_STATE = "hardsuit-hos"),
		"OTA Variation" = list(RESKIN_ICON_STATE = "hardsuit-alliance")
	)
	rig_superheavy_pull_slowdown = 0.75

/obj/item/clothing/suit/space/hardsuit/security/hos/reskin_obj(mob/user)
	if(current_skin == "OTA Variation")
		mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC
		tail_state = "syndicate-winter"
		if(helmet)
			var/obj/item/clothing/head/helmet/space/hardsuit/Helm = helmet
			Helm.hardsuit_type = "alliance"
			Helm.update_icon_state()
	if(current_skin == "Standart Variation")
		mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC
		tail_state = "hos"
		if(helmet)
			var/obj/item/clothing/head/helmet/space/hardsuit/Helm = helmet
			Helm.hardsuit_type = "hos"
			Helm.update_icon_state()

	//Captain
/obj/item/clothing/head/helmet/space/hardsuit/captain
	name = "captain's hardsuit helmet"
	icon_state = "capspace"
	item_state = "capspacehelmet"
	desc = "Тактический шлем спецназа MK.II, обладающий лучшей защитой и ужасающим чувством стиля."
	armor_type = /datum/armor/hardsuit_blueshield_and_captain
	resistance_flags = FIRE_PROOF | ACID_PROOF
	flags_inv = HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR //we want to see the mask
	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	actions_types = list()

/obj/item/clothing/head/helmet/space/hardsuit/captain/attack_self()
	return //Sprites required for flashlight

/obj/item/clothing/suit/space/hardsuit/captain
	name = "captain's SWAT suit"
	desc = "Костюм спецназа MK.II с обтекаемыми суставами и броней, изготовленной из превосходных материалов, изолированных от сильного жара. Самая совершенная тактическая броня. Обычно предназначена для сильных сотрудников корпоративной безопасности. Эта броня имеет королевскую отделку в цветах компании НаноТрейзен. Лучше не позволяйте помощникам завладеть им. Шарнирные соединения обеспечивают большую свободу движений."
	icon_state = "caparmor"
	item_state = "capspacesuit"
	tail_state = "captain"
	armor_type = /datum/armor/hardsuit_blueshield_and_captain
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	resistance_flags = FIRE_PROOF | ACID_PROOF
	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT //this needed to be added a long fucking time ago
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/captain

/obj/item/clothing/suit/space/hardsuit/captain/Initialize(mapload)
	. = ..()
	allowed = GLOB.security_hardsuit_allowed

	//Clown
/obj/item/clothing/head/helmet/space/hardsuit/clown
	name = "cosmohonk hardsuit helmet"
	desc = "Специальная каска, предназначенная для работы в опасной, малошумной среде. Имеет радиационную защиту."
	icon_state = "hardsuit0-clown"
	item_state = "hardsuit0-clown"
	armor_type = /datum/armor/clown
	hardsuit_type = "clown"

/obj/item/clothing/suit/space/hardsuit/clown
	name = "cosmohonk hardsuit"
	desc = "Специальный костюм, защищающий от опасных сред с низким уровнем юмора. Имеет радиационную защиту. Его может носить только настоящий клоун."
	icon_state = "hardsuit-clown"
	item_state = "clown_hardsuit"
	tail_state = "wizard"
	slowdown = 0.25
	armor_type = /datum/armor/clown
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/clown
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC

/obj/item/clothing/suit/space/hardsuit/clown/mob_can_equip(mob/M, equipper, slot, disable_warning, bypass_equip_delay_self)
	if(!..() || !ishuman(M))
		return FALSE
	if(M.mind && HAS_TRAIT(M.mind, TRAIT_CLOWN_MENTALITY))
		return TRUE
	else
		return FALSE

	//Old Prototype
/obj/item/clothing/head/helmet/space/hardsuit/ancient
	name = "prototype RIG hardsuit helmet"
	desc = "Ранний прототип шлема-скафандр RIG, предназначенный для быстрого перемещения по голове пользователя. Конструктивные ограничения шлема означают, что в нем нет встроенных камер, что ограничивает видимость для пользователя."
	icon_state = "hardsuit0-ancient"
	item_state = "anc_helm"
	armor_type = /datum/armor/ancient
	hardsuit_type = "ancient"
	resistance_flags = FIRE_PROOF

/obj/item/clothing/suit/space/hardsuit/ancient
	rig_superheavy_pull_slowdown = 1.5
	name = "prototype RIG hardsuit"
	desc = "Скафандр RIG с приводом от прототипа. Обеспечивает превосходную защиту от элементов космоса и при этом удобен для передвижения благодаря локомотивам с электроприводом, которые также помогают перевозить тяжелые раненые. Однако остается очень громоздким."
	icon_state = "hardsuit-ancient"
	item_state = "anc_hardsuit"
	tail_state = "atmos"
	armor_type = /datum/armor/ancient
	slowdown = 1
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ancient
	resistance_flags = FIRE_PROOF
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC
	var/footstep = 1
	var/mob/listeningTo

/obj/item/clothing/suit/space/hardsuit/ancient/mason
	rig_superheavy_pull_slowdown = 0.75
	rig_bulwark = TRUE
	name = "M.A.S.O.N RIG"
	desc = "Многофункциональный механизм интеграции сетевых ресурсов для тяжелых операций — это переносной танк, предназначенный для экстремальных экологических ситуаций. Усиленный каркас удерживает пользователя и помогает при спасении тяжелых грузов. Он чрезвычайно громоздкий, но рассчитан на все опасности, кроме самых атомарных. Специализированная броня на удивление слаба по сравнению с обычным вооружением. Слот экзо позволяет прикрепить к костюму большинство сумок для хранения."
	icon_state = "hardsuit-ancient"
	item_state = "anc_hardsuit"
	tail_state = "atmos"
	armor_type = /datum/armor/mason
	brc_mitigation_bonus = 5  // BLUEMOON ADD
	slowdown = 2
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/storage, /obj/item/construction/rcd, /obj/item/pipe_dispenser)
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ancient/mason
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	clothing_flags = STOPSPRESSUREDAMAGE | THICKMATERIAL | IMMUTABLE_SLOW
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/head/helmet/space/hardsuit/ancient/mason
	name = "M.A.S.O.N RIG helmet"
	desc = "Шлем M.A.S.O.N RIG дополняет остальную броню. Он оснащен очень большим мощным прожектором и надежной защитой от вспышки."
	icon_state = "hardsuit0-ancient"
	item_state = "anc_helm"
	armor_type = /datum/armor/mason
	hardsuit_type = "ancient"
	brightness_on = 16
	flash_protect = 5 //We will not be flash by bombs
	tint = 1
	var/obj/machinery/doppler_array/integrated/bomb_radar
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	clothing_flags = STOPSPRESSUREDAMAGE | THICKMATERIAL | BLOCK_GAS_SMOKE_EFFECT | ALLOWINTERNALS | SCAN_REAGENTS
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/head/helmet/space/hardsuit/ancient/mason/Initialize(mapload)
	. = ..()
	bomb_radar = new /obj/machinery/doppler_array/integrated(src)

/obj/item/clothing/head/helmet/space/hardsuit/ancient/mason/Destroy()
	QDEL_NULL(bomb_radar)
	return ..()

/obj/item/clothing/head/helmet/space/hardsuit/ancient/mason/equipped(mob/living/carbon/human/user, slot)
	..()
	if (slot == ITEM_SLOT_HEAD)
		var/datum/atom_hud/DHUD = GLOB.huds[DATA_HUD_DIAGNOSTIC_BASIC]
		DHUD.add_hud_to(user)
		ADD_TRAIT(user, TRAIT_TESLA_SHOCKIMMUNE, "mason_hardsuit")

/obj/item/clothing/head/helmet/space/hardsuit/ancient/mason/dropped(mob/living/carbon/human/user)
	..()
	if (HAS_TRAIT_FROM(user, TRAIT_TESLA_SHOCKIMMUNE, "mason_hardsuit"))
		var/datum/atom_hud/DHUD = GLOB.huds[DATA_HUD_DIAGNOSTIC_BASIC]
		DHUD.remove_hud_from(user)
		REMOVE_TRAIT(user, TRAIT_TESLA_SHOCKIMMUNE, "mason_hardsuit")

/obj/item/clothing/suit/space/hardsuit/ancient/proc/on_mob_move()
	var/mob/living/carbon/human/H = loc
	if(!istype(H) || H.wear_suit != src)
		return
	if(footstep > 1)
		playsound(src, 'sound/effects/servostep.ogg', 100, 1)
		footstep = 0
	else
		footstep++

/obj/item/clothing/suit/space/hardsuit/ancient/equipped(mob/user, slot)
	. = ..()
	if(slot != ITEM_SLOT_OCLOTHING)
		if(listeningTo)
			UnregisterSignal(listeningTo, COMSIG_MOVABLE_MOVED)
		return
	if(listeningTo == user)
		return
	if(listeningTo)
		UnregisterSignal(listeningTo, COMSIG_MOVABLE_MOVED)
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(on_mob_move))
	listeningTo = user

/obj/item/clothing/suit/space/hardsuit/ancient/dropped(mob/user)
	. = ..()
	if(listeningTo)
		UnregisterSignal(listeningTo, COMSIG_MOVABLE_MOVED)

/obj/item/clothing/suit/space/hardsuit/ancient/Destroy()
	listeningTo = null
	return ..()

/obj/item/clothing/head/helmet/space/hardsuit/soviet
	name = "soviet hardhelmet"
	desc = "Создано с гордостью пролетариата. Мстительный взгляд забрала искореняет всех фашистов и капиталистов."
	item_state = "rig0-soviet"
	hardsuit_type = "soviet"
	icon_state = "rig0-soviet"
	armor_type = /datum/armor/hardsuit_soviet
	mutantrace_variation = STYLE_MUZZLE

/obj/item/clothing/suit/space/hardsuit/soviet
	name = "soviet hardsuit"
	desc = "Создано с гордостью пролетариата. Последнее, что видит враг, — это нижняя часть ботинка этой брони."
	item_state = "rig-soviet"
	icon_state = "rig-soviet"
	tail_state = "syndicate-blood" // Этот костюм вообще не используется на самом деле в игре, ну да ладно
	slowdown = 0.25
	armor_type = /datum/armor/hardsuit_soviet
	brc_mitigation_bonus = 10  // BLUEMOON ADD
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/soviet
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC

/obj/item/clothing/suit/space/hardsuit/soviet/Initialize(mapload)
	. = ..()
	allowed = GLOB.security_hardsuit_allowed

/////////////SHIELDED//////////////////////////////////

/obj/item/clothing/suit/space/hardsuit/shielded
	name = "shielded hardsuit"
	desc = "Скафандр со встроенной энергетической защитой. Быстро перезаряжается, когда не находится под огнем."
	icon_state = "hardsuit-hos"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/security/hos
	allowed = null
	armor_type = /datum/armor/shielded_suit
	brc_mitigation_bonus = 5  // BLUEMOON ADD
	resistance_flags = FIRE_PROOF | ACID_PROOF
	var/max_charges = 3 //How many charges total the shielding has
	var/current_charges //if null, will default to max_chargs
	var/recharge_delay = 200 //How long after we've been shot before we can start recharging. 20 seconds here
	var/recharge_rate = 1 //How quickly the shield recharges once it starts charging
	var/shield_state = "shield-old"

/obj/item/clothing/suit/space/hardsuit/shielded/Initialize(mapload)
	. = ..()
	if(!allowed)
		allowed = GLOB.advanced_hardsuit_allowed

/obj/item/clothing/suit/space/hardsuit/shielded/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/shielded, current_charges, max_charges, recharge_delay, recharge_rate, ITEM_SLOT_OCLOTHING, shield_state)

/obj/item/clothing/head/helmet/space/hardsuit/shielded
	resistance_flags = FIRE_PROOF | ACID_PROOF

///////////////Capture the Flag////////////////////

/obj/item/clothing/suit/space/hardsuit/shielded/ctf
	name = "white shielded hardsuit"
	desc = "Стандартный скафандр для игры в захвате флага."
	icon_state = "ert_medical"
	item_state = "ert_medical"
	tail_state = "ert_medical"
	hardsuit_type = "ert_gmedical"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/shielded/ctf
	brc_mitigation_bonus = 10  // BLUEMOON ADD
	slowdown = 0
	max_charges = 5

/obj/item/clothing/suit/space/hardsuit/shielded/ctf/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CAPTURE_THE_FLAG_TRAIT)

/obj/item/clothing/suit/space/hardsuit/shielded/ctf/red
	name = "red shielded hardsuit"
	icon_state = "ert_security"
	item_state = "ert_security"
	tail_state = "ert-alert"
	hardsuit_type = "ert_gsecurity"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/shielded/ctf/red
	shield_state = "shield-red"

/obj/item/clothing/suit/space/hardsuit/shielded/ctf/blue
	name = "blue shielded hardsuit"
	desc = "Стандартный скафандр для игры в захвате флага."
	icon_state = "ert_command"
	item_state = "ert_command"
	tail_state = "ert-alert"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/shielded/ctf/blue

/obj/item/clothing/head/helmet/space/hardsuit/shielded/ctf
	name = "shielded hardsuit helmet"
	desc = "Стандартный шлем скафандр для игры в захват флага."
	icon_state = "hardsuit0-ert_medical"
	item_state = "hardsuit0-ert_medical"
	hardsuit_type = "ert_medical"

/obj/item/clothing/head/helmet/space/hardsuit/shielded/ctf/red
	icon_state = "hardsuit0-ert_security"
	item_state = "hardsuit0-ert_security"
	hardsuit_type = "ert_security"

/obj/item/clothing/head/helmet/space/hardsuit/shielded/ctf/blue
	name = "shielded hardsuit helmet"
	desc = "Стандартный шлем скафандр для игры в захват флага."
	icon_state = "hardsuit0-ert_commander"
	item_state = "hardsuit0-ert_commander"
	hardsuit_type = "ert_commander"

//////Syndicate Version

/obj/item/clothing/suit/space/hardsuit/shielded/syndi
	name = "blood-red hardsuit"
	desc = "Усовершенствованный скафандр со встроенной энергетической защитой."
	icon_state = "hardsuit1-syndi"
	item_state = "syndie_hardsuit"
	tail_state = "syndicate-blood"
	hardsuit_type = "syndi"
	armor_type = /datum/armor/hardsuit_syndi
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	allowed = list(/obj/item/gun, /obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/melee/transforming/energy/sword/saber, /obj/item/restraints/handcuffs, /obj/item/tank/internals)
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/shielded/syndi
	slowdown = 0
	max_charges = 4
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC

/obj/item/clothing/suit/space/hardsuit/shielded/syndi/Initialize(mapload)
	jetpack = new /obj/item/tank/jetpack/suit(src)
	. = ..()

/obj/item/clothing/head/helmet/space/hardsuit/shielded/syndi
	name = "blood-red hardsuit helmet"
	desc = "Усовершенствованный шлем-скафандр со встроенной энергетической защитой."
	icon_state = "hardsuit1-syndi"
	item_state = "syndie_helm"
	hardsuit_type = "syndi"
	armor_type = /datum/armor/hardsuit_syndi

///SWAT version
/obj/item/clothing/suit/space/hardsuit/shielded/swat
	name = "death commando spacesuit"
	desc = "Усовершенствованный скафандр, излюбленный коммандос для использования в специальных операциях."
	icon_state = "deathsquad"
	item_state = "swat_suit"
	tail_state = "deathsquad"
	hardsuit_type = "syndi"
	max_charges = 4
	recharge_delay = 15
	armor_type = /datum/armor/deathsquad_and_officer
	brc_mitigation_bonus = 25  // BLUEMOON ADD
	strip_delay = 130
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/shielded/swat
	dog_fashion = /datum/dog_fashion/back/deathsquad

/obj/item/clothing/head/helmet/space/hardsuit/shielded/swat
	name = "death commando helmet"
	desc = "Тактический шлем со встроенной энергетической защитой."
	icon_state = "deathsquad"
	item_state = "deathsquad"
	hardsuit_type = "syndi"
	armor_type = /datum/armor/deathsquad_and_officer
	strip_delay = 130
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	actions_types = list()

/*
			CYDONIAN ARMOR THAT IS RGB AND STUFF WOOOOOOOOOO
*/

/obj/item/clothing/head/helmet/space/hardsuit/lavaknight
	name = "cydonian helmet"
	desc = "Шлем, разработанный с учетом как формы, так и функций, защищает пользователя от физических травм и опасных условий, а также имеет полихромные световые полосы."
	icon_state = "hardsuit0-knight_cydonia"
	item_state = "knight_yellow"
	hardsuit_type = "knight_cydonia"
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | LAVA_PROOF
	heat_protection = HEAD
	armor_type = /datum/armor/lavaknight
	brightness_on = 7
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/resonator, /obj/item/mining_scanner, /obj/item/t_scanner/adv_mining_scanner, /obj/item/gun/energy/kinetic_accelerator)
	var/energy_color = "#35FFF0"
	var/obj/item/clothing/suit/space/hardsuit/lavaknight/linkedsuit = null
	mutantrace_variation = STYLE_MUZZLE

/obj/item/clothing/head/helmet/space/hardsuit/lavaknight/Initialize(mapload)
	. = ..()
	if(istype(loc, /obj/item/clothing/suit/space/hardsuit/lavaknight))
		var/obj/item/clothing/suit/space/hardsuit/lavaknight/S = loc
		energy_color = S.energy_color
	update_icon()

/obj/item/clothing/head/helmet/space/hardsuit/lavaknight/attack_self(mob/user)
	on = !on

	if(on)
		set_light(brightness_on)
	else
		set_light(0)
	for(var/X in actions)
		var/datum/action/A = X
		A.UpdateButtons()

/obj/item/clothing/head/helmet/space/hardsuit/lavaknight/update_overlays()
	. = ..()
	. += mutable_appearance(icon, "knight_cydonia_overlay", color = energy_color)

/obj/item/clothing/head/helmet/space/hardsuit/lavaknight/worn_overlays(isinhands = FALSE, icon_file, used_state, style_flags = NONE)
	. = ..()
	if(!isinhands)
		var/mutable_appearance/energy_overlay = mutable_appearance(icon_file, "knight_cydonia_overlay", EMISSIVE_LAYER)
		SET_PLANE_EXPLICIT(energy_overlay, EMISSIVE_PLANE, src)
		energy_overlay.color = energy_color
		. += energy_overlay

/obj/item/clothing/suit/space/hardsuit/lavaknight
	icon_state = "knight_cydonia"
	name = "cydonian armor"
	desc = "Костюм, разработанный с учетом как формы, так и функций, защищает пользователя от физических травм и опасных условий, а также имеет полихромные световые полосы."
	item_state = "swat_suit"
	tail_state = "syndicate-winter"
	slowdown = 0.25
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | LAVA_PROOF
	armor_type = /datum/armor/lavaknight
	brc_mitigation_bonus = 5  // BLUEMOON ADD
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/storage/bag/ore, /obj/item/pickaxe)
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/lavaknight
	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	var/energy_color = "#35FFF0"

/obj/item/clothing/suit/space/hardsuit/lavaknight/Initialize(mapload)
	. = ..()
	light_color = energy_color
	set_light(1)
	update_icon()

/obj/item/clothing/suit/space/hardsuit/lavaknight/update_overlays()
	. = ..()
	. += mutable_appearance(icon, "knight_cydonia_overlay", color = energy_color)

/obj/item/clothing/suit/space/hardsuit/lavaknight/worn_overlays(isinhands = FALSE, icon_file, used_state, style_flags = NONE)
	. = ..()
	if(!isinhands)
		var/mutable_appearance/energy_overlay = mutable_appearance(icon_file, "knight_cydonia_overlay", EMISSIVE_LAYER)
		SET_PLANE_EXPLICIT(energy_overlay, EMISSIVE_PLANE, src)
		energy_overlay.color = energy_color
		. += energy_overlay

/obj/item/clothing/suit/space/hardsuit/lavaknight/AltClick(mob/living/user)
	. = ..()
	if(!in_range(src, user) || !istype(user))
		return
	if(user.incapacitated())
		to_chat(user, "<span class='warning'>You can't do that right now!</span>")
		return TRUE

	if(alert("Are you sure you want to recolor your armor stripes?", "Confirm Repaint", "Yes", "No") == "Yes")
		var/energy_color_input = tgui_input_color(usr,"","Choose Energy Color",energy_color)
		if(energy_color_input)
			energy_color = sanitize_hexcolor(energy_color_input, desired_format=6, include_crunch=1)
			user.update_inv_wear_suit()
			if(helmet)
				var/obj/item/clothing/head/helmet/space/hardsuit/lavaknight/H = helmet
				H.energy_color = energy_color
				user.update_inv_head()
				H.update_icon()
			update_icon()
			user.update_inv_wear_suit()
			light_color = energy_color
			update_light()
	return TRUE

/obj/item/clothing/suit/space/hardsuit/lavaknight/examine(mob/user)
	. = ..()
	. += "<span class='notice'>Alt-click to recolor it.</span>"

// Косметический Hardlight герметизированных RIG и CBRN/MOPP.
// Защита, скорость, давление, температура, покрытие и урон не меняются.
GLOBAL_LIST_INIT(rig_hardlight_options, list(
	"ears" = "Уши",
	"snout" = "Морда",
	"tail" = "Хвост",
	"taur" = "Тело тавра",
	"horns" = "Рога",
	"insect_wings" = "Крылья насекомого",
	"insect_fluff" = "Пушок насекомого",
	"deco_wings" = "Декоративные крылья",
	"ipc_antenna" = "Антенна КПБ",
	"xenodorsal" = "Спинные отростки ксеноморфа",
	"spines" = "Шипы",
	"breasts" = "Грудь",
	"penis" = "Пенис",
	"testicles" = "Яички",
	"vagina" = "Вагина",
	"butt" = "Ягодицы",
	"belly" = "Живот",
	"hair" = "Волосы",
	BODY_ZONE_HEAD = "Голова",
	BODY_ZONE_CHEST = "Туловище",
	BODY_ZONE_L_ARM = "Левая рука",
	BODY_ZONE_R_ARM = "Правая рука",
	BODY_ZONE_L_LEG = "Левая нога",
	BODY_ZONE_R_LEG = "Правая нога",
))

// Обходим ui_action_click: кнопка Hardlight не должна переключать шлем.
/datum/action/item_action/clothing_hardlight_action/Trigger(trigger_flags)
	if(!IsAvailable())
		return FALSE
	if(SEND_SIGNAL(src, COMSIG_ACTION_TRIGGER, target, owner) & COMPONENT_ACTION_BLOCK_TRIGGER)
		return FALSE
	return TRUE

/datum/action/item_action/rig_hardlight
	parent_type = /datum/action/item_action/clothing_hardlight_action
	name = "Activate Hardlight field"
	desc = "ЛКМ — выбор частей тела, ПКМ — все проекции или отключение. Работает только при надетом родном шлеме."
	icon_icon = 'modular_bluemoon/icons/mob/actions/mod_radial.dmi'
	button_icon_state = "open"
	var/list/selected_layers = list()
	var/datum/overlay_effect/hardlight_effect
	var/obj/item/clothing/head/watched_helmet
	var/datum/mod_hardlight_editor/editor
	var/head_confirmed = FALSE
	var/session_serial = 0
	// У каждого экземпляра костюма свой выбор для каждого игрока, включая пустой список.
	var/list/layers_by_wearer

/datum/action/item_action/rig_hardlight/New(Target)
	. = ..()
	hardlight_effect = new /datum/overlay_effect/mod_effect
	hardlight_effect.apply_color("#1ad1ff")

/datum/action/item_action/rig_hardlight/proc/get_native_head()
	if(istype(target, /obj/item/clothing/suit/space/hardsuit))
		var/obj/item/clothing/suit/space/hardsuit/rig = target
		return rig.helmet
	if(istype(target, /obj/item/clothing/suit/hooded/cbrn))
		var/obj/item/clothing/suit/hooded/cbrn/suit = target
		return suit.hood

/datum/action/item_action/rig_hardlight/proc/get_wearer()
	var/obj/item/clothing/suit/suit = target
	if(QDELETED(suit) || !ishuman(owner) || QDELETED(owner))
		return null
	var/mob/living/carbon/human/human = owner
	if(suit.loc == human && human.wear_suit == suit)
		return human

/datum/action/item_action/rig_hardlight/proc/get_sealed_wearer()
	var/mob/living/carbon/human/human = get_wearer()
	if(!human || !head_confirmed || QDELETED(watched_helmet))
		return null
	if(human.head == watched_helmet && watched_helmet.loc == human && watched_helmet == get_native_head())
		return human

/datum/action/item_action/rig_hardlight/IsAvailable(silent = FALSE)
	return !!get_sealed_wearer() && ..()

/// Обновляем обе кнопки при изменении герметизации.
/datum/action/item_action/rig_hardlight/proc/update_hardlight_buttons()
	UpdateButtons(status_only = TRUE)
	var/obj/item/clothing/suit/suit = target
	if(!QDELETED(suit))
		var/datum/action/item_action/rig_hardlight_style/style = locate(/datum/action/item_action/rig_hardlight_style) in suit.actions
		if(!QDELETED(style) && style.owner == owner)
			style.UpdateButtons(status_only = TRUE)

/datum/action/item_action/rig_hardlight/proc/watch_head(obj/item/clothing/head/new_head)
	if(watched_helmet == new_head)
		return
	if(watched_helmet)
		UnregisterSignal(watched_helmet, list(COMSIG_ITEM_EQUIPPED, COMSIG_ITEM_DROPPED, COMSIG_MOVABLE_MOVED, COMSIG_PARENT_QDELETING))
	watched_helmet = null
	if(QDELETED(new_head))
		return
	watched_helmet = new_head
	RegisterSignal(new_head, COMSIG_ITEM_EQUIPPED, PROC_REF(on_helmet_equipped))
	RegisterSignal(new_head, COMSIG_ITEM_DROPPED, PROC_REF(on_helmet_removed))
	RegisterSignal(new_head, COMSIG_MOVABLE_MOVED, PROC_REF(on_helmet_moved))
	RegisterSignal(new_head, COMSIG_PARENT_QDELETING, PROC_REF(on_helmet_deleted))

/datum/action/item_action/rig_hardlight/Grant(mob/user)
	var/obj/item/clothing/suit/suit = target
	if(!ishuman(user) || QDELETED(suit) || QDELETED(user))
		return
	var/mob/living/carbon/human/human = user
	if(human.wear_suit != suit || suit.loc != human)
		return
	if(owner == user)
		return
	. = ..()
	select_wearer_layers(human.client?.player_details || human, human.client?.prefs?.rig_hardlight_layers)
	RegisterSignal(human, COMSIG_MOB_CLIENT_LOGIN, PROC_REF(on_wearer_login))
	RegisterSignal(suit, COMSIG_MOVABLE_MOVED, PROC_REF(on_suit_moved))
	RegisterSignal(suit, COMSIG_SUIT_MADE_HELMET, PROC_REF(on_head_created))
	RegisterSignal(suit, COMSIG_ITEM_EQUIPPED, PROC_REF(on_suit_equipped))
	watch_head(get_native_head())
	head_confirmed = !QDELETED(watched_helmet) && human.head == watched_helmet && watched_helmet.loc == human
	refresh_hardlight(refresh_tail = TRUE)

// player_details сохраняется при переподключении. Для мобов без клиента используем само тело.
/datum/action/item_action/rig_hardlight/proc/select_wearer_layers(datum/identity, list/default_layers)
	var/datum/weakref/wearer_key = WEAKREF(identity)
	LAZYINITLIST(layers_by_wearer)
	if(!(wearer_key in layers_by_wearer))
		layers_by_wearer[wearer_key] = default_layers?.Copy() || list()
	selected_layers = layers_by_wearer[wearer_key]

// Экипировка может быть выдана до входа игрока в тело.
/datum/action/item_action/rig_hardlight/proc/on_wearer_login(mob/living/carbon/human/human, client/player)
	SIGNAL_HANDLER
	if(get_wearer() != human || !player || human.client != player)
		return
	session_serial++
	QDEL_NULL(editor)
	select_wearer_layers(player.player_details || human, player.prefs?.rig_hardlight_layers)
	refresh_hardlight()

/datum/action/item_action/rig_hardlight/proc/unseal()
	var/refresh_tail = head_confirmed && istype(target, /obj/item/clothing/suit/space/hardsuit)
	head_confirmed = FALSE
	session_serial++
	QDEL_NULL(editor)
	if(ishuman(owner))
		var/mob/living/carbon/human/human = owner
		human.clear_rig_hardlight(hardlight_effect, refresh_tail = refresh_tail)
	update_hardlight_buttons()

/datum/action/item_action/rig_hardlight/Remove(mob/user)
	if(owner && owner == user)
		UnregisterSignal(user, COMSIG_MOB_CLIENT_LOGIN)
		unseal()
		if(target)
			UnregisterSignal(target, list(COMSIG_MOVABLE_MOVED, COMSIG_SUIT_MADE_HELMET, COMSIG_ITEM_EQUIPPED))
		watch_head(null)
	return ..()

/datum/action/item_action/rig_hardlight/Destroy()
	if(owner)
		Remove(owner)
	watch_head(null)
	QDEL_NULL(editor)
	QDEL_NULL(hardlight_effect)
	selected_layers = null
	layers_by_wearer = null
	return ..()

/datum/action/item_action/rig_hardlight/proc/detach_from_wearer()
	if(!owner)
		return
	var/obj/item/clothing/suit/suit = target
	if(!QDELETED(suit))
		var/datum/action/item_action/rig_hardlight_style/style = locate(/datum/action/item_action/rig_hardlight_style) in suit.actions
		if(style && style.owner == owner)
			style.Remove(owner)
	Remove(owner)

/datum/action/item_action/rig_hardlight/proc/on_suit_moved(datum/source)
	SIGNAL_HANDLER
	if(owner && !get_wearer())
		detach_from_wearer()

/datum/action/item_action/rig_hardlight/proc/on_suit_equipped(datum/source, mob/user, slot)
	SIGNAL_HANDLER
	if(owner && (user != owner || slot != ITEM_SLOT_OCLOTHING || !get_wearer()))
		detach_from_wearer()

/datum/action/item_action/rig_hardlight/proc/on_head_created(datum/source, obj/item/clothing/head/new_head)
	SIGNAL_HANDLER
	// MakeHelmet отправляет сигнал до присваивания suit.helmet/hood. Здесь не активируем поле.
	unseal()
	watch_head(new_head)

/datum/action/item_action/rig_hardlight/proc/on_helmet_equipped(datum/source, mob/user, slot)
	SIGNAL_HANDLER
	if(source != watched_helmet || slot != ITEM_SLOT_HEAD || user != owner)
		unseal()
		return
	// Human.equip_to_slot присваивает human.head до вызова item.equipped.
	head_confirmed = TRUE
	if(!get_sealed_wearer())
		unseal()
		return
	refresh_hardlight(refresh_tail = TRUE)

/datum/action/item_action/rig_hardlight/proc/on_helmet_removed(datum/source)
	SIGNAL_HANDLER
	// Очищаем поле даже при принудительном снятии, пока старый слот ещё заполнен.
	unseal()

/datum/action/item_action/rig_hardlight/proc/on_helmet_moved(datum/source)
	SIGNAL_HANDLER
	// Перемещение само по себе не герметизирует ранее снятый шлем.
	if(head_confirmed && !get_sealed_wearer())
		unseal()

/datum/action/item_action/rig_hardlight/proc/on_helmet_deleted(datum/source)
	SIGNAL_HANDLER
	unseal()
	watch_head(null)

/datum/action/item_action/rig_hardlight/proc/refresh_hardlight(refresh_tail = FALSE)
	refresh_tail = refresh_tail && istype(target, /obj/item/clothing/suit/space/hardsuit)
	update_hardlight_buttons()
	var/mob/living/carbon/human/human = get_sealed_wearer()
	if(!human || QDELETED(hardlight_effect))
		if(ishuman(owner))
			var/mob/living/carbon/human/old_wearer = owner
			old_wearer.clear_rig_hardlight(hardlight_effect, refresh_tail = refresh_tail)
		return
	if(!length(selected_layers))
		human.clear_rig_hardlight(hardlight_effect, refresh_tail = refresh_tail)
		return
	human.set_rig_hardlight(selected_layers, hardlight_effect, refresh_tail = refresh_tail)

/datum/action/item_action/rig_hardlight/proc/set_hardlight_style(new_color, effect_type)
	if(!get_sealed_wearer() || QDELETED(hardlight_effect) || !valid_mod_hardlight_style(new_color, effect_type))
		return FALSE
	if(hardlight_effect.type == effect_type && hardlight_effect.color == new_color)
		return TRUE
	var/datum/overlay_effect/old_effect = hardlight_effect
	hardlight_effect = new effect_type()
	hardlight_effect.apply_color(new_color)
	refresh_hardlight()
	qdel(old_effect)
	return TRUE

/datum/action/item_action/rig_hardlight/proc/get_radial_menu_choices(mob/living/carbon/human/human)
	var/list/choices = list()
	for(var/key in GLOB.rig_hardlight_options)
		if(key == "hair" || (key in GLOB.body_hardlight_layers))
			continue
		var/state = (key == "insect_wings" || key == "insect_fluff") ? "some_wings" : key
		choices[key] = new /image(icon_icon, state)
	var/image/hair_preview = image(null)
	hair_preview.overlays = human.get_hardlight_hair_overlays()
	choices["hair"] = hair_preview
	for(var/obj/item/bodypart/part as anything in human.bodyparts)
		var/image/preview = image(null)
		preview.overlays = part.get_limb_icon()
		choices[part.body_zone] = preview
	return choices


/datum/action/item_action/rig_hardlight/Trigger(trigger_flags)
	var/mob/living/carbon/human/human = get_sealed_wearer()
	if(!human || !..() || QDELETED(src) || get_sealed_wearer() != human)
		return FALSE
	var/list/choices = get_radial_menu_choices(human)
	if(CHECK_BITFIELD(trigger_flags, TRIGGER_RIGHT_CLICK))
		QDEL_NULL(editor)
		if(length(selected_layers))
			selected_layers.Cut()
		else
			for(var/key in choices)
				selected_layers += key
		refresh_hardlight()
		return TRUE
	var/open_serial = session_serial
	var/choice = show_radial_menu(human, human, choices)
	if(!choice || QDELETED(src) || session_serial != open_serial || get_sealed_wearer() != human || !IsAvailable() || !(choice in choices))
		return FALSE
	QDEL_NULL(editor)
	if(choice in selected_layers)
		selected_layers -= choice
	else
		selected_layers += choice
	refresh_hardlight()
	return TRUE

/datum/action/item_action/rig_hardlight_style
	parent_type = /datum/action/item_action/clothing_hardlight_action
	name = "Choice hardlight color"
	desc = "Настройка цвета и эффекта Hardlight с предпросмотром."
	icon_icon = 'modular_bluemoon/icons/mob/actions/mod_radial.dmi'
	button_icon_state = "color"

/datum/action/item_action/rig_hardlight_style/Grant(mob/user)
	var/obj/item/clothing/suit/suit = target
	if(!ishuman(user) || QDELETED(suit) || QDELETED(user))
		return
	var/mob/living/carbon/human/human = user
	if(human.wear_suit != suit || suit.loc != human)
		return
	return ..()

/datum/action/item_action/rig_hardlight_style/IsAvailable(silent = FALSE)
	var/obj/item/clothing/suit/suit = target
	if(QDELETED(suit) || !owner)
		return FALSE
	var/datum/action/item_action/rig_hardlight/field = locate(/datum/action/item_action/rig_hardlight) in suit.actions
	return !QDELETED(field) && field.get_sealed_wearer() == owner && ..()

/datum/action/item_action/rig_hardlight_style/Trigger(trigger_flags)
	var/obj/item/clothing/suit/suit = target
	if(QDELETED(suit) || !IsAvailable())
		return FALSE
	var/datum/action/item_action/rig_hardlight/field = locate(/datum/action/item_action/rig_hardlight) in suit.actions
	if(QDELETED(field) || !field.get_sealed_wearer() || field.get_sealed_wearer() != owner || !..() || QDELETED(src) || QDELETED(field) || field.get_sealed_wearer() != owner)
		return FALSE
	if(!field.editor)
		field.editor = new /datum/mod_hardlight_editor(field)
	field.editor.ui_interact(owner)
	return TRUE
