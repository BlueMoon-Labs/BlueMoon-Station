/// Archive queries can yield; simulate another request completing during either query.
/obj/machinery/computer/library/checkout/unit_test
	var/mock_connected = TRUE
	var/result_count = 50
	var/fail_page = FALSE
	var/empty_page = FALSE
	var/refresh_on_count = FALSE
	var/refresh_on_page = FALSE
	var/disconnect_on_page = FALSE
	var/list/query_titles = list()

/obj/machinery/computer/library/checkout/unit_test/archive_connected()
	return mock_connected

/obj/machinery/computer/library/checkout/unit_test/get_num_results(datum/library_query/search_query)
	query_titles += search_query.title
	if(refresh_on_count)
		refresh_on_count = FALSE
		query.title = "new"
		refresh_archive(2)
	return result_count

/obj/machinery/computer/library/checkout/unit_test/get_page(page_num, datum/library_query/search_query)
	query_titles += search_query.title
	if(refresh_on_page)
		refresh_on_page = FALSE
		query.title = "new"
		refresh_archive(2)
	if(disconnect_on_page)
		mock_connected = FALSE
	if(fail_page)
		return null
	if(empty_page)
		return list()
	var/datum/cachedbook/book = new()
	book.id = "[search_query.title]-[page_num]"
	book.title = book.id
	return list(book)

/datum/unit_test/library_archive_latest_request/Run()
	for(var/query_stage in list("refresh_on_count", "refresh_on_page"))
		var/obj/machinery/computer/library/checkout/unit_test/computer = allocate(/obj/machinery/computer/library/checkout/unit_test)
		computer.query.title = "old"
		computer.vars[query_stage] = TRUE
		computer.refresh_archive(1)
		TEST_ASSERT(computer.archive_loaded, "The latest request must finish loading at [query_stage]")
		TEST_ASSERT_EQUAL(computer.page_num, 2, "A stale request must not replace the new page number")
		TEST_ASSERT_EQUAL(length(computer.archive_books), 1, "Results of overlapping requests must not mix")
		var/list/book = computer.archive_books[1]
		TEST_ASSERT_EQUAL(book["id"], "new-2", "Only the latest page may be published")
		TEST_ASSERT_NULL(computer.archive_error, "A stale request must not report an error")

/datum/unit_test/library_archive_query_errors/Run()
	var/obj/machinery/computer/library/checkout/unit_test/computer = allocate(/obj/machinery/computer/library/checkout/unit_test)
	computer.query.title = "test"
	computer.result_count = null
	computer.refresh_archive(1)
	TEST_ASSERT(!computer.archive_loaded && computer.archive_error, "A failed count must report an error")
	TEST_ASSERT_EQUAL(length(computer.query_titles), 1, "A failed count must not fetch a page")

	computer.result_count = 0
	computer.fail_page = TRUE
	computer.refresh_archive(1)
	TEST_ASSERT(!computer.archive_loaded && computer.archive_error, "A failed page must report an error")

	computer.fail_page = FALSE
	computer.empty_page = TRUE
	computer.refresh_archive(1)
	TEST_ASSERT(computer.archive_loaded, "A successful empty page must count as loaded")
	TEST_ASSERT_NULL(computer.archive_error, "Retrying successfully must clear the error")
	TEST_ASSERT_EQUAL(length(computer.archive_books), 0, "An empty page must have no rows")

	computer.empty_page = FALSE
	computer.disconnect_on_page = TRUE
	computer.refresh_archive(1)
	TEST_ASSERT(!computer.archive_loaded && computer.archive_error, "Disconnecting during a query must not publish a page")
	TEST_ASSERT_EQUAL(length(computer.archive_books), 0, "Failed queries must not leave old rows")

	computer.archive_books = list(list("id" = "stale"))
	computer.archive_loaded = TRUE
	computer.refresh_archive(1)
	TEST_ASSERT(!computer.archive_loaded && !length(computer.archive_books), "An offline refresh must clear stale rows")

/datum/unit_test/library_preview_reading/Run()
	var/mob/living/carbon/human/reader = allocate(/mob/living/carbon/human)
	var/obj/machinery/libraryscanner/scanner = allocate(/obj/machinery/libraryscanner)
	var/obj/item/book/book = allocate(/obj/item/book)
	var/obj/machinery/computer/library/checkout/computer = allocate(/obj/machinery/computer/library/checkout)
	var/datum/cachedbook/archived_book = new()
	book.title = "Test book"
	book.author = null
	book.dat = "Secret pages"
	scanner.cache = book
	computer.scanner = scanner
	archived_book.title = book.title
	archived_book.content = book.dat
	computer.preview_book = archived_book

	for(var/restriction in list("none", TRAIT_ILLITERATE, TRAIT_BLIND))
		if(restriction != "none")
			ADD_TRAIT(reader, restriction, TRAIT_SOURCE_UNIT_TESTS)
		var/list/scanner_data = scanner.ui_data(reader)
		var/list/computer_data = computer.ui_data(reader)
		for(var/list/preview in list(scanner_data["scan"], computer_data["scan"], computer_data["preview"]))
			TEST_ASSERT_EQUAL(preview["title"], book.title, "Reading restrictions must preserve metadata")
			TEST_ASSERT_EQUAL(preview["author"], "Неизвестен", "Missing authors must use a Russian label")
			TEST_ASSERT_EQUAL(preview["content"], restriction == "none" ? book.dat : "", "Restricted readers must not receive page contents")
			TEST_ASSERT_EQUAL(!!preview["readable"], restriction == "none", "Reading restrictions must be reflected in the UI")
		if(restriction != "none")
			REMOVE_TRAIT(reader, restriction, TRAIT_SOURCE_UNIT_TESTS)
