/datum/hud/dextrous/voidwalker/New(mob/living/owner)
	..()
	var/atom/movable/screen/voidwalker_camo/camouflage = new(null, src)
	static_inventory += camouflage

/atom/movable/screen/voidwalker_camo
	name = "Космическая маскировка"
	desc = "Включить или выключить невидимость в космосе. Атаки раскрывают вас на пять секунд."
	icon = 'modular_bluemoon/icons/hud/screen_voidwalker.dmi'
	icon_state = "camo_toggle"
	screen_loc = "WEST+1,SOUTH+2"

/atom/movable/screen/voidwalker_camo/Click()
	if(!istype(usr, /mob/living/simple_animal/voidwalker))
		return
	var/mob/living/simple_animal/voidwalker/walker = usr
	walker.camo_enabled = !walker.camo_enabled
	walker.update_void_environment()
	icon_state = walker.camo_enabled ? "camo_toggle" : "camo_toggle_off"
