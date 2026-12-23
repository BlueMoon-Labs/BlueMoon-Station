/obj/machinery/the_singularitygen/tesla
	name = "energy ball generator"
	desc = "Стоит облучить его ускорителем частиц — и башня Ворденклиф покажется детской игрушкой."
	icon = 'icons/obj/tesla_engine/tesla_generator.dmi'
	icon_state = "TheSingGen"
	creation_type = /obj/singularity/energy_ball

/obj/machinery/the_singularitygen/tesla/zap_act(power, zap_flags)
	if(zap_flags & ZAP_MACHINE_EXPLOSIVE)
		energy += power
