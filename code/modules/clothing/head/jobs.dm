//defines the drill hat's yelling setting
#define DRILL_DEFAULT	"default"
#define DRILL_SHOUTING	"shouting"
#define DRILL_YELLING	"yelling"
#define DRILL_CANADIAN	"canadian"

//Chef
/obj/item/clothing/head/chefhat
	name = "chef's hat"
	item_state = "chef"
	icon_state = "chef"
	desc = "Командир в поварском головном уборе."
	strip_delay = 10
	equip_delay_other = 10
	dynamic_hair_suffix = ""

	dog_fashion = /datum/dog_fashion/head/chef
	beepsky_fashion = /datum/beepsky_fashion/chef

/obj/item/clothing/head/chefhat/suicide_act(mob/user)
	user.visible_message("<span class='suicide'>[user] is donning [src]! It looks like [user.ru_who()] trying to become a chef.</span>")
	user.say("Bork Bork Bork!", forced = "chef hat suicide")
	sleep(20)
	user.visible_message("<span class='suicide'>[user] climbs into an imaginary oven!</span>")
	user.say("BOOORK!", forced = "chef hat suicide")
	playsound(user, 'sound/machines/ding.ogg', 50, 1)
	return(FIRELOSS)

//Captain
/obj/item/clothing/head/caphat
	name = "captain's hat"
	desc = "Хорошо быть королём."
	icon_state = "captain"
	item_state = "that"
	flags_inv = 0
	armor_type = /datum/armor/head_captain
	strip_delay = 60

	dog_fashion = /datum/dog_fashion/head/captain
	beepsky_fashion = /datum/beepsky_fashion/captain

//Captain: This is no longer space-worthy
/obj/item/clothing/head/caphat/parade
	name = "captain's parade cap"
	desc = "Носят только капитаны высокого класса."
	icon_state = "cap_parade"

	dog_fashion = null

/obj/item/clothing/head/caphat/beret
	name = "captain's beret"
	desc = "Берет, достойный лидера."
	icon_state = "capberet"
	dynamic_hair_suffix = ""

	dog_fashion = null

/obj/item/clothing/head/caphat/beret/white
	name = "captain's white beret"
	desc = "Белый берет, достойный лидера."
	icon_state = "beret_captain_white"

//Head of Personnel
/obj/item/clothing/head/hopcap
	name = "head of personnel's cap"
	icon_state = "hopcap"
	desc = "Символ настоящего бюрократического микроменеджмента."
	armor_type = /datum/armor/hopcap
	dog_fashion = /datum/dog_fashion/head/hop

/obj/item/clothing/head/hopcap/beret
	name = "head of personnel's beret"
	desc = "Символ настоящего бюрократического микроменеджмента, хотя и в причудливой форме."
	icon_state = "hopberet"
	dynamic_hair_suffix = ""

	dog_fashion = null

/obj/item/clothing/head/hopcap/beret/white
	name = "head of personnel's white beret"
	desc = "Символ настоящего бюрократического микроменеджмента, хотя и в причудливой форме."
	icon_state = "beret_white_hop"

//Chaplain
/obj/item/clothing/head/nun_hood
	name = "nun hood"
	desc = "Максимальное благочестие в этой звездной системе."
	icon_state = "nun_hood"
	flags_inv = HIDEHAIR
	flags_cover = HEADCOVERSEYES

//Detective
/obj/item/clothing/head/fedora/det_hat
	name = "detective's fedora"
	desc = "Есть только один человек, который может учуять грязный запах преступности, и он, скорее всего, носит эту шляпу."
	armor_type = /datum/armor/det_hat
	icon_state = "detective"
	var/candy_cooldown = 0
	pocket_storage_component_path = /datum/component/storage/concrete/pockets/small/detective
	dog_fashion = /datum/dog_fashion/head/detective

/obj/item/clothing/head/fedora/det_hat/Initialize(mapload)
	. = ..()
	new /obj/item/reagent_containers/food/drinks/flask/det(src)

/obj/item/clothing/head/fedora/det_hat/examine(mob/user)
	. = ..()
	. += "<span class='notice'>Alt-click to take a candy corn.</span>"

/obj/item/clothing/head/fedora/det_hat/AltClick(mob/user)
	. = ..()
	if(loc == user && user.canUseTopic(src, BE_CLOSE, ismonkey(user)))
		if(candy_cooldown < world.time)
			var/obj/item/reagent_containers/food/snacks/candy_corn/CC = new /obj/item/reagent_containers/food/snacks/candy_corn(src)
			user.put_in_hands(CC)
			to_chat(user, "You slip a candy corn from your hat.")
			candy_cooldown = world.time+1200
		else
			to_chat(user, "You just took a candy corn! You should wait a couple minutes, lest you burn through your stash.")
		return TRUE


//Mime
/obj/item/clothing/head/beret
	name = "beret"
	desc = "Берет – любимый головной убор мима."
	icon_state = "beret"
	dog_fashion = /datum/dog_fashion/head/beret
	dynamic_hair_suffix = ""

/obj/item/clothing/head/beret/black
	name = "black beret"
	desc = "Черный берет идеально подходит для ветеранов войны и мрачных, задумчивых мимов-антигероев."
	icon_state = "beretblack"

/obj/item/clothing/head/beret/purple
	name = "purple beret"
	desc = "Фиолетовый берет."
	icon_state = "beret_purple"

/obj/item/clothing/head/beret/blue
	name = "blue beret"
	desc = "Синий берет"
	icon_state = "beret_blue"

/obj/item/clothing/head/beret/highlander
	desc = "Это была белая ткань. <i>Was.</i>"
	dog_fashion = null //THIS IS FOR SLAUGHTER, NOT PUPPIES

/obj/item/clothing/head/beret/highlander/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, HIGHLANDER)

//Security

/obj/item/clothing/head/HoS
	name = "head of security cap"
	desc = "Прочная стандартная фуражка начальника службы безопасности. За то, что показал офицерам, кто здесь главный."
	icon_state = "hoscap"
	armor_type = /datum/armor/command_and_security
	strip_delay = 80
	dynamic_hair_suffix = ""

/obj/item/clothing/head/HoS/syndicate
	name = "Syndicate Cap"
	desc = "Черная кепка, подходящая для высокопоставленного офицера синдиката."

/obj/item/clothing/head/HoS/beret
	name = "head of security beret"
	desc = "Прочный берет для начальника службы безопасности: он выглядит стильно, не жертвуя при этом защитой."
	icon_state = "hosberetblack"

/obj/item/clothing/head/HoS/beret/officer
	name = "Head of Security Officer Beret"
	desc = "Прочный берет для начальника службы безопасности: он выглядит стильно, не жертвуя при этом защитой."
	icon_state = "beret_centcom_officer"

/obj/item/clothing/head/HoS/beret/syndicate
	name = "syndicate beret"
	desc = "Черный берет с толстой броневой подкладкой внутри. Стильный и надежный."

/obj/item/clothing/head/warden
	name = "warden's police hat"
	desc = "Это специальная бронированная фуражка, выдаваемая начальнику службы безопасности. Защищает голову от ударов."
	icon_state = "policehelm"
	armor_type = /datum/armor/warden
	strip_delay = 60
	dog_fashion = /datum/dog_fashion/head/warden

/obj/item/clothing/head/warden/drill
	name = "warden's campaign hat"
	desc = "Специальная бронированная фуражка с нанесенными на нее знаками безопасности. Использует армированную ткань для обеспечения достаточной защиты. На боковой стороне написаны буквы «FMJ»."
	icon_state = "wardendrill"
	item_state = "wardendrill"
	dog_fashion = null
	var/mode = DRILL_DEFAULT

/obj/item/clothing/head/warden/campaignhat
	name = "sheriff department's campaign hat"
	desc = "Формальная широкополая шляпа местного шерифа с красующимися на ней знаками отличия. Обычно носят шериф и его подчиненные."
	icon_state = "campaignhat"
	item_state = "campaignhat"
	dog_fashion = null

/obj/item/clothing/head/warden/drill/screwdriver_act(mob/living/carbon/human/user, obj/item/I)
	if(..())
		return TRUE
	switch(mode)
		if(DRILL_DEFAULT)
			to_chat(user, "<span class='notice'>You set the voice circuit to the middle position.</span>")
			mode = DRILL_SHOUTING
		if(DRILL_SHOUTING)
			to_chat(user, "<span class='notice'>You set the voice circuit to the last position.</span>")
			mode = DRILL_YELLING
		if(DRILL_YELLING)
			to_chat(user, "<span class='notice'>You set the voice circuit to the first position.</span>")
			mode = DRILL_DEFAULT
		if(DRILL_CANADIAN)
			to_chat(user, "<span class='danger'>You adjust voice circuit but nothing happens, probably because it's broken.</span>")
	return TRUE

/obj/item/clothing/head/warden/drill/wirecutter_act(mob/living/user, obj/item/I)
	if(mode != DRILL_CANADIAN)
		to_chat(user, "<span class='danger'>You broke the voice circuit!</span>")
		mode = DRILL_CANADIAN
	return TRUE

/obj/item/clothing/head/warden/drill/equipped(mob/M, slot)
	. = ..()
	if (slot == ITEM_SLOT_HEAD)
		RegisterSignal(M, COMSIG_MOB_SAY, PROC_REF(handle_speech))
	else
		UnregisterSignal(M, COMSIG_MOB_SAY)

/obj/item/clothing/head/warden/drill/dropped(mob/M)
	. = ..()
	UnregisterSignal(M, COMSIG_MOB_SAY)

/obj/item/clothing/head/warden/drill/proc/handle_speech(datum/source, list/speech_args)
	var/message = speech_args[SPEECH_MESSAGE]
	if(message[1] != "*" && message[1] != "!")
		switch (mode)
			if(DRILL_SHOUTING)
				message += "!"
			if(DRILL_YELLING)
				message += "!!"
			if(DRILL_CANADIAN)
				message = "[message]"
				var/list/canadian_words = strings("canadian_replacement.json", "canadian")

				for(var/key in canadian_words)
					var/value = canadian_words[key]
					if(islist(value))
						value = pick(value)

					message = replacetextEx(message, " [uppertext(key)]", " [uppertext(value)]")
					message = replacetextEx(message, " [capitalize(key)]", " [capitalize(value)]")
					message = replacetextEx(message, " [key]", " [value]")

				if(prob(30))
					message += pick(", eh?", ", EH?")
		speech_args[SPEECH_MESSAGE] = trim(message)

/obj/item/clothing/head/beret/sec
	name = "security beret"
	desc = "Прочный берет с вышитыми на нем знаками безопасности. Использует армированную ткань для обеспечения достаточной защиты."
	icon_state = "beret_badge"
	armor_type = /datum/armor/beret_sec_and_brigdoc_and_helmet
	strip_delay = 60
	dog_fashion = null

/obj/item/clothing/head/beret/sec/navyhos
	name = "head of security's beret"
	desc = "Специальный берет, на котором красовался знак отличия начальника службы безопасности. Символ совершенства, знак мужества, знак отличия."
	icon_state = "hosberet"

/obj/item/clothing/head/beret/sec/navywarden
	name = "warden's beret"
	desc = "Особый берет с гербом Стража. Для надзирателей с классом."
	icon_state = "wardenberet"

/obj/item/clothing/head/beret/sec/navywarden/syndicate
	name = "Master at Arms' Beret"
	desc = "Удивительно стильно, если ты жил в немом импрессионистском фильме."
	color = "#353535"
	icon_state = "beret_badge"
	armor_type = /datum/armor/head_syndicate
	strip_delay = 60

/obj/item/clothing/head/beret/sec/corporatewarden
	name = "warden's corporate beret"
	desc = "Особый берет с гербом Стража. Для надзирателей с классом."
	icon_state = "beret_corporate_warden"

/obj/item/clothing/head/beret/sec/navyofficer
	desc = "Специальный берет с нанесенными на него знаками различия безопасности. Для офицеров с классом."
	icon_state = "officerberet"

//Curator
/obj/item/clothing/head/fedora/curator
	name = "treasure hunter's fedora"
	desc = "Сегодня тебе пришло красное сообщение, малыш, но это не значит, что оно тебе должно нравиться."
	icon_state = "curator"

//Chief Medical Officer
/obj/item/clothing/head/beret/cmo
	name = "chief medical officer's beret"
	desc = "Роскошный берет с зеленым крестом, обозначающим ваш статус в медотсеке станции."
	icon_state = "cmoberet"

/obj/item/clothing/head/beret/cmo/blue
	name = "chief medical officer's blue beret"
	desc = "Модный берет с сине-белым крестом, постарайтесь в нем не оказаться начальником службы врачебной халатности."
	icon_state = "beret_blue_cmo"

//Medical
/obj/item/clothing/head/beret/med
	name = "medical officer's beret"
	desc = "Модный берет с синим крестом, пахнет стерильностью."
	icon_state = "beret_med"

/obj/item/clothing/head/beret/medical
	name = "medical beret"
	desc = "Берет с медицинским вкусом для врача внутри вас!"
	icon_state = "beret_med"

/obj/item/clothing/head/beret/medical/paramedic
	name = "paramedic beret"
	desc = "За стильный поиск трупов!"
	icon_state = "beret_paramedic"
	item_state = "beret_paramedic"

/obj/item/clothing/head/beret/chem
	name = "chemist's beret"
	desc = "Модный берет с оранжевым стаканчиком, не уверен, стоит ли его нюхать."
	icon_state = "beret_chem"

/obj/item/clothing/head/beret/viro
	name = "virologist's beret"
	desc = "Модный берет с зеленым оптом, надеюсь, без вирусов!"
	icon_state = "beret_viro"

//Research Director
/obj/item/clothing/head/beret/rd
	name = "research director's beret"
	desc = "Берет носят только высокоинтеллектуальные люди."
	icon_state = "rdberet"



//Scientist
/obj/item/clothing/head/beret/sci
	name = "scientist's beret"
	desc = "Берет ученого выглядит так, словно покрыт слизью."
	icon_state = "beret_sci"

//Roboticist
/obj/item/clothing/head/beret/robo
	name = "roboticist's beret"
	desc = "Берет робототехника, масла в нем почти больше, чем в шляпе."
	icon_state = "beret_robot"


//Chief Engineer
/obj/item/clothing/head/beret/ce
	name = "chief engineer's beret"
	desc = "Берет, в котором вы наверняка будете выглядеть намного круче, чем каска, хотя цена — отсутствие защиты."
	icon_state = "ceberet"

/obj/item/clothing/head/beret/ce/white
	name = "chief engineer's white beret"
	desc = "Берет, в котором вы наверняка будете выглядеть намного круче, чем каска, хотя цена — отсутствие защиты."
	icon_state = "beret_ce_white"

//Atmos
/obj/item/clothing/head/beret/atmos
	name = "atmospheric technician's beret"
	desc = "Берет атмосферного техника. Пахнет плазмой."
	icon_state = "beret_atmos"

//Engineer
/obj/item/clothing/head/beret/eng
	name = "engineer's beret"
	desc = "Берет инженера, постарайтесь не потерять его из-за космического ветра."
	icon_state = "beret_engineering"

//Quartermaster
/obj/item/clothing/head/beret/qm
	name = "quartermaster's beret"
	desc = "Этот головной убор демонстрирует ваше каргонианское лидерство."
	icon_state = "qmberet"

/obj/item/clothing/head/beret/durathread
	name = "durathread beret"
	desc =  "Берет сделан из дюратрида, его эластичные волокна обеспечивают некоторую защиту владельцу."
	icon_state = "beretdurathread"
	armor_type = /datum/armor/beret_head_durathread

#undef DRILL_DEFAULT
#undef DRILL_SHOUTING
#undef DRILL_YELLING
#undef DRILL_CANADIAN
