// SUNS faction wardrobe (personal skins for noterravija & dagran)
// Ported from Shiptest (code/modules/clothing/factions/suns.dm).
// Policy: donator loadout may only contain non-gameplay skins.
// Suits / gloves / glasses-with-HUD / welding visors / hoods are provided
// exclusively as conversion modkits for existing in-game items.

// //////////////////////////////////////////////////////// uniforms

/obj/item/clothing/under/syndicate/suns
	name = "SUNS formal suit"
	desc = "Эффектный сшитый на заказ костюм с фиолетовыми брюками. Обычно носят студенты в первой половине своего учебного пути."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/uniforms.dmi'
	icon_state = "suns_uniform1"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/syndicate/suns/uniform2
	name = "SUNS senior formal suit"
	desc = "Униформа, которую обычно носят студенты в последние годы учебы."
	icon_state = "suns_uniform2"

/obj/item/clothing/under/syndicate/suns/uniform3
	name = "SUNS graduate suit"
	desc = "Костюм, который обычно носят выпускники SUNS и преподаватели SUNS. Ты прошёл долгий путь, друг."
	icon_state = "suns_uniform3"

/obj/item/clothing/under/syndicate/suns/pkuniform
	name = "SUNS peacekeeper uniform"
	desc = "Униформа, разработанная для удобства передвижения как в классе, так и на границе."
	icon_state = "suns_pkuniform"

/obj/item/clothing/under/syndicate/suns/workerjumpsuit
	name = "SUNS work jumpsuit"
	desc = "Повседневная униформа, которую носят студенты и сотрудники для защиты от работы в синих воротничках."
	icon_state = "suns_workerjumpsuit"

/obj/item/clothing/under/syndicate/suns/captain
	name = "SUNS captain suit"
	desc = "Сложная униформа, позволяющая выделить высокопоставленных сотрудников академических кругов среди остальных."
	icon_state = "suns_captain"

/obj/item/clothing/under/syndicate/suns/xo
	name = "SUNS academic suit"
	desc = "Стиль костюма, который обычно носят академические сотрудники."
	icon_state = "suns_xo"

/obj/item/clothing/under/syndicate/suns/sciencejumpsuit
	name = "SUNS lab jumpsuit"
	desc = "Удобный костюм, предназначенный для защиты человека от воздействия вредных предметов."
	icon_state = "suns_sciencejumpsuit"

/obj/item/clothing/under/syndicate/suns/doctorscrubs
	name = "SUNS medical scrubs"
	desc = "Безопасные медицинские скрабы для работы как для профессионалов, так и для стажеров."
	icon_state = "suns_doctorscrubs"

// //////////////////////////////////////////////////////// hats (loadout, cosmetic only)

/obj/item/clothing/head/suns
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/head.dmi'

/obj/item/clothing/head/suns/staffberet
	name = "academic staff beret"
	desc = "Мягкий берет с пером пера чернильницы, снятым с производства. Если бы только он мог снова удерживать чернила."
	icon_state = "suns_xoberet"

/obj/item/clothing/head/suns/workerhelmet
	name = "SUNS worker helmet"
	desc = "Головной убор, используемый в опасных условиях труда для защиты головы."
	icon_state = "suns_workerhelmet"
	flags_inv = HIDEHAIR

/obj/item/clothing/head/suns/pkcap
	name = "SUNS peacekeeper cap"
	desc = "Черная кепка, которую носят наиболее эксцентричные миротворцы."
	icon_state = "suns_pkcap"

/obj/item/clothing/head/suns/surgerycap
	name = "SUNS surgery cap"
	desc = "Хирургическая шапочка, которую используют как студенты, так и специалисты."
	icon_state = "suns_doctorcap"
	flags_inv = HIDEHAIR

/obj/item/clothing/head/suns/captainbicorne
	name = "SUNS bicorne hat"
	desc = "Уникальная двурогая шляпа, вручаемая капитанам SUNS в знак академического старшинства."
	icon_state = "suns_captainbicorne"

/obj/item/clothing/head/suns/doctorhat
	name = "SUNS medical instructor hat"
	desc = "Шляпа, которую носят наиболее эксцентричный медицинский персонал."
	icon_state = "suns_doctorhat"

// //////////////////////////////////////////////////////// welding visors (modkit products)

/obj/item/clothing/head/welding/suns_visor
	name = "SUNS peacekeeper visor"
	desc = "Крепящийся на голову шлем, предназначенный для защиты находящихся на поле боя от яркого света, а также обеспечивающий подключение к системе жизнеобеспечения. Предупреждения на этом шлеме предполагают, что он не предназначен для полетов в космос."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/head.dmi'
	icon_state = "sunsvisor"
	item_state = "sunsvisor"

/obj/item/clothing/head/welding/suns_visor/hos
	name = "gilded SUNS peacekeeper visor"
	desc = "Крепящийся на голову шлем, предназначенный для защиты тех, кто находится на поле боя, имеет золотую подкладку, обозначающую ранг. Предупреждения на этом шлеме предполагают, что он не предназначен для полетов в космос."
	icon_state = "sunslpkvisor"
	item_state = "sunslpkvisor"

// //////////////////////////////////////////////////////// masks

/obj/item/clothing/mask/gas/suns
	name = "SUNS black gas mask"
	desc = "Черное лицевое покрытие, позволяющее пользователю подключиться к индивидуальному источнику газа. На удивление не очень хорошо предотвращает вдыхание газа."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/mask.dmi'
	icon_state = "suns_gasmask"

/obj/item/clothing/mask/surgical/suns
	name = "SUNS purple sterile mask"
	desc = "Стерильная маска, предназначенная для предотвращения распространения заболеваний. Теперь в фиолетовом! Симпатичный!"
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/mask.dmi'
	icon_state = "suns_sterile"

/obj/item/clothing/mask/breath/suns
	name = "SUNS half face mask"
	desc = "Плотно прилегающая маска, закрывающая ровно столько, сколько необходимо для подключения подачи воздуха."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/mask.dmi'
	icon_state = "suns_captainmask"

// //////////////////////////////////////////////////////// cloaks

/obj/item/clothing/neck/cloak/suns
	name = "SUNS short cloak"
	desc = "Его носят и молодые, и пожилые люди. Вы почти можете почувствовать академическую гордость."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/neck.dmi'
	icon_state = "suns_shouldercape"

/obj/item/clothing/neck/cloak/suns/xo
	name = "SUNS academic staff cloak"
	desc = "В этом плаще, который носят сотрудники SUNS, вы почти можете почувствовать запах всех плохих оценок, которые выставил этот плащ."
	icon_state = "suns_xocape"

/obj/item/clothing/neck/cloak/suns/cap
	name = "SUNS captain's cloak"
	desc = "Носят капитаны SUNS. Этот плащ имеет очень внушительную ауру."
	icon_state = "suns_captaincloak"

// //////////////////////////////////////////////////////// shoes

/obj/item/clothing/shoes/sneakers/suns
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/feet.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/feet.dmi'

/obj/item/clothing/shoes/sneakers/suns/doctorclogs
	name = "SUNS white clogs"
	desc = "Удобные сабо для общего использования."
	icon_state = "suns_doctorclogs"

/obj/item/clothing/shoes/combat/suns
	name = "SUNS fancy combat boots"
	desc = "Приличные боевые ботинки с тягой, которые носят высокопоставленные научные сотрудники."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/feet.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/feet.dmi'
	icon_state = "suns_captainboots"

/obj/item/clothing/shoes/jackboots/suns
	name = "SUNS work safe jackboots"
	desc = "Академические ботинки со стальным носком. Для тех, у кого физически тяжелые специальности."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/feet.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/feet.dmi'
	icon_state = "suns_jackboots"

/obj/item/clothing/shoes/jackboots/suns/long
	name = "SUNS peacekeeper longboots"
	desc = "Длинные ботинки, которые носят сотрудники академической службы безопасности и стажеры."
	icon_state = "suns_longboots"

/obj/item/clothing/shoes/laceup/suns
	name = "SUNS academy laceup shoes"
	desc = "Стандартные шнуровки от резидентской академии синдикатов."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/feet.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/feet.dmi'
	icon_state = "suns_laceups"

// //////////////////////////////////////////////////////// accessories

/obj/item/clothing/accessory/waistcoat/suns
	name = "SUNS waistcoat"
	desc = "Обычный жилет академического образца."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/accessory.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/accessory.dmi'
	icon_state = "suns_waistcoat"
	minimize_when_attached = TRUE

/obj/item/clothing/accessory/waistcoat/suns/ribbon
	name = "SUNS ribbon"
	desc = "Академический лук для тех, кто хочет чувствовать себя красиво."
	icon_state = "suns_ribbon"

/obj/item/clothing/accessory/waistcoat/suns/gembow
	name = "SUNS gem bow"
	desc = "Академический лук для случаев, когда вы хотите чувствовать себя ДЕЙСТВИТЕЛЬНО красиво."
	icon_state = "suns_gembow"

/obj/item/clothing/accessory/waistcoat/suns/poof
	name = "SUNS chest poof"
	desc = "Академический лук для тех, кто хочет почувствовать себя утонченным."
	icon_state = "suns_poof"

// //////////////////////////////////////////////////////// spacesuits & hardsuits (modkit products)

/obj/item/clothing/head/helmet/space/eva/suns
	name = "SUNS EVA helmet"
	desc = "Шлем академического стандарта EVA. Обычно используется для малобюджетных задач в космосе."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/head.dmi'
	icon_state = "suns_vachelm"
	item_state = "suns_vachelm"

/obj/item/clothing/suit/space/eva/suns
	name = "SUNS EVA suit"
	desc = "Костюм академического стандарта для выхода в открытый космос. Обычно используется для малобюджетных задач в космосе."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/suits.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/suits.dmi'
	icon_state = "suns_vacsuit"
	item_state = "suns_vacsuit"

/obj/item/clothing/head/helmet/space/hardsuit/security/suns
	name = "SUNS peacekeeper hardsuit helmet"
	desc = "Шлем скафандра академического стандарта, усиленный для миротворческих задач."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/head.dmi'
	icon_state = "hardsuit0-suns_pk"
	item_state = "hardsuit0-suns_pk"
	hardsuit_type = "suns_pk"
	unique_reskin = null

/obj/item/clothing/suit/space/hardsuit/security/suns
	name = "SUNS peacekeeper hardsuit"
	desc = "Скафандр академического стандарта, усиленный для миротворческих задач на границе."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/suits.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/suits.dmi'
	icon_state = "suns_pkhardsuit"
	item_state = "suns_pkhardsuit"
	hardsuit_type = "suns_pk"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/security/suns
	unique_reskin = null

/obj/item/clothing/head/helmet/space/hardsuit/mining/suns
	name = "SUNS industrial hardsuit helmet"
	desc = "Шлем скафандра академического стандарта, созданный для промышленных работ."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/head.dmi'
	icon_state = "hardsuit0-suns_mining"
	item_state = "hardsuit0-suns_mining"
	hardsuit_type = "suns_mining"

/obj/item/clothing/suit/space/hardsuit/mining/suns
	name = "SUNS industrial hardsuit"
	desc = "Скафандр академического стандарта, созданный для промышленных работ и раскопок."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/suits.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/suits.dmi'
	icon_state = "suns_miningsuit"
	item_state = "suns_miningsuit"
	hardsuit_type = "suns_mining"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/mining/suns

/obj/item/clothing/head/helmet/space/hardsuit/captain/suns
	name = "SUNS captain's hardsuit helmet"
	desc = "Бронированный космический шлем, белое стекло сбоку означает звание капитана."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/head.dmi'
	icon_state = "hardsuit0-suns_solgov"
	item_state = "hardsuit0-suns_solgov"
	hardsuit_type = "suns_solgov"

/obj/item/clothing/suit/space/hardsuit/captain/suns
	name = "SUNS captain's hardsuit"
	desc = "Хорошо декорированный космический костюм. Дизайн был разработан совместно SolGov и учеными SUNS."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/suits.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/suits.dmi'
	icon_state = "suns_commandsuit"
	item_state = "suns_commandsuit"
	hardsuit_type = "suns_solgov"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/captain/suns

// //////////////////////////////////////////////////////// armored coats (modkit products)
// Все скины наследуют от armor/vest и конвертятся из его стат-эквивалентных
// вариантов (peacekeeper/alt — см. harness_kit в fluffs/code/suit.dm).

/obj/item/clothing/suit/armor/vest/suns
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/suits.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/suits.dmi'
	dog_fashion = null

/obj/item/clothing/suit/armor/vest/suns/pkarmor
	name = "SUNS peacekeeper plating"
	desc = "Стандартный набор доспехов, предназначенный для миротворцев, прочный и стильный."
	icon_state = "suns_pkarmor"

/obj/item/clothing/suit/armor/vest/suns/hos
	name = "gilded SUNS peacekeeper plating"
	desc = "Набор тарелок, предназначенных для миротворцев, одновременно прочный и стильный. У этого есть золотая подкладка, обозначающая ранг."
	icon_state = "suns_lpkarmor"

/obj/item/clothing/suit/armor/vest/suns/greatcoat
	name = "SUNS peacekeeper greatcoat"
	desc = "Модный бронежилет, который носят эксцентричные миротворцы. Закрывать пальто социально неприемлемо."
	icon_state = "suns_greatcoat"

/obj/item/clothing/suit/armor/vest/suns/captaincoat
	name = "SUNS decorated academic coat"
	desc = "Бронированный плащ, предназначенный для капитанов САНС на границе. Идите вперед и распространяйте послание академии."
	icon_state = "suns_captaincoat"

/obj/item/clothing/suit/armor/vest/suns/xojacket
	name = "SUNS academic staff coat"
	desc = "Белый халат, используемый академическим персоналом SUNS. Он обозначает заместителя командира на корабле."
	icon_state = "suns_xojacket"

// //////////////////////////////////////////////////////// labcoats (modkit products)
// Каждый скин наследует от той разновидности labcoat, которую подменяет:
// обычный labcoat и CMO-лабрат — разные типы, киты и продукты тоже разные.
// Худ-лабатник не может наследовать от labcoat (механика капюшона живёт в
// suit/hooded), поэтому его характеристики совпадают с локальным labcoat явно.

/obj/item/clothing/suit/toggle/labcoat/suns
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/suits.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/suits.dmi'

/obj/item/clothing/suit/toggle/labcoat/suns/doctorlabcoat
	name = "SUNS doctor's labcoat"
	desc = "Стилизованный белый лабораторный халат, который часто носят медицинский персонал SUNS."
	icon_state = "suns_doctorlabcoat"

/obj/item/clothing/suit/toggle/labcoat/cmo/suns
	name = "SUNS medical instructor coat"
	desc = "Лабораторный халат, который часто носят наиболее эксцентричные медицинские инструкторы."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/suits.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/suits.dmi'
	icon_state = "suns_cmocoat"

/obj/item/clothing/head/hooded/winterhood/suns_labcoathood
	name = "SUNS labcoat hood"
	desc = "Капюшон защитит вас от разливов химикатов."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/head.dmi'
	icon_state = "suns_labcoathood"
	item_state = "suns_labcoathood"

/obj/item/clothing/suit/hooded/suns_labcoat
	name = "SUNS labcoat"
	desc = "Академический лабораторный халат, предназначенный для защиты пользователя от химических и нехимических разливов."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/suits.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/suits.dmi'
	icon_state = "suns_labcoat"
	item_state = "suns_labcoat"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/suns_labcoathood
	blood_overlay_type = "coat"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	species_exception = list(/datum/species/golem)
	allowed = list(
		/obj/item/analyzer,
		/obj/item/stack/medical,
		/obj/item/dnainjector,
		/obj/item/reagent_containers/dropper,
		/obj/item/reagent_containers/syringe,
		/obj/item/reagent_containers/hypospray,
		/obj/item/healthanalyzer,
		/obj/item/flashlight/pen,
		/obj/item/reagent_containers/glass/bottle,
		/obj/item/reagent_containers/glass/beaker,
		/obj/item/reagent_containers/pill,
		/obj/item/storage/pill_bottle,
		/obj/item/paper,
		/obj/item/melee/classic_baton/telescopic,
		/obj/item/soap,
		/obj/item/sensor_device,
		/obj/item/tank/internals/emergency_oxygen,
		/obj/item/tank/internals/plasmaman,
		)
	armor_type = /datum/armor/medical_coats
	togglename = "пуговицы"
	body_parts_covered = CHEST|ARMS

// //////////////////////////////////////////////////////// gloves (modkit products)

/obj/item/clothing/gloves/fingerless/suns
	name = "SUNS stitched fingerless gloves"
	desc = "Эти перчатки создают стиль, просто и ясно."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/hands.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/hands.dmi'
	icon_state = "suns_glovesfingerless"
	item_state = "suns_glovesfingerless"

/obj/item/clothing/gloves/color/black/suns
	name = "SUNS captain's gloves"
	desc = "Необычные черные перчатки для доверенных членов SUNS."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/hands.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/hands.dmi'
	icon_state = "suns_captaingloves"
	item_state = "suns_captaingloves"

/obj/item/clothing/gloves/color/white/suns
	name = "SUNS academic staff gloves"
	desc = "Белые перчатки, обеспечивающие хороший захват письменных принадлежностей."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/hands.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/hands.dmi'
	icon_state = "suns_xogloves"
	item_state = "suns_xogloves"

/obj/item/clothing/gloves/color/yellow/suns
	name = "SUNS insulated gloves"
	desc = "Академические перчатки с мягкой подкладкой, которые, мы надеемся, защитят студентов от посещения кабинета медсестры."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/hands.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/hands.dmi'
	icon_state = "suns_insulated"
	item_state = "suns_insulated"

/obj/item/clothing/gloves/color/latex/nitrile/suns
	name = "SUNS white nitrile gloves"
	desc = "Толстые стерильные белые перчатки длиной до локтей. Наночипы, передающие базовые фельдшерские знания, отключаются во время финальной недели."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/hands.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/hands.dmi'
	icon_state = "suns_latexgloves"
	item_state = "suns_latexgloves"

/obj/item/clothing/gloves/color/latex/nitrile/hsc/suns
	name = "SUNS white nitrile gloves"
	desc = "Толстые стерильные белые перчатки длиной до локтей. Наночипы, передающие базовые фельдшерские знания, отключаются во время финальной недели."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/hands.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/hands.dmi'
	icon_state = "suns_latexgloves"
	item_state = "suns_latexgloves"

/obj/item/clothing/gloves/tackler/dolphin/suns
	name = "SUNS peacekeeper tackle gloves"
	desc = "Гладкие перчатки для снастей, позволяющие парить по воздуху. Основная причина несчастных случаев на финальной неделе."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/hands.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/hands.dmi'
	icon_state = "suns_longglovesblack"
	item_state = "suns_longglovesblack"

// //////////////////////////////////////////////////////// eye masks (modkit products)
// Каждая маска наследует от тех очков, которые она подменяет
// (science goggles / health HUD / security HUD sunglasses).

/obj/item/clothing/glasses/science/suns
	name = "SUNS eye mask science goggles"
	desc = "Причудливая маска для защиты от разливов химических веществ. Он оснащен анализатором для сканирования предметов и реагентов."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/eyes.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/eyes.dmi'
	icon_state = "suns_sciencemask"
	item_state = "suns_sciencemask"
	glass_colour_type = /datum/client_colour/glass_colour/purple

/obj/item/clothing/glasses/hud/health/suns
	name = "SUNS eye mask health scanner HUD"
	desc = "Своеобразная маска, которую часто можно увидеть на академических мероприятиях. В нем есть линза HUD для здоровья."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/eyes.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/eyes.dmi'
	icon_state = "suns_doctormask"
	item_state = "suns_doctormask"
	glass_colour_type = /datum/client_colour/glass_colour/lightblue

/obj/item/clothing/glasses/hud/security/sunglasses/suns
	name = "SUNS eye mask security HUD"
	desc = "Своеобразная маска, которую часто можно увидеть на академических мероприятиях. Он обеспечивает проекционный дисплей, который сканирует видимых гуманоидов и предоставляет точные данные об их идентификационном статусе и записях безопасности."
	icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/obj/eyes.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/code/modules/suns/icons/mob/eyes.dmi'
	icon_state = "suns_pkmask"
	item_state = "suns_pkmask"
	glass_colour_type = /datum/client_colour/glass_colour/red

// //////////////////////////////////////////////////////// conversion modkits

/obj/item/modkit/suns_evasuit_kit
	name = "SUNS EVA suit Kit"
	desc = "Модкомплект для превращения гражданского костюма в выход в открытый космос в костюм SUNS для выхода в открытый космос."
	product = /obj/item/clothing/suit/space/eva/suns
	fromitem = list(/obj/item/clothing/suit/space/eva)

/obj/item/modkit/suns_evahelmet_kit
	name = "SUNS EVA helmet Kit"
	desc = "Модкомплект для превращения гражданского шлема EVA в шлем SUNS EVA."
	product = /obj/item/clothing/head/helmet/space/eva/suns
	fromitem = list(/obj/item/clothing/head/helmet/space/eva)

/obj/item/modkit/suns_pkhardsuit_kit
	name = "SUNS peacekeeper hardsuit Kit"
	desc = "Модкит для превращения скафандра охраны в скафандр миротворца SUNS."
	product = /obj/item/clothing/suit/space/hardsuit/security/suns
	fromitem = list(/obj/item/clothing/suit/space/hardsuit/security)

/obj/item/modkit/suns_mininghardsuit_kit
	name = "SUNS industrial hardsuit Kit"
	desc = "Модкит для превращения горнодобывающего скафандра в промышленный скафандр SUNS."
	product = /obj/item/clothing/suit/space/hardsuit/mining/suns
	fromitem = list(/obj/item/clothing/suit/space/hardsuit/mining)

/obj/item/modkit/suns_captainhardsuit_kit
	name = "SUNS captain's hardsuit Kit"
	desc = "Модкит для превращения капитанского скафандра SWAT в капитанский скафандр SUNS."
	product = /obj/item/clothing/suit/space/hardsuit/captain/suns
	fromitem = list(/obj/item/clothing/suit/space/hardsuit/captain)

/obj/item/modkit/suns_visor_kit
	name = "SUNS peacekeeper visor Kit"
	desc = "Модкомплект для превращения сварочного шлема в козырек миротворца SUNS."
	product = /obj/item/clothing/head/welding/suns_visor
	fromitem = list(/obj/item/clothing/head/welding)

/obj/item/modkit/suns_visor_hos_kit
	name = "Gilded SUNS peacekeeper visor Kit"
	desc = "Модкомплект для превращения сварочной каски в позолоченный козырек миротворца SUNS."
	product = /obj/item/clothing/head/welding/suns_visor/hos
	fromitem = list(/obj/item/clothing/head/welding)

/obj/item/modkit/suns_pkarmor_kit
	name = "SUNS peacekeeper plating Kit"
	desc = "Модкомплект для превращения бронежилета в обшивку миротворца SUNS."
	product = /obj/item/clothing/suit/armor/vest/suns/pkarmor
	fromitem = list(/obj/item/clothing/suit/armor/vest, /obj/item/clothing/suit/armor/vest/alt, /obj/item/clothing/suit/armor/vest/peacekeeper)

/obj/item/modkit/suns_pkarmor_hos_kit
	name = "Gilded SUNS peacekeeper plating Kit"
	desc = "Модкомплект для превращения бронежилета в позолоченную обшивку миротворца SUNS."
	product = /obj/item/clothing/suit/armor/vest/suns/hos
	fromitem = list(/obj/item/clothing/suit/armor/vest, /obj/item/clothing/suit/armor/vest/alt, /obj/item/clothing/suit/armor/vest/peacekeeper)

/obj/item/modkit/suns_greatcoat_kit
	name = "SUNS peacekeeper greatcoat Kit"
	desc = "Модкомплект для превращения бронежилета в шинель миротворца SUNS."
	product = /obj/item/clothing/suit/armor/vest/suns/greatcoat
	fromitem = list(/obj/item/clothing/suit/armor/vest, /obj/item/clothing/suit/armor/vest/alt, /obj/item/clothing/suit/armor/vest/peacekeeper)

/obj/item/modkit/suns_captaincoat_kit
	name = "SUNS decorated academic coat Kit"
	desc = "Модкомплект для превращения бронежилета в академическую куртку с декором SUNS."
	product = /obj/item/clothing/suit/armor/vest/suns/captaincoat
	fromitem = list(/obj/item/clothing/suit/armor/vest, /obj/item/clothing/suit/armor/vest/alt, /obj/item/clothing/suit/armor/vest/peacekeeper)

/obj/item/modkit/suns_xojacket_kit
	name = "SUNS academic staff coat Kit"
	desc = "Модкомплект для превращения бронежилета в пальто академического персонала SUNS."
	product = /obj/item/clothing/suit/armor/vest/suns/xojacket
	fromitem = list(/obj/item/clothing/suit/armor/vest, /obj/item/clothing/suit/armor/vest/alt, /obj/item/clothing/suit/armor/vest/peacekeeper)

/obj/item/modkit/suns_doctorlabcoat_kit
	name = "SUNS doctor's labcoat Kit"
	desc = "Модкит для превращения лабораторного халата в лабораторный халат врача SUNS."
	product = /obj/item/clothing/suit/toggle/labcoat/suns/doctorlabcoat
	fromitem = list(/obj/item/clothing/suit/toggle/labcoat)

/obj/item/modkit/suns_cmolabcoat_kit
	name = "SUNS medical instructor coat Kit"
	desc = "Комплект модификаций для превращения лабораторного халата CMO в халат медицинского инструктора SUNS."
	product = /obj/item/clothing/suit/toggle/labcoat/cmo/suns
	fromitem = list(/obj/item/clothing/suit/toggle/labcoat/cmo)

/obj/item/modkit/suns_hoodedlabcoat_kit
	name = "SUNS hooded labcoat Kit"
	desc = "Модкит для превращения лабораторного халата в лабораторный халат с капюшоном SUNS."
	product = /obj/item/clothing/suit/hooded/suns_labcoat
	fromitem = list(/obj/item/clothing/suit/toggle/labcoat, /obj/item/clothing/suit/toggle/labcoat/cmo)

/obj/item/modkit/suns_fingerless_kit
	name = "SUNS fingerless gloves Kit"
	desc = "Модкит для превращения перчаток без пальцев в сшитые SUNS перчатки без пальцев."
	product = /obj/item/clothing/gloves/fingerless/suns
	fromitem = list(/obj/item/clothing/gloves/fingerless)

/obj/item/modkit/suns_blackgloves_kit
	name = "SUNS captain's gloves Kit"
	desc = "Модкомплект для превращения черных перчаток в капитанские перчатки SUNS."
	product = /obj/item/clothing/gloves/color/black/suns
	fromitem = list(/obj/item/clothing/gloves/color/black)

/obj/item/modkit/suns_whitegloves_kit
	name = "SUNS academic staff gloves Kit"
	desc = "Модкомплект для превращения белых перчаток в перчатки академического персонала SUNS."
	product = /obj/item/clothing/gloves/color/white/suns
	fromitem = list(/obj/item/clothing/gloves/color/white)

/obj/item/modkit/suns_insulated_kit
	name = "SUNS insulated gloves Kit"
	desc = "Модкомплект для превращения утепленных перчаток в утепленные перчатки SUNS."
	product = /obj/item/clothing/gloves/color/yellow/suns
	fromitem = list(/obj/item/clothing/gloves/color/yellow)

/obj/item/modkit/suns_nitrile_kit
	name = "SUNS nitrile gloves Kit"
	desc = "Модкомплект для превращения нитриловых перчаток в белые нитриловые перчатки SUNS."
	product = /obj/item/clothing/gloves/color/latex/nitrile/suns
	fromitem = list(/obj/item/clothing/gloves/color/latex/nitrile)

/obj/item/modkit/suns_nitrile_hsc_kit
	name = "SUNS HSC nitrile gloves Kit"
	desc = "Комплект модификаций для превращения нитриловых перчаток HSC в белые нитриловые перчатки SUNS."
	product = /obj/item/clothing/gloves/color/latex/nitrile/hsc/suns
	fromitem = list(/obj/item/clothing/gloves/color/latex/nitrile/hsc)

/obj/item/modkit/suns_tackler_kit
	name = "SUNS peacekeeper tackle gloves Kit"
	desc = "Модкомплект для превращения перчаток для снастей дельфинов в перчатки для снастей миротворцев SUNS."
	product = /obj/item/clothing/gloves/tackler/dolphin/suns
	fromitem = list(/obj/item/clothing/gloves/tackler/dolphin)

/obj/item/modkit/suns_scienceglasses_kit
	name = "SUNS eye mask science goggles Kit"
	desc = "Модкомплект для превращения научных очков в научные очки с маской для глаз SUNS."
	product = /obj/item/clothing/glasses/science/suns
	fromitem = list(/obj/item/clothing/glasses/science)

/obj/item/modkit/suns_healthglasses_kit
	name = "SUNS eye mask health scanner HUD Kit"
	desc = "Модкит для превращения очков HUD сканера здоровья в HUD сканера здоровья маски для глаз SUNS."
	product = /obj/item/clothing/glasses/hud/health/suns
	fromitem = list(/obj/item/clothing/glasses/hud/health)

/obj/item/modkit/suns_securityglasses_kit
	name = "SUNS eye mask security HUD Kit"
	desc = "Модкит для превращения солнцезащитных очков HUD в HUD для маски для глаз SUNS."
	product = /obj/item/clothing/glasses/hud/security/sunglasses/suns
	fromitem = list(/obj/item/clothing/glasses/hud/security/sunglasses)

// //////////////////////////////////////////////////////// kit box

/obj/item/storage/box/suns_kit
	name = "SUNS kit"
	desc = "Военная коробка, содержащая полный набор комплектов для переоборудования SUNS."
	icon_state = "ammobox"

/obj/item/storage/box/suns_kit/PopulateContents()
	new /obj/item/modkit/suns_evasuit_kit(src)
	new /obj/item/modkit/suns_evahelmet_kit(src)
	new /obj/item/modkit/suns_pkhardsuit_kit(src)
	new /obj/item/modkit/suns_mininghardsuit_kit(src)
	new /obj/item/modkit/suns_captainhardsuit_kit(src)
	new /obj/item/modkit/suns_visor_kit(src)
	new /obj/item/modkit/suns_visor_hos_kit(src)
	new /obj/item/modkit/suns_pkarmor_kit(src)
	new /obj/item/modkit/suns_pkarmor_hos_kit(src)
	new /obj/item/modkit/suns_greatcoat_kit(src)
	new /obj/item/modkit/suns_captaincoat_kit(src)
	new /obj/item/modkit/suns_xojacket_kit(src)
	new /obj/item/modkit/suns_doctorlabcoat_kit(src)
	new /obj/item/modkit/suns_cmolabcoat_kit(src)
	new /obj/item/modkit/suns_hoodedlabcoat_kit(src)
	new /obj/item/modkit/suns_fingerless_kit(src)
	new /obj/item/modkit/suns_blackgloves_kit(src)
	new /obj/item/modkit/suns_whitegloves_kit(src)
	new /obj/item/modkit/suns_insulated_kit(src)
	new /obj/item/modkit/suns_nitrile_kit(src)
	new /obj/item/modkit/suns_nitrile_hsc_kit(src)
	new /obj/item/modkit/suns_tackler_kit(src)
	new /obj/item/modkit/suns_scienceglasses_kit(src)
	new /obj/item/modkit/suns_healthglasses_kit(src)
	new /obj/item/modkit/suns_securityglasses_kit(src)
