/obj/item/clothing/neck/cloak/coopie_cloak
	name = "Coopie's cloak"
	desc = "Именной плащ слаймика. Виднеется большая буква 'С'. Ниже, мелким шрифтом, написано: 'если вы нашли его, значит я его потеряла. Верните, пожалуйста. Владелец: Coopie'"
	icon_state = "coopie_cloak"
	item_state = "coopie_cloak"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'

/////

/obj/item/modkit/pomogator_kit
	name = "Pomogator Modification Kit"
	desc = "Модкит для превращения стандартного рюкзака в Помогатора."
	product = /obj/item/storage/backpack/pomogator
	fromitem = list(/obj/item/storage/backpack)

/obj/item/storage/backpack/pomogator
	name = "Pomogator"
	desc = "Сумка для инструментов фиксиков и прочих вещей."
	icon_state = "pomogator"
	item_state = "pomogator"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'

////////////////////////////////

/obj/item/modkit/sponge_kit
	name = "Sponge Vloes Modification Kit"
	desc = "Набор модификации для превращения обычных боксёрских перчаток в жёлтые."
	product = /obj/item/clothing/gloves/boxing/sponge
	fromitem = list(/obj/item/clothing/gloves/boxing, /obj/item/clothing/gloves/boxing/blue, /obj/item/clothing/gloves/boxing/green)

/obj/item/clothing/gloves/boxing/sponge
	icon_state = "sponge"
	item_state = "sponge"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/hands.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/hands.dmi'

/////////

/obj/item/clothing/neck/tie/cross/shielded
	name = "Radiant relic"
	desc = "Данный артефакт был известен еще во времена затухания звёзд. Он стал знаменит тем, что излучает направленные лучи света, которые образуют купол вокруг носителя. Поколениями его носили верховные христианские жрецы. Теперь же это не более чем очень дорогой уникальный аксессуар."
	icon_state = "cross_shielded"
	//var/cached_vis_overlay

//Декоративный оверлей при надевании предмета в слот шеи. Убран по просьбе заказчика, но мало ли
///obj/item/clothing/neck/tie/cross/shielded/equipped(mob/living/L, slot)
	//..()
	//if(slot == ITEM_SLOT_NECK)
		//var/layer = (L.layer > MOB_LAYER ? L.layer : MOB_LAYER) + 0.01
		//cached_vis_overlay = SSvis_overlays.add_vis_overlay(L, 'icons/effects/effects.dmi', "shield-golden", layer, GAME_PLANE, L.dir)

///obj/item/clothing/neck/tie/cross/shielded/dropped(mob/living/L)
	//areaif(cached_vis_overlay)
		//SSvis_overlays.remove_vis_overlay(L, cached_vis_overlay)
		//cached_vis_overlay = null
	//..()

///obj/item/clothing/neck/tie/cross/shielded/Destroy(mob/living/L)
	//if(cached_vis_overlay)
		//SSvis_overlays.remove_vis_overlay(L, cached_vis_overlay)
		//cached_vis_overlay = null
	//return ..()


////////

/obj/item/clothing/glasses/shiro
	name = "Shiro's Sunglasses"
	desc = "Эти серебряные авиаторы принадлежат Широ Сильверхэнду."
	icon_state = "shiro"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'


////////////////////////

/obj/item/clothing/accessory/booma_patch
	name = "BSF ArmPatch"
	desc = "«BoomahSpecialForces» — предплечевая выполненная на заказ нашивка, означающая о принадлежности к некоему отряду Бумахов, или, для более углублённых в тему людей, Бустеров!"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	icon_state = "booma"
	item_state = "booma"

////////////////////////

/obj/item/clothing/accessory/hateredsoul_dogtag
	name = "Combat Dogtag"
	desc = "Связка боевых жетонов с резиновым ободком по их краям. Выполнены из прочного и износостойкого сплава, с маленьким весом, от чего стали практически незаметными для самого носителя. На правом жетоне выбиты основные данные его владельца, в виде полного имени, группы крови и принадлежности к подразделению. На левом жетоне выбита дополнительная информация и очертания владельца."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	icon_state = "hateredsoul_dogtag_1"
	item_state = "hateredsoul_dogtag_1"
	slot_flags = ITEM_SLOT_NECK
	pocket_storage_component_path = /datum/component/storage/concrete/pockets/small/collar
	var/tagname = null
	unique_reskin = list(
		"Combat dogtag" = list(
			RESKIN_ICON_STATE = "hateredsoul_dogtag_1",
			RESKIN_ITEM_STATE = "hateredsoul_dogtag_1"
		),
		"Combat Dogtag" = list(
			RESKIN_ICON_STATE = "hateredsoul_dogtag_2",
			RESKIN_ITEM_STATE = "hateredsoul_dogtag_2"
		)
	)

/obj/item/clothing/accessory/hateredsoul_dogtag/attack_self(mob/user)
	tagname = stripped_input(user, "Would you like to change the name on the tag?", "Name your new tag", tagname, MAX_NAME_LEN)
	name = tagname ? "[initial(name)] - [tagname]" : initial(name)

/obj/item/clothing/accessory/hateredsoul_dogtag/nt
	name = "NT Combat Dogtag"
	desc = "Связка боевых жетонов с резиновым ободком по их краям. Выполнены из прочного и износостойкого сплава, с маленьким весом, от чего стали практически незаметными для самого носителя. На правом жетоне выбиты основные данные его владельца, в виде полного имени, группы крови и принадлежности к подразделению. На левом жетоне изображён логотип корпорации NanoTrasen."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	icon_state = "hateredsoul_dogtag_nt_1"
	item_state = "hateredsoul_dogtag_nt_1"
	unique_reskin = list(
		"NT Combat Dogtag" = list(
			RESKIN_ICON_STATE = "hateredsoul_dogtag_nt_1",
			RESKIN_ITEM_STATE = "hateredsoul_dogtag_nt_1"
		),
		"NT Combat dogtag" = list(
			RESKIN_ICON_STATE = "hateredsoul_dogtag_nt_2",
			RESKIN_ITEM_STATE = "hateredsoul_dogtag_nt_2"
		),
		"NT combat dogtag" = list(
			RESKIN_ICON_STATE = "hateredsoul_dogtag_nt_3",
			RESKIN_ITEM_STATE = "hateredsoul_dogtag_nt_3"
		)
	)

/obj/item/clothing/accessory/hateredsoul_dogtag/syndie
	name = "Syndie Combat Dogtag"
	desc = "Связка боевых жетонов с резиновым ободком по их краям. Выполнены из прочного и износостойкого сплава, с маленьким весом, от чего стали практически незаметными для самого носителя. На правом жетоне выбиты основные данные его владельца, в виде полного имени, группы крови и принадлежности к подразделению. На левом жетоне изображена трёхглавая змея Синдиката."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	icon_state = "hateredsoul_dogtag_syndie_1"
	item_state = "hateredsoul_dogtag_syndie_1"
	unique_reskin = list(
		"Syndie Combat Dogtag" = list(
			RESKIN_ICON_STATE = "hateredsoul_dogtag_syndie_1",
			RESKIN_ITEM_STATE = "hateredsoul_dogtag_syndie_1"
		),
		"Syndie Combat dogtag" = list(
			RESKIN_ICON_STATE = "hateredsoul_dogtag_syndie_2",
			RESKIN_ITEM_STATE = "hateredsoul_dogtag_syndie_2"
		),
		"Syndie combat dogtag" = list(
			RESKIN_ICON_STATE = "hateredsoul_dogtag_syndie_3",
			RESKIN_ITEM_STATE = "hateredsoul_dogtag_syndie_3"
		)
	)

////////////////////////

/obj/item/clothing/accessory/dogtag
	name = "Dog tag"
	desc = "На первом жетоне указаны личный номер — AG-003288 — и принадлежность к наёмникам AC. На втором — имя и фамилия, Алтея Гантия, а также группа крови."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	slot_flags = ITEM_SLOT_NECK
	icon_state = "dogtag"
	item_state = "dogtag"

////////////////////////

/obj/item/clothing/neck/tie/pendantcape
	name = "Corvus Pendant"
	desc = "Вороны в черном с такими проницательными глазами крадут подвески, сверкающие серебряным блеском."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'
	icon_state = "cp" //Сделано специально, человек попросил защиту от хамелионки.
	item_state = "cp"
	unique_reskin = list(
		"Corvus Pendant" = list(
			RESKIN_ICON_STATE = "pendant",
			RESKIN_ITEM_STATE = "pendant"
		),
		"Corvus Cape" = list(
			RESKIN_ICON_STATE = "cape",
			RESKIN_ITEM_STATE = "cape"
		)
	)

////////////////////////

/obj/item/clothing/neck/tie/f_haori
	name = "Flaming Haori"
	desc = "Белое хаори с узором пламени по краю. Кажется, оно излучает тепло и энергию."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	icon_state = "f_haori"
	item_state = "f_haori"

////////////////////////

/obj/item/clothing/neck/tie/oftok
	name = "Holographical Token"
	desc = "Странный голографический жетон, сделанный из прочного материала и обозначающий что-то."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	icon_state = "oftok"
	item_state = "oftok"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/accessories_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/accessories_right.dmi'

////////////////////////

/obj/item/clothing/neck/tie/dread_neck
	name = "Наплечники судьи"
	desc = "Довольно большой полу-жилет что крепится на тонкую ткань, на плечах большие и довольно массивные словно отлитые из золота регалии, где на правом плече красовался Орёл, и на втором уже простое покрытие брусками, и на левой стороне передней части жилетки виднеется массивный значок с потертым именем Дредд что кажется вам знакомым. Одевая эти регалии вас переполняет чуство груза за решения что вы принимаете вынося вердикт."
	icon_state = "dread_neck"
	item_state = "dread_neck"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	alternate_worn_layer = ABOVE_HEAD_LAYER

////////////////////////

/obj/item/clothing/gloves/fingerless/monolith_gloves
	name = "Monolith gloves"
	desc = "Перчатки от комбинезона «Гранит М1» группировки «Монолит». Производитель неизвестен."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/gloves.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/gloves.dmi'
	icon_state = "monolithgloves"
	item_state = "monolithgloves"

/obj/item/clothing/gloves/SATT_gloves
	name = "SATT gloves"
	desc = "Качественная одежда из смеси флиса и хлопка. На бирке — эмблема орла и надпись «Стратегическая штурмовая тактическая группа». Если принюхаться, можно уловить нотки военных преступлений."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/gloves.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/gloves.dmi'
	icon_state = "SATTgloves"
	item_state = "SATTgloves"

/obj/item/clothing/gloves/fingerless/SATT_gloves_finger
	name = "Fingerless SATT gloves"
	desc = "Качественная одежда из смеси флиса и хлопка. На бирке — эмблема орла и надпись «Стратегическая штурмовая тактическая группа». Если принюхаться, можно уловить нотки военных преступлений."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/gloves.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/gloves.dmi'
	icon_state = "SATTgloves_fingerless"
	item_state = "SATTgloves_fingerless"

/obj/item/clothing/shoes/jackboots/SATT_jackboots
	name = "SATT jackboots"
	desc = "Качественная одежда из смеси флиса и хлопка. На бирке — эмблема орла и надпись «Стратегическая штурмовая тактическая группа». Если принюхаться, можно уловить нотки военных преступлений."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/shoes.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes.dmi'
	icon_state = "SATTjackboots"
	item_state = "SATTjackboots"

////////////////////////

/obj/item/clothing/suit/kimono/warai
	name = "Кимоно 笑い"
	desc = "Дорогая одежда на восточный мотив. Слишком большая для ношения существами без дополнительных пар лап. При детальном осмотре выясняется что соткана она из необычного материала, а именно сушеных сухожилий и чьей то шерсти. Вдоль всего кимоно виднеются позвонки и выпирающие ребра, что улучшают прочность одеяния. Так же имеется что то типа самурайской пластинчатой брони под кимоно, состоящих из плоских костей. А еще местами виднеется орнамент в виде странных цветов... вам показалось или они моргают?"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC
	icon = 'icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'icons/mob/clothing/uniform_digi.dmi'
	taur_mob_worn_overlay = 'modular_sand/icons/mob/suits_taur.dmi'

///////////////////////////

/obj/item/storage/belt/scabbard
	name = "Scabbard for a officer's cleaver"
	desc = "Специальные ножны для офицерского тесака, выдаваемого высокопоставленным офицерам и чиновникам Адлера. Их можно назвать излишеством: они сделаны из кожи редкого, а возможно, даже разумного существа. Ножны крепятся к поясу сзади, позволяя стремительно извлечь клинок и нанести удар — этому приёму офицеров обучают при освоении специализированного тесака. Для обычных людей они неудобны и сложны в использовании."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/belts.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/belt.dmi'
	icon_state = "scabbard"
	item_state = "scabbard"
	w_class = WEIGHT_CLASS_BULKY
	content_overlays = TRUE
	onmob_overlays = TRUE
	var/list/fitting_swords = list(/obj/item/melee/sabre/cleaver)

/obj/item/storage/belt/scabbard/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_items = 1
	STR.rustle_sound = FALSE
	STR.max_w_class = WEIGHT_CLASS_BULKY
	STR.can_hold = typecacheof(fitting_swords)
	STR.quickdraw = TRUE

/obj/item/storage/belt/scabbard/examine(mob/user)
	. = ..()
	if(length(contents))
		. += "<span class='notice'>Alt-click it to quickly draw the blade.</span>"

////////////////////////

/obj/item/clothing/neck/tie/shoulder_coat
	name = "Officer's shoulder coat"
	desc = "Офицеры Адлера обычно носят этот плащ как дополнительный опознавательный знак. Он изготовлен из лёгкой нановолоконной ткани и выдаётся после повышения квалификации офицерам не ниже второго ранга. Чиновники и старшие офицеры обычно его не носят, поскольку их ранг значительно выше. Однако для тактического обозначения принадлежности к офицерскому корпусу носить плащ необходимо. Даже офицер второго ранга вправе отдавать полноценные приказы офицеру первого ранга, несмотря на небольшую разницу в званиях. На плащ также могут наносить белые полосы для обозначения звания, но обычно это практикуют лишь в регулярных войсках."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	icon_state = "shoulder_coat"
	item_state = "shoulder_coat"

/obj/item/clothing/underwear/socks/savannah_piercing
	name = "piercings and bracers"
	desc = "Золотой пирсинг и наручи."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	icon_state = "pier"
	slot_flags = ITEM_SLOT_SOCKS
	body_parts_covered = 0

////////////////////////

/obj/item/clothing/neck/tie/h_soul_coat
	name = "Black coat"
	desc = "Обычное чёрное пальто, выполненное из высококачественного материла, хоть и выглядящим старым, но всё ещё приятное на вид и даже на ощупь, однако всё ещё слишком длинное, чтобы его носить как обычно, но что мешает его продолжать носить иным способом, верно? Во внутреннем кармане пальто заметен логотив в виде чёрной розы и надпись Black Rose atelier."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	icon_state = "h_soul_coat"
	item_state = "h_soul_coat"

////////////////////////

/obj/item/clothing/neck/tie/mu88_tie
	name = "M.U. 88 New hope tie"
	desc = "Кол, представляющий собой белый воротник и светло-зелёного оттенка галстук, носящие за собой смысл лишь декорации, хоть и выполнены из износостойкой ткани, для работ в области повышенной опасности. Во внутренней части галстука имеется логотип в виде чёрной розы, а также надпись - Black Rose atelier."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	icon_state = "mu88_tie"
	item_state = "mu88_tie"

////////////////////////

/obj/item/clothing/neck/tie/hahun_cape
	name = "Praxil Mk.6"
	desc = "Накидка, которой награждают доверенных агентов Синдиката. Приятна на ощупь, выглядит очень стильно и даже не стесняет движений."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/accessories_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/accessories_right.dmi'
	icon_state = "hahun_cape"
	item_state = "hahun_cape"

/obj/item/clothing/neck/tie/eclipse_cape
	name = "Eclipse cape"
	desc = "Дорогой с виду плащ с меховым воротником. На Внутренней стороне можно заметить бирку с золотыми нитями: 'В Награду за борьбу с бандами Габегаторов и налетчиков'."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/accessories_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/accessories_right.dmi'
	icon_state = "Eclipse"
	item_state = "hahun_cape"

/obj/item/clothing/gloves/color/latex/nitrile/hahun_eidolon
	name = "Eidolon's gloves"
	desc = "Медицинские перчатки с маркировкой корпорации Eidolon и встроенным компьютером, связанным с медицинским сканером и проекционными интерфейсами. Имеют характерную красно-зелёную окраску."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/gloves.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/gloves.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	icon_state = "hahun_gloves"
	item_state = "hahun_gloves"
	var/hudhealth_overlay_icon_state = "hudhealth"
	var/hudhealth_overlay_icon = "hudhealth_hardcrit"
	var/hudhealth_overlay_old_icon_state = ""
	var/mutable_appearance/hudhealth_overlay

/obj/item/clothing/gloves/color/latex/nitrile/hahun_eidolon/Initialize(mapload)
	hudhealth_overlay = mutable_appearance(mob_overlay_icon, hudhealth_overlay_icon, -13)
	. = ..()

/obj/item/clothing/gloves/color/latex/nitrile/hahun_eidolon/equipped(mob/user, slot)
	..()
	if(slot_flags & slot)
		if(iscarbon(user) && user.stat != DEAD)
			user.add_overlay(hudhealth_overlay)
			RegisterSignal(user, COMSIG_CARBON_UPDATEHEALTH, PROC_REF(update_damage), user)

/obj/item/clothing/gloves/color/latex/nitrile/hahun_eidolon/dropped(mob/user)
	..()
	user.cut_overlay(hudhealth_overlay)
	UnregisterSignal(user, COMSIG_CARBON_UPDATEHEALTH)

/obj/item/clothing/gloves/color/latex/nitrile/hahun_eidolon/proc/update_damage(mob/living/carbon/user)
	if(user.stat == DEAD)
		return
	var/healthpercent = (user.health/user.maxHealth) * 100
	switch(healthpercent)
		if(100 to INFINITY)
			hudhealth_overlay_icon = hudhealth_overlay_icon_state + "_full"
		if(65 to 100)
			hudhealth_overlay_icon = hudhealth_overlay_icon_state + "_mid"
		if(35 to 65)
			hudhealth_overlay_icon = hudhealth_overlay_icon_state + "_lower"
		if(0 to 25)
			hudhealth_overlay_icon = hudhealth_overlay_icon_state + "_low"
		if(-99 to 0)
			hudhealth_overlay_icon = hudhealth_overlay_icon_state + "_crit"
		else
			hudhealth_overlay_icon = hudhealth_overlay_icon_state + "_hardcrit"
	if(hudhealth_overlay_old_icon_state != hudhealth_overlay_icon)
		update_healthbar_overlay(user)

/obj/item/clothing/gloves/color/latex/nitrile/hahun_eidolon/proc/update_healthbar_overlay(mob/living/carbon/user)
	user.cut_overlay(hudhealth_overlay)
	hudhealth_overlay = mutable_appearance(mob_overlay_icon, hudhealth_overlay_icon, -13)
	hudhealth_overlay_old_icon_state = hudhealth_overlay_icon
	user.add_overlay(hudhealth_overlay)
	user.update_icon(UPDATE_OVERLAYS)

/obj/item/modkit/hahun_eidolon_nitrile
	name = "Eidolon medical gloves Kit"
	desc = "Модкомплект для превращения нитриловых перчаток в перчатки Эйдолона."
	product = /obj/item/clothing/gloves/color/latex/nitrile/hahun_eidolon
	fromitem = list(/obj/item/clothing/gloves/color/latex/nitrile)

/obj/item/clothing/gloves/color/yellow/hahun_eidolon
	name = "Eidolon engineering gloves"
	desc = "Инженерные перчатки с маркировкой корпорации «Эйдолон» и встроенным компьютером, \
			связанным со сканером проводки и мезонным интерфейсом. Имеют характерную красно-чёрную окраску."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/gloves.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/gloves.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	icon_state = "hahun_gloves"
	item_state = "hahun_gloves"

/obj/item/modkit/hahun_eidolon_isulated
	name = "Eidolon engineering gloves Kit"
	desc = "Модкомплект для превращения изоляционных перчаток в инженерные перчатки Эйдолона."
	product = /obj/item/clothing/gloves/color/yellow/hahun_eidolon
	fromitem = list(/obj/item/clothing/gloves/color/yellow)

/obj/item/storage/box/hahun_eidolon/PopulateContents()
	new /obj/item/modkit/hahun_eidolon_nitrile(src)
	new /obj/item/modkit/hahun_eidolon_isulated(src)

////////////////////////

/obj/item/storage/belt/military/srt_chesrig
	name = "SRT Bluerock chest-rig"
	desc = "Изготовленный на заказ нагрудный разгрузочный жилет для ношения поверх брони в операциях ближнего боя. Прочный и универсальный, оснащён системами крепления MOLLE и ALICE. Похоже, к нему уже прикреплена старомодная кобура."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	icon_state = "srt_chestrig"
	item_state = "srt_chestrig"

//////////////////////// БАНЕРЫ

/obj/item/banner/irellia
	name = "Banner of the Irellia"
	icon = 'modular_bluemoon/fluffs/icons/obj/accessories.dmi'
	icon_state = "banner-irellia"
	desc = "Знамя Иреллии"
	inspiration_available = FALSE

/obj/item/banner/rohai
	name = "Banner of the Rohai empire"
	icon = 'modular_bluemoon/fluffs/icons/obj/accessories.dmi'
	icon_state = "banner-rohai"
	desc = "Знамя империи Рохай"
	inspiration_available = FALSE

/obj/item/banner/norn
	name = "Banner of kingdom Norn"
	icon = 'modular_bluemoon/fluffs/icons/obj/accessories.dmi'
	icon_state = "banner-norn"
	desc = "Знамя королевства Норн"
	inspiration_available = FALSE

//////////////////////// БАНЕРЫ


/obj/item/storage/box/fall_out_kit
	name = "Ranger kit"
	desc = "Военная коробка, содержащая полный комплект униформы рейнджера."
	icon_state = "ammobox"

/obj/item/storage/box/fall_out_kit/PopulateContents()
	new /obj/item/clothing/suit/donator/bm/ranger_coat(src)
	new /obj/item/clothing/head/ranger_helmet(src)
	new /obj/item/clothing/under/donator/bm/ranger_uniform(src)
	new /obj/item/clothing/mask/gas/syndicate/ranger_gasmask(src)

////////////////////////

/obj/item/clothing/glasses/halvedspectacles
	name = "halved violet spectacles"
	desc = "\"Половинки\"-очки в оправе тёмно-золотого оттенка. В них вставлены линзы фиалкового цвета. Пахнут фундуком."
	icon_state = "coldhalved_s"
	item_state = "coldhalved_s"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/accessories_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/accessories_right.dmi'

////////////////////////

/obj/item/clothing/glasses/cover/infovisor
	name = "infovisor"
	desc = "Стандартный визор старого поколения, позволяющий быстро обследовать местность."
	can_switch_eye = FALSE
	icon_state = "visor"
	item_state = "visor"
	base_icon_state = "visor"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'

/obj/item/clothing/accessory/medal/vulpix_pilot_badge
	name = "Pilots Federation Badge"
	desc = "Золотой жетон выполненный в форме эмблемы Федерации Пилотов и обозначающий принадлежность к ней."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	icon_state = "pilot_badge"
	item_state = "pilot_badge"
	above_suit = TRUE

/obj/item/clothing/accessory/medal/vulpix_pilot_badge/attack_self(mob/user)
	if(Adjacent(user))
		user.visible_message("<span class='notice'>[user] shows you: [icon2html(src, viewers(user))] [src.name].</span>", \
					"<span class='notice'>You show \the [src.name].</span>")
		add_fingerprint(user)
	user.showoff_bubble(src)

/obj/item/storage/box/wypmcbox
	name = "Arctic PMC kit"
	desc = "Военный ящик с полным комплектом снаряжения ЧВК Arctic."
	icon_state = "ammobox"

/obj/item/storage/box/wypmcbox/PopulateContents()
	new /obj/item/modkit/wypmchelmet(src)
	new /obj/item/modkit/wypmcjacket(src)
	new /obj/item/modkit/wypmcberet(src)

////////////////////////

/obj/item/clothing/neck/tie/sawwr_coat
	name = "Dark Amber"
	desc = "Практичный плащ, выполненный в глубоких черных тонах с янтарно-золотыми акцентами, выглядит строгим, но несколько неуклюжим. Необычное сочетание деталей создает впечатление предмета одежды, собранного для удобства, а не для красоты."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	icon_state = "sawwr_coat"
	item_state = "sawwr_coat"

////////////////////////

/obj/item/clothing/ears/earring/silver_cuffs
	name = "Silver Cuffs"
	desc = "Серебряные серёжки, сделанные из мягкого дорогого металла, который красиво поблёскивает на свету. Они часто предназначены для подарка в знак признания в любви и предложения лапы и сердца."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	icon_state = "silver_cuffs"
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/ears.dmi'
	alternate_worn_layer = ABOVE_BODY_FRONT_LAYER
	always_reskinnable = TRUE
	unique_reskin = list(
		"Alt" = list(
			RESKIN_ICON_STATE = "silver_cuffs_alt",
		),
		"Normal" = list(
			RESKIN_ICON_STATE = "silver_cuffs",
		),
	)

/obj/item/clothing/ears/earring/silver_cuffs/build_worn_icon(default_layer = 0, default_icon_file = null, isinhands = FALSE, femaleuniform = NO_FEMALE_UNIFORM, override_state, style_flags = NONE, use_mob_overlay_icon = TRUE, alpha_mask)
	// Ушные слоты по умолчанию используют общий атлас вместо иконки предмета.
	use_mob_overlay_icon = TRUE
	return ..()

////////////////////////////

/obj/item/storage/box/husky_kit
	name = "Husky gift"
	desc = "Husky outfit set! Perfect for the New Year holidays or for surviving in an icy wasteland!"
	icon = 'modular_bluemoon/fluffs/icons/obj/accessories.dmi'
	icon_state = "husky_box"

/obj/item/storage/box/husky_kit/PopulateContents()
	new /obj/item/clothing/shoes/jackboots/toeless/husky_boots(src)
	new /obj/item/clothing/neck/cloak/husky_cloak(src)
	new /obj/item/clothing/head/donator/bm/husky_hat(src)
	new /obj/item/clothing/mask/gas/syndicate/husky_mask(src)

/obj/item/clothing/ears/earring/melatonin
	name = "Silver’s Steel Hoop Earrings"
	desc = "Два небольших стальных кольца с тусклым металлическим блеском. Ничего особенного — просто украшение, которое неплохо смотрится даже на волчьих ушах."
	icon_state = "melatonin_earring"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'

/obj/item/clothing/ears/earring/melatonin/build_worn_icon(default_layer = 0, default_icon_file = null, isinhands = FALSE, femaleuniform = NO_FEMALE_UNIFORM, override_state, style_flags = NONE, use_mob_overlay_icon = TRUE, alpha_mask)
	// Ушные слоты по умолчанию используют общий атлас вместо иконки предмета.
	use_mob_overlay_icon = TRUE
	return ..()

/obj/item/clothing/wrists/clockwork_watch/melatonin
	name = "RCM Officer's Mechanical Watch"
	desc = "Строгие механические часы с чёрным циферблатом и кожаным ремешком. Положены офицерам Ревашольской Гражданской Милиции, начиная с лейтенантского звания. Их механизм исправен, хотя корпус уже успел повидать немало служебных будней. Время идёт, город стоит на месте. По крайней мере, так говорят те, кому ещё есть куда спешить."
	gender = MALE
	icon_state = "melatonin_clocks"
	item_state = "melatonin_clocks"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'

/obj/item/clothing/neck/tie/special_coat
	name = "Special Coat"
	desc = "Тёмное пальто, выполненное из дорогого и приятного на ощупь материала, к которому хочется прикасаться вновь и вновь. Глядя на него, невозможно представить, что его можно носить иначе как внакидку. На левом рукаве красуется белая повязка с причудливой красной эмблемой и надписью «Aliis inserviendo consumor». От этикетки «sawr & hart» исходит тонкий аромат мандарина, вишни и чего-то ещё — тёплого и знакомого лишь владельцам этой вещи."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	icon_state = "special_coat"
	item_state = "special_coat"
	unique_reskin = list(
		"Normal" = list("icon_state" = "special_coat", "item_state" = "special_coat"),
		"Fluffy" = list("icon_state" = "fluffy_special_coat", "item_state" = "fluffy_special_coat"),
		"Fluffy White" = list("icon_state" = "fluffywhite_special_coat", "item_state" = "fluffywhite_special_coat"),
		"Ass" = list("icon_state" = "special_coat_ass", "item_state" = "special_coat_ass"),
		"Fluffy Ass" = list("icon_state" = "fluffy_special_coat_ass", "item_state" = "fluffy_special_coat_ass"),
		"Raven" = list("icon_state" = "raven_special_coat", "item_state" = "raven_special_coat"),
		"Fluffy Raven" = list("icon_state" = "fluffy_raven_special_coat", "item_state" = "fluffy_raven_special_coat"),
		"Houston" = list("icon_state" = "houston_special_coat", "item_state" = "houston_special_coat"),
		"Fluffy Houston" = list("icon_state" = "fluffy_houston_special_coat", "item_state" = "fluffy_houston_special_coat"),
	)

/obj/item/modkit/tan_webbing
	name = "Tan webbing"
	desc = "Набор для перекраски разгрузки или военного пояса в песочный цвет."
	fromitem = list(
		/obj/item/storage/belt/security/webbing,
		/obj/item/storage/belt/military
	)

/obj/item/modkit/tan_webbing/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	if(istype(target, /obj/item/storage/belt/military))
		product = /obj/item/storage/belt/military/tan_webbing
	else
		product = /obj/item/storage/belt/security/webbing/tan_webbing
	return ..()

/obj/item/storage/belt/security/webbing/tan_webbing
	name = "Tan webbing"
	desc = "Обычная разгрузка песочного цвета."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	icon_state = "tan_webbing"
	item_state = "tan_webbing"

/obj/item/storage/belt/military/tan_webbing
	name = "Tan webbing"
	desc = "Обычный военный пояс песочного цвета."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/accessories.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/accessories.dmi'
	icon_state = "tan_webbing"
	item_state = "tan_webbing"
