/obj/item/clothing/suit/donator/bm
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'


/obj/item/clothing/suit/hooded/bm/donator
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'

/obj/item/clothing/head/hooded/bm/donator
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'


/obj/item/clothing/suit/hooded/wintercoat/bm/donator
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'

/obj/item/clothing/head/hooded/winterhood/bm/donator
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'


/obj/item/clothing/suit/donator/bm/krieg_shinel
	name = "Шенель Крига"
	desc = "Поношенная экипировка гвардейца Корпуса Смерти \"КРИГ\"."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	icon_state = "krieg_shinel"
	item_state = "krieg_shinel"
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/donator/bm/lightning_holocloak
	name = "lightning holo-cloak"
	desc = "При надевании активируется странная голограмма, сама ткань плаща исчезает, а по всему телу начинают проецироваться молнии."
	icon_state = "lightning_holo"
	item_state = "welding-g"
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	unique_reskin = list(
		"Blue" = list(
			"icon_state" = "lightning_holo_blue",
			"item_state" = "lightning_holo_blue",
			"name" = "blue lightning holo-cloak"
		),
		"Pink" = list(
			"icon_state" = "lightning_holo_pink",
			"item_state" = "lightning_holo_pink",
			"name" = "pink lightning holo-cloak"
		),
		"Red" = list(
			"icon_state" = "lightning_holo_red",
			"item_state" = "lightning_holo_red",
			"name" = "red lightning holo-cloak"
		),
		"Yellow" = list(
			"icon_state" = "lightning_holo_yellow",
			"item_state" = "lightning_holo_yellow",
			"name" = "yellow lightning holo-cloak"
		)
	)

/obj/item/clothing/suit/donator/bm/cerberus_suit
	name = "Cerberus Coat"
	desc = "Бронированое пальто болотного цвета с кучей пуговиц. Ходят слухи, что новых уже давно не делают, а те что имеются - снимают с трупов для дальнейшего ношения. От него пованивает тухлым мясом."
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "cerberussuit_mob"
	item_state = "greatcoat"

/obj/item/clothing/suit/donator/bm/bishop_mantle
	name = "Bishop Mantle"
	desc = "Несмотря на бирку с ценником в девяноста девять, выглядит достаточно убедительно, чтобы считать носителя проповедником."
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "bishop_mantle"
	item_state = "greatcoat"

/obj/item/clothing/suit/donator/bm/censor_fem_suit
	name = "censor coat"
	desc = "Бронированная шинель... Или то что от неё осталось? Наручи и поножи отсутствуют, хотя должны иметься в комплекте. На всю грудь раскинуто красное полотно с рисунком чёрной птицы на нём."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/suits.dmi'
	icon_state = "censor_fem"
	item_state = "censor_fem"

/obj/item/modkit/Dina_Kit
	name = "Kikimora Suit Kit"
	desc = "Модкит для превращения скафандра Элитного Синдиката в Кикимору МК1."
	product = /obj/item/clothing/suit/space/hardsuit/security/kikimora
	fromitem = list(/obj/item/clothing/suit/space/hardsuit/security)

/obj/item/clothing/head/helmet/space/hardsuit/security/kikimora
	name = "ACS.Kikimora-MK2 Helmet"
	desc = "Модифицированный штатный Бронескафандр Лорданианских пилотов для ВКД даже в боевых условиях. Выполняет все необходимые от него функции."
	icon_state = "hardsuit0-kikimora"
	hardsuit_type = "kikimora"

/obj/item/clothing/suit/space/hardsuit/security/kikimora
	name = "ACS.Kikimora-MK2 Hardsuit"
	desc = "Модифицированный штатный Бронескафандр Лорданианских пилотов для ВКД даже в боевых условиях. Выполняет все необходимые от него функции."
	icon_state = "hardsuit0-kikimora"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/security/kikimora
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/donator/bm/angelo
	name = "angelo's trenchcoat"
	desc = "Тренч из плотной кожи с прошитыми красными краями на воротнике. Правое плечо украшено эгюийетом. На рукавах можно различить узоры в виде трехголовой гидры. Без сомнения, этот плащ достался владельцу как награда от высшего командования, как подтверждение его статуса. Интересный."
	icon_state = "angelo"
	item_state = "angelo"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/donator/bm/flektarn_montur
	name = "flektarn montur"
	desc = "Пятицветная взрывоопасная форма камуфляжной расцветки, украшенная золотыми погонами и различными боевыми наградами. Инициалы говорят вам, что он принадлежит Корухаундо Адориане О."
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "flektarn_montur"
	item_state = "flektarn_montur"

/obj/item/clothing/suit/donator/bm/sh_jacket
	name = "Shiro's Samurai Jacket"
	desc = "Легендарная куртка Сиро Сильверхэнда, которую он носил во времена самурая."
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "SH_jacket"
	item_state = "SH_jacket"
	unique_reskin = list(
		"Default" = list("icon_state" = "SH_jacket"),
		"Black" = list("icon_state" = "SH_jacket_B")
	)

/obj/item/clothing/suit/toggle/noonar // Наследуем от suit/toggle, чтобы можно было переключать состояние
	name = "Syndicate jacket"
	desc = "Синдикатовская куртка. Приятно пахнет пустыней и богемой."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "noonar"
	item_state = "noonar"
	togglename = "пуговицы"

/obj/item/clothing/suit/toggle/noonar/long
	name = "long Syndicate jacket"
	desc = "Синдикатовский тренч. Приятно пахнет пустыней и богемой."
	icon_state = "noonarlong"
	item_state = "noonarlong"

/obj/item/clothing/suit/donator/bm/sports_jacket
	name = "Sports Jacket"
	desc = "Это желтый."
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "sports_jacket"
	item_state = "sports_jacket"

/////

/obj/item/modkit/harness_kit
	name = "Harness Armor Kit"
	desc = "Модкомплект для превращения бронежилета в Harness Armor."
	product = /obj/item/clothing/suit/armor/vest/harness
	fromitem = list(/obj/item/clothing/suit/armor/vest/peacekeeper, /obj/item/clothing/suit/armor/vest/alt)


/obj/item/clothing/suit/armor/vest/harness // Наследуем от armor/vest, модифицируется только из комплекта для брони при клике по жилету
	name = "Harness Armor"
	desc = "Модифицированный бронежилет."
	icon_state = "harness_armor"
	item_state = "harness_armor"
	dog_fashion = null
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'

/obj/item/clothing/suit/donator/bm/ellys_hoodie
	name = "Ellys Mantle"
	desc = "Толстовка в серо-белой расцветке."
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "ellys_hoodie"
	item_state = "hostrench"

/obj/item/clothing/suit/bm/monolith_armor
	name = "Granite M1"
	desc = "Жилет комбинезон Гранит М1 от группы Монолит, производитель неизвестен. "
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	icon_state = "monolith_armor"
	item_state = "monolith_armor"
	blood_overlay_type = "armor"
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/armor/rohai_armor
	name = "Rohai Infantry Armor"
	desc = "Стандартный защитный комплект пехотинца Империи Рохай, изготовленный из полимеров, обычно плотно подстраивается под своего владельца. На обоих наплечниках можно увидеть символ с двумя ножами."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	icon_state = "rohai_armor"
	item_state = "rohai_armor"
	blood_overlay_type = "armor"
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/head/helmet/sec/rohai_helmet
	name = "Rohai Infantry helmet"
	desc = "Стандартный шлем Империи Рохай выполнен из полимерных материалов и имеет место для дополнительных модулей."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head32x48.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/acrador_helmet_32x48.dmi'
	icon_state = "rohai_helmet"
	item_state = "rohai_helmet"

/obj/item/clothing/suit/armor/rsa12
	name = "R-SA-12"
	desc = "Легкая броня диверсанта предназначена для обеспечения достаточной защиты при сохранении высокой степени свободы передвижения и скрытности, что важно для миссий, связанных с подрывной деятельностью, шпионажем или скрытным проникновением. Когда-то принадлежал церкви Асмалган, но теперь на груди изображена эмблема Рохай."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	icon_state = "rsa12"
	item_state = "rsa12"
	blood_overlay_type = "armor"
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/head/helmet/sec/rhsa12
	name = "R-HSA-12"
	desc = "Шлем диверсанта из легкого доспеха. Имеет полупрозрачное забрало, позволяющее скрыть личность диверсанта практически без потери защитных свойств. Сбоку имеется крепление для фонарика."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/acrador_helmet_32x48.dmi'
	icon_state = "rhsa12"
	item_state = "rhsa12"

/obj/item/clothing/suit/donator/bm/mark40k_armor
	name = "Mark40k Chest Armored Plates"
	desc = "Быстросъемные бронеплиты"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	icon_state = "mark40k_armor"
	item_state = "mark40k_armor"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	blood_overlay_type = "armor"
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/donator/bm/mark50k_armor
	name = "Mark50k Chest Armored Plates"
	desc = "Быстросъемные бронеплиты"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	icon_state = "mark50k_armor"
	item_state = "mark50k_armor"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	blood_overlay_type = "armor"
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/rank/security/officer/acradorsuit
	name = "Underarmor suit"
	desc= "Темный, облегающий костюм для ношения под твердыми пластинами. Он не ограничивает движения и защищает тело от натирания бронелистами."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	icon_state = "acradorsuit"
	item_state = "acradorsuit"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	can_adjust = FALSE

/obj/item/clothing/suit/bm/nri_mundir
	name = "Old mundir NRI"
	desc = "Описание: Старый мундир Новой Российской империи. Уставший, но готовый к бою, как в былые времена... На нем вышито имя - Злачек."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	icon_state = "nrimundir"
	item_state = "nrimundir"
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/donator/bm/opssrtarmor
	name = "OPS-SRT Armor"
	desc = "Несущая система пластин"
	icon_state = "opssrtarmor"
	item_state = "opssrtarmor"
	icon = 'modular_bluemoon/icons/obj/clothing/suits/armor.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suits/armor.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_righthand.dmi'
	blood_overlay_type = "armor"
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/armor/hos/dread_armor
	name = "Броня Судьи"
	desc = "Стандартный  бронежилет судьи из Мега-Города Солнечной Федерации. Броня покрывает плечи и большую часть тела. На наплечниках красуются орлы из скорее всего золота как и на левой части груди с ремнём где красуется значок с потертым именем Дредд. Вам кажется это имя знакомым. Эта броня так и веет чуством что вас защищает Закон."
	icon_state = "dread_armor"
	item_state = "dread_armor"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'

/obj/item/clothing/suit/armor/renegat
	name = "Peacekeeper Officer's Armor Renegat"
	desc = "Броня адлерских миротворцев. Есть несколько нашивок с указанием звания, похоже, это форма командиров. Его производит одноименный Адлерский военно-промышленный комплекс. Похоже, что его могут носить только высокопоставленные чиновники и он отмечен соответствующим буквенно-цифровым кодом."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	icon_state = "renegat"
	item_state = "renegat"
	blood_overlay_type = "armor"
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/head/helmet/sec/renegat
	name = "Peacekeeper Officer's Helmet Renegat"
	desc = "Шлем адлерских миротворцев. Есть несколько нашивок с указанием звания, похоже, это форма командиров. Его производит одноименный Адлерский военно-промышленный комплекс. Похоже, его могут носить только высокопоставленные чиновники, похоже, в него встроен специальный интерфейс идентификации свой-чужой."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "renegat"
	item_state = "renegat"
	can_flashlight = TRUE

/obj/item/clothing/suit/armor/armor_shield
	name = "Heavy Peacekeeper Armor Shield"
	desc = "Тяжелый бронекостюм адлерских миротворцев. Он более прочный, чем обычный вариант, идентификационный код указан под одной из пластин на броне, каждая пластина как будто предназначена для отражения удара, сигнализируя о силе на несколько сопутствующих пластин, уменьшая силу удара и наносимый урон. Броня хорошо прилегает к телу, но для обычного человека она относительно тяжелая, носить ее без имплантатов и тренировок кажется не лучшим вариантом. Кодировка Адлера на доспехах также облегчает их владельцам их идентификацию по одному и тому же коду доступа и представляет опасность для противников и мародеров."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	icon_state = "shield"
	item_state = "shield"
	blood_overlay_type = "armor"
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/head/helmet/sec/helmet_shield
	name = "Heavy Peacekeeper Helmet Shield"
	desc = "Тяжелый бронированный шлем миротворцев Адлера. Он вроде бы приспособлен для длительных и сложных операций, внутри мягкая подкладка под броню, снаружи прочные пластины и система опознавания свой-чужой. Спереди расположены дополнительные пластины для защиты головы."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "shield"
	item_state = "shield"
	can_flashlight = TRUE

/obj/item/clothing/head/helmet/sec/adler_skull
	name = "Tactical Skull Helmet"
	desc = "Тактический шлем пустынных охотников с планеты Российской Империи Тирана-1, легкий шлем для действий в жарких условиях, относительно защищает от песчаных бурь, пуль и ударов монстров, но немного сужает обзор. Кажется, что этот вариант больше похож на антропоморфный, но подойдет и обычному человеку. Обычно сами охотники выцарапывают на них свои инициалы, но этот никак не помечен."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "adler_skull"
	item_state = "adler_skull"

/obj/item/clothing/suit/bm/aki_les
	name = "L.E.S."
	desc = "Легкий экзоскелет. Экзоскелет для выполнения несложных работ с использованием пневмоусилителей и инженерной магии. Нет, он не соединяется с вашим позвоночником, но тоже к этому приспособлен. Иногда его используют в медицинских целях после травм позвоночника или нижних конечностей. Он может полностью заменить ваш старый кусок мяса современным аналогом."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	icon_state = "les"
	item_state = "les"
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/donator/bm/soviet_coat
    name = "Soviet coat"
    desc = "Красивая красная кожанная шуба, которая пахнет старостью, она довольно тёплая, но кажется её комфортно носить везде."
    icon_state = "soviet_trench"
    item_state = "soviet_trench"

/obj/item/clothing/suit/donator/bm/agentcape
    name = "Marketing agent's cape"
    desc = "Накидка рекламного агента пропитана запахом лапши быстрого приготовления."
    icon_state = "agentcape"
    item_state = "agentcape"


/obj/item/clothing/suit/donator/bm/agentcape
	name = "Marketing agent's cape"
	desc = "Накидка рекламного агента пропитана запахом лапши быстрого приготовления."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	icon_state = "agentcape"
	item_state = "agentcape"
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/donator/bm/SyndAngelicJaket
	name = "Angelic-made Syndicate parade Jacket"
	desc = "Парадный китель Синдиката, сшитый на заказ. Особый крой позволяет долго \
			носить его с комфортом, сохраняя силуэт. Компактный, изящный и блестящий. Слава Синдикату!"
	icon_state = "SyndAngelicJaket"
	item_state = "SyndAngelicJaket"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON


/obj/item/clothing/suit/armor/riot/chaplain/wh_armor
	name = "The Armor of the Dark Apostle"
	desc = "Красиво изготовленные доспехи для апостолов. Написан нечестивыми рунами и содержит записи для ужасных ритуалов. От самой брони исходит аура крови и влияния демонов."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	icon_state = "wh_armor"
	item_state = "wh_armor"
	mutantrace_variation = NOT_DIGITIGRADE

/obj/item/modkit/wharmor_kit
	name = "The Armor of the Dark Apostle modkit"
	desc = "Модкит для превращения доспеха капеллана в Доспех Темного Апостола."
	product = /obj/item/clothing/suit/armor/riot/chaplain/wh_armor
	fromitem = list(/obj/item/clothing/suit/armor/riot/chaplain, /obj/item/clothing/suit/armor/riot/chaplain/teutonic, /obj/item/clothing/suit/armor/riot/chaplain/teutonic/alt, /obj/item/clothing/suit/armor/riot/chaplain/hospitaller)

////////////////////////

/obj/item/clothing/suit/hazardvest/hahun_vest
	name = "field technician suit"
	desc = "Модифицированный иреллианский инженерный костюм с дополнительными слоями для защиты владельца от поражения электрическим током и холодной погоды, имеет встроенную третью руку и сварочный капюшон."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	icon_state = "hahun_vest"
	item_state = "hahun_vest"

/obj/item/clothing/suit/hooded/wintercoat/medical/hahun_exosuit
	name = "praxil Mk.6"
	desc = "Легкий экзокостюм, обеспечивающий высокую маневренность и быстроту реагирования. Praxil Mk.6 покрыт матово-зеленым биореактивным материалом, который меняет текстуру \
			для оптимального движения и адаптации к окружающей среде. Костюм имеет обтекаемую форму, с минимальными внешними швами, что создает цельный вид, повышающий скорость и гибкость владельца \
			. Интегрированные нейронные интерфейсы позволяют осуществлять прямой контроль над костюмом, делая каждое действие инстинктивным."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/large-worn-icons/32x48/suit.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	tail_suit_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/tails_digi.dmi'
	tail_state = "hahun_exosuit"
	icon_state = "hahun_exosuit"
	item_state = "hahun_exosuit"
	flags_inv = HIDESHOES|HIDEJUMPSUIT|HIDETAUR|HIDETAIL
	hoodtype = /obj/item/clothing/head/hooded/winterhood/hahun_exohood

/obj/item/clothing/head/hooded/winterhood/hahun_exohood
	name = "Praxil exosuit hood"
	desc = "Капюшон экзокостюма Праксил зеленого цвета."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = null
	icon_state = "hahun_exosuit_hood"
	alternate_worn_layer = ABOVE_HEAD_LAYER

////////////////////////

/obj/item/clothing/suit/armor/hos/trenchcoat/white
	name = "white armored trenchcoat"
	desc = "Белый бронекостюм. Бронепальто белого цвета для пай-мальчиков и девчонок НаноТрейзен."
	icon_state = "hos_trench_white"
	item_state = "hos_trench_white"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	unique_reskin = list()
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/donator/bm/echoes_jacket
    name = "Technical Jacket"
    desc = "Экзоскелет с офицерской курткой Синдиката Триглава."
    icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
    mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
    icon_state = "echoes_jacket"
    item_state = "echoes_jacket"
    body_parts_covered = CHEST
    mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/donator/bm/dark_montur
	name = "Dark Montur"
	desc = "Сдержанная, но властная униформа МИ-13 сшита из тяжелой матовой ткани темно-угольно-синего цвета, поглощающей окружающий свет. \
			Прилегающий крой подчеркивает силуэт владельца, не ограничивая движений."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	icon_state = "dark_montur"
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/donator/bm/noxscoutcoat
    name = "Military-Civilian Scout Coat"
    desc = "Специализированный военно-гражданский плащ с защитой первой категории, для решения различных типов задач. Внутри вшит номер - 228321."
    icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
    mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
    icon_state = "noxscoutcoat"
    item_state = "noxscoutcoat"
    body_parts_covered = CHEST
    mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

//-------cnaperdodo_items_START-------

//-------Suits-------
/obj/item/clothing/suit/hooded/bm/donator/cybercoat // Спрайты принадлежат cnaperdodo
	name = "Cybercoat"
	desc = "Странный халат с кибернетикой. Около него чуствуется странный металический привкус."
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	icon_state = "cybercoat"
	item_state = "cybercoat"
	body_parts_covered = CHEST|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	hoodtype = /obj/item/clothing/head/hooded/bm/donator/cybercoat

/obj/item/clothing/head/hooded/bm/donator/cybercoat // Спрайты принадлежат cnaperdodo
	name = "Cybercoat hood"
	icon_state = "hood_cybercoat"
	item_state = "hood_cybercoat"
	body_parts_covered = HEAD
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT
	rad_flags = RAD_NO_CONTAMINATE

// Спрайты принадлежат cnaperdodo
// /obj/item/clothing/head/donator/bm/hood_armored
// 	name = "Большой капюшон"
// 	desc = "Большой капюшон, используемый террористами и контробандистами для маскировки. Обеспечивает некоторую защиту головы благодаря прочным волокнам, используемым при производстве."
// 	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/cnaperdodo_hood_armored.dmi'
// 	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/cnaperdodo_hood_armored.dmi'
// 	icon_state = "hood_armored"
// 	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
// 	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
// 	item_state = "empire_head"
// 	body_parts_covered = HEAD
// 	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT
// 	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

// Спрайты принадлежат cnaperdodo
// /obj/item/clothing/suit/armor/donator/bm/rebel_armor
// 	name = "Кольчуга контрабандистов"
// 	desc = "Кольчуга контрабандистов, изготовленная из вареной кожи и некоторых современных бронепластин. Хотя это не самый мощный вид брони и примитивный по сравнению с большинством современных брони, он обеспечивает почти идеальную мобильность, что соответствует потребностям местных колонистов. Его также быстро надевают, легко прячут и дешево изготавливают в больших мастерских."
// 	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/cnaperdodo_rebel_armor.dmi'
// 	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/cnaperdodo_rebel_armor.dmi'
// 	icon_state = "rebel_armor_full"
// 	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
// 	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
// 	item_state = "officer_armor"
// 	body_parts_covered = CHEST|GROIN
// 	slowdown = 0
// 	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/armor/wy_expensive_fur_trenchcoat
    name = "Expensive trenchcoat"
    desc = "Пальто, предназначенное для исследования враждебных планет. Исследуйте новые миры стильно!"
    icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
    lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
    righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
    mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
    icon_state = "wy_expensive_fur_trenchcoat"
    item_state = "wy_expensive_fur_trenchcoat"
    body_parts_covered = CHEST
    mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/armor/wy_expensive_fur_trenchcoat_alt
    name = "Expensive trenchcoat"
    desc = "Пальто, предназначенное для исследования враждебных планет. Исследуйте новые миры стильно!"
    icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
    lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
    righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
    mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
    icon_state = "wy_expensive_fur_trenchcoat_alt"
    item_state = "wy_expensive_fur_trenchcoat_alt"
    body_parts_covered = CHEST
    mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/armor/vest/capcarapace/officer_armor
    name = "Officer’s Armor"
    desc = "Элитный офицерский доспех, предназначенный для защиты приоритетного личного состава."
    icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
    mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
    lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
    righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
    icon_state = "officer_armor"
    item_state = "officer_armor"
    body_parts_covered = CHEST
    mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/armor/vest/capcarapace/ppo_armor_strong_heavy
    name = "Heavy SPO Armor Set"
    desc = "Усиленный комплект брони СПО, созданный для защиты колоний от ксеноугроз."
    icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
    lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
    righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
    mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
    icon_state = "ppo_armor_strong_heavy"
    item_state = "ppo_armor_strong_heavy"
    body_parts_covered = CHEST
    mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

//-------cnaperdodo_items_END-------

///////////////////////////////////////////////////

/obj/item/clothing/suit/donator/bm/long_fancy_kimono
	name = "Long Fancy Kimono"
	desc = "Традиционный предмет одежды из Японии. Специальное издание."
	taur_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/large-worn-icons/32x64/suit_taur.dmi'
	icon_state = "long_fancy_kimono"
	item_state = "long_fancy_kimono"
	body_parts_covered = CHEST|GROIN|ARMS
	flags_inv = HIDEJUMPSUIT|HIDETAUR|HIDETAIL
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON|STYLE_PAW_TAURIC
	always_reskinnable = TRUE
	unique_reskin = list(
		"Standard" = list(
			RESKIN_ICON_STATE = "long_fancy_kimono"
		),
		"With butterfly" = list(
			RESKIN_ICON_STATE = "long_fancy_kimono_B"
		),
		"No belt" = list(
			RESKIN_ICON_STATE = "long_fancy_kimono_N"
		)
	)

#define NO_BOOTS_SKIN "No Boots"

/obj/item/clothing/suit/hooded/wintercoat/bm/donator/long_wintercoat
	name = "Long Winter Coat"
	desc = "Тяжелая меховая куртка со вставками из аэрогеля с металлическим покрытием, которые отлично сохраняют тепло."
	icon_state = "long_wintercoat"
	taur_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/large-worn-icons/32x64/suit_taur.dmi'
	lefthand_file = /obj/item/clothing/suit/hooded/wintercoat::lefthand_file
	righthand_file = /obj/item/clothing/suit/hooded/wintercoat::righthand_file
	flags_inv = HIDEJUMPSUIT|HIDETAUR|HIDETAIL
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON|STYLE_PAW_TAURIC|STYLE_SNEK_TAURIC
	body_parts_covered = CHEST|GROIN|LEGS|ARMS|HANDS|FEET
	cold_protection = CHEST|GROIN|LEGS|ARMS|HANDS|FEET
	heat_protection = CHEST|GROIN|LEGS|ARMS|HANDS|FEET
	hoodtype = /obj/item/clothing/head/hooded/winterhood/bm/donator/long_wintercoat
	no_t = TRUE
	unique_reskin = list(
		NO_BOOTS_SKIN = list(
			RESKIN_ICON_STATE = "long_wintercoat_noboots"
		),
		"With Boots" = list(
			RESKIN_ICON_STATE = "long_wintercoat"
		),
	)
	always_reskinnable = TRUE

/obj/item/clothing/suit/hooded/wintercoat/bm/donator/long_wintercoat/reskin_obj(mob/user)
	. = ..()
	if(current_skin == NO_BOOTS_SKIN)
		DISABLE_BITFIELD(flags_inv, HIDETAUR|HIDETAIL)
	else
		ENABLE_BITFIELD(flags_inv, HIDETAUR|HIDETAIL)

#undef NO_BOOTS_SKIN

/obj/item/clothing/head/hooded/winterhood/bm/donator/long_wintercoat
	icon_state = "long_winterhood"

/obj/item/clothing/suit/hooded/bm/donator/crimson_circuit
	name = "Crimson Circuit Suit"
	desc = "Облегающий чёрный костюм с графитовыми вставками и глубоким капюшоном. По алым полосам и тонкому кольцу между лопатками можно пустить бегущие огоньки."
	icon_state = "crimson_circuit"
	item_state = "crimson_circuit"
	taur_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/large-worn-icons/32x64/suit_taur.dmi'
	body_parts_covered = CHEST|GROIN|LEGS|ARMS|HANDS|FEET
	flags_inv = HIDEJUMPSUIT|HIDEGLOVES|HIDESHOES|HIDETAUR|HIDETAIL
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON|STYLE_PAW_TAURIC|STYLE_SNEK_TAURIC
	hoodtype = /obj/item/clothing/head/hooded/bm/donator/crimson_circuit
	no_t = TRUE
	actions_types = list(/datum/action/item_action/toggle_hood, /datum/action/item_action/polychromic/circuit)
	var/glow_enabled = TRUE
	var/list/stripe_tint

/obj/item/clothing/suit/hooded/bm/donator/crimson_circuit/Initialize(mapload)
	. = ..()
	update_icon(UPDATE_OVERLAYS)

/obj/item/clothing/suit/hooded/bm/donator/crimson_circuit/examine(mob/user)
	. = ..()
	. += span_notice("Ctrl-клик по костюму в инвентаре, чтобы [glow_enabled ? "выключить" : "включить"] подсветку и анимацию костюма и капюшона.")

/obj/item/clothing/suit/hooded/bm/donator/crimson_circuit/CtrlClick(mob/user)
	if(isturf(loc))
		return ..()
	if(!isliving(user) || !user.canUseTopic(src, BE_CLOSE, NO_DEXTERY, NO_TK, check_resting = FALSE))
		return
	var/atom/movable/holder = get_atom_on_turf(src, /mob)
	if(holder != user && (ismob(holder) || !user.CanReach(src)))
		return
	glow_enabled = !glow_enabled
	icon_state = glow_enabled ? initial(icon_state) : "[initial(icon_state)]_off"
	item_state = icon_state
	update_circuit()
	to_chat(user, span_notice("Вы [glow_enabled ? "включаете" : "выключаете"] подсветку костюма и капюшона."))
	return TRUE

/obj/item/clothing/suit/hooded/bm/donator/crimson_circuit/item_action_slot_check(slot, mob/user, datum/action/A)
	if(slot == ITEM_SLOT_HANDS && istype(A, /datum/action/item_action/polychromic/circuit))
		return TRUE
	return ..()

/obj/item/clothing/suit/hooded/bm/donator/crimson_circuit/ui_action_click(mob/user, action)
	var/datum/action/item_action/polychromic/circuit/picker = action
	if(!istype(picker))
		return ..()
	if(!picker.choose_color(user))
		return
	stripe_tint = picker.build_tint_matrix()
	update_circuit()

/obj/item/clothing/suit/hooded/bm/donator/crimson_circuit/update_overlays()
	. = ..()
	if(stripe_tint)
		. += mutable_appearance(icon, icon_state, color = stripe_tint)
	if(glow_enabled)
		. += emissive_appearance(icon, "[icon_state]_emissive", offset_spokesman = src)

// Дорожки сохраняют цвет и при выключенных огоньках.
/obj/item/clothing/suit/hooded/bm/donator/crimson_circuit/build_worn_icon(default_layer = 0, default_icon_file = null, isinhands = FALSE, femaleuniform = NO_FEMALE_UNIFORM, override_state, style_flags = NONE, use_mob_overlay_icon = TRUE, alpha_mask)
	. = ..()
	if(!.)
		return
	var/mutable_appearance/worn = .
	if(stripe_tint)
		worn.add_circuit_tint(stripe_tint)
	if(!glow_enabled)
		return
	var/glow_state = "[override_state || item_state || icon_state]_emissive"
	var/glow_icon = (!isinhands && use_mob_overlay_icon && mob_overlay_icon) ? mob_overlay_icon : default_icon_file
	return with_worn_glow(worn, glow_icon, glow_state, default_layer)

/obj/item/clothing/suit/hooded/bm/donator/crimson_circuit/proc/update_circuit()
	var/obj/item/clothing/head/hooded/bm/donator/crimson_circuit/circuit_hood = hood
	if(istype(circuit_hood) && !QDELETED(circuit_hood))
		circuit_hood.icon_state = "hood_[icon_state]"
		circuit_hood.stripe_tint = stripe_tint
		circuit_hood.update_icon(UPDATE_OVERLAYS)
		circuit_hood.update_slot_icon()
	update_icon(UPDATE_OVERLAYS)
	update_action_buttons()
	var/mob/holder = astype(loc, /mob)
	if(holder?.is_holding(src))
		holder.update_inv_hands()
	else
		update_slot_icon()

// Свечение на теле переезжает вместе с блокерами, в руках оно вложено в спрайт предмета.
/obj/item/clothing/suit/hooded/bm/donator/crimson_circuit/onTransitZ(old_z, new_z)
	. = ..()
	if(!SSmapping.max_plane_offset || !new_z || !ismob(loc) || !glow_enabled)
		return
	if(old_z && GET_Z_PLANE_OFFSET(old_z) == GET_Z_PLANE_OFFSET(new_z))
		return
	var/mob/holder = loc
	if(holder.is_holding(src))
		holder.update_inv_hands()

/obj/item/clothing/head/hooded/bm/donator/crimson_circuit
	name = "Crimson Circuit Hood"
	desc = "Глубокий чёрный капюшон. Цветная полоса обрамляет лицо, а от неё через макушку к затылку тянутся две световые дорожки."
	icon_state = "hood_crimson_circuit"
	item_state = null
	flags_inv = HIDEHAIR|HIDEEARS
	var/list/stripe_tint

/obj/item/clothing/head/hooded/bm/donator/crimson_circuit/Initialize(mapload)
	. = ..()
	var/obj/item/clothing/suit/hooded/bm/donator/crimson_circuit/suit = loc
	if(istype(suit))
		icon_state = "hood_[suit.icon_state]"
		stripe_tint = suit.stripe_tint
	update_icon(UPDATE_OVERLAYS)

/obj/item/clothing/head/hooded/bm/donator/crimson_circuit/update_overlays()
	. = ..()
	if(stripe_tint)
		. += mutable_appearance(icon, icon_state, color = stripe_tint)
	if(icon_state == initial(icon_state))
		. += emissive_appearance(icon, "[icon_state]_emissive", offset_spokesman = src)

/obj/item/clothing/head/hooded/bm/donator/crimson_circuit/build_worn_icon(default_layer = 0, default_icon_file = null, isinhands = FALSE, femaleuniform = NO_FEMALE_UNIFORM, override_state, style_flags = NONE, use_mob_overlay_icon = TRUE, alpha_mask)
	. = ..()
	var/mutable_appearance/worn = .
	if(stripe_tint && worn)
		worn.add_circuit_tint(stripe_tint)
	if(!isinhands && worn?.icon_state == initial(icon_state))
		return with_worn_glow(worn, worn.icon, "[worn.icon_state]_emissive", default_layer)

/obj/item/clothing/suit/hooded/wintercoat/bm/donator/orbital_hospitaller
	name = "Orbital Hospitaller's winter coat"
	desc = "Длинная чёрная куртка бригмедика с бордовой подкладкой и пластинчатыми наручами. Под воротником из белого меха поблёскивает алая застёжка. Между лопатками вышит белый крест."
	icon_state = "orbital_hospitaller_coat"
	item_state = "orbital_hospitaller_coat"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/bm/donator/orbital_hospitaller
	no_t = TRUE

/obj/item/clothing/head/hooded/winterhood/bm/donator/orbital_hospitaller
	name = "Orbital Hospitaller's winter hood"
	desc = "Глубокий чёрный капюшон с алой каймой и серебристой отделкой. Острый мыс нависает над глазами, оставляя лицо в тени."
	icon_state = "orbital_hospitaller_hood"

///////////////////////////////////////////////////

/obj/item/clothing/suit/donator/bm/ranger_coat
	name = "Ranger Coat"
	desc = "Эта броня военного образца является модификацией боевой брони и изначально предназначалась для специальных подразделений полиции. Броня представляет собой знакомый по предыдущим версиям брони бронежилет с многослойными композитными бронелистами, обеспечивающими свободу движений. Шею пользователя закрывает специальный воротник из того же композитного материала. На воротнике доспеха, защищающего шею, можно увидеть номер, который является личным идентификационным номером офицера."
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "ranger_coat"
	item_state = "ranger_coat"

/obj/item/clothing/suit/donator/bm/mu88
	name = "M.U. 88 New hope coat"
	desc = "Длинный плащ полевого медицинского сотрудника службы безопасности. Внутренняя часть имеет прослойку подвижного кевлара, от чего не стесняет движения носителя, немного весит и обладает базовой защитой от пулевых, режущих и колющих видов повреждений. Дополнительно имеется множество карманов и различного рода ремешков для хранения и переноски разнообразного медицинских расходников и обороудования. В одном из внутренних карманов расположился логотип производителя, в виде чёрной розы, а также надпись - Black Rose atelier."
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	icon_state = "mu88"
	item_state = "mu88"

///////////////////////////////////////////////

/obj/item/clothing/suit/donator/bm/dm_pzgrnd_suit
	name = "motorized infantry jacket"
	desc = "Просторная куртка, предназначенная для подразделений сопровождения автомобилей. Он имеет множество карманов и прочный кожаный ремень! На этикетке внутри имеется надпись \"DM Arms\"."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "pz_grenadierjacket"
	item_state = "pz_grenadierjacket"

///////////////////////////////////////////////

/obj/item/clothing/suit/donator/bm/apronchef_red
	name = "Gubby Family Apron"
	desc = "Ярко красный фартук с чёрно белыми узорами, немного потрёпан временем"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	blood_overlay_type = "armor"
	body_parts_covered = CHEST|GROIN
	icon_state = "apronchef_red"
	item_state = "apronchef_red"
	allowed = list(/obj/item/kitchen)

///////////////////////////////////////////////

/obj/item/clothing/suit/toggle/shark
	name = "Shark Pajamas"
	desc = "Мягкая пижама в форме акулы, правда, мило?"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/suit_digi.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE
	flags_inv = HIDEJUMPSUIT
	icon_state = "shark"
	item_state = "bluewizrobe"
	togglename = "пуговицы"

///////////////////////////////////////////////

/obj/item/clothing/suit/donator/bm/lsweater
	name = "Sweater"
	desc = "Свитер, принадлежащий какой-то лисе"
	icon_state = "lsweater_0"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|GROIN|ARMS
	always_reskinnable = TRUE
	unique_reskin = list(
		"Buttoned" = list("icon_state" = "lsweater_0"),
		"Decollete" = list("icon_state" = "lsweater_1"),
		"Unbuttoned" = list("icon_state" = "lsweater_2"),
		"Knot on the waist" = list("icon_state" = "lsweater_3")
	)

/obj/item/clothing/suit/donator/bm/lsweater/reskin_obj(mob/user)
	switch(current_skin)
		if("Buttoned")
			body_parts_covered = CHEST|GROIN|ARMS
		if("Decollete")
			body_parts_covered = GROIN|ARMS
		if("Unbuttoned")
			body_parts_covered = ARMS
		if("Knot on the waist")
			body_parts_covered = GROIN
	user.update_inv_wear_suit()
	user.update_body(TRUE)

/obj/item/clothing/suit/donator/bm/lsweater/CtrlClick(mob/user)
	. = ..()
	if (!(item_flags & IN_INVENTORY))
		return

	if(!isliving(user) || !user.canUseTopic(src, BE_CLOSE, ismonkey(user)))
		return

	var/desired_layer = tgui_input_number(user, "Выставить слой одежды", "Слой отображения", SUIT_LAYER, UNDERWEAR_LAYER, HEAD_LAYER)
	if(!desired_layer)
		return
	alternate_worn_layer = desired_layer
	user.update_inv_wear_suit()

///////////////////////////////////////////////

/obj/item/clothing/suit/donator/bm/cultist_poly
	name = "Aged Robe"
	desc = "Роба пахнующая пылью и до невозможного современна"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	blood_overlay_type = "armor"
	body_parts_covered = CHEST|GROIN|ARMS
	icon_state = "cultist_poly"
	item_state = "cultist_poly"
	var/list/poly_colors = list("#2A2A2A","#A52F29")

/obj/item/clothing/suit/donator/bm/cultist_poly/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#2A2A2A", "#A52F29"), 2)

///////////////////////////////////////////////

/obj/item/clothing/suit/empire_suit
	name = "Katzen Suit"
	desc = "Современный дизайн, попытайтесь пойти в штыковую!"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	blood_overlay_type = "armor"
	body_parts_covered = CHEST|GROIN|ARMS
	icon_state = "empire_suit"
	item_state = "empire_suit"
	var/list/poly_colors = list("#2A2A2A", "#A52F29", "#eeaf28")

/obj/item/clothing/suit/empire_suit/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#2A2A2A", "#A52F29", "#eeaf28"), 3)

///////////////////////////////////////////////

/obj/item/clothing/suit/poly_poncho
	name = "Poly Poncho"
	desc = "Поли, блядь, пончо"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_righthand.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	blood_overlay_type = "armor"
	body_parts_covered = CHEST|GROIN
	icon_state = "poly_poncho"
	item_state = "poly_poncho"
	var/list/poly_colors = list("#ffffff")

/obj/item/clothing/suit/poly_poncho/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 1)

///////////////////////////////////////////////

/obj/item/clothing/suit/poly_armored_poncho
	name = "Poly Nanotech Poncho"
	desc = "Поли, блядь, пончо"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_righthand.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	blood_overlay_type = "armor"
	body_parts_covered = CHEST|GROIN
	icon_state = "poly_armored_poncho"
	item_state = "poly_armored_poncho"
	var/list/poly_colors = list("#2A2A2A", "#A52F29")

/obj/item/clothing/suit/poly_armored_poncho/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#2A2A2A", "#A52F29"), 2)

///////////////////////////////////////////////

//Убрать наследование от captains_parade, потому что это общий предмет донаторки без рестриктов
/obj/item/clothing/suit/toggle/captains_parade/hos_formal/officerian_coat
	name = "Poly Coat"
	desc = "Пальто из полихромной кожи"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	blood_overlay_type = "coat"
	icon_state = "officerian_coat"
	item_state = "officerian_coat"
	armor_type = /datum/armor/miner_and_officer_coats
	var/list/poly_colors = list("#2A2A2A", "#A52F29")

/obj/item/clothing/suit/toggle/captains_parade/hos_formal/officerian_coat/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#2A2A2A", "#A52F29"), 2)

///////////////////////////////////////////////

/obj/item/clothing/suit/toggle/captains_parade/hos_formal/officerian_coat_oversized
	name = "Poly Oversized Coat"
	desc = "Немного оверсайз-пальто из полихромной кожи"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	blood_overlay_type = "coat"
	icon_state = "officerian_coat_oversized"
	item_state = "officerian_coat_oversized"
	armor_type = /datum/armor/miner_and_officer_coats
	var/list/poly_colors = list("#2A2A2A", "#A52F29")

/obj/item/clothing/suit/toggle/captains_parade/hos_formal/officerian_coat_oversized/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#2A2A2A", "#A52F29"), 2)

///////////////////////////////////////////////

/obj/item/clothing/suit/donator/bm/chetky_g3jacket
	name = "track jacket"
	desc = "крутая куртка."
	icon_state = "chetky_g3jacket"
	item_state = "chetky_g3jacket"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

///////////////////////////////////////////////////

/obj/item/clothing/suit/donator/bm/sf_coat
	name = "S.F. Coat"
	desc = "Это пальто потрясающее, не правда ли?"
	icon_state = "sf_coat"
	item_state = "sf_coat"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

///////////////////////////////////////////////////

/obj/item/clothing/suit/toggle/cropped_jacket_main
	name = "Cropped jacket"
	desc = "Укороченная куртка"
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "cropped_jacket_main"
	item_state = "brownjsuit"
	togglename = "стиль"

/obj/item/clothing/suit/shoulder_sweater
	name = "Off shoulder sweater"
	desc = "Укороченная куртка"
	icon_state = "shoulder_sweater_main"
	item_state = "shoulder_sweater_main"
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/donator/bm/kladmenuwu_sweater
	name = "Worm Sweater"
	desc = "Это очень мягкий и теплый свитер с пришитыми на рукавах бантиками."
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|ARMS
	icon_state = "kladmenuwu_sweater"

/obj/item/clothing/suit/donator/bm/kladmenuwu_sweater/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#FFDDD5","#FFDDD5"), 2)

/obj/item/clothing/suit/toggle/captains_parade/blood_shinel
	name = "crimson aristocracy shinel"
	desc = "Дорогая, напоминающая военную шинель, выполненная в бордовых тонах, прошитая золотыми нитками, дополненная такими же янтарными пуговицами."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	body_parts_covered = CHEST|GROIN|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "blood_shinel"
	item_state = "blood_shinel"

///////////////////////////////////////////////////

/obj/item/clothing/suit/donator/bm/torn_veil
	name = "Shimmering torn veil"
	desc = "Голубая, с переливом в тёмный оттенок, вуаль. Немного порванная."
	icon_state = "torn_veil"
	item_state = "torn_veil"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/hooded/wintercoat/mountaineering_jacket
    name = "Mountaineering jacket"
    desc = "Куртка из плотного качественного материала. На этикетке написано: «Сделано в Таркове». На второй этикетке имеется надпись «Харр». Он навевает воспоминания о человеке по прозвищу Штурман."
    icon_state = "mountaineering_jacket"
    item_state = "mountaineering_jacket"
    icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
    mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
    hoodtype = /obj/item/clothing/head/hooded/winterhood/mountaineering_jacket

/obj/item/clothing/head/hooded/winterhood/mountaineering_jacket
    name = "Mountaineering hood"
    desc = "Капюшон, прикрепленный к тяжелой альпинистской куртке."
    icon_state = "mountaineering_hood"

/obj/item/clothing/head/helmet/sec/wypmchelmet
	name = "Arctic PMC helmet"
	desc = "Шлем, используемый частной военизированной организацией, имеющий утепленную конструкцию для холодного климата. Он включает в себя дополнительное покрытие для защиты от агрессивных кислот."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "wypmc_helmet"
	item_state = "wypmc_helmet"
	can_flashlight = TRUE

/obj/item/modkit/wypmchelmet
	name = "Arctic PMC helmet Kit"
	desc = "Модкит для превращения шлемов Elite sec/inteq в шлем Arctic PMC."
	product = /obj/item/clothing/head/helmet/sec/wypmchelmet
	fromitem = list(/obj/item/clothing/head/helmet/blueshirt, /obj/item/clothing/head/helmet/sec, /obj/item/clothing/head/helmet/inteq)

/obj/item/clothing/suit/armor/vest/wypmcjacket
	name = "Arctic PMC armored jacket"
	desc = "Бронекуртка частной военной организации утепленной конструкции для холодного климата. В его состав входит дополнительный слой синтетических полимеров для защиты от агрессивных кислот."
	icon_state = "wypmc_jacket"
	item_state = "wypmc_jacket"
	dog_fashion = null
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'

/obj/item/modkit/wypmcjacket
	name = "Arctic jacket kit"
	desc = "Модкит для изготовления бронежилетов sec/inteq в бронежилет ЧВК Арктики."
	product = /obj/item/clothing/suit/armor/vest/wypmcjacket
	fromitem = list(/obj/item/clothing/suit/armor/vest/peacekeeper, /obj/item/clothing/suit/armor/vest/alt, /obj/item/clothing/suit/armor/inteq)

/obj/item/clothing/head/donator/bm/wypmcberet
	name = "Field officer arctic PMC beret"
	desc = "Берет, предназначенный для офицеров частной военной организации, действующих в условиях холодного климата, имеет не только теплоизоляцию, но и защитную полимерную подкладку для защиты от агрессивных кислот."
	icon_state = "wypmc_beret"
	item_state = "wypmc_beret"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'

/obj/item/modkit/wypmcberet
	name = "Field officer arctic PMC beret kit"
	desc = "Модкомплект для превращения берета sec/inteq в комплект берета полевого офицера арктической ЧВК."
	product = /obj/item/clothing/head/donator/bm/wypmcberet
	fromitem = list(/obj/item/clothing/head/beret/sec, /obj/item/clothing/head/beret/sec/peacekeeper, /obj/item/clothing/head/HoS/inteq_vanguard, /obj/item/clothing/head/HoS/inteq_honorable_vanguard)

/obj/item/clothing/head/donator/bm/wypmcmedicalhat
	name = "Medical officer arctic PMC hat"
	desc = "Утепленная шапка медицинского работника частной военной организации. Даже здесь кислотную защиту не обошли вниманием... в чем может быть причина такого беспокойства?"
	icon_state = "wypmcmedical_hat"
	item_state = "wypmcmedical_hat"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'

/obj/item/clothing/suit/donator/bm/kumiko_ncr_duster
	name = "NCR ranger duster"
	desc = "Высокотехнологичная броня, используемая рейнджерами-ветеранами НКР. У этого нет брони."
	icon_state = "ranger"
	item_state = "ranger"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	unique_reskin = list(
		"Recon" = list(
			"icon_state" = "duster_recon_t",
			"item_state" = "duster_recon_t",
			"name" = "NCR recon duster"
		),
		"Combat" = list(
			"icon_state" = "combatduster",
			"item_state" = "combatduster",
			"name" = "NCR combat duster"
		),
		"Desert" = list(
			"icon_state" = "desert_ranger",
			"item_state" = "desert_ranger",
			"name" = "NCR desert duster"
		),
		"Veteran" = list(
			"icon_state" = "ranger",
			"item_state" = "ranger",
			"name" = "NCR ranger duster"
		),
		"Price" = list(
			"icon_state" = "price_ranger",
			"item_state" = "price_ranger",
			"name" = "NCR price duster"
		)
	)

/obj/item/clothing/suit/armor/riot/kumiko_ncr_elite_desert
	name = "NCR ranger elite desert duster"
	desc = "Модернизированная версия стандартного защитного снаряжения с усиленной защитой от ближнего боя."
	icon_state = "elite_riot"
	item_state = "elite_riot"
	tail_state = ""
	flags_inv = NONE
	unique_reskin = null
	taur_types_icon_whitelist = alist()
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/armor/bulletproof/kumiko_ncr_custom
	name = "NCR custom duster"
	desc = "Эти доспехи, которые носили члены Корпуса морской пехоты США во время кампании Янцзы, попали в руки рейнджеров пустыни."
	icon_state = "rigscustom_suit"
	item_state = "rigscustom_suit"
	tail_state = ""
	flags_inv = NONE
	unique_reskin = null
	taur_types_icon_whitelist = alist()
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/armor/vest/alt/kumiko_ncr_ranger
	name = "NCR ranger duster"
	desc = "Высокотехнологичная броня, используемая рейнджерами-ветеранами НКР."
	icon_state = "reclaimed_desert_ranger"
	item_state = "reclaimed_desert_ranger"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

/obj/item/modkit/light_plate_carrier
	name = "Light plate carrier Armor Kit"
	desc = "Модкомплект для превращения бронежилета в лёгкую пластинчатую броню."
	product = /obj/item/clothing/suit/armor/vest/light_plate_carrier
	fromitem = list(/obj/item/clothing/suit/armor/vest/peacekeeper, /obj/item/clothing/suit/armor/vest/alt)

/obj/item/clothing/suit/armor/vest/light_plate_carrier
	name = "Light plate carrier"
	desc = "Эргономичный держатель тарелок производства Hephaestus Industries. По сути, тот же носитель пластин, который вы просите в арсенале, но без подсумков и со вставленным набором более легких пластин."
	icon_state = "light_plate_carrier"
	item_state = "light_plate_carrier"
	dog_fashion = null
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	unique_reskin = list(
		"Black" = list("icon_state" = "light_plate_carrier", "item_state" = "light_plate_carrier"),
		"Tan" = list("icon_state" = "light_plate_carrier_tan", "item_state" = "light_plate_carrier_tan"),
		"Navy" = list("icon_state" = "light_plate_carrier_navy", "item_state" = "light_plate_carrier_navy"),
		"Green" = list("icon_state" = "light_plate_carrier_green", "item_state" = "light_plate_carrier_green")
	)

/obj/item/clothing/suit/donator/bm/melatonin_coat
	name = "Lycanthrope's Worn Coat"
	desc = "Потрепанная временем кожаная куртка с ремнями на рукавах, серебристыми клёпками и порванным швом у правого плеча. Украшена нашивкой-полумесяцем и оснащена наплечной кобурой. От неё за версту разит табачным дымом и перегаром."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit_digi.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/suit_digi.dmi'
	icon_state = "melatonin-carrier-coat-0"

/obj/item/clothing/suit/donator/bm/melatonin_coat/equipped(mob/user, slot)
	. = ..()
	if(slot != ITEM_SLOT_OCLOTHING)
		return
	update_icon()

/obj/item/clothing/suit/donator/bm/melatonin_coat/update_icon_state()
	. = ..()
	icon_state = "melatonin-carrier-coat-0"
	if(!istype(loc, /mob/living/carbon/human))
		return
	var/mob/living/carbon/human/wearer = loc
	var/obj/item/organ/genital/breasts/breast = wearer.getorganslot(ORGAN_SLOT_BREASTS)
	var/breast_size = clamp(round(breast?.size || 0), 0, 9)
	icon_state = "melatonin-carrier-coat-[breast_size]"
	wearer.update_inv_wear_suit()
	wearer.update_body()

/obj/item/clothing/suit/armor/hos/platecarrier/melatonin_carrier
	name = "Lycanthrope's Reinforced Coat"
	desc = "Тяжелая кожаная куртка со следами долгого износа. Ткань на груди и спине заметно уплотнена — изнутри она прошита защитным слоем кевлара. По швам и воротнику куртки идут массивные клёпки из серебристого металла, а на рукавах затянуты грубые ремни. Шов между рукавом и правым плечом небрежно порван, обнажая подкладку, а чуть ниже пришита нашивка в форме полумесяца. Из-под потертой кожаной кобуры на плече отчетливо несет стойким запахом сигаретного дыма и перегара."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit_digi.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/suit_digi.dmi'
	icon_state = "melatonin-carrier-coat-0"
	body_parts_covered = CHEST|GROIN|ARMS
	unique_reskin = list()
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/clothing/suit/armor/hos/platecarrier/melatonin_carrier)

/obj/item/clothing/suit/armor/hos/platecarrier/melatonin_carrier/equipped(mob/user, slot)
	. = ..()
	update_icon()

/obj/item/clothing/suit/armor/hos/platecarrier/melatonin_carrier/update_icon_state()
	. = ..()
	icon_state = "melatonin-carrier-coat-0"
	if(!istype(loc, /mob/living/carbon/human))
		return
	var/mob/living/carbon/human/wearer = loc
	var/obj/item/organ/genital/breasts/breast = wearer.getorganslot(ORGAN_SLOT_BREASTS)
	var/breast_size = clamp(round(breast?.size || 0), 0, 9)
	icon_state = "melatonin-carrier-coat-[breast_size]"
	wearer.update_inv_wear_suit()
	wearer.update_body()

/obj/item/modkit/melatonin_carrier_kit
	name = "Lycanthrope's Reinforced Coat Kit"
	desc = "Модкомплект для превращения пластинчатого носителя в усиленное пальто ликантропа."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "melatonin_modkit"
	product = /obj/item/clothing/suit/armor/hos/platecarrier/melatonin_carrier
	fromitem = list(/obj/item/clothing/suit/armor/hos/platecarrier)

/obj/item/modkit/melatonin_carrier_kit/pre_attack(atom/target, mob/living/user, params, attackchain_flags, damage_multiplier) // Модкит ложился внутрь плитки, пробуем починить меняя afterattack на pre_attack
	if(istype(target, product))
		to_chat(user, span_warning("[target] is already modified!"))
		return TRUE

	if(target.type in fromitem)
		var/loc_to_spawn = target.loc || get_turf(target)
		var/atom/movable/result = new product
		user.visible_message(span_warning("[user] modifies [target]!"), span_warning("You modify the [target]!"))
		qdel(target)
		qdel(src)
		if(ismob(loc_to_spawn))
			var/mob/M = loc_to_spawn
			M.put_in_hands(result)
		else
			result.forceMove(loc_to_spawn)
	else
		to_chat(user, span_warning("You can't modify [target] with this kit!"))
	return TRUE

/obj/item/modkit/lapkee_carrier_kit
	name = "Modified concord armored coat Kit"
	desc = "Модкит для превращения пластинчатого носителя в бронежилет «Модифицированный Конкорд»."
	icon_state = "plate-carrier_kit"
	product = /obj/item/clothing/suit/armor/hos/platecarrier/lapkee_carrier
	fromitem = list(/obj/item/clothing/suit/armor/hos/platecarrier)

/obj/item/modkit/lapkee_carrier_kit/pre_attack(atom/target, mob/living/user, params, attackchain_flags, damage_multiplier) // Модкит ложился внутрь плитки, пробуем починить меняя afterattack на pre_attack
	if(istype(target, product))
		to_chat(user, span_warning("[target] is already modified!"))
		return TRUE

	if(target.type in fromitem)
		var/loc_to_spawn = target.loc || get_turf(target)
		var/atom/movable/result = new product
		user.visible_message(span_warning("[user] modifies [target]!"), span_warning("You modify the [target]!"))
		qdel(target)
		qdel(src)
		if(ismob(loc_to_spawn))
			var/mob/M = loc_to_spawn
			M.put_in_hands(result)
		else
			result.forceMove(loc_to_spawn)
	else
		to_chat(user, span_warning("You can't modify [target] with this kit!"))
	return TRUE

/obj/item/clothing/suit/armor/hos/platecarrier/lapkee_carrier
	name = "Modified concord armored coat"
	desc = "Часть линейки защитного снаряжения для оперативных групп касари, активно работающих в зонах повышенной аномальной активности, радиологических, бактериологических или химических угроз. Применяется там, где невозможно выполнение, например, исследований без физического присутствия представителей вида, или где использование иных средств защиты невозможно. В связи с посредственными отношениями между расой касари и многими другими видами, этот халат оснащён качественными бронепластинами в области груди, системами отслеживания жизненных показателей и, в полной комплектации - системами жизнеобеспечения, бункером, манипулятором и экстренными химическими запасами."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit_digi.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/suit_digi.dmi'
	icon_state = "lapkee-carrier-top"
	unique_reskin = list()
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/clothing/suit/armor/hos/platecarrier/lapkee_carrier)

/obj/item/clothing/suit/armor/hos/platecarrier/lapkee_carrier/equipped(mob/user, slot) //оверрайдим этот прок, дабы у нас вызывалась обнова иконки в момент одевания
	. = ..()
	update_icon()

/obj/item/clothing/suit/armor/hos/platecarrier/lapkee_carrier/update_icon_state()
	. = ..()
	icon_state = "lapkee-carrier-top"
	if(!istype(loc, /mob/living/carbon/human))
		return
	var/mob/living/carbon/human/wearer = loc
	var/obj/item/organ/genital/breasts/breast = wearer.getorganslot(ORGAN_SLOT_BREASTS)
	var/breast_size = clamp(round(breast?.size || 0), 0, 9)
	icon_state = "lapkee-carrier-coat-[breast_size]"
	wearer.update_inv_wear_suit()
	wearer.update_body()

/obj/item/clothing/suit/armor/vest/alt/tau
	name = "Jaeger Combat Exoskeleton MK.1"
	desc = "Боевой экзоскелет Jaeger MK.1. Предназначен для размещения различных модульных компонентов брони и систем поддержки. Эта модель оснащена наплечниками EOD, туловищем Мьёльнира и наколенниками Hell Diver. Модуль освещения и хранения, похоже, сломан, а бронеплиты сильно повреждены, что обеспечивает меньшую защиту по сравнению с их исходным состоянием. В броне также имеется пустой слот для модуля брони, совместимого со всеми модулями брони TerraGov."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	icon_state = "tau"
	blood_overlay_type = "armor"
	body_parts_covered = CHEST
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/clothing/suit/armor/vest/alt/tau)

/obj/item/modkit/tau_armor_kit
	name = "Jaeger armor Kit"
	desc = "Модкит для превращения бронежилета в боевой экзоскелет Jaeger MK.1."
	icon = 'modular_splurt/icons/obj/clothing/reinforcekits.dmi'
	icon_state = "sec_armor_kit"
	product = /obj/item/clothing/suit/armor/vest/alt/tau
	fromitem = list(/obj/item/clothing/suit/armor/vest/alt)

/obj/item/clothing/suit/donator/bm/honorable_coat
	name = "Honorable coat"
	desc = "Старое почетное пальто, довольно дорогое."
	icon_state = "honorable_coat"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/donator/bm/arsmaid_suit
	name = "Maid Suit"
	desc = "Костюм горничной"
	icon_state = "arsmaid_suit"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/donator/bm/kladmenuwu_jacket
	name = "Jacket"
	icon_state = "kladmen_jacket"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/suit_digi.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/taxedo
	name = "Taxedo"
	desc = "Такседо со скелетными отметинами, аккуратный."
	icon_state = "taxedo"
	item_state = "taxedo"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/donator/bm/br_pilotjacket_s5
	name = "BLACKROSE© Pilot Jacket Series V"
	desc = "Частный заказ в дополнение к пилотному костюму. Не имеет особых и уникальных модификаций, кроме возможности установки бронеплит, расширенных внутренних карманов и высокого воротника."
	icon_state = "brpilotcjackets5"
	item_state = "brpilotcjackets5"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
