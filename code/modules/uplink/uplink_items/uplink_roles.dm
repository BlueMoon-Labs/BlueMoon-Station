
/*
	Uplink Items:
	Unlike categories, uplink item entries are automatically sorted alphabetically on server init in a global list,
	When adding new entries to the file, please keep them sorted by category.
*/

// Role-specific items

/datum/uplink_item/role_restricted/ancient_jumpsuit
	name = "Ancient Jumpsuit"
	desc = "Старый рваный комбинезон, который не принесёт вам никакой пользы. Вызывает у владельца странное желание выпалить «глорф»."
	item = /obj/item/clothing/under/color/grey/glorf
	cost = 20
	restricted_roles = list("Assistant")

/datum/uplink_item/role_restricted/pie_cannon
	name = "Banana Cream Pie Cannon"
	desc = "Особая пироговая пушка для особого клоуна. Этот гаджет вмещает до 20 пирогов и автоматически изготавливает один каждые две секунды!"
	cost = 10
	item = /obj/item/pneumatic_cannon/pie/selfcharge
	restricted_roles = list("Clown")

/datum/uplink_item/role_restricted/blastcannon
	name = "Blast Cannon"
	desc = "Несмотря на узкую специализацию, взрывная пушка устроена довольно просто: крепление для перепускного клапана баллонов на изогнутой трубе, рассчитанной \
			на экстремальные давление и температуру, и механический спуск для открытия клапана. По сути, она превращает силу взрыва бомбы в узконаправленный \
			\"снаряд\" из ударной волны. Начинающим учёным это может пригодиться: направление ударной волны в узкий сектор, похоже, позволяет обойти причуду физики, \
			ограничивающую радиус взрыва, и использовать теоретическую мощность бомбы с перепускным клапаном вместо фактической."
	item = /obj/item/gun/blastcannon
	cost = 14							//High cost because of the potential for extreme damage in the hands of a skilled gas masked scientist.
	restricted_roles = list("Research Director", "Scientist")

/datum/uplink_item/role_restricted/alientech
	name = "Alien Research Disk"
	desc = "Технологический диск с терабайтом строго засекреченных технологий похитителей. \
			Просто вставьте в выбранную исследовательскую консоль и импортируйте файлы с диска. Из-за своего чужеродного характера для правильной работы может потребоваться несколько загрузок."
	item = /obj/item/disk/tech_disk/abductor
	cost = 10
	restricted_roles = list("Research Director", "Scientist", "Roboticist")

/datum/uplink_item/device_tools/brainwash_disk
	name = "Brainwashing Surgery Program"
	desc = "Диск с процедурой операции по промыванию мозгов, позволяющей внушить жертве нужную задачу. \
	Вставьте в операционную консоль, чтобы активировать процедуру."
	item = /obj/item/disk/surgery/brainwashing
	restricted_roles = list("Medical Doctor", "Roboticist")
	cost = 5
	blocked_round_types = list(ROUNDTYPE_DYNAMIC_LIGHT)

/datum/uplink_item/role_restricted/clown_bomb
	name = "Clown Bomb"
	desc = "Клоунская бомба — уморительное устройство для масштабных розыгрышей. Она оснащена регулируемым таймером \
			минимум на 60 секунд; её можно прикрутить к полу гаечным ключом, чтобы никто не смог \
			сдвинуть её. Бомба громоздкая и непереносная, поэтому при заказе вы получите компактный маяк, \
			который при активации телепортирует к себе саму бомбу. Учтите: бомбу \
			можно обезвредить, и кто-нибудь из экипажа может попытаться это сделать. \
			Ядро бомбы можно вытащить и вручную подорвать другой взрывчаткой."
	item = /obj/item/sbeacondrop/clownbomb
	cost = 10
	restricted_roles = list("Clown")

/datum/uplink_item/role_restricted/clowncar
	name = "Clown Car"
	desc = "Клоунский автомобиль — лучший транспорт для любого достойного клоуна! \
			Просто вставьте велосипедный сигнал, садитесь в машину и приготовьтесь к самой веселой поездке в своей жизни! \
			Вы можете таранить любых встреченных космонавтов и запихивать их в свою машину, похищать и запирать внутри до тех пор, пока \
			кто-нибудь не спасет их или им не удастся выползти. Старайтесь не врезаться в стены или торговые автоматы, поскольку подпружиненные сиденья \
			очень чувствительны. Теперь в комплекте защитная система разбрызгивания смазки — спасение от любой разъярённой говноСБ!"
	item = /obj/item/choice_beacon/vehicle/clown_car
	cost = 15
	restricted_roles = list("Clown")


/datum/uplink_item/role_restricted/honker
	name = "Dark H.O.N.K."
	desc = "Клоунский боевой мех с пусковыми установками для банановых шкурок и слезогранат, а также с незаменимым HoNkER BlAsT 5000."
	item = /obj/vehicle/sealed/mecha/combat/honker/dark/loaded
	cost = 20
	restricted_roles = list("Clown")

/datum/uplink_item/role_restricted/haunted_magic_eightball
	name = "Haunted Magic Eightball"
	desc = "Большинство магических шаров-восьмёрок — игрушки с игральными костями внутри. Это оккультное устройство выглядит так же, но обращается за ответами в мир духов. \
			Будьте осторожны, духи часто бывают капризными или просто засранцами. Чтобы использовать, просто произнесите свой вопрос вслух, а затем начните трясти."
	item = /obj/item/toy/eightball/haunted
	cost = 2
	restricted_roles = list("Curator")
	limited_stock = 1 //please don't spam deadchat

/datum/uplink_item/role_restricted/his_grace
	name = "His Grace"
	desc = "Невероятно опасное оружие, найденное на станции, охваченной серым приливом. После активации Он будет жаждать крови, и его нужно будет использовать для убийства, чтобы утолить эту жажду. \
	His Grace дарует своему владельцу постепенную регенерацию и полный иммунитет к оглушению, но будьте осторожны: если он слишком проголодается, его станет невозможно уронить, и в конечном итоге он убьет вас, если его не накормить. \
	Однако, если оставить его одного на достаточно долгое время, Он снова заснет. \
	Чтобы активировать Его Милость, просто откройте Его защёлку."
	item = /obj/item/his_grace
	cost = 20
	restricted_roles = list("Chaplain", "Assistant")
	hijack_only = TRUE //This is a murderbone weapon, as such, it should only be available in those scenarios.
	surplus = 5 //Very low chance to get it in a surplus crate even without being the chaplain

/datum/uplink_item/role_restricted/clockwork_slab
	name = "Clockwork Slab"
	desc = "Механическая скрижаль, воссозданная методом обратной разработки. Это точно хорошая идея?"
	item = /obj/item/clockwork/slab/traitor
	cost = 20
	player_minimum = 20
	refundable = TRUE
	restricted_roles = list("Chaplain")

/datum/uplink_item/role_restricted/arcane_tome
	name = "Arcane Tome"
	desc = "Копия нар'сианского тома. Наверное это плохая идея.."
	item = /obj/item/tome/traitor
	cost = 20
	player_minimum = 20
	refundable = TRUE
	restricted_roles = list("Chaplain")

/datum/uplink_item/role_restricted/explosive_hot_potato
	name = "Exploding Hot Potato"
	desc = "Картошка со взрывчаткой. При активации специальный механизм не даёт выпустить её из рук. \
			Если вы её держите, единственный способ избавиться от неё — ударить ею кого-нибудь другого: тогда она прицепится к нему."
	item = /obj/item/hot_potato/syndicate
	cost = 4
	restricted_roles = list("Cook", "Botanist", "Clown", "Mime")

/datum/uplink_item/role_restricted/strange_seeds_10pack
	name = "Pack of strange seeds"
	desc = "Загадочные семена, такие же странные, как и их название. Жуть. Поставляются большой партией."
	item = /obj/item/storage/box/strange_seeds_10pack
	cost = 10
	restricted_roles = list("Botanist")

/datum/uplink_item/role_restricted/ez_clean_bundle
	name = "EZ Clean Grenade Bundle"
	desc = "Ящик с тремя гранатами-очистителями по формуле торговой марки Waffle Co. Служит очистителем и наносит кислотный урон всем, кто стоит рядом. \
			Кислота действует только на существ, основанных на углероде."
	item = /obj/item/storage/box/syndie_kit/ez_clean
	cost = 6
	surplus = 20
	restricted_roles = list("Janitor")

/datum/uplink_item/role_restricted/goldenbox
	name = "Gold Toolbox"
	desc = "Позолоченный пластитановый ящик для инструментов. Внутри полный набор инструментов, включая мультитул с детектором ИИ, и боевые перчатки."
	item = /obj/item/storage/toolbox/plastitanium/gold_real
	cost = 4 // Has syndie tools + gloves + a robust weapon
	restricted_roles = list("Assistant", "Curator") //Curator due to this being made of gold - It fits the theme

/datum/uplink_item/role_restricted/oldtoolboxclean // this is the fourth item relating to toolboxes to be placed into this godforsaken bloated uplink
	name = "Ancient Toolbox"
	desc = "Легендарная модель ящика для инструментов, печально известная ассистентам повсюду. Этот ящик бьёт тем сильнее, чем больше в нём кредитов! Инструменты и изоляционные перчатки в комплекте."
	item = /obj/item/storage/toolbox/mechanical/old/clean
	cost = 2 // with eighteen credits you are still weaker than a desword and without any of its defenses -- the scary part comes from collaborating with allies for a fifty eight force toolbox oh fuck
	restricted_roles = list("Assistant")
	surplus = 0

/datum/uplink_item/role_restricted/mimery
	name = "Guide to Advanced Mimery Series"
	desc = "Классическая серия из двух частей о том, как отточить свои навыки пантомимы. Изучив серию, пользователь сможет создавать невидимые стены 3x1 и стрелять пулями из пальцев. \
			Очевидно, работает только для мимов."
	cost = 12
	item = /obj/item/storage/box/syndie_kit/mimery
	restricted_roles = list("Mime")

/datum/uplink_item/role_restricted/reticence
	name = "Reticence Exosuit"
	desc = "Бесшумный, быстрый и почти невидимый мимский боевой экзокостюм. Оснащается бесшумным пистолетом \
			и РЦД для возведения стен. Улучшен до уровня лёгкого боевого экзоскелета. Только для мимов."
	cost = 15
	item = /obj/vehicle/sealed/mecha/combat/reticence/loaded
	restricted_roles = list("Mime")

/datum/uplink_item/role_restricted/ultrahonkpins
	name = "Hilarious firing pin"
	desc = "Один боёк для агентов-клоунов: с ним любое оружие будет лишь хонкать при попытке выстрелить, если стрелок — не настоящий клоун! \
	Этот боёк также помогает вам правильно стрелять. Да благословит вас ХОНКОМ Хонкоматерь, агент."
	item = /obj/item/firing_pin/clown/ultra
	cost = 1
	restricted_roles = list("Clown")

/datum/uplink_item/role_restricted/pressure_mod
	name = "Kinetic Accelerator Pressure Mod"
	desc = "Комплект модификации, позволяющий кинетическим ускорителям наносить значительно больший урон, находясь в помещении. \
			Занимает 35% ёмкости модификаций."
	item = /obj/item/borg/upgrade/modkit/indoors
	cost = 5 //you need two for full damage, so total of 10 for maximum damage
	limited_stock = 2 //you can't use more than two!
	restricted_roles = list("Shaft Miner")

/datum/uplink_item/role_restricted/kitchen_gun
	name = "Kitchen Gun (TM)"
	desc = "Революционное чистящее средство калибра .45! Попрощайтесь с ежедневными пятнами и грязными поверхностями с помощью Kitchen Gun (TM)! \
	Всего три выстрела из Kitchen Gun (TM) — и всё засияет как новое! В комплект входят два дополнительных магазина!"
	cost = 10
	surplus = 40
	restricted_roles = list("Cook", "Janitor")
	item = /obj/item/storage/box/syndie_kit/kitchen_gun

/datum/uplink_item/role_restricted/kitchen_gun_ammo
	name = "Kitchen Gun (TM) .45 Magazine"
	desc = "Ещё восемь пуль для ещё восьми применений Kitchen Gun (TM)!"
	cost = 1
	restricted_roles = list("Cook", "Janitor")
	item = /obj/item/ammo_box/magazine/m45/kitchengun

/datum/uplink_item/role_restricted/magillitis_serum
	name = "Magillitis Serum Autoinjector"
	desc = "Одноразовый автоинъектор, содержащий экспериментальную сыворотку, вызывающую быстрый рост мышц у гоминид. \
			Побочные эффекты могут включать гипертрихоз, вспышки гнева и бесконечную тягу к бананам."
	item = /obj/item/reagent_containers/hypospray/medipen/magillitis
	cost = 8
	restricted_roles = list("Geneticist", "Chief Medical Officer")

/datum/uplink_item/role_restricted/modified_syringe_gun
	name = "Modified Syringe Gun"
	desc = "Шприц-пистолет, который стреляет инжекторами ДНК вместо обычных шприцев."
	item = /obj/item/gun/syringe/dna
	cost = 12
	restricted_roles = list("Geneticist", "Chief Medical Officer")

/datum/uplink_item/role_restricted/chemical_gun
	name = "Reagent Dartgun"
	desc = "Сильно модифицированный шприц-пистолет, способный синтезировать собственные химические дротики из загруженных реагентов. \
			Синтезирует один пробивной дротик на 10 единиц каждые 30 секунд, максимум пять. Вмещает 100 ед. реагентов."
	item = /obj/item/gun/chem
	cost = 10
	restricted_roles = list("Chemist", "Chief Medical Officer")

/datum/uplink_item/role_restricted/reverse_bear_trap
	name = "Reverse Bear Trap"
	desc = "Изобретательное орудие казни, надеваемое на голову — добровольно или насильно. Взведение запускает установленный на капкане кухонный таймер на 1 минуту. Когда время истечёт, створки капкана \
	резко разойдутся, разрывая челюсти жертвы и мгновенно убивая её. Чтобы взвести устройство, атакуйте им человека без головного убора: вы наденете его на голову жертвы \
	за три секунды непрерывного действия."
	cost = 5
	item = /obj/item/reverse_bear_trap
	restricted_roles = list("Clown")

/datum/uplink_item/role_restricted/reverse_revolver
	name = "Reverse Revolver"
	desc = "Револьвер, который всегда стреляет в своего владельца. \"Случайно\" уроните оружие и наблюдайте, как жадные корпоративные свиньи разносят себе мозги по всей стене. \
	Сам револьвер настоящий. Нормально стрелять из него могут только неуклюжие люди и клоуны. Поставляется в коробке с объятиями. Хонк."
	cost = 5
	item = /obj/item/storage/box/hug/reverse_revolver
	restricted_roles = list("Clown")

/datum/uplink_item/role_restricted/taeclowndo_shoes
	name = "Tae-clown-do Shoes"
	desc = "Пара туфель для лучших агентов Хонк-Родины. Пока вы их носите, они даруют мастерство таэ-клоун-до и несколько приёмов хонк-фу."
	cost = 7
	item = /obj/item/clothing/shoes/clown_shoes/taeclowndo
	restricted_roles = list("Clown")

/datum/uplink_item/role_restricted/emitter_cannon
	name = "Emitter Cannon"
	desc = "Небольшой излучатель в корпусе оружия. Из-за ограничений размера и требований безопасности полного заряда хватает лишь примерно на десять выстрелов."
	cost = 10 //Low ammo, and deals same as 10mm but emp-able // BLIEMOOD EDIT this rofl about same as 10 mm was fixed, robust weapon
	item = /obj/item/gun/energy/emitter
	restricted_roles = list("Chief Engineer", "Station Engineer", "Atmospheric Technician")

/datum/uplink_item/role_restricted/crushmagboots
	name = "Crushing Magboots"
	desc = "Пара сверхмощных магнитных ботинок, которые раздавят любого, по кому вы пройдёте."
	cost = 2
	item = /obj/item/clothing/shoes/magboots/crushing
	restricted_roles = list("Chief Engineer", "Station Engineer", "Atmospheric Technician")

/datum/uplink_item/role_restricted/turretbox
	name = "Disposable Sentry Gun"
	desc = "Одноразовая система развёртывания турели, искусно замаскированная под ящик для инструментов. Для активации используйте гаечный ключ."
	item = /obj/item/storage/toolbox/emergency/turret
	cost = 5
	restricted_roles = list("Station Engineer")

/datum/uplink_item/role_restricted/combat_rcd
	name = "Syndicate RCD"
	desc = "Специальный РЦД, способный разрушать укреплённые стены и вмещающий 500 единиц материи вместо 100."
	cost = 6
	item = /obj/item/construction/rcd/combat
	restricted_roles = list("Chief Engineer", "Station Engineer", "Atmospheric Technician")

/datum/uplink_item/role_restricted/gbs
	name = "GBS virus bottle"
	desc = "Бутылка с культурой гравитокинетического бипотенциального SADS, также известного как GBS — чрезвычайно смертоносного вируса."
	item = /obj/item/reagent_containers/glass/bottle/gbs
	cost = 12
	surplus = 0
	hijack_only = TRUE

/datum/uplink_item/role_restricted/energizedfireaxe
	name = "Energized Fire Axe"
	desc = "Пожарный топор со встроенным в него мощным энергетическим зарядом. При ударе кого-то, пока он заряжен, он отбросит его назад и на короткое время оглушит, но для повторного заряда потребуется некоторое время. Он также намного острее обычного топора и может пробить легкую броню."
	item = /obj/item/fireaxe/energized
	cost = 4
	restricted_roles = list("Chief Engineer", "Station Engineer", "Atmospheric Technician")

/datum/uplink_item/role_restricted/KS23
	name = "KS-23 shotgun"
	desc = "Военные преступления – это весело!"
	item = /obj/item/gun/ballistic/shotgun/KS23/Inquisitor
	cost = 5
	restricted_roles = list("Chaplain")

/datum/uplink_item/role_restricted/slug23
	name = "KS-23 slug box"
	desc = "8 свинцовых пуль."
	item = /obj/item/ammo_box/slug23
	cost = 1
	restricted_roles = list("Chaplain")

/datum/uplink_item/role_restricted/slug_rubber23
	name = "KS-23 rubber slug box"
	desc = "8 резиновых пуль."
	item = /obj/item/ammo_box/slug_rubber23
	cost = 1
	restricted_roles = list("Chaplain")

/datum/uplink_item/role_restricted/buckshot23
	name = "KS-23 buckshot box"
	desc = "8 картечных патронов."
	item = /obj/item/ammo_box/buckshot23
	cost = 1
	restricted_roles = list("Chaplain")

/datum/uplink_item/role_restricted/rubbershot23
	name = "KS-23 rubbershot box"
	desc = "8 патронов с резиновой дробью."
	item = /obj/item/ammo_box/rubbershot23
	cost = 1
	restricted_roles = list("Chaplain")
