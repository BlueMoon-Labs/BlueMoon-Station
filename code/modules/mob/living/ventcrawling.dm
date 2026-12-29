
GLOBAL_LIST_INIT(ventcrawl_machinery, typecacheof(list(
	/obj/machinery/atmospherics/components/unary/vent_pump,
	/obj/machinery/atmospherics/components/unary/vent_scrubber)))

// Ограничение уровня действует на всех потребителей, в том числе на подсказки и поиск пути.
/mob/proc/ventcrawl_tier()
	SHOULD_CALL_PARENT(TRUE)
	var/access = SEND_SIGNAL(src, COMSIG_CHECK_VENTCRAWL)
	if((access & COMPONENT_DENY_VENTCRAWL) || QDELETED(src))
		return VENTCRAWLER_NONE
	if(access & VENTCRAWLER_ALWAYS)
		return VENTCRAWLER_ALWAYS
	return access & VENTCRAWLER_NUDE

/mob/living/proc/can_enter_vent()
	var/access = ventcrawl_tier()
	if(!access || stat || lying || restrained() || has_buckled_mobs() || buckled)
		return FALSE
	if(iscarbon(src) && access == VENTCRAWLER_NUDE && (length(get_equipped_items(include_pockets = TRUE)) || get_num_held_items()))
		to_chat(src, span_warning("Чтобы пролезть в вентиляцию, придётся оставить все вещи снаружи!"))
		return FALSE
	return TRUE

/obj/machinery/atmospherics/components/unary/proc/ventcrawl_connection()
	RETURN_TYPE(/datum/pipeline)
	if(!is_type_in_typecache(src, GLOB.ventcrawl_machinery) || !can_crawl_through() || !length(parents))
		return null
	var/datum/pipeline/network = parents[1]
	// В other_atmosmch входит сама решётка. Ей нужна труба или соседнее устройство.
	if(!QDELETED(network) && (length(network.members) || length(network.other_atmosmch) > 1))
		return network

/mob/living/proc/handle_ventcrawl(atom/A)
	var/obj/machinery/atmospherics/components/unary/vent = A
	if(!istype(vent) || QDELETED(vent) || !Adjacent(vent) || !ventcrawl_tier() || QDELETED(vent))
		return FALSE
	if(LAZYFIND(do_afters, vent))
		return TRUE
	if(stat || lying || restrained())
		to_chat(src, span_warning("Сейчас вы не можете пролезть в вентиляцию."))
		return TRUE
	if(has_buckled_mobs())
		unbuckle_all_mobs()
	if(QDELETED(src) || QDELETED(vent))
		return TRUE
	if(has_buckled_mobs() || buckled)
		to_chat(src, span_warning("Сначала нужно отстегнуться и освободить закреплённых на вас существ."))
		return TRUE
	var/datum/pipeline/network = vent.ventcrawl_connection()
	if(!network)
		to_chat(src, span_warning("Эта вентиляционная решётка ни к чему не подключена!"))
		return TRUE
	var/client/operator = client
	var/datum/mind/person = mind
	visible_message(span_notice("[src] лезет в вентиляцию..."), span_notice("Вы лезете в вентиляцию..."))
	if(!do_after(src, 2.5 SECONDS, target = vent))
		return TRUE
	if(QDELETED(src) || !can_enter_vent() || !client || client != operator || mind != person)
		return TRUE
	if(QDELETED(vent) || QDELETED(network) || vent.ventcrawl_connection() != network || !Adjacent(vent))
		return TRUE
	visible_message(span_notice("[src] забирается в вентиляцию!"), span_notice("Вы забираетесь в вентиляцию."))
	forceMove(vent)
	return TRUE

/mob/living/simple_animal/slime/handle_ventcrawl(atom/A)
	if(buckled)
		to_chat(src, span_warning("Во время кормления в вентиляцию не пролезть..."))
		return TRUE
	return ..()

/// Collects members of pipenet_members whose turf lies inside the square box of
/// half-size view_half around source_turf, appending them to output.
/// The bounds are hoisted out of the loop on purpose: the old path called
/// in_view_range() -> getviewsize() (a proc call plus a list allocation) once
/// per pipe, which on a station distro loop is thousands of calls per
/// ventcrawl step (perf.log: 750k in_view_range calls per round).
/proc/collect_pipes_in_view(turf/source_turf, view_half, list/pipenet_members, list/output)
	var/min_x = source_turf.x - view_half
	var/max_x = source_turf.x + view_half
	var/min_y = source_turf.y - view_half
	var/max_y = source_turf.y + view_half
	var/source_z = source_turf.z
	for(var/obj/machinery/atmospherics/member as anything in pipenet_members)
		var/turf/member_turf = member.loc
		if(!isturf(member_turf))
			member_turf = get_turf(member)
			if(isnull(member_turf))
				continue
		// z check is new vs in_view_range(): it compared raw x/y only, so pipes
		// on other z-levels at matching coordinates got phantom vision images
		if(member_turf.z != source_z)
			continue
		if(member_turf.x < min_x || member_turf.x > max_x || member_turf.y < min_y || member_turf.y > max_y)
			continue
		output += member

/mob/living/proc/add_ventcrawl(obj/machinery/atmospherics/starting_machine)
	if(!istype(starting_machine) || !starting_machine.can_see_pipes())
		return
	if(!client) // pipe vision images are per-client; without one there is nothing to build
		return

	var/mob/viewer = client.mob || src
	var/turf/source_turf = get_turf(viewer)
	if(isnull(source_turf))
		return

	// in_view_range() used the view width for both axes; keep that behavior
	var/list/view_size = getviewsize(client.view)
	var/view_half = view_size[1]

	var/any_members = FALSE
	var/list/visible_members = list()
	for(var/datum/pipeline/pipenet in starting_machine.returnPipenets())
		if(length(pipenet.members) || length(pipenet.other_atmosmch))
			any_members = TRUE
		collect_pipes_in_view(source_turf, view_half, pipenet.members, visible_members)
		collect_pipes_in_view(source_turf, view_half, pipenet.other_atmosmch, visible_members)

	if(!any_members)
		return

	var/list/new_images = list()
	for(var/obj/machinery/atmospherics/shown as anything in visible_members)
		if(!shown.pipe_vision_img)
			shown.pipe_vision_img = image(shown, shown.loc, layer = ABOVE_HUD_LAYER, dir = shown.dir)
			shown.pipe_vision_img.plane = ABOVE_HUD_PLANE
		new_images += shown.pipe_vision_img
	if(length(new_images))
		client.images += new_images // single batched list op instead of one per pipe
		pipes_shown += new_images
	setMovetype(movement_type | VENTCRAWLING)


/mob/living/proc/remove_ventcrawl()
	if(client && length(pipes_shown))
		client.images -= pipes_shown // batched removal instead of one list op per image
	pipes_shown.len = 0
	setMovetype(movement_type & ~VENTCRAWLING)




//OOP
/atom/proc/update_pipe_vision(atom/new_loc = null)
	return

/mob/living/update_pipe_vision(atom/new_loc = null)
	. = loc
	if(new_loc)
		. = new_loc
	remove_ventcrawl()
	add_ventcrawl(.)

