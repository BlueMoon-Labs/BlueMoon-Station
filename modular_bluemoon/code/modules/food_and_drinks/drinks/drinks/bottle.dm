/obj/item/reagent_containers/food/drinks/bottle/blank/vampire_bottle
	name = "Vampire Delight"
	desc = "Чтобы насытить клыкастых дам и господ."
	list_reagents = list(/datum/reagent/blood/fancy = 90)

/obj/item/reagent_containers/food/drinks/bottle/blank/syrup_bottle
	name = "Syrup Bottle"
	desc = "В кулинарии сироп — густая вязкая добавка, состоящая преимущественно из раствора сахара в воде. Несмотря на высокое содержание сахаров, они почти не кристаллизуются."
	icon = 'modular_bluemoon/icons/obj/drinks.dmi'
	icon_state = "common_syrop_b"
	volume = 40
	list_reagents = list(/datum/reagent/consumable/sugar/syrup = 40)
	foodtype = FRUIT

/obj/item/reagent_containers/food/drinks/bottle/blank/syrup_bottle/update_overlays()
	. = ..()
	if(!cached_icon)
		cached_icon = icon_state

	if(reagents.total_volume)
		var/mutable_appearance/filling = mutable_appearance('modular_bluemoon/icons/obj/drinks.dmi', "4", color = mix_color_from_reagents(reagents.reagent_list))

		var/percent = round((reagents.total_volume / volume) * 100)
		switch(percent)
			if(0 to 9)
				filling.icon_state = "syrup_0"
			if(10 to 19)
				filling.icon_state = "syrup_1"
			if(20 to 29)
				filling.icon_state = "syrup_2"
			if(30 to 39)
				filling.icon_state = "syrup_3"
			if(40 to INFINITY)
				filling.icon_state = "syrup_4"
		. += filling

/obj/item/reagent_containers/food/drinks/bottle/blank/syrup_bottle/banana
	name = "Banana Syrup Bottle"
	desc = "Банановый сироп — простой сироп с восхитительным банановым вкусом. Как и все простые сиропы, он в основном состоит из сахара и воды, а затем приправляется спелыми бананами."
	icon_state = "banana_syrop_b"
	list_reagents = list(/datum/reagent/consumable/sugar/syrup/banana = 40)

/obj/item/reagent_containers/food/drinks/bottle/blank/syrup_bottle/caramel
	name = "Caramel Syrup Bottle"
	desc = "Приготовить карамельный сироп с нуля на удивление легко, для этого потребуется всего лишь сахар, вода, ванильный экстракт и щепотка соли. Он придает насыщенную сладость напиткам, включая утренний кофе или вечерние коктейли."
	icon_state = "caramel_syrop_b"
	list_reagents = list(/datum/reagent/consumable/sugar/syrup/caramel = 40)

/obj/item/reagent_containers/food/drinks/bottle/blank/syrup_bottle/chili
	name = "Chili Syrup Bottle"
	desc = "Сладкий и пряный простой сироп чили готовят путем замачивания перца чили в простом сиропе.  Простой сироп пропитывается перцем чили, создавая слегка пряный, знойный простой сироп янтарного цвета, который действительно вызывает привыкание."
	icon_state = "chili_syrop_b"
	list_reagents = list(/datum/reagent/consumable/sugar/syrup/chili = 40)

/obj/item/reagent_containers/food/drinks/bottle/blank/syrup_bottle/crocin
	name = "Crocin Syrup Bottle"
	desc = "Этот препарат, содержащийся в цветках крокуса и гардении, действует как естественный и безопасный афродизиак. Теперь превратился в сироп!"
	icon_state = "crocin_syrop_b"
	list_reagents = list(/datum/reagent/drug/aphrodisiac/syrup = 40)

/obj/item/reagent_containers/food/drinks/bottle/blank/syrup_bottle/semen
	name = "Semen Syrup Bottle"
	desc = "Сперма, превращённая в сироп. Суккубы его обожают!"
	icon_state = "cum_syrop_b"
	list_reagents = list(/datum/reagent/consumable/semen/syrup = 40)

/obj/item/reagent_containers/food/drinks/bottle/blank/syrup_bottle/grape
	name = "Grape Syrup Bottle"
	desc = "Виноградный сироп – это приправа, приготовленная из концентрированного виноградного сока. Он густой и сладкий из-за высокого соотношения сахара и воды. Виноградный сироп готовят путем кипячения винограда, удаления с него кожицы и отжимания через сито для получения сока."
	icon_state = "grape_syrop_b"
	list_reagents = list(/datum/reagent/consumable/sugar/syrup/grape = 40)

/obj/item/reagent_containers/food/drinks/bottle/blank/syrup_bottle/cactus
	name = "Cactus Syrup Bottle"
	desc = "Кактусовый сироп мастерски воссоздаёт волнующий вкус этого всемирно известного растения. Его цветочные вкус и аромат прекрасно дополнят обычные и безалкогольные коктейли, газировку и многое другое. Осмельтесь попробовать!"
	icon_state = "cactus_syrop_b"
	list_reagents = list(/datum/reagent/consumable/sugar/syrup/cactus = 40)

/obj/item/reagent_containers/food/drinks/bottle/blank/syrup_bottle/mint
	name = "Mint Syrup Bottle"
	desc = "Этот простой сладкий сироп готовят из свежих листьев мяты, сахара и воды. Он придаёт освежающую мятную нотку обычным и безалкогольным коктейлям, глазури для выпечки и замороженным десертам."
	icon_state = "mint_syrop_b"
	list_reagents = list(/datum/reagent/consumable/sugar/syrup/mint = 40)

/obj/item/reagent_containers/food/drinks/bottle/blank/syrup_bottle/orange
	name = "Orange Syrup Bottle"
	desc = "Вкус этого апельсинового сиропа точно соответствует названию: сладкий, шелковистый, с идеальным количеством цитрусовых, сахара и лёгкой ноткой сливочного масла."
	icon_state = "orange_syrop_b"
	list_reagents = list(/datum/reagent/consumable/sugar/syrup/orange = 40)

/obj/item/reagent_containers/food/drinks/bottle/blank/syrup_bottle/saltcaramel
	name = "Saltcaramel Syrup Bottle"
	desc = "Роскошная карамель с добавлением соли создаёт удивительное сочетание вкусов. Солёная карамель придаёт восхитительную солоноватую сладость фирменным коктейлям, горячим и холодным латте, капучино и другим кофейным напиткам."
	icon_state = "saltcaramel_syrop_b"
	list_reagents = list(/datum/reagent/consumable/sugar/syrup/saltcaramel = 40)

/obj/item/reagent_containers/food/drinks/bottle/blank/syrup_bottle/vanilla
	name = "Vanilla Syrup Bottle"
	desc = "Ничто не сравнится с оригиналом. Вдохновлённый первоклассной ванилью, этот сироп обладает чистым, нежным сливочным вкусом. Куда ни добавь — всегда вкусно."
	icon_state = "vanila_syrop_b"
	list_reagents = list(/datum/reagent/consumable/sugar/syrup/vanilla = 40)

/obj/item/reagent_containers/food/drinks/bottle/blank/syrup_bottle/watermelon
	name = "Watermelon Syrup Bottle"
	desc = "Сочный и сладкий арбуз — любимое лакомство на летнем пикнике, теперь доступное круглый год. Наш арбузный сироп освежит газировку, напитки с ледяной крошкой, чай и экзотические коктейли."
	icon_state = "watermelon_syrop_b"
	list_reagents = list(/datum/reagent/consumable/sugar/syrup/watermelon = 40)

/obj/item/reagent_containers/food/drinks/bottle/macvulp
	name = "Red Fox's strawberry milk"
	desc = "Упаковка молочного коктейля с милой мордочкой лиса."
	custom_price = PRICE_ALMOST_CHEAP
	icon = 'modular_bluemoon/icons/obj/drinks.dmi'
	icon_state = "macvulp_milk_strawberry"
	list_reagents = list(/datum/reagent/consumable/milkshake_strawberry/lactose_free = 100)
	foodtype = FRUIT | BREAKFAST

/obj/item/reagent_containers/food/drinks/bottle/macvulp/choco
	name = "Red Fox's choco milk"
	icon_state = "macvulp_milk_choco"
	list_reagents = list(/datum/reagent/consumable/choccyshake/lactose_free = 100)
	foodtype = BREAKFAST

/obj/item/reagent_containers/food/drinks/bottle/macvulp/banana
	name = "Red Fox's banana milk"
	icon_state = "macvulp_milk_banana"
	list_reagents = list(/datum/reagent/consumable/milkshake_banana/lactose_free = 100)
	foodtype = FRUIT | BREAKFAST

/obj/item/reagent_containers/food/drinks/beer/macvulp
	name = "Macvulp non-alcoholic beer"
	desc = "Пиво. В космосе."
	icon = 'modular_bluemoon/icons/obj/drinks.dmi'
	icon_state = "macvulp_beer"
	list_reagents = list(/datum/reagent/consumable/non_alcoholic_beer = 30)
	foodtype = GRAIN
	custom_price = PRICE_BELOW_NORMAL
