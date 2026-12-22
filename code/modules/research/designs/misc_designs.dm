/////////////////////////////////////////
/////////////////HUDs////////////////////
/////////////////////////////////////////

/datum/design/health_hud
	name = "Health Scanner HUD"
	desc = "Проекционный дисплей, который сканирует людей в поле зрения и предоставляет точные данные о состоянии их здоровья."
	id = "health_hud"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/clothing/glasses/hud/health
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/health_hud_night
	name = "Night Vision Health Scanner HUD"
	desc = "Усовершенствованный медицинский проекционный дисплей, позволяющий врачам находить пациентов в полной темноте."
	id = "health_hud_night"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/uranium = 1000, /datum/material/silver = 350)
	build_path = /obj/item/clothing/glasses/hud/health/night
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/security_hud
	name = "Security HUD"
	desc = "Проекционный дисплей, который сканирует людей в поле зрения и предоставляет точные данные об их идентификационном статусе."
	id = "security_hud"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/clothing/glasses/hud/security
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/security_hud_night
	name = "Night Vision Security HUD"
	desc = "Проекционный дисплей, предоставляющий идентификационные данные и обзор в полной темноте."
	id = "security_hud_night"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/uranium = 1000, /datum/material/gold = 350)
	build_path = /obj/item/clothing/glasses/hud/security/night
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/diagnostic_hud
	name = "Diagnostic HUD"
	desc = "HUD, используемый для анализа и определения неисправностей роботизированного оборудования."
	id = "diagnostic_hud"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/clothing/glasses/hud/diagnostic
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/diagnostic_hud_night
	name = "Night Vision Diagnostic HUD"
	desc = "Модернизированная версия диагностического HUD, предназначенная для работы во время сбоя питания."
	id = "diagnostic_hud_night"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/uranium = 1000, /datum/material/plasma = 300)
	build_path = /obj/item/clothing/glasses/hud/diagnostic/night
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/sci_goggles
	name = "Science Goggles"
	desc = "Очки, оснащенные портативным анализатором, способным определить исследовательскую ценность предмета или компонентов машины."
	id = "scigoggles"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/clothing/glasses/science
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/mesons
	name = "Optical Meson Scanners"
	desc = "Используется инженерами и горнодобывающими специалистами для просмотра основных структурных планов и рельефа местности через стены, независимо от условий освещения."
	id = "mesons"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/clothing/glasses/meson
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/engine_goggles
	name = "Engineering Scanner Goggles"
	desc = "Очки, используемые инженерами. Режим мезонного сканера позволяет вам видеть основные структурные схемы и схемы местности через стены, независимо от условий освещения. Режим рентгеновского сканера позволяет видеть объекты под полом, такие как кабели и трубы."
	id = "engine_goggles"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500, /datum/material/plasma = 100)
	build_path = /obj/item/clothing/glasses/meson/engine
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/tray_goggles
	name = "Optical T-Ray Scanners"
	desc = "Используется инженерным персоналом для обнаружения объектов под полом, таких как кабели и трубы."
	id = "tray_goggles"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/clothing/glasses/meson/engine/tray
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/nvgmesons
	name = "Night Vision Optical Meson Scanners"
	desc = "Прототипы мезонных сканеров оснащены дополнительным датчиком, который усиливает спектр видимого света и накладывает его на UHD-дисплей."
	id = "nvgmesons"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/plasma = 350, /datum/material/uranium = 1000)
	build_path = /obj/item/clothing/glasses/meson/night
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING | DEPARTMENTAL_FLAG_CARGO

/datum/design/night_vision_goggles
	name = "Night Vision Goggles"
	desc = "Очки, которые позволяют беспрепятственно видеть в темноте."
	id = "night_vision_goggles"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 600, /datum/material/glass = 600, /datum/material/plasma = 350, /datum/material/uranium = 1000)
	build_path = /obj/item/clothing/glasses/night
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_SECURITY

/datum/design/prescription_kit
	name = "Prescription Lens Kit"
	desc = "Комплект «сделай сам», который позволяет добавить накладку с рецептом на любой HUD или другие очки. Даже те, которые не должны."
	id = "prescription_kit"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/glass = 200, /datum/material/silver = 100) // silver because i guess all the prescription HUDs had it?
	build_path = /obj/item/prescription_kit
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/////////////////////////////////////////
//////////////////Misc///////////////////
/////////////////////////////////////////

/datum/design/welding_mask
	name = "Welding Gas Mask"
	desc = "Противогаз со встроенными сварочными очками и защитной маской. Выглядит как череп, явно созданный ботаником."
	id = "weldingmask"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 3000, /datum/material/glass = 1000)
	build_path = /obj/item/clothing/mask/gas/welding
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/bright_helmet
	name = "Workplace-Ready Firefighter Helmet"
	desc = "Благодаря применению современной технологии освещения в пожарной каске с использованием стандартных методов фотохимической закалки эта каска защитит вас от серьезных опасностей на рабочем месте."
	id = "bright_helmet"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 4000, /datum/material/glass = 1000, /datum/material/plastic = 3000, /datum/material/silver = 500)
	build_path = /obj/item/clothing/head/hardhat/red/upgraded
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_ENGINEERING | DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_CARGO

/datum/design/mauna_mug
	name = "Mauna Mug"
	desc = "Эта потрясающая кружка гарантирует, что ваш кофе никогда не остынет!"
	id = "mauna_mug"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 100)
	build_path = /obj/item/reagent_containers/glass/maunamug
	category = list("Equipment")

/datum/design/rolling_table
	name = "Rolly poly"
	desc = "Мы приклеили скотчем несколько колесиков к нижней части стола. Это чертова наука, ясно?"
	id = "rolling_table"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 4000)
	build_path = /obj/structure/table/rolling
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/portaseeder
	name = "Portable Seed Extractor"
	desc = "Для предприимчивого ботаника. Менее эффективная, чем стационарная модель, она создает одно семя на растение."
	id = "portaseeder"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 400)
	build_path = /obj/item/storage/bag/plants/portaseeder
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/flora_gun
	name = "Floral Somatoray"
	desc = "Инструмент, который испускает контролируемое излучение, вызывающее мутации в растительных клетках. Безвреден для другой органической жизни."
	id = "flora_gun"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2000, /datum/material/glass = 500, /datum/material/uranium = 2000)
	build_path = /obj/item/gun/energy/floragun
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/emptybottle
	name = "Glass Bottle"
	desc = "Маленькая пустая бутылочка для хранения жидкостей."
	id = "emptyglassbottle"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 400)
	build_path = /obj/item/reagent_containers/food/drinks/bottle/blank/small
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/largeemptybottle
	name = "Large Glass Bottle"
	desc = "Большая пустая бутылка для хранения жидкостей."
	id = "largeemptyglassbottle"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 2000)
	build_path = /obj/item/reagent_containers/food/drinks/bottle/blank
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/emptypitcher
	name = "Pitcher"
	desc = "Большой кувшин для хранения большого количества жидкости."
	id = "emptypitcher"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 3600)
	build_path = /obj/item/reagent_containers/food/drinks/bottle/blank/pitcher
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/air_horn
	name = "Air Horn"
	desc = "Блин, сынок, где ты это нашел?"
	id = "air_horn"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 4000, /datum/material/bananium = 1000)
	build_path = /obj/item/bikehorn/airhorn
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ALL	//HONK!

/datum/design/magboots
	name = "Magnetic Boots"
	desc = "Магнитные ботинки, часто используемые во время выхода в открытый космос, чтобы гарантировать, что пользователь остается надежно прикрепленным к транспортному средству."
	id = "magboots"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 4500, /datum/material/silver = 1500, /datum/material/gold = 2500)
	build_path = /obj/item/clothing/shoes/magboots
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/sci_goggles
	name = "Science Goggles"
	desc = "Очки, оснащенные портативным анализатором, способным определить исследовательскую ценность предмета или компонентов машины."
	id = "scigoggles"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500)
	build_path = /obj/item/clothing/glasses/science
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/diskplantgene
	name = "Plant Data Disk"
	desc = "Диск для хранения генетических данных растений."
	id = "diskplantgene"
	build_type = PROTOLATHE | AUTOLATHE
	materials = list(/datum/material/iron=200, /datum/material/glass=100)
	build_path = /obj/item/disk/plantgene
	category = list("Electronics","Imported")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/roastingstick
	name = "Advanced Roasting Stick"
	desc = "Палочка для жарки колбас в экзотических печах."
	id = "roastingstick"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron=1000, /datum/material/glass=500, /datum/material/bluespace = 250)
	build_path = /obj/item/melee/roastingstick
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/locator
	name = "Bluespace Locator"
	desc = "Используется для отслеживания переносных телепортационных маяков и целей со встроенными имплантатами слежения."
	id = "locator"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron=1000, /datum/material/glass=500, /datum/material/silver = 500)
	build_path = /obj/item/locator
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/donksoft_refill
	name = "Donksoft Toy Vendor Refill"
	desc = "Канистра для заправки для продавцов игрушек Donksoft."
	id = "donksoft_refill"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 25000, /datum/material/glass = 15000, /datum/material/plasma = 20000, /datum/material/gold = 10000, /datum/material/silver = 10000)
	build_path = /obj/item/vending_refill/donksoft
	category = list("Equipment")

/datum/design/eng_gloves
	name = "Tinkers Gloves"
	desc = "Усовершенствованные инженерные перчатки, в которые включены автоматические строительные подпрограммы, позволяющие быстрее строить во время ношения."
	id = "eng_gloves"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron=2000, /datum/material/silver=1500, /datum/material/gold = 1000)
	build_path = /obj/item/clothing/gloves/color/latex/engineering
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/lavarods
	name = "Lava-Resistant Metal Rods"
	id = "lava_rods"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron=1000, /datum/material/plasma=500, /datum/material/titanium=2000)
	build_path = /obj/item/stack/rods/lava
	category = list("initial", "Stock Parts")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_ENGINEERING

/////////////////////////////////////////
////////////Janitor Designs//////////////
/////////////////////////////////////////

/datum/design/bucket
	name = "Bucket"
	id = "bucket"
	build_type = AUTOLATHE | PROTOLATHE
	materials = list(/datum/material/iron = 200)
	build_path = /obj/item/reagent_containers/glass/bucket
	category = list("initial", "Tools", "Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/broom
	name = "Broom"
	desc = "Просто ваша повседневная стандартная метла."
	id = "broom"
	build_type = PROTOLATHE | AUTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 600)
	build_path = /obj/item/broom
	category = list("initial", "Tool Designs", "Misc")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/mop
	name = "Mop"
	desc = "Просто ваша повседневная стандартная швабра."
	id = "mop"
	build_type = PROTOLATHE | AUTOLATHE
	materials = list(/datum/material/iron = 1200, /datum/material/glass = 100)
	build_path = /obj/item/mop
	category = list("initial", "Tool Designs", "Misc")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/advmop
	name = "Advanced Mop"
	desc = "Модернизированная швабра с большой внутренней емкостью для воды и других чистящих средств."
	id = "advmop"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2500, /datum/material/glass = 200)
	build_path = /obj/item/mop/advanced
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/Dirtscanner
	name = "Dirt Scanner (Sniffer)"
	id = "dirtscanner"
	build_type = AUTOLATHE | PROTOLATHE
	materials = list(/datum/material/iron = 150)
	build_path = /obj/item/t_scanner/dirt_scanner
	category = list("initial", "Tool Designs", "Misc")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/advbroom
	name = "Advanced Broom"
	desc = "Новейшая разработка отдела РнД. Позволяет вам эффективно подметать мусор, не вставая с кресла.."
	id = "advbroom"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2500, /datum/material/glass = 200)
	build_path = /obj/item/gun/energy/broom
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/light_replacer
	name = "Light Replacer"
	desc = "Устройство для автоматической замены ламп. Заправить рабочие лампочки."
	id = "light_replacer"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1500, /datum/material/silver = 150, /datum/material/glass = 3000)
	build_path = /obj/item/lightreplacer
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/light_replacer_blue
	name = "Bluespace Light Replacer"
	desc = "Устройство для автоматической замены света на расстоянии. Заправить рабочие лампочки."
	id = "light_replacer_blue"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1500, /datum/material/silver = 150, /datum/material/glass = 3000, /datum/material/bluespace = 300)
	build_path = /obj/item/lightreplacer/blue
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/normtrash
	name = "Trashbag"
	desc = "Это мешок для мусора, в него складываешь мусор."
	id = "normtrash"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 2000)
	build_path = /obj/item/storage/bag/trash
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/blutrash
	name = "Trashbag of Holding"
	desc = "Усовершенствованный мешок для мусора с блюспейс свойствами; способен вместить огромное количество мусора."
	id = "blutrash"
	build_type = PROTOLATHE
	materials = list(/datum/material/gold = 1500, /datum/material/uranium = 250, /datum/material/bluespace = 1200)
	build_path = /obj/item/storage/bag/trash/bluespace
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/buffer
	name = "(janicart) Floor Buffer Upgrade"
	desc = "Напольный буфер, который можно прикрепить к автомобильным тележкам."
	id = "buffer"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 3000, /datum/material/glass = 200)
	build_path = /obj/item/janicart_upgrade/buffer
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/vacuum
	name = "(janicart) Vacuum upgrade"
	desc = "Пылесос, который можно прикрепить к автомобильным тележкам."
	id = "vacuum"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 3000, /datum/material/glass = 200)
	build_path = /obj/item/janicart_upgrade/vacuum
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/paint_remover
	name = "Paint Remover"
	desc = "Удаляет пятна с пола, и не более того."
	id = "paint_remover"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000)
	reagents_list = list(/datum/reagent/acetone = 60)
	build_path = /obj/item/paint/paint_remover
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/beartrap
	name = "Bear Trap"
	desc = "Ловушка, используемая для ловли космических медведей и других четвероногих существ."
	id = "beartrap"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000, /datum/material/titanium = 1000)
	build_path = /obj/item/restraints/legcuffs/beartrap
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/////////////////////////////////////////
////////////Holosign Designs/////////////
/////////////////////////////////////////

/datum/design/holosign
	name = "Holographic Sign Projector"
	desc = "Голографический проектор, используемый для проецирования различных предупреждающих знаков."
	id = "holosign"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2000, /datum/material/glass = 1000)
	build_path = /obj/item/holosign_creator
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/holosignsec
	name = "Security Holobarrier Projector"
	desc = "Голографический проектор, создающий голографические барьеры безопасности."
	id = "holosignsec"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 1000, /datum/material/gold = 1000, /datum/material/silver = 1000)
	build_path = /obj/item/holosign_creator/security
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/holosignengi
	name = "Engineering Holobarrier Projector"
	desc = "Голографический проектор, создающий голографические инженерные барьеры."
	id = "holosignengi"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 1000, /datum/material/gold = 1000, /datum/material/silver = 1000)
	build_path = /obj/item/holosign_creator/engineering
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/holosignatmos
	name = "ATMOS Holofan Projector"
	desc = "Голографический проектор, создающий голографические барьеры, предотвращающие изменения атмосферных условий."
	id = "holosignatmos"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 1000, /datum/material/gold = 1000, /datum/material/silver = 1000)
	build_path = /obj/item/holosign_creator/atmos
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING
/*
/datum/design/holosignfirelock
	name = "ATMOS Holofirelock Projector"
	desc = "A holographic projector that creates holographic barriers that prevent changes in temperature conditions."
	id = "holosignfirelock"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 1000, /datum/material/gold = 1000, /datum/material/silver = 1000)
	build_path = /obj/item/holosign_creator/firelock
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING
*/
/datum/design/holosignatmos_sustained
	name = "Sustained Holofan Projector"
	desc = "Проектор холофанов с эмиттером на замкнутом контуре: одна проекция держится сколько угодно, остальные тратят запас."
	id = "holosignatmos_sustained"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 8000, /datum/material/glass = 3000, /datum/material/silver = 3000, /datum/material/gold = 3000, /datum/material/titanium = 2000, /datum/material/plasma = 1500)
	build_path = /obj/item/holosign_creator/atmos/sustained
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/holosigncombifan
	name = "ATMOS Holo-Combifan Projector"
	desc = "Голографический проектор, создающий голографические барьеры, предотвращающие изменения атмосферного и температурного режима."
	id = "holosigncombifan"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 7500, /datum/material/glass = 2500, /datum/material/silver = 2500, /datum/material/gold = 2500, /datum/material/titanium = 1750)
	build_path = /obj/item/holosign_creator/combifan
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/forcefield_projector
	name = "Forcefield Projector"
	desc = "Устройство, которое может создавать временные силовые поля для изоляции области."
	id = "forcefield_projector"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2500, /datum/material/glass = 1000)
	build_path = /obj/item/forcefield_projector
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

///////////////////////////////
////////////Tools//////////////
///////////////////////////////

/datum/design/quantum_keycard
	name = "Quantum Keycard"
	desc = "Позволяет создать квантовую карту-ключ."
	id = "quantum_keycard"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 500, /datum/material/iron = 500, /datum/material/silver = 500, /datum/material/bluespace = 1000)
	build_path = /obj/item/quantum_keycard
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/anomaly_neutralizer
	name = "Anomaly Neutralizer"
	desc = "Усовершенствованный инструмент, способный мгновенно нейтрализовать аномалии, предназначенный для улавливания мимолетных отклонений, создаваемых двигателем."
	id = "anomaly_neutralizer"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2000, /datum/material/gold = 2000, /datum/material/plasma = 5000, /datum/material/uranium = 2000)
	build_path = /obj/item/anomaly_neutralizer
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/pHmeter
	name = "Chemical Analyser"
	desc = "Электрод, прикрепленный к небольшой электрической коробке, которая будет сообщать вам pH раствора."
	id   = "pHmeter"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/silver = 100, /datum/material/plastic = 100)
	build_path = /obj/item/fermichem/pHmeter
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/////////////////////////////////////////
/////////////////Armour//////////////////
/////////////////////////////////////////

/datum/design/reactive_armour
	name = "Reactive Armour Shell"
	desc = "Экспериментальный доспех, способный использовать имплантированное аномальное ядро для защиты пользователя."
	id = "reactive_armour"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 10000, /datum/material/diamond = 5000, /datum/material/uranium = 8000, /datum/material/silver = 4500, /datum/material/gold = 5000)
	build_path = /obj/item/reactive_armour_shell
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/knight_armour
	name = "Knight Armour"
	desc = "Любимая одежда королевского рыцаря. Обрезать может любой дружелюбный человек."
	id = "knight_armour"
	build_type = AUTOLATHE
	materials = list(MAT_CATEGORY_RIGID = 10000)
	build_path = /obj/item/clothing/suit/armor/riot/knight/greyscale
	category = list("Imported")

/datum/design/knight_helmet
	name = "Knight Helmet"
	desc = "Любимая шляпа королевского рыцаря. Если держать его вверх дном, то это на самом деле ведро."
	id = "knight_helmet"
	build_type = AUTOLATHE
	materials = list(MAT_CATEGORY_RIGID = 5000)
	build_path = /obj/item/clothing/head/helmet/knight/greyscale
	category = list("Imported")

/////////////////////////////////////////
/////////////Security////////////////////
/////////////////////////////////////////

/datum/design/seclite
	name = "Seclite"
	desc = "Прочный фонарик, используемый службой безопасности."
	id = "seclite"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2500)
	build_path = /obj/item/flashlight/seclite
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/detective_scanner
	name = "Forensic Scanner"
	desc = "Используется для удаленного сканирования объектов и биомассы на предмет ДНК и отпечатков пальцев. Могу распечатать отчет о результатах."
	id = "detective_scanner"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 1000, /datum/material/gold = 2500, /datum/material/silver = 2000)
	build_path = /obj/item/detective_scanner
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/pepperspray
	name = "Pepper Spray"
	desc = "Произведено UhangInc, используется для быстрого ослепления и подавления противника. Печатные перцовые баллончики не содержат реагентов."
	id = "pepperspray"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 1000)
	build_path = /obj/item/reagent_containers/spray/pepper/empty
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/bola_energy
	name = "Energy Bola"
	desc = "Специализированная бола с жестким светом, предназначенная для поимки убегающих преступников и помощи в арестах."
	id = "bola_energy"
	build_type = PROTOLATHE
	materials = list(/datum/material/silver = 500, /datum/material/plasma = 500, /datum/material/titanium = 500)
	build_path = /obj/item/restraints/legcuffs/bola/energy
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/body_camera
	name = "Body Camera"
	desc = "Специализированная камера, которую можно носить с собой в костюме."
	id = "body_camera"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 400, /datum/material/gold = 200)
	build_path = /obj/item/clothing/accessory/bodycamera
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/zipties
	name = "Zipties"
	desc = "Пластиковые одноразовые застежки-молнии, которые можно использовать для временной фиксации, но они уничтожаются после использования."
	id = "zipties"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 250)
	build_path = /obj/item/restraints/handcuffs/cable/zipties
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/evidencebag
	name = "Evidence Bag"
	desc = "Пустой мешок для улик."
	id = "evidencebag"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 100)
	build_path = /obj/item/evidencebag
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/////////////////////////////////////////
/////////////////Meteors/////////////////
/////////////////////////////////////////

/datum/design/meteor_defence
	name = "Meteor Defence"
	desc = "Чертеж ранней модели защитной башни «Метеор»."
	id = "meteor_defence"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 50000, /datum/material/glass = 50000, /datum/material/silver = 8500, /datum/material/gold = 8500, /datum/material/titanium = 7500, /datum/material/uranium = 7500)
	build_path = /obj/machinery/satellite/meteor_shield/sci
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/meteor_disk
	name = "Meteor Defence Upgrade Disk"
	desc = "Диск, содержащий отладочные программы для более эффективного обнаружения и мониторинга метеоров."
	id = "meteor_disk"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1500, /datum/material/glass = 1500, /datum/material/silver = 2500, /datum/material/gold = 1000)
	build_path = /obj/item/disk/meteor
	category = list("Electronics")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/board/meteor_console
	name = "Computer Design (Meteor Satellite Console)"
	desc = "Позволяет создавать печатные платы, используемые для сборки новой консоли монитора Meteor Satellite."
	id = "meteor_console"
	build_path = /obj/item/circuitboard/computer/sat_control
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING



/////////////////////////////////////////
////////////Tackle Gloves////////////////
/////////////////////////////////////////

/datum/design/tackle_dolphin
	name = "Dolphin Gloves"
	id = "tackle_dolphin"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 2500)
	build_path = /obj/item/clothing/gloves/tackler/dolphin
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/tackle_rocket
	name = "Rocket Gloves"
	id = "tackle_rocket"
	build_type = PROTOLATHE
	materials = list(/datum/material/plasma = 1000, /datum/material/plastic = 2000)
	build_path = /obj/item/clothing/gloves/tackler/rocket
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/////////////////////////////////////////
/////////////Internal Tanks//////////////
/////////////////////////////////////////

/datum/design/oxygen_tank
	name = "Oxygen Tank"
	desc = "Пустой кислородный баллон."
	id = "oxygen_tank"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2000)
	build_path = /obj/item/tank/internals/oxygen/empty
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/plasma_tank
	name = "Plasma Tank"
	desc = "Пустой плазменный резервуар."
	id = "plasma_tank"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2000)
	build_path = /obj/item/tank/internals/plasma/empty
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/emergency_oxygen
	name = "Emergency Oxygen Tank"
	desc = "Небольшой аварийный кислородный баллон."
	id = "emergency_oxygen"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000)
	build_path = /obj/item/tank/internals/emergency_oxygen/empty
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/plasma_belt_tank
	name = "Plasmaman Belt Tank"
	desc = "Небольшой резервуар плазмы для плазмамены."
	id = "plasmaman_tank_belt"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000)
	build_path = /obj/item/tank/internals/plasmaman/belt/empty
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/emergency_oxygen_engi
	name = "Engineering Emergency Oxygen Tank"
	desc = "Аварийный кислородный баллон для инженеров."
	id = "emergency_oxygen_engi"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/titanium = 300)
	build_path = /obj/item/tank/internals/emergency_oxygen/engi/empty
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/////////////////////////////////////////
/////////////////Tape////////////////////
/////////////////////////////////////////

/datum/design/sticky_tape
	name = "Sticky Tape"
	id = "sticky_tape"
	build_type = AUTOLATHE | PROTOLATHE
	materials = list(/datum/material/plastic = 1000)
	build_path = /obj/item/stack/sticky_tape
	category = list("initial", "Equipment", "Misc")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/super_sticky_tape
	name = "Super Sticky Tape"
	id = "super_sticky_tape"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 3000)
	build_path = /obj/item/stack/sticky_tape/super
	category = list("initial", "Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/pointy_tape
	name = "Pointy Tape"
	id = "pointy_tape"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1500, /datum/material/plastic = 1000)
	build_path = /obj/item/stack/sticky_tape/pointy
	category = list("initial", "Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/////////////////////////////////////////
/////////////////Shuttle Upgrades////////
/////////////////////////////////////////

/datum/design/shuttle_speed_upgrade
	name = "Shuttle Route Optimisation Upgrade"
	desc = "Диск, позволяющий рассчитывать более короткие маршруты, если его вставить в консоль управления полетом."
	id = "disk_shuttle_route"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 1000)
	build_path = /obj/item/shuttle_route_optimisation
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/shuttle_speed_upgrade_hyper
	name = "Shuttle Bluespace Hyperlane Optimisation Upgrade"
	desc = "Диск, позволяющий рассчитывать более короткие маршруты, если его вставить в консоль управления полетом. Здесь злоупотребляют блюспейс-гиперполосами для повышения эффективности."
	id = "disk_shuttle_route_hyper"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 1000)
	build_path = /obj/item/shuttle_route_optimisation/hyperlane
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/shuttle_speed_upgrade_void
	name = "Shuttle Voidspace Optimisation Upgrade"
	desc = "Диск, позволяющий рассчитывать более короткие маршруты, если его вставить в консоль управления полетом. Это доступ к пустотному пространству для повышения эффективности."
	id = "disk_shuttle_route_void"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 1000)
	build_path = /obj/item/shuttle_route_optimisation/void
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_ENGINEERING

///////////////////////////////////
/////Headset Encryption////////////
///////////////////////////////////

/datum/design/encryptionkey_sec
	name = "Security Radio Encryption Key"
	desc = "Ключ шифрования для радиогарнитуры!"
	id = "encryptionkey_sec"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 100)
	build_path = /obj/item/encryptionkey/headset_sec
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/encryptionkey_eng
	name = "Engineering Radio Encryption Key"
	desc = "Ключ шифрования для радиогарнитуры!"
	id = "encryptionkey_eng"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 100)
	build_path = /obj/item/encryptionkey/headset_eng
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/encryptionkey_med
	name = "Medical Radio Encryption Key"
	desc = "Ключ шифрования для радиогарнитуры!"
	id = "encryptionkey_med"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 100)
	build_path = /obj/item/encryptionkey/headset_med
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/encryptionkey_medsci
	name = "Medical Research Radio Encryption Key"
	desc = "Ключ шифрования для радиогарнитуры!"
	id = "encryptionkey_medsci"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 100)
	build_path = /obj/item/encryptionkey/headset_medsci
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_MEDICAL

/datum/design/encryptionkey_sci
	name = "Science Radio Encryption Key"
	desc = "Ключ шифрования для радиогарнитуры!"
	id = "encryptionkey_sci"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 100)
	build_path = /obj/item/encryptionkey/headset_sci
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/encryptionkey_cargo
	name = "Сargo Radio Encryption Key"
	desc = "Ключ шифрования для радиогарнитуры!"
	id = "encryptionkey_cargo"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 100)
	build_path = /obj/item/encryptionkey/headset_cargo
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO

/datum/design/encryptionkey_mining
	name = "Mining Radio Encryption Key"
	desc = "Ключ шифрования для радиогарнитуры!"
	id = "encryptionkey_mining"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 100)
	build_path = /obj/item/encryptionkey/headset_mining
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO

/datum/design/encryptionkey_service
	name = "Service Radio Encryption Key"
	desc = "Ключ шифрования для радиогарнитуры!"
	id = "encryptionkey_service"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 100)
	build_path = /obj/item/encryptionkey/headset_service
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/bag_holding
	name = "Inert Bag of Holding"
	desc = "Металлическая заготовка для создания блюспейс-рюкзака с помощью ядра блюспейс-аномалии."
	id = "bag_holding"
	build_type = PROTOLATHE
	materials = list(/datum/material/gold = 3000, /datum/material/diamond = 1500, /datum/material/uranium = 250, /datum/material/bluespace = 2000)
	build_path = /obj/item/BoH_inert/bag
	category = list("Equipment")
	dangerous_construction = TRUE
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/satchel_holding
	name = "Inert Satchel of Holding"
	desc = "Металлическая заготовка для создания блюспейс-сумки с помощью ядра блюспейс-аномалии."
	id = "satchel_holding"
	build_type = PROTOLATHE
	materials = list(/datum/material/gold = 3000, /datum/material/diamond = 1500, /datum/material/uranium = 250, /datum/material/bluespace = 2000)
	build_path = /obj/item/BoH_inert/satchel
	category = list("Equipment")
	dangerous_construction = TRUE
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/duffelbag_holding
	name = "Inert Duffel Bag of Holding"
	desc = "Металлическая заготовка для создания блюспейс-вещмешка с помощью ядра блюспейс-аномалии."
	id = "duffelbag_holding"
	build_type = PROTOLATHE
	materials = list(/datum/material/gold = 3000, /datum/material/diamond = 1500, /datum/material/uranium = 250, /datum/material/bluespace = 2000)
	build_path = /obj/item/BoH_inert/duffel
	category = list("Equipment")
	dangerous_construction = TRUE
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/biobag_holding
	name = "Bio Bag of Holding"
	desc = "Блюспейс-сумка для хранения биологических образцов. В основном используется в ксенобиологии."
	id = "biobag_holding"
	build_type = PROTOLATHE
	materials = list(/datum/material/gold = 1500, /datum/material/diamond = 750, /datum/material/uranium = 250, /datum/material/bluespace = 1000)
	build_path = /obj/item/storage/bag/bio/holding
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/bluespace_tray
	name = "Bluespace Tray"
	desc = "Поднос, вмещающий больше еды благодаря блюспейс-технологиям."
	id = "bluespace_tray"
	build_type = PROTOLATHE
	build_path = /obj/item/storage/bag/tray/bluespace
	materials = list(/datum/material/iron = 2000, /datum/material/bluespace = 500)
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/wallet_holding
	name = "Wallet of Holding"
	desc = "Кошелёк с небольшим блюспейс-карманом."
	id = "wallet_holding"
	build_type = PROTOLATHE
	materials = list(/datum/material/gold = 300, /datum/material/diamond = 100, /datum/material/bluespace = 200)
	build_path = /obj/item/storage/wallet/bluespace
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/beacon
	name = "Tracking Beacon"
	desc = "Блюспейс-маяк для отслеживания местоположения."
	id = "beacon"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 150, /datum/material/glass = 100)
	build_path = /obj/item/beacon
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_ENGINEERING | DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_SECURITY

/datum/design/telesci_gps
	name = "GPS Device"
	desc = "Небольшое устройство, которое постоянно отслеживает своё местоположение."
	id = "telesci_gps"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/glass = 1000)
	build_path = /obj/item/gps/off
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SERVICE

/datum/design/telesci_gps/science
	name = "Science GPS Device"
	desc = "ГПС научного отдела. Печатается выключенным."
	id = "telesci_gps_science"
	build_path = /obj/item/gps/science/off
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/telesci_gps/engineering
	name = "Engineering GPS Device"
	desc = "ГПС инженерного отдела. Печатается выключенным."
	id = "telesci_gps_engineering"
	build_path = /obj/item/gps/engineering/off
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/telesci_gps/medical
	name = "Medical GPS Device"
	desc = "ГПС медицинского отдела. Печатается выключенным."
	id = "telesci_gps_medical"
	build_path = /obj/item/gps/medical/off
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/telesci_gps/mining
	name = "Mining GPS Device"
	desc = "Шахтёрский ГПС для отдела снабжения. Печатается выключенным."
	id = "telesci_gps_mining"
	build_path = /obj/item/gps/mining/off
	departmental_flags = DEPARTMENTAL_FLAG_CARGO

/datum/design/swapper // Перенесено с TG, автор XDTM.
	name = "Quantum Spin Inverter"
	desc = "Экспериментальное устройство, меняющее местами два объекта за счёт изменения спина их частиц. Для работы требуется связь со вторым устройством."
	id = "swapper"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/diamond = 1500, /datum/material/glass = 1000, /datum/material/bluespace = 2000, /datum/material/silver=1000)
	build_path = /obj/item/swapper
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE
