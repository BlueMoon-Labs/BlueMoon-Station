GLOBAL_DATUM_INIT(inteqcrew_deathrattle_group, /datum/deathrattle_group, new)

/obj/item/implant/deathrattle/inteqcrew
	name = "Inteqs ship crew deathrattle implant"
	desc = "Надеюсь, никто больше не умрет, готовьтесь к тому, когда они это сделают."

/obj/item/implant/deathrattle/inteqcrew/implant(mob/living/target, mob/user, silent = FALSE, force = FALSE)
	. = ..()
	group = GLOB.inteqcrew_deathrattle_group
	group.register(src)
