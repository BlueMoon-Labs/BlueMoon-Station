/obj/item/organ/stomach
	name = "stomach"
	ru_name = "желудок"
	ru_name_capital = "Желудок"
	icon_state = "stomach"
	w_class = WEIGHT_CLASS_NORMAL
	zone = BODY_ZONE_CHEST
	slot = ORGAN_SLOT_STOMACH
	allows_surgical_dressing = TRUE
	nanite_overflow_stage = NANITE_OVERFLOW_CENTRAL
	attack_verb = list("gored", "squished", "slapped", "digested")
	desc = "Onaka ga suite imasu."
	var/disgust_metabolism = 1
	var/operated = FALSE	//whether we can still have our damages fixed through surgery

	healing_factor = STANDARD_ORGAN_HEALING
	decay_factor = STANDARD_ORGAN_DECAY

	low_threshold_passed = "<span class='info'>Your stomach flashes with pain before subsiding. Food doesn't seem like a good idea right now.</span>"
	high_threshold_passed = "<span class='warning'>Your stomach flares up with constant pain- you can hardly stomach the idea of food right now!</span>"
	high_threshold_cleared = "<span class='info'>The pain in your stomach dies down for now, but food still seems unappealing.</span>"
	low_threshold_cleared = "<span class='info'>The last bouts of pain in your stomach have died out.</span>"

/datum/body_modification/organ_stomach
	item_type = /obj/item/organ/stomach
	placement_zones = ORGAN_PLACEMENT_TORSO
	group = list(
		"base" = /obj/item/organ/stomach,
		"label" = "Желудок",
		"options" = list(list(
			"id" = "organic",
			"label" = "Обычный",
			"cost" = 0,
		)),
	)
	organ_policy = list(
		"base" = /obj/item/organ/stomach,
		"modifications" = list(/datum/organ_modification/digestion, /datum/organ_modification/regenerative),
		"replacements" = list(/obj/item/organ/stomach),
	)

/obj/item/organ/stomach/on_life(seconds, times_fired, processed = NONE)
	. = ..()
	if(!owner)
		return
	if(ishuman(owner))
		var/mob/living/carbon/human/H = owner
		if(. && !(processed & ORGAN_TICK_DIGESTED))
			SEND_SIGNAL(H, COMSIG_CARBON_STOMACH_DIGESTION, src)
			if(QDELETED(src) || QDELETED(H) || owner != H)
				return
		handle_disgust(H)

	if(!damage)
		return
	var/datum/reagent/consumable/nutriment/Nutri = locate(/datum/reagent/consumable/nutriment) in owner.reagents.reagent_list
	if(!Nutri)
		return
	var/prob_divisor = damage > high_threshold ? 10 : 40
	if(prob((damage/prob_divisor) * (Nutri.volume**2)))
		owner.vomit(damage)
		to_chat(owner, "<span class='warning'>Your stomach reels in pain as you're incapable of holding down all that food!</span>")

/obj/item/organ/stomach/proc/handle_disgust(mob/living/carbon/human/H)
	if(H.disgust)
		var/pukeprob = 5 + 0.05 * H.disgust
		if(H.disgust >= DISGUST_LEVEL_GROSS)
			if(prob(10))
				H.stuttering += 1
				H.confused += 2
			if(prob(10) && !H.stat)
				to_chat(H, "<span class='warning'>You feel kind of iffy...</span>")
			H.jitteriness = max(H.jitteriness - 3, 0)
		if(H.disgust >= DISGUST_LEVEL_VERYGROSS)
			if(prob(pukeprob)) //iT hAndLeS mOrE ThaN PukInG
				H.confused += 2.5
				H.stuttering += 1
				H.vomit(10, 0, 1, 0, 1, 0)
				H.disgust -= (DISGUST_LEVEL_VERYGROSS/5)
			H.Dizzy(5)
		if(H.disgust >= DISGUST_LEVEL_DISGUSTED)
			if(prob(25))
				H.blur_eyes(3) //We need to add more shit down here

		H.adjust_disgust(-0.5 * disgust_metabolism)
	switch(H.disgust)
		if(0 to DISGUST_LEVEL_GROSS)
			H.clear_alert("disgust")
			H.clear_mood_event_if_set("disgust")
		if(DISGUST_LEVEL_GROSS to DISGUST_LEVEL_VERYGROSS)
			H.throw_alert("disgust", /atom/movable/screen/alert/gross)
			SEND_SIGNAL(H, COMSIG_ADD_MOOD_EVENT, "disgust", /datum/mood_event/gross)
		if(DISGUST_LEVEL_VERYGROSS to DISGUST_LEVEL_DISGUSTED)
			H.throw_alert("disgust", /atom/movable/screen/alert/verygross)
			SEND_SIGNAL(H, COMSIG_ADD_MOOD_EVENT, "disgust", /datum/mood_event/verygross)
		if(DISGUST_LEVEL_DISGUSTED to INFINITY)
			H.throw_alert("disgust", /atom/movable/screen/alert/disgusted)
			SEND_SIGNAL(H, COMSIG_ADD_MOOD_EVENT, "disgust", /datum/mood_event/disgusted)

/obj/item/organ/stomach/Remove(special = FALSE)
	var/mob/living/carbon/human/H = owner
	if(H && istype(H))
		H.clear_alert("disgust")
		SEND_SIGNAL(H, COMSIG_CLEAR_MOOD_EVENT, "disgust")
	return ..()

/obj/item/organ/stomach/slime
	name = "golgi apparatus"
	ru_name = "аппарат Гольджи"
	ru_name_capital = "Аппарат Гольджи"
	icon_state = "stomach-s"
	desc = "Органоид слайма, расщепляющий макромолекулы, а также пищу и напитки."
	zone = BODY_ZONE_CHEST
	organ_flags = ORGAN_UNREMOVABLE

/datum/body_modification/organ_stomach_slime
	item_type = /obj/item/organ/stomach/slime
	organ_policy = list(
		"base" = /obj/item/organ/stomach/slime,
		"modifications" = list(/datum/organ_modification/reinforced, /datum/organ_modification/regenerative),
	)

/obj/item/organ/stomach/fly
	name = "insectoid stomach"
	icon_state = "stomach-x" //xenomorph liver? It's just a black liver so it fits.
	desc = "A mutant stomach designed to handle the unique diet of a flyperson."

/datum/body_modification/organ_stomach_fly
	item_type = /obj/item/organ/stomach/fly
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/stomach/fly,
		"modifications" = list(/datum/organ_modification/digestion, /datum/organ_modification/reinforced),
	)

/obj/item/organ/stomach/plasmaman
	name = "digestive crystal"
	icon_state = "stomach-p"
	desc = "A strange crystal that is responsible for metabolizing the unseen energy force that feeds plasmamen."

/datum/body_modification/organ_stomach_plasmaman
	item_type = /obj/item/organ/stomach/plasmaman
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/stomach/plasmaman,
		"modifications" = list(/datum/organ_modification/digestion, /datum/organ_modification/reinforced),
	)

/obj/item/organ/stomach/cybernetic
	name = "basic cybernetic stomach"
	icon_state = "stomach-c"
	desc = "A basic device designed to mimic the functions of a human stomach"
	organ_flags = ORGAN_SYNTHETIC
	maxHealth = STANDARD_ORGAN_THRESHOLD * 0.5
	var/emp_vulnerability = 1 //The value the severity of emps are divided by to determine the likelihood of permanent damage.

/datum/body_modification/organ_stomach_cybernetic
	item_type = /obj/item/organ/stomach/cybernetic
	placement_zones = ORGAN_PLACEMENT_TORSO
	option = list("id" = "cyber", "label" = "Кибернетический", "cost" = 0, "path" = /obj/item/organ/stomach/cybernetic)

/obj/item/organ/stomach/cybernetic/tier2
	name = "cybernetic stomach"
	icon_state = "stomach-c-u"
	desc = "An electronic device designed to mimic the functions of a human stomach. Handles disgusting food a bit better."
	maxHealth = 1.5 * STANDARD_ORGAN_THRESHOLD
	disgust_metabolism = 2
	emp_vulnerability = 2

/datum/body_modification/organ_stomach_cybernetic_tier2
	item_type = /obj/item/organ/stomach/cybernetic/tier2
	placement_zones = ORGAN_PLACEMENT_TORSO
	option = list("id" = "tier2", "label" = "Кибернетический II", "cost" = 1, "path" = /obj/item/organ/stomach/cybernetic/tier2)

/obj/item/organ/stomach/cybernetic/tier3
	name = "upgraded cybernetic stomach"
	icon_state = "stomach-c-u2"
	desc = "An upgraded version of the cybernetic stomach, designed to improve further upon organic stomachs. Handles disgusting food very well."
	maxHealth = 2 * STANDARD_ORGAN_THRESHOLD
	disgust_metabolism = 3
	emp_vulnerability = 3

/datum/body_modification/organ_stomach_cybernetic_tier3
	item_type = /obj/item/organ/stomach/cybernetic/tier3
	placement_zones = ORGAN_PLACEMENT_TORSO
	option = list("id" = "tier3", "label" = "Кибернетический III", "cost" = 2, "path" = /obj/item/organ/stomach/cybernetic/tier3)

/obj/item/organ/stomach/cybernetic/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	// У базовой модели риск малого взрыва растёт с силой ЭМИ: 50% при severity 100.
	try_basic_cybernetic_detonation(severity * 0.5)
	if(!COOLDOWN_FINISHED(src, severe_cooldown)) //So we cant just spam emp to kill people.
		owner.vomit(stun = FALSE)
		COOLDOWN_START(src, severe_cooldown, 10 SECONDS)
	if(prob(severity/emp_vulnerability))	//Chance of permanent effects
		organ_flags |= ORGAN_SYNTHETIC_EMP //Starts organ faliure - gonna need replacing soon.

/obj/item/organ/stomach/ipc
	name = "ipc cell"
	icon_state = "stomach-ipc"
	organ_flags = ORGAN_SYNTHETIC // BLUEMOON ADD - органы синтетиков не должны гнить и должны быть подвержены ЭМИ
	installed_signals = list(COMSIG_CARBON_POWER_SOURCES = PROC_REF(offer_reserve))
	ru_name = "резервный накопитель"

/datum/body_modification/organ_stomach_ipc
	item_type = /obj/item/organ/stomach/ipc
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/stomach/ipc,
		"modifications" = list(/datum/organ_modification/reinforced),
	)

/obj/item/organ/stomach/ipc/Insert(mob/living/carbon/M, special = 0, drop_if_replaced = TRUE)
	. = ..()
	if(. && !QDELETED(src) && owner == M && !QDELETED(M))
		refresh_power_sources(M)

/obj/item/organ/stomach/ipc/proc/offer_reserve(mob/living/carbon/body, datum/power_sources/choices)
	SIGNAL_HANDLER
	if(owner == body && !QDELETED(src))
		choices.offer_reserve(src, slot, POWER_RESERVE_PRIMARY)

/obj/item/organ/stomach/ipc/Remove(special = FALSE)
	. = ..()
	var/mob/living/carbon/body = .
	if(!QDELETED(body))
		refresh_power_sources(body)

/obj/item/organ/stomach/ipc/on_life(seconds, times_fired, processed = NONE)
	. = ..()
	if(owner)
		SEND_SIGNAL(owner, COMSIG_CARBON_RESERVE_LIFE, src, .)

/obj/item/organ/stomach/ipc/emp_act(severity)
	. = ..()
	if(!owner || . & EMP_PROTECT_SELF)
		return
	SEND_SIGNAL(owner, COMSIG_CARBON_RESERVE_EMP, src, severity)

// Отдельный преобразователь не занимает место желудка и не запускает второй цикл пищеварения.
/obj/item/organ/biogenerator
	name = "biogenerator"
	desc = "Биогенератор, перерабатывающий пищу в энергию для синтетика. Устанавливается в отдельный разъём в груди."
	icon_state = "stomach-ipc"
	ru_name = "биогенератор"
	ru_name_capital = "Биогенератор"
	w_class = WEIGHT_CLASS_NORMAL
	slot = ORGAN_SLOT_BIOGENERATOR
	organ_flags = ORGAN_SYNTHETIC
	healing_factor = STANDARD_ORGAN_HEALING
	decay_factor = STANDARD_ORGAN_DECAY
	nanite_overflow_stage = NANITE_OVERFLOW_CENTRAL
	installed_signals = list(
		COMSIG_CARBON_CONVERT_CHARGE = PROC_REF(convert_charge),
		COMSIG_CARBON_POWER_SOURCES = PROC_REF(offer_reserve),
		COMSIG_CARBON_PROCESS_FOOD = PROC_REF(process_food),
		COMSIG_SPECIES_GAIN = PROC_REF(update_food_access),
	)
	var/charge_multiplier = 1.25
	var/unlocked_food = FALSE

/datum/body_modification/organ_biogenerator
	item_type = /obj/item/organ/biogenerator
	implant = list("id" = "biogenerator", "label" = "Биогенератор", "desc" = "Преобразует пищу в энергию в отдельном слоте груди. Может работать вместе с зарядным кабелем.", "cost" = 2, "path" = /obj/item/organ/biogenerator, "requires" = list(ORGAN_SLOT_POWER_CELL = /datum/organ_socket/item/cell))

/obj/item/organ/biogenerator/Insert(mob/living/carbon/body, special = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(!. || QDELETED(src) || QDELETED(body) || owner != body)
		return
	if(organ_origin == ORGAN_ORIGIN_QUIRK)
		RegisterSignal(body, COMSIG_CARBON_INITIAL_QUIRKS, PROC_REF(replace_spawn_cord))
	update_food_access(body)

/obj/item/organ/biogenerator/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ORGAN_REMOVED, PROC_REF(on_detach))

/obj/item/organ/biogenerator/proc/on_detach()
	SIGNAL_HANDLER
	var/mob/living/carbon/body = owner
	var/restore_food_limit = unlocked_food
	unlocked_food = FALSE
	if(QDELETED(body))
		return
	UnregisterSignal(body, COMSIG_CARBON_INITIAL_QUIRKS)
	refresh_power_sources(body)
	var/datum/species/species = body.dna?.species
	if(restore_food_limit && species?.is_active_on(body) && (TRAIT_NO_PROCESS_FOOD in species.inherent_traits) && !body.getorganslot(slot))
		ADD_TRAIT(body, TRAIT_NO_PROCESS_FOOD, SPECIES_TRAIT)

/obj/item/organ/biogenerator/proc/offer_reserve(mob/living/carbon/body, datum/power_sources/choices)
	SIGNAL_HANDLER
	if(can_use_socket(body) && !QDELETED(choices))
		choices.offer_reserve(src, slot, POWER_RESERVE_AUXILIARY)

/obj/item/organ/biogenerator/proc/can_use_socket(mob/living/carbon/body)
	if(QDELETED(src) || QDELETED(body) || owner != body || !(SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SOCKET))
		return FALSE
	return installed_in(body) && can_perform_life_function(body)

/obj/item/organ/biogenerator/check_damage_thresholds()
	var/was_failing = organ_flags & ORGAN_FAILING
	. = ..()
	if(was_failing != (organ_flags & ORGAN_FAILING))
		update_food_access(owner)

/obj/item/organ/biogenerator/clear_emp_damage()
	var/was_emped = organ_flags & ORGAN_SYNTHETIC_EMP
	. = ..()
	if(was_emped && !(organ_flags & ORGAN_FAILING))
		update_food_access(owner)

/obj/item/organ/biogenerator/proc/update_food_access(mob/living/carbon/body, datum/species/new_species)
	SIGNAL_HANDLER
	if(!installed_in(body) || (new_species && !new_species.is_active_on(body)))
		return
	refresh_power_sources(body)
	var/working = can_use_socket(body)
	if(!installed_in(body) || (new_species && !new_species.is_active_on(body)))
		return
	var/datum/species/species = body.dna?.species
	if(!species?.is_active_on(body) || !(TRAIT_NO_PROCESS_FOOD in species.inherent_traits))
		unlocked_food = FALSE
		return
	// Насосы и пищевые реагенты проверяют сам признак. Возвращаем только снятый нами видовой запрет.
	if(!working)
		if(unlocked_food)
			unlocked_food = FALSE
			ADD_TRAIT(body, TRAIT_NO_PROCESS_FOOD, SPECIES_TRAIT)
		return
	if(HAS_TRAIT_FROM(body, TRAIT_NO_PROCESS_FOOD, SPECIES_TRAIT))
		unlocked_food = TRUE
		REMOVE_TRAIT(body, TRAIT_NO_PROCESS_FOOD, SPECIES_TRAIT)

/obj/item/organ/biogenerator/proc/replace_spawn_cord(mob/living/carbon/body, list/added_quirks)
	SIGNAL_HANDLER
	if(QDELETED(src) || QDELETED(body) || owner != body || organ_origin != ORGAN_ORIGIN_QUIRK)
		return
	var/selected = FALSE
	for(var/datum/quirk/source as anything in added_quirks)
		if(!QDELETED(source) && source.quirk_holder == body && source.organ_grants?[slot] == type)
			selected = TRUE
			break
	if(!selected)
		return
	UnregisterSignal(body, COMSIG_CARBON_INITIAL_QUIRKS)
	var/obj/item/organ/cyberimp/arm/power_cord/cord = body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG)
	if(istype(cord) && cord.organ_origin == ORGAN_ORIGIN_SPECIES && cord.owner == body)
		cord.Remove(TRUE)
		if(!QDELETED(cord) && !cord.owner)
			qdel(cord)

/obj/item/organ/biogenerator/proc/process_food(mob/living/carbon/body, datum/reagent/food)
	SIGNAL_HANDLER
	if(can_use_socket(body) && !HAS_TRAIT(body, TRAIT_NO_PROCESS_FOOD))
		return COMPONENT_FOOD_SUPPORTED

/obj/item/organ/biogenerator/proc/convert_charge(mob/living/carbon/body, datum/power_conversion/conversion)
	SIGNAL_HANDLER
	if(!installed_in(body) || !can_perform_life_function(body) || QDELETED(conversion) || conversion.amount <= 0)
		return
	// Коэффициент действует на все поступления, включая станцию и кабель. Заряд принимает сама батарея.
	conversion.offer(charge_multiplier)

/obj/item/organ/biogenerator/on_life(seconds, times_fired)
	. = ..()
	if(owner)
		SEND_SIGNAL(owner, COMSIG_CARBON_RESERVE_LIFE, src, .)

/obj/item/organ/biogenerator/emp_act(severity)
	. = ..()
	if(!installed_in(owner) || (. & EMP_PROTECT_SELF))
		return
	if(organ_flags & ORGAN_SYNTHETIC_EMP)
		update_food_access(owner)
	else if(!(organ_flags & ORGAN_FAILING))
		SEND_SIGNAL(owner, COMSIG_CARBON_RESERVE_EMP, src, severity)

/datum/body_store/bioelectric
	storage_signal = COMSIG_CARBON_BIOELECTRIC_STORAGE

/obj/item/organ/stomach/ethereal
	name = "biological battery"
	desc = "Кристаллический орган, способный накапливать электрический заряд."
	icon_state = "stomach-p"
	installed_signals = list(
		COMSIG_CARBON_BIOELECTRIC_STORAGE = PROC_REF(offer_storage),
		COMSIG_PROCESS_BORGCHARGER_OCCUPANT = PROC_REF(charge),
		COMSIG_LIVING_ELECTROCUTE_ACT = PROC_REF(on_electrocute),
	)
	ru_name = "биоаккумулятор"
	var/datum/body_store/bioelectric/storage
	var/charge_drain = ETHEREAL_CHARGE_FACTOR
	var/charger_efficiency = 1

/datum/body_modification/organ_stomach_ethereal
	item_type = /obj/item/organ/stomach/ethereal
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/stomach/ethereal,
		"modifications" = list(/datum/organ_modification/bioelectric/economical, /datum/organ_modification/bioelectric/rapid),
	)

/obj/item/organ/stomach/ethereal/Initialize(mapload)
	. = ..()
	storage = new(src, ETHEREAL_CHARGE_FULL, ETHEREAL_CHARGE_DANGEROUS, PROC_REF(installed_owner))

/obj/item/organ/stomach/ethereal/Destroy()
	QDEL_NULL(storage)
	return ..()

/obj/item/organ/stomach/ethereal/proc/offer_storage(mob/living/carbon/body, list/offers)
	SIGNAL_HANDLER
	if(!QDELETED(storage) && installed_in(body))
		offers |= storage

/obj/item/organ/stomach/ethereal/on_life(seconds, times_fired, processed = NONE)
	var/mob/living/carbon/body = owner
	. = ..()
	if(installed_in(body))
		storage?.adjust(body, -charge_drain)

/obj/item/organ/stomach/ethereal/proc/charge(mob/living/carbon/body, amount, repairs)
	SIGNAL_HANDLER
	if(amount <= 0 || !installed_in(body) || (SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_BLOCKED))
		return
	if(!installed_in(body) || (SEND_SIGNAL(body, COMSIG_CARBON_CHECK_POWER, src, amount, FALSE, src) & COMPONENT_POWER_REJECTED))
		return
	if(!QDELETED(storage) && storage == find_body_store(body, COMSIG_CARBON_BIOELECTRIC_STORAGE))
		storage?.adjust(body, amount / 70 * charger_efficiency)

/obj/item/organ/stomach/ethereal/proc/on_electrocute(mob/living/carbon/body, shock_damage, shock_source, siemens_coeff = 1, flags = NONE)
	SIGNAL_HANDLER
	if((flags & SHOCK_ILLUSION) || !installed_in(body) || QDELETED(storage) || storage != find_body_store(body, COMSIG_CARBON_BIOELECTRIC_STORAGE))
		return
	if(storage?.adjust(body, shock_damage * siemens_coeff * 2))
		to_chat(body, span_notice("Вы поглощаете часть электрического разряда!"))

/obj/item/organ/stomach/scan_damage(datum/medical_scan/scan)
	if(organ_flags & ORGAN_FAILING)
		return span_alert("Отказ желудка. Нарушение пищеварения.")
	if(damage > high_threshold)
		return span_alert("Пища плохо удерживается. Высокий риск рвоты после еды.")
	if(damage && scan.advanced)
		return span_alert("Риск рвоты после еды. Возрастает при больших порциях.")
	return ..()

/obj/item/organ/stomach/lizard
	name = "reptilian stomach"
	desc = "Пищеварительный орган рептилии. Сохраняет её рацион."
	ru_name = "желудок рептилии"

/datum/body_modification/organ_stomach_lizard
	item_type = /obj/item/organ/stomach/lizard
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/stomach/lizard,
		"modifications" = list(/datum/organ_modification/digestion, /datum/organ_modification/reinforced),
		"replacements" = list(/obj/item/organ/stomach),
	)

/obj/item/organ/stomach/insect
	name = "insect crop"
	desc = "Пищеварительный орган насекомого. Сохраняет его рацион."
	ru_name = "пищеварительный зоб"

/datum/body_modification/organ_stomach_insect
	item_type = /obj/item/organ/stomach/insect
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/stomach/insect,
		"modifications" = list(/datum/organ_modification/digestion, /datum/organ_modification/regenerative),
		"replacements" = list(/obj/item/organ/stomach),
	)

/obj/item/organ/stomach/shrimp
	name = "crustacean stomach"
	desc = "Желудок креветки с жевательными пластинками для измельчения пищи."
	ru_name = "жевательный желудок"

/datum/body_modification/organ_stomach_shrimp
	item_type = /obj/item/organ/stomach/shrimp
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/stomach/shrimp,
		"modifications" = list(/datum/organ_modification/digestion, /datum/organ_modification/regenerative),
		"replacements" = list(/obj/item/organ/stomach),
	)

/obj/item/organ/stomach/pod
	name = "nutrient vacuole"
	desc = "Растительный орган переработки питания. Не устраняет зависимость организма от света."
	ru_name = "питательная вакуоль"

/datum/body_modification/organ_stomach_pod
	item_type = /obj/item/organ/stomach/pod
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/stomach/pod,
		"modifications" = list(/datum/organ_modification/digestion, /datum/organ_modification/regenerative),
		"replacements" = list(/obj/item/organ/stomach),
	)

/obj/item/organ/stomach/mushroom
	name = "fungal digestive sac"
	desc = "Перерабатывает пищу ферментами. Не вырабатывает питание из света."
	ru_name = "грибной пищеварительный мешок"

/datum/body_modification/organ_stomach_mushroom
	item_type = /obj/item/organ/stomach/mushroom
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/stomach/mushroom,
		"modifications" = list(/datum/organ_modification/digestion, /datum/organ_modification/regenerative),
		"replacements" = list(/obj/item/organ/stomach),
	)

/obj/item/organ/stomach/crystal
	name = "crystalline digestive matrix"
	desc = "Перерабатывает питание с сохранением рациона кристаллического организма."
	ru_name = "кристаллическая пищевая матрица"

/datum/body_modification/organ_stomach_crystal
	item_type = /obj/item/organ/stomach/crystal
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/stomach/crystal,
		"modifications" = list(/datum/organ_modification/digestion, /datum/organ_modification/reinforced),
		"replacements" = list(/obj/item/organ/stomach),
	)

/obj/item/organ/stomach/golem
	name = "mineral assimilation node"
	desc = "Узел усвоения пищи материальным телом. Не изменяет свойства материала голема."
	ru_name = "минеральный узел усвоения"

/datum/body_modification/organ_stomach_golem
	item_type = /obj/item/organ/stomach/golem
	placement_zones = ORGAN_PLACEMENT_TORSO
	organ_policy = list(
		"base" = /obj/item/organ/stomach/golem,
		"modifications" = list(/datum/organ_modification/reinforced),
		"replacements" = list(/obj/item/organ/stomach),
	)
