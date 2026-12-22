/obj/item/grenade/secbed
	name = "security bed grenade"
	desc = "Красивая красно-черная лежанка для домашних животных теперь в компактной упаковке, которую можно бросать! Больше не нужно вытаскивать целые кровати из торговых автоматов!"
	icon = 'icons/obj/grenade.dmi'
	icon_state = "flashbang"
	item_state = "flashbang"

/obj/item/grenade/secbed/prime()
	new /obj/structure/bed/secbed(get_turf(src.loc))
	qdel(src)
