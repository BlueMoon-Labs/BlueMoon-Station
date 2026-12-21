//падающий снег
/obj/effect/snowfall_visual
	name = "Snow Cloud"
	icon = 'icons/obj/snow_machine_fx.dmi'
	icon_state = "snowcloud"
	anchored = TRUE
	layer = FLY_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	resistance_flags = INDESTRUCTIBLE
//облако пара
/obj/effect/steam_visual
	name = "Steam"
	icon = 'icons/effects/96x96.dmi'
	icon_state = "smoke"
	anchored = TRUE
	layer = FLY_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	resistance_flags = INDESTRUCTIBLE
	alpha = 48
//дождь
/obj/effect/rain_visual
	name = "Rain"
	icon = 'icons/effects/effects.dmi'
	icon_state = "rain"
	anchored = TRUE
	layer = FLY_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	resistance_flags = INDESTRUCTIBLE
	alpha = 100
