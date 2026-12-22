#define BLIND_MODE_NORMAL 0
#define BLIND_MODE_HARD   1

//Glasses
/obj/item/clothing/glasses
	name = "glasses"
	icon = 'icons/obj/clothing/glasses.dmi'
	w_class = WEIGHT_CLASS_SMALL
	flags_cover = GLASSESCOVERSEYES
	slot_flags = ITEM_SLOT_EYES
	strip_delay = 20
	equip_delay_other = 25
	resistance_flags = NONE
	custom_materials = list(/datum/material/glass = 250)
	var/vision_flags = NONE
	var/darkness_view = 2//Base human is 2
	var/invis_view = SEE_INVISIBLE_LIVING	//admin only for now
	var/invis_override = 0 //Override to allow glasses to set higher than normal see_invis
	var/lighting_alpha
	/// Процент среза темноты
	var/lighting_cutoff = null
	/// То же самое, но для среза ргб
	var/list/color_cutoffs = null
	var/list/icon/current = list() //the current hud icons
	var/vision_correction = 0 //does wearing these glasses correct some of our vision defects?
	var/glass_colour_type //colors your vision when worn
	/// type of glasses used in modular_bluemoon\code\modules\clothing\glasses\cover_blindfolds.dm
	var/glasses_type

/obj/item/clothing/glasses/suicide_act(mob/living/carbon/user)
	user.visible_message("<span class='suicide'>[user] is stabbing \the [src] into [user.ru_ego()] eyes! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	return BRUTELOSS

/obj/item/clothing/glasses/examine(mob/user)
	. = ..()
	if(HAS_TRAIT(src, TRAIT_NIF_HUD))
		. += span_notice("Эти очки поддерживают HUD-программы NIF.")
	if(glass_colour_type && ishuman(user))
		. += "<span class='notice'>Alt-click to toggle its colors.</span>"

/obj/item/clothing/glasses/proc/prescribe()
	vision_correction = TRUE
	name = "prescription [name]"
	desc += " Они оснащены устройством наложения рецепта и, таким образом, исправляют некоторые недостатки зрения."

/obj/item/clothing/glasses/visor_toggling()
	..()
	if(visor_vars_to_toggle & VISOR_VISIONFLAGS)
		vision_flags ^= initial(vision_flags)
	if(visor_vars_to_toggle & VISOR_DARKNESSVIEW)
		darkness_view ^= initial(darkness_view)
	if(visor_vars_to_toggle & VISOR_INVISVIEW)
		invis_view ^= initial(invis_view)

/obj/item/clothing/glasses/weldingvisortoggle(mob/user)
	. = ..()
	if(. && user)
		user.update_sight()

//called when thermal glasses are emped.
/obj/item/clothing/glasses/proc/thermal_overload()
	if(!ishuman(loc))
		return
	var/mob/living/carbon/human/H = loc
	var/obj/item/organ/eyes/eyes = H.getorganslot(ORGAN_SLOT_EYES)
	if((!HAS_TRAIT(H, TRAIT_BLIND) || !eyes) && H.glasses == src)
		to_chat(H, "<span class='danger'>[src] overloads and blinds you!</span>")
		H.flash_act(visual = 1)
		H.blind_eyes(3)
		H.blur_eyes(5)
		eyes.applyOrganDamage(5)

/obj/item/clothing/glasses/proc/ranged_attack(mob/living/carbon/human/user,atom/A, params)
	return FALSE

/obj/item/clothing/glasses/meson
	name = "optical meson scanner"
	desc = "Используются инженерным и шахтёрским персоналом для сквозной видимости структур и рельефа местности, независимо от освещения."
	icon_state = "meson"
	item_state = "meson"
	darkness_view = 2
	vision_flags = SEE_TURFS
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE
	color_cutoffs = list(5, 15, 5)
	glass_colour_type = /datum/client_colour/glass_colour/lightgreen
	glasses_type = "meson"

/obj/item/clothing/glasses/meson/suicide_act(mob/living/carbon/user)
	user.visible_message(span_suicide("[user] надевает \the [src] на свои глаза и пытается выкрутить яркость на максимум! Похоже, что [user.ru_who()] пытается совершить самоубийство!"))
	return BRUTELOSS

/obj/item/clothing/glasses/meson/prescription
	name = "prescription optical meson scanner"
	desc = "Используются инженерным и шахтёрским персоналом для сквозной видимости структур и рельефа местности, независимо от освещения. Эти имеют линзы для коррекции зрения."
	vision_correction = 1

/obj/item/clothing/glasses/meson/night
	name = "night vision meson scanner"
	desc = "Оптические мезонные сканеры со встроенным усилителем видимого спектра света, дающего лучшую видимость в темноте."
	icon_state = "nvgmeson"
	item_state = "nvgmeson"
	darkness_view = 8
	flash_protect = -2
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
	color_cutoffs = list(10, 35, 10)
	glass_colour_type = /datum/client_colour/glass_colour/green
	actions_types = list(/datum/action/item_action/toggle_nv)

/obj/item/clothing/glasses/meson/night/update_icon_state()
	. = ..()
	icon_state = length(color_cutoffs) ? initial(icon_state) : "nvgmeson_off"

/obj/item/clothing/glasses/meson/night/ert
	darkness_view = 8
	flash_protect = 1
	vision_correction = 1

/obj/item/clothing/glasses/meson/gar
	name = "gar mesons"
	icon_state = "garm"
	item_state = "garm"
	desc = "Совершите невозможное, увидите невидимое!"
	force = 10
	throwforce = 10
	throw_speed = 4
	attack_verb = list("sliced")
	hitsound = 'sound/weapons/bladeslice.ogg'
	sharpness = SHARP_EDGED

/obj/item/clothing/glasses/science
	name = "science goggles"
	desc = "Пара стильных очков для защиты от брызг химикатов. Со встроенным анализатором вещей и жидкостей."
	icon_state = "purple"
	item_state = "glasses"
	clothing_flags = SCAN_REAGENTS //You can see reagents while wearing science goggles
	actions_types = list(/datum/action/item_action/toggle_research_scanner)
	glass_colour_type = /datum/client_colour/glass_colour/purple
	resistance_flags = ACID_PROOF
	armor_type = /datum/armor/fire80_acid100
	glasses_type = "sci"

/obj/item/clothing/glasses/science/item_action_slot_check(slot, mob/user, datum/action/A)
	if(slot == ITEM_SLOT_EYES)
		return TRUE

/obj/item/clothing/glasses/night
	name = "night vision goggles"
	desc = "Теперь вы можете полностью видеть в темноте! Просто не смотрите на яркие источники света слишком пристально. У этой пары очков нет никакого экранирования от вспышек."
	icon_state = "base_night"
	item_state = "glasses"
	darkness_view = 8
	flash_protect = -2
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
	color_cutoffs = list(10, 25, 10)
	glass_colour_type = /datum/client_colour/glass_colour/green
	actions_types = list(/datum/action/item_action/toggle_nv)

/obj/item/clothing/glasses/night/update_icon_state()
	. = ..()
	icon_state = length(color_cutoffs) ? initial(icon_state) : "base_night_off"

/obj/item/clothing/glasses/night/prescription/Initialize(mapload)
	. = ..()
	prescribe()

/obj/item/clothing/glasses/night/syndicate
	name = "combat night vision goggles"
	desc = "Видь всё. Без страха. Без сожалений."
	icon_state = "combat_night"
	flash_protect = 1
	vision_correction = 1

/obj/item/clothing/glasses/night/syndicate/update_icon_state()
	icon_state = length(color_cutoffs) ? initial(icon_state) : "combat_night_off"

/obj/item/clothing/glasses/night/syndicate/red
	icon_state = "combat_securityhudnight"

/obj/item/clothing/glasses/science/suicide_act(mob/living/carbon/user)
	user.visible_message("<span class='suicide'>[user] is tightening \the [src]'s straps around [user.ru_ego()] neck! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	return OXYLOSS

/obj/item/clothing/glasses/syndicate_eyepatch
	name = "cybernetic eyepatch"
	desc = "Повязка на глазу, используемая для улучшения прицеливания из оружия."
	icon_state = "syndicatepatch"
	item_state = "syndicatepatch"
	resistance_flags = ACID_PROOF

/obj/item/clothing/glasses/syndicate_eyepatch/equipped(mob/living/carbon/human/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_EYES)
		user.visible_message("<span class='warning'>Circuitry from the eyepatch links itself to your brain as you put on the eyepatch.")
		if(HAS_TRAIT(user, TRAIT_POOR_AIM))
			user.visible_message("<span class='warning'>You hear a fizzing noise from the circuit. That can't be good.")
		ADD_TRAIT(user, TRAIT_INSANE_AIM, "SYNDICATE_EYEPATCH_AIM")
		ADD_TRAIT(src, TRAIT_NODROP, "SYNDICATE_EYEPATCH_NODROP")

/obj/item/clothing/glasses/syndicate_eyepatch/dropped(mob/living/carbon/human/user)
	. = ..()
	if(user.get_item_by_slot(ITEM_SLOT_EYES) != src)
		return
	REMOVE_TRAIT(user, TRAIT_INSANE_AIM, "SYNDICATE_EYEPATCH_AIM")
	var/obj/item/organ/eyes/eyes = user.getorganslot(ORGAN_SLOT_EYES)
	if(eyes)
		eyes.applyOrganDamage(30)
		user.visible_message("<span class='warning'>Your eye stings as the circuitry is removed from your eye!")

/obj/item/clothing/glasses/monocle
	name = "monocle"
	desc = "Какой классный окуляр!"
	icon_state = "monocle"
	item_state = "headset" // lol

/obj/item/clothing/glasses/material
	name = "optical material scanner"
	desc = "Очень запутанные очки."
	icon_state = "material"
	item_state = "glasses"
	vision_flags = SEE_OBJS
	glass_colour_type = /datum/client_colour/glass_colour/lightblue

/obj/item/clothing/glasses/material/mining
	name = "optical material scanner"
	desc = "Используется горняками для обнаружения руд глубоко в породе."
	icon_state = "material"
	item_state = "glasses"
	darkness_view = 0

/obj/item/clothing/glasses/material/mining/gar
	name = "gar material scanner"
	icon_state = "garm"
	item_state = "garm"
	desc = "Совершите невозможное, увидите невидимое!"
	force = 10
	throwforce = 20
	throw_speed = 4
	attack_verb = list("sliced")
	hitsound = 'sound/weapons/bladeslice.ogg'
	sharpness = SHARP_EDGED
	vision_correction = 1
	glass_colour_type = /datum/client_colour/glass_colour/lightgreen

/obj/item/clothing/glasses/regular
	name = "prescription glasses"
	desc = "Сделано Nerd. Ко."
	icon_state = "glasses"
	item_state = "glasses"
	vision_correction = 1 //corrects nearsightedness

/obj/item/clothing/glasses/regular/jamjar
	name = "jamjar glasses"
	desc = "Также известны как защитники девственности."
	icon_state = "jamjar_glasses"
	item_state = "jamjar_glasses"

/obj/item/clothing/glasses/regular/hipster
	name = "prescription glasses"
	desc = "Сделано Uncool. Ко."
	icon_state = "hipster_glasses"
	item_state = "hipster_glasses"

/obj/item/clothing/glasses/regular/circle
	name = "circle glasses"
	desc = "Зачем вам носить что-то столь противоречивое, но столь смелое?"
	icon_state = "circle_glasses"
	item_state = "circle_glasses"

/obj/item/clothing/glasses/regular/modern
	name = "modern glasses"
	desc = "Придурок. Обновление и/или доработка Nerd. Классические очки по рецепту компании Co. с менее непрозрачными линзами."
	icon_state = "glasses_alt"
	item_state = "glasses_alt"

//Here lies green glasses, so ugly they died. RIP

/obj/item/clothing/glasses/sunglasses
	name = "Sunglasses"
	desc = "Странно древняя технология, используемая для обеспечения элементарного прикрытия глаз. Усиленная защита блокирует вспышки."
	icon_state = "sun"
	item_state = "sunglasses"
	darkness_view = 1
	flash_protect = 1
	tint = 1
	glass_colour_type = /datum/client_colour/glass_colour/gray
	dog_fashion = /datum/dog_fashion/head

/obj/item/clothing/glasses/sunglasses/fake
	name = "Cheap Sunglasses"
	desc = "Дешевые пластиковые солнцезащитные очки. У них нет даже защиты от ультрафиолета."
	flash_protect = 0

/obj/item/clothing/glasses/sunglasses/reagent
	name = "beer goggles"
	desc = "Пара солнцезащитных очков с аппаратом для сканирования реагентов."
	clothing_flags = SCAN_REAGENTS

/obj/item/clothing/glasses/sunglasses/garb
	name = "black gar glasses"
	desc = "Выйдите за рамки невозможного и отбросьте разум на обочину!"
	icon_state = "garb"
	item_state = "garb"
	force = 10
	throwforce = 10
	throw_speed = 4
	attack_verb = list("sliced")
	hitsound = 'sound/weapons/bladeslice.ogg'
	sharpness = SHARP_EDGED

/obj/item/clothing/glasses/sunglasses/garb/supergarb
	name = "black giga gar glasses"
	desc = "Верьте в нас, людей."
	icon_state = "supergarb"
	item_state = "garb"
	force = 12
	throwforce = 12

/obj/item/clothing/glasses/sunglasses/gar
	name = "gar glasses"
	desc = "Кто, черт возьми, ты меня считаешь?!"
	icon_state = "gar"
	item_state = "gar"
	force = 10
	throwforce = 10
	throw_speed = 4
	attack_verb = list("sliced")
	hitsound = 'sound/weapons/bladeslice.ogg'
	sharpness = SHARP_EDGED
	glass_colour_type = /datum/client_colour/glass_colour/orange

/obj/item/clothing/glasses/sunglasses/gar/supergar
	name = "giga gar glasses"
	desc = "Мы эволюционируем за пределы того человека, которым были минуту назад. Постепенно мы продвигаемся с каждым поворотом. Вот как работает дрель!"
	icon_state = "supergar"
	item_state = "gar"
	force = 12
	throwforce = 12
	glass_colour_type = /datum/client_colour/glass_colour/red

/obj/item/clothing/glasses/sunglasses/stunglasses
	name = "stunglasses"
	desc = "Солнцезащитные очки со встроенной вспышкой. Создан для тех, кто предпочитает ходить стильно и кому все равно нужны неуклюжие вспышки?"
	actions_types = list(/datum/action/item_action/flash)
	var/obj/item/assembly/flash/installed

/obj/item/clothing/glasses/sunglasses/stunglasses/Initialize(mapload)
	. = ..()
	if (!installed)
		installed = new(src)

/obj/item/clothing/glasses/sunglasses/stunglasses/ui_action_click(mob/user)
	if (installed && !installed.crit_fail)
		installed.attack_self(user)
	else
		to_chat(user, "<span class = 'danger'>Install a new flash in [src]!</span>")

/obj/item/clothing/glasses/sunglasses/stunglasses/attackby(obj/item/W,mob/user)
	if (W.tool_behaviour == TOOL_SCREWDRIVER)
		if (installed)
			installed.forceMove(get_turf(src))
			to_chat(user, "<span class = 'notice'>You remove [installed] from [src].</span>")
			installed = null
	if (istype(W,/obj/item/assembly/flash))
		if (!installed)
			W.forceMove(src)
			to_chat(user, "<span class = 'notice'>You install [W] into [src].</span>")
			installed = W
	. = ..()

/obj/item/clothing/glasses/welding
	name = "welding goggles"
	desc = "Защищает глаза от сварщиков; одобрено ассоциацией безумных учёных."
	icon_state = "welding-g"
	item_state = "welding-g"
	actions_types = list(/datum/action/item_action/toggle)
	custom_materials = list(/datum/material/iron = 250)
	flash_protect = 2
	tint = 2
	visor_vars_to_toggle = VISOR_FLASHPROTECT | VISOR_TINT
	flags_cover = GLASSESCOVERSEYES
	visor_flags_inv = HIDEEYES
	can_toggle = TRUE
	glass_colour_type = /datum/client_colour/glass_colour/gray

/obj/item/clothing/glasses/welding/attack_self(mob/user)
	weldingvisortoggle(user)

/obj/item/clothing/glasses/sunglasses/blindfold
	name = "blindfold"
	desc = "Закрывает глаза, мешая видеть."
	icon_state = "blindfold"
	item_state = "blindfold"
	flash_protect = 2
	tint = 3			// to make them blind
	var/blind_mode = BLIND_MODE_NORMAL

/obj/item/clothing/glasses/sunglasses/blindfold/Initialize()
	. = ..()
	AddComponent(/datum/component/latex_lockable)

/obj/item/clothing/glasses/sunglasses/blindfold/equipped(mob/living/carbon/human/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_EYES)
		var/trait_type = (blind_mode == BLIND_MODE_HARD) ? TRAIT_BLINDFOLD_HARD : TRAIT_BLINDFOLD
		ADD_TRAIT(user, trait_type, "blindfold_[REF(src)]")
		user.become_blind("blindfold_[REF(src)]")
		user.update_blindness()

/obj/item/clothing/glasses/sunglasses/blindfold/dropped(mob/living/carbon/human/user)
	var/trait_type = (blind_mode == BLIND_MODE_HARD) ? TRAIT_BLINDFOLD_HARD : TRAIT_BLINDFOLD
	REMOVE_TRAIT(user, trait_type, "blindfold_[REF(src)]")
	..()
	user.cure_blind("blindfold_[REF(src)]")
	user.update_blindness()

/obj/item/clothing/glasses/sunglasses/blindfold/attack_self(mob/user)
	. = ..()
	if(!istype(user))
		return
	switch(blind_mode)
		if(BLIND_MODE_NORMAL)
			blind_mode = BLIND_MODE_HARD
			to_chat(user, span_notice("Вы затягиваете ремешки повязки сильнее. Зрение сильно ограничено."))
		if(BLIND_MODE_HARD)
			blind_mode = BLIND_MODE_NORMAL
			to_chat(user, span_notice("Вы ослабляете ремешки повязки. Доступно периферийное зрение."))

/obj/item/clothing/glasses/sunglasses/blindfold/white
	name = "blind personnel blindfold"
	desc = "Указывает на то, что владелец страдает слепотой."
	icon_state = "blindfoldwhite"
	item_state = "blindfoldwhite"
	var/colored_before = FALSE

/obj/item/clothing/glasses/sunglasses/blindfold/white/equipped(mob/living/carbon/human/user, slot)
	if(ishuman(user) && slot == ITEM_SLOT_EYES)
		update_icon(ALL, user)
		user.update_inv_glasses() //Color might have been changed by update_icon.
	..()

/obj/item/clothing/glasses/sunglasses/blindfold/white/update_icon(updates, mob/living/carbon/human/user)
	. = ..()
	if(ishuman(user) && !colored_before)
		add_atom_colour("#[user.left_eye_color]", FIXED_COLOUR_PRIORITY)
		colored_before = TRUE

/obj/item/clothing/glasses/sunglasses/blindfold/white/worn_overlays(isinhands = FALSE, icon_file, used_state, style_flags = NONE)
	. = ..()
	if(!isinhands && ishuman(loc) && !colored_before)
		var/mob/living/carbon/human/H = loc
		var/mutable_appearance/M = mutable_appearance('icons/mob/clothing/eyes.dmi', "blindfoldwhite")
		M.appearance_flags |= RESET_COLOR
		M.color = "#[H.left_eye_color]"
		. += M

/obj/item/clothing/glasses/sunglasses/big
	desc = "Странно древняя технология, используемая для обеспечения элементарного прикрытия глаз. Мигают блоки усиленной защиты большего размера, чем обычно."
	icon_state = "bigsunglasses"
	item_state = "bigsunglasses"

/obj/item/clothing/glasses/thermal
	name = "optical thermal scanner"
	desc = "Термобелье в форме очков."
	icon_state = "thermal"
	item_state = "glasses"
	vision_flags = SEE_MOBS
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE
	color_cutoffs = list(25, 8, 5)
	flash_protect = 0
	glass_colour_type = /datum/client_colour/glass_colour/red

/obj/item/clothing/glasses/thermal/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	thermal_overload()

/obj/item/clothing/glasses/thermal/syndi	//These are now a traitor item, concealed as mesons.	-Pete
	name = "chameleon thermals"
	desc = "Пара теплооптических очков со встроенным генератором-хамелеоном."
	flash_protect = -1

	var/datum/action/item_action/chameleon/change/chameleon_action

/obj/item/clothing/glasses/thermal/syndi/New()
	..()
	chameleon_action = new(src)
	chameleon_action.chameleon_type = /obj/item/clothing/glasses
	chameleon_action.chameleon_name = "Glasses"
	chameleon_action.chameleon_blacklist = typecacheof(/obj/item/clothing/glasses/changeling, only_root_path = TRUE)
	chameleon_action.initialize_disguises()

/obj/item/clothing/glasses/thermal/syndi/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	chameleon_action.emp_randomise()

/obj/item/clothing/glasses/thermal/monocle
	name = "thermoncle"
	desc = "Никогда ещё возможность видеть сквозь стены не была столь изысканной для джентльперсоны."
	icon_state = "thermoncle"
	flags_1 = null //doesn't protect eyes because it's a monocle, duh

/obj/item/clothing/glasses/thermal/monocle/examine(mob/user) //Different examiners see a different description!
	var/desk = desc
	if(user.gender == MALE)
		desc = replacetext(desc, "джентльперсоны", "джентльмена")
	else if(user.gender == FEMALE)
		desc = replacetext(desc, "джентльперсоны", "леди")
	. = ..()
	desc = desk

/obj/item/clothing/glasses/thermal/eyepatch
	name = "optical thermal eyepatch"
	desc = "Повязка на глаз со встроенной тепловой оптикой."
	icon_state = "eyepatch"
	item_state = "eyepatch"

/obj/item/clothing/glasses/cold
	name = "cold goggles"
	desc = "Пара очков, предназначенных для низких температур."
	icon_state = "cold"
	item_state = "cold"

/obj/item/clothing/glasses/heat
	name = "heat goggles"
	desc = "Пара очков, предназначенных для высоких температур."
	icon_state = "heat"
	item_state = "heat"

/obj/item/clothing/glasses/orange
	name = "orange glasses"
	desc = "Нежная пара оранжевых оттенков."
	icon_state = "orangeglasses"
	item_state = "orangeglasses"
	glass_colour_type = /datum/client_colour/glass_colour/lightorange

/obj/item/clothing/glasses/red
	name = "red glasses"
	desc = "Эй, ты хорошо выглядишь, сэмпай!"
	icon_state = "redglasses"
	item_state = "redglasses"
	glass_colour_type = /datum/client_colour/glass_colour/red

/obj/item/clothing/glasses/godeye
	name = "eye of god"
	desc = "Странный глаз, предположительно вырванный у всеведущего существа, бродившего по пустошам."
	icon_state = "godeye"
	item_state = "godeye"
	vision_flags = SEE_TURFS|SEE_MOBS|SEE_OBJS
	darkness_view = 8
	clothing_flags = SCAN_REAGENTS
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
	lighting_cutoff = LIGHTING_CUTOFF_FULLBRIGHT
	color_cutoffs = list(30, 30, 30)
	resistance_flags = LAVA_PROOF | FIRE_PROOF

/obj/item/clothing/glasses/godeye/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, EYE_OF_GOD_TRAIT)

/obj/item/clothing/glasses/godeye/attackby(obj/item/W as obj, mob/user as mob, params)
	if(istype(W, src) && W != src && W.loc == user)
		if(W.icon_state == "godeye")
			W.icon_state = "doublegodeye"
			W.item_state = "doublegodeye"
			W.desc = "Пара странных глаз, предположительно вырванных у всеведущего существа, бродившего по пустошам. Нет реальной причины иметь два, но это вас не останавливает."
			if(iscarbon(user))
				var/mob/living/carbon/C = user
				C.update_inv_wear_mask()
		else
			to_chat(user, "<span class='notice'>The eye winks at you and vanishes into the abyss, you feel really unlucky.</span>")
		qdel(src)
	..()

/obj/item/clothing/glasses/AltClick(mob/user)
	. = ..()
	if(glass_colour_type && ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.client?.prefs && src == H.glasses)
			H.client.prefs.uses_glasses_colour = !H.client.prefs.uses_glasses_colour
			if(H.client.prefs.uses_glasses_colour)
				to_chat(H, "You will now see glasses colors.")
			else
				to_chat(H, "You will no longer see glasses colors.")
			H.update_glasses_color(src, 1)
		return TRUE

/obj/item/clothing/glasses/proc/change_glass_color(mob/living/carbon/human/H, datum/client_colour/glass_colour/new_color_type)
	var/old_colour_type = glass_colour_type
	if(!new_color_type || ispath(new_color_type)) //the new glass colour type must be null or a path.
		glass_colour_type = new_color_type
		if(H && H.glasses == src)
			if(old_colour_type)
				H.remove_client_colour(old_colour_type)
			if(glass_colour_type)
				H.update_glasses_color(src, 1)


/mob/living/carbon/human/proc/update_glasses_color(obj/item/clothing/glasses/G, glasses_equipped)
	if(client && client.prefs.uses_glasses_colour && glasses_equipped)
		add_client_colour(G.glass_colour_type)
	else
		remove_client_colour(G.glass_colour_type)

/obj/item/clothing/glasses/debug
	name = "debug glasses"
	desc = "Медицинский, охранно-диагностический худ. Щелкните Alt, чтобы переключить рентгеновский снимок."
	icon_state = "nvgmeson"
	item_state = "nvgmeson"
	flags_cover = GLASSESCOVERSEYES
	darkness_view = 8
	flash_protect = 2
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
	lighting_cutoff = LIGHTING_CUTOFF_FULLBRIGHT
	color_cutoffs = list(30, 30, 30)
	glass_colour_type = FALSE
	clothing_flags = SCAN_REAGENTS
	vision_flags = SEE_TURFS
	var/list/hudlist = list(DATA_HUD_MEDICAL_ADVANCED, DATA_HUD_DIAGNOSTIC_ADVANCED, DATA_HUD_SECURITY_ADVANCED)
	var/xray = FALSE

/obj/item/clothing/glasses/debug/equipped(mob/user, slot)
	. = ..()
	if(slot != ITEM_SLOT_EYES)
		return
	if(ishuman(user))
		for(var/hud in hudlist)
			var/datum/atom_hud/H = GLOB.huds[hud]
			H.add_hud_to(user)

/obj/item/clothing/glasses/debug/dropped(mob/user)
	. = ..()
	if(ishuman(user))
		for(var/hud in hudlist)
			var/datum/atom_hud/H = GLOB.huds[hud]
			H.remove_hud_from(user)

/obj/item/clothing/glasses/debug/AltClick(mob/user)
	. = ..()
	if(ishuman(user))
		if(xray)
			vision_flags -= SEE_MOBS|SEE_OBJS
		else
			vision_flags += SEE_MOBS|SEE_OBJS
		xray = !xray
		var/mob/living/carbon/human/H = user
		H.update_sight()

/obj/item/clothing/glasses/osi
	name = "O.S.I. Sunglasses"
	desc = "Хороших новостей не бывает! Просто плохие новости и... странные новости.."
	icon_state = "osi_glasses"
	item_state = "osi_glasses"

/obj/item/clothing/glasses/phantom
	name = "Phantom Thief Mask"
	desc = "Выглядишь круто."
	icon_state = "phantom_glasses"
	item_state = "phantom_glasses"

/obj/item/clothing/glasses/veil
	name = "Veil"
	desc = "Компания Фуруи привезла это из далеких стран, используя культуру Цзиндай."
	icon_state = "veil"
	item_state = "veil"
	icon = 'modular_bluemoon/icons/obj/clothing/glasses.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/eyes.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_righthand.dmi'
	var/list/poly_colors = list("#FFFFFF","#C5302D")

/obj/item/clothing/glasses/veil/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 1)

/obj/item/clothing/glasses/ar_interface
	name = "AR glasses"
	desc = "Очки дополненной реальности, имеют в себе встроенный передатчик NTNet пакетов. К очкам можно привязать устройство, имеющее NTnet приемник, для передачи данных об осматриваемых объектах (используется низкоуровневый протокол передачи)"
	icon = 'modular_bluemoon/icons/obj/clothing/glasses.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/eyes.dmi'
	icon_state = "geist_gazers"
	item_state = "geist_gazers"
	glass_colour_type = /datum/client_colour/glass_colour/green
	flags_cover = GLASSESCOVERSEYES
	var/datum/component/ntnet_interface/net
	var/datum/component/neural_interface/neural_interface
	var/list/adresses = list()

/obj/item/clothing/glasses/ar_interface/Initialize(mapload)
	. = ..()
	net = LoadComponent(/datum/component/ntnet_interface)

/obj/item/clothing/glasses/ar_interface/equipped(mob/user, slot)
	. = ..()
	if(slot != ITEM_SLOT_EYES)
		return
	neural_interface = user.LoadComponent(/datum/component/neural_interface)
	neural_interface.AddSource("AR glasses")
	RegisterSignal(user, COMSIG_MOB_EXAMINATE, PROC_REF(on_examine_target))

/obj/item/clothing/glasses/ar_interface/dropped(mob/user)
	. = ..()
	clear_neural_interface()
	UnregisterSignal(user, COMSIG_MOB_EXAMINATE)

/obj/item/clothing/glasses/ar_interface/attackby(obj/item/I, mob/living/user)
	. = ..()
	var/datum/component/ntnet_interface/net_item
	var/list/processing_list = list(I)
	while(processing_list.len && !net_item)
		var/atom/A = processing_list[1]
		processing_list.Cut(1, 2)
		//Byond does not allow things to be in multiple contents, or double parent-child hierarchies, so only += is needed
		//This is also why we don't need to check against assembled as we go along
		processing_list += A.contents
		net_item = A.GetComponent(/datum/component/ntnet_interface)


	if(net_item && !adresses.Find(net_item.hardware_id))
		adresses += net_item.hardware_id
		to_chat(user, "Вы привязали к очкам интерфейс NTnet: [net_item.hardware_id]")

/obj/item/clothing/glasses/ar_interface/attack_self(mob/user)
	. = ..()
	adresses = list()
	to_chat(user, "Вы отвязали от очков все интерфейсы NTnet")

/obj/item/clothing/glasses/ar_interface/Destroy()
	adresses = null
	if(net)
		QDEL_NULL(net)
	clear_neural_interface()
	. = ..()

/obj/item/clothing/glasses/ar_interface/proc/clear_neural_interface()
	var/datum/component/neural_interface/old_interface = neural_interface
	neural_interface = null
	if(!QDELETED(old_interface))
		old_interface.RemoveSource("AR glasses")

/obj/item/clothing/glasses/ar_interface/proc/on_examine_target(datum/source, atom/target)
	if(get_dist(get_turf(source), get_turf(target)) > 8)
		return

	var/datum/netdata/data = new
	data.recipient_ids = adresses
	data.data = list(source, target)
	ntnet_send(data)

#undef BLIND_MODE_NORMAL
#undef BLIND_MODE_HARD
