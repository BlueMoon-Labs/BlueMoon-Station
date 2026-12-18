/obj/item/robot_module/engineering/Initialize(mapload)
	basic_modules += /obj/item/pen
	basic_modules += /obj/item/stack/sheet/plasmaglass/cyborg
	basic_modules += /obj/item/stack/sheet/plasmarglass/cyborg
	basic_modules += /obj/item/stack/sheet/plasteel/cyborg
	basic_modules += /obj/item/stack/sheet/mineral/plasma/cyborg
	. = ..()

/obj/item/robot_module/butler/Initialize(mapload)
	basic_modules -= /obj/item/reagent_containers/borghypo/borgshaker
	basic_modules += /obj/item/reagent_containers/borghypo/borgshaker/beershaker
	basic_modules += /obj/item/reagent_containers/borghypo/borgshaker/juiceshaker
	basic_modules += /obj/item/reagent_containers/borghypo/borgshaker/sodashaker
	basic_modules += /obj/item/reagent_containers/borghypo/borgshaker/miscshaker
	. = ..()

/datum/robot_energy_storage/plasma
	name = "Plasma Buffer Container"
	recharge_rate = 0

/obj/item/robot_module/syndicatejack
	name = "Syndicate"
	basic_modules = list(
		/obj/item/assembly/flash/cyborg,
		/obj/item/borg/sight/thermal,
		/obj/item/extinguisher/mini,
		/obj/item/weldingtool/experimental,
		/obj/item/screwdriver/cyborg,
		/obj/item/wrench/cyborg,
		/obj/item/crowbar/cyborg,
		/obj/item/wirecutters/cyborg,
		/obj/item/multitool/cyborg,
		/obj/item/gripper,
		/obj/item/gripper/medical,
		/obj/item/lightreplacer/cyborg,
		/obj/item/stack/sheet/metal/cyborg,
		/obj/item/stack/sheet/glass/cyborg,
		/obj/item/stack/sheet/rglass/cyborg,
		/obj/item/stack/rods/cyborg,
		/obj/item/stack/tile/plasteel/cyborg,
		/obj/item/stack/cable_coil/cyborg,
		/obj/item/storage/part_replacer/bluespace/cyborg,
		/obj/item/restraints/handcuffs/cable/zipties,
		/obj/item/melee/baton/loaded,
		/obj/item/stack/medical/gauze/cyborg,
		/obj/item/shockpaddles/cyborg,
		/obj/item/healthanalyzer/advanced,
		/obj/item/surgical_drapes/advanced,
		/obj/item/retractor/advanced,
		/obj/item/surgicaldrill/advanced,
		/obj/item/scalpel/advanced,
		/obj/item/gun/medbeam,
		/obj/item/reagent_containers/borghypo/syndicate,
		/obj/item/stack/medical/bone_gel/cyborg,
		/obj/item/bonesetter,
		/obj/item/blood_filter,
		/obj/item/organ_storage,
		/obj/item/borg/cyborghug/medical,
		/obj/item/borg/lollipop,
		/obj/item/borg_shapeshifter,
		/obj/item/cyborg_inducer
		)

	ratvar_modules = list(
	/obj/item/clockwork/slab/cyborg/medical,
	/obj/item/clockwork/slab/cyborg/engineer,
	/obj/item/clockwork/replica_fabricator/cyborg)

	cyborg_base_icon = "synd_engi"
	moduleselect_icon = "malf"
	magpulsing = TRUE
	hat_offset = INFINITY
	canDispose = TRUE

/proc/borg_syndicate_skin_profiles()
	var/static/list/profiles
	if(profiles)
		return profiles
	var/list/previews = list(
		"Saboteur" = image(icon = 'icons/mob/robots.dmi', icon_state = "synd_engi"),
		"Medical" = image(icon = 'icons/mob/robots.dmi', icon_state = "synd_medical"),
		"Assault" = image(icon = 'icons/mob/robots.dmi', icon_state = "synd_sec"),
		"MissM" = image(icon = 'modular_splurt/icons/mob/robots.dmi', icon_state = "missm_syndie"), // SPLURT Addon (Skyrat Port)
		"Heavy" = image(icon = 'modular_splurt/icons/mob/robots.dmi', icon_state = "syndieheavy"), // SPLURT Addon (Skyrat Port)
		"Spider" = image(icon = 'modular_splurt/icons/mob/robots.dmi', icon_state = "spidersyndi"), // SPLURT Addon (Skyrat Port)
		"Chesty" = image(icon = 'modular_splurt/icons/mob/robots.dmi', icon_state = "chesty"), // SPLURT Addon (Skyrat Port)
		"RoboMaid" = image(icon = 'modular_splurt/icons/mob/robots.dmi', icon_state = "robomaid_synd"), // SPLURT Addon (Old Skyrat Port)
		"BootyNukie" = image(icon = 'modular_splurt/icons/mob/robots.dmi', icon_state = "bootynukie"), // SPLURT Addon (Hyper Port)
		"Meka Ninja" = image(icon = 'modular_splurt/icons/mob/robots_32x64.dmi', icon_state = "mekaninja"), //Krashly Request
		"FMeka Ninja" = image(icon = 'modular_splurt/icons/mob/robots_32x64.dmi', icon_state = "fmekaninja"), // Lyoll Request (Skyrat Port)
		"K4 Ninja" = image(icon = 'modular_splurt/icons/mob/robots_32x64.dmi', icon_state = "k4tninja"), // Lyoll Request (Skyrat Port)
		"MMeka Ninja" = image(icon = 'modular_splurt/icons/mob/robots_32x64.dmi', icon_state = "mmekaninja"), // Lyoll Request (Skyrat Port)
		"Drakemech" = image(icon = 'modular_sand/icons/mob/cyborg/drakemech.dmi', icon_state = "drakebox"),	//DarkSer request by Gardelin0
		"BootyGorlex" = image(icon = 'modular_splurt/icons/mob/robots.dmi', icon_state = "bootygorlex"), // SPLURT Addon (Hyper Port)
		"Meka" = image(icon = 'modular_splurt/icons/mob/robots_32x64.dmi', icon_state = "mekasyndi"), // SPLURT Addon (Bubbers Port)
		"M-Meka" = image(icon = 'modular_splurt/icons/mob/robots_32x64.dmi', icon_state = "mmekasyndi"), // SPLURT Addon (Bubbers Port)
		"F-Meka" = image(icon = 'modular_splurt/icons/mob/robots_32x64.dmi', icon_state = "fmekasyndi"), // SPLURT Addon (Bubbers Port)
		"K4T" = image(icon = 'modular_splurt/icons/mob/robots_32x64.dmi', icon_state = "k4tsyndi"), // SPLURT Addon (Bubbers Port)
		"Dullahan" = image(icon = 'modular_splurt/icons/mob/robots_32x64.dmi', icon_state = "dullahansyndi"),
		"Dullahan (Taur)" = image(icon = 'modular_bluemoon/icons/mob/robot/dullahan_taur.dmi', icon_state = "dullahantaurninja"),
		"Syndicate" = image(icon = 'modular_splurt/icons/mob/widerobot_synd.dmi', icon_state = "syndihounddark"),
		"K9-Dark" = image(icon = 'modular_citadel/icons/mob/widerobot.dmi', icon_state = "k9dark")
	)
	profiles = list()
	for(var/skin_name in previews)
		var/image/preview = previews[skin_name]
		var/list/profile = list("preview" = preview, "cyborg_base_icon" = preview.icon_state, "cyborg_icon_override" = preview.icon)
		profiles[skin_name] = profile
		switch(skin_name)
			if("Meka Ninja", "FMeka Ninja", "K4 Ninja", "MMeka Ninja")
				profile["hasrest"] = TRUE
			if("Drakemech")
				profile["cyborg_base_icon"] = "drake"
				profile["sleeper_overlay"] = "drakesecsleeper"
				profile["hat_offset"] = DRAKE_HAT_OFFSET
				profile["hasrest"] = TRUE
				profile["dogborg"] = TRUE
				profile["drakerest"] = TRUE
			if("Meka", "M-Meka", "F-Meka", "K4T", "Dullahan")
				profile["hat_offset"] = TALL_HAT_OFFSET
				profile["hasrest"] = TRUE
			if("Dullahan (Taur)")
				profile["hat_offset"] = DULLAHAN_TAUR_HAT_OFFSET
				profile["has_snowflake_deadsprite"] = TRUE
				profile["hasrest"] = TRUE
			if("Syndicate", "K9-Dark")
				profile["hat_offset"] = HOUND_HAT_OFFSET
				profile["hasrest"] = TRUE
				profile["dogborg"] = TRUE
				if(skin_name == "K9-Dark")
					profile["sleeper_overlay"] = "k9darksleeper"
	return profiles

/obj/item/robot_module/syndicatejack/be_transformed_to(obj/item/robot_module/old_module)
	var/mob/living/silicon/robot/R = loc
	var/list/profiles = borg_syndicate_skin_profiles()
	var/static/list/syndicatejack_icons
	if(!syndicatejack_icons)
		syndicatejack_icons = get_borg_skin_preview_icons(profiles)
	var/list/selectable_syndicatejack_icons = get_selectable_borg_icons(syndicatejack_icons, R.client)
	var/syndiejack_icon = show_radial_menu(R, R , selectable_syndicatejack_icons, custom_check = CALLBACK(src, PROC_REF(check_menu), R), radius = 42, require_near = TRUE)
	if(!syndiejack_icon)
		return FALSE
	if(apply_donator_borg_icon(syndiejack_icon, R.client))
		return ..()
	if(!apply_borg_skin_profile(profiles[syndiejack_icon]))
		return FALSE
	return ..()

/obj/item/robot_module/syndicatejack/rebuild_modules()
    ..()
    var/mob/living/silicon/robot/syndicatejack = loc
    syndicatejack.scrambledcodes = TRUE // We're rouge now

/obj/item/robot_module/syndicatejack/remove_module(obj/item/I, delete_after)
    ..()
    var/mob/living/silicon/robot/syndicatejack = loc
    syndicatejack.scrambledcodes = FALSE // Friends with the AI again

/obj/item/robot_module/roleplay
	name = "Roleplay"
	basic_modules = list(
		/obj/item/assembly/flash/cyborg,
		/obj/item/extinguisher/mini,
		/obj/item/weldingtool/largetank/cyborg,
		/obj/item/screwdriver/cyborg,
		/obj/item/wrench/cyborg,
		/obj/item/crowbar/cyborg,
		/obj/item/wirecutters/cyborg,
		/obj/item/multitool/cyborg,
		/obj/item/stack/sheet/metal/cyborg,
		/obj/item/stack/sheet/glass/cyborg,
		/obj/item/stack/sheet/rglass/cyborg,
		/obj/item/stack/rods/cyborg,
		/obj/item/stack/tile/plasteel/cyborg,
		/obj/item/stack/cable_coil/cyborg,
		/obj/item/restraints/handcuffs/cable/zipties,
		/obj/item/rsf/cyborg,
		/obj/item/reagent_containers/food/drinks/drinkingglass,
		/obj/item/reagent_containers/borghypo/borgshaker/beershaker,
		/obj/item/reagent_containers/borghypo/borgshaker/juiceshaker,
		/obj/item/reagent_containers/borghypo/borgshaker/sodashaker,
		/obj/item/reagent_containers/borghypo/borgshaker/miscshaker,
		/obj/item/soap/nanotrasen,
		/obj/item/borg/cyborghug,
		/obj/item/dogborg_nose,
		/obj/item/dogborg_tongue,
		/obj/item/borg_shapeshifter/stable)
	moduleselect_icon = "standard"
	hat_offset = -3

/obj/item/robot_module/Initialize(mapload)
	basic_modules += /obj/item/dildo/custom
	. = ..()
