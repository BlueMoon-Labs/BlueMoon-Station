/datum/crafting_recipe/chainsaw/dual
	name = "Double-ended chainsaw spear"
	result = /obj/item/chainsaw/dual
	reqs = list(
		/obj/item/chainsaw = 2,
		/obj/item/stack/rods = 4,
		/obj/item/restraints/handcuffs/cable = 2,
		/obj/item/stack/sticky_tape = 2,
		/datum/reagent/consumable/ethanol/beer = 20
	)
	tools = list(TOOL_WELDER)
	time = 50
	category = CAT_WEAPONRY
	subcategory = CAT_MELEE
