/datum/unit_test/protean_folded_interfaces/Run()
	var/mob/living/carbon/human/protean/human = allocate(/mob/living/carbon/human/protean)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(human)
	var/obj/item/organ/brain/protean/brain = human.getorganslot(ORGAN_SLOT_BRAIN)
	TEST_ASSERT_NOTNULL(suit, "Protean получает собственный MOD")
	TEST_ASSERT(istype(brain), "Protean получает собственное ядро")
	brain.transform_delay = 0
	brain.transform_animation = 0
	brain.go_into_suit()
	for(var/attempt in 1 to 5)
		if(!brain.transform_user)
			break
		sleep(world.tick_lag)
	TEST_ASSERT_EQUAL(human.loc, suit, "Превращение перемещает Protean внутрь MOD")
	TEST_ASSERT(HAS_TRAIT(human, TRAIT_HANDS_BLOCKED), "Свёрнутая форма не получает доступ к физическим действиям")
	for(var/action_type in list(/datum/action/protean/ui, /datum/action/protean/pda, /datum/action/protean/transform))
		var/datum/action/ability = locate(action_type) in human.actions
		TEST_ASSERT_NOTNULL(ability, "Выдано действие [action_type]")
		TEST_ASSERT(ability.IsAvailable(), "Действие [action_type] доступно внутри MOD без рук")
	TEST_ASSERT_EQUAL(suit.ui_state(human), GLOB.protean_internal_state, "MOD использует состояние встроенного интерфейса")
	TEST_ASSERT_EQUAL(suit.integrated_pda.ui_state(human), GLOB.protean_internal_state, "ПДА использует состояние встроенного интерфейса")
	var/datum/action/innate/synth_system/system = locate() in human.actions
	TEST_ASSERT_NOTNULL(system, "Выдан системный монитор")
	TEST_ASSERT_EQUAL(system.ui_state(human), GLOB.protean_internal_state, "Системный монитор не требует свободных рук")
	var/obj/item/modular_computer/synth_internal/computer = system.ensure_virtual_computer()
	var/datum/computer_file/program/messenger/messenger = suit.integrated_pda.find_file_by_name("nt_messenger")
	TEST_ASSERT_NOTNULL(messenger, "Во встроенном ПДА установлена программа сообщений")
	TEST_ASSERT_EQUAL(messenger.ui_state(human), GLOB.protean_internal_state, "Программа ПДА сохраняет состояние встроенного интерфейса")
	var/datum/computer_file/program/program = allocate(/datum/computer_file/program)
	program.computer = computer
	TEST_ASSERT_EQUAL(program.ui_state(human), GLOB.protean_internal_state, "Приложения системного монитора также доступны без рук")
	var/mob/living/carbon/human/protean/other = allocate(/mob/living/carbon/human/protean)
	TEST_ASSERT_EQUAL(suit.integrated_pda.ui_status(other, suit.integrated_pda.ui_state(other)), UI_CLOSE, "Чужой Protean не получает доступ к ПДА")

/datum/unit_test/protean_genetic_damage/Run()
	var/mob/living/carbon/human/protean/human = allocate(/mob/living/carbon/human/protean)
	var/initial_health = human.health
	human.apply_damage(20, CLONE)
	TEST_ASSERT_EQUAL(human.getCloneLoss(), 0, "Наниты не накапливают генетический урон через apply_damage")
	TEST_ASSERT_EQUAL(human.health, initial_health, "Генетический урон не уменьшает здоровье Protean")
	human.setCloneLoss(20, updating_health = FALSE)
	human.updatehealth()
	TEST_ASSERT_EQUAL(human.getCloneLoss(), 0, "Пересчёт здоровья очищает ранее накопленный генетический урон")

/datum/unit_test/protean_tongue_ph
	var/speech_count = 0

/datum/unit_test/protean_tongue_ph/Run()
	var/mob/living/carbon/human/protean/human = allocate(/mob/living/carbon/human/protean)
	var/datum/reagents/drink = allocate(/datum/reagents)
	drink.add_reagent(/datum/reagent/water, 10)
	RegisterSignal(human, COMSIG_MOB_SAY, PROC_REF(on_speech))
	human.last_taste_time = world.time - 10 SECONDS
	TEST_ASSERT(human.taste(drink), "Protean пробует напиток")
	TEST_ASSERT_EQUAL(speech_count, 0, "Обычное питьё не заставляет Protean объявлять pH")
	var/obj/item/organ/tongue/cybernetic/protean/tongue = human.getorganslot(ORGAN_SLOT_TONGUE)
	tongue.emp_act(PROTEAN_EMP_THRESHOLD)
	TEST_ASSERT_EQUAL(speech_count, 0, "ЭМИ не возвращает принудительные объявления pH у Protean")
	var/obj/item/organ/tongue/cybernetic/ordinary_tongue = allocate(/obj/item/organ/tongue/cybernetic)
	ordinary_tongue.Insert(human, special = TRUE, drop_if_replaced = FALSE)
	human.last_taste_time = world.time - 10 SECONDS
	TEST_ASSERT(human.taste(drink), "Обычный киберъязык также пробует напиток")
	TEST_ASSERT_EQUAL(speech_count, 1, "У обычного киберъязыка объявление pH сохраняется")
	UnregisterSignal(human, COMSIG_MOB_SAY)

/datum/unit_test/protean_tongue_ph/proc/on_speech(datum/source, list/speech_args)
	SIGNAL_HANDLER
	speech_count++
