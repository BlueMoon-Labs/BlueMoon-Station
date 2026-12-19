// Ported from ASSCENES/DarkParadise, commit 7213335a726a667914cf175d150e4d3ef21feab1 (AGPL-3.0).
#define MASTER_SPARK_RANGE 40
#define MASTER_SPARK_CHARGE_TIME (1 SECONDS)
#define MASTER_SPARK_MOB_DPS 60
#define MASTER_SPARK_OBJ_DPS 200
#define MASTER_SPARK_THEME_DELAY (0.3 SECONDS)
#define MASTER_SPARK_THEME_LENGTH (5.1 SECONDS)
#define MASTER_SPARK_DURATION (MASTER_SPARK_THEME_DELAY + MASTER_SPARK_THEME_LENGTH)
#define MASTER_SPARK_KNOCKDOWN_TIME (5 SECONDS)
#define MASTER_SPARK_KNOCKBACK_RANGE 5
#define MASTER_SPARK_SEGMENT 3
#define MASTER_SPARK_COOLDOWN (60 SECONDS)
#define MASTER_SPARK_FIRE_DURATION (20 SECONDS)
#define MASTER_SPARK_FIRE_STACKS 20
#define MASTER_SPARK_FADE_TIME (0.4 SECONDS)
#define MASTER_SPARK_TEX_SIZE 96
#define MASTER_SPARK_TEX_FRAMES 8
#define MASTER_SPARK_TEX_DELAY 0.2

GLOBAL_LIST_EMPTY(master_spark_textures)
GLOBAL_DATUM(master_spark_flare, /icon)

/datum/spellbook_entry/item/master_spark
	name = "Спеллкарта «Final Master Spark»"
	desc = "Карта выпускает в направлении взгляда луч длиной 40 клеток и шириной 3 клетки. Луч прожигает стены, обжигает, поджигает и отбрасывает жертв. Зарядка занимает секунду, выстрел — 5,4 секунды: всё это время вы неподвижны. После выстрела отдача сбивает вас с ног на 3 секунды. Перезарядка — 30 секунд. Потеря карты или перемещение прерывает заклинание. Карту могут использовать и другие."
	item_path = /obj/item/master_spark_card
	cost = 5
	limit = 1

/datum/spellbook_entry/item/master_spark/Buy(mob/living/carbon/human/user,obj/item/spellbook/book)
	. =..()
	if(. && !is_antag_training_atom(book))
		priority_announce("Магические девочки реальны.", title = "Космическая Федерация Магов", sound = 'sound/machines/bad_apple.ogg', has_important_message = TRUE)
	return .


/obj/item/master_spark_card
	name = "Spellcard «Final Master Spark»"
	desc = "Сияющая карта, исписанная звёздами и формулами. От неё пахнет озоном и грибами."
	gender = FEMALE
	icon = 'modular_bluemoon/icons/obj/master_spark_spellcard.dmi'
	icon_state = "master_spark_spellcarde"
	item_state = "card-id"
	lefthand_file = 'icons/mob/inhands/equipment/idcards_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/idcards_righthand.dmi'
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 4
	throw_range = 20
	var/casting = FALSE
	var/mob/living/caster
	var/obj/effect/master_spark/active_spark
	var/beam_dir
	var/charge_timer
	COOLDOWN_DECLARE(spark_cooldown)

/obj/item/master_spark_card/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_MOVABLE_MOVED, PROC_REF(on_card_moved))

/obj/item/master_spark_card/Destroy()
	spark_ended()
	return ..()

/obj/item/master_spark_card/attack_self(mob/living/user)
	if(!istype(user) || casting || user.incapacitated() || user.get_active_held_item() != src || !isturf(user.loc))
		return
	if(HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, span_warning("Вы не можете заставить себя выпустить столь разрушительный луч!"))
		return
	if(!COOLDOWN_FINISHED(src, spark_cooldown))
		to_chat(user, span_warning("Спеллкарта ещё не остыла. Осталось [DisplayTimeText(COOLDOWN_TIMELEFT(src, spark_cooldown))]."))
		return
	if(!(user.dir in GLOB.cardinals))
		to_chat(user, span_warning("Для выстрела повернитесь на север, юг, восток или запад."))
		return

	casting = TRUE
	caster = user
	beam_dir = user.dir
	COOLDOWN_START(src, spark_cooldown, MASTER_SPARK_COOLDOWN)
	RegisterSignal(user, COMSIG_PARENT_QDELETING, PROC_REF(on_caster_deleted))
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(on_caster_moved))
	ADD_TRAIT(user, TRAIT_IMMOBILIZED, REF(src))
	user.say("Магопушка: Final Master Spark!", forced = "master spark")
	playsound(user, 'modular_bluemoon/sound/weapons/touhou-spellcard-warning-sfx.mp3', 100, FALSE, 10)
	get_master_spark_texture(beam_dir)
	charge_timer = addtimer(CALLBACK(src, PROC_REF(fire_spark)), MASTER_SPARK_CHARGE_TIME, TIMER_STOPPABLE)

/obj/item/master_spark_card/dropped(mob/user, silent = FALSE)
	. = ..()
	if(casting)
		spark_ended()

/obj/item/master_spark_card/proc/on_card_moved()
	SIGNAL_HANDLER
	if(casting && loc != caster)
		spark_ended()

/obj/item/master_spark_card/proc/on_caster_moved()
	SIGNAL_HANDLER
	spark_ended()

/obj/item/master_spark_card/proc/on_caster_deleted()
	SIGNAL_HANDLER
	spark_ended()

/obj/item/master_spark_card/proc/fire_spark()
	charge_timer = null
	if(!casting || QDELETED(caster) || caster.incapacitated() || !isturf(caster.loc) || !caster.is_holding(src))
		spark_ended()
		return
	var/turf/start = get_step(caster, beam_dir)
	if(!start)
		spark_ended()
		return
	playsound(caster, 'sound/weapons/flashbang.ogg', 100, TRUE, 10)
	log_game("[key_name(caster)] activated Final Master Spark at [AREACOORD(caster)] facing [dir2text(beam_dir)].")
	active_spark = new(start, caster, beam_dir, src)

/obj/item/master_spark_card/proc/spark_ended(recoil = FALSE)
	casting = FALSE
	if(charge_timer)
		deltimer(charge_timer)
		charge_timer = null
	if(caster)
		UnregisterSignal(caster, list(COMSIG_PARENT_QDELETING, COMSIG_MOVABLE_MOVED))
		REMOVE_TRAIT(caster, TRAIT_IMMOBILIZED, REF(src))
		if(recoil && !QDELETED(caster) && caster.stat != DEAD)
			caster.Knockdown(MASTER_SPARK_KNOCKDOWN_TIME)
			to_chat(caster, span_warning("Сила использованного заклинания забирает у вас все силы!"))
	caster = null
	if(active_spark)
		active_spark.card = null
		QDEL_NULL(active_spark)

/obj/effect/master_spark
	name = "Master Spark"
	icon = null
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/list/turf/beam_turfs = list()
	var/list/turf/center_turfs = list()
	var/list/obj/effect/master_spark_segment/segments = list()
	var/list/mob/living/hit_mobs = list()
	var/mob/living/caster
	var/obj/item/master_spark_card/card
	var/end_time
	var/beam_dir
	var/finished = FALSE

/obj/effect/master_spark/Initialize(mapload, mob/living/caster, beam_dir, obj/item/master_spark_card/card)
	. = ..()
	src.caster = caster
	src.beam_dir = beam_dir
	src.card = card
	var/side_a = turn(beam_dir, 90)
	var/side_b = turn(beam_dir, -90)
	var/turf/center = loc
	while(center && length(center_turfs) < MASTER_SPARK_RANGE)
		center_turfs += center
		beam_turfs |= center
		var/turf/side = get_step(center, side_a)
		if(side)
			beam_turfs |= side
		side = get_step(center, side_b)
		if(side)
			beam_turfs |= side
		center = get_step(center, beam_dir)

	var/list/tile_icons = get_master_spark_texture(beam_dir)
	var/beam_length = length(center_turfs)
	for(var/first in 0 to beam_length - 1 step MASTER_SPARK_SEGMENT)
		var/last = min(first + MASTER_SPARK_SEGMENT - 1, beam_length - 1)
		var/anchor = min(first + 1, last)
		segments += new /obj/effect/master_spark_segment(center_turfs[anchor + 1], beam_dir, tile_icons, first, last, anchor)
	for(var/mob/viewer in range(10, loc))
		shake_camera(viewer, 2 SECONDS, viewer == caster ? 2 : 1)
	addtimer(CALLBACK(src, PROC_REF(play_theme)), MASTER_SPARK_THEME_DELAY)
	end_time = world.time + MASTER_SPARK_DURATION
	START_PROCESSING(SSfastprocess, src)

/obj/effect/master_spark/Destroy()
	STOP_PROCESSING(SSfastprocess, src)
	if(!QDELETED(card) && card.active_spark == src)
		card.active_spark = null
		card.spark_ended()
	card = null
	QDEL_LIST(segments)
	segments = null
	beam_turfs = null
	center_turfs = null
	hit_mobs = null
	caster = null
	return ..()

/obj/effect/master_spark/proc/play_theme()
	playsound(src, 'modular_bluemoon/sound/weapons/touhou-8-master-spark.mp3', 100, FALSE, 15)

/obj/effect/master_spark/process(seconds_per_tick)
	if(finished)
		return PROCESS_KILL
	if(QDELETED(caster) || caster.stat == DEAD)
		qdel(src)
		return PROCESS_KILL
	if(world.time >= end_time)
		finish()
		return PROCESS_KILL
	for(var/turf/target as anything in beam_turfs)
		burn_turf(target, seconds_per_tick)

/obj/effect/master_spark/proc/burn_turf(turf/target, seconds_per_tick)
	if(iswallturf(target))
		var/turf/closed/wall/wall = target
		wall.dismantle_wall(TRUE)
	else if(ismineralturf(target))
		var/turf/closed/mineral/rock = target
		rock.gets_drilled(caster)
	else if(isfloorturf(target) && !istype(target, /turf/open/floor/plating))
		var/turf/open/floor/floor = target
		floor.make_plating()

	for(var/atom/movable/thing as anything in target.contents.Copy())
		if(thing == caster || QDELETED(thing))
			continue
		if(isliving(thing))
			var/mob/living/victim = thing
			if(!(victim in hit_mobs))
				hit_mobs += victim
				on_first_hit(victim)
			victim.apply_damage(MASTER_SPARK_MOB_DPS * seconds_per_tick, BURN, spread_damage = TRUE)
		else if(isstructure(thing) || ismachinery(thing))
			var/obj/structure_or_machine = thing
			structure_or_machine.take_damage(MASTER_SPARK_OBJ_DPS * seconds_per_tick, BURN, LASER, FALSE)

/obj/effect/master_spark/proc/on_first_hit(mob/living/victim)
	log_combat(caster, victim, "поражает лучом Final Master Spark")
	to_chat(victim, span_userdanger("Вас поглощает ослепительный поток плазмы и отшвыривает прочь!"))
	victim.adjust_fire_stacks(MASTER_SPARK_FIRE_STACKS)
	victim.IgniteMob()
	var/turf/throw_target = get_ranged_target_turf(victim, beam_dir, MASTER_SPARK_KNOCKBACK_RANGE)
	if(throw_target && !victim.anchored)
		victim.throw_at(throw_target, MASTER_SPARK_KNOCKBACK_RANGE, 2, caster, quickstart = FALSE)
	victim.AllImmobility(MASTER_SPARK_KNOCKDOWN_TIME)

/obj/effect/master_spark/proc/finish()
	if(finished)
		return
	finished = TRUE
	STOP_PROCESSING(SSfastprocess, src)
	for(var/turf/target as anything in beam_turfs)
		if(!isspaceturf(target) && !target.density)
			new /obj/effect/temp_visual/master_spark_fire(target, (target in center_turfs))
	if(!QDELETED(card))
		card.active_spark = null
		card.spark_ended(TRUE)
	card = null
	for(var/obj/effect/master_spark_segment/segment as anything in segments)
		segment.fade_out()
	QDEL_IN(src, MASTER_SPARK_FADE_TIME + world.tick_lag)

/obj/effect/master_spark_segment
	name = "Master Spark"
	icon = null
	anchored = TRUE
	layer = ABOVE_LIGHTING_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	appearance_flags = PIXEL_SCALE
	light_range = 4
	light_power = 3
	light_color = "#7dd3fc"
	var/horizontal

/obj/effect/master_spark_segment/Initialize(mapload, beam_dir, list/tile_icons, first, last, anchor)
	. = ..()
	horizontal = !!(beam_dir & (EAST|WEST))
	SET_PLANE_EXPLICIT(src, ABOVE_LIGHTING_PLANE, loc)
	var/dx = (beam_dir & EAST) ? 1 : ((beam_dir & WEST) ? -1 : 0)
	var/dy = (beam_dir & NORTH) ? 1 : ((beam_dir & SOUTH) ? -1 : 0)
	var/list/new_overlays = list()
	for(var/index in first to last)
		var/along = horizontal ? dx * index : dy * index
		var/image/tile = image(tile_icons[(((along % 3) + 3) % 3) + 1])
		tile.pixel_x = dx * (index - anchor) * world.icon_size + (horizontal ? 0 : -world.icon_size)
		tile.pixel_y = dy * (index - anchor) * world.icon_size + (horizontal ? -world.icon_size : 0)
		new_overlays += tile
	if(first == 0)
		var/image/flare = image(get_master_spark_flare())
		flare.pixel_x = -world.icon_size - dx * (anchor * world.icon_size + world.icon_size / 2)
		flare.pixel_y = -world.icon_size - dy * (anchor * world.icon_size + world.icon_size / 2)
		new_overlays += flare
	overlays = new_overlays
	add_filter("spark_glow", 1, drop_shadow_filter(x = 0, y = 0, size = 6, offset = 2, color = "#38bdf8aa"))
	var/matrix/thin = horizontal ? matrix(1, 0, 0, 0, 0.1, 0) : matrix(0.1, 0, 0, 0, 1, 0)
	var/matrix/wide = horizontal ? matrix(1, 0, 0, 0, 1.04, 0) : matrix(1.04, 0, 0, 0, 1, 0)
	var/matrix/narrow = horizontal ? matrix(1, 0, 0, 0, 0.94, 0) : matrix(0.94, 0, 0, 0, 1, 0)
	transform = thin
	alpha = 0
	animate(src, transform = wide, alpha = 255, time = 0.1 SECONDS, easing = CUBIC_EASING | EASE_OUT)
	for(var/pulse in 1 to MASTER_SPARK_DURATION)
		animate(transform = narrow, time = 0.05 SECONDS, easing = SINE_EASING)
		animate(transform = wide, time = 0.05 SECONDS, easing = SINE_EASING)

/obj/effect/master_spark_segment/proc/fade_out()
	set_light(0)
	var/matrix/thin = horizontal ? matrix(1, 0, 0, 0, 0, 0) : matrix(0, 0, 0, 0, 1, 0)
	animate(src, transform = thin, alpha = 0, time = MASTER_SPARK_FADE_TIME, easing = CUBIC_EASING | EASE_IN)

/obj/effect/temp_visual/master_spark_fire
	name = "синее пламя"
	icon = 'icons/effects/turf_fire.dmi'
	icon_state = "blue_small"
	layer = BELOW_MOB_LAYER
	randomdir = FALSE
	duration = MASTER_SPARK_FIRE_DURATION
	light_color = "#4f8cff"

/obj/effect/temp_visual/master_spark_fire/Initialize(mapload, emits_light = FALSE)
	icon_state = pick("blue_small", "blue_medium", "blue_big")
	. = ..()
	if(emits_light)
		set_light(3, 2)
	else
		set_light(2, 1.5)
	addtimer(CALLBACK(src, TYPE_PROC_REF(/atom, set_light), 0), duration - 2 SECONDS)
	var/static/list/loc_connections = list(COMSIG_ATOM_ENTERED = PROC_REF(on_entered))
	AddElement(/datum/element/connect_loc, loc_connections)
	animate(src, alpha = 255, time = duration - 2 SECONDS)
	animate(alpha = 0, time = 2 SECONDS)

/obj/effect/temp_visual/master_spark_fire/proc/on_entered(datum/source, atom/movable/arrived)
	SIGNAL_HANDLER
	if(!isliving(arrived) || (arrived.movement_type & (FLYING|FLOATING|PHASING)))
		return
	var/mob/living/victim = arrived
	victim.adjust_fire_stacks(MASTER_SPARK_FIRE_STACKS)
	victim.IgniteMob()

/proc/get_master_spark_texture(beam_dir)
	var/key = "[beam_dir]"
	var/list/cached = GLOB.master_spark_textures[key]
	if(cached)
		return cached
	var/size = MASTER_SPARK_TEX_SIZE
	var/half = size / 2
	var/static/list/profile_stops = list(
		list(0, 255, 255, 255, 255),
		list(0.12, 224, 242, 254, 255),
		list(0.3, 125, 211, 252, 255),
		list(0.55, 56, 189, 248, 242),
		list(0.75, 37, 99, 235, 204),
		list(0.9, 30, 58, 138, 90),
		list(1, 30, 58, 138, 0),
	)
	var/icon/base = master_spark_blank(size, size)
	for(var/row in 1 to size)
		var/dist = abs(row - 0.5 - half) / half
		base.DrawBox(master_spark_gradient(profile_stops, dist), 1, row, size, row)
	var/icon/stripes = master_spark_blank(size, size)
	for(var/x in 0 to size - 1 step 12)
		var/wave = sin(360 * x / 48) * cos(360 * x / 96)
		var/stripe_half = round(max(0, wave) * 15)
		if(stripe_half > 1)
			stripes.DrawBox(rgb(240, 250, 255, 90), x + 1, half - stripe_half + 1, x + 4, half + stripe_half)
	base.Blend(stripes, ICON_OVERLAY)
	var/static/list/stream_colors = list(
		list(255, 255, 255),
		list(186, 230, 253),
		list(56, 189, 248),
		list(59, 130, 246),
		list(29, 78, 216),
	)
	var/static/list/stream_fade = list(0.2, 0.45, 0.7, 1)
	var/icon/streams = master_spark_blank(size, size)
	for(var/index in 1 to 40)
		var/start = rand(1, size)
		var/segment_length = max(1, round(rand(12, 48) / 4))
		var/across = round(half + (rand() * 2 - 1) * 38) + 1
		var/across_end = min(across + (prob(30) ? 1 : 0), size)
		var/list/stream_rgb = pick(stream_colors)
		var/intensity = 0.4 + rand() * 0.6
		for(var/stream_index in 1 to length(stream_fade))
			var/stream_color = rgb(stream_rgb[1], stream_rgb[2], stream_rgb[3], 255 * intensity * stream_fade[stream_index])
			var/segment_start = ((start + (stream_index - 1) * segment_length - 1) % size) + 1
			var/segment_end = segment_start + segment_length - 1
			streams.DrawBox(stream_color, segment_start, across, min(segment_end, size), across_end)
			if(segment_end > size)
				streams.DrawBox(stream_color, 1, across, segment_end - size, across_end)
	base.Blend(streams, ICON_OVERLAY)
	var/vertical = !!(beam_dir & (NORTH|SOUTH))
	switch(beam_dir)
		if(SOUTH)
			base.Turn(90)
		if(WEST)
			base.Turn(180)
		if(NORTH)
			base.Turn(270)
	var/list/tiles = list(new /icon, new /icon, new /icon)
	var/frame_shift = size / MASTER_SPARK_TEX_FRAMES
	for(var/frame in 1 to MASTER_SPARK_TEX_FRAMES)
		var/icon/frame_icon = icon(base)
		frame_icon.Shift(beam_dir, (frame - 1) * frame_shift, TRUE)
		for(var/tile_index in 1 to 3)
			var/icon/piece = icon(frame_icon)
			var/offset = (tile_index - 1) * world.icon_size
			if(vertical)
				piece.Crop(1, offset + 1, size, offset + world.icon_size)
			else
				piece.Crop(offset + 1, 1, offset + world.icon_size, size)
			var/icon/tile = tiles[tile_index]
			tile.Insert(piece, "", null, frame, FALSE, MASTER_SPARK_TEX_DELAY)
	GLOB.master_spark_textures[key] = tiles
	return tiles

/proc/get_master_spark_flare()
	if(GLOB.master_spark_flare)
		return GLOB.master_spark_flare
	var/static/list/flare_stops = list(
		list(0, 255, 255, 255, 255),
		list(0.25, 224, 242, 254, 255),
		list(0.55, 56, 189, 248, 200),
		list(0.8, 37, 99, 235, 90),
		list(1, 30, 58, 138, 0),
	)
	var/resolution = MASTER_SPARK_TEX_SIZE / 2
	var/icon/flare = master_spark_blank(resolution, resolution)
	for(var/y in 1 to resolution)
		for(var/x in 1 to resolution)
			var/dist = sqrt((x - 0.5 - resolution / 2) ** 2 + (y - 0.5 - resolution / 2) ** 2) / (resolution / 2)
			if(dist < 1)
				flare.DrawBox(master_spark_gradient(flare_stops, dist), x, y)
	flare.Scale(MASTER_SPARK_TEX_SIZE, MASTER_SPARK_TEX_SIZE)
	GLOB.master_spark_flare = flare
	return flare

/proc/master_spark_gradient(list/stops, position)
	for(var/index in 1 to length(stops) - 1)
		var/list/stop_from = stops[index]
		var/list/stop_to = stops[index + 1]
		if(position > stop_to[1])
			continue
		var/fraction = (position - stop_from[1]) / (stop_to[1] - stop_from[1])
		return rgb(
			stop_from[2] + (stop_to[2] - stop_from[2]) * fraction,
			stop_from[3] + (stop_to[3] - stop_from[3]) * fraction,
			stop_from[4] + (stop_to[4] - stop_from[4]) * fraction,
			stop_from[5] + (stop_to[5] - stop_from[5]) * fraction,
		)
	return rgb(0, 0, 0, 0)

/proc/master_spark_blank(width, height)
	var/icon/blank = icon('icons/effects/fire.dmi', "fire", SOUTH, 1)
	blank.Scale(width, height)
	blank.DrawBox(null, 1, 1, width, height)
	return blank

#undef MASTER_SPARK_RANGE
#undef MASTER_SPARK_CHARGE_TIME
#undef MASTER_SPARK_MOB_DPS
#undef MASTER_SPARK_OBJ_DPS
#undef MASTER_SPARK_THEME_DELAY
#undef MASTER_SPARK_THEME_LENGTH
#undef MASTER_SPARK_DURATION
#undef MASTER_SPARK_KNOCKDOWN_TIME
#undef MASTER_SPARK_KNOCKBACK_RANGE
#undef MASTER_SPARK_SEGMENT
#undef MASTER_SPARK_COOLDOWN
#undef MASTER_SPARK_FIRE_DURATION
#undef MASTER_SPARK_FIRE_STACKS
#undef MASTER_SPARK_FADE_TIME
#undef MASTER_SPARK_TEX_SIZE
#undef MASTER_SPARK_TEX_FRAMES
#undef MASTER_SPARK_TEX_DELAY
