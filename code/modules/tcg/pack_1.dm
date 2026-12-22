/datum/tcg_card/pack_1
	pack = 'icons/obj/tcg/pack_1.dmi'

//COMMAND

/datum/tcg_card/pack_1/captain
	name = "Captain"
	desc = "НаноТрейзен нанимает капитана на каждую станцию. Однако большую часть времени они просто пьют ключ желания и защищают диск."
	rules = "Human. Tap this card for 1 mana: inflict -1/-1 to an opposing creature card."
	icon_state = "captain"

	mana_cost = 7
	attack = 5
	health = 5

	faction = "Command"
	rarity = "Epic"
	card_type = "Unit"

/datum/tcg_card/pack_1/captain_hardsuit
	name = "Apadyne Technologies Mk.2 R.I.O.T. Suit (Captain's Version)"
	desc = "Сильно модифицированный Apadyne Technologies Mk.2 R.I.O.T. Костюм, перестроенный и переоборудованный в соответствии с высочайшими стандартами НаноТрейзен для передачи капитанам станций."
	rules = "On equip: Equipped unit gains +1/+1 for one turn"
	icon_state = "captain_hardsuit"

	mana_cost = 3
	attack = -1
	health = 5

	faction = "Command"
	rarity = "Legendary"
	card_type = "Equipment"

/datum/tcg_card/pack_1/hop
	name = "Head of Personnel"
	desc = "Глава грузового и сервисного отделов, страж всякого доступа и милый, но тупой приятель Яна."
	rules = "Human. Blocker. Once per turn: A friendly card of your choice attacks twice."
	icon_state = "hop"

	mana_cost = 7
	attack = 4
	health = 3

	faction = "Command"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/ian_hop
	name = "Head of Ians"
	desc = "Что может быть лучше корги? Корги со всем доступом и шапкой HoP!"
	rules = "On summon: Summon a Command unit for free."
	icon_state = "hop_ian"

	mana_cost = 5
	attack = 0
	health = 4

	faction = "Command"
	rarity = "Epic"
	card_type = "Unit"

/datum/tcg_card/pack_1/cmo
	name = "Chief Medical Officer"
	desc = "Ожидается, что директор медицинского отдела, директор по маркетингу, будет поддерживать стандарты своих подчиненных."
	rules = "Human. Whenever a Medical unit gains power, it gains +1 more."
	icon_state = "cmo"

	mana_cost = 5
	attack = 4
	health = 4

	faction = "Command"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/cmo_suit
	name = "DeForest Medical Corporation 'Lifesaver' Carapace"
	desc = "Усовершенствованный вакуумный костюм, предназначенный для персонала скорой медицинской помощи. Особенности включают в себя встроенный медицинский интерфейс и усовершенствованные медицинские перчатки."
	rules = "Tap this card: Re-equip 'DeForest Medical Corporation 'Lifesaver' Carapace' on a different friendly creature"
	icon_state = "cmo_hardsuit"

	mana_cost = 3
	attack = 1
	health = 3

	faction = "Command"
	rarity = "Rare"
	card_type = "Equipment"

/datum/tcg_card/pack_1/hos
	name = "Head of Security"
	desc = "НаноТрейзен нанимает большинство руководителей персонала на основании их дружелюбности, умения разрешать конфликты, способности справляться с ситуациями с высокими ставками, человечности и желания учиться. Руководителям службы безопасности нужно только высшее образование."
	rules = "Human. All opponent's cards cost 1 more until Head Of Security is removed from the battlefield."
	icon_state = "hos"

	mana_cost = 7
	attack = 4
	health = 4

	faction = "Command"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/hos_suit
	name = "Apadyne Technologies 'Tyrant' Class Hardshell"
	desc = "Отличительная форма Hardshell класса Tyrant обусловлена, в частности, большим количеством кевларового армирования и абляционным слоем брони. Возможно, что еще более важно, это также выглядит круто."
	rules = "Grant the equipped card Fury."
	icon_state = "hos_hardsuit"

	mana_cost = 6
	attack = 4
	health = 2

	faction = "Command"
	rarity = "Epic"
	card_type = "Equipment"

/datum/tcg_card/pack_1/ce
	name = "Chief Engineer"
	desc = "Главный инженер отвечает за поддержание электропитания и исправности станции. Большинство CE обычно не справляются с этой задачей."
	rules = "Human. Protect a friendly card from one spell."
	icon_state = "ce"

	mana_cost = 6
	attack = 3
	health = 6

	faction = "Command"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/ce_suit
	name = "Nakamura Engineering R.I.G.Suit (Advanced)"
	desc = "Обновленная версия R.I.G.Suit от Nakamura Engineering, оснащенная усовершенствованной радиационной защитой и дополнительной броней."
	rules = "On equip: Equipped creature is protected from one spell."
	icon_state = "ce_hardsuit"

	mana_cost = 3
	attack = 0
	health = 3

	faction = "Command"
	rarity = "Rare"
	card_type = "Equipment"

/datum/tcg_card/pack_1/rd
	name = "Research Director"
	desc = "Директор по исследованиям является главой научного отдела и отвечает за руководство исследованиями."
	rules = "Human. All Science card activate their effects twice."
	icon_state = "rd"

	mana_cost = 7
	attack = 2
	health = 5

	faction = "Command"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/rd_suit
	name = "Nakamura Engineering B.O.M.B.Suit"
	desc = "Костюм B.O.M.B.Nakamura Engineering представляет собой инновационную комбинацию костюма R.I.G.Suit и костюма-бомбы, идеально подходящую для исследования токсинов."
	rules = "Reduces all incoming damage for 1. Does not work if damage is lethal."
	icon_state = "rd_hardsuit"

	mana_cost = 3
	attack = 0
	health = 0

	faction = "Command"
	rarity = "Rare"
	card_type = "Equipment"


//COMMAND END

//SILICONS

/datum/tcg_card/pack_1/ai
	name = "AI"
	desc = "Последнее поколение сверхсекретного проекта искусственного интеллекта NT, на этот раз с настоящим человеческим мозгом в банке! Но не говорите об этом прессе."
	rules = "Asimov. All silicon cards gain +1/0 while this creature is alive."
	icon_state = "ai"

	mana_cost = 5
	attack = 3
	health = 6

	faction = "Silicon"
	rarity = "Epic"
	card_type = "Unit"

/datum/tcg_card/pack_1/pai
	name = "Personal AI Device"
	desc = "Персональные ИИ-устройства могут принимать форму множества домашних питомцев, обеспечивая своим владельцам ощущение домашнего комфорта и дружеского общения."
	rules = "Asimov. Taunt."
	icon_state = "pai"

	mana_cost = 2
	attack = 1
	health = 1

	faction = "Silicon"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/cyborg
	name = "Cyborg"
	desc = "Созданные в рамках первого вторжения человечества в искусственный интеллект, оригинальные модели киборгов использовали органические части вместо сложного искусственного мозга."
	rules = "Asimov."
	icon_state = "borg_basic"

	mana_cost = 2
	attack = 3
	health = 3

	faction = "Silicon"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/cyborg_clown
	name = "Cyborg (Clown Shell)"
	desc = "Оболочка клоуна — это новая разработка в технологии киборгов, созданная для того, чтобы запечатлеть радостные шутки станционного клоуна в более жуткой и тревожной форме."
	rules = "Asimov. Taunt."
	icon_state = "borg_clown"

	mana_cost = 2
	attack = 2
	health = 4

	faction = "Silicon"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/cyborg_engi
	name = "Cyborg (Engineering Shell)"
	desc = "Обычное явление на станциях НаноТрейзен. Инженерные оболочки поддерживают критически важные системы станции в опасных условиях."
	rules = "Asimov."
	icon_state = "borg_engi"

	mana_cost = 2
	attack = 4
	health = 2

	faction = "Silicon"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/cyborg_sec
	name = "Cyborg (Security Shell)"
	desc = "После инцидента в 2554 году Security Cyborg Shell был в одностороннем порядке прекращен и заменен Миротворцем. Тем не менее, многие подразделения остаются на вооружении различных других организаций, таких как частные вооруженные силы."
	rules = "Asimov. Can attack humans, but deals only 1 damage."
	icon_state = "borg_sec"

	mana_cost = 6
	attack = 4
	health = 2

	faction = "Silicon"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/cyborg_sec
	name = "Cyborg (Peacekeeper Shell)"
	desc = "После одностороннего прекращения использования Security Shell в 2554 году после массовых сообщений о насилии киборгов над людьми, Peacekeeper Shell был введен в качестве временного решения до тех пор, пока проблемы не будут решены."
	rules = "Asimov. Tap this card: Restore 2 health for a friendly creature."
	icon_state = "borg_peace"

	mana_cost = 2
	attack = 4
	health = 3

	faction = "Silicon"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/cyborg_med
	name = "Cyborg (Medical Shell)"
	desc = "Современная медицинская оболочка для тех случаев, когда биологическая жизнь просто не может позаботиться о себе. Поставляется со встроенным хирургическим оборудованием и всеми лечебными леденцами, которые вы только можете пожелать."
	rules = "Asimov. Loses 1 power for every Human on opponent's field."
	icon_state = "borg_med"

	mana_cost = 2
	attack = 4
	health = 3

	faction = "Silicon"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/cyborg_service
	name = "Cyborg (Service Shell)"
	desc = "Иногда киборгу просто нужно проявить немного яркости, понимаешь?"
	rules = "Asimov. Gains +2/+2 when it's the only card on your field."
	icon_state = "borg_service"

	mana_cost = 1
	attack = 0
	health = 1

	faction = "Silicon"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/cyborg_janitor
	name = "Cyborg (Custodial Shell)"
	desc = "Мощная и мощная чистящая машина. Они существуют для того, чтобы удалять пятна, мусор и навсегда заменять светильники. По закону Союз дворников обязан заявить, что эти машины не являются заменой дворника из плоти и крови."
	rules = "Asimov. After tapping this card, tap an opponent's Human card as well."
	icon_state = "borg_janitor"

	mana_cost = 2
	attack = 1
	health = 3

	faction = "Silicon"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/cyborg_miner
	name = "Cyborg (Mining Shell)"
	desc = "Оснащенный буром и гусеницами, Mining Shell способен выдерживать суровые условия добычи полезных ископаемых, будь то на адской поверхности Индешифрес или в безмолвном вакууме пояса астероидов."
	rules = "Asimov. Gain 1 additional mana every turn."
	icon_state = "borg_miner"

	mana_cost = 2
	attack = 3
	health = 1

	faction = "Silicon"
	rarity = "Rare"
	card_type = "Unit"

//SILICONS END

//CIVILIANS

/datum/tcg_card/pack_1/assistant
	name = "Assistant"
	desc = "Самая низкая лестница на лестнице занятости НаноТрейзен. Помощники нанимаются для помощи в выполнении задач, которые считаются «слишком черными для роботов»."
	rules = "Greytide."
	icon_state = "assistant"

	mana_cost = 1
	attack = 1
	health = 1

	faction = "Civilian"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/greytider
	name = "Greytider"
	desc = "Самая низкая лестница на лестнице занятости НаноТрейзен. Помощники нанимаются для помощи в выполнении задач, которые считаются «слишком черными для роботов»."
	rules = "Greytide. Instead of getting +1/+1 on the first turn, get it permanently."
	icon_state = "greytider"

	mana_cost = 1
	attack = 2
	health = 1

	faction = "Civilian"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/bartender
	name = "Bartender"
	desc = "До появления на станции психологов бармен облегчал горести и страхи многих сотрудников. Помните, всегда пейте ответственно."
	rules = ""
	icon_state = "bartender"

	mana_cost = 3
	attack = 3
	health = 2

	faction = "Civilian"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/botanist
	name = "Botanist"
	desc = "Ботаник отвечает за то, чтобы запасы продовольствия на станции были здоровыми и желательно не пропитанными галлюциногенами."
	rules = ""
	icon_state = "botanist"

	mana_cost = 1
	attack = 1
	health = 4

	faction = "Civilian"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/botanist
	name = "Botanist"
	desc = "Ботаник отвечает за то, чтобы запасы продовольствия на станции были здоровыми и желательно не пропитанными галлюциногенами."
	rules = ""
	icon_state = "botanist"

	mana_cost = 1
	attack = 1
	health = 4

	faction = "Civilian"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/chaplain
	name = "Chaplain"
	desc = "На каждой станции должен быть свой капеллан для религиозных целей. Ключевое слово «Должен»."
	rules = "Holy"
	icon_state = "chaplain"

	mana_cost = 2
	attack = 2
	health = 3

	faction = "Civilian"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/inquisitor
	name = "Inquisitor's Hardsuit"
	desc = "НаноТрейзен официально не верит в магию призраков или во что-то, что нельзя решить с помощью науки. Когда вы увидите, что кто-то появляется в одном из них, пусть это напомнит вам об этом факте."
	rules = "Holy. First Strike."
	icon_state = "inquisitor"

	mana_cost = 4
	attack = 2
	health = 2

	faction = "Civilian"
	rarity = "Epic"
	card_type = "Equipment"

/datum/tcg_card/pack_1/janitor
	name = "Janitor"
	desc = "Истинное свидетельство тщетности того, что они убирают, убирают и убирают, зная, что у них нет никакой возможности очистить все это. И все же они упорствуют, зная, что без них команда просто поддалась бы своей низменной животной природе."
	rules = "Taunt"
	icon_state = "janitor"

	mana_cost = 1
	attack = 1
	health = 1

	faction = "Civilian"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/lawyer
	name = "Internal Affairs Agent"
	desc = "НаноТрейзен знает цену хорошему юристу. Вот почему они все усердно работают в наших домашних офисах, защищая нас от легкомысленных трудовых исков со стороны ленивых и нехороших сотрудников, которым следует усердно работать, а не бездельничать, читая коллекционные карточки."
	rules = "When an opponent attacks with a creature with 3 or more power this card gains Taunt."
	icon_state = "lawyer"

	mana_cost = 2
	attack = 0
	health = 4

	faction = "Civilian"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/clown
	name = "Clown"
	desc = "На борту каждой станции НаноТрейзен есть клоун, поскольку высшее командование считает, что источник развлечений уменьшит количество убийств-самоубийств на борту Вращающихся станций. Результаты этой гипотезы пока еще не доказаны."
	rules = "Taunt. When killed, attacking creature dies as well"
	icon_state = "clown"

	mana_cost = 3
	attack = 2
	health = 4

	faction = "Civilian"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/clown_hardsuit
	name = "HONK Ltd. Entertainment Voidsuit"
	desc = "Самый продвинутый костюм клоуна, производимый HONK Ltd., Entertainment Voidsuit, разработан, чтобы выдерживать экстремальные условия, сохраняя при этом эстетику, ожидаемую от клоунов."
	rules = "Give the equipped unit Taunt."
	icon_state = "clown_hardsuit"

	mana_cost = 2
	attack = 1
	health = 5

	faction = "Civilian"
	rarity = "Legendary"
	card_type = "Equipment"

/datum/tcg_card/pack_1/mime
	name = "Mime"
	desc = "Если вы обратите внимание на мима, который вы можете совершить, чтобы совершить турне без молчания на фасаде. Это трагическое зрелище."
	rules = "Tap this card: Pick an opponent's card and nullify it's effect until it leaves play."
	icon_state = "mime"

	mana_cost = 1
	attack = 2
	health = 1

	faction = "Civilian"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/cook
	name = "Cook"
	desc = "Каждый шеф-повар НаноТрейзен при приеме на работу обучается трём кухням по своему выбору, а также тщательно охраняемому секрету приготовления пищи в закрытых помещениях."
	rules = "First Strike. When attacked, gain +1/0."
	icon_state = "cook"

	mana_cost = 3
	attack = 3
	health = 2

	faction = "Civilian"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/curator
	name = "Curator"
	desc = "В опросах НаноТрейзен Куратор признан самой бессмысленной работой на станции, что вызвало гнев профсоюза Кураторов. К счастью, нам не нужно их слушать."
	rules = "On Summon: Draw a card. If it's a spell, discard it."
	icon_state = "curator"

	mana_cost = 2
	attack = 1
	health = 1

	faction = "Civilian"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/ian
	name = "Ian"
	desc = "Этот очаровательный корги стал для многих де-факто талисманом Вращающихся станций. Он бывает разных форм, разных размеров и форм, но он по-прежнему такой же милый. Стирать вручную."
	rules = "Holy. Taunt."
	icon_state = "ian"

	mana_cost = 3
	attack = 0
	health = 2

	faction = "Civilian"
	rarity = "Rare"
	card_type = "Unit"

//CIVILIAN END

//SECURITY

/datum/tcg_card/pack_1/sec_officer
	name = "Security Officer"
	desc = "«НаноТрейзен» хотела бы напомнить всем сотрудникам о необходимости поддержки службы безопасности станции; помни, мальчики в красном защитят тебя!"
	rules = "Squad Tactics."
	icon_state = "officer"

	mana_cost = 3
	attack = 2
	health = 2

	faction = "Security"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/warden
	name = "Warden"
	desc = "Смотрителю поручено совершить титанический (и тщетный) подвиг: защитить арсенал и бриг и никогда не покидать свой пост, независимо от ситуации."
	rules = "Squad Tactics. Blocker."
	icon_state = "warden"

	mana_cost = 4
	attack = 2
	health = 4

	faction = "Security"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/detective
	name = "Security Officer"
	desc = "НаноТрейзен нанимает только лучших детективов для расследования преступлений на наших станциях. Склонность к сигаретам и устаревшей моде не является обязательной, но приветствуется."
	rules = "Deadeye."
	icon_state = "detective"

	mana_cost = 5
	attack = 3
	health = 2

	faction = "Security"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/officer_ethereal
	name = "Security Officer(Ethereal)"
	desc = "Обученный офицер с оборудованием BlueShift. Подожди, он красный мальчик или синий?"
	rules = "Squad Tactics. On summon: This character can't be attacked for the first turn."
	icon_state = "officer_ethereal"

	mana_cost = 6
	attack = 4
	health = 4

	faction = "Security"
	rarity = "Rare"
	card_type = "Unit"

//SECURITY END

//RESEARCH AND DEVELOPMENT

/datum/tcg_card/pack_1/scientist
	name = "Scientist"
	desc = "Слухи о том, что НаноТрейзен нанимает «сумасшедших ученых», сильно преувеличены. Учёных регулярно проверяют, чтобы убедиться, что их безумие остаётся в допустимых пределах."
	rules = "When this card is targeted by an opponent's single target spell you gain 1 lifeshard."
	icon_state = "scientist"

	mana_cost = 4
	attack = 1
	health = 2

	faction = "Research"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/scientist_moth
	name = "Scientist(Moth)"
	desc = "Мотыльки — обычное явление в исследовательских отделах НаноТрейзен, выступая в качестве неотъемлемых идей для новых дизайнов одежды и инноваций в освещении."
	rules = ""
	icon_state = "scientist_moth"

	mana_cost = 1
	attack = 2
	health = 2

	faction = "Research"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/roboticist
	name = "Roboticist"
	desc = "Работа робототехника настолько близка, насколько НаноТрейзен юридически позволяет своим сотрудникам приходить к некромантии."
	rules = "If a Asimov card on your side of the field is destroyed you may pay 2 mana and tap this card: Return that card to your hand."
	icon_state = "roboticist"

	mana_cost = 3
	attack = 2
	health = 2

	faction = "Research"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/monkey
	name = "Monkey"
	desc = "НаноТрейзен стремится прекратить испытания на животных к 2570 году в соответствии с новым законодательством TerraGov. Это будет заменено более этичными решениями, такими как компьютерное моделирование или экспериментирование с помощниками."
	rules = "Greytide. This card is considered Human with a Geneticist on your side of the field."
	icon_state = "monkey"

	mana_cost = 1
	attack = 1
	health = 1

	faction = "Research"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/geneticist
	name = "Geneticist"
	desc = "Генетикам поручено манипулировать ДНК человека для получения особых эффектов. НаноТрейзен придерживается строгой политики отсутствия супергероев в отношении мутаций после Гражданской войны супергероев 2150 года."
	rules = "Tap this card and pay 3 mana: Give a friendly creature Human until this card leaves the field."
	icon_state = "geneticist"

	mana_cost = 3
	attack = 3
	health = 4

	faction = "Research"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/borgi
	name = "Borgi Ian"
	desc = "Хотя костюм киборга Йена очень убедителен, мы в NTED хотели бы напомнить всем сотрудникам, что над Йеном не ставили эксперименты."
	rules = "Asimov. You may sacrifice this card in play: Summon a Silicon type card from your hand worth up to double this card's cost."
	icon_state = "ian_robot"

	mana_cost = 2
	attack = 0
	health = 3

	faction = "Research"
	rarity = "Rare"
	card_type = "Unit"

//SCIENCE END

//MEDICAL

/datum/tcg_card/pack_1/doctor
	name = "Medical Doctor"
	desc = "Доктора НаноТрейзен хорошо известны своей способностью лечить практически любые недуги, известные человечеству... а также вызывать немало заболеваний в процессе."
	rules = "Tap this card: Select a card that has less attack than this card from your graveyard and summon it to your side of the field."
	icon_state = "doctor"

	mana_cost = 3
	attack = 2
	health = 3

	faction = "Medical"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/runtime
	name = "Runtime"
	desc = "Рантайм — личный кошачий компаньон директора по маркетингу, известный своей ленью. Говорят, если открыть банку с тунцом где-нибудь на станции, она сбежит."
	rules = "You may sacrifice this card: reduce the cost of summoning a Medical card this turn by 2 mana."
	icon_state = "runtime"

	mana_cost = 3
	attack = 0
	health = 1

	faction = "Medical"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/chemist
	name = "Chemist"
	desc = "Химикам рекомендуется не создавать незаконные заводы по производству метамфетамина за счет компании."
	rules = "Tap this card: flip a coin. If heads: a friendly Medical card gains 0/+2. If tails an opponents unit of your choice gains +2/0."
	icon_state = "chemist"

	mana_cost = 2
	attack = 0
	health = 3

	faction = "Medical"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/virologist
	name = "Virologist"
	desc = "Официально на станции присутствует вирусолог, который занимается лечением новых заболеваний и недугов, возникающих из глубокого космоса. Как всем известно, вирусолог на самом деле этим не занимается."
	rules = ""
	icon_state = "virologist"

	mana_cost = 3
	attack = 5
	health = 1

	faction = "Medical"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/paramedic
	name = "Paramedic"
	desc = "НаноТрейзен призывает всех парамедиков думать прежде всего о других: если это означает бежать сквозь плазменный огонь, чтобы спасти коллегу, пусть будет так."
	rules = "Taunt, First Strike"
	icon_state = "paramedic"

	mana_cost = 3
	attack = 2
	health = 3

	faction = "Medical"
	rarity = "Common"
	card_type = "Unit"

//MEDICAL END

//ENGINEERING

/datum/tcg_card/pack_1/engineer
	name = "Station Engineer"
	desc = "Инженеры станции обслуживают сложную и деликатную сеть механизмов, которая поддерживает жизнь вам и всем остальным на вашей станции. Тогда никакого давления."
	rules = "Tap this card: Reduce the first hit taken by an ally to zero."
	icon_state = "engineer"

	mana_cost = 4
	attack = 2
	health = 2

	faction = "Engineering"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/engi_hardsuit
	name = "Nakamura Engineering's R.I.G.Suit"
	desc = "R.I.G. компании Nakamura Engineering. — скафандр, специально разработанный для инженеров, работающих в агрессивных средах. Он имеет хорошую броню и защищен от радиации."
	rules = ""
	icon_state = "engineer_hardsuit"

	mana_cost = 2
	attack = 0
	health = 3

	faction = "Engineering"
	rarity = "Common"
	card_type = "Equipment"

/datum/tcg_card/pack_1/engineer_plasmaman
	name = "Station Engineer (Plasmaman)"
	desc = "Трудолюбивые плазмамены хорошо подходят для инженерных работ благодаря своей естественной радиационной стойкости."
	rules = "Immune to all spells except Security and Syndicate ones."
	icon_state = "engineer_plasmeme"

	mana_cost = 5
	attack = 2
	health = 4

	faction = "Engineering"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/atmos_tech
	name = "Atmospheric Technician"
	desc = "Задача атмосферных техников — поддерживать воздух на станции чистым, пригодным для дыхания и, самое главное, лишенным плазмы."
	rules = "On Summon: Search your deck for an Engineering Spell card and add it to your hand. Shuffle your deck afterward."
	icon_state = "atmos_tech"

	mana_cost = 4
	attack = 2
	health = 3

	faction = "Engineering"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/atmos_hardsuit
	name = "Nakamura Atmospherics's R.I.G.Suit"
	desc = "R.I.G. компании Nakamura Atmospherics. это всего лишь старый модифицированный инженерный костюм R.I.G.Suit, которому не хватает защиты от радиации. Некоторые технические специалисты покрасили его в синий цвет, и теперь он «огнеупорный»."
	rules = "Equipped creature gains immunity to engineering spells."
	icon_state = "atmos_tech_hardsuit"

	mana_cost = 2
	attack = 0
	health = 2

	faction = "Engineering"
	rarity = "Rare"
	card_type = "Equipment"

//ENGINEERING END

//CARGO

/datum/tcg_card/pack_1/cargo_tech
	name = "Cargo Technician"
	desc = "Рычание Карго. Любые сообщения о том, что грузовых техников часто одолевает революционный пыл, преувеличены."
	rules = "Once per turn: Give this card -1/0 and gain 1 mana."
	icon_state = "cargo_tech"

	mana_cost = 2
	attack = 3
	health = 1

	faction = "Cargo"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/shaft_miner
	name = "Shaft Miner"
	desc = "Когда станции нужны материалы, именно эти ребята рискуют своей жизнью, смело расчищая пустоши Нерасшифрованных, чтобы доставить их."
	rules = "Tap this card: Draw one card. If it's not a spell, discard it."
	icon_state = "miner"

	mana_cost = 6
	attack = 6
	health = 4

	faction = "Cargo"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/citrus
	name = "Citrus"
	desc = "Счастливый ленивец Карго. Известен своим милым свитером и всегда мешает."
	rules = "Taunt. Tap this card: Tap an opponent's card until the start of your next turn."
	icon_state = "citrus"

	mana_cost = 2
	attack = 0
	health = 3

	faction = "Cargo"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/quartermaster
	name = "Quartermaster"
	desc = "На каждой станции НаноТрейзен есть квартирмейстер, который контролирует поток груза на станцию и обратно, а также поток груза в руки экипажа и из него. Однако ему не присвоено звание главы. Его работа недостаточно сложна."
	rules = "Permanently tap this card. All cargo cards on your side gain +2/+2 until this card leaves the play."
	icon_state = "quartermaster"

	mana_cost = 10
	attack = 4
	health = 4

	faction = "Cargo"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/explorer
	name = "Explorer"
	desc = "Корпус исследователей НаноТрейзен смело идет туда, куда человечество еще никогда не ступало. Или так бы и было, если бы они не были погребены под грудами бюрократии."
	rules = "Tap this card: Flip a coin if heads gain 4 mana this turn, if tails tap this card for 2 turns."
	icon_state = "explorer"

	mana_cost = 2
	attack = 3
	health = 3

	faction = "Cargo"
	rarity = "Legendary"
	card_type = "Unit"

//CARGO END

//CENTCOM

/datum/tcg_card/pack_1/intern
	name = "Intern"
	desc = "Все стажеры НаноТрейзен приходят с тремя вещами: резюме, желанием учиться и туманными обещаниями, что в какой-то момент им заплатят. Так что не будьте с ними слишком грубы."
	rules = "First Strike. Greytide."
	icon_state = "intern"

	mana_cost = 1
	attack = 1
	health = 1

	faction = "Centcom"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/ert_command
	name = "NT P.A.V. Suit (Command)"
	desc = "Выдается членам групп экстренного реагирования P.A.V. Костюм обеспечивает превосходную защиту от любой угрозы, которую может ему бросить галактика. Эта конкретная модель оснащена кобурой для пистолета и гладкой синей отделкой."
	rules = "While equipped give the equipped unit Squad Tactics and First Strike."
	icon_state = "ert_command"

	mana_cost = 2
	attack = 2
	health = 2

	faction = "Centcom"
	rarity = "Epic"
	card_type = "Equipment"

/datum/tcg_card/pack_1/ert_sec
	name = "NT P.A.V. Suit (Security)"
	desc = "Выдается членам групп экстренного реагирования P.A.V. Костюм обеспечивает превосходную защиту от любой угрозы со стороны галактики. Эта конкретная модель оснащена пуленепробиваемой обивкой и устрашающей красной отделкой."
	rules = "While equipped give the equipped unit Squad Tactics."
	icon_state = "ert_sec"

	mana_cost = 2
	attack = 2
	health = 1

	faction = "Centcom"
	rarity = "Rare"
	card_type = "Equipment"

/datum/tcg_card/pack_1/ert_med
	name = "NT P.A.V. Suit (Medical)"
	desc = "Выдается членам групп экстренного реагирования P.A.V. Костюм обеспечивает превосходную защиту от любой угрозы, которую может ему бросить галактика. Эта конкретная модель оснащена стерильным покрытием и успокаивающей белой отделкой."
	rules = "While equipped give the equipped unit Squad Tactics."
	icon_state = "ert_med"

	mana_cost = 2
	attack = 1
	health = 2

	faction = "Centcom"
	rarity = "Common"
	card_type = "Equipment"

/datum/tcg_card/pack_1/ert_engi
	name = "NT P.A.V. Suit (Engineering)"
	desc = "Выдается членам групп экстренного реагирования P.A.V. Костюм обеспечивает превосходную защиту от любой угрозы, которую может ему бросить галактика. Эта конкретная модель оснащена сварочным экраном и ярко-желтой отделкой."
	rules = "While equipped give the equipped unit Squad Tactics."
	icon_state = "ert_engi"

	mana_cost = 1
	attack = 1
	health = 2

	faction = "Centcom"
	rarity = "Common"
	card_type = "Equipment"

/datum/tcg_card/pack_1/deathsquad
	name = "Deathsquad Officer"
	desc = "Ходили слухи о станции смерти «Отряда смерти», где произошло что-то ужасное, но напоминаем, что это всего лишь ложь."
	rules = "Taunt. First Strike."
	icon_state = "deathsquad"

	mana_cost = 8
	attack = 8
	health = 6

	faction = "Centcom"
	rarity = "Epic"
	card_type = "Unit"

//CENTCOM END

//ANTAGONISTS

/datum/tcg_card/pack_1/changeling
	name = "Armored Changeling"
	desc = "Известно, что странные существа, известные как генокрады, в бою развивают естественную броню в качестве защитного механизма."
	rules = "Changeling."
	icon_state = "changeling"

	mana_cost = 6
	attack = 2
	health = 8

	faction = "Syndicate"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/chrono_legionare
	name = "Chrono Legionare"
	desc = "Ожидается, что в настоящее время проект Chrono Legionnaire, находящийся на самых ранних стадиях разработки, станет оружием самого времени."
	rules = "If this card is destroyed or discarded flip 3 coins. If the result has 2 or more heads add this card back to your hand. Otherwise send it to your graveyard."
	icon_state = "chrono_legionare"

	mana_cost = 4
	attack = 6
	health = 2

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Unit"

/datum/tcg_card/pack_1/abductor_armor
	name = "Combat Abductor Armor"
	desc = "Эта броня, полученная от странного инопланетного вида, известного как Похитители, изготовлена из чрезвычайно прочного, но гибкого материала, который исследователи окрестили инопланетным сплавом."
	rules = "Give equipped unit immunity to spells for 3 turns. Unequipped after 3 turns."
	icon_state = "abductor"

	mana_cost = 6
	attack = 1
	health = 2

	faction = "Syndicate"
	rarity = "Common"
	card_type = "Equipment"

/datum/tcg_card/pack_1/wizard
	name = "Wizard"
	desc = "Странные люди (или големы) в синих одеждах. По какой-то причине он выглядит полным занудой."
	rules = "Flip a coin every turn. If tails, deal 2 damage to any enemy unit except Holy ones. If heads, deal 2 damage to self."
	icon_state = "wizard"

	mana_cost = 8
	attack = 6
	health = 4

	faction = "Syndicate"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/abductor_armor
	name = "Wizard Federation Standard Issue Hardsuit"
	desc = "Знаменитый скафандр Федерации волшебников, по-видимому, созданный на основе захваченных инженеров скафандров, представляет собой впечатляющее сочетание технологии и магии."
	rules = "On Equip: The equipped creature cannot attack targets with Holy."
	icon_state = "wizard_hardsuit"

	mana_cost = 1
	attack = 3
	health = 1

	faction = "Syndicate"
	rarity = "Rare"
	card_type = "Equipment"

/datum/tcg_card/pack_1/swarmer
	name = "Swarmer"
	desc = "Ведущие исследователи предполагают, что Свормеры были созданы как своего рода авангард сил инопланетного вторжения, которое, по-видимому, так и не материализовалось."
	rules = "Greytide."
	icon_state = "swarmer"

	mana_cost = 1
	attack = 1
	health = 1

	faction = "Syndicate"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/swarmer_beacon
	name = "Swarmer Beacon"
	desc = "Странное устройство, способное создавать роевиков."
	rules = "Every turn: Draw a card. If it's a Swarmer, play it for free. Else, discard it."
	icon_state = "swarmer_beacon"

	mana_cost = 4
	attack = 0
	health = 1

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Unit"

/datum/tcg_card/pack_1/nukie
	name = "Nuclear Operative"
	desc = "Рядовые солдаты ядерной армии синдиката, как правило, хорошо обучены и экипированы для выполнения своих мрачных обязанностей."
	rules = "Squad Tactics."
	icon_state = "nukie"

	mana_cost = 4
	attack = 4
	health = 2

	faction = "Syndicate"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_1/nukie_elite
	name = "Elite Syndicate Nuclear Stormtrooper"
	desc = "Лучших из лучших элитных штурмовиков синдикатных войск можно отличить по черной броне. Стреляйте на месте, вопросы задавайте позже!"
	rules = "Squad Tactics. Fury."
	icon_state = "nukie_elite"

	mana_cost = 7
	attack = 5
	health = 5

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Unit"

/datum/tcg_card/pack_1/clockwork_cultist
	name = "Ratvarian Clockwork Cuirass"
	desc = "Заводная броня культа Ратвар, изготовленная из усиленной паранормальными явлениями латуни, столь же красива, сколь и еретическая."
	rules = "While equipped give the equipped unit Clockwork."
	icon_state = "clockwork_cultist"

	mana_cost = 4
	attack = 2
	health = 2

	faction = "Syndicate"
	rarity = "Rare"
	card_type = "Equipment"

/datum/tcg_card/pack_1/revenant
	name = "Revenant"
	desc = "Ревенант — это дух чистой ненависти, который поддерживается за счет вытягивания жизненной силы своих врагов."
	rules = "When a unit on dies Revenant gains 1/0."
	icon_state = "revenant"

	mana_cost = 3
	attack = 2
	health = 3

	faction = "Syndicate"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_1/angry_slime
	name = "Crazy Slime"
	desc = "Агрессивная слизь, жаждущая крови. Вы должны полностью потушить его."
	rules = "When attacking, search your deck for Crazy Slime and add it to your hand. Shuffle your deck afterwards."
	icon_state = "angry_slime"

	mana_cost = 2
	attack = 1
	health = 1

	faction = "Syndicate"
	rarity = "Common"
	card_type = "Unit"

//ANTAGONISTS END

//SPELLS

/datum/tcg_card/pack_1/adrenals
	name = "Adrenals"
	desc = "Мощная смесь стимуляторов, предназначенная для повышения способностей солдата в полевых условиях. Технически это незаконно на территории Террагова, но с каких это пор это кого-то останавливает?"
	rules = "Grant +2/+1 to a friendly unit."
	icon_state = "adrenals"

	mana_cost = 1

	faction = "Medical"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_1/defib
	name = "Defibrillator"
	desc = "Устройство, позволяющее перезапускать сердца с помощью электричества. Его также можно использовать как оружие!"
	rules = "Resurrect a friendly unit with 1 HP."
	icon_state = "defib"

	mana_cost = 4

	faction = "Medical"
	rarity = "Rare"
	card_type = "Spell"

/datum/tcg_card/pack_1/morphine
	name = "Morphine"
	desc = "Седативное химическое средство, которое усыпляет каждого, кто его употребляет."
	rules = "Tap an enemy card without activating it's effect for 1 turn."
	icon_state = "morphine"

	mana_cost = 2

	faction = "Medical"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_1/bluespace
	name = "Bluespace Flux"
	desc = "Несмотря на то, что блюспейс является революционной новой технологией, у него все еще есть некоторые недостатки, которые необходимо устранить."
	rules = "Active for 3 turns. Every player can pay 2 mana to draw an additional card from their deck."
	icon_state = "bluespace"

	mana_cost = 5

	faction = "Research"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_1/bag_of_holding
	name = "Bag Of Greed"
	desc = "СУМКА ЖАДНОСТИ ПОЗВОЛЯЕТ МНЕ ВЫБРАТЬ ЕЩЕ ДВЕ КАРТЫ. Я НАчну свой ход с игры в мешок жадности, который позволяет мне вытянуть еще две карты. Я БУДУ ИГРАТЬ В СУМКУ ДЛЯ КАРТ СОБЫТИЙ ЖАДНОСТИ, КОТОРАЯ ПОЗВОЛЯЕТ МНЕ ВЫБРАТЬ ДВЕ НОВЫЕ КАРТЫ."
	rules = "Draw 2 cards from your deck."
	icon_state = "bag_of_holding"

	mana_cost = 3

	faction = "Research"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_1/malfunction
	name = "Glitch in the System"
	desc = "Даже в тщательно поддерживаемой системе ИИ со временем возникнут ошибки. Многие из них безвредны, но некоторые могут вызвать непредвиденные проблемы..."
	rules = "Remove Asimov from one of your cards."
	icon_state = "malfunction"

	mana_cost = 1

	faction = "Research"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_1/botanist_plant
	name = "Comitted Botanist"
	desc = "Когда вы вырастили растения, вырастили растения и собрали урожай, остается только одно: стать растением."
	rules = "Only usable when Botanist is on the field. This turn all service cards cost 2 mana less(but not below 1)."
	icon_state = "botanist_plant"

	mana_cost = 4

	faction = "Service"
	rarity = "Rare"
	card_type = "Spell"

/datum/tcg_card/pack_1/gaia
	name = "Ambrosia Gaia"
	desc = "Если Амброзия — это золото ботаники, то редкая разновидность Геи — платина. Практически никто не видел это призрачное растение своими глазами."
	rules = "During the draw phase you may sacrifice Ambrosia Gaia to gain 3 mana."
	icon_state = "gaia"

	mana_cost = 0

	faction = "Service"
	rarity = "Legendary"
	card_type = "Spell"

/datum/tcg_card/pack_1/deep_fryer
	name = "Deep Fryer"
	desc = "Боже, благослови Соединённые Штаты Космической Америки."
	rules = "Destroy an opponent's equipment card."
	icon_state = "deep_fryer"

	mana_cost = 2

	faction = "Service"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_1/bepis
	name = "B.E.P.I.S."
	desc = "Боже, благослови Соединённые Штаты Космической Америки."
	rules = "Flip a coin. If heads, gain 2 mana. If tails, lose 2 mana."
	icon_state = "bepis"

	mana_cost = 0

	faction = "Cargo"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_1/economy_crash
	name = "Economy Crash"
	desc = "Итак, груз продал 20 канистр миазм, и теперь галактическая экономика переживает так называемый «катастрофический коллапс»."
	rules = "All cards cost 1 more mana to play."
	icon_state = "economy_crash"

	mana_cost = 2

	faction = "Cargo"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_1/additional_supplies
	name = "Additional Supplies"
	desc = "Ну, Каргония заказала 10 ящиков с картечью и пулями. Похоже, нам нужно быстро избавиться от них."
	rules = "For 3 turns, you draw an additional page every turn."
	icon_state = "additional_supplies"

	mana_cost = 3

	faction = "Cargo"
	rarity = "Rare"
	card_type = "Spell"

/datum/tcg_card/pack_1/bsa_barrage
	name = "BSA Barrage"
	desc = "Офицеры ЦентКома хорошо известны своей способностью чрезвычайно точно поражать цели с помощью блюспейс-артиллерии, особенно когда на их факсе появляются дурацкие картинки."
	rules = "Destroy an opponent's unit. Deal 2 damage to all units on the field."
	icon_state = "bsa_barrage"

	mana_cost = 4

	faction = "Security"
	rarity = "Rare"
	card_type = "Spell"

/datum/tcg_card/pack_1/reeducation
	name = "Re-education"
	desc = "Кажется, никто никогда не возвращается после перевоспитания. Наверное, лучше не задаваться этим вопросом."
	rules = "Deal 4 damage to an enemy's unit."
	icon_state = "re-education"

	mana_cost = 2

	faction = "Security"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_1/just_losses
	name = "Justifiable Casualties"
	desc = "Бит адский. Офицеры умирают. Сильнейшие из них живут."
	rules = "Sacrifice two friendly creatures from the battlefield then summon a creature from your hand at no mana cost."
	icon_state = "just_losses"

	mana_cost = 2

	faction = "Security"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_1/sleeping_carp
	name = "Sleeping Carp"
	desc = "Созданный давно вымершими Карповыми Монахами Космического Тибета, стиль Спящего Карпа поддерживается преданными практиками и даже нашел свое применение в тренировочном режиме Синдиката."
	rules = "Give a friendly unit +3/+1. Draw an additional card every turn while they are alive."
	icon_state = "sleeping_carp"

	mana_cost = 6

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Spell"

/datum/tcg_card/pack_1/tough_choices
	name = "Tough Choices"
	desc = "Каждому сотруднику НаноТрейзен в какой-то момент придется сделать непростой выбор. Убедитесь, что вы сделали правильный выбор!"
	rules = "Draw the top three cards from your deck. Summon one at no cost and discard the other two."
	icon_state = "tough_choices"

	mana_cost = 2

	faction = "Syndicate"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_1/nuclear_explosion
	name = "Nuclear Explosion"
	desc = "Мародеры Горлекса хорошо известны своим ядерным оружием и своей ядерной политикой в отношении его первого, второго, третьего и четвертого применения."
	rules = "Kill all units on the battlefield."
	icon_state = "nuclear_explosion"

	mana_cost = 5

	faction = "Syndicate"
	rarity = "Rare"
	card_type = "Spell"

/datum/tcg_card/pack_1/inducer
	name = "Inducer"
	desc = "Индуктор — это чудесная технология, позволяющая перезарядить внутреннюю ячейку, не открывая машину."
	rules = "Pay 3 lifeshards: Gain 3 mana this turn."
	icon_state = "inducer"

	mana_cost = 0

	faction = "Engineering"
	rarity = "Rare"
	card_type = "Spell"

/datum/tcg_card/pack_1/plasmafire
	name = "Atmospherics Incident"
	desc = "Несчастные случаи случаются."
	rules = "For 3 turns, add -1/-1 to every unit."
	icon_state = "plasmafire"

	mana_cost = 3

	faction = "Engineering"
	rarity = "Rare"
	card_type = "Spell"

/datum/tcg_card/pack_1/supermatter
	name = "Supermatter"
	desc = "Светящийся кристалл, сделанный из плазмы под сверхдавлением, широко известный своим излучением."
	rules = "Destroy an enemy's unit."
	icon_state = "supermatter"

	mana_cost = 4

	faction = "Engineering"
	rarity = "Rare"
	card_type = "Spell"
