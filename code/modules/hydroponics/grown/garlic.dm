/obj/item/seeds/garlic
	name = "pack of garlic seeds"
	desc = "Пакетик чрезвычайно острых семян."
	icon_state = "seed-garlic"
	species = "garlic"
	plantname = "Garlic Sprouts"
	product = /obj/item/reagent_containers/food/snacks/grown/garlic
	yield = 6
	potency = 25
	growthstages = 3
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	icon_grow = "garlic-grow" 
	icon_harvest = "garlic-harvest"
	icon_dead = "garlic-dead"
	reagents_add = list(/datum/reagent/consumable/garlic = 0.15, /datum/reagent/consumable/nutriment = 0.1)

/obj/item/reagent_containers/food/snacks/grown/garlic
	seed = /obj/item/seeds/garlic
	name = "garlic"
	desc = "Вкусный, но с потенциально резким запахом."
	icon_state = "garlic"
	filling_color = "#C0C9A0"
	bitesize_mod = 2
	tastes = list("garlic" = 1)
	wine_power = 10

/obj/item/clothing/neck/garlic_necklace
	name = "garlic necklace"
	desc = "Зубчик чеснока на завязанной в кольцо верёвке. Вполне поместится на шее. Для <strike>психов<strike> людей, которые боятся, что у них выпьют кровь."
	icon_state = "garlic_necklace"
	item_state = "garlic_necklace"
	
