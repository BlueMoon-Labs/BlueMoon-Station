/datum/unit_test/login_ban_query_parameters/Run()
	var/datum/db_query/first = new_login_ban_query("testone", "192.0.2.1", "123456789")
	var/datum/db_query/second = new_login_ban_query("testtwo", "198.51.100.2", "987654321")
	allocated += list(first, second)

	TEST_ASSERT_EQUAL(first.sql, second.sql, "Connection identifiers must never change the SQL statement")
	TEST_ASSERT(findtext(first.sql, "ckey = :ckey OR ip = INET_ATON(:address) OR computerid = :computer_id"), "All three login identifiers must be bound parameters")
	var/list/parameters = second.arguments
	TEST_ASSERT_EQUAL(parameters["ckey"], "testtwo", "The account key goes in the parameter list")
	TEST_ASSERT_EQUAL(parameters["address"], "198.51.100.2", "The IP address goes in the parameter list")
	TEST_ASSERT_EQUAL(parameters["computer_id"], "987654321", "The computer ID goes in the parameter list as text")
	var/datum/db_query/numeric = new_login_ban_query("testtwo", "198.51.100.2", 1234567)
	allocated += numeric
	var/list/numeric_parameters = numeric.arguments
	TEST_ASSERT_EQUAL(numeric_parameters["computer_id"], "1234567", "A numeric CID still compares against the text database column")

/datum/unit_test/qualified_sql_table_identifiers/Run()
	TEST_ASSERT_EQUAL(format_qualified_sql_table("rounds", "bm_ban"), "`rounds`.`bm_ban`", "The database and prefixed table must be quoted separately")
	TEST_ASSERT_EQUAL(format_qualified_sql_table("round logs", "archive`notes"), "`round logs`.`archive``notes`", "Spaces and literal backticks remain within the identifier")
	TEST_ASSERT_EQUAL(format_qualified_sql_table("`legacy``db`", "bm_whitelist", legacy_quoted_database = TRUE), "`legacy``db`.`bm_whitelist`", "An already quoted whitelist schema must keep referring to the same database")
