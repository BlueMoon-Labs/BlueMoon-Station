/datum/blackmarket_item/syndi/weapon/gatling_laser
	price_min = 0
	price_max = 0
	stock_min = 0
	stock_max = 0
	availability_prob = 0 // Zeroing this out so it can't be used at all
//Standard

/datum/blackmarket_item/weapon/luger
	name = "P-08 Luger"
	desc = "P-08 Luger, модифицированный для стрельбы стандартными 10-мм патронами."
	item = /obj/item/gun/ballistic/automatic/pistol/luger/mag
	price_min = 3000
	price_max = 5000
	stock_min = 1
	stock_max = 8
	availability_prob = 85

/datum/blackmarket_item/weapon/saber
	name = "Old Nanotrasen Saber SMG"
	desc = "Старый прототип пистолета-пулемета. Вышел из употребления, сюда попали старые модели. Редкая находка"
	item = /obj/item/gun/ballistic/automatic/proto
	price_min = 10000
	price_max = 15000
	stock_min = 1
	stock_max = 4
	availability_prob = 60

/datum/blackmarket_item/weapon/sabermag
	name = "Old Nanotrasen Saber magazines"
	desc = "Старые магазины для пистолета-пулемета-прототипа. Магазины найти труднее, чем настоящий пистолет-пулемет."
	item = /obj/item/ammo_box/magazine/smgm9mm
	price_min = 15000
	price_max = 20000
	stock_min = 1
	stock_max = 4
	availability_prob = 55

/datum/blackmarket_item/weapon/miniuzi
	name = "Type U3 Uzi"
	desc = "Легкий пистолет-пулемет с очередями на случай, если вы действительно хотите кого-то убить. Использует патроны калибра 9 мм."
	item = /obj/item/gun/ballistic/automatic/mini_uzi
	price_min = 25000
	price_max = 30000
	stock_min = 1
	stock_max = 4
	availability_prob = 50

/datum/blackmarket_item/weapon/miniuzimag
	name = "Type U3 Uzi magazine"
	desc = "Магазины для Типа У3 Узи"
	item = /obj/item/ammo_box/magazine/uzim9mm
	price_min = 20000
	price_max = 30000
	stock_min = 1
	stock_max = 4
	availability_prob = 50

/datum/blackmarket_item/weapon/ar
	name = "NT-ARG 'Boarder'"
	desc = "Прочная штурмовая винтовка, используемая боевыми силами НаноТрейзен."
	item = /obj/item/gun/ballistic/automatic/ar
	price_min = 35000
	price_max = 45000
	stock_min = 1
	stock_max = 4
	availability_prob = 25

/datum/blackmarket_item/weapon/leveraction
	name = "lever-action rifle"
	desc = "Хотя рычажные механизмы ужасно устарели уже сотни лет, на заявленную потенциальную универсальность .38 Special стоит обратить внимание."
	item = /obj/item/gun/ballistic/shotgun/leveraction
	price_min = 20000
	price_max = 30000
	stock_min = 1
	stock_max = 4
	availability_prob = 70

/datum/blackmarket_item/weapon/brushgun4570
	name = "brush gun (.45-70 GOVT)"
	desc = "В то время как рычажные механизмы ужасно устарели уже сотни лет, проделывание приличного размера отверстия в мишени размером с человека с помощью патрона .45-70 осталось относительно вечным."
	item = /obj/item/gun/ballistic/shotgun/brush
	price_min = 25000
	price_max = 30000
	stock_min = 1
	stock_max = 4
	availability_prob = 50

/datum/blackmarket_item/weapon/armag
	name = "5.56 magazine"
	desc = "Магазины калибра 5.56 для штурмовых винтовок."
	item = /obj/item/ammo_box/magazine/m556
	price_min = 25000
	price_max = 45000
	stock_min = 2
	stock_max = 12
	availability_prob = 25

/datum/blackmarket_item/weapon/oldshotgun
	name = "Pump action shotgun'"
	desc = "Традиционное ружьё с деревянными ложей и цевьём и подствольным магазином на четыре патрона."
	item = /obj/item/gun/ballistic/shotgun
	price_min = 30000
	price_max = 40000
	stock_min = 1
	stock_max = 4
	availability_prob = 60

// Sydi items

//pistols

/datum/blackmarket_item/syndi/weapon/stechkin
	name = "Stechkin Pistol"
	desc = "Небольшой, легко скрываемый пистолет калибра 10 мм. Имеет ствол с резьбой для глушителей."
	item = /obj/item/storage/box/syndie_kit/pistol
	price_min = 20000
	price_max = 40000
	stock_min = 1
	stock_max = 8
	availability_prob = 95

/datum/blackmarket_item/syndi/weapon/modular
	name = "Modular Pistol"
	desc = "Небольшой, легко скрываемый пистолет калибра 10 мм. Имеет ствол с резьбой для глушителей."
	item = /obj/item/gun/ballistic/automatic/pistol/modular
	price_min = 21050
	price_max = 41050
	stock_min = 1
	stock_max = 8
	availability_prob = 85

/datum/blackmarket_item/syndi/weapon/c10mmmags
	name = "10mm Pistol Mags"
	desc = "Запасные магазины для 10-мм пистолетов, таких как Пистолет Стечкина и Модульный пистолет, оружие продается отдельно."
	item = /obj/item/ammo_box/magazine/m10mm
	price_min = 12500
	price_max = 15000
	stock_min = 5
	stock_max = 15
	availability_prob = 95

/datum/blackmarket_item/syndi/weapon/deagle
	name = "Desert Eagle (.50AE)"
	desc = "Прочный пистолет калибра 50 АЭ."
	item = /obj/item/gun/ballistic/automatic/pistol/deagle
	price_min = 30000
	price_max = 50000
	stock_min = 1
	stock_max = 5
	availability_prob = 30

/datum/blackmarket_item/syndi/weapon/deaglemags
	name = "Desert Eagle Magazine (50AE)"
	desc = "Магазин для Desert Eagle (50AE)."
	item = /obj/item/ammo_box/magazine/m50
	price_min = 25000
	price_max = 40000
	stock_min = 2
	stock_max = 10
	availability_prob = 30

/datum/blackmarket_item/syndi/weapon/aps
	name = "Stechkin APS pistol"
	desc = "Оригинальная русская версия широко распространенного пистолета Синдиката. Использует патроны калибра 9 мм. Имеет ствол с резьбой для глушителей."
	item = /obj/item/gun/ballistic/automatic/pistol/APS
	price_min = 25000
	price_max = 45000
	stock_min = 1
	stock_max = 5
	availability_prob = 75

/datum/blackmarket_item/syndi/weapon/apsmags
	name = "Stechkin APS magazine"
	desc = "Магазины для АПС на 15 патронов калибра 9 мм."
	item = /obj/item/ammo_box/magazine/pistolm9mm
	price_min = 15000
	price_max = 35000
	stock_min = 2
	stock_max = 10
	availability_prob = 80

/datum/blackmarket_item/syndi/weapon/deagle2
	name = "Desert Eagle (.357)"
	desc = "Прочный пистолет калибра .357."
	item = /obj/item/gun/ballistic/automatic/pistol/deagle2
	price_min = 30000
	price_max = 40000
	stock_min = 2
	stock_max = 10
	availability_prob = 40

/datum/blackmarket_item/syndi/weapon/deagle2mags
	name = "Desert Eagle Magazine (.357)"
	desc = "Магазин для Desert Eagle (357)."
	item = /obj/item/ammo_box/magazine/m357
	price_min = 25000
	price_max = 35000
	stock_min = 2
	stock_max = 10
	availability_prob = 40

//Revolvers

/datum/blackmarket_item/syndi/weapon/mateba
	name = "Unica 6 auto-revolver"
	desc = "Мощный ретро-авторевольвер, обычно используемый офицерами армии Новороссии. Использует патроны .357."
	item = /obj/item/gun/ballistic/revolver/mateba
	price_min = 25000
	price_max = 35000
	stock_min = 2
	stock_max = 10
	availability_prob = 35

/datum/blackmarket_item/weapon/golden
	name = "Golden revolver"
	desc = "Это не игра, никогда не было никакого шоу, И я с радостью пристрелю самую пожилую женщину, которую ты знаешь. Использует патроны .357."
	item = /obj/item/gun/ballistic/revolver/golden
	price_min = 30000
	price_max = 40000
	stock_min = 2
	stock_max = 10
	availability_prob = 35

//SMGs

/datum/blackmarket_item/syndi/weapon/c20r
	name = "Scarborough Arms C-20r SMG"
	desc = "Пистолет-пулемёт калибра .45 компоновки булл-пап, стреляющий очередями по два выстрела."
	item = /obj/item/gun/ballistic/automatic/c20r/unrestricted
	price_min = 40000
	price_max = 60000
	stock_min = 1
	stock_max = 4
	availability_prob = 60

/datum/blackmarket_item/syndi/weapon/c20rmag
	name = "C-20r magazines"
	desc = "Магазины для C-20r"
	item = /obj/item/ammo_box/magazine/smgm45
	price_min = 20000
	price_max = 30000
	stock_min = 2
	stock_max = 4
	availability_prob = 60

/datum/blackmarket_item/syndi/weapon/tommygun
	name = "Tommy gun"
	desc = "Клон классического пистолета-пулемета Auto Ordnance Thompson."
	item = /obj/item/gun/ballistic/automatic/tommygun
	price_min = 40000
	price_max = 60000
	stock_min = 1
	stock_max = 6
	availability_prob = 25

/datum/blackmarket_item/syndi/weapon/tommygunmag
	name = "Tommy gun drum magazine"
	desc = "Барабанные магазины для пистолета-пулемёта Томпсона."
	item = /obj/item/ammo_box/magazine/tommygunm45
	price_min = 27500
	price_max = 37500
	stock_min = 2
	stock_max = 6
	availability_prob = 25

/datum/blackmarket_item/syndi/weapon/tommygunmag30
	name = "Tommy gun stick magazine"
	desc = "Коробчатые магазины для пистолета-пулемёта Томпсона."
	item = /obj/item/ammo_box/magazine/tommygunm45/r30
	price_min = 20250
	price_max = 30250
	stock_min = 2
	stock_max = 6
	availability_prob = 25

/datum/blackmarket_item/syndi/weapon/smg22
	name = "Old FTU SMG"
	desc = "Левая рука Свободного торгового объединения."
	item = /obj/item/gun/ballistic/automatic/smg22
	price_min = 35000
	price_max = 45000
	stock_min = 1
	stock_max = 2
	availability_prob = 60

/datum/blackmarket_item/syndi/weapon/smg22mag
	name = "Old FTU SMG drum magazine"
	desc = "Магазины для пистолета-пулемёта Свободного торгового объединения."
	item = /obj/item/ammo_box/magazine/smg22
	price_min = 15000
	price_max = 20000
	stock_min = 2
	stock_max = 4
	availability_prob = 60

//rifles

/datum/blackmarket_item/syndi/weapon/garand
	name = "Old Mars Service Rifle"
	desc = "Марсианская копия величайшего боевого орудия, когда-либо изобретенного"
	item = /obj/item/gun/ballistic/automatic/m1garand
	price_min = 40000
	price_max = 50000
	stock_min = 1
	stock_max = 5
	availability_prob = 55

/datum/blackmarket_item/syndi/weapon/garandmag
	name = "Old Mars Enbloc clip"
	desc = "Обойма Enbloc для винтовки Mars Service"
	item = /obj/item/ammo_box/magazine/garand
	price_min = 20000
	price_max = 30000
	stock_min = 2
	stock_max = 10
	availability_prob = 55

/datum/blackmarket_item/weapon/m90 //Shares mags with the NT-ARG
	name = "M-90gl Carbine"
	desc = "Карабин калибра 5,56 с верхней подачей патронов, стреляющий очередями по три выстрела и обозначаемый M-90gl. Оснащён подствольным гранатомётом, на который можно переключаться."
	item = /obj/item/gun/ballistic/automatic/m90
	price_min = 50000
	price_max = 65000
	stock_min = 1
	stock_max = 4
	availability_prob = 40

/datum/blackmarket_item/weapon/fal
	name = "Old FTU Rifle"
	desc = "Правая рука Свободного торгового объединения. "
	item = /obj/item/gun/ballistic/automatic/fal
	price_min = 65000
	price_max = 70000
	stock_min = 1
	stock_max = 5
	availability_prob = 50

/datum/blackmarket_item/weapon/falmag1
	name = "Old FTU Rifle 20 round magazine"
	desc = "Магазин на 20 патронов для винтовки ФТУ."
	item = /obj/item/ammo_box/magazine/fal
	price_min = 30000
	price_max = 40000
	stock_min = 2
	stock_max = 10
	availability_prob = 40

/datum/blackmarket_item/weapon/falmag2
	name = "Old FTU Rifle 10 round magazine"
	desc = "Магазин на 10 патронов к винтовке ФТУ."
	item = /obj/item/ammo_box/magazine/fal/r10
	price_min = 25000
	price_max = 35000
	stock_min = 2
	stock_max = 10
	availability_prob = 50

//shotguns

// /datum/blackmarket_item/weapon/cycler //Commiting out till I can fix
//	name = "cycler shotgun"
//	desc = "An advanced shotgun with two separate magazine tubes, allowing you to quickly toggle between ammo types."
//	item = /obj/item/gun/ballistic/shotgun/automatic/dual_tube
//	price_min = 800000
//	price_max = 900000
//	stock_min = 1
//	stock_max = 3
//	availability_prob = 35


/datum/blackmarket_item/syndi/weapon/bulldog
	name = "bulldog shotgun"
	desc = "Полуавтоматическое ружье с магазинным питанием для боя в узких коридорах, прозванное абордажными группами «Бульдогом». Совместимо только со специализированными барабанными магазинами на 8 патронов."
	item = /obj/item/gun/ballistic/automatic/shotgun/bulldog/unrestricted
	price_min = 855000
	price_max = 955000
	stock_min = 1
	stock_max = 5
	availability_prob = 50

/datum/blackmarket_item/syndi/weapon/bulldogmag
	name = "bulldog shotgun drum mags"
	desc = "Барабанный магазин на 8 патронов для ружья Bulldog."
	item = /obj/item/ammo_box/magazine/m12g
	price_min = 700000
	price_max = 800000
	stock_min = 1
	stock_max = 50
	availability_prob = 50

//Heavy weapons

/datum/blackmarket_item/syndi/weapon/l6saw
	name = "L6 SAW"
	desc = "Сильно модифицированный ручной пулемет калибра 1,95x129 мм, получивший обозначение L6 SAW. На ствольной коробке под обозначением выгравировано «Aussec Armoury - 2531»."
	item = /obj/item/gun/ballistic/automatic/l6_saw/unrestricted
	price_min = 900000
	price_max = 1000000
	stock_min = 1
	stock_max = 3
	availability_prob = 20

/datum/blackmarket_item/syndi/weapon/l6sawmag
	name = "L6 belts"
	desc = "Лента на 50 патронов 1,95х129мм для L6 SAW."
	item = /obj/item/ammo_casing/mm712x82
	price_min = 450000
	price_max = 650000
	stock_min = 1
	stock_max = 3
	availability_prob = 20

/datum/blackmarket_item/syndi/weapon/pml9
	name = "PML-9"
	desc = "Многоразовый реактивный гранатомет. Рядом со стволом написано \"НТ в той стороне\" и нарисована стрелка."
	item = /obj/item/gun/ballistic/rocketlauncher/unrestricted
	price_min = 1000000
	price_max = 1500000
	stock_min = 1
	stock_max = 3
	availability_prob = 30

/datum/blackmarket_item/syndi/weapon/pml9rocket
	name = "PM-9HE 84mm rocket"
	desc = "84-мм осколочно-фугасная ракета. Стреляйте в людей и молитесь."
	item = /obj/item/ammo_casing/caseless/rocket
	price_min = 1500000
	price_max = 2000000
	stock_min = 1
	stock_max = 10
	availability_prob = 30
