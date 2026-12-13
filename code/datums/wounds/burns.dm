#define WIRING_PER_CABLE 2
#define WIRING_TREATMENT "Выберите повреждённую часть тела. Замените проводку мотком кабеля и нанесите одну дозу наногеля. Можно также провести операцию «Замена проводки»."

// TODO: well, a lot really, but specifically I want to add potential fusing of clothing/equipment on the affected area, and limb infections, though those may go in body part code
/datum/wound/burn
	a_or_from = "from"
	wound_type = WOUND_BURN
	processes = TRUE
	sound_effect = 'sound/effects/wounds/sizzle1.ogg'
	wound_flags = (FLESH_WOUND | ACCEPTS_GAUZE)

	treatable_by = list(/obj/item/stack/medical/ointment, /obj/item/stack/medical/mesh) // sterilizer and alcohol will require reagent treatments, coming soon
	scanner_icon = "fire"

		// Flesh damage vars
	/// How much damage to our flesh we currently have. Once both this and infestation reach 0, the wound is considered healed
	var/flesh_damage = 5
	/// Our current counter for how much flesh regeneration we have stacked from regenerative mesh/synthflesh/whatever, decrements each tick and lowers flesh_damage
	var/flesh_healing = 0

		// Infestation vars (only for severe and critical)
	/// How quickly infection breeds on this burn if we don't have disinfectant
	var/infestation_rate = 0
	/// Our current level of infection
	var/infestation = 0
	/// Our current level of sanitization/anti-infection, from disinfectants/alcohol/UV lights. While positive, totally pauses and slowly reverses infestation effects each tick
	var/sanitization = 0

	/// Once we reach infestation beyond WOUND_INFESTATION_SEPSIS, we get this many warnings before the limb is completely paralyzed (you'd have to ignore a really bad burn for a really long time for this to happen)
	var/strikes_to_lose_limb = 3

	// BLUEMOON ADD START - переменные для синтетических конечностей
	var/synthetic_mode = FALSE
	var/exposed_wiring = 0          // количество оголённых проводов
	var/short_circuit_risk = 0      // риск короткого замыкания
	var/internal_damage = 0         // внутренние повреждения цепей (требуют наногеля)
	var/nanogel_active = FALSE      // Активен ли наногель на этой ране
	// BLUEMOON ADD END

/datum/wound/burn/handle_process()
	. = ..()

	// BLUEMOON ADD START - отдельная логика для синтетических конечностей
	if(synthetic_mode)
		return handle_process_synthetic()
	// BLUEMOON ADD END

	// Труп с инфекцией не борется: заражение - это реакция живых тканей. Лечение при этом
	// продолжает работать (санитайзеры, мазь, регенерирующая сетка ниже по проку), чтобы
	// медик мог обработать тело перед дефибрилляцией, а вот рост заражения, токсины,
	// потеря конечности и сообщения о ней на мёртвом теле останавливаются.
	var/reacting = !victim_appears_dead()

	if(strikes_to_lose_limb == 0)
		if(!reacting)
			return
		victim.adjustToxLoss(0.5)
		if(prob(1))
			victim.visible_message("<span class='danger'>Инфекция на [limb.ru_name_v] персонажа [victim] тошнотворно пузырится!</span>", "<span class='warning'>Вы чувствуете, как инфекция на вашей - [limb.ru_name_v] пульсирует и распространяется по вашим тканям!</span>")
		return

	if(victim.reagents)
		if(victim.reagents.has_reagent(/datum/reagent/medicine/spaceacillin))
			sanitization += 0.9
		if(victim.reagents.has_reagent(/datum/reagent/space_cleaner/sterilizine/))
			sanitization += 0.9
		if(victim.reagents.has_reagent(/datum/reagent/medicine/mine_salve))
			sanitization += 0.3
			flesh_healing += 0.5

	if(limb.current_gauze)
		limb.seep_gauze(WOUND_BURN_SANITIZATION_RATE)

	if(flesh_healing > 0)
		var/bandage_factor = (limb.current_gauze ? limb.current_gauze.splint_factor : 1)
		flesh_damage = max(0, flesh_damage - 1)
		flesh_healing = max(0, flesh_healing - bandage_factor) // good bandages multiply the length of flesh healing

	// here's the check to see if we're cleared up
	if((flesh_damage <= 0) && (infestation <= 1))
		to_chat(victim, "<span class='green'>Вы удалили инфекцию, что находилась на [limb.ru_name_v]!</span>")
		qdel(src)
		return

	// sanitization is checked after the clearing check but before the rest, because we freeze the effects of infection while we have sanitization
	if(sanitization > 0)
		var/bandage_factor = (limb.current_gauze ? limb.current_gauze.splint_factor : 1)
		infestation = max(0, infestation - WOUND_BURN_SANITIZATION_RATE)
		sanitization = max(0, sanitization - (WOUND_BURN_SANITIZATION_RATE * bandage_factor))
		return

	if(!reacting)
		return

	infestation += infestation_rate

	switch(infestation)
		if(0 to WOUND_INFECTION_MODERATE)
		if(WOUND_INFECTION_MODERATE to WOUND_INFECTION_SEVERE)
			if(prob(30))
				victim.adjustToxLoss(0.2)
				if(prob(6))
					to_chat(victim, "<span class='warning'>Ваша [limb.ru_name] сочится гноем и волдырями...</span>")
		if(WOUND_INFECTION_SEVERE to WOUND_INFECTION_CRITICAL)
			if(!disabling && prob(2))
				to_chat(victim, "<span class='warning'><b>Ваша [limb.ru_name] парализуется, пока вы пытаетесь бороться с инфекцией!</b></span>")
				disabling = TRUE
			else if(disabling && prob(8))
				to_chat(victim, "<span class='notice'>Ваша [limb.ru_name] все ещё в ужасном состоянии, хоть вы и вернули контроль над ней!</span>")
				disabling = FALSE
			else if(prob(20))
				victim.adjustToxLoss(0.5)
		if(WOUND_INFECTION_CRITICAL to WOUND_INFECTION_SEPTIC)
			if(!disabling && prob(3))
				to_chat(victim, "<span class='warning'><b>[limb.ru_name] внезапно теряет всякую чувствительность из-за гноящейся инфекции!</b></span>")
				disabling = TRUE
			else if(disabling && prob(3))
				to_chat(victim, "<span class='notice'>Ваша [limb.ru_name] едва снова ощущается. Вам придется напрячься, чтобы сохранить моторику!</span>")
				disabling = FALSE
			else if(prob(1))
				to_chat(victim, "<span class='warning'>Вы задумаетесь о жизни без вашей конечности...</span>")
				victim.adjustToxLoss(0.75)
			else if(prob(4))
				victim.adjustToxLoss(1)
		if(WOUND_INFECTION_SEPTIC to INFINITY)
			if(prob(infestation))
				switch(strikes_to_lose_limb)
					if(3 to INFINITY)
						to_chat(victim, "<span class='deadsay'>Кожа на вашей [limb.ru_name_v] буквально сползает, вы чувствуете себя ужасно!</span>")
					if(2)
						to_chat(victim, "<span class='deadsay'><b>Инфекция на вашей [limb.ru_name_v] обильно сочится, это отвратительно!</b></span>")
					if(1)
						to_chat(victim, "<span class='deadsay'><b>Ваша [limb.ru_name] целиком захвачена инфекций!</b></span>")
					if(0)
						to_chat(victim, "<span class='deadsay'><b>Последние нервные окончания на вашей [limb.ru_name_v] - затухают, инфекция целиком парализует сустав.</b></span>")
						threshold_penalty = 120 // piss easy to destroy
						var/datum/brain_trauma/severe/paralysis/sepsis = new (limb.body_zone)
						victim.gain_trauma(sepsis)
				strikes_to_lose_limb--

// BLUEMOON ADD START - процесс обработки ожогов для синтетических конечностей (проводка + наногель)
/datum/wound/burn/proc/handle_process_synthetic()
	// Наногель изолирует цепи на время ремонта, даже если они уже отключились.
	if(nanogel_active)
		internal_damage = max(0, internal_damage - 1)
		if(!internal_damage)
			to_chat(victim, span_notice("Проводка полностью восстановлена ([limb.ru_name])."))
			qdel(src)
		return

	if(strikes_to_lose_limb == 0)
		victim.adjustToxLoss(0.3)
		if(prob(2))
			victim.visible_message("<span class='danger'>[limb.ru_name_v] персонажа [victim] испускает сноп искр из повреждённой проводки!</span>",
								  "<span class='warning'>Вы чувствуете нестабильность в системе управления [limb.ru_name_v]!</span>")
		return

	// Очистка контактов кислотой (удаляет окислы и коррозию)
	if(victim.reagents)
		if(victim.reagents.has_reagent(/datum/reagent/toxin/acid))
			sanitization += 0.6  // кислота хорошо очищает контакты
			// Но кислота может повредить изоляцию при длительном воздействии
			if(prob(5))
				exposed_wiring = min(exposed_wiring + 1, exposed_wiring + 2)
				victim.visible_message("<span class='warning'>Кислота немного повредила изоляцию на [limb.ru_name_v]!</span>")

	if(limb.current_gauze)
		// Повязка временно снижает риск КЗ
		short_circuit_risk = max(0, short_circuit_risk - 0.2)
		limb.seep_gauze(WOUND_BURN_SANITIZATION_RATE * 0.3)

	// Санитизация = очистка контактов от нагара/окислов
	if(sanitization > 0)
		var/bandage_factor = (limb.current_gauze ? limb.current_gauze.splint_factor : 1)
		short_circuit_risk = max(0, short_circuit_risk - WOUND_BURN_SANITIZATION_RATE * 0.5)
		sanitization = max(0, sanitization - (WOUND_BURN_SANITIZATION_RATE * bandage_factor * 0.5))
		return

	// Накопление "загрязнения": окисление, коррозия, ослабление изоляции
	short_circuit_risk += infestation_rate

	switch(short_circuit_risk)
		if(0 to WOUND_INFECTION_MODERATE)
		if(WOUND_INFECTION_MODERATE to WOUND_INFECTION_SEVERE)
			if(prob(10))
				victim.visible_message("<span class='warning'>Из [limb.ru_name_v] персонажа [victim] пробегает слабая искра...</span>")
				victim.adjustFireLoss(0.2)
				do_sparks(rand(5, 9), FALSE, victim.loc)
		if(WOUND_INFECTION_SEVERE to WOUND_INFECTION_CRITICAL)
			if(!disabling && prob(4))
				to_chat(victim, "<span class='warning'><b>Сервоприводы [limb.ru_name_v] дают сбои из-за нестабильного контакта!</b></span>")
				disabling = TRUE
				do_sparks(rand(5, 9), FALSE, victim.loc)
			else if(disabling && prob(12))
				to_chat(victim, "<span class='notice'>Сигнал к [limb.ru_name_v] стабилизировался.</span>")
				disabling = FALSE
			else if(prob(15))
				victim.adjustFireLoss(0.3)
		if(WOUND_INFECTION_CRITICAL to INFINITY)
			if(prob(short_circuit_risk * 0.6))
				switch(strikes_to_lose_limb)
					if(3 to INFINITY)
						to_chat(victim, "<span class='warning'>Изоляция на [limb.ru_name_v] плавится, датчики предупреждают о перегрузке!</span>")
					if(2)
						to_chat(victim, "<span class='danger'><b>Короткое замыкание в [limb.ru_name_v]! Система аварийно отключает контуры!</b></span>")
						victim.adjustFireLoss(0.5)
						do_sparks(rand(5, 9), FALSE, victim.loc)
					if(1)
						to_chat(victim, "<span class='deadsay'><b>Критический отказ проводки в [limb.ru_name_v]! Конечность может отключиться!</b></span>")
						do_sparks(rand(5, 9), FALSE, victim.loc)
					if(0)
						to_chat(victim, "<span class='deadsay'><b>Полный разрыв цепи в [limb.ru_name_v]. Конечность обездвижена.</b></span>")
						threshold_penalty = 120
						var/datum/brain_trauma/severe/paralysis/circuit_failure = new (limb.body_zone)
						victim.gain_trauma(circuit_failure)
				strikes_to_lose_limb--
// BLUEMOON ADD END

/datum/wound/burn/get_examine_description(mob/user, anonymous = FALSE)
	// BLUEMOON ADD START
	if(synthetic_mode)
		return get_examine_description_synthetic(user, anonymous)
	// BLUEMOON ADD END

	if(strikes_to_lose_limb <= 0)
		return "<span class='deadsay'><B>[anonymous ? "Его" : victim.ru_ego(TRUE)] [limb.ru_name] отмерла целиком.</B></span>"

	var/list/condition = list("[anonymous ? "Его" : victim.ru_ego(TRUE)] [limb.ru_name] [examine_desc]")
	if(limb.current_gauze)
		var/bandage_condition
		switch(limb.current_gauze.absorption_capacity)
			if(0 to 1.25)
				bandage_condition = "изношенным "
			if(1.25 to 2.75)
				bandage_condition = "потрёпанным "
			if(2.75 to 4)
				bandage_condition = "грязноватым "
			if(4 to INFINITY)
				bandage_condition = "чистым "

		condition += " покрыт [bandage_condition] [limb.current_gauze.name]"
	else
		switch(infestation)
			if(WOUND_INFECTION_MODERATE to WOUND_INFECTION_SEVERE)
				condition += ", <span class='deadsay'>с небольшими бесцветными пятнами вдоль вен!</span>"
			if(WOUND_INFECTION_SEVERE to WOUND_INFECTION_CRITICAL)
				condition += ", <span class='deadsay'>с темными пятнами, расходящимися под кожей!</span>"
			if(WOUND_INFECTION_CRITICAL to WOUND_INFECTION_SEPTIC)
				condition += ", <span class='deadsay'>с с гниющими пульсирующими прожилками!</span>"
			if(WOUND_INFECTION_SEPTIC to INFINITY)
				return "<span class='deadsay'><B>[anonymous ? "Его" : victim.ru_ego(TRUE)] [limb.ru_name] представляет собой месиво из перегноя и костей, с которых сползает заражённая кожа!</B></span>"
			else
				condition += "!"
	return "<B>[condition.Join()]</B>"

// BLUEMOON ADD START - описание для синтетических конечностей (проводка + наногель)
/datum/wound/burn/proc/get_examine_description_synthetic(mob/user, anonymous = FALSE)
	if(nanogel_active)
		return span_notice("На поверхности виден светящийся наногель. Идёт восстановление проводки ([limb.ru_name]).")
	if(strikes_to_lose_limb <= 0)
		return "<span class='deadsay'><B>Системы управления [anonymous ? "его" : victim.ru_ego()] [limb.ru_name_v] полностью отключены.</B></span>"

	var/list/condition = list("[anonymous ? "Его" : victim.ru_ego(TRUE)] [limb.ru_name] [examine_desc]")

	if(limb.current_gauze)
		condition += " (временно заизолирована [limb.current_gauze.name])"

	// Визуальные признаки по уровню риска КЗ
	switch(short_circuit_risk)
		if(0 to WOUND_INFECTION_MODERATE)
			condition += ", <span class='notice'>с тусклыми следами нагара на контактах</span>"
		if(WOUND_INFECTION_MODERATE to WOUND_INFECTION_SEVERE)
			condition += ", <span class='warning'>с лёгким искрением оголённых контактов</span>"
		if(WOUND_INFECTION_SEVERE to WOUND_INFECTION_CRITICAL)
			condition += ", <span class='danger'>с видимыми повреждёнными проводами и нестабильным сигналом</span>"
		if(WOUND_INFECTION_CRITICAL to INFINITY)
			return "<span class='deadsay'><B>[limb.ru_name] представляет собой клубок обгоревших проводов с постоянными короткими замыканиями. Требуется замена проводки!</B></span>"

	condition += "!"
	return "<B>[condition.Join()]</B>"
// BLUEMOON ADD END

/datum/wound/burn/get_scanner_description(mob/user)
	if(!synthetic_mode && strikes_to_lose_limb == 0)
		var/oopsie = "Тип: [name]\nТяжесть: [severity_text()]"
		oopsie += "<div class='ml-3'>Степень инфекции: <span class='deadsay'>Полное заражение. Конечность утрачена. Немедленно ампутируйте или аугментируйте её.</span></div>"
		return oopsie

	. = ..()
	. += "<div class='ml-3'>"

	// BLUEMOON ADD START - сканер для синтетических конечностей
	if(synthetic_mode)
		. += get_synthetic_scanner_description(user)
		return .
	// BLUEMOON ADD END

	if(infestation <= sanitization && flesh_damage <= flesh_healing)
		. += "Дальнейшее лечение не требуется: Ожоги вскоре затянутся."
	else
		switch(infestation)
			if(WOUND_INFECTION_MODERATE to WOUND_INFECTION_SEVERE)
				. += "Степень инфекции: Умеренная\n"
			if(WOUND_INFECTION_SEVERE to WOUND_INFECTION_CRITICAL)
				. += "Степень инфекции: Тяжелая\n"
			if(WOUND_INFECTION_CRITICAL to WOUND_INFECTION_SEPTIC)
				. += "Степень инфекции: <span class='deadsay'>КРИТИЧЕСКАЯ</span>\n"
			if(WOUND_INFECTION_SEPTIC to INFINITY)
				. += "Степень инфекции: <span class='deadsay'>НЕМИНУЕМАЯ ПОТЕРЯ</span>\n"
		if(infestation > sanitization)
			. += "Удаление некротических тканей, антибиотики/антисептик, регенеративная сетка помогут избавиться от инфекции. Ультрафиолетовые пенлайты парамедиков также могут быть полезны.\n"

		if(flesh_damage > 0)
			. += "Обнаружены повреждения плоти: Нанесите мазь или регенеративную сетку для восстановления.\n"
	. += "</div>"

/datum/wound/burn/proc/get_synthetic_scanner_description(mob/user)
	. = "<b>Диагностика синтетической конечности</b>\n"
	if(nanogel_active)
		. += span_notice("Наногель восстанавливает внутренние цепи. Осталось примерно [ceil(internal_damage * SSMOBS_DT)] сек. Повторное нанесение не требуется.")
		if(limb.burn_dam > 0)
			. += "\nОставшиеся ожоги можно устранить мотком кабеля."
		return . + "</div>"
	if(strikes_to_lose_limb <= 0)
		. += span_danger("Цепи отключены. Ремонт возможен.") + "\n"
	. += "Повреждение внутренних цепей — [internal_damage] ед. Риск короткого замыкания — [round(short_circuit_risk, 0.1)] ед.\n"
	if(exposed_wiring > 0)
		. += "Для замены внешней проводки потребуется [ceil(exposed_wiring / WIRING_PER_CABLE)] ед. кабеля."
	else if(limb.threshhold_burn_passed && limb.burn_dam > limb.threshhold_passed_mindamage)
		. += "Внешняя проводка заменена. Продолжайте устранять ожоги кабелем до нанесения наногеля."
	else
		. += "Внешняя проводка восстановлена. Нанесите одну дозу наногеля."
	. += "</div>"

/*
	new burn common procs
*/

/// if someone is using ointment on our burns
/datum/wound/burn/proc/ointment(obj/item/stack/medical/ointment/I, mob/user)
	// BLUEMOON ADD START - мази не работают на синтетических конечностях
	if(synthetic_mode)
		to_chat(user, "<span class='warning'>[I.name] неэффективна для ремонта электронных компонентов!</span>")
		return
	// BLUEMOON ADD END
	user.visible_message("<span class='notice'>[user] начинает применять [I] на конечности [victim]...</span>", "<span class='notice'>Вы начинаете применять [I] на [user == victim ? "вашей конечности" : "конечности персонажа [victim]"]...</span>")
	if(!do_after(user, (user == victim ? I.self_delay : I.other_delay), extra_checks = CALLBACK(src, PROC_REF(still_exists))))
		return

	limb.heal_damage(I.heal_brute, I.heal_burn)
	user.visible_message("<span class='green'>[user] применяет [I] на [victim].</span>", "<span class='green'>Вы применяете [I] на [user == victim ? "вашей конечности" : "конечности персонажа [victim]"].</span>")
	I.use(1)
	sanitization += I.sanitization
	flesh_healing += I.flesh_regeneration

	if((infestation <= 0 || sanitization >= infestation) && (flesh_damage <= 0 || flesh_healing > flesh_damage))
		to_chat(user, "<span class='notice'>Вы сделали всё, что можно было сделать с помощью с[I], теперь подождите, пока плоть на конечности персонажа [victim] восстановится.</span>")
	else
		try_treating(I, user)

/// if someone is using mesh on our burns
/datum/wound/burn/proc/mesh(obj/item/stack/medical/mesh/I, mob/user)
	// BLUEMOON ADD START
	if(synthetic_mode)
		to_chat(user, "<span class='warning'>Регенеративная сетка бесполезна для электронных повреждений!</span>")
		return
	// BLUEMOON ADD END

	user.visible_message("<span class='notice'>[user] пытается перевязать конечность - [limb.ru_name] - персонажа [victim] с помощью [I]...</span>", "<span class='notice'>Вы пытаетесь перевязать [user == victim ? "вашу [limb.ru_name]" : "конечность персонажа [victim]"] с помощью [I]...</span>")
	if(!do_after(user, (user == victim ? I.self_delay : I.other_delay), target=victim, extra_checks = CALLBACK(src, PROC_REF(still_exists))))
		return

	limb.heal_damage(I.heal_brute, I.heal_burn)
	user.visible_message("<span class='green'>[user] применяет [I] на [victim].</span>", "<span class='green'>Вы применяете [I] на [user == victim ? "вашу конечность." : "конечность персонажа [victim]"]</span>")
	I.use(1)
	sanitization += I.sanitization
	flesh_healing += I.flesh_regeneration

	if(sanitization >= infestation && flesh_healing > flesh_damage)
		to_chat(user, "<span class='notice'>Вы сделали всё, что возможно было сделать с помощью [I], теперь подождите, пока плоть на конечности персонажа [victim] восстановится.</span>")
	else
		try_treating(I, user)

/// Paramedic UV penlights
/datum/wound/burn/proc/uv(obj/item/flashlight/pen/paramedic/I, mob/user)
	// BLUEMOON ADD START
	if(synthetic_mode)
		to_chat(user, "<span class='warning'>УФ-излучение не покажет на электронные неисправности!</span>")
		return
	// BLUEMOON ADD END
	if(!COOLDOWN_FINISHED(I, uv_cooldown))
		to_chat(user, "<span class='notice'>[I] ещё перезаряжается!</span>")
		return
	if(infestation <= 0 || infestation < sanitization)
		to_chat(user, "<span class='notice'>На конечности персонажа [victim] нет инфекции!</span>")
		return

	user.visible_message("<span class='notice'>[user] просвечивает ожоги персонажа [victim] с помощью [I].</span>", "<span class='notice'>Вы подсвечиваете ожоги [user == victim ? "на вашей конечности" : "конечности персонажа [victim]"] с помощью [I].</span>", vision_distance=COMBAT_MESSAGE_RANGE)
	sanitization += I.uv_power
	COOLDOWN_START(I, uv_cooldown, I.uv_cooldown_length)

// BLUEMOON ADD START - процедуры лечения для синтетических конечностей (ПРОВОДКА + НАНОГЕЛЬ)

// После замены проводки моток должен попадать в обычный ремонт ожогов, в том числе пока работает гель.
/datum/wound/burn/try_treating(obj/item/I, mob/user)
	if(synthetic_mode && exposed_wiring <= 0 && limb?.burn_dam > 0 && istype(I, /obj/item/stack/cable_coil))
		return FALSE
	return ..()

/datum/wound/burn/proc/can_finish_repair(mob/living/carbon/patient, obj/item/tool, mob/user)
	if(QDELETED(src) || QDELETED(patient) || QDELETED(limb) || QDELETED(tool) || QDELETED(user))
		return FALSE
	if(victim != patient || limb.owner != patient || patient.get_bodypart(user.zone_selected) != limb || !limb.is_robotic_limb())
		return FALSE
	return !nanogel_active && user.get_active_held_item() == tool && check_armor_for_treatment(tool, user)

/// Замена/восстановление проводки
/datum/wound/burn/proc/replace_wiring(obj/item/stack/cable_coil/I, mob/user)
	if(exposed_wiring <= 0)
		to_chat(user, span_notice("Внешняя проводка восстановлена. Теперь нанесите наногель."))
		return
	var/mob/living/carbon/patient = victim
	var/self_penalty_mult = (user == victim ? 1.3 : 1)
	user.visible_message("<span class='notice'>[user] аккуратно заменяет повреждённые провода на [limb.ru_name_v] персонажа [victim]...</span>",
						"<span class='notice'>Вы заменяете повреждённые провода на [user == victim ? "своей конечности" : "конечности персонажа [victim]"]...</span>")
	if(!do_after(user, base_treat_time * self_penalty_mult, target=victim, extra_checks = CALLBACK(src, PROC_REF(still_exists))))
		return
	if(!can_finish_repair(patient, I, user) || exposed_wiring <= 0)
		return
	var/cable_used = min(I.get_amount(), ceil(exposed_wiring / WIRING_PER_CABLE))
	if(cable_used <= 0 || !I.use(cable_used))
		return
	exposed_wiring = max(0, exposed_wiring - cable_used * WIRING_PER_CABLE)
	limb.repair_burn_with_cable(cable_used)
	if(exposed_wiring > 0)
		to_chat(user, span_notice("Часть проводки заменена. Нужно ещё [ceil(exposed_wiring / WIRING_PER_CABLE)] ед. кабеля."))
		return
	short_circuit_risk = 0
	user.visible_message(span_notice("[user] завершает замену проводки у [victim] ([limb.ru_name])."), span_notice("Внешняя проводка заменена."))
	if(limb.threshhold_burn_passed && limb.burn_dam > limb.threshhold_passed_mindamage)
		to_chat(user, span_notice("Продолжайте ремонт ожогов мотком кабеля, затем нанесите наногель."))
	else
		to_chat(user, span_notice("Нанесите одну дозу наногеля для восстановления внутренних цепей."))

/// Очистка контактов кислотой
/datum/wound/burn/proc/clean_contacts_acid(obj/item/I, mob/user)
	if(short_circuit_risk <= 1 && sanitization >= short_circuit_risk)
		to_chat(user, "<span class='notice'>Контакты на [limb.ru_name_v] уже чистые!</span>")
		return
	var/has_acid = (victim.reagents && victim.reagents.has_reagent(/datum/reagent/toxin/acid)) || (I.reagents && I.reagents.has_reagent(/datum/reagent/toxin/acid))
	if(!has_acid)
		to_chat(user, "<span class='warning'>Требуется кислота для очистки контактов!</span>")
		return
	user.visible_message("<span class='notice'>[user] обрабатывает контакты на [limb.ru_name_v] кислотой...</span>")
	if(!do_after(user, 40, target=victim, extra_checks = CALLBACK(src, PROC_REF(still_exists))))
		return
	if(short_circuit_risk <= 1)
		to_chat(user, "<span class='notice'>Контакты уже очищены!</span>")
		return
	if(prob(10))
		exposed_wiring = min(exposed_wiring + 1, exposed_wiring + 2)
		user.visible_message("<span class='warning'>Кислота повредила изоляцию!</span>")
	else
		sanitization += 1.2
		short_circuit_risk = max(0, short_circuit_risk - 0.5)
	user.visible_message("<span class='green'>[user] завершает обработку кислотой.</span>")

/// Очистка контактов мультитулом
/datum/wound/burn/proc/clean_contacts(obj/item/multitool/I, mob/user)
	if(short_circuit_risk <= 1 && sanitization >= short_circuit_risk)
		to_chat(user, "<span class='notice'>Контакты на [limb.ru_name_v] уже чистые!</span>")
		return
	user.visible_message("<span class='notice'>[user] очищает контакты на [limb.ru_name_v] персонажа [victim]...</span>")
	if(!do_after(user, 30, target=victim, extra_checks = CALLBACK(src, PROC_REF(still_exists))))
		return
	if(short_circuit_risk <= 1)
		to_chat(user, "<span class='notice'>Контакты уже очищены!</span>")
		return
	sanitization += 0.6
	short_circuit_risk = max(0, short_circuit_risk - 0.3)
	user.visible_message("<span class='green'>[user] завершает очистку контактов.</span>")

/// Экстренное "запаивание" сваркой
/datum/wound/burn/proc/emergency_weld(obj/item/weldingtool/I, mob/user)
	if(flesh_damage <= 0 && exposed_wiring <= 0)
		to_chat(user, "<span class='notice'>На [limb.ru_name_v] нет критических повреждений для сварки!</span>")
		return
	if(I.get_fuel() < 8)
		user.visible_message("<span class='danger'>В сварке не хватает топлива!</span>")
		return
	var/self_penalty_mult = (user == victim ? 1.8 : 1)
	user.visible_message("<span class='danger'>[user] экстренно запаивает повреждённые цепи на [limb.ru_name_v] персонажа [victim]...</span>")
	if(!do_after(user, base_treat_time * 1.5 * self_penalty_mult, target=victim, extra_checks = CALLBACK(src, PROC_REF(still_exists))))
		return
	if(flesh_damage <= 0)
		to_chat(user, "<span class='notice'>Повреждения уже устранены!</span>")
		return
	if(!I.use(8))
		user.visible_message("<span class='danger'>В сварке не хватило топлива для экстренного запаивания!</span>")
		return
	user.visible_message("<span class='warning'>[user] завершает экстренный ремонт.</span>")
	flesh_damage = max(0, flesh_damage - 3)
	exposed_wiring = max(0, exposed_wiring - 1)
	short_circuit_risk = max(0, short_circuit_risk - 0.2)
	if(prob(15))
		short_circuit_risk += 0.5
		victim.visible_message("<span class='warning'>При пайке задета соседняя цепь на [limb.ru_name_v]!</span>")

/datum/wound/burn/proc/ready_for_nanogel(mob/user)
	if(exposed_wiring > 0)
		to_chat(user, span_warning("Сначала замените внешнюю проводку. Нужно [ceil(exposed_wiring / WIRING_PER_CABLE)] ед. кабеля."))
		return FALSE
	if(limb.threshhold_burn_passed && limb.burn_dam > limb.threshhold_passed_mindamage)
		to_chat(user, span_warning("Сначала устраните внешние ожоги мотком кабеля."))
		return FALSE
	return !nanogel_active

/// Наногель для внутренних повреждений (одноразовое применение + HoT)
/datum/wound/burn/proc/nanogel_treatment(obj/item/stack/medical/nanogel/I, mob/user)
	if(!ready_for_nanogel(user))
		return
	var/mob/living/carbon/patient = victim
	var/self_penalty_mult = (user == victim ? 1.2 : 1)
	user.visible_message(span_notice("[user] наносит наногель на повреждённые цепи у [victim] ([limb.ru_name])..."), span_notice("Вы наносите наногель на повреждённые цепи..."))
	if(!do_after(user, base_treat_time * self_penalty_mult, target = patient, extra_checks = CALLBACK(src, PROC_REF(still_exists))))
		return
	if(!can_finish_repair(patient, I, user) || !ready_for_nanogel(user) || !I.use(1))
		return
	nanogel_active = TRUE
	treatable_by -= /obj/item/stack/medical/nanogel
	short_circuit_risk = 0
	limb.threshhold_burn_passed = FALSE
	if(limb.burn_dam > 0)
		to_chat(user, span_notice("Оставшиеся ожоги можно устранить мотком кабеля, пока работает наногель."))
	treat_text = "Дождитесь завершения работы наногеля."
	user.visible_message(span_notice("Наногель восстанавливает внутренние цепи у [victim] ([limb.ru_name])."), span_notice("Наногель начал восстанавливать цепи. Дождитесь завершения ремонта."))

/datum/wound/burn/treat(obj/item/I, mob/user)
	if(!check_armor_for_treatment(I, user))
		return

	// BLUEMOON ADD START - лечение синтетических конечностей
	if(synthetic_mode)
		return treat_synthetic(I, user)
	// BLUEMOON ADD END

	if(istype(I, /obj/item/stack/medical/ointment))
		ointment(I, user)
	else if(istype(I, /obj/item/stack/medical/mesh))
		mesh(I, user)
	else if(istype(I, /obj/item/flashlight/pen/paramedic))
		uv(I, user)

// BLUEMOON ADD START - обработка лечения для синтетических конечностей (ПРОВОДКА + НАНОГЕЛЬ)
/datum/wound/burn/proc/treat_synthetic(obj/item/I, mob/user)
	if(nanogel_active)
		to_chat(user, span_notice("Наногель уже восстанавливает проводку. Дождитесь завершения ремонта."))
		return

	// Основной метод: кабели для внешней проводки
	if(istype(I, /obj/item/stack/cable_coil))
		replace_wiring(I, user)
	// Вспомогательные методы:
	else if(istype(I, /obj/item/multitool) || istype(I, /obj/item/screwdriver))
		clean_contacts(I, user)
	// Кислота для очистки контактов (более эффективно)
	else if(I.reagents && I.reagents.has_reagent(/datum/reagent/toxin/acid))
		clean_contacts_acid(I, user)
	else if(I.tool_behaviour == TOOL_WELDER || istype(I, /obj/item/weldingtool))
		emergency_weld(I, user)
	// Наногель для финальной обработки
	else if(istype(I, /obj/item/stack/medical/nanogel))
		nanogel_treatment(I, user)
	else
		to_chat(user, "<span class='warning'>[I] не подходит для ремонта повреждённой проводки!</span>")
// BLUEMOON ADD END

/datum/wound/burn/on_stasis()
	. = ..()
	// BLUEMOON ADD START - синтетические конечности не восстанавливаются в стазисе без ремонта
	if(synthetic_mode)
		return
	// BLUEMOON ADD END
	if(flesh_healing > 0)
		flesh_damage = max(0, flesh_damage - 0.2)
	if((flesh_damage <= 0) && (infestation <= 1))
		to_chat(victim, "<span class='green'>Ваша [limb.ru_name] была очищена от ожогов!</span>")
		qdel(src)
		return
	if(sanitization > 0)
		infestation = max(0, infestation - WOUND_BURN_SANITIZATION_RATE * 0.2)

/datum/wound/burn/on_synthflesh(amount)
	// BLUEMOON ADD START
	if(synthetic_mode)
		return
	// BLUEMOON ADD END
	flesh_healing += amount * 0.5 // 20u patch will heal 10 flesh standard

// we don't even care about first degree burns, straight to second
/datum/wound/burn/moderate
	name = "Second Degree Burns"
	ru_name = "Ожоги второй степени"
	ru_name_r = "ожогов второй степени"
	desc = "Пациент получил легкие ожоги, что привело к ослаблению целостности конечности и ощущению жжения."
	treat_text = "Нанести мазь или регенерирующую сетку на поврежденную область."
	examine_desc = "сильно обгорела и покрылась волдырями"
	occur_text = "шипит от образующихся красных ожоговых пятен"
	severity = WOUND_SEVERITY_MODERATE
	damage_mulitplier_penalty = 1.1
	threshold_minimum = 40
	threshold_penalty = 8 // burns cause significant decrease in limb integrity compared to other wounds
	status_effect_type = /datum/status_effect/wound/burn/moderate
	flesh_damage = 5
	scar_keyword = "burnmoderate"

// BLUEMOON ADD START
/datum/wound/burn/moderate/apply_wound(obj/item/bodypart/L, silent, datum/wound/old_wound, smited)
	if(istype(L) && L.is_robotic_limb())
		ru_name = "Повреждение изоляции проводки"
		ru_name_r = "повреждения изоляции проводки"
		desc = "Изоляция проводов частично оплавлена, видны оголённые контакты. Риск лёгкого искрения."
		treat_text = WIRING_TREATMENT
		examine_desc = "оплавлена, видны оголённые провода с лёгким искрением"
		occur_text = "шипит от перегрева, изоляция плавится, пробегает слабая искра"
		infestation_rate = 0.02
		flesh_damage = 4
		exposed_wiring = 3
		short_circuit_risk = 1
		internal_damage = 2
		wound_flags = FLESH_WOUND
		treatable_by = list(/obj/item/stack/cable_coil, /obj/item/multitool, /obj/item/stack/medical/nanogel)
		treatable_tool = TOOL_WELDER
		synthetic_mode = TRUE
	return ..()
// BLUEMOON ADD END

/datum/wound/burn/severe
	name = "Third Degree Burns"
	ru_name = "Ожоги третьей степени"
	ru_name_r = "ожогов третьей степени"
	desc = "Пациент страдает от серьезных ожогов, ведущих к отмиранию тканей и ухудшению моторики."
	treat_text = "Немедленная дезинфекция и удаление некротической кожи с последующими обработкой мазью и перевязкой."
	examine_desc = "выглядит обугленной, с красными вкраплениями"
	occur_text = "быстро обугливается, обнажая потрескавшуюся кожу и плоть"
	severity = WOUND_SEVERITY_SEVERE
	damage_mulitplier_penalty = 1.2
	threshold_minimum = 75
	threshold_penalty = 10
	status_effect_type = /datum/status_effect/wound/burn/severe
	treatable_by = list(/obj/item/flashlight/pen/paramedic, /obj/item/stack/medical/ointment, /obj/item/stack/medical/mesh)
	infestation_rate = 0.05 // appx 13 minutes to reach sepsis without any treatment
	flesh_damage = 12.5
	scar_keyword = "burnsevere"

// BLUEMOON ADD START
/datum/wound/burn/severe/apply_wound(obj/item/bodypart/L, silent, datum/wound/old_wound, smited)
	if(istype(L) && L.is_robotic_limb())
		ru_name = "Критическое повреждение проводки"
		ru_name_r = "критического повреждения проводки"
		desc = "Множество проводов оголено и повреждено. Частые короткие замыкания, нестабильная работа сервоприводов."
		treat_text = WIRING_TREATMENT
		examine_desc = "обуглена, из трещин видны искрящие пучки проводов"
		occur_text = "вспыхивает короткими замыканиями, разбрызгивая расплавленную изоляцию"
		infestation_rate = 0.04
		flesh_damage = 10
		exposed_wiring = 7
		short_circuit_risk = 3
		internal_damage = 5
		wound_flags = FLESH_WOUND
		treatable_by = list(/obj/item/stack/cable_coil, /obj/item/multitool, /obj/item/weldingtool, /obj/item/stack/medical/nanogel)
		treatable_tool = TOOL_WELDER
		synthetic_mode = TRUE
	return ..()
// BLUEMOON ADD END

/datum/wound/burn/critical
	name = "Catastrophic Burns"
	ru_name = "Ожоги четвертой степени"
	ru_name_r = "ожогов четвертой степени"
	desc = "Наблюдается практически полная потеря тканей и значительное обгорание костей и мышц пациента. Конечность может стать нефункциональной целиком."
	treat_text = "Немедленное хирургическое вмешательство. Удаление некроза, нанесение препаратов для восстановления тканей. Перевязывание конечности."
	examine_desc = "представляет собой месиво из костей, расплавленного жира и обугленных тканей"
	occur_text = "испаряется, пока плоть, кости и жир сплавляются в одну жуткую массу"
	severity = WOUND_SEVERITY_CRITICAL
	damage_mulitplier_penalty = 1.5
	sound_effect = 'sound/effects/wounds/sizzle2.ogg'
	threshold_minimum = 130
	threshold_penalty = 15
	status_effect_type = /datum/status_effect/wound/burn/critical
	treatable_by = list(/obj/item/flashlight/pen/paramedic, /obj/item/stack/medical/ointment, /obj/item/stack/medical/mesh)
	infestation_rate = 0.15 // appx 4.33 minutes to reach sepsis without any treatment
	flesh_damage = 20
	scar_keyword = "burncritical"

// BLUEMOON ADD START
/datum/wound/burn/critical/apply_wound(obj/item/bodypart/L, silent, datum/wound/old_wound, smited)
	if(istype(L) && L.is_robotic_limb())
		ru_name = "Полный отказ проводки"
		ru_name_r = "полного отказа проводки"
		desc = "Проводка полностью выгорела. Постоянные короткие замыкания, конечность практически неработоспособна."
		treat_text = WIRING_TREATMENT
		examine_desc = "представляет собой обгоревший клубок проводов с постоянными вспышками КЗ"
		occur_text = "взрывается каскадом коротких замыканий, разбрасывая искры и расплавленный пластик"
		infestation_rate = 0.08
		flesh_damage = 18
		exposed_wiring = 12
		short_circuit_risk = 6
		internal_damage = 10
		wound_flags = (FLESH_WOUND | MANGLES_FLESH)
		treatable_by = list(/obj/item/stack/cable_coil, /obj/item/multitool, /obj/item/weldingtool, /obj/item/stack/medical/nanogel)
		treatable_tool = TOOL_WELDER
		synthetic_mode = TRUE
	return ..()
// BLUEMOON ADD END

#undef WIRING_TREATMENT
#undef WIRING_PER_CABLE
