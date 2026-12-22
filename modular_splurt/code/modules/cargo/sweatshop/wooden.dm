//WOODEN COMPONENTS. honestly i need to move some shit around to allow for easier material swapping, but that's for a later date.

/obj/item/processed/wood
	name = "Wooden Processed Item"
	desc = "Вы не должны этого видеть!"
	icon = 'modular_splurt/icons/obj/cargo/sweatshop/wooden.dmi'
	sharpness = FALSE
	attack_verb = list("slapped", "thunked")
	var/sawobj = /obj/item/genital_equipment/condom
	var/glueobj = /obj/item/dildo
	var/sandobj = /obj/item/carpentry/sandpaper
	var/boreobj = /obj/item/carpentry/borer

/obj/item/processed/wood/plank
	name = "processable wooden plank"
	desc = "Несколько прочная изысканная доска. Это можно использовать в различных приложениях."
	icon_state = "plank"
	force = 3
	w_class = WEIGHT_CLASS_HUGE
	sawobj = /obj/item/processed/wood/platform

/obj/item/processed/wood/platform
	name = "wood platform"
	desc = "Несколько крепкий обрез доски. Это хорошая основа для стульев и табуреток."
	icon_state = "platform"
	force = 3
	w_class = WEIGHT_CLASS_NORMAL
	sawobj = /obj/item/processed/wood/block
	boreobj = /obj/item/processed/wood/seat

/obj/item/processed/wood/block
	name = "wood block"
	desc = "Рубленую платформу в деревянный брусок. Его можно использовать для шлифовки на колышках или использовать как самостоятельную основу."
	icon_state = "block"
	force = 2
	w_class = WEIGHT_CLASS_SMALL
	sandobj = /obj/item/processed/wood/peg
	glueobj = /obj/item/processed/wood/glueblock

/obj/item/processed/wood/peg
	name = "wood peg"
	desc = "Деревянный колышек. Полезен для установки в отверстия."
	icon_state = "peg"
	force = 1
	w_class = WEIGHT_CLASS_TINY
	attack_verb = list("donked", "thunked")
	glueobj = /obj/item/processed/wood/gluepeg

//glue

/obj/item/processed/wood/gluepeg
	name = "glued wood peg"
	desc = "Деревянный колышек. Для фиксации использовалась связка клея."
	icon_state = "gluepeg"
	force = 1
	w_class = WEIGHT_CLASS_TINY
	attack_verb = list("pegged", "thunked")

/obj/item/processed/wood/glueblock
	name = "glued wood block"
	desc = "Деревянный блок. Для фиксации использовалась связка клея."
	icon_state = "glueblock"
	force = 2
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("blocked", "thunked")

//seat
/obj/item/processed/wood/seat
	name = "wood seat"
	desc = "Базовая линия для изготовления сидений. Не так уж и удобно сидеть..."
	icon_state = "seat"
	force = 2
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("slapped", "thunked")


//Stool steps. There's probably an easier way to do this, but I cannot be assed rn, I'll refine after PR
/obj/item/processed/wood/stool1
	name = "stool base"
	desc = "Небрежно сделанная основа для табурета. Он даже не закреплен гвоздями."
	icon_state = "stool1"
	force = 4
	w_class = WEIGHT_CLASS_BULKY

/obj/item/processed/wood/stool2
	name = "nailed stool base"
	desc = "Гвозди на месте"
	icon_state = "stool2"
	force = 4
	w_class = WEIGHT_CLASS_BULKY

/obj/item/processed/wood/stool3
	name = "hammered stool base"
	desc = "Нечто отдаленно напоминающее табуретку... Вещь. Можно использовать наждачную бумагу."
	icon_state = "stool3"
	force = 4
	w_class = WEIGHT_CLASS_BULKY

/obj/item/processed/wood/stool4
	name = "bland stool"
	desc = "Довольно мягкий стул."
	icon_state = "stool4"
	force = 4
	w_class = WEIGHT_CLASS_BULKY

//The finished product
/obj/item/processed/wood/stool
	name = "custom stool"
	desc = "Замысловатая табуретка, изготовленная по индивидуальному заказу."
	icon_state = "stool"
	force = 10
	w_class = WEIGHT_CLASS_BULKY

//Let's make it soft and more expensive

/obj/item/processed/wood/stoolcloth
	name = "cloth-cushioned stool"
	desc = "Необычный табурет с тканевой подушкой."
	icon_state = "stoolcloth"
	force = 10
	w_class = WEIGHT_CLASS_BULKY

/obj/item/processed/wood/stoolsilk
	name = "cloth-cushioned stool"
	desc = "Табурет на заказ с шелковой подушкой."
	icon_state = "stoolsilk"
	force = 11 //lol
	w_class = WEIGHT_CLASS_BULKY
