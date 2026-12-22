

/obj/item/clothing/head/centhat
	name = "\improper CentCom hat"
	icon_state = "centcom"
	desc = "Хорошо быть императором."
	item_state = "that"
	flags_inv = 0
	armor_type = /datum/armor/centhat
	strip_delay = 80


/obj/item/clothing/head/centhat/cap
	name = "\improper CentCom Cap"
	icon_state = "centcom_cap"


/obj/item/clothing/head/spacepolice
	name = "space police cap"
	desc = "Синяя кепка для повседневного патрулирования."
	icon_state = "policecap_families"
	item_state = "policecap_families"

/obj/item/clothing/head/powdered_wig
	name = "powdered wig"
	desc = "Напудренный парик."
	icon_state = "pwig"
	item_state = "pwig"

/obj/item/clothing/head/that
	name = "top-hat"
	desc = "Это шляпа в стиле амишей."
	icon_state = "tophat"
	item_state = "that"
	throwforce = 1

	dog_fashion = /datum/dog_fashion/head
	beepsky_fashion = /datum/beepsky_fashion/tophat

/obj/item/clothing/head/canada
	name = "striped red tophat"
	desc = "Пахнет свежими дырочками от пончиков. / <i>Аромат свежих пончиков.</i>"
	icon_state = "canada"
	item_state = "canada"

/obj/item/clothing/head/redcoat
	name = "redcoat's hat"
	icon_state = "redcoat"
	desc = "<i>'Я думаю, это рыжий.'</i>"

/obj/item/clothing/head/mailman
	name = "mailman's hat"
	icon_state = "mailman"
	desc = "<i>'Точно в срок'</i> Головной убор почтовой службы."

/obj/item/clothing/head/plaguedoctorhat
	name = "plague doctor's hat"
	desc = "Когда-то их использовали чумные врачи. Они практически бесполезны."
	icon_state = "plaguedoctor"
	permeability_coefficient = 0.01

/obj/item/clothing/head/hasturhood
	name = "hastur's hood"
	desc = "Это <i> невыразимо стильный </i>."
	icon_state = "hasturhood"
	flags_inv = HIDEHAIR
	flags_cover = HEADCOVERSEYES

/obj/item/clothing/head/nursehat
	name = "nurse's hat"
	desc = "Это позволяет быстро идентифицировать обученный медицинский персонал."
	icon_state = "nursehat"
	dynamic_hair_suffix = ""

	dog_fashion = /datum/dog_fashion/head/nurse

/obj/item/clothing/head/syndicatefake
	name = "black space-helmet replica"
	icon_state = "syndicate-helm-black-red"
	item_state = "syndicate-helm-black-red"
	desc = "Пластиковая копия космического шлема агента Синдиката. В этом ты будешь выглядеть как настоящий кровожадный агент Синдиката! Это игрушка, она не предназначена для использования в космосе!"
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT
	mutantrace_variation = STYLE_MUZZLE
	dynamic_hair_suffix = ""

/obj/item/clothing/head/cueball
	name = "cueball helmet"
	desc = "Большой безликий белый шар, предназначенный для ношения на голове. Как ты вообще видишь эту штуку?"
	icon_state = "cueball"
	item_state="cueball"
	flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT
	dynamic_hair_suffix = ""

/obj/item/clothing/head/snowman
	name = "Snowman Head"
	desc = "Шарик из белого пенопласта. Такой праздничный."
	icon_state = "snowman_h"
	item_state = "snowman_h"
	flags_cover = HEADCOVERSEYES
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT
	dynamic_hair_suffix = ""

/obj/item/clothing/head/justice
	name = "justice hat"
	desc = "Боритесь за то, что праведно!"
	icon_state = "justicered"
	item_state = "justicered"
	flags_inv = HIDEHAIR|HIDEEARS|HIDEEYES|HIDEFACE|HIDEFACIALHAIR|HIDESNOUT
	flags_cover = HEADCOVERSEYES

/obj/item/clothing/head/justice/blue
	icon_state = "justiceblue"
	item_state = "justiceblue"

/obj/item/clothing/head/justice/yellow
	icon_state = "justiceyellow"
	item_state = "justiceyellow"

/obj/item/clothing/head/justice/green
	icon_state = "justicegreen"
	item_state = "justicegreen"

/obj/item/clothing/head/justice/pink
	icon_state = "justicepink"
	item_state = "justicepink"

/obj/item/clothing/head/rabbitears
	name = "rabbit ears"
	desc = "В них вы будете выглядеть бесполезным и пойдет только на пользу вашей сексуальной привлекательности."
	icon_state = "bunny"
	dynamic_hair_suffix = ""
	dog_fashion = /datum/dog_fashion/head/rabbit

/obj/item/clothing/head/flatcap
	name = "flat cap"
	desc = "Кепка рабочего человека."
	icon_state = "flat_cap"
	item_state = "detective"

/obj/item/clothing/head/pirate
	name = "Pirate hat"
	desc = "Ярр."
	icon_state = "pirate"
	item_state = "pirate"

	dog_fashion = /datum/dog_fashion/head/pirate
	beepsky_fashion = /datum/beepsky_fashion/pirate

/obj/item/clothing/head/pirate/captain
	name = "Pirate captain hat"
	icon_state = "hgpiratecap"
	item_state = "hgpiratecap"

/obj/item/clothing/head/bandana
	name = "Pirate bandana"
	desc = "Ярр."
	icon_state = "bandana"
	item_state = "bandana"
	dynamic_hair_suffix = ""

/obj/item/clothing/head/bowler
	name = "bowler-hat"
	desc = "Джентльмены, элита на борту!"
	icon_state = "bowler"
	item_state = "bowler"
	dynamic_hair_suffix = ""

/obj/item/clothing/head/witchwig
	name = "witch costume wig"
	desc = "Ээээ~хехехехехехехе!"
	icon_state = "witch"
	item_state = "witch"
	flags_inv = HIDEHAIR

/obj/item/clothing/head/chicken
	name = "chicken suit head"
	desc = "Бкау!"
	icon_state = "chickenhead"
	item_state = "chickensuit"
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT

/obj/item/clothing/head/richard
	name = "Richard Head"
	desc = "Бкау!"
	icon_state = "richard"
	item_state = "chickensuit"
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT

/obj/item/clothing/head/griffin
	name = "griffon head"
	desc = "Почему не «голова орла»? Кто знает."
	icon_state = "griffinhat"
	item_state = "griffinhat"
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT

/obj/item/clothing/head/bearpelt
	name = "bear pelt hat"
	desc = "Нечеткий."
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "bearpelt"
	item_state = "bearpelt"

/obj/item/clothing/head/xenos
	name = "xenos helmet"
	icon_state = "xenos"
	item_state = "xenos_helm"
	desc = "Шлем, сделанный из хитиновой шкуры пришельцев."
	alternate_screams = list('sound/voice/hiss6.ogg')
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT

/obj/item/clothing/head/fedora
	name = "fedora"
	icon_state = "fedora"
	item_state = "fedora"
	desc = "Действительно крутая шляпа, если ты гангстер. Действительно паршивая шляпа, если нет."
	pocket_storage_component_path = /datum/component/storage/concrete/pockets/small

	beepsky_fashion = /datum/beepsky_fashion/fedora

/obj/item/clothing/head/fedora/suicide_act(mob/user)
	if(user.gender == FEMALE)
		return FALSE
	var/mob/living/carbon/human/H = user
	user.visible_message("<span class='suicide'>[user] is donning [src]! It looks like [user.ru_who()] trying to be nice to girls.</span>")
	user.say("M'lady.", forced = "fedora suicide")
	sleep(10)
	H.facial_hair_style = "Neckbeard"
	return(BRUTELOSS)

/obj/item/clothing/head/sombrero
	name = "sombrero"
	icon_state = "sombrero"
	item_state = "sombrero"
	desc = "Вы можете практически попробовать фиесту."
	flags_inv = HIDEEARS

	dog_fashion = /datum/dog_fashion/head/sombrero
	beepsky_fashion = /datum/beepsky_fashion/sombrero

/obj/item/clothing/head/sombrero/green
	name = "green sombrero"
	icon_state = "greensombrero"
	item_state = "greensombrero"
	desc = "Элегантный, как танцующий кактус."
	flags_inv = HIDEEARS|HIDEFACE

	dog_fashion = null

/obj/item/clothing/head/sombrero/shamebrero
	name = "shamebrero"
	icon_state = "shamebrero"
	item_state = "shamebrero"
	desc = "Если он включен, он никогда не отключается."

	dog_fashion = null

/obj/item/clothing/head/sombrero/shamebrero/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, SHAMEBRERO_TRAIT)

/obj/item/clothing/head/cone
	desc = "Этот конус пытается вас о чем-то предупредить!"
	name = "warning cone"
	icon = 'icons/obj/janitor.dmi'
	icon_state = "cone"
	item_state = "cone"
	force = 1
	throwforce = 3
	throw_speed = 2
	throw_range = 5
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("warned", "cautioned", "smashed")
	resistance_flags = NONE
	dynamic_hair_suffix = ""

/obj/item/clothing/head/santa
	name = "santa hat"
	desc = "В первый день Рождества мой работодатель подарил мне!"
	icon_state = "santahatnorm"
	item_state = "that"
	cold_protection = HEAD
	min_cold_protection_temperature = FIRE_HELM_MIN_TEMP_PROTECT
	heat_protection = HEAD
	max_heat_protection_temperature = COAT_MAX_TEMP_PROTECT
	dog_fashion = /datum/dog_fashion/head/santa
	beepsky_fashion = /datum/beepsky_fashion/santa

/obj/item/clothing/head/jester
	name = "jester hat"
	desc = "Шапка с колокольчиками, придающая костюму веселья."
	icon_state = "jester_hat"
	dynamic_hair_suffix = ""

/obj/item/clothing/head/rice_hat
	name = "rice hat"
	desc = "Добро пожаловать на рисовые поля, ублюдок."
	icon_state = "rice_hat"

/obj/item/clothing/head/lizard
	name = "lizardskin cloche hat"
	desc = "Сколько ящериц погибло, чтобы сделать эту шляпу? Недостаточно."
	icon_state = "lizard"

/obj/item/clothing/head/papersack
	name = "paper sack hat"
	desc = "Бумажный пакет с грубыми дырочками для глаз. Полезно для сокрытия своей личности или уродства."
	icon_state = "papersack"
	flags_inv = HIDEHAIR|HIDEFACE|HIDEEARS|HIDESNOUT

/obj/item/clothing/head/papersack/smiley
	name = "paper sack hat"
	desc = "Бумажный пакет с грубыми отверстиями для глаз и схематичной улыбкой, нарисованной спереди. Совсем не жутко."
	icon_state = "papersack_smile"
	flags_inv = HIDEHAIR|HIDEFACE|HIDEEARS|HIDESNOUT

/obj/item/clothing/head/crown
	name = "crown"
	desc = "Корона, достойная короля, может быть, мелкого короля."
	icon_state = "crown"
	armor_type = /datum/armor/crown
	resistance_flags = FIRE_PROOF
	dynamic_hair_suffix = ""

	beepsky_fashion = /datum/beepsky_fashion/king

/obj/item/clothing/head/crown/fancy
	name = "magnificent crown"
	desc = "Корона, которую носят только высшие императоры <s>земли</s> космоса."
	icon_state = "fancycrown"

/obj/item/clothing/head/scarecrow_hat
	name = "scarecrow hat"
	desc = "Простая соломенная шляпа."
	icon_state = "scarecrow_hat"

/obj/item/clothing/head/lobsterhat
	name = "foam lobster head"
	desc = "Когда все идет к краху, защита головы — лучший выбор."
	icon_state = "lobster_hat"
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT

/obj/item/clothing/head/drfreezehat
	name = "doctor freeze's wig"
	desc = "Крутой парик для крутых людей."
	icon_state = "drfreeze_hat"
	flags_inv = HIDEHAIR

/obj/item/clothing/head/pharaoh
	name = "pharaoh hat"
	desc = "Ходи как египтянин."
	icon_state = "pharaoh_hat"
	icon_state = "pharaoh_hat"

/obj/item/clothing/head/jester/alt
	name = "jester hat"
	desc = "Шапка с колокольчиками, придающая костюму веселья."
	icon_state = "jester_hat2"
	dynamic_hair_suffix = ""

/obj/item/clothing/head/nemes
	name = "headdress of Nemes"
	desc = "Роскошная космическая гробница в комплект не входит."
	icon_state = "nemes_headdress"
	icon_state = "nemes_headdress"

/obj/item/clothing/head/frenchberet
	name = "french beret"
	desc = "Качественный берет, наполненный ароматом заядлых курящих и любящих вино парижан. По какой-то причине вы чувствуете себя менее склонным к участию в военном конфликте."
	icon_state = "beretblack"
	dynamic_hair_suffix = ""

/obj/item/clothing/head/frenchberet/equipped(mob/M, slot)
	. = ..()
	if (slot == ITEM_SLOT_HEAD)
		RegisterSignal(M, COMSIG_MOB_SAY, PROC_REF(handle_speech))
	else
		UnregisterSignal(M, COMSIG_MOB_SAY)

/obj/item/clothing/head/frenchberet/dropped(mob/M)
	. = ..()
	UnregisterSignal(M, COMSIG_MOB_SAY)

/obj/item/clothing/head/frenchberet/proc/handle_speech(datum/source, list/speech_args)
	var/message = speech_args[SPEECH_MESSAGE]
	if(message[1] != "*" && message[1] != "!")
		message = " [message]"
		var/list/french_words = strings("french_replacement.json", "french")

		for(var/key in french_words)
			var/value = french_words[key]
			if(islist(value))
				value = pick(value)

			message = replacetextEx(message, " [uppertext(key)]", " [uppertext(value)]")
			message = replacetextEx(message, " [capitalize(key)]", " [capitalize(value)]")
			message = replacetextEx(message, " [key]", " [value]")

		if(prob(3))
			message += pick(" Honh honh honh!"," Honh!"," Zut Alors!")
	speech_args[SPEECH_MESSAGE] = trim(message)

/obj/item/clothing/head/assu_helmet
	name = "DAB helmet"
	icon_state = "assu_helmet"
	item_state = "assu_helmet"
	desc = "Дешевая копия старого шлема без забрала. На лицевой стороне написано \"D.A.B.\"."
	flags_inv = HIDEHAIR

/obj/item/clothing/head/hotel
	name = "Telegram cap"
	desc = "Ярко-красная кепка предупреждает персонал отеля. Или люди, которые хотят быть поющими телеграммами"
	icon_state = "telegram"
	dog_fashion = /datum/dog_fashion/head/telegram

/obj/item/clothing/head/christmashat
	name = "red santa hat"
	desc = "Красная рождественская шляпа! Как празднично!"
	icon_state = "christmashat"
	item_state = "christmashat"

/obj/item/clothing/head/christmashatg
	name = "green santa hat"
	desc = "Зеленая рождественская шляпа! Как празднично!"
	icon_state = "christmashatg"
	item_state = "christmashatg"

/obj/item/clothing/head/cowboyhat
	name = "cowboy hat"
	desc = "Стандартная коричневая ковбойская шляпа, дааа."
	icon_state = "cowboyhat"
	item_state = "cowboyhat"

	beepsky_fashion = /datum/beepsky_fashion/cowboy

/obj/item/clothing/head/cowboyhat/black
	name = "black cowboy hat"
	desc = "Черная ковбойская шляпа, идеальная для любого преступника."
	icon_state = "cowboyhat_black"
	item_state= "cowboyhat_black"

/obj/item/clothing/head/cowboyhat/white
	name = "white cowboy hat"
	desc = "Белая ковбойская шляпа, идеально подходящая для повседневного владельца ранчо."
	icon_state = "cowboyhat_white"
	item_state= "cowboyhat_white"

/obj/item/clothing/head/cowboyhat/pink
	name = "pink cowboy hat"
	desc = "Розовый ковбой? больше похоже на ковбойскую шляпу, только не будь кроликом с пряжкой."
	icon_state = "cowboyhat_pink"
	item_state= "cowboyhat_pink"

/obj/item/clothing/head/cowboyhat/sec
	name = "security cowboy hat"
	desc = "Ковбойская шляпа безопасности, идеальная для любого настоящего законника."
	icon_state = "cowboyhat_sec"
	item_state= "cowboyhat_sec"
	armor_type = /datum/armor/armored_headgear
	resistance_flags = FIRE_PROOF

/obj/item/clothing/head/cowboyhat/polychromic
	name = "Polychromic Cowboy Hat"
	desc = "Полихромная ковбойская шляпа, идеально подходящая для нерешительного владельца ранчо."
	icon_state = "cowboyhat_poly"
	item_state= "cowboyhat_poly"

/obj/item/clothing/head/cowboyhat/polychromic/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#5F5F5F", "#DDDDDD"), 2)

/obj/item/clothing/head/squatter_hat
	name = "slav squatter hat"
	icon_state = "squatter_hat"
	item_state = "squatter_hat"
	alternate_screams = RUSSIAN_SCREAMS
	desc = "Цика блять."

/obj/item/clothing/head/russobluecamohat
	name = "russian blue camo beret"
	desc = "Символ дисциплины, чести и удаления большого количества шашлыков."
	icon_state = "russobluecamohat"
	item_state = "russobluecamohat"
	alternate_screams = RUSSIAN_SCREAMS
	dynamic_hair_suffix = ""

/obj/item/clothing/head/hunter
	name = "bounty hunting hat"
	desc = "В моем городе никто не станет обманывать палача."
	icon_state = "hunter"
	item_state = "hunter"
	armor_type = /datum/armor/head_hunter
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/head/kepi
	name = "kepi"
	desc = "Белая кепка с козырьком. Да да, мой капитан!"
	icon_state = "kepi"

/obj/item/clothing/head/kepi/old
	icon_state = "kepi_old"
	desc = "Плоская белая круглая кепка с козырьком, требующая уважения от владельца."

/obj/item/clothing/head/maid
	name = "maid headband"
	desc = "Горничная в Китае."
	icon_state = "maid"
	item_state = "maid"
	dynamic_hair_suffix = ""
	unique_reskin = list(
		"Purple" = list("icon_state" = "maid_p")
	)

/obj/item/clothing/head/maid/polychromic
	name = "polychromic maid headband"
	icon_state = "polymaid"
	item_state = "polymaid"

/obj/item/clothing/head/maid/polychromic/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#333333", "#FFFFFF"), 2)

/obj/item/clothing/head/widered
	name = "Wide red hat"
	desc = "Он и широкий, и красный. Стильно!"
	icon_state = "widehat_red"
	item_state = "widehat_red"

/obj/item/clothing/head/kabuto
	name = "Kabuto helmet"
	desc = "Традиционный шлем кабуто."
	icon_state = "kabuto"
	item_state = "kabuto"
	flags_inv = HIDEHAIR|HIDEEARS

/obj/item/clothing/head/human_leather
	name = "human skin hat"
	desc = "Это их напугает. Все узнают мою силу."
	icon_state = "human_leather"
	item_state = "human_leather"

/obj/item/clothing/head/jackbros
	name = "frosty hat"
	desc = "Хи-хо!"
	icon_state = "JackFrostHat"
	item_state = "JackFrostHat"
