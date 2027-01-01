/obj/item/storage/backpack/satchel/lfwb
	name = "fabric satchel"
	desc = "Сумка с хлипкой застежкой и разрезами по бокам."
	icon_state = "satchel"
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/backpack.dmi'

/obj/item/storage/belt/medical/aesculapus
	name = "aesculapus medical belt"
	desc = "Может хранить различное медицинское оборудование."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/belt.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/belt.dmi'
	icon_state = "medicalbelt"
	item_state = "medicalbelt"
	content_overlays = FALSE

//InteQ

/obj/item/storage/backpack/security/inteq
	name = "combat backpack"
	desc = "Удобный и стильный рюкзак."
	icon_state = "backpack_inteq"
	item_state = "backpack_inteq"
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/backpack.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/backpack.dmi'

/obj/item/storage/backpack/satchel/inteq
	name = "combat satchel"
	desc = "Сумка выглядит как почтовый мешок и имеет коричнево-желтые вставки."
	icon_state = "satchel_inteq"
	item_state = "satchel_inteq"
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/backpack.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/backpack.dmi'

/obj/item/storage/belt/military/inteq
	name = "combat webbing"
	desc = "Может хранить различные «подозрительные» предметы."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/belt.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/belt.dmi'
	icon_state = "inteq_webbing"
	item_state = "inteq_webbing"
	content_overlays = FALSE

/obj/item/storage/belt/military/inteq/full/PopulateContents()
	new /obj/item/ammo_box/magazine/ak12/ap(src)
	new /obj/item/ammo_box/magazine/ak12/ap(src)
	new /obj/item/ammo_box/magazine/ak12/ap(src)
	new /obj/item/grenade/plastic/x4(src)
	new /obj/item/grenade/clusterbuster(src)
	new /obj/item/grenade/syndieminibomb(src)
	new /obj/item/grenade/syndieminibomb(src)

//Duffels

/obj/item/storage/backpack/duffelbag/syndie/inteq
	name = "Suspicious Looking Duffel Bag"
	desc = "Вместительная сумка-баул для хранения и транспортировки тактического снаряжения. Продуманный объем позволяет легко разместить всю необходимую экипировку, а фирменные литые шевроны ИнтеКью по бокам подчеркивают надежность и стиль изделия."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/backpack.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/backpack.dmi'
	icon_state = "duffel-inteq"
	item_state = "duffel-inteqeammo"
	slowdown = 0
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE

/obj/item/storage/backpack/duffelbag/syndie/inteq/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.silent = TRUE

//Parent ^^^

/obj/item/storage/backpack/duffelbag/syndie/inteq/hitman
	desc = "Большая спортивная сумка для хранения дополнительных вещей. Сзади имеется логотип InteQ."

/obj/item/storage/backpack/duffelbag/syndie/inteq/hitman/PopulateContents()
	new /obj/item/clothing/under/suit/black(src)
	new /obj/item/clothing/accessory/waistcoat(src)
	new /obj/item/clothing/suit/toggle/lawyer/black(src)
	new /obj/item/clothing/shoes/laceup(src)
	new /obj/item/clothing/gloves/color/black(src)
	new /obj/item/clothing/glasses/sunglasses(src)
	new /obj/item/clothing/head/fedora(src)

/obj/item/storage/backpack/duffelbag/syndie/inteq/med
	name = "medical duffel bag"
	desc = "Большая спортивная сумка для хранения дополнительных тактических медикаментов."
	icon_state = "duffel-inteqmed"
	item_state = "duffel-inteqmed"

/obj/item/storage/backpack/duffelbag/syndie/inteq/surgery
	name = "surgery duffel bag"
	desc = "Подозрительно выглядящая спортивная сумка для хирургических инструментов."
	icon_state = "duffel-inteqmed"
	item_state = "duffel-inteqmed"

/obj/item/storage/backpack/duffelbag/syndie/inteq/surgery/PopulateContents()
	new /obj/item/scalpel(src)
	new /obj/item/hemostat(src)
	new /obj/item/retractor(src)
	new /obj/item/circular_saw(src)
	new /obj/item/surgicaldrill(src)
	new /obj/item/cautery(src)
	new /obj/item/bonesetter(src)
	new /obj/item/blood_filter(src)
	new /obj/item/surgical_drapes(src)
	new /obj/item/clothing/suit/straight_jacket(src)
	new /obj/item/clothing/mask/muzzle(src)
	new /obj/item/mmi/syndie(src)
	new /obj/item/implantcase(src)
	new /obj/item/implanter(src)
	new /obj/item/reagent_containers/medspray/sterilizine(src)

/obj/item/storage/backpack/duffelbag/syndie/inteq/surgery_adv
	name = "advanced surgery duffel bag"
	desc = "Большая спортивная сумка для хранения хирургических инструментов. Имеет логотип передовой медицинской технологической фирмы."

/obj/item/storage/backpack/duffelbag/syndie/inteq/surgery_adv/PopulateContents()
	new /obj/item/scalpel/advanced(src)
	new /obj/item/retractor/advanced(src)
	new /obj/item/surgicaldrill/advanced(src)
	new /obj/item/bonesetter(src)
	new /obj/item/blood_filter(src)
	new /obj/item/surgical_drapes(src)
	new /obj/item/clothing/suit/straight_jacket(src)
	new /obj/item/clothing/mask/muzzle(src)
	new /obj/item/mmi/syndie(src)
	new /obj/item/implantcase(src)
	new /obj/item/implanter(src)
	new /obj/item/reagent_containers/medspray/sterilizine(src)

/obj/item/storage/backpack/duffelbag/syndie/inteq/ammo
	name = "ammunition duffel bag"
	desc = "Большая спортивная сумка для хранения дополнительных боеприпасов и расходных материалов для оружия."

/obj/item/storage/backpack/duffelbag/syndie/inteq/shotgun
	desc = "Большая спортивная сумка, до краев набитая барабанными магазинами для дробовика Bulldog."

/obj/item/storage/backpack/duffelbag/syndie/inteq/ammo/shotgun/PopulateContents()
	for(var/i in 1 to 6)
		new /obj/item/ammo_box/magazine/m12g(src)
	new /obj/item/ammo_box/magazine/m12g/stun(src)
	new /obj/item/ammo_box/magazine/m12g/slug(src)
	new /obj/item/ammo_box/magazine/m12g/dragon(src)

/obj/item/storage/backpack/duffelbag/syndie/inteq/ammo/smg
	desc = "Большая спортивная сумка, до краев набитая магазинами C-20r."

/obj/item/storage/backpack/duffelbag/syndie/inteq/ammo/smg/PopulateContents()
	for(var/i in 1 to 9)
		new /obj/item/ammo_box/magazine/smgm45(src)

/obj/item/storage/backpack/duffelbag/syndie/inteq/ammo/hermes
	desc = "Большая спортивная сумка, до краев набитая различными боеприпасами для экзокостюма."

/obj/item/storage/backpack/duffelbag/syndie/inteq/ammo/hermes/PopulateContents()
	new /obj/item/mecha_ammo/incendiary(src)
	new /obj/item/mecha_ammo/incendiary(src)
	new /obj/item/mecha_ammo/incendiary(src)
	new /obj/item/mecha_ammo/flashbang(src)
	new /obj/item/mecha_ammo/flashbang(src)
	new /obj/item/mecha_ammo/flashbang(src)

/obj/item/storage/backpack/duffelbag/syndie/inteq/ammo/ares
	desc = "Большая спортивная сумка, до краев набитая различными боеприпасами для экзокостюма."

/obj/item/storage/backpack/duffelbag/syndie/inteq/ammo/ares/PopulateContents()
	new /obj/item/mecha_ammo/lmg(src)
	new /obj/item/mecha_ammo/lmg(src)
	new /obj/item/mecha_ammo/lmg(src)
	new /obj/item/mecha_ammo/scattershot(src)
	new /obj/item/mecha_ammo/scattershot(src)
	new /obj/item/mecha_ammo/scattershot(src)
	new /obj/item/mecha_ammo/missiles_he(src)
	new /obj/item/mecha_ammo/missiles_he(src)
	new /obj/item/mecha_ammo/missiles_he(src)

/obj/item/storage/backpack/duffelbag/syndie/inteq/c20rbundle
	desc = "Большая спортивная сумка, в которой находится C-20r, несколько магазинов и дешевый на вид глушитель."

/obj/item/storage/backpack/duffelbag/syndie/inteq/c20rbundle/PopulateContents()
	new /obj/item/ammo_box/magazine/smgm45(src)
	new /obj/item/ammo_box/magazine/smgm45(src)
	new /obj/item/gun/ballistic/automatic/c20r(src)
	new /obj/item/suppressor/specialoffer(src)

/obj/item/storage/backpack/duffelbag/syndie/inteq/bulldogbundle
	desc = "Большая спортивная сумка с дробовиком Bulldog, несколькими барабанными магазинами и тепловизионными очками."

/obj/item/storage/backpack/duffelbag/syndie/inteq/bulldogbundle/PopulateContents()
	new /obj/item/ammo_box/magazine/m12g(src)
	new /obj/item/gun/ballistic/automatic/shotgun/bulldog(src)
	new /obj/item/ammo_box/magazine/m12g/stun(src)
	new /obj/item/clothing/glasses/thermal/syndi(src)

/obj/item/storage/backpack/duffelbag/syndie/inteq/med/medicalbundle
	desc = "Большая спортивная сумка, в которой лежат тактическая аптечка, пулемёт Donksoft, огромная коробка дротиков для подавления беспорядков и пара поддельных магнитных ботинок."

/obj/item/storage/backpack/duffelbag/syndie/inteq/med/medicalbundle/PopulateContents()
	new /obj/item/clothing/shoes/magboots/syndie(src)
	new /obj/item/storage/firstaid/tactical/nukeop(src)
	new /obj/item/gun/ballistic/automatic/l6_saw/toy(src)
	new /obj/item/ammo_box/foambox/riot(src)

/obj/item/storage/backpack/duffelbag/syndie/inteq/med/bioterrorbundle
	desc = "Большая спортивная сумка со смертоносными химикатами, ручным химическим распылителем, пенной гранатой «Биотеррор», штурмовой винтовкой Donksoft, коробкой дротиков для подавления беспорядков, дротиковым пистолетом и коробкой шприцев."

/obj/item/storage/backpack/duffelbag/syndie/inteq/med/bioterrorbundle/PopulateContents()
	new /obj/item/reagent_containers/spray/chemsprayer/bioterror(src)
	new /obj/item/storage/box/syndie_kit/chemical(src)
	new /obj/item/gun/syringe/syndicate(src)
	new /obj/item/gun/ballistic/automatic/c20r/toy(src)
	new /obj/item/storage/box/syringes(src)
	new /obj/item/ammo_box/foambox/riot(src)
	new /obj/item/grenade/chem_grenade/bioterrorfoam(src)
	if(prob(5))
		new /obj/item/reagent_containers/food/snacks/pizza/pineapple(src)

/obj/item/storage/backpack/duffelbag/syndie/inteq/c4/PopulateContents()
	for(var/i in 1 to 10)
		new /obj/item/grenade/plastic/c4(src)

/obj/item/storage/backpack/duffelbag/syndie/inteq/x4/PopulateContents()
	for(var/i in 1 to 3)
		new /obj/item/grenade/plastic/x4(src)

/obj/item/storage/backpack/duffelbag/syndie/inteq/firestarter
	desc = "Большая спортивная сумка, в которой находятся новорусский ранцевый зажигательный распылитель, элитный скафандр, автоматический пистолет Стечкина, мини-бомба, патроны и другое снаряжение."

/obj/item/storage/backpack/duffelbag/syndie/inteq/firestarter/PopulateContents()
	new /obj/item/clothing/under/syndicate/soviet(src)
	new /obj/item/watertank/op(src)
	new /obj/item/clothing/suit/space/hardsuit/syndi/elite/inteq(src)
	new /obj/item/gun/ballistic/automatic/pistol/APS(src)
	new /obj/item/ammo_box/magazine/pistolm9mm(src)
	new /obj/item/ammo_box/magazine/pistolm9mm(src)
	new /obj/item/reagent_containers/food/drinks/bottle/vodka/badminka(src)
	new /obj/item/reagent_containers/hypospray/medipen/stimulants(src)
	new /obj/item/grenade/syndieminibomb(src)

/obj/item/storage/backpack/duffelbag/syndie/inteq/shredderbundle
	desc = "Большая спортивная сумка, в которой лежат два CX Shredder, несколько магазинов, элитный скафандр и нагрудная разгрузка."

/obj/item/storage/backpack/duffelbag/syndie/inteq/shredderbundle/PopulateContents()
	new /obj/item/ammo_box/magazine/flechette/shredder(src)
	new /obj/item/ammo_box/magazine/flechette/shredder(src)
	new /obj/item/ammo_box/magazine/flechette/shredder(src)
	new /obj/item/ammo_box/magazine/flechette/shredder(src)
	new /obj/item/gun/ballistic/automatic/flechette/shredder(src)
	new /obj/item/gun/ballistic/automatic/flechette/shredder(src)
	new /obj/item/storage/belt/military(src)
	new /obj/item/clothing/suit/space/hardsuit/syndi/elite/inteq(src)
