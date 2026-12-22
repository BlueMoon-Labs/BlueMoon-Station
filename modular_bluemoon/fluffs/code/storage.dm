/obj/item/storage/box/donator/bm/case_ds
	name = "Dmitry Strelnikov military case"
	desc = "Ящик военного снабжения."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "case_ds"
	var/box_state = "case_ds"
	var/opened = FALSE
	item_state = "ds-case"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/storage_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/storage_righthand.dmi'
	drop_sound = 'sound/items/handling/ammobox_drop.ogg'
	pickup_sound =  'sound/items/handling/ammobox_pickup.ogg'
	foldable = FALSE
	illustration = null

/obj/item/storage/box/donator/bm/case_ds/PopulateContents()
	. = ..()
	new /obj/item/clothing/under/syndicate/camo(src)
	new /obj/item/clothing/accessory/medal/delta(src)
	new /obj/item/clothing/mask/bandana/skull(src)
	new /obj/item/lighter/donator/bm/militaryzippo(src)
	new /obj/item/storage/fancy/cigarettes/cigars/cohiba(src)

/obj/item/storage/box/donator/bm/case_ds/update_icon()
	. = ..()
	if(opened)
		icon_state = "[box_state]-open"
	else
		icon_state = box_state

/obj/item/storage/box/donator/bm/case_ds/AltClick(mob/user)
	. = ..()
	opened = !opened
	update_icon()

/obj/item/storage/box/donator/bm/case_ds/attack_self(mob/user)
	. = ..()
	opened = !opened
	update_icon()

/obj/item/storage/box/donator/bm/twilight_spike
	name = "twilight spike modkits"
	desc = "Содержит четыре набора для модификации дубинки."

/obj/item/storage/box/donator/bm/twilight_spike/PopulateContents()
	. = ..()
	for(var/i in 1 to 4)
		new /obj/item/modkit/twilight_spike(src)

/obj/item/storage/backpack/krieg
	name = "Рюкзак Крига"
	desc = "Подоходный рюкзак Корпуса Смерти \"КРИГ\". Выглядит потёртым, на нём зияет золотая эмблема."
	icon_state = "krieg_backpack"
	item_state = "krieg_backpack"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'

/obj/item/storage/backpack/martian
	name = "Martian Backpack"
	desc = "Некий Марсианский Артефакт, использующийся в качестве рюкзака. Ткань ощущается довольно прочной. Это точно можно использовать в качестве оружия!"
	icon_state = "martian-backpack"
	item_state = "backpack"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	force = 11

/obj/item/storage/backpack/satchel/cheese
	name = "Cheese Backpack"
	desc = "Некий Мышиный Артефакт, использующийся в качестве рюкзака. Ткань ощущается довольно прочной. Это точно можно использовать в качестве оружия!"
	icon_state = "cheese-satchel"
	item_state = "satchel"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	force = 11

/obj/item/storage/backpack/breadpack
	name = "Breadpack"
	desc = "Рюкзак выглядящий в стиле буханки хлеба, на этом весь интерес кончается. Пахнет вульпой. Это точно можно использовать в качестве оружия!"
	icon_state = "breadpack"
	item_state = "breadpack"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	force = 11

/obj/item/storage/box/donator/bm/wh_kit
	name = "A box of Unholy Armor"
	desc = "Это коробка, пропитанная демоническим влиянием Темных Богов, содержащая внутри комплект модификаций брони."
	icon_state = "box"

/obj/item/storage/box/donator/bm/wh_kit/PopulateContents()
	new /obj/item/modkit/whhelmet_kit(src)
	new /obj/item/modkit/wharmor_kit(src)

/////////////////////////////////////////////////////

/obj/item/storage/belt/medical/hahun_medvest
	name = "rescue task force vest"
	desc = "Удобный предмет снаряжения, который сидит на груди, имеет множество кармашков и креплений для медицинских инструментов, лекарств, бинтов."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/belt.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	icon_state = "hahun_belt"
	item_state = "hahun_belt"
	content_overlays = FALSE

/obj/item/storage/backpack/satchel/hahun_bag
	name = "unloading bag"
	desc = "Тактическая и удобная поясная сумка с большим количеством свободного места и карманами, украшена эмблемой отряда Эйдолон."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/storage.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/storage_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/storage_righthand.dmi'
	icon_state = "hahun_satchel"
	item_state = "hahun_satchel"

/obj/item/storage/backpack/case/medical/hahun
	name = "Irellian rescue compartment case"
	desc = "Чемодан, полный медицинской одежды и оборудования, связанных с акрадором. В комплекте медвест, перчатки и экзокостюм."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "hahun_case"
	item_state = "hahun_case"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/storage_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/storage_righthand.dmi'

/obj/item/storage/backpack/case/medical/hahun/PopulateContents()
	new /obj/item/storage/belt/medical/hahun_medvest(src)
	new /obj/item/clothing/gloves/color/latex/nitrile/hahun_eidolon(src)
	new /obj/item/clothing/suit/hooded/wintercoat/medical/hahun_exosuit(src)

/////////////////////////////////////////////////////

/obj/item/storage/backpack/satchel/dilivery_bag
	name = "Delivery Bag"
	desc = "Рюкзак для службы доставки еды с алюминиевой фольгой внутри, устойчивой к теплу. Странно пахнет жареной курицей."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/storage.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/storage_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/storage_righthand.dmi'
	icon_state = "dilivery_bag"
	item_state = "dilivery_bag"

/obj/item/storage/backpack/satchel/pawpack
	name = "Paw Backpack"
	desc = "Модный рюкзак в форме лапы."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/storage.dmi'
	icon_state = "pawpack"
	item_state = "pawpack"

/obj/item/storage/backpack/satchel/rawk
	name = "Rawk Satchel"
	desc = "Тактическая военная сумка для группы специального назначения."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/storage.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/storage_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/storage_righthand.dmi'
	icon_state = "rawk_sat"
	item_state = "rawk_sat"

/obj/item/storage/backpack/coffin
	name = "Black Rose atelier worker coffin"
	desc = "Шестигранный чёрный гроб, форма, размер отличаются от серийных образцов похожих предметов для захоронения. Непонятно кто и зачем это придумал, однако гроб имеет функционал обычной сумки для ношения на спине, что почёркивает плотный, чёрный ремень. На изголовье имеется крупный логотип изготовителя в виде розы, хоть и без названия. К сожалению, в гроб поместить человека или иное подобное существо можно лишь по частям, ведь внутренняя часть гроба обладает большим количеством карманов и иными подобными отсеками для хранения предметов, а в центральной части имеются углубления для  хранения оружия и прочих подобных предметов."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/storage.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/storage_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/storage_righthand.dmi'
	icon_state = "coffin_b"
	item_state = "coffin_b"

/obj/item/storage/backpack/coffin/b2
	icon_state = "coffin_b2"
	item_state = "coffin_b2"
	name = "Black Rose atelier worker coffin"
	desc = "Шестигранный чёрный гроб, форма, размер отличаются от серийных образцов похожих предметов для захоронения. Непонятно кто и зачем это придумал, однако гроб имеет функционал обычной сумки для ношения на спине, что почёркивает плотный, чёрный ремень. На изголовье имеется крупный логотип изготовителя в виде розы, хоть и без названия. К сожалению, в гроб поместить человека или иное подобное существо можно лишь по частям, ведь внутренняя часть гроба обладает большим количеством карманов и иными подобными отсеками для хранения предметов, а в центральной части имеются углубления для  хранения оружия и прочих подобных предметов."

/obj/item/storage/backpack/coffin/w
	icon_state = "coffin_w"
	item_state = "coffin_w"
	name = "Black Rose atelier worker coffin"
	desc = "Шестигранный чёрный гроб, форма, размер отличаются от серийных образцов похожих предметов для захоронения. Непонятно кто и зачем это придумал, однако гроб имеет функционал обычной сумки для ношения на спине, что почёркивает плотный, чёрный ремень. На изголовье имеется крупный логотип изготовителя в виде розы, хоть и без названия. К сожалению, в гроб поместить человека или иное подобное существо можно лишь по частям, ведь внутренняя часть гроба обладает большим количеством карманов и иными подобными отсеками для хранения предметов, а в центральной части имеются углубления для  хранения оружия и прочих подобных предметов."

/obj/item/storage/backpack/coffin/w2
	icon_state = "coffin_w2"
	item_state = "coffin_w2"
	name = "Black Rose atelier worker coffin"
	desc = "Шестигранный чёрный гроб, форма, размер отличаются от серийных образцов похожих предметов для захоронения. Непонятно кто и зачем это придумал, однако гроб имеет функционал обычной сумки для ношения на спине, что почёркивает плотный, чёрный ремень. На изголовье имеется крупный логотип изготовителя в виде розы, хоть и без названия. К сожалению, в гроб поместить человека или иное подобное существо можно лишь по частям, ведь внутренняя часть гроба обладает большим количеством карманов и иными подобными отсеками для хранения предметов, а в центральной части имеются углубления для  хранения оружия и прочих подобных предметов."

///////////////////////////////////////////////

/obj/item/storage/backpack/case/dm_staff
	name = "military uniform compartment case"
	desc = "Чемодан для одежды с готовой униформой для нужд в лесных тонах. Вы можете увидеть этикетку \"DM Arms\". Содержит пехотный комбинезон, куртку и шлем."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "dm_case"
	item_state = "dm_case"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/storage_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/storage_righthand.dmi'

/obj/item/storage/backpack/case/dm_staff/PopulateContents()
	new /obj/item/clothing/suit/donator/bm/dm_pzgrnd_suit(src)
	new /obj/item/clothing/under/donator/bm/dm_pzgrnd_uniform(src)
	new /obj/item/clothing/head/donator/bm/dm_pzgrnd_helmet(src)

///////////////////////////////////////////////

/obj/item/storage/belt/esabre_belt/fluff
	name = "Cybersun Sabre Sheath"
	desc = "Изысканные ножны, предназначенные для хранения офицерского клинка Киберсолнца. Судя по всему, это сувенирная версия."
	fitting_swords = list(/obj/item/melee/transforming/energy/sword/energy_sabre/fluff/toy)
	starting_sword = /obj/item/melee/transforming/energy/sword/energy_sabre/fluff/toy

/obj/item/storage/belt/esabre_belt/fluff/real
	name = "Cybersun Sabre Sheath"
	desc = "Изысканные ножны, предназначенные для хранения офицерского клинка Киберсолнца."
	fitting_swords = list(/obj/item/melee/transforming/energy/sword/energy_sabre/fluff)
	starting_sword = null

/obj/item/storage/backpack/satchel/justice
	name = "Backpack of justice"
	desc = "Крепкий рюкзак выданный специально для крепких офицеров."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/storage.dmi'
	icon_state = "backpack_justice0"
	item_state = "backpack_justice0"
	actions_types = list(/datum/action/item_action/toggle)
	var/pidor_back = FALSE

/obj/item/storage/backpack/satchel/justice/ui_action_click(mob/user)
	if(!istype(user) || user.incapacitated() || !user.get_item_by_slot(ITEM_SLOT_BACK))
		return
	pidor_back = !pidor_back
	if(pidor_back)
		playsound(usr.loc, 'sound/machines/click.ogg', 50, TRUE)
	icon_state = pidor_back ? "backpack_justice1" : "backpack_justice0"
	item_state = pidor_back ? "backpack_justice1" : "backpack_justice0"
	user.update_inv_back()
	for(var/X in actions)
		var/datum/action/A = X
		A.UpdateButtons()

// Принадлежит xaeshkavd
/obj/item/storage/box/donator/bm/armolex_box
	name = "Armolex Box"
	desc = "Военная коробка, содержащая несколько комплектов оружия. Привет из XVD."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "armolex_box"

/obj/item/storage/box/donator/bm/armolex_box/PopulateContents()
	var/static/items_inside = list(
		/obj/item/modsuit_modkit/armolex,
		/obj/item/modsuit_modkit/armolex_so,
		/obj/item/modkit/rsh_future,
		/obj/item/modkit/razorsong_kit,
		/obj/item/modkit/mpl21,
		/obj/item/modkit/lcr29,
		/obj/item/modkit/m3predator,
	)
	generate_items_inside(items_inside, src)

/obj/item/storage/box/lapkee_kit
	name = "Nebula Box"
	desc = "Прочный кейс для всякой всячины, включает в себя снаряжение всё снаряжение расы Касари, которое только можно добыть окольными путями - через чёрный рынок и непотребства в высоких кабинетах."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "nebula_box"
	illustration = null

/obj/item/storage/box/lapkee_kit/PopulateContents()
	new /obj/item/clothing/under/donator/bm/concord(src) // Форма
	new /obj/item/clothing/neck/donator/bm/concord_cloak(src) // плащ
	new /obj/item/modkit/star_dust_kit(src) // противогаз
	new /obj/item/modkit/lapkee_carrier_kit(src) // плитка
	new /obj/item/modkit/concord_riot_helmet_kit(src) // шлем
	new /obj/item/modsuit_modkit/lapkee(src) //модсьют
	new /obj/item/modkit/white_belt_kit(src) // пояс
	new /obj/item/modkit/hardlight_gloves_kit(src) // перчатки
	new /obj/item/modkit/hardlight_gloves_kit(src) // перчатки
	new /obj/item/modkit/formal_concord_boots_kit(src) // ботинки
	new /obj/item/modkit/nebular_kit(src) // пистоль - энфорсер
	new /obj/item/modkit/comet_kit(src) // WT-550 PDW
	new /obj/item/modkit/nebular_t_kit(src) // тазер
	new /obj/item/modkit/spectral_kit(src) // температурка
	new /obj/item/modkit/quasar_kit(src) // АЕГ - advanced energy gun
	new /obj/item/modkit/neutron_kit(src) // x-ray
	new /obj/item/modkit/black_hole_kit(src) // super-short shotgun
	new /obj/item/modkit/black_hole_kit(src) // super-short shotgun
	new /obj/item/modkit/pulsar_kit(src) // riot дробаш
	new /obj/item/modkit/supernova_kit(src) // комбат дробаш
	new /obj/item/modkit/katana_kit(src) // стан-катана
	new /obj/item/modkit/pulsar_knife_kit(src) // ножик-режик
	new /obj/item/modkit/lapkee_arm_shield_kit(src) // имплант щита
//////////////////////////////////////////////////

/obj/item/storage/backpack/satchel/sport_abibas_bag
	name = "Sport 'ABIBAS' satchel"
	desc = "Спортивная сумка, выглядит удобно."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/storage.dmi'
	icon_state = "abibas_back"
	item_state = "abibas_back"

/obj/item/modkit/white_belt_kit
	name = "White security belt Kit"
	desc = "Модкомплект для изготовления лямки бригадного офицера в ремень безопасности Белого цвета."
	icon_state = "belt_kit"
	product = /obj/item/storage/belt/security/webbing/ds/lapkee_belt
	fromitem = list(/obj/item/storage/belt/security/webbing/ds)

/obj/item/storage/belt/security/webbing/ds/lapkee_belt
	name = "White security belt"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/belts.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/belt.dmi'
	icon_state = "lapkee_belt"
	item_state = "lapkee_belt"
	content_overlays = TRUE
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/storage/belt/security/webbing/ds/lapkee_belt)

/obj/item/melee/baton/get_belt_overlay()
	if(istype(loc, /obj/item/storage/belt/security/webbing/ds/lapkee_belt))
		return mutable_appearance('modular_bluemoon/fluffs/icons/obj/clothing/belts.dmi', "lapkee_baton")
	if(istype(loc, /obj/item/storage/belt/security/webbing/ds/melatonin_belt))
		return mutable_appearance('modular_bluemoon/fluffs/icons/obj/clothing/belts.dmi', "melatonin_baton")
	return ..()

/obj/item/melee/baton/stunsword/get_belt_overlay()
	if(istype(loc, /obj/item/storage/belt/security/webbing/ds/lapkee_belt))
		return mutable_appearance('modular_bluemoon/fluffs/icons/obj/clothing/belts.dmi',"lapkee_stunsword")
	if(istype(loc, /obj/item/storage/belt/security/webbing/ds/melatonin_belt))
		return mutable_appearance('modular_bluemoon/fluffs/icons/obj/clothing/belts.dmi',"melatonin_stunsword")

	return ..()

/obj/item/melee/baton/stunsword/stunkatana/get_belt_overlay()
	if(istype(loc, /obj/item/storage/belt/security/webbing/ds/lapkee_belt))
		return mutable_appearance('modular_bluemoon/fluffs/icons/obj/clothing/belts.dmi',"lapkee_stunsword")

	if(istype(loc, /obj/item/storage/belt/security/webbing/ds/melatonin_belt))
		return mutable_appearance('modular_bluemoon/fluffs/icons/obj/clothing/belts.dmi',"melatonin_stunsword")

	return ..()


//////////////////////////////////////////////////
// Принадлежит shizalrp
/obj/item/storage/box/donator/bm/personal_ward
	name = "Personal Ward Box"
	desc = "Коробка с модкитами и нашивкой."
	icon_state = "secbox_xl"

/obj/item/storage/box/donator/bm/personal_ward/PopulateContents()
	var/static/items_inside = list(
		/obj/item/modkit/cz_75,
		/obj/item/modkit/warder_9r,
		/obj/item/modkit/b56_at,
		/obj/item/clothing/accessory/trauma_team_patch,
		/obj/item/modkit/dh_18,
	)
	generate_items_inside(items_inside, src)

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

/obj/item/storage/backpack/wypmcbackpack
	name = "Arctic PMC packed radiostation"
	desc = "Судя по камуфляжу и различным типам пломб, эта портативная радиостанция со встроенным рюкзаком для хранения различных предметов принадлежит частной военной организации."
	icon_state = "wypmc_backpack"
	item_state = "wypmc_backpack"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	force = 11

/obj/item/storage/wallet/xeno
	name = "Xeno Wallet"
	desc = "Плюшевый ксеноморф, в рот можно вставить карты и безделушки"
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "flka_open"

/obj/item/storage/wallet/xeno/update_icon_state()
	var/new_state = "flka_open"
	if(front_id)
		new_state = "flka_close"
	if(new_state != icon_state)		//avoid so many icon state changes.
		icon_state = new_state

/obj/item/storage/belt/security/webbing/ds/melatonin_belt
	name = "Lycanthrope's Heavy Tactical Belt"
	desc = "Массивный тактический пояс, который когда-то служил обычным утяжеленным ремнем. Со временем он оброс модификациями: к нему добавились прочная кожаная кобура, дополнительный поддерживающий ремень, подсумки для патронов и незаметные ножны для складного клинка. Вся эта конструкция выглядит исключительно надежной, хоть и неоправданно тяжелой. На крупной металлической пряжке по центру выгравирован оскал свирепого волка."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/belts.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/belt.dmi'
	icon_state = "melatonin_belt"
	item_state = "melatonin_belt"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/storage/belt/security/webbing/ds/melatonin_belt)

/obj/item/melee/baton/stunsword/melatonin/get_belt_overlay()
	if(istype(loc, /obj/item/storage/belt/security/webbing/ds/melatonin_belt))
		return mutable_appearance('modular_bluemoon/fluffs/icons/obj/clothing/belts.dmi',"melatonin_stunsword")

	return ..()

/obj/item/modkit/melatonin_belt_kit
	name = "Lycanthrope's Heavy Tactical Belt Kit"
	desc = "Модкомплект для изготовления лямки бригадного офицера в тяжелом тактическом поясе Ликантропа."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "melatonin_modkit"
	product = /obj/item/storage/belt/security/webbing/ds/melatonin_belt
	fromitem = list(/obj/item/storage/belt/security/webbing/ds)

/obj/item/storage/box/melatonin_kit
	name = "Melatonin weapon case"
	desc = "Кейс с полным набором оружейных китов Melatonin. Содержит киты для модификации стандартного вооружения в кастомное."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "melatonin_box"
	illustration = null

/obj/item/storage/box/melatonin_kit/PopulateContents()
	new /obj/item/modkit/melatonin_belt_kit(src) // пояс
	new /obj/item/modkit/melatonin_shotgun_kit(src) // дробаш
	new /obj/item/modkit/melatonin_enforcer_kit(src) // энфорсер
	new /obj/item/modkit/melatonin_gasmask_kit(src) // противогаз
	new /obj/item/modkit/melatonin_riot_kit(src) // riot шлем
	new /obj/item/modkit/melatonin_stunsword_kit(src) // стан-меч
	new /obj/item/modkit/melatonin_carrier_kit(src) // плитка
	new /obj/item/modkit/melatonin_shotgun_hair_of_dog_kit(src) // супершорт шотган
	new /obj/item/modsuit_modkit/melatonin(src) // модсьют
	new /obj/item/modkit/melatonin_requiem_kit(src) // револьвер Апостол

/obj/item/storage/box/tau_box
	name = "Tau modkits box"
	desc = "Набор стиля"
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "tau_box"

/obj/item/storage/box/tau_box/PopulateContents()
	new /obj/item/modkit/tau_helmet_kit(src)
	new /obj/item/modkit/tau_armor_kit(src)
	new /obj/item/toy/plush/bm/tau(src)

/obj/item/storage/box/melatonin_bola_kit
	name = "Entangling Bola Crafting Kit"
	desc = "Небольшая коробка с четырьмя комплектами деталей для создания опутывающей болы. Внутри — грубо обработанные каменные волчьи лапы, крепления и отрезки прочной верёвки. Похоже, кто-то решил, что обычных грузов для охоты недостаточно."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "melatonin_bola_case"
	illustration = null

/obj/item/storage/box/melatonin_bola_kit/PopulateContents()
	new /obj/item/modkit/entangling_bola_kit(src)
	new /obj/item/modkit/entangling_bola_kit(src)
	new /obj/item/modkit/entangling_bola_kit(src)
	new /obj/item/modkit/entangling_bola_kit(src)

/obj/item/storage/box/melatonin_bola_kit/Entered(atom/movable/arrived, atom/old_loc)
	. = ..()
	update_icon()

/obj/item/storage/box/melatonin_bola_kit/Exited(atom/movable/gone, direction)
	. = ..()
	update_icon()

/obj/item/storage/box/melatonin_bola_kit/update_overlays()
	. = ..()
	var/kit_count = 0
	for(var/obj/item/modkit/entangling_bola_kit/kit in contents)
		kit_count++
	if(kit_count != 0)
		. += "melatonin_bola_case_[min(kit_count, 4)]"

///////////////////////////////////////////

#define WARDROBE_BOX_ITEMS /obj/item/clothing/suit/donator/bm/long_fancy_kimono, /obj/item/clothing/suit/hooded/wintercoat/bm/donator/long_wintercoat, /obj/item/clothing/neck/cloak/cybersun/civil, /obj/item/clothing/neck/cloak/syndieadm, /obj/item/modkit/invis_belt, /obj/item/clothing/mask/gas/syndicate/officer, /obj/item/clothing/suit/hooded/bm/donator/crimson_circuit, /obj/item/clothing/neck/cloak/cybersun/civil/officer, /obj/item/choice_beacon/pet/grindelpuh, /obj/item/light_cycle_baton

/obj/item/storage/box/wardrobe_box
	name = "Wardrobe Box"
	desc = "Дорожная коробка с аккуратно упакованными вещами. Выглядит технологично, но это просто картон с голограммой."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "wardrobe_box"
	item_state = "wardrobe_box"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/storage_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/storage_righthand.dmi'
	illustration = null
	var/glow_enabled = TRUE

/obj/item/storage/box/wardrobe_box/examine(mob/user)
	. = ..()
	. += span_notice("Ctrl-клик по коробке в инвентаре, чтобы [glow_enabled ? "выключить" : "включить"] подсветку и анимацию.")

/obj/item/storage/box/wardrobe_box/CtrlClick(mob/user)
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
	update_icon(UPDATE_OVERLAYS)
	if(user.is_holding(src))
		user.update_inv_hands()
	to_chat(user, span_notice("Вы [glow_enabled ? "включаете" : "выключаете"] подсветку коробки."))
	return TRUE

/obj/item/storage/box/wardrobe_box/update_overlays()
	. = ..()
	if(glow_enabled)
		. += emissive_appearance(icon, "[icon_state]_emissive", offset_spokesman = src)

/obj/item/storage/box/wardrobe_box/build_worn_icon(default_layer = 0, default_icon_file = null, isinhands = FALSE, femaleuniform = NO_FEMALE_UNIFORM, override_state, style_flags = NONE, use_mob_overlay_icon = TRUE, alpha_mask)
	. = ..()
	var/mutable_appearance/worn = .
	if(glow_enabled && isinhands && worn?.icon_state)
		return with_worn_glow(worn, worn.icon, "[worn.icon_state]_emissive", default_layer)

/obj/item/storage/box/wardrobe_box/onTransitZ(old_z, new_z)
	. = ..()
	if(!SSmapping.max_plane_offset || !new_z || !ismob(loc) || !glow_enabled)
		return
	if(old_z && GET_Z_PLANE_OFFSET(old_z) == GET_Z_PLANE_OFFSET(new_z))
		return
	var/mob/holder = loc
	if(holder.is_holding(src))
		holder.update_inv_hands()

/obj/item/storage/box/wardrobe_box/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.can_hold_extra = typecacheof(list(WARDROBE_BOX_ITEMS))

/obj/item/storage/box/wardrobe_box/PopulateContents()
	var/static/items_inside = list(WARDROBE_BOX_ITEMS)
	generate_items_inside(items_inside, src)

#undef WARDROBE_BOX_ITEMS

///////////////////////////////////////////
