/turf/closed
	layer = CLOSED_TURF_LAYER
	plane = WALL_PLANE
	opacity = 1
	density = TRUE
	blocks_air = 1
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE
	rad_insulation = RAD_MEDIUM_INSULATION
	pass_flags_self = PASSCLOSEDTURF
	wave_explosion_block = 10
	wave_explosion_multiply = 0.75
	/// How much we block yelling
	var/yelling_resistance = 10
	/// how much of inbound yelling to dampen
	var/yelling_dampen = 0.5

/turf/closed/Initialize(mapload)
	. = ..()

/turf/closed/AfterChange()
	. = ..()
	SSair.high_pressure_delta -= src

/turf/closed/get_smooth_underlay_icon(mutable_appearance/underlay_appearance, turf/asking_turf, adjacency_dir)
	return FALSE

/turf/closed/indestructible
	name = "wall"
	icon = 'icons/turf/walls.dmi'
	explosion_block = 50
	wave_explosion_block = INFINITY

/turf/closed/indestructible/rust_heretic_act()
	return

/turf/closed/indestructible/TerraformTurf(path, new_baseturf, flags, defer_change = FALSE, ignore_air = FALSE)
	return

/turf/closed/indestructible/acid_act(acidpwr, acid_volume, acid_id)
	return FALSE

/turf/closed/indestructible/Melt()
	to_be_destroyed = FALSE
	return src

/turf/closed/indestructible/singularity_act()
	return

/turf/closed/indestructible/wall
	name = "Wall"
	desc = "Стена с металлическим покрытием. Прочная."
	icon = 'icons/turf/walls/wall.dmi'
	icon_state = "wall"
	baseturfs = /turf/closed/indestructible/wall
	smooth = SMOOTH_TRUE
	canSmoothWith = list(/obj/structure/falsewall, /turf/closed/wall, /turf/closed/indestructible/wall)

/turf/closed/indestructible/oldshuttle
	name = "strange shuttle wall"
	icon = 'icons/turf/shuttleold.dmi'
	icon_state = "block"

/turf/closed/indestructible/sandstone
	name = "sandstone wall"
	desc = "Стена с обшивкой из песчаника. Шершавая."
	icon = 'icons/turf/walls/sandstone_wall.dmi'
	icon_state = "sandstone"
	baseturfs = /turf/closed/indestructible/sandstone
	smooth = SMOOTH_TRUE

/turf/closed/indestructible/wood
	name = "wooden wall"
	desc = "Стена с деревянной обшивкой. Жёсткая."
	icon = 'icons/turf/walls/wood_wall.dmi'
	icon_state = "wood"
	baseturfs = /turf/closed/indestructible/wood
	smooth = SMOOTH_TRUE
	canSmoothWith = list(/obj/structure/falsewall/wood, /turf/closed/wall/mineral/wood, /turf/closed/indestructible/wood)

/turf/closed/indestructible/oldshuttle/corner
	icon_state = "corner"

/turf/closed/indestructible/splashscreen
	name = "Space Station 13"
	desc = null
	icon = 'icons/blanks/blank_title.png'
	icon_state = ""
	plane = SPLASHSCREEN_PLANE
	bullet_bounce_sound = null

INITIALIZE_IMMEDIATE(/turf/closed/indestructible/splashscreen)

/turf/closed/indestructible/splashscreen/Initialize(mapload)
	. = ..()
	SStitle.splash_turf = src
	if(SStitle.icon)
		icon = SStitle.icon
		handle_generic_titlescreen_sizes()

///helper proc that will center the screen if the icon is changed to a generic width, to make admins have to fudge around with pixel_x less. returns null
/turf/closed/indestructible/splashscreen/proc/handle_generic_titlescreen_sizes() //BlueMoon reload
	// Width() спрашивается у самой SStitle.icon, а не у копии через icon(): копия - это
	// ещё один /icon/New(), то есть полная распаковка заставки в память ради одного числа.
	// На 25-мегабайтном GIF это было 500 МБ непрерывного блока на каждый вызов.
	var/icon/title_icon = SStitle.icon
	if(!title_icon)
		return
	var/width = title_icon.Width()
	pixel_x = (672 - width) * 0.5 //The title screen is mapped with the expectation that it's 672x480. Should probably turn the title screen size into a define some time!


/turf/closed/indestructible/splashscreen/vv_edit_var(var_name, var_value)
	. = ..()
	if(.)
		switch(var_name)
			if(NAMEOF(src, icon))
				// Через сеттер, а не присваиванием: он же пересобирает .rsc-ссылку, из
				// которой заставку берёт сплеш-экран (см. title_splash_icon).
				SStitle.set_title_icon(icon)
				// Сеттер подгоняет размер КАНОНИЧЕСКОМУ турфу заставки (SStitle.splash_turf),
				// а вареэдитят иногда не его: свой размер турф подгоняет себе сам.
				handle_generic_titlescreen_sizes()

/turf/closed/indestructible/start_area
	name = null
	desc = null
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/turf/closed/indestructible/riveted
	icon = 'icons/turf/walls/riveted.dmi'
	icon_state = "riveted"
	smooth = SMOOTH_MORE|SMOOTH_TRUE
	canSmoothWith = list(
		/turf/closed/indestructible/riveted,
		/turf/closed/indestructible/fakeglass,
		/obj/structure/window,
	)
	explosion_block = INFINITY

/turf/closed/indestructible/syndicate
	icon = 'icons/turf/walls/plastitanium_wall.dmi'
	icon_state = "box"
	smooth = SMOOTH_TRUE

/turf/closed/indestructible/riveted/uranium
	icon = 'icons/turf/walls/uranium_wall.dmi'
	icon_state = "uranium"

/turf/closed/indestructible/abductor
	icon = 'icons/turf/walls/abductor_wall.dmi'
	icon_state = "abductor"
	smooth = SMOOTH_TRUE|SMOOTH_DIAGONAL
	canSmoothWith = list(/turf/closed/indestructible/abductor, /obj/structure/falsewall/abductor)

/turf/closed/indestructible/opshuttle
	icon_state = "wall3"

/turf/closed/indestructible/fakeglass
	name = "window"
	icon_state = "fake_window"
	opacity = 0
	/// Lets lasers with PASSGLASS pass like normal windows; still blocks mobs (they do not use PASSGLASS for movement).
	pass_flags_self = PASSCLOSEDTURF | PASSGLASS
	smooth = SMOOTH_MORE|SMOOTH_TRUE
	canSmoothWith = list(/turf/closed/indestructible/fakeglass, /turf/closed/indestructible/riveted)
	icon = 'icons/obj/smooth_structures/reinforced_window.dmi'

/turf/closed/indestructible/fakeglass/Initialize(mapload)
	. = ..()
	icon_state = null //set the icon state to null, so our base state isn't visible
	underlays += mutable_appearance('icons/obj/structures.dmi', "grille") //add a grille underlay
	underlays += mutable_appearance('icons/turf/floors.dmi', "plating") //add the plating underlay, below the grille

/turf/closed/indestructible/fakedoor
	name = "CentCom Access"
	icon = 'icons/obj/doors/airlocks/centcom/centcom.dmi'
	icon_state = "fake_door"

/turf/closed/indestructible/rock
	name = "dense rock"
	desc = "Чрезвычайно плотно упакованная порода, большинство горнодобывающих инструментов или взрывчатых веществ никогда не смогут пройти через нее."
	icon = 'icons/turf/mining.dmi'
	icon_state = "rock"

/turf/closed/indestructible/rock/ash
	name = "dense ash rock"
	icon = 'icons/turf/mining.dmi'
	icon_state = "rock2"
	smooth = SMOOTH_MORE | SMOOTH_BORDER
	canSmoothWith = null
	var/smooth_icon = 'icons/turf/walls/rock_wall.dmi'

/turf/closed/indestructible/rock/ash/Initialize(mapload)
	canSmoothWith = GLOB.mineral_smooth_targets
	. = ..()
	var/matrix/M = new
	M.Translate(-4, -4)
	transform = M
	icon = smooth_icon

/turf/closed/indestructible/rock/snow
	name = "mountainside"
	desc = "Чрезвычайно плотно слежавшаяся скала, покрытая многовековым слоем льда и снега."
	icon = 'icons/turf/walls.dmi'
	icon_state = "snowrock"
	turf_flags = TURF_FLAGS_DEFAULT | TURF_BULLET_SIZZLE
	bullet_bounce_sound = null

/turf/closed/indestructible/rock/snow/ice
	name = "iced rock"
	desc = "Чрезвычайно плотно упакованные пласты льда и камня, выкованные за годы сурового холода."
	icon = 'icons/turf/walls.dmi'
	icon_state = "icerock"

/turf/closed/indestructible/rock/snow/ice/ore
	icon = 'icons/turf/walls/icerock_wall.dmi'
	icon_state = "icerock"
	smooth = SMOOTH_MORE|SMOOTH_BORDER
	canSmoothWith = list (/turf/closed)
	pixel_x = -4
	pixel_y = -4


/turf/closed/indestructible/paper
	name = "thick paper wall"
	desc = "Стена, покрытая непроницаемыми листами бумаги."
	icon = 'icons/turf/walls.dmi'
	icon_state = "paperwall"

/turf/closed/indestructible/necropolis
	name = "necropolis wall"
	desc = "Казалось бы, непробиваемая стена."
	icon = 'icons/turf/walls.dmi'
	icon_state = "necro"
	explosion_block = 50
	baseturfs = /turf/closed/indestructible/necropolis

/turf/closed/indestructible/necropolis/get_smooth_underlay_icon(mutable_appearance/underlay_appearance, turf/asking_turf, adjacency_dir)
	underlay_appearance.icon = 'icons/turf/floors.dmi'
	underlay_appearance.icon_state = "necro1"
	return TRUE

/turf/closed/indestructible/riveted/boss
	name = "necropolis wall"
	desc = "Толстая, казалось бы, нерушимая каменная стена."
	icon = 'icons/turf/walls/boss_wall.dmi'
	icon_state = "wall"
	canSmoothWith = list(/turf/closed/indestructible/riveted/boss, /turf/closed/indestructible/riveted/boss/see_through)
	explosion_block = 50
	baseturfs = /turf/closed/indestructible/riveted/boss

/turf/closed/indestructible/riveted/boss/see_through
	opacity = FALSE

/turf/closed/indestructible/riveted/boss/get_smooth_underlay_icon(mutable_appearance/underlay_appearance, turf/asking_turf, adjacency_dir)
	underlay_appearance.icon = 'icons/turf/floors.dmi'
	underlay_appearance.icon_state = "basalt"
	return TRUE

/turf/closed/indestructible/riveted/hierophant
	name = "wall"
	desc = "Стена из странного металла. Квадраты на нем пульсируют по предсказуемому шаблону."
	icon = 'icons/turf/walls/hierophant_wall.dmi'
	icon_state = "wall"

/turf/closed/indestructible/rock/glacierrock
	name = "unaturally hard ice wall"
	desc = "Лед, закаленный тысячами лет, вам не пробиться."
	icon = 'icons/turf/walls.dmi'
	icon_state = "snow_rock"

/turf/closed/indestructible/rock/glacierrock/blue
	name = "blue ice wall"
	desc = "Невероятные сжимающие силы, сформировавшие эту прочную ледяную стену, придали ей синий цвет."
	icon = 'icons/turf/walls.dmi'
	icon_state = "ice"
	canSmoothWith = list(/turf/closed/indestructible/rock/glacierrock/blue)

/turf/closed/get_yelling_resistance(power)
	return yelling_resistance + (power * yelling_dampen)
