/// Восстанавливает подсистему и при досрочном выходе из TEST_ASSERT.
/datum/unit_test/lobby_background
	abstract_type = /datum/unit_test/lobby_background
	var/list/saved_state
	var/fixture_dir

/datum/unit_test/lobby_background/New()
	..()
	saved_state = list()
	for(var/field in list("loading_image", "sfw_images", "nsfw_images", "current_sfw_image", "current_nsfw_image", "current_image", "current_video_payload"))
		saved_state[field] = SStitle_bm.vars[field]

/datum/unit_test/lobby_background/Destroy()
	if(fixture_dir)
		fdel("[fixture_dir]same.dmi")
		fdel("[fixture_dir]duplicate.dmi")
		fdel("[fixture_dir]NSFW/same.dmi")
		fdel("[fixture_dir]NSFW/")
		fdel(fixture_dir)
	for(var/field in saved_state)
		SStitle_bm.vars[field] = saved_state[field]
	saved_state = null
	return ..()

/datum/unit_test/lobby_background/directory_pools/Run()
	var/datum/controller/subsystem/title_bm/title = SStitle_bm
	fixture_dir = "data/unit_tests/[unit_test_shard_subdir()]lobby_background_[REF(src)]/"
	var/icon/sfw_icon = icon('icons/runtime/default_title.dmi')
	var/icon/nsfw_icon = icon('icons/runtime/default_title.dmi')
	sfw_icon.DrawBox("#00ff00", 1, 1, 1, 1)
	nsfw_icon.DrawBox("#ff0000", 1, 1, 1, 1)
	TEST_ASSERT(fcopy(sfw_icon, "[fixture_dir]same.dmi"), "Не создана картинка корневого SFW-каталога")
	TEST_ASSERT(fcopy(nsfw_icon, "[fixture_dir]NSFW/same.dmi"), "Не создана картинка вложенного NSFW-каталога")
	TEST_ASSERT(fcopy("[fixture_dir]NSFW/same.dmi", "[fixture_dir]duplicate.dmi"), "Не создана копия NSFW-картинки в корне")
	var/sfw_resource = fcopy_rsc("[fixture_dir]same.dmi")
	var/nsfw_resource = fcopy_rsc("[fixture_dir]NSFW/same.dmi")
	TEST_ASSERT(sfw_resource != nsfw_resource, "Разные картинки с одинаковым именем смешались в кэше ресурсов")
	title._load_title_images(fixture_dir, "[fixture_dir]NSFW/")
	TEST_ASSERT_EQUAL(length(title.sfw_images), 1, "В SFW-пул попала NSFW-картинка или её копия из корня")
	TEST_ASSERT_EQUAL(title.sfw_images[1], sfw_resource, "В SFW-пул попала картинка из NSFW-каталога")
	TEST_ASSERT_EQUAL(length(title.nsfw_images), 1, "NSFW-пул загружен неверно")
	TEST_ASSERT_EQUAL(title.nsfw_images[1], nsfw_resource, "NSFW-загрузчик выбрал файл из корня")
	title.loading_image = null
	title.current_image = null
	title._rotate_current_images()
	TEST_ASSERT_EQUAL(title.get_image_for_player(FALSE, FALSE), sfw_resource, "SFW-ротация выбрала картинку из NSFW-пула")
	// Перенос файла между каталогами не должен оставлять его в старом пуле после перечитывания.
	fdel("[fixture_dir]same.dmi")
	title._load_title_images(fixture_dir, "[fixture_dir]NSFW/")
	TEST_ASSERT_EQUAL(length(title.sfw_images), 0, "После перечитывания в SFW-пуле остался удалённый из корня файл")
	TEST_ASSERT_EQUAL(length(title.nsfw_images), 1, "Перечитывание SFW-пула изменило NSFW-пул")
	TEST_ASSERT_NULL(title.current_sfw_image, "Перечитывание сохранило устаревший текущий SFW-слайд")

/datum/unit_test/lobby_background/admin_nsfw/Run()
	var/datum/controller/subsystem/title_bm/title = SStitle_bm
	title.loading_image = null
	title.sfw_images = list("sfw_a", "sfw_b")
	title.nsfw_images = list("nsfw_a", "nsfw_b")
	title.current_sfw_image = "sfw_a"
	title.current_nsfw_image = "nsfw_a"
	title.current_image = "nsfw_b"
	TEST_ASSERT_EQUAL(title.get_image_for_player(TRUE, TRUE), "nsfw_b", "Закреплённый NSFW-фон скрыт при разрешённых NSFW и медиа")
	TEST_ASSERT_EQUAL(title.get_image_for_player(TRUE, FALSE), "nsfw_a", "Закреплённая картинка обошла запрет медиа от админов")
	TEST_ASSERT_EQUAL(title.get_image_for_player(FALSE, TRUE), "sfw_a", "Медиа от админов обошли запрет NSFW")
	title._rotate_current_images()
	TEST_ASSERT_EQUAL(title.get_image_for_player(FALSE, TRUE, "nsfw_a"), "sfw_b", "Личный или закреплённый NSFW-фон перекрыл SFW-ротацию")
	title.sfw_images.Cut()
	title._rotate_current_images()
	TEST_ASSERT_EQUAL(title.get_image_for_player(FALSE, TRUE), 'icons/runtime/default_title.dmi', "Пустой SFW-пул открыл закреплённый NSFW-фон")
	title.current_image = "admin_image"
	TEST_ASSERT_EQUAL(title.get_image_for_player(FALSE, TRUE), "admin_image", "Фильтр NSFW отключил обычные медиа от админов")

/datum/unit_test/lobby_background/personal_slides/Run()
	var/datum/controller/subsystem/title_bm/title = SStitle_bm
	title.loading_image = null
	title.sfw_images = list("sfw_a", "sfw_b")
	title.nsfw_images = list("nsfw_a", "nsfw_b")
	title.current_sfw_image = "sfw_a"
	title.current_nsfw_image = "nsfw_a"
	title.current_image = "admin_image"
	var/next_image = title.get_next_image_for_player(FALSE, "sfw_a")
	TEST_ASSERT_EQUAL(next_image, "sfw_b", "Следующий SFW-слайд повторяет текущий или попал из NSFW-пула")
	TEST_ASSERT_EQUAL(title.get_image_for_player(FALSE, TRUE, next_image), "sfw_b", "Личный слайд не перекрыл админский фон")
	TEST_ASSERT_EQUAL(title.get_image_for_player(TRUE, TRUE), "admin_image", "Личный выбор изменил фон другого игрока")
	TEST_ASSERT_EQUAL(title.current_sfw_image, "sfw_a", "Личное переключение изменило общую SFW-ротацию")
	TEST_ASSERT_EQUAL(title.get_next_image_for_player(TRUE, "nsfw_a"), "nsfw_b", "Следующий NSFW-слайд не учитывает настройку")
	TEST_ASSERT_EQUAL(title.get_image_for_player(FALSE, FALSE, "nsfw_b"), "sfw_a", "Сохранённый личный NSFW-слайд обошёл выключение NSFW")
	title.nsfw_images.Cut()
	TEST_ASSERT_EQUAL(title.get_next_image_for_player(TRUE, "sfw_a"), "sfw_b", "Пустой NSFW-пул не заменён SFW-пулом")
	title.sfw_images = list("sfw_a")
	TEST_ASSERT_EQUAL(title.get_next_image_for_player(FALSE, "sfw_a"), "sfw_a", "Пул с одной картинкой не обработан")
	title.sfw_images.Cut()
	TEST_ASSERT_EQUAL(title.get_next_image_for_player(FALSE, "sfw_a"), 'icons/runtime/default_title.dmi', "Пустой SFW-пул не использует безопасный запасной фон")
