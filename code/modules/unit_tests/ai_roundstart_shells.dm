/datum/unit_test/ai_roundstart_shells/Run()
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	donor.mind_initialize()
	var/mob/living/silicon/ai/core = allocate(/mob/living/silicon/ai, run_loc_floor_bottom_left, null, donor)
	var/datum/mind/ai_mind = core.mind
	var/datum/job/ai/job = allocate(/datum/job/ai)
	var/list/shells_before = GLOB.available_ai_shells.Copy()
	var/saved_shell_count = CONFIG_GET(number/roundstart_ai_shells)
	CONFIG_SET(number/roundstart_ai_shells, 2)
	job.spawn_roundstart_shells(core)
	CONFIG_SET(number/roundstart_ai_shells, saved_shell_count)
	var/list/new_shells = GLOB.available_ai_shells - shells_before
	allocated += new_shells

	TEST_ASSERT_EQUAL(length(new_shells), 2, "Стартовые оболочки регистрируются в количестве, заданном конфигурацией.")
	for(var/mob/living/silicon/robot/shell as anything in new_shells)
		TEST_ASSERT(shell.shell && !shell.deployed, "Новый борг является свободной оболочкой ИИ.")
		TEST_ASSERT_EQUAL(shell.connected_ai, core, "Оболочка привязана к своему ИИ.")
		TEST_ASSERT(shell in core.connected_robots, "ИИ знает о своей оболочке.")
		TEST_ASSERT(shell.cell?.charge > 0, "Стартовая оболочка появляется с заряженной батареей.")
		TEST_ASSERT_NULL(shell.mmi, "У оболочки нет мозга обычного киборга.")
		TEST_ASSERT(locate(/obj/item/borg/upgrade/ai) in shell.upgrades, "В оболочке установлен модуль B.O.R.I.S.")

	var/mob/living/silicon/robot/shell = new_shells[1]
	core.deploy_to_shell(shell)
	TEST_ASSERT_EQUAL(core.deployed_shell, shell, "ИИ может войти в стартовую оболочку.")
	TEST_ASSERT_EQUAL(ai_mind.current, shell, "Разум ИИ перенесён в оболочку.")
	TEST_ASSERT(shell.deployed && shell.mainframe == core, "Оболочка управляется своим ИИ.")
	shell.undeploy()
	TEST_ASSERT_EQUAL(ai_mind.current, core, "ИИ может вернуться из оболочки в ядро.")
	TEST_ASSERT(!shell.deployed && !core.deployed_shell, "Выход освобождает оболочку.")

	CONFIG_SET(number/roundstart_ai_shells, 0)
	job.spawn_roundstart_shells(core)
	CONFIG_SET(number/roundstart_ai_shells, saved_shell_count)
	TEST_ASSERT_EQUAL(length(GLOB.available_ai_shells), length(shells_before) + length(new_shells), "При отключённой настройке дополнительные оболочки не создаются.")
