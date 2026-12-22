#define REACTOR_LEAK_EXTRA_SOURCES 240
#define REACTOR_LEAK_HALLWAY_LIMIT 48
#define REACTOR_LEAK_LANDMARK_RADIUS 7
#define REACTOR_LEAK_FRAGMENT_RADIATION 900
#define REACTOR_LEAK_SAMPLE_RADIATION 400
#define REACTOR_LEAK_SAMPLE_VOLUME 30

/// Area contamination + mandatory CBRN / MOPP response gear.
/datum/station_trait/radiation_contamination
	name = "Reactor cargo contamination"
	metashop_name = "Утечка из реакторного груза"
	metashop_description = "Радиоактивный груз рассыпается по отсекам и коридорам станции. Экипаж получает защиту, а снабжение может вывезти груз и собранные отходы на продажу."
	metashop_cost = 500
	metashop_major_hazard = TRUE
	metashop_round_cooldown = 50
	trait_type = STATION_TRAIT_NEGATIVE
	weight = 4
	show_in_report = TRUE
	report_message = "При транспортировке реакторного груза произошла утечка. Источники радиации обнаружены в отсеках и коридорах. Экипажу выданы средства защиты; снабжение принимает груз и собранные отходы на экспорт."
	trait_to_give = STATION_TRAIT_RADIATION_CONTAMINATION
	/// Слабые ссылки позволяют убрать оставшиеся предметы при отмене черты.
	var/list/contamination_atoms = list()

/datum/station_trait/radiation_contamination/New()
	. = ..()
	RegisterSignal(SSdcs, COMSIG_GLOB_JOB_AFTER_SPAWN, PROC_REF(on_job_roundstart_spawn))

/datum/station_trait/radiation_contamination/revert()
	for(var/datum/weakref/source_ref as anything in contamination_atoms)
		var/atom/source = source_ref.resolve()
		if(source)
			qdel(source)
	contamination_atoms.Cut()
	return ..()

/datum/station_trait/radiation_contamination/on_round_start()
	. = ..()
	INVOKE_ASYNC(src, PROC_REF(scatter_contamination))

/datum/station_trait/radiation_contamination/proc/scatter_contamination(list/event_spawns = GLOB.generic_event_spawns, list/station_area_types = GLOB.the_station_areas)
	var/list/used_turfs = list()
	var/placed = 0
	var/hallway_sources = 0
	for(var/obj/effect/landmark/event_spawn/mark as anything in shuffle(event_spawns))
		CHECK_TICK
		if(QDELETED(src))
			return
		if(QDELETED(mark))
			continue
		var/turf/spawn_turf = get_rad_spawn_turf(get_turf(mark), used_turfs)
		if(!spawn_turf)
			continue
		var/in_hallway = istype(get_area(spawn_turf), /area/hallway)
		if(in_hallway && hallway_sources >= REACTOR_LEAK_HALLWAY_LIMIT)
			continue
		if(!spawn_contamination_payload(spawn_turf, placed))
			continue
		used_turfs[spawn_turf] = TRUE
		placed++
		if(in_hallway)
			hallway_sources++

	var/list/turfs_by_area = list()
	var/list/hallways = list()
	var/list/rooms = list()
	for(var/area_type in station_area_types)
		var/area/station_area = GLOB.areas_by_type[area_type]
		if(!station_area || !(station_area.area_flags & VALID_TERRITORY))
			continue
		var/list/floors = list()
		for(var/turf/open/floor/floor in station_area)
			if(is_station_level(floor.z) && !used_turfs[floor])
				floors += floor
			CHECK_TICK
			if(QDELETED(src))
				return
		if(!length(floors))
			continue
		turfs_by_area[station_area] = floors
		if(istype(station_area, /area/hallway))
			hallways += station_area
		else
			rooms += station_area

	var/station_target = placed + REACTOR_LEAK_EXTRA_SOURCES
	var/hallway_target = placed + REACTOR_LEAK_HALLWAY_LIMIT - hallway_sources
	placed = scatter_area_payloads(shuffle(hallways), turfs_by_area, placed, hallway_target)
	scatter_area_payloads(shuffle(rooms), turfs_by_area, placed, station_target)

/// За один проход каждый отсек получает не больше одного источника.
/datum/station_trait/radiation_contamination/proc/scatter_area_payloads(list/areas, list/turfs_by_area, placed, target)
	while(placed < target && length(areas))
		var/list/remaining_areas = list()
		for(var/area/station_area as anything in areas)
			var/list/floors = turfs_by_area[station_area]
			while(length(floors))
				CHECK_TICK
				if(QDELETED(src))
					return placed
				var/turf/spawn_turf = pick_n_take(floors)
				if(!is_valid_rad_spawn_turf(spawn_turf) || !spawn_contamination_payload(spawn_turf, placed))
					continue
				placed++
				break
			if(placed == target)
				return placed
			if(length(floors))
				remaining_areas += station_area
		areas = remaining_areas
	return placed

/datum/station_trait/radiation_contamination/proc/get_rad_spawn_turf(turf/origin, list/used_turfs)
	if(!origin || !is_station_level(origin.z))
		return
	var/area/origin_area = get_area(origin)
	if(!(origin_area.area_flags & VALID_TERRITORY))
		return
	if(!used_turfs[origin] && is_valid_rad_spawn_turf(origin))
		return origin
	var/list/options = list()
	for(var/turf/open/floor/nearby in orange(REACTOR_LEAK_LANDMARK_RADIUS, origin))
		if(nearby.loc == origin_area && !used_turfs[nearby] && is_valid_rad_spawn_turf(nearby))
			options += nearby
	if(length(options))
		return pick(options)

/datum/station_trait/radiation_contamination/proc/is_valid_rad_spawn_turf(turf/floor)
	return istype(floor, /turf/open/floor) && is_station_level(floor.z) && !isopenspaceturf(floor) && !is_blocked_turf(floor, TRUE)

/datum/station_trait/radiation_contamination/proc/spawn_contamination_payload(turf/spawn_turf, spawn_index)
	var/static/list/payload_types = list(
		/obj/structure/reagent_dispensers/urbanismbarrel/radium/reactor_leak,
		/obj/effect/decal/nuclear_waste/reactor_leak,
		/obj/item/nuke_core/reactor_leak,
		/obj/item/stock_parts/cell/bluespacereactor/reactor_leak,
		/obj/item/fuel_rod/plutonium/reactor_leak,
		/obj/item/fuel_rod/reactor_leak,
		/obj/item/reactor_leak_fragment,
	)
	var/source_type = payload_types[spawn_index % length(payload_types) + 1]
	var/obj/source = new source_type(spawn_turf)
	if(QDELETED(source))
		return
	contamination_atoms += WEAKREF(source)
	if(istype(source, /obj/item/nuke_core/reactor_leak))
		var/obj/item/nuke_core_container/nt/container = new(spawn_turf)
		contamination_atoms += WEAKREF(container)
	return source

/datum/station_trait/radiation_contamination/proc/on_job_roundstart_spawn(datum/source, datum/job/job, mob/living/spawned, client/player_client)
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(apply_response_gear), job, spawned)

/datum/station_trait/radiation_contamination/proc/apply_response_gear(datum/job/job, mob/living/L)
	if(!job || !L || QDELETED(L))
		return
	if(!ishuman(L))
		return
	var/mob/living/carbon/human/H = L
	if(HAS_TRAIT(H, TRAIT_ROBOTIC_ORGANISM))
		return

	strip_rad_response_slots(H)
	var/list/slots = get_response_outfit_slots(job, H)
	if(!length(slots))
		return

	var/obj/item/clothing/suit/suit = slots["suit"]
	var/obj/item/clothing/mask/mask = slots["mask"]
	var/obj/item/clothing/gloves/gloves = slots["gloves"]
	var/obj/item/clothing/shoes/shoes = slots["shoes"]
	var/obj/item/tank/tank = slots["tank"]

	H.equip_to_slot_or_del(gloves, ITEM_SLOT_GLOVES)
	H.equip_to_slot_or_del(shoes, ITEM_SLOT_FEET)
	H.equip_to_slot_or_del(suit, ITEM_SLOT_OCLOTHING)
	H.equip_to_slot_or_del(mask, ITEM_SLOT_MASK)
	H.equip_to_slot_or_del(tank, ITEM_SLOT_SUITSTORE)

	var/obj/item/clothing/suit/hooded/hooded_suit = H.wear_suit
	if(istype(hooded_suit))
		hooded_suit.ToggleHood()

	var/obj/item/broom/liquidator/broom = new(H)
	if(!H.put_in_hands(broom))
		broom.forceMove(get_turf(H))

	to_chat(H, span_warning("Из-за утечки реакторного груза вам выданы защитное снаряжение и грабли ликвидатора. Собранные ими образцы отходов можно сдать в отдел снабжения."))

/datum/station_trait/radiation_contamination/proc/strip_rad_response_slots(mob/living/carbon/human/H)
	if(!istype(H))
		return
	for(var/slot in list(ITEM_SLOT_OCLOTHING, ITEM_SLOT_HEAD, ITEM_SLOT_MASK, ITEM_SLOT_GLOVES, ITEM_SLOT_FEET, ITEM_SLOT_SUITSTORE))
		var/obj/item/I = H.get_item_by_slot(slot)
		if(!I)
			continue
		H.dropItemToGround(I, TRUE, TRUE, FALSE)
		var/obj/item/storage/backpack/storage = H.get_item_by_slot(ITEM_SLOT_BACK)
		if(!istype(storage)) // В теории такого быть не должно
			storage = new
			if(!H.equip_to_slot_if_possible(storage, ITEM_SLOT_BACK, disable_warning = TRUE, bypass_equip_delay_self = TRUE))
				if(!H.put_in_hands(storage, FALSE))
					// Если не смогли, помещаем все предметы в руках в сумку, т.к. выкидывать на пол нельзя, ибо персонаж спавниться в ЦК зоне
					var/list/temp_items = LAZYCOPY(H.held_items)
					for(var/obj/item/item_in_hand in temp_items)
						if(H.temporarilyRemoveItemFromInventory(item_in_hand))
							SEND_SIGNAL(storage, COMSIG_TRY_STORAGE_INSERT, item_in_hand, null, TRUE, TRUE)
				H.put_in_hands(storage, FALSE, forced = TRUE)
		SEND_SIGNAL(storage, COMSIG_TRY_STORAGE_INSERT, I, null, TRUE, TRUE)

/// Returns suit, mask, gloves, shoes, tank types for new().
/datum/station_trait/radiation_contamination/proc/get_response_outfit_slots(datum/job/job, mob/living/carbon/human/H)
	. = list()
	if((job.title == "AI") || (job.title == "Cyborg"))
		return

	var/chosen_tank_path = pick_internals_tank(H)

	if(job.title in GLOB.command_positions)
		var/command_advance = FALSE
		var/obj/item/clothing/suit/suit_path = /obj/item/clothing/suit/hooded/cbrn/mopp
		switch(job.title)
			if("Captain", "NanoTrasen Representative", "Blueshield", "Bridge Officer")
				suit_path = /obj/item/clothing/suit/hooded/cbrn/mopp/advance/commander
				command_advance = TRUE
			if("Head of Security")
				suit_path = /obj/item/clothing/suit/hooded/cbrn/mopp/advance/security
				command_advance = TRUE
			if("Chief Medical Officer")
				suit_path = /obj/item/clothing/suit/hooded/cbrn/mopp/advance/medical
				command_advance = TRUE
			if("Chief Engineer")
				suit_path = /obj/item/clothing/suit/hooded/cbrn/mopp/advance/engi
				command_advance = TRUE

		if(command_advance)
			.["suit"] = new suit_path
			.["mask"] = new /obj/item/clothing/mask/gas/sechailer/mopp/advance
			.["gloves"] = new /obj/item/clothing/gloves/cbrn/mopp/advance
			.["shoes"] = new /obj/item/clothing/shoes/jackboots/cbrn/mopp/advance
		else
			.["suit"] = new suit_path
			.["mask"] = new /obj/item/clothing/mask/gas/sechailer/mopp
			.["gloves"] = new /obj/item/clothing/gloves/cbrn/mopp
			.["shoes"] = new /obj/item/clothing/shoes/jackboots/cbrn/mopp
		.["tank"] = new chosen_tank_path
		return

	var/suit_type = /obj/item/clothing/suit/hooded/cbrn
	var/gloves_type = /obj/item/clothing/gloves/cbrn

	if(job.departments & DEPARTMENT_BITFLAG_SECURITY)
		suit_type = /obj/item/clothing/suit/hooded/cbrn/security
		gloves_type = /obj/item/clothing/gloves/cbrn/mopp
	else if(job.departments & DEPARTMENT_BITFLAG_ENGINEERING)
		suit_type = /obj/item/clothing/suit/hooded/cbrn/engineering
		gloves_type = /obj/item/clothing/gloves/cbrn/engineer
	else if(job.departments & DEPARTMENT_BITFLAG_MEDICAL)
		suit_type = /obj/item/clothing/suit/hooded/cbrn/medical
		gloves_type = /obj/item/clothing/gloves/cbrn/medical
	else if(job.departments & DEPARTMENT_BITFLAG_SCIENCE)
		suit_type = /obj/item/clothing/suit/hooded/cbrn/science
	else if(job.departments & DEPARTMENT_BITFLAG_SUPPLY)
		suit_type = /obj/item/clothing/suit/hooded/cbrn/cargo
	else if(job.departments & DEPARTMENT_BITFLAG_SERVICE)
		suit_type = /obj/item/clothing/suit/hooded/cbrn/service

	.["suit"] = new suit_type
	.["mask"] = new /obj/item/clothing/mask/gas/cbrn
	.["gloves"] = new gloves_type
	.["shoes"] = new /obj/item/clothing/shoes/jackboots/cbrn
	.["tank"] = new chosen_tank_path

/datum/station_trait/radiation_contamination/proc/pick_internals_tank(mob/living/carbon/human/H)
	if(is_species(H, /datum/species/plasmaman))
		return /obj/item/tank/internals/plasmamandouble
	return /obj/item/tank/internals/doubleoxygen

/obj/structure/reagent_dispensers/urbanismbarrel/radium/reactor_leak
	anchored = FALSE

/obj/item/nuke_core/reactor_leak
	rad_strength = 2400

/obj/item/stock_parts/cell/bluespacereactor/reactor_leak

/obj/item/fuel_rod/plutonium/reactor_leak
	name = "salvaged plutonium fuel rod"
	desc = "Плутониевый стержень с маркировкой реакторного груза. Отдел снабжения принимает его по тарифу утилизации."
	rad_strength = 3000

/obj/item/fuel_rod/reactor_leak
	name = "damaged uranium fuel rod"
	desc = "Повреждённый урановый стержень из реакторного груза. Его можно отправить на утилизацию через отдел снабжения."

/obj/item/reactor_leak_fragment
	name = "irradiated shielding fragment"
	desc = "Обломок защитного экрана реактора. Фонит без защитной упаковки; отдел снабжения принимает его на утилизацию."
	icon = 'modular_bluemoon/icons/obj/reactor_shielding_fragment.dmi'
	icon_state = "shielding_fragment"
	item_state = "shielding_fragment"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/items/reactor_shielding_fragment_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/items/reactor_shielding_fragment_righthand.dmi'
	w_class = WEIGHT_CLASS_SMALL

/obj/item/reactor_leak_fragment/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/radioactive, REACTOR_LEAK_FRAGMENT_RADIATION, src, 0, FALSE)

/obj/effect/decal/nuclear_waste/reactor_leak
	desc = "Разлив отработанного реакторного топлива. Соберите его лопатой или граблями ликвидатора и отправьте образец через отдел снабжения."

/obj/effect/decal/nuclear_waste/reactor_leak/clear_waste()
	if(QDELETED(src))
		return
	new /obj/item/reactor_leak_sample(get_turf(src))
	return ..()

/obj/item/reactor_leak_sample
	name = "sealed reactor waste sample"
	desc = "Герметичная бутылка с ярко-зелёными реакторными отходами. Образец радиоактивен! Отнесите его в отдел снабжения для продажи."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle"
	w_class = WEIGHT_CLASS_SMALL

/obj/item/reactor_leak_sample/Initialize(mapload)
	. = ..()
	create_reagents(REACTOR_LEAK_SAMPLE_VOLUME, TRANSPARENT, NO_REAGENTS_VALUE)
	reagents.add_reagent(/datum/reagent/toxin/mutagen, REACTOR_LEAK_SAMPLE_VOLUME)
	add_overlay(mutable_appearance('icons/obj/reagentfillings.dmi', "bottle100", color = mix_color_from_reagents(reagents.reagent_list)))

/obj/item/reactor_leak_sample/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/radioactive, REACTOR_LEAK_SAMPLE_RADIATION, src, 0, FALSE)

#undef REACTOR_LEAK_EXTRA_SOURCES
#undef REACTOR_LEAK_HALLWAY_LIMIT
#undef REACTOR_LEAK_LANDMARK_RADIUS
#undef REACTOR_LEAK_FRAGMENT_RADIATION
#undef REACTOR_LEAK_SAMPLE_RADIATION
#undef REACTOR_LEAK_SAMPLE_VOLUME
