/obj/item/gun/magic/wand/book
	name = "blank spellbook"
	desc = "Это не просто книга, это КНИГА ЗАКЛИНАНИЙ!"
	ammo_type = /obj/item/ammo_casing/magic
	icon = 'icons/obj/library.dmi'
	icon_state = "book"
	w_class = WEIGHT_CLASS_NORMAL
	charges = 10 //We start with max pages
	max_charges = 10
	variable_charges = FALSE

/obj/item/gun/magic/wand/book/zap_self(mob/living/user)
	to_chat(user, "The book has [charges] page\s remaining.</span>")

/obj/item/gun/magic/wand/book/attackby(obj/item/S, mob/living/user, params)
	if(!istype(S, /obj/item/paper))
		return ..()
	if(charges < max_charges)
		charges++
		recharge_newshot()
		to_chat(user, "You add a new page to [src].</span>")
		qdel(S)
		update_icon()
		process()
	else
		to_chat(user, "The [src] has no more room for pages!</span>")

//////////////////////
//Spell Book - SPARK//
//////////////////////

/obj/item/gun/magic/wand/book/spark
	name = "Spell Book of Spark"
	desc = "Книга заклинаний, стреляющая горящими страницами, чтобы поджечь цель!"
	ammo_type = /obj/item/ammo_casing/magic/book/spark
	icon_state = "spellbook_spark"

//////////////////////
//Spell Book - PAGE///
//////////////////////

/obj/item/gun/magic/wand/book/page
	name = "Spell Book of Throw"
	desc = "Книга заклинаний, бросающая страницы в цель!"
	ammo_type = /obj/item/ammo_casing/magic/book
	icon_state = "spellbook_page"

//////////////////////
//Spell Book - SHOCK//
//////////////////////

/obj/item/gun/magic/wand/book/shock
	name = "Spell Book of Shock"
	desc = "Книга заклинаний, страницы которой улавливают энергию в воздухе и посылают ее в цель!"
	ammo_type = /obj/item/ammo_casing/magic/book/shock
	icon_state = "spellbook_shock"

////////////////////////
//Spell Book - HEALING//
////////////////////////

/obj/item/gun/magic/wand/book/healing
	name = "Spell Book of Mending"
	desc = "Книга заклинаний, страницы которой исцеляют и восстанавливают цель! На задней обложке перечислено, на кого она действует: похоже, только на существ из плоти и металла..."
	ammo_type = /obj/item/ammo_casing/magic/book/heal
	icon_state = "spellbook_healing"
