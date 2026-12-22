//DS-2/Syndicate clothing.

/obj/item/clothing/suit/toggle/captains_parade/syndicate
	name = "syndicate captain's vest"
	desc = "Зловещий на вид жилет из усовершенствованной брони, надетый поверх черно-красной огнестойкой куртки. Золотой воротник и плечи означают, что он принадлежит высокопоставленному офицеру синдиката."
	icon = 'modular_bluemoon/icons/obj/clothing/syndie_edits/obj.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/obj/clothing/syndie_edits/worn.dmi'
	icon_state = "syndievest"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/toggle/captains_parade/syndicate/winter
	name = "syndicate captain's winter vest"
	desc = "Зловещий, но удобный на вид жилет из усовершенствованной брони, надеваемый поверх черно-красной огнестойкой куртки. Говорят, что этот мех достался волкам на ледяной луне."
	icon = 'modular_bluemoon/icons/obj/clothing/syndie_edits/obj.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/obj/clothing/syndie_edits/worn.dmi'
	icon_state = "syndievest_winter"
	body_parts_covered = CHEST|ARMS
	cold_protection = CHEST|GROIN|ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	resistance_flags = FIRE_PROOF

/obj/item/clothing/head/hats/warden/syndicate
	name = "Master At Arms' Police Hat"
	desc = "Модная полицейская фуражка с золотым значком, выдаваемая мастеру оружия. Защищает голову от ударов."
	icon = 'icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'icons/mob/clothing/head.dmi'
	icon_state = "policehelm_syndie"
	dog_fashion = null

/obj/item/clothing/head/helmet/swat/ds
	name = "SWAT helmet"
	desc = "Прочный и удобный шлем с небольшим крестом и надписью «IP» на наушнике."
	icon = 'icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'icons/mob/clothing/head.dmi'
	icon_state = "swat_ds"

/obj/item/clothing/head/beret/sec/syndicate
	name = "brig officer's beret"
	desc = "Стильный защитный берет, созданный компанией Interdyne Pharmaceuticals при помощи Мародеров Горлекса."
	icon_state = "beret_badge"

/obj/item/clothing/mask/gas/syndicate/ds
	name = "balaclava"
	desc = "Модная балаклава не заглушает голос, но пожаробезопасна и имеет миниатюрный ребризер для внутренних органов. Удобная загрузка!"
	icon_state = "balaclava_ds"
	flags_inv = HIDEHAIR|HIDEFACE|HIDEEARS|HIDEFACIALHAIR

/obj/item/clothing/mask/gas/sechailer/syndicate
	name = "Neck Gaiter"
	desc = "Для агента, желающего вести себя сдержанно, скрывая при этом свою личность. Имеет небольшой респиратор для использования с внутренними органами."
	actions_types = list(/datum/action/item_action/adjust)
	icon_state = "half_mask"
	flags_inv = HIDEFACE|HIDEFACIALHAIR

/obj/item/clothing/shoes/combat
	icon = 'icons/obj/clothing/shoes.dmi'
	mob_overlay_icon = 'icons/mob/clothing/feet.dmi'
	icon_state = "combat"

/obj/item/clothing/gloves/combat
	icon = 'icons/obj/clothing/gloves.dmi'
	mob_overlay_icon = 'icons/mob/clothing/hands.dmi'
	icon_state = "combat"

/obj/item/clothing/gloves/combat/wizard
	icon = 'icons/obj/clothing/gloves.dmi'
	mob_overlay_icon = null

/obj/item/clothing/gloves/tackler/combat/insulated
	icon = 'icons/obj/clothing/gloves.dmi'
	mob_overlay_icon = 'icons/mob/clothing/hands.dmi'
	icon_state = "combat"

/obj/item/clothing/gloves/krav_maga/combatglovesplus
	icon = 'icons/obj/clothing/gloves.dmi'
	mob_overlay_icon = 'icons/mob/clothing/hands.dmi'
	icon_state = "combat"

/obj/item/clothing/gloves/krav_maga/combatglovesplus/maa
	name = "master at arms' combat gloves"
	desc = "Набор боевых перчаток с красными костяшками пальцев, демонстрирующими преданность делу и скрывающими остатки крови после использования."
	icon_state = "maagloves"

/obj/item/storage/belt/security/webbing/ds
	name = "brig officer webbing"
	icon = 'icons/obj/clothing/belts.dmi'
	mob_overlay_icon = 'icons/mob/clothing/belt.dmi'
	icon_state = "webbingds"
	item_state = "webbingds"
	custom_premium_price = 450 // потому что это улучшенная версия пояса которая вмещает всё что нужно

/obj/item/storage/belt/security/webbing/ds/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_items = 7
	STR.max_w_class = WEIGHT_CLASS_NORMAL
	STR.can_hold = typecacheof(list(
		/obj/item/melee/baton,
		/obj/item/melee/classic_baton,
		/obj/item/grenade,
		/obj/item/reagent_containers/spray/pepper,
		/obj/item/restraints/handcuffs,
		/obj/item/assembly/flash/handheld,
		/obj/item/clothing/glasses,
		/obj/item/ammo_casing/shotgun,
		/obj/item/ammo_box,
		/obj/item/reagent_containers/food/snacks/donut,
		/obj/item/kitchen/knife/combat,
		/obj/item/flashlight/seclite,
		/obj/item/melee/classic_baton/telescopic,
		/obj/item/radio,
		/obj/item/clothing/gloves,
		/obj/item/restraints/legcuffs/bola,
		/obj/item/holosign_creator/security
		))

/obj/item/clothing/suit/armor/bulletproof/old
	icon = 'icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'icons/mob/clothing/suit.dmi'
	icon_state = "bulletproof-wm"
	tail_state = "hos"

/obj/item/clothing/under/syndicate/overalls
	name = "Utility Overalls Turtleneck"
	desc = "Пара элегантных комбинезонов с водолазкой под ними, пригодится как для инженерных, так и для ботанических работ."
	icon_state = "syndicate_overalls"
	can_adjust = TRUE

/obj/item/clothing/under/syndicate/overalls/skirt
	name = "Utility Overalls Skirtleneck"
	desc = "Пара элегантных комбинезонов с водолазкой под ними, на этот раз юбка, воздушная."
	icon_state = "syndicate_overallskirt"
	dying_key = DYE_REGISTRY_JUMPSKIRT
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/head/maid/syndicate
	name = "Tactical Maid Headband"
	desc = "Тактика."
	icon_state = "syndimaid_headband"
	icon = 'icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'icons/mob/clothing/head.dmi'

/obj/item/clothing/gloves/combat/maid
	name = "Combat Maid Sleeves"
	desc = "Эти «тактические» перчатки и нарукавники пожаробезопасны и электрически изолированы. Тепло в придачу."
	icon_state = "syndimaid_arms"

/obj/item/clothing/under/syndicate/maid
	name = "Tactical Maid Outfit"
	desc = "«Тактическая» водолазка с юбкой, выполненная по подобию наряда горничной. Почему у Синдиката они есть, вы никогда не узнаете."
	icon_state = "syndimaid"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	dying_key = DYE_REGISTRY_JUMPSKIRT
	can_adjust = FALSE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/syndicate/maid/Initialize(mapload)
	. = ..()
	var/obj/item/clothing/accessory/maidcorset/syndicate/A = new (src)
	attach_accessory(A)

/obj/item/clothing/under/syndicate/maid_revealing
	name = "Revealing Tactical Maid Outfit"
	desc = "«Тактическая» водолазка с юбкой, выполненная по подобию наряда горничной. Почему у Синдиката они есть, вы никогда не узнаете."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "maid_revealing"
	item_state = "maid_revealing"
	fitted = NO_FEMALE_UNIFORM
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	dying_key = DYE_REGISTRY_JUMPSKIRT
	can_adjust = FALSE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/accessory/maidcorset/syndicate
	name = "Syndicate Maid Apron"
	desc = "Практичный? Нет. Тактический? Тоже нет. Милый? Определенно да."
	icon = 'icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'icons/mob/clothing/accessories.dmi'
	icon_state = "syndimaid_corset"

/obj/item/clothing/head/soft/sec/syndicate
	name = "engine tech utility cover"
	desc = "Чехол для механика по двигателям, есть бирка с надписью «IP-DS-2»."
	icon = 'icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'icons/mob/clothing/head.dmi'
	icon_state = "dssoft"
	soft_type = "ds"

/obj/item/clothing/suit/hooded/wintercoat/syndicate
	name = "syndicate winter coat"
	desc = "Зловещее черное пальто с красными вставками и причудливая мантия, кажется, способны выдержать удар. Застежка-молния выглядит как трехглавая змея в форме буквы S, жуткая."
	icon = 'icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'icons/mob/clothing/suit.dmi'
	icon_state = "coatsyndie"
	item_state = "coatwinter"
	armor_type = /datum/armor/suit_syndicate
	hoodtype = /obj/item/clothing/head/hooded/winterhood/syndicate

/obj/item/clothing/suit/hooded/wintercoat/syndicate/Initialize(mapload)
	. = ..()
	// Один общий список на весь тип вместо личной копии каждому экземпляру. Прежнее
	// `allowed += GLOB.security_wintercoat_allowed` строило каждому синдикатскому коуту
	// собственный список на 1609 путей: + с ассоциативным списком раскладывает его в
	// плоский, так что копия ещё и теряла свойства типкэша. Соседние винтеркоуты
	// (miscellaneous.dm:749/765/793/812/1149) просто присваивают глобалку, но им нечего
	// терять - у них нет своих разрешённых предметов. Здесь есть, поэтому склеиваем один
	// раз в статик, сохраняя и базовые шесть, и полторы тысячи из глобалки.
	var/static/list/syndicate_wintercoat_allowed
	if(!syndicate_wintercoat_allowed)
		syndicate_wintercoat_allowed = GLOB.security_wintercoat_allowed.Copy()
		for(var/base_path in initial(allowed))
			syndicate_wintercoat_allowed[base_path] = TRUE
	allowed = syndicate_wintercoat_allowed

/obj/item/clothing/head/hooded/winterhood/syndicate
	desc = "Зловещий черный капюшон с броней."
	icon = 'icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'icons/mob/clothing/head.dmi'
	icon_state = "hood_syndie"
	armor_type = /datum/armor/security_and_syndicate_basic

/obj/item/clothing/suit/armor/vest/infiltrator/gorlex_harness
	name = "Engine Technician Harness"
	desc = "Кроваво-красная упряжь инженера-техника. Кажется, вы не можете найти ему применение, но кажется, что в некоторых местах он запечатывается магнитом."
	icon = 'icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'icons/mob/clothing/suit.dmi'
	icon_state = "gorlexharness"

/obj/item/storage/box/firingpins/syndicate
	name = "box of syndicate firing pins"
	desc = "Коробка, полная специальных ударников синдиката, которые позволяют использовать оружие с этими ударниками только оперативникам синдиката."

/obj/item/storage/box/firingpins/syndicate/PopulateContents()
	for(var/i in 1 to 5)
		new /obj/item/firing_pin/implant/pindicate(src)
