/datum/unit_test/species_effects_lifecycle
	abstract_type = /datum/unit_test/species_effects_lifecycle

/datum/unit_test/species_effects_lifecycle/nested_change
	var/felinid_losses = 0
	var/change_on_loss = FALSE

/datum/unit_test/species_effects_lifecycle/nested_change/proc/change_again(mob/living/carbon/human/body, datum/species/gained)
	SIGNAL_HANDLER
	if(istype(gained, /datum/species/human/felinid))
		body.set_species(/datum/species/arachnid)

/datum/unit_test/species_effects_lifecycle/nested_change/proc/count_loss(mob/living/carbon/human/body, datum/species/lost)
	SIGNAL_HANDLER
	if(istype(lost, /datum/species/human/felinid))
		felinid_losses++
		if(change_on_loss)
			change_on_loss = FALSE
			body.set_species(/datum/species/arachnid)

/datum/unit_test/species_effects_lifecycle/nested_change/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	RegisterSignal(body, COMSIG_SPECIES_GAIN, PROC_REF(change_again))
	RegisterSignal(body, COMSIG_SPECIES_LOSS, PROC_REF(count_loss))
	body.set_species(/datum/species/human/felinid)
	UnregisterSignal(body, COMSIG_SPECIES_GAIN)
	TEST_ASSERT_EQUAL(felinid_losses, 1, "Вложенная смена вида должна один раз снять эффекты фелинида.")
	TEST_ASSERT(istype(body.dna.species, /datum/species/arachnid), "Внешняя смена вида затёрла результат вложенной.")
	TEST_ASSERT(istype(body.get_language_holder(), /datum/language_holder/arachnid), "Внешний вызов вернул языки промежуточного вида.")
	body.set_species(/datum/species/human/felinid)
	change_on_loss = TRUE
	body.set_species(/datum/species/human)
	TEST_ASSERT_EQUAL(felinid_losses, 2, "Вложенная смена при снятии повторно вызвала потерю вида.")
	TEST_ASSERT(body.dna.species.type == /datum/species/human && !body.dna.losing_species, "Смена во время снятия прервала переход к человеку.")
	TEST_ASSERT_NULL(locate(/datum/action/innate/spin_web) in body.actions, "Отменённый переход оставил действия арахнида.")
	body.set_species(/datum/species/human/felinid)
	change_on_loss = TRUE
	qdel(body.dna)
	TEST_ASSERT_EQUAL(felinid_losses, 3, "При удалении ДНК нарушена однократная очистка вида.")
	TEST_ASSERT_NULL(body.dna, "Вложенная смена прервала удаление ДНК.")
	TEST_ASSERT_NULL(locate(/datum/action/innate/spin_web) in body.actions, "При удалении ДНК выданы действия нового вида.")
	UnregisterSignal(body, COMSIG_SPECIES_LOSS)

/datum/unit_test/species_effects_lifecycle/arachnid/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	var/datum/quirk/arachnid/quirk = allocate(/datum/quirk/arachnid, body)
	var/datum/action/innate/spin_web/quirk_web = locate() in body.actions
	var/datum/action/innate/spin_cocoon/quirk_cocoon = locate() in body.actions
	TEST_ASSERT(quirk_web && quirk_cocoon, "Квирк не выдал обе способности человеку.")
	other.set_species(/datum/species/arachnid)
	var/datum/action/innate/spin_web/other_web = locate() in other.actions
	var/datum/action/innate/spin_cocoon/other_cocoon = locate() in other.actions
	TEST_ASSERT(other_web && other_cocoon, "Второе тело не получило расовые действия.")
	body.set_species(/datum/species/arachnid)
	var/obj/item/organ/spinneret/gland = body.getorganslot(ORGAN_SLOT_SPINNERET)
	var/datum/action/innate/spin_web/web = locate() in gland.weaving_actions
	var/datum/action/innate/spin_cocoon/cocoon = locate() in gland.weaving_actions
	TEST_ASSERT((web in body.actions) && (cocoon in body.actions), "Железа не выдала собственные действия.")
	body.set_nutrition(NUTRITION_LEVEL_FULL)
	cocoon.Activate()
	TEST_ASSERT(cocoon.signal_procs?[body]?[COMSIG_MOB_ALTCLICKON] && length(cocoon.active_timers), "Кокон не начал ждать выбора цели и восстановления паутины.")
	body.set_species(/datum/species/arachnid)
	TEST_ASSERT_EQUAL(body.getorganslot(ORGAN_SLOT_SPINNERET), gland, "Совместимая форма заменила физическую железу.")
	TEST_ASSERT(!cocoon.web_ready && cocoon.signal_procs?[body]?[COMSIG_MOB_ALTCLICKON], "Смена формы обошла восстановление паутины или сбросила выбор цели.")
	body.set_species(/datum/species/human)
	TEST_ASSERT_EQUAL(body.getorganslot(ORGAN_SLOT_SPINNERET), gland, "Квирк не сохранил физическую железу при выходе из вида.")
	TEST_ASSERT((web in body.actions) && (cocoon in body.actions), "Человек потерял действия существующей железы.")
	body.set_species(/datum/species/arachnid)
	body.remove_quirk(/datum/quirk/arachnid)
	TEST_ASSERT(QDELETED(quirk), "Квирк не удалён.")
	TEST_ASSERT((web in body.actions) && (cocoon in body.actions), "Удаление квирка забрало действия общей железы.")
	gland.fully_heal_organ(TRUE)
	gland.next_cocoon_use = 0
	cocoon.web_ready = TRUE
	cocoon.Activate()
	TEST_ASSERT(length(cocoon.active_timers), "Перед удалением тела у кокона должен быть активный таймер.")
	qdel(body)
	TEST_ASSERT(QDELETED(web) && QDELETED(cocoon) && !length(cocoon.active_timers) && !length(cocoon.signal_procs), "Расовые действия пережили удаление тела.")
	TEST_ASSERT((other_web in other.actions) && (other_cocoon in other.actions), "Удаление первого тела затронуло второго арахнида.")

/datum/unit_test/species_effects_lifecycle/arachnid_transfer/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	var/datum/quirk/arachnid/quirk = allocate(/datum/quirk/arachnid, body)
	var/datum/action/innate/spin_cocoon/cocoon = locate() in body.actions
	TEST_ASSERT_NOTNULL(cocoon, "Квирк не выдал действие кокона.")
	body.set_nutrition(NUTRITION_LEVEL_FULL)
	cocoon.Activate()
	var/obj/item/crowbar/subject = allocate(/obj/item/crowbar)
	SEND_SIGNAL(body, COMSIG_MOB_ALTCLICKON, subject)
	TEST_ASSERT(LAZYFIND(body.do_afters, subject), "После выбора цели не началось плетение.")
	quirk.transfer_mob(other)
	TEST_ASSERT(wait_for_var(body, NAMEOF(body, do_afters), null), "Передача квирка не прервала плетение на старом теле.")
	TEST_ASSERT_EQUAL(subject.loc, run_loc_floor_bottom_left, "После переноса квирка предмет попал в кокон.")
	TEST_ASSERT(QDELETED(cocoon) && !length(cocoon.signal_procs) && !length(cocoon.active_timers), "Старое тело осталось в режиме выбора цели после переноса железы.")
	TEST_ASSERT_NULL(locate(/datum/action/innate/spin_web) in body.actions, "На старом теле осталось плетение паутины.")
	TEST_ASSERT(locate(/datum/action/innate/spin_web) in other.actions, "Новое тело не получило плетение паутины.")
	TEST_ASSERT(locate(/datum/action/innate/spin_cocoon) in other.actions, "Новое тело не получило кокон.")

/datum/unit_test/species_effects_lifecycle/jelly_actions/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/list/external_actions = list(
		allocate(/datum/action/innate/alter_form/unrestricted),
		allocate(/datum/action/innate/slime_washing),
		allocate(/datum/action/innate/slime_hydrophobia),
		allocate(/datum/action/innate/core_signal),
	)
	for(var/datum/action/external as anything in external_actions)
		external.Grant(body)
	body.set_species(/datum/species/jelly/slime)
	var/datum/species/jelly/slime/slime = body.dna.species
	var/list/common_types = list(/datum/action/innate/alter_form, /datum/action/innate/slime_washing, /datum/action/innate/slime_hydrophobia, /datum/action/innate/core_signal)
	TEST_ASSERT_EQUAL(length(slime.species_actions), length(common_types), "Неверное число общих действий слайма.")
	for(var/datum/action/common as anything in slime.species_actions)
		TEST_ASSERT((common.type in common_types) && !common.target, "У общего действия слайма изменился тип или цель для закреплённой кнопки.")
		common_types -= common.type
	var/list/slime_actions = slime.species_actions + list(slime.slime_split, slime.swap_body)
	for(var/datum/action/granted as anything in slime_actions)
		TEST_ASSERT(granted && granted.owner == body && (granted in body.actions) && !(granted in external_actions), "Слайм не выдал собственное действие.")
	body.blood_volume = BLOOD_VOLUME_SLIME_SPLIT
	INVOKE_ASYNC(slime.slime_split, TYPE_PROC_REF(/datum/action/innate/split_body, Activate))
	TEST_ASSERT(body.mob_transforming && LAZYFIND(body.do_afters, body), "Слайм не начал деление.")
	body.set_species(/datum/species/jelly/luminescent)
	TEST_ASSERT_NULL(slime.species_actions, "Прежний подвид сохранил ссылки на общие действия.")
	for(var/datum/action/removed as anything in slime_actions)
		TEST_ASSERT(QDELETED(removed) && !removed.owner && !length(removed.signal_procs), "Смена подвида оставила действие прежнего слайма или его подписки.")
	TEST_ASSERT(wait_for_var(body, NAMEOF(body, do_afters), null) && !body.mob_transforming, "Смена подвида не прервала деление слайма.")
	var/datum/species/jelly/luminescent/luminescent = body.dna.species
	TEST_ASSERT_EQUAL(length(luminescent.species_actions), length(external_actions), "После смены подвида часть общих действий не выдана заново.")
	for(var/datum/action/new_common as anything in luminescent.species_actions)
		TEST_ASSERT_NULL(new_common.target, "После смены подвида изменилась цель закреплённой кнопки.")
	var/obj/effect/dummy/luminescent_glow/glow = luminescent.glow
	var/list/extract_actions = list(luminescent.integrate_extract, luminescent.extract_minor, luminescent.extract_major)
	for(var/datum/action/extract_action as anything in extract_actions)
		TEST_ASSERT(extract_action && (extract_action in body.actions), "Светящийся слайм не получил действие экстракта.")
	var/obj/item/slime_extract/yellow/extract = allocate(/obj/item/slime_extract/yellow)
	TEST_ASSERT(glow && body.put_in_active_hand(extract), "Не удалось подготовить светящегося слайма с экстрактом.")
	luminescent.integrate_extract.Activate()
	TEST_ASSERT_EQUAL(body.get_anatomy_item(ORGAN_SLOT_SLIME_EXTRACT), extract, "Слайм не встроил экстракт.")
	body.set_species(/datum/species/human)
	TEST_ASSERT_EQUAL(extract.loc, get_turf(body), "При потере вида встроенный экстракт не выпал на пол.")
	luminescent.update_glow(body)
	TEST_ASSERT(QDELETED(glow) && !luminescent.glow && !body.get_organ_socket(ORGAN_SLOT_SLIME_EXTRACT), "После смены вида осталось свечение или гнездо экстракта.")
	for(var/datum/action/removed_extract as anything in extract_actions)
		TEST_ASSERT(QDELETED(removed_extract) && !removed_extract.owner, "Действие экстракта пережило смену вида.")
	for(var/datum/action/preserved as anything in external_actions)
		TEST_ASSERT(preserved.owner == body && (preserved in body.actions), "При смене вида потеряно стороннее действие слайма.")

/datum/unit_test/species_effects_lifecycle/stargazer_links/Run()
	var/mob/living/carbon/human/first_body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/second_body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/listener = allocate(/mob/living/carbon/human)
	first_body.set_species(/datum/species/jelly/stargazer)
	second_body.set_species(/datum/species/jelly/stargazer)
	var/datum/species/jelly/stargazer/first = first_body.dna.species
	var/datum/species/jelly/stargazer/second = second_body.dna.species
	TEST_ASSERT(first.link_mob(listener) && second.link_mob(listener), "Слушатель не подключился к обеим сетям.")
	TEST_ASSERT(!first.link_mob(listener), "Сеть приняла повторную связь с тем же слушателем.")
	TEST_ASSERT(length(first.linked_mobs) == 2 && length(second.linked_mobs) == 2, "Каждая сеть должна выдать по действию владельцу и слушателю.")
	var/datum/action/innate/linked_speech/first_link = first.linked_mobs[listener]
	var/datum/action/innate/linked_speech/second_link = second.linked_mobs[listener]
	TEST_ASSERT(first_link != second_link && (first_link in listener.actions) && (second_link in listener.actions), "Две сети не выдали независимые действия связи.")
	TEST_ASSERT(first_link.can_send(listener) && second_link.can_send(listener), "Слушатель не может говорить в обеих сетях.")
	first_link.Grant(second_body)
	TEST_ASSERT(first_link.can_send(listener) && !(first_link in second_body.actions), "Перевыдача кнопки передала чужую связь.")
	first_link.Remove(listener)
	TEST_ASSERT(QDELETED(first_link) && !first.linked_mobs[listener] && !first.signal_procs?[listener] && second_link.can_send(listener), "Снятие действия нарушило границы двух сетей.")
	TEST_ASSERT(first.link_mob(listener), "Повторное подключение после снятия кнопки не удалось.")
	first_link = first.linked_mobs[listener]
	qdel(first_link)
	TEST_ASSERT(!first.linked_mobs[listener] && !first.signal_procs?[listener] && second_link.can_send(listener), "Удаление кнопки сохранило старую связь или задело соседнюю сеть.")
	TEST_ASSERT(first.link_mob(listener), "Повторное подключение после удаления кнопки не удалось.")
	first_link = first.linked_mobs[listener]
	first_body.set_stat(DEAD)
	TEST_ASSERT(QDELETED(first_link) && !length(first.linked_mobs) && !first.link_mob(listener) && second_link.can_send(listener), "Смерть владельца не закрыла ровно его сеть.")
	first_body.set_stat(CONSCIOUS)
	var/datum/action/innate/linked_speech/restored = first.linked_mobs[first_body]
	TEST_ASSERT(restored?.can_send(first_body) && length(first.linked_mobs) == 1 && !first.linked_mobs[listener], "Оживление должно восстановить только канал владельца.")
	TEST_ASSERT(first.link_mob(listener), "Сеть после оживления недоступна.")
	first_link = first.linked_mobs[listener]
	first_body.set_species(/datum/species/human)
	TEST_ASSERT(!first.slimelink_owner && !length(first.linked_mobs) && !first.signal_procs?[listener], "После смены вида владельца сохранились участники или подписки сети.")
	TEST_ASSERT(QDELETED(first_link) && !(first_link in listener.actions), "У слушателя осталось действие закрытой сети.")
	TEST_ASSERT((second_link in listener.actions) && second_link.can_send(listener), "Закрытие первой сети оборвало связь со второй.")
	first_body.set_species(/datum/species/jelly/stargazer)
	first = first_body.dna.species
	TEST_ASSERT(first.link_mob(listener) && length(first.linked_mobs) == 2, "Не удалось подключить слушателя к новой сети.")
	first_link = first.linked_mobs[listener]
	qdel(listener)
	TEST_ASSERT(QDELETED(first_link) && QDELETED(second_link), "Действия обеих сетей должны удаляться вместе со слушателем.")
	for(var/datum/species/jelly/stargazer/network as anything in list(first, second))
		TEST_ASSERT(!network.signal_procs?[listener], "Сеть сохранила подписку на удалённого слушателя.")
		TEST_ASSERT(length(network.linked_mobs) == 1 && network.linked_mobs[1] == network.slimelink_owner, "После удаления слушателя в сети должен остаться только владелец.")
		var/datum/action/innate/linked_speech/owner_link = network.linked_mobs[network.slimelink_owner]
		TEST_ASSERT(owner_link.can_send(network.slimelink_owner), "Удаление слушателя прервало связь владельца с собственной сетью.")

/datum/unit_test/species_effects_lifecycle/jelly_nested/proc/change_again(mob/living/carbon/human/body, datum/species/gained)
	SIGNAL_HANDLER
	if(istype(gained, /datum/species/jelly))
		body.set_species(/datum/species/human)

/datum/unit_test/species_effects_lifecycle/jelly_nested/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	RegisterSignal(body, COMSIG_SPECIES_GAIN, PROC_REF(change_again))
	for(var/species_type in list(/datum/species/jelly/slime, /datum/species/jelly/luminescent, /datum/species/jelly/stargazer))
		body.set_species(species_type)
		TEST_ASSERT(body.dna.species.type == /datum/species/human && !("slime" in body.faction), "Вложенная смена вида оставила свойства [species_type].")
		TEST_ASSERT_NULL(locate(/datum/action/innate/alter_form) in body.actions, "Отменённая смена вида выдала изменение формы.")
		TEST_ASSERT_NULL(locate(/datum/action/innate/split_body) in body.actions, "Отменённая смена вида выдала деление.")
		TEST_ASSERT_NULL(locate(/datum/action/innate/integrate_extract) in body.actions, "Отменённая смена вида выдала поглощение экстракта.")
		TEST_ASSERT_NULL(locate(/datum/action/innate/link_minds) in body.actions, "Отменённая смена вида выдала соединение разумов.")
		TEST_ASSERT_NULL(locate(/datum/action/innate/linked_speech) in body.actions, "Отменённая смена вида оставила связь с сетью.")
	UnregisterSignal(body, COMSIG_SPECIES_GAIN)

/datum/unit_test/species_effects_lifecycle/nightmare/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/action/cooldown/nightmare/darkness/external_darkness = allocate(/datum/action/cooldown/nightmare/darkness)
	external_darkness.Grant(body)
	var/obj/effect/proc_holder/spell/targeted/shadowwalk/external_walk = allocate(/obj/effect/proc_holder/spell/targeted/shadowwalk)
	body.AddSpell(external_walk)
	var/previous_spells = length(body.mob_spell_list)
	body.set_species(/datum/species/shadow/nightmare)
	var/datum/species/shadow/nightmare/nightmare = body.dna.species
	var/datum/action/cooldown/nightmare/darkness/darkness = locate() in nightmare.species_actions
	var/obj/item/organ/brain/nightmare/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	TEST_ASSERT(darkness && darkness != external_darkness && (darkness in body.actions), "Кошмар не выдал собственную Великую тьму.")
	TEST_ASSERT_EQUAL(darkness.target, body, "Цель закреплённой кнопки Великой тьмы должна указывать на тело.")
	TEST_ASSERT(istype(brain) && brain.shadowwalk, "Мозг кошмара не выдал хождение в тени.")
	var/obj/effect/proc_holder/spell/targeted/shadowwalk/walk = brain.shadowwalk
	TEST_ASSERT(walk != external_walk && (walk in body.mob_spell_list) && (walk.action in body.actions), "Мозг не выдал отдельное заклинание и действие.")
	TEST_ASSERT(!brain.Insert(body, TRUE, TRUE) && brain.shadowwalk == walk, "Повторная установка того же мозга заменила заклинание.")
	darkness.StartCooldown()
	TEST_ASSERT(darkness in SSfastprocess.processing, "Не началось восстановление Великой тьмы.")
	body.set_species(/datum/species/shadow/nightmare)
	TEST_ASSERT(QDELETED(darkness) && !length(nightmare.species_actions) && !(darkness in SSfastprocess.processing), "Прежняя Великая тьма продолжает восстанавливаться после смены вида.")
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_BRAIN) == brain && brain.shadowwalk == walk && !QDELETED(walk) && (walk in body.mob_spell_list), "Совместимая смена вида заменила физический мозг или его заклинание.")
	TEST_ASSERT_EQUAL(length(body.mob_spell_list), previous_spells + 1, "Повторная выдача вида изменила число заклинаний.")
	nightmare = body.dna.species
	darkness = locate() in nightmare.species_actions
	TEST_ASSERT(darkness && darkness != external_darkness, "Новый кошмар не получил собственную Великую тьму.")
	qdel(darkness)
	TEST_ASSERT(!(darkness in nightmare.species_actions), "Вид удерживает удалённое извне действие.")
	brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	TEST_ASSERT(istype(brain), "После повторной смены вида нет мозга кошмара.")
	walk = brain.shadowwalk
	TEST_ASSERT(walk?.action?.owner == body, "Новый мозг не выдал заклинание.")
	qdel(walk)
	TEST_ASSERT(!brain.shadowwalk && !(walk in body.mob_spell_list), "При прямом удалении заклинания остались ссылки мозга или тела.")
	TEST_ASSERT(brain.Remove(TRUE) && brain.Insert(body, special = TRUE, no_id_transfer = TRUE), "Повторная установка физического мозга не удалась.")
	walk = brain.shadowwalk
	TEST_ASSERT(walk && (walk in body.mob_spell_list), "Повторная установка не вернула заклинание мозга.")
	TEST_ASSERT(brain.Remove(TRUE) && !brain.shadowwalk && QDELETED(walk) && !(walk in body.mob_spell_list), "Снятый мозг оставил своё заклинание в прежнем теле.")
	allocated += brain
	body.set_species(/datum/species/human)
	TEST_ASSERT((external_darkness in body.actions) && external_darkness.owner == body, "Потеря вида сняла стороннюю Великую тьму.")
	TEST_ASSERT((external_walk in body.mob_spell_list) && (external_walk.action in body.actions), "Потеря вида сняла стороннее хождение в тени.")
	var/obj/item/organ/brain/nightmare/transplant = allocate(/obj/item/organ/brain/nightmare)
	transplant.Insert(body, special = TRUE, no_id_transfer = TRUE, drop_if_replaced = FALSE)
	brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	TEST_ASSERT(istype(brain) && brain.shadowwalk && (brain.shadowwalk in body.mob_spell_list), "После пересадки мозга у нового кошмара нет заклинания.")
	TEST_ASSERT_EQUAL(length(body.mob_spell_list), previous_spells + 1, "Замена мозга при пересадке выдала лишнее заклинание.")
	walk = brain.shadowwalk
	qdel(body)
	TEST_ASSERT(QDELETED(brain) && !brain.shadowwalk && QDELETED(walk), "Удаление тела оставило мозг с заклинанием кошмара.")

/datum/unit_test/species_effects_lifecycle/nightmare_heart_transfer
	var/mob/living/carbon/human/recipient
	var/obj/item/organ/heart/nightmare/heart
	var/transferred = FALSE

/datum/unit_test/species_effects_lifecycle/nightmare_heart_transfer/proc/transfer_heart(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	UnregisterSignal(body, COMSIG_LIVING_REVIVE)
	transferred = heart.Remove(TRUE) && heart.Insert(recipient, TRUE, FALSE)

/datum/unit_test/species_effects_lifecycle/nightmare_heart_transfer/proc/finish_heart_cycle(mob/living/carbon/human/body)
	// Порог уже пройден, поэтому освещение тестовой клетки не влияет на проверку пересадки.
	heart.respawn_progress = INFINITY
	var/datum/biological_tick/tick = new(body)
	GLOB.default_carbon_biology.process_organs(body, SSmobs.wait / (1 SECONDS), 1, tick)
	qdel(tick)

/datum/unit_test/species_effects_lifecycle/nightmare_heart_transfer/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/shadow/nightmare)
	heart = body.getorganslot(ORGAN_SLOT_HEART)
	TEST_ASSERT(istype(heart), "Кошмар не получил сердце тьмы.")
	recipient = allocate(/mob/living/carbon/human)
	var/datum/species/original = recipient.dna.species
	recipient.mind_initialize()
	var/datum/mind/person = recipient.mind
	allocated += person
	var/obj/item/organ/brain/brain = recipient.getorganslot(ORGAN_SLOT_BRAIN)
	body.death()
	TEST_ASSERT_EQUAL(body.stat, DEAD, "Сердце должно начать оживление в мёртвом теле.")
	RegisterSignal(body, COMSIG_LIVING_REVIVE, PROC_REF(transfer_heart))
	finish_heart_cycle(body)
	TEST_ASSERT(transferred && heart.owner == recipient && recipient.getorganslot(ORGAN_SLOT_HEART) == heart, "Пересадка сердца во время оживления не сохранилась.")
	TEST_ASSERT_EQUAL(recipient.dna.species, original, "Оживление прежнего владельца сердца превратило получателя в тень.")
	heart.ui_action_click(recipient)
	var/obj/item/light_eater/blade = heart.blade
	TEST_ASSERT(!QDELETED(blade), "Пересаженное сердце не выдало клинок.")
	recipient.death()
	TEST_ASSERT_EQUAL(recipient.stat, DEAD, "Получатель должен умереть до собственного оживления.")
	finish_heart_cycle(recipient)
	TEST_ASSERT(recipient.stat != DEAD && recipient.dna.species.id == SPECIES_SHADOW, "При собственной смерти получатель не ожил в облике тени.")
	TEST_ASSERT(heart.installed_in(recipient) && heart.blade == blade && !QDELETED(blade), "При превращении в тень потеряно физическое сердце или его клинок.")
	TEST_ASSERT(person.current == recipient && recipient.mind == person && recipient.getorganslot(ORGAN_SLOT_BRAIN) == brain, "При превращении в тень сменился мозг или разум получателя.")
	allocated += heart
	TEST_ASSERT(heart.Remove(TRUE) && QDELETED(blade), "После извлечения сердца сохранился клинок.")

/datum/unit_test/species_effects_lifecycle/shadow_walk/proc/enter_shadow(mob/living/carbon/human/body, obj/effect/proc_holder/spell/targeted/shadowwalk/walk)
	var/turf/spot = get_turf(body)
	var/atom/movable/lighting_object/temporary
	if(!spot.lighting_object)
		temporary = new(spot)
	var/light_before = spot.dynamic_lumcount
	spot.dynamic_lumcount = -1
	walk.cast(list(body), body)
	spot.dynamic_lumcount = light_before
	qdel(temporary)
	return astype(body.loc, /obj/effect/dummy/phased_mob/shadow)

/datum/unit_test/species_effects_lifecycle/shadow_walk/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	body.set_species(/datum/species/shadow/nightmare)
	var/obj/item/organ/brain/nightmare/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/effect/proc_holder/spell/targeted/shadowwalk/independent = allocate(/obj/effect/proc_holder/spell/targeted/shadowwalk)
	body.AddSpell(independent)
	var/obj/effect/dummy/phased_mob/shadow/shade = enter_shadow(body, brain.shadowwalk)
	TEST_ASSERT(shade?.jaunter == body, "Кошмар не вошёл в тень.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(QDELETED(shade) && isturf(body.loc) && !QDELETED(body) && !(shade in SSobj.processing), "Человек остался в тени после снятия создавшего её заклинания.")
	body.set_species(/datum/species/shadow/nightmare)
	shade = enter_shadow(body, independent)
	TEST_ASSERT(shade?.jaunter == body, "Стороннее хождение в тени не сработало.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(!QDELETED(shade) && body.loc == shade && independent.action.owner == body, "Смена вида прервала независимое хождение в тени.")
	body.forceMove(run_loc_floor_top_right)
	shade.process()
	TEST_ASSERT(QDELETED(shade) && !shade.jaunter && body.loc == run_loc_floor_top_right, "Обработка пустой тени вернула персонажа назад или оставила ссылку.")
	shade = enter_shadow(body, independent)
	TEST_ASSERT(shade?.jaunter == body, "Не удалось повторно войти в тень.")
	body.forceMove(run_loc_floor_bottom_left)
	qdel(independent)
	TEST_ASSERT(QDELETED(shade) && !shade.jaunter && body.loc == run_loc_floor_bottom_left, "После внешнего выхода тень вернула персонажа на прежний тайл или сохранила ссылку.")
	body.set_species(/datum/species/shadow/nightmare)
	brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	shade = enter_shadow(body, brain.shadowwalk)
	TEST_ASSERT(shade?.jaunter == body, "Не удалось подготовить удаление кошмара в тени.")
	qdel(body)
	for(var/attempt in 1 to 5)
		if(QDELETED(shade))
			break
		sleep(world.tick_lag)
	TEST_ASSERT(QDELETED(shade) && !shade.jaunter && !body.loc && !(shade in SSobj.processing), "Удаление кошмара оставило тень на обработке или вернуло тело в мир.")

/datum/unit_test/species_effects_lifecycle/shadow_walk/nullspace/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	body.set_species(/datum/species/shadow/nightmare)
	var/obj/item/organ/brain/nightmare/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/effect/dummy/phased_mob/shadow/shade = enter_shadow(body, brain.shadowwalk)
	TEST_ASSERT(shade?.jaunter == body, "Не удалось подготовить выход из тени вне карты.")
	allocated += shade
	shade.moveToNullspace()
	shade.process()
	TEST_ASSERT(!QDELETED(body) && body.mind == person && person.current == body && brain.installed_in(body), "Потеря тайла тенью уничтожила персонажа, разум или его мозг.")
	TEST_ASSERT(QDELETED(shade) && !shade.jaunter && !body.loc && !(shade in SSobj.processing), "При потере тайла тень оставила пассажира внутри или продолжила обработку.")
	body.forceMove(run_loc_floor_top_right)
	shade = enter_shadow(body, brain.shadowwalk)
	TEST_ASSERT(shade?.jaunter == body, "Персонаж не смог повторно войти в тень после возвращения на карту.")
	allocated += shade
	shade.moveToNullspace()
	qdel(brain.shadowwalk)
	TEST_ASSERT(QDELETED(shade) && !QDELETED(body) && !body.loc && person.current == body && body.mind == person && !brain.shadowwalk, "Отзыв заклинания вне карты уничтожил тело или сохранил тень.")

/datum/unit_test/species_effects_lifecycle/shadow_nested/proc/change_again(mob/living/carbon/human/body, datum/species/gained)
	SIGNAL_HANDLER
	if(istype(gained, /datum/species/shadow))
		body.set_species(/datum/species/human)

/datum/unit_test/species_effects_lifecycle/shadow_nested/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/original_name = body.real_name
	var/datum/element/stackable/photosynthesis/effect = SSdcs.GetElement(list(/datum/element/stackable/photosynthesis, 1, 1, 0, 0, 0, 0, SHADOW_SPECIES_LIGHT_THRESHOLD, SHADOW_SPECIES_LIGHT_THRESHOLD))
	body.AddElement(/datum/element/stackable/photosynthesis, 1, 1, 0, 0, 0, 0, SHADOW_SPECIES_LIGHT_THRESHOLD, SHADOW_SPECIES_LIGHT_THRESHOLD)
	RegisterSignal(body, COMSIG_SPECIES_GAIN, PROC_REF(change_again))
	for(var/species_type in list(/datum/species/shadow, /datum/species/shadow/nightmare))
		body.set_species(species_type)
		TEST_ASSERT(body.dna.species.type == /datum/species/human && body.real_name == original_name, "Вложенная смена не сохранила вид и имя человека.")
		TEST_ASSERT_EQUAL(effect.attached_atoms?[body], 1, "Отменённая смена вида изменила внешний фотосинтез.")
		TEST_ASSERT_NULL(locate(/datum/action/cooldown/nightmare) in body.actions, "Отменённая смена вида выдала действие кошмара.")
		TEST_ASSERT_NULL(locate(/obj/effect/proc_holder/spell/targeted/shadowwalk) in body.mob_spell_list, "Отменённая смена вида оставила хождение в тени.")
	UnregisterSignal(body, COMSIG_SPECIES_GAIN)
	body.set_species(/datum/species/shadow)
	TEST_ASSERT_EQUAL(effect.attached_atoms?[body], 2, "Теневой вид не добавил свой источник фотосинтеза.")
	body.set_species(/datum/species/human)
	TEST_ASSERT_EQUAL(effect.attached_atoms?[body], 1, "Смена вида сняла внешний фотосинтез.")
	qdel(body)
	TEST_ASSERT_NULL(effect.attached_atoms?[body], "При удалении тела с внешним фотосинтезом элемент сохранил ссылку на него.")

/datum/unit_test/species_effects_lifecycle/golem_actions/proc/change_again(mob/living/carbon/human/body, datum/species/gained)
	SIGNAL_HANDLER
	if(istype(gained, /datum/species/golem))
		body.set_species(/datum/species/human)

/datum/unit_test/species_effects_lifecycle/golem_actions/Run()
	var/list/actions_by_species = list(
		/datum/species/golem/plasma = /datum/action/innate/ignite,
		/datum/species/golem/bone = /datum/action/innate/bonechill,
	)
	for(var/species_type in actions_by_species)
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		var/action_type = actions_by_species[species_type]
		RegisterSignal(body, COMSIG_SPECIES_GAIN, PROC_REF(change_again))
		body.set_species(species_type)
		UnregisterSignal(body, COMSIG_SPECIES_GAIN)
		TEST_ASSERT(body.dna.species.type == /datum/species/human && !(locate(action_type) in body.actions), "Отменённая смена вида оставила действие [species_type].")
		var/datum/action/external = allocate(action_type)
		external.Grant(body)
		body.set_species(species_type)
		var/datum/species/golem/golem = body.dna.species
		var/datum/action/granted = locate(action_type) in golem.species_actions
		TEST_ASSERT(granted && granted != external && !granted.target && (granted in body.actions), "Голем [species_type] не выдал отдельное действие с исходной целью кнопки.")
		TEST_ASSERT_EQUAL(golem.grant_species_action(body, action_type), granted, "Повторная выдача заменила действие голема.")
		TEST_ASSERT_EQUAL(length(golem.species_actions), 1, "Голем выдал лишнее действие.")
		qdel(granted)
		TEST_ASSERT(!golem.species_actions && !golem.signal_procs?[granted], "Голем удерживает удалённое извне действие или его подписку.")
		granted = golem.grant_species_action(body, action_type)
		TEST_ASSERT(granted?.owner == body, "Удалённое действие не выдано заново.")
		body.set_species(/datum/species/human)
		TEST_ASSERT(QDELETED(granted) && !golem.species_actions && !(granted in body.actions), "Действие голема пережило смену вида.")
		TEST_ASSERT_NULL(golem.grant_species_action(body, action_type), "Прежний вид выдал действие человеку.")
		TEST_ASSERT(external.owner == body && (external in body.actions), "Голем снял стороннее действие того же типа.")
		body.set_species(species_type)
		golem = body.dna.species
		granted = locate(action_type) in golem.species_actions
		TEST_ASSERT_NOTNULL(granted, "После повторного превращения голем не получил действие.")
		qdel(body)
		TEST_ASSERT(QDELETED(granted) && !golem.species_actions, "Действие голема пережило удаление тела.")

/datum/unit_test/species_effects_lifecycle/ethereal_timers/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_light(2, 0.5, COLOR_RED)
	body.set_species(/datum/species/ethereal)
	var/datum/species/ethereal/first = body.dna.species
	var/obj/effect/dummy/luminescent_glow/species/light = first.glow
	TEST_ASSERT(light?.light_range && light.loc == body && body.light_color == COLOR_RED, "Свечение эфириала вытеснило собственный свет тела.")
	var/datum/reagent/consumable/liquidelectricity/dose = allocate(/datum/reagent/consumable/liquidelectricity)
	TEST_ASSERT(SEND_SIGNAL(body, COMSIG_CARBON_REAGENT_SHOCK, dose) & COMPONENT_BLOCK_REAGENT_SHOCK, "Жидкое электричество бьёт эфириала током.")
	TEST_ASSERT(SEND_SIGNAL(body, COMSIG_LIVING_LIGHT_DISRUPTION, body) & COMPONENT_LIGHT_TRIGGERS_EMP, "Пропала реакция эфириала на гашение света.")
	SEND_SIGNAL(body, COMSIG_ATOM_EMAG_ACT)
	SEND_SIGNAL(body, COMSIG_ATOM_EMP_ACT, 1)
	SEND_SIGNAL(body, COMSIG_ATOM_EMP_ACT, 2)
	SEND_SIGNAL(body, COMSIG_ATOM_EMP_ACT, 1)
	TEST_ASSERT(length(first.emp_timers) && first.emag_timer && first.color_timer, "У эфириала не запустились эффекты ЭМИ и эмага.")
	TEST_ASSERT_EQUAL(length(first.emp_timers), 2, "Повторный ЭМИ затронул таймер импульса другой силы.")
	deltimer(first.emp_timers["1"])
	first.stop_emp(body, "1")
	TEST_ASSERT(length(first.emp_timers) == 1 && !light.light_range && body.light_range == 2, "Первый импульс досрочно вернул свечение или погасил другой источник.")
	deltimer(first.emp_timers["2"])
	first.stop_emp(body, "2")
	TEST_ASSERT(light.light_range && first.glow == light, "После последнего импульса не восстановилось свечение прежнего источника.")
	SEND_SIGNAL(body, COMSIG_ATOM_EMP_ACT, 2)
	body.throw_alert("ethereal_charge", /atom/movable/screen/alert/etherealcharge, 1)
	body.set_species(/datum/species/ethereal)
	var/datum/species/ethereal/second = body.dna.species
	TEST_ASSERT(!first.emag_timer && !first.emp_timers && !first.color_timer && !length(first.active_timers), "При повторной выдаче вида остались эффекты прежнего эфириала.")
	TEST_ASSERT(!body.alerts["ethereal_charge"] && !first.signal_procs?[body], "Прежнее свечение сохранило предупреждение или обработчики.")
	TEST_ASSERT(QDELETED(light) && !first.glow && second.glow?.light_range, "Повторная выдача вида сохранила старый свет или оставила тело без нового.")
	light = second.glow
	SEND_SIGNAL(body, COMSIG_ATOM_EMAG_ACT)
	TEST_ASSERT(second.emag_timer && !first.emag_timer, "Эмаг сработал у прежнего вида.")
	body.set_species(/datum/species/nucleation)
	TEST_ASSERT(!length(second.active_timers) && !second.emag_timer && QDELETED(light), "Смена вида оставила свечение или активный таймер эмага.")
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_CARBON_REAGENT_SHOCK, dose) & COMPONENT_BLOCK_REAGENT_SHOCK), "У новой формы сохранилась защита эфириала от тока.")
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_LIVING_LIGHT_DISRUPTION, body) & COMPONENT_LIGHT_TRIGGERS_EMP), "У новой формы осталась реакция эфириала на гашение света.")
	var/datum/species/nucleation/crystal = body.dna.species
	light = crystal.glow
	TEST_ASSERT(light?.light_range == 4 && light.light_color == "#1C1C00" && body.light_range == 2, "Неверное свечение нуклеации или потерян другой источник.")
	light.forceMove(get_turf(body))
	TEST_ASSERT(QDELETED(light) && !crystal.glow, "Унесённый источник остался на полу или в ссылках вида.")
	crystal.set_species_glow(body, 4, 1, "#1C1C00")
	light = crystal.glow
	TEST_ASSERT(light?.loc == body, "Вид не восстановил удалённый извне источник.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(QDELETED(light) && body.light_range == 2 && body.light_color == COLOR_RED && body.light_power == 0.5, "После потери вида не сохранился ровно исходный свет тела.")

/datum/unit_test/species_effects_lifecycle/bluespace_charge/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/action/innate/unstable_teleport/external = allocate(/datum/action/innate/unstable_teleport)
	external.Grant(body)
	body.set_species(/datum/species/golem/bluespace)
	var/datum/species/golem/bluespace/golem = body.dna.species
	var/datum/action/innate/unstable_teleport/charge = locate() in golem.species_actions
	TEST_ASSERT(charge && charge != external && charge.owner == body && charge.target == golem, "Голем не выдал собственную телепортацию.")
	charge.Activate()
	TEST_ASSERT(charge.charge_timer && length(charge.active_timers) == 1, "Зарядка телепортации не запустилась.")
	var/first_timer = charge.charge_timer
	charge.Activate()
	TEST_ASSERT(charge.charge_timer == first_timer && length(charge.active_timers) == 1, "Двойное нажатие поставило в очередь второй прыжок.")
	charge.Remove(body)
	TEST_ASSERT(!charge.charge_timer && !length(charge.active_timers), "Снятая кнопка сохранила таймер прыжка.")
	charge.Grant(body)
	charge.Activate()
	body.set_species(/datum/species/human)
	TEST_ASSERT(QDELETED(charge) && !golem.species_actions && !length(charge.active_timers), "После потери вида сохранилась зарядка телепортации.")
	TEST_ASSERT(external.owner == body && (external in body.actions), "Потеря вида сняла чужую телепортацию.")

/datum/unit_test/species_effects_lifecycle/flight/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/action/innate/flight/external = allocate(/datum/action/innate/flight)
	external.Grant(body)
	var/datum/species/human/flying = allocate(/datum/species/human)
	flying.flying_species = TRUE
	body.set_species(flying)
	var/datum/action/innate/flight/first = flying.fly
	TEST_ASSERT(first && first != external && (first in body.actions), "Летающий вид не выдал собственное действие.")
	flying.GiveSpeciesFlight(body)
	TEST_ASSERT_EQUAL(flying.fly, first, "Повторная выдача крыльев заменила действие полёта.")
	body.set_species(flying)
	TEST_ASSERT(QDELETED(first) && (flying.fly in body.actions), "Повторное применение вида оставило прежнее действие полёта.")
	body.set_species(/datum/species/human)
	TEST_ASSERT_NULL(flying.fly, "После смены вида осталось расовое действие полёта.")
	TEST_ASSERT(external in body.actions, "Смена вида удалила стороннее действие полёта.")
	for(var/datum/action/innate/flight/remaining in body.actions)
		TEST_ASSERT_EQUAL(remaining, external, "После выхода из вида осталась лишняя кнопка полёта.")

/datum/unit_test/species_effects_lifecycle/teshari/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.setMaxHealth(120)
	body.physiology.set_modifier(src, "test_external", list("hunger_mod" = 1.5))
	body.set_species(/datum/species/mammal/teshari)
	TEST_ASSERT_EQUAL(body.maxHealth, 50, "У тешари должно быть 50 ОЗ.")
	TEST_ASSERT_EQUAL(body.physiology.hunger_mod, 3, "Тешари удваивает исходный расход питания.")
	TEST_ASSERT(body.has_movespeed_modifier(/datum/movespeed_modifier/teshari), "Тешари не получил ускорение.")
	TEST_ASSERT(body.has_language(/datum/language/modular_splurt/avian, SPOKEN_LANGUAGE), "Тешари не получил свой язык.")
	body.set_species(/datum/species/mammal/teshari)
	TEST_ASSERT_EQUAL(body.maxHealth, 50, "Повторная смена вида повторно уменьшила ОЗ.")
	TEST_ASSERT_EQUAL(body.physiology.hunger_mod, 3, "Повторная смена вида умножила голод ещё раз.")
	body.setMaxHealth(body.maxHealth + 10)
	body.hide()
	TEST_ASSERT(body.hiding, "Тешари не смог спрятаться.")
	body.set_species(/datum/species/mammal/xenochimera)
	TEST_ASSERT(!body.hiding && body.layer != BELOW_OBJ_LAYER, "Персонаж остался под предметами после потери способности.")
	TEST_ASSERT(!(/mob/living/carbon/human/proc/hide in body.verbs), "У ксенохимеры осталось укрытие тешари.")
	TEST_ASSERT(/mob/living/carbon/human/proc/sonar_ping in body.verbs, "При переходе к ксенохимере потерян общий сонар.")
	TEST_ASSERT(!body.has_language(/datum/language/modular_splurt/avian, SPOKEN_LANGUAGE), "Остался язык тешари.")
	TEST_ASSERT(!body.has_movespeed_modifier(/datum/movespeed_modifier/teshari), "Осталось ускорение тешари.")
	TEST_ASSERT_EQUAL(body.maxHealth, 130, "Потеря вида не вернула исходные 120 ОЗ с внешней прибавкой 10 ОЗ.")
	TEST_ASSERT_EQUAL(body.physiology.hunger_mod, 1.5, "Потеря вида сняла сторонний множитель голода.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(!(/mob/living/carbon/human/proc/sonar_ping in body.verbs), "У человека остался сонар.")
	body.setMaxHealth(30)
	body.set_species(/datum/species/mammal/teshari)
	body.setMaxHealth(20)
	body.set_species(/datum/species/human)
	TEST_ASSERT(body.maxHealth > 0, "После второго ограничения максимума здоровья у тела не осталось ОЗ.")

/datum/unit_test/species_effects_lifecycle/xenochimera/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	add_verb(body, /mob/living/carbon/human/proc/sonar_ping)
	body.set_species(/datum/species/mammal/xenochimera)
	body.Paralyze(5 SECONDS)
	var/datum/status_effect/incapacitating/paralyzed/external_paralysis = body.IsParalyzed()
	var/external_paralysis_until = external_paralysis.duration
	var/datum/species/mammal/xenochimera/form = body.dna.species
	var/datum/component/chimera_regeneration/regen = form.begin_regeneration(body)
	var/timer = regen.regen_timer
	body.set_species(/datum/species/mammal/xenochimera)
	TEST_ASSERT(body.GetComponent(/datum/component/chimera_regeneration) == regen && regen.regen_timer == timer, "Повторный выбор ксенохимеры заменил текущую реконструкцию.")
	body.dna.species.run_species_life(body)
	TEST_ASSERT(timer && body.AmountParalyzed() > 5 SECONDS, "Реконструкция не началась.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(QDELETED(regen) && isnull(timeleft(timer)) && !body.GetComponent(/datum/component/chimera_regeneration), "После потери вида остались таймер или состояние реконструкции.")
	TEST_ASSERT(!body.alerts["regen"] && !body.alerts["hatch"], "После потери вида остались уведомления реконструкции.")
	TEST_ASSERT_EQUAL(body.IsParalyzed(), external_paralysis, "Отмена реконструкции должна сохранить исходный эффект внешнего паралича.")
	// Дробный world.time может дать остаток чуть больше пяти секунд уже при наложении эффекта.
	TEST_ASSERT_EQUAL(external_paralysis.duration, external_paralysis_until, "Отмена реконструкции изменила срок внешнего паралича.")
	TEST_ASSERT(body.AmountParalyzed() > 0, "Отмена реконструкции сняла внешний паралич раньше срока.")
	TEST_ASSERT(/mob/living/carbon/human/proc/sonar_ping in body.verbs, "Потеря вида забрала ранее полученный сонар.")
	TEST_ASSERT(!(/mob/living/carbon/human/proc/reconstitute_form in body.verbs), "У человека осталась реконструкция.")
	TEST_ASSERT(!(/mob/living/carbon/human/proc/tie_hair in body.verbs), "У человека осталась укладка шерсти ксенохимеры.")
	body.SetParalyzed(0)
	body.set_species(/datum/species/mammal/xenochimera)
	form = body.dna.species
	TEST_ASSERT(form.begin_regeneration(body), "После прерывания невозможно начать следующую реконструкцию.")
	body.dna.species.run_species_life(body)
	body.AdjustParalyzed(-4 SECONDS)
	body.dna.species.run_species_life(body)
	body.set_species(/datum/species/human)
	TEST_ASSERT(!body.IsParalyzed(), "Сокращённый лекарством паралич реконструкции сохранился после смены вида.")

/datum/unit_test/species_effects_lifecycle/chimera_hatch/proc/change_form(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	UnregisterSignal(body, COMSIG_LIVING_REVIVE)
	body.set_species(/datum/species/human)

/datum/unit_test/species_effects_lifecycle/chimera_hatch/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/mammal/xenochimera)
	var/datum/species/mammal/xenochimera/form = body.dna.species
	var/datum/component/chimera_regeneration/regen = form.begin_regeneration(body)
	var/timer = regen.regen_timer
	TEST_ASSERT(timer, "Не удалось начать реконструкцию ксенохимеры.")
	deltimer(timer)
	regen.finish()
	TEST_ASSERT(/mob/living/carbon/human/proc/hatch in body.verbs, "Реконструкция не дошла до выхода из оболочки.")
	RegisterSignal(body, COMSIG_LIVING_REVIVE, PROC_REF(change_form))
	regen.hatch()
	TEST_ASSERT(body.dna.species.type == /datum/species/human, "При возрождении не сработала контрольная смена вида.")
	var/obj/item/organ/heart/heart = body.getorganslot(ORGAN_SLOT_HEART)
	TEST_ASSERT(istype(heart) && !heart.damage, "Ксенохимера повредила сердце другой формы после возрождения.")
	TEST_ASSERT(QDELETED(regen) && !body.GetComponent(/datum/component/chimera_regeneration) && !(/mob/living/carbon/human/proc/hatch in body.verbs), "Новая форма унаследовала таймер, откат или команду выхода из оболочки.")
	body.set_species(/datum/species/mammal/xenochimera)
	form = body.dna.species
	regen = form.begin_regeneration(body)
	deltimer(regen.regen_timer)
	regen.finish()
	TEST_ASSERT(regen.hatch() && regen.cooldown_timer, "Штатное завершение реконструкции не запустило откат.")
	heart = body.getorganslot(ORGAN_SLOT_HEART)
	TEST_ASSERT_EQUAL(heart.damage, heart.maxHealth * 0.2, "Изменилась цена успешной реконструкции для органического органа.")
	var/cooldown = regen.cooldown_timer
	body.set_species(/datum/species/human)
	body.set_species(/datum/species/mammal/xenochimera)
	form = body.dna.species
	TEST_ASSERT(!form.begin_regeneration(body) && regen.cooldown_timer == cooldown && timeleft(cooldown) > 0, "Возврат вида позволяет обойти откат реконструкции.")
	qdel(body)
	TEST_ASSERT(QDELETED(regen) && isnull(timeleft(cooldown)), "После удаления тела остался таймер ксенохимеры.")

/datum/unit_test/species_effects_lifecycle/diona/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.faction |= "plants"
	body.grant_language(/datum/language/rootsong, UNDERSTOOD_LANGUAGE, LANGUAGE_MIND)
	body.set_species(/datum/species/diona)
	var/obj/item/clothing/shoes/roman/shoes = allocate(/obj/item/clothing/shoes/roman)
	body.equip_to_slot(shoes, ITEM_SLOT_FEET)
	TEST_ASSERT(body.has_movespeed_modifier(/datum/movespeed_modifier/diona_shoes), "Надевание обуви не замедлило диону.")
	body.dropItemToGround(shoes, TRUE)
	TEST_ASSERT(!body.has_movespeed_modifier(/datum/movespeed_modifier/diona_shoes), "Снятие обуви не убрало штраф дионы.")
	body.equip_to_slot(shoes, ITEM_SLOT_FEET)
	TEST_ASSERT("vines" in body.faction, "Диона не получила фракцию лоз.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(!body.has_movespeed_modifier(/datum/movespeed_modifier/diona_shoes), "Человек унаследовал штраф дионы за обувь.")
	TEST_ASSERT(("plants" in body.faction) && !("vines" in body.faction), "Потеря вида должна снимать только собственные фракции.")
	TEST_ASSERT(body.has_language(/datum/language/rootsong, UNDERSTOOD_LANGUAGE), "Потеря вида забрала выученный язык.")
	TEST_ASSERT(!body.has_language(/datum/language/rootsong, SPOKEN_LANGUAGE), "Сохранилась расовая способность говорить на языке дион.")

/datum/unit_test/species_effects_lifecycle/shadekin/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	for(var/pass in 1 to 2)
		TEST_ASSERT(body.set_species(/datum/species/mammal/shadekin), "Не удалось выдать форму шейдкина.")
		var/datum/language_holder/languages = body.get_language_holder()
		TEST_ASSERT(languages.get_selected_language() == /datum/language/marish && body.has_language(/datum/language/marish, UNDERSTOOD_LANGUAGE), "Marish не выбран или не понятен шейдкину.")
		body.set_species(/datum/species/human)
		languages = body.get_language_holder()
		TEST_ASSERT(!body.has_language(/datum/language/marish, SPOKEN_LANGUAGE) && languages.get_selected_language() != /datum/language/marish, "Человек унаследовал речь шейдкина.")
		TEST_ASSERT_EQUAL(body.has_language(/datum/language/marish, UNDERSTOOD_LANGUAGE), pass == 2, "Пересборка языков не различает выученное и видовое понимание Marish.")
		body.grant_language(/datum/language/marish, UNDERSTOOD_LANGUAGE, LANGUAGE_MIND)

/datum/unit_test/species_effects_lifecycle/role_effects/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/atom_hud/hud = GLOB.huds[DATA_HUD_ABDUCTOR]
	hud.add_hud_to(body)
	ADD_TRAIT(body, TRAIT_VIRUSIMMUNE, TRAIT_SOURCE_UNIT_TESTS)
	var/original_threshold = body.crit_threshold
	for(var/pass in 1 to 2)
		TEST_ASSERT(body.set_species(/datum/species/abductor), "Не удалось выдать вид похитителя.")
		TEST_ASSERT_EQUAL(hud.hudusers[body], 2, "Нарушен счётчик независимого и видового HUD.")
		TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_HEART) && !body.getorganslot(ORGAN_SLOT_LUNGS) && istype(body.getorganslot(ORGAN_SLOT_TONGUE), /obj/item/organ/tongue/abductor), "Похититель не получил штатную схему органов.")
	TEST_ASSERT(body.set_species(/datum/species/corporate), "Не удалось перейти в корпоративного агента.")
	TEST_ASSERT(hud.hudusers[body] == 1 && !HAS_TRAIT(body, TRAIT_NOBREATH), "При уходе от похитителя потерян чужой HUD или сохранена ненужность дыхания.")
	TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_HEART) && body.getorganslot(ORGAN_SLOT_LUNGS) && HAS_TRAIT(body, TRAIT_PIERCEIMMUNE) && HAS_TRAIT(body, CAN_BE_OPERATED_WITHOUT_PAIN), "Корпоративный агент получил чужие органы или потерял защиту.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_HEART) && body.getorganslot(ORGAN_SLOT_LUNGS) && body.crit_threshold == original_threshold, "Не вернулись органы или порог критического состояния человека.")
	TEST_ASSERT(!HAS_TRAIT(body, TRAIT_PIERCEIMMUNE) && !HAS_TRAIT(body, CAN_BE_OPERATED_WITHOUT_PAIN) && HAS_TRAIT_FROM(body, TRAIT_VIRUSIMMUNE, TRAIT_SOURCE_UNIT_TESTS), "Смена вида оставила защиту агента или сняла независимый иммунитет.")
	qdel(body)
	TEST_ASSERT(!(body in hud.hudusers), "Удалённое тело осталось подписчиком HUD.")

/datum/unit_test/species_effects_lifecycle/language_sources/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.grant_language(/datum/language/draconic, UNDERSTOOD_LANGUAGE, LANGUAGE_ATOM)
	body.set_species(/datum/species/lizard)
	TEST_ASSERT(body.has_language(/datum/language/draconic, SPOKEN_LANGUAGE), "Ящер не получил речь своего вида.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(!body.has_language(/datum/language/draconic, SPOKEN_LANGUAGE) && body.has_language(/datum/language/draconic, UNDERSTOOD_LANGUAGE), "Видовая речь не отделена от независимого понимания языка телом.")
	body.set_species(/datum/species/lizard/ashwalker)
	TEST_ASSERT(!body.has_language(/datum/language/common, SPOKEN_LANGUAGE), "Пеплоход получил Common из временного хранилища прежнего вида.")

/datum/unit_test/species_effects_lifecycle/language_transfer/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	body.set_species(/datum/species/lizard)
	var/list/learned = list(/datum/language/rootsong, /datum/language/marish, /datum/language/xenocommon)
	var/list/blocked = list(/datum/language/ratvar, /datum/language/narsie, /datum/language/codespeak)
	for(var/language in learned)
		body.grant_language(language, ALL, LANGUAGE_MIND)
	body.add_blocked_language(blocked, LANGUAGE_MIND)
	body.grant_language(/datum/language/rootsong, UNDERSTOOD_LANGUAGE, LANGUAGE_ATOM)
	body.add_blocked_language(/datum/language/ratvar, LANGUAGE_ATOM)
	TEST_ASSERT(person.try_transfer_from(body, other), "Не удалось перенести разум с несколькими языками.")
	var/datum/language_holder/old_holder = body.get_language_holder()
	var/datum/language_holder/new_holder = other.get_language_holder()
	for(var/language in learned)
		TEST_ASSERT((LANGUAGE_MIND in new_holder.understood_languages?[language]) && (LANGUAGE_MIND in new_holder.spoken_languages?[language]), "При переносе утрачено понимание или произношение [language].")
		TEST_ASSERT(!(LANGUAGE_MIND in old_holder.understood_languages?[language]) && !(LANGUAGE_MIND in old_holder.spoken_languages?[language]), "У прежнего тела осталось знание [language] от разума.")
	for(var/language in blocked)
		TEST_ASSERT((LANGUAGE_MIND in new_holder.blocked_languages?[language]) && !(LANGUAGE_MIND in old_holder.blocked_languages?[language]), "Запрет [language] не последовал за разумом.")
	TEST_ASSERT((LANGUAGE_ATOM in old_holder.understood_languages?[/datum/language/rootsong]) && (LANGUAGE_ATOM in old_holder.blocked_languages?[/datum/language/ratvar]) && body.has_language(/datum/language/draconic, SPOKEN_LANGUAGE), "С разумом ушли независимые права, ограничения или речь вида.")

/datum/unit_test/species_effects_lifecycle/ashwalker_transfer/Run()
	for(var/form in list(/datum/species/lizard/ashwalker, /datum/species/lizard/ashwalker/eastern, /datum/species/lizard/ashwalker/western))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
		body.mind_initialize()
		var/datum/mind/person = body.mind
		allocated += person
		var/obj/effect/proc_holder/spell/aimed/fireball/independent = allocate(/obj/effect/proc_holder/spell/aimed/fireball)
		person.AddSpell(independent)
		body.set_species(form)
		var/datum/component/ash_age/age = body.GetComponent(/datum/component/ash_age)
		TEST_ASSERT(!QDELETED(age), "[form] не получил возраст.")
		for(var/stage in 1 to 5)
			age.evo_time = world.time - age.stage_time - 1 SECONDS
			SEND_SIGNAL(body, COMSIG_RUNE_EVOLUTION)
		var/obj/effect/proc_holder/spell/targeted/shapeshift/dragon/dragon = locate() in body.mob_spell_list
		var/obj/effect/proc_holder/spell/aimed/fireball/flame = locate() in body.mob_spell_list
		person.transfer_to(other)
		TEST_ASSERT(other.mind == person && independent.action.owner == other, "[form] потерял заклинание разума при переносе.")
		TEST_ASSERT(dragon?.action.owner == body && flame?.action.owner == body && length(person.spell_list) == 1, "Заклинания эволюции [form] перешли с разумом в чужое тело.")
		person.transfer_to(body)
		var/obj/shapeshift_holder/holder = dragon.cast(list(body), body)
		TEST_ASSERT(istype(holder) && holder.shape?.mind == person, "[form] не принял временную форму дракона.")
		var/mob/living/shape = holder.shape
		allocated += shape
		TEST_ASSERT(dragon.granted_to(shape) && flame.action.owner == shape && (flame in shape.mob_spell_list), "Временная форма [form] потеряла свои заклинания.")
		if(form == /datum/species/lizard/ashwalker/western)
			body.set_species(/datum/species/human)
			TEST_ASSERT(QDELETED(flame) && !QDELETED(dragon) && dragon.granted_to(shape), "При утрате возраста не снят огненный шар или потеряна возможность вернуться.")
		TEST_ASSERT(dragon.Restore(shape) && person.current == body && QDELETED(shape), "[form] потерял связь при возврате.")
		if(!QDELETED(age))
			TEST_ASSERT(flame.action.owner == body && dragon.granted_to(body), "Вернувшееся тело [form] не получило исходные заклинания.")
			body.set_species(/datum/species/human)
		TEST_ASSERT(QDELETED(age) && QDELETED(flame) && QDELETED(dragon) && !(FACTION_ASHWALKER in body.faction), "Человек сохранил возраст, заклинания или фракцию [form].")
		TEST_ASSERT(independent.action.owner == body && (independent in person.spell_list), "Снятие [form] затронуло чужой огненный шар.")

/datum/unit_test/species_effects_lifecycle/ashwalker_factions/Run()
	for(var/form in list(/datum/species/lizard/ashwalker, /datum/species/lizard/ashwalker/eastern, /datum/species/lizard/ashwalker/western))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(form)
		TEST_ASSERT(FACTION_ASHWALKER in body.faction, "[form] не получил фракцию племени.")
		TEST_ASSERT(!(FACTION_ASHWALKER in body.copy_permanent_factions()), "Снимок для клона сохранил временную фракцию [form].")
		body.grant_factions(src, FACTION_ASHWALKER)
		body.set_species(/datum/species/human)
		TEST_ASSERT(FACTION_ASHWALKER in body.faction, "Потеря [form] отозвала членство в племени от другого источника.")
		body.revoke_factions(src)
		TEST_ASSERT(!(FACTION_ASHWALKER in body.faction), "После отзыва последнего источника сохранилась фракция [form].")
		body.set_species(form)
		body.add_faction(FACTION_ASHWALKER)
		body.set_species(/datum/species/human)
		TEST_ASSERT((FACTION_ASHWALKER in body.faction) && (FACTION_ASHWALKER in body.copy_permanent_factions()), "Потеря [form] отозвала постоянное членство в племени.")

/datum/unit_test/species_effects_lifecycle/ashwalker/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.mind_initialize()
	allocated += body.mind
	var/obj/effect/proc_holder/spell/aimed/fireball/independent = allocate(/obj/effect/proc_holder/spell/aimed/fireball)
	body.mind.AddSpell(independent)
	var/previous_spell_count = length(body.mind.spell_list)
	var/previous_body_spells = length(body.mob_spell_list)
	body.faction |= "independent"
	var/previous_faction_count = length(body.faction)
	body.set_species(/datum/species/lizard/ashwalker)
	var/datum/component/ash_age/age = body.GetComponent(/datum/component/ash_age)
	TEST_ASSERT_NOTNULL(age, "Пеплоход не получил эволюцию.")
	TEST_ASSERT(body.has_quirk(/datum/quirk/estrous_detection), "Пеплоход не получил свой квирк.")
	for(var/stage in 1 to 5)
		// Дробный world.time теряет точность при вычитании и сложении двадцати минут.
		age.evo_time = world.time - age.stage_time - 1 SECONDS
		age.check_evolution(body)
		TEST_ASSERT_EQUAL(age.current_stage, stage, "Эволюция не достигла очередной ступени.")
	var/evolved_burnmod = body.dna.species.burnmod
	TEST_ASSERT(HAS_TRAIT(body, TRAIT_LAVA_IMMUNE), "Пеплоход не получил защиту от лавы.")
	TEST_ASSERT_EQUAL(length(body.mob_spell_list), previous_body_spells + 2, "Эволюция не выдала оба заклинания телу.")
	TEST_ASSERT_EQUAL(length(body.mind.spell_list), previous_spell_count, "Эволюция изменила список заклинаний разума.")
	body.set_species(/datum/species/lizard/ashwalker)
	TEST_ASSERT_EQUAL(body.GetComponent(/datum/component/ash_age), age, "Повторное применение сбросило возраст.")
	TEST_ASSERT_EQUAL(body.dna.species.burnmod, evolved_burnmod, "Повторное применение изменило защиту от ожогов.")
	TEST_ASSERT_EQUAL(length(body.mob_spell_list), previous_body_spells + 2, "Повторное применение продублировало способности эволюции.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(QDELETED(age) && !(age in SSprocessing.processing), "Компонент эволюции продолжает обрабатывать человека.")
	TEST_ASSERT(!HAS_TRAIT(body, TRAIT_LAVA_IMMUNE), "У человека осталась защита от лавы.")
	TEST_ASSERT(!body.has_quirk(/datum/quirk/estrous_detection), "У человека остался квирк пеплохода.")
	TEST_ASSERT(!body.has_language(/datum/language/draconic, SPOKEN_LANGUAGE), "У человека остался язык пеплохода.")
	TEST_ASSERT_EQUAL(length(body.faction), previous_faction_count, "Потеря вида не восстановила состав фракций.")
	TEST_ASSERT("independent" in body.faction, "Потеря вида сбросила чужую фракцию.")
	TEST_ASSERT_EQUAL(length(body.mind.spell_list), previous_spell_count, "У человека остались заклинания эволюции.")
	TEST_ASSERT_EQUAL(length(body.mob_spell_list), previous_body_spells, "Тело сохранило способности эволюции после выхода из вида.")
	TEST_ASSERT(independent in body.mind.spell_list, "Удалено стороннее заклинание того же типа.")
	body.add_quirk(/datum/quirk/estrous_detection)
	body.set_species(/datum/species/lizard/ashwalker)
	body.set_species(/datum/species/human)
	TEST_ASSERT(body.has_quirk(/datum/quirk/estrous_detection), "Потеря вида забрала ранее полученный квирк.")

/datum/unit_test/species_effects_lifecycle/protean_nested/proc/change_again(mob/living/carbon/human/body, datum/species/gained)
	SIGNAL_HANDLER
	if(istype(gained, /datum/species/mammal/protean))
		body.set_species(/datum/species/human)

/datum/unit_test/species_effects_lifecycle/protean_nested/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/species/mammal/protean/previous = allocate(/datum/species/mammal/protean)
	RegisterSignal(body, COMSIG_SPECIES_GAIN, PROC_REF(change_again))
	body.set_species(previous)
	UnregisterSignal(body, COMSIG_SPECIES_GAIN)
	TEST_ASSERT(body.dna.species.type == /datum/species/human && !get_protean_modsuit(body), "Вложенная смена оставила костюм Protean на человеке.")
	TEST_ASSERT(!previous.signal_procs?[body]?[COMSIG_MOB_ORGAN_ADD] && !previous.signal_procs?[body]?[COMSIG_CARBON_POST_ATTACH_LIMB], "Прежний вид заново подключился к телу.")
	var/obj/item/bodypart/chest = body.get_bodypart(BODY_ZONE_CHEST)
	previous.on_limb_attached(body, chest)
	TEST_ASSERT_NULL(chest.GetComponent(/datum/component/protean_limb), "Устаревший сигнал выдал компонент Protean.")

/datum/unit_test/species_organ_reentry
	var/obj/item/organ/observed
	var/marked = FALSE

/datum/unit_test/species_organ_reentry/proc/change_species(mob/living/carbon/body, obj/item/organ/added)
	SIGNAL_HANDLER
	if(added.slot != ORGAN_SLOT_ADAMANTINE_RESONATOR || observed)
		return
	observed = added
	marked = added.organ_origin == ORGAN_ORIGIN_SPECIES
	body.set_species(/datum/species/human)

/datum/unit_test/species_organ_reentry/proc/keep_removed(mob/living/carbon/body, obj/item/organ/removed)
	SIGNAL_HANDLER
	if(removed == observed)
		removed.forceMove(get_turf(body))

/datum/unit_test/species_organ_reentry/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(change_species))
	body.set_species(/datum/species/golem/adamantine)
	UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
	TEST_ASSERT(marked && QDELETED(observed), "Вложенная смена вида не распознала свежий резонатор как штатный орган.")
	TEST_ASSERT(istype(body.dna.species, /datum/species/human) && !body.dna.losing_species && !HAS_TRAIT(body, TRAIT_ANTIMAGIC), "Прерванный вид вернул бонус материала.")
	TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_VOICE) && !body.getorganslot(ORGAN_SLOT_ADAMANTINE_RESONATOR) && body.getorganslot(ORGAN_SLOT_HEART), "Прерванная выдача добавила голосовой аппарат или затёрла новое сердце.")
	observed = body.getorganslot(ORGAN_SLOT_LIVER)
	allocated += observed
	RegisterSignal(body, COMSIG_MOB_ORGAN_REMOVE, PROC_REF(keep_removed))
	body.set_species(/datum/species/lizard)
	UnregisterSignal(body, COMSIG_MOB_ORGAN_REMOVE)
	TEST_ASSERT(!QDELETED(observed) && !observed.owner && observed.loc == get_turf(body), "Смена вида удалила забранный обработчиком предмет.")
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_LIVER) && body.getorganslot(ORGAN_SLOT_LIVER) != observed, "Освободившийся слот остался пустым.")

/datum/unit_test/species_effects_lifecycle/faction_sources/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.faction |= "plants"
	body.set_species(/datum/species/pod)
	var/datum/independent = allocate(/datum)
	body.grant_factions(independent, list("plants", "vines", "slime"))
	body.grant_factions(independent, "vines")
	var/list/saved = body.copy_permanent_factions()
	TEST_ASSERT(("plants" in saved) && !("vines" in saved) && !("slime" in saved), "Снимок клона скопировал временные фракции или потерял исходную.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(("plants" in body.faction) && ("vines" in body.faction), "Вид снял фракцию другого источника.")
	var/obj/item/organ/heart/gland/slime/gland = allocate(/obj/item/organ/heart/gland/slime)
	TEST_ASSERT(gland.Insert(body, TRUE, FALSE) && body.has_language(/datum/language/slime, SPOKEN_LANGUAGE), "Железа не выдала язык.")
	qdel(independent)
	TEST_ASSERT(("plants" in body.faction) && !("vines" in body.faction) && ("slime" in body.faction), "Удаление источника нарушило учёт общих фракций.")
	gland.Remove(TRUE)
	TEST_ASSERT(!("slime" in body.faction) && !body.has_language(/datum/language/slime, SPOKEN_LANGUAGE) && !body.GetComponent(/datum/component/sourced_effect/faction_membership), "После снятия железы остались фракция, язык или подписки.")
	body.set_species(/datum/species/golem/clockwork)
	body.grant_factions(src, "ratvar")
	body.set_species(/datum/species/human)
	TEST_ASSERT("ratvar" in body.faction, "Смена материала отняла фракцию слуги Ратвара.")
	body.revoke_factions(src)
	TEST_ASSERT(!("ratvar" in body.faction) && ("plants" in body.faction), "Права последнего источника не отозваны.")

/datum/unit_test/species_effects_lifecycle/master_factions/Run()
	var/mob/living/carbon/human/master = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/servant = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	master.mind_initialize()
	servant.mind_initialize()
	var/datum/mind/person = servant.mind
	allocated += list(master.mind, person)
	master.faction |= "plants"
	servant.faction |= "vines"
	other.faction |= "independent"
	person.enslave_mind_to_creator(master)
	TEST_ASSERT(("plants" in servant.faction) && ("vines" in master.faction), "Связь разума не обменяла фракции.")
	TEST_ASSERT(person.try_transfer_from(servant, other), "Не удалось перенести разум слуги.")
	TEST_ASSERT(!("plants" in servant.faction) && !("vines" in master.faction) && ("plants" in other.faction) && ("independent" in master.faction), "После переноса остались права старого тела.")
	other.grant_factions(src, "plants")
	person.set_enslaved_to(null)
	TEST_ASSERT(("plants" in other.faction) && !("independent" in master.faction), "Освобождение затронуло чужой источник или оставило права хозяину.")
	other.revoke_factions(src)
	TEST_ASSERT(!("plants" in other.faction), "Осталась фракция бывшего хозяина.")

/datum/unit_test/species_effects_lifecycle/vent_sources/proc/deny_entry(mob/living/body)
	SIGNAL_HANDLER
	return COMPONENT_DENY_VENTCRAWL

/datum/unit_test/species_effects_lifecycle/vent_sources/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.AddElement(/datum/element/ventcrawling, given_tier = VENTCRAWLER_NUDE)
	body.set_species(/datum/species/golem/plastic)
	TEST_ASSERT_EQUAL(body.ventcrawl_tier(), VENTCRAWLER_NUDE, "Совпавшие источники повысили уровень доступа к вентиляции.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(body.can_enter_vent(), "Потеря пластиковой формы забрала независимую способность.")
	var/obj/item/organ/heart/gland/ventcrawling/gland = allocate(/obj/item/organ/heart/gland/ventcrawling)
	TEST_ASSERT(gland.Insert(body, TRUE, FALSE), "Не удалось установить железу вентиляции.")
	var/obj/item/item = allocate(/obj/item/crowbar)
	TEST_ASSERT(body.put_in_hands(item) && !body.can_enter_vent(), "Ограниченный доступ пропустил предмет в руке.")
	gland.activate()
	gland.activate()
	TEST_ASSERT(body.ventcrawl_tier() == VENTCRAWLER_ALWAYS && body.can_enter_vent(), "Железа не повысила уровень доступа.")
	RegisterSignal(body, COMSIG_CHECK_VENTCRAWL, PROC_REF(deny_entry))
	TEST_ASSERT(!body.ventcrawl_tier() && !body.can_enter_vent(), "Запрет проиграл двум источникам способности.")
	UnregisterSignal(body, COMSIG_CHECK_VENTCRAWL)
	gland.Remove(TRUE)
	TEST_ASSERT(body.ventcrawl_tier() == VENTCRAWLER_NUDE && !body.can_enter_vent(), "После извлечения железы сохранился повышенный доступ.")
	body.RemoveElement(/datum/element/ventcrawling, given_tier = VENTCRAWLER_NUDE)
	TEST_ASSERT(!body.ventcrawl_tier() && !body.GetComponent(/datum/component/sourced_effect/ventcrawling), "Остались подписки формы, железы или элемента.")
	var/datum/element/ventcrawling/timed = SSdcs.GetElement(list(/datum/element/ventcrawling, 1 MINUTES, VENTCRAWLER_ALWAYS))
	body.AddElement(/datum/element/ventcrawling, 1 MINUTES, VENTCRAWLER_ALWAYS)
	body.AddElement(/datum/element/ventcrawling, 1 MINUTES, VENTCRAWLER_ALWAYS)
	TEST_ASSERT(timed.expiry_timers?[body] && body.ventcrawl_tier() == VENTCRAWLER_ALWAYS, "Повтор временного права потерял срок или уровень.")
	timed.Detach(body)
	TEST_ASSERT(!timed.expiry_timers?[body] && !body.ventcrawl_tier(), "Окончание временного права оставило таймер или доступ.")
	body.AddElement(/datum/element/ventcrawling, 1 MINUTES, VENTCRAWLER_ALWAYS)
	qdel(body)
	TEST_ASSERT(!timed.expiry_timers?[body], "Таймер доступа удерживает удалённое тело.")

/datum/unit_test/species_effects_lifecycle/vent_connection/Run()
	var/obj/machinery/atmospherics/components/unary/vent_pump/entry = allocate(/obj/machinery/atmospherics/components/unary/vent_pump, run_loc_floor_bottom_left)
	var/obj/machinery/atmospherics/components/unary/vent_scrubber/exit = allocate(/obj/machinery/atmospherics/components/unary/vent_scrubber, get_step(run_loc_floor_bottom_left, EAST))
	var/list/original = entry.parents
	var/datum/pipeline/network = allocate(/datum/pipeline)
	entry.parents = list(network)
	network.other_atmosmch += entry
	TEST_ASSERT_NULL(entry.ventcrawl_connection(), "Одинокая решётка принята за целую сеть.")
	network.other_atmosmch += exit
	TEST_ASSERT_EQUAL(entry.ventcrawl_connection(), network, "Смежные устройства не образовали доступный проход.")
	entry.welded = TRUE
	TEST_ASSERT_NULL(entry.ventcrawl_connection(), "После сварки вход остался доступен.")
	entry.welded = FALSE
	var/datum/pipeline/replacement = allocate(/datum/pipeline)
	entry.parents[1] = replacement
	replacement.other_atmosmch += list(entry, exit)
	TEST_ASSERT_EQUAL(entry.ventcrawl_connection(), replacement, "Смена подключения вернула прежнюю сеть.")
	entry.parents = original
	network.other_atmosmch.Cut()
	replacement.other_atmosmch.Cut()

/datum/unit_test/species_effects_lifecycle/shared_elements/proc/change_form(mob/living/carbon/human/body, datum/element/element)
	SIGNAL_HANDLER
	if(istype(element, /datum/element/stackable/photosynthesis))
		body.set_species(/datum/species/human)

/datum/unit_test/species_effects_lifecycle/shared_elements/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.AddElement(/datum/element/stackable/soft_landing)
	body.set_species(/datum/species/jelly)
	body.set_species(/datum/species/human)
	TEST_ASSERT(body.intercept_zImpact(list(body)) & FALL_INTERCEPTED, "Смена вида сняла внешнее мягкое приземление.")
	body.RemoveElement(/datum/element/stackable/soft_landing)
	TEST_ASSERT(!(body.intercept_zImpact(list(body)) & FALL_INTERCEPTED), "После последнего источника падение осталось мягким.")
	var/datum/element/stackable/photosynthesis/light = SSdcs.GetElement(list(/datum/element/stackable/photosynthesis))
	body.AddElement(/datum/element/stackable/photosynthesis)
	RegisterSignal(body, COMSIG_ELEMENT_ATTACH, PROC_REF(change_form))
	body.set_species(/datum/species/pod)
	UnregisterSignal(body, COMSIG_ELEMENT_ATTACH)
	TEST_ASSERT(body.dna.species.type == /datum/species/human && light.attached_atoms?[body] == 1, "Вложенная смена во время выдачи изменила внешний фотосинтез.")
	for(var/form in list(/datum/species/golem/wood, /datum/species/pod))
		body.set_species(form)
		TEST_ASSERT_EQUAL(light.attached_atoms?[body], 2, "Вид [form] не добавил ровно один вклад.")
	body.set_species(/datum/species/pod/pseudo_weak)
	var/datum/element/stackable/photosynthesis/weak = locate() in body.dna.species.species_elements
	TEST_ASSERT(weak != light && weak.light_nutrition_gain == 3 && weak.light_oxyheal == -1 && weak.light_toxheal == -0.7, "Слабый подменил коэффициенты обычного растения.")
	TEST_ASSERT_EQUAL(light.attached_atoms?[body], 1, "На теле остался обычный фотосинтез предыдущего вида.")
	qdel(body)
	TEST_ASSERT(!light.attached_atoms?[body] && !weak.attached_atoms?[body], "Общий элемент удерживает удалённое тело.")

/datum/unit_test/species_effects_lifecycle/diona_growth/Run()
	var/mob/living/carbon/human/body = allocate_four_arm_body()
	var/datum/species/diona/pod/plant = new
	plant.limb_additions = body.dna.species.limb_additions.Copy()
	body.set_species(plant)
	var/datum/element/stackable/diona_regrowth/element = locate() in plant.species_elements
	var/datum/diona_growth/state = element.growth[body]
	var/obj/item/bodypart/lower = body.limbs_by_id[BODY_ZONE_L_ARM]
	var/obj/item/bodypart/upper = body.limbs_by_id["upper_left"]
	allocated += upper
	upper.drop_limb()
	state.recover(body, FALSE, 0)
	TEST_ASSERT(!state.growing_id && !body.limbs_by_id["upper_left"], "В темноте начался рост.")
	state.recover(body, TRUE, 0)
	TEST_ASSERT_EQUAL(state.growing_id, "upper_left", "Рост не различает две левые руки.")
	TEST_ASSERT(upper.attach_limb(body, TRUE, "upper_left") && !state.growing_id, "Пересадка не остановила рост в том же месте.")
	upper.drop_limb()
	state.recover(body, TRUE, 0)
	TEST_ASSERT(!body.limbs_by_id["upper_left"], "Новая ампутация унаследовала время прежней.")
	state.recover(body, TRUE, 0)
	TEST_ASSERT(body.limbs_by_id["upper_left"] && body.limbs_by_id[BODY_ZONE_L_ARM] == lower, "Вместе с отращиванием изменилась другая рука.")
	lower.force_wound_upwards(/datum/wound/blunt/moderate)
	var/datum/wound/blunt/moderate/wound = lower.get_wound_type(/datum/wound/blunt/moderate)
	TEST_ASSERT_NOTNULL(wound, "Не удалось создать вывих для проверки срастания.")
	state.mend_wounds(body)
	TEST_ASSERT(state.mend_progress?[wound], "Не началось срастание вывиха.")
	wound.remove_wound()
	TEST_ASSERT(!state.mend_progress?[wound], "Прогресс сохранил снятую рану.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(QDELETED(state) && !element.growth?[body], "Обработка роста пережила потерю вида.")

/datum/unit_test/species_effects_lifecycle/plant_life/Run()
	for(var/form in list(/datum/species/pod, /datum/species/pod/pseudo_weak, /datum/species/golem/wood, /datum/species/diona, /datum/species/diona/pod, /datum/species/mush))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(form)
		var/datum/species/plant = body.dna.species
		body.nutrition = NUTRITION_LEVEL_STARVING + 50
		var/initial_damage = body.getBruteLoss()
		SEND_SIGNAL(body, COMSIG_CARBON_POST_BIOLOGY, SSMOBS_DT, 1)
		TEST_ASSERT_EQUAL(body.getBruteLoss(), initial_damage, "[form] увядает на самой границе голода.")
		body.nutrition--
		SEND_SIGNAL(body, COMSIG_CARBON_POST_BIOLOGY, SSMOBS_DT, 2)
		var/expected_damage = form == /datum/species/mush ? 0 : 2
		TEST_ASSERT(abs(body.getBruteLoss() - initial_damage - expected_damage) < 0.01, "Неверный урон от увядания [form].")
		body.set_species(/datum/species/human)
		var/remaining_damage = body.getBruteLoss()
		SEND_SIGNAL(body, COMSIG_CARBON_POST_BIOLOGY, SSMOBS_DT, 3)
		TEST_ASSERT_EQUAL(body.getBruteLoss(), remaining_damage, "После потери [form] осталось увядание.")
		TEST_ASSERT(!plant.signal_procs?[body]?[COMSIG_CARBON_REAGENT_METABOLISM] && !plant.signal_procs?[body]?[COMSIG_MOB_ON_NEW_MIND], "[form] оставил подписку прежнего тела.")

/datum/unit_test/species_effects_lifecycle/reagent_reactions/proc/check_dose(mob/living/carbon/human/body, reagent_type, expected_tox, intercept)
	body.reagents.clear_reagents()
	body.reagents.add_reagent(reagent_type, 5)
	var/datum/reagent/chem = body.reagents.get_reagent(reagent_type)
	TEST_ASSERT_NOTNULL(chem, "Не удалось подготовить [reagent_type].")
	var/volume = chem.volume
	var/tox = body.getToxLoss()
	var/handled = body.dispatch_life_function(COMSIG_CARBON_REAGENT_METABOLISM, SSMOBS_DT, 1, LIFE_FUNCTION_FILTER, chem)
	TEST_ASSERT_EQUAL(handled, intercept, "[body.dna.species.type] неправильно обработал продолжение метаболизма [reagent_type].")
	TEST_ASSERT(abs(body.getToxLoss() - tox - expected_tox * CONFIG_GET(number/damage_multiplier)) < 0.01, "Неверная токсичность [reagent_type] у [body.dna.species.type].")
	var/dose = (expected_tox || intercept) ? REAGENTS_METABOLISM : 0
	TEST_ASSERT(abs(volume - chem.volume - dose) < 0.001, "[body.dna.species.type] списал неправильную дозу [reagent_type].")

/datum/unit_test/species_effects_lifecycle/reagent_reactions/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	for(var/form in list(/datum/species/pod, /datum/species/pod/pseudo_weak, /datum/species/golem/wood, /datum/species/mush, /datum/species/diona, /datum/species/diona/pod))
		body.set_species(form)
		var/is_diona = istype(body.dna.species, /datum/species/diona)
		var/is_mushroom = form == /datum/species/mush
		check_dose(body, /datum/reagent/toxin/plantbgone, is_diona ? 6 : (is_mushroom ? 0 : 3), !is_mushroom)
		check_dose(body, /datum/reagent/toxin/plantbgone/weedkiller, is_diona ? 6 : (is_mushroom ? 3 : 0), is_diona || is_mushroom)
		check_dose(body, /datum/reagent/medicine/bicaridine, 0, is_diona)
		body.setToxLoss(0)
	body.set_species(/datum/species/fly)
	check_dose(body, /datum/reagent/toxin/pestkiller, 3, TRUE)
	body.set_species(/datum/species/arachnid)
	check_dose(body, /datum/reagent/toxin/pestkiller, 3, FALSE)
	body.reagents.clear_reagents()
	body.reagents.add_reagent(/datum/reagent/toxin/pestkiller, REAGENTS_METABOLISM)
	var/datum/reagent/last_dose = body.reagents.get_reagent(/datum/reagent/toxin/pestkiller)
	body.reagents.metabolize_reagent(body, last_dose, SSMOBS_DT, 2)
	TEST_ASSERT(QDELETED(last_dose) && !body.reagents.has_reagent(/datum/reagent/toxin/pestkiller), "Последняя доза не была израсходована.")
	body.set_species(/datum/species/human)
	check_dose(body, /datum/reagent/toxin/pestkiller, 0, FALSE)
	check_dose(body, /datum/reagent/toxin/plantbgone, 0, FALSE)

/datum/unit_test/species_effects_lifecycle/nymph_membership/Run()
	var/mob/living/carbon/human/host = allocate(/mob/living/carbon/human)
	var/mob/living/simple_animal/diona_nymph/first = allocate(/mob/living/simple_animal/diona_nymph)
	var/mob/living/simple_animal/diona_nymph/second = allocate(/mob/living/simple_animal/diona_nymph)
	var/turf/position = get_turf(host)
	var/datum/species/original = host.dna.species
	TEST_ASSERT(first.can_sample(host, original, first.mind, first.key, host.mind, host.real_name), "Соседний человек не принят в качестве донора.")
	host.set_species(/datum/species/diona)
	TEST_ASSERT(!first.can_sample(host, original, first.mind, first.key, host.mind, host.real_name), "Смена вида донора не прервала забор пробы.")
	TEST_ASSERT(first.do_merge(host) && second.do_merge(host), "Две нимфы не смогли слиться с одной дионой.")
	var/first_alert = "nymph screen alert-[REF(first)]"
	var/second_alert = "nymph screen alert-[REF(second)]"
	var/inner_alert = "gestalt screen alert-[REF(first)]"
	TEST_ASSERT(host.alerts[first_alert] && host.alerts[second_alert] && first.alerts[inner_alert], "Отсутствуют независимые уведомления участников.")
	host.set_species(/datum/species/diona/pod)
	TEST_ASSERT(first.loc == host && second.loc == host, "При смене подвида совместимый гештальт распался.")
	first.forceMove(position)
	TEST_ASSERT(!host.alerts[first_alert] && !first.alerts[inner_alert] && host.alerts[second_alert], "Внешний выход затронул чужую связь или оставил уведомления.")
	TEST_ASSERT(first.do_merge(host), "Повторное слияние после внешнего выхода не удалось.")
	host.set_species(/datum/species/human)
	TEST_ASSERT(first.loc == position && second.loc == position && !host.alerts[first_alert] && !host.alerts[second_alert], "У прежнего гештальта остались нимфы или уведомления.")
	host.set_species(/datum/species/diona)
	TEST_ASSERT(first.do_merge(host) && second.do_merge(host), "Не удалось подготовить удаление участников.")
	qdel(second)
	TEST_ASSERT(!host.alerts[second_alert] && host.alerts[first_alert], "Удаление одной нимфы затронуло вторую.")
	qdel(host)
	TEST_ASSERT(!QDELETED(first) && first.loc == position && !first.alerts[inner_alert], "Удаление гештальта не освободило нимфу и её уведомление.")

/datum/unit_test/species_effects_lifecycle/nymph_carry/Run()
	var/mob/living/carbon/human/holder = allocate(/mob/living/carbon/human)
	var/mob/living/simple_animal/diona_nymph/nymph = allocate(/mob/living/simple_animal/diona_nymph)
	var/turf/position = get_turf(nymph)
	holder.put_in_hands(allocate(/obj/item/crowbar))
	holder.put_in_hands(allocate(/obj/item/crowbar))
	nymph.pickup_by(holder)
	TEST_ASSERT(nymph.loc == position && !(locate(/obj/item/carry_nymph) in position), "Занятые руки оставили нимфу в предмете.")
	holder.drop_all_held_items()
	nymph.pickup_by(holder)
	var/obj/item/carry_nymph/carrier = nymph.loc
	TEST_ASSERT(istype(carrier) && carrier.loc == holder && carrier.nymph == nymph, "Нимфу не взяли в свободную руку.")
	nymph.forceMove(position)
	TEST_ASSERT(QDELETED(carrier) && nymph.loc == position && !holder.get_active_held_item(), "После внешнего перемещения нимфы остался пустой предмет.")
	nymph.pickup_by(holder)
	carrier = nymph.loc
	TEST_ASSERT(istype(carrier), "Не удалось снова взять нимфу.")
	qdel(carrier)
	TEST_ASSERT(!QDELETED(nymph) && nymph.loc == position, "Предмет при удалении забрал с собой нимфу.")

/datum/unit_test/species_effects_lifecycle/health_display/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/first = allocate(/datum)
	var/datum/second = allocate(/datum)
	var/datum/third = allocate(/datum)
	body.set_screwyhud(SCREWYHUD_CRIT)
	body.set_screwyhud(SCREWYHUD_HEALTHY, first)
	body.set_screwyhud(SCREWYHUD_DEAD, second)
	body.set_screwyhud(SCREWYHUD_HEALTHY, third)
	body.set_screwyhud(SCREWYHUD_HEALTHY, first)
	qdel(third)
	TEST_ASSERT_EQUAL(body.hal_screwyhud, SCREWYHUD_HEALTHY, "Снятие одинакового эффекта потеряло приоритет последнего источника.")
	body.set_screwyhud(SCREWYHUD_NONE, first)
	TEST_ASSERT_EQUAL(body.hal_screwyhud, SCREWYHUD_DEAD, "Предыдущий эффект не вернулся.")
	qdel(second)
	TEST_ASSERT_EQUAL(body.hal_screwyhud, SCREWYHUD_CRIT, "Последняя отмена затёрла исходное показание здоровья.")
	TEST_ASSERT_NULL(body.GetComponent(/datum/component/sourced_effect/health_display), "Компонент пережил все источники.")

/datum/unit_test/species_effects_lifecycle/undead_forms/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/list/forms = list(
		/datum/species/mammal/undead = /obj/item/organ/infection/undead/mammal,
		/datum/species/insect/undead = /obj/item/organ/infection/undead/insect,
		/datum/species/lizard/undead = /obj/item/organ/infection/undead/lizard,
	)
	var/obj/item/organ/previous
	body.set_screwyhud(SCREWYHUD_DEAD)
	for(var/form in forms)
		body.set_species(form)
		var/obj/item/organ/infection = body.getorganslot(ORGAN_SLOT_ZOMBIE)
		TEST_ASSERT(infection && infection.type == forms[form] && infection.owner == body && infection.organ_origin == ORGAN_ORIGIN_SPECIES, "У [form] неверный штатный орган нежити.")
		TEST_ASSERT(!previous || QDELETED(previous), "Прежняя штатная разновидность осталась после смены вида.")
		TEST_ASSERT(istype(body.getorganslot(ORGAN_SLOT_HEART), /obj/item/organ/heart/decayed_heart), "У [form] потеряно особое сердце.")
		TEST_ASSERT(istype(body.getorganslot(ORGAN_SLOT_TONGUE), /obj/item/organ/tongue/zombie), "У [form] не тот язык.")
		TEST_ASSERT_EQUAL(!!istype(body.getorganslot(ORGAN_SLOT_EYES), /obj/item/organ/eyes/decayed), form == /datum/species/insect/undead, "Глаза насекомого не соответствуют форме [form].")
		TEST_ASSERT_EQUAL(body.hal_screwyhud, SCREWYHUD_HEALTHY, "Форма не выдала собственный эффект здоровья.")
		previous = infection
	body.set_species(/datum/species/human)
	TEST_ASSERT(QDELETED(previous) && !body.getorganslot(ORGAN_SLOT_ZOMBIE), "Штатный орган остался на человеке.")
	TEST_ASSERT_EQUAL(body.hal_screwyhud, SCREWYHUD_DEAD, "После выхода из нежити не вернулся прежний эффект.")
	var/obj/item/organ/foreign = allocate(/obj/item/organ/infection/undead/insect)
	TEST_ASSERT(foreign.Insert(body), "Не установился донорский орган.")
	body.set_species(/datum/species/mammal/undead)
	body.set_species(/datum/species/lizard/undead)
	body.set_species(/datum/species/human)
	TEST_ASSERT(foreign.owner == body && foreign == body.getorganslot(ORGAN_SLOT_ZOMBIE), "Смена подвида вытеснила чужой трансплантат.")

/datum/unit_test/species_effects_lifecycle/undead_quirk/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	var/datum/quirk/undead/quirk = allocate(/datum/quirk/undead, body)
	ADD_TRAIT(body, TRAIT_NOBREATH, ROUNDSTART_TRAIT)
	var/datum/quirk/hungry/hunger = allocate(/datum/quirk/hungry, body)
	var/datum/quirk/thirsty/thirst = allocate(/datum/quirk/thirsty, body)
	var/obj/item/organ/accessory/periodic/undead/gland = body.getorganslot(ORGAN_SLOT_UNDEAD_GLAND)
	TEST_ASSERT(istype(gland) && (body.mob_biotypes & MOB_UNDEAD) && (gland in SSquirks.processing) && !(gland in SSobj.processing), "Железа не подключилась к нужному циклу.")
	TEST_ASSERT(abs(body.physiology.hunger_mod - 3.6) < 0.001 && abs(body.physiology.thirst_mod - 3.6) < 0.001, "Вклады расхода не скомбинировались.")
	gland.process(1)
	TEST_ASSERT_EQUAL(body.hal_screwyhud, SCREWYHUD_HEALTHY, "Нет эффекта на HUD от квирка.")
	gland.setOrganDamage(gland.maxHealth)
	TEST_ASSERT(!(gland in SSquirks.processing) && body.hal_screwyhud == SCREWYHUD_NONE && !(body.mob_biotypes & MOB_UNDEAD), "Отказавшая железа оставила эффекты.")
	TEST_ASSERT(HAS_TRAIT(body, TRAIT_NOBREATH) && !HAS_TRAIT_FROM(body, TRAIT_NOBREATH, REF(gland)), "Повреждение одного органа нарушило независимый источник дыхания.")
	gland.setOrganDamage(7)
	TEST_ASSERT((gland in SSquirks.processing) && HAS_TRAIT_FROM(body, TRAIT_NOBREATH, REF(gland)), "Ремонт не вернул работу железы.")
	quirk.transfer_mob(other)
	TEST_ASSERT(gland.owner == other && gland.damage == 7 && !(body.mob_biotypes & MOB_UNDEAD) && (other.mob_biotypes & MOB_UNDEAD), "Нарушен перенос повреждённого органа.")
	TEST_ASSERT(abs(body.physiology.hunger_mod - 2) < 0.001 && abs(body.physiology.thirst_mod - 2) < 0.001, "Перенос квирка изменил чужое потребление.")
	other.set_species(/datum/species/lizard/undead)
	qdel(quirk)
	TEST_ASSERT((other.mob_biotypes & MOB_UNDEAD) && other.hal_screwyhud == SCREWYHUD_HEALTHY && HAS_TRAIT(other, TRAIT_NOBREATH), "Снятие квирка затёрло эффекты вида.")
	TEST_ASSERT(QDELETED(gland) && !(gland in SSquirks.processing), "Контроллер сохранил удалённую железу.")
	REMOVE_TRAIT(body, TRAIT_NOBREATH, ROUNDSTART_TRAIT)
	qdel(hunger)
	qdel(thirst)
	TEST_ASSERT(!HAS_TRAIT(body, TRAIT_NOBREATH) && abs(body.physiology.hunger_mod - 1) < 0.001 && abs(body.physiology.thirst_mod - 1) < 0.001, "Остались эффекты снятых квирков.")

/datum/unit_test/species_effects_lifecycle/zombie_stamina/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/bodypart/arm = body.get_bodypart(BODY_ZONE_L_ARM)
	arm.incoming_stam_mult = 0.5
	body.set_species(/datum/species/zombie/infectious)
	arm.receive_damage(brute = 2, stamina = 10)
	TEST_ASSERT(arm.owner == body && arm.brute_dam > 0 && !arm.stamina_dam && arm.incoming_stam_mult == 0.5, "Защита зомби изменила конечность или заблокировала обычный урон.")
	body.set_species(/datum/species/human)
	arm.receive_damage(stamina = 10)
	TEST_ASSERT(arm.stamina_dam > 0 && arm.incoming_stam_mult == 0.5, "Прежняя защита от утомления перешла к человеку.")

/datum/unit_test/species_effects_lifecycle/periodic_organs/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	var/datum/quirk/brainproblems/tumor_quirk = allocate(/datum/quirk/brainproblems, body)
	var/datum/quirk/restorative_metabolism/healing = allocate(/datum/quirk/restorative_metabolism, body)
	var/obj/item/organ/accessory/periodic/brain_tumor/tumor = body.getorganslot(ORGAN_SLOT_BRAIN_TUMOR)
	var/obj/item/organ/accessory/periodic/restorative/gland = body.getorganslot(ORGAN_SLOT_RESTORATIVE_GLAND)
	TEST_ASSERT(istype(tumor) && istype(gland) && HAS_TRAIT(body, TRAIT_RESTORATIVE_METABOLISM), "Органы квирков не выданы.")
	tumor.process(1)
	TEST_ASSERT(abs(body.getOrganLoss(ORGAN_SLOT_BRAIN) - 0.2) < 0.001, "Неверный дробный урон за тик.")
	body.adjustToxLoss(5, forced = TRUE)
	body.set_nutrition(100)
	var/damage = body.getToxLoss()
	gland.process(1)
	TEST_ASSERT(body.nutrition == 100 && body.getToxLoss() == damage, "Граничная сытость запустила лечение.")
	body.set_nutrition(200)
	gland.process(1)
	TEST_ASSERT(abs(body.nutrition - 199.5) < 0.001 && body.getToxLoss() < damage, "Не соблюдены лечение и стоимость тика.")
	gland.Remove(TRUE)
	TEST_ASSERT(!HAS_TRAIT(body, TRAIT_RESTORATIVE_METABOLISM) && !(gland in SSquirks.processing), "Снятая железа осталась активной.")
	TEST_ASSERT(gland.Insert(other), "Не удалось пересадить железу.")
	qdel(healing)
	TEST_ASSERT(gland.owner == other && HAS_TRAIT(other, TRAIT_RESTORATIVE_METABOLISM) && (gland in SSquirks.processing), "Снятие квирка у донора отключило пересаженную железу.")
	body.set_species(/datum/species/ipc)
	TEST_ASSERT(tumor.owner == body && tumor.zone == BODY_ZONE_CHEST && tumor.installed_limb_id(body) == BODY_ZONE_CHEST, "Опухоль не последовала за анатомическим местом носителя.")
	var/core_damage = body.getOrganLoss(ORGAN_SLOT_BRAIN)
	tumor.process(1)
	TEST_ASSERT(abs(body.getOrganLoss(ORGAN_SLOT_BRAIN) - core_damage - 0.2) < 0.001, "Опухоль не передала урон физическому носителю.")
	qdel(tumor_quirk)
	TEST_ASSERT(QDELETED(tumor) && !(tumor in SSquirks.processing), "Опухоль осталась в обработке после удаления.")

/datum/unit_test/species_effects_lifecycle/infection_task/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	var/obj/item/organ/infection/romerol/infection = implant_infection(body, /obj/item/organ/infection/romerol/nodamage)
	TEST_ASSERT(istype(infection) && infection.installed_in(body) && !infection.causes_damage, "Не установилась скрытая инфекция.")
	TEST_ASSERT(!implant_infection(body) && body.getorganslot(ORGAN_SLOT_ZOMBIE) == infection, "Повторная выдача вытеснила установленный орган.")
	body.death()
	infection.process(SSOBJ_DT)
	var/datum/organ_task/pending = infection.reanimation
	TEST_ASSERT(!QDELETED(pending), "Мёртвому телу с мозгом не назначен подъём.")
	infection.process(SSOBJ_DT)
	TEST_ASSERT_EQUAL(pending, infection.reanimation, "Повторная обработка перезапустила отсчёт.")
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	brain.Remove(TRUE, TRUE)
	allocated += brain
	TEST_ASSERT(QDELETED(pending) && !infection.reanimation, "Извлечение мозга сохранило отсчёт.")
	infection.process(SSOBJ_DT)
	TEST_ASSERT_NULL(infection.reanimation, "Отсчёт начался без мозга.")
	TEST_ASSERT(brain.Insert(body, TRUE, TRUE), "Мозг не вернулся в тело.")
	infection.process(SSOBJ_DT)
	pending = infection.reanimation
	TEST_ASSERT(!QDELETED(pending), "После возвращения мозга не начался новый отсчёт.")
	TEST_ASSERT(infection.Remove() == body && QDELETED(pending) && !infection.reanimation && !(infection in SSobj.processing), "Снятый орган сохранил задачу или обработку.")
	TEST_ASSERT(infection.Insert(body), "Повторная установка в прежнее тело не удалась.")
	infection.process(SSOBJ_DT)
	pending = infection.reanimation
	TEST_ASSERT(!QDELETED(pending), "Повторная установка не запустила новую задачу.")
	var/datum/species/human/variant = new
	variant.set_organ_socket(ORGAN_SLOT_BRAIN, variant.resolve_organ_socket(ORGAN_SLOT_BRAIN).socket, BODY_ZONE_CHEST)
	TEST_ASSERT(body.set_species(variant) && QDELETED(pending) && infection.zone == BODY_ZONE_CHEST, "Смена расположения мозга сохранила старый отсчёт или место заражения.")
	infection.process(SSOBJ_DT)
	pending = infection.reanimation
	TEST_ASSERT(!QDELETED(pending) && infection.transfer_to_clone(body, recipient), "Не удалось перенести орган с активным отсчётом.")
	TEST_ASSERT(QDELETED(pending) && !infection.reanimation && infection.installed_in(recipient) && infection.zone == BODY_ZONE_HEAD && body.stat == DEAD, "Пересадка перенесла прежнюю задачу или оживила донора.")
	var/obj/item/organ/infection/foreign = implant_infection(body, /obj/item/organ/infection/undead/lizard)
	TEST_ASSERT(foreign && !infection.transfer_to_clone(recipient, body) && foreign.installed_in(body) && infection.installed_in(recipient), "Перенос вытеснил чужую разновидность.")
	body.mind_initialize()
	allocated += body.mind
	TEST_ASSERT(!body.mind.add_antag_datum(/datum/antagonist/zombie) && foreign.installed_in(body), "Роль приняла чужой орган за собственный.")
	TEST_ASSERT(!infection.remove_from_host(body) && infection.installed_in(recipient), "Прежний хозяин удалил донорский орган.")

/datum/unit_test/species_effects_lifecycle/infection_removal
	var/mob/living/carbon/recipient

/datum/unit_test/species_effects_lifecycle/infection_removal/proc/claim(mob/living/carbon/source, obj/item/organ/removed)
	SIGNAL_HANDLER
	if(istype(removed, /obj/item/organ/infection/romerol))
		removed.Insert(recipient)

/datum/unit_test/species_effects_lifecycle/infection_removal/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	recipient = allocate(/mob/living/carbon/human)
	var/obj/item/organ/infection/romerol/infection = implant_infection(body)
	RegisterSignal(body, COMSIG_MOB_ORGAN_REMOVE, PROC_REF(claim))
	TEST_ASSERT(infection.remove_from_host(body) && infection.installed_in(recipient) && (infection in SSobj.processing), "Извлечение уничтожило или отключило уже пересаженный орган.")
	UnregisterSignal(body, COMSIG_MOB_ORGAN_REMOVE)
	recipient = null
	body.set_species(/datum/species/mammal/undead)
	var/obj/item/organ/infection/undead/undead = body.getorganslot(ORGAN_SLOT_ZOMBIE)
	TEST_ASSERT(istype(undead) && undead.old_species == /datum/species/mammal, "Предыдущая форма заменила наследственную форму для клонирования.")
	undead.remove_from_host(body)
	TEST_ASSERT(is_species(body, /datum/species/mammal/undead), "Извлечение органа изменило вид врождённой нежити.")
	body.set_species(/datum/species/lizard)
	body.set_species(/datum/species/zombie/infectious)
	var/obj/item/organ/infection/romerol/stock = body.getorganslot(ORGAN_SLOT_ZOMBIE)
	TEST_ASSERT(stock?.old_species == /datum/species/lizard, "Ромерол потерял исходный вид.")
	body.set_species(/datum/species/zombie/infectious)
	TEST_ASSERT(stock.installed_in(body) && stock.old_species == /datum/species/lizard, "Повторная смена перезаписала исходную форму.")
	var/obj/item/bodypart/head/head = body.get_bodypart(BODY_ZONE_HEAD)
	TEST_ASSERT(head.drop_limb() && stock.loc == head && !stock.owner && is_species(body, /datum/species/lizard), "Отделение заражённой части потеряло орган или не вернуло прежний вид.")
	allocated += head

/datum/unit_test/species_effects_lifecycle/accessory_deletion/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/accessory/periodic/undead/gland = allocate(/obj/item/organ/accessory/periodic/undead)
	TEST_ASSERT(gland.Insert(body) && (gland in SSquirks.processing), "Донорская железа не включилась.")
	gland.process(1)
	qdel(gland)
	TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_UNDEAD_GLAND) && !(gland in SSquirks.processing) && !(gland in SSobj.processing), "Удалённая железа осталась в слоте или подсистеме.")
	TEST_ASSERT(!HAS_TRAIT(body, TRAIT_NOBREATH) && !(body.mob_biotypes & MOB_UNDEAD) && body.hal_screwyhud == SCREWYHUD_NONE, "Удаление железы сохранило физиологические эффекты.")
	TEST_ASSERT(abs(body.physiology.hunger_mod - 1) < 0.001 && abs(body.physiology.thirst_mod - 1) < 0.001, "После удаления сохранились коэффициенты обмена.")

/datum/unit_test/species_effects_lifecycle/plasma/proc/deny(mob/living/carbon/body, list/offers)
	SIGNAL_HANDLER
	return COMPONENT_STORAGE_BLOCKED

/datum/unit_test/species_effects_lifecycle/plasma/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	var/obj/item/organ/alien/plasmavessel/vessel = allocate(/obj/item/organ/alien/plasmavessel)
	var/obj/item/organ/alien/plasmavessel/small/other = allocate(/obj/item/organ/alien/plasmavessel/small)
	TEST_ASSERT(vessel.Insert(body) && other.Insert(recipient), "Не установились сосуды с разной вместимостью.")
	var/obj/effect/proc_holder/alien/transfer/power = locate() in body.abilities
	TEST_ASSERT(power && power.granted_to(body) && !vessel.Insert(recipient) && !power.granted_to(recipient), "Повторная вставка выдала способность не тому телу.")
	var/datum/body_store/plasma/source = body.plasma_storage()
	var/datum/body_store/plasma/destination = recipient.plasma_storage()
	TEST_ASSERT(source && destination && ("Запас плазмы: 100/250" in body.get_status_tab_items()), "Нет хранилища или показаний сосуда.")
	TEST_ASSERT(!body.usePlasma(-1) && !body.usePlasma(101) && body.getPlasma() == 100, "Неудачный расход изменил запас.")
	RegisterSignal(body, COMSIG_CARBON_PLASMA_STORAGE, PROC_REF(deny))
	TEST_ASSERT(!body.usePlasma(10) && !body.adjustPlasma(10) && !body.plasma_storage(), "Разрешение перекрыло запрет обмена.")
	UnregisterSignal(body, COMSIG_CARBON_PLASMA_STORAGE)
	TEST_ASSERT_EQUAL(source.transfer(body, recipient, destination, 90), 50, "Потеряна часть объёма сверх вместимости получателя.")
	TEST_ASSERT(body.getPlasma() == 50 && recipient.getPlasma() == 150, "Передача нарушила баланс плазмы.")
	TEST_ASSERT(source.reserve(body, 20) && body.adjustPlasma(250) && body.getPlasma() == 230, "Резерв занял свободное место дважды.")
	TEST_ASSERT(vessel.Remove(TRUE) == body && !power.granted_to(body) && !body.plasma_storage() && !("Запас плазмы: 230/250" in body.get_status_tab_items()), "Снятый орган оставил способности или показания.")
	TEST_ASSERT(!source.transfer(body, recipient, destination, 10) && !source.adjust(body, 1), "Старый хозяин распоряжается извлечённым сосудом.")
	other.Remove(TRUE)
	TEST_ASSERT(vessel.Insert(recipient), "Сосуд не перенёс свой запас новому владельцу.")
	source.settle(20, FALSE)
	TEST_ASSERT(power.granted_to(recipient) && recipient.getPlasma() == 250 && !body.getPlasma(), "Отмена платежа не вернула плазму тому же предмету.")
	qdel(vessel)
	TEST_ASSERT(QDELETED(source) && QDELETED(power) && !recipient.plasma_storage(), "Сосуд оставил хранилище или выданную им способность.")
	var/mob/living/carbon/alien/larva/larva = allocate(/mob/living/carbon/alien/larva)
	var/before = larva.amount_grown
	TEST_ASSERT(larva.adjustPlasma(1) && larva.amount_grown == before + 1, "Переполненный сосуд остановил рост личинки.")

/datum/unit_test/species_effects_lifecycle/xeno_hive/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	var/obj/item/organ/alien/hivenode/node = allocate(/obj/item/organ/alien/hivenode)
	var/obj/item/organ/alien/resinspinner/hybrids/spinner = allocate(/obj/item/organ/alien/resinspinner/hybrids)
	body.add_faction(ROLE_ALIEN)
	TEST_ASSERT(node.Insert(body) && body.hivecheck() && spinner.Insert(body), "Нет связи с ульем или железы гибрида.")
	var/flags = SEND_SIGNAL(body, COMSIG_LIVING_XENO_CAPABILITIES)
	TEST_ASSERT((flags & XENO_USE_NEST) && !(flags & (XENO_RESIST_NEST | XENO_OPEN_EGGS)) && !body.plasma_storage(), "Железа гибрида выдала чужие возможности сосуда.")
	var/mob/living/carbon/alien/humanoid/royal/queen/queen = allocate(/mob/living/carbon/alien/humanoid/royal/queen)
	SEND_SIGNAL(body, COMSIG_CARBON_QUEEN_DIED, queen)
	var/datum/organ_task/penalty = node.recent_queen_death
	TEST_ASSERT(penalty && !body.hivecheck() && body.alerts["alien_noqueen"], "Гибель королевы не разорвала связь.")
	TEST_ASSERT(node.Remove(TRUE) == body && node.Insert(recipient), "Узел нельзя пересадить после гибели королевы.")
	TEST_ASSERT(QDELETED(penalty) && !node.recent_queen_death && !body.alerts["alien_noqueen"] && recipient.hivecheck() && !body.hivecheck(), "Штраф или связь пережили извлечение узла.")
	TEST_ASSERT((ROLE_ALIEN in body.faction) && (ROLE_ALIEN in recipient.faction), "Узел потерял собственную или стёр постоянную фракцию.")
	qdel(node)
	TEST_ASSERT(!(ROLE_ALIEN in recipient.faction) && !recipient.hivecheck(), "Удаление узла оставило доступ к улью.")

/datum/unit_test/species_effects_lifecycle/vampire/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(body, EAST))
	body.set_species(/datum/species/vampire/roundstart)
	TEST_ASSERT(!(locate(/obj/effect/proc_holder/spell/targeted/shapeshift/bat) in body.mob_spell_list), "Стартовая форма получила превращение в летучую мышь.")
	var/obj/item/organ/tongue/vampire/tongue = body.getorganslot(ORGAN_SLOT_TONGUE)
	var/obj/item/organ/heart/vampire/heart = body.getorganslot(ORGAN_SLOT_HEART)
	TEST_ASSERT(istype(tongue) && istype(heart), "Вампир лишился штатных органов.")
	body.blood_volume = 400
	SEND_SIGNAL(body, COMSIG_CARBON_POST_BIOLOGY, 2, 1)
	TEST_ASSERT_EQUAL(body.blood_volume, 399.5, "За один такт вне гроба нужно потратить 0,5 крови.")
	var/obj/structure/closet/crate/coffin/coffin = allocate(/obj/structure/closet/crate/coffin, body.loc)
	body.forceMove(coffin)
	body.adjustBruteLoss(8)
	var/injury = body.getBruteLoss()
	SEND_SIGNAL(body, COMSIG_CARBON_POST_BIOLOGY, 2, 2)
	TEST_ASSERT(body.getBruteLoss() < injury && body.blood_volume == 399.5, "Лечение в гробу потратило кровь или не сработало.")
	body.forceMove(run_loc_floor_bottom_left)
	body.start_pulling(victim, supress_message = TRUE)
	body.blood_volume = BLOOD_VOLUME_MAXIMUM - 5
	victim.blood_volume = BLOOD_VOLUME_MAXIMUM + 12
	var/datum/callback/attempt = CALLBACK(tongue, TYPE_PROC_REF(/obj/item/organ/tongue/vampire, holding_victim), body, victim)
	tongue.pending_bite = attempt
	TEST_ASSERT(tongue.drain_blood(body, victim, attempt) && body.blood_volume == BLOOD_VOLUME_MAXIMUM && victim.blood_volume == BLOOD_VOLUME_MAXIMUM + 7, "Укус не сохранил суммарный объём крови.")
	body.blood_volume = 350
	body.stop_pulling()
	TEST_ASSERT(!tongue.drain_blood(body, victim, attempt) && body.blood_volume == 350, "После разрыва захвата кровь всё равно списалась.")
	body.start_pulling(victim, supress_message = TRUE)
	TEST_ASSERT(tongue.Remove(TRUE) == body && tongue.Insert(body, TRUE) && !tongue.drain_blood(body, victim, attempt), "Прежний укус пережил переустановку языка.")
	var/line = "Запас крови: [body.blood_volume]/[BLOOD_VOLUME_MAXIMUM]."
	TEST_ASSERT(line in body.get_status_tab_items(), "Сердце не сообщило о количестве крови.")
	allocated += heart
	heart.Remove(TRUE)
	TEST_ASSERT(!(line in body.get_status_tab_items()), "Извлечённое сердце оставило строку крови.")
	TEST_ASSERT(heart.Insert(victim, TRUE) && ("Запас крови: [victim.blood_volume]/[BLOOD_VOLUME_MAXIMUM]." in victim.get_status_tab_items()), "Трансплантат не подключил показания у реципиента.")

/datum/unit_test/species_effects_lifecycle/skeleton/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/skeleton/space)
	TEST_ASSERT(!body.dna.species.check_roundstart_eligible() && HAS_TRAIT(body, TRAIT_CALCIUM_HEALER), "У космического скелета неверна доступность или потеряно лечение.")
	body.set_species(/datum/species/skeleton)
	var/spooky = !!SSholidays.holidays?[HALLOWEEN]
	TEST_ASSERT_EQUAL(body.dna.species.brutemod, spooky ? 0.25 : 1.25, "Потерян сезонный множитель механического урона.")
	TEST_ASSERT_EQUAL(body.dna.species.burnmod, spooky ? 0.25 : 0.5, "Потерян сезонный множитель ожогов.")
	TEST_ASSERT(istype(body.getorganslot(ORGAN_SLOT_BRAIN), /obj/item/organ/brain/bone_marrow) && length(body.internal_organs) == 1 && !body.getorganslot(ORGAN_SLOT_TONGUE) && !HAS_TRAIT(body, TRAIT_CALCIUM_HEALER), "Обычный скелет потерял костный мозг, получил лишний орган или унаследовал чужой эффект.")
	body.set_species(/datum/species/krokodil_addict)
	TEST_ASSERT(istype(body.getorganslot(ORGAN_SLOT_TONGUE), /obj/item/organ/tongue/zombie) && !body.getorganslot(ORGAN_SLOT_ZOMBIE) && !HAS_TRAIT(body, TRAIT_FAKEDEATH), "Внешность зомби подменила физиологию или сохранила мнимую смерть.")

/datum/unit_test/species_effects_lifecycle/material_traits/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/list/traits = list(
		/datum/species/golem/adamantine = list(TRAIT_ANTIMAGIC),
		/datum/species/golem/silver = list(TRAIT_HOLY),
		/datum/species/golem/cloth = list(TRAIT_HOLY),
		/datum/species/golem/titanium = list(TRAIT_ASHSTORM_IMMUNE),
		/datum/species/golem/plastitanium = list(TRAIT_ASHSTORM_IMMUNE, TRAIT_LAVA_IMMUNE),
	)
	for(var/form in traits)
		for(var/trait in traits[form])
			ADD_TRAIT(body, trait, TRAIT_SOURCE_UNIT_TESTS)
		body.set_species(form)
		for(var/trait in traits[form])
			TEST_ASSERT(HAS_TRAIT_FROM(body, trait, SPECIES_TRAIT), "[form] не добавил [trait].")
		body.set_species(/datum/species/human)
		for(var/trait in traits[form])
			TEST_ASSERT(!HAS_TRAIT_FROM(body, trait, SPECIES_TRAIT) && HAS_TRAIT_FROM(body, trait, TRAIT_SOURCE_UNIT_TESTS), "[form] оставил свой или снял чужой вклад [trait].")
			REMOVE_TRAIT(body, trait, TRAIT_SOURCE_UNIT_TESTS)

/datum/unit_test/species_effects_lifecycle/material_speech/proc/get_spans(mob/living/carbon/human/body)
	var/list/spans = list()
	var/list/speech = list("речь", null, spans, TRUE, /datum/language/common, FALSE, null)
	SEND_SIGNAL(body, COMSIG_MOB_SAY, speech)
	return speech[SPEECH_SPANS]

/datum/unit_test/species_effects_lifecycle/material_speech/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/list/voices = list(
		/datum/species/golem/bananium = SPAN_CLOWN,
		/datum/species/golem/clockwork = SPAN_ROBOT,
		/datum/species/golem/clockwork/no_scrap = SPAN_ROBOT,
		/datum/species/mammal/shadekin = SPAN_SHADEKINVOICE,
		/datum/species/plasmaman = SPAN_PLASMAVOICE,
	)
	for(var/form in voices)
		TEST_ASSERT(body.set_species(form), "Не удалось применить голосовой вид [form].")
		var/datum/species/original = body.dna.species
		var/list/expected = list(voices[form])
		// Костяной язык добавляет собственный стиль поверх голоса вида.
		var/obj/item/organ/tongue/bone/tongue = body.getorganslot(ORGAN_SLOT_TONGUE)
		if(istype(tongue))
			expected |= tongue.phomeme_type
		var/list/spans = get_spans(body)
		TEST_ASSERT(length(spans) == length(expected) && !length(expected - spans), "Неверные стили речи [form], ожидались [json_encode(expected)], получены [json_encode(spans)].")
		body.set_species(/datum/species/human)
		TEST_ASSERT(!length(get_spans(body)) && !original.signal_procs?[body], "Обработчик речи [form] сохранился после смены вида.")
	body.set_species(/datum/species/golem/bananium)
	body.set_species(/datum/species/synth)
	var/datum/species/synth/synth = body.dna.species
	TEST_ASSERT(SPAN_CLOWN in get_spans(body), "Маскировка потеряла голос бананиума.")
	var/datum/species/previous = synth.fake_species
	var/datum/species/golem/clockwork/clockwork = allocate(/datum/species/golem/clockwork)
	TEST_ASSERT(synth.assume_disguise(clockwork, body) && QDELETED(previous) && !QDELETED(clockwork), "Маскировка удержала старую копию или удалила образец.")
	TEST_ASSERT(SPAN_ROBOT in get_spans(body), "Не воспроизведён голос часового голема.")
	body.health = synth.disguise_fail_health
	TEST_ASSERT(!length(get_spans(body)), "Повреждённый синт сохранил имитацию голоса.")
	body.health = body.maxHealth
	var/datum/species/golem/clockwork/no_scrap/servant = allocate(/datum/species/golem/clockwork/no_scrap)
	synth.assume_disguise(servant, body)
	TEST_ASSERT(!length(get_spans(body)), "Маскировка слуги получила голос обычного часового голема.")
	var/datum/species/golem/adamantine/adamantine = allocate(/datum/species/golem/adamantine)
	synth.assume_disguise(adamantine, body)
	TEST_ASSERT(!(TRAIT_ANTIMAGIC in synth.inherent_traits) && !HAS_TRAIT(body, TRAIT_ANTIMAGIC), "Маскировка изменила врождённые способности синта.")
	previous = synth.fake_species
	body.set_species(/datum/species/human)
	TEST_ASSERT(QDELETED(previous) && !synth.fake_species && !synth.assume_disguise(clockwork, body), "Снятый синт сохранил или повторно создал маскировку.")

/datum/unit_test/species_effects_lifecycle/body_spells/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	var/obj/effect/proc_holder/spell/targeted/dominate/external = allocate(/obj/effect/proc_holder/spell/targeted/dominate)
	body.AddSpell(external)
	body.AddSpell(external)
	var/spell_count = length(body.mob_spell_list)
	body.set_species(/datum/species/golem/runic)
	var/datum/species/golem/runic/form = body.dna.species
	TEST_ASSERT(length(form.species_spells) == 3 && length(body.mob_spell_list) == spell_count + 3, "Рунический голем получил неверный набор заклинаний.")
	for(var/obj/effect/proc_holder/spell/granted as anything in form.species_spells)
		TEST_ASSERT(!granted.charge_counter && granted.action.owner == body && (granted in body.mob_spell_list), "Неверный заряд или владелец [granted].")
	var/obj/effect/proc_holder/spell/targeted/dominate/own = locate() in form.species_spells
	body.RemoveSpell(own)
	TEST_ASSERT(QDELETED(own) && !(own in body.mob_spell_list) && length(form.species_spells) == 2 && !form.signal_procs?[own], "Снятое заклинание осталось у тела или вида.")
	TEST_ASSERT(!QDELETED(external) && external.action.owner == body && (external in body.mob_spell_list), "Снято чужое заклинание того же типа.")
	var/obj/effect/proc_holder/spell/deleted = form.species_spells[1]
	var/obj/effect/proc_holder/spell/remaining = form.species_spells[2]
	qdel(deleted)
	TEST_ASSERT(!(deleted in body.mob_spell_list) && !(deleted in form.species_spells) && !body.signal_procs?[deleted], "Удаление извне оставило ссылки на заклинание.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(QDELETED(remaining) && !form.species_spells && length(body.mob_spell_list) == spell_count, "Потеря вида оставила его заклинания.")
	other.AddSpell(external)
	TEST_ASSERT(!(external in body.mob_spell_list) && !body.signal_procs?[external] && external.action.owner == other && (external in other.mob_spell_list), "Передача заклинания не сменила владельца и подписки.")
	qdel(body)
	TEST_ASSERT(!QDELETED(external), "Удаление прежнего тела уничтожило переданное заклинание.")
	qdel(external)
	TEST_ASSERT(!(external in other.mob_spell_list), "Новый владелец удерживает удалённое заклинание.")

/datum/unit_test/species_effects_lifecycle/cloth_remains/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/golem/cloth)
	var/turf/origin = get_turf(body)
	body.death()
	var/obj/structure/cloth_pile/pile = body.loc
	TEST_ASSERT(istype(pile) && pile.holds_body() && length(pile.active_timers), "Смерть тканевого голема не запустила восстановление.")
	SEND_SIGNAL(body, COMSIG_LIVING_REVIVE, FALSE, FALSE)
	TEST_ASSERT(pile.holds_body() && !QDELETED(pile), "Одна попытка оживления уничтожила бинты.")
	body.forceMove(origin)
	TEST_ASSERT(QDELETED(pile) && !length(pile.active_timers) && !QDELETED(body) && body.stat == DEAD && body.loc == origin, "Извлечение уничтожило труп или оставило отложенное оживление.")
	SEND_SIGNAL(body, COMSIG_CARBON_POST_DEATH, FALSE)
	pile = body.loc
	TEST_ASSERT(istype(pile) && pile.holds_body(), "Не созданы повторные останки.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(QDELETED(pile) && !QDELETED(body) && body.loc == origin && body.stat == DEAD, "Потеря материала не освободила труп.")
	body.set_species(/datum/species/golem/cloth)
	SEND_SIGNAL(body, COMSIG_CARBON_POST_DEATH, FALSE)
	pile = body.loc
	TEST_ASSERT(istype(pile) && pile.holds_body(), "Не восстановлена связь с бинтами после повторного входа.")
	body.revive(full_heal = TRUE, admin_revive = TRUE)
	TEST_ASSERT(QDELETED(pile) && !QDELETED(body) && body.stat != DEAD && body.loc == origin, "Внешнее оживление не освободило голема.")
	body.death()
	pile = body.loc
	TEST_ASSERT(istype(pile), "Не созданы бинты перед проверкой выхода из анимации.")
	pile.revive()
	TEST_ASSERT(!QDELETED(pile) && pile.reforming && body.stat != DEAD && body.loc == pile, "Восстановление оборвалось до окончания анимации.")
	pile.finish_reforming()
	TEST_ASSERT(QDELETED(pile) && !length(pile.active_timers) && !QDELETED(body) && body.loc == origin, "Выход из бинтов уничтожил голема или сохранил таймеры.")
	body.death()
	pile = body.loc
	TEST_ASSERT(istype(pile) && pile.holds_body(), "Не созданы бинты перед уничтожением останков.")
	var/obj/item/coin/coin = allocate(/obj/item/coin, pile)
	qdel(pile)
	TEST_ASSERT(QDELETED(body) && !QDELETED(coin) && coin.loc == origin, "Разрушение бинтов оставило труп или уничтожило посторонний предмет.")

/datum/unit_test/species_effects_lifecycle/clockwork_remains/Run()
	var/mob/living/carbon/human/servant = allocate(/mob/living/carbon/human)
	servant.set_species(/datum/species/golem/clockwork/no_scrap)
	servant.death()
	TEST_ASSERT(!QDELETED(servant) && servant.stat == DEAD, "Слуга часового голема рассыпался в лом.")
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/turf/place = get_turf(body)
	body.set_species(/datum/species/golem/clockwork)
	body.death()
	TEST_ASSERT(QDELETED(body) && (locate(/obj/item/clockwork/alloy_shards/clockgolem_remains) in place), "Обычный часовой голем не оставил лом.")

/datum/unit_test/species_effects_lifecycle/bioelectric_store/proc/deny(mob/living/carbon/body, list/offers)
	SIGNAL_HANDLER
	return COMPONENT_STORAGE_BLOCKED

/datum/unit_test/species_effects_lifecycle/bioelectric_store/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ethereal)
	var/datum/species/ethereal/form = body.dna.species
	var/obj/item/organ/stomach/ethereal/organ = body.getorganslot(ORGAN_SLOT_STOMACH)
	var/datum/body_store/storage = find_body_store(body, COMSIG_CARBON_BIOELECTRIC_STORAGE)
	TEST_ASSERT(storage && storage.provider == organ && storage.amount == ETHEREAL_CHARGE_FULL && can_channel_power(body), "Нет исходного запаса эфириала или доступа к нему.")
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & (POWER_CAP_CABLE | POWER_CAP_SUPPLIED)), "Кристалл стал кабелем или питанием шасси.")
	var/datum/component/mood/mood = body.GetComponent(/datum/component/mood) || body.AddComponent(/datum/component/mood)
	mood.HandleNutrition(body)
	TEST_ASSERT(istype(mood.mood_events["charge"], /datum/mood_event/charged), "Отсутствие голода подавило настроение от заряда.")
	SEND_SIGNAL(body, COMSIG_LIVING_ELECTROCUTE_ACT, 4, src, 0.5, SHOCK_ILLUSION)
	TEST_ASSERT_EQUAL(storage.amount, ETHEREAL_CHARGE_FULL, "Иллюзия дала заряд.")
	SEND_SIGNAL(body, COMSIG_LIVING_ELECTROCUTE_ACT, 4, src, 0.5, NONE)
	SEND_SIGNAL(body, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 35, 0)
	TEST_ASSERT_EQUAL(storage.amount, ETHEREAL_CHARGE_FULL + 4.5, "Перепутаны источник удара, проводимость или коэффициент станции.")
	RegisterSignal(body, COMSIG_CARBON_BIOELECTRIC_STORAGE, PROC_REF(deny))
	SEND_SIGNAL(body, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 70, 0)
	TEST_ASSERT(!find_body_store(body, COMSIG_CARBON_BIOELECTRIC_STORAGE) && storage.amount == ETHEREAL_CHARGE_FULL + 4.5, "Станция обошла запрет на доступ.")
	UnregisterSignal(body, COMSIG_CARBON_BIOELECTRIC_STORAGE)
	storage.adjust(body, -storage.amount)
	form.run_species_life(body)
	mood.HandleNutrition(body)
	TEST_ASSERT(body.alerts["ethereal_charge"] && istype(mood.mood_events["charge"], /datum/mood_event/decharged), "Пустой накопитель не вызвал предупреждение и смену настроения.")
	storage.adjust(body, ETHEREAL_CHARGE_FULL)
	form.run_species_life(body)
	TEST_ASSERT(!body.alerts["ethereal_charge"] && body.alerts["ethereal_overcharge"], "При резкой смене заряда осталось прежнее предупреждение.")
	TEST_ASSERT(organ.Remove(TRUE) == body && !find_body_store(body, COMSIG_CARBON_BIOELECTRIC_STORAGE), "Извлечённый орган по-прежнему подключён.")
	TEST_ASSERT(organ.Insert(recipient) && storage.connected_to(recipient) && !storage.connected_to(body) && !can_channel_power(recipient), "Трансплантат выдал ручной обмен или сохранил прежнего владельца.")
	var/datum/reagent/consumable/liquidelectricity/dose = allocate(/datum/reagent/consumable/liquidelectricity)
	dose.reaction_mob(body, INGEST, 2)
	dose.reaction_mob(recipient, TOUCH, 2)
	SEND_SIGNAL(body, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 70, 0)
	TEST_ASSERT_EQUAL(storage.amount, ETHEREAL_CHARGE_FULL, "Запас изменили контакт с кожей или старое тело.")
	dose.reaction_mob(recipient, INJECT, 2)
	SEND_SIGNAL(recipient, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 70, 0)
	TEST_ASSERT(abs(storage.amount - ETHEREAL_CHARGE_FULL - 2 * REM - 1) < 0.001, "Новое тело не получило пассивный заряд.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(!mood.mood_events["charge"] && !can_channel_power(body) && !form.signal_procs?[body], "Сохранилось настроение, управление или подписка прежней формы.")
	var/obj/item/organ/stomach/ethereal/second = allocate(/obj/item/organ/stomach/ethereal)
	second.slot = "test_second_crystal"
	TEST_ASSERT(second.Insert(recipient), "Не установился второй накопитель.")
	var/before_conflict = storage.amount
	SEND_SIGNAL(recipient, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 70, 0)
	TEST_ASSERT(!find_body_store(recipient, COMSIG_CARBON_BIOELECTRIC_STORAGE) && storage.amount == before_conflict && second.storage.amount == ETHEREAL_CHARGE_FULL, "Два накопителя одновременно получили заряд.")
	second.Remove(TRUE)
	var/obj/item/organ/alien/plasmavessel/plasma = allocate(/obj/item/organ/alien/plasmavessel)
	TEST_ASSERT(plasma.Insert(body) && !storage.transfer(recipient, body, plasma.storage, 10) && !storage.reserve(recipient, storage.amount + 1), "Несовместимые единицы или неудачный резерв изменили запас.")
	qdel(organ)
	TEST_ASSERT(QDELETED(storage) && !find_body_store(recipient, COMSIG_CARBON_BIOELECTRIC_STORAGE), "При удалении предмета осталось хранилище.")

/datum/unit_test/species_effects_lifecycle/bioelectric_contact/proc/veto(mob/living/carbon/body)
	SIGNAL_HANDLER
	return POWER_CAP_BLOCKED

/datum/unit_test/species_effects_lifecycle/bioelectric_contact/proc/detach(mob/living/carbon/body, datum/requester, amount, exact, obj/item/organ/organ)
	SIGNAL_HANDLER
	UnregisterSignal(body, COMSIG_CARBON_CHECK_POWER)
	organ.Remove(TRUE)
	organ.Insert(body)

/datum/unit_test/species_effects_lifecycle/bioelectric_contact/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ethereal)
	var/obj/item/stock_parts/cell/battery = allocate(/obj/item/stock_parts/cell)
	body.put_in_active_hand(battery)
	var/datum/body_store/storage = find_body_store(body, COMSIG_CARBON_BIOELECTRIC_STORAGE)
	var/obj/item/organ/stomach/ethereal/organ = storage.provider
	var/datum/bioelectric_channel/channel = battery.prepare_contact(body)
	var/start = battery.charge
	TEST_ASSERT(channel.available() && storage.amount == 100 && battery.charge == start, "Опрос не удался или изменил одну из сторон.")
	RegisterSignal(body, COMSIG_LIVING_POWER_CAPABILITIES, PROC_REF(veto))
	TEST_ASSERT(!can_channel_power(body) && (power_contact_flags(body) & POWER_CAP_CHANNEL), "Запрет не отличает выбранный контакт от разрешённого обмена.")
	TEST_ASSERT(!channel.commit() && storage.amount == 100 && battery.charge == start, "Поздний запрет не отменил обмен.")
	UnregisterSignal(body, COMSIG_LIVING_POWER_CAPABILITIES)
	TEST_ASSERT(!channel.commit() && !length(channel.signal_procs), "Отказавшая заявка сохранила повторный запуск или подписки.")
	qdel(channel)
	channel = battery.prepare_contact(body)
	RegisterSignal(body, COMSIG_CARBON_CHECK_POWER, PROC_REF(detach))
	TEST_ASSERT(!channel.commit() && storage.connected_to(body) && battery.charge == start && storage.amount == 100, "Повторная установка того же предмета возобновила старый обмен.")
	qdel(channel)
	channel = battery.prepare_contact(body)
	battery.rigged = TRUE
	storage.adjust(body, 47)
	TEST_ASSERT(!channel.available(), "Уровень выше 146 разрешил заряд от батареи.")
	storage.adjust(body, -1)
	TEST_ASSERT(channel.commit() && !channel.commit() && battery.charge == start - 100 && storage.amount == 149 && battery.rigged, "Нарушена стоимость, однократность контакта или состояние взрывателя.")
	qdel(channel)
	battery.rigged = FALSE
	storage.adjust(body, -49)
	channel = battery.prepare_contact(body)
	organ.Remove(TRUE)
	var/obj/item/organ/stomach/ethereal/replacement = allocate(/obj/item/organ/stomach/ethereal)
	TEST_ASSERT(replacement.Insert(body) && !channel.commit() && battery.charge == start - 100 && replacement.storage.amount == 100, "Чужая деталь перехватила начатую передачу.")
	qdel(channel)
	qdel(organ)
	body.dropItemToGround(battery)
	storage = replacement.storage
	var/obj/machinery/power/apc/apc = allocate(/obj/machinery/power/apc)
	var/obj/item/stock_parts/cell/installed = apc.cell
	body.a_intent = INTENT_HARM
	channel = apc.prepare_contact(body)
	installed.charge = installed.maxcharge / 2
	TEST_ASSERT(!channel.available(), "APC отдал заряд при ровно 50%.")
	installed.charge += 10
	start = installed.charge
	TEST_ASSERT(channel.available(), "Заряженный APC не предложил обмен.")
	apc.cell = null
	TEST_ASSERT(!channel.commit() && installed.charge == start && storage.amount == 100, "Успешное списание из пустого APC.")
	apc.cell = installed
	TEST_ASSERT(!channel.commit(), "Возврат батареи возобновил закрытую заявку.")
	qdel(channel)
	channel = apc.prepare_contact(body)
	body.a_intent = INTENT_GRAB
	TEST_ASSERT(!channel.commit(), "Уже начатый обмен сменил направление.")
	body.a_intent = INTENT_HARM
	TEST_ASSERT(!channel.commit(), "Возврат намерения возобновил закрытую заявку.")
	qdel(channel)
	channel = apc.prepare_contact(body)
	TEST_ASSERT(channel.commit() && storage.amount == 110 && installed.charge == start - 10, "Неверный баланс при получении энергии из APC.")
	qdel(channel)
	body.a_intent = INTENT_GRAB
	installed.charge = installed.maxcharge - 1
	channel = apc.prepare_contact(body)
	TEST_ASSERT(channel.commit() && storage.amount == 100 && installed.charge == installed.maxcharge, "Передача в APC превысила ёмкость или изменила цену.")
	qdel(channel)
	var/obj/machinery/light/lamp = allocate(/obj/machinery/light)
	lamp.on = TRUE
	channel = lamp.prepare_contact(body)
	TEST_ASSERT(channel.available(), "Горящая лампа недоступна.")
	lamp.on = FALSE
	TEST_ASSERT(!channel.commit() && storage.amount == 100, "Выключенная лампа отдала энергию.")
	lamp.on = TRUE
	TEST_ASSERT(!channel.commit(), "Повторное включение лампы возобновило закрытую заявку.")
	qdel(channel)
	channel = lamp.prepare_contact(body)
	TEST_ASSERT(channel.commit() && storage.amount == 102, "Лампа не дала две единицы заряда.")
	qdel(channel)
	channel = lamp.prepare_contact(body)
	body.set_species(/datum/species/human)
	TEST_ASSERT(!channel.commit() && !can_channel_power(body), "Смена вида сохранила возможность обмена.")
	qdel(channel)

/datum/unit_test/species_effects_lifecycle/diet_organs/proc/check_food(mob/living/carbon/human/body, reagent_type, expected)
	body.reagents.clear_reagents()
	body.reagents.add_reagent(reagent_type, REAGENTS_METABOLISM)
	var/datum/reagent/dose = body.reagents.get_reagent(reagent_type)
	TEST_ASSERT(!QDELETED(dose), "Не удалось добавить [reagent_type].")
	var/before = body.nutrition
	body.reagents.metabolize_reagent(body, dose, SSMOBS_DT, 1, liverless = TRUE)
	TEST_ASSERT(!QDELETED(dose) && body.nutrition == before, "Пропущенная доза [reagent_type] дала питание.")
	body.reagents.metabolize_reagent(body, dose, SSMOBS_DT, 2)
	TEST_ASSERT(QDELETED(dose) && abs(body.nutrition - before - expected) < 0.001, "Неверный эффект последней дозы [reagent_type].")

/datum/unit_test/species_effects_lifecycle/diet_organs/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	var/datum/quirk/incubus/first = allocate(/datum/quirk/incubus, body)
	var/datum/quirk/succubus/second = allocate(/datum/quirk/succubus, body)
	var/obj/item/organ/accessory/periodic/diet/incubus/incubus = body.getorganslot(ORGAN_SLOT_INCUBUS_GLAND)
	var/obj/item/organ/accessory/periodic/diet/succubus/succubus = body.getorganslot(ORGAN_SLOT_SUCCUBUS_GLAND)
	TEST_ASSERT(istype(incubus) && istype(succubus) && !(first in SSquirks.processing) && !(second in SSquirks.processing), "Не выданы независимые железы или сохранился двойной расход квирков.")
	TEST_ASSERT(HAS_TRAIT_FROM(body, TRAIT_NOTHIRST, REF(incubus)) && HAS_TRAIT_FROM(body, TRAIT_NOTHIRST, REF(succubus)), "У двух органов общий источник подавления жажды.")
	TEST_ASSERT(SEND_SIGNAL(body, COMSIG_CARBON_NUTRITION_RULES) & NUTRITION_HIDE_FULLNESS, "Сочетание двух желез утратило особенность осмотра.")
	body.set_nutrition(300)
	body.dna.species.handle_digestion(body)
	incubus.process(1)
	succubus.process(1)
	TEST_ASSERT(abs(body.nutrition - 299.82) < 0.001, "Железы не сохранили суммарный расход.")
	check_food(body, /datum/reagent/consumable/milk/chocolate_milk, 1.5)
	check_food(body, /datum/reagent/consumable/semen, 1)
	check_food(body, /datum/reagent/consumable/ethanol/cum_in_a_hot_tub/semen, 0.5)
	check_food(body, /datum/reagent/consumable/soymilk, 0)
	qdel(first)
	TEST_ASSERT(QDELETED(incubus) && !HAS_TRAIT(body, TRAIT_INCUBUS) && HAS_TRAIT(body, TRAIT_NOTHIRST) && HAS_TRAIT(body, TRAIT_NO_PROCESS_FOOD), "Снятие одного квирка убрало свойства другого.")
	TEST_ASSERT_EQUAL(SEND_SIGNAL(body, COMSIG_CARBON_NUTRITION_RULES), NUTRITION_SKIP_FULL_MOOD, "После снятия первой железы остались её ограничения.")
	check_food(body, /datum/reagent/consumable/milk, 0)
	body.satiety = -1
	var/before = body.nutrition
	body.dna.species.handle_digestion(body)
	TEST_ASSERT(body.nutrition < before && !body.satiety, "Оставшаяся железа неожиданно отменила обычное пищеварение.")
	ADD_TRAIT(body, TRAIT_NO_PROCESS_FOOD, ROUNDSTART_TRAIT)
	succubus.Remove(TRUE)
	TEST_ASSERT(!HAS_TRAIT(body, TRAIT_NOTHIRST) && HAS_TRAIT(body, TRAIT_NO_PROCESS_FOOD) && !(succubus in SSquirks.processing), "Извлечение затронуло чужой источник или оставило обработку.")
	TEST_ASSERT(succubus.Insert(other), "Не удалось перенести железу.")
	qdel(second)
	TEST_ASSERT(succubus.owner == other && !succubus.signal_procs?[body]?[COMSIG_CARBON_REAGENT_PROCESSED], "Снятие квирка затронуло трансплантат или осталась подписка на донора.")
	check_food(body, /datum/reagent/consumable/semen, 0)
	check_food(other, /datum/reagent/consumable/semen, 1)
	ADD_TRAIT(other, TRAIT_NO_PROCESS_FOOD, TRAIT_SOURCE_UNIT_TESTS)
	succubus.setOrganDamage(succubus.maxHealth)
	TEST_ASSERT(!(succubus in SSquirks.processing) && !HAS_TRAIT(other, TRAIT_SUCCUBUS) && !SEND_SIGNAL(other, COMSIG_CARBON_NUTRITION_RULES), "Отказавший орган продолжает работать.")
	check_food(other, /datum/reagent/consumable/semen, 0)
	succubus.setOrganDamage(0)
	check_food(other, /datum/reagent/consumable/semen, 1)
	REMOVE_TRAIT(other, TRAIT_NO_PROCESS_FOOD, TRAIT_SOURCE_UNIT_TESTS)
	REMOVE_TRAIT(body, TRAIT_NO_PROCESS_FOOD, ROUNDSTART_TRAIT)

/datum/unit_test/species_effects_lifecycle/digestion_rates/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/stomach/stomach = body.getorganslot(ORGAN_SLOT_STOMACH)
	body.set_nutrition(300)
	body.set_thirst(200)
	body.satiety = -1
	body.physiology.set_modifier(src, "test_external", list("hunger_mod" = 1.5, "thirst_mod" = 2))
	SEND_SIGNAL(body, COMSIG_CARBON_STOMACH_DIGESTION, stomach)
	var/organic_cost = 300 - body.nutrition
	TEST_ASSERT(abs(organic_cost - 4.5 * HUNGER_FACTOR) < 0.001 && abs(200 - body.thirst - 2 * THIRST_FACTOR) < 0.001, "При обычной обработке потеряны личные модификаторы питания или жажды.")
	ADD_TRAIT(body, TRAIT_ROBOTIC_ORGANISM, TRAIT_SOURCE_UNIT_TESTS)
	ADD_TRAIT(body, TRAIT_ROBOTIC_ORGANISM, REF(src))
	var/before = body.nutrition
	body.satiety = -1
	SEND_SIGNAL(body, COMSIG_CARBON_STOMACH_DIGESTION, stomach)
	TEST_ASSERT(abs(before - body.nutrition - 2 * organic_cost) < 0.001, "Два источника шасси должны удваивать расход только один раз.")
	REMOVE_TRAIT(body, TRAIT_ROBOTIC_ORGANISM, TRAIT_SOURCE_UNIT_TESTS)
	REMOVE_TRAIT(body, TRAIT_ROBOTIC_ORGANISM, REF(src))
	body.satiety = -1
	before = body.nutrition
	SEND_SIGNAL(body, COMSIG_CARBON_STOMACH_DIGESTION, stomach)
	TEST_ASSERT(abs(before - body.nutrition - organic_cost) < 0.001, "Снятие шасси не вернуло исходную стоимость питания.")

/datum/unit_test/species_effects_lifecycle/radioprotective_organ/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	var/datum/quirk/cosglow/cosmetic = allocate(/datum/quirk/cosglow, body)
	var/datum/quirk/rad_fiend/protection = allocate(/datum/quirk/rad_fiend, body)
	var/obj/item/organ/accessory/radioprotective/gland = body.getorganslot(ORGAN_SLOT_RADIOPROTECTIVE_GLAND)
	TEST_ASSERT(istype(gland) && gland.glow?.owner == body && HAS_TRAIT(body, TRAIT_RAD_FIEND), "Нет защиты или действия установленного органа.")
	var/datum/action/body_glow/radioactive/glow = gland.glow
	var/datum/action/body_glow/cosmetic/outline = cosmetic.glow
	var/outline_id = "glow-[REF(outline)]"
	var/glow_id = "glow-[REF(glow)]"
	outline.glow_color = COLOR_WHITE
	outline.glow_range = 2
	outline.refresh_glow()
	TEST_ASSERT(body.get_filter(outline_id) && body.get_filter(glow_id), "Два источника освещения вытеснили друг друга.")
	body.radiation = 20
	body.handle_mutations_and_radiation()
	TEST_ASSERT_EQUAL(body.radiation, 20, "Защита пропустила обычный распад радиации.")
	var/selection = glow.selection_id
	gland.setOrganDamage(gland.maxHealth)
	body.handle_mutations_and_radiation()
	TEST_ASSERT(body.radiation == 20 - RAD_LOSS_PER_TICK && !glow.owner && !HAS_TRAIT(body, TRAIT_RAD_FIEND), "Повреждённая железа сохранила защиту или действие.")
	TEST_ASSERT(body.get_filter(outline_id) && !body.get_filter(glow_id) && selection != glow.selection_id, "Отказ изменил внешний фильтр или не отменил настройку.")
	gland.setOrganDamage(0)
	TEST_ASSERT(glow.owner == body && body.get_filter(glow_id), "Восстановление не вернуло действие и фильтр.")
	cosmetic.transfer_mob(other)
	TEST_ASSERT(!body.get_filter(outline_id) && other.get_filter(outline_id) && body.get_filter(glow_id), "Нарушена передача косметической подсветки.")
	protection.transfer_mob(other)
	TEST_ASSERT(glow.owner == other && !body.get_filter(glow_id) && other.get_filter(glow_id), "Перенос органа оставил прежнюю подсветку.")
	qdel(cosmetic)
	TEST_ASSERT(QDELETED(outline) && !other.get_filter(outline_id) && other.get_filter(glow_id), "Снятие косметики затронуло защитную железу.")
	qdel(protection)
	TEST_ASSERT(QDELETED(glow) && !other.get_filter(glow_id) && !HAS_TRAIT(other, TRAIT_RAD_FIEND), "После снятия остался эффект защиты.")

/datum/unit_test/species_effects_lifecycle/nucleation_doses
	var/observed = 0

/datum/unit_test/species_effects_lifecycle/nucleation_doses/proc/count_doses(mob/living/carbon/body, dose_type)
	SIGNAL_HANDLER
	observed++

/datum/unit_test/species_effects_lifecycle/nucleation_doses/proc/replace_form(datum/reagent/dose)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/body = dose.holder?.my_atom
	if(istype(body))
		body.set_species(/datum/species/human)

/datum/unit_test/species_effects_lifecycle/nucleation_doses/proc/check_dose(mob/living/carbon/human/body, reagent_type, exposure, toxins, clone_heal = 0)
	body.reagents.clear_reagents()
	body.radiation = 0
	body.setToxLoss(10)
	body.setCloneLoss(10)
	observed = 0
	var/datum/reagent/definition = reagent_type
	var/amount = initial(definition.metabolization_rate) * body.metabolism_efficiency
	body.reagents.add_reagent(reagent_type, 2 * amount)
	var/datum/reagent/dose = body.reagents.get_reagent(reagent_type)
	TEST_ASSERT(!QDELETED(dose), "Не удалось подготовить дозы [reagent_type].")
	body.reagents.metabolize_reagent(body, dose, SSMOBS_DT, 1, liverless = TRUE)
	TEST_ASSERT(!observed && !body.radiation && body.getToxLoss() == 10 && body.getCloneLoss() == 10, "Пропущенная доза [reagent_type] изменила состояние.")
	var/multiplier = CONFIG_GET(number/damage_multiplier)
	for(var/i in 1 to 2)
		body.reagents.metabolize_reagent(body, dose, SSMOBS_DT, i + 1)
		TEST_ASSERT_EQUAL(observed, i, "Неверное количество уведомлений о дозе [reagent_type].")
		TEST_ASSERT(abs(body.radiation - exposure * i) < 0.001, "Изменилась радиация от [reagent_type].")
		TEST_ASSERT(abs(body.getToxLoss() - (10 - toxins * multiplier * i)) < 0.001, "Неверное лечение токсинов от [reagent_type].")
		TEST_ASSERT(abs(body.getCloneLoss() - (10 - clone_heal * multiplier * i)) < 0.001, "Неверное лечение клонового урона от [reagent_type].")
		if(i == 1)
			TEST_ASSERT(!QDELETED(dose) && abs(dose.volume - amount) < 0.001, "Реагент [reagent_type] списан дважды или не израсходован.")
	TEST_ASSERT(QDELETED(dose) && !body.reagents.has_reagent(reagent_type), "Последняя доза [reagent_type] осталась в теле.")

/datum/unit_test/species_effects_lifecycle/nucleation_doses/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	RegisterSignal(body, COMSIG_CARBON_REAGENT_PROCESSED, PROC_REF(count_doses))
	body.set_species(/datum/species/nucleation)
	var/datum/species/nucleation/form = body.dna.species
	body.metabolism_efficiency = 2
	check_dose(body, /datum/reagent/radium, 2 * REM, 3 * REM, REM)
	check_dose(body, /datum/reagent/uranium, 1, REM)
	check_dose(body, /datum/reagent/uranium/uraniumvirusfood, 1, REM)
	check_dose(body, /datum/reagent/toxin/polonium, 8, REM)
	var/list/thresholds = list(0, 1, 50, 51, 150, 151)
	var/list/expected = list(0, 1.5, 1.5, 2, 2, 2.5)
	for(var/i in 1 to length(thresholds))
		body.setToxLoss(10)
		body.radiation = thresholds[i]
		body.handle_mutations_and_radiation()
		TEST_ASSERT(abs(body.getToxLoss() - (10 - expected[i] * 0.7 * CONFIG_GET(number/damage_multiplier))) < 0.001, "Неверное лечение нуклеации на пороге [thresholds[i]].")
		TEST_ASSERT(abs(body.radiation - max(0, thresholds[i] - RAD_LOSS_PER_TICK - 1.2)) < 0.001, "Радиация нуклеации тратится повторно или уходит ниже нуля.")
	body.reagents.add_reagent(/datum/reagent/radium, REAGENTS_METABOLISM)
	var/datum/reagent/radium/last = body.reagents.get_reagent(/datum/reagent/radium)
	RegisterSignal(last, COMSIG_PARENT_QDELETING, PROC_REF(replace_form))
	observed = 0
	body.reagents.metabolize_reagent(body, last, SSMOBS_DT, 1)
	TEST_ASSERT(body.dna.species.type == /datum/species/human && !observed && !form.signal_procs?[body], "Новая форма получила результат чужой дозы или осталась старая подписка.")
	body.metabolism_efficiency = 1
	check_dose(body, /datum/reagent/radium, 4 * REM, 0)
	check_dose(body, /datum/reagent/uranium, 2, 0)
	check_dose(body, /datum/reagent/toxin/polonium, 8, 0)
	UnregisterSignal(body, COMSIG_CARBON_REAGENT_PROCESSED)

/datum/unit_test/species_effects_lifecycle/zombie_life_reentry
	var/changes = 0

/datum/unit_test/species_effects_lifecycle/zombie_life_reentry/proc/replace_form(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	UnregisterSignal(body, list(COMSIG_CARBON_UPDATEHEALTH, COMSIG_CARBON_CRITICAL_DECLINE))
	changes++
	body.set_species(/datum/species/human)

/datum/unit_test/species_effects_lifecycle/zombie_life_reentry/Run()
	for(var/signal in list(COMSIG_CARBON_UPDATEHEALTH, COMSIG_CARBON_CRITICAL_DECLINE))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(/datum/species/zombie/infectious)
		var/datum/species/zombie/infectious/form = body.dna.species
		form.regen_cooldown = world.time - 1
		body.adjustBruteLoss(signal == COMSIG_CARBON_CRITICAL_DECLINE ? 110 : 20)
		body.setToxLoss(10)
		body.a_intent = INTENT_HELP
		if(signal == COMSIG_CARBON_UPDATEHEALTH)
			body.setOxyLoss(5, FALSE)
			body.losebreath = 7
		var/brute_before = body.getBruteLoss()
		var/toxins_before = body.getToxLoss()
		var/changes_before = changes
		RegisterSignal(body, signal, PROC_REF(replace_form))
		form.run_species_life(body)
		TEST_ASSERT(body.dna.species.type == /datum/species/human && changes == changes_before + 1, "Не выполнена однократная смена вида внутри [signal].")
		TEST_ASSERT(body.getBruteLoss() == brute_before && body.getToxLoss() == toxins_before && body.a_intent == INTENT_HELP, "Прежний вид продолжил критический урон, лечение или принудительное намерение после [signal].")
		if(signal == COMSIG_CARBON_UPDATEHEALTH)
			TEST_ASSERT_EQUAL(body.losebreath, 7, "Прежний вид сбросил дыхание новой формы после пересчёта здоровья.")
	var/mob/living/carbon/human/recovering = allocate(/mob/living/carbon/human)
	recovering.set_species(/datum/species/zombie/infectious)
	var/datum/species/zombie/infectious/zombie = recovering.dna.species
	zombie.regen_cooldown = world.time - 1
	recovering.adjustBruteLoss(20)
	recovering.setToxLoss(10)
	var/toxins_before = recovering.getToxLoss()
	RegisterSignal(recovering, COMSIG_CARBON_UPDATEHEALTH, PROC_REF(replace_form))
	zombie.run_species_life(recovering)
	TEST_ASSERT(recovering.dna.species.type == /datum/species/human && recovering.getToxLoss() == toxins_before, "Зомби продолжил лечение токсинов после смены вида во время восстановления тканей.")

/datum/unit_test/species_effects_lifecycle/nucleation_external_radiation
	var/atom_exposures = 0

/datum/unit_test/species_effects_lifecycle/nucleation_external_radiation/proc/observe_exposure(mob/living/body, amount)
	SIGNAL_HANDLER
	atom_exposures++

/datum/unit_test/species_effects_lifecycle/nucleation_external_radiation/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/nucleation)
	var/datum/species/nucleation/form = body.dna.species
	body.adjustBruteLoss(10)
	body.adjustFireLoss(10)
	body.setToxLoss(10)
	var/brute_before = body.getBruteLoss()
	var/burn_before = body.getFireLoss()
	var/toxins_before = body.getToxLoss()
	RegisterSignal(body, COMSIG_ATOM_RAD_ACT, PROC_REF(observe_exposure))
	body.rad_act(0)
	body.rad_act(RAD_MOB_SKIN_PROTECTION - 1)
	TEST_ASSERT(!body.radiation && body.getBruteLoss() == brute_before && body.getFireLoss() == burn_before && body.getToxLoss() == toxins_before, "Нулевая или подпороговая доза лечит нуклеацию.")
	body.rad_act(RAD_MOB_SKIN_PROTECTION)
	TEST_ASSERT(abs(body.radiation - 1) < 0.001, "Пороговая внешняя доза не накопилась ровно один раз у превращённого человека.")
	TEST_ASSERT(body.getBruteLoss() < brute_before && body.getFireLoss() < burn_before && body.getToxLoss() < toxins_before, "Кристаллическое тело не вылечилось от внешней радиации.")
	TEST_ASSERT_EQUAL(atom_exposures, 3, "Преобразование дозы пропустило общее уведомление приборов.")
	body.radiation = 0
	brute_before = body.getBruteLoss()
	burn_before = body.getFireLoss()
	toxins_before = body.getToxLoss()
	body.physiology.armor = body.physiology.armor.setRating(rad = 100)
	body.rad_act(2 * RAD_BURN_THRESHOLD)
	TEST_ASSERT(!body.radiation && body.getBruteLoss() == brute_before && body.getFireLoss() == burn_before && body.getToxLoss() == toxins_before, "Полностью экранированная доза лечит или обжигает нуклеацию.")
	body.physiology.armor = body.physiology.armor.setRating(rad = 0)
	ADD_TRAIT(body, TRAIT_RADIMMUNE, REF(src))
	body.rad_act(2 * RAD_BURN_THRESHOLD)
	REMOVE_TRAIT(body, TRAIT_RADIMMUNE, REF(src))
	TEST_ASSERT(!body.radiation && body.getFireLoss() == burn_before, "Радиммунность не блокирует внешний приём дозы.")
	body.set_species(/datum/species/nucleation)
	TEST_ASSERT(!form.signal_procs?[body], "Прежний экземпляр вида сохранил подписку на внешнюю радиацию.")
	form = body.dna.species
	body.rad_act(2 * RAD_BURN_THRESHOLD)
	TEST_ASSERT(body.radiation > 0 && body.getBruteLoss() < brute_before && body.getFireLoss() < burn_before, "Новая регистрация вида не преобразовала дозу либо добавила радиационный ожог.")
	UnregisterSignal(body, COMSIG_ATOM_RAD_ACT)
	qdel(body)
	TEST_ASSERT(!form.signal_procs?[body], "Удалённое тело осталось подписано на обработчик внешней радиации вида.")
	var/mob/living/carbon/human/species/nucleation/original = allocate(/mob/living/carbon/human/species/nucleation)
	original.set_species(/datum/species/human)
	original.adjustBruteLoss(10)
	original.adjustFireLoss(10)
	original.setToxLoss(10)
	brute_before = original.getBruteLoss()
	burn_before = original.getFireLoss()
	toxins_before = original.getToxLoss()
	original.rad_act(2 * RAD_BURN_THRESHOLD)
	TEST_ASSERT(original.radiation > 0 && original.getFireLoss() > burn_before && original.getBruteLoss() == brute_before && original.getToxLoss() == toxins_before, "Исходный класс нуклеации сохранил лечение или защиту от ожога после смены вида.")

/datum/unit_test/species_effects_lifecycle/radiation_dispatch/proc/block_exposure(mob/living/body, amount)
	SIGNAL_HANDLER
	return COMPONENT_LIVING_RADIATION_HANDLED

/datum/unit_test/species_effects_lifecycle/radiation_dispatch/proc/delete_body(mob/living/body, amount)
	SIGNAL_HANDLER
	qdel(body)

/datum/unit_test/species_effects_lifecycle/radiation_dispatch/proc/replace_form(mob/living/carbon/human/body, amount)
	SIGNAL_HANDLER
	body.set_species(/datum/species/human)

/datum/unit_test/species_effects_lifecycle/radiation_dispatch/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	RegisterSignal(body, COMSIG_LIVING_RAD_ACT, PROC_REF(block_exposure))
	body.rad_act(2 * RAD_BURN_THRESHOLD)
	TEST_ASSERT(!body.radiation && !body.getFireLoss(), "Полная замена внешней дозы не остановила стандартное накопление и ожог.")
	UnregisterSignal(body, COMSIG_LIVING_RAD_ACT)
	body.set_species(/datum/species/nucleation)
	RegisterSignal(body, COMSIG_ATOM_RAD_ACT, PROC_REF(replace_form))
	body.rad_act(2 * RAD_BURN_THRESHOLD)
	TEST_ASSERT(body.dna.species.type == /datum/species/human && body.radiation > 0 && body.getFireLoss() > 0, "После смены вида внутри уведомления доза попала обработчику прежней нуклеации.")
	UnregisterSignal(body, COMSIG_ATOM_RAD_ACT)
	for(var/signal in list(COMSIG_ATOM_RAD_ACT, COMSIG_LIVING_RAD_ACT))
		var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
		RegisterSignal(victim, signal, PROC_REF(delete_body))
		victim.rad_act(2 * RAD_BURN_THRESHOLD)
		TEST_ASSERT(QDELETED(victim) && !signal_procs?[victim], "Внешняя доза продолжила работать с удалённым телом или оставила его подписку.")

/datum/unit_test/species_effects_lifecycle/plasma_outfit/Run()
	var/mob/living/carbon/human/body = allocate_four_arm_body(FALSE, /datum/species/plasmaman)
	var/datum/species/plasmaman/form = body.dna.species
	var/obj/item/tank/internals/oxygen/existing = allocate(/obj/item/tank/internals/oxygen)
	TEST_ASSERT(body.put_in_hand(existing, 2), "Не удалось занять нижнюю руку кислородным баллоном.")
	body.equipping_outfit = TRUE
	form.before_equip_job(null, body)
	TEST_ASSERT(body.equipping_outfit, "Вложенная выдача сбросила состояние основного комплекта.")
	body.equipping_outfit = FALSE
	var/obj/item/tank/internals/plasmaman/issued = body.get_item_for_held_index(4)
	TEST_ASSERT(istype(issued) && body.internal == issued && body.get_item_for_held_index(2) == existing, "Вместо выданного баллона в дополнительной руке подключён чужой.")
	TEST_ASSERT(issued.air_contents.get_moles(GAS_PLASMA) > 0, "Комплект не выдал плазму.")
	var/mob/living/carbon/human/other = allocate_four_arm_body(FALSE, /datum/species/plasmaman)
	var/obj/item/bodypart/missing = other.get_bodypart(BODY_ZONE_R_ARM)
	missing.drop_limb()
	allocated += missing
	TEST_ASSERT_EQUAL(other.get_empty_held_index_for_side(BODY_ZONE_R_ARM), 4, "Пустой слот перекрыл дополнительную правую руку.")
	TEST_ASSERT(other.dna.species.give_important_for_life(other), "Не выдан жизненно необходимый комплект.")
	TEST_ASSERT(other.internal && other.internal == other.get_item_for_held_index(4) && ispath(other.dna.species.outfit_important_for_life, /datum/outfit/plasmaman), "Выдача исказила шаблон или не выбрала доступную руку.")
	var/mob/living/carbon/human/preview = allocate(/mob/living/carbon/human)
	preview.set_species(/datum/species/plasmaman)
	preview.equipOutfit(/datum/outfit/vr, TRUE)
	TEST_ASSERT(!preview.internal && istype(preview.get_item_for_held_index(2), /obj/item/tank/internals/plasmaman), "Предпросмотр подключил баллон или не показал снаряжение.")
	preview.dna.species.before_equip_job(null, preview)
	TEST_ASSERT(!preview.internal, "Повторная выдача подключила прежний предмет при занятой руке.")
	var/count = 0
	for(var/obj/item/tank/tank in preview.contents)
		count++
	TEST_ASSERT_EQUAL(count, 1, "В содержимом тела появился второй баллон без руки.")

/datum/unit_test/species_effects_lifecycle/plasma_environment/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/plasmaman)
	var/datum/species/plasmaman/form = body.dna.species
	var/datum/gas_mixture/environment = body.loc.return_air()
	TEST_ASSERT_NOTNULL(environment, "Тесту нужна атмосфера на клетке.")
	var/original_oxygen = environment.get_moles(GAS_O2)
	environment.set_moles(GAS_O2, 0.9)
	SEND_SIGNAL(body, COMSIG_CARBON_POST_BIOLOGY, SSMOBS_DT, 1)
	var/below_threshold = body.fire_stacks
	environment.set_moles(GAS_O2, 1)
	SEND_SIGNAL(body, COMSIG_CARBON_POST_BIOLOGY, SSMOBS_DT, 2)
	environment.set_moles(GAS_O2, original_oxygen)
	TEST_ASSERT(!below_threshold && body.fire_stacks == 0.5 && body.on_fire && form.internal_fire, "Нарушен порог кислорода или величина возгорания.")
	form.before_equip_job(null, body)
	var/obj/item/clothing/under/plasmaman/uniform = body.w_uniform
	TEST_ASSERT(istype(uniform), "Отсутствует костюм плазмамена.")
	var/remaining = uniform.extinguishes_left
	SEND_SIGNAL(body, COMSIG_CARBON_POST_BIOLOGY, SSMOBS_DT, 3)
	SEND_SIGNAL(body, COMSIG_CARBON_POST_BIOLOGY, SSMOBS_DT, 4)
	TEST_ASSERT(!body.on_fire && !form.internal_fire && uniform.extinguishes_left == remaining - 1, "Костюм не потушил тело или потратил второй заряд.")
	var/obj/item/helmet = body.head
	TEST_ASSERT(helmet && body.dropItemToGround(helmet, TRUE), "Не удалось снять шлем.")
	allocated += helmet
	ADD_TRAIT(body, TRAIT_HEAD_ATMOS_SEALED, TRAIT_SOURCE_UNIT_TESTS)
	environment.set_moles(GAS_O2, 1)
	SEND_SIGNAL(body, COMSIG_CARBON_POST_BIOLOGY, SSMOBS_DT, 5)
	var/sealed_stacks = body.fire_stacks
	REMOVE_TRAIT(body, TRAIT_HEAD_ATMOS_SEALED, TRAIT_SOURCE_UNIT_TESTS)
	SEND_SIGNAL(body, COMSIG_CARBON_POST_BIOLOGY, SSMOBS_DT, 6)
	environment.set_moles(GAS_O2, original_oxygen)
	TEST_ASSERT(!sealed_stacks && form.internal_fire && body.on_fire, "Нарушена замена шлема герметичным модулем.")
	body.ExtinguishMob()
	var/before = body.hallucination
	body.reagents.add_reagent(/datum/reagent/blackpowder, 0.05)
	body.reagents.metabolize_reagent(body, body.reagents.get_reagent(/datum/reagent/blackpowder), SSMOBS_DT, 1)
	TEST_ASSERT_EQUAL(body.hallucination, before + 5, "Последняя доза пороха обработана неверно.")
	body.reagents.add_reagent(/datum/reagent/hypernoblium, 0.1)
	body.reagents.metabolize_reagent(body, body.reagents.get_reagent(/datum/reagent/hypernoblium), SSMOBS_DT, 2)
	TEST_ASSERT(HAS_TRAIT(body, TRAIT_NOFIRE), "Гиперноблий не защитил плазмамена.")
	body.remove_status_effect(/datum/status_effect/hypernob_protection)
	crystal_shard_apply_instant(body, /datum/reagent/hypernoblium, 10)
	TEST_ASSERT(HAS_TRAIT(body, TRAIT_NOFIRE), "Мгновенное действие осколка потеряло защиту.")
	body.remove_status_effect(/datum/status_effect/hypernob_protection)
	body.set_species(/datum/species/human)
	crystal_shard_apply_instant(body, /datum/reagent/hypernoblium, 10)
	TEST_ASSERT(!form.internal_fire && !form.signal_procs?[body] && !HAS_TRAIT(body, TRAIT_NOFIRE), "Смена формы оставила горение или реакции плазмамена.")

/datum/unit_test/species_effects_lifecycle/fire_layers
	var/list/hits = list()
	var/mob/living/carbon/human/interrupt

/datum/unit_test/species_effects_lifecycle/fire_layers/proc/on_hit(obj/item/clothing/layer, damage, damage_type, damage_flag)
	SIGNAL_HANDLER
	if(damage_type == BURN && damage_flag == FIRE)
		hits[layer]++
		if(interrupt)
			interrupt.ExtinguishMob()
	return COMPONENT_NO_TAKE_DAMAGE

/datum/unit_test/species_effects_lifecycle/fire_layers/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/clothing/under/color/grey/uniform = allocate(/obj/item/clothing/under/color/grey)
	var/obj/item/clothing/gloves/color/black/gloves = allocate(/obj/item/clothing/gloves/color/black)
	var/obj/item/clothing/shoes/roman/shoes = allocate(/obj/item/clothing/shoes/roman)
	uniform.body_parts_covered = CHEST | ARMS | LEGS
	gloves.body_parts_covered = HANDS
	shoes.body_parts_covered = FEET
	for(var/obj/item/clothing/item as anything in list(uniform, gloves, shoes))
		item.resistance_flags &= ~(FIRE_PROOF | INDESTRUCTIBLE)
		item.armor = null
		RegisterSignal(item, COMSIG_ATOM_TAKE_DAMAGE, PROC_REF(on_hit))
	body.equip_to_slot(uniform, ITEM_SLOT_ICLOTHING)
	body.adjust_fire_stacks(10)
	TEST_ASSERT(body.IgniteMob(), "Тело не загорелось.")
	SEND_SIGNAL(body, COMSIG_CARBON_FIRE)
	TEST_ASSERT_EQUAL(hits[uniform], 1, "Один комбинезон получил несколько ударов за разные зоны.")
	body.equip_to_slot(gloves, ITEM_SLOT_GLOVES)
	body.equip_to_slot(shoes, ITEM_SLOT_FEET)
	SEND_SIGNAL(body, COMSIG_CARBON_FIRE)
	TEST_ASSERT(hits[uniform] == 2 && hits[gloves] == 1 && hits[shoes] == 1, "Огонь не учитывает внешний слой рук и ног.")
	interrupt = body
	var/temperature = body.bodytemperature
	SEND_SIGNAL(body, COMSIG_CARBON_FIRE)
	TEST_ASSERT(!body.on_fire && body.bodytemperature == temperature && hits[uniform] == 3 && hits[gloves] == 1 && hits[shoes] == 1, "Огонь продолжил нагрев и урон после тушения обработчиком одежды.")
	interrupt = null
	hits.Cut()

/datum/unit_test/species_effects_lifecycle/bioelectric_interruptions
	var/datum/bioelectric_channel/pending
	var/nested_succeeded = FALSE

/datum/unit_test/species_effects_lifecycle/bioelectric_interruptions/proc/reenter(mob/living/carbon/body)
	SIGNAL_HANDLER
	nested_succeeded = pending.commit() || pending.available()

/datum/unit_test/species_effects_lifecycle/bioelectric_interruptions/proc/block_contact(mob/living/carbon/body)
	SIGNAL_HANDLER
	return POWER_CAP_BLOCKED

/datum/unit_test/species_effects_lifecycle/bioelectric_interruptions/proc/delete_storage(mob/living/carbon/body, datum/requester, amount, exact, obj/item/organ/stomach/ethereal/organ)
	SIGNAL_HANDLER
	qdel(organ.storage)

/datum/unit_test/species_effects_lifecycle/bioelectric_interruptions/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ethereal)
	var/obj/item/stock_parts/cell/battery = allocate(/obj/item/stock_parts/cell)
	TEST_ASSERT(body.put_in_active_hand(battery), "Не удалось взять батарею.")
	var/datum/body_store/storage = find_body_store(body, COMSIG_CARBON_BIOELECTRIC_STORAGE)
	var/start = battery.charge
	pending = battery.prepare_contact(body)
	RegisterSignal(body, COMSIG_CARBON_CHECK_POWER, PROC_REF(reenter))
	TEST_ASSERT(pending.commit() && !nested_succeeded && storage.amount == 103 && battery.charge == start - 100, "Повторный вход изменил баланс контакта.")
	TEST_ASSERT(!length(pending.signal_procs), "Завершённая заявка удерживает участников подписками.")
	UnregisterSignal(body, COMSIG_CARBON_CHECK_POWER)
	qdel(pending)
	pending = battery.prepare_contact(body)
	var/obj/item/bodypart/arm = body.get_active_hand()
	var/slot = arm.limb_slot_id
	arm.drop_limb()
	allocated += arm
	TEST_ASSERT(arm.attach_limb(body, TRUE, slot) && body.put_in_active_hand(battery), "Не удалось вернуть ту же руку и батарею.")
	TEST_ASSERT(!pending.commit() && storage.amount == 103 && battery.charge == start - 100, "Повторная установка руки возобновила старый контакт.")
	qdel(pending)
	pending = battery.prepare_contact(body)
	RegisterSignal(body, COMSIG_CARBON_CHECK_POWER, PROC_REF(delete_storage))
	TEST_ASSERT(!pending.commit() && QDELETED(storage) && battery.charge == start - 100 && !length(pending.signal_procs), "Удаление накопителя в опросе привело к списанию или оставило подписки.")
	UnregisterSignal(body, COMSIG_CARBON_CHECK_POWER)
	qdel(pending)
	pending = null
	body.dropItemToGround(battery)
	RegisterSignal(body, COMSIG_LIVING_POWER_CAPABILITIES, PROC_REF(block_contact))
	var/obj/machinery/power/apc/apc = allocate(/obj/machinery/power/apc)
	body.a_intent = INTENT_HARM
	TEST_ASSERT(apc.uses_contact(body), "Запрет обмена вернул открытие APC обычному клику.")
	var/obj/machinery/light/lamp = allocate(/obj/machinery/light)
	lamp.on = TRUE
	var/burns = body.getFireLoss()
	lamp.on_attack_hand(body)
	TEST_ASSERT(lamp.status == LIGHT_OK && body.getFireLoss() == burns, "Запрет обмена привёл к снятию лампы или ожогу.")
	UnregisterSignal(body, COMSIG_LIVING_POWER_CAPABILITIES)
	var/mob/living/carbon/human/ordinary = allocate(/mob/living/carbon/human)
	ordinary.a_intent = INTENT_HARM
	RegisterSignal(ordinary, COMSIG_LIVING_POWER_CAPABILITIES, PROC_REF(block_contact))
	TEST_ASSERT(!apc.uses_contact(ordinary), "Один запрет выдал обычному телу выбор контакта.")

/datum/unit_test/species_effects_lifecycle/survival_equipment/proc/veto(mob/living/carbon/body)
	SIGNAL_HANDLER
	return COMPONENT_SKIP_SURVIVAL_ITEM

/datum/unit_test/species_effects_lifecycle/survival_equipment/proc/conflict(mob/living/carbon/body, purpose, category, default_type, list/choices)
	SIGNAL_HANDLER
	if(category == /obj/item/tank/internals)
		choices |= /obj/item/tank/internals/oxygen

/datum/unit_test/species_effects_lifecycle/survival_equipment/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/mammal/vox)
	var/datum/outfit/kit = allocate(/datum/outfit)
	TEST_ASSERT(kit.equip(body, TRUE) && istype(body.wear_mask, /obj/item/clothing/mask/vox) && istype(body.get_item_for_held_index(1), /obj/item/tank/internals/emergency_nitrogen), "Опрос не выдал воксу штатную маску и азот.")
	TEST_ASSERT_EQUAL(survival_item_type(body, SURVIVAL_OUTFIT, /obj/item/clothing/mask, /obj/item/clothing/mask/gas/syndicate), /obj/item/clothing/mask/gas/syndicate, "Вид заменил специальную маску роли.")
	var/obj/item/storage/box/survival/box = allocate(/obj/item/storage/box/survival, body)
	TEST_ASSERT((locate(/obj/item/clothing/mask/vox) in box.contents) && (locate(/obj/item/tank/internals/emergency_nitrogen) in box.contents), "Коробка не запросила снаряжение у владельца.")
	RegisterSignal(body, COMSIG_CARBON_SURVIVAL_ITEM, PROC_REF(conflict))
	TEST_ASSERT_NULL(survival_item_type(body, SURVIVAL_BOX, /obj/item/tank/internals), "Конфликтующие ответы зависят от порядка подписчиков.")
	UnregisterSignal(body, COMSIG_CARBON_SURVIVAL_ITEM)
	RegisterSignal(body, COMSIG_CARBON_SURVIVAL_ITEM, PROC_REF(veto))
	TEST_ASSERT_NULL(survival_item_type(body, SURVIVAL_BOX, /obj/item/tank/internals), "Замена перекрыла полный запрет.")
	UnregisterSignal(body, COMSIG_CARBON_SURVIVAL_ITEM)
	body.set_species(/datum/species/human)
	TEST_ASSERT_NULL(survival_item_type(body, SURVIVAL_OUTFIT, /obj/item/tank/internals), "После смены формы сохранилась выдача азота.")
	var/mob/living/carbon/human/synthetic = allocate(/mob/living/carbon/human)
	synthetic.set_species(/datum/species/ipc)
	var/obj/item/storage/box/survival/synth_box = allocate(/obj/item/storage/box/survival, synthetic)
	TEST_ASSERT(!(locate(/obj/item/clothing/mask) in synth_box.contents) && !(locate(/obj/item/tank) in synth_box.contents) && (locate(/obj/item/reagent_containers/hypospray/medipen/ferrocortex) in synth_box.contents), "Комплект шасси не сохранил расходные материалы.")
	kit.space_support = TRUE
	TEST_ASSERT(kit.equip(synthetic, TRUE) && istype(synthetic.get_item_for_held_index(2), /obj/item/device/cooler/charged), "Роль не выдала охладитель через опрос шасси.")

// Получатель снимает орган донора во время определения своего подключения.
/obj/item/organ/stomach/ethereal/test_transfer
	var/obj/item/organ/interrupt

/obj/item/organ/stomach/ethereal/test_transfer/installed_owner()
	if(interrupt)
		var/obj/item/organ/previous = interrupt
		interrupt = null
		previous.Remove(TRUE)
	return ..()

/datum/unit_test/species_effects_lifecycle/storage_transfer_interrupt/Run()
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	var/obj/item/organ/stomach/ethereal/source = allocate(/obj/item/organ/stomach/ethereal)
	var/obj/item/organ/stomach/ethereal/test_transfer/destination = allocate(/obj/item/organ/stomach/ethereal/test_transfer)
	TEST_ASSERT(source.Insert(donor) && destination.Insert(recipient), "Не удалось подключить два хранилища.")
	destination.interrupt = source
	TEST_ASSERT(!source.storage.transfer(donor, recipient, destination.storage, 10) && !source.owner && source.storage.amount == 100 && destination.storage.amount == 100, "Второй обработчик снял орган, однако передача списала ресурс.")

/datum/unit_test/species_effects_lifecycle/body_spell_without_button/Run()
	var/mob/living/carbon/human/source = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/destination = allocate(/mob/living/carbon/human)
	var/obj/effect/proc_holder/spell/aoe_turf/flicker_lights/spell = allocate(/obj/effect/proc_holder/spell/aoe_turf/flicker_lights)
	TEST_ASSERT(source.AddSpell(spell, FALSE) && !spell.action.owner, "Не удалось выдать заклинание без кнопки.")
	TEST_ASSERT(destination.AddSpell(spell, FALSE) && !(spell in source.mob_spell_list) && !source.signal_procs?[spell] && (spell in destination.mob_spell_list), "Передача без кнопки оставила двух владельцев.")
	TEST_ASSERT(source.AddSpell(spell) && spell.action.owner == source && destination.AddSpell(spell, FALSE) && !spell.action.owner, "Передача в режим без кнопки оставила действие прежнему владельцу.")
	qdel(source)
	TEST_ASSERT(!QDELETED(spell) && spell.body_owner_ref.resolve() == destination, "Прежнее тело уничтожило переданное заклинание.")

/datum/unit_test/species_effects_lifecycle/synthetic_module_transfer/Run()
	var/mob/living/carbon/human/source = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/destination = allocate(/mob/living/carbon/human)
	source.set_species(/datum/species/ipc)
	destination.set_species(/datum/species/synthliz)
	source.physiology.set_modifier(src, "external", list("hunger_mod" = 0.5))
	var/source_cost = source.physiology.hunger_mod
	var/destination_cost = destination.physiology.hunger_mod
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/ipc)
	prefs.implant_mods = list("power_saving" = TRUE, "coolant_generator" = TRUE)
	prefs.apply_prefs_body_mods(source)
	var/obj/item/organ/saving = source.getorganslot(ORGAN_SLOT_POWER_SAVING)
	var/obj/item/organ/coolant = source.getorganslot(ORGAN_SLOT_COOLANT_GENERATOR)
	TEST_ASSERT(saving && coolant && abs(source.physiology.hunger_mod - source_cost * 0.69) < 0.0001, "Модули шасси не установлены или их расход посчитан неверно.")
	source.transfer_trait_datums(destination)
	TEST_ASSERT(saving.owner == source && coolant.owner == source && destination.physiology.hunger_mod == destination_cost, "Физические детали переехали вместе с квирками.")
	saving.setOrganDamage(saving.maxHealth)
	TEST_ASSERT(abs(source.physiology.hunger_mod - source_cost * 1.15) < 0.0001, "При поломке регулятора отключился и генератор.")
	saving.setOrganDamage(0)
	source.set_species(/datum/species/ipc/hk/hk50)
	TEST_ASSERT(saving.owner == source && coolant.owner == source && abs(source.physiology.hunger_mod - source_cost * 0.69) < 0.0001, "Смена совместимого шасси потеряла детали или наложила эффект дважды.")
	var/datum/component/organ_socket/port = source.get_organ_socket(ORGAN_SLOT_POWER_CELL)
	var/obj/item/stock_parts/cell/cell = port.item
	TEST_ASSERT(extract_cell(source, cell), "Не удалось извлечь батарею для проверки разъёма.")
	allocated += cell
	TEST_ASSERT(abs(source.physiology.hunger_mod - source_cost * 0.69) < 0.0001, "Извлечение батареи отключило исправные модули шасси.")
	qdel(port)
	TEST_ASSERT(source.physiology.hunger_mod == source_cost && !source.GetComponent(/datum/component/power_supply), "После удаления последнего разъёма остались эффекты модулей или контроллер питания.")
	source.AddComponent(/datum/component/organ_socket/cell/equipped/main, ORGAN_SLOT_POWER_CELL)
	TEST_ASSERT(abs(source.physiology.hunger_mod - source_cost * 0.69) < 0.0001, "Новый разъём не вернул эффекты обоих модулей.")
	coolant.Remove(TRUE)
	TEST_ASSERT(abs(source.physiology.hunger_mod - source_cost * 0.6) < 0.0001, "Извлечение генератора затронуло регулятор.")
	TEST_ASSERT(coolant.Insert(destination) && abs(destination.physiology.hunger_mod - destination_cost * 1.15) < 0.0001, "Пересадка не перенесла расход генератора.")
	destination.set_species(/datum/species/human)
	TEST_ASSERT_EQUAL(destination.physiology.hunger_mod, 1, "Органическое тело расходует энергию на пересаженный модуль.")
	destination.set_species(/datum/species/synthliz)
	TEST_ASSERT(coolant.owner == destination && abs(destination.physiology.hunger_mod - destination_cost * 1.15) < 0.0001, "После возвращения шасси не подключился трансплантат.")
	qdel(coolant)
	qdel(saving)
	TEST_ASSERT(source.physiology.hunger_mod == source_cost && destination.physiology.hunger_mod == destination_cost, "После удаления модулей остался их расход или потерян сторонний эффект.")

/datum/unit_test/species_effects_lifecycle/synthetic_repair_transfer/Run()
	var/mob/living/carbon/human/source = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/destination = allocate(/mob/living/carbon/human)
	source.set_species(/datum/species/ipc)
	destination.set_species(/datum/species/ipc)
	var/source_cost = source.physiology.hunger_mod
	var/destination_cost = destination.physiology.hunger_mod
	var/datum/quirk/restorative_nanobots/repair = allocate(/datum/quirk/restorative_nanobots, source)
	var/datum/quirk/syscleaner/cleaner = allocate(/datum/quirk/syscleaner, source)
	source.adjustBruteLoss(10)
	source.setToxLoss(10, toxins_type = TOX_SYSCORRUPT)
	repair.on_process()
	cleaner.on_process()
	TEST_ASSERT(HAS_TRAIT(source, TRAIT_NANOBOT_REPAIR_IN_PROGRESS) && HAS_TRAIT(source, TRAIT_SYSCLEANER_IN_PROGRESS), "На повреждённом шасси не запустились обе системы ремонта.")
	TEST_ASSERT(abs(source.physiology.hunger_mod - source_cost * 1.8 * 1.6) < 0.0001, "Расход энергии при совместном ремонте изменился.")
	source.transfer_trait_datums(destination)
	TEST_ASSERT(!HAS_TRAIT(source, TRAIT_NANOBOT_REPAIR_IN_PROGRESS) && !HAS_TRAIT(source, TRAIT_SYSCLEANER_IN_PROGRESS) && source.physiology.hunger_mod == source_cost, "Работающие системы остались у старого владельца.")
	TEST_ASSERT(!HAS_TRAIT(destination, TRAIT_NANOBOT_REPAIR_IN_PROGRESS) && !HAS_TRAIT(destination, TRAIT_SYSCLEANER_IN_PROGRESS) && destination.physiology.hunger_mod == destination_cost, "Исправное шасси унаследовало активный ремонт.")
	destination.adjustBruteLoss(10)
	destination.setToxLoss(10, toxins_type = TOX_SYSCORRUPT)
	repair.on_process()
	cleaner.on_process()
	TEST_ASSERT(HAS_TRAIT(destination, TRAIT_NANOBOT_REPAIR_IN_PROGRESS) && HAS_TRAIT(destination, TRAIT_SYSCLEANER_IN_PROGRESS) && abs(destination.physiology.hunger_mod - destination_cost * 1.8 * 1.6) < 0.0001, "На новом шасси системы не смогли возобновить работу.")
	destination.set_species(/datum/species/human)
	destination.adjustBruteLoss(10)
	repair.on_process()
	cleaner.on_process()
	TEST_ASSERT(!HAS_TRAIT(destination, TRAIT_NANOBOT_REPAIR_IN_PROGRESS) && !HAS_TRAIT(destination, TRAIT_SYSCLEANER_IN_PROGRESS) && destination.physiology.hunger_mod == 1, "Ремонт продолжился после потери синтетического шасси.")

/datum/unit_test/species_effects_lifecycle/devourer_transfer/Run()
	var/mob/living/carbon/human/source = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/destination = allocate(/mob/living/carbon/human)
	var/datum/action/innate/vomit/external = allocate(/datum/action/innate/vomit)
	external.Grant(source)
	ADD_TRAIT(source, TRAIT_BLUEMOON_ANTI_NORMALIZER, ROUNDSTART_TRAIT)
	source.dna.species.disliked_food = MEAT
	source.mob_weight = MOB_WEIGHT_LIGHT
	destination.dna.species.disliked_food = FRUIT
	destination.physiology.set_modifier(src, "external", list("hunger_mod" = 0.5))
	var/source_health = source.maxHealth
	var/destination_health = destination.maxHealth
	var/datum/quirk/bluemoon_devourer/quirk = allocate(/datum/quirk/bluemoon_devourer, source)
	TEST_ASSERT(source.maxHealth == source_health * 0.75 && source.physiology.hunger_mod == 2 && source.mob_weight == MOB_WEIGHT_NORMAL, "Пожиратель не изменил здоровье, голод и вес.")
	TEST_ASSERT(!source.dna.species.dislikes_food(source, MEAT) && source.dna.species.disliked_food == MEAT, "Пожиратель не подавил отвращение к мясу или перезаписал предпочтения вида.")
	quirk.transfer_mob(destination)
	TEST_ASSERT(source.maxHealth == source_health && source.physiology.hunger_mod == 1 && source.mob_weight == MOB_WEIGHT_LIGHT && source.dna.species.dislikes_food(source, MEAT), "У прежнего тела остались эффекты Пожирателя.")
	TEST_ASSERT((external in source.actions) && !(locate(/datum/action/innate/secrete_chemicals) in source.actions) && HAS_TRAIT(source, TRAIT_BLUEMOON_ANTI_NORMALIZER), "Передача Пожирателя затронула чужую кнопку или защиту от нормализатора.")
	TEST_ASSERT(destination.maxHealth == destination_health * 0.75 && destination.physiology.hunger_mod == 1 && !destination.dna.species.dislikes_food(destination, FRUIT) && destination.dna.species.disliked_food == FRUIT, "У нового владельца не применились эффекты Пожирателя.")
	TEST_ASSERT((locate(/datum/action/innate/vomit) in destination.actions) && (locate(/datum/action/innate/secrete_chemicals) in destination.actions), "Пожиратель не перенёс обе способности.")
	quirk.transfer_mob(destination)
	qdel(quirk)
	TEST_ASSERT(destination.maxHealth == destination_health && destination.physiology.hunger_mod == 0.5 && destination.dna.species.dislikes_food(destination, FRUIT), "Снятие Пожирателя не вернуло исходное состояние нового владельца.")
	TEST_ASSERT(!(locate(/datum/action/innate/vomit) in destination.actions) && !(locate(/datum/action/innate/secrete_chemicals) in destination.actions) && !HAS_TRAIT(destination, TRAIT_BLUEMOON_ANTI_NORMALIZER), "Пожиратель оставил способности или защиту после удаления.")
