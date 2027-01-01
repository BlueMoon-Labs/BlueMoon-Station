/obj/item/clothing/under/plasmaman/cargo
	name = "cargo plasma envirosuit"
	desc = "Единый герметичный костюм для плазмаменов-квартирмейстеров и грузчиков: различать их по длине штанин оказалось логистически затруднительно."
	icon_state = "cargo_envirosuit"
	item_state = "cargo_envirosuit"

/obj/item/clothing/under/plasmaman/bitrunner
	name = "bitrunner envirosuit"
	desc = "Герметичный костюм, специально разработанный для плазмаменов с плохой осанкой."
	icon_state = "bitrunner_envirosuit"
	item_state = "bitrunner_envirosuit"

/obj/item/clothing/under/plasmaman/mining
	name = "mining plasma envirosuit"
	desc = "Герметичный костюм цвета хаки для работы плазмаменов на Лаваленде."
	icon_state = "explorer_envirosuit"
	item_state = "explorer_envirosuit"

/obj/item/clothing/under/plasmaman/chef
	name = "chef's plasma envirosuit"
	desc = "Белый герметичный костюм для плазмаменов-поваров. Можно задаться вопросом, зачем представителю вида, которому не нужно есть, становиться поваром."
	icon_state = "chef_envirosuit"
	item_state = "chef_envirosuit"

/obj/item/clothing/under/plasmaman/enviroslacks
	name = "enviroslacks"
	desc = "Личный проект особенно щеголеватого плазмамена: этот сшитый на заказ костюм НаноТрейзен быстро присвоила для своих детективов, юристов и барменов."
	icon_state = "enviroslacks"
	item_state = "enviroslacks"

/obj/item/clothing/under/plasmaman/chaplain
	name = "chaplain's plasma envirosuit"
	desc = "Герметичный костюм, специально созданный лишь для самых набожных плазмаменов."
	icon_state = "chap_envirosuit"
	item_state = "chap_envirosuit"

/obj/item/clothing/under/plasmaman/curator
	name = "curator's plasma envirosuit"
	desc = "Созданный на основе модифицированного скафандра, этот костюм стал первым решением НаноТрейзен для *логистических проблем*, возникающих при найме плазмаменов. Из-за модификаций он больше не пригоден для открытого космоса. Несмотря на ограничения, такие костюмы до сих пор используются историками и плазмаменами, предпочитающими старый стиль."
	icon_state = "prototype_envirosuit"
	item_state = "prototype_envirosuit"

/obj/item/clothing/under/plasmaman/janitor
	name = "janitor's plasma envirosuit"
	desc = "Серо-фиолетовый герметичный костюм для плазмаменов-уборщиков."
	icon_state = "janitor_envirosuit"
	item_state = "janitor_envirosuit"

/obj/item/clothing/under/plasmaman/botany
	name = "botany envirosuit"
	desc = "Зелёно-синий герметичный костюм для защиты плазмаменов от мелких травм при работе с растениями."
	icon_state = "botany_envirosuit"
	item_state = "botany_envirosuit"

/obj/item/clothing/under/plasmaman/hop
	name = "head of personell's envirosuit"
	desc = "Престижный лазурный герметичный костюм для главы персонала."
	icon_state = "hop_envirosuit"
	item_state = "hop_envirosuit"

/obj/item/clothing/under/plasmaman/captain
	name = "captain's envirosuit"
	desc = "Дорогой образец моды на герметичные костюмы для плазмаменов. Гарантированно сохранит вам прохладу, пока станция гибнет в яростном пламени."
	icon_state = "captain_envirosuit"
	item_state = "captain_envirosuit"
	armor_type = /datum/armor/under_captain
	sensor_mode = SENSOR_COORDS
	sensor_flags = NONE

/obj/item/clothing/under/plasmaman/mime
	name = "mime envirosuit"
	desc = "Особой красочностью не отличается."
	icon_state = "mime_envirosuit"
	item_state = "mime_envirosuit"

/obj/item/clothing/under/plasmaman/clown
	name = "clown envirosuit"
	desc = "<i>'ХОНК!'</i>"
	icon_state = "clown_envirosuit"
	item_state = "clown_envirosuit"

/obj/item/clothing/under/plasmaman/clown/Extinguish(mob/living/carbon/human/H)
	if(!istype(H))
		return

	if(H.on_fire)
		if(extinguishes_left)
			if(next_extinguish > world.time)
				return
			next_extinguish = world.time + extinguish_cooldown
			extinguishes_left--
			H.visible_message("<span class='warning'>[H]'s suit spews out a tonne of space lube!</span>","<span class='warning'>Your suit spews out a tonne of space lube!</span>")
			H.ExtinguishMob()
			new /obj/effect/particle_effect/foam(loc) //Truely terrifying.
	return FALSE
