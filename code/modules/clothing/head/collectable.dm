
//Hat Station 13

/obj/item/clothing/head/collectable
	name = "collectable hat"
	desc = "Редкая коллекционная шляпа."
	icon_state = null

/obj/item/clothing/head/collectable/Initialize()
	. = ..()
	AddElement(/datum/element/series, /obj/item/clothing/head/collectable, "Super duper collectable hats")

/obj/item/clothing/head/collectable/petehat
	name = "ultra rare Pete's hat!"
	desc = "Он слегка пахнет плазмой."
	icon_state = "petehat"

/obj/item/clothing/head/collectable/slime
	name = "collectable slime cap!"
	desc = "Он просто фиксируется на месте!"
	icon_state = "slime"
	dynamic_hair_suffix = ""

/obj/item/clothing/head/collectable/xenom
	name = "collectable xenomorph helmet!"
	desc = "Шипение шипение!"
	icon_state = "xenom"

/obj/item/clothing/head/collectable/chef
	name = "collectable chef's hat"
	desc = "Редкий поварской колпак, предназначенный для коллекционеров шляп!"
	icon_state = "chef"
	item_state = "chef"
	dynamic_hair_suffix = ""

	dog_fashion = /datum/dog_fashion/head/chef
	beepsky_fashion = /datum/beepsky_fashion/chef

/obj/item/clothing/head/collectable/paper
	name = "collectable paper hat"
	desc = "То, что выглядит как обычная бумажная шляпа, на самом деле является редкой и ценной бумажной шляпой коллекционного издания. Беречь от воды, огня и кураторов."
	icon_state = "paper"

	dog_fashion = /datum/dog_fashion/head

/obj/item/clothing/head/collectable/tophat
	name = "collectable top hat"
	desc = "Цилиндр, который носят только самые престижные коллекционеры шляп."
	icon_state = "tophat"
	item_state = "that"

	beepsky_fashion = /datum/beepsky_fashion/tophat

/obj/item/clothing/head/collectable/captain
	name = "collectable captain's hat"
	desc = "Коллекционная шляпа, в которой вы будете выглядеть как настоящий комдом!"
	icon_state = "captain"
	item_state = "caphat"

	dog_fashion = /datum/dog_fashion/head/captain
	beepsky_fashion = /datum/beepsky_fashion/captain

/obj/item/clothing/head/collectable/police
	name = "collectable police officer's hat"
	desc = "Коллекционная полицейская фуражка. Эта шляпа подчеркивает, что вы – ЗАКОН."
	icon_state = "policehelm"
	dynamic_hair_suffix = ""

	dog_fashion = /datum/dog_fashion/head/warden

/obj/item/clothing/head/collectable/beret
	name = "collectable beret"
	desc = "Коллекционный красный берет. Слегка пахнет чесноком."
	icon_state = "beret"

	dog_fashion = /datum/dog_fashion/head/beret

/obj/item/clothing/head/collectable/welding
	name = "collectable welding helmet"
	desc = "Коллекционная сварочная каска. Теперь свинца на 80 % меньше! Не для настоящей сварки. Любые сварочные работы, выполняемые в этом шлеме, выполняются на страх и риск владельца!"
	icon_state = "welding"
	item_state = "welding"
	resistance_flags = NONE

/obj/item/clothing/head/collectable/slime
	name = "collectable slime hat"
	desc = "Совсем как настоящий мозговой слизень!"
	icon_state = "headslime"
	item_state = "headslime"

/obj/item/clothing/head/collectable/flatcap
	name = "collectable flat cap"
	desc = "Коллекционная фермерская плоская кепка!"
	icon_state = "flat_cap"
	item_state = "detective"

/obj/item/clothing/head/collectable/pirate
	name = "collectable pirate hat"
	desc = "Из тебя получился бы отличный Дред Синди Робертс!"
	icon_state = "pirate"
	item_state = "pirate"

	dog_fashion = /datum/dog_fashion/head/pirate
	beepsky_fashion = /datum/beepsky_fashion/pirate

/obj/item/clothing/head/collectable/kitty
	name = "collectable kitty ears"
	desc = "Мех кажется... слишком реалистичным."
	icon_state = "kitty"
	item_state = "kitty"
	dynamic_hair_suffix = ""

	dog_fashion = /datum/dog_fashion/head/kitty
	beepsky_fashion = /datum/beepsky_fashion/cat

/obj/item/clothing/head/collectable/rabbitears
	name = "collectable rabbit ears"
	desc = "Не так повезло, как ногам!"
	icon_state = "bunny"
	item_state = "bunny"
	dynamic_hair_suffix = ""

	dog_fashion = /datum/dog_fashion/head/rabbit

/obj/item/clothing/head/collectable/wizard
	name = "collectable wizard's hat"
	desc = "ПРИМЕЧАНИЕ. Любые магические силы, полученные от ношения этой шляпы, являются чисто случайными."
	icon_state = "wizard"

	dog_fashion = /datum/dog_fashion/head/blue_wizard
	beepsky_fashion = /datum/beepsky_fashion/wizard

/obj/item/clothing/head/collectable/hardhat
	name = "collectable hard hat"
	desc = "ВНИМАНИЕ! Никакой реальной защиты или яркости не дает, но, черт возьми, это фантастика!"
	icon_state = "hardhat0_yellow"
	item_state = "hardhat0_yellow"

	dog_fashion = /datum/dog_fashion/head

/obj/item/clothing/head/collectable/HoS
	name = "collectable HoS hat"
	desc = "Теперь и вы можете избивать заключенных, выносить глупые приговоры и арестовывать без причины!"
	icon_state = "hoscap"
	dynamic_hair_suffix = ""

/obj/item/clothing/head/collectable/HoP
	name = "collectable HoP hat"
	desc = "Пришла ваша очередь требовать лишнего оформления документов, подписей, печатей и нанимать побольше клоунов! Документы, пожалуйста!"
	icon_state = "hopcap"
	dog_fashion = /datum/dog_fashion/head/hop

/obj/item/clothing/head/collectable/thunderdome
	name = "collectable Thunderdome helmet"
	desc = "Стань красным! Я имею в виду Зелёного! Я имею в виду Красного! Нет Зеленого!"
	icon_state = "thunderdome"
	item_state = "thunderdome"
	resistance_flags = NONE
	flags_inv = HIDEHAIR

/obj/item/clothing/head/collectable/swat
	name = "collectable SWAT helmet"
	desc = "Это не настоящая кровь. Это красная краска." //Reference to the actual description
	icon_state = "swat"
	item_state = "swat"
	resistance_flags = NONE
	flags_inv = HIDEHAIR
