// Bluemoon ADD: Vox MOD skins use the Paradise raider sprites without replacing MOD behavior.

/datum/mod_theme/vox // Bluemoon ADD
	name = "Vox raider"
	desc = "Модульный скафандр с обшивкой рейдеров-воксов."
	default_skin = "vox_trooper"
	skins = list(
		"vox_trooper" = MOD_PRESET_DEFAULT,
		"vox_scout" = MOD_PRESET_DEFAULT,
		"vox_medic" = MOD_PRESET_DEFAULT,
		"vox_mechanic" = MOD_PRESET_DEFAULT,
		"vox_heavy" = MOD_PRESET_DEFAULT,
	)

/obj/item/mod/control/pre_equipped/vox // Bluemoon ADD
	theme = /datum/mod_theme/vox
	starting_frequency = null
	initial_modules = list(/obj/item/mod/module/storage, /obj/item/mod/module/flashlight)

/obj/item/mod/control/pre_equipped/vox/scout // Bluemoon ADD
	applied_skin = "vox_scout"

/obj/item/mod/control/pre_equipped/vox/medic // Bluemoon ADD
	applied_skin = "vox_medic"

/obj/item/mod/control/pre_equipped/vox/mechanic // Bluemoon ADD
	applied_skin = "vox_mechanic"

/obj/item/mod/control/pre_equipped/vox/heavy // Bluemoon ADD
	applied_skin = "vox_heavy"

/obj/item/modsuit_modkit/vox // Bluemoon ADD
	name = "Vox raider MOD appearance kit"
	desc = "Одноразовый набор обшивки MOD-костюма. Выбери вариант через Alt+ЛКМ; броня, модули и мощность костюма не меняются."
	new_theme = /datum/mod_theme/vox
	var/skin_choice = "vox_trooper"
	unique_reskin = list(
		"Trooper" = list("skin_choice" = "vox_trooper"),
		"Scout" = list("skin_choice" = "vox_scout"),
		"Medic" = list("skin_choice" = "vox_medic"),
		"Mechanic" = list("skin_choice" = "vox_mechanic"),
		"Heavy" = list("skin_choice" = "vox_heavy"),
	)

/obj/item/modsuit_modkit/vox/apply_skin(obj/item/mod/control/modsuit, mob/living/user) // Bluemoon ADD
	if(QDELETED(modsuit) || !(skin_choice in new_theme?.skins) || !modsuit.set_visual_skin(skin_choice))
		return FALSE
	modsuit.restore_modkit_style()
	to_chat(user, span_notice("Оформление MOD-костюма изменено."))
	qdel(src)
	return TRUE
