/obj/item/seeds/onion
	name = "pack of onion seeds"
	desc = "Из этих семян вырастает лук."
	icon_state = "seed-onion"
	species = "onion"
	plantname = "Onion Sprouts"
	product = /obj/item/reagent_containers/food/snacks/grown/onion
	lifespan = 20
	maturation = 3
	production = 4
	yield = 6
	endurance = 25
	instability = 10
	growthstages = 3
	weed_chance = 3
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment = 0.1)
	mutatelist = list(/obj/item/seeds/onion/red, /obj/item/seeds/garlic)

/obj/item/reagent_containers/food/snacks/grown/onion
	seed = /obj/item/seeds/onion
	name = "onion"
	desc = "Не из-за чего плакать."
	icon_state = "onion"
	filling_color = "#C0C9A0"
	bitesize_mod = 2
	tastes = list("onions" = 1)
	slice_path = /obj/item/reagent_containers/food/snacks/onion_slice
	slices_num = 2
	wine_power = 30

/obj/item/seeds/onion/red
	name = "pack of red onion seeds"
	desc = "Для выращивания исключительно мощного лука."
	icon_state = "seed-onionred"
	species = "onion_red"
	plantname = "Red Onion Sprouts"
	weed_chance = 1
	product = /obj/item/reagent_containers/food/snacks/grown/onion/red
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment = 0.1, /datum/reagent/consumable/tearjuice = 0.05)

/obj/item/reagent_containers/food/snacks/grown/onion/red
	seed = /obj/item/seeds/onion/red
	name = "red onion"
	desc = "Фиолетовый, несмотря на название."
	icon_state = "onion_red"
	filling_color = "#C29ACF"
	slice_path = /obj/item/reagent_containers/food/snacks/onion_slice/red
	wine_power = 60

/obj/item/reagent_containers/food/snacks/grown/onion/UsedforProcessing(mob/living/user, obj/item/I, list/chosen_option, list/created_atoms)
	// Copy the old smoke share from the finished portions without taking food away.
	// Sequential division used to leave (1 - 1 / count) ** count of the onion behind.
	var/datum/reagents/smoke_reagents = new(reagents.maximum_volume)
	var/portion_count = length(created_atoms)
	if(portion_count)
		var/smoke_fraction = (1 - 1 / portion_count) ** portion_count
		for(var/obj/item/reagent_containers/food/snacks/portion as anything in created_atoms)
			portion.reagents.copy_to(smoke_reagents, portion.reagents.total_volume * smoke_fraction)
	var/datum/effect_system/smoke_spread/chem/S = new	//Since the onion is destroyed when it's sliced,
	var/splat_location = get_turf(src)	//we need to set up the smoke beforehand
	S.attach(splat_location)
	S.set_up(smoke_reagents, 0, splat_location, 0)
	qdel(smoke_reagents)
	S.start()
	qdel(S)
	return ..()

/obj/item/reagent_containers/food/snacks/onion_slice
	name = "onion slices"
	desc = "Кольца, не для ношения."
	icon_state = "onionslice"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 2)
	filling_color = "#C0C9A0"
	gender = PLURAL
	cooked_type = /obj/item/reagent_containers/food/snacks/onionrings

/obj/item/reagent_containers/food/snacks/onion_slice/red
	name = "red onion slices"
	desc = "Они блестят, как аметист исключительно низкого качества."
	icon_state = "onionslice_red"
	filling_color = "#C29ACF"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/consumable/tearjuice = 2.5)
