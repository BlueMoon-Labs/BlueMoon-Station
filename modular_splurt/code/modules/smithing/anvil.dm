//Manly anvil stuff
/obj/structure/anvil/obtainable/dwarfvil
	name = "manly anvil"
	desc = "кто-то укрепил обычную наковальню деревянной бочкой и испачкал ее выпивкой. Вы видите череп, встроенный в него. Его глазницы инкрустированы ядрами легионов."
	icon = 'modular_splurt/icons/obj/smith.dmi'
	icon_state = "dwarfvil"
	anvilquality = 1
	itemqualitymax = 8

/obj/structure/anvil/obtainable/dwarfvil/attackby(obj/item/I, mob/user)
	if(isdwarf(user))
		return ..()
	else
		to_chat(user, "<span class='warning'>Ugh! This anvil smells of mushroom beer, and the design is weird. It is inconvenient to use it!</span>")
