/obj/item/lighter/donator/bm/militaryzippo
	name = "military zippo"
	desc = "Армейская зажигалка Zippo с гравировкой «Dmitry Strelnikov» на обратной стороне. Пламя гораздо горячее обычного."
	icon = 'modular_bluemoon/fluffs/icons/obj/items.dmi'
	icon_state = "mzippo"
	heat = 2000
	light_color = LIGHT_COLOR_FIRE
	overlay_state = "mzippo"
	grind_results = list(/datum/reagent/iron = 1, /datum/reagent/fuel = 5, /datum/reagent/oil = 5)

/obj/item/reagent_containers/glass/beaker/elf_bottle
	name = "potion bottle"
	desc = "Фиолетовая бутылка, что выглядет очень старой. \
		Она выглядет так буд-то её используют для хранения зелий.  \
		На этикетке написано 'Зелье снятия одежды'."
	icon = 'modular_bluemoon/fluffs/icons/obj/items.dmi'
	icon_state = "elf_bottle"
	volume = 150
	possible_transfer_amounts = list(1,2,3,5,10,25,50,100,150)
	container_flags = APTFT_ALTCLICK|APTFT_VERB
	list_reagents = list(/datum/reagent/consumable/ethanol/panty_dropper = 50)
	container_HP = 10

////////////////////////

/obj/item/modkit/hahun_jukebox
	name = "Irellian jukebox"
	desc = "Модкит для превращения музыкального автомата в акрадорскую версию."
	product = /obj/item/jukebox/hahun
	fromitem = list(/obj/item/jukebox)

/obj/item/jukebox/hahun
	name = "Irellian music player"
	desc = "Иреллианский музыкальный проигрыватель, напоминающий телефон акратианского дизайна, имеет две маленькие антенны и порт для наушников."
	icon = 'modular_bluemoon/fluffs/icons/obj/items.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/items_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/items_right.dmi'
	icon_state = "hahun_jukebox"
	item_state = "hahun_jukebox"

////////////////////////

/obj/item/modkit/invis_belt
	name = "\improper Invisible Belt Kit"
	desc = "Экспериментальный комплект полихромных нанитов, предназначенных для временной модификации внешних свойств одежды. \
	После активации наниты закрепляются в структуре ткани, выстраивая адаптивную решётку, изменяющую показатели светопропускания и преломления. \n\
	В активном режиме одежда становится визуально прозрачной для наблюдателя, при этом сохраняя физическую целостность, теплоизоляцию и защитные свойства. \
	Эффект не постоянный, наниты со временем деактивируются и разрушаются."
	icon_state = "blueshield_helmet_kit"
	product = null
	fromitem = list(/obj/item/storage/belt)

/obj/item/modkit/invis_belt/afterattack(obj/item/O, mob/user)
	if(!istype(O))
		return
	for(var/path in fromitem)
		if(istype(O, path))
			O.item_state = null
			O.update_slot_icon()
			user.visible_message(span_warning("[user] modifies [O]!"),span_warning("You modify the [O]!"))
			qdel(src)
			return

////////////////////////

/obj/item/sign/flag/imperium
	name = "flag of Imperium"
	desc = "Флаг далекой, колоссальной, жестокой и забюрократизированной империи."
	icon = 'modular_bluemoon/fluffs/icons/obj/flags.dmi'
	icon_state = "folded_imperium_red"
	can_lock_coffin = TRUE
	sign_path = /obj/structure/sign/flag/imperium

/obj/structure/sign/flag/imperium
	name = "flag of Imperium"
	desc = "Флаг далекой, колоссальной, жестокой и забюрократизированной империи."
	icon = 'modular_bluemoon/fluffs/icons/obj/flags.dmi'
	icon_state = "flag_imperium_red"
	item_flag = /obj/item/sign/flag/imperium

/obj/item/sign/flag/imperium/gray
	icon_state = "folded_imperium_gray"
	sign_path = /obj/structure/sign/flag/imperium/gray

/obj/structure/sign/flag/imperium/gray
	icon_state = "flag_imperium_gray"
	item_flag = /obj/item/sign/flag/imperium/gray


/obj/item/storage/box/imperium_flags
	name = "Imperium flag kit"
	desc = "Коробка с набором флагов одной далекой империи."
	icon_state = "secbox_xl"

/obj/item/storage/box/imperium_flags/PopulateContents()
	// По 2x3 флага в коробке
	for(var/path in list(/obj/item/sign/flag/imperium, /obj/item/sign/flag/imperium/gray))
		for(var/i = 1 to 3)
			new path(src)

/obj/item/sign/flag/marine
	icon = 'modular_bluemoon/fluffs/icons/obj/flags.dmi'
	unique_reskin = list(
		"United Americas" = list(
			RESKIN_ICON_STATE = "folded_ua",
			RESKIN_ITEM_STATE = "folded_ua",
			sign_path = /obj/structure/sign/flag/marine/ua
		),
		"USCMC" = list(
			RESKIN_ICON_STATE = "folded_uscmc",
			RESKIN_ITEM_STATE = "folded_uscmc",
			sign_path = /obj/structure/sign/flag/marine/uscmc)
	)

/obj/structure/sign/flag/marine
	icon = 'modular_bluemoon/fluffs/icons/obj/flags.dmi'

/obj/item/sign/flag/marine/ua
	name = "folded flag of United Americas"
	desc = "Сложенный флаг Объединённых Америк, сокращённо UA."
	icon_state = "folded_ua"
	sign_path = /obj/structure/sign/flag/marine/ua

/obj/structure/sign/flag/marine/ua
	name = "flag of United Americas"
	desc = "Флаг Объединённых Америк. Зачем вообще понадобилось их объединять?"
	icon_state = "flag_ua"
	item_flag = /obj/item/sign/flag/marine/ua

/obj/item/sign/flag/marine/uscmc
	name = "folded USCMC flag"
	desc = "Сложенный флаг Корпуса колониальной морской пехоты США. В углу есть надпись: «Delta one love»."
	icon_state = "folded_uscmc"
	sign_path = /obj/structure/sign/flag/marine/uscmc

/obj/structure/sign/flag/marine/uscmc
	name = "USCMC flag"
	desc = "Флаг Корпуса колониальной морской пехоты США. Этот корпус, обычно называемый просто колониальной морской пехотой, был основными силами постоянной готовности Объединённых Америк. Он специализировался на силовом присутствии за пределами своих территорий и мог долго действовать автономно вдали от дома благодаря передовым технологиям и крупному космическому флоту."
	icon_state = "flag_uscmc"
	item_flag = /obj/item/sign/flag/marine/uscmc

////////////////////////

/obj/item/clothing/mask/vape/custom
	name = "Custom E-Cigarette"
	desc = "Электронная сигарета с кастомным корпусом."
	icon = 'modular_bluemoon/fluffs/icons/obj/items.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/items_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/items_right.dmi'
	icon_state = "odnorazka"
	item_state = "odnorazka"

/obj/item/clothing/mask/vape/custom/Initialize(mapload, param_color)
	. = ..()
	icon = 'modular_bluemoon/fluffs/icons/obj/items.dmi'
	icon_state = "odnorazka"
	item_state = "odnorazka"

/obj/item/storage/box/cybersun_kit
	name = "Cybersun kit"
	desc = "Военная коробка, содержащая полный комплект оборудования Cybersun."
	icon = 'modular_bluemoon/krashly/icons/obj/box.dmi'
	icon_state = "syndiebox"

/obj/item/storage/box/cybersun_kit/PopulateContents()
	new /obj/item/storage/belt/esabre_belt/fluff(src)
	new /obj/item/modkit/esabre_belt(src)
	new /obj/item/modkit/energy_sabre/captain(src)
	new /obj/item/modkit/energy_sabre/syndicate(src)
	new /obj/item/modkit/energy_sabre/inteq(src)

/obj/item/modkit/esabre_belt
	name = "Cybersun Sabre Sheath Kit"
	desc = "Модкит для превращения большинства типов ножен в ножны CyberSun."
	icon_state = "syn_helmet_kit"
	product = /obj/item/storage/belt/esabre_belt/fluff/real
	fromitem = list(/obj/item/storage/belt/esabre_belt, /obj/item/storage/belt/sabre, /obj/item/storage/belt/sabre/rapier)

/obj/item/modkit/energy_sabre/captain
	name = "Captain Cybersun Sabre kit"
	desc = "Модкит для превращения капитанской сабли в энергетическую саблю CyberSun."
	icon_state = "syn_helmet_kit"
	product = /obj/item/melee/transforming/energy/sword/energy_sabre/fluff/captain
	fromitem = list(/obj/item/melee/sabre)

/obj/item/modkit/energy_sabre/syndicate
	name = "Syndicate Cybersun Sabre kit"
	desc = "Модкит для превращения сабли Синдиката в энергетическую саблю Cybersun."
	icon_state = "syn_helmet_kit"
	product = /obj/item/melee/transforming/energy/sword/energy_sabre/fluff/syndicate
	fromitem = list(/obj/item/melee/rapier)

/obj/item/modkit/energy_sabre/inteq
	name = "Cybersun Sabre kit"
	desc = "Модкит для превращения энергетической сабли в энергетическую саблю Cybersun."
	icon_state = "syn_helmet_kit"
	product = /obj/item/melee/transforming/energy/sword/energy_sabre/fluff
	fromitem = list(/obj/item/melee/transforming/energy/sword/energy_sabre)

////////////////////////

/obj/item/modkit/anti_armor
	name = "\improper Armor Softening Nanites Kit"
	desc = "Экспериментальный комплект нанитов, предназначенных для размягчения брони и материалов одежды, открывая прямой доступ к телу."
	icon_state = "blueshield_helmet_kit"
	product = null
	fromitem = list(/obj/item/clothing)
	var/uses = 5

/obj/item/modkit/anti_armor/examine(mob/user)
	. = ..()
	. += span_notice("Осталось [uses] использований.")

/obj/item/modkit/anti_armor/afterattack(obj/item/O, mob/user, proximity_flag, click_parameters)
	if(!proximity_flag || !istype(O, /obj/item/clothing))
		return
	if(!do_after(user, 1.5 SECONDS, user))
		return
	var/obj/item/clothing/cl = O
	if(istype(cl, /obj/item/clothing/under))
		var/obj/item/clothing/under/u = cl
		u.can_adjust = FALSE
	cl.set_armor_type(/datum/armor/none)
	cl.body_parts_covered = NONE
	user.visible_message(span_warning("[user] modifies [cl], now it not have armor and not covering anything!"),span_warning("You modify the [cl], now it not have armor and not covering anything!"))
	uses--
	if(uses <= 0)
		qdel(src)

////////////////////////

/obj/item/modkit/kumiko_ncr_riot_helmet
	name = "NCR riot helmet kit"
	desc = "Модкит для превращения полицейского шлема в полицейский шлем НКР."
	product = /obj/item/clothing/head/helmet/riot/kumiko_ncr_riot_helmet
	fromitem = list(/obj/item/clothing/head/helmet/riot)

/obj/item/modkit/kumiko_ncr_bulletproof_helmet
	name = "NCR plate bulletproof helmet kit"
	desc = "Модкит для превращения пуленепробиваемого шлема в пуленепробиваемый шлем НКР."
	product = /obj/item/clothing/head/helmet/alt/kumiko_ncr_bulletproof_helmet
	fromitem = list(/obj/item/clothing/head/helmet/alt)

/obj/item/modkit/kumiko_ncr_armor_vest
	name = "NCR armor vest kit"
	desc = "Модкит для превращения плитоноски в плащ НКР."
	product = /obj/item/clothing/suit/armor/vest/alt/kumiko_ncr_ranger
	fromitem = list(/obj/item/clothing/suit/armor/vest/alt)

/obj/item/modkit/kumiko_ncr_bulletproof
	name = "NCR ranger bulletproof kit"
	desc = "Модкит для превращения пуленепробиваемой брони в плащ рейнджера НКР."
	product = /obj/item/clothing/suit/armor/bulletproof/kumiko_ncr_custom
	fromitem = list(/obj/item/clothing/suit/armor/bulletproof)

/obj/item/modkit/kumiko_ncr_riot
	name = "NCR ranger riot kit"
	desc = "Модкит для превращения брони для подавления беспорядков в плащ рейнджера НКР."
	product = /obj/item/clothing/suit/armor/riot/kumiko_ncr_elite_desert
	fromitem = list(/obj/item/clothing/suit/armor/riot)

/////////////////////

///obj/item/shovel/spade/pan
//	name = "pan"
//	desc = "Old and fancy"
//	hitsound = "modular_bluemoon/sound/items/frying_pan.ogg"
//	icon_state = "pan"
//	icon = "modular_bluemoon/fluffs/icons/obj/melee.dmi"

/obj/item/modkit/snub
	name = "Revolver snub conversion"
	desc = "Модкит для создания старой версии."
	product = /obj/item/gun/ballistic/revolver/Apostle/snub/old
	fromitem = list(/obj/item/gun/ballistic/revolver/Apostle/snub)

/obj/item/modkit/anathema
	name = "Anathema revolver conversion"
	desc = "Модкит для превращения музыкального автомата в акрадорскую версию."
	product = /obj/item/gun/ballistic/revolver/anathema/old
	fromitem = list(/obj/item/gun/ballistic/revolver/anathema)

/obj/item/modkit/irae
	name = "Irae Revolver conversion"
	desc = "Модкит для превращения музыкального автомата в акрадорскую версию."
	product = /obj/item/gun/ballistic/revolver/Dies_Irae/old
	fromitem = list(/obj/item/gun/ballistic/revolver/Dies_Irae)

/obj/item/modkit/apostle
	name = "Revolver conversion"
	desc = "Модкит для превращения музыкального автомата в акрадорскую версию."
	product = /obj/item/gun/ballistic/revolver/Apostle/old
	fromitem = list(/obj/item/gun/ballistic/revolver/Apostle)

/obj/item/choice_beacon/pet/grindelpuh
	name = "Маяк призыва Гриндельпуха"
	desc = "Заказывает доставку красной панды по кличке Гриндельпух."
	pets = list("Гриндельпух" = /mob/living/simple_animal/pet/redpanda/grindelpuh)
	allow_custom_pet_name = FALSE
	var/static/once_used = FALSE

/obj/item/choice_beacon/pet/grindelpuh/canUseBeacon(mob/living/user)
	if(once_used)
		to_chat(user, span_warning("Этот питомец уже был вызван."))
		return FALSE
	. = ..()

/obj/item/choice_beacon/pet/grindelpuh/create_choice_atom(atom/choice, mob/owner)
	. = ..()
	if(.)
		once_used = TRUE

/mob/living/simple_animal/pet/redpanda/grindelpuh
	name = "Гриндельпух"
	gold_core_spawnable = NO_SPAWN
	unique_pet = TRUE
	playable_by_ghost = FALSE

/mob/living/simple_animal/pet/redpanda/grindelpuh/Initialize(mapload)
	. = ..()
	update_size(2)

/obj/item/jukebox/melatonin
	name = "Mauer Audio — M-310 \"Daybreak\""
	desc = "Старенький переносной кассетный магнитофон производства Mauer Audio. Потёртый пластиковый корпус, металлическая решётка динамика и увесистые механические кнопки. Работает от батареек, хотя крышка батарейного отсека держится не особенно надёжно. Музыка способна заполнить тишину. Но не всегда способна заглушить то, что происходит у тебя в голове."
	icon = 'modular_bluemoon/fluffs/icons/obj/items.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/items_right.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/items_left.dmi'
	item_state = "melatonin-jukebox"
	icon_state = "melatonin-jukebox"
	unique_reskin = list()
