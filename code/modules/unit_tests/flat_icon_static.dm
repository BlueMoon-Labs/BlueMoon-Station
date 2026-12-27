/// Статическая сборка совпадает с первым кадром анимации для направлений и вложенных слоёв.
/datum/unit_test/flat_icon_static_frames/Run()
	var/icon/animated = new
	var/direction_index = 0
	for(var/direction in GLOB.cardinals)
		direction_index++
		for(var/frame_index in 1 to 3)
			var/icon/frame = icon('icons/effects/effects.dmi', "nothing")
			frame.DrawBox(rgb(direction_index * 40, frame_index * 60, 100), 1, 1, 32, 32)
			animated.Insert(frame, "test", direction, frame_index, FALSE)
	TEST_ASSERT_NOTEQUAL(animated.GetPixel(1, 1, "test", SOUTH, 1), animated.GetPixel(1, 1, "test", SOUTH, 2), "Исходная иконка должна иметь разные кадры")
	TEST_ASSERT_NOTEQUAL(animated.GetPixel(1, 1, "test", SOUTH, 1), animated.GetPixel(1, 1, "test", NORTH, 1), "Исходная иконка должна иметь разные направления")

	for(var/direction in GLOB.cardinals)
		var/image/subject = image(animated, icon_state = "test", dir = direction)
		compare_first_frame(subject, "без слоёв, [dir2text(direction)]")
		var/icon/full_animation = getFlatIcon(subject)
		TEST_ASSERT_EQUAL(full_animation.GetPixel(1, 1, "", SOUTH, 2), animated.GetPixel(1, 1, "test", direction, 2), "Анимированная сборка потеряла второй кадр")

		var/image/underlay = image(animated, icon_state = "test", layer = -2)
		underlay.pixel_x = -3
		underlay.pixel_y = -2
		subject.underlays += underlay
		var/image/overlay = image(animated, icon_state = "test", layer = -1)
		overlay.pixel_x = 4
		overlay.pixel_y = 3
		overlay.alpha = 140
		overlay.color = "#ccaaff"
		var/image/nested = image(animated, icon_state = "test", dir = WEST, layer = -1)
		nested.pixel_y = 2
		nested.alpha = 90
		overlay.overlays += nested
		subject.overlays += overlay
		compare_first_frame(subject, "вложенные слои, [dir2text(direction)]")
		subject.color = "#ddbb99"
		subject.alpha = 190
		compare_first_frame(subject, "цвет и прозрачность, [dir2text(direction)]")
		subject.color = list(0.8, 0.1, 0, 0, 0.7, 0.1, 0.1, 0, 0.9, 0.1, 0, 0)
		var/image/reset_overlay = image(animated, icon_state = "test", layer = -1)
		reset_overlay.appearance_flags |= RESET_COLOR
		reset_overlay.color = "#aabbcc"
		reset_overlay.pixel_x = 2
		reset_overlay.alpha = 150
		subject.overlays += reset_overlay
		compare_first_frame(subject, "матрица цвета и RESET_COLOR, [dir2text(direction)]")

/// Рантайм-иконка без направлений не делает ненаправленной другую рантайм-иконку с тем же стейтом.
/datum/unit_test/flat_icon_runtime_icon_direction_cache/Run()
	var/icon/single = new
	single.Insert(icon('icons/effects/effects.dmi', "nothing"), "test", SOUTH, 1, FALSE)
	var/image/single_image = image(single, icon_state = "test")
	TEST_ASSERT(!icon_state_has_directional_frames(single_image.icon, "test"), "Иконка из одного направления ненаправленная")

	var/icon/directional = new
	for(var/direction in GLOB.cardinals)
		directional.Insert(icon('icons/effects/effects.dmi', "nothing"), "test", direction, 1, FALSE)
	var/image/directional_image = image(directional, icon_state = "test")
	TEST_ASSERT(icon_state_has_directional_frames(directional_image.icon, "test"), "Иконка с четырьмя направлениями направленная")

/datum/unit_test/flat_icon_static_frames/proc/compare_first_frame(image/subject, context)
	var/icon/full_animation = getFlatIcon(subject)
	var/icon/expected = icon(full_animation, "", SOUTH, 1, FALSE)
	var/icon/actual = getFlatIcon(subject, no_anim = TRUE)
	TEST_ASSERT_EQUAL(actual.Width(), expected.Width(), "Ширина отличается: [context]")
	TEST_ASSERT_EQUAL(actual.Height(), expected.Height(), "Высота отличается: [context]")
	for(var/pixel_x in 1 to expected.Width())
		for(var/pixel_y in 1 to expected.Height())
			TEST_ASSERT_EQUAL(actual.GetPixel(pixel_x, pixel_y), expected.GetPixel(pixel_x, pixel_y), "Пиксель [pixel_x],[pixel_y] отличается: [context]")

/// Направления из заголовка DMI совпадают с пробой icon() по каждому стейту, включая дубли имён со стейтами движения.
/datum/unit_test/dmi_state_dirs_match_probe/Run()
	for(var/icon_file in list('icons/effects/effects.dmi', 'icons/mob/secbot_accessories.dmi', 'icons/mob/gondolapod.dmi', 'icons/mob/clothing/uniform.dmi'))
		var/list/state_dirs = dmi_state_dirs("[icon_file]")
		TEST_ASSERT(length(state_dirs), "rust-g не прочитал заголовок [icon_file]")
		var/list/states = uniqueList(icon_states(icon_file))
		for(var/index in 1 to min(length(states), 80))
			var/state = states[index]
			var/probe_directional = FALSE
			for(var/checkdir in list(NORTH, EAST, WEST))
				if(length(icon_states(icon(icon_file, state, checkdir))))
					probe_directional = TRUE
					break
			TEST_ASSERT(state_dirs["[state]"], "Нет стейта [icon_file]:[state] в заголовке")
			TEST_ASSERT_EQUAL(state_dirs["[state]"] > 1, probe_directional, "Направленность [icon_file]:[state] не совпала с пробой")
	var/missing_file = "icons/nonexistent_for_test"
	TEST_ASSERT_NULL(dmi_state_dirs("[missing_file].dmi"), "Отсутствующий файл дал заголовок")

/datum/unit_test/appearance_paint_transparent_pixels/Run()
	var/list/packed = list("2" = list("------ff00ff"), "8" = list(), "1" = list(), "4" = list())
	var/list/frames = appearance_paint_frames(packed, 48, 48)
	TEST_ASSERT(islist(frames), "Новый пиксель должен пройти проверку без маски силуэта")
	var/list/paint = appearance_paint_finish(hair_paint_canvas(), frames)
	var/image/source = image('icons/blanks/32x32.dmi', icon_state = "nothing")
	appearance_paint_apply(source, paint)
	var/icon/painted = icon(source.icon)
	TEST_ASSERT_EQUAL(source.pixel_x, -8, "Расширенный спрайт должен остаться привязан к исходной клетке")
	TEST_ASSERT_EQUAL(source.pixel_y, -8, "Расширенный спрайт должен остаться привязан к исходной клетке")
	TEST_ASSERT_EQUAL(lowertext(copytext(painted.GetPixel(2, 48, "", SOUTH), 1, 8)), "#ff00ff", "Пиксель над исходным спрайтом должен появиться в верхней строке")
	var/unchanged = painted.GetPixel(2, 48, "", WEST)
	TEST_ASSERT(!unchanged || copytext(unchanged, 8) == "00", "Другой ракурс должен остаться прозрачным")

/// Вложенный слой, расширивший свою иконку влево/вниз, должен остаться на месте,
/// а не уехать вместе с родителем вправо и вверх.
/datum/unit_test/flat_icon_nested_negative_offset/Run()
	var/icon/red_pixels = icon('icons/blanks/32x32.dmi', "nothing")
	red_pixels.DrawBox("#ff0000", 1, 1, 1, 1)
	var/icon/red = new
	red.Insert(red_pixels, "test", SOUTH, 1, FALSE)
	var/icon/green_pixels = icon('icons/blanks/32x32.dmi', "nothing")
	green_pixels.DrawBox("#00ff00", 1, 1, 1, 1)
	var/icon/green = new
	green.Insert(green_pixels, "test", SOUTH, 1, FALSE)

	var/image/mark = image('icons/blanks/32x32.dmi', "nothing")
	mark.pixel_x = -8
	mark.pixel_y = -8
	var/image/mid = image(green, icon_state = "test")
	mid.overlays += mark
	var/image/outer = image(red, icon_state = "test")
	outer.overlays += mid

	var/list/offsets = list()
	var/icon/flat = getFlatIcon(outer, no_anim = TRUE, icon_offsets = offsets)
	TEST_ASSERT_EQUAL(offsets["x"], 8, "Расширение влево должно дать поле слева")
	TEST_ASSERT_EQUAL(offsets["y"], 8, "Расширение вниз должно дать поле снизу")
	var/pixel = flat.GetPixel(offsets["x"] + 1, offsets["y"] + 1, "", SOUTH, 1)
	TEST_ASSERT_EQUAL(lowertext(copytext(pixel, 1, 8)), "#00ff00", "Вложенный слой уехал относительно исходной клетки")

/datum/unit_test/appearance_paint_erase_native_pixels/Run()
	var/list/packed = list("2" = list("......------"), "8" = list(), "1" = list(), "4" = list())
	var/list/frames = appearance_paint_frames(packed, 32, 32)
	TEST_ASSERT(islist(frames), "Команда стирания должна пройти проверку")
	TEST_ASSERT_EQUAL(frames["2"][1], "......", "Стирание должно остаться в данных после удаления пустого суффикса")
	var/list/paint = appearance_paint_finish(appearance_paint_geometry(32, 32, 0, 0), frames)
	TEST_ASSERT(islist(paint), "Рисунок, который только стирает пиксели, должен сохраняться")
	var/icon/pixels = icon('icons/blanks/32x32.dmi', "nothing")
	pixels.DrawBox("#ff0000", 1, 32, 2, 32)
	// Insert сохраняет размер холста: у пустого new он остаётся 0×0.
	var/icon/native = icon('icons/blanks/32x32.dmi', "nothing")
	native.Insert(pixels, "test", SOUTH, 1, FALSE)
	var/image/source = image(native, icon_state = "test")
	appearance_paint_apply(source, paint, add_pixels = FALSE)
	TEST_ASSERT_EQUAL(source.icon_state, "", "Вторичный слой должен получить результат отрисовки")
	var/icon/painted = icon(source.icon)
	var/erased = painted.GetPixel(1, 32, "", SOUTH, 1)
	TEST_ASSERT(!erased || copytext(erased, 8) == "00", "После стирания на вторичном слое остался пиксель [erased]")
	TEST_ASSERT_EQUAL(lowertext(copytext(painted.GetPixel(2, 32, "", SOUTH), 1, 8)), "#ff0000", "Соседний пиксель должен сохраниться")
	TEST_ASSERT_EQUAL(lowertext(copytext(painted.GetPixel(1, 32, "", WEST), 1, 8)), "#ff0000", "Стирание на юге не должно затрагивать западный ракурс")

/datum/unit_test/appearance_paint_ban_expiry/Run()
	var/player_ckey = "unitappearancepaintban"
	var/list/bans = list(ROLE_APPEARANCE_PAINT = world.time + 1 MINUTES, "appearance" = -1)
	GLOB.appearance_paint_bans[player_ckey] = bans
	var/temporary_active = appearance_paint_banned(player_ckey, ROLE_APPEARANCE_PAINT)
	bans[ROLE_APPEARANCE_PAINT] = world.time
	var/temporary_expired = !appearance_paint_banned(player_ckey, ROLE_APPEARANCE_PAINT)
	var/appearance_still_blocked = appearance_paint_banned(player_ckey)
	bans -= "appearance"
	var/access_restored = !appearance_paint_banned(player_ckey)
	GLOB.appearance_paint_bans -= player_ckey
	TEST_ASSERT(temporary_active, "Временный запрет должен действовать до истечения срока")
	TEST_ASSERT(temporary_expired, "Истёкший запрет раскраски не должен оставаться активным")
	TEST_ASSERT(appearance_still_blocked, "Истечение запрета раскраски не должно отменять общий запрет внешности")
	TEST_ASSERT(access_restored, "Доступ должен вернуться, когда больше нет действующих запретов")
