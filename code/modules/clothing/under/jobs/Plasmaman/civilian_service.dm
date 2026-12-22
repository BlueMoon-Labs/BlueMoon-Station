/obj/item/clothing/under/plasmaman/cargo
	name = "cargo plasma envirosuit"
	desc = "Совместный экологический костюм, используемый как интендантами плазмаменов, так и грузовыми техниками из-за логистических проблем, связанных с различием между ними длиной штанин."
	icon_state = "cargo_envirosuit"
	item_state = "cargo_envirosuit"

/obj/item/clothing/under/plasmaman/bitrunner
	name = "bitrunner envirosuit"
	desc = "Энвирокостюм, специально разработанный для плазмаменов с плохой осанкой."
	icon_state = "bitrunner_envirosuit"
	item_state = "bitrunner_envirosuit"

/obj/item/clothing/under/plasmaman/mining
	name = "mining plasma envirosuit"
	desc = "Герметичный костюм цвета хаки, предназначенный для операций на лаваланде с помощью плазмамены."
	icon_state = "explorer_envirosuit"
	item_state = "explorer_envirosuit"

/obj/item/clothing/under/plasmaman/chef
	name = "chef's plasma envirosuit"
	desc = "Защитный костюм плазмамен белого цвета, предназначенный для кулинарных практик. Можно задаться вопросом, почему представитель вида, которому не нужно есть, стал поваром."
	icon_state = "chef_envirosuit"
	item_state = "chef_envirosuit"

/obj/item/clothing/under/plasmaman/enviroslacks
	name = "enviroslacks"
	desc = "Любимый проект особенно шикарного плазмамена, этот индивидуальный костюм был быстро адаптирован Нано-Трасеном для своих детективов, юристов и барменов."
	icon_state = "enviroslacks"
	item_state = "enviroslacks"

/obj/item/clothing/under/plasmaman/chaplain
	name = "chaplain's plasma envirosuit"
	desc = "Энвирокостюм, специально созданный только для самых набожных из плазмаменов."
	icon_state = "chap_envirosuit"
	item_state = "chap_envirosuit"

/obj/item/clothing/under/plasmaman/curator
	name = "curator's plasma envirosuit"
	desc = "Созданный на основе модифицированного пустотного скафандра, этот костюм стал первым решением Нано-Трейсена *логистических проблем*, возникающих при использовании плазмаменов. Из-за модификаций костюм больше не пригоден для использования в космосе. Несмотря на свои ограничения, эти костюмы до сих пор используются как историками, так и плазмаменами старого образца."
	icon_state = "prototype_envirosuit"
	item_state = "prototype_envirosuit"

/obj/item/clothing/under/plasmaman/janitor
	name = "janitor's plasma envirosuit"
	desc = "Серо-фиолетовый экокостюм, предназначенный для дворников-плазмаменов."
	icon_state = "janitor_envirosuit"
	item_state = "janitor_envirosuit"

/obj/item/clothing/under/plasmaman/botany
	name = "botany envirosuit"
	desc = "Зелено-синий экокостюм, предназначенный для защиты плазмаменов от мелких повреждений, связанных с растениями."
	icon_state = "botany_envirosuit"
	item_state = "botany_envirosuit"

/obj/item/clothing/under/plasmaman/hop
	name = "head of personell's envirosuit"
	desc = "Престижный костюм лазурного цвета, предназначенный для руководителя персонала."
	icon_state = "hop_envirosuit"
	item_state = "hop_envirosuit"

/obj/item/clothing/under/plasmaman/captain
	name = "captain's envirosuit"
	desc = "Дорогой образец модного костюма плазмамен. гарантированно сохранит вам прохладу, пока станция тонет в жестоких пожарах."
	icon_state = "captain_envirosuit"
	item_state = "captain_envirosuit"
	armor_type = /datum/armor/under_captain
	sensor_mode = SENSOR_COORDS
	sensor_flags = NONE

/obj/item/clothing/under/plasmaman/mime
	name = "mime envirosuit"
	desc = "Это не очень красочно."
	icon_state = "mime_envirosuit"
	item_state = "mime_envirosuit"

/obj/item/clothing/under/plasmaman/clown
	name = "clown envirosuit"
	desc = "<i>'ГОНК!'</i>"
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
