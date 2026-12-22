
/*
	Uplink Items:
	Unlike categories, uplink item entries are automatically sorted alphabetically on server init in a global list,
	When adding new entries to the file, please keep them sorted by category.
*/

// Role-specific items

/datum/uplink_item/role_restricted/ancient_jumpsuit
	name = "Ancient Jumpsuit"
	desc = "Старый, рваный комбинезон, который не принесет вам абсолютно никакой пользы. Он наполняет владельца странным желанием выпалить «слава»."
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
	desc = "Узкоспециализированное оружие, Взрывная Пушка, на самом деле относительно простое. Он содержит насадку для перепускного клапана резервуара, прикрепленную к угловой трубе, специально сконструированной \
			, выдерживающей экстремальное давление и температуру, и имеет механический триггер для срабатывания перепускного клапана. По сути, он превращает взрывную силу бомбы в узкоугольную взрывную волну \
			\"снаряд\". Начинающие учёные могут найти это весьма полезным, так как принуждение ударной волны давления под узким углом, по-видимому, способно обойти любую причуду физики, \
			запрещает взрывные действия на расстоянии выше определенного расстояния, позволяя устройству использовать теоретическую мощность бомбы с передаточным клапаном вместо фактической мощности."
	item = /obj/item/gun/blastcannon
	cost = 14							//High cost because of the potential for extreme damage in the hands of a skilled gas masked scientist.
	restricted_roles = list("Research Director", "Scientist")

/datum/uplink_item/role_restricted/alientech
	name = "Alien Research Disk"
	desc = "Технологический диск, содержащий терабайт строго конфиденциальной информации о похитителях. \
			Просто вставьте в выбранную исследовательскую консоль и импортируйте файлы с диска. Из-за своего чужеродного характера для правильной работы может потребоваться несколько загрузок."
	item = /obj/item/disk/tech_disk/abductor
	cost = 10
	restricted_roles = list("Research Director", "Scientist", "Roboticist")

/datum/uplink_item/device_tools/brainwash_disk
	name = "Brainwashing Surgery Program"
	desc = "Диск, содержащий процедуру проведения операции по «промыванию мозгов», позволяющую имплантировать цель в цель. \
	Вставьте в операционную консоль, чтобы активировать процедуру."
	item = /obj/item/disk/surgery/brainwashing
	restricted_roles = list("Medical Doctor", "Roboticist")
	cost = 5
	blocked_round_types = list(ROUNDTYPE_DYNAMIC_LIGHT)

/datum/uplink_item/role_restricted/clown_bomb
	name = "Clown Bomb"
	desc = "Бомба-клоун — забавное устройство, способное устраивать массовые розыгрыши. Он оснащен регулируемым таймером \
			минимум на 60 секунд и может быть прикреплен к полу с помощью гаечного ключа, чтобы предотвратить перемещение \
			. Бомба громоздкая, ее невозможно переместить; При заказе этого предмета вам будет доставлен маяк меньшего размера \
			, который телепортирует к нему настоящую бомбу при активации. Обратите внимание, что эту бомбу \
			можно обезвредить, и некоторые экипажи могут попытаться это сделать. \
			Ядро бомбы можно вырвать и взорвать вручную с помощью другой взрывчатки."
	item = /obj/item/sbeacondrop/clownbomb
	cost = 10
	restricted_roles = list("Clown")

/datum/uplink_item/role_restricted/clowncar
	name = "Clown Car"
	desc = "Автомобиль-клоун — лучший способ передвижения для любого достойного клоуна! \
			Просто вставьте велосипедный сигнал, садитесь в машину и приготовьтесь к самой веселой поездке в своей жизни! \
			Вы можете таранить любых встреченных космонавтов и запихивать их в свою машину, похищать и запирать внутри до тех пор, пока \
			кто-нибудь не спасет их или им не удастся выползти. Старайтесь не врезаться в стены или торговые автоматы, поскольку подпружиненные сиденья \
			очень чувствительны. Теперь с нашим включенным в комплект защитным механизмом смазки, который защитит вас от любого злого дерьма!"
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
	desc = "Большинство волшебных восьмерок представляют собой игрушки с кубиками внутри. Хотя внешне это оккультное устройство идентично безобидным игрушкам, оно проникает в духовный мир, чтобы найти ответы. \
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
	Чтобы активировать Его Милость, просто разблокируйте Его."
	item = /obj/item/his_grace
	cost = 20
	restricted_roles = list("Chaplain", "Assistant")
	hijack_only = TRUE //This is a murderbone weapon, as such, it should only be available in those scenarios.
	surplus = 5 //Very low chance to get it in a surplus crate even without being the chaplain

/datum/uplink_item/role_restricted/clockwork_slab
	name = "Clockwork Slab"
	desc = "Реверс-инжиниринг часового механизма. Это действительно хорошая идея?"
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
	desc = "Картошка, начиненная взрывчаткой. При активации срабатывает специальный механизм, предотвращающий его падение. \
			Единственный способ избавиться от него, если вы его держите, — это атаковать им кого-то другого, в результате чего он вместо этого прицепится к этому человеку."
	item = /obj/item/hot_potato/syndicate
	cost = 4
	restricted_roles = list("Cook", "Botanist", "Clown", "Mime")

/datum/uplink_item/role_restricted/strange_seeds_10pack
	name = "Pack of strange seeds"
	desc = "Таинственные семена, столь же странные, как следует из их названия. Жуткий. Они приходят в большом количестве"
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
	desc = "Ящик для инструментов из позолоченного пластика. В комплект поставки входит полный набор инструментов, включая мультитул-детектор ИИ и боевые перчатки."
	item = /obj/item/storage/toolbox/plastitanium/gold_real
	cost = 4 // Has syndie tools + gloves + a robust weapon
	restricted_roles = list("Assistant", "Curator") //Curator due to this being made of gold - It fits the theme

/datum/uplink_item/role_restricted/oldtoolboxclean // this is the fourth item relating to toolboxes to be placed into this godforsaken bloated uplink
	name = "Ancient Toolbox"
	desc = "Знаменитый дизайн ящика для инструментов, известный повсюду помощниками. Этот дизайн был специально создан для того, чтобы становиться тем надежнее, чем больше в нем кредитов! В комплект входят инструменты и изолирующие перчатки."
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
	desc = "Единственный боек, созданный для агентов-клоунов. Этот боек заставляет сигналить при выстреле любой пистолет, если только это не настоящий клоун! \
	Этот ударник также помогает правильно стрелять. Пусть HonkMother посигналит вам, агент."
	item = /obj/item/firing_pin/clown/ultra
	cost = 1
	restricted_roles = list("Clown")

/datum/uplink_item/role_restricted/pressure_mod
	name = "Kinetic Accelerator Pressure Mod"
	desc = "Комплект модификации, позволяющий кинетическим ускорителям наносить значительно больший урон, находясь в помещении. \
			Занимает 35% мощности мода."
	item = /obj/item/borg/upgrade/modkit/indoors
	cost = 5 //you need two for full damage, so total of 10 for maximum damage
	limited_stock = 2 //you can't use more than two!
	restricted_roles = list("Shaft Miner")

/datum/uplink_item/role_restricted/kitchen_gun
	name = "Kitchen Gun (TM)"
	desc = "Революционное чистящее средство калибра .45! Попрощайтесь с ежедневными пятнами и грязными поверхностями с помощью Kitchen Gun (TM)! \
	Всего три выстрела из Kitchen Gun (TM), и он засияет как новый! В комплект входят две дополнительные обоймы для боеприпасов!"
	cost = 10
	surplus = 40
	restricted_roles = list("Cook", "Janitor")
	item = /obj/item/storage/box/syndie_kit/kitchen_gun

/datum/uplink_item/role_restricted/kitchen_gun_ammo
	name = "Kitchen Gun (TM) .45 Magazine"
	desc = "Дополнительные восемь пуль за дополнительные восемь использований Kitchen Gun (TM)!"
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
	desc = "Сильно модифицированный шприц-пистолет, способный синтезировать собственные химические дротики с использованием входных реагентов. \
			Синтезирует один дротик на 10 единиц каждые 30 секунд, максимум до пяти. Вмещает 100 ед. реагентов."
	item = /obj/item/gun/chem
	cost = 10
	restricted_roles = list("Chemist", "Chief Medical Officer")

/datum/uplink_item/role_restricted/reverse_bear_trap
	name = "Reverse Bear Trap"
	desc = "Гениальное устройство казни, надеваемое (или надеваемое) на голову. При постановке на охрану включается кухонный таймер на 1 минуту, установленный на медвежьей ловушке. Когда он взорвется, челюсти ловушки \
	резко раскроются, мгновенно убивая любого, кто носит ее, разрывая челюсти пополам. Чтобы вооружиться, атакуйте им кого-нибудь, пока он не носит головного убора, и вы нанесете его на его голову \
	через три секунды без перерыва."
	cost = 5
	item = /obj/item/reverse_bear_trap
	restricted_roles = list("Clown")

/datum/uplink_item/role_restricted/reverse_revolver
	name = "Reverse Revolver"
	desc = "Револьвер, который всегда стреляет в своего владельца. \"Случайно\" уроните оружие и наблюдайте, как жадные корпоративные свиньи разносят себе мозги по всей стене. \
	Сам револьвер на самом деле настоящий. Только неуклюжие люди и клоуны могут из него нормально стрелять. Поставляется в коробке для объятий. Посигнальте."
	cost = 5
	item = /obj/item/storage/box/hug/reverse_revolver
	restricted_roles = list("Clown")

/datum/uplink_item/role_restricted/taeclowndo_shoes
	name = "Tae-clown-do Shoes"
	desc = "Пара обуви для самых элитных агентов Родины. Пока их носят, они позволяют освоить тэклоундо с некоторыми движениями хонк-фу."
	cost = 7
	item = /obj/item/clothing/shoes/clown_shoes/taeclowndo
	restricted_roles = list("Clown")

/datum/uplink_item/role_restricted/emitter_cannon
	name = "Emitter Cannon"
	desc = "Небольшой излучатель, встроенный в корпус пистолета, соответствует ограничениям по размеру и безопасности: при полной зарядке он может выстрелить только около десяти раз."
	cost = 10 //Low ammo, and deals same as 10mm but emp-able // BLIEMOOD EDIT this rofl about same as 10 mm was fixed, robust weapon
	item = /obj/item/gun/energy/emitter
	restricted_roles = list("Chief Engineer", "Station Engineer", "Atmospheric Technician")

/datum/uplink_item/role_restricted/crushmagboots
	name = "Crushing Magboots"
	desc = "Пара сверхпрочных магических сапог, которые раздавят любого, по кому вы пройдете."
	cost = 2
	item = /obj/item/clothing/shoes/magboots/crushing
	restricted_roles = list("Chief Engineer", "Station Engineer", "Atmospheric Technician")

/datum/uplink_item/role_restricted/turretbox
	name = "Disposable Sentry Gun"
	desc = "Одноразовая система развертывания турели, искусно замаскированная под ящик для инструментов, функциональна."
	item = /obj/item/storage/toolbox/emergency/turret
	cost = 5
	restricted_roles = list("Station Engineer")

/datum/uplink_item/role_restricted/combat_rcd
	name = "Syndicate RCD"
	desc = "Специальное УЗО, способное разрушать усиленные стены и имеющее 500 единиц материи вместо 100."
	cost = 6
	item = /obj/item/construction/rcd/combat
	restricted_roles = list("Chief Engineer", "Station Engineer", "Atmospheric Technician")

/datum/uplink_item/role_restricted/gbs
	name = "GBS virus bottle"
	desc = "Бутылка, содержащая гравитокинетическую бипотенциальную культуру SADS. Также известный как GBS, чрезвычайно смертельный вирус."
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
	desc = "8 картечи."
	item = /obj/item/ammo_box/buckshot23
	cost = 1
	restricted_roles = list("Chaplain")

/datum/uplink_item/role_restricted/rubbershot23
	name = "KS-23 rubbershot box"
	desc = "8 патронов с резиновой дробью."
	item = /obj/item/ammo_box/rubbershot23
	cost = 1
	restricted_roles = list("Chaplain")
