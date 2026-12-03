/// Проверяем оба пути переливания: напрямую и реакцией на введение из пакета.
/datum/unit_test/blood_group_o_transfusion/Run()
	for(var/recipient_type in GLOB.regular_bloods)
		var/list/compatible_types = get_safe_blood(recipient_type)
		TEST_ASSERT_EQUAL(("O-" in compatible_types), recipient_type == "O-", "O- подходит только получателю O-.")
		TEST_ASSERT_EQUAL(("O+" in compatible_types), recipient_type == "O+", "O+ подходит только получателю O+.")

	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	donor.dna.set_blood_type("O-")
	recipient.dna.set_blood_type("O+")
	donor.blood_volume = BLOOD_VOLUME_NORMAL
	recipient.blood_volume = BLOOD_VOLUME_OKAY
	TEST_ASSERT(donor.transfer_blood_to(recipient, 5), "Проба крови передана получателю.")
	TEST_ASSERT_EQUAL(recipient.blood_volume, BLOOD_VOLUME_OKAY, "Прямое переливание O- не восполняет кровь получателя O+.")

	var/obj/item/reagent_containers/blood/OMinus/pack = allocate(/obj/item/reagent_containers/blood/OMinus)
	pack.reagents.reaction(recipient, INJECT, 0.05, FALSE)
	TEST_ASSERT_EQUAL(recipient.integrating_blood, 0, "Кровь O- из пакета не усваивается получателем O+.")

	recipient.dna.set_blood_type("O-")
	TEST_ASSERT(donor.transfer_blood_to(recipient, 5), "Совместимая проба крови передана получателю.")
	TEST_ASSERT_EQUAL(recipient.blood_volume, BLOOD_VOLUME_OKAY + 5, "Прямое переливание O- восполняет кровь получателя O-.")
	pack.reagents.reaction(recipient, INJECT, 0.05, FALSE)
	TEST_ASSERT_EQUAL(recipient.integrating_blood, 10, "Кровь O- из пакета усваивается получателем O-.")

/datum/unit_test/blood_group_bonuses/Run()
	var/mob/living/carbon/human/character = allocate(/mob/living/carbon/human)
	var/datum/disease/virus = allocate(/datum/disease/flu)
	character.dna.set_blood_type("AB+")
	var/normal_stamina = character.get_stamina_buffer_max()
	TEST_ASSERT_EQUAL(character.get_blood_virus_resistance(virus), 0, "Группа AB не даёт сопротивления вирусам.")

	for(var/blood_type in list("A-", "A+"))
		character.dna.set_blood_type(blood_type)
		TEST_ASSERT_EQUAL(character.get_blood_virus_resistance(virus), 2, "Оба резуса группы A дают сопротивление вирусам.")
		TEST_ASSERT_EQUAL(character.get_stamina_buffer_max(), normal_stamina, "Группа A не меняет запас выносливости.")
	for(var/blood_type in list("B-", "B+"))
		character.dna.set_blood_type(blood_type)
		TEST_ASSERT_EQUAL(character.get_stamina_buffer_max(), normal_stamina + 5, "Оба резуса группы B увеличивают запас выносливости.")
		TEST_ASSERT_EQUAL(character.get_blood_virus_resistance(virus), 0, "Группа B не даёт сопротивления вирусам.")

	character.dna.set_blood_type("L")
	TEST_ASSERT((character.dna.blood_type in GLOB.regular_bloods), "Старая группа L заменяется обычной группой.")
