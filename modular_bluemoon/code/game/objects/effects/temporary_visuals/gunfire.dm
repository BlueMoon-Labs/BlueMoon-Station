/// A short burst at a fixed location. Existing particles fade out after emission stops.
/obj/effect/temp_visual/particle_burst
	name = "particle burst"
	icon = null
	randomdir = FALSE
	blocks_emissive = EMISSIVE_BLOCK_NONE
	var/emission_timer

/obj/effect/temp_visual/particle_burst/Initialize(mapload, particles/particle_set, emit_time)
	if(!particle_set)
		. = ..()
		return INITIALIZE_HINT_QDEL
	particles = particle_set
	duration = emit_time + particles.lifespan
	. = ..()
	emission_timer = addtimer(CALLBACK(src, PROC_REF(stop_emitting)), emit_time, TIMER_STOPPABLE)

/obj/effect/temp_visual/particle_burst/proc/stop_emitting()
	emission_timer = null
	particles.spawning = 0

/obj/effect/temp_visual/particle_burst/Destroy()
	deltimer(emission_timer)
	QDEL_NULL(particles)
	return ..()

/particles/barrel_smoke
	icon = 'modular_bluemoon/icons/effects/gunfire/96x96.dmi'
	icon_state = "smoke5"
	width = 500
	height = 500
	count = 5
	spawning = 15
	lifespan = 0.5 SECONDS
	fade = 0.4 SECONDS
	grow = 0.12
	drift = generator("circle", 8, 8)
	scale = 0.1
	spin = generator("num", -20, 20)
	friction = generator("num", 0.3, 0.6)

/obj/item/gun/proc/emit_barrel_smoke(atom/user, atom/target)
	var/turf/origin = get_turf(src)
	if(!origin)
		return
	var/turf/target_turf = get_turf(target)
	var/angle = dir2angle(user ? user.dir : dir)
	if(target_turf && target_turf != origin && target_turf.z == origin.z)
		angle = Get_Angle(user ? user : origin, target)
	var/forward_x = sin(angle)
	var/forward_y = cos(angle)
	var/particles/barrel_smoke/smoke = new
	smoke.position = list(forward_x * 10, forward_y * 10)
	smoke.velocity = list(forward_x * 40, forward_y * 40)
	new /obj/effect/temp_visual/particle_burst(origin, smoke, 0.3 SECONDS)

/particles/projectile_debris
	icon = 'modular_bluemoon/icons/effects/gunfire/generic.dmi'
	width = 500
	height = 500
	count = 8
	spawning = 8
	lifespan = 0.7 SECONDS
	fade = 0.4 SECONDS
	drift = generator("circle", 0, 7)
	scale = 0.7
	friction = generator("num", 0.1, 0.15)
	spin = generator("num", -20, 20)

/particles/projectile_impact_smoke
	icon = 'modular_bluemoon/icons/effects/gunfire/96x96.dmi'
	icon_state = "smoke4"
	width = 500
	height = 500
	count = 20
	spawning = 20
	lifespan = 0.7 SECONDS
	fade = 0.6 SECONDS
	grow = 0.06
	scale = 0.08
	spin = generator("num", -20, 20)
	friction = generator("num", 0.1, 0.5)

/obj/item/projectile/proc/emit_impact_particles(turf/impact_turf, atom/target, offset_x, offset_y)
	var/impact_angle = isnull(Angle) ? Get_Angle(starting, target) : Angle
	var/list/velocity = list(-15 * sin(impact_angle), -15 * cos(impact_angle))
	var/list/position = list(offset_x, offset_y)
	var/particles/projectile_impact_smoke/smoke = new
	smoke.position = position
	smoke.velocity = velocity
	new /obj/effect/temp_visual/particle_burst(impact_turf, smoke, 0.2 SECONDS)

	var/particles/projectile_debris/debris = new
	debris.icon_state = target.projectile_debris_icon_state
	debris.position = position
	debris.velocity = velocity
	new /obj/effect/temp_visual/particle_burst(impact_turf, debris, 0.2 SECONDS)

/atom
	/// Particle sprite for projectile impacts. Null disables impact particles on this atom.
	var/projectile_debris_icon_state

/obj
	projectile_debris_icon_state = "spark"

/obj/effect
	projectile_debris_icon_state = null

/turf/closed
	projectile_debris_icon_state = "spark"

/obj/structure/window
	projectile_debris_icon_state = "glass"

/obj/structure/flora/rock
	projectile_debris_icon_state = "rock"

/obj/structure/flora/rock/icy
	projectile_debris_icon_state = "snow"

/obj/structure/flora/rock/pile/icy
	projectile_debris_icon_state = "snow"

/obj/structure/flora/rock/jungle
	projectile_debris_icon_state = "leaf"

/obj/structure/flora/rock/pile/largejungle
	projectile_debris_icon_state = "leaf"

/obj/structure/fermenting_barrel
	projectile_debris_icon_state = "wood"

/obj/structure/barricade/wooden
	projectile_debris_icon_state = "wood"

/obj/structure/barricade/wooden/crude/snow
	projectile_debris_icon_state = "snow"

/obj/structure/chair/wood
	projectile_debris_icon_state = "wood"

/obj/structure/bookcase
	projectile_debris_icon_state = "wood"

/obj/structure/table_frame/wood
	projectile_debris_icon_state = "wood"

/obj/structure/table/wood
	projectile_debris_icon_state = "wood"

/obj/structure/falsewall/wood
	projectile_debris_icon_state = "wood"

/turf/closed/mineral
	projectile_debris_icon_state = "rock"

/turf/closed/mineral/random/snow
	projectile_debris_icon_state = "snow"

/turf/closed/mineral/random/labormineral/ice
	projectile_debris_icon_state = "snow"

/turf/closed/mineral/snowmountain
	projectile_debris_icon_state = "snow"

/turf/closed/indestructible/rock
	projectile_debris_icon_state = "rock"

/turf/closed/indestructible/rock/snow
	projectile_debris_icon_state = "snow"

/turf/closed/wall/ice
	projectile_debris_icon_state = "snow"

/turf/closed/wall/mineral/snow
	projectile_debris_icon_state = "snow"

/turf/closed/wall/mineral/wood
	projectile_debris_icon_state = "wood"
