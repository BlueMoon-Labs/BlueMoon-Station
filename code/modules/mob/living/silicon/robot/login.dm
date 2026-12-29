
/mob/living/silicon/robot/Login()
	..()
	if(module?.use_private_skin_optional_menu)
		module.show_optional_donator_borg_icon_menu(src, TRUE)
	regenerate_icons()
	// При первом входе связь с ядром установит deploy_init после подтверждения переноса.
	if(!shell || deployed)
		show_laws(0)
