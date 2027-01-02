#define LIVER_DEFAULT_HEALTH 100 //amount of damage required for liver failure
#define LIVER_DEFAULT_TOX_TOLERANCE 3 //amount of toxins the liver can filter out
#define LIVER_DEFAULT_TOX_LETHALITY 0.01 //lower values lower how harmful toxins are to the liver
#define LIVER_FAILURE_TOX_DAMAGE 4
#define LIVER_FAILURE_PAIN_CHANCE 15
#define CHEMICAL_PROCESSOR_DISGUST_RECOVERY 0.5

/obj/item/organ/liver
	name = "liver"
	ru_name = "печень"
	ru_name_capital = "Печень"
	icon_state = "liver"
	w_class = WEIGHT_CLASS_NORMAL
	zone = BODY_ZONE_CHEST
	slot = ORGAN_SLOT_LIVER
	allows_surgical_dressing = TRUE
	nanite_overflow_stage = NANITE_OVERFLOW_REPLICATION
	desc = "Pairing suggestion: chianti and fava beans."

	maxHealth = STANDARD_ORGAN_THRESHOLD
	healing_factor = STANDARD_ORGAN_HEALING
	decay_factor = STANDARD_ORGAN_DECAY

	high_threshold_passed = "<span class='warning'>You feel a stange ache in your abdomen, almost like a stitch. This pain is encumbering your movements.</span>"
	high_threshold_cleared = "<span class='notice'>The stitching ache in your abdomen passes away, unencumbering your movements.</span>"
	now_fixed = "<span class='notice'>The stabbing pain in your abdomen slowly calms down into a more tolerable ache.</span>"
	life_functions = list(COMSIG_CARBON_LIVER_FAILURE = PROC_REF(process_failure))
	life_function_priority = LIFE_PRIORITY_FALLBACK
	absence_stage = COMSIG_CARBON_LIVER_FAILURE
	absence_handler = /obj/item/organ/liver/proc/process_failure

	var/alcohol_tolerance = ALCOHOL_RATE//affects how much damage the liver takes from alcohol
	var/toxTolerance = LIVER_DEFAULT_TOX_TOLERANCE//maximum amount of toxins the liver can just shrug off
	var/toxLethality = LIVER_DEFAULT_TOX_LETHALITY//affects how much damage toxins do to the liver
	var/filterToxins = TRUE //whether to filter toxins
	var/filterToxinsAmount = 1
	var/cachedmoveCalc = 1
	var/operated = FALSE	//whether we can still have our damages fixed through surgery
	food_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/iron = 5)

/datum/body_modification/organ_liver
	item_type = /obj/item/organ/liver
	placement_zones = ORGAN_PLACEMENT_TORSO
	group = list(
		"base" = /obj/item/organ/liver,
		"label" = "Печень",
		"options" = list(list(
			"id" = "organic",
			"label" = "Обычная",
			"cost" = 0,
		)),
	)
	organ_policy = list(
		"base" = /obj/item/organ/liver,
		"modifications" = list(/datum/organ_modification/filtration, /datum/organ_modification/regenerative),
		"replacements" = list(/obj/item/organ/liver),
	)

// Отказ обрабатывается в прежней поздней стадии, независимо от каденса обычного on_life.
/obj/item/organ/liver/can_perform_life_function(mob/living/carbon/body, function_signal, datum/subject)
	if(function_signal == COMSIG_CARBON_LIVER_FAILURE)
		return (organ_flags & ORGAN_FAILING) && ORGAN_INSTALLED_IN(src, body) && (!body.dna?.species || body.dna.species.resolve_organ_type(ORGAN_SLOT_LIVER))
	return ..()

/obj/item/organ/liver/proc/process_failure(mob/living/carbon/body, seconds, times_fired, function_signal, datum/biological_tick/tick)
	if(tick?.body != body || !tick.valid_organ_context(src, ORGAN_SLOT_LIVER) || (tick.processed & ORGAN_TICK_METABOLIZED) || (src && !(organ_flags & ORGAN_FAILING)))
		return
	if(body.reagents)
		body.reagents.end_metabolization(body, keep_liverless = TRUE)
		if(!tick.valid_organ_context(src, ORGAN_SLOT_LIVER))
			return
		body.reagents?.metabolize(body, seconds, times_fired, can_overdose = FALSE, liverless = TRUE)
		if(!tick.valid_organ_context(src, ORGAN_SLOT_LIVER))
			return
	if(HAS_TRAIT(body, TRAIT_STABLELIVER))
		return
	body.adjustToxLoss(LIVER_FAILURE_TOX_DAMAGE, TRUE, TRUE)
	if(tick.valid_organ_context(src, ORGAN_SLOT_LIVER) && prob(LIVER_FAILURE_PAIN_CHANCE))
		to_chat(body, span_danger("Вы чувствуете колющую боль в животе!"))

/obj/item/organ/liver/on_life(seconds, times_fired, processed = NONE)
	. = ..()
	if(!. || !owner || (processed & ORGAN_TICK_METABOLIZED))
		return FALSE

	if(filterToxins && !HAS_TRAIT(owner, TRAIT_TOXINLOVER))
		//handle liver toxin filtration
		for(var/datum/reagent/toxin/T in owner.reagents.reagent_list)
			var/thisamount = owner.reagents.get_reagent_amount(T.type)
			if (thisamount && thisamount <= toxTolerance)
				owner.reagents.remove_reagent(T.type, filterToxinsAmount)
			else
				damage += (thisamount*toxLethality)

	//metabolize reagents
	owner.reagents.metabolize(owner, seconds, times_fired, can_overdose=TRUE)

	if(damage > 10 && prob(damage/3))//the higher the damage the higher the probability
		to_chat(owner, "<span class='warning'>You feel a dull pain in your abdomen.</span>")

/obj/item/organ/liver/applyOrganDamage(d, maximum = maxHealth)
	. = ..()
	if(!. || QDELETED(owner))
		return
	if(damage >= high_threshold)
		var/move_calc = 1+((round(damage) - high_threshold)/(high_threshold/3))
		owner.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/liver_cirrhosis, multiplicative_slowdown = move_calc)
		sizeMoveMod(move_calc, owner)
	else
		owner.remove_movespeed_modifier(/datum/movespeed_modifier/liver_cirrhosis)
		sizeMoveMod(1, owner)

/obj/item/organ/liver/Insert(mob/living/carbon/M, special = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(. && damage >= high_threshold)
		var/move_calc = 1+((round(damage) - high_threshold)/(high_threshold/3))
		M.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/liver_cirrhosis, multiplicative_slowdown = move_calc)
		sizeMoveMod(move_calc, owner)

/obj/item/organ/liver/Remove(special = FALSE)
	if(!QDELETED(owner))
		for(var/datum/disease/parasite/infection in owner.diseases)
			infection.cure(FALSE)
		owner.remove_movespeed_modifier(/datum/movespeed_modifier/liver_cirrhosis)
		sizeMoveMod(1, owner)
	return ..()

/obj/item/organ/liver/proc/sizeMoveMod(value, mob/living/carbon/C)
	if(cachedmoveCalc == value)
		return
	C.action_cooldown_mod /= cachedmoveCalc
	C.action_cooldown_mod *= value
	cachedmoveCalc = value

/obj/item/organ/liver/slime
	name = "endoplasmic reticulum"
	ru_name = "эндоплазматический ретикулум"
	ru_name_capital = "Эндоплазматический ретикулум"
	icon_state = "liver-s"
	desc = "Органоид слайма, перерабатывающий плазму и крайне чувствительный к воде."
	zone = BODY_ZONE_CHEST
	organ_flags = ORGAN_UNREMOVABLE

/datum/body_modification/organ_liver_slime
	item_type = /obj/item/organ/liver/slime
	organ_policy = list(
		"base" = /obj/item/organ/liver/slime,
		"modifications" = list(/datum/organ_modification/reinforced, /datum/organ_modification/regenerative),
	)

/obj/item/organ/liver/slime/on_life(seconds, times_fired, processed = NONE)
	. = ..()
	if(!. || !owner || !ishuman(owner))
		return
	var/mob/living/carbon/human/H = owner
	var/plasma_amount = H.reagents.get_reagent_amount(/datum/reagent/toxin/plasma)
	if(plasma_amount > 0)
		if(H.all_wounds)
			for(var/datum/wound/iter_wound as anything in H.all_wounds)
				iter_wound.on_xadone(4 * REM * seconds)
		H.reagents.remove_reagent(/datum/reagent/toxin/plasma, min(plasma_amount * 0.22, 10))
		if(H.blood_volume > BLOOD_VOLUME_SLIME_SPLIT)
			var/static/list/organs_we_mend = list(ORGAN_SLOT_BRAIN, ORGAN_SLOT_LUNGS, ORGAN_SLOT_LIVER, ORGAN_SLOT_STOMACH, ORGAN_SLOT_EYES, ORGAN_SLOT_EARS)
			H.adjustOrganLoss(pick(organs_we_mend), -2 * seconds)
		if(prob(min(100, 5 * seconds)))
			to_chat(H, span_purple("Ваше тело утоляет жажду плазмы: внутренняя и внешняя мембраны восстанавливаются."))
	var/water_amount = H.reagents.get_reagent_amount(/datum/reagent/water)
	if(water_amount > 0 && !HAS_TRAIT(H, TRAIT_SLIME_HYDROPHOBIA))
		H.blood_volume = max(0, H.blood_volume - 3 * seconds)
		H.reagents.remove_reagent(/datum/reagent/water, min(water_amount * 0.22, 10))
		if(prob(min(100, 1 * seconds)))
			to_chat(H, span_warning("Вода начинает ослаблять и разжижать ваши внутренности!"))

/obj/item/organ/liver/fly
	name = "insectoid liver"
	icon_state = "liver-x" //xenomorph liver? It's just a black liver so it fits.
	desc = "A mutant liver designed to handle the unique diet of a flyperson."
	alcohol_tolerance = 0.007 //flies eat vomit, so a lower alcohol tolerance is perfect!

/datum/body_modification/organ_liver_fly
	item_type = /obj/item/organ/liver/fly
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/liver/fly,
		"modifications" = list(/datum/organ_modification/filtration, /datum/organ_modification/reinforced),
	)

/obj/item/organ/liver/plasmaman
	name = "reagent processing crystal"
	icon_state = "liver-p"
	desc = "A large crystal that is somehow capable of metabolizing chemicals, these are found in plasmamen."
	ru_name = "реагентный кристалл"

/datum/body_modification/organ_liver_plasmaman
	item_type = /obj/item/organ/liver/plasmaman
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/liver/plasmaman,
		"modifications" = list(/datum/organ_modification/filtration, /datum/organ_modification/reinforced),
	)

/obj/item/organ/liver/ipc
	name = "reagent processing liver"
	icon_state = "liver-c"
	organ_flags = ORGAN_SYNTHETIC // BLUEMOON ADD - органы синтетиков не должны гнить и должны быть подвержены ЭМИ
	ru_name = "реагентный процессор"

/datum/body_modification/organ_liver_ipc
	item_type = /obj/item/organ/liver/ipc
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/liver/ipc,
		"modifications" = list(/datum/organ_modification/filtration, /datum/organ_modification/reinforced),
	)

// BLUEMOON ADD START - шанс на перманентный выход из строя
/obj/item/organ/liver/ipc/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	if(!COOLDOWN_FINISHED(src, severe_cooldown)) //So we cant just spam emp to kill people.
		owner.adjustToxLoss(10) // Урон только для людей
		COOLDOWN_START(src, severe_cooldown, 10 SECONDS)
	if(prob(10)) //Chance of permanent effects
		organ_flags |= ORGAN_SYNTHETIC_EMP //Starts organ faliure - gonna need replacing soon.
		if(HAS_TRAIT(owner, TRAIT_ROBOTIC_ORGANISM))
			to_chat(owner, span_userdanger("Fatal failure detected in [src] - Seek for replace immediately."))
// BLUEMOON ADD END

/obj/item/organ/liver/chemical_processor
	name = "xenometabolic nexus"
	desc = "Обменный узел похитителя. Перерабатывает поступившие вещества и выводит загрязнения без отдельного пищеварительного тракта. При отказе лекарства перестают усваиваться; пища не требуется для поддержания тела."
	ru_name = "ксенометаболический узел"
	ru_name_capital = "Ксенометаболический узел"

/datum/body_modification/organ_liver_chemical_processor
	item_type = /obj/item/organ/liver/chemical_processor
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/liver/chemical_processor,
		"modifications" = list(/datum/organ_modification/filtration, /datum/organ_modification/regenerative),
	)

/obj/item/organ/liver/chemical_processor/on_life(seconds, times_fired, processed = NONE)
	var/mob/living/carbon/human/body = owner
	var/datum/species/form = body?.dna?.species
	. = ..()
	if(!. || !istype(body) || !ORGAN_INSTALLED_IN(src, body) || body.dna?.species != form || body.getorganslot(ORGAN_SLOT_STOMACH))
		return
	// У тела без пищеварительного тракта загрязнение уходит без человеческой тошноты.
	// Трансплантат рядом с желудком не ускоряет его обработку и не подавляет симптомы.
	body.adjust_disgust(-CHEMICAL_PROCESSOR_DISGUST_RECOVERY)
	body.clear_alert("disgust")
	body.clear_mood_event_if_set("disgust")

/obj/item/organ/liver/chemical_processor/synthetic
	name = "autonomous reagent processor"
	desc = "Химический процессор синтетического тела. Обеспечивает усвоение реагентов и вывод загрязнений без желудка. Не превращает пищу в энергию; при поломке или отключении ЭМИ обработка веществ прекращается."
	icon_state = "liver-c"
	status = ORGAN_ROBOTIC
	organ_flags = ORGAN_SYNTHETIC
	ru_name = "автономный химический процессор"
	ru_name_capital = "Автономный химический процессор"

/datum/body_modification/organ_liver_chemical_processor_synthetic
	item_type = /obj/item/organ/liver/chemical_processor/synthetic
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/liver/chemical_processor/synthetic,
		"modifications" = list(/datum/organ_modification/filtration, /datum/organ_modification/reinforced),
	)

/obj/item/organ/liver/chemical_processor/synthetic/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	organ_flags |= ORGAN_SYNTHETIC_EMP
	schedule_emp_recovery()

/obj/item/organ/liver/cybernetic
	name = "basic cybernetic liver"
	icon_state = "liver-c"
	desc = "A very basic device designed to mimic the functions of a human liver. Handles toxins slightly worse than an organic liver."
	organ_flags = ORGAN_SYNTHETIC
	toxTolerance = 0.3 * LIVER_DEFAULT_TOX_TOLERANCE //little less than 1u of toxin purging
	toxLethality = 1.1 * LIVER_DEFAULT_TOX_LETHALITY
	maxHealth = STANDARD_ORGAN_THRESHOLD*0.5

	var/emp_vulnerability = 1 //The value the severity of emps are divided by to determine the likelihood of permanent damage.

/datum/body_modification/organ_liver_cybernetic
	item_type = /obj/item/organ/liver/cybernetic
	placement_zones = ORGAN_PLACEMENT_TORSO
	option = list("id" = "cyber", "label" = "Кибернетическая", "cost" = 0, "path" = /obj/item/organ/liver/cybernetic)

/obj/item/organ/liver/cybernetic/tier2
	name = "cybernetic liver"
	icon_state = "liver-c-u"
	desc = "An electronic device designed to mimic the functions of a human liver. Handles toxins slightly better than an organic liver."
	maxHealth = 1.5 * STANDARD_ORGAN_THRESHOLD
	toxTolerance = 2 * LIVER_DEFAULT_TOX_TOLERANCE //6 units of toxin purging
	toxLethality = 0.8 * LIVER_DEFAULT_TOX_LETHALITY //20% less damage than a normal liver
	emp_vulnerability = 2

/datum/body_modification/organ_liver_cybernetic_tier2
	item_type = /obj/item/organ/liver/cybernetic/tier2
	placement_zones = ORGAN_PLACEMENT_TORSO
	option = list("id" = "tier2", "label" = "Кибернетическая II", "cost" = 1, "path" = /obj/item/organ/liver/cybernetic/tier2)

/obj/item/organ/liver/cybernetic/tier3
	name = "upgraded cybernetic liver"
	icon_state = "liver-c-u2"
	desc = "An upgraded version of the cybernetic liver, designed to improve further upon organic livers. It is resistant to alcohol poisoning and is very robust at filtering toxins."
	alcohol_tolerance = 0.001
	maxHealth = 2 * STANDARD_ORGAN_THRESHOLD
	toxTolerance = 5 * LIVER_DEFAULT_TOX_TOLERANCE //15 units of toxin purging
	toxLethality = 0.4 * LIVER_DEFAULT_TOX_LETHALITY //60% less damage than a normal liver
	emp_vulnerability = 3

/datum/body_modification/organ_liver_cybernetic_tier3
	item_type = /obj/item/organ/liver/cybernetic/tier3
	placement_zones = ORGAN_PLACEMENT_TORSO
	option = list("id" = "tier3", "label" = "Кибернетическая III", "cost" = 2, "path" = /obj/item/organ/liver/cybernetic/tier3)

/obj/item/organ/liver/cybernetic/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	// У базовой модели риск малого взрыва растёт с силой ЭМИ: 50% при severity 100.
	try_basic_cybernetic_detonation(severity * 0.5)
	if(!COOLDOWN_FINISHED(src, severe_cooldown)) //So we cant just spam emp to kill people.
		owner.adjustToxLoss(10)
		COOLDOWN_START(src, severe_cooldown, 10 SECONDS)
	if(prob(severity/emp_vulnerability)) //Chance of permanent effects
		organ_flags |= ORGAN_SYNTHETIC_EMP //Starts organ faliure - gonna need replacing soon.

/obj/item/organ/liver/scan_damage(datum/medical_scan/scan)
	if(organ_flags & ORGAN_FAILING)
		return span_alert("Метаболизм большинства препаратов прекращён. Риск интоксикации.")
	if(damage >= high_threshold)
		return span_alert("Метаболизм сохранён. Поражение печени ограничивает подвижность.")
	if(damage && scan.advanced)
		return span_info("Метаболизм препаратов сохранён.")
	return ..()

/obj/item/organ/liver/lizard
	name = "reptilian liver"
	desc = "Орган переработки реагентов рептилии."
	ru_name = "печень рептилии"

/datum/body_modification/organ_liver_lizard
	item_type = /obj/item/organ/liver/lizard
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/liver/lizard,
		"modifications" = list(/datum/organ_modification/filtration, /datum/organ_modification/reinforced),
		"replacements" = list(/obj/item/organ/liver),
	)

/obj/item/organ/liver/insect
	name = "hemolymph filter"
	desc = "Орган переработки реагентов и фильтрации гемолимфы. Не устраняет видовую чувствительность к инсектицидам."
	ru_name = "фильтр гемолимфы"

/datum/body_modification/organ_liver_insect
	item_type = /obj/item/organ/liver/insect
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/liver/insect,
		"modifications" = list(/datum/organ_modification/filtration, /datum/organ_modification/reinforced),
		"replacements" = list(/obj/item/organ/liver),
	)

/obj/item/organ/liver/shrimp
	name = "hepatopancreas"
	desc = "Пищеварительная железа креветки, перерабатывающая реагенты и очищающая гемолимфу."
	ru_name = "гепатопанкреас"

/datum/body_modification/organ_liver_shrimp
	item_type = /obj/item/organ/liver/shrimp
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/liver/shrimp,
		"modifications" = list(/datum/organ_modification/filtration, /datum/organ_modification/reinforced),
		"replacements" = list(/obj/item/organ/liver),
	)

/obj/item/organ/liver/pod
	name = "nutrient filter"
	desc = "Живая растительная ткань, перерабатывающая растворённые вещества."
	ru_name = "питательный фильтр"

/datum/body_modification/organ_liver_pod
	item_type = /obj/item/organ/liver/pod
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/liver/pod,
		"modifications" = list(/datum/organ_modification/filtration, /datum/organ_modification/regenerative),
		"replacements" = list(/obj/item/organ/liver),
	)

/obj/item/organ/liver/mushroom
	name = "fungal enzyme sac"
	desc = "Ферментная ткань гриба. Не обеспечивает фотосинтез."
	ru_name = "грибной ферментный мешок"

/datum/body_modification/organ_liver_mushroom
	item_type = /obj/item/organ/liver/mushroom
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/liver/mushroom,
		"modifications" = list(/datum/organ_modification/filtration, /datum/organ_modification/regenerative),
		"replacements" = list(/obj/item/organ/liver),
	)

/obj/item/organ/liver/ethereal
	name = "electrolyte processor"
	desc = "Биологический орган эфириала, перерабатывающий реагенты."
	ru_name = "электролитический процессор"

/datum/body_modification/organ_liver_ethereal
	item_type = /obj/item/organ/liver/ethereal
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/liver/ethereal,
		"modifications" = list(/datum/organ_modification/filtration, /datum/organ_modification/reinforced),
		"replacements" = list(/obj/item/organ/liver),
	)

/obj/item/organ/liver/crystal
	name = "crystalline reagent matrix"
	desc = "Реагентная матрица кристаллического организма. Сохраняет его особые реакции на вещества."
	ru_name = "кристаллическая реагентная матрица"

/datum/body_modification/organ_liver_crystal
	item_type = /obj/item/organ/liver/crystal
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/liver/crystal,
		"modifications" = list(/datum/organ_modification/filtration, /datum/organ_modification/reinforced),
		"replacements" = list(/obj/item/organ/liver),
	)

/obj/item/organ/liver/golem
	name = "mineral reagent matrix"
	desc = "Матрица обработки реагентов материального тела. Не является новым носителем личности."
	ru_name = "минеральная реагентная матрица"

/datum/body_modification/organ_liver_golem
	item_type = /obj/item/organ/liver/golem
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/liver/golem,
		"modifications" = list(/datum/organ_modification/reinforced),
		"replacements" = list(/obj/item/organ/liver),
	)

#undef LIVER_FAILURE_TOX_DAMAGE
#undef LIVER_FAILURE_PAIN_CHANCE
#undef CHEMICAL_PROCESSOR_DISGUST_RECOVERY
