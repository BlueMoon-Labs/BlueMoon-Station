/datum/hud/living/simple_animal
	ui_style = 'icons/mob/screen_gen.dmi'

/datum/hud/living/simple_animal/New(mob/living/owner)
	..()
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
