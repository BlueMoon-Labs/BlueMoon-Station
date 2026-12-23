//This file contains everything to spawn ERT for cleaning up a nuclear reactor meltdown, if those things could actually explode

//ERT
/obj/item/clothing/gloves/color/yellow/nuclear_sanitation
	name = "thick gloves"
	desc = "Пара желтых перчаток. Они помогают защититься от радиации."
	siemens_coefficient = 0.85
	permeability_coefficient = 0.7
	cold_protection = HANDS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	heat_protection = HANDS
	max_heat_protection_temperature = GLOVES_MAX_TEMP_PROTECT
	armor_type = /datum/armor/glove_nuclear_sanitation

/obj/item/clothing/shoes/jackboots/nuclear_sanitation
	desc = "Пара ботфортов, сшитых из специального материала, защищающего от радиации."
	armor_type = /datum/armor/shoe_nuclear_sanitation

/obj/item/clothing/suit/space/hardsuit/rd/hev/no_sound/nuclear_sanitation
	name = "improved radiation suit"
	desc = "Противорадиационный костюм, выполненный в виде скафандра. Обеспечивает полную защиту от радиации и биологических загрязнений."
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/rd/hev/no_scanner/nuclear_sanitation
	slowdown = 0.25		//removes 30% of the slowness. This is actually a considerable amount

/obj/item/clothing/head/helmet/space/hardsuit/rd/hev/no_scanner/nuclear_sanitation
	name = "improved radiation hood"
	desc = "Он защищает от радиации и биологических загрязнений."
