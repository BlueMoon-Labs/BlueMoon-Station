/////////////////////////////////////////
////////////Medical Tools////////////////
/////////////////////////////////////////

/datum/design/mmi
	name = "Man-Machine Interface"
	desc = "Простая аббревиатура Воина, MMI, скрывает истинный ужас этого чудовища."
	id = "mmi"
	build_type = PROTOLATHE | MECHFAB
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 500)
	construction_time = 75
	build_path = /obj/item/mmi
	category = list("Misc","Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/posibrain
	name = "Positronic Brain"
	desc = "Новинки в области искусственного интеллекта."
	id = "mmi_posi"
	build_type = PROTOLATHE | MECHFAB
	materials = list(/datum/material/iron = 1700, /datum/material/glass = 1350, /datum/material/gold = 500) //Gold, because SWAG.
	construction_time = 75
	build_path = /obj/item/mmi/posibrain
	category = list("Misc", "Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/bluespacebeaker
	name = "Bluespace Beaker"
	desc = "Стакан блюспейса, созданный на основе экспериментальной технологии блюспейса и элемента Cuban в сочетании с Compound Pete. Вмещает до 300 единиц."
	id = "bluespacebeaker"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 3000, /datum/material/plasma = 3000, /datum/material/diamond = 250, /datum/material/bluespace = 250)
	build_path = /obj/item/reagent_containers/glass/beaker/bluespace
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_SERVICE | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/hypovialsmall_bluespace
	name = "Small Bluespace Hypovial"
	desc = "Гиповиал блюспейса, созданный на основе экспериментальной технологии блюспейса и элемента Cuban в сочетании с Compound Pete. Вмещает до 120 единиц."
	id = "hypovial_bs"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 1000, /datum/material/plasma = 1000, /datum/material/diamond = 85, /datum/material/bluespace = 85)
	build_path = /obj/item/reagent_containers/glass/bottle/vial/small/bluespace
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/hypoviallarge_bluespace
	name = "Large Bluespace Hypovial"
	desc = "Гиповиал блюспейса, созданный на основе экспериментальной технологии блюспейса и элемента Cuban в сочетании с Compound Pete. Может вместить до 240 единиц."
	id = "large_hypovial_bs"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 2000, /datum/material/plasma = 2000, /datum/material/diamond = 170, /datum/material/bluespace = 170)
	build_path = /obj/item/reagent_containers/glass/bottle/vial/large/bluespace
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/ultimatebeaker
	name = "Ultimate Beaker"
	desc = "Идеальная мензурка, созданная путем экстраполяции блюспейс-технологий и комбинации темной материи. Вмещает до 900 единиц."
	id = "ultimatebeaker"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 3000,
					/datum/material/glass = 3000,
					/datum/material/plasma = 3000,
					/datum/material/diamond = 500,
					/datum/material/bluespace = 500)
	build_path = /obj/item/reagent_containers/glass/beaker/ultimate
	reagents_list = list(/datum/reagent/liquid_dark_matter = 10)
	category = list("Medical Designs")
	lathe_time_factor = 0.8
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_SERVICE

/datum/design/noreactbeaker
	name = "Cryostasis Beaker"
	desc = "Криостазный стакан, позволяющий хранить химические вещества без реакций. Вмещает до 50 единиц."
	id = "splitbeaker"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 3000)
	build_path = /obj/item/reagent_containers/glass/beaker/noreact
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/xlarge_beaker
	name = "X-large Beaker"
	id = "xlarge_beaker"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 2500, /datum/material/plastic = 3000)
	build_path = /obj/item/reagent_containers/glass/beaker/plastic
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/meta_beaker
	name = "Metamaterial Beaker"
	id = "meta_beaker"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 2500, /datum/material/plastic = 3000, /datum/material/gold = 1000, /datum/material/titanium = 1000)
	build_path = /obj/item/reagent_containers/glass/beaker/meta
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/bluespacesyringe
	name = "Bluespace Syringe"
	desc = "Усовершенствованный шприц, вмещающий 60 единиц химикатов."
	id = "bluespacesyringe"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 2000, /datum/material/plasma = 1000, /datum/material/diamond = 1000, /datum/material/bluespace = 500)
	build_path = /obj/item/reagent_containers/syringe/bluespace
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/noreactsyringe
	name = "Cryo Syringe"
	desc = "Усовершенствованный шприц, который предотвращает реакцию реагентов внутри. Он может вместить до 20 единиц."
	id = "noreactsyringe"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 2000, /datum/material/gold = 1000)
	build_path = /obj/item/reagent_containers/syringe/noreact
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/piercesyringe_weak
	name = "Piercing Syringe"
	desc = "Усиленный наконечник шприца способен пробить обычную одежду при запуске с высокой скоростью, но не толстую броню. Он может вместить до 10 единиц."
	id = "piercesyringe_weak"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 2000, /datum/material/iron = 500)
	build_path = /obj/item/reagent_containers/syringe/piercing/weak
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/piercesyringe
	name = "Diamond-Tipped Piercing Syringe"
	desc = "Шприц с алмазным наконечником, который пробивает броню при запуске на высокой скорости. Он может вместить до 10 единиц."
	id = "piercesyringe"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 2000, /datum/material/diamond = 1000)
	build_path = /obj/item/reagent_containers/syringe/piercing
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/medicinalsmartdart
	name = "Medicinal Smartdart"
	desc = "Безвредный дротик, с помощью которого можно вводить лекарства с большого расстояния. Как только он попадает на пациента с помощью умной технологии нанофильтра, пациенту вводятся только лекарства, содержащиеся в дротике. Кроме того, благодаря капиллярному действию предотвращается впрыскивание химических веществ, превышающее предел передозировки."
	id = "medicinalsmartdart"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 100, /datum/material/plastic = 100, /datum/material/iron = 100)
	build_path = /obj/item/reagent_containers/syringe/dart
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/bluespacesmartdart
	name = "bluespace smartdart"
	desc = "Безвредный дротик, с помощью которого можно вводить лекарства с большого расстояния. Как только он попадает на пациента, используя интеллектуальную технологию нанофильтра, пациенту вводятся только лекарства, содержащиеся в дротике. Кроме того, благодаря капиллярному действию предотвращается впрыскивание химических веществ, превышающее предел передозировки. Имеет увеличенный объем благодаря блюспейс пене."
	id = "bluespacesmartdart"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 250, /datum/material/plastic = 250, /datum/material/iron = 250, /datum/material/bluespace = 250)
	build_path = /obj/item/reagent_containers/syringe/dart/bluespace
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/smartdartgun
	name = "dart gun"
	desc = "Пистолет со сжатым воздухом, предназначенный для использования с медицинскими дротиками и предназначенный для применения лекарств у пациентов, находящихся вне досягаемости."
	id = "smartdartgun"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 500, /datum/material/plastic = 1000, /datum/material/iron = 500)
	build_path = /obj/item/gun/syringe/dart
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/smartdartrepeater
	name = "Smartdart Repeater"
	desc = "Экспериментальная умная винтовка. Он может делать свои собственные умные дротики и оснащен гиповиалом."
	id = "smartdartrepeater"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 2000, /datum/material/plastic = 1000, /datum/material/iron = 2000,/datum/material/titanium = 1000 )
	build_path = /obj/item/gun/chem/smart
	category = list("Weapons")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/plasmarefiller
	name = "Plasma-Man Jumpsuit Refill"
	desc = "Набор для заправки автоогнетушителя костюмов Плазмочеловека."
	id = "plasmarefiller" //Why did this have no plasmatech
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 4000, /datum/material/plasma = 1000)
	build_path = /obj/item/extinguisher_refill
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/crewpinpointer
	name = "Crew Pinpointer"
	desc = "Позволяет отслеживать чье-либо местоположение, если датчики его костюма включены в режим маяка слежения."
	id = "crewpinpointer"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 3000, /datum/material/glass = 1500, /datum/material/gold = 200)
	build_path = /obj/item/pinpointer/crew
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/telescopiciv
	name = "Telescopic IV Drip"
	desc = "Внутривенная капельница с усовершенствованным инфузионным насосом, который может как откачивать кровь, так и вводить жидкости из прикрепленных контейнеров. Пакеты крови обрабатываются ускоренными темпами. Он телескопический, его можно поднимать и опускать."
	id = "telescopiciv"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 3500, /datum/material/silver = 1000)
	build_path = /obj/item/tele_iv
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/healthanalyzer_advanced
	name = "Advanced Health Analyzer"
	desc = "Ручной сканер тела, способный с высокой точностью распознавать жизненно важные признаки человека."
	id = "healthanalyzer_advanced"
	build_path = /obj/item/healthanalyzer/advanced
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 2500, /datum/material/silver = 2000, /datum/material/gold = 1500)
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/genescanner
	name = "Genetic Sequence Analyzer"
	desc = "Удобные портативные анализаторы для быстрого определения мутаций и сбора полной последовательности."
	id = "genescanner"
	build_path = /obj/item/sequence_scanner
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 500)
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/sensor_device
	name = "Handheld Crew Monitor"
	desc = "Миниатюрная машина, отслеживающая датчики костюма по всей станции."
	id = "sensor_device"
	build_path = /obj/item/sensor_device
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 10000, /datum/material/glass = 5000, /datum/material/silver = 5000, /datum/material/gold = 3000)
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/medspray
	name = "Medical Spray"
	desc = "Медицинский распылитель, предназначенный для точного нанесения, с отвинчивающейся крышкой."
	id = "medspray"
	build_path = /obj/item/reagent_containers/medspray
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2500, /datum/material/glass = 500)
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/medicalkit
	name = "Empty Medkit"
	desc = "Пластиковая аптечка для хранения предметов медицинского назначения."
	id = "medicalkit"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 5000)
	build_path = /obj/item/storage/firstaid //So we dont spawn medical items in it
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/syrgerytools
	name = "Surgical tools case"
	desc = "Большой пластиковый ящик для хранения хирургических инструментов или большинства других медицинских принадлежностей, которые вы только можете себе представить."
	id = "surgicalcase"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 15000)
	build_path = /obj/item/storage/backpack/duffelbag/med/surgery_empty //So we dont spawn medical items in it
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/hypospraykit
	name = "Empty Hypospray Kit"
	desc = "Пластиковая аптечка для хранения гипоспрейов и аксессуаров к гипоспреям."
	id = "hypokit"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 5000)
	build_path = /obj/item/storage/hypospraykit // let's not summon new hyposprays thanks
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/hypospray_mkii
	name = "Hypospray Mk. II"
	id = "hypospray_mkii"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1600, /datum/material/glass = 1000)
	build_path = /obj/item/hypospray/mkii
	category = list("Tool Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/nanogel
	name = "Nanogel paste"
	id = "nanogel"
	build_type = PROTOLATHE | MECHFAB
	materials = list(/datum/material/iron = 800, /datum/material/titanium = 500, /datum/material/gold = 100, /datum/material/diamond = 20)
	build_path = /obj/item/stack/medical/nanogel/one
	category = list("Misc", "Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/blood_bag
	name = "Empty Blood Bag"
	desc = "Небольшой стерилизованный пластиковый пакет для крови."
	id = "blood_bag"
	build_path = /obj/item/reagent_containers/blood
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 1500, /datum/material/plastic = 3500)
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/bsblood_bag
	name = "Empty Bluespace Blood Bag"
	desc = "Большой стерилизованный полиэтиленовый пакет для крови."
	id = "bsblood_bag"
	build_path = /obj/item/reagent_containers/blood/bluespace
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 2500, /datum/material/plastic = 4500, /datum/material/bluespace = 250)
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/chem_pack
	name = "Intravenous Medicine Bag"
	desc = "Пластиковый герметичный мешок для внутривенного введения лекарств."
	id = "chem_pack"
	build_type = PROTOLATHE
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL
	materials = list(/datum/material/plastic = 1500)
	build_path = /obj/item/reagent_containers/chem_pack
	category = list("Medical Designs")

/datum/design/cloning_disk
	name = "DNA data disk"
	desc = "Дискета для хранения генетических данных и мутаций."
	id = "cloning_disk"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 300, /datum/material/glass = 100, /datum/material/silver=50)
	build_path = /obj/item/disk/data
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/organbox
	name = "Empty Organ Box"
	desc = "Большой прохладный ящик, в котором можно хранить большое количество медицинских инструментов или органов."
	id = "organbox"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 3000, /datum/material/glass = 1000, /datum/material/silver= 3500, /datum/material/gold = 3500, /datum/material/plastic = 5000)
	build_path = /obj/item/storage/belt/organbox
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/holobarrier_med
	name = "PENLITE holobarrier projector"
	desc = "Голобарьеры PENLITE — устройство, останавливающее людей со злонамеренными заболеваниями."
	build_type = PROTOLATHE
	build_path = /obj/item/holosign_creator/medical
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500, /datum/material/silver = 100) //a hint of silver since it can troll 2 antags (bad viros and sentient disease)
	id = "holobarrier_med"
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

////////////////////////////////////////
//////////Body Bags/////////////////////
////////////////////////////////////////

/datum/design/bodybag
	name = "Body Bag"
	desc = "Обычный мешок для трупов, используемый для хранения погибших членов экипажа."
	id = "bodybag"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 4000)
	build_path = /obj/item/bodybag
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/bluespacebodybag
	name = "Bluespace Body Bag"
	desc = "Мешок для трупов блюспейс, созданный на основе экспериментальной технологии блюспейс. Он может вместить множество тел и самых крупных существ."
	id = "bluespacebodybag"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 3000, /datum/material/plasma = 2000, /datum/material/diamond = 500, /datum/material/bluespace = 4000)
	build_path = /obj/item/bodybag/bluespace
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/containmentbodybag
	name = "Containment Body Bag"
	desc = "Мешок для тела, тяжелый и радиационно-стойкий."
	id = "containmentbodybag"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 6000, /datum/material/plastic = 4000, /datum/material/titanium = 2000)
	build_path = /obj/item/bodybag/containment
	category = list("Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_ENGINEERING

////////////////////////////////////////
//////////Defibrillator Tech////////////
////////////////////////////////////////

/datum/design/defibrillator
	name = "Defibrillator"
	desc = "Портативный дефибриллятор, используемый для реанимации недавно умершего экипажа."
	id = "defibrillator"
	build_type = PROTOLATHE
	build_path = /obj/item/defibrillator
	materials = list(/datum/material/iron = 8000, /datum/material/glass = 4000, /datum/material/silver = 3000, /datum/material/gold = 1500)
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/defibrillator_mount
	name = "Defibrillator Wall Mount"
	desc = "Универсальная рама для крепления дефибрилляторов в комплекте с зажимами с ID-фиксацией и кабелями для подзарядки."
	id = "defibmount"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2000, /datum/material/glass = 1000)
	build_path = /obj/item/wallframe/defib_mount
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/vitals_display
	name = "Vitals Display Frame"
	desc = "Настенный экран, на котором отображаются жизненные показатели находящегося рядом пациента. Подключается к стазисным койкам, операционным столам, шпалам и другим удерживающим машинам с помощью мультитула."
	id = "vitals_display"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 8000, /datum/material/glass = 4000, /datum/material/gold = 500)
	build_path = /obj/item/wallframe/status_display/vitals
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/vitals_display_advanced
	name = "Advanced Vitals Display Frame"
	desc = "Рамка дисплея жизненно важных функций, которая выполняет более детальное сканирование пациента, чем базовый дисплей."
	id = "vitals_display_advanced"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 8000, /datum/material/glass = 4000, /datum/material/gold = 1000, /datum/material/silver = 500)
	build_path = /obj/item/wallframe/status_display/vitals/advanced
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/defib_heal
	name = "Defibrillator Healing disk"
	desc = "Улучшение, увеличивающее целебную силу дефибриллятора."
	id = "defib_heal"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 16000, /datum/material/glass = 18000, /datum/material/gold = 6000, /datum/material/silver = 6000)
	build_path = /obj/item/disk/medical/defib_heal
	construction_time = 10
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/defib_shock
	name = "Defibrillator Anti-Shock Disk"
	desc = "Повышение безопасности, гарантирующее, что шок получит только пациент."
	id = "defib_shock"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 16000, /datum/material/glass = 18000, /datum/material/gold = 6000, /datum/material/silver = 6000)
	build_path = /obj/item/disk/medical/defib_shock
	construction_time = 10
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/defib_decay
	name = "Defibrillator Body-Decay Extender Disk"
	desc = "Обновление, позволяющее дефибриллятору работать с более разложившимися телами."
	id = "defib_decay"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 16000, /datum/material/glass = 18000, /datum/material/gold = 16000, /datum/material/silver = 6000, /datum/material/titanium = 2000)
	build_path = /obj/item/disk/medical/defib_decay
	construction_time = 10
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/defib_speed
	name = "Defibrillator Fast Charge Disk"
	desc = "Обновление конденсаторов дефибриллятора, позволяющее ему заряжаться быстрее."
	id = "defib_speed"
	build_type = PROTOLATHE
	build_path = /obj/item/disk/medical/defib_speed
	materials = list(/datum/material/iron = 16000, /datum/material/glass = 8000, /datum/material/gold = 26000, /datum/material/silver = 26000)
	construction_time = 10
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/defibrillator_compact
	name = "Compact Defibrillator"
	desc = "Компактный дефибриллятор, который можно носить на поясе."
	id = "defibrillator_compact"
	build_type = PROTOLATHE
	build_path = /obj/item/defibrillator/compact
	materials = list(/datum/material/iron = 16000, /datum/material/glass = 8000, /datum/material/silver = 6000, /datum/material/gold = 3000)
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/portable_chem_mixer
	name = "Portable Chemical Mixer"
	desc = "Портативное устройство, дозирующее и смешивающее химикаты. Реагенты должны поставляться в стаканах."
	id = "portable_chem_mixer"
	build_type = PROTOLATHE
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL
	materials = list(/datum/material/plastic = 5000, /datum/material/iron = 10000, /datum/material/glass = 3000)
	build_path = /obj/item/storage/portable_chem_mixer
	category = list("Equipment")

/////////////////////////////////////////
////////////     Plumbing      //////////
/////////////////////////////////////////

/datum/design/plumb_rcd
	name = "Plumbed Autoconstruction Device"
	desc = "УЗО для сантехнических машин! Не могу сделать воздуховоды."
	id = "plumb_rcd"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 20000, /datum/material/glass = 10000, /datum/material/plastic = 20000, /datum/material/titanium = 2000, /datum/material/diamond = 800, /datum/material/gold = 2000, /datum/material/silver = 2000)
	construction_time = 150
	build_path = /obj/item/construction/plumbing
	category = list("Misc","Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SERVICE

/datum/design/rplunger
    name = "Reinforced Plunger"
    desc = "Плунжер предназначен для тяжелых сабо."
    id = "rplunger"
    build_type = PROTOLATHE
    materials = list(/datum/material/plasma = 1000, /datum/material/iron = 1000, /datum/material/glass = 1000)
    construction_time = 15
    build_path = /obj/item/plunger/reinforced
    category = list ("Misc","Equipment")
    departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_SERVICE

/datum/design/duct_print
	name = "Plumbing Ducts"
	desc = "Каналы для водопровода! Теперь настроен на эффективность."
	id = "duct_print"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 400)
	construction_time = 1
	build_path = /obj/item/stack/ducts
	category = list("Misc","Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SERVICE

// Накой фиг оно тут надо, если есть пламбер РЦД
/*
/datum/design/acclimator
	name = "Plumbing Acclimator"
	desc = "A heating and cooling device for pipes!"
	id = "acclimator"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 500)
	construction_time = 15
	build_path = /obj/machinery/plumbing/acclimator
	category = list("Misc","Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/disposer
	name = "Plumbing Disposer"
	desc = "Using the power of Science, dissolves reagents into nothing (almost)."
	id = "disposer"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 500, /datum/material/glass = 100)
	construction_time = 15
	build_path = /obj/machinery/plumbing/disposer
	category = list("Misc","Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/plumb_filter
	name = "Plumbing Filter"
	desc = "Filters out chemicals by their NTDB ID."
	id = "plumb_filter"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 500)
	construction_time = 15
	build_path = /obj/machinery/plumbing/filter
	category = list("Misc","Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/plumb_synth
	name = "Plumbing Synthesizer"
	desc = "Using standard mass-energy dynamic autoconverters, generates reagents from power and puts them in a pipe."
	id = "plumb_synth"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 5000, /datum/material/glass = 1000, /datum/material/plastic = 1000)
	construction_time = 15
	build_path = /obj/machinery/plumbing/synthesizer
	category = list("Misc","Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/plumb_grinder
	name = "Plumbing-Linked Autogrinder"
	desc = "Automatically extracts reagents from an item by grinding it. Think of the possibilities! Note: does not grind people."
	id = "plumb_grinder"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 2000, /datum/material/glass = 1500)
	construction_time = 15
	build_path = /obj/machinery/plumbing/grinder_chemical
	category = list("Misc","Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/reaction_chamber
	name = "Plumbing Reaction Chamber"
	desc = "You can set a list of allowed reagents and amounts. Once the chamber has these reagents, will let the products through."
	id = "reaction_chamber"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 500)
	construction_time = 15
	build_path = /obj/machinery/plumbing/reaction_chamber
	category = list("Misc","Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/plumb_splitter
	name = "Plumbing Chemical Splitter"
	desc = "A splitter. Has 2 outputs. Can be configured to allow a certain amount through each side."
	id = "plumb_splitter"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 750, /datum/material/glass = 250)
	construction_time = 15
	build_path = /obj/machinery/plumbing/splitter
	category = list("Misc","Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/pill_press
	name = "Plumbing Automatic Pill Former"
	desc = "Automatically forms pills to the required parameters with piped reagents! A good replacement for those lazy, useless chemists."
	id = "pill_press"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 500)
	construction_time = 15
	build_path = /obj/machinery/plumbing/pill_press
	category = list("Misc","Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/plumb_pump
	name = "Liquid Extraction Pump"
	desc = "Use it for extracting liquids from lavaland's geysers!"
	id = "plumb_pump"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 500)
	construction_time = 15
	build_path = /obj/machinery/plumbing/liquid_pump
	category = list("Misc","Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/plumb_in
	name = "Plumbing Input Device"
	desc = "A big piped funnel for putting stuff in the pipe network."
	id = "plumb_in"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 400, /datum/material/glass = 400)
	construction_time = 15
	build_path = /obj/machinery/plumbing/input
	category = list("Misc","Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/plumb_out
	name = "Plumbing Output Device"
	desc = "A big piped funnel for taking stuff out of the pipe network."
	id = "plumb_out"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 400, /datum/material/glass = 400)
	construction_time = 15
	build_path = /obj/machinery/plumbing/output
	category = list("Misc","Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/plumb_tank
	name = "Plumbed Storage Tank"
	desc = "A tank for storing plumbed reagents."
	id = "plumb_tank"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 10000, /datum/material/glass = 10000, /datum/material/plastic = 4000)
	construction_time = 15
	build_path = /obj/machinery/plumbing/tank
	category = list("Misc","Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE
*/
