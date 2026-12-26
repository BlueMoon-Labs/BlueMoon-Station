/obj/machinery/vending/dinnerware
	armor_type = /datum/armor/vending_durable
	name = "\improper Plasteel Chef's Dinnerware Vendor"
	desc = "Торговый автомат с кухонным и ресторанным оборудованием."
	product_slogans = "Мм, продукты!;Еда и аксессуары для еды.;Берите тарелки!;Вам нравятся вилки?;Мне нравятся вилки.;Ух, посуда.;Вам это правда не нужно?;Может, ты передумаешь?"
	icon_state = "dinnerware"
	//panel_type = "panel4"
	product_categories = list(
		list(
			"name" = "Kitchen Utensils",
			"icon" = "utensils",
			"products" = list(
				/obj/item/storage/bag/tray = 8,
				/obj/item/storage/bag/tray/room_service = 2,
				/obj/item/clothing/suit/apron/chef = 2,
				/obj/item/kitchen/knife = 6,
				/obj/item/kitchen/efink = 2,
				/obj/item/kitchen/unrollingpin = 4,
				/obj/item/kitchen/rollingpin = 4,
				/obj/item/kitchen/knife = 6,
			),
		),
		list(
			"name" = "Eating Utensils",
			"icon" = "kitchen-set",
			"products" = list(
				/obj/item/kitchen/fork = 6,
				/obj/item/kitchen/spoon = 10,
			),
		),
		list(
			"name" = "Dinnerware",
			"icon" = "plate-wheat",
			"products" = list(
				/obj/item/reagent_containers/glass/bowl = 30,
				/obj/item/reagent_containers/food/snacks/customizable/pet_bowl = 5,
				/obj/item/reagent_containers/food/drinks/drinkingglass = 8,
				/obj/item/storage/box/cups = 2,
			),
		),
		list(
			"name" = "Condiments",
			"icon" = "bottle-droplet",
			"products" = list(
				/obj/item/reagent_containers/food/condiment/pack/ketchup = 5,
				/obj/item/reagent_containers/food/condiment/pack/mustard = 5,
				/obj/item/reagent_containers/food/condiment/pack/hotsauce = 5,
				/obj/item/reagent_containers/food/condiment/pack/astrotame = 5,
				/obj/item/reagent_containers/food/condiment/pack/bbqsauce = 5,
				/obj/item/reagent_containers/food/condiment/pack/soysauce = 5,
				/obj/item/reagent_containers/food/condiment/saltshaker = 5,
				/obj/item/reagent_containers/food/condiment/peppermill = 5
			),
		),
		list(
			"name" = "Recipes",
			"icon" =  "book-open-reader",
			"products" = list(
				/obj/item/book/granter/crafting_recipe/cooking_sweets_101 = 2,
			),
		),
	)

	premium = list(
		/obj/item/reagent_containers/food/condiment/enzyme = 1
	)
	contraband = list(
		/obj/item/kitchen/knife/butcher = 2,
		/obj/item/reagent_containers/syringe = 3,
	)

	refill_canister = /obj/item/vending_refill/dinnerware
	resistance_flags = FIRE_PROOF
	default_price = PRICE_REALLY_CHEAP
	extra_price = PRICE_ALMOST_EXPENSIVE
	payment_department = ACCOUNT_SRV
	cost_multiplier_per_dept = list(ACCOUNT_SRV = 0)
	light_mask = "dinnerware-light-mask"

/obj/item/vending_refill/dinnerware
	machine_name = "Plasteel Chef's Dinnerware Vendor"
	icon_state = "refill_cook"
