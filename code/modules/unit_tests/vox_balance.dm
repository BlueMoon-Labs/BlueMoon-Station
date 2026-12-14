/// Вокс получает такл от перчаток, а не от расы.
/datum/unit_test/vox_tackle_requires_equipment/Run()
	var/mob/living/carbon/human/vox = allocate(/mob/living/carbon/human)
	vox.set_species(/datum/species/mammal/vox)
	TEST_ASSERT_NULL(vox.GetComponent(/datum/component/tackler), "Вокс без экипировки получил врождённый такл")

	var/obj/item/clothing/gloves/tackler/combat/insulated/gloves = allocate(/obj/item/clothing/gloves/tackler/combat/insulated)
	TEST_ASSERT(vox.equip_to_slot_if_possible(gloves, ITEM_SLOT_GLOVES), "Вокс не может надеть Guerrilla Gloves")
	var/datum/component/tackler/tackle = vox.GetComponent(/datum/component/tackler)
	TEST_ASSERT_NOTNULL(tackle, "Guerrilla Gloves не дают воксу такл")
	TEST_ASSERT_EQUAL(tackle.skill_mod, gloves.skill_mod, "На воксе должен работать обычный профиль такла перчаток")
	TEST_ASSERT_EQUAL(tackle.max_roll, INFINITY, "Такл от Guerrilla Gloves не должен ограничиваться пассивным захватом")
	TEST_ASSERT(vox.dropItemToGround(gloves), "Вокс не может снять Guerrilla Gloves")
	TEST_ASSERT_NULL(vox.GetComponent(/datum/component/tackler), "Такл остался после снятия перчаток")

/// Удар вокса валит не чаще человеческого: роняет только удар с максимальным уроном.
/datum/unit_test/vox_punch_knockdown_threshold/Run()
	var/mob/living/carbon/human/vox = allocate(/mob/living/carbon/human)
	vox.set_species(/datum/species/mammal/vox)
	var/datum/species/species = vox.dna.species
	TEST_ASSERT(species.punchstunthreshold == species.punchdamagehigh, "Валит не только максимальный удар вокса: порог [species.punchstunthreshold] при уроне [species.punchdamagelow]-[species.punchdamagehigh]")

/// Голые руки вокса не дают расовой защиты от тока.
/datum/unit_test/vox_shock_uses_default_conductivity/Run()
	var/mob/living/carbon/human/vox = allocate(/mob/living/carbon/human)
	vox.set_species(/datum/species/mammal/vox)
	TEST_ASSERT_EQUAL(vox.physiology.siemens_coeff, 1, "Смена расы на вокса не должна давать сопротивление току")
	vox.electrocute_act(20, "тестовый провод")
	TEST_ASSERT(vox.getFireLoss() > 0, "Вокс стал неуязвим к току")
	TEST_ASSERT(vox.IsStun(), "Ток перестал оглушать вокса")

	var/mob/living/carbon/human/species/mammal/vox/spawned = allocate(/mob/living/carbon/human/species/mammal/vox)
	TEST_ASSERT_EQUAL(spawned.physiology.siemens_coeff, 1, "Готовый вокс со спавна получил сопротивление току")

/// Выбор расы вокса в настройках персонажа тоже не даёт сопротивление току.
/datum/unit_test/vox_shock_uses_default_conductivity_from_preferences/Run()
	var/datum/preferences/prefs = new
	prefs.pref_species = new /datum/species/mammal/vox
	var/mob/living/carbon/human/vox = allocate(/mob/living/carbon/human)
	prefs.copy_to(vox, roundstart_checks = FALSE)
	TEST_ASSERT(isvox(vox), "Настройки не применили расу вокса")
	TEST_ASSERT_EQUAL(vox.physiology.siemens_coeff, 1, "Вокс из настроек получил сопротивление току")
