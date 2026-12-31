/datum/hud/living/simple_animal
	ui_style = 'icons/mob/screen_gen.dmi'

/datum/hud/living/simple_animal/New(mob/living/owner)
	..()
	var/widescreenlayout = FALSE //CIT CHANGE - adds support for different hud layouts depending on widescreen pref
	if(owner.client && owner.client.prefs && owner.client.prefs.widescreenpref) //CIT CHANGE - ditto
		widescreenlayout = TRUE // CIT CHANGE - ditto

	pull_icon = new /atom/movable/screen/pull(null, src)
	pull_icon.icon = ui_style
	pull_icon.update_icon()
	pull_icon.screen_loc = ui_living_pull
	static_inventory += pull_icon

	var/mob/living/simple_animal/animal = astype(owner, /mob/living/simple_animal)
	if(animal?.can_aim_melee)
		zone_select = new /atom/movable/screen/zone_sel(null, src)
		zone_select.icon = ui_style
		zone_select.update_icon()
		static_inventory += zone_select

	//mob health doll! assumes whatever sprite the mob is
	healthdoll = new /atom/movable/screen/healthdoll/living(null, src)
	infodisplay += healthdoll

	var/atom/movable/screen/using

	using = new /atom/movable/screen/voretoggle(null, src) //We fancy Vore now
	using.icon = tg_ui_icon_to_cit_ui(ui_style)
	using.screen_loc = ui_voremode
	if(!widescreenlayout)
		using.screen_loc = ui_boxvore
	static_inventory += using
