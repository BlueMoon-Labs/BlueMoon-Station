/turf/open/indestructible/gold
	name = "gold floor"
	baseturfs = /turf/open/indestructible/gold
	initial_gas_mix = LAVALAND_DEFAULT_ATMOS
	icon_state = "gold"
	turf_flags = TURF_FLAGS_DEFAULT
	desc = "Очень богатый пол из чистого золота! Почему-то этот пол кажется неразрушимым..."

/turf/open/indestructible/diamond
	name = "diamond floor"
	baseturfs = /turf/open/indestructible/diamond
	initial_gas_mix = LAVALAND_DEFAULT_ATMOS
	icon_state = "diamond"
	turf_flags = TURF_FLAGS_DEFAULT
	desc = "Очень богатый пол из чистого алмаза! Почему-то этот пол кажется неразрушимым..."

/obj/item/projectile/goat
	name = "goat"
	icon = 'icons/mob/animal.dmi'
	icon_state = "goat"
	damage = 5
	damage_type = BRUTE
	flag = "bullet"

/obj/item/projectile/goat/on_hit(atom/target)
	knockdown = 20
	var/turf/location = get_turf(target)
	new/mob/living/simple_animal/hostile/retaliate/goat(location)
	playsound(location, 'modular_sand/sound/items/goatsound.ogg', 40, TRUE)
	qdel(src)

/obj/item/ammo_casing/energy/goat
	projectile_type = /obj/item/projectile/goat
	select_name = "goat"

/obj/item/gun/energy/goatgun
	name = "goat gun"
	desc = "В кого бы ты ни выстрелил, его ждёт бе-е-е-зобразный сюрприз." //ha ha I am funny man please laugh HAHAHAHAHAHAHAHA
	icon = 'modular_sand/icons/obj/guns/goatgun.dmi'
	icon_state = "goat_gun"
	item_state = "c20r"
	w_class = WEIGHT_CLASS_BULKY
	ammo_type = list(/obj/item/ammo_casing/energy/goat)
	cell_type = /obj/item/stock_parts/cell
	clumsy_check = 0
	selfcharge = 1

/obj/structure/ladder/unbreakable/goat
	name = "Ladder Out of King Goats Lair"
	desc = "Судя по всему, выход все это время был внутри него… отвратительно."
	resistance_flags = INDESTRUCTIBLE
	id = "goatlayer"
	height = 1
