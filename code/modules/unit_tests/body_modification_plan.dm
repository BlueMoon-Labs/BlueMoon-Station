/datum/unit_test/body_modification_plan
	abstract_type = /datum/unit_test/body_modification_plan

/datum/unit_test/body_modification_plan/snapshot/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/ipc)
	prefs.organ_mods = list()
	prefs.all_quirks = list()
	prefs.implant_mods = list("backup_power" = TRUE, "power_saving" = TRUE)
	prefs.organ_placements = list(ORGAN_SLOT_BACKUP_POWER = BODY_ZONE_R_ARM)
	var/datum/body_modification_plan/plan = allocate(/datum/body_modification_plan, prefs)
	prefs.implant_mods.Cut()
	prefs.implant_mods["coolant_generator"] = TRUE
	prefs.organ_placements[ORGAN_SLOT_BACKUP_POWER] = BODY_ZONE_L_ARM
	prefs.all_quirks += /datum/quirk/hungry::name
	prefs.pref_species = allocate(/datum/species/human)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	TEST_ASSERT(plan.apply(body), "План не применил сохранённый набор после изменения настроек.")
	var/obj/item/organ/backup = body.getorganslot(ORGAN_SLOT_BACKUP_POWER)
	TEST_ASSERT(backup?.installed_in(body) && backup.zone == BODY_ZONE_R_ARM, "План разделил список размещения с настройками.")
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_POWER_SAVING) && !body.getorganslot(ORGAN_SLOT_COOLANT_GENERATOR), "Изменение настроек заменило комплектацию уже созданного плана.")
	TEST_ASSERT(prefs.implant_mods["coolant_generator"] && prefs.organ_placements[ORGAN_SLOT_BACKUP_POWER] == BODY_ZONE_L_ARM, "Выдача затёрла новый выбор в редакторе.")
	qdel(plan)
	TEST_ASSERT(!plan.preferences && !plan.preferred_species && !plan.selected_organs && !plan.selected_implants && !plan.selected_placements, "Удалённый план удержал настройки или списки выбора.")
	TEST_ASSERT(backup.installed_in(body), "Очистка плана удалила принадлежащий телу орган.")

/datum/unit_test/body_modification_plan/rejected_spawn/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/ipc)
	prefs.organ_mods = list()
	prefs.implant_mods = list("backup_power" = TRUE, "power_saving" = TRUE, "coolant_generator" = TRUE, "power_sharing" = TRUE)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	TEST_ASSERT(!prefs.copy_to(body, initial_spawn = TRUE, roundstart_checks = FALSE), "Создание персонажа подтвердило комплект за пределами бюджета.")
	TEST_ASSERT(prefs.implant_mods["backup_power"] && prefs.implant_mods["power_sharing"], "Отказ создания затёр сохранённый выбор.")
	TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_BACKUP_POWER) && !body.getorganslot(ORGAN_SLOT_POWER_SAVING), "Отклонённый комплект частично выдал органы.")

/datum/unit_test/body_modification_plan/shared_layout
	var/datum/preferences/prefs

/datum/unit_test/body_modification_plan/shared_layout/proc/share_layout(mob/living/carbon/human/body, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(organ.slot == ORGAN_SLOT_BACKUP_POWER)
		prefs.pref_species = body.dna.species

/datum/unit_test/body_modification_plan/shared_layout/Run()
	prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/ipc)
	prefs.organ_mods = list()
	prefs.implant_mods = list("backup_power" = TRUE)
	prefs.organ_placements = list(ORGAN_SLOT_BACKUP_POWER = BODY_ZONE_R_ARM)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(share_layout))
	var/complete = prefs.apply_prefs_body_mods(body)
	UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
	var/obj/item/organ/backup = body.getorganslot(ORGAN_SLOT_BACKUP_POWER)
	TEST_ASSERT(!complete && backup?.installed_in(body) && backup.zone == BODY_ZONE_CHEST, "Выдача изменила схему, ставшую общей с настройками во вложенном сигнале.")
	prefs = null
