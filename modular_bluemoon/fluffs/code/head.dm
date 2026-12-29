/obj/item/clothing/head/donator/bm
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'

/obj/item/clothing/head/donator/bm/pt_crown
	name = "Crown of Pure Tyranny"
	desc = "Корона, выполненная из оникса и обсидиана, украшенная прекрасным зелёным камнем и воплощающая самое потаённое зло и ненависть, заложенные в ней. Должно быть, кто-то действительно постарался ради её создания, как и носитель, сохранивший её. Она кажется до жути знакомой."
	icon_state = "pt_crown"
	item_state = "jackboots"

/obj/item/clothing/head/donator/bm/bishop_mitre
	name = "GPC Mitre"
	desc = "Один из символов Серой Постхристианской церкви. Внушает власть и уважение одним лишь своим видом."
	icon_state = "tall_mitre"
	item_state = "balaclava"

/obj/item/clothing/head/donator/bm/blueflame
	name = "horns of blue flame"
	desc = "It's horns of blue flame. A brightly glowing hologram that looks like fire, as if someone turned on the welding."
	icon_state = "blueflame"
	item_state = "jackboots"

/obj/item/clothing/head/donator/bm/cerberus_helmet
	name = "cerberus helmet"
	desc = "Шлем-маска напоминающая собачью голову с красными глазами. Она кажется вам знакомой и навевает страх. От неё пахнет тухлым мясом, от чего кружится голова. И как её вообще носят на голове..?"
	icon_state = "cerberushelm"
	item_state = "cerberushelm"
	flags_inv = HIDEFACIALHAIR|HIDEFACE|HIDEEYES|HIDEEARS|HIDEHAIR
	actions_types = list(/datum/action/item_action/cerberbark)

/datum/action/item_action/cerberbark
	name = "BARK!"

/obj/item/clothing/head/donator/bm/cerberus_helmet/verb/cerberbark()
	set category = "Object"
	set name = "BARK!"
	set src in usr
	if(iscarbon(usr))
		var/mob/living/carbon/user = usr
		if(!isliving(user) || !can_use(user) || user.head != src)
			return

		var/phrase
		phrase = tgui_input_text(usr, "Какую фразу вы хотите сказать через преобразователь в шлеме?", "", trim_input = FALSE)

		if(phrase)
			user.audible_message("[user] barks, <font color='red' size='4'><b>[phrase]</b></font>")
			playsound(user.loc, 'modular_bluemoon/fluffs/sound/bark.ogg', 100, 1)

/obj/item/clothing/head/donator/bm/cerberus_helmet/ui_action_click(mob/user, action)
	if(istype(action, /datum/action/item_action/cerberbark))
		cerberbark()

/obj/item/clothing/head/donator/bm/krieg_helmet
	name = "Шлем Крига"
	desc = "Поношенная экипировка гвардейца Корпуса Смерти \"КРИГ\"."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "krieg_helmet"
	item_state = "krieg_helmet"
	flags_inv = HIDEHAIR|HIDEEARS

/obj/item/clothing/head/helmet/space/plasmaman/security/reaper
	name = "Security Plasma Envirosuit Helmet"
	desc = "Plasmaman Envirohelmet. Has red markings and reinforced with some composite materials."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "pluto_enviro"

/obj/item/clothing/head/donator/bm/flektarn_beret
	name = "flektarn beret"
	desc = "Five-color, -explosive- beret in camouflage colors with a golden badge."
	icon_state = "flektarn_beret"
	item_state = "flektarn_beret"

/obj/item/clothing/head/donator/bm/nri_drg_head // civil version of nri antagonist beret
	name = "covet ops headgear"
	desc = "A special headger containing unknown fibers and electronics, providing the NVG effect for it's user. Formerly."
	icon_state = "nri_drg_ushanka"
	item_state = "nri_drg_ushanka"
	icon = 'modular_bluemoon/kovac_shitcode/icons/rus/obj_drg.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/rus/mob_drg.dmi'
	unique_reskin = list(
		"Ushanka" = list("icon_state" = "nri_drg_ushanka"),
		"Beret" = list("icon_state" = "nri_drg_beret")
	)

/obj/item/modkit/tagilla
	name = "Tagilla Kit"
	desc = "A modkit for making a Welding helmet into a Tagilla welding helmet."
	product = /obj/item/clothing/head/welding/tagilla
	fromitem = list(/obj/item/clothing/head/welding)

/obj/item/clothing/head/welding/tagilla
	name = "Provocateur welding Helmet"
	desc = "На вид обычная сварочная маска разрисованная с лицевой стороны,особенно выделяется надпись «Убей» под визором."
	icon_state = "provocateur"
	item_state = "provocateur"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'

/obj/item/clothing/head/HoS/dread_helmet
	name = "Шлем Судьи"
	desc = "Стандартный шлем судьи из Мега-Города Солнечной Федерации. Оснащен слоем кевлара и других материалов что защищают голову и визор что защищает от осколков и вспышек. Имеет встроенный микрофон с динамиком в который непонятно почему вам так и хочется сказать Я! ЗАКОН!"
	icon_state = "dread_helmet"
	item_state = "dread_helmet"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/head_muzzled.dmi'
	flags_cover = HEADCOVERSEYES
	flags_inv = HIDEHAIR|HIDEEARS|HIDESNOUT
	mutantrace_variation = STYLE_MUZZLE
	actions_types = list(/datum/action/item_action/dread_lawgiver)

	/// Cooldown between voice lines
	var/voice_cooldown = 0
	/// Cooldown duration (3 seconds)
	var/voice_cooldown_duration = 30

/obj/item/clothing/head/HoS/dread_helmet/ui_action_click(mob/user, action)
	if(istype(action, /datum/action/item_action/dread_lawgiver))
		announce_law(user)
	else
		return ..()

/obj/item/clothing/head/HoS/dread_helmet/proc/announce_law(mob/living/user)
	if(!isliving(user))
		return

	// Проверка кулдауна
	if(world.time < voice_cooldown)
		to_chat(user, "<span class='warning'>Системы голосового модуля перезаряжаются...</span>")
		return

	// Объявляем ЗАКОН
	user.audible_message("<font color='red' size='4'><b>Я. ЕСТЬ. ЗАКОН!</b></font>")
	playsound(src.loc, 'sound/voice/complionator/dredd.ogg', 100, FALSE, 4)

	voice_cooldown = world.time + voice_cooldown_duration

// Action button для шлема
/datum/action/item_action/dread_lawgiver
	name = "I AM THE LAW!"
	desc = "Объявить что вы - ЗАКОН."
	button_icon_state = "sechailer"
	background_icon_state = "bg_default"

/obj/item/clothing/head/donator/bm/royal_hunters
	name = "Royal hunters hat"
	desc = "Even Hunters die, but not memories"
	icon_state = "royal_hunters"
	item_state = "royal_hunters"
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/large-worn-icons/32x48/head.dmi'

/obj/item/clothing/head/donator/bm/ushankich
	name = "ushanka"
	desc = "Perfect for winter in Siberia, da?"
	icon_state = "sovietushankadown"
	item_state = "sovietushankadown"
	flags_inv = HIDEEARS
	var/earflaps = TRUE
	cold_protection = HEAD
	min_cold_protection_temperature = FIRE_HELM_MIN_TEMP_PROTECT
	heat_protection = HEAD
	max_heat_protection_temperature = COAT_MAX_TEMP_PROTECT
	///Sprite visible when the ushanka flaps are folded up.
	var/upsprite = "sovietushankaup"
	///Sprite visible when the ushanka flaps are folded down.
	var/downsprite = "sovietushankadown"

/obj/item/clothing/head/donator/bm/ushankich/attack_self(mob/user)
	if(earflaps)
		icon_state = upsprite
		item_state = upsprite
		to_chat(user, "<span class='notice'>You raise the ear flaps on the ushanka.</span>")
	else
		icon_state = downsprite
		item_state = downsprite
		to_chat(user, "<span class='notice'>You lower the ear flaps on the ushanka.</span>")
	earflaps = !earflaps

/obj/item/clothing/head/helmet/chaplain/wh_helmet
	name = "The Helmet of the Dark Apostle"
	desc = "This is the helmet of one of the dark apostles serving the Dark Gods. The face mask is made in the shape of a screaming demon"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "wh_chaplain"

/obj/item/modkit/whhelmet_kit
	name = "The Helmet of the Dark Apostle modkit"
	desc = "A modkit for making an chaplain helmet into The Helmet of the Dark Apostle"
	product = /obj/item/clothing/head/helmet/chaplain/wh_helmet
	fromitem = list(/obj/item/clothing/head/helmet/chaplain, /obj/item/clothing/head/helmet/chaplain/bland/horned, /obj/item/clothing/head/helmet/chaplain/bland/winged, /obj/item/clothing/head/helmet/chaplain/bland)

//////////////////////////////////////////////////

/obj/item/clothing/head/hardhat/weldhat/mengineer
	name = "master engineer's hardhat"
	desc = "A modified piece of welding hardhat with ear cover. White-yellow coloring seems to indicate some engineering mid-rank, not used by Nanotrasen standarts. You can see personal number engraved inside the hat: KVM:829917."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "hardhat0_mengineer"
	item_state = "hardhat0_mengineer"
	hat_type = "mengineer"
	actions_types = list(/datum/action/item_action/toggle_helmet_light, /datum/action/item_action/toggle_welding_screen)
	flags_inv = HIDEEYES | HIDEFACE | HIDEEARS

/obj/item/clothing/head/hardhat/weldhat/mengineer/worn_overlays(isinhands, icon_file, used_state, style_flags = NONE)
	. = list()
	SEND_SIGNAL(src, COMSIG_ITEM_WORN_OVERLAYS, isinhands, icon_file, used_state, style_flags, .)
	if(!isinhands)
		if(damaged_clothes)
			. += mutable_appearance('icons/effects/item_damage.dmi', "damagedhelmet")
		if(blood_DNA)
			. += mutable_appearance('icons/effects/blood.dmi', "helmetblood", color = blood_DNA_to_color(), blend_mode = blood_DNA_to_blend())
		if(!up)
			. += mutable_appearance('icons/mob/clothing/head.dmi', "weldvisor")

/////////////////////////////////////////////////////

/obj/item/clothing/head/hardhat/weldhat/hahun
	name = "welding hood"
	desc = "A part of field technician suit, covers ears of wearer and provide a welding  visor if needed, have a built-in flashlight."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/large-worn-icons/32x48/head.dmi'
	icon_state = "hardhat0_hahun_helmet"
	item_state = "hardhat0_hahun_helmet"
	hat_type = "hahun_helmet"
	actions_types = list(/datum/action/item_action/toggle_helmet_light, /datum/action/item_action/toggle_welding_screen/hahun_hood)
	dynamic_hair_suffix = ""
	flags_inv = HIDEEARS|HIDEHAIR|HIDEEYES|HIDEFACE
	visor_flags_inv = HIDEEYES|HIDEFACE
	visor_icon = 'modular_bluemoon/fluffs/icons/mob/large-worn-icons/32x48/head.dmi'
	visor_icon_state = "hahun_visor"
	straps = FALSE

/datum/action/item_action/toggle_welding_screen/hahun_hood
	icon_icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	button_icon_state = "hahun_visor"

/////////////////////////////////////////////////////

/obj/item/clothing/head/HoS/beret/white
	name = "white beret"
	desc = "Armored beret in white colors for good boys and girls of NanoTrasen."
	icon_state = "hos_beret_white"
	item_state = "hos_beret_white"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/////////////////////////////////////////////////////

/obj/item/clothing/head/tricorne
	name = "Tricorne"
	desc = "A simple three cornered hat of a triangular shape."
	icon_state = "tricorne"
	item_state = "tricorne"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/////////////////////////////////////////////////////

/obj/item/clothing/head/ranger_helmet
	name = "Ranger Helmet"
	desc = "Protective equipment for special police personnel, designed to reduce damaging factors in combat and extreme conditions, it uses composite armor plate based on Kevlar and ceramic inserts resistant to shrapnel and small-caliber bullets. Lightweight, wearable and comfortable."
	icon_state = "ranger_helmet"
	item_state = "ranger_helmet"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR

/////////////////////////////////////////////////////

/obj/item/clothing/head/helmet/sec/ipai
	name = "I.P.A.I. helmet Dawn Dome"
	desc = "Уникальная разработка ателье Чёрная Роза в области защиты и маскировки. Данный экземпляр, в виде шлема, является очевидным индивидуальным заказом, однако на шлеме отсутствуют какие-либо инициалы его владельца, только неизвестный штрихкод и логотип производителя, в виде всё той же чёрной розы. Шлем гермитичен, часть корпуса имеет возможность снятия для установки бронепластин, порт для подключения кислородного баллона, а также специально STEAL-s покрытие, которое припятствует считыванию данных о внешности и личности носителя. Во внутренней части имеется маленькая табличка со знаком предупреждения и надписью - ВНИМАНИЕ! В СЛУЧАЕ ВОЗНИКНОВЕНИЯ НЕОПРЕДЕЛЁННЫХ ЗВУКОВ ИЗ ДИНАМИКОВ ПЕРЕДАЧИ ЗВУКОВЫХ ДАННЫХ ВНЕШНЕЙ СРЕДЫ, НАПОМИНАЮЩИЕ ГОЛОСА ИЛИ КРИКИ - СЛЕДУЕТ НЕМЕДЛЕННО ПРЕКРАТИТЬ НОШЕНИЕ И ДОНЕСТИ ИНФОРМАЦИЮ ДО БЛИЖАЙШЕГО ОФИСА АТЕЛЬЕ ЧЁРНАЯ РОЗА"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "ipai"
	item_state = "ipai"
	armor_type = /datum/armor/none
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	clothing_flags = ALLOWINTERNALS
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR
	unique_reskin = null

/obj/item/clothing/head/donator/bm/mu88_horns
	name = "M.U. 88 New hope horns"
	desc = "Ещё один элемент комплекта 'New hope'. Несмотря на то, что данная вещь скорее носит декоративный характер, имеет в себе скрытые и важные функции. Сами рога выполнены из прочного сплава металлов неизвестного образца. В основную часть встроены антенны для перехвата сигналов с системой датчиков жизнеобеспечения костюмов и скафандров поблизости. Также излучают небольшую сферу сильного магнитного поля, покрывающее пространство головы и 25 сантиметров по радиусу вокруг. Поле имеет защитный функционал, останавливающие все попадающие объекты со скоростью выше выставленного порога, благодаря чему по защитных характеристикам не уступает обычному баллистическому шлему. Не смотря на встроенные механизмы не требует внешней подзарядки. Под креплением расположен небольшой логотип в виде чёрной розы, а также надпись - Black Rose atelier."
	icon_state = "mu88_horns"
	item_state = "mu88_horns"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'

///////////////////////////////////////////////

/obj/item/clothing/head/donator/bm/dm_pzgrnd_helmet
	name = "pionierkorps helmet"
	desc = "A sturdy helmet primarily designed for military engineers. It comes with goggles for protection against dust and debris. Inside, you can see the inscription \"DM Arms\"."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	icon_state = "pz_grenadierhelmet"
	item_state = "pz_grenadierhelmet"
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	armor_type = /datum/armor/none
	flags_inv = HIDEHAIR|HIDEEARS
	var/adjusted = FALSE

/obj/item/clothing/head/donator/bm/dm_pzgrnd_helmet/AltClick(mob/user)
	. = ..()
	adjusted = !adjusted
	flags_inv = adjusted ? (HIDEHAIR) : (HIDEHAIR|HIDEEARS)
	user.update_inv_head()
	to_chat(user, span_info("Вы поправили шлем, изменяя комфорт ваших ушей в нём."))

///////////////////////////////////////////////

/obj/item/clothing/head/donator/bm/gestapo
	name = "Truth Enforcer cap"
	desc = "Bring Justice..!~"
	icon_state = "gestapo_head"
	item_state = "gestapo_head"
	icon = 'modular_bluemoon/icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/hats.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_righthand.dmi'

///////////////////////////////////////////////

/obj/item/clothing/head/bee_cap
	name = "Aged Hat"
	desc = "Головной убор с сеткой, слегка прозрачную, но скрывающее ваше лико. На внутренней стороне этикетка - Furui.tm, свыше присутствуют застёжки для высвобождения ушей."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "bee_cap"
	item_state = "bee_cap"
	flags_inv = HIDEHAIR|HIDEEARS
	var/adjusted = FALSE
	var/list/poly_colors = list("#2A2A2A","#A52F29")

/obj/item/clothing/head/bee_cap/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 2)

/obj/item/clothing/head/bee_cap/AltClick(mob/user)
	. = ..()
	adjusted = !adjusted
	flags_inv = adjusted ? (HIDEHAIR) : (HIDEHAIR|HIDEEARS)
	user.update_inv_head()
	to_chat(user, span_info("Вы поправили головной убор, изменяя комфорт ваших ушей в нём."))

///////////////////////////////////////////////

/obj/item/clothing/head/empire_head
	name = "Katzen Helmet"
	desc = "Полиморфический шлем, не имеющий никакой защиты. На внутренней стороне этикетка - Furui.tm, свыше присутствуют застёжки для высвобождения ушей."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "empire_head"
	item_state = "empire_head"
	flags_inv = HIDEHAIR|HIDEEARS
	var/adjusted = FALSE
	var/list/poly_colors = list("#2A2A2A","#A52F29")

/obj/item/clothing/head/empire_head/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 2)

/obj/item/clothing/head/empire_head/AltClick(mob/user)
	. = ..()
	adjusted = !adjusted
	flags_inv = adjusted ? (HIDEHAIR) : (HIDEHAIR|HIDEEARS)
	user.update_inv_head()
	to_chat(user, span_info("Вы поправили головной убор, изменяя комфорт ваших ушей в нём."))

///////////////////////////////////////////////

/obj/item/clothing/head/helmet/sec/empire_head
	armor_type = /datum/armor/empire_head
	name = "Katzen Steel Helmet"
	desc = "Полиморфический шлем. На внутренней стороне этикетка - Furui.tm, свыше присутствуют застёжки для высвобождения ушей."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "empire_head"
	item_state = "empire_head"
	flags_inv = HIDEHAIR|HIDEEARS
	var/adjusted = FALSE
	var/list/poly_colors = list("#2A2A2A","#A52F29")

/obj/item/clothing/head/helmet/sec/empire_head/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 2)

/obj/item/clothing/head/helmet/sec/empire_head/AltClick(mob/user)
	. = ..()
	adjusted = !adjusted
	flags_inv = adjusted ? (HIDEHAIR) : (HIDEHAIR|HIDEEARS)
	user.update_inv_head()
	to_chat(user, span_info("Вы поправили головной убор, изменяя комфорт ваших ушей в нём."))

///////////////////////////////////////////////

/obj/item/clothing/head/helmet/sec/gosei
	armor_type = /datum/armor/none
	name = "Gosei.H.mk27"
	desc = "Безымянный шлем покрывающий лицо, предназначенный для защиты от внешних био-химических угроз, оснащённый внутривстроенным интерфейсом, съёмными батарейками, IFF опознавательными знаками"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "gosei"
	item_state = "gosei"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR
	unique_reskin = null

/obj/item/clothing/head/donator/bm/mark40k_helmet
	name = "Mark40k Armored Head plates"
	desc = "Система развёртываемых плит, предназначенных для вкручивания в голову или свободного ношения, правда будет болтаться на голове!"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "mark40k_helmet"
	item_state = "mark40k_helmet"
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	clothing_flags = ALLOWINTERNALS
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR
	unique_reskin = null

/obj/item/clothing/head/donator/bm/mark50k_helmet
	name = "Mark50k Armored Head plates"
	desc = "Система развёртываемых плит, предназначенных для вкручивания в голову или свободного ношения, правда будет болтаться на голове!"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "mark50k_helmet"
	item_state = "mark50k_helmet"
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	clothing_flags = ALLOWINTERNALS
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR
	unique_reskin = null

/obj/item/clothing/head/donator/bm/opssrt
	name = "OPS-SRT Helmet"
	desc = "Given to those, who served well"
	icon_state = "opssrt"
	item_state = "opssrt"
	icon = 'modular_bluemoon/icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/hats.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_righthand.dmi'
	clothing_flags = ALLOWINTERNALS
	flags_inv = HIDEEARS|HIDEHAIR|HIDEFACIALHAIR
	unique_reskin = null

///////////////////////////////////////////////

/obj/item/clothing/head/donator/bm/chetky_cap
	name = "sport cap"
	desc = "krutaya kepka."
	icon_state = "chetky_cap"
	item_state = "chetky_cap"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	var/flipped = FALSE

/obj/item/clothing/head/donator/bm/chetky_cap/AltClick(mob/user)
	. = ..()
	if(!user.canUseTopic(src, BE_CLOSE, ismonkey(user)))
		return
	flip(user)
	return TRUE

/obj/item/clothing/head/donator/bm/chetky_cap/dropped(mob/user)
	. = ..()
	icon_state = "chetky_cap"
	item_state = "chetky_cap"
	flipped = FALSE

/obj/item/clothing/head/donator/bm/chetky_cap/proc/flip(mob/user)
	if(!user.incapacitated())
		flipped = !flipped
		if(flipped)
			icon_state = "chetky_cap_flipped"
			item_state = "chetky_cap_flipped"
			to_chat(user, span_notice("Вы развернули кепку козырьком назад."))
		else
			icon_state = "chetky_cap"
			item_state = "chetky_cap"
			to_chat(user, span_notice("Вы надели кепку как обычно."))
		user.update_inv_head()

/obj/item/clothing/head/donator/bm/chetky_cap/examine(mob/user)
	. = ..()
	. += span_notice("Alt-click, чтобы развернуть кепку [flipped ? "вперёд" : "назад"].")

///////////////////////////////////////////////

/obj/item/clothing/head/donator/bm/fire_blossom
	name = "Fire blossom"
	desc = "Огненный цветок, растущий в дальних участках лаваленда при определённых условиях, не повторимых искусственно"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "fire_blossom"
	light_color = "#ff6929"
	light_power = 0.5
	light_range = 0.75

/obj/item/clothing/head/donator/bm/fire_blossom/Initialize(mapload)
	. = ..()
	set_light()

///////////////////////////////////////////////

/obj/item/clothing/head/helmet/sec/sallet
	name = "Helmet with visor"
	desc = "Standard helmet with a protective visor. When girls want to save face!"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "sec_helmet_zabralo"
	item_state = "sec_helmet_zabralo"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/head/helmet/sec/officer_hat
	name = "Officer’s beret"
	desc = "Want to stand out from the crowd? Grab this beret off an officer’s corpse!"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "officer_hat"
	item_state = "officer_hat"
	flags_inv = HIDEEARS //перезапись, чтобы берет не скрывал волосы
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

///////////////////////////////////////////////

/obj/item/clothing/head/donator/bm/kila_mask
	name = "Mask-1Щ 'Killa edition'"
	desc = "It's a strange helmet, doesn't protect you from anything."
	icon_state = "killa_mask"
	item_state = "killa_mask"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	flags_inv = HIDEFACIALHAIR|HIDEFACE|HIDEEYES|HIDEEARS|HIDEHAIR

///////////////////////////////////////////////

/obj/item/clothing/head/donator/bm/renory_helmet
	name = "Motorcycle Helmet"
	desc = "Ярко-жёлтый мотоциклетный шлем с кошачьими ушками."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "renory_helmet"
	item_state = "ygloves"
	flags_inv = HIDEFACIALHAIR|HIDEEARS|HIDEHAIR

/obj/item/clothing/head/donator/bm/stupid_cap
	name = "Propeller beanie"
	desc = "У нее есть мотоhчик! Она крутится... вж-ж-ж..."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "stupid_cap"
	item_state = "stupid_cap"

/obj/item/modkit/concord_riot_helmet_kit
	name = "Concord Riot Helmet Kit"
	desc = "A modkit for making a riot helmet into a Concord Riot Helmet."
	icon_state = "riot-helmet_kit"
	product = /obj/item/clothing/head/helmet/riot/concord_riot_helmet
	fromitem = list(/obj/item/clothing/head/helmet/riot)

/obj/item/clothing/head/helmet/riot/concord_riot_helmet
	name = "Concord Riot Helmet"
	desc = "Настоящий тактический комплекс, установленный в скромном корпусе. Не смотря на то, что шлем призван защищать голову, в первую очередь помогает избежать получения урона - встроенные системы этого шлема не только расширяют угол обзора владельца, но и заранее просчитывают траектории летящих предметов, и, в идеале - может сам нивелировать урон, используя внутреннюю систему физического противодействия, уменьшая урон по голове и следующие из него травмы шейных отделов позвонка. Вопреки укоренившемуся мнению, такой шлем почти не используется расой производителем, преимущественно уходя на экспорт."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "lapkee-helmet"
	flags_inv = HIDEFACE|HIDESNOUT
	visor_flags_inv = HIDEFACE|HIDESNOUT
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/clothing/head/helmet/riot/concord_riot_helmet)

/obj/item/clothing/head/donator/bm/custom_helmet
    name = "Custom helmet"
    desc = "An old helmet, well-built by an enthusiast. It looks like the real thing, but feels like a model because of how light it is. The plates have been removed, as has the electronics."
    icon = 'modular_bluemoon/icons/obj/clothing/head/helmet.dmi'
    mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/head/helmet.dmi'
    icon_state = "custom_helmet"
    item_state = "custom_helmet"
    toggle_message = "You pull the NVG down on"
    alt_toggle_message = "You push the NVG up on"
    can_toggle = 1
    flags_inv = HIDEEARS|HIDEHAIR
    actions_types = list(/datum/action/item_action/toggle)
    visor_flags_inv = HIDEFACE
    toggle_cooldown = 0
    flags_cover = HEADCOVERSEYES
    visor_flags_cover = HEADCOVERSEYES
    clothing_flags = null
    dog_fashion = null
    mutantrace_variation = STYLE_MUZZLE
    active_sound = 'sound/machines/closet_open.ogg'

/obj/item/clothing/head/donator/bm/custom_helmet/attack_self(mob/user)
    if(can_toggle && !user.incapacitated())
        if(world.time > cooldown + toggle_cooldown)
            cooldown = world.time
            up = !up
            flags_1 ^= visor_flags
            flags_inv ^= visor_flags_inv
            flags_cover ^= visor_flags_cover
            icon_state = "[replacetext("[icon_state]", "_up", "")][up ? "_up" : ""]"
            to_chat(user, "[up ? alt_toggle_message : toggle_message] \the [src]")

            user.update_inv_head()
            if(iscarbon(user))
                var/mob/living/carbon/C = user
                C.head_update(src, forced = 1)

            if(active_sound)
                if(up)
                    playsound(src.loc, "[active_sound]", 100, 0, 4)

/obj/item/clothing/head/donator/bm/commando_beret
	name = "Commando beret"
	desc = "In memory of Kovak."
	icon_state = "commando_beret"
	item_state = "commando_beret"
	unique_reskin = list(
		"Black" = list("icon_state" = "commando_beret", "item_state" = "commando_beret"),
		"Khaki" = list("icon_state" = "commando_beret_khaki", "item_state" = "commando_beret_khaki"),
		"Olive" = list("icon_state" = "commando_beret_olive", "item_state" = "commando_beret_olive"),
		"red" = list("icon_state" = "commando_beret_red", "item_state" = "commando_beret_red")
	)

/obj/item/clothing/head/donator/bm/hounskull_with_aventail
	name = "Hounskull With Aventail"
	desc = "A steel hounskull bascinet with a thick maille aventail secured to the inside. Just as a froggemund befits a knight in the tournaments, an aventailed bascinet befits a knight on the battlefield; unmatched in coverage, durability, and weight."
	icon = 'icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'icons/mob/clothing/head.dmi'
	icon_state = "visaventail"
	item_state = "visaventail"
	flags_inv = HIDEEARS|HIDEEYES|HIDEFACE|HIDESNOUT
	flags_cover = HEADCOVERSEYES | HEADCOVERSMOUTH
	strip_delay = 80
	dog_fashion = null
	can_toggle = TRUE
	toggle_message = "You pull the visor down on"
	alt_toggle_message = "You push the visor up on"
	actions_types = list(/datum/action/item_action/toggle)
	visor_flags_inv = HIDEEYES|HIDEFACE|HIDESNOUT
	visor_flags_cover = HEADCOVERSEYES | HEADCOVERSMOUTH
	toggle_cooldown = 0
	active_sound = 'sound/machines/closet_open.ogg'
	dynamic_hair_suffix = ""
	dynamic_fhair_suffix = ""
	var/detail_tag
	var/detail_color
	var/altdetail_tag
	var/altdetail_color

/obj/item/clothing/head/donator/bm/hounskull_with_aventail/examine(mob/user)
	. = ..()
	. += span_notice("You can add a <b>feather</b> for a colored plume, or a sheet of <b>cloth</b> for an orle.")

/obj/item/clothing/head/donator/bm/hounskull_with_aventail/attack_self(mob/user)
	if(can_toggle && !user.incapacitated())
		if(world.time > cooldown + toggle_cooldown)
			cooldown = world.time
			up = !up
			flags_inv ^= visor_flags_inv
			flags_cover ^= visor_flags_cover
			icon_state = "[initial(icon_state)][up ? "_t" : ""]"
			to_chat(user, "[up ? alt_toggle_message : toggle_message] \the [src]")
			update_icon()
			user.update_inv_head()
			if(iscarbon(user))
				var/mob/living/carbon/C = user
				C.head_update(src, forced = 1)
			if(active_sound && up)
				playsound(src.loc, active_sound, 100, 0, 4)

/obj/item/clothing/head/donator/bm/hounskull_with_aventail/attackby(obj/item/W, mob/living/user, params)
	. = ..()
	if(istype(W, /obj/item/feather) && !detail_tag)
		var/choice = tgui_input_list(user, "Выберите цвет.", "Плюмаж", GLOB.aventail_detail_colors + GLOB.aventail_pride_colors)
		if(!choice)
			return
		detail_color = (choice in GLOB.aventail_pride_colors) ? GLOB.aventail_pride_colors[choice] : GLOB.aventail_detail_colors[choice]
		detail_tag = "_detail"
		user.visible_message(span_warning("[user] adds [W] to [src]."))
		user.transferItemToLoc(W, src, FALSE, FALSE)
		qdel(W)
		update_icon()
		if(loc == user && ishuman(user))
			var/mob/living/carbon/H = user
			H.update_inv_head()
	if(istype(W, /obj/item/stack/sheet/cloth) && !altdetail_tag)
		var/obj/item/stack/sheet/cloth/C = W
		if(C.amount < 1)
			return
		var/choicealt = tgui_input_list(user, "Выберите цвет.", "Валик", GLOB.aventail_detail_colors + GLOB.aventail_pride_colors)
		if(!choicealt)
			return
		user.visible_message(span_warning("[user] adds [W] to [src]."))
		altdetail_color = (choicealt in GLOB.aventail_pride_colors) ? GLOB.aventail_pride_colors[choicealt] : GLOB.aventail_detail_colors[choicealt]
		altdetail_tag = "_detailalt"
		C.use(1)
		update_icon()
		if(loc == user && ishuman(user))
			var/mob/living/carbon/H = user
			H.update_inv_head()

/obj/item/clothing/head/donator/bm/hounskull_with_aventail/update_icon_state()
	icon_state = "[initial(icon_state)][up ? "_t" : ""]"

/obj/item/clothing/head/donator/bm/hounskull_with_aventail/update_icon()
	cut_overlays()
	update_icon_state()
	if(detail_tag)
		var/mutable_appearance/pic = mutable_appearance(icon(icon, "[icon_state][detail_tag]"))
		pic.appearance_flags = RESET_COLOR
		if(detail_color)
			pic.color = detail_color
		add_overlay(pic)
	if(altdetail_tag)
		var/mutable_appearance/pic2 = mutable_appearance(icon(icon, "[icon_state][altdetail_tag]"))
		pic2.appearance_flags = RESET_COLOR
		if(altdetail_color)
			pic2.color = altdetail_color
		add_overlay(pic2)

/obj/item/clothing/head/donator/bm/hounskull_with_aventail/worn_overlays(isinhands = FALSE, icon_file, used_state, style_flags = NONE)
	. = ..()
	if(isinhands)
		return
	if(detail_tag)
		var/mutable_appearance/pic = mutable_appearance(icon(icon_file, "[used_state][detail_tag]"))
		pic.appearance_flags = RESET_COLOR
		if(detail_color)
			pic.color = detail_color
		. += pic
	if(altdetail_tag)
		var/mutable_appearance/pic2 = mutable_appearance(icon(icon_file, "[used_state][altdetail_tag]"))
		pic2.appearance_flags = RESET_COLOR
		if(altdetail_color)
			pic2.color = altdetail_color
		. += pic2

/obj/item/clothing/head/helmet/riot/melatonin_helmet
	name = "Refurbished Concord Riot Helmet"
	desc = "Списанный и устаревший шлем противоударной защиты, некогда принадлежавший Небульскому Конкорду. Сам он выглядит как старая, возможно, дефектная модель, которую кропотливо восстанавливали вручную. Его защитные «уши» заметно отличаются по материалу и состоянию от остального корпуса — очевидно, их пришлось переделать, чтобы подогнать под анатомию Ликантропа. Несмотря на кустарный ремонт, шлем выглядит исключительно надежным и крепким. Внутри установлена простая операционная система, выводящая интерфейс на минималистичный дисплей теплого желтого оттенка, а само забрало оснащено функцией автоматического поднятия, избавляя от необходимости открывать его вручную."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "melatonin_helmet"
	item_state = "melatonin_helmet"
	flags_inv = HIDEEARS|HIDEFACE|HIDESNOUT
	visor_flags_inv = HIDEFACE|HIDESNOUT
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/clothing/head/helmet/riot/melatonin_helmet)

/obj/item/modkit/melatonin_riot_kit
	name = "Refurbished Concord Riot Helmet Kit"
	desc = "A modkit for making a riot helmet into a Refurbished Concord Riot Helmet."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "melatonin_modkit"
	product = /obj/item/clothing/head/helmet/riot/melatonin_helmet
	fromitem = list(/obj/item/clothing/head/helmet/riot)

/obj/item/clothing/head/helmet/sec/tau
	name = "Gugnir Helmet"
	desc = " Gungnir helmet with a binocular module. Typically used in conjunction with the Jaeger combat exoskeleton. The protective plates are heavily damaged and offer reduced protection; plate replacement is recommended."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "tau"
	item_state = "tau"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/clothing/head/helmet/sec/tau)

/obj/item/modkit/tau_helmet_kit
	name = "Gugnir Helmet Kit"
	desc = "A modkit for making a helmet into a Gugnir Helmet."
	icon = 'modular_splurt/icons/obj/clothing/reinforcekits.dmi'
	icon_state = "sec_armor_kit"
	product = /obj/item/clothing/head/helmet/sec/tau
	fromitem = list(/obj/item/clothing/head/helmet/sec)

/obj/item/clothing/head/donator/bm/pumpkin_cat
	name = "Pumpkin With Ears"
	desc = "Strange pumpkin with cat ears on top"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "pumpkin_cat"
	item_state = "pumpkin_cat"
	flags_inv = HIDEFACIALHAIR|HIDEEARS|HIDEHAIR

/obj/item/clothing/head/donator/bm/kumiko_ncr_helmet
	name = "NCR ranger helmet"
	desc = "Matching helmet for the NCR Ranger duster."
	icon_state = "ranger"
	item_state = "ranger"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	flags_inv = HIDEFACIALHAIR|HIDEFACE|HIDEEYES|HIDEEARS|HIDEHAIR
	unique_reskin = list(
		"Ranger" = list(
			"icon_state" = "ranger",
			"item_state" = "ranger",
			"name" = "NCR ranger helmet"
		),
		"Desert" = list(
			"icon_state" = "oldranger",
			"item_state" = "oldranger",
			"name" = "NCR desert ranger helmet"
		)
	)

/obj/item/clothing/head/helmet/riot/kumiko_ncr_riot_helmet
	name = "NCR elite desert ranger helmet"
	desc = "NCR ranger riot helmet"
	icon_state = "desert_ranger"
	item_state = "desert_ranger"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	flags_inv = HIDEFACIALHAIR|HIDEFACE|HIDEEYES|HIDEEARS|HIDEHAIR|HIDESNOUT

/obj/item/clothing/head/helmet/alt/kumiko_ncr_bulletproof_helmet
	name = "Custom NCR ranger helmet"
	desc = "NCR ranger bulletproof helmet"
	icon_state = "rangercustom"
	item_state = "rangercustom"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	flags_inv = HIDEFACIALHAIR|HIDEFACE|HIDEEYES|HIDEEARS|HIDEHAIR|HIDESNOUT

/obj/item/clothing/head/donator/bm/npc_label_hat
	name = "NPC label hat"
	desc = "Шляпа с большой надписью в стиле NPC. Кнопка действия меняет надпись, вторая — цвет: статичный или радужный перелив. Alt-клик открывает выбор цвета. Надпись светится в темноте и рисуется поверх объектов. В лодауте можно задать своё название и описание."
	icon = 'modular_bluemoon/icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/large-worn-icons/32x48/head.dmi'
	icon_state = "text_hey"
	item_state = "that"
	actions_types = list(
		/datum/action/item_action/npc_label_hat,
		/datum/action/item_action/npc_hat_color,
	)
	var/list/label_states = list(
		"Hey" = "text_hey",
		"Huh" = "text_huh",
		"UwU" = "text_uwu",
		"OwO" = "text_owo",
		"Kill" = "text_kill",
		"Rape" = "text_rape",
		"Heal" = "text_heal",
	)
	var/static_color = "#FFCC00"
	var/display_color = "#FFCC00"
	var/rainbow_active = FALSE
	var/rainbow_angle = 0
	var/rainbow_timer_id

/obj/item/clothing/head/donator/bm/npc_label_hat/Initialize(mapload)
	. = ..()
	update_icon()

/obj/item/clothing/head/donator/bm/npc_label_hat/Destroy()
	stop_rainbow_timer()
	return ..()

/obj/item/clothing/head/donator/bm/npc_label_hat/equipped(mob/user, slot, initial = FALSE)
	. = ..()
	if(rainbow_active && (slot & ITEM_SLOT_HEAD))
		start_rainbow_timer()

/obj/item/clothing/head/donator/bm/npc_label_hat/dropped(mob/user, silent = FALSE)
	. = ..()
	stop_rainbow_timer()

// Плоскости светящихся копий привязаны к этажу носителя при сборке, поэтому после перехода между этажами пересобираем надпись в руках, на голове или на полу.
/obj/item/clothing/head/donator/bm/npc_label_hat/onTransitZ(old_z, new_z)
	. = ..()
	if(!SSmapping.max_plane_offset || !new_z)
		return
	if(old_z && GET_Z_PLANE_OFFSET(old_z) == GET_Z_PLANE_OFFSET(new_z))
		return
	var/mob/holder = astype(loc, /mob)
	if(!holder)
		update_icon(UPDATE_OVERLAYS)
		return
	if(holder.is_holding(src))
		holder.update_inv_hands()
	else if(ishuman(holder))
		var/mob/living/carbon/human/wearer = holder
		if(wearer.head == src)
			wearer.update_inv_head()

/obj/item/clothing/head/donator/bm/npc_label_hat/update_overlays()
	. = ..()
	var/state = "[icon_state]-1"
	if(!icon_exists(icon, state))
		return
	. += label_appearances(icon, state)

/obj/item/clothing/head/donator/bm/npc_label_hat/worn_overlays(isinhands = FALSE, icon_file, used_state, style_flags = NONE)
	. = ..()
	if(isinhands || !used_state)
		return
	var/state = "[used_state]-1"
	if(!icon_exists(icon_file, state))
		return
	. += label_appearances(icon_file, state)

// Эмиссивная копия вырезает тьму и даёт блум, а копия на надсветовой плоскости рисуется
// настоящим цветом поверх всех объектов игрового плана, поэтому надпись не гаснет в
// темноте и не проваливается под цветы и растения. Обычная копия не нужна: она
// дублировала надпись на надсветовой плоскости.
/obj/item/clothing/head/donator/bm/npc_label_hat/proc/label_appearances(icon_file, label_state)
	var/mutable_appearance/glow = emissive_appearance(icon_file, label_state, layer = EMISSIVE_LAYER, appearance_flags = PIXEL_SCALE, offset_spokesman = src)
	var/mutable_appearance/above = mutable_appearance(icon_file, label_state, ABOVE_LIGHTING_LAYER + 0.5, ABOVE_LIGHTING_PLANE, appearance_flags = KEEP_APART | PIXEL_SCALE)
	SET_PLANE_EXPLICIT(above, ABOVE_LIGHTING_PLANE, src)
	above.color = display_color
	return list(glow, above)

/obj/item/clothing/head/donator/bm/npc_label_hat/proc/update_hat_icons()
	update_icon()
	if(ishuman(loc))
		var/mob/living/carbon/human/wearer = loc
		if(wearer.head == src)
			wearer.update_inv_head()

/obj/item/clothing/head/donator/bm/npc_label_hat/proc/set_display_color(new_color)
	display_color = new_color
	update_hat_icons()

/obj/item/clothing/head/donator/bm/npc_label_hat/proc/start_rainbow_timer()
	if(rainbow_timer_id)
		return
	rainbow_tick()
	rainbow_timer_id = addtimer(CALLBACK(src, PROC_REF(rainbow_tick)), 0.1 SECONDS, TIMER_LOOP | TIMER_STOPPABLE)

/obj/item/clothing/head/donator/bm/npc_label_hat/proc/stop_rainbow_timer()
	if(rainbow_timer_id)
		deltimer(rainbow_timer_id)
		rainbow_timer_id = null

/obj/item/clothing/head/donator/bm/npc_label_hat/proc/rainbow_tick()
	if(!rainbow_active || QDELETED(src))
		return
	rainbow_angle = (rainbow_angle + 15) % 360
	set_display_color(HSVtoRGB(hsv(AngleToHue(rainbow_angle), 255, 255)))

/obj/item/clothing/head/donator/bm/npc_label_hat/proc/stop_rainbow()
	rainbow_active = FALSE
	stop_rainbow_timer()
	set_display_color(static_color)

/obj/item/clothing/head/donator/bm/npc_label_hat/proc/start_rainbow()
	if(rainbow_active)
		return
	rainbow_active = TRUE
	if(ishuman(loc))
		var/mob/living/carbon/human/wearer = loc
		if(wearer.head == src)
			start_rainbow_timer()

/obj/item/clothing/head/donator/bm/npc_label_hat/proc/change_label(mob/user)
	var/choice = tgui_input_list(user, "Выберите надпись на шляпе.", "Надпись на шляпе", label_states)
	if(!choice || QDELETED(src) || QDELETED(user) || !user.canUseTopic(src, BE_CLOSE, NO_DEXTERY))
		return
	var/new_state = label_states[choice]
	if(!new_state || new_state == icon_state)
		return
	icon_state = new_state
	update_hat_icons()

/obj/item/clothing/head/donator/bm/npc_label_hat/proc/choose_color(mob/user)
	var/choice = tgui_input_list(user, "Выберите режим цвета.", "Цвет шляпы", list("Статичный цвет", "Радужный перелив"))
	if(!choice || QDELETED(src) || QDELETED(user) || !user.canUseTopic(src, BE_CLOSE, NO_DEXTERY))
		return
	if(choice == "Радужный перелив")
		if(rainbow_active)
			stop_rainbow()
		else
			start_rainbow()
		return
	var/new_color = tgui_input_color(user, "Выберите цвет шляпы.", "Цвет шляпы", static_color)
	if(!new_color || QDELETED(src) || QDELETED(user) || !user.canUseTopic(src, BE_CLOSE, NO_DEXTERY))
		return
	if(rainbow_active)
		stop_rainbow()
	static_color = sanitize_hexcolor(new_color, 6, TRUE, static_color)
	set_display_color(static_color)

/obj/item/clothing/head/donator/bm/npc_label_hat/AltClick(mob/user)
	. = ..()
	if(. || !user?.canUseTopic(src, BE_CLOSE, NO_DEXTERY))
		return
	choose_color(user)

/datum/action/item_action/npc_label_hat
	name = "Change label"

/datum/action/item_action/npc_hat_color
	name = "Change color"

/obj/item/clothing/head/donator/bm/npc_label_hat/ui_action_click(mob/user, actiontype)
	if(!user || !user.canUseTopic(src, BE_CLOSE, NO_DEXTERY))
		return
	if(istype(actiontype, /datum/action/item_action/npc_label_hat))
		change_label(user)
		return
	if(istype(actiontype, /datum/action/item_action/npc_hat_color))
		choose_color(user)
		return
	return ..()

/obj/item/clothing/head/donator/bm/husky_hat
	name = "Husky ice cap"
	desc = "Created by the paws of Ivy the Husky, this New Year’s hat conjures snowflakes around its wearer—without actually making them cold."
	icon_state = "husky_hat"
	item_state = "husky_hat"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
