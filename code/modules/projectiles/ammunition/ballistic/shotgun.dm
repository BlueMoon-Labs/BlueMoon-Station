// Shotgun

/obj/item/ammo_casing/shotgun
	name = "shotgun slug"
	desc = "Свинцовая пуля 12 калибра."
	icon_state = "blshell"
	caliber = "shotgun"
	projectile_type = /obj/item/projectile/bullet/shotgun_slug
	custom_materials = list(/datum/material/iron=4000)
	can_be_printed = FALSE

/obj/item/ammo_casing/shotgun/executioner
	name = "executioner slug"
	desc = "Свинцовая пуля 12-го калибра, предназначенная для уничтожения плоти при ударе."
	icon_state = "stunshell"
	projectile_type = /obj/item/projectile/bullet/shotgun_slug/executioner

/obj/item/ammo_casing/shotgun/pulverizer
	name = "pulverizer slug"
	desc = "Свинцовая пуля 12-го калибра, предназначенная для разрушения костей при ударе."
	icon_state = "stunshell"
	projectile_type = /obj/item/projectile/bullet/shotgun_slug/pulverizer

/obj/item/ammo_casing/shotgun/beanbag
	name = "beanbag slug"
	desc = "Слабая пуля-погремушка для борьбы с беспорядками."
	icon_state = "bshell"
	projectile_type = /obj/item/projectile/bullet/shotgun_beanbag
	harmful = FALSE
	custom_materials = list(/datum/material/iron=250)

/obj/item/ammo_casing/shotgun/incendiary
	name = "incendiary slug"
	desc = "Пуля для дробовика с зажигательным покрытием."
	icon_state = "ishell"
	projectile_type = /obj/item/projectile/bullet/incendiary/shotgun

/obj/item/ammo_casing/shotgun/dragonsbreath
	name = "dragonsbreath shell"
	desc = "Патрон для дробовика, стреляющий зажигательными дробями."
	icon_state = "ishell2"
	projectile_type = /obj/item/projectile/bullet/incendiary/shotgun/dragonsbreath
	pellets = 4
	variance = 35

/obj/item/ammo_casing/shotgun/stunslug
	name = "taser slug"
	desc = "Потрясающая пуля-тазер."
	icon_state = "stunshell"
	projectile_type = /obj/item/projectile/bullet/shotgun_stunslug
	harmful = FALSE
	custom_materials = list(/datum/material/iron=250)

/obj/item/ammo_casing/shotgun/meteorslug
	name = "meteorslug shell"
	desc = "Патрон для дробовика, оснащенный технологией CMC, который при выстреле выпускает массивную пулю."
	icon_state = "mshell"
	projectile_type = /obj/item/projectile/bullet/shotgun_meteorslug

/obj/item/ammo_casing/shotgun/pulseslug
	name = "pulse slug"
	desc = "Хрупкое устройство, которое можно зарядить в дробовик. Праймер действует как кнопка, которая запускает средство усиления и производит мощный заряд \
	энергии. Хотя нагрев и расход энергии делают его одноразовым, оно позволяет поражать цели, с которыми баллистические боеприпасы \
	столкнулись бы с трудностями."
	icon_state = "pshell"
	projectile_type = /obj/item/projectile/beam/pulse/shotgun

/obj/item/ammo_casing/shotgun/frag12
	name = "FRAG-12 slug"
	desc = "Фугасный пробивной патрон для дробовика 12-го калибра."
	icon_state = "heshell"
	projectile_type = /obj/item/projectile/bullet/shotgun_frag12

/obj/item/ammo_casing/shotgun/buckshot
	name = "buckshot shell"
	desc = "Картеный патрон 12-го калибра."
	icon_state = "gshell"
	projectile_type = /obj/item/projectile/bullet/pellet/shotgun_buckshot
	pellets = 6
	variance = 25

/obj/item/ammo_casing/shotgun/rubbershot
	name = "rubber shot"
	desc = "Гильза для дробовика, наполненная плотно набитыми резиновыми шариками, используется для выведения из строя толпы на расстоянии."
	icon_state = "bshell"
	projectile_type = /obj/item/projectile/bullet/pellet/shotgun_rubbershot
	harmful = FALSE
	pellets = 6
	variance = 25
	custom_materials = list(/datum/material/iron=4000)

/obj/item/ammo_casing/shotgun/improvised
	name = "improvised shell"
	desc = "Чрезвычайно слабый патрон для дробовика с множеством мелких дробинок, состоящих из металлических осколков."
	icon_state = "improvshell"
	projectile_type = /obj/item/projectile/bullet/pellet/shotgun_improvised
	custom_materials = list(/datum/material/iron=250)
	pellets = 10
	variance = 25

/obj/item/ammo_casing/shotgun/ion
	name = "ion shell"
	desc = "Усовершенствованный снаряд для дробовика, в котором используется подпространственный анзибл-кристалл, обеспечивающий эффект, аналогичный стандартной ионной винтовке. \
	Уникальные свойства кристалла разделяют импульс на ряд отдельных более слабых болтов."
	icon_state = "ionshell"
	projectile_type = /obj/item/projectile/ion/weak
	pellets = 4
	variance = 35

/obj/item/ammo_casing/shotgun/laserslug
	name = "scatter laser shell"
	desc = "Усовершенствованный патрон для дробовика, в котором используется микролазер, имитирующий эффекты рассеивающего лазерного оружия в баллистическом корпусе."
	icon_state = "lshell"
	projectile_type = /obj/item/projectile/beam/scatter
	pellets = 6
	variance = 35

/obj/item/ammo_casing/shotgun/techshell
	name = "unloaded technological shell"
	desc = "Высокотехнологичный патрон для дробовика, который можно заряжать материалами для создания уникальных эффектов."
	icon_state = "cshell"
	projectile_type = null

/obj/item/ammo_casing/shotgun/dart
	name = "shotgun dart"
	desc = "Дротик для использования в дробовиках. Можно вводить до 30 единиц любого химиката."
	icon_state = "cshell"
	projectile_type = /obj/item/projectile/bullet/dart
	var/reagent_amount = 30

/obj/item/ammo_casing/shotgun/dart/Initialize(mapload)
	. = ..()
	create_reagents(reagent_amount, OPENCONTAINER)

/obj/item/ammo_casing/shotgun/dart/attackby()
	return

/obj/item/ammo_casing/shotgun/dart/noreact
	name = "cryostasis shotgun dart"
	desc = "Дротик для использования в дробовиках. Использует технологию, аналогичную мензуркам для криостаза, чтобы предотвратить реакцию внутренних реагентов. Можно вводить до 10 единиц любого химиката."
	icon_state = "cnrshell"
	reagent_amount = 10

/obj/item/ammo_casing/shotgun/dart/noreact/Initialize(mapload)
	. = ..()
	reagents.reagents_holder_flags |= NO_REACT

/obj/item/ammo_casing/shotgun/dart/bioterror
	desc = "Дротик из дробовика, наполненный непристойным количеством смертоносных реагентов. Да поможет Бог тому, кого из этого застрелят."
	projectile_type = /obj/item/projectile/bullet/dart/piercing
	reagent_amount = 50

/obj/item/ammo_casing/shotgun/dart/bioterror/Initialize(mapload)
	. = ..()
	reagents.add_reagent(/datum/reagent/toxin/amanitin, 12) //for a nasty surprise after you get shot and somehow escape and don't think to quickly purge, and even shock those who are loaded up on purging agents
	reagents.add_reagent(/datum/reagent/toxin/chloralhydrate, 6)
	reagents.add_reagent(/datum/reagent/toxin/mutetoxin, 6) //;HELPIES OPS IN MAINT
	reagents.add_reagent(/datum/reagent/impedrezene, 6)
	reagents.add_reagent(/datum/reagent/toxin/acid/fluacid, 5) //this and the acid equal about 25ish burn, not counting the minute toxin damage dealt by their metabolism, this makes each dart about as lethal as a stechkin shot in upfront damage
	reagents.add_reagent(/datum/reagent/toxin/acid, 5)
	reagents.add_reagent(/datum/reagent/consumable/frostoil, 10) //tempgun slowdown goes both ways and adds to the burn

/obj/item/ammo_casing/shotgun/incapacitate
	name = "custom incapacitating shot"
	desc = "Гильза для дробовика, наполненная... чем-то. используется для выведения из строя целей."
	icon_state = "bountyshell"
	projectile_type = /obj/item/projectile/bullet/pellet/shotgun_incapacitate
	pellets = 12//double the pellets, but half the stun power of each, which makes this best for just dumping right in someone's face.
	variance = 25
	custom_materials = list(/datum/material/iron=4000)
