/obj/item/grenade/empgrenade
	name = "classic EMP grenade"
	desc = "Он предназначен для того, чтобы нанести ущерб электронным системам."
	icon_state = "emp"
	item_state = "emp"

/obj/item/grenade/empgrenade/prime(mob/living/lanced_by)
	. = ..()
	update_mob()
	empulse_using_range(src, 14)
	qdel(src)
