/proc/heretic_plague_test_cloud_at(turf/spot)
	return locate(/obj/effect/heretic_plague_miasma) in spot

/datum/unit_test/proc/plague_test_vaccine(mob/living/target, disease_id)
	var/datum/reagents/holder = new(10)
	holder.add_reagent(/datum/reagent/vaccine, 5, list(disease_id))
	holder.reaction(target, INJECT)
	qdel(holder)

/// Клюв: реликвия одна и не съедает себя в обряде, на лице еретика показывает носителей и их лекарство, чужого заражает.
/datum/unit_test/heretic_plague_beak/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic(list(/datum/eldritch_knowledge/plague_relic))
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/datum/eldritch_knowledge/plague_relic/relic = heretic.get_knowledge(/datum/eldritch_knowledge/plague_relic)
	var/turf/altar = heretic_lead_test_spot(1, 1)
	TEST_ASSERT(relic.on_finished_recipe(user, list(), altar), "Обряд даёт клюв.")
	var/obj/item/clothing/mask/gas/heretic_plague/beak = relic.new_path_relic_ref?.resolve()
	TEST_ASSERT(istype(beak, /obj/item/clothing/mask/gas), "Клюв держит газ как противогаз.")
	var/obj/item/clothing/mask/gas/spare = allocate(/obj/item/clothing/mask/gas, altar)
	var/list/atoms = list(beak, spare)
	TEST_ASSERT(!relic.recipe_snowflake_check(atoms, altar, list(), user), "Пока клюв цел, второй не сделать.")
	TEST_ASSERT(!(beak in atoms) && (spare in atoms), "Обряд не берёт готовый клюв за противогаз.")
	TEST_ASSERT(!relic.on_finished_recipe(user, list(), altar), "Реликвия одна.")
	var/mob/living/carbon/human/host = heretic_lead_test_crew(heretic_lead_test_spot(4, 4))
	var/datum/disease/heretic_plague/sick = plague.infect_host(host, 3)
	TEST_ASSERT(!length(relic.beak_visible_hosts()), "Без клюва на лице носителей не видно.")
	TEST_ASSERT(!findtext(jointext(host.examine(user), " "), "Клюв чует"), "Без клюва осмотр не называет лекарство.")
	TEST_ASSERT(user.equip_to_slot_if_possible(beak, ITEM_SLOT_MASK, FALSE, TRUE), "Еретик надевает клюв.")
	var/list/seen = relic.beak_visible_hosts()
	TEST_ASSERT_EQUAL(seen[host], 3, "Клюв показывает носителя в [HERETIC_PLAGUE_MASK_SIGHT] клетках с его стадией.")
	TEST_ASSERT(!plague.strain_of(user), "Свой клюв еретика не заражает.")
	var/examined = jointext(host.examine(user), " ")
	TEST_ASSERT(findtext(examined, "стадия 3") && findtext(examined, sick.cure_text), "Осмотр через клюв называет стадию и лекарство: [examined]")
	var/mob/living/carbon/human/crew = heretic_lead_test_crew(heretic_lead_test_spot(3, 3))
	TEST_ASSERT(!findtext(jointext(host.examine(crew), " "), "Клюв чует"), "Чужому осмотр лекарство не называет.")
	var/atom/movable/screen/heretic_plague_beacon/beacon = new(null, relic, host, user, sick.stage)
	relic.beak_beacons[host] = beacon
	TEST_ASSERT_EQUAL(beacon.icon_state, "host_stage_3", "Значок показывает стадию.")
	TEST_ASSERT_EQUAL(beacon.screen_loc, "CENTER+3,CENTER+2:[HERETIC_PLAGUE_BEACON_RAISE]", "Значок стоит над головой носителя на экране еретика.")
	TEST_ASSERT_NULL(beacon.arrow, "Носителю на экране стрелка не нужна.")
	var/list/view_size = getviewsize(world.view)
	var/half_y = round((view_size[2] - 1) / 2)
	var/turf/beyond = locate(user.x, user.y + half_y + 2, user.z)
	beacon.place(beyond, user, 4)
	TEST_ASSERT_EQUAL(beacon.screen_loc, "CENTER+0,CENTER+[half_y - 1]", "Носитель за краем экрана - значок в клетке от края, стрелка над ним у самого края.")
	TEST_ASSERT_NOTNULL(beacon.arrow, "У края значок со стрелкой к носителю.")
	for(var/angle in list(0, 45, 90, 135, 180, 225, 270, 315, 20, 110))
		var/list/offset = beacon.arrow_offset(angle)
		var/clear_x = abs(offset[3] - HERETIC_PLAGUE_BEACON_ICON_X) >= HERETIC_PLAGUE_BEACON_ICON_HALF_W + 2
		var/clear_y = abs(offset[4] - HERETIC_PLAGUE_BEACON_ICON_Y) >= HERETIC_PLAGUE_BEACON_ICON_HALF_H + 2
		TEST_ASSERT(clear_x || clear_y, "Стрелка на [angle] градусов не закрывает значок стадии: центр [offset[3]],[offset[4]].")
		TEST_ASSERT(abs(offset[3]) <= world.icon_size + 4 && abs(offset[4]) <= world.icon_size + 4, "Стрелка на [angle] градусов не дальше соседней клетки: [offset[3]],[offset[4]].")
	TEST_ASSERT_EQUAL(beacon.icon_state, "host_stage_4", "Значок у края тоже показывает стадию.")
	beacon.place(host, user, sick.stage)
	TEST_ASSERT(!beacon.arrow && beacon.screen_loc == "CENTER+3,CENTER+2:[HERETIC_PLAGUE_BEACON_RAISE]", "Вернувшийся на экран носитель - снова над своей клеткой.")
	beacon.place(locate(user.x, user.y + half_y, user.z), user, 4)
	TEST_ASSERT(!beacon.arrow && beacon.screen_loc == "CENTER+0,CENTER+[half_y]", "У верхнего края экрана значок не поднят, чтобы не уйти за кадр: [beacon.screen_loc].")
	TEST_ASSERT_EQUAL(relic.beak_walker, user, "Клюв следит за шагами еретика.")
	relic.refresh_beak()
	TEST_ASSERT(QDELETED(beacon) && !length(relic.beak_beacons), "Без клиента значков нет, старые снимаются.")
	user.dropItemToGround(beak)
	TEST_ASSERT(crew.equip_to_slot_if_possible(beak, ITEM_SLOT_MASK, FALSE, TRUE), "Чужой надевает клюв.")
	TEST_ASSERT_NOTNULL(plague.strain_of(crew), "Чужой в клюве заражается.")
	TEST_ASSERT(!length(relic.beak_visible_hosts()), "Клюв на чужом лице еретику ничего не показывает.")
	qdel(beak)
	TEST_ASSERT(relic.new_path_relic_available(), "Уничтоженный клюв можно сделать заново.")
	TEST_ASSERT(relic.on_finished_recipe(user, list(), altar), "Обряд даёт новый клюв.")
	qdel(relic.new_path_relic_ref?.resolve())
	TEST_ASSERT(relic.training_result_available(user), "На полигоне клюв выдаётся, пока прежнего нет.")
	var/obj/item/clothing/mask/gas/heretic_plague/issued = allocate(/obj/item/clothing/mask/gas/heretic_plague, altar)
	relic.configure_training_result(issued, user)
	TEST_ASSERT_EQUAL(relic.new_path_relic_ref?.resolve(), issued, "Клюв полигона - реликвия знания.")
	TEST_ASSERT(!relic.training_result_available(user), "Второй клюв полигон не выдаёт.")
	var/mob/living/carbon/human/trainee = heretic_lead_test_crew(heretic_lead_test_spot(4, 1))
	TEST_ASSERT(trainee.equip_to_slot_if_possible(issued, ITEM_SLOT_MASK, FALSE, TRUE), "Чужой надевает клюв полигона.")
	TEST_ASSERT_NOTNULL(plague.strain_of(trainee), "Клюв полигона заражает чужого, как настоящий.")

/// Медбей вылечил и привил - Мутация делает штамм новым, и старая вакцина его больше не берёт.
/datum/unit_test/heretic_plague_mutation/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic(list(/datum/eldritch_knowledge/spell/plague_mutation))
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/mob/living/carbon/human/patient = heretic_lead_test_crew(heretic_lead_test_spot(3, 2))
	var/datum/disease/heretic_plague/sick = plague.infect_host(patient, 3)
	var/old_id = sick.GetDiseaseID()
	var/old_cure = plague.strain.cure_reagent
	sick.cure()
	TEST_ASSERT(old_id in patient.disease_resistances, "Вылеченный получает иммунитет.")
	TEST_ASSERT_NULL(plague.infect_host(patient), "Иммунитет держит штамм.")
	var/mob/living/carbon/human/watched = heretic_lead_test_crew(heretic_lead_test_spot(2, 3))
	plague.infect_host(watched, 2)
	plague.combat_resource = HERETIC_PLAGUE_MUTATION_COST - 1
	TEST_ASSERT(!plague.cast_mutation(user), "Без [HERETIC_PLAGUE_MUTATION_COST] Миазм Мутации нет.")
	TEST_ASSERT(findtext(plague.mutation_block_reason(user), "[HERETIC_PLAGUE_MUTATION_COST] Миазмы"), "Отказ называет цену.")
	plague.combat_resource = HERETIC_PLAGUE_MUTATION_COST
	TEST_ASSERT(plague.cast_mutation(user), "Мутация проходит.")
	TEST_ASSERT_EQUAL(plague.combat_resource, 0, "Мутация стоит [HERETIC_PLAGUE_MUTATION_COST] Миазмы.")
	TEST_ASSERT_EQUAL(plague.strain.generation, 2, "Мутация даёт новое поколение.")
	TEST_ASSERT(plague.strain.cure_reagent != old_cure, "У нового поколения другое лекарство.")
	TEST_ASSERT(watched in plague.mutation_seen_hosts(user), "Носитель в поле зрения попадает под вспышку, которую видит только еретик.")
	var/datum/disease/heretic_plague/relapse = plague.infect_host(patient)
	TEST_ASSERT_NOTNULL(relapse, "После Мутации вылеченный снова болеет.")
	plague_test_vaccine(patient, old_id)
	TEST_ASSERT_NOTNULL(plague.strain_of(patient), "Вакцина прошлого поколения не лечит новое.")
	plague_test_vaccine(patient, relapse.GetDiseaseID())
	TEST_ASSERT_NULL(plague.strain_of(patient), "Вакцина нового поколения лечит.")
	var/obj/effect/proc_holder/spell/self/heretic_plague/mutation/spell = locate() in user.mind.spell_list
	TEST_ASSERT_NOTNULL(spell, "Знание даёт кнопку Мутации.")
	TEST_ASSERT(!spell.can_cast(user, FALSE, TRUE), "Кнопка без Миазм не нажимается.")
	plague.combat_resource = HERETIC_PLAGUE_MUTATION_COST
	TEST_ASSERT(spell.can_cast(user, FALSE, TRUE), "С Миазмами кнопка готова.")

/// Гнилая плоть: ушибы слабее по ступеням, долгие падения короче, кулак без перчатки заражается, кровь заразна.
/datum/unit_test/heretic_plague_flesh/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic(list(/datum/eldritch_knowledge/plague_flesh))
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/datum/eldritch_knowledge/plague_flesh/flesh = heretic.get_knowledge(/datum/eldritch_knowledge/plague_flesh)
	for(var/level in 1 to length(flesh.passive_values))
		flesh.passive_level = level
		flesh.on_passive_upgrade(user)
		var/cut = flesh.passive_values[level]
		TEST_ASSERT(abs(user.physiology.brute_mod - (1 - cut / 100)) < 0.001, "Ступень [level]: ушибы слабее на [cut]%.")
		user.adjustBruteLoss(-user.getBruteLoss())
		user.apply_damage(20, BRUTE, BODY_ZONE_CHEST)
		TEST_ASSERT(abs(user.getBruteLoss() - 20 * (1 - cut / 100)) < 0.01, "Ступень [level]: 20 ушибов - это [20 * (1 - cut / 100)], а не [user.getBruteLoss()].")
	user.adjustBruteLoss(-user.getBruteLoss())
	user.Knockdown(4 SECONDS)
	TEST_ASSERT(abs(user.AmountKnockdown() - 4 SECONDS * (1 - HERETIC_PLAGUE_FLESH_STUN_CUT / 100)) <= 1, "Долгое падение короче на [HERETIC_PLAGUE_FLESH_STUN_CUT]%: [user.AmountKnockdown()].")
	user.SetKnockdown(0)
	user.Knockdown(HERETIC_PLAGUE_FLESH_STUN_THRESHOLD)
	TEST_ASSERT(abs(user.AmountKnockdown() - HERETIC_PLAGUE_FLESH_STUN_THRESHOLD) <= 1, "Короткое падение не укорачивается.")
	user.SetKnockdown(0)
	user.Paralyze(4 SECONDS)
	TEST_ASSERT(abs(user.AmountParalyzed() - 4 SECONDS * (1 - HERETIC_PLAGUE_FLESH_STUN_CUT / 100)) <= 1, "Долгий паралич короче на [HERETIC_PLAGUE_FLESH_STUN_CUT]%: [user.AmountParalyzed()].")
	user.SetParalyzed(0)
	var/mob/living/carbon/human/gloved = heretic_lead_test_crew(heretic_lead_test_spot(2, 2))
	gloved.equip_to_slot_or_del(new /obj/item/clothing/gloves/color/latex(gloved), ITEM_SLOT_GLOVES)
	var/mob/living/carbon/human/gentle = heretic_lead_test_crew(heretic_lead_test_spot(2, 1))
	var/mob/living/carbon/human/brawler = heretic_lead_test_crew(heretic_lead_test_spot(2, 3))
	gloved.a_intent = INTENT_HARM
	gentle.a_intent = INTENT_HELP
	brawler.a_intent = INTENT_HARM
	for(var/attempt in 1 to 40)
		SEND_SIGNAL(user, COMSIG_ATOM_ATTACK_HAND, gloved)
		SEND_SIGNAL(user, COMSIG_ATOM_ATTACK_HAND, gentle)
		SEND_SIGNAL(user, COMSIG_ATOM_ATTACK_HAND, brawler)
	TEST_ASSERT_NOTNULL(plague.strain_of(brawler), "Кто бьёт голой рукой, заражается касанием.")
	TEST_ASSERT_NULL(plague.strain_of(gloved), "Перчатка спасает от касания.")
	TEST_ASSERT_NULL(plague.strain_of(gentle), "Помощь рукой не бьёт и не заражает.")
	var/turf/puddle = heretic_lead_test_spot(0, 0)
	user.add_splatter_floor(puddle)
	var/obj/effect/decal/cleanable/blood/splats/blood = locate() in puddle
	var/datum/component/infective/infection = plague_test_infective(blood)
	TEST_ASSERT_NOTNULL(infection, "Кровь еретика заразна.")
	var/found = FALSE
	for(var/datum/disease/heretic_plague/carried in infection?.diseases)
		found ||= carried.strain_serial == plague.strain.strain_serial
	TEST_ASSERT(found, "Кровь несёт штамм еретика.")
	TEST_ASSERT_NULL(plague.strain_of(user), "Сам еретик своей кровью не болеет.")
	var/mob/living/carbon/human/bystander = heretic_lead_test_crew(heretic_lead_test_spot(4, 0))
	bystander.add_splatter_floor(heretic_lead_test_spot(4, 1))
	TEST_ASSERT_NULL(plague_test_infective(locate(/obj/effect/decal/cleanable/blood/splats) in heretic_lead_test_spot(4, 1)), "Кровь здорового не заразна.")
	qdel(blood)
	flesh.on_body_lose(user)
	TEST_ASSERT(abs(user.physiology.brute_mod - 1) < 0.001, "Потеря тела снимает защиту плоти.")

/// Тик крови в порядке Life: сигнал жизни, затем handle_blood.
/datum/unit_test/proc/plague_test_blood_ticks(list/bodies, ticks)
	for(var/tick in 1 to ticks)
		for(var/mob/living/carbon/human/body as anything in bodies)
			SEND_SIGNAL(body, COMSIG_LIVING_LIFE, 2, tick)
			body.handle_blood(2, tick)

/// Гнилая плоть: гной восполняет кровь быстрее обычного, с 3-й ступени малокровие не душит; труп, не еретик и тело без знания - как прежде.
/datum/unit_test/heretic_plague_flesh_blood/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic(list(/datum/eldritch_knowledge/plague_flesh))
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/plague_flesh/flesh = heretic.get_knowledge(/datum/eldritch_knowledge/plague_flesh)
	var/mob/living/carbon/human/crew = heretic_lead_test_crew(heretic_lead_test_spot(3, 3))
	ADD_TRAIT(user, TRAIT_BLOODFLEDGE, "plague_test")
	ADD_TRAIT(user, TRAIT_NOTHIRST, "plague_test")
	ADD_TRAIT(crew, TRAIT_NOTHIRST, "plague_test")
	var/list/rates = list(HERETIC_PLAGUE_FLESH_BLOOD_REGEN, HERETIC_PLAGUE_FLESH_BLOOD_REGEN_HIGH)
	for(var/level in 1 to 2)
		flesh.passive_level = level
		flesh.on_passive_upgrade(user)
		for(var/mob/living/carbon/human/body as anything in list(user, crew))
			body.set_nutrition(NUTRITION_LEVEL_FED + 50)
			body.satiety = 0
			body.blood_volume = BLOOD_VOLUME_OKAY + 50
		plague_test_blood_ticks(list(user, crew), 5)
		var/gain = user.blood_volume - crew.blood_volume
		TEST_ASSERT(gain >= rates[level] * 2 * 5 - 0.01, "Ступень [level]: гной даёт +[rates[level]] крови в секунду сверх обычного, вышло +[gain] за 10 секунд.")
		TEST_ASSERT(user.blood_volume < BLOOD_VOLUME_SAFE, "Ступень [level]: кровь не подскакивает до безопасной разом.")
	flesh.passive_level = HERETIC_PLAGUE_FLESH_BLOOD_FLOOR_LEVEL
	flesh.on_passive_upgrade(user)
	user.blood_volume = BLOOD_VOLUME_BAD - 50
	user.setOxyLoss(0)
	plague_test_blood_ticks(list(user), 3)
	TEST_ASSERT(user.blood_volume > BLOOD_VOLUME_SAFE, "Ступень [HERETIC_PLAGUE_FLESH_BLOOD_FLOOR_LEVEL]: кровь не ниже безопасной, а [user.blood_volume].")
	TEST_ASSERT_EQUAL(user.getOxyLoss(), 0, "Ступень [HERETIC_PLAGUE_FLESH_BLOOD_FLOOR_LEVEL]: малокровие не душит.")
	var/before_bleed = user.blood_volume
	user.bleed(20)
	TEST_ASSERT(user.blood_volume < before_bleed, "Раны по-прежнему кровоточат.")
	user.stat = DEAD
	user.blood_volume = BLOOD_VOLUME_BAD - 50
	SEND_SIGNAL(user, COMSIG_LIVING_LIFE, 2, 1)
	TEST_ASSERT_EQUAL(user.blood_volume, BLOOD_VOLUME_BAD - 50, "Труп гноем не наполняется.")
	user.stat = CONSCIOUS
	ADD_TRAIT(user, TRAIT_NOBLOOD, "plague_test")
	SEND_SIGNAL(user, COMSIG_LIVING_LIFE, 2, 1)
	TEST_ASSERT_EQUAL(user.blood_volume, BLOOD_VOLUME_BAD - 50, "Телу без крови гной не нужен.")
	REMOVE_TRAIT(user, TRAIT_NOBLOOD, "plague_test")
	crew.blood_volume = BLOOD_VOLUME_BAD - 50
	SEND_SIGNAL(crew, COMSIG_LIVING_LIFE, 2, 1)
	TEST_ASSERT_EQUAL(crew.blood_volume, BLOOD_VOLUME_BAD - 50, "Не еретику гной не помогает.")
	flesh.on_body_lose(user)
	SEND_SIGNAL(user, COMSIG_LIVING_LIFE, 2, 1)
	TEST_ASSERT_EQUAL(user.blood_volume, BLOOD_VOLUME_BAD - 50, "Без тела знания гноя нет.")
	user.blood_volume = BLOOD_VOLUME_NORMAL
	crew.blood_volume = BLOOD_VOLUME_NORMAL

/// Поветрие: телеграф, урон по стадиям мимо порога болезни, пульсы, лечение еретика, стены и гашение.
/datum/unit_test/heretic_plague_miasma_cloud/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic(list(/datum/eldritch_knowledge/spell/plague_miasma))
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/turf/center = heretic_lead_test_spot(3, 2)
	var/mob/living/carbon/human/early = heretic_lead_test_crew(center)
	var/mob/living/carbon/human/late = heretic_lead_test_crew(heretic_lead_test_spot(4, 2))
	var/mob/living/carbon/human/clean = heretic_lead_test_crew(heretic_lead_test_spot(3, 3))
	var/mob/living/carbon/human/sheltered = heretic_lead_test_crew(heretic_lead_test_spot(3, 0))
	var/mob/living/carbon/human/masked = heretic_lead_test_crew(heretic_lead_test_spot(2, 3))
	masked.equip_to_slot_or_del(new /obj/item/clothing/mask/gas(masked), ITEM_SLOT_MASK)
	ADD_TRAIT(masked, TRAIT_VIRUSIMMUNE, "plague_test")
	var/mob/living/carbon/human/slime = heretic_lead_test_crew(heretic_lead_test_spot(4, 3))
	ADD_TRAIT(slime, TRAIT_TOXINLOVER, "plague_test")
	var/obj/machinery/door/airlock/door = allocate(/obj/machinery/door/airlock, heretic_lead_test_spot(3, 1))
	TEST_ASSERT(door.density && door.opacity, "Шлюз закрыт.")
	var/datum/disease/heretic_plague/early_sick = plague.infect_host(early, 1)
	var/datum/disease/heretic_plague/late_sick = plague.infect_host(late, 5)
	late.adjustBruteLoss(late.health - 15)
	plague.combat_resource = HERETIC_PLAGUE_MIASMA_COST - 1
	TEST_ASSERT(!plague.cast_miasma(user, center), "Без [HERETIC_PLAGUE_MIASMA_COST] Миазм Поветрия нет.")
	plague.combat_resource = HERETIC_PLAGUE_MIASMA_COST
	TEST_ASSERT(plague.cast_miasma(user, center), "Поветрие: [plague.miasma_block_reason(user, center)]")
	TEST_ASSERT_EQUAL(plague.combat_resource, 0, "Поветрие стоит [HERETIC_PLAGUE_MIASMA_COST] Миазмы.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_plague/miasma_swell) in center, "Пузырь вздувается заранее.")
	TEST_ASSERT_NULL(heretic_plague_test_cloud_at(center), "Облако - после телеграфа.")
	TEST_ASSERT(heretic_lead_test_wait(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(heretic_plague_test_cloud_at), center), 3 SECONDS, "Поветрие"), "Через секунду встаёт облако.")
	var/obj/effect/heretic_plague_miasma/cloud = heretic_plague_test_cloud_at(center)
	TEST_ASSERT(abs(early.getBruteLoss() - (HERETIC_PLAGUE_MIASMA_BASE_DAMAGE + HERETIC_PLAGUE_MIASMA_STAGE_DAMAGE * early_sick.stage)) < 0.5, "Носитель стадии [early_sick.stage] получает [HERETIC_PLAGUE_MIASMA_BASE_DAMAGE] + [HERETIC_PLAGUE_MIASMA_STAGE_DAMAGE] за стадию: [early.getBruteLoss()].")
	TEST_ASSERT(late.health < HERETIC_PLAGUE_DAMAGE_FLOOR, "Поветрие - приём, а не болезнь: порог [HERETIC_PLAGUE_DAMAGE_FLOOR] его не держит, здоровье [late.health].")
	TEST_ASSERT(late_sick.stage == 5 && late.getBruteLoss() >= HERETIC_PLAGUE_MIASMA_BASE_DAMAGE + HERETIC_PLAGUE_MIASMA_STAGE_DAMAGE * 5, "Стадия 5 рвёт сильнее всех.")
	TEST_ASSERT(clean.getToxLoss() >= HERETIC_PLAGUE_MIASMA_CLEAN_TOX, "Здорового облако травит на [HERETIC_PLAGUE_MIASMA_CLEAN_TOX].")
	TEST_ASSERT(!masked.getToxLoss(), "Противогаз бережёт здорового от отравы облака: [masked.getToxLoss()].")
	TEST_ASSERT(slime.getToxLoss() <= 0 && slime.getBruteLoss() >= HERETIC_PLAGUE_MIASMA_CLEAN_TOX - 0.5, "Любителя токсинов облако не лечит, а бьёт: [slime.getToxLoss()], ушибы [slime.getBruteLoss()].")
	TEST_ASSERT(!sheltered.getToxLoss() && !(get_turf(sheltered) in cloud.cells), "Облако не проходит закрытый шлюз.")
	TEST_ASSERT(!user.getToxLoss() && !user.getBruteLoss(), "Своего еретика облако не бьёт.")
	for(var/turf/spot as anything in cloud.cells)
		TEST_ASSERT(isopenturf(spot) && get_dist(spot, center) <= HERETIC_PLAGUE_MIASMA_RADIUS, "Облако лежит на полу в [HERETIC_PLAGUE_MIASMA_RADIUS] клетках от центра.")
	TEST_ASSERT(get_turf(user) in cloud.cells, "Еретик стоит в облаке.")
	user.adjustBruteLoss(10)
	clean.adjustStaminaLoss(-clean.getStaminaLoss())
	var/pulses = cloud.pulses_left
	cloud.pulse()
	TEST_ASSERT(abs(user.getBruteLoss() - (10 - HERETIC_PLAGUE_MIASMA_HEAL)) < 0.5, "Еретик в облаке лечит [HERETIC_PLAGUE_MIASMA_HEAL] за пульс.")
	TEST_ASSERT(clean.getStaminaLoss() >= HERETIC_PLAGUE_MIASMA_STAMINA, "Враги в облаке теряют [HERETIC_PLAGUE_MIASMA_STAMINA] выносливости за пульс.")
	TEST_ASSERT(!masked.getStaminaLoss(), "Противогаз бережёт здорового и от удушья облака: [masked.getStaminaLoss()].")
	TEST_ASSERT_EQUAL(cloud.pulses_left, pulses - 1, "Пульс засчитан.")
	TEST_ASSERT_EQUAL(round(HERETIC_PLAGUE_MIASMA_TIME / HERETIC_PLAGUE_MIASMA_PULSE), 6, "Облако держит 6 пульсов.")
	var/list/cell_effects = list()
	for(var/turf/spot as anything in cloud.cells)
		cell_effects += cloud.cells[spot]
	var/datum/reagents/holder = new(20)
	holder.add_reagent(/datum/reagent/space_cleaner/sterilizine, 10)
	holder.reaction(late.loc, TOUCH)
	TEST_ASSERT(QDELETED(cloud), "Стерилизин в облаке гасит его.")
	for(var/obj/effect/cell as anything in cell_effects)
		TEST_ASSERT(QDELETED(cell), "Клетки облака уходят вместе с ним.")
	cloud = plague.miasma_burst(WEAKREF(user), center)
	holder.clear_reagents()
	holder.add_reagent(/datum/reagent/space_cleaner, 10)
	holder.reaction(get_turf(clean), TOUCH)
	TEST_ASSERT(QDELETED(cloud), "Космоочиститель в облаке гасит его.")
	qdel(holder)
	cloud = plague.miasma_burst(WEAKREF(user), center)
	var/obj/effect/particle_effect/foam/firefighting/foam = allocate(/obj/effect/particle_effect/foam/firefighting, get_turf(clean))
	cloud.pulse()
	TEST_ASSERT(QDELETED(cloud), "Пена в облаке гасит его.")
	qdel(foam)
	cloud = plague.miasma_burst(WEAKREF(user), center)
	clean.fire_stacks = 5
	clean.IgniteMob()
	TEST_ASSERT(clean.on_fire, "Человек горит.")
	cloud.pulse()
	TEST_ASSERT(QDELETED(cloud), "Огонь в облаке гасит его.")
	clean.ExtinguishMob()
	var/obj/effect/particle_effect/foam/firefighting/early_foam = allocate(/obj/effect/particle_effect/foam/firefighting, get_turf(clean))
	TEST_ASSERT(QDELETED(plague.miasma_burst(WEAKREF(user), center)), "Облако в пене гаснет сразу.")
	qdel(early_foam)
	cloud = plague.miasma_burst(WEAKREF(user), center)
	for(var/tick in 1 to round(HERETIC_PLAGUE_MIASMA_TIME / HERETIC_PLAGUE_MIASMA_PULSE))
		if(QDELETED(cloud))
			break
		cloud.pulse()
	TEST_ASSERT(QDELETED(cloud), "Через [HERETIC_PLAGUE_MIASMA_TIME / (1 SECONDS)] секунд облако рассеивается.")

/// Поветрие в тёмном отсеке: клик по клетке вне ночного зрения ставит облако на всю площадь.
/datum/unit_test/heretic_plague_miasma_dark
	var/list/darkened = list()

/datum/unit_test/heretic_plague_miasma_dark/Destroy()
	for(var/turf/dark_turf as anything in darkened)
		dark_turf.luminosity = darkened[dark_turf]
	darkened.Cut()
	return ..()

/datum/unit_test/heretic_plague_miasma_dark/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic(list(/datum/eldritch_knowledge/spell/plague_miasma))
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	user.forceMove(heretic_lead_test_spot(0, 2))
	var/turf/center = heretic_lead_test_spot(4, 2)
	for(var/turf/dark_turf as anything in RANGE_TURFS(6, center))
		darkened[dark_turf] = dark_turf.luminosity
		dark_turf.luminosity = 0
	var/mob/living/carbon/human/victim = heretic_lead_test_crew(heretic_lead_test_spot(4, 3))
	var/obj/effect/proc_holder/spell/pointed/heretic_plague/miasma/spell = locate() in user.mind.spell_list
	TEST_ASSERT_NOTNULL(spell, "Знание даёт кнопку Поветрия.")
	plague.combat_resource = HERETIC_PLAGUE_MIASMA_COST
	plague_test_aim(spell, user)
	spell.InterceptClickOn(user, "", center)
	TEST_ASSERT_EQUAL(plague.combat_resource, 0, "Клик в темноте зовёт Поветрие: [plague.miasma_block_reason(user, center)]")
	TEST_ASSERT(heretic_lead_test_wait(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(heretic_plague_test_cloud_at), center), 3 SECONDS, "Поветрие в темноте"), "В темноте облако встаёт.")
	var/obj/effect/heretic_plague_miasma/cloud = heretic_plague_test_cloud_at(center)
	var/expected = 0
	for(var/turf/open/spot in RANGE_TURFS(HERETIC_PLAGUE_MIASMA_RADIUS, center))
		if(disease_air_spread_walk(center, spot))
			expected++
	TEST_ASSERT_EQUAL(length(cloud?.cells), expected, "Темнота не съедает клетки облака.")
	TEST_ASSERT(victim.getToxLoss() >= HERETIC_PLAGUE_MIASMA_CLEAN_TOX, "Облако в темноте травит здорового.")
	qdel(cloud)

/proc/plague_test_equipment_ready(obj/vehicle/sealed/mecha/mech)
	return !TIMER_COOLDOWN_CHECK(mech, COOLDOWN_MECHA_EQUIPMENT)

/proc/plague_test_gone(datum/thing)
	return QDELETED(thing)

/datum/unit_test/proc/plague_test_mech(turf/spot, mob/living/carbon/human/pilot)
	var/obj/vehicle/sealed/mecha/combat/gygax/mech = allocate(/obj/vehicle/sealed/mecha/combat/gygax, spot)
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	return mech

/// Поветрие забивает фильтры меха: шаг и перезарядка вдвое дольше, пока мех в облаке и ещё до 4 секунд; пилота кабины без воздуха меха облако берёт, как пешего.
/datum/unit_test/heretic_plague_mech_clog
	var/area/test_area
	var/saved_gravity

/datum/unit_test/heretic_plague_mech_clog/Destroy()
	if(test_area)
		test_area.has_gravity = saved_gravity
		test_area = null
	return ..()

/datum/unit_test/heretic_plague_mech_clog/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic(list(/datum/eldritch_knowledge/spell/plague_miasma))
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	test_area = get_area(run_loc_floor_bottom_left)
	saved_gravity = test_area.has_gravity
	test_area.has_gravity = STANDARD_GRAVITY
	var/mob/living/carbon/human/open_pilot = heretic_lead_test_crew(heretic_lead_test_spot(3, 2))
	var/mob/living/carbon/human/sealed_pilot = heretic_lead_test_crew(heretic_lead_test_spot(3, 4))
	var/obj/vehicle/sealed/mecha/open_mech = plague_test_mech(heretic_lead_test_spot(3, 2), open_pilot)
	var/obj/vehicle/sealed/mecha/sealed_mech = plague_test_mech(heretic_lead_test_spot(3, 4), sealed_pilot)
	open_mech.use_internal_tank = FALSE
	sealed_mech.use_internal_tank = TRUE
	var/obj/effect/heretic_plague_miasma/cloud = plague.miasma_burst(WEAKREF(user), heretic_lead_test_spot(3, 3))
	TEST_ASSERT(!QDELETED(cloud) && (get_turf(open_mech) in cloud.cells) && (get_turf(sealed_mech) in cloud.cells), "Оба меха стоят в облаке.")
	TEST_ASSERT_NOTNULL(plague.strain_of(open_pilot), "Пилот кабины без воздуха меха вдыхает облако, как пеший.")
	TEST_ASSERT(open_pilot.getToxLoss() >= HERETIC_PLAGUE_MIASMA_CLEAN_TOX, "Пилот кабины без воздуха меха травится, как пеший: [open_pilot.getToxLoss()].")
	TEST_ASSERT_NULL(plague.strain_of(sealed_pilot), "Кабина на воздухе меха бережёт пилота.")
	var/datum/component/heretic_plague_clog/clog = open_mech.GetComponent(/datum/component/heretic_plague_clog)
	TEST_ASSERT_NOTNULL(clog, "Облако забивает фильтры меха.")
	TEST_ASSERT_NOTNULL(sealed_mech.GetComponent(/datum/component/heretic_plague_clog), "Фильтры забивает и загерметизированному меху.")
	var/step_cost = movement_quantize_delay(open_mech.movedelay, world.tick_lag)
	open_mech.cell.charge = open_mech.cell.maxcharge
	open_mech.setDir(EAST)
	COOLDOWN_RESET(open_mech, cooldown_vehicle_move)
	TEST_ASSERT(open_mech.vehicle_move(EAST), "Засорённый мех шагает.")
	TEST_ASSERT_EQUAL(get_turf(open_mech), heretic_lead_test_spot(4, 2), "Мех сдвинулся на восток.")
	TEST_ASSERT(COOLDOWN_TIMELEFT(open_mech, cooldown_vehicle_move) >= step_cost * HERETIC_PLAGUE_MECH_CLOG_MULT - world.tick_lag, "Шаг засорённого меха вдвое дольше: [COOLDOWN_TIMELEFT(open_mech, cooldown_vehicle_move)] при штатных [step_cost].")
	var/obj/item/mecha_parts/mecha_equipment/drill/drill = allocate(/obj/item/mecha_parts/mecha_equipment/drill)
	drill.attach(open_mech)
	TEST_ASSERT(!(SEND_SIGNAL(open_mech, COMSIG_MECHA_EQUIPMENT_CLICK, open_pilot, user) & COMPONENT_CANCEL_EQUIPMENT_CLICK), "Первый выстрел засорённого меха проходит.")
	TIMER_COOLDOWN_START(open_mech, COOLDOWN_MECHA_EQUIPMENT, drill.equip_cooldown)
	TEST_ASSERT(heretic_lead_test_wait(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(plague_test_equipment_ready), open_mech), 3 SECONDS, "перезарядка оборудования"), "Штатная перезарядка оборудования кончается.")
	TEST_ASSERT(SEND_SIGNAL(open_mech, COMSIG_MECHA_EQUIPMENT_CLICK, open_pilot, user) & COMPONENT_CANCEL_EQUIPMENT_CLICK, "Засорённый мех перезаряжает оборудование вдвое дольше.")
	qdel(cloud)
	var/clear_at = clog.clogged_until
	TEST_ASSERT(clear_at > world.time && clear_at <= world.time + HERETIC_PLAGUE_MECH_CLOG_LINGER, "Засор держится не дольше [HERETIC_PLAGUE_MECH_CLOG_LINGER / (1 SECONDS)] секунд после облака: [clear_at - world.time].")
	TEST_ASSERT(heretic_lead_test_wait(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(plague_test_gone), clog), HERETIC_PLAGUE_MECH_CLOG_LINGER + 2 SECONDS, "прочистка фильтров"), "Без облака фильтры прочищаются.")
	TEST_ASSERT(world.time >= clear_at - world.tick_lag, "Засор не уходит раньше срока.")
	COOLDOWN_RESET(open_mech, cooldown_vehicle_move)
	open_mech.setDir(WEST)
	TEST_ASSERT(open_mech.vehicle_move(WEST), "Прочищенный мех шагает.")
	TEST_ASSERT(COOLDOWN_TIMELEFT(open_mech, cooldown_vehicle_move) <= step_cost, "Прочищенный мех шагает штатно: [COOLDOWN_TIMELEFT(open_mech, cooldown_vehicle_move)] при [step_cost].")
	TEST_ASSERT(!(SEND_SIGNAL(open_mech, COMSIG_MECHA_EQUIPMENT_CLICK, open_pilot, user) & COMPONENT_CANCEL_EQUIPMENT_CLICK), "Прочищенный мех пускает оборудование без задержки.")

/proc/plague_test_corpse(mob/living/carbon/human/body)
	var/list/corpses = plague_test_corpses(body)
	return length(corpses) ? corpses[1] : null

/// Гнилая плоть: труп носителя через 60 секунд вздувается и раз в 20 секунд заражает соседей; мешок и морг держат мор, святая вода, огонь и догнивание гасят рассадник.
/datum/unit_test/heretic_plague_corpse/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic(list(/datum/eldritch_knowledge/plague_flesh))
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/turf/grave = heretic_lead_test_spot(3, 2)
	var/mob/living/carbon/human/body = heretic_lead_test_crew(grave)
	var/mob/living/carbon/human/first = heretic_lead_test_crew(heretic_lead_test_spot(4, 2))
	var/mob/living/carbon/human/far = heretic_lead_test_crew(heretic_lead_test_spot(5, 2))
	plague.infect_host(body, 3)
	body.death()
	var/datum/component/heretic_plague_corpse/corpse = plague_test_corpse(body)
	TEST_ASSERT_NOTNULL(corpse, "Труп носителя с Гнилой плотью - будущий рассадник.")
	TEST_ASSERT(!corpse.bloated && abs(timeleft(corpse.pulse_timer) - HERETIC_PLAGUE_CORPSE_DELAY) <= 1 SECONDS, "Труп вздувается через [HERETIC_PLAGUE_CORPSE_DELAY / (1 SECONDS)] секунд.")
	TEST_ASSERT(!findtext(jointext(body.examine(far), " "), "вздулось"), "Свежий труп мор не выдаёт.")
	TEST_ASSERT_NULL(plague.strain_of(first), "Свежий труп ещё не заражает.")
	deltimer(corpse.pulse_timer)
	corpse.bloat()
	TEST_ASSERT(corpse.bloated, "Труп вздулся.")
	TEST_ASSERT(findtext(jointext(body.examine(far), " "), "вздулось и сочится"), "Осмотр показывает вздутый труп.")
	TEST_ASSERT_EQUAL(plague.strain_of(first)?.stage, 1, "Рассадник заражает соседа на стадии 1.")
	TEST_ASSERT_NULL(plague.strain_of(far), "Рассадник заражает только соседние клетки.")
	TEST_ASSERT(abs(timeleft(corpse.pulse_timer) - HERETIC_PLAGUE_CORPSE_PULSE) <= 1 SECONDS, "Следующий выброс через [HERETIC_PLAGUE_CORPSE_PULSE / (1 SECONDS)] секунд.")
	var/mob/living/carbon/human/second = heretic_lead_test_crew(heretic_lead_test_spot(3, 3))
	var/obj/structure/closet/body_bag/bag = allocate(/obj/structure/closet/body_bag, grave)
	body.forceMove(bag)
	corpse.pulse()
	TEST_ASSERT_NULL(plague.strain_of(second), "Мешок для трупов держит мор внутри.")
	var/obj/structure/bodycontainer/morgue/tray = allocate(/obj/structure/bodycontainer/morgue, heretic_lead_test_spot(0, 0))
	body.forceMove(tray)
	TEST_ASSERT(corpse.contained(), "Ящик морга держит мор внутри.")
	body.forceMove(grave)
	corpse.pulse()
	TEST_ASSERT_EQUAL(plague.strain_of(second)?.stage, 1, "Достали из морга - труп снова заражает.")
	var/mob/living/carbon/human/crowd = heretic_lead_test_crew(heretic_lead_test_spot(2, 3))
	plague_test_census(plague, 1)
	plague.infect_host(heretic_lead_test_crew(heretic_lead_test_spot(0, 4)), 1)
	TEST_ASSERT(!plague.has_room(), "Штамм на пределе: носителей [plague.living_host_count()] из [plague.host_limit()].")
	corpse.pulse()
	TEST_ASSERT_NULL(plague.strain_of(crowd), "Предел носителей держит и рассадник.")
	plague_test_census(plague, 100)
	corpse.rotten_at = world.time
	corpse.pulse()
	TEST_ASSERT(QDELETED(corpse) && !plague_test_corpse(body), "Через [HERETIC_PLAGUE_CORPSE_LIFETIME / (1 MINUTES)] минут труп догнивает.")
	for(var/reagent_type in list(/datum/reagent/water/holywater, /datum/reagent/space_cleaner))
		var/mob/living/carbon/human/washed = heretic_lead_test_crew(heretic_lead_test_spot(5, 5))
		plague.infect_host(washed, 2)
		washed.death()
		var/datum/component/heretic_plague_corpse/washed_corpse = plague_test_corpse(washed)
		TEST_ASSERT_NOTNULL(washed_corpse, "Труп носителя - будущий рассадник.")
		plague_test_splash(washed, reagent_type, 10)
		TEST_ASSERT(QDELETED(washed_corpse), "[reagent_type] гасит рассадник.")
	var/mob/living/carbon/human/burnt = heretic_lead_test_crew(heretic_lead_test_spot(4, 4))
	plague.infect_host(burnt, 2)
	burnt.death()
	var/datum/component/heretic_plague_corpse/burnt_corpse = plague_test_corpse(burnt)
	burnt.fire_stacks = 5
	burnt.IgniteMob()
	TEST_ASSERT(burnt.on_fire && QDELETED(burnt_corpse), "Огонь гасит рассадник.")
	burnt.ExtinguishMob()
	var/mob/living/carbon/human/revived = heretic_lead_test_crew(heretic_lead_test_spot(5, 4))
	plague.infect_host(revived, 2)
	revived.death()
	var/datum/component/heretic_plague_corpse/revived_corpse = plague_test_corpse(revived)
	revived.revive(full_heal = TRUE, admin_revive = TRUE)
	TEST_ASSERT(QDELETED(revived_corpse), "Оживший носитель больше не рассадник.")
	var/mob/living/carbon/human/cured = heretic_lead_test_crew(heretic_lead_test_spot(4, 5))
	plague.infect_host(cured, 3)
	plague.strain_of(cured).cure()
	cured.death()
	TEST_ASSERT_NULL(plague_test_corpse(cured), "Вылеченный до смерти рассадником не станет.")

/proc/plague_test_melee_ready(obj/vehicle/sealed/mecha/mech)
	return !TIMER_COOLDOWN_CHECK(mech, COOLDOWN_MECHA_MELEE_ATTACK)

/proc/plague_test_clog_equipment_timed(datum/component/heretic_plague_clog/clog)
	return clog.equipment_ready_at > 0

/proc/plague_test_time_reached(time)
	return world.time >= time

/// Бур не запирает засорённый мех на время бурения, удары манипуляторами вдвое реже, мех, въехавший в стоящее облако, вязнет.
/datum/unit_test/heretic_plague_mech_clog_tools
	var/area/test_area
	var/saved_gravity

/datum/unit_test/heretic_plague_mech_clog_tools/Destroy()
	if(test_area)
		test_area.has_gravity = saved_gravity
		test_area = null
	return ..()

/datum/unit_test/heretic_plague_mech_clog_tools/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic(list(/datum/eldritch_knowledge/spell/plague_miasma))
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	test_area = get_area(run_loc_floor_bottom_left)
	saved_gravity = test_area.has_gravity
	test_area.has_gravity = STANDARD_GRAVITY
	var/mob/living/carbon/human/pilot = heretic_lead_test_crew(heretic_lead_test_spot(3, 2))
	var/obj/vehicle/sealed/mecha/mech = plague_test_mech(heretic_lead_test_spot(3, 2), pilot)
	mech.cell.charge = mech.cell.maxcharge
	var/obj/item/mecha_parts/mecha_equipment/drill/drill = allocate(/obj/item/mecha_parts/mecha_equipment/drill)
	drill.attach(mech)
	mech.selected = drill
	TEST_ASSERT(heretic_plague_clog_mech(mech, user, 30 SECONDS), "Фильтры меха забиты.")
	var/datum/component/heretic_plague_clog/clog = mech.GetComponent(/datum/component/heretic_plague_clog)
	var/obj/structure/closet/crate/rock = allocate(/obj/structure/closet/crate, heretic_lead_test_spot(4, 2))
	rock.max_integrity = 100000
	rock.obj_integrity = 100000
	mech.setDir(EAST)
	mech.on_mouseclick(pilot, rock, "")
	TEST_ASSERT(heretic_lead_test_wait(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(plague_test_time_reached), world.time + drill.equip_cooldown + 2 SECONDS), drill.equip_cooldown + 3 SECONDS, "бурение"), "Мех бурит.")
	TEST_ASSERT(drill.is_drilling, "Бур всё ещё бурит.")
	qdel(rock)
	TEST_ASSERT(heretic_lead_test_wait(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(plague_test_clog_equipment_timed), clog), drill.equip_cooldown + 2 SECONDS, "перезарядка бура"), "После бурения бур перезаряжается.")
	TEST_ASSERT(clog.equipment_ready_at - world.time <= drill.equip_cooldown * (HERETIC_PLAGUE_MECH_CLOG_MULT - 1) + world.tick_lag, "Засор добавляет не больше штатной перезарядки бура, а не время бурения: [clog.equipment_ready_at - world.time] при [drill.equip_cooldown].")
	mech.selected = null
	var/turf/front = heretic_lead_test_spot(3, 3)
	mech.setDir(NORTH)
	mech.on_mouseclick(pilot, front, "")
	TEST_ASSERT(TIMER_COOLDOWN_CHECK(mech, COOLDOWN_MECHA_MELEE_ATTACK), "Первый удар манипулятором проходит.")
	TEST_ASSERT(heretic_lead_test_wait(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(plague_test_melee_ready), mech), mech.melee_cooldown + 2 SECONDS, "замах манипулятора"), "Штатный замах манипулятора кончается.")
	TEST_ASSERT(clog.melee_ready_at > world.time && clog.melee_ready_at - world.time <= mech.melee_cooldown * (HERETIC_PLAGUE_MECH_CLOG_MULT - 1) + world.tick_lag, "Засор добавляет к замаху ещё столько же: [clog.melee_ready_at - world.time] при [mech.melee_cooldown].")
	mech.on_mouseclick(pilot, front, "")
	TEST_ASSERT(!TIMER_COOLDOWN_CHECK(mech, COOLDOWN_MECHA_MELEE_ATTACK), "Засорённый мех бьёт манипулятором вдвое реже.")
	TEST_ASSERT(heretic_lead_test_wait(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(plague_test_time_reached), clog.melee_ready_at), mech.melee_cooldown + 2 SECONDS, "засорный замах"), "Засорный замах кончается.")
	mech.on_mouseclick(pilot, front, "")
	TEST_ASSERT(TIMER_COOLDOWN_CHECK(mech, COOLDOWN_MECHA_MELEE_ATTACK), "После засорного замаха удар проходит.")
	var/mob/living/carbon/human/late_pilot = heretic_lead_test_crew(heretic_lead_test_spot(4, 5))
	var/obj/vehicle/sealed/mecha/late_mech = plague_test_mech(heretic_lead_test_spot(4, 5), late_pilot)
	late_mech.cell.charge = late_mech.cell.maxcharge
	var/obj/effect/heretic_plague_miasma/cloud = plague.miasma_burst(WEAKREF(user), heretic_lead_test_spot(1, 5))
	TEST_ASSERT(!QDELETED(cloud) && !(get_turf(late_mech) in cloud.cells) && (heretic_lead_test_spot(3, 5) in cloud.cells) && !(get_turf(mech) in cloud.cells), "Мех стоит у края облака.")
	TEST_ASSERT_NULL(late_mech.GetComponent(/datum/component/heretic_plague_clog), "Мех вне облака не засорён.")
	late_mech.setDir(WEST)
	COOLDOWN_RESET(late_mech, cooldown_vehicle_move)
	TEST_ASSERT(late_mech.vehicle_move(WEST), "Мех въезжает в облако.")
	TEST_ASSERT_EQUAL(get_turf(late_mech), heretic_lead_test_spot(3, 5), "Мех в облаке.")
	TEST_ASSERT_NOTNULL(late_mech.GetComponent(/datum/component/heretic_plague_clog), "Мех, въехавший в стоящее облако, засорён.")
	qdel(cloud)

/proc/plague_test_corpses(mob/living/carbon/human/body)
	. = list()
	for(var/datum/component/heretic_plague_corpse/corpse in body.GetComponents(/datum/component/heretic_plague_corpse))
		. += corpse

/datum/unit_test/proc/plague_test_dead_host(datum/eldritch_knowledge/base_plague/plague, turf/spot)
	var/mob/living/carbon/human/body = heretic_lead_test_crew(spot)
	plague.infect_host(body, 3)
	body.death()
	return body

/proc/plague_test_reports(obj/item/radio/headset/plague_test_spy/spy)
	. = list()
	for(var/line in spy.heard)
		if(findtext(line, "тела умершего"))
			. += line

/// Сколько оверлеев state телу дал последний update_icon.
/proc/plague_test_shown(atom/body, state)
	. = 0
	var/list/shown = islist(body.managed_overlays) ? body.managed_overlays : list(body.managed_overlays)
	for(var/mutable_appearance/overlay as anything in shown)
		if(overlay?.icon_state == state)
			.++

/// Над трупом носителя мухи только у вздутого рассадника, а пол под трупом гасит рассадник и после перестройки клетки.
/datum/unit_test/heretic_plague_corpse_flies_floor/Run()
	allocated += new /datum/heretic_test_station_level(run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = plague_test_heretic(list(/datum/eldritch_knowledge/plague_flesh))
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/mob/living/carbon/human/body = heretic_lead_test_crew(heretic_lead_test_spot(3, 3))
	plague.infect_host(body, 3)
	body.update_icon()
	TEST_ASSERT_EQUAL(plague_test_shown(body, "host_flies"), 1, "Над живым носителем стадии 3 кружит муха.")
	body.death()
	TEST_ASSERT_EQUAL(plague_test_shown(body, "host_flies"), 0, "Свежий труп носителя без мух болезни.")
	TEST_ASSERT_EQUAL(plague_test_shown(body, "bubo_1"), 1, "Бубоны на трупе остаются.")
	var/list/seen = list()
	SEND_SIGNAL(body, COMSIG_PARENT_EXAMINE, body, seen)
	var/seen_text = jointext(seen, " ")
	TEST_ASSERT(findtext(seen_text, "вздутия") && !findtext(seen_text, "мух"), "Осмотр свежего трупа не говорит о мухах: [seen_text]")
	var/list/corpses = plague_test_corpses(body)
	TEST_ASSERT_EQUAL(length(corpses), 1, "Труп носителя - будущий рассадник.")
	var/datum/component/heretic_plague_corpse/corpse = corpses[1]
	deltimer(corpse.pulse_timer)
	corpse.bloat()
	TEST_ASSERT_EQUAL(plague_test_shown(body, "host_flies"), 1, "Над вздутым трупом мухи рассадника, одни.")
	var/turf/floor = get_turf(body)
	var/floor_type = floor.type
	floor = floor.ChangeTurf(floor_type == /turf/open/floor/plating ? /turf/open/floor/plasteel : /turf/open/floor/plating)
	var/list/budget = new_wait_budget(1 SECONDS, "подписка рассадника на новый пол")
	while(!QDELETED(corpse))
		SEND_SIGNAL(floor, COMSIG_COMPONENT_CLEAN_ACT, CLEAN_MEDIUM)
		if(QDELETED(corpse) || !wait_budget_tick(budget))
			break
	TEST_ASSERT(QDELETED(corpse), "Мытьё перестроенного пола под трупом гасит рассадник.")
	TEST_ASSERT_EQUAL(plague_test_shown(body, "host_flies"), 0, "Погашенный рассадник уносит мух.")
	floor.ChangeTurf(floor_type)

/// У каждого штамма свой рассадник, мешок не выдаёт запертый труп за разносчика, мухи видны без осмотра, медбей узнаёт отсек, мыло, швабра, душ, нулевой жезл и библия гасят рассадник.
/datum/unit_test/heretic_plague_corpse_care/Run()
	allocated += new /datum/heretic_test_station_level(run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = plague_test_heretic(list(/datum/eldritch_knowledge/plague_flesh))
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/datum/antagonist/heretic/rival = plague_test_heretic(list(/datum/eldritch_knowledge/plague_flesh))
	var/datum/eldritch_knowledge/base_plague/rival_plague = plague_test_knowledge(rival)
	var/obj/machinery/announcement_system/announcer = allocate(/obj/machinery/announcement_system, heretic_lead_test_spot(6, 6))
	announcer.machine_stat = NONE
	qdel(announcer.radio)
	var/obj/item/radio/headset/plague_test_spy/spy = new(announcer)
	announcer.radio = spy
	GLOB.announcement_systems -= announcer
	GLOB.announcement_systems.Insert(1, announcer)
	var/mob/living/carbon/human/medic = allocate(/mob/living/carbon/human, heretic_lead_test_spot(0, 5))
	TEST_ASSERT(medic.equip_to_slot_if_possible(allocate(/obj/item/radio/headset/headset_med), ITEM_SLOT_EARS_LEFT), "Медик надевает гарнитуру медбея.")
	medic.mock_client = new /datum/client_interface
	var/turf/grave = heretic_lead_test_spot(3, 2)
	var/mob/living/carbon/human/body = heretic_lead_test_crew(grave)
	plague.infect_host(body, 3)
	rival_plague.infect_host(body, 3)
	body.death()
	var/list/corpses = plague_test_corpses(body)
	TEST_ASSERT_EQUAL(length(corpses), 2, "Труп с двумя штаммами - рассадник каждого.")
	plague.on_host_died(body)
	TEST_ASSERT_EQUAL(length(plague_test_corpses(body)), 2, "Тот же штамм второго рассадника на трупе не заводит.")
	var/datum/component/heretic_plague_corpse/corpse
	for(var/datum/component/heretic_plague_corpse/each as anything in corpses)
		if(each.strain_serial == plague.strain.strain_serial)
			corpse = each
	TEST_ASSERT_NOTNULL(corpse, "Рассадник своего штамма найден.")
	var/list/shown = list()
	corpse.on_overlays(body, shown)
	TEST_ASSERT_EQUAL(length(shown), 0, "Свежий труп мух не показывает.")
	var/obj/structure/closet/body_bag/bag = allocate(/obj/structure/closet/body_bag, grave)
	body.forceMove(bag)
	deltimer(corpse.pulse_timer)
	corpse.bloat()
	TEST_ASSERT(corpse.bloated && !corpse.released, "Вздутый труп в мешке заперт и мор не выпускает.")
	shown = list()
	corpse.on_overlays(body, shown)
	var/mutable_appearance/flies = length(shown) ? shown[1] : null
	TEST_ASSERT(flies?.icon_state == "host_flies", "Над вздутым трупом видны мухи без осмотра.")
	body.forceMove(grave)
	var/mob/living/carbon/human/neighbor = heretic_lead_test_crew(heretic_lead_test_spot(4, 2))
	corpse.pulse()
	TEST_ASSERT(corpse.released && plague.strain_of(neighbor), "Из мешка труп выпускает мор и заражает соседа.")
	var/list/reports = plague_test_reports(spy)
	TEST_ASSERT_EQUAL(length(reports), 1, "Медбей узнаёт о трупе, заразившем живого.")
	var/report = length(reports) ? reports[1] : ""
	TEST_ASSERT(findtext(report, "[RADIO_CHANNEL_MEDICAL]: ") == 1 && findtext(report, get_area_name(grave, TRUE)), "Сводка на медканал называет отсек: [report]")
	TEST_ASSERT(!findtext(report, body.real_name) && !findtext(report, neighbor.real_name) && !findtext(report, "еретик"), "Сводка без имён: [report]")
	heretic_lead_test_crew(heretic_lead_test_spot(2, 2))
	corpse.pulse()
	TEST_ASSERT_EQUAL(length(plague_test_reports(spy)), 1, "Тот же труп второй раз медбею не сообщает.")
	TEST_ASSERT(!plague.report_corpse(grave), "Сводки о трупах не чаще раза в [HERETIC_PLAGUE_CORPSE_REPORT_GAP / (1 SECONDS)] секунд.")
	SEND_SIGNAL(body, COMSIG_COMPONENT_CLEAN_ACT, CLEAN_MEDIUM)
	TEST_ASSERT(!length(plague_test_corpses(body)), "Мыло гасит рассадники всех штаммов.")
	medic.mock_client = null
	var/mob/living/carbon/human/cleaner = heretic_lead_test_crew(heretic_lead_test_spot(5, 4))
	var/mob/living/carbon/human/mopped = plague_test_dead_host(plague, heretic_lead_test_spot(5, 5))
	TEST_ASSERT_EQUAL(length(plague_test_corpses(mopped)), 1, "Труп носителя - будущий рассадник.")
	var/obj/item/mop/mop = allocate(/obj/item/mop)
	mop.reagents.add_reagent(/datum/reagent/water, 5)
	mop.clean(get_turf(mopped), cleaner)
	TEST_ASSERT(!length(plague_test_corpses(mopped)), "Швабра по полу под трупом гасит рассадник.")
	var/mob/living/carbon/human/showered = plague_test_dead_host(plague, heretic_lead_test_spot(5, 3))
	var/obj/machinery/shower/shower = allocate(/obj/machinery/shower, get_turf(showered))
	shower.wash_mob(showered)
	TEST_ASSERT(!length(plague_test_corpses(showered)), "Душ гасит рассадник.")
	var/mob/living/carbon/human/blessed = plague_test_dead_host(plague, heretic_lead_test_spot(4, 4))
	var/obj/item/nullrod/rod = allocate(/obj/item/nullrod)
	TEST_ASSERT(cleaner.put_in_active_hand(rod), "Уборщик берёт нулевой жезл.")
	rod.melee_attack_chain(cleaner, blessed)
	TEST_ASSERT(!length(plague_test_corpses(blessed)), "Нулевой жезл гасит рассадник.")
	TEST_ASSERT_EQUAL(blessed.getBruteLoss(), 0, "Жезл не бьёт труп, а гасит мор.")
	cleaner.dropItemToGround(rod)
	var/mob/living/carbon/human/prayed = plague_test_dead_host(plague, heretic_lead_test_spot(4, 5))
	var/obj/item/storage/book/bible/bible = allocate(/obj/item/storage/book/bible)
	TEST_ASSERT(cleaner.put_in_active_hand(bible), "Уборщик берёт библию.")
	bible.melee_attack_chain(cleaner, prayed)
	TEST_ASSERT(!length(plague_test_corpses(prayed)), "Библия гасит рассадник.")
