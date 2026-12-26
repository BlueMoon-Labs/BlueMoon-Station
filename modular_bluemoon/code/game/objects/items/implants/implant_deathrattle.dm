GLOBAL_DATUM_INIT(inteqcrew_deathrattle_group, /datum/deathrattle_group, new)

/obj/item/implant/deathrattle/inteqcrew
	name = "Inteqs ship crew deathrattle implant"
	desc = "Надейтесь, что больше никто не умрёт, но будьте к этому готовы."

/obj/item/implant/deathrattle/inteqcrew/implant(mob/living/target, mob/user, silent = FALSE, force = FALSE)
	. = ..()
	group = GLOB.inteqcrew_deathrattle_group
	group.register(src)
