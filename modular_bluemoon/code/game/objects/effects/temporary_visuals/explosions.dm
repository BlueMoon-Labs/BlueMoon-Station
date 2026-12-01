/particles/blast
	width = 750
	height = 750

/particles/blast/smoke
	icon = 'modular_bluemoon/icons/effects/gunfire/96x96.dmi'
	icon_state = "smoke3"
	width = 1000
	height = 1000
	count = 75
	spawning = 75
	gradient = list("#FA9632", "#C3630C", "#333333", "#808080", "#FFFFFF")
	lifespan = 2 SECONDS
	fade = 1.5 SECONDS
	color = generator("num", 0, 0.25)
	color_change = generator("num", 0.04, 0.05)
	velocity = generator("circle", 15, 15)
	drift = generator("circle", 0, 1, NORMAL_RAND)
	spin = generator("num", -20, 20)
	friction = generator("num", 0.1, 0.5)
	gravity = list(1, 2)
	scale = 0.25
	grow = 0.05

/particles/blast/smoke/large
	scale = 0.5
	velocity = generator("circle", 23, 23)

/particles/blast/smoke/small
	count = 25
	spawning = 25
	velocity = generator("circle", 10, 10)

/particles/blast/smoke/water
	icon_state = list("smoke4" = 1, "smoke5" = 1)
	gradient = null
	color = COLOR_WHITE
	color_change = 0
	scale = 0.15
	grow = 0.02

/particles/blast/wave
	icon = 'modular_bluemoon/icons/effects/gunfire/96x96.dmi'
	icon_state = "smoke3"
	count = 75
	spawning = 75
	lifespan = 1.5 SECONDS
	fade = 1 SECONDS
	gradient = list("#BA9F6D", "#808080", "#FFFFFF")
	color = generator("num", 0, 0.25)
	color_change = generator("num", 0.07, 0.08)
	rotation = generator("num", -45, 45)
	scale = 0.25
	grow = 0.05
	friction = 0.05

/particles/blast/wave/small
	count = 45
	spawning = 45
	scale = 0.1

/particles/blast/wave/water
	icon_state = "smoke5"
	gradient = null
	color = COLOR_WHITE
	color_change = 0
	scale = 0.45

/particles/blast/dust
	icon = 'modular_bluemoon/icons/effects/gunfire/96x157.dmi'
	icon_state = "smoke"
	width = 500
	height = 500
	count = 80
	spawning = 10
	lifespan = 1.5 SECONDS
	fade = 1 SECONDS
	fadein = 0.3 SECONDS
	scale = generator("num", 0.15, 0.18)
	position = generator("sphere", 150, 150)
	color = COLOR_BROWN
	velocity = list(0, 12)
	grow = list(0, 0.01)
	gravity = list(0, -1.25)

/particles/blast/dust/water
	icon_state = "smoke2"
	color = COLOR_WHITE

/particles/blast/plume
	icon = 'modular_bluemoon/icons/effects/gunfire/96x157.dmi'
	icon_state = "smoke"
	gradient = list("#FA9632", "#C3630C", "#333333", "#808080", "#FFFFFF")
	count = 3
	spawning = 3
	lifespan = 2 SECONDS
	fade = 1 SECONDS
	fadein = 0.3 SECONDS
	scale = generator("num", 0.5, 1)
	position = generator("box", list(-12, 32), list(12, 48), NORMAL_RAND)
	color = generator("num", 0, 0.25)
	color_change = generator("num", 0.04, 0.05)
	velocity = list(0, 12)
	grow = list(0, 0.025)
	gravity = list(0, -1)

/particles/blast/plume/large
	velocity = list(0, 25)
	scale = generator("num", 1, 1.25)
	grow = list(0, 0.03)
	gravity = list(0, -2)

/particles/blast/plume/water
	icon_state = "smoke2"
	gradient = null
	color = COLOR_WHITE
	color_change = 0
	scale = generator("num", 1, 1.25)
	grow = list(0, 0.05)

/particles/blast/falling_debris
	icon = 'modular_bluemoon/icons/effects/gunfire/generic.dmi'
	icon_state = "rock"
	count = 75
	spawning = 75
	lifespan = 2 SECONDS
	fade = 0.5 SECONDS
	position = generator("sphere", 16, 16)
	color = COLOR_DARK_BROWN
	velocity = list(0, 26)
	scale = generator("num", 1, 2)
	gravity = list(0, -3)
	friction = 0.02
	drift = generator("circle", 0, 1.5)

/particles/blast/falling_debris/small
	count = 40
	spawning = 40

/particles/blast/falling_debris/water
	icon_state = "cross"
	color = COLOR_WHITE

/particles/blast/sparks
	icon = 'modular_bluemoon/icons/effects/gunfire/64x64.dmi'
	icon_state = "flare"
	count = 40
	spawning = 20
	lifespan = 1.5 SECONDS
	fade = 1.5 SECONDS
	position = generator("sphere", 8, 8)
	scale = 0.1
	friction = 0.1

/particles/blast/sparks/water
	icon = 'modular_bluemoon/icons/effects/gunfire/generic.dmi'
	icon_state = "cross"
	scale = 1.25

/// The flash and particle rings used by the main explosion proc.
/obj/effect/temp_visual/explosion/particle_blast
	icon = null
	icon_state = null
	pixel_x = 0
	pixel_y = 0
	duration = 1.5 SECONDS
	randomdir = FALSE
	blocks_emissive = EMISSIVE_BLOCK_NONE
	light_system = COMPLEX_LIGHT

/obj/effect/temp_visual/explosion/particle_blast/Initialize(mapload, radius, devastation_range, heavy_impact_range)
	. = ..()
	var/turf/epicenter = get_turf(src)
	if(!epicenter)
		return INITIALIZE_HINT_QDEL

	// Keep the effect within the rendering budget even for uncapped explosions.
	var/visual_radius = clamp(radius, 1, LIGHTING_MAX_RANGE)
	set_light(visual_radius, min(visual_radius, 4), LIGHT_COLOR_LAVA)
	var/large = devastation_range > 0
	var/small = !large && heavy_impact_range <= 0
	var/in_water = istype(epicenter, /turf/open/water)
	if(!in_water)
		var/mutable_appearance/flash = mutable_appearance('modular_bluemoon/icons/effects/gunfire/96x96.dmi', "explosion")
		flash.pixel_x = -32
		flash.pixel_y = -32
		var/matrix/rotation = matrix()
		rotation.Turn(rand(0, 359))
		flash.transform = rotation
		add_overlay(flash)

	var/particles/blast/smoke/smoke
	var/particles/blast/wave/wave
	var/particles/blast/dust/dust
	var/particles/blast/plume/plume
	var/particles/blast/falling_debris/debris
	var/particles/blast/sparks/sparks
	if(in_water)
		smoke = new /particles/blast/smoke/water
		wave = new /particles/blast/wave/water
		dust = new /particles/blast/dust/water
		plume = new /particles/blast/plume/water
		debris = new /particles/blast/falling_debris/water
		sparks = new /particles/blast/sparks/water
	else
		if(large)
			smoke = new /particles/blast/smoke/large
			plume = new /particles/blast/plume/large
		else if(small)
			smoke = new /particles/blast/smoke/small
			plume = new
		else
			smoke = new
			plume = new
		wave = small ? new /particles/blast/wave/small : new /particles/blast/wave
		debris = small ? new /particles/blast/falling_debris/small : new /particles/blast/falling_debris
		dust = new
		sparks = new

	var/wave_speed = 5 * visual_radius
	if(large)
		wave_speed = 6 * visual_radius
	else if(small)
		wave_speed = 3 * visual_radius
	wave.velocity = generator("circle", wave_speed, wave_speed)
	sparks.velocity = generator("circle", 8 * visual_radius, 8 * visual_radius)
	new /obj/effect/temp_visual/particle_burst(epicenter, wave, 0.5 SECONDS)
	new /obj/effect/temp_visual/particle_burst(epicenter, smoke, 0.5 SECONDS)
	new /obj/effect/temp_visual/particle_burst(epicenter, plume, 0.5 SECONDS)
	new /obj/effect/temp_visual/particle_burst(epicenter, debris, 0.5 SECONDS)
	new /obj/effect/temp_visual/particle_burst(epicenter, sparks, 0.5 SECONDS)
	new /obj/effect/temp_visual/particle_burst(epicenter, dust, 1 SECONDS)
