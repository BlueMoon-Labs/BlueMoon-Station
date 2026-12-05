/// Штатный МКР должен помещаться в крепление бригмедика и не переходить на лазер после снятия модуля.
/datum/unit_test/microfusion_brigdoc_disabler/Run()
	var/mob/living/carbon/human/medic = allocate(/mob/living/carbon/human)
	var/datum/outfit/job/brigdoc/outfit = allocate(/datum/outfit/job/brigdoc)
	outfit.equip(medic, visualsOnly = TRUE)
	var/obj/item/gun/microfusion/mcr01/disabler/issued_rifle = medic.s_store
	TEST_ASSERT(istype(issued_rifle), "Бригмедик получает МКР-дизейблер в креплении бронекуртки.")
	TEST_ASSERT(issued_rifle.can_shoot(), "Штатный МКР готов к выстрелу.")
	TEST_ASSERT(istype(issued_rifle.chambered?.BB, /obj/item/projectile/beam/microfusion_disabler), "В патроннике штатного МКР подготовлен луч дизейблера.")
	TEST_ASSERT(!issued_rifle.chambered.harmful, "Луч дизейблера считается нелетальным.")

	var/obj/item/microfusion_gun_attachment/barrel/disabler/disabler_module = locate(/obj/item/microfusion_gun_attachment/barrel/disabler) in issued_rifle.attachments
	TEST_ASSERT_NOTNULL(disabler_module, "На штатном МКР установлен съёмный модуль дизейблера.")
	var/obj/item/gun/microfusion/mcr01/standard_rifle = allocate(/obj/item/gun/microfusion/mcr01)
	disabler_module.forceMove(standard_rifle)
	TEST_ASSERT(!issued_rifle.can_shoot(), "Штатный МКР не стреляет летальным лучом после снятия модуля.")
	TEST_ASSERT_NULL(issued_rifle.chambered, "Штатный МКР не готовит летальный луч.")
	TEST_ASSERT(standard_rifle.install_attachment(disabler_module), "Модуль дизейблера подходит обычному МКР.")
	TEST_ASSERT(istype(standard_rifle.chambered?.BB, /obj/item/projectile/beam/microfusion_disabler), "Установка модуля переключает обычный МКР на дизейблер.")
