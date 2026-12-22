/obj/item/storage/box/syndie_kit/rebarxbowsyndie
	name = "Boxed Rebar Crossbow"
	desc = "Оружие с оптическим прицелом, с низкой пробиваемостью брони, но разрушительное против плоти. Содержит инструкцию по изготовлению специальных боеприпасов."

/obj/item/storage/box/syndie_kit/rebarxbowsyndie/PopulateContents()
	new /obj/item/book/granter/crafting_recipe/rebarxbowsyndie_ammo(src)
	new /obj/item/gun/ballistic/rebarxbow/syndie(src)
	new /obj/item/storage/bag/rebar_quiver/syndicate(src)
