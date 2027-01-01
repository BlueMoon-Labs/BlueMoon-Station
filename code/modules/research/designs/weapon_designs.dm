///////////////////////////////
///////Weapons & Ammo//////////
///////////////////////////////

//////////////
//Ammo Boxes//
//////////////

/datum/design/c38/sec
	id = "sec_38"
	build_type = PROTOLATHE
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/c38/sec/lethal
	name = "Speed Loader (.38)"
	id = "sec_38lethal"
	build_path = /obj/item/ammo_box/c38/lethal
	min_security_level = SEC_LEVEL_AMBER

/datum/design/c38_trac
	name = "Speed Loader (.38 TRAC)"
	desc = "Предназначен для быстрой перезарядки револьверов. Пули TRAC встраивают в тело цели следящий имплант."
	id = "c38_trac"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 20000, /datum/material/silver = 5000, /datum/material/gold = 1000)
	build_path = /obj/item/ammo_box/c38/trac
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/c38_hotshot
	name = "Speed Loader (.38 Hot Shot)"
	desc = "Предназначен для быстрой перезарядки револьверов. Пули Hot Shot содержат зажигательный заряд."
	id = "c38_hotshot"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 20000, /datum/material/plasma = 5000)
	build_path = /obj/item/ammo_box/c38/hotshot
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

/datum/design/c38_iceblox
	name = "Speed Loader (.38 Iceblox)"
	desc = "Предназначен для быстрой перезарядки револьверов. Пули Iceblox содержат криогенный заряд."
	id = "c38_iceblox"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 20000, /datum/material/plasma = 5000)
	build_path = /obj/item/ammo_box/c38/iceblox
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

//////////////////
//Mag-Rifle Mags//
//////////////////

/datum/design/mag_magrifle
	name = "Magrifle Magazine (Lethal)"
	desc = "Магазин на 24 патрона для Magrifle."
	id = "mag_magrifle"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 8000, /datum/material/silver = 1000)
	build_path = /obj/item/ammo_box/magazine/mmag/lethal
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER

/datum/design/mag_magrifle/nl
	name = "Magrifle Magazine (Non-Lethal)"
	desc = "Магазин на 24 нелетальных патрона для Magrifle."
	id = "mag_magrifle_nl"
	materials = list(/datum/material/iron = 6000, /datum/material/silver = 500, /datum/material/titanium = 500)
	build_path = /obj/item/ammo_box/magazine/mmag
	min_security_level = SEC_LEVEL_BLUE

/datum/design/mag_magpistol
	name = "Magpistol Magazine"
	desc = "Магазин на 14 патронов для магпистолета."
	id = "mag_magpistol"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 4000, /datum/material/silver = 500)
	build_path = /obj/item/ammo_box/magazine/mmag/small/lethal
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER

/datum/design/mag_magpistol/nl
	name = "Magpistol Magazine (Non-Lethal)"
	desc = "Магазин на 14 нелетальных патронов для магпистолета."
	id = "mag_magpistol_nl"
	materials = list(/datum/material/iron = 3000, /datum/material/silver = 250, /datum/material/titanium = 250)
	build_path = /obj/item/ammo_box/magazine/mmag/small
	min_security_level = SEC_LEVEL_BLUE

//////////////
//WT550 Mags//
//////////////

/datum/design/mag_oldsmg
	name = "WT-550 Semi-Auto SMG Magazine (4.6x30mm)"
	desc = "Магазин на 32 патрона для устаревшего полуавтоматического пистолета-пулемёта службы безопасности WT-550."
	id = "mag_oldsmg"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 4000)
	build_path = /obj/item/ammo_box/magazine/wt550m9
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER

/datum/design/mag_oldsmg/ap_mag
	name = "WT-550 Semi-Auto SMG Armour Piercing Magazine (4.6x30mm AP)"
	desc = "Магазин на 32 бронебойных патрона для устаревшего полуавтоматического пистолета-пулемёта службы безопасности WT-550."
	id = "mag_oldsmg_ap"
	materials = list(/datum/material/iron = 6000, /datum/material/silver = 600)
	build_path = /obj/item/ammo_box/magazine/wt550m9/wtap
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

/datum/design/mag_oldsmg/ic_mag
	name = "WT-550 Semi-Auto SMG Incendiary Magazine (4.6x30mm IC)"
	desc = "Магазин на 32 бронебойных патрона для устаревшего полуавтоматического пистолета-пулемёта службы безопасности WT-550."
	id = "mag_oldsmg_ic"
	materials = list(/datum/material/iron = 6000, /datum/material/silver = 600, /datum/material/glass = 1000)
	build_path = /obj/item/ammo_box/magazine/wt550m9/wtic
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

/datum/design/mag_oldsmg/tx_mag
	name = "WT-550 Semi-Auto SMG Uranium Magazine (4.6x30mm TX)"
	desc = "Магазин на 32 патрона с пулями с урановыми наконечниками для устаревшего полуавтоматического пистолета-пулемёта службы безопасности WT-550."
	id = "mag_oldsmg_tx"
	materials = list(/datum/material/iron = 6000, /datum/material/silver = 600, /datum/material/uranium = 2000)
	build_path = /obj/item/ammo_box/magazine/wt550m9/wttx
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

/datum/design/mag_oldsmg/rubber_mag
	name = "WT-550 Semi-Auto SMG rubberbullets Magazine (4.6x30mm rubber)"
	desc = "Магазин на 32 патрона с резиновыми пулями для устаревшего полуавтоматического пистолета-пулемёта службы безопасности WT-550."
	id = "mag_oldsmg_rubber"
	materials = list(/datum/material/iron = 6000)
	build_path = /obj/item/ammo_box/magazine/wt550m9/wtrubber
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

//////////////
//Ammo Shells/
//////////////

/datum/design/shell_clip
	name = "stripper clip (shotgun shells)"
	id = "sec_shellclip"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 15000)
	build_path = /obj/item/ammo_box/shotgun
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/beanbag_slug/sec
	id = "sec_beanbag"
	build_type = PROTOLATHE
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_GREEN //SEC_LEVEL_BLUE - Этот снаряд напечатать в не взломанном автолате можно

/datum/design/rubbershot/sec
	id = "sec_rshot"
	build_type = PROTOLATHE
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_GREEN //SEC_LEVEL_AMBER - Вы реально на приколе резину в ембер сувать ?

/datum/design/shotgun_slug/sec
	id = "sec_slug"
	build_type = PROTOLATHE
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED -Этот снаряд напечатать в взломанном автолате можно и не ждать кода, как и другие патроны :/

/datum/design/buckshot_shell/sec
	id = "sec_bshot"
	build_type = PROTOLATHE
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE //SEC_LEVEL_AMBER - Взломанный Автолат не требует кода чтобы печатать дробь.

/datum/design/shotgun_dart/sec
	id = "sec_dart"
	build_type = PROTOLATHE
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE //SEC_LEVEL_RED - ( ͡° ͜ʖ ͡°)

/datum/design/incendiary_slug/sec
	id = "sec_islug"
	build_type = PROTOLATHE
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

/datum/design/stunshell
	name = "Stun Shell"
	desc = "Оглушающий патрон для дробовика."
	id = "stunshell"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 200)
	build_path = /obj/item/ammo_casing/shotgun/stunslug
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY //| DEPARTMENTAL_FLAG_SCIENCE
	min_security_level = SEC_LEVEL_GREEN //SEC_LEVEL_BLUE

/datum/design/techshell
	name = "Unloaded Technological Shotshell"
	desc = "Высокотехнологичный патрон для дробовика, который можно заряжать материалами для создания уникальных эффектов."
	id = "techshotshell"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 200)
	build_path = /obj/item/ammo_casing/shotgun/techshell
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE
	min_security_level = SEC_LEVEL_AMBER

/datum/design/cryostatis_shotgun_dart
	name = "Cryostasis Shotgun Dart"
	desc = "Дротик для дробовика, устроенный подобно криостазной мензурке: реагенты внутри не вступают в реакции."
	id = "shotgundartcryostatis"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 3500)
	build_path = /obj/item/ammo_casing/shotgun/dart/noreact
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/flechette
	name = "flechette shell"
	desc = "Патрон для дробовика, снаряжённый небольшими металлическими дротиками. Проделывает множество крошечных отверстий как в плоти, так и в кевларе. Пригодится, чтобы выпустить кому-нибудь кишки наружу."
	id = "flechette_shell"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2000, /datum/material/titanium = 1000)
	build_path = /obj/item/ammo_casing/shotgun/flechette
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE
	min_security_level = SEC_LEVEL_BLUE

/datum/design/frangible
	name = "frangible slug"
	desc = "Маломощный патрон для поражения материальных целей: выбивания шлюзов, разрушения баррикад и сооружений. Неэффективен против людей."
	id = "frangible_slug"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 3000, /datum/material/glass = 1000)
	build_path = /obj/item/ammo_casing/shotgun/frangible
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE
	min_security_level = SEC_LEVEL_BLUE

//////////////
//Firing Pins/
//////////////

/datum/design/pin_testing
	name = "Test-Range Firing Pin"
	desc = "Этот предохранительный ударник позволяет использовать огнестрельное оружие в непосредственной близости от стрельбища."
	id = "pin_testing"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/glass = 300)
	build_path = /obj/item/firing_pin/test_range
	category = list("Firing Pins")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE
	min_security_level = SEC_LEVEL_GREEN

/datum/design/pin_mindshield
	name = "Mindshield Firing Pin"
	desc = "Ударник службы безопасности, позволяющий стрелять только пользователям с имплантом защиты разума."
	id = "pin_loyalty"
	build_type = PROTOLATHE
	materials = list(/datum/material/silver = 600, /datum/material/diamond = 600, /datum/material/uranium = 200)
	build_path = /obj/item/firing_pin/implant/mindshield
	category = list("Firing Pins")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/pin_explorer
	name = "Outback Firing Pin"
	desc = "С этим ударником можно стрелять только вне станции, честное слово, приятель!"
	id = "pin_explorer"
	build_type = PROTOLATHE
	materials = list(/datum/material/silver = 1000, /datum/material/gold = 1000, /datum/material/iron = 500)
	build_path = /obj/item/firing_pin/explorer
	category = list("Firing Pins")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_GREEN //SEC_LEVEL_BLUE - Зачем ставить лок на пин что не работает на станции ?

//////////////
//Guns////////
//////////////

/datum/design/lasercarbine
	name = "Laser Carbine"
	desc = "Усиленная версия стандартного лазерного пистолета."
	id = "lasercarbine"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 15000, /datum/material/glass = 10000, /datum/material/gold = 2500, /datum/material/silver = 2500)
	build_path = /obj/item/storage/lockbox/weapon
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

/obj/item/storage/lockbox/weapon
	name = "Lockbox with Laser Carbine"
	req_access = list(ACCESS_ARMORY)

/obj/item/storage/lockbox/weapon/PopulateContents()
	new /obj/item/gun/energy/laser/carbine/nopin(src)

/datum/design/stunrevolver
	name = "Tesla Revolver"
	desc = "Высокотехнологичный револьвер со встроенными многоразовыми электрошоковыми патронами во вращающемся барабане. Патроны можно заряжать в обычных зарядных устройствах."
	id = "stunrevolver"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 10000, /datum/material/glass = 10000, /datum/material/silver = 10000)
	build_path = /obj/item/storage/lockbox/weapon/tesla_revolver
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

/obj/item/storage/lockbox/weapon/tesla_revolver
	name = "Lockbox with Tesla Revolver"

/obj/item/storage/lockbox/weapon/tesla_revolver/PopulateContents()
	new /obj/item/gun/energy/tesla_revolver(src)

/datum/design/nuclear_gun
	name = "Advanced Energy Gun"
	desc = "Энергетическая пушка с экспериментальным миниатюрным реактором."
	id = "nuclear_gun"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 10000, /datum/material/glass = 2000, /datum/material/uranium = 3000, /datum/material/titanium = 1000)
	build_path = /obj/item/storage/lockbox/weapon/nuclear_gun
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

/obj/item/storage/lockbox/weapon/nuclear_gun
	name = "Lockbox with Advanced Energy Gun"

/obj/item/storage/lockbox/weapon/nuclear_gun/PopulateContents()
	new /obj/item/gun/energy/e_gun/nuclear(src)

/datum/design/beamrifle
	name = "Beam Marksman Rifle"
	desc = "Мощная дальнобойная винтовка для поражения техники, стреляющая пучками заряженных частиц и уничтожающая цели."
	id = "beamrifle"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 10000, /datum/material/glass = 5000, /datum/material/diamond = 5000, /datum/material/uranium = 8000, /datum/material/silver = 4500, /datum/material/gold = 5000)
	build_path = /obj/item/storage/lockbox/weapon/beamrifle
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_RED

/obj/item/storage/lockbox/weapon/beamrifle
	name = "Lockbox with Beam Marksman Rifle"

/obj/item/storage/lockbox/weapon/beamrifle/PopulateContents()
	new /obj/item/gun/energy/beam_rifle(src)

/datum/design/decloner
	name = "Decloner"
	desc = "Ваш противник запузырится и превратится в бесформенную кучу жижи."
	id = "decloner"
	build_type = PROTOLATHE
	materials = list(/datum/material/gold = 5000,/datum/material/uranium = 10000)
	reagents_list = list(/datum/reagent/toxin/mutagen = 40)
	build_path = /obj/item/storage/lockbox/weapon/decloner
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_RED

/obj/item/storage/lockbox/weapon/decloner
	name = "Lockbox with Decloner"

/obj/item/storage/lockbox/weapon/decloner/PopulateContents()
	new /obj/item/gun/energy/decloner(src)

/datum/design/rapidsyringe
	name = "Rapid Syringe Gun"
	desc = "Пистолет, стреляющий множеством шприцев."
	id = "rapidsyringe"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 1000)
	build_path = /obj/item/storage/lockbox/weapon/rapidsyringe
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

/obj/item/storage/lockbox/weapon/rapidsyringe
	name = "Lockbox with Rapid Syringe Gun"
	req_access = null
	req_one_access = list(ACCESS_ARMORY, ACCESS_CMO)

/obj/item/storage/lockbox/weapon/rapidsyringe/PopulateContents()
	new /obj/item/gun/syringe/rapidsyringe(src)

/datum/design/temp_gun
	name = "Temperature Gun"
	desc = "Оружие, стреляющее лучевыми зарядами, которые изменяют температуру цели."
	id = "temp_gun"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 500, /datum/material/silver = 3000)
	build_path = /obj/item/storage/lockbox/weapon/temp_gun
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

/obj/item/storage/lockbox/weapon/temp_gun
	name = "Lockbox with Temperature Gun"

/obj/item/storage/lockbox/weapon/temp_gun/PopulateContents()
	new /obj/item/gun/energy/temperature(src)

/datum/design/xray
	name = "X-ray Laser Gun"
	desc = "Не так угрожающе, как звучит"
	id = "xray_laser"
	build_type = PROTOLATHE
	materials = list(/datum/material/gold = 5000, /datum/material/uranium = 4000, /datum/material/iron = 5000, /datum/material/titanium = 2000, /datum/material/bluespace = 2000)
	build_path = /obj/item/storage/lockbox/weapon/xray
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

/obj/item/storage/lockbox/weapon/xray
	name = "Lockbox with X-ray Laser Gun"

/obj/item/storage/lockbox/weapon/xray/PopulateContents()
	new /obj/item/gun/energy/xray(src)

/datum/design/ioncarbine
	name = "Ion Carbine"
	desc = "Как разобрать киборга: версия в виде пушки."
	id = "ioncarbine"
	build_type = PROTOLATHE
	materials = list(/datum/material/silver = 6000, /datum/material/iron = 8000, /datum/material/uranium = 2000)
	build_path = /obj/item/storage/lockbox/weapon/ioncarbine
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED - Банально Ионка может понадобится при обезвреживании антагов с синди теле, киборгов, и прочего что можно ушатать ЭМИ

/obj/item/storage/lockbox/weapon/ioncarbine
	name = "Lockbox with Ion Carbine"

/obj/item/storage/lockbox/weapon/ioncarbine/PopulateContents()
	new /obj/item/gun/energy/ionrifle/carbine(src)

/datum/design/largecrossbow
	name = "Energy Crossbow"
	desc = "Воссозданный методом обратной разработки энергетический арбалет, излюбленное оружие диверсионных групп Синдиката и охотников на карпов."
	id = "largecrossbow"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 1500, /datum/material/uranium = 1500, /datum/material/silver = 1500)
	build_path = /obj/item/storage/lockbox/weapon/largecrossbow
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_RED

/obj/item/storage/lockbox/weapon/largecrossbow
	name = "Lockbox with Energy Crossbow"

/obj/item/storage/lockbox/weapon/largecrossbow/PopulateContents()
	new /obj/item/gun/energy/kinetic_accelerator/crossbow/large(src)

/datum/design/magpistol
	name = "Magpistol"
	desc = "Оружие, стреляющее ферромагнитными пулями."
	id = "magpistol"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 7500, /datum/material/glass = 1000, /datum/material/uranium = 1000, /datum/material/titanium = 5000, /datum/material/silver = 2000)
	build_path = /obj/item/storage/lockbox/weapon/magpistol
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/obj/item/storage/lockbox/weapon/magpistol
	name = "Lockbox with Magpistol"

/obj/item/storage/lockbox/weapon/magpistol/PopulateContents()
	new /obj/item/gun/ballistic/automatic/magrifle/pistol/nopin(src)

/datum/design/magrifle
	name = "Magrifle"
	desc = "Увеличенная версия магпистолета в виде винтовки."
	id = "magrifle"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 10000, /datum/material/glass = 2000, /datum/material/uranium = 2000, /datum/material/titanium = 10000, /datum/material/silver = 4000, /datum/material/gold = 2000)
	build_path = /obj/item/storage/lockbox/weapon/magrifle
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/obj/item/storage/lockbox/weapon/magrifle
	name = "Lockbox with Magrifle"

/obj/item/storage/lockbox/weapon/magrifle/PopulateContents()
	new /obj/item/gun/ballistic/automatic/magrifle/nopin(src)

/datum/design/wormhole_projector
	name = "Bluespace Wormhole Projector"
	desc = "Проектор, излучающий квантово-связанные блюспейс-лучи высокой плотности."
	id = "wormholeprojector"
	build_type = PROTOLATHE
	materials = list(/datum/material/silver = 2000, /datum/material/iron = 5000, /datum/material/diamond = 2000, /datum/material/bluespace = 3000)
	build_path = /obj/item/gun/energy/wormhole_projector
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/gravitygun
	name = "One-point Bluespace-gravitational Manipulator"
	desc = "Многорежимное устройство, стреляющее точечными блюспейс-гравитационными зарядами, которые локально искажают гравитацию."
	id = "gravitygun"
	build_type = PROTOLATHE
	materials = list(/datum/material/silver = 8000, /datum/material/uranium = 8000, /datum/material/glass = 12000, /datum/material/iron = 12000, /datum/material/diamond = 3000, /datum/material/bluespace = 3000)
	build_path = /obj/item/gun/energy/gravity_gun
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

///////////
//Grenades/
///////////

/datum/design/large_grenade
	name = "Large Grenade"
	desc = "Граната, поражающая большую площадь и использующая контейнеры большего размера."
	id = "large_Grenade"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 3000)
	build_path = /obj/item/grenade/chem_grenade/large
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/pyro_grenade
	name = "Pyro Grenade"
	desc = "Усовершенствованная граната, способная самовоспламенять свою смесь."
	id = "pyro_Grenade"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2000, /datum/material/plasma = 500)
	build_path = /obj/item/grenade/chem_grenade/pyro
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/cryo_grenade
	name = "Cryo Grenade"
	desc = "Усовершенствованная граната, быстро охлаждающая свое содержимое при взрыве."
	id = "cryo_Grenade"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2000, /datum/material/silver = 500)
	build_path = /obj/item/grenade/chem_grenade/cryo
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/adv_grenade
	name = "Advanced Release Grenade"
	desc = "Усовершенствованная граната, которую можно взорвать несколько раз. Лучше всего использовать с многократным воспламенителем."
	id = "adv_Grenade"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 3000, /datum/material/glass = 500)
	build_path = /obj/item/grenade/chem_grenade/adv_release
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

///////////
//Shields//
///////////

/datum/design/tele_shield
	name = "Telescopic Riot Shield"
	desc = "Усовершенствованный защитный щит, изготовленный из легких материалов, который складывается для удобства хранения."
	id = "tele_shield"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 4000, /datum/material/glass = 4000, /datum/material/silver = 300, /datum/material/titanium = 200)
	build_path = /obj/item/shield/riot/tele
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/energy_shield
	name = "Energy Resistant Shield"
	desc = "Абляционный щит, предназначенный для остановки энергетических атак, но легко разрушающийся от кинетических ударов."
	id = "laser_shield"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 4000, /datum/material/glass = 1000, /datum/material/plastic = 4000, /datum/material/silver = 800, /datum/material/titanium = 600, /datum/material/plasma = 5000)
	build_path = /obj/item/shield/riot/energy_proof
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/kinetic_shield
	name = "Kinetic Resistant Shield"
	desc = "Усовершенствованный полимерный щит, предназначенный для легкого отражения кинетических атак, но разрушающийся от энергетических атак."
	id = "bullet_shield"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 4000, /datum/material/glass = 1000, /datum/material/silver = 2000, /datum/material/titanium = 1200, /datum/material/plastic = 2500)
	build_path = /obj/item/shield/riot/kinetic_proof
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/katyusha_mag
	name = "Katyusha Drum Magazine"
	desc = "Барабанный магазин патронов для дробовика, подходящий к боевому ружью «Катюша»."
	id = "blueshield_mag"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 6000)
	build_path = /obj/item/ammo_box/magazine/katyusha/empty
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/jaeger_mag
	name = "Jager magazine"
	desc = "Довольно увесистый магазин 12-го калибра на 5 выстрелов."
	id = "jaeger_mag"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 4000)
	build_path = /obj/item/ammo_box/magazine/jager/empty
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/lasercarbine/immolator
	name = "Immolator Laser"
	desc = "Лазерная пушка военного назначения с новыми системами, которые делают лазер более смертоносным."
	id = "immolator"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 25000, /datum/material/glass = 25000, /datum/material/gold = 15000, /datum/material/silver = 14500, /datum/material/diamond = 15000, /datum/material/titanium = 16000)
	build_path = /obj/item/storage/lockbox/weapon/immolator
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_RED

/obj/item/storage/lockbox/weapon/immolator
	name = "Lockbox with Immolator Laser"
	req_access = list(ACCESS_ARMORY)

/obj/item/storage/lockbox/weapon/immolator/PopulateContents()
	new /obj/item/gun/energy/laser/hellgun/immolator/nopin(src)

//////////
//MISC////
//////////

/datum/design/suppressor
	name = "Suppressor"
	desc = "Глушитель, воссозданный методом обратной разработки. Подходит к большинству образцов стрелкового оружия с резьбой на стволе."
	id = "suppressor"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2000, /datum/material/silver = 500)
	build_path = /obj/item/suppressor
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/cleric_mace
	name = "Cleric Mace"
	desc = "Булава, достойная священнослужителя. Эффективна против латных доспехов, но слишком громоздка для чего-либо ещё."
	id = "cleric_mace"
	build_type = AUTOLATHE
	materials = list(MAT_CATEGORY_RIGID = 12000)
	build_path = /obj/item/melee/cleric_mace
	category = list("Imported")

/datum/design/stun_boomerang
	name = "OZtek Boomerang"
	desc = "Использует гравитодинамику обратного потока, чтобы в полёте направить собственное гравитационное поле к метателю и вернуться к нему. Также работает как электрошоковая дубинка."
	id = "stun_boomerang"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 10000, /datum/material/glass = 4000, /datum/material/silver = 10000, /datum/material/gold = 2000)
	build_path = /obj/item/melee/baton/boomerang
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

///////////////
/// MWS-01 ///
/////////////

/datum/design/mws01_battery_mag
	name = "MWS-01 Microbattery Magazine"
	desc = "Магазин-порт аккумуляторов энергоревольвера 'Big Iron'."
	id = "mws01_battery_mag"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 10000, /datum/material/glass = 4000, /datum/material/silver = 4000, /datum/material/gold = 6000)
	build_path = /obj/item/ammo_box/magazine/mws_mag
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/mws01_battery_disabler
	name = "MWS-01 Microbattery: Disabler"
	desc = "Нелетальная обезвреживающая микробатарея энергоревольвера 'Big Iron'."
	id = "mws01_battery_disabler"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 6000, /datum/material/silver = 2000)
	build_path = /obj/item/ammo_casing/mws_batt/stun
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_GREEN

/datum/design/mws01_battery_taser
	name = "MWS-01 Microbattery: Taser"
	desc = "Тазерная микробатарея энергоревольвера 'Big Iron'."
	id = "mws01_battery_taser"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 6000, /datum/material/gold = 5000)
	build_path = /obj/item/ammo_casing/mws_batt/taser
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_GREEN

/datum/design/mws01_battery_lethal
	name = "MWS-01 Microbattery: Lethal"
	desc = "Лазерная микробатарея энергоревольвера 'Big Iron'."
	id = "mws01_battery_lethal"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 8000, /datum/material/gold = 9000, /datum/material/silver = 6000)
	build_path = /obj/item/ammo_casing/mws_batt/lethal
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/mws01_battery_xray
	name = "MWS-01 Microbattery: X-Ray"
	desc = "Рентген-лазерная микробатарея энергоревольвера 'Big Iron'."
	id = "mws01_battery_xray"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 8000, /datum/material/gold = 9000, /datum/material/uranium = 15000)
	build_path = /obj/item/ammo_casing/mws_batt/xray
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER

/datum/design/mws01_battery_ion
	name = "MWS-01 Microbattery: Ion"
	desc = "Ионная микробатарея энергоревольвера 'Big Iron'."
	id = "mws01_battery_ion"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 8000, /datum/material/gold = 5000, /datum/material/titanium = 5000, /datum/material/bluespace = 1000)
	build_path = /obj/item/ammo_casing/mws_batt/ion
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER

// 41 cal ревики сбух
	
/datum/design/cal41_rubber_sp
	name = "Speed Loader (.41 rubber)"
	desc = "Предназначен для быстрой перезарядки револьверов."
	id = "41_rubber_sp"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000)
	build_path = /obj/item/ammo_box/cal41
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_GREEN

/datum/design/cal41_lethal_sp
	name = "Speed Loader (.41 lethal)"
	desc = "Предназначен для быстрой перезарядки револьверов."
	id = "41_lethal_sp"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 10000)
	build_path = /obj/item/ammo_box/cal41/lethal
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/cal41_dumdum
	name = "Speed Loader (.41 dumdum)"
	desc = "Предназначен для быстрой перезарядки револьверов."
	id = "41_dumdum"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 20000, /datum/material/glass = 10000)
	build_path = /obj/item/ammo_box/cal41/dumdum
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER 

/datum/design/cal41_incendiary
	name = "Speed Loader (.41 incendiary)"
	desc = "Предназначен для быстрой перезарядки револьверов."
	id = "41_incendiary"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 20000, /datum/material/glass = 10000, /datum/material/plasma = 10000)
	build_path = /obj/item/ammo_box/cal41/incendiary
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

/datum/design/cal41_magnum
	name = "Speed Loader (.41 magnum)"
	desc = "Предназначен для быстрой перезарядки револьверов."
	id = "41_magnum"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 20000, /datum/material/titanium = 10000, /datum/material/plasma = 10000)
	build_path = /obj/item/ammo_box/cal41/magnum
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_RED

/datum/design/cal41_fmj
	name = "Speed Loader (.41 fmj)"
	desc = "Предназначен для быстрой перезарядки револьверов."
	id = "41_fmj"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 20000, /datum/material/titanium = 10000)
	build_path = /obj/item/ammo_box/cal41/fmj
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

/datum/design/cal41_taser
	name = "Speed Loader (.41 taser)"
	desc = "Предназначен для быстрой перезарядки револьверов."
	id = "41_taser"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2000)
	build_path = /obj/item/ammo_box/cal41/taser
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/cal41_ion
	name = "Speed Loader (.41 ion)"
	desc = "Предназначен для быстрой перезарядки револьверов."
	id = "41_ion"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 20000, /datum/material/plasma = 1000)
	build_path = /obj/item/ammo_box/cal41/ion
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

/datum/design/cal41_ratshot
	name = "Speed Loader (.41 ratshot)"
	desc = "Предназначен для быстрой перезарядки револьверов."
	id = "41_rat"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 20000)
	build_path = /obj/item/ammo_box/cal41/ratshot
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

/datum/design/cal41_ricochet
	name = "Speed Loader (.41 ricochet)"
	desc = "Предназначен для быстрой перезарядки револьверов."
	id = "41_ric"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 20000, /datum/material/titanium = 10000)
	build_path = /obj/item/ammo_box/cal41/ricochet
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER //SEC_LEVEL_RED

//апгрейды 41

/datum/design/cal41_liturgy
	name = "Apostle to Liturgy upgrade kit"
	desc = "Набор деталей для модернизации «Апостола». Применяется только к разряженному оружию."
	id = "liturgy"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 7500, /datum/material/uranium = 2500, /datum/material/plastic = 1500)
	build_path = /obj/item/weaponcrafting/gunkit/liturgy
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/cal41_dies_irae
	name = "Apostle to Dies Irae upgrade kit"
	desc = "Набор деталей для модернизации «Апостола». Применяется только к разряженному оружию."
	id = "dies_irae"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 7500, /datum/material/gold = 1500, /datum/material/titanium = 1000 )
	build_path = /obj/item/weaponcrafting/gunkit/dies_irae
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/cal41_anathema
	name = "Apostle to Anathema upgrade kit"
	desc = "Набор деталей для модернизации «Апостола». Применяется только к разряженному оружию."
	id = "anathema"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 7500, /datum/material/titanium = 1000 )
	build_path = /obj/item/weaponcrafting/gunkit/anathema
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/cal41_Mea_culpa
	name = "Apostle to Mea_culpa upgrade kit"
	desc = "Набор деталей для модернизации «Апостола». Применяется только к разряженному оружию."
	id = "Mea_culpa"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 7500, /datum/material/titanium = 1000 )
	build_path = /obj/item/weaponcrafting/gunkit/Mea_culpa
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/cal41_Misericordia 
	name = "Exorcist to Misericordia  upgrade kit"
	desc = "Набор деталей для модернизации «Апостола». Применяется только к разряженному оружию."
	id = "Misericordia"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 7500, /datum/material/titanium = 1000 )
	build_path = /obj/item/weaponcrafting/gunkit/Misericordia 
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

// 410 cal дробь

/datum/design/exorcist_rubber
	id = "exorcist_rubber"
	name = "410 rubber"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500)
	build_path = /obj/item/ammo_casing/cal410
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_GREEN 

/datum/design/exorcist_lethal
	name = "410 lethal"
	id = "exorcist_lethal"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000)
	build_path = /obj/item/ammo_casing/cal410/lethal
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/exorcist_slug
	name = "410 slug"
	id = "410_slug"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000)
	build_path = /obj/item/ammo_casing/cal410/slug 
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_BLUE

/datum/design/desynchronizer
	name = "Desynchronizer"
	desc = "Устройство, способное десинхронизировать пользователя с пространством и временем."
	id = "desynchronizer"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 500, /datum/material/silver = 1500, /datum/material/bluespace = 1000)
	build_path = /obj/item/desynchronizer
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE
