//For custom items.

// Unless there's a digitigrade version make sure you add mutantrace_variation = NONE to all clothing/under and shoes - Pooj
// Digitigrade stuff is uniform_digi.dmi and digishoes.dmi in icons/mob

/obj/item/clothing/neck/cloak/inferno
	name = "Kiara's Cloak"
	desc = "Дизайн здесь кажется слишком знакомым."
	icon = 'icons/obj/custom.dmi'
	icon_state = "infcloak"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	item_state = "infcloak"
	w_class = WEIGHT_CLASS_SMALL
	body_parts_covered = CHEST|GROIN|LEGS|ARMS

/obj/item/clothing/neck/petcollar/inferno
	name = "Kiara's Collar"
	desc = "Мягкий черный воротник, который, кажется, растягивается и подходит любому, кто его носит."
	icon = 'icons/obj/custom.dmi'
	icon_state = "infcollar"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	item_state = "infcollar"
	tagname = null

/obj/item/clothing/accessory/medal/steele
	name = "Insignia Of Steele"
	desc = "Замысловатый кулон, который вручается тем, кто помогает ключевому члену корпорации Steele."
	icon = 'icons/obj/custom.dmi'
	icon_state = "steele"
	medaltype = "medal-silver"

/obj/item/toy/darksabre
	name = "Kiara's Sabre"
	desc = "Этот клинок выглядит так же опасно, как и его владелец."
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	icon_state = "darksabre"
	item_state = "darksabre"
	lefthand_file = 'modular_citadel/icons/mob/inhands/stunsword_left.dmi'
	righthand_file = 'modular_citadel/icons/mob/inhands/stunsword_right.dmi'
	attack_verb = list("attacked", "struck", "hit")

/obj/item/toy/darksabre/get_belt_overlay()
	return mutable_appearance('icons/obj/custom.dmi', "darksheath-darksabre")

/obj/item/toy/darksabre/get_worn_belt_overlay(icon_file)
	return mutable_appearance(icon_file, "darksheath-darksabre")

/obj/item/storage/belt/sabre/darksabre
	name = "Ornate Sheathe"
	desc = "Изысканные и довольно зловещие на вид ножны для сабли."
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	icon_state = "darksheath"
	item_state = "darksheath"
	fitting_swords = list(/obj/item/toy/darksabre)
	starting_sword = /obj/item/toy/darksabre

/obj/item/clothing/suit/armor/vest/darkcarapace
	name = "Dark Armor"
	desc = "Темный нефункциональный доспех с красно-черной отделкой."
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	icon_state = "darkcarapace"
	item_state = "darkcarapace"
	blood_overlay_type = "armor"
	dog_fashion = /datum/dog_fashion/back
	armor_type = /datum/armor/none

/obj/item/clothing/neck/scarf/zomb
	name = "A special scarf"
	icon = 'icons/obj/custom.dmi'
	icon_state = "zombscarf"
	desc = "Модный воротник"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	dog_fashion = /datum/dog_fashion/head

/obj/item/clothing/suit/toggle/labcoat/mad/red
	name = "\improper The Mad's labcoat"
	desc = "Пальто необычного вида."
	icon = 'icons/obj/custom.dmi'
	icon_state = "labred"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	item_state = "labred"
	mutantrace_variation = NONE

/obj/item/clothing/suit/toggle/labcoat/labredblack
	name = "Black and Red Coat"
	desc = "Пальто необычного вида."
	icon = 'icons/obj/custom.dmi'
	icon_state = "labredblack"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	item_state = "labredblack"
	mutantrace_variation = NONE

/obj/item/toy/plush/carrot
	name = "carrot plushie"
	desc = "Обычная морковка полезна для глаз, но эта больше подходит для объятий, чем для еды."
	icon = 'icons/obj/hydroponics/harvest.dmi'
	icon_state = "carrot"
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("slapped")
	resistance_flags = FLAMMABLE
	squeak_override = list('sound/items/bikehorn.ogg'= 1)

/obj/item/clothing/neck/cloak/carrot
	name = "carrot cloak"
	desc = "Плащ в форме и цвете морковки!"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	icon_state = "carrotcloak"
	item_state = "carrotcloak"
	w_class = WEIGHT_CLASS_SMALL
	body_parts_covered = CHEST|GROIN|LEGS|ARMS

/obj/item/storage/backpack/satchel/carrot
	name = "carrot satchel"
	desc = "Сумка в виде морковки."
	icon = 'icons/obj/custom.dmi'
	icon_state = "satchel_carrot"
	item_state = "satchel_carrot"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'

/obj/item/storage/backpack/satchel/carrot/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/squeak, list('sound/items/toysqueak1.ogg'=1), 50)

/obj/item/toy/plush/tree
	name = "christmass tree plushie"
	desc = "Праздничный плюш, который скрипит, когда его сжимаешь!"
	icon = 'icons/obj/custom.dmi'
	icon_state = "pine_c"
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("slapped")
	resistance_flags = FLAMMABLE
	squeak_override = list('sound/misc/server-ready.ogg'= 1)

/obj/item/clothing/neck/cloak/festive
	name = "Celebratory Cloak of Morozko"
	desc = " Вероятно, оно защитит от снега, угля или эльфов."
	icon = 'icons/obj/custom.dmi'
	icon_state = "festive"
	item_state = "festive"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	w_class = WEIGHT_CLASS_SMALL
	body_parts_covered = CHEST|GROIN|LEGS|ARMS

/obj/item/clothing/mask/luchador/zigfie
	name = "Alboroto Rosa mask"
	icon = 'icons/obj/custom.dmi'
	icon_state = "lucharzigfie"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	item_state = "lucharzigfie"

/obj/item/clothing/head/hardhat/reindeer/fluff
	armor_type = /datum/armor/none
	name = "novelty reindeer hat"
	desc = "Немного искусственных рогов и очень искусственный красный нос – при поддержке PWR Game(tm)"
	icon_state = "hardhat0_reindeer"
	item_state = "hardhat0_reindeer"
	hat_type = "reindeer"
	flags_inv = 0

	brightness_on = 0 //luminosity when on
	dynamic_hair_suffix = ""

/obj/item/clothing/head/santa/fluff
	name = "santa's hat"
	desc = "В первый день Рождества мой работодатель подарил мне! - От Влада с Салатом"
	icon_state = "santahatnorm"
	item_state = "that"
	dog_fashion = /datum/dog_fashion/head/santa

//Removed all of the space flags from this suit so it utilizes nothing special.
/obj/item/clothing/suit/space/santa/fluff
	name = "Santa's suit"
	desc = "Празднично!"
	icon_state = "santa"
	item_state = "santa"
	slowdown = 0

/obj/item/clothing/mask/hheart
	name = "The Hollow heart"
	desc = "Иногда вещи слишком велики, чтобы их скрывать."
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	anthro_mob_worn_overlay = 'icons/mob/clothing/mask_muzzled.dmi'
	icon_state = "hheart"
	item_state = "hheart"
	clothing_flags = ALLOWINTERNALS
	flags_inv = HIDEFACE|HIDEFACIALHAIR
	mutantrace_variation = STYLE_MUZZLE

/obj/item/clothing/suit/trenchcoat/green
	name = "Reece's Great Coat"
	desc = "Вы можете поклясться, что это было в ваших кошмарах после того, как вы съели слишком много овощей."
	icon = 'icons/obj/custom.dmi'
	icon_state = "hos-g"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	item_state = "hos-g"
	body_parts_covered = CHEST|GROIN|ARMS|LEGS
	mutantrace_variation = NONE

/obj/item/reagent_containers/food/drinks/flask/russian
	name = "russian flask"
	desc = "Каждый хороший российский космонавт знает, что куда бы они ни пошли, полезно взять с собой пару пинт виски."
	icon = 'icons/obj/custom.dmi'
	icon_state = "russianflask"
	volume = 60

/obj/item/clothing/mask/gas/stalker
	name = "S.T.A.L.K.E.R. mask"
	desc = "Пахнет четвертым реактором."
	icon = 'icons/obj/custom.dmi'
	item_state = "stalker"
	mob_overlay_icon = 'icons/mob/clothing/mask.dmi'
	anthro_mob_worn_overlay = 'icons/mob/clothing/mask_muzzled.dmi'
	icon_state = "stalker"
	alternate_screams = RUSSIAN_SCREAMS
	w_class = WEIGHT_CLASS_SMALL

/obj/item/clothing/mask/gas/military
	name = "Military Gas Mask"
	desc = "Редкий противогаз ЧВК, один из очень дорогих. Внутри выглядит комфортно носить какое-то время. Однако кроваво-красные глаза, кажется, смотрят на тебя. Противный."
	icon = 'icons/obj/custom.dmi'
	anthro_mob_worn_overlay = 'icons/mob/clothing/mask_muzzled.dmi'
	item_state = "mgas"
	mob_overlay_icon = 'icons/mob/clothing/mask.dmi'
	icon_state = "mgas"
	w_class = WEIGHT_CLASS_SMALL

/obj/item/reagent_containers/food/drinks/flask/steel
	name = "The End"
	desc = "Простая стальная колба, запечатанная замком и ключом. На лицевой стороне надпись «Конец»."
	icon = 'icons/obj/custom.dmi'
	icon_state = "steelflask"
	volume = 60

/obj/item/clothing/neck/petcollar/stripe //don't really wear this though please c'mon seriously guys
	name = "collar"
	desc = "Это воротник..."
	icon = 'icons/obj/custom.dmi'
	icon_state = "petcollar-stripe"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	item_state = "petcollar-stripe"
	tagname = null

/obj/item/clothing/under/costume/singer/yellow/custom
	name = "bluish performer's outfit"
	desc = "Просто глядя на это, хочется петь."
	icon = 'icons/obj/custom.dmi'
	icon_state = "singer"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	item_state = "singer"
	fitted = NO_FEMALE_UNIFORM
	alternate_worn_layer = DRESS_LAYER
	can_adjust = 0
	mutantrace_variation = NONE

/obj/item/clothing/shoes/sneakers/pink
	icon = 'icons/obj/custom.dmi'
	icon_state = "pink"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	item_state = "pink"
	mutantrace_variation = NONE

/obj/item/clothing/neck/tie/bloodred
	name = "Blood Red Tie"
	desc = "Галстук-застежка из неошелка. У этого есть черная буква S на кончике, и он выглядит довольно уникально."
	icon = 'icons/obj/custom.dmi'
	icon_state = "bloodredtie"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'

/obj/item/clothing/suit/puffydress
	name = "Puffy Dress"
	desc = "Вечернее пышное черно-красное платье в викторианском стиле."
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	icon_state = "puffydress"
	item_state = "puffydress"
	body_parts_covered = CHEST|GROIN|LEGS
	mutantrace_variation = NONE

/obj/item/clothing/suit/vermillion
	name = "vermillion clothing"
	desc = "Немного одежды."
	icon_state = "vermillion"
	item_state = "vermillion"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS|HANDS
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	mutantrace_variation = NONE

/obj/item/clothing/under/sweater/black/naomi
	name = "worn black sweater"
	mutantrace_variation = NONE
	desc = "Любимый свитер со следами нескольких чисток и перешивок. И несколько пятен. Это кошачья шерсть?"

/obj/item/clothing/neck/petcollar/naomi
	name = "worn pet collar"
	desc = "Ошейник для домашних животных, который выглядит хорошо использованным."

/obj/item/clothing/neck/cloak/green
	name = "Generic Green Cloak"
	desc = "Этот плащ не кажется чем-то особенным."
	icon = 'icons/obj/custom.dmi'
	icon_state = "wintergreencloak"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	item_state = "wintergreencloak"
	w_class = WEIGHT_CLASS_SMALL
	body_parts_covered = CHEST|GROIN|LEGS|ARMS

/obj/item/clothing/head/paperhat
	name = "paperhat"
	desc = "Лист бумаги, сложенный в аккуратную шапочку."
	icon = 'icons/obj/clothing/hats.dmi'
	icon_state = "paperhat"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	item_state = "paperhat"

/obj/item/clothing/suit/toggle/labcoat/mad/techcoat
	name = "Techomancers Labcoat"
	desc = "Пальто необычного вида."
	icon = 'icons/obj/custom.dmi'
	icon_state = "rdcoat"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	item_state = "rdcoat"
	mutantrace_variation = NONE

/obj/item/custom/leechjar
	name = "Jar of Leeches"
	desc = "Сомнительное панацея. Пробка, кажется, запечатана довольно хорошо, и стекло невозможно разбить."
	icon = 'icons/obj/custom.dmi'
	icon_state = "leechjar"
	item_state = "leechjar"

/obj/item/clothing/neck/devilwings
	name = "Strange Wings"
	desc = "Эти странные крылья выглядят так, словно когда-то были прикреплены к чему-то... или кому-то...? В любом случае, их присутствие заставляет вас чувствовать себя неловко.."
	icon = 'icons/obj/custom.dmi'
	icon_state = "devilwings"
	mob_overlay_icon = 'modular_citadel/icons/mob/clothing/devilwings64x64.dmi'
	item_state = "devilwings"
	worn_x_dimension = 64
	worn_y_dimension = 34

/obj/item/clothing/neck/flagcape
	name = "Flag Cape"
	desc = "Истинно патриотическая форма героического облачения."
	icon = 'icons/obj/custom.dmi'
	resistance_flags = FLAMMABLE
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	icon_state = "flagcape"
	item_state = "flagcape"

/obj/item/clothing/shoes/jackboots/lucky
	name = "Lucky Jackboots"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	anthro_mob_worn_overlay ='icons/mob/clothing/feet_digi.dmi'
	desc = "Удобные сапоги Lucky Jackboots с надписью Luck."
	item_state = "luckyjack"
	icon_state = "luckyjack"


/obj/item/clothing/under/custom/lunasune
	name = "Divine Robes"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	desc = "Небесные одежды кицунэ Луна Тыква, от них можно почувствовать исходящее сияние."
	item_state = "Divine_robes"
	icon_state = "Divine_robes"
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/custom/leoskimpy
	name = "Leon's Skimpy Outfit"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	desc =  "Довольно скудный наряд."
	item_state = "shark_cloth"
	icon_state = "shark_cloth"
	mutantrace_variation = NONE

/obj/item/clothing/under/custom/mimeoveralls
	name = "Mime's Overalls"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	desc = "Нетрадиционный наряд мима, дополненный дурацким комбинезоном."
	item_state = "moveralls"
	icon_state = "moveralls"
	mutantrace_variation = NONE

/obj/item/clothing/suit/hooded/cloak/zuliecloak
	name = "Project: Zul-E"
	desc = "Стандартная версия прототипа плаща, выданная начальством НаноТрейзен. Он на удивление толстый и тяжелый для плаща, несмотря на то, что большая часть его технологий удалена. В комплект также входит блюспейс-брелок, который вызывает на пользователя соответствующую шляпу. Потертая надпись на внутренней стороне плаща гласит: «Fleuret»… остальное выцветло."
	icon_state = "zuliecloak"
	item_state = "zuliecloak"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	hoodtype = /obj/item/clothing/head/hooded/cloakhood/zuliecloak
	body_parts_covered = CHEST|ARMS
	slot_flags = ITEM_SLOT_OCLOTHING //it's a cloak. it's cosmetic. so why the hell not? what could possibly go wrong?
	mutantrace_variation = STYLE_DIGITIGRADE|USE_TAUR_CLIP_MASK|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/head/hooded/cloakhood/zuliecloak
	name = "NT Special Issue"
	desc = "Эта шляпа, несомненно, лучшая из всех, передаваемых синим цветом в CentComm и обратно. Пахнет рыбой и чаем с оттенком антагонизма."
	icon_state = "zuliecap"
	item_state = "zuliecap"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	flags_inv = HIDEEARS|HIDEHAIR
	mutantrace_variation = STYLE_DIGITIGRADE|USE_TAUR_CLIP_MASK|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/blackredgold
	name = "Multicolor Coat"
	desc = "Странно особенное пальто черного, красного и золотого цветов."
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	icon_state = "redgoldjacket"
	item_state = "redgoldjacket"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = NONE

/obj/item/clothing/suit/kimono
	name = "Blue Kimono"
	desc = "Традиционное кимоно синего цвета с фиолетовыми цветами."
	icon_state = "kimono"
	item_state = "kimono"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = NONE

/obj/item/clothing/suit/commjacket
	name = "Dusty Commisar's Cloak"
	desc = "Пальто имперского комиссара, прямо с передовой, полное грязи, пулевых отверстий и десятков маленьких карманов. Рядом с любопытным беркутом, сидящим на левой груди, на внутренней части пальто отчетливо видна надпись «200th Venoland». Однако он, безусловно, обладает впечатляющим талантом."
	icon_state = "commjacket"
	item_state = "commjacket"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = NONE

/obj/item/clothing/under/custom/mw2_russian_para
	name = "Russian Paratrooper Jumper"
	desc = "Старинный десантный комбинезон российского производства имеет множество карманов для удобного хранения снаряжения ушедшей эпохи. Каким бы громоздким он ни выглядел, он потрясающе легкий!"
	icon_state = "mw2_russian_para"
	item_state = "mw2_russian_para"
	alternate_screams = RUSSIAN_SCREAMS
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/uniforms_digi.dmi' // BLUEMOON ADD custom icons for anthro
	mutantrace_variation = STYLE_DIGITIGRADE // BLUEMOON ADD enabling icons for anthro

/obj/item/clothing/gloves/longblackgloves
	name = "Luna's Gauntlets"
	desc = "Кажется, эти перчатки покрыты слоем слизи, возможно, вам следует вернуть их законному владельцу."
	icon_state = "longblackgloves"
	item_state = "longblackgloves"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'

/obj/item/clothing/under/custom/trendy_fit
	name = "Trendy Fitting Clothing"
	desc = "Наряд прямо из скуки космоса, такую вещь может носить только тот, кто пытается развлечься по пути к следующему пункту назначения."
	icon_state = "trendy_fit"
	item_state = "trendy_fit"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	mutantrace_variation = NONE

/obj/item/clothing/head/blueberet
	name = "Atmos Beret"
	desc = "Приталенный берет, разработанный для ношения компанией Atmos Techs."
	icon_state = "blueberet"
	item_state = "blueberet"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	dynamic_hair_suffix = ""

/obj/item/clothing/head/flight
	name = "flight goggles"
	desc = "Летные очки старого образца с кожаной кепкой."
	icon_state = "flight-g"
	item_state = "flight-g"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'

/obj/item/clothing/neck/necklace/onion
	name = "Onion Necklace"
	desc = "Пучок лука, соединенный вместе, образует ожерелье."
	icon = 'icons/obj/custom.dmi'
	icon_state = "onion"
	item_state = "onion"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'

/obj/item/clothing/under/custom/mikubikini
	name = "starlight singer bikini"
	desc = " "
	icon_state = "mikubikini"
	item_state = "mikubikini"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|USE_TAUR_CLIP_MASK|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/mikujacket
	name = "starlight singer jacket"
	desc = " "
	icon_state = "mikujacket"
	item_state = "mikujacket"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	mutantrace_variation = NONE

/obj/item/clothing/head/mikuhair
	name = "starlight singer hair"
	desc = " "
	icon_state = "mikuhair"
	item_state = "mikuhair"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	mutantrace_variation = NONE
	flags_inv = HIDEHAIR

/obj/item/clothing/gloves/mikugloves
	name = "starlight singer gloves"
	desc = " "
	icon_state = "mikugloves"
	item_state = "mikugloves"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	mutantrace_variation = NONE

/obj/item/clothing/shoes/sneakers/mikuleggings
	name = "starlight singer leggings"
	desc = " "
	icon_state = "mikuleggings"
	item_state = "mikuleggings"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	mutantrace_variation = NONE

//obj/item/toy/plush/mammal/dog/fritz
//	icon = 'icons/obj/custom.dmi'
//	icon_state = "fritz"
//	attack_verb = list("barked", "boofed", "shotgun'd")
//	obj_flags = UNIQUE_RENAME
//	unique_reskin = list(
//		"Goodboye" = list("icon_state" = "fritz"),
//		"Badboye" = list("icon_state" = "fritz_bad")
//	)
//	mutantrace_variation = NONE   //Нету у нас этого в спрайтах

/obj/item/clothing/neck/cloak/polychromic/polyce
	name = "polychromic embroidered cloak"
	desc = "Роскошный плащ, расшитый полихромной нитью узором, напоминающим об обладателе неограниченной власти."
	icon_state = "polyce"
	poly_colors = list("#808080", "#8CC6FF", "#FF3535")

/obj/item/clothing/under/custom/customskirt
	name = "unzipped atmos skirt"
	desc = "Юбка-комбинезон атмосферного техника, верхняя половина которой застёгнута и обёрнута вокруг талии."
	icon_state = "atmos_skirt"
	item_state = "atmos_skirt"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	fitted = FEMALE_UNIFORM_TOP

/obj/item/clothing/head/halo
	name = "transdimensional halo"
	desc = "нимб странной формы, волшебным образом парящий над головой."
	icon_state = "halo"
	item_state = "halo"
	icon = 'icons/mob/clothing/custom_w.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	dynamic_hair_suffix = ""

/obj/item/clothing/under/custom/vest
	name = "vest"
	desc = "Жилет с подчеркивающей его рубашкой."
	icon_state = "vest"
	item_state = "vest"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/suit/custom/exo
	name = "Full ExoFrame"
	desc = "Костюм, специально разработанный для тех, кто живет и дышит оборудованием со специально оснащенными роботами-манипуляторами для точной работы даже на самых опасных работах."
	icon_state = "frame"
	item_state = "frame"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	mutantrace_variation = NONE

/obj/item/clothing/neck/petcollar/donorchoker
	name = "NT Choker"
	desc = "Собственность NT с 21 января 2562 года."
	icon = 'icons/obj/custom.dmi'
	icon_state = "choker"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	item_state = "choker"

/obj/item/clothing/mask/breath/mmask
	name = "Strange Metal Mask"
	desc = "Странная металлическая маска."
	icon = 'icons/obj/custom.dmi'
	item_state = "mmask"
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	anthro_mob_worn_overlay = 'icons/mob/clothing/mask_muzzled.dmi'
	icon_state = "mmask"

/obj/item/clothing/under/smaiden
	name = "shrine maiden outfit"
	desc = "Кажется сомнительно тесным для религиозных целей."
	icon_state = "smaiden"
	item_state = "smaiden"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|USE_TAUR_CLIP_MASK|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/spacehoodie
	name = "space hoodie"
	desc = "Вы не знаете, почему существует эта толстовка... но она есть, и она удобна."
	icon_state = "starhoodie"
	item_state = "starhoodie"
	icon = 'icons/obj/custom.dmi'
	mob_overlay_icon = 'icons/mob/clothing/custom_w.dmi'
	mutantrace_variation = NONE

// Poker chips: /obj/item/coin/Initialize overwrites icon_state to economy.dmi sprites; restore custom art after ..()
/obj/item/coin/pokerchip
	name = "poker chip"
	desc = "Покерная фишка."
	icon = 'icons/obj/custom.dmi'
	custom_materials = list()
	material_flags = NONE
	value = 0
	var/chip_icon = "c_red"

/obj/item/coin/pokerchip/Initialize(mapload)
	. = ..()
	icon = 'icons/obj/custom.dmi'
	icon_state = chip_icon
	item_state = chip_icon

/obj/item/coin/pokerchip/play_coin_flip_animation()
	return

/obj/item/coin/pokerchip/apply_coin_flip_icon_state()
	icon_state = chip_icon
	item_state = chip_icon

/obj/item/coin/pokerchip/coin_flip_hear_message()
	return "<span class='hear'>You hear plastic clattering.</span>"

/obj/item/coin/pokerchip/red
	name = "red pokerchip"
	desc = "Красная фишка для покера."
	chip_icon = "c_red"

/obj/item/coin/pokerchip/blue
	name = "blue pokerchip"
	desc = "Синяя фишка для покера."
	chip_icon = "c_blue"

/obj/item/coin/pokerchip/green
	name = "green pokerchip"
	desc = "Зеленая фишка для покера."
	chip_icon = "c_green"

/obj/item/coin/pokerchip/black
	name = "black pokerchip"
	desc = "Черная фишка для покера."
	chip_icon = "c_black"

/obj/item/storage/box/pockerchips
	name = "tray of pocker chips"
	desc = "Поднос с зелеными, красными, синими и черными фишками для покера."
	icon_state = "c_holder"
	icon = 'icons/obj/custom.dmi'
	illustration=null

/obj/item/storage/box/pockerchips/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_items = 50
	STR.max_combined_w_class = WEIGHT_CLASS_TINY * 50
	STR.can_hold = typecacheof(/obj/item/coin/pokerchip)

/obj/item/storage/box/pockerchips/PopulateContents()
	for(var/i in 1 to 5)
		new /obj/item/coin/pokerchip/red(src)
	for(var/i in 1 to 10)
		new /obj/item/coin/pokerchip/blue(src)
	for(var/i in 1 to 15)
		new /obj/item/coin/pokerchip/black(src)
	for(var/i in 1 to 20)
		new /obj/item/coin/pokerchip/green(src)

//Bluemood ADD

/obj/item/clothing/head/assu_helmet/bp_helmet
	name = "Old bullet proof helmet"
	desc = "Шлем BP старой версии. Этот шлем без броневых пластин, такой простой шлем в крутом стиле."
	icon_state = "epic_bp_helmet"
	icon = 'icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'icons/mob/clothing/head.dmi'
	mutantrace_variation = STYLE_MUZZLE
	actions_types = list(/datum/action/item_action/toggle)
	can_toggle = TRUE
	mutantrace_variation = STYLE_MUZZLE
	flags_inv = HIDEEARS | HIDEHAIR | HIDEHAIR
	flags_cover = NONE
	visor_flags_inv = NONE
	visor_flags_cover = NONE

/obj/item/clothing/head/assu_helmet/bp_helmet/attack_self(mob/user)
	if(can_toggle && !user.incapacitated())
		if(world.time > cooldown + toggle_cooldown)
			cooldown = world.time
			up = !up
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

//Bluemood End
