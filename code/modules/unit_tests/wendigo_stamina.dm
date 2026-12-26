/// Стамина вендиго должна восстанавливаться после урона, нанесённого в обход adjustStaminaLoss (например, станбатоном).
/datum/unit_test/wendigo_stamina_recovery

/datum/unit_test/wendigo_stamina_recovery/Run()
	var/mob/living/carbon/wendigo/wendigo = allocate(/mob/living/carbon/wendigo)
	// Станбатон бьёт напрямую в грудную клетку через apply_damage.
	wendigo.apply_damage(50, STAMINA, BODY_ZONE_CHEST)
	var/stamina_before = wendigo.getStaminaLoss()
	TEST_ASSERT(stamina_before > 0, "Вендиго должен получить урон выносливости")
	wendigo.handle_status_effects()
	var/stamina_after = wendigo.getStaminaLoss()
	TEST_ASSERT(stamina_after < stamina_before, "Стамина вендиго должна постепенно восстанавливаться")
