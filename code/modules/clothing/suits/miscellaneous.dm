/*
 * Contains:
 *		Lasertag
 *		Costume
 *		Misc
 */

/*
 * Lasertag
 */
/obj/item/clothing/suit/bluetag
	name = "blue laser tag armor"
	desc = "Кусок пластиковой брони. Имеет датчики, реагирующие на красный свет." //Lasers are concentrated light
	icon_state = "bluetag"
	item_state = "bluetag"
	blood_overlay_type = "armor"
	body_parts_covered = CHEST
	allowed = list (/obj/item/gun/energy/laser/bluetag)
	resistance_flags = NONE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/redtag
	name = "red laser tag armor"
	desc = "Кусок пластиковой брони. Он оснащен датчиками, которые реагируют на синий свет."
	icon_state = "redtag"
	item_state = "redtag"
	blood_overlay_type = "armor"
	body_parts_covered = CHEST
	allowed = list (/obj/item/gun/energy/laser/redtag)
	resistance_flags = NONE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/*
 * Costume
 */
/obj/item/clothing/suit/hooded/flashsuit
	name = "flashy costume"
	desc = "Чего ты ожидал?"
	icon_state = "flashsuit"
	item_state = "armor"
	body_parts_covered = CHEST|GROIN
	hoodtype = /obj/item/clothing/head/hooded/flashsuit
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/head/hooded/flashsuit
	name = "flash button"
	desc = "Вы научитесь бояться вспышки."
	icon_state = "flashsuit"
	body_parts_covered = HEAD
	flags_inv = HIDEHAIR|HIDEEARS|HIDEFACIALHAIR|HIDEFACE|HIDEMASK

/obj/item/clothing/suit/pirate
	name = "Pirate coat"
	desc = "Ярр."
	icon_state = "pirate"
	item_state = "pirate"
	allowed = list(/obj/item/melee/transforming/energy/sword/pirate, /obj/item/clothing/glasses/cover/eyepatch, /obj/item/reagent_containers/food/drinks/bottle/rum)

/obj/item/clothing/suit/pirate/captain
	name = "Pirate captain coat"
	desc = "Ярр."
	icon_state = "hgpirate"
	item_state = "hgpirate"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON


/obj/item/clothing/suit/cyborg_suit
	name = "cyborg suit"
	desc = "Костюм для образа киборга."
	icon_state = "death"
	item_state = "death"
	flags_1 = CONDUCT_1
	fire_resist = T0C+5200
	body_parts_covered = CHEST|GROIN|LEGS|ARMS|HANDS|FEET
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT


/obj/item/clothing/suit/justice
	name = "justice suit"
	desc = "это выглядит довольно смешно" //Needs no fixing
	icon_state = "justice"
	item_state = "justice"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS|HANDS|FEET
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT


/obj/item/clothing/suit/judgerobe
	name = "judge's robe"
	desc = "Эта мантия наделяет властью."
	icon_state = "judge"
	item_state = "judge"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	allowed = list(/obj/item/storage/fancy/cigarettes, /obj/item/stack/spacecash)
	flags_inv = HIDEJUMPSUIT
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/tailcoat
	name = "tailcoat"
	desc = "Довольно непрактичное длинное пальто."
	icon_state = "tailcoat"
	item_state = "tailcoat"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/vickyblack
	name = "black victorian coat"
	desc = "Внушительное чёрное пальто, на вид намного старше вас."
	icon_state = "vickyblack"
	item_state = "vickyblack"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/vickyred
	name = "red victorian coat"
	desc = "Внушительное красное пальто, на вид намного старше вас."
	icon_state = "vickyred"
	item_state = "vickyred"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/apron/overalls
	name = "coveralls"
	desc = "Джинсовый комбинезон."
	icon_state = "overalls"
	item_state = "overalls"
	color = "#2D3866"
	body_parts_covered = CHEST|GROIN|LEGS

/obj/item/clothing/suit/apron/chef/plain
	name = "apron"
	desc = "Базовый фартук."
	icon_state = "plain"

/obj/item/clothing/suit/apron/purple_bartender
	name = "purple bartender apron"
	desc = "Модный фиолетовый фартук для стильной особы."
	icon_state = "purplebartenderapron"
	item_state = "purplebartenderapron"
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/syndicatefake
	name = "black and red space suit replica"
	icon_state = "syndicate-black-red"
	item_state = "syndicate-black-red"
	desc = "Пластиковая копия скафандра Синдиката. В этом ты будешь выглядеть как настоящий кровожадный агент Синдиката! Это игрушка, она не предназначена для использования в космосе!"
	body_parts_covered = CHEST|ARMS|GROIN|LEGS|FEET|HANDS
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/toy)
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT
	resistance_flags = NONE

/obj/item/clothing/suit/hastur
	name = "\improper Hastur's robe"
	desc = "Одеяния, не предназначенные для людей."
	icon_state = "hastur"
	item_state = "hastur"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT
	mutantrace_variation = NONE

/obj/item/clothing/suit/imperium_monk
	name = "\improper Imperium monk suit"
	desc = "ВЫ убили сегодня ксеноса?"
	icon_state = "imperium_monk"
	item_state = "imperium_monk"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	flags_inv = HIDESHOES|HIDEJUMPSUIT
	allowed = list(/obj/item/storage/book/bible, /obj/item/nullrod, /obj/item/reagent_containers/food/drinks/bottle/holywater, /obj/item/storage/fancy/candle_box, /obj/item/candle, /obj/item/tank/internals/emergency_oxygen)
	mutantrace_variation = NONE

/obj/item/clothing/suit/chickensuit
	name = "chicken suit"
	desc = "Костюм, сделанный давным-давно древней империей KFC."
	icon_state = "chickensuit"
	item_state = "chickensuit"
	body_parts_covered = CHEST|ARMS|GROIN|LEGS|FEET
	flags_inv = HIDESHOES|HIDEJUMPSUIT


/obj/item/clothing/suit/monkeysuit
	name = "monkey suit"
	desc = "Костюм, похожий на примата."
	icon_state = "monkeysuit"
	item_state = "monkeysuit"
	body_parts_covered = CHEST|ARMS|GROIN|LEGS|FEET|HANDS
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT

/obj/item/clothing/suit/toggle/owlwings
	name = "owl cloak"
	desc = "Мягкий коричневый плащ из синтетических перьев. Мягкий на ощупь, стильный, а размах крыльев 2 метра сведет дам с ума."
	icon_state = "owl_wings"
	item_state = "owl_wings"
	togglename = "крылья"
	body_parts_covered = ARMS
	actions_types = list(/datum/action/item_action/toggle_wings)

/obj/item/clothing/suit/toggle/owlwings/Initialize(mapload)
	. = ..()
	allowed = GLOB.security_vest_allowed

/obj/item/clothing/suit/toggle/owlwings/griffinwings
	name = "griffon cloak"
	desc = "Плюшевый белый плащ из синтетических перьев. Мягкий на ощупь, стильный, а размах крыльев 2 метра сведет с ума ваших пленников."
	icon_state = "griffin_wings"
	item_state = "griffin_wings"

/obj/item/clothing/suit/cardborg
	name = "cardborg suit"
	desc = "Обычная картонная коробка с прорезанными по бокам дырочками."
	icon_state = "cardborg"
	item_state = "cardborg"
	body_parts_covered = CHEST|GROIN
	flags_inv = HIDEJUMPSUIT
	dog_fashion = /datum/dog_fashion/back

/obj/item/clothing/suit/cardborg/equipped(mob/living/user, slot)
	..()
	if(slot == ITEM_SLOT_OCLOTHING)
		disguise(user)

/obj/item/clothing/suit/cardborg/dropped(mob/living/user)
	..()
	user.remove_alt_appearance("standard_borg_disguise")

/obj/item/clothing/suit/cardborg/proc/disguise(mob/living/carbon/human/H, obj/item/clothing/head/cardborg/borghead)
	if(istype(H))
		if(!borghead)
			borghead = H.head
		if(istype(borghead, /obj/item/clothing/head/cardborg)) //why is this done this way? because equipped() is called BEFORE THE ITEM IS IN THE SLOT WHYYYY
			var/image/I = image(icon = 'icons/mob/robots.dmi' , icon_state = "robot", loc = H)
			I.override = 1
			I.add_overlay(mutable_appearance('icons/mob/robots.dmi', "robot_e")) //gotta look realistic
			add_alt_appearance(/datum/atom_hud/alternate_appearance/basic/silicons, "standard_borg_disguise", I) //you look like a robot to robots! (including yourself because you're totally a robot)


/obj/item/clothing/suit/snowman
	name = "snowman outfit"
	desc = "Две белые сферы, покрытые белыми блёстками. Сезон настал."
	icon_state = "snowman"
	item_state = "snowman"
	body_parts_covered = CHEST|GROIN
	flags_inv = HIDEJUMPSUIT
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/poncho
	name = "poncho"
	desc = "Ваше классическое нерасистское пончо."
	icon_state = "classicponcho"
	item_state = "classicponcho"
	body_parts_covered = CHEST|GROIN
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/poncho/green
	name = "green poncho"
	desc = "Ваше классическое нерасистское пончо. Это — зелёное."
	icon_state = "greenponcho"
	item_state = "greenponcho"

/obj/item/clothing/suit/poncho/red
	name = "red poncho"
	desc = "Ваше классическое нерасистское пончо. Это — красное."
	icon_state = "redponcho"
	item_state = "redponcho"

/obj/item/clothing/suit/poncho/ponchoshame
	name = "poncho of shame"
	desc = "Вынужденные жить за счет постыдной роли фальшивого мексиканца, вы и ваше пончо стали неразлучны. Буквально."
	icon_state = "ponchoshame"
	item_state = "ponchoshame"

/obj/item/clothing/suit/poncho/ponchoshame/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, SHAMEBRERO_TRAIT)

/obj/item/clothing/suit/whitedress
	name = "white dress"
	desc = "Изысканное белое платье."
	icon_state = "white_dress"
	item_state = "w_suit"
	body_parts_covered = CHEST|GROIN|LEGS|FEET
	flags_inv = HIDEJUMPSUIT|HIDESHOES
	mutantrace_variation = NONE

/obj/item/clothing/suit/hooded/carp_costume
	name = "carp costume"
	desc = "Костюм из «синтетической» карповой чешуи. Пахнет."
	icon_state = "carp_casual"
	item_state = "labcoat"
	body_parts_covered = CHEST|GROIN|ARMS|LEGS|FEET
	cold_protection = CHEST|GROIN|ARMS
	heat_protection = CHEST|GROIN|ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT	//Space carp like space, so you should too
	max_heat_protection_temperature = COAT_MAX_TEMP_PROTECT
	allowed = list(/obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/gun/ballistic/automatic/speargun, /obj/item/staff/bostaff)
	hoodtype = /obj/item/clothing/head/hooded/carp_hood

/obj/item/clothing/head/hooded/carp_hood
	name = "carp hood"
	desc = "Капюшон, прикрепленный к костюму карпа."
	icon_state = "carp_casual"
	body_parts_covered = HEAD
	cold_protection = HEAD
	heat_protection = HEAD
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	max_heat_protection_temperature = COAT_MAX_TEMP_PROTECT
	flags_inv = HIDEHAIR|HIDEEARS

/obj/item/clothing/suit/hooded/ian_costume	//It's Ian, rub his bell- oh god what happened to his inside parts?
	name = "corgi costume"
	desc = "Костюм, будто кто-то сделал человекоподобного корги. Поглаживания живота не гарантируются."
	icon_state = "ian"
	item_state = "labcoat"
	body_parts_covered = CHEST|GROIN|ARMS|LEGS|FEET
	allowed = list()
	hoodtype = /obj/item/clothing/head/hooded/ian_hood
	dog_fashion = /datum/dog_fashion/back

/obj/item/clothing/head/hooded/ian_hood
	name = "corgi hood"
	desc = "Капюшон, похожий на голову корги, не гарантирует собачье печенье."
	icon_state = "ian"
	body_parts_covered = HEAD
	flags_inv = HIDEHAIR|HIDEEARS

/obj/item/clothing/suit/hooded/bee_costume // It's Hip!
	name = "bee costume"
	desc = "Стань настоящей пчелиной королевой!"
	icon_state = "bee"
	item_state = "labcoat"
	body_parts_covered = CHEST|GROIN|ARMS
	clothing_flags = THICKMATERIAL
	hoodtype = /obj/item/clothing/head/hooded/bee_hood
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/head/hooded/bee_hood
	name = "bee hood"
	desc = "Капюшон, прикрепленный к костюму пчелы."
	icon_state = "bee"
	body_parts_covered = HEAD
	clothing_flags = THICKMATERIAL
	flags_inv = HIDEHAIR|HIDEEARS
	dynamic_hair_suffix = ""

/obj/item/clothing/suit/hooded/bloated_human	//OH MY GOD WHAT HAVE YOU DONE!?!?!?
	name = "bloated human suit"
	desc = "Ужасно раздутый костюм, сделанный из человеческой кожи."
	icon_state = "lingspacesuit"
	item_state = "labcoat"
	body_parts_covered = CHEST|GROIN|ARMS|LEGS|FEET|HANDS
	allowed = list()
	actions_types = list(/datum/action/item_action/toggle_human_head)
	hoodtype = /obj/item/clothing/head/hooded/human_head
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/head/hooded/human_head
	name = "bloated human head"
	desc = "Ужасно раздутая человеческая голова, собранная из несочетающихся частей."
	icon_state = "lingspacehelmet"
	body_parts_covered = HEAD
	flags_cover = HEADCOVERSEYES
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR

/obj/item/clothing/suit/armor/navyblue/russian
	name = "\improper Russian officer's jacket"
	desc = "Эта куртка предназначена для тех особых случаев, когда российскому офицеру не обязательно носить доспехи."
	icon_state = "officertanjacket"
	item_state = "officertanjacket"
	body_parts_covered = CHEST|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/head/helmet/juggernaut
	name = "Zeal Team Helmet"
	desc = "Я... я... ДЖАГГЕРНАУТ!!!"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	icon_state = "juggernauthelm"
	item_state = "juggernauthelm"
	armor_type = /datum/armor/juggernaut
	strip_delay = 120
	resistance_flags = FIRE_PROOF | ACID_PROOF
	clothing_flags = STOPSPRESSUREDAMAGE | THICKMATERIAL
	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	flash_protect = TRUE
	obj_flags = IMMUTABLE_SLOW
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT

/obj/item/clothing/suit/armor/heavy/juggernaut
	name = "Zeal Team Heavy Suit"
	desc = "Я... я... ДЖАГГЕРНАУТ!!!"
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	icon_state = "juggernaut"
	item_state = "juggernaut"
	tail_state = "juggernaut"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_SNEK_TAURIC
	body_parts_covered = CHEST|GROIN|ARMS|LEGS|FEET
	armor_type = /datum/armor/juggernaut
	resistance_flags = FIRE_PROOF | ACID_PROOF
	cold_protection = CHEST|GROIN|LEGS|ARMS|FEET
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	strip_delay = 120
	slowdown = 0.5
	obj_flags = IMMUTABLE_SLOW
	flags_inv = HIDESHOES|HIDEJUMPSUIT|HIDETAUR|HIDETAIL

/obj/item/clothing/suit/ran
	name = "shikigami costume"
	desc = "Костюм, похожий на сикигами, очень пушистый."
	icon_state = "ran_suit"
	item_state = "ran_suit"
	body_parts_covered = CHEST|GROIN|LEGS
	flags_inv = HIDEJUMPSUIT|HIDETAUR|HIDETAIL
	cold_protection = CHEST|GROIN|LEGS //fluffy tails!
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT //Bleh, same as winter coat
	heat_protection = CHEST|GROIN|LEGS
	max_heat_protection_temperature = COAT_MAX_TEMP_PROTECT
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/head/ran
	name = "shikigami hat"
	desc = "Шапка, в которой любым пушистым ушкам будет очень тепло. Украшена маленькими оберегами."
	icon_state = "ran_hat"
	item_state = "ran_hat"
	flags_inv = HIDEEARS

/*
 * Misc
 */

/obj/item/clothing/suit/straight_jacket
	name = "straight jacket"
	desc = "Костюм, который полностью сдерживает владельца. Производитель Antyphun Corp." //Straight jacket is antifun
	icon_state = "straight_jacket"
	item_state = "straight_jacket"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS|HANDS
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT
	equip_delay_self = 50
	strip_delay = 60
	breakouttime = 3000

/obj/item/clothing/suit/ianshirt
	name = "worn shirt"
	desc = "Поношенная, на удивление удобная футболка с изображением Иана. Не сказать, что носить её — всё равно что быть в объятиях, но ощущения очень близкие. Хорошо подходит для сна."
	icon_state = "ianshirt"
	item_state = "ianshirt"
	body_parts_covered = CHEST|GROIN
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/nerdshirt
	name = "gamer shirt"
	desc = "Мешковатая рубашка с винтажным игровым персонажем Лаской Фаником. Зачем кому-то это носить?"
	icon_state = "nerdshirt"
	item_state = "nerdshirt"
	body_parts_covered = CHEST|GROIN
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/vapeshirt //wearing this is asking to get beat.
	name = "Vape Naysh shirt"
	desc = "Дешевая белая футболка с большой безвкусной надписью \"VN\" спереди. Почему ты носишь это без иронии?"
	icon_state = "vapeshirt"
	item_state = "vapeshirt"
	body_parts_covered = CHEST|GROIN
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/jacket
	name = "bomber jacket"
	desc = "Очки-авиаторы в комплект не входят."
	icon_state = "bomberjacket"
	item_state = "brownjsuit"
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/radio, /obj/item/melee/forge, /obj/item/melee/smith)
	body_parts_covered = CHEST|ARMS
	cold_protection = CHEST|GROIN|ARMS
	heat_protection = CHEST|GROIN|ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	max_heat_protection_temperature = COAT_MAX_TEMP_PROTECT
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/toggle/jacket/flannel
	name = "black flannel jacket"
	desc = "Удобный и предположительно легковоспламеняющийся."
	icon_state = "flannel_black"
	item_state = "flannel_black"
	togglename = "пуговицы"

/obj/item/clothing/suit/toggle/jacket/flannel/red
	name = "red flannel jacket"
	desc = "Удобный и предположительно легковоспламеняющийся."
	icon_state = "flannel_red"
	item_state = "flannel_red"

/obj/item/clothing/suit/toggle/jacket/flannel/aqua
	name = "aqua flannel jacket"
	desc = "Удобный и предположительно легковоспламеняющийся."
	icon_state = "flannel_aqua"
	item_state = "flannel_aqua"

/obj/item/clothing/suit/toggle/jacket/flannel/brown
	name = "brown flannel jacket"
	desc = "Удобный и предположительно легковоспламеняющийся."
	icon_state = "flannel_brown"
	item_state = "flannel_brown"

/obj/item/clothing/suit/toggle/jacket/flannel/white
	name = "white flannel jacket"
	desc = "Удобный и предположительно легковоспламеняющийся."
	icon_state = "flannel_white"
	item_state = "flannel_white"

/obj/item/clothing/suit/toggle/jacket/whitehoodie
	name = "soft hoodie"
	desc = "Мягкая толстовка с логотипом TailorCo на бирке."
	icon_state = "white_hoodie"
	item_state = "white_hoodie"
	togglename = "молнию"

/obj/item/clothing/suit/jacket/purplehoodie
	name = "purple hoodie"
	desc = "Мягкая фиолетовая толстовка с логотипом TailorCo на бирке."
	icon_state = "purplehoodie"
	item_state = "purplehoodie"

/obj/item/clothing/suit/jacket/bluehoodie
	name = "blue hoodie"
	desc = "Мягкая синяя толстовка с логотипом TailorCo на бирке."
	icon_state = "bluehoodie"
	item_state = "bluehoodie"

/obj/item/clothing/suit/jacket/heartcoat
	name = "heart coat"
	desc = "Мягкое зимнее пальто с надписью TailorCo на бирке."
	icon_state = "heartcoat"
	item_state = "heartcoat"

/obj/item/clothing/suit/jacket/gothiccoat
	name = "long black jacket"
	desc = "Прочное пальто с логотипом TailorCo на бирке."
	icon_state = "gothic_coat"
	item_state = "gothic_coat"

/obj/item/clothing/suit/jacket/gothicshirt
	name = "black shirt with cuffs"
	desc = "Черная рубашка с воротником и манжетами в готическом стиле. На бирке указан бренд TailorCo."
	icon_state = "gothic_shirt"
	item_state = "gothic_shirt"

/obj/item/clothing/suit/jacket/gothicshirtcross
	name = "elegant black shirt"
	desc = "Черная рубашка с тонко выплетенным крестом на спине. На бирке указан бренд TailorCo."
	icon_state = "gothic_shirtcross"
	item_state = "gothic_shirtcross"

/obj/item/clothing/suit/jacket/gentlecoat
	name = "grey jacket"
	desc = "Серое пальто с надписью TailorCo на бирке. Выглядит дорого."
	icon_state = "gentlecoat"
	item_state = "gentlecoat"

/obj/item/clothing/suit/toggle/jacket/greenjacket
	name = "green outdoorsmans jacket"
	desc = "Зеленая куртка с логотипом TailorCo на бирке. Выглядит дорого."
	icon_state = "coatar"
	item_state = "coatar"
	togglename = "молнию"

/obj/item/clothing/suit/toggle/jacket/fancytrench
	name = "grey trenchcoat"
	desc = "Сшитый по индивидуальному заказу плащ с логотипом TailorCo на бирке."
	icon_state = "fancytrench"
	item_state = "fancytrench"
	togglename = "пуговицы"

/obj/item/clothing/suit/jacket/leather
	name = "leather jacket"
	desc = "Помпадур в комплект не входит."
	icon_state = "leatherjacket"
	item_state = "hostrench"
	resistance_flags = NONE
	max_heat_protection_temperature = ARMOR_MAX_TEMP_PROTECT
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/gun/ballistic/automatic/pistol, /obj/item/gun/ballistic/revolver, /obj/item/gun/ballistic/revolver/detective, /obj/item/radio)

/obj/item/clothing/suit/jacket/leather/overcoat
	name = "leather overcoat"
	desc = "Это чертовски хорошее пальто."
	icon_state = "leathercoat"
	body_parts_covered = CHEST|GROIN|ARMS|LEGS
	cold_protection = CHEST|GROIN|ARMS|LEGS
	heat_protection = CHEST|GROIN|ARMS|LEGS
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/jacket/leather_trenchcoat
	name = "edgelord trenchcoat"
	desc = "Длинный чёрный плащ. В нём чувствуешь себя Избранным, но это не так."
	icon_state = "leather_trenchcoat"
	item_state = "leather_trenchcoat"

/obj/item/clothing/suit/jacket/puffer
	name = "puffer jacket"
	desc = "Толстая куртка с эластичной водостойкой оболочкой."
	icon_state = "pufferjacket"
	item_state = "hostrench"
	body_parts_covered = CHEST|GROIN|ARMS
	armor_type = /datum/armor/puffer

/obj/item/clothing/suit/jacket/puffer/vest
	name = "puffer vest"
	desc = "Толстый жилет с резиновой водостойкой оболочкой."
	icon_state = "puffervest"
	item_state = "armor"
	body_parts_covered = CHEST|GROIN
	cold_protection = CHEST|GROIN
	heat_protection = CHEST|GROIN
	armor_type = /datum/armor/viro_and_puffer

/obj/item/clothing/suit/jacket/miljacket
	name = "military jacket"
	desc = "Холщовая куртка, стилизованная под классическую американскую военную форму. Прочная на ощупь, но удобная."
	icon_state = "militaryjacket"
	item_state = "militaryjacket"
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/gun/ballistic/automatic/pistol, /obj/item/gun/ballistic/revolver, /obj/item/radio)

/obj/item/clothing/suit/jacket/urbanjacket/polychromic
	name = "urban jacket"
	desc = "Стильная парусиновая куртка с меховым воротником."
	icon_state = "urbanjacket"
	item_state = "brownjsuit"
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/gun/ballistic/automatic/pistol, /obj/item/gun/ballistic/revolver, /obj/item/radio)

/obj/item/clothing/suit/jacket/urbanjacket/polychromic/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#3D4C31", "#CBBDAF", "#3B3B3B"), 3)

/obj/item/clothing/suit/jacket/letterman
	name = "letterman jacket"
	desc = "Классическая коричневая университетская куртка. Выглядит довольно жаркой и тяжёлой."
	icon_state = "letterman"
	item_state = "letterman"

/obj/item/clothing/suit/jacket/letterman_red
	name = "red letterman jacket"
	desc = "Университетская куртка офигенного красного цвета. Круто."
	icon_state = "letterman_red"
	item_state = "letterman_red"

/obj/item/clothing/suit/jacket/letterman_syndie
	name = "blood-red letterman jacket"
	desc = "Как ни странно, у этой куртки, кажется, есть большая буква S на спине..."
	icon_state = "letterman_s"
	item_state = "letterman_s"

/obj/item/clothing/suit/jacket/letterman_nanotrasen
	name = "blue letterman jacket"
	desc = "Синяя университетская куртка с гордой буквой N НаноТрейзен на спине. На бирке написано, что она сделана в Космическом Китае."
	icon_state = "letterman_n"
	item_state = "letterman_n"

/obj/item/clothing/suit/dracula
	name = "dracula coat"
	desc = "Такой вещи место на съёмочной площадке очень старого фильма."
	icon_state = "draculacoat"
	item_state = "draculacoat"
	body_parts_covered = CHEST|ARMS

/obj/item/clothing/suit/drfreeze_coat
	name = "doctor freeze's labcoat"
	desc = "Лабораторный халат, наделённый силой фич и заморозок."
	icon_state = "drfreeze_coat"
	item_state = "drfreeze_coat"
	body_parts_covered = CHEST|GROIN|ARMS

/obj/item/clothing/suit/gothcoat
	name = "gothic coat"
	desc = "Идеально для тех, кто хочет мрачно таиться в углу бара."
	icon_state = "gothcoat"
	item_state = "gothcoat"
	body_parts_covered = CHEST|ARMS|HAND_LEFT //peculiar

/obj/item/clothing/suit/xenos
	name = "xenos suit"
	desc = "Костюм из хитиновой шкуры пришельцев."
	icon_state = "xenos"
	item_state = "xenos_helm"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS|HANDS
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT
	allowed = list(/obj/item/clothing/mask/facehugger/toy)

/obj/item/clothing/suit/caution
	name = "wet floor sign"
	desc = "Осторожно! Мокрый пол!"
	icon_state = "caution"
	lefthand_file = 'icons/mob/inhands/equipment/custodial_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/custodial_righthand.dmi'
	force = 1
	throwforce = 3
	throw_speed = 2
	throw_range = 5
	w_class = WEIGHT_CLASS_SMALL
	body_parts_covered = CHEST|GROIN
	attack_verb = list("warned", "cautioned", "smashed")
	armor_type = /datum/armor/caution
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/petharness
	name = "pet harness"
	desc = "Для вашего питомца! Или нет! Сзади имеется небольшая клипса."
	icon_state = "petharness"
	item_state = "petharness"
	body_parts_covered = NONE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	allowed = /obj/item/toy/fluff

/obj/item/clothing/suit/petharness/mesh
	name = "mesh pet harness"
	desc = "Для вашего питомца! Или нет! Имеет сетку, закрывающую наиболее чувствительные места, и небольшой зажим сзади."
	icon_state = "petharness_mesh"
	item_state = "petharness_mesh"
	body_parts_covered = CHEST

/obj/item/clothing/suit/petharness/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#0056D9", "#959595"), 2, _flags = POLYCHROMIC_ACTION)

// WINTER COATS

/obj/item/clothing/suit/hooded/wintercoat
	name = "winter coat"
	desc = "Тяжелая куртка из «синтетического» меха животных."
	icon_state = "coatwinter"
	item_state = "coatwinter"
	body_parts_covered = CHEST|ARMS
	cold_protection = CHEST|GROIN|ARMS
	heat_protection = CHEST|GROIN|ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	max_heat_protection_temperature = COAT_MAX_TEMP_PROTECT
	armor_type = /datum/armor/service_coats
	brc_mitigation_bonus = 0  // BLUEMOON ADD
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/melee/forge, /obj/item/melee/smith)
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/hooded/wintercoat/equipped(mob/living/user, slot)  // BLUEMOON ADD
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus
		brc_worn = TRUE

/obj/item/clothing/suit/hooded/wintercoat/dropped(mob/user)  // BLUEMOON ADD
	. = ..()
	if(brc_worn && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)
		brc_worn = FALSE

/obj/item/clothing/head/hooded/winterhood
	name = "winter hood"
	desc = "Капюшон, прикрепленный к тяжелой зимней куртке."
	icon_state = "winterhood"
	body_parts_covered = HEAD
	cold_protection = HEAD
	heat_protection = HEAD
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	max_heat_protection_temperature = COAT_MAX_TEMP_PROTECT
	flags_inv = HIDEHAIR|HIDEEARS
	rad_flags = RAD_NO_CONTAMINATE

/obj/item/clothing/suit/hooded/wintercoat/centcom
	name = "centcom winter coat"
	icon_state = "coatcentcom"
	item_state = "coatcentcom"
	armor_type = /datum/armor/centcom_winter
	brc_mitigation_bonus = BRC_MITIGATION_15  // BLUEMOON ADD
	hoodtype = /obj/item/clothing/head/hooded/winterhood/centcom

/obj/item/clothing/suit/hooded/wintercoat/centcom/Initialize(mapload)
	. = ..()
	allowed = GLOB.security_wintercoat_allowed

/obj/item/clothing/head/hooded/winterhood/centcom
	icon_state = "hood_centcom"
	armor_type = /datum/armor/centcom_winter

/obj/item/clothing/suit/hooded/wintercoat/captain
	name = "captain's winter coat"
	desc = "Роскошное зимнее пальто, набитое пухом вымирающей птицы Ука и отделанное натуральным соболем. Ткань — невероятно мягкая микрофибра, а столь глубокий ультрамариновый цвет достигается лишь благодаря мельчайшим частицам кристаллической блюспейс-пыли, вплетённым в нити между пластинками. Чрезвычайно роскошное и чрезвычайно прочное. Крошечные чешуйки защитного материала превращают его в настоящую сверхлёгкую ламеллярную броню."
	icon_state = "coatcaptain"
	item_state = "coatcaptain"
	armor_type = /datum/armor/suit_captain
	brc_mitigation_bonus = 10  // BLUEMOON ADD
	hoodtype = /obj/item/clothing/head/hooded/winterhood/captain

/obj/item/clothing/suit/hooded/wintercoat/captain/Initialize(mapload)
	. = ..()
	allowed = GLOB.security_wintercoat_allowed

/obj/item/clothing/head/hooded/winterhood/captain
	desc = "Сине-желтый капюшон, прикрепленный к тяжелой зимней куртке."
	icon_state = "hood_captain"

/obj/item/clothing/suit/hooded/wintercoat/hop
	name = "head of personnel's winter coat"
	desc = "Уютное зимнее пальто, покрытое густым мехом. На груди гордо красуется жёлтый шеврон, напоминающий всем, что вы на вторых ролях."
	icon_state = "coathop"
	item_state = "coathop"
	armor_type = /datum/armor/hop
	hoodtype = /obj/item/clothing/head/hooded/winterhood/hop

/obj/item/clothing/head/hooded/winterhood/hop
	desc = "Уютный зимний капюшон, прикрепленный к тяжелой зимней куртке."
	icon_state = "hood_hop"

/obj/item/clothing/suit/hooded/wintercoat/security
	name = "security winter coat"
	desc = "Красное зимнее пальто с бронеподкладкой. Поблёскивает лёгким абляционным покрытием и излучает непоколебимый авторитет.  Язычок молнии — пара маленьких звенящих наручников, которые начинают раздражать уже через десять секунд."
	icon_state = "coatsecurity"
	item_state = "coatsecurity"
	armor_type = /datum/armor/security_coats
	hoodtype = /obj/item/clothing/head/hooded/winterhood/security

/obj/item/clothing/suit/hooded/wintercoat/security/Initialize(mapload)
	. = ..()
	allowed = GLOB.security_wintercoat_allowed

/obj/item/clothing/suit/hooded/wintercoat/security/no_armor
	armor_type = /datum/armor/none

/obj/item/clothing/head/hooded/winterhood/security
	desc = "Красный зимний капюшон с броней."
	icon_state = "hood_security"

/obj/item/clothing/suit/hooded/wintercoat/hos
	name = "head of security's winter coat"
	desc = "Красное зимнее пальто с бронеподкладкой, заботливо сотканное с кевларовой прослойкой и усиленное полуабляционными полимерами и наполнителем из азида серебра. Язычок молнии выглядит как крошечная копия Бипски."
	icon_state = "coathos"
	item_state = "coathos"
	armor_type = /datum/armor/hos
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	hoodtype = /obj/item/clothing/head/hooded/winterhood/hos

/obj/item/clothing/suit/hooded/wintercoat/hos/Initialize(mapload)
	. = ..()
	allowed = GLOB.security_wintercoat_allowed

/obj/item/clothing/head/hooded/winterhood/hos
	desc = "Красный зимний капюшон с бронированной подкладкой, бережно сотканной с кевларовой прокладкой. Определенно не пуленепробиваемый, особенно в той части, где находится ваше лицо."
	icon_state = "hood_hos"

/obj/item/clothing/suit/hooded/wintercoat/medical
	name = "medical winter coat"
	desc = "Арктически-белое зимнее пальто с маленьким синим кадуцеем вместо пластикового язычка молнии. Шикарно."
	icon_state = "coatmedical"
	item_state = "coatmedical"
	allowed = list(/obj/item/analyzer, /obj/item/sensor_device, /obj/item/stack/medical, /obj/item/dnainjector, /obj/item/reagent_containers/dropper, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray, /obj/item/healthanalyzer, /obj/item/flashlight/pen, /obj/item/reagent_containers/glass/bottle, /obj/item/reagent_containers/glass/beaker, /obj/item/reagent_containers/pill, /obj/item/storage/pill_bottle, /obj/item/paper, /obj/item/melee/classic_baton/telescopic, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/gun/medbeam)
	armor_type = /datum/armor/bio50_acid45
	hoodtype = /obj/item/clothing/head/hooded/winterhood/medical

/obj/item/clothing/head/hooded/winterhood/medical
	desc = "Капюшон белого зимнего пальто."
	icon_state = "hood_medical"

/obj/item/clothing/suit/hooded/wintercoat/cmo
	name = "chief medical officer's winter coat"
	desc = "Арктически-белое зимнее пальто с маленьким синим кадуцеем вместо пластикового язычка молнии. Обычная подкладка заменена исключительно толстым и мягким слоем меха."
	icon_state = "coatcmo"
	item_state = "coatcmo"
	allowed = list(/obj/item/analyzer, /obj/item/sensor_device, /obj/item/stack/medical, /obj/item/dnainjector, /obj/item/reagent_containers/dropper, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray, /obj/item/healthanalyzer, /obj/item/flashlight/pen, /obj/item/reagent_containers/glass/bottle, /obj/item/reagent_containers/glass/beaker, /obj/item/reagent_containers/pill, /obj/item/storage/pill_bottle, /obj/item/paper, /obj/item/melee/classic_baton/telescopic, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/gun/medbeam)
	armor_type = /datum/armor/cmo
	hoodtype = /obj/item/clothing/head/hooded/winterhood/cmo

/obj/item/clothing/head/hooded/winterhood/cmo
	desc = "Капюшон белого зимнего пальто."
	icon_state = "hood_cmo"

/obj/item/clothing/suit/hooded/wintercoat/chemistry
	name = "chemistry winter coat"
	desc = "Зимнее пальто для лабораторной работы из кислотостойких полимеров. Для деятельного химика в пути, которого сослали в замёрзшую пустошь."
	icon_state = "coatchemistry"
	item_state = "coatchemistry"
	allowed = list(/obj/item/analyzer, /obj/item/sensor_device, /obj/item/stack/medical, /obj/item/dnainjector, /obj/item/reagent_containers/dropper, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray, /obj/item/healthanalyzer, /obj/item/flashlight/pen, /obj/item/reagent_containers/glass/bottle, /obj/item/reagent_containers/glass/beaker, /obj/item/reagent_containers/pill, /obj/item/storage/pill_bottle, /obj/item/paper, /obj/item/melee/classic_baton/telescopic, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/gun/medbeam)
	armor_type = /datum/armor/chemistry
	hoodtype = /obj/item/clothing/head/hooded/winterhood/chemistry

/obj/item/clothing/head/hooded/winterhood/chemistry
	desc = "Капюшон белого зимнего пальто."
	icon_state = "hood_chemistry"

/obj/item/clothing/suit/hooded/wintercoat/viro
	name = "virology winter coat"
	desc = "Белое зимнее пальто с зелёными отметинами. Тёплое, но не спасёт от простуды или других болезней. Из-за него люди могут держаться от вас подальше в коридоре. Язычок молнии выглядит как огромный бактериофаг."
	icon_state = "coatviro"
	item_state = "coatviro"
	allowed = list(/obj/item/analyzer, /obj/item/sensor_device, /obj/item/stack/medical, /obj/item/dnainjector, /obj/item/reagent_containers/dropper, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray, /obj/item/healthanalyzer, /obj/item/flashlight/pen, /obj/item/reagent_containers/glass/bottle, /obj/item/reagent_containers/glass/beaker, /obj/item/reagent_containers/pill, /obj/item/storage/pill_bottle, /obj/item/paper, /obj/item/melee/classic_baton/telescopic, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/gun/medbeam)
	armor_type = /datum/armor/viro_and_puffer
	hoodtype = /obj/item/clothing/head/hooded/winterhood/viro

/obj/item/clothing/head/hooded/winterhood/viro
	desc = "Капюшон зимнего пальто белого цвета с зеленой маркировкой."
	icon_state = "hood_viro"

/obj/item/clothing/suit/hooded/wintercoat/paramedic
	name = "paramedic winter coat"
	desc = "Зимнее пальто с синими отметинами. Тёплое, но от биологических угроз, вероятно, не защитит. Для врача, который хочет оставаться в тепле на ходу."
	icon_state = "coatparamed"
	item_state = "coatparamed"
	allowed = list(/obj/item/analyzer, /obj/item/sensor_device, /obj/item/stack/medical, /obj/item/dnainjector, /obj/item/reagent_containers/dropper, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray, /obj/item/healthanalyzer, /obj/item/flashlight/pen, /obj/item/reagent_containers/glass/bottle, /obj/item/reagent_containers/glass/beaker, /obj/item/reagent_containers/pill, /obj/item/storage/pill_bottle, /obj/item/paper, /obj/item/melee/classic_baton/telescopic, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/gun/medbeam)
	armor_type = /datum/armor/bio50_acid45
	hoodtype = /obj/item/clothing/head/hooded/winterhood/paramedic

/obj/item/clothing/head/hooded/winterhood/paramedic
	desc = "Капюшон зимнего пальто белого цвета с синими отметинами."
	icon_state = "hood_paramed"

/obj/item/clothing/suit/hooded/wintercoat/science
	name = "science winter coat"
	desc = "Белое зимнее пальто с устаревшей моделью атома вместо пластикового язычка молнии."
	icon_state = "coatscience"
	item_state = "coatscience"
	allowed = list(/obj/item/analyzer, /obj/item/stack/medical, /obj/item/dnainjector, /obj/item/reagent_containers/dropper, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray, /obj/item/healthanalyzer, /obj/item/flashlight/pen, /obj/item/reagent_containers/glass/bottle, /obj/item/reagent_containers/glass/beaker, /obj/item/reagent_containers/pill, /obj/item/storage/pill_bottle, /obj/item/paper, /obj/item/melee/classic_baton/telescopic, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman)
	armor_type = /datum/armor/science_coats
	hoodtype = /obj/item/clothing/head/hooded/winterhood/science

/obj/item/clothing/head/hooded/winterhood/science
	desc = "Капюшон белого зимнего пальто. Согреет ваш мозг. Хотя на самом деле греет примерно так же, как и остальные."
	icon_state = "hood_science"

/obj/item/clothing/suit/hooded/wintercoat/robotics
	name = "robotics winter coat"
	desc = "Чёрное зимнее пальто с язычком молнии в виде крутого пылающего черепа робота. Украшено ярко-красными узорами и несколькими бесполезными пуговицами."
	icon_state = "coatrobotics"
	item_state = "coatrobotics"
	allowed = list(/obj/item/analyzer, /obj/item/stack/medical, /obj/item/dnainjector, /obj/item/reagent_containers/dropper, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray, /obj/item/healthanalyzer, /obj/item/melee/classic_baton/telescopic, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/screwdriver, /obj/item/crowbar, /obj/item/wrench, /obj/item/stack/cable_coil, /obj/item/weldingtool, /obj/item/multitool)
	armor_type = /datum/armor/science_coats
	hoodtype = /obj/item/clothing/head/hooded/winterhood/robotics

/obj/item/clothing/head/hooded/winterhood/robotics
	desc = "Черный капюшон для зимнего пальто. Вы можете натянуть его на глаза и представить себя устаревшей интерпретацией футуристической механизированной полиции конца 1980-х годов. Они тебя исправят. Они все исправляют."
	icon_state = "hood_robotics"

/obj/item/clothing/suit/hooded/wintercoat/genetics
	name = "genetics winter coat"
	desc = "Белое зимнее пальто с язычком молнии в форме спирали ДНК. "
	icon_state = "coatgenetics"
	item_state = "coatgenetics"
	allowed = list(/obj/item/analyzer, /obj/item/stack/medical, /obj/item/dnainjector, /obj/item/reagent_containers/dropper, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray, /obj/item/healthanalyzer, /obj/item/flashlight/pen, /obj/item/reagent_containers/glass/bottle, /obj/item/reagent_containers/glass/beaker, /obj/item/reagent_containers/pill, /obj/item/storage/pill_bottle, /obj/item/paper, /obj/item/melee/classic_baton/telescopic, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/genetics

/obj/item/clothing/head/hooded/winterhood/genetics
	desc = "Капюшон белого зимнего пальто. Тепло."
	icon_state = "hood_genetics"

/obj/item/clothing/suit/hooded/wintercoat/rd
	name = "research director's winter coat"
	desc = "Плотное арктическое зимнее пальто с устаревшей моделью атома вместо пластикового язычка молнии. Большинство сведущих людей прекрасно знает, что модель Бора устарела ещё к 1930-м годам, когда общепринятыми стали модели Гейзенберга и Шрёдингера. Тем не менее её всё ещё используют в анахронизмах, ролевых играх и, как здесь, в качестве язычка молнии. По крайней мере, в вашей башне из слоновой кости будет тепло."
	icon_state = "coatrd"
	item_state = "coatrd"
	allowed = list(/obj/item/analyzer, /obj/item/stack/medical, /obj/item/dnainjector, /obj/item/reagent_containers/dropper, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray, /obj/item/healthanalyzer, /obj/item/flashlight/pen, /obj/item/reagent_containers/glass/bottle, /obj/item/reagent_containers/glass/beaker, /obj/item/reagent_containers/pill, /obj/item/storage/pill_bottle, /obj/item/paper, /obj/item/melee/classic_baton/telescopic, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman)
	armor_type = /datum/armor/wintercoat_suit_rd
	hoodtype = /obj/item/clothing/head/hooded/winterhood/rd

/obj/item/clothing/head/hooded/winterhood/rd
	desc = "Капюшон белого зимнего пальто. Слегка пахнет гелем для волос."
	icon_state = "hood_rd"

/obj/item/clothing/suit/hooded/wintercoat/ce
	name = "chief engineer's winter coat"
	desc = "Белое зимнее пальто со светоотражающими зелёными и жёлтыми полосами. Набито асбестом, обработано огнезащитным ПБДЭ, подбито тончайшим листом свинцовой фольги и точно подогнано по вашей фигуре. Эта крошка спасёт от чего угодно, кроме рака щитовидной железы и системного фиброза, которые вы получите от её ношения. Язычок молнии — крошечный золотой гаечный ключ."
	icon_state = "coatce"
	item_state = "coatce"
	armor_type = /datum/armor/ce_coats
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/t_scanner, /obj/item/construction/rcd, /obj/item/pipe_dispenser, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/ce

/obj/item/clothing/head/hooded/winterhood/ce
	desc = "Капюшон белого зимнего пальто. Ощущается на удивление тяжелым. На бирке написано, что это небезопасно для детей."
	icon_state = "hood_ce"

/obj/item/clothing/suit/hooded/wintercoat/engineering
	name = "engineering winter coat"
	desc = "Удивительно тяжёлое жёлтое зимнее пальто со светоотражающими оранжевыми полосами. Язычок молнии выполнен в виде небольшого гаечного ключа, а внутренний слой покрыт радиационно-стойкой смесью серебра и нейлона. Ведь вы этого достойны."
	icon_state = "coatengineer"
	item_state = "coatengineer"
	armor_type = /datum/armor/rad20_fire30_acid45
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/t_scanner, /obj/item/construction/rcd, /obj/item/pipe_dispenser, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/engineering

/obj/item/clothing/head/hooded/winterhood/engineering
	desc = "Желтый капюшон зимнего пальто. Определенно не замена каске."
	icon_state = "hood_engineer"

/obj/item/clothing/suit/hooded/wintercoat/engineering/atmos
	name = "atmospherics winter coat"
	desc = "Желто-синее зимнее пальто. Язычок на молнии выполнен в виде миниатюрной маски для дыхания."
	icon_state = "coatatmos"
	item_state = "coatatmos"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/engineering/atmos

/obj/item/clothing/head/hooded/winterhood/engineering/atmos
	desc = "Желто-синий капюшон зимнего пальто."
	icon_state = "hood_atmos"

/obj/item/clothing/suit/hooded/wintercoat/hydro
	name = "hydroponics winter coat"
	desc = "Зелёно-синее зимнее пальто. Язычок молнии выполнен в виде красивой бело-розовой розы из подрода Rosa Hesperrhodos. Цвета совершенно не сочетаются."
	icon_state = "coathydro"
	item_state = "coathydro"
	allowed = list(/obj/item/reagent_containers/spray/plantbgone, /obj/item/plant_analyzer, /obj/item/seeds, /obj/item/reagent_containers/glass/bottle, /obj/item/cultivator, /obj/item/reagent_containers/spray/pestspray, /obj/item/hatchet, /obj/item/storage/bag/plants, /obj/item/toy, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/storage/fancy/cigarettes, /obj/item/lighter)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/hydro

/obj/item/clothing/head/hooded/winterhood/hydro
	desc = "Капюшон зеленого зимнего пальто."
	icon_state = "hood_hydro"

/obj/item/clothing/suit/hooded/wintercoat/bar
	name = "bartender winter coat"
	desc = "Модное зимнее пальто с прикреплёнными жилетом и броской бабочкой. Сама бабочка служит язычком молнии."
	icon_state = "coatbar"
	item_state = "coatbar"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/bar

/obj/item/clothing/head/hooded/winterhood/bar
	desc = "Необычный капюшон для зимнего пальто."
	icon_state = "hood_bar"

/obj/item/clothing/suit/hooded/wintercoat/cosmic
	name = "cosmic winter coat"
	desc = "Звездное зимнее пальто, которое даже мягко светится."
	icon_state = "coatcosmic"
	item_state = "coatcosmic"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/cosmic
	light_power = 1.8
	light_range = 1.2

/obj/item/clothing/head/hooded/winterhood/cosmic
	desc = "Звездный зимний капюшон."
	icon_state = "winterhood_cosmic"

/obj/item/clothing/suit/hooded/wintercoat/janitor
	name = "janitors winter coat"
	desc = "Зимнее пальто фиолетово-бежевого цвета, пахнущее чистящим средством."
	icon_state = "coatjanitor"
	item_state = "coatjanitor"
	allowed = list(/obj/item/access_key, /obj/item/toy, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/storage/fancy/cigarettes, /obj/item/lighter,/obj/item/grenade/chem_grenade,/obj/item/lightreplacer,/obj/item/flashlight,/obj/item/reagent_containers/glass/beaker,/obj/item/reagent_containers/glass/bottle,/obj/item/reagent_containers/spray,/obj/item/soap,/obj/item/holosign_creator,/obj/item/key/janitor,/obj/item/melee/flyswatter,/obj/item/paint/paint_remover,/obj/item/storage/bag/trash,/obj/item/reagent_containers/glass/bucket,/obj/item/t_scanner/dirt_scanner)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/janitor

/obj/item/clothing/head/hooded/winterhood/janitor
	desc = "Фиолетовый капюшон, пахнущий чистящим средством."
	icon_state = "hood_janitor"

/obj/item/clothing/suit/hooded/wintercoat/cargo
	name = "cargo winter coat"
	desc = "Коричнево-серое зимнее пальто с язычком молнии в виде ящика. Наполняет вас теплом яростной независимости."
	icon_state = "coatcargo"
	item_state = "coatcargo"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/cargo

/obj/item/clothing/head/hooded/winterhood/cargo
	desc = "Серый капюшон для зимнего пальто."
	icon_state = "hood_cargo"

/obj/item/clothing/suit/hooded/wintercoat/qm
	name = "quartermaster's winter coat"
	desc = "Тёмно-коричневое зимнее пальто с золотым значком в виде ящика вместо язычка молнии."
	icon_state = "coatqm"
	item_state = "coatqm"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/qm

/obj/item/clothing/head/hooded/winterhood/qm
	desc = "Темно-коричневый зимний капюшон."
	icon_state = "hood_qm"

/obj/item/clothing/suit/hooded/wintercoat/aformal
	name = "assistant's formal winter coat"
	desc = "Черное зимнее пальто на пуговицах."
	icon_state = "coataformal"
	item_state = "coataformal"
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter,/obj/item/clothing/gloves/color/yellow)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/aformal

/obj/item/clothing/head/hooded/winterhood/aformal
	desc = "Черный капюшон для зимнего пальто."
	icon_state = "winterhood_aformal"

/obj/item/clothing/suit/hooded/wintercoat/miner
	name = "mining winter coat"
	desc = "Пыльное зимнее пальто на пуговицах. Язычок молнии выглядит как крошечная кирка."
	icon_state = "coatminer"
	item_state = "coatminer"
	allowed = list(/obj/item/pickaxe, /obj/item/flashlight, /obj/item/tank/internals, /obj/item/resonator, /obj/item/mining_scanner, /obj/item/t_scanner/adv_mining_scanner, /obj/item/gun/energy/kinetic_accelerator, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter)
	armor_type = /datum/armor/miner_and_officer_coats
	hoodtype = /obj/item/clothing/head/hooded/winterhood/miner

/obj/item/clothing/head/hooded/winterhood/miner
	desc = "Капюшон пыльного зимнего пальто."
	icon_state = "hood_miner"

/obj/item/clothing/suit/hooded/wintercoat/ratvar
	name = "ratvarian winter coat"
	desc = "Зимнее пальто на пуговицах с латунным покрытием. Вместо язычка молнии у него латунная шестеренка с крошечной вставкой из красного драгоценного камня."
	icon_state = "coatratvar"
	item_state = "coatratvar"
	armor_type = /datum/armor/ratvar
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/clockwork/replica_fabricator, /obj/item/clockwork/integration_cog, /obj/item/clockwork/slab, /obj/item/clockwork/weapon/ratvarian_spear)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/ratvar
	var/real = TRUE

/obj/item/clothing/head/hooded/winterhood/ratvar
	icon_state = "hood_ratvar"
	desc = "Зимний капюшон с латунным покрытием, который мягко светится, намекая на свою божественность."
	light_range = 3
	light_power = 1
	light_color = "#B18B25" //clockwork slab background top color

/obj/item/clothing/suit/hooded/wintercoat/ratvar/equipped(mob/living/user,slot)
	..()
	if (slot != ITEM_SLOT_OCLOTHING || !real)
		return
	if (is_servant_of_ratvar(user))
		return
	else
		user.dropItemToGround(src)
		to_chat(user,"<span class='large_brass'>\"Amusing that you think you are fit to wear this.\"</span>")
		to_chat(user,"<span class='userdanger'>Your skin burns where the coat touched your skin!</span>")
		user.adjustFireLoss(rand(10,16))

/obj/item/clothing/suit/hooded/wintercoat/narsie
	name = "narsian winter coat"
	desc = "Мрачное пальто на пуговицах в серых тонах энтропии, со зловещей багровой молнией. Полностью застёгнутая молния напоминает кровавый разрез. Её язычок выглядит как капля крови."
	icon_state = "coatnarsie"
	item_state = "coatnarsie"
	armor_type = /datum/armor/narsie
	brc_mitigation_bonus = 10  // BLUEMOON ADD
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/restraints/legcuffs/bola/cult,/obj/item/melee/cultblade,/obj/item/melee/cultblade/dagger,/obj/item/reagent_containers/glass/beaker/unholywater,/obj/item/cult_shift,/obj/item/flashlight/flare/culttorch,/obj/item/cult_spear)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/narsie
	var/real = TRUE

/obj/item/clothing/suit/hooded/wintercoat/narsie/equipped(mob/living/user,slot)
	..()
	if (slot != ITEM_SLOT_OCLOTHING || !real)
		return
	if (iscultist(user))
		return
	else
		user.dropItemToGround(src)
		to_chat(user,"<span class='cultlarge'>\"You are not fit to wear my follower's coat!\"</span>")
		to_chat(user,"<span class='userdanger'>Sharp spines jab you from within the coat!</span>")
		user.adjustBruteLoss(rand(10,16))

/obj/item/clothing/head/hooded/winterhood/narsie
	desc = "Черный зимний капюшон, полный шепчущих тайн, которые только Она когда-либо узнает."
	icon_state = "hood_narsie"

/obj/item/clothing/suit/hooded/wintercoat/ratvar/fake
	armor_type = /datum/armor/none
	name = "brass winter coat"
	desc = "Зимнее пальто на пуговицах с латунным покрытием. Вместо язычка молнии у него латунная шестеренка с крошечным кусочком красного пластика в качестве вставки."
	icon_state = "coatratvar"
	item_state = "coatratvar"
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter)

	brc_mitigation_bonus = 0  // BLUEMOON ADD
	real = FALSE

/obj/item/clothing/suit/hooded/wintercoat/narsie/fake
	armor_type = /datum/armor/none
	name = "runed winter coat"
	desc = "Пыльное зимнее пальто на пуговицах в тонах забвения и пепла. Язычок молнии выглядит как капля крови."
	icon_state = "coatnarsie"
	item_state = "coatnarsie"
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter)

	brc_mitigation_bonus = 0  // BLUEMOON ADD
	real = FALSE

/obj/item/clothing/suit/hooded/wintercoat/durathread
	name = "durathread winter coat"
	desc = "Одно пальто, чтоб править всеми. Чрезвычайно прочное и при этом максимально удобное."
	icon_state = "coatdurathread"
	item_state = "coatdurathread"
	armor_type = /datum/armor/wintercoat_suit_durathread
	hoodtype = /obj/item/clothing/head/hooded/winterhood/durathread

/obj/item/clothing/suit/hooded/wintercoat/durathread/Initialize(mapload)
	. = ..()
	allowed = GLOB.security_wintercoat_allowed

/obj/item/clothing/head/hooded/winterhood/durathread
	icon_state = "winterhood_durathread"
	armor_type = /datum/armor/winterhood_head_durathread

/obj/item/clothing/suit/spookyghost
	name = "spooky ghost"
	desc = "Это, очевидно, просто простыня, но, может быть, примерите ее?"
	icon_state = "bedsheet"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS|HANDS|HEAD
	user_vars_to_edit = list("name" = "Spooky Ghost", "real_name" = "Spooky Ghost" , "incorporeal_move" = INCORPOREAL_MOVE_BASIC, "appearance_flags" = KEEP_TOGETHER|TILE_BOUND, "alpha" = 150)
	alternate_worn_layer = ABOVE_BODY_FRONT_LAYER //so the bedsheet goes over everything but fire
	mutantrace_variation = NONE

/obj/item/clothing/suit/bronze
	name = "bronze suit"
	desc = "Большой лязгающий костюм из бронзы. Совсем не защищает и выглядит ужасно немодно. Красота."
	icon = 'icons/obj/clothing/clockwork_garb.dmi'
	icon_state = "clockwork_cuirass_old"
	body_parts_covered = CHEST|GROIN|LEGS
	armor_type = /datum/armor/bronze

/obj/item/clothing/suit/ghost_sheet
	name = "ghost sheet"
	desc = "Руки плавают сами по себе, так что это очень жутко."
	icon_state = "ghost_sheet"
	item_state = "ghost_sheet"
	throwforce = 0
	throw_speed = 1
	throw_range = 2
	w_class = WEIGHT_CLASS_TINY
	flags_inv = HIDEGLOVES|HIDEEARS|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR
	body_parts_covered = CHEST|GROIN|LEGS|ARMS|HANDS|HEAD
	alternate_worn_layer = UNDER_HEAD_LAYER
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/toggle/wbreakpoly
	name = "polychromic windbreaker"
	desc = "Идеально подходит для ветреных дней."
	icon_state = "wbreakpoly"
	item_state = "wbreakpoly"
	togglename = "молнию"

/obj/item/clothing/suit/toggle/wbreakpoly/polychromic/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#464F65", "#916035", "#474747"), 3)

/obj/item/clothing/suit/flakjack
	name = "flak jacket"
	desc = "Ветхая куртка из предположительно пуленепробиваемого материала (Подсказка: это не так). Слегка пахнет напалмом."
	icon_state = "flakjack"
	item_state = "redtag"
	blood_overlay_type = "armor"
	body_parts_covered = CHEST
	resistance_flags = NONE
	armor_type = /datum/armor/flakjack
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/assu_suit
	name = "DAB suit"
	desc = "Дешёвая копия старой брони спецназа. На спине написано: \"<i>Боевой отряд отчаянной помощи</i>\"."
	icon_state = "assu_suit"
	item_state = "assu_suit"
	blood_overlay_type = "armor"
	body_parts_covered = CHEST|GROIN|ARMS|LEGS
	flags_inv = HIDEJUMPSUIT
	resistance_flags = NONE

/obj/item/clothing/suit/hooded/wintercoat/christmascoatr
	name = "red christmas coat"
	desc = "Праздничное красное рождественское пальто! Пахнет леденцовой тростью!"
	icon_state = "coatchristmas"
	item_state = "coatchristmas"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/christmashoodr

/obj/item/clothing/head/hooded/winterhood/christmashoodr
	icon_state = "hood_christmas"

/obj/item/clothing/suit/hooded/wintercoat/christmascoatg
	name = "green christmas coat"
	desc = "Праздничное зелёное рождественское пальто! Пахнет леденцовой тростью!"
	icon_state = "coatchristmas_green"
	item_state = "coatchristmas_green"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/christmashoodg

/obj/item/clothing/head/hooded/winterhood/christmashoodg
	icon_state = "hood_christmas_green"

/obj/item/clothing/suit/hooded/wintercoat/christmascoatrg
	name = "red and green christmas coat"
	desc = "Праздничное красно-зелёное рождественское пальто! Пахнет леденцовой тростью!"
	icon_state = "christmascoatrg"
	item_state = "christmascoatrg"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/christmashoodrg

/obj/item/clothing/head/hooded/winterhood/christmashoodrg
	icon_state = "christmashoodrg"

/obj/item/clothing/suit/hooded/wintercoat/polychromic
	name = "polychromic winter coat"
	icon_state = "coatpoly"
	item_state = "coatpoly"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/polychromic

/obj/item/clothing/suit/hooded/wintercoat/polychromic/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#6A6964", "#C4B8A6", "#0000FF"), 3)

/obj/item/clothing/head/hooded/winterhood/polychromic
	icon_state = "winterhood_poly"
	item_state = "winterhood_poly"

/obj/item/clothing/suit/hooded/wintercoat/timidcostume
	name = "timid woman hoodie"
	desc = "Уютный, обтягивающий, но теплый костюм с ремнями. Судя по всему, сделан из полихромного материала."
	icon_state = "timidwoman"
	item_state = "timidwoman"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/timidcostume

/obj/item/clothing/suit/hooded/wintercoat/timidcostume/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#EB0C07", "#5E2400", "#CEA100"), 3)

/obj/item/clothing/head/hooded/winterhood/timidcostume
	name = "timid woman hood"
	desc = "К толстовке прикреплен капюшон."
	icon_state = "timidwoman"
	item_state = "timidwoman"

/obj/item/clothing/suit/hooded/wintercoat/timidcostume/man
	name = "timid man hoodie"
	desc = "Уютный, обтягивающий, но теплый наряд, обернутый поясом. Судя по всему, сделан из полихромного материала."
	icon_state = "timidman"
	item_state = "timidman"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/timidcostume/man

/obj/item/clothing/head/hooded/winterhood/timidcostume/man
	name = "timid man hood"
	icon_state = "timidman"
	item_state = "timidman"


/obj/item/clothing/suit/striped_sweater
	name = "striped sweater"
	desc = "Напоминает кого-то, но вы никак не можете вспомнить кого..."
	icon_state = "waldo_shirt"
	item_state = "waldo_shirt"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/samurai
	name = "Samurai outfit"
	desc = "Одежда, используемая традиционными японскими воинами."
	icon_state = "samurai"
	item_state = "samurai"

/obj/item/clothing/suit/driscoll
	name = "driscoll poncho"
	desc = "Согреет вас в суровом холоде космоса."
	icon_state = "driscoll_suit"
	item_state = "driscoll_suit"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/irs
	name = "internal revenue service jacket"
	desc = "Я достаточно сумасшедший, чтобы бросить вызов Сове, но налоговая служба? Нееет, спасибо!"
	icon_state = "irs_suit"
	item_state = "irs_suit"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/osi
	name = "\improper O.S.I. body armor"
	desc = "Ты выше добра и зла, супермен. Ты работаешь на правительство. Ты инструмент, парень, инструмент! Соединённые Штаты «закрой свой грёбаный третий глаз» создали тебя с одной-единственной целью, блядь, не просто так! Нельзя научить молоток любить гвозди, сынок. Этот номер не пройдёт!"
	icon_state = "osi_suit"
	item_state = "osi_suit"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/tmc
	name = "\improper Lost M.C. cut"
	desc = "Даёт всем понять, что вы состоите в лучшей байкерской банде по эту сторону Олдерни."
	icon_state = "tmc_suit"
	item_state = "tmc_suit"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/pg
	name = "powder ganger jacket"
	desc = "Напомните службе безопасности об ошибке, которую они совершили, выдав заключённым подрывные заряды."
	icon_state = "pg_suit"
	item_state = "pg_suit"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/deckers
	name = "decker hoodie"
	desc = "База? База чего?"
	icon_state = "decker_suit"
	item_state = "decker_suit"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/morningstar
	name = "morningstar coat"
	desc = "Это пальто стоит больше, чем вы когда-либо зарабатывали за всю свою жизнь."
	icon_state = "morningstar_suit"
	item_state = "morningstar_suit"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/saints
	name = "Third Street Saints fur coat"
	desc = "Бренд этого пальто получил от Cosmo оценку 10 из 10 как лучший производитель пальто."
	icon_state = "saints_suit"
	item_state = "saints_suit"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/phantom
	name = "phantom thief coat"
	desc = "В этом незаметном, но стильном наряде вы подберётесь к врагам прежде, чем они вас заметят."
	icon_state = "phantom_suit"
	item_state = "phantom_suit"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/allies
	name = "allies body armor"
	desc = "Как насчёт заварушки!? Предоставлено DonkSoft Co. для исторической реконструкции Третьей мировой войны!"
	icon_state = "allies_armor"
	item_state = "allies_armor"
	body_parts_covered = CHEST|GROIN
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/soviet
	name = "soviet armored coat"
	desc = "Призывник прибыл! При поддержке DonkSoft Co. для исторической реконструкции Третьей мировой войны!"
	icon_state = "soviet_suit"
	item_state = "soviet_suit"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/yuri
	name = "yuri initiate coat"
	desc = "Юрий — повелитель! При поддержке DonkSoft Co. для исторической реконструкции Третьей мировой войны!"
	icon_state = "yuri_coat"
	item_state = "yuri_coat"
	body_parts_covered = CHEST|GROIN|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/sybil_slickers
	name = "sybil slickers protective gear"
	desc = "Подарено членам футбольной команды «Сибил Сликерс»!"
	icon_state = "football_armor_blue"
	item_state = "football_armor_blue"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/suit_digi.dmi'

/obj/item/clothing/suit/basil_boys
	name = "basil boys protective gear"
	desc = "Вручается членам футбольной команды Basil Boys!"
	icon_state = "football_armor_red"
	item_state = "football_armor_red"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/suit_digi.dmi'

/obj/item/clothing/suit/yakuza
	name = "tojo clan jacket"
	desc = "Куртка бешеной собаки."
	icon_state = "MajimaJacket"
	item_state = "MajimaJacket"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/dutch
	name = "dutch's jacket"
	desc = "Для тех долгих ночей на пляже Таити."
	icon_state = "DutchJacket"
	item_state = "DutchJacket"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/toggle/bomber
	name = "old bomber jacket"
	desc = "Похоже, кто-то вытащил это из мутного озера."
	icon_state = "bomberalt"
	item_state = "bomberalt"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	togglename = "молнию"

/obj/item/clothing/suit/toggle/jacket/hawaiian
	name = "black hawaiian shirt"
	desc = "Лёгкая и удобная рубашка."
	icon_state = "hawaiiblack"
	item_state = "hawaiiblack"
	togglename = "пуговицы"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/toggle/jacket/hawaiian/fuch
	name = "fuch hawaiian shirt"
	desc = "Лёгкая и удобная рубашка."
	icon_state = "hawaiifuchs"
	item_state = "hawaiifuchs"

/obj/item/clothing/suit/toggle/jacket/hawaiian/vine
	name = "vine hawaiian shirt"
	desc = "Лёгкая и удобная рубашка."
	icon_state = "hawaiivine"
	item_state = "hawaiivine"

/obj/item/clothing/suit/toggle/jacket/hawaiian/orange
	name = "orange hawaiian shirt"
	desc = "Лёгкая и удобная рубашка."
	icon_state = "hawaiiorange"
	item_state = "hawaiiorange"

/obj/item/clothing/suit/toggle/jacket/hawaiian/motu
	name = "motu hawaiian shirt"
	desc = "Лёгкая и удобная рубашка."
	icon_state = "hawaiimotu"
	item_state = "hawaiimotu"

/obj/item/clothing/suit/toggle/jacket/hawaiian/vice
	name = "vice hawaiian shirt"
	desc = "Лёгкая и удобная рубашка."
	icon_state = "hawaiivice"
	item_state = "hawaiivice"

/obj/item/clothing/suit/syndie_jacket
	name = "Cybertechnical Jacket"
	desc = "Кибернетическая куртка для гражданских лиц. Удобство, роскошь, технологичность, брутальность!"
	icon_state = "syndie_jacket"
	item_state = "syndie_jacket"
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/head/hooded/occult
	name = "Occult hood"
	desc = "Определённо придаёт вам более зловещий вид."
	icon_state = "occulthood"
	body_parts_covered = HEAD
	flags_inv = HIDEHAIR|HIDEEARS
	rad_flags = RAD_NO_CONTAMINATE

/obj/item/clothing/suit/hooded/occult
	name = "Occult collector's coat"
	desc = "Большое тяжёлое пальто с капюшоном, на подкладке из кожи и ткани цвета слоновой кости. Выглядит пыльным."
	icon_state = "occultcoat"
	hoodtype = /obj/item/clothing/head/hooded/occult
	body_parts_covered = CHEST|GROIN|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	no_t = TRUE
