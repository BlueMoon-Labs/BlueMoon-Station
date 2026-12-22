/// Проводка плоскостного куба: имена render_target, номера плоскостей, цепочка реле.

/// Свой ключ стопки, чтобы не столкнуться с боевыми группами худа.
#define RENDER_GRAPH_TEST_KEY "unit-test-render-graph"

/// Собранная стопка сходится по аудиту, и у каждого этажа есть своя мировая плита.
/datum/unit_test/multiz_render_graph

/datum/unit_test/multiz_render_graph/Run()
	var/datum/plane_master_group/group = new /datum/plane_master_group/main(RENDER_GRAPH_TEST_KEY)
	group.ensure_depth(SSmapping.max_plane_offset)

	var/list/problems = group.audit_render_graph(0)
	TEST_ASSERT(!length(problems), "Граф рендера не сходится сразу после сборки:\n[problems.Join("\n")]")

	var/expected_offsets = SSmapping.max_plane_offset + 1
	var/list/game_world_plates = list()
	for(var/plane_key in group.plane_masters)
		var/atom/movable/screen/plane_master/master = group.plane_masters[plane_key]
		if(istype(master, /atom/movable/screen/plane_master/rendering_plate/game_world))
			game_world_plates += master
	TEST_ASSERT_EQUAL(length(game_world_plates), expected_offsets, "Мировая плита должна быть у каждого этажа стопки")

	qdel(group)

/// На любой глубине стопки ни одно реле не смотрит на плоскость без мастера: такое реле рисуется сырым под плитами.
/datum/unit_test/render_relays_target_built_planes

/datum/unit_test/render_relays_target_built_planes/Run()
	var/datum/plane_master_group/group = new /datum/plane_master_group/main(RENDER_GRAPH_TEST_KEY)
	for(var/depth in 0 to SSmapping.max_plane_offset)
		group.ensure_depth(depth)
		for(var/plane_key in group.plane_masters)
			var/atom/movable/screen/plane_master/master = group.plane_masters[plane_key]
			for(var/atom/movable/screen/render_plane_relay/relay as anything in master.relays)
				TEST_ASSERT_NOTNULL(group.plane_masters["[relay.plane]"], "На глубине [depth] [master.name] сдаёт реле на плоскость [relay.plane] без мастера")
	qdel(group)

/// Каждый построенный этаж получает зеркало параллакса от нулевого.
/datum/unit_test/parallax_mirrors_to_built_floors

/datum/unit_test/parallax_mirrors_to_built_floors/Run()
	var/datum/plane_master_group/group = new /datum/plane_master_group/main(RENDER_GRAPH_TEST_KEY)
	group.ensure_depth(SSmapping.max_plane_offset)
	var/atom/movable/screen/plane_master/source = group.plane_masters["[PLANE_SPACE_PARALLAX]"]
	TEST_ASSERT_NOTNULL(source, "Нет мастера параллакса нулевого этажа")
	for(var/offset in 1 to SSmapping.max_plane_offset)
		var/mirror_plane = GET_NEW_PLANE(PLANE_SPACE_PARALLAX, offset)
		TEST_ASSERT_NOTNULL(group.plane_masters["[mirror_plane]"], "Нет мастера параллакса этажа [offset]")
		TEST_ASSERT_NOTNULL(source.get_relay_to(mirror_plane), "Этаж [offset] не получает зеркало параллакса")
	qdel(group)

/// Полноэкранные оверлеи не выносят якорь за край обзора 15x11 и не раздувают экран картинкой: иначе реле плит от "1,1" сдвигают весь мир.
/datum/unit_test/fullscreen_anchor_inside_small_view

/datum/unit_test/fullscreen_anchor_inside_small_view/Run()
	var/regex/center_offset = regex(@"CENTER([+-]\d+)")
	for(var/atom/movable/screen/fullscreen/fullscreen_type as anything in typesof(/atom/movable/screen/fullscreen))
		TEST_ASSERT(initial(fullscreen_type.appearance_flags) & TILE_BOUND, "[fullscreen_type] без TILE_BOUND")
		var/anchor = initial(fullscreen_type.screen_loc)
		var/position = 1
		while(center_offset.Find(anchor, position))
			TEST_ASSERT(abs(text2num(center_offset.group[1])) <= 5, "[fullscreen_type] ставит якорь [anchor] за край обзора 15x11")
			position = center_offset.next

// Два мастера одной группы на одном номере плоскости - до клиента доедет только один.
/datum/unit_test/plane_master_numbers_are_unique

/datum/unit_test/plane_master_numbers_are_unique/Run()
	var/list/claimed_by = list()
	var/datum/plane_master_group/main/group = allocate(/datum/plane_master_group/main, RENDER_GRAPH_TEST_KEY)
	for(var/atom/movable/screen/plane_master/master_type as anything in group.get_plane_types())
		var/plane_key = "[initial(master_type.plane)]"
		if(!(initial(master_type.offsetting_flags) & BLOCKS_PLANE_OFFSETTING) && SSmapping.plane_offset_blacklist[plane_key])
			TEST_FAIL("Мастер [master_type] использует несмещаемую плоскость [plane_key] без BLOCKS_PLANE_OFFSETTING.")
		var/existing = claimed_by[plane_key]
		if(existing)
			TEST_FAIL("Плоскость [plane_key] заявлена дважды: [existing] и [master_type]. До клиента доедет только один из них.")
			continue
		claimed_by[plane_key] = "[master_type]"

/// Мастер-плита либо рисуется игроку, либо уезжает наверх, но не одновременно.
/datum/unit_test/multiz_render_graph_follows_eye

/datum/unit_test/multiz_render_graph_follows_eye/Run()
	if(!SSmapping.max_plane_offset)
		return // Односложный мир: переключать нечего, куб не собирается.

	var/datum/plane_master_group/group = new /datum/plane_master_group/main(RENDER_GRAPH_TEST_KEY)
	group.ensure_depth(SSmapping.max_plane_offset)

	for(var/viewer_offset in 0 to SSmapping.max_plane_offset)
		//Глаз двигаем руками: build_planes_offset() решает по турфу и настройкам живого игрока.
		for(var/plane_key in group.plane_masters)
			var/atom/movable/screen/plane_master/master = group.plane_masters[plane_key]
			master.sync_to_viewer(viewer_offset)

		var/atom/movable/screen/plane_master/eye_plate = group.plane_masters["[GET_NEW_PLANE(RENDER_PLANE_MASTER, viewer_offset)]"]
		TEST_ASSERT_NOTNULL(eye_plate, "У этажа [viewer_offset] нет мастер-плиты")
		TEST_ASSERT_NOTNULL(eye_plate.get_relay_to(RENDER_PLANE_SCREEN), "Плита этажа глаза ([viewer_offset]) обязана сдавать картинку на экран")

		for(var/lower_offset in viewer_offset + 1 to SSmapping.max_plane_offset)
			var/atom/movable/screen/plane_master/lower_plate = group.plane_masters["[GET_NEW_PLANE(RENDER_PLANE_MASTER, lower_offset)]"]
			TEST_ASSERT_NOTNULL(lower_plate, "У этажа [lower_offset] нет мастер-плиты")
			TEST_ASSERT_NULL(lower_plate.get_relay_to(RENDER_PLANE_SCREEN), "Плита этажа [lower_offset] не должна рисоваться игроку: глаз на этаже [viewer_offset]")
			TEST_ASSERT_NOTNULL(lower_plate.get_relay_to(GET_NEW_PLANE(RENDER_PLANE_TRANSPARENT, lower_offset - 1)), "Плита этажа [lower_offset] обязана уезжать в дыру этажа выше")

		var/list/problems = group.audit_render_graph(viewer_offset)
		TEST_ASSERT(!length(problems), "Граф рендера не сходится, когда глаз на этаже [viewer_offset]:\n[problems.Join("\n")]")

	qdel(group)

/// Маска FoV одна на всю стопку: этажи ниже глаза читают её с нулевого этажа.
/datum/unit_test/multiz_fov_mask_shared_across_floors

/datum/unit_test/multiz_fov_mask_shared_across_floors/Run()
	TEST_ASSERT(SSmapping.render_offset_blacklist[FIELD_OF_VISION_RENDER_TARGET], "Таргет маски FoV не должен получать суффикс этажа")
	TEST_ASSERT(SSmapping.render_offset_blacklist[FIELD_OF_VISION_BLOCKER_RENDER_TARGET], "Таргет блокера FoV не должен получать суффикс этажа")
	TEST_ASSERT_EQUAL(GET_NEW_PLANE(FIELD_OF_VISION_PLANE, 1), FIELD_OF_VISION_PLANE, "Плоскость маски FoV не должна смещаться по этажам")
	TEST_ASSERT_EQUAL(GET_NEW_PLANE(FIELD_OF_VISION_BLOCKER_PLANE, 1), FIELD_OF_VISION_BLOCKER_PLANE, "Плоскость блокера FoV не должна смещаться по этажам")
	TEST_ASSERT_EQUAL(GET_NEW_PLANE(FIELD_OF_VISION_VISUAL_PLANE, 1), FIELD_OF_VISION_VISUAL_PLANE, "Плоскость тени FoV не должна смещаться по этажам")

	var/datum/plane_master_group/group = new /datum/plane_master_group/main(RENDER_GRAPH_TEST_KEY)
	group.ensure_depth(SSmapping.max_plane_offset)

	var/mask_masters = 0
	for(var/plane_key in group.plane_masters)
		if(istype(group.plane_masters[plane_key], /atom/movable/screen/plane_master/field_of_vision))
			mask_masters++
	TEST_ASSERT_EQUAL(mask_masters, 1, "Мастер маски FoV должен быть один на стопку")

	var/shared_target = OFFSET_RENDER_TARGET(FIELD_OF_VISION_RENDER_TARGET, 0)
	for(var/floor in 0 to SSmapping.max_plane_offset)
		var/atom/movable/screen/plane_master/game = group.plane_masters["[GET_NEW_PLANE(GAME_PLANE, floor)]"]
		TEST_ASSERT_NOTNULL(game, "У этажа [floor] нет игрового мастера")
		var/list/cone = game.filter_data?["vision_cone"]
		TEST_ASSERT_NOTNULL(cone, "Игровой мастер этажа [floor] обязан нести фильтр конуса")
		TEST_ASSERT_EQUAL(cone["render_source"], shared_target, "Игровой мастер этажа [floor] обязан читать маску с нулевого этажа")

	var/atom/movable/screen/plane_master/visual = group.plane_masters["[FIELD_OF_VISION_VISUAL_PLANE]"]
	TEST_ASSERT_NOTNULL(visual, "В стопке нет мастера тени конуса")
	for(var/viewer_offset in 0 to SSmapping.max_plane_offset)
		for(var/plane_key in group.plane_masters)
			var/atom/movable/screen/plane_master/master = group.plane_masters[plane_key]
			master.sync_to_viewer(viewer_offset)
		TEST_ASSERT_EQUAL(length(visual.relays), 1, "Тень конуса должна сдаваться ровно на одну плиту (глаз на этаже [viewer_offset])")
		TEST_ASSERT_NOTNULL(visual.get_relay_to(GET_NEW_PLANE(RENDER_PLANE_GAME_WORLD, viewer_offset)), "Тень конуса обязана лежать на плите этажа глаза ([viewer_offset])")
		var/list/problems = group.audit_render_graph(viewer_offset)
		TEST_ASSERT(!length(problems), "Граф рендера не сходится с тенью конуса на этаже [viewer_offset]:\n[problems.Join("\n")]")

	qdel(group)

/// Достроенные позже этажи получают действующую альфу света владельца худа.
/datum/unit_test/multiz_late_floors_inherit_lighting_alpha

/datum/unit_test/multiz_late_floors_inherit_lighting_alpha/Run()
	if(!SSmapping.max_plane_offset)
		return // Односложный мир: достраивать нечего.

	var/mob/living/carbon/human/viewer = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/datum/hud/hud = new viewer.hud_type(viewer)
	viewer.set_hud_used(hud)
	var/datum/plane_master_group/group = hud.master_groups[PLANE_GROUP_MAIN]
	TEST_ASSERT_NOTNULL(group, "У худа нет основной стопки")
	TEST_ASSERT_EQUAL(group.built_depth, 0, "На уровне без связки стопка должна строиться одним этажом")

	viewer.lighting_alpha = LIGHTING_PLANE_ALPHA_INVISIBLE
	viewer.sync_lighting_plane_alpha()
	group.ensure_depth(1)

	var/atom/movable/screen/plane_master/lower = group.plane_masters["[GET_NEW_PLANE(LIGHTING_PLANE, 1)]"]
	TEST_ASSERT_NOTNULL(lower, "Этаж 1 должен был достроиться")
	TEST_ASSERT_EQUAL(lower.alpha, LIGHTING_PLANE_ALPHA_INVISIBLE, "Достроенный этаж обязан унаследовать ночное зрение владельца")

	qdel(hud)

/// Ни один атом связки не должен сидеть на плоскости чужого этажа.
/datum/unit_test/multiz_level_atoms_on_own_floor

/datum/unit_test/multiz_level_atoms_on_own_floor/Run()
	if(!SSmapping.max_plane_offset)
		return // Односложный мир: смещений нет.

	for(var/z in 1 to world.maxz)
		if(z > length(SSmapping.z_level_to_lowest_plane_offset) || !GET_LOWEST_STACK_OFFSET(z))
			continue
		var/list/samples = list()
		var/list/by_type = audit_z_level_planes(z, samples)
		if(!length(by_type))
			continue
		var/list/report = list()
		for(var/type_key in by_type)
			report += "[type_key]: [by_type[type_key]]"
		TEST_FAIL("На z=[z] (смещение [GET_Z_PLANE_OFFSET(z)]) атомы на чужом этаже:\n[report.Join("\n")]\nПримеры:\n[samples.Join("\n")]")

/// Предмет, который переезжает на этаж ещё до того, как /atom/movable/Initialize() расставит плоскости (как stationloving).
/obj/item/multiz_test_early_mover

/obj/item/multiz_test_early_mover/Initialize(mapload, turf/target)
	if(target)
		forceMove(target)
	return ..()

/// Смещение плоскости в Initialize() не должно складываться со смещением, которое уже дал переезд.
/datum/unit_test/multiz_initialize_offset_is_idempotent

/datum/unit_test/multiz_initialize_offset_is_idempotent/Run()
	if(!SSmapping.max_plane_offset)
		return // Односложный мир: смещений нет.

	var/turf/lower = multiz_test_lower_turf()
	TEST_ASSERT_NOTNULL(lower, "В мире со стопкой не нашлось этажа со смещением")

	var/obj/item/multiz_test_early_mover/mover = allocate(/obj/item/multiz_test_early_mover, null, lower)
	TEST_ASSERT_EQUAL(mover.loc, lower, "Предмет должен был переехать на этаж до конца Initialize()")
	TEST_ASSERT_EQUAL(mover.plane, GET_NEW_PLANE(GAME_PLANE, GET_Z_PLANE_OFFSET(lower.z)), "Плоскость сместилась дважды: переездом и Initialize()")

/// Предмет, который при смене z сразу возвращается на свой этаж (как stationloving).
/obj/item/multiz_test_homing
	var/turf/home

/obj/item/multiz_test_homing/Initialize(mapload)
	. = ..()
	home = get_turf(src)
	RegisterSignal(src, COMSIG_MOVABLE_Z_CHANGED, PROC_REF(return_home))

/obj/item/multiz_test_homing/proc/return_home(datum/source, old_z, new_z)
	SIGNAL_HANDLER
	if(new_z != home.z)
		forceMove(home)

/// Возврат из обработчика смены z оставляет предмет на плоскости этажа, куда он вернулся.
/datum/unit_test/multiz_relocation_in_z_signal_keeps_plane

/datum/unit_test/multiz_relocation_in_z_signal_keeps_plane/Run()
	if(!SSmapping.max_plane_offset)
		return // Односложный мир: смещений нет.

	var/turf/lower = multiz_test_lower_turf()
	TEST_ASSERT_NOTNULL(lower, "В мире со стопкой не нашлось этажа со смещением")
	TEST_ASSERT_EQUAL(GET_Z_PLANE_OFFSET(run_loc_floor_bottom_left.z), 0, "Арена теста лежит на этаже без смещения")
	var/obj/item/multiz_test_homing/homing = allocate(/obj/item/multiz_test_homing, lower)
	homing.forceMove(run_loc_floor_bottom_left)
	TEST_ASSERT_EQUAL(homing.loc, lower, "Предмет вернулся на свой этаж")
	TEST_ASSERT_EQUAL(homing.plane, GET_NEW_PLANE(GAME_PLANE, GET_Z_PLANE_OFFSET(lower.z)), "Внешний переезд перезаписал плоскость этажа, куда предмет вернулся")

/// Гост, созданный на нижнем этаже, встаёт на плоскости этого этажа: /mob/dead/Initialize() идёт мимо родителя.
/datum/unit_test/multiz_ghost_spawns_on_own_floor

/datum/unit_test/multiz_ghost_spawns_on_own_floor/Run()
	if(!SSmapping.max_plane_offset)
		return // Односложный мир: смещений нет.

	var/turf/lower = multiz_test_lower_turf()
	TEST_ASSERT_NOTNULL(lower, "В мире со стопкой не нашлось этажа со смещением")

	var/mob/dead/observer/ghost = allocate(/mob/dead/observer, lower)
	TEST_ASSERT_EQUAL(ghost.loc, lower, "Гост должен был появиться на нижнем этаже")
	TEST_ASSERT_EQUAL(ghost.plane, GET_NEW_PLANE(PLANE_TO_TRUE(initial(ghost.plane)), GET_Z_PLANE_OFFSET(lower.z)), "Гост на нижнем этаже обязан лежать на плоскости своего этажа, иначе его реле сняты вместе с этажом глаза")

/// Экранные плоскости не принадлежат этажам и должны оставаться над мировой плитой.
/datum/unit_test/multiz_hud_planes_stay_on_screen/Run()
	var/list/screen_planes = list(FULLSCREEN_PLANE, HUD_PLANE, VOLUMETRIC_STORAGE_BOX_PLANE, VOLUMETRIC_STORAGE_ITEM_PLANE, VOLUMETRIC_STORAGE_ACTIVE_ITEM_PLANE, ABOVE_HUD_PLANE, SPLASHSCREEN_PLANE, ESCAPE_MENU_PLANE)
	for(var/screen_plane in screen_planes)
		for(var/offset in 0 to MAX_SUPPORTED_Z_DEPTH)
			TEST_ASSERT_EQUAL(GET_NEW_PLANE(screen_plane, offset), screen_plane, "Экранная плоскость [screen_plane] не должна смещаться на этаже [offset]")

/// Переезд носителя сохраняет плоскость предметов в руках, слотах одежды и открытом рюкзаке.
/datum/unit_test/multiz_inventory_stays_on_hud/Run()
	var/turf/lower = multiz_test_lower_turf()
	if(!lower)
		log_test("\tНа карте нет стопки этажей, переезд инвентаря не проверяется")
		return

	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/obj/item/card/id/card = allocate(/obj/item/card/id, run_loc_floor_bottom_left)
	var/obj/item/storage/backpack/backpack = allocate(/obj/item/storage/backpack, run_loc_floor_bottom_left)
	var/obj/item/clothing/under/color/grey/uniform = allocate(/obj/item/clothing/under/color/grey, run_loc_floor_bottom_left)
	var/obj/item/held = allocate(/obj/item, run_loc_floor_bottom_left)
	wearer.equip_to_slot(uniform, ITEM_SLOT_ICLOTHING)
	wearer.equip_to_slot(card, ITEM_SLOT_ID)
	wearer.equip_to_slot(backpack, ITEM_SLOT_BACK)
	TEST_ASSERT(wearer.put_in_active_hand(held), "Не удалось положить предмет в руку")
	TEST_ASSERT_EQUAL(wearer.w_uniform, uniform, "Форма должна быть надета")
	TEST_ASSERT_EQUAL(wearer.wear_id, card, "Карта должна быть в слоте ID")
	TEST_ASSERT_EQUAL(wearer.back, backpack, "Рюкзак должен быть надет")

	var/obj/item/stored = allocate(/obj/item, backpack)
	// Открытое хранилище выставляет эту плоскость своим предметам в orient2hud_legacy().
	stored.plane = ABOVE_HUD_PLANE
	var/list/hud_items = list(card, backpack, uniform, held, stored)
	for(var/obj/item/item as anything in hud_items)
		TEST_ASSERT_EQUAL(item.plane, ABOVE_HUD_PLANE, "До перехода [item.type] должен находиться на плоскости HUD")

	// Повторный спуск ловит накопление смещения, возврат — потерю исходной плоскости.
	for(var/trip in 1 to 2)
		for(var/turf/destination as anything in list(lower, run_loc_floor_bottom_left))
			wearer.forceMove(destination)
			TEST_ASSERT_EQUAL(wearer.loc, destination, "Носитель должен перейти на нужный этаж")
			TEST_ASSERT_EQUAL(wearer.plane, GET_NEW_PLANE(GAME_PLANE, GET_Z_PLANE_OFFSET(destination.z)), "Плоскость самого моба должна следовать за этажом")
			for(var/obj/item/item as anything in hud_items)
				TEST_ASSERT_EQUAL(item.plane, ABOVE_HUD_PLANE, "После перехода на z=[destination.z] предмет [item.type] должен оставаться на плоскости HUD")

/// Маски свечения читают игровой слой своего этажа в основной и вторичной карте.
/datum/unit_test/multiz_lamp_masks_follow_floor/Run()
	var/list/group_types = list(/datum/plane_master_group/main, /datum/plane_master_group/popup)
	for(var/group_type in group_types)
		var/datum/plane_master_group/group = allocate(group_type, RENDER_GRAPH_TEST_KEY)
		if(group.built_depth < 1)
			group.build_plane_masters(group.built_depth + 1, 1)
		for(var/floor_offset in 0 to 1)
			var/atom/movable/screen/plane_master/game = group.plane_masters["[GET_NEW_PLANE(GAME_PLANE, floor_offset)]"]
			TEST_ASSERT_NOTNULL(game, "У этажа нет игрового мастера")
			TEST_ASSERT_EQUAL(copytext(game.render_target, 1, 2) == "*", group.use_render_plates, "Прямой игровой слой скрывается только при наличии реле")
			var/list/masks = list(
				"[LIGHTING_LAMPS_PLANE]" = "lamps_game_mask",
				"[LIGHTING_LAMPS_SELFGLOW]" = "selfglow_game_mask",
				"[LIGHTING_LAMPS_GLARE]" = "glare_game_mask",
				"[FLOOR_LIGHTING_LAMPS_PLANE]" = "lamps_game_mask",
				"[FLOOR_LIGHTING_LAMPS_SELFGLOW]" = "selfglow_game_mask",
				"[FLOOR_LIGHTING_LAMPS_GLARE]" = "glare_game_mask",
			)
			for(var/plane_key in masks)
				var/atom/movable/screen/plane_master/master = group.plane_masters["[GET_NEW_PLANE(text2num(plane_key), floor_offset)]"]
				TEST_ASSERT_NOTNULL(master, "У этажа нет мастера свечения [plane_key]")
				var/list/mask = master.filter_data[masks[plane_key]]
				TEST_ASSERT_EQUAL(mask?["render_source"], game.render_target, "Свечение должно читать игровой слой своего этажа")

/// Свечение и экспозиция источника переезжают вместе с ним на нижний этаж и обратно.
/datum/unit_test/multiz_lamp_overlays_follow_source/Run()
	var/turf/lower_turf = multiz_test_lower_turf()
	if(!lower_turf)
		var/datum/space_level/lower = SSmapping.add_new_zlevel("Тест свечения: нижний этаж", list())
		var/datum/space_level/upper = SSmapping.add_new_zlevel("Тест свечения: верхний этаж", list())
		var/datum/map_template/stack = new
		stack.link_template_stack(list(lower, upper))
		qdel(stack)
		lower_turf = locate(TRANSITIONEDGE + 2, TRANSITIONEDGE + 2, lower.z_value)
	TEST_ASSERT_NOTNULL(lower_turf, "Для проверки нужен нижний этаж связки")
	var/obj/item/source = allocate(/obj/item, run_loc_floor_bottom_left)
	source.glow_icon_state = "bulb"
	source.exposure_icon_state = "circle"
	source.light_range = 1
	source.update_bloom()
	for(var/turf/destination as anything in list(lower_turf, run_loc_floor_bottom_left))
		source.forceMove(destination)
		TEST_ASSERT_NOTNULL(source.glow_overlay, "Источник должен сохранять свечение")
		TEST_ASSERT_NOTNULL(source.exposure_overlay, "Источник должен сохранять экспозицию")
		TEST_ASSERT_EQUAL(source.glow_overlay.plane, GET_NEW_PLANE(LIGHTING_LAMPS_PLANE, GET_Z_PLANE_OFFSET(destination.z)), "Свечение осталось на чужом этаже")
		TEST_ASSERT_EQUAL(source.exposure_overlay.plane, GET_NEW_PLANE(LIGHTING_EXPOSURE_PLANE, GET_Z_PLANE_OFFSET(destination.z)), "Экспозиция осталась на чужом этаже")

/// Контур шаттла в консоли навигации лежит на плоскости с мастером и переезжает за глазом на другой этаж.
/datum/unit_test/shuttle_docker_preview_follows_eye/Run()
	var/obj/docking_port/mobile/shuttle
	for(var/obj/docking_port/mobile/candidate as anything in SSshuttle.mobile)
		if(length(candidate.shuttle_areas))
			shuttle = candidate
			break
	TEST_ASSERT_NOTNULL(shuttle, "Для проверки нужен загруженный шаттл")

	var/turf/lower_turf = multiz_test_lower_turf()
	if(!lower_turf)
		var/datum/space_level/lower = SSmapping.add_new_zlevel("Тест консоли навигации: нижний этаж", list())
		var/datum/space_level/upper = SSmapping.add_new_zlevel("Тест консоли навигации: верхний этаж", list())
		var/datum/map_template/stack = new
		stack.link_template_stack(list(lower, upper))
		qdel(stack)
		lower_turf = locate(TRANSITIONEDGE + 2, TRANSITIONEDGE + 2, lower.z_value)
	var/turf/upper_turf = GET_TURF_ABOVE(lower_turf)
	TEST_ASSERT_NOTNULL(upper_turf, "Для проверки нужна связка из двух этажей")

	var/datum/plane_master_group/group = allocate(/datum/plane_master_group/main, RENDER_GRAPH_TEST_KEY)
	group.ensure_depth(SSmapping.max_plane_offset)

	var/obj/machinery/computer/camera_advanced/shuttle_docker/console = allocate(/obj/machinery/computer/camera_advanced/shuttle_docker, run_loc_floor_bottom_left)
	console.shuttleId = shuttle.shuttle_id
	console.CreateEye()
	var/mob/camera/aiEye/remote/shuttle_docker/eye = console.eyeobj
	TEST_ASSERT_NOTNULL(eye, "Консоль не создала глаз")
	TEST_ASSERT(length(eye.placement_images), "Контур шаттла пуст")

	for(var/turf/destination as anything in list(lower_turf, upper_turf, lower_turf))
		eye.abstract_move(destination)
		console.checkLandingSpot()
		var/expected_offset = GET_Z_PLANE_OFFSET(destination.z)
		for(var/image/preview as anything in eye.placement_images)
			TEST_ASSERT_NOTNULL(group.plane_masters["[preview.plane]"], "Контур шаттла на плоскости [preview.plane] без мастера: его закрывает экранная плита")
			TEST_ASSERT_EQUAL(PLANE_TO_OFFSET(preview.plane), expected_offset, "Контур шаттла остался на чужом этаже после переезда глаза на z=[destination.z]")

/// Рунчат ложится на мировую плиту этажа после освещения: в тёмной комнате реплика читается как на свету.
/datum/unit_test/runechat_relay_above_lighting

/datum/unit_test/runechat_relay_above_lighting/Run()
	var/datum/plane_master_group/group = new /datum/plane_master_group/main(RENDER_GRAPH_TEST_KEY)
	group.ensure_depth(SSmapping.max_plane_offset)
	for(var/offset in 0 to SSmapping.max_plane_offset)
		var/world_plate = GET_NEW_PLANE(RENDER_PLANE_GAME_WORLD, offset)
		var/chat_layer = runechat_relay_layer(group, CHAT_PLANE, offset, world_plate)
		TEST_ASSERT_NOTNULL(chat_layer, "Рунчат этажа [offset] не сдаётся на мировую плиту")
		TEST_ASSERT(chat_layer > runechat_relay_layer(group, LIGHTING_PLANE, offset, world_plate), "Освещение этажа [offset] ложится поверх рунчата и гасит его в темноте")
		TEST_ASSERT(chat_layer > runechat_relay_layer(group, ABOVE_LIGHTING_PLANE, offset, world_plate), "Надсветовое этажа [offset] закрывает рунчат")
		TEST_ASSERT(chat_layer > runechat_relay_layer(group, LIGHTING_LAMPS_GLARE, offset, world_plate), "Блики ламп этажа [offset] засвечивают рунчат")
		TEST_ASSERT(chat_layer < runechat_relay_layer(group, CAMERA_STATIC_PLANE, offset, world_plate), "Рунчат этажа [offset] пробивает статику камер")
	qdel(group)

/datum/unit_test/runechat_relay_above_lighting/proc/runechat_relay_layer(datum/plane_master_group/group, base_plane, offset, world_plate)
	var/atom/movable/screen/plane_master/master = group.plane_masters["[GET_NEW_PLANE(base_plane, offset)]"]
	var/atom/movable/screen/render_plane_relay/relay = master?.get_relay_to(world_plate)
	return relay?.layer

/datum/unit_test/pomoyka_projection_order/Run()
	var/turf/origin = multiz_test_lower_turf() || run_loc_floor_bottom_left
	var/obj/effect/projector/pomoyka/scenery = allocate(/obj/effect/projector/pomoyka, origin)
	var/obj/effect/projector/pomoyka/rain/rain_projector = allocate(/obj/effect/projector/pomoyka/rain, origin)
	var/offset = GET_Z_PLANE_OFFSET(origin.z)
	TEST_ASSERT_EQUAL(scenery.projection.plane, GET_NEW_PLANE(PROJECTION_PLANE, offset), "Фон должен попасть на плоскость проекций своего этажа")
	TEST_ASSERT_EQUAL(rain_projector.projection.plane, GET_NEW_PLANE(AREA_PLANE, offset), "Дождь должен освещаться отдельно от маски фасада")
	var/datum/plane_master_group/main/group = allocate(/datum/plane_master_group/main, RENDER_GRAPH_TEST_KEY)
	group.ensure_depth(offset)
	var/world_plane = GET_NEW_PLANE(RENDER_PLANE_GAME_WORLD, offset)
	// Декорации и фонари перед фасадом, дождь поверх улицы, освещение поверх всей сцены.
	var/previous_layer = 0
	for(var/base_plane in list(WALL_PLANE, PROJECTION_PLANE, ABOVE_WALL_PLANE, GAME_PLANE, AREA_PLANE, LIGHTING_PLANE))
		var/atom/movable/screen/plane_master/master = group.get_plane(GET_NEW_PLANE(base_plane, offset))
		var/atom/movable/screen/render_plane_relay/relay = master?.get_relay_to(world_plane)
		TEST_ASSERT_NOTNULL(relay, "У плоскости [base_plane] нет реле на этаж [offset]")
		TEST_ASSERT(relay.layer > previous_layer, "Нарушен порядок отрисовки улицы на плоскости [base_plane]")
		previous_layer = relay.layer

/datum/unit_test/projection_mask_viewers/Run()
	var/mob/living/carbon/human/viewer = allocate(/mob/living/carbon/human)
	var/datum/hud/hud = new viewer.hud_type(viewer)
	viewer.set_hud_used(hud)
	var/datum/client_interface/holder_viewer/recipient = new
	recipient.prefs = new /datum/preferences()
	allocated += recipient.prefs
	recipient.prefs.visibility_fade = VISIBILITY_FADE_MAX
	recipient.prefs.visibility_transition = VISIBILITY_TRANSITION_MAX
	viewer.mock_client = recipient
	var/atom/movable/screen/plane_master/rendering_plate/visibility/mask = hud.get_plane_master(BLACKNESS_PLANE)
	mask.refresh_backdrop(viewer)
	var/atom/movable/screen/render_plane_relay/shadow = mask.get_relay_to(RENDER_PLANE_GAME_WORLD)
	TEST_ASSERT_NULL(shadow.filters["visibility_projection"], "У зрителя без проекций появилась маска")
	for(var/projector_type in list(/obj/effect/projector, /obj/effect/projector/head, /obj/effect/projector/skyscraper, /obj/effect/projector/skyscraper/height))
		var/obj/effect/projector/legacy = allocate(projector_type)
		legacy.AddProjection(viewer)
		TEST_ASSERT_EQUAL(legacy.projection.plane, EMISSIVE_BLOCKER_PLANE, "Изменилась плоскость [projector_type]")
		TEST_ASSERT(legacy.projection in recipient.images, "Зритель не получил [projector_type]")
		TEST_ASSERT_NULL(shadow.filters["visibility_projection"], "Старая проекция [projector_type] включила маску")
		if(projector_type == /obj/effect/projector)
			var/initial_x = legacy.projection.pixel_x
			var/initial_y = legacy.projection.pixel_y
			legacy.projection_state = "moving"
			legacy.UpdateProjection()
			TEST_ASSERT(legacy.projection in recipient.images, "При запуске поезда зритель потерял проекцию")
			TEST_ASSERT_EQUAL(legacy.projection.icon_state, "grass_moving", "Поезд не сменил состояние фона")
			TEST_ASSERT(legacy.projection.pixel_x == initial_x && legacy.projection.pixel_y == initial_y, "При запуске поезда сместился фон")
		legacy.RemoveProjection(viewer)

	var/obj/effect/projector/pomoyka/rain/rain = allocate(/obj/effect/projector/pomoyka/rain)
	rain.AddProjection(viewer)
	TEST_ASSERT_NULL(shadow.filters["visibility_projection"], "Дождь включил маску фона")
	var/obj/effect/projector/pomoyka/first = allocate(/obj/effect/projector/pomoyka)
	var/obj/effect/projector/second = allocate(/obj/effect/projector)
	first.AddProjection(viewer)
	first.AddProjection(viewer)
	TEST_ASSERT_NOTNULL(shadow.filters["visibility_projection"], "Первый фон не включил маску")
	second.AddProjection(viewer)
	TEST_ASSERT_EQUAL(length(recipient.images), 3, "Повторный показ дублирует изображение")
	second.projection_plane = PROJECTION_PLANE
	second.UpdateProjection()
	first.RemoveProjection(viewer)
	TEST_ASSERT_NOTNULL(shadow.filters["visibility_projection"], "Второй фон остался без маски")
	second.on_mob_logout(viewer, recipient)
	TEST_ASSERT_NULL(shadow.filters["visibility_projection"], "После отключения осталась маска")
	second.on_mob_login(viewer, recipient)
	TEST_ASSERT_NOTNULL(shadow.filters["visibility_projection"], "При переподключении не восстановилась маска")
	qdel(second)
	TEST_ASSERT_NULL(shadow.filters["visibility_projection"], "После удаления последнего фона осталась маска")
	TEST_ASSERT_NOTNULL(shadow.filters["visibility_step"], "Удаление фона отключило анимацию видимости")
	rain.RemoveProjection(viewer)
	TEST_ASSERT_EQUAL(length(recipient.images), 0, "После снятия проекций остались изображения")
	viewer.mock_client = null
	qdel(hud)

// Затемнение следует за глазом и полностью снимается при выборе нулевой интенсивности.
/datum/unit_test/visibility_fade_follows_eye/Run()
	if(!SSmapping.max_plane_offset)
		multiz_ai_floor_test_levels()
	var/datum/plane_master_group/main/group = allocate(/datum/plane_master_group/main, RENDER_GRAPH_TEST_KEY)
	var/mob/living/carbon/human/viewer = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/datum/preferences/prefs = new
	allocated += prefs
	viewer.mock_client = new /datum/client_interface/holder_viewer()
	viewer.mock_client.prefs = prefs
	var/obj/effect/projector/pomoyka/scenery = allocate(/obj/effect/projector/pomoyka)
	scenery.AddProjection(viewer)
	var/atom/movable/screen/plane_master/rendering_plate/visibility/mask = group.get_plane(BLACKNESS_PLANE)
	TEST_ASSERT_NOTNULL(mask, "У нулевой плоскости BYOND нет мастера черноты")
	prefs.visibility_fade = VISIBILITY_FADE_MAX
	prefs.visibility_transition = 0
	mask.refresh_backdrop(viewer)
	TEST_ASSERT(viewer.sight & SEE_BLACKNESS, "Движок не рисует скрытые тайлы на нулевой плоскости")
	TEST_ASSERT_NOTNULL(mask.get_filter("visibility_blur"), "На плоскости BYOND нет размытия")
	TEST_ASSERT_NOTNULL(mask.get_filter("visibility_alpha"), "Не усилена непрозрачность черноты")
	var/atom/movable/screen/render_plane_relay/static_shadow = mask.get_relay_to(RENDER_PLANE_GAME_WORLD)
	TEST_ASSERT_NOTNULL(static_shadow.filters["visibility_projection"], "Затемнение без анимации закрывает фасад")
	viewer.update_sight()
	TEST_ASSERT(viewer.sight & SEE_BLACKNESS, "Пересчёт зрения сбросил черноту")
	viewer.sight |= SEE_MOBS
	SEND_SIGNAL(viewer, COMSIG_MOB_UPDATE_SIGHT)
	TEST_ASSERT(!(viewer.sight & SEE_BLACKNESS), "Чернота закрывает термальное зрение")
	viewer.update_sight()

	prefs.visibility_transition = VISIBILITY_TRANSITION_MAX
	mask.refresh_backdrop(viewer)
	for(var/eye_offset in list(0, SSmapping.max_plane_offset, 0))
		group.apply_viewer_offset(eye_offset, SSmapping.max_plane_offset, MULTIZ_PERFORMANCE_DISABLE, 1)
		var/world_plane = GET_NEW_PLANE(RENDER_PLANE_GAME_WORLD, eye_offset)
		var/atom/movable/screen/render_plane_relay/shadow = mask.get_relay_to(world_plane)
		TEST_ASSERT_NOTNULL(shadow, "Затемнение не дошло до этажа [eye_offset]")
		TEST_ASSERT_EQUAL(shadow.render_source, mask.render_target, "Для тени нужен вывод нулевой плоскости")
		TEST_ASSERT_NOTNULL(shadow.filters["visibility_step"], "На новом этаже отсутствует переход")
		TEST_ASSERT_NOTNULL(shadow.filters["visibility_blur"], "Переход отключил размытие")
		TEST_ASSERT_NOTNULL(shadow.filters["visibility_cover"], "Переход не закрывает скрытые движком тайлы")
		TEST_ASSERT_EQUAL(length(mask.relays), 1, "Затемнение осталось на нескольких этажах")
		TEST_ASSERT_EQUAL(shadow.mouse_opacity, MOUSE_OPACITY_TRANSPARENT, "Тень перехватывает клики")
		var/atom/movable/screen/plane_master/chat = group.get_plane(GET_NEW_PLANE(CHAT_PLANE, eye_offset))
		var/atom/movable/screen/render_plane_relay/chat_relay = chat.get_relay_to(world_plane)
		TEST_ASSERT(shadow.layer < chat_relay.layer, "Тень закрывает реплики")
		var/atom/movable/screen/plane_master/projection = group.get_plane(GET_NEW_PLANE(PROJECTION_PLANE, eye_offset))
		var/atom/movable/screen/render_plane_relay/projection_relay = projection?.get_relay_to(world_plane)
		TEST_ASSERT_NOTNULL(projection_relay, "Проекции не попали на плиту этажа [eye_offset]")
		TEST_ASSERT_NOTNULL(shadow.filters["visibility_projection"], "Переход закрывает фасад на этаже [eye_offset]")
		TEST_ASSERT_EQUAL(projection_relay.render_source, OFFSET_RENDER_TARGET(PROJECTION_RENDER_TARGET, eye_offset), "Маска фасада читает другую плоскость на этаже [eye_offset]")
		TEST_ASSERT_EQUAL(projection_relay.mouse_opacity, MOUSE_OPACITY_TRANSPARENT, "Проекции перехватывают клики")
		var/list/problems = group.audit_render_graph()
		TEST_ASSERT(!length(problems), "Ошибка графа при затемнении границ [problems.Join("\n")]")

	prefs.visibility_fade = 0
	mask.refresh_backdrop(viewer)
	TEST_ASSERT(viewer.sight & SEE_BLACKNESS, "Отключение размытия выключило анимацию")
	var/turf/start = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/turf/finish = get_step(start, NORTH)
	allocate(/obj/effect/ai_unit_test_opaque_blocker, get_step(start, EAST))
	// Видим за углом даже на тёмном уровне резервации.
	var/obj/item/organ/eyes/eyes = viewer.getorganslot(ORGAN_SLOT_EYES)
	eyes.see_in_dark = 8
	viewer.update_sight()
	viewer.forceMove(start)
	viewer.forceMove(finish)
	SEND_SIGNAL(viewer, COMSIG_MOB_CLIENT_MOVE, null, NORTH, finish, start, 1, 1)
	TEST_ASSERT_EQUAL(length(mask.step_masks), 1, "Шаг у стены не создал одну маску")
	var/image/visibility_step/first_mask = mask.step_masks[1]
	TEST_ASSERT_NOTNULL(first_mask, "Шаг у стены не вызвал переход")
	TEST_ASSERT(length(first_mask.overlays), "Маска шага у стены пуста")
	TEST_ASSERT_EQUAL(first_mask.plane, VISIBILITY_TRANSITION_PLANE, "Маска шага попала на карту")
	var/list/opened = list()
	for(var/mutable_appearance/patch as anything in first_mask.overlays)
		if(patch.color == COLOR_BLACK)
			opened += locate(finish.x + patch.pixel_x / PIXELS, finish.y + patch.pixel_y / PIXELS, finish.z)
	TEST_ASSERT(length(opened), "За углом не открылись новые тайлы")
	// Разворачиваемся через 100 мс при выбранных 200 мс, без ожидания реальных тиков.
	first_mask.started -= 0.1 SECONDS
	finish.reconsider_lights()
	TEST_ASSERT(!mask.can_reuse_tiles(viewer, finish), "Пересчёт освещения не сбросил кэш перед разворотом")
	viewer.forceMove(start)
	SEND_SIGNAL(viewer, COMSIG_MOB_CLIENT_MOVE, null, SOUTH, start, finish, 1, 1)
	TEST_ASSERT_EQUAL(length(mask.step_masks), 1, "Полный разворот создал лишнюю маску")
	TEST_ASSERT_EQUAL(mask.step_masks[1], first_mask, "Для каждого шага создаётся новый объект")
	TEST_ASSERT_EQUAL(first_mask.loc, start, "После возврата осталась маска прошлого шага")
	for(var/mutable_appearance/patch as anything in first_mask.overlays)
		if(patch.color != COLOR_BLACK)
			TEST_ASSERT(patch.alpha == 127 || patch.alpha == 128, "Разворот на середине перехода сбросил прозрачность до [patch.alpha]")
			opened -= locate(start.x + patch.pixel_x / PIXELS, start.y + patch.pixel_y / PIXELS, start.z)
	TEST_ASSERT(!length(opened), "Обратный шаг не затемнил открывшиеся тайлы")
	viewer.forceMove(finish)
	SEND_SIGNAL(viewer, COMSIG_MOB_CLIENT_MOVE, null, NORTH, finish, start, 1, 1)
	TEST_ASSERT(length(first_mask.overlays), "При повторном развороте пропала маска")
	for(var/mutable_appearance/patch as anything in first_mask.overlays)
		TEST_ASSERT(patch.alpha == 127 || patch.alpha == 128, "Повторный разворот в том же тике вызвал скачок до [patch.alpha]")
	prefs.visibility_transition = 0
	mask.refresh_backdrop(viewer)
	TEST_ASSERT_NULL(mask.step_masks, "Не убраны маски движения")
	TEST_ASSERT_NULL(mask.last_visible, "Отключённый переход удерживает тайлы")
	TEST_ASSERT_NULL(mask.last_cell_revisions, "Отключённый переход удерживает ячейки обзора")
	viewer.forceMove(start)
	SEND_SIGNAL(viewer, COMSIG_MOB_CLIENT_MOVE, null, SOUTH, start, finish, 1, 1)
	TEST_ASSERT_NULL(mask.step_masks, "Отключённый переход обрабатывает шаги")
	viewer.update_sight()
	scenery.RemoveProjection(viewer)
	viewer.mock_client = null
	TEST_ASSERT(!(viewer.sight & SEE_BLACKNESS), "Чернота вернулась после отключения")
	TEST_ASSERT_NULL(mask.get_filter("visibility_blur"), "При отключении осталось размытие")
	TEST_ASSERT_EQUAL(length(mask.relays), 0, "После отключения осталось реле тени")

// Время сдвигаем у масок, чтобы два шага в разных тиках не требовали ожидания в тесте.
/datum/unit_test/visibility_transition_overlap/Run()
	var/datum/plane_master_group/main/group = allocate(/datum/plane_master_group/main, RENDER_GRAPH_TEST_KEY)
	var/atom/movable/screen/plane_master/rendering_plate/visibility/mask = group.get_plane(BLACKNESS_PLANE)
	mask.transition_level = VISIBILITY_TRANSITION_MAX
	mask.view_radius_x = 4
	mask.view_radius_y = 4
	var/turf/start = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/turf/finish = get_step(start, NORTH)
	var/turf/unchanged = get_step(start, EAST)
	var/turf/reversed = get_step(finish, EAST)
	var/turf/behind_door = get_step(reversed, EAST)
	var/list/previous = list()
	previous[start] = TRUE
	previous[finish] = TRUE
	mask.last_visible = previous.Copy()
	mask.last_visible[unchanged] = TRUE
	mask.last_visible[reversed] = TRUE
	mask.last_visible[behind_door] = TRUE
	mask.update_masks(null, finish, start, previous)
	TEST_ASSERT_EQUAL(length(mask.step_masks), 1, "Для первого шага нужна одна маска")
	var/image/visibility_step/first = mask.step_masks[1]
	first.started -= 0.1 SECONDS
	var/deadline = first.started + first.duration

	// Дверь закрылась до шага. Сам шаг не меняет видимость ни одного тайла.
	previous = mask.last_visible.Copy()
	previous -= behind_door
	mask.last_visible = previous.Copy()
	mask.update_masks(null, start, finish, previous)
	TEST_ASSERT_EQUAL(length(first.overlays), 2, "При пересчёте нужно убрать только тайл за дверью")
	TEST_ASSERT_NULL(first.tiles[behind_door], "Маска осталась на закрытом дверью тайле")
	TEST_ASSERT_EQUAL(first.started + first.duration, deadline, "Шаг без новой разницы продлил затухание")

	// На следующем шаге меняется только часть старой границы.
	previous = mask.last_visible
	mask.last_visible = previous.Copy()
	mask.last_visible -= reversed
	mask.update_masks(null, finish, start, previous)
	TEST_ASSERT_EQUAL(length(mask.step_masks), 2, "Новый шаг должен затухать отдельно от прежнего")
	var/image/visibility_step/second = mask.step_masks[2]
	TEST_ASSERT_EQUAL(length(first.overlays), 1, "Пересечение осталось на старой маске")
	TEST_ASSERT_EQUAL(first.tiles[unchanged], 255, "Изменена начальная альфа старого края")
	TEST_ASSERT_EQUAL(first.started + first.duration, deadline, "Новый шаг отложил исчезновение старого края")
	TEST_ASSERT_EQUAL(length(second.overlays), 1, "Новая маска захватила старый край")
	TEST_ASSERT(second.tiles[reversed] == -127 || second.tiles[reversed] == -128, "Частичный разворот сбросил прозрачность")

	first.started -= 0.1 SECONDS
	second.started -= 0.1 SECONDS
	mask.update_masks(null, start, finish, mask.last_visible)
	TEST_ASSERT_NULL(first.tiles, "Старый край пережил исходные 200 мс")
	TEST_ASSERT(length(second.tiles), "Вместе со старым краем исчез новый")
	mask.clear_transition(null)
	TEST_ASSERT_NULL(mask.step_masks, "После очистки остались маски")

/datum/unit_test/visibility_transition_cache
	var/ride_steps = 0
	var/turf/ride_origin
	var/turf/redirect_to

/datum/unit_test/visibility_transition_cache/proc/count_ride(mob/passenger, turf/old_loc)
	SIGNAL_HANDLER
	ride_steps++
	ride_origin = old_loc

/datum/unit_test/visibility_transition_cache/proc/interrupt_ride(turf/trigger, atom/movable/mover)
	SIGNAL_HANDLER
	if(istype(mover, /obj/vehicle/ridden/wheelchair))
		mover.forceMove(redirect_to)

/datum/unit_test/visibility_transition_cache/Run()
	var/datum/plane_master_group/main/group = allocate(/datum/plane_master_group/main, RENDER_GRAPH_TEST_KEY)
	var/atom/movable/screen/plane_master/rendering_plate/visibility/mask = group.get_plane(BLACKNESS_PLANE)
	var/turf/start = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/turf/finish = get_step(start, NORTH)
	var/mob/living/carbon/human/viewer = allocate(/mob/living/carbon/human, start)
	var/datum/preferences/prefs = new
	allocated += prefs
	prefs.visibility_transition = VISIBILITY_TRANSITION_MAX
	viewer.mock_client = new /datum/client_interface()
	viewer.mock_client.prefs = prefs
	mask.refresh_backdrop(viewer)

	// Проверяем обе точки с разной дальностью зрения. Возвращаем свет до любого выхода из теста.
	var/turf/target = locate(start.x + 3, start.y, start.z)
	var/area/arena = get_area(target)
	var/old_area_light = arena.luminosity
	var/old_tile_light = target.luminosity
	arena.luminosity = 0
	target.set_lighting_luminosity(0)
	viewer.see_in_dark = 2
	var/list/normal = mask.visible_tiles(viewer, start, viewer.mock_client.view)
	var/list/normal_previous = mask.visible_tiles(viewer, finish, viewer.mock_client.view)
	viewer.see_in_dark = 8
	var/list/night = mask.visible_tiles(viewer, start, viewer.mock_client.view)
	var/list/night_previous = mask.visible_tiles(viewer, finish, viewer.mock_client.view)
	target.set_lighting_luminosity(old_tile_light)
	arena.luminosity = old_area_light
	TEST_ASSERT(!normal[target] && !normal_previous[target], "Обычное зрение увидело удалённый тёмный тайл")
	TEST_ASSERT(night[target] && night_previous[target], "Ночное зрение не сработало в одной из позиций")

	var/obj/item/organ/eyes/eyes = viewer.getorganslot(ORGAN_SLOT_EYES)
	eyes.see_in_dark = 8
	viewer.update_sight()
	var/obj/effect/ai_unit_test_opaque_blocker/door = allocate(/obj/effect/ai_unit_test_opaque_blocker, get_step(start, EAST))
	var/obj/vehicle/ridden/wheelchair/seat = allocate(/obj/vehicle/ridden/wheelchair, start)
	TEST_ASSERT(seat.buckle_mob(viewer, force = TRUE), "Не удалось пристегнуть пассажира")
	RegisterSignal(viewer, COMSIG_MOB_BUCKLED_MOVED, PROC_REF(count_ride))
	step(seat, NORTH)
	TEST_ASSERT_EQUAL(viewer.loc, finish, "Коляска не увезла пассажира")
	TEST_ASSERT_EQUAL(mask.last_origin, finish, "Поездка не обновила кэш пассажира")
	TEST_ASSERT(length(mask.step_masks), "У пассажира не появилась маска у стены")
	TEST_ASSERT(mask.can_reuse_tiles(viewer, finish), "Свежий кэш не переиспользуется")

	var/far_x = finish.x + 2 * SPATIAL_GRID_CELLSIZE
	if(far_x > world.maxx)
		far_x = finish.x - 2 * SPATIAL_GRID_CELLSIZE
	var/turf/far_tile = locate(far_x, finish.y, finish.z)
	TEST_ASSERT_NOTNULL(far_tile, "Нет удалённой ячейки для проверки кэша")
	far_tile.reconsider_lights()
	TEST_ASSERT(mask.can_reuse_tiles(viewer, finish), "Далёкая дверь сбросила локальный кэш")
	door.set_opacity(FALSE)
	TEST_ASSERT(!mask.can_reuse_tiles(viewer, finish), "Открытие двери не сбросило кэш в том же тике")
	step(seat, SOUTH)
	TEST_ASSERT(mask.last_visible[target], "После открытия двери осталась старая тень")
	door.set_opacity(TRUE)
	TEST_ASSERT(!mask.can_reuse_tiles(viewer, start), "Закрытие двери не сбросило кэш")
	step(seat, NORTHWEST)
	TEST_ASSERT_EQUAL(viewer.loc, get_step(start, NORTHWEST), "Не пройдена диагональ")
	TEST_ASSERT_EQUAL(ride_origin, start, "Диагональ отсчитана с промежуточного тайла")
	TEST_ASSERT_EQUAL(ride_steps, 3, "Диагональная поездка посчитана дважды")
	TEST_ASSERT(mask.can_reuse_tiles(viewer, viewer.loc), "После диагонали кэш устарел")
	target.set_lighting_luminosity(!old_tile_light)
	var/reused_after_light = mask.can_reuse_tiles(viewer, viewer.loc)
	target.set_lighting_luminosity(old_tile_light)
	TEST_ASSERT(!reused_after_light, "Смена освещённости не сбросила кэш")
	step(seat, EAST)
	TEST_ASSERT(mask.can_reuse_tiles(viewer, viewer.loc), "После пересчёта света кэш не восстановился")

	// Один и тот же турф проезжаем сначала первой, затем второй половиной диагонали.
	var/turf/trigger = get_step(finish, NORTH)
	var/turf/east = get_step(finish, EAST)
	var/before_interrupt = ride_steps
	redirect_to = east
	RegisterSignal(trigger, COMSIG_ATOM_ENTERED, PROC_REF(interrupt_ride))
	step(seat, NORTHEAST)
	UnregisterSignal(trigger, COMSIG_ATOM_ENTERED)
	TEST_ASSERT_EQUAL(viewer.loc, east, "Прерывание первой половины диагонали не увезло пассажира")
	TEST_ASSERT_EQUAL(ride_origin, finish, "Потеряно начало прерванной первой половины диагонали")
	TEST_ASSERT_EQUAL(ride_steps, before_interrupt + 1, "Неверное число сигналов при прерывании первой половины диагонали")
	redirect_to = finish
	RegisterSignal(trigger, COMSIG_ATOM_ENTERED, PROC_REF(interrupt_ride))
	step(seat, NORTHWEST)
	UnregisterSignal(trigger, COMSIG_ATOM_ENTERED)
	TEST_ASSERT_EQUAL(viewer.loc, finish, "Прерывание второй половины диагонали не увезло пассажира")
	TEST_ASSERT_EQUAL(ride_origin, east, "Сигнал прерванной диагонали пришёл с промежуточного тайла")
	TEST_ASSERT_EQUAL(ride_steps, before_interrupt + 2, "Неверное число сигналов при прерывании второй половины диагонали")
	TEST_ASSERT_EQUAL(mask.last_origin, finish, "После прерванной диагонали не обновился кэш пассажира")
	viewer.see_in_dark = 2
	SEND_SIGNAL(viewer, COMSIG_MOB_UPDATE_SIGHT)
	TEST_ASSERT_NULL(mask.last_visible, "Смена дальности зрения оставила старый кэш")
	prefs.visibility_transition = 0
	mask.refresh_backdrop(viewer)
	step(seat, SOUTH)
	TEST_ASSERT_NULL(mask.last_origin, "Отключённая анимация обрабатывает поездки")
	seat.unbuckle_mob(viewer, force = TRUE)
	viewer.mock_client = null

#undef RENDER_GRAPH_TEST_KEY
