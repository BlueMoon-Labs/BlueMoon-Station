// Вид и органы существуют только в сборке тестов. У тела нет ни одного штатного слота человека.
#define TEST_SLOT_CORE "test_species_core"
#define TEST_SLOT_FILTER "test_species_filter"
#define TEST_CRYSTAL_LIMIT 8

/datum/species/human/test_physiology
	name = "Test Physiology"
	id = "test_physiology"
	organ_layout = list(BODY_ZONE_CHEST = list(TEST_SLOT_CORE = new /datum/organ_socket/organ(/obj/item/organ/test_physiology_core)))
	life_functions = list(COMSIG_CARBON_BIOLOGY = PROC_REF(replace_tick))
	var/replace_biology = FALSE
	var/biology_ticks = 0
	var/normal_ticks = 0
	var/deaths = 0

/datum/species/human/test_physiology/check_roundstart_eligible()
	return FALSE

/datum/species/human/test_physiology/can_perform_life_function(mob/living/carbon/body, function_signal, datum/subject)
	biology_ticks++
	return replace_biology && ..()

/datum/species/human/test_physiology/proc/replace_tick(mob/living/carbon/body, delta_time, times_fired)
	return

/datum/species/human/test_physiology/spec_life(mob/living/carbon/human/H)
	normal_ticks++
	return ..()

/datum/species/human/test_physiology/spec_death(gibbed, mob/living/carbon/human/H)
	deaths++
	return ..()

/obj/item/organ/test_physiology_core
	name = "test core"
	slot = TEST_SLOT_CORE
	organ_flags = ORGAN_VITAL
	life_functions = list(
		COMSIG_LIVING_HANDLE_BREATHING = PROC_REF(process_stage),
		COMSIG_CARBON_BLOOD = PROC_REF(process_stage),
		COMSIG_CARBON_HEARTBEAT = PROC_REF(process_stage),
		COMSIG_CARBON_BRAIN_TRAUMAS = PROC_REF(process_stage),
		COMSIG_CARBON_METABOLISM = PROC_REF(process_stage),
		COMSIG_CARBON_DIGESTION = PROC_REF(process_stage),
	)
	var/list/calls = list()
	var/last_delta
	var/last_tick

/obj/item/organ/test_physiology_core/proc/process_stage(mob/living/carbon/body, delta_time, times_fired, function_signal)
	calls[function_signal]++
	last_delta = delta_time
	last_tick = times_fired

/obj/item/organ/test_physiology_filter
	name = "test filter"
	slot = TEST_SLOT_FILTER
	life_functions = list(COMSIG_CARBON_METABOLISM = PROC_REF(filter_reagents))
	var/calls = 0
	var/emp_hits = 0
	var/powered = TRUE

/obj/item/organ/test_physiology_filter/emp_act(severity)
	. = ..()
	emp_hits++
	organ_flags |= ORGAN_SYNTHETIC_EMP

/obj/item/organ/test_physiology_filter/can_perform_life_function(mob/living/carbon/body, function_signal, datum/subject)
	return powered && ..()

/obj/item/organ/test_physiology_filter/proc/filter_reagents(mob/living/carbon/body, delta_time, times_fired, function_signal)
	calls++

// Предмет без ММИ и без внутреннего органа. Память остаётся в теле, кристалл нужен для её работы.
/obj/item/test_memory_crystal
	name = "test memory crystal"
	var/stress = 0
	var/changes = 0
	var/connected = FALSE
	var/locked = FALSE

/obj/item/test_memory_crystal/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/consciousness_carrier, \
		check_install = PROC_REF(can_connect), \
		connect = PROC_REF(start_memory), \
		disconnect = PROC_REF(stop_memory), \
		read_damage = PROC_REF(read_stress), \
		change_damage = PROC_REF(change_stress), \
		check_functional = PROC_REF(is_stable), \
		display_name = "кристалл памяти", \
	)

/obj/item/test_memory_crystal/proc/can_connect(mob/living/carbon/body, transfer_identity)
	return !connected && !locked

/obj/item/test_memory_crystal/proc/start_memory(mob/living/carbon/body, transfer_identity)
	connected = loc == body
	return connected

/obj/item/test_memory_crystal/proc/stop_memory(mob/living/carbon/body, transfer_identity)
	if(locked && transfer_identity)
		return FALSE
	connected = FALSE
	return TRUE

/obj/item/test_memory_crystal/proc/read_stress()
	return stress

/obj/item/test_memory_crystal/proc/change_stress(mob/living/carbon/body, amount, maximum, absolute)
	changes++
	stress = clamp(absolute ? amount : stress + amount / 2, 0, maximum || TEST_CRYSTAL_LIMIT)

/obj/item/test_memory_crystal/proc/is_stable()
	return connected && stress < TEST_CRYSTAL_LIMIT

/datum/unit_test/species_physiology
	abstract_type = /datum/unit_test/species_physiology
	var/observed_ticks = 0
	var/replaced_ticks = 0

/datum/unit_test/species_physiology/proc/observe_tick(mob/living/source, delta_time, times_fired)
	SIGNAL_HANDLER
	observed_ticks++

/datum/unit_test/species_physiology/proc/replace_metabolism(mob/living/source, delta_time, times_fired, function_signal, datum/life_function/request)
	SIGNAL_HANDLER
	request.offer(src, PROC_REF(count_replacement), "test_reserve")

/datum/unit_test/species_physiology/proc/count_replacement()
	replaced_ticks++
	return TRUE

/datum/unit_test/species_physiology/modifier_report/Run()
	var/datum/physiology/body = allocate(/datum/physiology)
	var/obj/item/organ/source = allocate(/obj/item/organ/test_physiology_filter)
	source.name = "<filter> & резерв"
	var/id = "test/</td>&"
	var/source_key = html_encode("[REF(source)]/[id]")
	var/other_key = html_encode("[REF(src)]/[id]")
	TEST_ASSERT(body.vv_edit_var(NAMEOF(body, brute_mod), 2) && body.vv_edit_var(NAMEOF(body, armor), getArmor(melee = 15)), "Не удалось задать базу через VV.")
	body.set_modifier(source, id, list("brute_mod" = 0.5), list("brute_mod" = -0.25), list("melee" = 10))
	body.set_modifier(src, id, list("brute_mod" = 0), list("brute_mod" = 0.5), list("melee" = -5))
	var/report = body.vv_modifier_report()
	TEST_ASSERT(findtext(report, source_key) && findtext(report, other_key), "Отчёт объединил разные источники одного ID.")
	TEST_ASSERT(findtext(report, html_encode(source.name)) && !findtext(report, source.name) && !findtext(report, id), "Имя предмета или ID попали в HTML без экранирования.")
	TEST_ASSERT(findtext(report, "brute_mod</th><td>2</td><td><b>0.25</b>") && findtext(report, "armor.melee</th><td>15</td><td><b>20</b>"), "В отчёте искажена база или итог характеристик и брони.")
	var/zero_factor = findtext(report, "×0</b>")
	TEST_ASSERT(zero_factor && findtext(report, "-0.25</b>") > zero_factor && findtext(report, "+0.5</b>") > zero_factor, "Пропал нулевой множитель или прибавка стоит перед множителями.")
	TEST_ASSERT_EQUAL(body.vv_modifier_report(), report, "Чтение отчёта изменило данные.")
	qdel(source)
	report = body.vv_modifier_report()
	TEST_ASSERT(!findtext(report, source_key) && findtext(report, other_key) && body.brute_mod == 0.5 && body.armor.melee == 10, "После удаления предмета осталась его запись или пропал независимый эффект.")
	body.remove_modifier(src, id)
	TEST_ASSERT(!findtext(body.vv_modifier_report(), other_key) && body.brute_mod == 2 && body.armor.melee == 15, "После снятия всех эффектов отчёт или база не восстановились.")

// Непредставимые точно дроби выявляют обратное деление или вычитание из накопленного итога.
/datum/unit_test/species_physiology/modifier_precision/Run()
	var/datum/physiology/body = allocate(/datum/physiology)
	var/datum/temporary = allocate(/datum)
	TEST_ASSERT(body.set_modifier(src, "stable", list("stamina_mod" = 0.73), list("stamina_mod" = 0.17), list("melee" = 7)), "Не установлен постоянный эффект.")
	var/expected = body.stamina_mod
	var/datum/armor/expected_armor = body.armor
	for(var/cycle in 1 to 64)
		TEST_ASSERT(body.set_modifier(temporary, "pulse", list("stamina_mod" = 0.13), list("stamina_mod" = -0.27), list("melee" = -2)), "Не установлен временный эффект.")
		TEST_ASSERT(body.set_modifier(temporary, "pulse", list("stamina_mod" = 1.37), list("stamina_mod" = 0.11), list("melee" = 3)), "Не обновлён временный эффект.")
		TEST_ASSERT(body.stamina_mod != expected && body.armor.melee == 10, "Замена не изменила итог на цикле [cycle].")
		TEST_ASSERT(body.remove_modifier(temporary, "pulse"), "Не снят временный эффект.")
		TEST_ASSERT(body.stamina_mod == expected && body.armor == expected_armor, "После цикла [cycle] изменилась точность коэффициента или профиль брони.")
	TEST_ASSERT(length(body.modifiers) == 1 && length(body.modifier_sources) == 1, "После повторных снятий остались лишние записи или источники.")

// Один медицинский цикл выполняется отдельно для каждого семейства органики.
/datum/unit_test/species_physiology/organic_lifecycle
	abstract_type = /datum/unit_test/species_physiology/organic_lifecycle
	var/form_type = /datum/species/human

/datum/unit_test/species_physiology/organic_lifecycle/human
	form_type = /datum/species/human

/datum/unit_test/species_physiology/organic_lifecycle/felinid
	form_type = /datum/species/human/felinid

/datum/unit_test/species_physiology/organic_lifecycle/lizard
	form_type = /datum/species/lizard

/datum/unit_test/species_physiology/organic_lifecycle/dwarf
	form_type = /datum/species/dwarf

/datum/unit_test/species_physiology/organic_lifecycle/arachnid
	form_type = /datum/species/arachnid

/datum/unit_test/species_physiology/organic_lifecycle/insect
	form_type = /datum/species/insect

/datum/unit_test/species_physiology/organic_lifecycle/fly
	form_type = /datum/species/fly

/datum/unit_test/species_physiology/organic_lifecycle/mammal
	form_type = /datum/species/mammal

/datum/unit_test/species_physiology/organic_lifecycle/teshari
	form_type = /datum/species/mammal/teshari

/datum/unit_test/species_physiology/organic_lifecycle/vox
	form_type = /datum/species/mammal/vox

/datum/unit_test/species_physiology/organic_lifecycle/shrimp
	form_type = /datum/species/shrimp

/datum/unit_test/species_physiology/organic_lifecycle/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(form_type)
	TEST_ASSERT(body.dna.species.type == form_type && body.has_vital_organs(TRUE), "Штатное тело [form_type] неработоспособно.")
	var/list/original_organs = body.internal_organs.Copy()
	body.set_species(form_type)
	body.regenerate_organs()
	for(var/obj/item/organ/organ as anything in original_organs)
		TEST_ASSERT(organ.installed_in(body), "Повторная выдача [form_type] заменила установленный [organ.type].")

	var/obj/item/organ/liver/native_liver = body.getorganslot(ORGAN_SLOT_LIVER)
	allocated += native_liver
	var/obj/item/organ/liver/donor_liver = allocate(/obj/item/organ/liver)
	donor_liver.Insert(body, TRUE)
	donor_liver.setOrganDamage(10)
	body.regenerate_organs()
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_LIVER) == donor_liver && donor_liver.damage == 10, "Восстановление органов [form_type] заменило или бесплатно вылечило исправный трансплантат.")
	body.fully_heal()
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_LIVER) == donor_liver && !donor_liver.damage, "Полное лечение [form_type] не сохранило и не вылечило трансплантат.")

	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	TEST_ASSERT(istype(brain), "У [form_type] нет органического носителя сознания.")
	allocated += brain
	brain.Remove(TRUE)
	body.BiologicalLife(2, 8)
	TEST_ASSERT(body.stat == DEAD && !body.can_be_revived(), "[form_type] продолжил жить без жизненно важного мозга.")
	TEST_ASSERT(!body.revive(full_heal = TRUE) && !body.getorganslot(ORGAN_SLOT_BRAIN), "Обычная реанимация [form_type] создала новый мозг.")
	brain.Insert(body, TRUE)
	TEST_ASSERT(body.stat == DEAD && body.getorganslot(ORGAN_SLOT_BRAIN) == brain, "Установка мозга [form_type] сама оживила пациента или заменила орган.")
	TEST_ASSERT(body.revive(full_heal = TRUE), "[form_type] не оживает после возвращения исходного мозга.")
	TEST_ASSERT(body.stat != DEAD && body.getorganslot(ORGAN_SLOT_BRAIN) == brain && body.getorganslot(ORGAN_SLOT_LIVER) == donor_liver, "Реанимация [form_type] потеряла исходный мозг или донорскую печень.")

/datum/unit_test/species_physiology/hearing_failure/Run()
	for(var/form_type in list(/datum/species/human, /datum/species/ipc))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(form_type)
		var/obj/item/organ/ears/ears = body.getorganslot(ORGAN_SLOT_EARS)
		TEST_ASSERT(body.can_hear(), "Штатный слух [form_type] не работает.")
		ears.setOrganDamage(ears.maxHealth)
		TEST_ASSERT(!body.can_hear(), "Отказавшие уши [form_type] продолжают слышать до следующего Life.")
		ears.fully_heal_organ()
		TEST_ASSERT(body.can_hear(), "Восстановленные уши [form_type] не вернули слух.")
		if(form_type == /datum/species/ipc)
			ears.organ_flags |= ORGAN_SYNTHETIC_EMP
			TEST_ASSERT(!body.can_hear(), "Отключённые ЭМИ уши шасси продолжают слышать.")
			ears.fully_heal_organ()
			TEST_ASSERT(body.can_hear(), "Восстановление после ЭМИ не вернуло слух.")

/datum/unit_test/species_physiology/shrimp_anatomy/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/shrimp)
	var/list/expected = list(
		ORGAN_SLOT_BRAIN = /obj/item/organ/brain/shrimp,
		ORGAN_SLOT_EYES = /obj/item/organ/eyes/shrimp,
		ORGAN_SLOT_EARS = /obj/item/organ/ears/shrimp,
		ORGAN_SLOT_TONGUE = /obj/item/organ/tongue/shrimp,
		ORGAN_SLOT_HEART = /obj/item/organ/heart/shrimp,
		ORGAN_SLOT_LUNGS = /obj/item/organ/lungs/shrimp,
		ORGAN_SLOT_LIVER = /obj/item/organ/liver/shrimp,
		ORGAN_SLOT_STOMACH = /obj/item/organ/stomach/shrimp,
	)
	var/datum/preferences/prefs = allocate(/datum/preferences)
	prefs.pref_species = allocate(/datum/species/shrimp)
	for(var/slot in expected)
		var/obj/item/organ/organ = body.getorganslot(slot)
		TEST_ASSERT(organ?.type == expected[slot], "Креветка получила человеческий орган в роли [slot].")
		var/list/catalogue = GLOB.body_modifications.organs[organ.type]
		TEST_ASSERT(catalogue, "Штатный орган креветки отсутствует в каталоге редактора: [slot].")
		if(slot == ORGAN_SLOT_BRAIN)
			TEST_ASSERT(prefs.body_mod_organ_locked(slot), "Редактор предлагает подмену органического носителя креветки предметным интерфейсом.")
		else
			TEST_ASSERT(prefs.body_mod_organ_option(slot, "stock"), "В редакторе отсутствует штатный выбор органа креветки: [slot].")
		allocated += organ
		organ.Remove(TRUE)
		body.regenerate_organs()
		if(slot == ORGAN_SLOT_BRAIN)
			TEST_ASSERT(!body.getorganslot(slot) && findtext(organ.name, initial(organ.name)), "Регенерация создала вторые ганглии или исходный носитель потерял своё название.")
			organ.Insert(body, TRUE)
			TEST_ASSERT(body.getorganslot(slot) == organ, "Креветке не вернулись те же физические ганглии.")
			continue
		var/obj/item/organ/restored = body.getorganslot(slot)
		TEST_ASSERT(restored?.type == expected[slot], "Регенерация креветки вырастила человеческий орган в роли [slot].")
	TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_APPENDIX) && !body.dna.species.resolve_organ_socket(ORGAN_SLOT_APPENDIX), "Креветка сохранила человеческий аппендикс.")
	body.set_species(/datum/species/human)
	var/obj/item/organ/lungs/human_lungs = body.getorganslot(ORGAN_SLOT_LUNGS)
	TEST_ASSERT(human_lungs?.type == /obj/item/organ/lungs && body.getorganslot(ORGAN_SLOT_APPENDIX), "Возвращение в человека сохранило жабры или потеряло аппендикс.")

/datum/unit_test/species_physiology/shrimp_senses/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/shrimp)
	var/obj/item/organ/eyes/shrimp/eyes = body.getorganslot(ORGAN_SLOT_EYES)
	var/obj/item/organ/ears/shrimp/antennae = body.getorganslot(ORGAN_SLOT_EARS)
	var/obj/item/organ/tongue/shrimp/mouthparts = body.getorganslot(ORGAN_SLOT_TONGUE)
	TEST_ASSERT(!eyes.blink_animation && body.get_total_tint() < TINT_BLIND && body.can_hear(), "Штатные органы чувств креветки неработоспособны или получили веки.")
	allocated += list(eyes, antennae, mouthparts)
	eyes.Remove(TRUE)
	antennae.Remove(TRUE)
	mouthparts.Remove(TRUE)
	TEST_ASSERT(body.get_total_tint() >= TINT_BLIND && !body.can_hear() && !body.could_speak_language(/datum/language/common), "Извлечение сенсоров или ногочелюстей сохранило их функции.")
	eyes.Insert(body, TRUE)
	antennae.Insert(body, TRUE)
	mouthparts.Insert(body, TRUE, custom_speech_verb_ru = TRUE)
	TEST_ASSERT(body.get_total_tint() < TINT_BLIND && body.can_hear() && body.could_speak_language(/datum/language/common) && body.dna.species.say_mod == "булькает", "Возвращение тех же органов не восстановило восприятие и речь креветки.")
	antennae.setOrganDamage(antennae.maxHealth)
	TEST_ASSERT(!body.can_hear(), "Отказавшие антенны продолжают передавать звук.")
	antennae.fully_heal_organ()
	TEST_ASSERT(body.can_hear(), "Лечение тех же антенн не вернуло слух.")

/datum/unit_test/species_physiology/golem_anatomy/Run()
	for(var/form_type in list(/datum/species/golem, /datum/species/golem/adamantine, /datum/species/golem/alloy, /datum/species/golem/clockwork/no_scrap, /datum/species/golem/bronze, /datum/species/golem/bone))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(form_type)
		var/obj/item/organ/brain/golem/core = body.getorganslot(ORGAN_SLOT_BRAIN)
		TEST_ASSERT(istype(core) && body.has_vital_organs(TRUE) && core.name == initial(core.name), "У [form_type] нет работающего материального ядра.")
		TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_APPENDIX) && !body.dna.species.resolve_organ_socket(ORGAN_SLOT_APPENDIX), "[form_type] получил человеческий аппендикс.")
		var/datum/preferences/prefs = allocate(/datum/preferences)
		prefs.pref_species = allocate(form_type)
		var/list/original_organs = body.internal_organs.Copy()
		body.set_species(form_type)
		for(var/obj/item/organ/organ as anything in original_organs)
			TEST_ASSERT(organ.installed_in(body), "Повторная выдача [form_type] заменила физический узел.")
			if(organ.slot == ORGAN_SLOT_ADAMANTINE_RESONATOR || organ.slot == ORGAN_SLOT_VOICE || (form_type == /datum/species/golem/bone && organ.slot == ORGAN_SLOT_TONGUE))
				continue
			TEST_ASSERT((organ.organ_flags & ORGAN_NO_SPOIL) && !(organ.organ_flags & ORGAN_SYNTHETIC), "Материальный узел [organ.type] гниёт или получил новую уязвимость к ЭМИ.")
			TEST_ASSERT(GLOB.body_modifications.organs[organ.type], "Материальный узел [organ.type] отсутствует в редакторе.")
			if(organ.slot == ORGAN_SLOT_BRAIN)
				TEST_ASSERT(prefs.body_mod_organ_locked(organ.slot), "Редактор разрешил подмену минерального ядра предметным интерфейсом.")
			else
				TEST_ASSERT(prefs.body_mod_organ_option(organ.slot, "stock"), "В редакторе отсутствует штатный выбор узла [organ.type].")
		var/obj/item/organ/eyes/golem/eyes = body.getorganslot(ORGAN_SLOT_EYES)
		TEST_ASSERT(istype(eyes) && !eyes.blink_animation, "Минеральная зрительная решётка [form_type] подменена человеческими глазами.")
		if(form_type == /datum/species/golem/bronze)
			var/obj/item/organ/ears/bronze/ears = body.getorganslot(ORGAN_SLOT_EARS)
			TEST_ASSERT(istype(ears) && ears.damage_multiplier == initial(ears.damage_multiplier) && ears.bang_protect == initial(ears.bang_protect), "Бронзовый голем потерял защиту слуха.")
		if(form_type == /datum/species/golem/alloy)
			var/obj/item/organ/tongue/abductor/channel = body.getorganslot(ORGAN_SLOT_TONGUE)
			TEST_ASSERT(istype(channel), "Сплавный голем потерял закрытый речевой канал.")
			var/original_channel = channel.mothership
			allocated += channel
			channel.Remove(TRUE)
			channel.Insert(body, TRUE)
			TEST_ASSERT(body.getorganslot(ORGAN_SLOT_TONGUE) == channel && channel.mothership == original_channel, "Пересадка сбросила настройку канала сплавного голема.")

/datum/unit_test/species_physiology/golem_core_lifecycle/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/golem)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/organ/brain/golem/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	allocated += core
	core.Remove(TRUE)
	TEST_ASSERT(core.brainmob?.mind == person && person.current == core.brainmob && !body.mind, "Извлечение ядра потеряло личность или оставило её в теле.")
	body.BiologicalLife(2, 8)
	TEST_ASSERT(body.stat == DEAD && !body.revive(full_heal = TRUE) && !body.getorganslot(ORGAN_SLOT_BRAIN), "Голем ожил без физического ядра или создал новый носитель.")
	core.Insert(body, TRUE)
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_BRAIN) == core && body.mind == person && person.current == body, "Возвращение исходного ядра не вернуло его личность.")
	TEST_ASSERT(body.revive(full_heal = TRUE) && body.getorganslot(ORGAN_SLOT_BRAIN) == core, "Голем не ожил после возвращения своего ядра.")

/datum/unit_test/species_physiology/species_life_dispatch/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/human/test_physiology)
	var/datum/species/human/test_physiology/form = body.dna.species
	TEST_ASSERT(form.run_species_life(body) && form.normal_ticks == 1, "Общий вход не запустил видовую жизнь ровно один раз.")
	body.death()
	TEST_ASSERT(!form.run_species_life(body) && form.normal_ticks == 1, "Общий вход пропустил мёртвое тело в override.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(body.revive(full_heal = TRUE), "Не удалось подготовить живое тело нового вида.")
	TEST_ASSERT(!form.run_species_life(body) && form.normal_ticks == 1, "Снятый вид получил живое тело новой формы.")
	TEST_ASSERT(!form.run_species_life(null), "Общий вход принял отсутствующее тело.")

/datum/unit_test/species_physiology/regeneration_death/proc/kill_patient(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	UnregisterSignal(body, COMSIG_CARBON_UPDATEHEALTH)
	body.death()

/datum/unit_test/species_physiology/regeneration_death/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/golem/alloy)
	var/datum/species/form = body.dna.species
	body.adjustBruteLoss(10)
	body.setToxLoss(10)
	body.setOxyLoss(10)
	var/toxins_before = body.getToxLoss()
	var/oxygen_before = body.getOxyLoss()
	RegisterSignal(body, COMSIG_CARBON_UPDATEHEALTH, PROC_REF(kill_patient))
	TEST_ASSERT(!form.run_species_life(body) && body.stat == DEAD, "Смерть во время лечения не прервала видовую жизнь.")
	TEST_ASSERT(body.getToxLoss() == toxins_before && body.getOxyLoss() == oxygen_before, "Общая регенерация продолжила следующие каналы после смерти пациента.")

/datum/unit_test/species_physiology/jelly_recovery_death
	var/mob/living/carbon/human/patient
	var/obj/item/bodypart/detached_limb
	var/die_on_delete = FALSE
	var/blood_at_death

/datum/unit_test/species_physiology/jelly_recovery_death/proc/on_limb_removed(mob/living/carbon/human/body, obj/item/bodypart/limb)
	SIGNAL_HANDLER
	UnregisterSignal(body, COMSIG_CARBON_POST_REMOVE_LIMB)
	detached_limb = limb
	allocated += limb
	if(die_on_delete)
		RegisterSignal(limb, COMSIG_PARENT_QDELETING, PROC_REF(kill_patient))
	else
		kill_patient()

/datum/unit_test/species_physiology/jelly_recovery_death/proc/kill_patient()
	SIGNAL_HANDLER
	patient.death()
	blood_at_death = patient.blood_volume

/datum/unit_test/species_physiology/jelly_recovery_death/Run()
	for(var/delete_stage in list(FALSE, TRUE))
		die_on_delete = delete_stage
		patient = allocate(/mob/living/carbon/human)
		patient.set_species(/datum/species/jelly)
		patient.blood_volume = BLOOD_VOLUME_BAD / 2
		patient.integrating_blood = 0
		patient.nutrition = NUTRITION_LEVEL_STARVING - 1
		var/datum/species/jelly/form = patient.dna.species
		RegisterSignal(patient, COMSIG_CARBON_POST_REMOVE_LIMB, PROC_REF(on_limb_removed))
		patient.dispatch_life_function(COMSIG_CARBON_BLOOD_RECOVERY, 2, 1)
		TEST_ASSERT(patient.stat == DEAD && detached_limb, "Восстановление желе не вызвало смерть на выбранном этапе поглощения конечности.")
		TEST_ASSERT_EQUAL(patient.blood_volume, blood_at_death, "Восстановление начислило желе после смерти при поглощении конечности.")
		if(die_on_delete)
			TEST_ASSERT(QDELETED(detached_limb), "Смерть на этапе удаления не завершила поглощение физической конечности.")
		else
			TEST_ASSERT(!QDELETED(detached_limb) && !detached_limb.owner && detached_limb.loc == get_turf(patient), "Восстановление уничтожило или потеряло физическую конечность после смерти на этапе отделения.")
		TEST_ASSERT(!form.consume_limb(patient) && patient.blood_volume == blood_at_death, "Мёртвое желе поглотило ещё одну конечность.")
		UnregisterSignal(detached_limb, COMSIG_PARENT_QDELETING)
		detached_limb = null
	patient = null

/datum/unit_test/species_physiology/layouts/Run()
	var/list/reserved = list(
		ORGAN_SLOT_BRAIN = /obj/item/organ/brain,
		ORGAN_SLOT_HEART = /obj/item/organ/heart,
		ORGAN_SLOT_LUNGS = /obj/item/organ/lungs,
		ORGAN_SLOT_LIVER = /obj/item/organ/liver,
		ORGAN_SLOT_STOMACH = /obj/item/organ/stomach,
		ORGAN_SLOT_EYES = /obj/item/organ/eyes,
		ORGAN_SLOT_EARS = /obj/item/organ/ears,
		ORGAN_SLOT_TONGUE = /obj/item/organ/tongue,
		ORGAN_SLOT_APPENDIX = /obj/item/organ/appendix,
		ORGAN_SLOT_TAIL = /obj/item/organ/tail,
	)
	for(var/id in GLOB.species_datums)
		var/datum/species/species = GLOB.species_datums[id]
		if(species.resolve_consciousness_socket())
			TEST_ASSERT(species.resolve_organ_zone(ORGAN_SLOT_BRAIN) in BODY_ZONE_LIST_ALL, "У [id] нет зоны для установки предмета.")
			TEST_ASSERT_NULL(species.resolve_organ_type(ORGAN_SLOT_BRAIN), "Вид [id] требует и мозг, и заменяющее его устройство.")
		for(var/slot in species.organ_slots())
			if(!istype(species.resolve_organ_socket(slot).socket, /datum/organ_socket/organ))
				continue
			var/obj/item/organ/organ_type = species.resolve_organ_type(slot)
			TEST_ASSERT(ispath(organ_type, /obj/item/organ), "В схеме [id] для [slot] требуется путь органа.")
			TEST_ASSERT_EQUAL(initial(organ_type.slot), slot, "Слот [slot] в схеме [id] не совпадает с основным слотом [organ_type].")
			TEST_ASSERT(!reserved[slot] || ispath(organ_type, reserved[slot]), "[id] использует несовместимый тип [organ_type] в штатном слоте [slot].")

/datum/unit_test/species_physiology/empty_layout/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/species/human/species = new
	species.organ_layout = list()
	body.set_species(species)
	body.regenerate_organs()
	TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_LIVER), "Пустая схема ошибочно получила печень.")
	TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_BRAIN), "Пустая схема ошибочно получила мозг.")
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 1.5)
	body.setOrganLoss(ORGAN_SLOT_BRAIN, BRAIN_DAMAGE_DEATH)
	TEST_ASSERT_NULL(body.getOrganLoss(ORGAN_SLOT_BRAIN), "У пустой схемы появился числовой урон мозга.")
	TEST_ASSERT(!length(body.get_traumas()), "У тела без мозга появились травмы органа.")
	TEST_ASSERT(body.can_be_revived(), "Тело без жизненно важных слотов требует мозг.")
	var/original_tox = body.getToxLoss()
	var/original_oxy = body.getOxyLoss()
	body.BiologicalLife(2, 8)
	TEST_ASSERT_EQUAL(body.getToxLoss(), original_tox, "Тело без печени получило штраф за её отсутствие.")
	TEST_ASSERT_EQUAL(body.getOxyLoss(), original_oxy, "Тело без лёгких начало задыхаться.")

/datum/unit_test/species_physiology/damage_slots/Run()
	for(var/species_type in list(/datum/species/human, /datum/species/human/test_physiology, /datum/species/ipc))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(species_type)
		var/slot = species_type == /datum/species/human/test_physiology ? TEST_SLOT_CORE : ORGAN_SLOT_BRAIN
		if(slot != ORGAN_SLOT_BRAIN)
			body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 1.5)
			body.setOrganLoss(ORGAN_SLOT_BRAIN, BRAIN_DAMAGE_DEATH)
			TEST_ASSERT_NULL(body.getOrganLoss(ORGAN_SLOT_BRAIN), "Собственное ядро заняло обычный слот мозга.")
		TEST_ASSERT_EQUAL(body.getOrganLoss(slot), 0, "У [species_type] повреждён исходный слот [slot].")
		body.adjustOrganLoss(slot, 1.5)
		TEST_ASSERT_EQUAL(body.getOrganLoss(slot), 1.5, "У [species_type] нарушена точность урона.")
		body.adjustOrganLoss(slot, 4, 2)
		TEST_ASSERT_EQUAL(body.getOrganLoss(slot), 2, "У [species_type] не действует ограничение урона.")
		body.adjustOrganLoss(slot, -0.5)
		TEST_ASSERT_EQUAL(body.getOrganLoss(slot), 1.5, "У [species_type] не работает дробное лечение.")
		body.status_flags |= GODMODE
		body.adjustOrganLoss(slot, 1)
		body.setOrganLoss(slot, 0)
		body.status_flags &= ~GODMODE
		TEST_ASSERT_EQUAL(body.getOrganLoss(slot), 1.5, "У [species_type] запрос прошёл через защиту.")
		var/obj/item/organ/organ = body.getorganslot(slot)
		body.setOrganLoss(slot, organ ? organ.maxHealth : BRAIN_DAMAGE_DEATH)
		TEST_ASSERT(!body.has_vital_organs(TRUE), "Для [species_type] отказавшая деталь считается исправной.")
		body.BiologicalLife(2, 1)
		TEST_ASSERT_EQUAL(body.stat, DEAD, "[species_type] пережил отказ обязательного слота [slot].")
		body.setOrganLoss(slot, 0)
		TEST_ASSERT(body.has_vital_organs(TRUE), "После восстановления [slot] у [species_type] остался отказ.")

/datum/unit_test/species_physiology/proc/install_crystal(mob/living/carbon/human/body)
	var/datum/species/human/variant = new
	variant.organ_layout = list()
	variant.set_organ_socket(ORGAN_SLOT_BRAIN, new /datum/organ_socket/consciousness(/obj/item/test_memory_crystal, display_name = "кристалл памяти"), BODY_ZONE_L_ARM)
	body.set_species(variant)
	return body.get_anatomy_item(ORGAN_SLOT_BRAIN)

/datum/unit_test/species_physiology/crystal_species_change/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/test_memory_crystal/crystal = install_crystal(body)
	allocated += crystal
	TEST_ASSERT(crystal?.connected && body.carrier_granted_by_species, "Кристалл не подключился как штатный носитель.")
	TEST_ASSERT(body.set_species(/datum/species/human), "Не удалось вернуть человеческую анатомию.")
	TEST_ASSERT(!QDELETED(crystal) && !crystal.connected && crystal.loc == body.drop_location(), "Носитель без проверки личности уничтожен или остался подключён.")
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 3)
	TEST_ASSERT_EQUAL(crystal.stress, 0, "Снятый носитель продолжает получать урон прежнего владельца.")

/datum/unit_test/species_physiology/quirk_organs/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	var/datum/species/human/prototype = GLOB.species_datums[SPECIES_HUMAN]
	var/list/prototype_layout = prototype.organ_layout
	var/list/body_layout = body.dna.species.organ_layout
	var/datum/quirk/retractable_claws/quirk = allocate(/datum/quirk/retractable_claws, body)
	var/obj/item/organ/cyberimp/arm/claws/left/left = body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG)
	var/obj/item/organ/cyberimp/arm/claws/right = body.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG)
	TEST_ASSERT(istype(left) && istype(right) && right != left, "Квирк не выдал два независимых органа.")
	TEST_ASSERT(prototype.organ_layout == prototype_layout && body.dna.species.organ_layout == body_layout && !other.quirk_organ_grants, "Квирк изменил эталон, базовую схему или другое тело.")
	TEST_ASSERT(!prototype.resolve_organ_socket(ORGAN_SLOT_LEFT_ARM_AUG) && !body.dna.species.resolve_organ_socket(ORGAN_SLOT_RIGHT_ARM_AUG), "Квирк записал индивидуальные когти в схему вида.")
	left.Remove()
	left.Insert(body)
	right.setOrganDamage(7)
	var/obj/item/claw = right.items_list[1]
	TEST_ASSERT(right.Extend(claw), "Не удалось выпустить когти перед переносом.")
	quirk.transfer_mob(other)
	TEST_ASSERT(!body.quirk_organ_grants && !body.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG) && claw.loc == right, "Старое тело сохранило схему или выпущенные когти.")
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG) == left && left.organ_origin != ORGAN_ORIGIN_QUIRK, "Перенос забрал повторно установленный трансплантат.")
	TEST_ASSERT(other.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG) == right && right.damage == 7, "Перенос заменил или вылечил орган.")
	TEST_ASSERT_NULL(other.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), "Перенос создал копию чужого трансплантата.")
	var/datum/species/old_species = other.dna.species
	var/datum/species/human/empty = new
	empty.organ_layout = list()
	other.set_species(empty)
	TEST_ASSERT(!old_species.signal_procs?[other]?[COMSIG_CARBON_QUIRK_ORGANS_CHANGED] && other.comp_lookup?[COMSIG_CARBON_QUIRK_ORGANS_CHANGED] == empty, "Схему продолжает обслуживать прежний вид.")
	TEST_ASSERT(!length(empty.organ_layout) && other.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG) == right, "Пустая основа потеряла дополнение при смене вида.")
	right.Remove()
	allocated += right
	other.regenerate_organs()
	other.set_species(/datum/species/human)
	TEST_ASSERT(!other.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG), "Лечение или повторная смена вида скопировали извлечённые когти.")
	qdel(quirk)
	TEST_ASSERT(!other.quirk_organ_grants && !QDELETED(right) && left.owner == body, "Снятие квирка оставило схему или удалило чужой орган.")

/datum/unit_test/species_physiology/quirk_transformation/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/quirk/retractable_claws/quirk = allocate(/datum/quirk/retractable_claws, body)
	var/obj/item/organ/right = body.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG)
	var/obj/item/organ/left = body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG)
	left.Remove()
	allocated += left
	right.setOrganDamage(7)
	var/mob/living/carbon/monkey/temporary = body.finish_monkeyize(TR_KEEPORGANS)
	TEST_ASSERT_NOTNULL(temporary, "Не удалось создать временную форму.")
	allocated += temporary
	TEST_ASSERT(temporary.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG) == right && right.organ_origin == ORGAN_ORIGIN_QUIRK, "Временная форма потеряла орган или его источник.")
	var/mob/living/carbon/human/restored = temporary.humanize(TR_KEEPORGANS)
	TEST_ASSERT_NOTNULL(restored, "Не удалось вернуть исходную форму.")
	allocated += restored
	TEST_ASSERT(restored.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG) == right && right.damage == 7, "Превращение заменило или вылечило выданный орган.")
	TEST_ASSERT_NULL(restored.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), "Превращение скопировало ранее извлечённый орган.")
	qdel(quirk)
	TEST_ASSERT(QDELETED(right) && !QDELETED(left) && !restored.quirk_organ_grants, "После превращения квирк потерял связь со своим органом.")

/datum/unit_test/species_physiology/quirk_sources/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/cyberimp/arm/claws/left/external = allocate(/obj/item/organ/cyberimp/arm/claws/left)
	external.Insert(body)
	var/datum/quirk/retractable_claws/quirk = allocate(/datum/quirk/retractable_claws, body)
	var/obj/item/organ/right = body.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG)
	TEST_ASSERT(right?.organ_origin == ORGAN_ORIGIN_QUIRK && external.owner == body && external.organ_origin != ORGAN_ORIGIN_QUIRK, "Выдача присвоила или вытеснила чужой орган.")
	// Второй источник на одном экземпляре квирка, без регистрации нового типа в меню.
	var/datum/quirk/second = allocate(/datum/quirk/alcohol_tolerance, body)
	second.organ_grants = quirk.organ_grants.Copy()
	second.organ_grants[TEST_SLOT_FILTER] = /obj/item/organ/test_physiology_filter
	SEND_SIGNAL(body, COMSIG_CARBON_QUIRK_ORGANS_CHANGED)
	var/obj/item/organ/test_physiology_filter/filter = body.getorganslot(TEST_SLOT_FILTER)
	TEST_ASSERT(istype(filter) && filter.organ_origin == ORGAN_ORIGIN_QUIRK, "Квирк не смог добавить собственный слот.")
	body.BiologicalLife(2, 1)
	TEST_ASSERT_EQUAL(filter.calls, 1, "Функция дополнительного органа не выполнилась ровно один раз.")
	qdel(quirk)
	TEST_ASSERT(right.owner == body && body.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG) == right, "Снятие одного из двух источников заменило орган.")
	qdel(second)
	TEST_ASSERT(!body.quirk_organ_grants && QDELETED(right) && QDELETED(filter) && external.owner == body, "Последний источник оставил свой орган или удалил чужой.")
	var/obj/item/organ/cyberimp/arm/mantis_blade/pair = allocate(/obj/item/organ/cyberimp/arm/mantis_blade)
	TEST_ASSERT(!pair.can_install_automatically(body), "Занятый вторичный слот не препятствует автоматической выдаче.")
	pair.Insert(body)
	quirk = allocate(/datum/quirk/retractable_claws, body)
	qdel(quirk)
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG) == pair && body.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG) == pair, "Квирк повредил парный имплант.")

/datum/unit_test/species_physiology/mass_damage/Run()
	for(var/reverse in list(FALSE, TRUE))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		var/obj/item/test_memory_crystal/crystal = install_crystal(body)
		var/obj/item/organ/test_physiology_filter/filter = allocate(/obj/item/organ/test_physiology_filter)
		var/obj/item/organ/cyberimp/leg/legs = allocate(/obj/item/organ/cyberimp/leg)
		filter.maxHealth = 3
		legs.maxHealth = 7
		if(reverse)
			legs.Insert(body)
			filter.Insert(body)
		else
			filter.Insert(body)
			legs.Insert(body)
		TEST_ASSERT(body.getorganslot(ORGAN_SLOT_LEFT_LEG_AUG) == legs && body.getorganslot(ORGAN_SLOT_RIGHT_LEG_AUG) == legs, "Один имплант должен занимать оба слота ног.")
		body.adjustAllOrganLoss(1)
		TEST_ASSERT(legs.damage == 1 && filter.damage == 1 && crystal.stress == 0.5 && crystal.changes == 1, "Одно воздействие не дошло до каждой детали ровно один раз.")
		body.adjustAllOrganLoss(9, 5)
		TEST_ASSERT(filter.damage == 3 && legs.damage == 5 && crystal.stress == 5, "Массовый урон не учёл предел запроса или органа.")
		body.adjustAllOrganLoss(-1, 2)
		TEST_ASSERT(filter.damage == 3 && legs.damage == 5, "Уже превышенный предел изменил повреждение органа.")
		body.adjustAllOrganLoss(10)
		TEST_ASSERT(filter.damage == 3 && legs.damage == 7, "Первый орган задал максимум остальным.")
		body.adjustAllOrganLoss(-1)
		TEST_ASSERT(filter.damage == 2 && legs.damage == 6, "Массовое лечение не дошло до органа или повторно обработало имплант.")
		var/changes = crystal.changes
		body.status_flags |= GODMODE
		body.adjustAllOrganLoss(1)
		body.status_flags &= ~GODMODE
		TEST_ASSERT(filter.damage == 2 && legs.damage == 6 && crystal.changes == changes, "Массовый урон обошёл защиту тела.")

/datum/unit_test/species_physiology/synthtissue/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/reagent/synthtissue/tissue = allocate(/datum/reagent/synthtissue)
	tissue.borrowed_health = 4
	tissue.on_mob_delete(body)
	TEST_ASSERT(body.getBruteLoss() > 0 && body.getToxLoss() > 0 && body.getCloneLoss() > 0, "При распаде синтетической ткани пропали прежние штрафы.")
	for(var/obj/item/organ/organ as anything in body.internal_organs)
		TEST_ASSERT_EQUAL(organ.damage, 0, "Распад синтетической ткани ввёл дополнительный штраф для [organ.type].")

/datum/unit_test/species_physiology/neural_nanites/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/component/nanites/nanites = body.AddComponent(/datum/component/nanites, 100)
	var/datum/nanite_program/brain_heal/basic = new
	var/datum/nanite_program/brain_heal_advanced/advanced = new
	TEST_ASSERT(nanites && nanites.add_program(null, basic) == COMPONENT_PROGRAM_INSTALLED && nanites.add_program(null, advanced) == COMPONENT_PROGRAM_INSTALLED, "Не удалось установить обе программы лечения мозга.")
	basic.on_process()
	advanced.on_process()
	TEST_ASSERT_EQUAL(nanites.nanite_volume, 100, "Наниты расходуются без повреждений и травм.")
	body.setOrganLoss(ORGAN_SLOT_BRAIN, 3)
	basic.on_process()
	TEST_ASSERT(body.getOrganLoss(ORGAN_SLOT_BRAIN) == 2 && nanites.nanite_volume == 98.5, "Изменились расход или лечение первой программы.")
	advanced.on_process()
	TEST_ASSERT(!body.getOrganLoss(ORGAN_SLOT_BRAIN) && nanites.nanite_volume == 95.5, "Изменились расход или лечение второй программы.")
	for(var/resilience in list(TRAUMA_RESILIENCE_BASIC, TRAUMA_RESILIENCE_SURGERY, TRAUMA_RESILIENCE_LOBOTOMY))
		for(var/datum/nanite_program/program as anything in list(basic, advanced))
			var/datum/brain_trauma/trauma = body.gain_trauma(/datum/brain_trauma/mild/stuttering, resilience)
			TEST_ASSERT_NOTNULL(trauma, "Не удалось создать травму устойчивости [resilience].")
			var/treatable = resilience <= (program == basic ? TRAUMA_RESILIENCE_BASIC : TRAUMA_RESILIENCE_SURGERY)
			TEST_ASSERT_EQUAL(!!program.check_conditions(), treatable, "Неверный допуск [program.type] к травме без числового урона.")
			var/volume_before = nanites.nanite_volume
			program.on_process()
			TEST_ASSERT_EQUAL(nanites.nanite_volume, volume_before - (treatable ? program.use_rate : 0), "Неверный расход [program.type] при травме без числового урона.")
			// Проверяем допуск и расход независимо от случайного лечения травмы.
			qdel(trauma)
	var/volume_after_traumas = nanites.nanite_volume
	basic.on_process()
	advanced.on_process()
	TEST_ASSERT_EQUAL(nanites.nanite_volume, volume_after_traumas, "Наниты расходуются после устранения повреждений и травм.")
	var/obj/item/test_memory_crystal/crystal = install_crystal(body)
	body.setOrganLoss(ORGAN_SLOT_BRAIN, 3)
	basic.on_process()
	advanced.on_process()
	TEST_ASSERT(crystal.stress == 1.5 && crystal.changes == 3 && nanites.nanite_volume == volume_after_traumas - 4.5, "Наниты обошли правило кристалла или дважды списали расход.")
	TEST_ASSERT_EQUAL(body.remove_consciousness_carrier(FALSE), crystal, "Не удалось снять кристалл.")
	allocated += crystal
	basic.on_process()
	advanced.on_process()
	TEST_ASSERT(crystal.changes == 3 && nanites.nanite_volume == volume_after_traumas - 4.5, "Наниты расходуются после извлечения предмета.")

/datum/unit_test/species_physiology/nanite_overflow/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/component/nanites/nanites = body.AddComponent(/datum/component/nanites, 100)
	var/datum/nanite_program/protocol/unsafe_storage/protocol = new
	TEST_ASSERT(nanites && nanites.add_program(null, protocol) == COMPONENT_PROGRAM_INSTALLED, "Не удалось установить S.L.O.P.")
	TEST_ASSERT(protocol.organ_damage_chance == 10 && protocol.sensory_damage_chance == 13, "Изменились шансы урона от переполнения.")
	// Делаем броски конкретного экземпляра гарантированными, не затрагивая остальные программы.
	protocol.organ_damage_chance = 100
	protocol.sensory_damage_chance = 100
	protocol.next_warning = world.time + 1 MINUTES
	nanites.nanite_volume = 750
	protocol.active_effect()
	TEST_ASSERT(body.getOrganLoss(ORGAN_SLOT_LIVER) == 0.6 && !body.getOrganLoss(ORGAN_SLOT_LUNGS) && !body.getOrganLoss(ORGAN_SLOT_STOMACH), "Нарушен первый порог переполнения.")
	nanites.nanite_volume = 1000
	protocol.active_effect()
	TEST_ASSERT(body.getOrganLoss(ORGAN_SLOT_LUNGS) == 0.75 && body.getOrganLoss(ORGAN_SLOT_STOMACH) == 0.75 && !body.getOrganLoss(ORGAN_SLOT_HEART) && !body.getOrganLoss(ORGAN_SLOT_BRAIN), "Нарушен второй порог переполнения.")
	nanites.nanite_volume = 1250
	protocol.active_effect()
	TEST_ASSERT(body.getOrganLoss(ORGAN_SLOT_BRAIN) == 0.75 && body.getOrganLoss(ORGAN_SLOT_HEART) == 0.75 && !body.getOrganLoss(ORGAN_SLOT_EYES) && !body.getOrganLoss(ORGAN_SLOT_EARS), "Нарушен третий порог переполнения.")
	nanites.nanite_volume++
	protocol.active_effect()
	TEST_ASSERT(body.getOrganLoss(ORGAN_SLOT_EYES) == 0.75 && body.getOrganLoss(ORGAN_SLOT_EARS) == 0.75 && !body.getOrganLoss(ORGAN_SLOT_TONGUE), "Нарушена избирательность урона органов чувств.")
	var/obj/item/test_memory_crystal/crystal = install_crystal(body)
	var/obj/item/organ/test_physiology_filter/filter = allocate(/obj/item/organ/test_physiology_filter)
	filter.nanite_overflow_stage = NANITE_OVERFLOW_CENTRAL
	filter.Insert(body)
	nanites.nanite_volume = 1000
	protocol.active_effect()
	TEST_ASSERT(filter.damage == 0.75 && !crystal.changes, "Собственный слот не получил урон или предмет пострадал до превышения порога.")
	nanites.nanite_volume++
	protocol.active_effect()
	TEST_ASSERT(filter.damage == 1.5 && crystal.stress == 0.375 && crystal.changes == 1, "Переполнение не учло правило носителя сознания.")
	body.status_flags |= GODMODE
	nanites.nanite_volume = 2000
	protocol.active_effect()
	body.status_flags &= ~GODMODE
	TEST_ASSERT(filter.damage == 1.5 && crystal.changes == 1 && !body.getToxLoss() && !body.getBruteLoss(), "Переполнение обошло защиту тела.")
	filter.Remove()
	allocated += crystal
	TEST_ASSERT_EQUAL(body.remove_consciousness_carrier(FALSE), crystal, "Не удалось снять предмет после переполнения.")
	TEST_ASSERT_NULL(body.comp_lookup?[COMSIG_CARBON_NANITE_OVERFLOW], "У пустой схемы остались подписчики S.L.O.P.")
	nanites.nanite_volume = 1251
	protocol.active_effect()
	TEST_ASSERT(filter.damage == 1.5 && crystal.changes == 1, "Снятые детали продолжают получать урон от S.L.O.P.")
	nanites.nanite_volume = 100

/datum/unit_test/species_physiology/crystal_damage/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/test_memory_crystal/crystal = install_crystal(body)
	TEST_ASSERT(istype(crystal) && crystal.connected, "Вид не подключил кристалл памяти.")
	TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_BRAIN), "Кристалл продублирован обычным мозгом.")
	TEST_ASSERT_EQUAL(body.get_brain_name(), "кристалл памяти", "Осмотр потерял название предмета.")
	TEST_ASSERT_EQUAL(body.get_anatomy_zone(ORGAN_SLOT_BRAIN), BODY_ZONE_L_ARM, "Потеряно место установки кристалла.")
	TEST_ASSERT(!body.supports_brain_operation(BRAIN_OP_REPAIR), "Предмету без робототехнического интерфейса доступен ремонт IPC.")
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 3)
	TEST_ASSERT_EQUAL(body.getOrganLoss(ORGAN_SLOT_BRAIN), 1.5, "Потеряна дробная часть урона или правило кристалла.")
	body.status_flags |= GODMODE
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 1)
	body.setOrganLoss(ORGAN_SLOT_BRAIN, TEST_CRYSTAL_LIMIT)
	body.status_flags &= ~GODMODE
	TEST_ASSERT_EQUAL(crystal.changes, 1, "Урон прошёл через защиту тела.")
	TEST_ASSERT_EQUAL(body.remove_consciousness_carrier(FALSE), crystal, "Не удалось отключить кристалл.")
	allocated += crystal
	TEST_ASSERT_NULL(body.get_brain_name(), "Осмотр нашёл извлечённый предмет.")
	TEST_ASSERT_EQUAL(body.get_brain_name(include_missing = TRUE), "кристалл памяти", "Сканер потерял название отсутствующего предмета.")
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 1)
	TEST_ASSERT(!crystal.connected && crystal.changes == 1, "Снятый кристалл продолжает получать урон.")
	TEST_ASSERT(body.install_consciousness_carrier(crystal), "Повторная установка кристалла не удалась.")
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 4, 2)
	TEST_ASSERT_EQUAL(crystal.changes, 2, "После возврата предмета сигнал вызвал неверное число обработчиков.")
	TEST_ASSERT_EQUAL(crystal.stress, 2, "Предмет не получил предел урона.")
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, -1)
	TEST_ASSERT(crystal.stress == 1.5 && crystal.changes == 3, "При лечении не применено собственное правило кристалла.")
	body.setOrganLoss(ORGAN_SLOT_BRAIN, TEST_CRYSTAL_LIMIT)
	TEST_ASSERT(body.stat == DEAD && !body.can_be_revived(), "Отказ кристалла не применил собственный порог смерти.")
	body.setOrganLoss(ORGAN_SLOT_BRAIN, 0)
	TEST_ASSERT(body.can_be_revived(), "После ремонта кристалл остался неисправным.")
	body.set_species(/datum/species/human)
	body.setOrganLoss(ORGAN_SLOT_BRAIN, 4)
	TEST_ASSERT_EQUAL(body.get_brain_name(), "мозг", "Осмотр не вернул название обычного мозга.")
	TEST_ASSERT(body.supports_brain_operation(BRAIN_OP_SURGERY) && !body.supports_brain_operation(BRAIN_OP_REBOOT), "Обычному мозгу назначены неверные операции.")
	TEST_ASSERT_EQUAL(body.getOrganLoss(ORGAN_SLOT_BRAIN), 4, "Обычный мозг не получил урон после смены вида.")
	TEST_ASSERT(!QDELETED(crystal) && !crystal.connected && !crystal.stress, "Смена вида уничтожила пересаженный предмет или сохранила связь.")

/datum/unit_test/species_physiology/crystal_limb/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/test_memory_crystal/crystal = install_crystal(body)
	TEST_ASSERT(istype(crystal), "Нет кристалла для проверки отделения руки.")
	var/obj/item/bodypart/arm = body.get_bodypart(BODY_ZONE_L_ARM)
	crystal.locked = TRUE
	TEST_ASSERT_NULL(body.remove_consciousness_carrier(), "Кристалл не смог запретить извлечение.")
	TEST_ASSERT(body.stat != DEAD && body.can_be_revived(), "Отменённое извлечение разорвало связь.")
	arm.drop_limb()
	allocated += arm
	TEST_ASSERT_EQUAL(crystal.loc, arm, "При запрете переноса предмет не попал в отделённую руку.")
	TEST_ASSERT(body.stat == DEAD && !body.consciousness_carrier && !body.can_be_revived(), "Тело продолжило работать без руки с кристаллом.")
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 1)
	TEST_ASSERT_EQUAL(crystal.changes, 0, "Предмет в отделённой руке продолжает получать урон тела.")
	crystal.locked = FALSE
	arm.attach_limb(body)
	TEST_ASSERT(body.consciousness_carrier == crystal && body.can_be_revived(), "После возврата руки кристалл не подключился заново.")

/datum/unit_test/species_physiology/core/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/human/test_physiology)
	var/obj/item/organ/test_physiology_core/core = body.getorganslot(TEST_SLOT_CORE)
	TEST_ASSERT_NOTNULL(core, "Схема не установила ядро в собственный слот.")
	body.regenerate_organs()
	for(var/slot in list(ORGAN_SLOT_BRAIN, ORGAN_SLOT_HEART, ORGAN_SLOT_LUNGS, ORGAN_SLOT_LIVER, ORGAN_SLOT_STOMACH, ORGAN_SLOT_EYES, ORGAN_SLOT_EARS, ORGAN_SLOT_TONGUE, ORGAN_SLOT_APPENDIX))
		TEST_ASSERT_NULL(body.getorganslot(slot), "Лечение добавило отсутствующий в схеме орган [slot].")
	TEST_ASSERT(body.has_vital_organs(TRUE) && body.can_be_revived(), "Одного исправного ядра должно хватать для жизни.")
	TEST_ASSERT(!body.needs_heart() && !body.requires_heart_for_revival(), "Тело без сердца должно обходиться без него и при реанимации.")
	body.BiologicalLife(2, 4)
	for(var/function_signal in core.life_functions)
		TEST_ASSERT_EQUAL(core.calls[function_signal], 1, "Ядро не получило ровно один запрос [function_signal].")
	TEST_ASSERT_EQUAL(core.last_delta, 2, "Заменитель получил неверное время тика.")
	TEST_ASSERT_EQUAL(core.last_tick, 4, "Заменитель получил неверный номер тика.")
	body.set_species(/datum/species/human/test_physiology)
	TEST_ASSERT_EQUAL(body.getorganslot(TEST_SLOT_CORE), core, "Повторная установка вида заменила исправное ядро.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(QDELETED(core) && body.stat != DEAD, "Служебное снятие ядра должно оставить тело в живых.")
	TEST_ASSERT_NOTNULL(body.getorganslot(ORGAN_SLOT_BRAIN), "Человек не получил мозг обратно.")

// Проверяем поочерёдный отказ от человеческих слотов, без изменения игровых слаймов.
/datum/unit_test/species_physiology/core_transition/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/species/human/test_physiology/form = new
	var/list/roles = list(ORGAN_SLOT_LUNGS, ORGAN_SLOT_HEART, ORGAN_SLOT_LIVER, ORGAN_SLOT_STOMACH, ORGAN_SLOT_BRAIN)
	for(var/slot in roles)
		form.set_organ_socket(slot, new /datum/organ_socket/organ(body.dna.species.resolve_organ_type(slot)))
	body.set_species(form)
	var/obj/item/organ/test_physiology_core/core = body.getorganslot(TEST_SLOT_CORE)
	TEST_ASSERT_NOTNULL(core, "Переходная схема не получила ядро.")
	var/tick = 0
	for(var/slot in roles)
		var/obj/item/organ/previous = body.getorganslot(slot)
		TEST_ASSERT_NOTNULL(previous, "Слот [slot] исчез до своего этапа.")
		var/datum/species/human/test_physiology/next = new
		next.copy_properties_from(form)
		next.set_organ_socket(slot, null)
		body.set_species(next)
		form = next
		body.regenerate_organs()
		TEST_ASSERT(QDELETED(previous) && !body.getorganslot(slot), "После удаления роли [slot] остался или заново вырос штатный орган.")
		TEST_ASSERT(body.getorganslot(TEST_SLOT_CORE) == core && core.owner == body, "Переход через [slot] заменил само ядро.")
		body.BiologicalLife(2, ++tick)
		TEST_ASSERT(body.stat != DEAD && body.has_vital_organs(TRUE) && body.can_be_revived(), "Потеря роли [slot] остановила тело с исправным ядром.")
		for(var/function_signal in core.life_functions)
			TEST_ASSERT_EQUAL(core.calls[function_signal], tick, "После удаления роли [slot] функция [function_signal] была пропущена или исполнена дважды.")
	TEST_ASSERT_EQUAL(length(form.organ_slots()), 1, "В окончательной схеме остались лишние роли.")

/datum/unit_test/species_physiology/vital_failure/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/human/test_physiology)
	var/obj/item/organ/core = body.getorganslot(TEST_SLOT_CORE)
	core.setOrganDamage(core.maxHealth)
	TEST_ASSERT(!body.has_vital_organs(TRUE), "Отказавшее ядро продолжает поддерживать жизнь.")
	body.BiologicalLife(2, 1)
	TEST_ASSERT_EQUAL(body.stat, DEAD, "Смертельный отказ ядра пропущен.")
	TEST_ASSERT(!body.can_be_revived(), "Оживление прошло с отказавшим ядром.")
	core.setOrganDamage(0)
	TEST_ASSERT(body.has_vital_organs(TRUE), "Исправленное ядро не распознано.")
	qdel(core)
	body.regenerate_organs()
	TEST_ASSERT_NULL(body.getorganslot(TEST_SLOT_CORE), "Обычное лечение отрастило удалённое ядро.")
	TEST_ASSERT(!body.can_be_revived(), "Оживление прошло без ядра.")
	var/obj/item/organ/substitute = allocate(/obj/item/organ)
	substitute.slot = TEST_SLOT_CORE
	substitute.Insert(body)
	TEST_ASSERT(!body.has_vital_organs(TRUE), "Любой орган в слоте ядра ошибочно поддерживает жизнь.")

/datum/unit_test/species_physiology/override/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/human/test_physiology)
	var/datum/species/human/test_physiology/species = body.dna.species
	var/obj/item/organ/test_physiology_core/core = body.getorganslot(TEST_SLOT_CORE)
	RegisterSignal(body, COMSIG_LIVING_BIOLOGICAL_LIFE, PROC_REF(observe_tick))
	species.replace_biology = TRUE
	body.BiologicalLife(2, 1)
	TEST_ASSERT_EQUAL(species.biology_ticks, 1, "Вид не получил биологический тик.")
	TEST_ASSERT_EQUAL(species.normal_ticks, 0, "При полном перехвате отработал и spec_life.")
	TEST_ASSERT_EQUAL(length(core.calls), 0, "При полном перехвате запустилась обычная физиология.")
	TEST_ASSERT_EQUAL(observed_ticks, 1, "Внешний наблюдатель потерял тик или получил его дважды.")
	species.replace_biology = FALSE
	body.BiologicalLife(2, 2)
	TEST_ASSERT_EQUAL(species.normal_ticks, 1, "Штатная биология не возобновилась.")
	TEST_ASSERT_EQUAL(core.calls[COMSIG_CARBON_HEARTBEAT], 1, "Функции тела не возобновились.")
	TEST_ASSERT_EQUAL(observed_ticks, 2, "Обычный тик должен оповестить наблюдателя один раз.")
	body.death()
	TEST_ASSERT_EQUAL(species.deaths, 1, "Вид должен обработать смерть ровно один раз.")
	body.BiologicalLife(2, 3)
	TEST_ASSERT_EQUAL(species.biology_ticks, 2, "Мёртвое тело продолжило живой цикл вида.")

/datum/unit_test/species_physiology/body_signals/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/human/test_physiology)
	var/datum/species/human/test_physiology/previous = body.dna.species
	RegisterSignal(body, COMSIG_CARBON_POST_BIOLOGY, PROC_REF(observe_tick))
	body.BiologicalLife(2, 1)
	TEST_ASSERT(previous.normal_ticks == 1 && observed_ticks == 1, "Вид и независимый наблюдатель должны получить конец тика.")
	body.set_species(/datum/species/human/test_physiology)
	var/datum/species/human/test_physiology/current = body.dna.species
	for(var/signal in previous.body_signal_handlers + previous.life_functions)
		TEST_ASSERT(!previous.signal_procs?[body]?[signal] && current.signal_procs?[body]?[signal], "При повторном выборе вида нарушена подписка на [signal].")
	body.BiologicalLife(2, 2)
	body.death()
	TEST_ASSERT(previous.normal_ticks == 1 && !previous.deaths && previous.biology_ticks == 1, "Прежний вид продолжил получать события тела.")
	TEST_ASSERT(current.normal_ticks == 1 && current.deaths == 1 && observed_ticks == 2, "Смена вида нарушила работу оставшихся подписчиков.")

/datum/unit_test/species_physiology/interrupt_tick/proc/change_species(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/life_function/request)
	SIGNAL_HANDLER
	request.offer(src, PROC_REF(switch_body), "test_switch")

/datum/unit_test/species_physiology/interrupt_tick/proc/switch_body(mob/living/carbon/body, delta_time, times_fired, function_signal)
	UnregisterSignal(body, function_signal)
	body.set_species(/datum/species/human/test_physiology)
	return TRUE

/datum/unit_test/species_physiology/interrupt_tick/proc/delete_body(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/life_function/request)
	SIGNAL_HANDLER
	request.offer(src, PROC_REF(dispose_body), "test_delete")

/datum/unit_test/species_physiology/interrupt_tick/proc/dispose_body(mob/living/carbon/body)
	qdel(body)
	return TRUE

/datum/unit_test/species_physiology/interrupt_tick/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	RegisterSignal(body, COMSIG_LIVING_BIOLOGICAL_LIFE, PROC_REF(observe_tick))
	RegisterSignal(body, COMSIG_CARBON_METABOLISM, PROC_REF(replace_metabolism))
	RegisterSignal(body, COMSIG_CARBON_DIGESTION, PROC_REF(change_species))
	TEST_ASSERT(!body.BiologicalLife(2, 1), "Старый цикл продолжился после смены вида в обработчике.")
	var/datum/species/human/test_physiology/species = body.dna.species
	TEST_ASSERT(istype(species) && !species.normal_ticks && replaced_ticks == 1 && observed_ticks == 1, "Смена вида оборвала оповещение или запустила новый вид в старом тике.")
	TEST_ASSERT(!length(body.life_request?.offers) && !body.life_request?.collecting, "После прерывания остались открытый запрос или исполнители.")
	UnregisterSignal(body, COMSIG_CARBON_METABOLISM)
	body.BiologicalLife(2, 2)
	var/obj/item/organ/test_physiology_core/core = body.getorganslot(TEST_SLOT_CORE)
	TEST_ASSERT(core.calls[COMSIG_CARBON_METABOLISM] == 1 && core.calls[COMSIG_CARBON_DIGESTION] == 1 && observed_ticks == 2, "Следующий тик не восстановил обе функции.")
	RegisterSignal(body, COMSIG_CARBON_BIOLOGY, PROC_REF(delete_body))
	TEST_ASSERT(!body.BiologicalLife(2, 3) && QDELETED(body), "Удаление тела не завершило биологический тик.")

/datum/unit_test/species_physiology/unplug/proc/remove_filter(mob/living/carbon/body)
	SIGNAL_HANDLER
	var/obj/item/organ/filter = body.getorganslot(TEST_SLOT_FILTER)
	filter.Remove(TRUE)

/datum/unit_test/species_physiology/unplug/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	var/obj/item/organ/test_physiology_filter/filter = allocate(/obj/item/organ/test_physiology_filter)
	RegisterSignal(body, COMSIG_CARBON_METABOLISM, PROC_REF(remove_filter))
	filter.Insert(body)
	TEST_ASSERT(!filter.Insert(other) && filter.owner == body && !other.getorganslot(TEST_SLOT_FILTER), "Один орган подключился сразу к двум телам.")
	TEST_ASSERT(!body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 2, 1) && !filter.calls, "Снятый во время сигнала орган выполнил функцию.")
	UnregisterSignal(body, COMSIG_CARBON_METABOLISM)
	TEST_ASSERT(!filter.signal_procs?[body]?[COMSIG_CARBON_DAMAGE_ALL_ORGANS] && !filter.signal_procs?[body]?[COMSIG_CARBON_METABOLISM], "После снятия остались подписки на прежнее тело.")
	filter.Insert(other)
	body.adjustAllOrganLoss(1)
	TEST_ASSERT_EQUAL(filter.damage, 0, "Урон прежнего тела дошёл до извлечённого органа.")
	filter.organ_flags |= ORGAN_SYNTHETIC_EMP
	RegisterSignal(other, COMSIG_CARBON_METABOLISM, PROC_REF(replace_metabolism))
	other.dispatch_life_function(COMSIG_CARBON_METABOLISM, 2, 2)
	TEST_ASSERT(!filter.calls && replaced_ticks == 1, "ЭМИ не освободило функцию для второго обработчика.")
	filter.organ_flags &= ~ORGAN_SYNTHETIC_EMP
	filter.powered = FALSE
	other.dispatch_life_function(COMSIG_CARBON_METABOLISM, 2, 3)
	TEST_ASSERT(!filter.calls && replaced_ticks == 2, "Обесточенный орган занял функцию до проверки готовности.")
	filter.powered = TRUE
	UnregisterSignal(other, COMSIG_CARBON_METABOLISM)
	other.dispatch_life_function(COMSIG_CARBON_METABOLISM, 2, 4)
	TEST_ASSERT(filter.calls == 1 && !other.life_request.collecting && !length(other.life_request.offers), "После ЭМИ функция не восстановилась или осталась доступна вне сигнала.")

/datum/unit_test/species_physiology/emp_heal/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	brain.brain_death = TRUE
	body.fully_heal()
	TEST_ASSERT(!brain.brain_death, "Полное лечение пропустило отказ мозга без числового урона.")
	var/obj/item/test_memory_crystal/crystal = install_crystal(body)
	var/obj/item/organ/test_physiology_filter/filter = allocate(/obj/item/organ/test_physiology_filter)
	filter.Insert(body)
	body.AddElement(/datum/element/empprotection, EMP_PROTECT_CONTENTS)
	body.emp_act(1)
	TEST_ASSERT(!filter.emp_hits && !filter.emp_recovery_timer, "Импульс дошёл до защищённого органа.")
	body.RemoveElement(/datum/element/empprotection, EMP_PROTECT_CONTENTS)
	body.emp_act(1)
	TEST_ASSERT(filter.emp_hits == 1 && filter.emp_recovery_timer, "Орган должен получить один импульс и запланировать восстановление.")
	filter.forceMove(body)
	body.emp_act(1)
	TEST_ASSERT(filter.emp_hits == 2 && filter.emp_recovery_timer, "Установленный орган в contents получил один импульс дважды.")
	filter.moveToNullspace()
	body.adjustAllOrganLoss(2)
	var/changes = crystal.changes
	body.fully_heal()
	TEST_ASSERT(!filter.emp_recovery_timer && !(filter.organ_flags & ORGAN_SYNTHETIC_EMP), "После лечения остался отложенный эффект ЭМИ.")
	TEST_ASSERT(!filter.damage && !crystal.stress && crystal.changes == changes + 1, "Полное лечение пропустило орган или повторно обработало носитель.")
	filter.Remove(TRUE)
	filter.setOrganDamage(3)
	body.emp_act(1)
	body.fully_heal()
	TEST_ASSERT(filter.damage == 3 && filter.emp_hits == 2, "Снятый орган получил лечение или ЭМИ прежнего владельца.")
	for(var/signal in filter.organ_signal_handlers)
		TEST_ASSERT(!filter.signal_procs?[body]?[signal], "Осталась подписка снятого органа на [signal].")

/datum/unit_test/species_physiology/stomach/proc/change_during_digestion(mob/living/carbon/body, obj/item/organ/stomach/stomach)
	SIGNAL_HANDLER
	UnregisterSignal(body, COMSIG_CARBON_STOMACH_DIGESTION)
	body.set_species(/datum/species/human/test_physiology)

/datum/unit_test/species_physiology/stomach/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	RegisterSignal(body, COMSIG_CARBON_STOMACH_DIGESTION, PROC_REF(observe_tick))
	var/tick = body.life_periodic_phase
	body.BiologicalLife(2, tick)
	TEST_ASSERT_EQUAL(observed_ticks, 1, "Штатный желудок не запросил пищеварение ровно один раз.")
	RegisterSignal(body, COMSIG_CARBON_DIGESTION, PROC_REF(replace_metabolism))
	body.BiologicalLife(2, tick + 2)
	TEST_ASSERT(replaced_ticks == 1 && observed_ticks == 1, "При замене питания желудок запустил вторую обработку.")
	UnregisterSignal(body, COMSIG_CARBON_DIGESTION)
	body.BiologicalLife(2, tick + 4)
	TEST_ASSERT_EQUAL(observed_ticks, 2, "После снятия заменителя штатное пищеварение не возобновилось.")

	UnregisterSignal(body, COMSIG_CARBON_STOMACH_DIGESTION)
	RegisterSignal(body, COMSIG_CARBON_STOMACH_DIGESTION, PROC_REF(change_during_digestion))
	RegisterSignal(body, COMSIG_LIVING_BIOLOGICAL_LIFE, PROC_REF(observe_tick))
	TEST_ASSERT(!body.BiologicalLife(2, tick + 6), "Старый тик продолжился после смены вида в желудке.")
	var/datum/species/human/test_physiology/current = body.dna.species
	var/obj/item/organ/test_physiology_core/core = body.getorganslot(TEST_SLOT_CORE)
	TEST_ASSERT(istype(current) && core && !length(core.calls) && observed_ticks == 3, "Новый вид получил часть старого тика или потеряно оповещение.")
	body.BiologicalLife(2, tick + 8)
	TEST_ASSERT(current.normal_ticks == 1 && observed_ticks == 4, "После смены вида не возобновился штатный тик.")

/datum/unit_test/species_physiology/one_metabolism/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/test_physiology_filter/filter = allocate(/obj/item/organ/test_physiology_filter)
	filter.Insert(body)
	body.reagents.add_reagent(/datum/reagent/toxin/amatoxin, 1)
	var/tick = body.life_periodic_phase
	body.BiologicalLife(2, tick)
	TEST_ASSERT_EQUAL(body.reagents.get_reagent_amount(/datum/reagent/toxin/amatoxin), 1, "Штатная печень повторно обработала реагенты после замены.")
	var/obj/item/organ/liver/wendigo/liver = allocate(/obj/item/organ/liver/wendigo)
	liver.Insert(body, drop_if_replaced = FALSE)
	body.BiologicalLife(2, tick + 2)
	TEST_ASSERT_EQUAL(body.reagents.get_reagent_amount(/datum/reagent/toxin/amatoxin), 1, "Печень вендиго обошла перехват обмена веществ.")
	filter.Remove()
	body.BiologicalLife(2, tick + 4)
	TEST_ASSERT(!body.reagents.has_reagent(/datum/reagent/toxin/amatoxin), "После снятия фильтра собственная фильтрация печени не возобновилась.")

/datum/unit_test/species_physiology/passive_life_function/proc/remove_during_check(mob/living/carbon/body)
	SIGNAL_HANDLER
	var/obj/item/organ/filter = body.getorganslot(TEST_SLOT_FILTER)
	filter.Remove(TRUE)

/datum/unit_test/species_physiology/passive_life_function/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	TEST_ASSERT_EQUAL(body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 0, 0, LIFE_FUNCTION_CHECK), FALSE, "Проверка нашла несуществующего заменителя обмена веществ.")
	var/obj/item/organ/test_physiology_filter/filter = allocate(/obj/item/organ/test_physiology_filter)
	filter.Insert(body)
	TEST_ASSERT(body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 0, 0, LIFE_FUNCTION_CHECK) && !filter.calls, "Проверка не нашла работающий орган или запустила обмен веществ.")
	filter.powered = FALSE
	TEST_ASSERT_EQUAL(body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 0, 0, LIFE_FUNCTION_CHECK), FALSE, "Обесточенный орган прошёл пассивную проверку.")
	filter.powered = TRUE
	filter.organ_flags |= ORGAN_FAILING
	TEST_ASSERT_EQUAL(body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 0, 0, LIFE_FUNCTION_CHECK), FALSE, "Отказавший орган прошёл пассивную проверку.")
	filter.organ_flags &= ~ORGAN_FAILING
	filter.organ_flags |= ORGAN_SYNTHETIC_EMP
	TEST_ASSERT_EQUAL(body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 0, 0, LIFE_FUNCTION_CHECK), FALSE, "Поражённый ЭМИ орган прошёл пассивную проверку.")
	filter.organ_flags &= ~ORGAN_SYNTHETIC_EMP
	RegisterSignal(body, COMSIG_CARBON_METABOLISM, PROC_REF(remove_during_check))
	TEST_ASSERT_EQUAL(body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 0, 0, LIFE_FUNCTION_CHECK), FALSE, "Извлечённый во время проверки орган остался доступен.")
	UnregisterSignal(body, COMSIG_CARBON_METABOLISM)
	filter.Insert(body)
	body.death()
	TEST_ASSERT_EQUAL(body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 0, 0, LIFE_FUNCTION_CHECK), FALSE, "Проверка разрешила функцию мёртвому телу без специального флага.")
	TEST_ASSERT(body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 0, 0, LIFE_FUNCTION_CHECK | LIFE_FUNCTION_ALLOW_DEAD) && !filter.calls, "Явная проверка мёртвого тела не нашла орган или выполнила функцию.")
	TEST_ASSERT(!body.life_request.collecting && !length(body.life_request.offers), "Пассивная проверка оставила открытый запрос или ссылки на органы.")

/datum/unit_test/species_physiology/crystal_shard_metabolism/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	TEST_ASSERT(crystal_shard_can_metabolize_reagents(body), "Обычная печень потеряла обработку дозы осколка.")
	qdel(body.getorganslot(ORGAN_SLOT_LIVER))
	TEST_ASSERT(crystal_shard_can_metabolize_reagents(body), "Потеря штатной печени обошла обычный путь печёночной недостаточности.")
	var/original_tox = body.getToxLoss()
	var/datum/biological_tick/tick = new(body)
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_LIVER_FAILURE, 2, 1, tick)
	qdel(tick)
	TEST_ASSERT(body.getToxLoss() > original_tox, "Тело со штатным слотом печени перестало получать последствия её потери.")

	var/mob/living/carbon/human/skeleton = allocate(/mob/living/carbon/human)
	skeleton.set_species(/datum/species/skeleton)
	skeleton.reagents.add_reagent(/datum/reagent/proto_nitrate, 1)
	var/original_radiation = skeleton.radiation
	TEST_ASSERT(crystal_shard_can_metabolize_reagents(skeleton), "Работающий костный мозг не получил обычную дозу осколка.")
	crystal_shard_inject(skeleton, /datum/reagent/proto_nitrate, 1)
	TEST_ASSERT(skeleton.radiation == original_radiation && skeleton.reagents.get_reagent_amount(/datum/reagent/proto_nitrate) == 2, "Проверка костного мозга выполнила обмен веществ или применила мгновенную дозу.")
	var/obj/item/organ/brain/bone_marrow/marrow = skeleton.getorganslot(ORGAN_SLOT_BRAIN)
	allocated += marrow
	marrow.Remove(TRUE)
	TEST_ASSERT(!crystal_shard_can_metabolize_reagents(skeleton), "Извлечённый костный мозг оставил неработающий путь метаболизма.")
	crystal_shard_inject(skeleton, /datum/reagent/proto_nitrate, 1)
	TEST_ASSERT_EQUAL(skeleton.radiation, original_radiation + 100, "Тело без печени и костного мозга не получило мгновенный эффект.")

	var/mob/living/carbon/human/clockwork = allocate(/mob/living/carbon/human)
	clockwork.set_species(/datum/species/golem/clockwork/no_scrap)
	TEST_ASSERT(!crystal_shard_can_metabolize_reagents(clockwork), "Механическая схема без печени получила неисполняемую очередь реагентов.")
	var/mob/living/carbon/alien/alien = allocate(/mob/living/carbon/alien)
	TEST_ASSERT(!crystal_shard_can_metabolize_reagents(alien), "Ксеноморф без ДНК и печени ошибочно получил обычный метаболизм.")
	var/mob/living/simple_animal/animal = allocate(/mob/living/simple_animal)
	TEST_ASSERT(!crystal_shard_can_metabolize_reagents(animal), "Простое животное ошибочно получило углеродный путь метаболизма.")

/datum/unit_test/species_physiology/crystal_shard_transplant/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/golem/clockwork/no_scrap)
	TEST_ASSERT_NULL(body.dna.species.resolve_organ_socket(ORGAN_SLOT_LIVER), "У контрольного голема появился штатный сокет печени.")
	var/obj/item/organ/liver/liver = allocate(/obj/item/organ/liver)
	TEST_ASSERT(liver.Insert(body), "Не удалось пересадить печень в тело без штатного сокета.")
	TEST_ASSERT(!body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 0, 0, LIFE_FUNCTION_CHECK), "Контрольный голем получил альтернативного исполнителя метаболизма.")
	TEST_ASSERT(crystal_shard_can_metabolize_reagents(body), "Работающий трансплантат вне штатной схемы не получил обычную дозу осколка.")
	var/original_radiation = body.radiation
	crystal_shard_inject(body, /datum/reagent/proto_nitrate, 5)
	var/datum/reagent/dose = body.reagents.has_reagent(/datum/reagent/proto_nitrate)
	TEST_ASSERT(dose && dose.volume == 5 && !dose.current_cycle && body.radiation == original_radiation, "Проверка пересаженной печени обработала дозу до биологического тика.")
	var/tick = body.life_periodic_phase
	body.BiologicalLife(2, tick)
	TEST_ASSERT(dose.current_cycle == 1 && dose.volume > 0 && dose.volume < 5, "Пересаженная печень не обработала дозу ровно один раз в полном биологическом тике.")
	var/remaining_volume = dose.volume
	liver.organ_flags |= ORGAN_FAILING
	TEST_ASSERT(!crystal_shard_can_metabolize_reagents(body), "Отказавший трансплантат вне штатной схемы оставил недействующий путь метаболизма.")
	body.BiologicalLife(2, tick + 2)
	TEST_ASSERT(dose.current_cycle == 1 && dose.volume == remaining_volume, "Отказавшая печень или отсутствие штатного сокета запустили обработку дозы.")
	liver.Remove()
	TEST_ASSERT(!crystal_shard_can_metabolize_reagents(body), "Извлечённый трансплантат остался источником метаболизма.")
	body.BiologicalLife(2, tick + 4)
	TEST_ASSERT(dose.current_cycle == 1 && dose.volume == remaining_volume, "После извлечения печени осталась обработка реагентов прежним органом.")

/datum/unit_test/species_physiology/crystal_shard_immunity/Run()
	for(var/species_type in list(/datum/species/human, /datum/species/skeleton))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(species_type)
		var/obj/item/organ/brain/bone_marrow/marrow = body.getorganslot(ORGAN_SLOT_BRAIN)
		if(istype(marrow))
			marrow.organ_flags |= ORGAN_FAILING
		var/original_radiation = body.radiation
		ADD_TRAIT(body, TRAIT_NOMETABOLISM, TRAIT_SOURCE_UNIT_TESTS)
		crystal_shard_inject(body, /datum/reagent/proto_nitrate, 1)
		body.reagents.metabolize(body, 2, 1)
		TEST_ASSERT(body.radiation == original_radiation && body.reagents.get_reagent_amount(/datum/reagent/proto_nitrate) == 1, "Осколок обошёл запрет метаболизма мгновенным эффектом у [species_type].")
		REMOVE_TRAIT(body, TRAIT_NOMETABOLISM, TRAIT_SOURCE_UNIT_TESTS)
	var/mob/living/carbon/human/synthetic = allocate(/mob/living/carbon/human)
	synthetic.set_species(/datum/species/ipc)
	var/original_radiation = synthetic.radiation
	crystal_shard_inject(synthetic, /datum/reagent/proto_nitrate, 1)
	TEST_ASSERT(synthetic.radiation == original_radiation && !synthetic.reagents.has_reagent(/datum/reagent/proto_nitrate), "Осколок обошёл иммунитет роботизированного организма.")

/datum/unit_test/species_physiology/transplant/Run()
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	var/datum/species/human/species = new
	species.organ_layout = list(BODY_ZONE_CHEST = list(TEST_SLOT_FILTER = new /datum/organ_socket/organ(/obj/item/organ/test_physiology_filter)))
	donor.set_species(species)
	qdel(donor.getorganslot(TEST_SLOT_FILTER))
	TEST_ASSERT(donor.regenerate_organs(only_one = TRUE), "Восстановление не нашло нестандартный слот.")
	var/obj/item/organ/test_physiology_filter/filter = donor.getorganslot(TEST_SLOT_FILTER)
	TEST_ASSERT_NOTNULL(filter, "Нежизненно важный фильтр не восстановился.")
	filter.Remove()
	filter.Insert(recipient)
	donor.set_species(/datum/species/human)
	donor.BiologicalLife(2, 1)
	TEST_ASSERT_EQUAL(filter.calls, 0, "Старый владелец всё ещё активирует фильтр.")
	qdel(recipient.getorganslot(ORGAN_SLOT_LIVER))
	var/original_tox = recipient.getToxLoss()
	recipient.BiologicalLife(2, 1)
	TEST_ASSERT_EQUAL(filter.calls, 1, "Пересаженный орган не взял на себя обмен веществ.")
	TEST_ASSERT_EQUAL(recipient.getToxLoss(), original_tox, "Работающий заменитель не отменил печёночную недостаточность.")
	RegisterSignal(recipient, COMSIG_CARBON_METABOLISM, PROC_REF(replace_metabolism))
	recipient.BiologicalLife(2, 2)
	TEST_ASSERT_EQUAL(filter.calls + replaced_ticks, 2, "Два обработчика выполнили одну функцию за тик.")
	filter.setOrganDamage(filter.maxHealth)
	var/before_failure = replaced_ticks
	recipient.BiologicalLife(2, 3)
	TEST_ASSERT_EQUAL(replaced_ticks, before_failure + 1, "Система вне органа не подхватила функцию отказавшего фильтра.")
	UnregisterSignal(recipient, COMSIG_CARBON_METABOLISM)
	recipient.BiologicalLife(2, 4)
	TEST_ASSERT(recipient.getToxLoss() > original_tox, "Без действующего заменителя не вернулся штраф за отсутствие печени.")

/datum/unit_test/species_physiology/priority/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/species/human/test_physiology/species = new
	species.life_functions = list(COMSIG_CARBON_METABOLISM = TYPE_PROC_REF(/datum/species/human/test_physiology, replace_tick))
	body.set_species(species)
	var/obj/item/organ/test_physiology_core/core = body.getorganslot(TEST_SLOT_CORE)
	var/obj/item/organ/test_physiology_filter/filter = allocate(/obj/item/organ/test_physiology_filter)
	filter.Insert(body)
	RegisterSignal(body, COMSIG_CARBON_METABOLISM, PROC_REF(replace_metabolism))
	species.replace_biology = TRUE
	body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 2, 1)
	TEST_ASSERT(species.biology_ticks == 1 && !length(core.calls) && !filter.calls && !replaced_ticks, "Готовая замена вида не получила приоритет.")
	species.replace_biology = FALSE
	body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 2, 2)
	core.Remove(TRUE)
	core.Insert(body, TRUE)
	body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 2, 3)
	TEST_ASSERT(core.calls[COMSIG_CARBON_METABOLISM] == 2 && !filter.calls && !replaced_ticks, "Выбор между органами зависит от порядка подключения.")
	core.organ_flags |= ORGAN_SYNTHETIC_EMP
	body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 2, 4)
	TEST_ASSERT(filter.calls == 1 && !replaced_ticks, "Второй установленный орган уступил резерву.")
	filter.powered = FALSE
	body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 2, 5)
	TEST_ASSERT(replaced_ticks == 1 && !length(body.life_request.offers), "При отказе обоих органов не сработал резерв или сохранились ссылки.")

// Расширения тестового вида и его ядра не требуют новых полей на теле или в анализаторе.
/datum/species/human/test_physiology/read_medical_scan(mob/living/carbon/body, datum/medical_scan/scan)
	. = ..()
	scan.add_section("Контрольный контур", span_info("Вид подключён."))

/obj/item/organ/test_physiology_core/scan_notes(datum/medical_scan/scan)
	if(scan.advanced)
		return span_info("Активность контрольного ядра.")

/datum/unit_test/species_physiology/medical_scan/Run()
	var/mob/living/carbon/human/doctor = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	patient.set_species(/datum/species/human/test_physiology)
	var/obj/item/organ/core = patient.getorganslot(TEST_SLOT_CORE)
	TEST_ASSERT_NOTNULL(core, "Нет тестового ядра для диагностики.")
	var/list/basic = medical_scan_results(doctor, patient)
	TEST_ASSERT(basic && basic["species"] == patient.dna.species.name && islist(basic["damageLevels"]), "Потеряны общие показания или диагностические данные вида.")
	TEST_ASSERT(findtext(basic["report"], "Вид подключён.") && !findtext(basic["report"], "Активность контрольного ядра."), "Обычный режим потерял раздел вида или раскрыл подробную диагностику.")
	TEST_ASSERT(!length(basic["missingOrgans"]) && !basic["reagents"], "Пустые человеческие роли и химия попали в обычный снимок.")
	var/list/detailed = medical_scan_results(doctor, patient, TRUE, TRUE)
	TEST_ASSERT(findtext(detailed["report"], "Активность контрольного ядра.") && length(detailed["organs"]) && islist(detailed["reagents"]), "Подробный отчёт не объединил вклад органа, тела и химии.")
	var/list/chemical = chemical_scan_results(patient, doctor)
	var/list/wounds = wound_scan_results(doctor, patient)
	TEST_ASSERT(chemical["chemicalOnly"] && !chemical["organs"] && wounds["woundOnly"] && !wounds["hasWounds"] && !wounds["reagents"], "Отдельные режимы получили лишние сведения.")
	core.setOrganDamage(5)
	detailed = medical_scan_results(doctor, patient, TRUE)
	var/list/organs = detailed["organs"]
	TEST_ASSERT_EQUAL(length(organs), 1, "Повреждённое ядро должно давать одну строку.")
	var/list/entry = organs[1]
	TEST_ASSERT(isnum(entry["damage"]) && findtext(entry["status"], "Активность контрольного ядра."), "Из таблицы пропали числовой урон или описание органа.")
	RegisterSignal(patient, COMSIG_LIVING_MEDICAL_SCAN, PROC_REF(extract_during_scan))
	allocated += core
	TEST_ASSERT_NULL(medical_scan_results(doctor, patient, TRUE), "Сканер выдал снимок из двух несовместимых состояний тела.")
	UnregisterSignal(patient, COMSIG_LIVING_MEDICAL_SCAN)
	detailed = medical_scan_results(doctor, patient, TRUE)
	TEST_ASSERT(length(detailed["missingOrgans"]) == 1 && !findtext(detailed["report"], "Активность контрольного ядра."), "Снятый орган остался в отчёте или вид забыл о пустой роли.")
	TEST_ASSERT(core.Insert(patient, TRUE), "Возврат тестового ядра не удался.")
	RegisterSignal(patient, COMSIG_LIVING_MEDICAL_SCAN, PROC_REF(block_scan))
	TEST_ASSERT(!medical_scan_results(doctor, patient, TRUE) && !chemical_scan_results(patient) && !wound_scan_results(doctor, patient) && !request_medical_scan(doctor, patient, MEDICAL_SCAN_BRIEF), "Запрет не остановил один из режимов сканирования.")
	UnregisterSignal(patient, COMSIG_LIVING_MEDICAL_SCAN)
	TEST_ASSERT(patient.set_species(/datum/species/human), "Не удалось вернуть человеческий вид.")
	detailed = medical_scan_results(doctor, patient, TRUE)
	TEST_ASSERT(detailed && !findtext(detailed["report"], "Вид подключён.") && core.owner == patient && findtext(detailed["report"], "Активность контрольного ядра."), "Сканер сохранил прошлый вид или потерял показания пересаженного ядра.")
	TEST_ASSERT(core.Remove(TRUE), "Не удалось извлечь сохранённый трансплантат.")
	detailed = medical_scan_results(doctor, patient, TRUE)
	TEST_ASSERT(detailed && !findtext(detailed["report"], "Вид подключён.") && !findtext(detailed["report"], "Активность контрольного ядра."), "Сканер сохранил показания снятого трансплантата.")

/datum/unit_test/species_physiology/scan_sources
	var/read_count = 0

/datum/unit_test/species_physiology/scan_sources/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.setOrganLoss(ORGAN_SLOT_BRAIN, 4.5)
	var/list/snapshot = request_medical_scan(body, body, MEDICAL_SCAN_BRIEF)
	TEST_ASSERT_EQUAL(snapshot["brainDamage"], 4.5, "Трикодер не получил точное повреждение мозга.")
	TEST_ASSERT(!snapshot["organs"] && !snapshot["diagnosis"] && !snapshot["reagents"], "Краткий режим раскрыл подробный отчёт.")
	TEST_ASSERT_NULL(request_medical_scan(body, body, MEDICAL_SCAN_BRIEF | MEDICAL_SCAN_HEALTH), "Сканер принял несовместимые режимы.")
	var/obj/item/test_memory_crystal/crystal = install_crystal(body)
	crystal.stress = 2.75
	snapshot = request_medical_scan(body, body, MEDICAL_SCAN_BRIEF)
	TEST_ASSERT_EQUAL(snapshot["brainDamage"], crystal.stress, "Носитель в руке не сообщил своё повреждение.")
	TEST_ASSERT_EQUAL(body.remove_consciousness_carrier(FALSE), crystal, "Не удалось снять кристалл между измерениями.")
	allocated += crystal
	snapshot = request_medical_scan(body, body, MEDICAL_SCAN_BRIEF)
	TEST_ASSERT_NULL(snapshot["brainDamage"], "После снятия кристалла трикодер сообщил вымышленные показатели.")
	var/mob/living/carbon/human/subject = allocate(/mob/living/carbon/human)
	var/datum/component/nanites/swarm = subject.AddComponent(/datum/component/nanites, 100)
	snapshot = medical_scan_results(body, subject)
	TEST_ASSERT(findtext(snapshot["report"], "Обнаружены наниты"), "Сканер потерял видимый рой.")
	swarm.stealth = TRUE
	snapshot = medical_scan_results(body, subject, TRUE)
	TEST_ASSERT(!findtext(snapshot["report"], "Обнаружены наниты"), "Расширенный режим выдал скрытые наниты.")
	var/datum/reagents/saved_reagents = subject.reagents
	subject.reagents = null
	snapshot = chemical_scan_results(subject, body)
	subject.reagents = saved_reagents
	TEST_ASSERT(islist(snapshot["reagents"]) && !length(snapshot["reagents"]) && islist(snapshot["addictions"]), "Тело без реагентов не вернуло пустой химический отчёт.")
	RegisterSignal(subject, COMSIG_LIVING_MEDICAL_SCAN, PROC_REF(offer_twice))
	TEST_ASSERT_NULL(medical_scan_results(body, subject), "Удалённый запрос вернул частичный снимок.")
	TEST_ASSERT_EQUAL(read_count, 1, "Один источник получил несколько вызовов за опрос.")
	UnregisterSignal(subject, COMSIG_LIVING_MEDICAL_SCAN)
	var/mob/living/carbon/alien/humanoid/hunter/alien = allocate(/mob/living/carbon/alien/humanoid/hunter)
	snapshot = medical_scan_results(body, alien)
	TEST_ASSERT(!length(snapshot["missingOrgans"]), "У ксеноморфа обнаружены отсутствующие человеческие органы.")
	var/obj/item/organ/eyes/eyes = alien.getorganslot(ORGAN_SLOT_EYES)
	allocated += eyes
	eyes.Remove(TRUE)
	snapshot = medical_scan_results(body, alien)
	TEST_ASSERT_EQUAL(length(snapshot["missingOrgans"]), 1, "Исходная схема ксеноморфа забыла об извлечённом органе.")

/datum/unit_test/species_physiology/scan_sources/proc/offer_twice(mob/living/body, datum/medical_scan/scan)
	SIGNAL_HANDLER
	scan.offer(src, PROC_REF(cancel_read))
	scan.offer(src, PROC_REF(cancel_read))

/datum/unit_test/species_physiology/scan_sources/proc/cancel_read(mob/living/body, datum/medical_scan/scan)
	read_count++
	qdel(scan)

/datum/unit_test/species_physiology/medical_scan/proc/extract_during_scan(mob/living/carbon/patient, datum/medical_scan/scan)
	SIGNAL_HANDLER
	var/obj/item/organ/core = patient.getorganslot(TEST_SLOT_CORE)
	core.Remove(TRUE)

/datum/unit_test/species_physiology/medical_scan/proc/block_scan(mob/living/patient, datum/medical_scan/scan)
	SIGNAL_HANDLER
	return COMPONENT_SCAN_BLOCKED

// Один физический узел заменяет печень и ненужный желудок, сохраняя реальный обмен веществ.
/datum/unit_test/species_physiology/chemical_processor
	abstract_type = /datum/unit_test/species_physiology/chemical_processor
	var/form_type
	var/processor_type = /obj/item/organ/liver/chemical_processor/synthetic

/datum/unit_test/species_physiology/chemical_processor/android
	form_type = /datum/species/android

/datum/unit_test/species_physiology/chemical_processor/synth
	form_type = /datum/species/synth

/datum/unit_test/species_physiology/chemical_processor/military
	form_type = /datum/species/synth/military

/datum/unit_test/species_physiology/chemical_processor/abductor
	form_type = /datum/species/abductor
	processor_type = /obj/item/organ/liver/chemical_processor

/datum/unit_test/species_physiology/chemical_processor/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(form_type)
	var/obj/item/organ/liver/chemical_processor/processor = body.getorganslot(ORGAN_SLOT_LIVER)
	TEST_ASSERT(processor?.type == processor_type, "У [form_type] отсутствует штатный химический узел.")
	TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_STOMACH) && !body.dna.species.resolve_organ_socket(ORGAN_SLOT_STOMACH), "У [form_type] остался человеческий желудок.")
	var/datum/preferences/prefs = allocate(/datum/preferences)
	prefs.pref_species = allocate(form_type)
	TEST_ASSERT(GLOB.body_modifications.organs[processor.type] && prefs.body_mod_organ_option(ORGAN_SLOT_LIVER, "stock"), "Узел [form_type] отсутствует в штатном выборе редактора.")
	TEST_ASSERT_NULL(prefs.body_mod_organ_option(ORGAN_SLOT_STOMACH, "stock"), "Редактор [form_type] предлагает отсутствующий желудок.")
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	if(form_type == /datum/species/android)
		var/datum/component/organ_socket/socket = body.get_organ_socket(ORGAN_SLOT_POWER_CELL)
		TEST_ASSERT(socket && !cell, "Android потерял разъём или получил незапрошенную стартовую батарею.")
		// У Android штатно пустой разъём; сохранность проверяем на установленной тестом ячейке.
		cell = allocate(/obj/item/stock_parts/cell/super)
		TEST_ASSERT(socket.install(cell), "Не удалось установить батарею для проверки сохранности при обслуживании химического узла.")
	body.set_species(form_type)
	body.regenerate_organs()
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_LIVER) == processor && body.get_anatomy_item(ORGAN_SLOT_POWER_CELL) == cell, "Повторная выдача [form_type] заменила узел или батарею.")
	TEST_ASSERT(body.stat != DEAD && body.has_vital_organs(require_functional = TRUE, life_tick = TRUE), "Штатный носитель [form_type] не допускает живой биологический цикл.")

	// System Cleaner разрешён органическим и роботизированным телам и не саморасходуется без печени.
	body.reagents.add_reagent(/datum/reagent/medicine/system_cleaner, 12)
	var/datum/reagent/medicine/system_cleaner/dose = body.reagents.has_reagent(/datum/reagent/medicine/system_cleaner)
	TEST_ASSERT(dose && !dose.self_consuming, "Не удалось подготовить несаморасходующееся лекарство.")
	var/nutrition_before = body.nutrition
	var/tick = body.life_periodic_phase
	body.set_disgust(10)
	body.throw_alert("disgust", /atom/movable/screen/alert/gross)
	var/volume_before = dose.volume
	body.BiologicalLife(2, tick)
	TEST_ASSERT(dose.current_cycle == 1 && dose.volume < volume_before, "Исправный узел [form_type] не исполнил реальный обмен лекарства ровно один раз.")
	TEST_ASSERT(body.disgust == 9.5 && !body.alerts["disgust"], "Исправный узел [form_type] не вывел загрязнение без человеческой тошноты.")
	TEST_ASSERT_EQUAL(body.nutrition, nutrition_before, "Химический узел [form_type] начал расходовать питание вместо прежнего источника существования.")
	processor.setOrganDamage(processor.maxHealth)
	volume_before = dose.volume
	var/cycles_before = dose.current_cycle
	var/disgust_before = body.disgust
	body.BiologicalLife(2, tick + 2)
	TEST_ASSERT(dose.current_cycle == cycles_before && dose.volume == volume_before && body.disgust == disgust_before, "Отказавший узел [form_type] продолжает усваивать лекарство или выводить загрязнение.")
	processor.fully_heal_organ()
	body.BiologicalLife(2, tick + 4)
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_LIVER) == processor && dose.current_cycle == cycles_before + 1 && body.disgust < disgust_before, "Ремонт [form_type] не вернул работу того же физического узла.")

	allocated += processor
	processor.setOrganDamage(5)
	TEST_ASSERT(processor.Remove(TRUE), "Не удалось извлечь химический узел [form_type].")
	volume_before = dose.volume
	cycles_before = dose.current_cycle
	disgust_before = body.disgust
	body.BiologicalLife(2, tick + 6)
	TEST_ASSERT(dose.current_cycle == cycles_before && dose.volume == volume_before && body.disgust == disgust_before, "После извлечения узла [form_type] осталась его обработка.")
	TEST_ASSERT(processor.Insert(body, TRUE) && processor.damage == 5, "Возврат узла [form_type] потерял физический предмет или бесплатно его вылечил.")
	processor.fully_heal_organ()
	body.BiologicalLife(2, tick + 8)
	TEST_ASSERT(dose.current_cycle == cycles_before + 1 && body.disgust < disgust_before, "Возвращённый узел [form_type] не возобновил обработку.")

	if(processor.organ_flags & ORGAN_SYNTHETIC)
		processor.setOrganDamage(5)
		body.BiologicalLife(2, tick + 10)
		TEST_ASSERT_EQUAL(processor.damage, 5, "Синтетический узел [form_type] самопроизвольно зажил как органическая печень.")
		processor.emp_act(1)
		TEST_ASSERT((processor.organ_flags & ORGAN_SYNTHETIC_EMP) && processor.emp_recovery_timer, "ЭМИ не отключил синтетический узел [form_type] через штатное восстановление.")
		volume_before = dose.volume
		cycles_before = dose.current_cycle
		disgust_before = body.disgust
		body.BiologicalLife(2, tick + 12)
		TEST_ASSERT(dose.current_cycle == cycles_before && dose.volume == volume_before && body.disgust == disgust_before, "Отключённый ЭМИ узел [form_type] продолжает обрабатывать вещества.")
		processor.fully_heal_organ()
		TEST_ASSERT(!processor.damage && !processor.emp_recovery_timer && !(processor.organ_flags & ORGAN_SYNTHETIC_EMP), "Ремонт узла [form_type] оставил повреждение, таймер или отключение ЭМИ.")
		body.BiologicalLife(2, tick + 14)
		TEST_ASSERT(dose.current_cycle == cycles_before + 1 && body.getorganslot(ORGAN_SLOT_LIVER) == processor, "Ремонт после ЭМИ [form_type] не вернул метаболизм того же узла.")
	TEST_ASSERT(body.get_anatomy_item(ORGAN_SLOT_POWER_CELL) == cell, "Обслуживание химического узла [form_type] заменило батарею.")

/datum/unit_test/species_physiology/chemical_processor_transplant/Run()
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	donor.set_species(/datum/species/android)
	var/obj/item/organ/liver/chemical_processor/processor = donor.getorganslot(ORGAN_SLOT_LIVER)
	allocated += processor
	TEST_ASSERT(processor.Remove(TRUE), "Не удалось извлечь донорский химический процессор.")
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	var/obj/item/organ/liver/native_liver = recipient.getorganslot(ORGAN_SLOT_LIVER)
	allocated += native_liver
	TEST_ASSERT(processor.Insert(recipient, TRUE), "Не удалось пересадить процессор человеку.")
	TEST_ASSERT(recipient.getorganslot(ORGAN_SLOT_STOMACH), "Пересадка процессора вытеснила желудок реципиента.")
	recipient.set_disgust(10)
	donor.BiologicalLife(2, donor.life_periodic_phase)
	TEST_ASSERT_EQUAL(recipient.disgust, 10, "Прежний владелец продолжает активировать пересаженный процессор.")
	recipient.reagents.add_reagent(/datum/reagent/medicine/bicaridine, 5)
	var/datum/reagent/medicine/bicaridine/dose = recipient.reagents.has_reagent(/datum/reagent/medicine/bicaridine)
	recipient.adjustBruteLoss(10)
	var/brute_before = recipient.getBruteLoss()
	recipient.BiologicalLife(2, recipient.life_periodic_phase)
	TEST_ASSERT(dose.current_cycle == 1 && recipient.getBruteLoss() < brute_before, "Донорский процессор не обеспечивает реальное лечение человеческого реципиента.")
	TEST_ASSERT_EQUAL(recipient.disgust, 9.5, "Пересаженный процессор повторно обработал отвращение вместе с желудком.")
	TEST_ASSERT(recipient.getorganslot(ORGAN_SLOT_LIVER) == processor && !processor.signal_procs?[donor]?[COMSIG_CARBON_ORGAN_LIFE], "Пересадка заменила процессор или сохранила живую подписку донора.")

#undef TEST_SLOT_CORE
#undef TEST_SLOT_FILTER
#undef TEST_CRYSTAL_LIMIT

/datum/unit_test/species_physiology/medical_scan/monitor/Run()
	var/mob/living/carbon/human/body = allocate_four_arm_body()
	var/obj/item/assembly/health/sensor = allocate(/obj/item/assembly/health, body)
	var/obj/item/assembly/health/second = allocate(/obj/item/assembly/health, body)
	var/list/lines = body.get_status_tab_items()
	var/count = 0
	for(var/entry as anything in lines)
		if(entry == "Здоровье: [body.health]")
			count++
	TEST_ASSERT_EQUAL(count, 1, "Два выключенных датчика не дали одну строку состояния.")
	var/obj/item/bodypart/upper = body.get_bodypart("upper_left")
	upper.receive_damage(10)
	var/list/display = request_medical_scan(null, body, MEDICAL_SCAN_MONITOR)
	TEST_ASSERT(display && !display["report"] && !display["patientRealName"], "Силуэт получил служебные поля полного осмотра.")
	TEST_ASSERT_EQUAL(display["zoneDamage"][BODY_ZONE_L_ARM], (upper.brute_dam + upper.burn_dam) / upper.max_damage, "На силуэте потерялось повреждение второй левой руки.")
	second.forceMove(get_turf(body))
	sensor.toggle_scan()
	sensor.process()
	TEST_ASSERT_EQUAL(sensor.health_scan, body.health, "Датчик сравнивает порог с процентом вместо абсолютного здоровья.")
	RegisterSignal(body, COMSIG_LIVING_MEDICAL_SCAN, PROC_REF(block_scan))
	sensor.process()
	TEST_ASSERT_NULL(sensor.health_scan, "Запрет сканирования оставил старые показания датчика.")
	TEST_ASSERT(sensor.scanning && !("Здоровье: [body.health]" in body.get_status_tab_items()) && !request_medical_scan(null, body, MEDICAL_SCAN_MONITOR), "Запрет не скрыл показания или вызвал ложную тревогу.")
	UnregisterSignal(body, COMSIG_LIVING_MEDICAL_SCAN)
	sensor.forceMove(get_turf(body))
	TEST_ASSERT(!("Здоровье: [body.health]" in body.get_status_tab_items()), "Унесённый датчик продолжает показывать здоровье.")
