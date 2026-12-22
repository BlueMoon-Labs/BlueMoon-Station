/obj/item/clothing/glasses/hud
	name = "HUD"
	desc = "Проекционный дисплей, предоставляющий важную информацию (почти) в реальном времени."
	flags_1 = null //doesn't protect eyes because it's a monocle, duh
	var/hud_type = null
	///Used for topic calls. Just because you have a HUD display doesn't mean you should be able to interact with stuff.
	var/hud_trait = null
	/// Tracks whether this item actually granted a HUD (i.e. was worn in the eyes slot). Prevents spurious remove_hud_from when held in hands.
	var/hud_granted = FALSE

	var/datum/component/neural_interface/interface
	var/list/monitors = list()
	var/interface_source = "HUD GLASSES"

/obj/item/clothing/glasses/hud/CheckParts(list/parts_list)
	. = ..()
	if(vision_correction)
		return
	for(var/obj/item/clothing/glasses/G in parts_list)
		if(G.vision_correction)
			vision_correction = TRUE
			name = "prescription [name]"
			desc += " Они были сделаны с использованием некоторой формы очков, корректирующих зрение, что позволяет им изначально корректировать некоторые недостатки зрения."
			return

/obj/item/clothing/glasses/hud/equipped(mob/living/carbon/human/user, slot)
	..()
	if(hud_type && slot == ITEM_SLOT_EYES)
		interface = user.LoadComponent(/datum/component/neural_interface)
		//компонент общий на моба и самоудаляется, когда пустеет его список
		//источников - без сигнала вар вечно держал бы мёртвый компонент
		RegisterSignal(interface, COMSIG_PARENT_QDELETING, PROC_REF(on_interface_qdel), override = TRUE)
		interface.AddSource(interface_source)
		if(monitors?.len)
			interface.add_monitors_by_types(interface_source, monitors)
		var/datum/atom_hud/H = GLOB.huds[hud_type]
		H.add_hud_to(user)
		hud_granted = TRUE

/obj/item/clothing/glasses/hud/dropped(mob/living/carbon/human/user)
	..()
	if(hud_type && istype(user) && hud_granted)
		clear_neural_interface()
		hud_granted = FALSE
		var/datum/atom_hud/H = GLOB.huds[hud_type]
		H.remove_hud_from(user)

/obj/item/clothing/glasses/hud/Destroy()
	clear_neural_interface()
	return ..()

/obj/item/clothing/glasses/hud/proc/clear_neural_interface()
	var/datum/component/neural_interface/old_interface = interface
	interface = null
	if(!old_interface)
		return
	UnregisterSignal(old_interface, COMSIG_PARENT_QDELETING)
	if(!QDELETED(old_interface))
		old_interface.RemoveSource(interface_source)

/obj/item/clothing/glasses/hud/proc/on_interface_qdel(datum/source)
	SIGNAL_HANDLER
	interface = null

/obj/item/clothing/glasses/hud/emp_act(severity)
	. = ..()
	if(obj_flags & EMAGGED || . & EMP_PROTECT_SELF)
		return
	obj_flags |= EMAGGED
	desc = "[desc] Дисплей слегка мерцает."

/obj/item/clothing/glasses/hud/emag_act(mob/user)
	. = ..()
	if(obj_flags & EMAGGED)
		return
	log_admin("[key_name(usr)] emagged [src] at [AREACOORD(src)]")
	obj_flags |= EMAGGED
	to_chat(user, "<span class='warning'>PZZTTPFFFT</span>")
	desc = "[desc] Дисплей слегка мерцает."
	return TRUE

////////////
//Med Huds//
////////////

/obj/item/clothing/glasses/hud/health
	name = "health scanner HUD"
	desc = "Интерфейсный сканер, сканирующий живых существ в зоне видимости и предоставляющий точные данные об их состоянии здоровья."
	icon_state = "healthhud"
	hud_type = DATA_HUD_MEDICAL_ADVANCED
	glass_colour_type = /datum/client_colour/glass_colour/lightblue
	glasses_type = "med"
	monitors = list(
		/datum/neural_monitor/health_scan,
		/datum/neural_monitor/health,
		/datum/neural_monitor/wound
	)

/obj/item/clothing/glasses/hud/health/prescription/Initialize(mapload)
	. = ..()
	prescribe()

/obj/item/clothing/glasses/hud/health/night
	name = "night vision health scanner HUD"
	desc = "Продвинутые медицинские интерфейсные сканеры, позволяющие медперсоналу искать пациентов в полной темноте."
	icon_state = "healthhudnight"
	item_state = "glasses"
	darkness_view = 8
	flash_protect = -2
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE
	color_cutoffs = list(20, 20, 45)
	glass_colour_type = /datum/client_colour/glass_colour/green
	actions_types = list(/datum/action/item_action/toggle_nv)
	/// Эта переменная определяет, будет ли меняться спрайт, если очки умеют переключаться. Каким-нибудь /obj/item/clothing/glasses/hud/health/night/cultblind нужен FALSE
	var/is_togglable = TRUE

/obj/item/clothing/glasses/hud/health/night/update_icon_state()
	. = ..()
	if(is_togglable)
		icon_state = length(color_cutoffs) ? initial(icon_state) : "hudnight_off"

/obj/item/clothing/glasses/hud/health/night/syndicate
	name = "combat night vision health scanner HUD"
	desc = "Продвинутые, экранированные медицинские интерфейсные сканеры, позволяющие солдатам оценить степень перекормленности их сослуживцев свинцом, в условиях полной темноты."
	icon_state = "combat_healthhudnight"
	flash_protect = 1
	vision_correction = 1

/obj/item/clothing/glasses/hud/health/night/syndicate/update_icon_state()
	. = ..()
	icon_state = length(color_cutoffs) ? initial(icon_state) : "combat_night_off"

/obj/item/clothing/glasses/hud/health/sunglasses
	name = "medical HUDSunglasses"
	desc = "Солнцезащитные очки со встроенным медицинским интерфейсом."
	icon_state = "sunhudmed"
	darkness_view = 1
	flash_protect = 1
	tint = 1
	glass_colour_type = /datum/client_colour/glass_colour/blue

/obj/item/clothing/glasses/hud/health/sunglasses/prescription/Initialize(mapload)
	. = ..()
	prescribe()

///////////////////
//Diagnostic Huds//
///////////////////

/obj/item/clothing/glasses/hud/diagnostic
	name = "diagnostic HUD"
	desc = "Интерфейсный сканер, сканирующий целостность и статус различной робототехники и экзокостюмов."
	icon_state = "diagnostichud"
	hud_type = DATA_HUD_DIAGNOSTIC_BASIC
	glass_colour_type = /datum/client_colour/glass_colour/lightorange
	glasses_type = "robo"
	monitors = list(
		/datum/neural_monitor/cyborg_scan,
		/datum/neural_monitor/nanite
	)

/obj/item/clothing/glasses/hud/diagnostic/sunglasses
	name = "diagnostic HUDSunglasses"
	desc = "Солнцезащитные очки со встроенным диагностическим сканером."
	icon_state = "sunhuddiag"
	item_state = "glasses"
	darkness_view = 1
	flash_protect = 1
	tint = 1

/obj/item/clothing/glasses/hud/diagnostic/prescription/Initialize(mapload)
	. = ..()
	prescribe()

/obj/item/clothing/glasses/hud/diagnostic/sunglasses/prescription/Initialize(mapload)
	. = ..()
	prescribe()

/obj/item/clothing/glasses/hud/diagnostic/night
	name = "night vision diagnostic HUD"
	desc = "Робототехнические диагностические сканеры со встроенными усилителями света."
	icon_state = "diagnostichudnight"
	item_state = "glasses"
	darkness_view = 8
	flash_protect = -2
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE
	color_cutoffs = list(25, 15, 5)
	glass_colour_type = /datum/client_colour/glass_colour/green
	actions_types = list(/datum/action/item_action/toggle_nv)

/obj/item/clothing/glasses/hud/diagnostic/night/update_icon_state()
	. = ..()
	icon_state = length(color_cutoffs) ? initial(icon_state) : "hudnight_off"

////////////
//Sec Huds//
////////////

/obj/item/clothing/glasses/hud/security
	name = "security HUD"
	desc = "Интерфейсный сканер, сканирующий живых существ в зоне видимости и предоставляющий точные данные об их ID и записях базы данных службы безопасности."
	icon_state = "securityhud"
	hud_type = DATA_HUD_SECURITY_ADVANCED
	glass_colour_type = /datum/client_colour/glass_colour/red
	glasses_type = "sec"

/obj/item/clothing/glasses/hud/security/prescription/Initialize(mapload)
	. = ..()
	prescribe()

/obj/item/clothing/glasses/hud/security/chameleon
	name = "chameleon security HUD"
	desc = "Спёртый сканер службы безопасности со встроенной хамелеоной технологией Синдиката. Имеет экранирование от вспышек."
	flash_protect = 1

	// Yes this code is the same as normal chameleon glasses, but we don't
	// have multiple inheritance, okay?
	var/datum/action/item_action/chameleon/change/chameleon_action

/obj/item/clothing/glasses/hud/security/chameleon/New()
	..()
	chameleon_action = new(src)
	chameleon_action.chameleon_type = /obj/item/clothing/glasses
	chameleon_action.chameleon_name = "Glasses"
	chameleon_action.chameleon_blacklist = typecacheof(/obj/item/clothing/glasses/changeling, only_root_path = TRUE)
	chameleon_action.initialize_disguises()

/obj/item/clothing/glasses/hud/security/chameleon/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	chameleon_action.emp_randomise()

/obj/item/clothing/glasses/hud/security/sunglasses
	name = "security HUDSunglasses"
	desc = "Солнцезащитные очки с интерфейсом службы безопасности."
	icon_state = "sunhudsec"
	darkness_view = 1
	flash_protect = 1
	tint = 1
	glass_colour_type = /datum/client_colour/glass_colour/darkred

/obj/item/clothing/glasses/hud/security/securitygoggles
	name = "security HUD Goggles"
	desc = "Будь на стиле! Кому нужны солнцезащитные очки, когда есть это!?"
	icon_state = "secgoggles-g"
	item_state = "secgoggles-g"

	can_toggle = TRUE
	actions_types = list(/datum/action/item_action/toggle)

	flash_protect = 1
	tint = 1

	flags_cover = GLASSESCOVERSEYES
	visor_flags_inv = HIDEEYES

	hud_type = null

/obj/item/clothing/glasses/hud/security/securitygoggles/proc/update_visuals(mob/user)
	if(!ishuman(user))
		return

	var/mob/living/carbon/human/H = user
	if(H.glasses != src)
		return

	if(!(flags_cover & GLASSESCOVERSEYES))
		alternate_worn_layer = ABOVE_HEAD_LAYER
	else
		alternate_worn_layer = null

	H.update_inv_glasses()

/obj/item/clothing/glasses/hud/security/securitygoggles/proc/update_hud(mob/user)
	if(!ishuman(user))
		return

	var/mob/living/carbon/human/H = user
	if(H.glasses != src)
		return

	var/datum/atom_hud/HUD = GLOB.huds[DATA_HUD_SECURITY_ADVANCED]

	if(flags_cover & GLASSESCOVERSEYES)
		hud_type = DATA_HUD_SECURITY_ADVANCED
		HUD.add_hud_to(H)
		hud_granted = TRUE
	else
		hud_type = null
		if(hud_granted)
			hud_granted = FALSE
			HUD.remove_hud_from(H)

/obj/item/clothing/glasses/hud/security/securitygoggles/equipped(mob/living/carbon/human/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_EYES)
		update_hud(user)

/obj/item/clothing/glasses/hud/security/securitygoggles/attack_self(mob/user)
	weldingvisortoggle(user)
	update_hud(user)
	update_visuals(user)

/obj/item/clothing/glasses/hud/security/securitygoggles/dropped(mob/living/carbon/human/user)
	. = ..()
	hud_type = null
	if(hud_granted)
		hud_granted = FALSE
		var/datum/atom_hud/HUD = GLOB.huds[DATA_HUD_SECURITY_ADVANCED]
		HUD.remove_hud_from(user)

/obj/item/clothing/glasses/hud/security/sunglasses/prescription/Initialize(mapload)
	. = ..()
	prescribe()

/obj/item/clothing/glasses/hud/security/night
	name = "night vision security HUD"
	desc = "Продвинутые интерфейсные сканеры, предоставляющие данные об ID и видимость в полной темноте."
	icon_state = "securityhudnight"
	darkness_view = 8
	flash_protect = -2 //You either are flashproof or you can see in the dark, pick one.
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE
	color_cutoffs = list(40, 15, 10)
	glass_colour_type = /datum/client_colour/glass_colour/green
	actions_types = list(/datum/action/item_action/toggle_nv)

/obj/item/clothing/glasses/hud/security/night/update_icon_state()
	. = ..()
	icon_state = length(color_cutoffs) ? initial(icon_state) : "hudnight_off"

/obj/item/clothing/glasses/hud/security/night/combat
	name = "combat night vision security  HUD"
	desc = "Продвинутые и экранированные интерфейсные сканеры правоохранительных органов со встроенной защитой от вспышек и способностью видения в полной темноте."
	icon_state = "combat_securityhudnight"
	flash_protect = 1
	vision_correction = 1

/obj/item/clothing/glasses/hud/security/night/combat/update_icon_state()
	. = ..()
	icon_state = length(color_cutoffs) ? initial(icon_state) : "combat_night_off"

/obj/item/clothing/glasses/hud/security/sunglasses/gars
	name = "\improper HUD gar glasses"
	desc = "Очки ГАР с HUD."
	icon_state = "gars"
	item_state = "garb"
	force = 10
	throwforce = 10
	throw_speed = 4
	attack_verb = list("sliced")
	hitsound = 'sound/weapons/bladeslice.ogg'
	sharpness = SHARP_EDGED

/obj/item/clothing/glasses/hud/security/sunglasses/gars/supergars
	name = "giga HUD gar glasses"
	desc = "Очки GIGA GAR с HUD."
	icon_state = "supergars"
	item_state = "garb"
	force = 12
	throwforce = 12

//Hud Toggle

/obj/item/clothing/glasses/hud/toggle
	name = "Toggle HUD"
	desc = "HUD с множеством функций."
	actions_types = list(/datum/action/item_action/switch_hud)


/obj/item/clothing/glasses/hud/toggle/attack_self(mob/user)
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/wearer = user
	if (wearer.glasses != src)
		return

	if (hud_type)
		var/datum/atom_hud/H = GLOB.huds[hud_type]
		H.remove_hud_from(user)

	if (hud_type == DATA_HUD_MEDICAL_ADVANCED)
		hud_type = null
	else if (hud_type == DATA_HUD_SECURITY_ADVANCED)
		hud_type = DATA_HUD_MEDICAL_ADVANCED
	else
		hud_type = DATA_HUD_SECURITY_ADVANCED

	if (hud_type)
		var/datum/atom_hud/H = GLOB.huds[hud_type]
		H.add_hud_to(user)

//Thermal Huds

/obj/item/clothing/glasses/hud/toggle/thermal
	name = "thermal HUD scanner"
	desc = "Тепловизионный HUD в форме очков."
	icon_state = "thermal"
	hud_type = DATA_HUD_SECURITY_ADVANCED
	vision_flags = SEE_MOBS
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE
	color_cutoffs = list(25, 8, 5)
	glass_colour_type = /datum/client_colour/glass_colour/red

/obj/item/clothing/glasses/hud/toggle/thermal/attack_self(mob/user)
	..()
	switch (hud_type)
		if (DATA_HUD_MEDICAL_ADVANCED)
			icon_state = "meson"
			change_glass_color(user, /datum/client_colour/glass_colour/green)
		if (DATA_HUD_SECURITY_ADVANCED)
			icon_state = "thermal"
			change_glass_color(user, /datum/client_colour/glass_colour/red)
		else
			icon_state = "purple"
			change_glass_color(user, /datum/client_colour/glass_colour/purple)
	user.update_inv_glasses()
	return SEND_SIGNAL(src, COMSIG_ATOM_UPDATE_ICON_STATE)

/obj/item/clothing/glasses/hud/toggle/thermal/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	thermal_overload()

/obj/item/clothing/glasses/hud/spacecop
	name = "police aviators"
	desc = "За то, что ты думаешь, что выглядишь круто, жестоко обращаясь с протестующими и меньшинствами."
	icon_state = "bigsunglasses"
	hud_type = ANTAG_HUD_GANGSTER

/obj/item/clothing/glasses/hud/spacecop/hidden // for the undercover cop
	name = "sunglasses"
	desc = "Эти солнцезащитные очки особенные и позволяют видеть потенциальных преступников."
	icon_state = "sun"
	item_state = "sunglasses"

