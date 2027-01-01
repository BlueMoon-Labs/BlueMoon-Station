/obj/item/grenade/empgrenade
	name = "classic EMP grenade"
	desc = "Предназначена для выведения из строя электронных систем."
	icon_state = "emp"
	item_state = "emp"

/obj/item/grenade/empgrenade/prime(mob/living/lanced_by)
	. = ..()
	update_mob()
	empulse_using_range(src, 14)
	qdel(src)
