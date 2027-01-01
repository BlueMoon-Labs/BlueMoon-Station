/obj/item/reagent_containers/glass/bottle/mutetoxin
	name = "Mute Toxin Bottle"
	desc = "Маленькая бутылочка токсина немоты. Лишает принявшего его способности говорить."
	icon_state = "bottle20"
	list_reagents = list(/datum/reagent/toxin/mutetoxin = 30)

/obj/item/reagent_containers/glass/bottle/plushmium
	name = "\improper Plushmium Bottle"
	desc = "Маленькая бутылочка Плюшмиума. Кажется почти пушистым, если бы не жидкость."
	icon_state = "bottle20"
	list_reagents = list(/datum/reagent/fermi/plushmium = 5)
	possible_transfer_amounts = list(5)
	volume = 5

/obj/item/reagent_containers/glass/bottle/semen
	name = "Synthetized Semen"
	desc = "Доза синтетической спермы. Это может оказаться полезным демонам-суккубам в тяжелых ситуациях."
	icon_state = "bottle20"
	list_reagents = list(/datum/reagent/consumable/semen = 30)
	possible_transfer_amounts = list(5)

/obj/item/reagent_containers/glass/bottle/female_ejaculate
	name = "bottle of female ejaculate"
	desc = "Доза синтетической репродуктивной жидкости. Исторически использовалась для искусственного оплодотворения."
	icon_state = "bottle20"
	list_reagents = list(/datum/reagent/consumable/semen/femcum = 30)
	possible_transfer_amounts = list(5)
