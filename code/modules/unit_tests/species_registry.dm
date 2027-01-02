// Служебное превращение в случайного голема не должно подменять обычный вид в меню.
/datum/unit_test/species_registry/Run()
	TEST_ASSERT_EQUAL(GLOB.species_list[SPECIES_GOLEM], /datum/species/golem, "ID голема занят случайным превращением.")
	for(var/datum/species/species_type as anything in subtypesof(/datum/species))
		if(initial(species_type.form_selector))
			TEST_ASSERT(GLOB.species_list[initial(species_type.id)] != species_type, "Служебный выбор [species_type] оказался в реестре.")
			continue
		var/id = initial(species_type.id)
		TEST_ASSERT(istext(id) && length(trimtext(id)), "У [species_type] нет идентификатора.")
		TEST_ASSERT_EQUAL(GLOB.species_list[id], species_type, "Тип [species_type] потерян при регистрации ID [id].")
		var/datum/species/registered = GLOB.species_datums[id]
		TEST_ASSERT_EQUAL(registered?.type, species_type, "Эталон [id] не соответствует пути вида.")

	var/list/menu_ids = list()
	var/list/public_ids = list()
	for(var/label in GLOB.roundstart_race_names)
		var/id = GLOB.roundstart_race_names[label]
		TEST_ASSERT(id in GLOB.roundstart_races, "В меню есть недоступный вид [id].")
		menu_ids |= id
		var/datum/species/option = GLOB.species_datums[id]
		TEST_ASSERT_NOTNULL(option, "У вида [id] в меню нет эталона.")
		if(!option.whitelisted)
			public_ids |= id
	TEST_ASSERT(length(menu_ids) && length(menu_ids) == length(GLOB.roundstart_races), "В меню не хватает стартовых видов.")
	var/datum/species/rolled = new_roundstart_species()
	TEST_ASSERT_NOTNULL(rolled, "Не создан случайный вид.")
	TEST_ASSERT(rolled != GLOB.species_datums[rolled.id], "Вместо отдельного экземпляра получен общий эталон.")
	allocated += rolled
	if(length(public_ids))
		TEST_ASSERT(rolled.id in public_ids, "Случайный вид отсутствует в общедоступной части меню.")
	else
		TEST_ASSERT_EQUAL(rolled.type, /datum/species/human, "Если все виды закрыты, нужен человек.")

/datum/unit_test/species_registry/restricted
	var/list/saved_races
	var/list/saved_datums

/datum/unit_test/species_registry/restricted/Destroy()
	if(!isnull(saved_races))
		GLOB.roundstart_races = saved_races
		GLOB.species_datums = saved_datums
	return ..()

/datum/unit_test/species_registry/restricted/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences)
	var/datum/character_setup/setup = allocate(/datum/character_setup, prefs)
	var/obj/effect/mob_spawn/human/black_mesa/spawner = allocate(/obj/effect/mob_spawn/human/black_mesa)
	// Меняем только копию реестра и собственные экземпляры видов.
	var/datum/species/locked = allocate(/datum/species/lizard)
	locked.whitelisted = TRUE
	var/datum/species/available = allocate(/datum/species/dwarf)
	available.whitelisted = FALSE
	saved_datums = GLOB.species_datums
	saved_races = GLOB.roundstart_races
	GLOB.species_datums = saved_datums.Copy()
	GLOB.species_datums[locked.id] = locked
	GLOB.species_datums[available.id] = available
	GLOB.roundstart_races = list(locked.id)
	TEST_ASSERT(!can_select_species(locked.id, null), "Закрытый вид доступен без игрока.")
	TEST_ASSERT(!can_select_species(SPECIES_HUMAN, null), "Резервный человек не должен открываться в редакторе.")
	var/datum/species/fallback = new_roundstart_species()
	TEST_ASSERT_EQUAL(fallback?.type, /datum/species/human, "При одних закрытых видах не создан человек.")
	TEST_ASSERT_NOTEQUAL(fallback, GLOB.species_datums[SPECIES_HUMAN], "Возвращён эталон человека.")
	allocated += fallback
	TEST_ASSERT_EQUAL(length(GLOB.roundstart_races), 1, "Случайный выбор изменил список видов.")
	TEST_ASSERT_EQUAL(GLOB.roundstart_races[1], locked.id, "Резервный выбор изменил доступность вида.")

	GLOB.roundstart_races += available.id
	TEST_ASSERT(can_select_species(available.id, null), "Общедоступный вид не прошёл проверку ID.")
	TEST_ASSERT(!can_select_species(1, null), "Вместо ID вида принят индекс.")
	TEST_ASSERT(!can_select_species("unknown_species", null), "Принят неизвестный ID вида.")
	var/datum/species/original = prefs.pref_species
	setup.apply_species_change(locked.id)
	setup.apply_species_change(available.name)
	TEST_ASSERT_EQUAL(prefs.pref_species, original, "Редактор принял закрытый ID или название вместо ID.")
	var/datum/species/rolled = new_roundstart_species()
	TEST_ASSERT_EQUAL(rolled?.type, /datum/species/dwarf, "Среди закрытых видов пропущен единственный открытый.")
	TEST_ASSERT_NOTEQUAL(rolled, GLOB.species_datums[SPECIES_DWARF], "Возвращён эталон дварфа.")
	allocated += rolled
	TEST_ASSERT_EQUAL(length(GLOB.roundstart_races), 2, "Повторный выбор изменил список видов.")

	prefs.pref_species = new /datum/species/lizard
	var/datum/species/selected = prefs.pref_species
	TEST_ASSERT_NULL(spawner.incompatible_species(prefs), "Чёрная Меза отвергла временное человеческое тело.")
	locked.whitelisted = FALSE
	TEST_ASSERT_EQUAL(spawner.incompatible_species(prefs), selected, "После открытия ящера пропущено ограничение гостевой роли.")
	TEST_ASSERT_EQUAL(prefs.pref_species, selected, "Проверка гостевой роли изменила выбор в настройках.")
	setup.apply_species_change(available.id)
	TEST_ASSERT_EQUAL(prefs.pref_species.type, /datum/species/dwarf, "Редактор не применил разрешённый ID.")
	TEST_ASSERT_NOTEQUAL(prefs.pref_species, available, "Редактор сохранил общий эталон вида.")
	TEST_ASSERT_NULL(spawner.incompatible_species(prefs), "Чёрная Меза отвергла разрешённую категорию дварфа.")

/datum/unit_test/species_registry/golem_material
	var/gains = 0
	var/losses = 0
	var/selected_type

/datum/unit_test/species_registry/golem_material/proc/record_gain(mob/living/carbon/body, datum/species/selected)
	SIGNAL_HANDLER
	gains++
	selected_type = selected.type

/datum/unit_test/species_registry/golem_material/proc/record_loss(mob/living/carbon/body)
	SIGNAL_HANDLER
	losses++

/datum/unit_test/species_registry/golem_material/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/species/golem/random/selector = allocate(/datum/species/golem/random)
	RegisterSignal(body, COMSIG_SPECIES_GAIN, PROC_REF(record_gain))
	RegisterSignal(body, COMSIG_SPECIES_LOSS, PROC_REF(record_loss))
	TEST_ASSERT(body.set_species(/datum/species/golem/random), "Не выбран материал по пути вида.")
	TEST_ASSERT(gains == 1 && losses == 1 && selected_type == body.dna.species.type, "Установлен промежуточный вид при выборе материала.")
	TEST_ASSERT(body.hardset_dna(mrace = selector), "Не выбран материал по экземпляру служебного вида.")
	TEST_ASSERT(gains == 2 && losses == 2 && selected_type == body.dna.species.type && !QDELETED(selector), "Копирование ДНК изменило чужой объект или повторило события вида.")
	UnregisterSignal(body, list(COMSIG_SPECIES_GAIN, COMSIG_SPECIES_LOSS))
	var/datum/species/golem/chosen = body.dna.species
	TEST_ASSERT(istype(chosen) && !chosen.form_selector && chosen.random_eligible && chosen.type != /datum/species/golem, "Случайная форма не соответствует доступному материалу.")
	TEST_ASSERT_EQUAL(body.get_language_holder().type, chosen.species_language_holder, "Применён язык промежуточной формы.")
	for(var/datum/species/golem/material as anything in subtypesof(/datum/species/golem))
		if(initial(material.form_selector))
			continue
		TEST_ASSERT_EQUAL(resolve_species_form(material), material, "Явный выбор [material] неожиданно изменён.")
		TEST_ASSERT(body.set_species(material) && body.dna.species.type == material, "Не удалось установить [material].")
		TEST_ASSERT_EQUAL(body.get_language_holder().type, initial(material.species_language_holder), "Язык [material] потерян.")
		TEST_ASSERT(HAS_TRAIT_FROM(body, CAN_BE_OPERATED_WITHOUT_PAIN, SPECIES_TRAIT), "У [material] утрачена безболезненная хирургия.")
		TEST_ASSERT(body.set_species(/datum/species/human), "Не удалось снять [material].")
		TEST_ASSERT(!HAS_TRAIT_FROM(body, CAN_BE_OPERATED_WITHOUT_PAIN, SPECIES_TRAIT), "После снятия [material] осталась безболезненная хирургия.")
