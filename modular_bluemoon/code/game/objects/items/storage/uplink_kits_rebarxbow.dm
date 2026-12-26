/obj/item/storage/box/syndie_kit/rebarxbowsyndie
	name = "Boxed Rebar Crossbow"
	desc = "Оружие с оптическим прицелом: плохо пробивает броню, но наносит страшные раны незащищённой плоти. В комплект входит инструкция по изготовлению специальных боеприпасов."

/obj/item/storage/box/syndie_kit/rebarxbowsyndie/PopulateContents()
	new /obj/item/book/granter/crafting_recipe/rebarxbowsyndie_ammo(src)
	new /obj/item/gun/ballistic/rebarxbow/syndie(src)
	new /obj/item/storage/bag/rebar_quiver/syndicate(src)
