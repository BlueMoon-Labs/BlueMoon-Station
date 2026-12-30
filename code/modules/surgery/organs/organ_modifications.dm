// Все индексы каталога строятся вместе, без зависимости от порядка глобальных списков.
GLOBAL_DATUM_INIT(body_modifications, /datum/body_modification_catalogue, new)

// Списочные поля типов нельзя читать через initial(): их инициализирует экземпляр.
// Декларации находятся рядом с предметами и создаются без физических органов.
/datum/body_modification
	var/obj/item/item_type
	var/list/group
	var/list/option
	var/list/implant
	var/list/organ_policy
	// Белый список зон для этого штатного органа или одиночного дополнительного модуля.
	var/list/placement_zones

/datum/body_modification/Destroy()
	group = null
	option = null
	implant = null
	organ_policy = null
	placement_zones = null
	return ..()

/datum/body_modification_catalogue
	var/list/declarations
	var/list/groups
	var/list/organs
	var/list/implants

/datum/body_modification_catalogue/New()
	declarations = list()
	for(var/datum/body_modification/declaration_type as anything in subtypesof(/datum/body_modification))
		var/datum/body_modification/declaration = new declaration_type
		var/obj/item/item_type = declaration.item_type
		if(!ispath(item_type, /obj/item) || declarations[item_type])
			qdel(declaration)
			CRASH("Некорректная или повторная декларация редактора органов: [declaration_type], [item_type].")
		declarations[item_type] = declaration
	groups = build_groups()
	organs = build_organ_catalogues()
	implants = build_implants()

/datum/body_modification_catalogue/Destroy()
	QDEL_LIST_ASSOC_VAL(declarations)
	declarations = null
	groups = null
	organs = null
	implants = null
	return ..()

// Сборщик читает только декларации, не создавая мозговых мобов и содержимое имплантов.
/datum/body_modification_catalogue/proc/build_groups()
	var/list/result = list()
	var/list/choices = list()
	for(var/obj/item/item_type as anything in declarations)
		var/datum/body_modification/declaration = declarations[item_type]
		var/list/group = declaration.group
		if(group?["base"] == item_type)
			group = deepCopyList(group)
			if(ispath(item_type, /obj/item/organ))
				var/obj/item/organ/organ_type = item_type
				group["slot"] = initial(organ_type.slot)
				group["anchor"] = initial(organ_type.associated_slot)
			var/slot = group["slot"]
			if(!slot || result[slot])
				CRASH("Некорректная или повторная группа редактора органов: [item_type], [slot].")
			result[slot] = group
		var/list/option = declaration.option
		if(option?["path"] == item_type)
			choices += list(option)
	for(var/list/option as anything in choices)
		var/obj/item/item_type = option["path"]
		var/slot = option["slot"]
		if(ispath(item_type, /obj/item/organ))
			var/obj/item/organ/organ_type = item_type
			slot = initial(organ_type.slot)
		var/list/group = result[slot]
		if(!group)
			CRASH("Вариант редактора органов не имеет группы: [item_type], [slot].")
		if(!ispath(item_type, group["base"]))
			CRASH("Вариант редактора органов не принадлежит семейству группы: [item_type], [slot].")
		if(ispath(item_type, /obj/item/stock_parts/cell))
			var/obj/item/stock_parts/cell/cell_type = item_type
			if(initial(cell_type.self_recharge))
				CRASH("Самозарядная батарея недопустима в стартовом каталоге: [item_type].")
		for(var/list/existing as anything in group["options"])
			if(existing["id"] == option["id"])
				CRASH("Повторный ID варианта редактора органов: [slot], [option["id"]].")
		group["options"] += list(option.Copy())
	return result

// Только явно объявленный предмет открывает вариант; дочерние типы не получают доступ по наследованию.
/datum/body_modification_catalogue/proc/build_implants()
	var/list/result = list()
	for(var/obj/item/item_type as anything in declarations)
		var/datum/body_modification/declaration = declarations[item_type]
		var/list/option = declaration.implant
		if(option?["path"] != item_type)
			continue
		option = deepCopyList(option)
		var/id = option["id"]
		if(!istext(id) || !length(id) || result[id] || !isnum(option["cost"]))
			CRASH("Некорректный или повторный вариант импланта: [item_type], [id].")
		option["organ"] = ispath(item_type, /obj/item/organ)
		if(!option["organ"] && !ispath(item_type, /obj/item/implant))
			CRASH("Вариант импланта требует орган или имплантируемый предмет: [item_type].")
		var/list/paths = list(item_type)
		var/list/additional_items = option["additional_items"]
		for(var/additional_type in additional_items)
			if(!ispath(additional_type, /obj/item/organ) || !option["organ"])
				CRASH("Дополнительный предмет набора должен быть органом: [item_type], [additional_type].")
			paths += additional_type
		option["paths"] = paths
		if(option["organ"] && !option["slots"])
			var/obj/item/organ/organ_type = item_type
			var/slot = initial(organ_type.slot)
			if(!slot)
				CRASH("Импланту без статического слота нужны явно объявленные места: [item_type].")
			var/list/placements = list()
			placements[slot] = initial(organ_type.zone)
			option["slots"] = placements
		result[id] = option
	return result

// Требования описывают анатомические разъёмы, а не названия видов.
/datum/body_modification_catalogue/proc/requirements_met(list/requirements, datum/species/form)
	if(!form)
		return TRUE
	for(var/slot in requirements)
		var/datum/organ_socket/socket = form.resolve_organ_socket(slot)?.socket
		var/required_type = requirements[slot]
		if(ispath(required_type, /obj/item))
			if(!ispath(socket?.item_type, required_type))
				return FALSE
		else if(!istype(socket, required_type))
			return FALSE
	return TRUE

// Каталог привязан к точному штатному органу: совпадение слота не заменяет совместимость.
/datum/body_modification_catalogue/proc/build_organ_catalogues()
	var/list/catalogues = list()
	for(var/obj/item/organ/organ_type as anything in declarations)
		var/datum/body_modification/metadata = declarations[organ_type]
		var/list/declaration = metadata.organ_policy
		if(declaration?["base"] != organ_type)
			continue
		var/list/options = list(list(
			"id" = "stock", "label" = "Штатный орган", "cost" = 0,
			"desc" = "Сохраняет штатные функции и ограничения организма.",
		))
		var/slot = initial(organ_type.slot)
		var/list/group = groups[slot]
		// Новому каталожному слоту не нужна вторая регистрация в настройках персонажа.
		// Общая группа содержит только штатный выбор, без модификаций первого видового типа.
		if(!group)
			group = list(
				"slot" = slot, "base" = organ_type,
				"label" = capitalize(initial(organ_type.ru_name) || initial(organ_type.name)), "options" = options.Copy(),
			)
			groups[slot] = group
		var/list/group_options = group["options"]
		if(group["base"] == organ_type)
			options = group_options.Copy()
		else
			var/list/replacements = declaration["replacements"]
			for(var/list/option as anything in group_options)
				var/obj/item/organ/replacement_type = option["path"] || group["base"]
				if(option["id"] == "stock")
					continue
				if((initial(organ_type.organ_flags) & ORGAN_SYNTHETIC) && !(initial(replacement_type.organ_flags) & ORGAN_SYNTHETIC))
					continue
				for(var/allowed_type in replacements)
					if(ispath(replacement_type, allowed_type))
						var/list/replacement = option.Copy()
						replacement["path"] = replacement_type
						options += list(replacement)
						break
		for(var/datum/organ_modification/modification_type as anything in declaration["modifications"])
			if(!organ_modification_supported(organ_type, modification_type))
				continue
			for(var/list/existing as anything in options)
				if(existing["id"] == initial(modification_type.id))
					CRASH("Повторный ID видовой модификации: [organ_type], [initial(modification_type.id)].")
			options += list(list(
				"id" = initial(modification_type.id), "label" = initial(modification_type.label),
				"desc" = initial(modification_type.description), "cost" = initial(modification_type.cost),
				"path" = organ_type, "modification" = modification_type,
			))
		var/list/catalogue = list(
			"slot" = slot, "base" = organ_type,
			"label" = capitalize(initial(organ_type.ru_name) || initial(organ_type.name)), "options" = options,
		)
		catalogues[organ_type] = catalogue
	return catalogues

/datum/organ_modification
	var/id
	var/label
	var/description
	var/cost = 1
	var/health_multiplier = 1
	var/healing_multiplier = 1
	var/required_type = /obj/item/organ
	var/finite_health_only = FALSE
	var/organic_healing_only = FALSE
	var/filtration_only = FALSE
	var/light_filter_only = FALSE


/datum/organ_modification/proc/apply(obj/item/organ/organ)
	SHOULD_CALL_PARENT(TRUE)
	if(organ.maxHealth != INFINITY)
		organ.maxHealth *= health_multiplier
		organ.high_threshold *= health_multiplier
		organ.low_threshold *= health_multiplier
		organ.damage *= health_multiplier
		organ.prev_damage *= health_multiplier
	// Заживление задано долей maxHealth: множитель ниже относится к абсолютной скорости.
	organ.healing_factor *= healing_multiplier / health_multiplier

/datum/organ_modification/reinforced
	finite_health_only = TRUE
	id = "reinforced"
	label = "Укреплённый"
	description = "Запас прочности и пороги повреждений выше на 25%. Естественное заживление медленнее на 25%. Не защищает от ЭМИ, холода или видовых слабостей."
	health_multiplier = 1.25
	healing_multiplier = 0.75


/datum/organ_modification/regenerative
	finite_health_only = TRUE
	organic_healing_only = TRUE
	id = "regenerative"
	label = "Быстро заживающий"
	description = "Естественное заживление органа быстрее на 35%, запас прочности ниже на 20%. Не восстанавливает тело или утраченные органы."
	health_multiplier = 0.8
	healing_multiplier = 1.35


/datum/organ_modification/breathing
	required_type = /obj/item/organ/lungs
	id = "efficient_breathing"
	label = "Эффективный газообмен"
	description = "Минимальное и максимальное безопасное давление родного газа ниже на 15%: легче дышать при низком давлении, но опаснее избыток газа. Не защищает от вакуума, токсинов или температуры."


/datum/organ_modification/breathing/apply(obj/item/organ/organ)
	..()
	var/obj/item/organ/lungs/lungs = organ
	lungs.safe_breath_min *= 0.85
	lungs.safe_breath_max *= 0.85
	lungs.gas_min = lungs.gas_min.Copy()
	lungs.gas_min[lungs.breathing_class] = lungs.safe_breath_min
	lungs.gas_max = lungs.gas_max.Copy()
	lungs.gas_max[lungs.breathing_class] = lungs.safe_breath_max

/datum/organ_modification/heat_exchange
	required_type = /obj/item/organ/lungs
	id = "heat_exchange"
	label = "Термостойкий газообмен"
	description = "Пороги ожога дыхательных путей выше на 15 К. Запас прочности ниже на 15%. Не меняет температурную устойчивость тела."
	health_multiplier = 0.85


/datum/organ_modification/heat_exchange/apply(obj/item/organ/organ)
	..()
	var/obj/item/organ/lungs/lungs = organ
	lungs.heat_level_1_threshold += 15
	lungs.heat_level_2_threshold += 15
	lungs.heat_level_3_threshold += 15

/datum/organ_modification/gas_filter
	required_type = /obj/item/organ/lungs
	id = "gas_filter"
	label = "Фильтрующие дыхательные пути"
	description = "Порог вреда от углекислого газа и плазмы выше на 25%, если орган уже ограничивает эти газы. Запас прочности ниже на 20%. Не отменяет потребность в родном газе."
	health_multiplier = 0.8


/datum/organ_modification/gas_filter/apply(obj/item/organ/organ)
	..()
	var/obj/item/organ/lungs/lungs = organ
	lungs.gas_max = lungs.gas_max.Copy()
	for(var/gas in list(GAS_CO2, GAS_PLASMA))
		if(isnum(lungs.gas_max[gas]))
			lungs.gas_max[gas] *= 1.25

/datum/organ_modification/filtration
	required_type = /obj/item/organ/liver
	filtration_only = TRUE
	id = "filtration"
	label = "Усиленная фильтрация"
	description = "Порог фильтрации обычных токсинов выше на 25%, скорость вывода — на 20%. Запас прочности ниже на 20%. Видовой обмен, лекарства и особые яды сохраняют свои правила."
	health_multiplier = 0.8


/datum/organ_modification/filtration/apply(obj/item/organ/organ)
	..()
	var/obj/item/organ/liver/liver = organ
	liver.toxTolerance *= 1.25
	liver.filterToxinsAmount *= 1.2

/datum/organ_modification/digestion
	required_type = /obj/item/organ/stomach
	id = "stable_digestion"
	label = "Устойчивое пищеварение"
	description = "Отвращение проходит на 50% быстрее. Запас прочности ниже на 20%. Не делает ядовитую пищу безопасной и не меняет рацион вида."
	health_multiplier = 0.8


/datum/organ_modification/digestion/apply(obj/item/organ/organ)
	..()
	var/obj/item/organ/stomach/stomach = organ
	stomach.disgust_metabolism *= 1.5

/datum/organ_modification/hearing
	required_type = /obj/item/organ/ears
	id = "protected_hearing"
	label = "Защищённый слух"
	description = "Звуковые воздействия повреждают слух на 25% слабее. Запас прочности ниже на 20%. Не даёт полной защиты от оглушения."
	health_multiplier = 0.8


/datum/organ_modification/hearing/apply(obj/item/organ/organ)
	..()
	var/obj/item/organ/ears/ears = organ
	ears.damage_multiplier *= 0.75

/datum/organ_modification/light_filter
	required_type = /obj/item/organ/eyes
	light_filter_only = TRUE
	id = "light_filter"
	label = "Световой фильтр"
	description = "Защита глаз от вспышек выше на одну ступень. Запас прочности ниже на 25%. Сохраняет видовое зрение; не устраняет уязвимость всего тела к свету."
	cost = 2
	health_multiplier = 0.75


/datum/organ_modification/light_filter/apply(obj/item/organ/organ)
	..()
	var/obj/item/organ/eyes/eyes = organ
	eyes.flash_protect += 1

/datum/organ_modification/cooling
	required_type = /obj/item/organ/lungs/ipc
	var/coolant_multiplier = 1
	var/rate_multiplier = 1


/datum/organ_modification/cooling/apply(obj/item/organ/organ)
	..()
	var/obj/item/organ/lungs/ipc/cooling = organ
	cooling.cooling_coolant_drain *= coolant_multiplier
	cooling.cooling_rate *= rate_multiplier

/datum/organ_modification/cooling/economical
	id = "economical_cooling"
	label = "Экономичный контур"
	description = "Активное охлаждение расходует на 25% меньше жидкости и работает на 25% медленнее. Штрафы среды, пассивный теплообмен и уязвимость к ЭМИ сохраняются."
	coolant_multiplier = 0.75
	rate_multiplier = 0.75

/datum/organ_modification/cooling/intensive
	id = "intensive_cooling"
	label = "Производительный контур"
	description = "Активное охлаждение работает на 20% быстрее, расходуя на 40% больше жидкости. Не даёт защиты от вакуума или ЭМИ."
	cost = 2
	coolant_multiplier = 1.4
	rate_multiplier = 1.2

/datum/organ_modification/refactory
	required_type = /obj/item/organ/stomach/protean


/datum/organ_modification/refactory/reserve
	id = "material_reserve"
	label = "Вместительный рефакторий"
	description = "Вместимость материала выше на 25%; расход массы на работу и восстановление тоже выше на 25%. Дополнительный материал при установке не появляется. Скорость ремонта прежняя."

/datum/organ_modification/refactory/reserve/apply(obj/item/organ/organ)
	..()
	var/obj/item/organ/stomach/protean/refactory = organ
	refactory.metal_max *= 1.25

/datum/organ_modification/refactory/economical
	id = "economical_refactory"
	label = "Экономичный рефакторий"
	description = "Базовый расход массы ниже на 15%, восстановление повреждений медленнее на 20%, приём материала дольше на 25%. Стоимость единицы ремонта прежняя. Не создаёт энергию."

/datum/organ_modification/refactory/economical/apply(obj/item/organ/organ)
	..()
	var/obj/item/organ/stomach/protean/refactory = organ
	refactory.metabolism_modifier *= 0.85
	refactory.repair_multiplier *= 0.8
	refactory.feeding_time *= 1.25

/datum/organ_modification/bioelectric
	required_type = /obj/item/organ/stomach/ethereal
	var/drain_multiplier = 1
	var/charge_multiplier = 1


/datum/organ_modification/bioelectric/apply(obj/item/organ/organ)
	..()
	var/obj/item/organ/stomach/ethereal/battery = organ
	battery.charge_drain *= drain_multiplier
	battery.charger_efficiency *= charge_multiplier

/datum/organ_modification/bioelectric/economical
	id = "economical_bioelectric"
	label = "Экономичный биоаккумулятор"
	description = "Расход заряда ниже на 15%, зарядка от станции медленнее на 25%. Вместимость, опасность перегрузки и получение заряда от ударов током прежние."
	drain_multiplier = 0.85
	charge_multiplier = 0.75

/datum/organ_modification/bioelectric/rapid
	id = "rapid_bioelectric"
	label = "Быстрозарядный биоаккумулятор"
	description = "Зарядка от станции быстрее на 25%, расход заряда выше на 15%. Не повышает безопасный заряд и не защищает от перегрузки."
	drain_multiplier = 1.15
	charge_multiplier = 1.25

/datum/organ_modification/plasma_absorption
	required_type = /obj/item/organ/lungs/slime
	id = "plasma_absorption"
	label = "Плазмопоглощающая вакуоль"
	description = "Усвоение плазмы из воздуха эффективнее на 20%, минимальное давление кислорода выше на 15%. Холод и вода остаются опасными."


/datum/organ_modification/plasma_absorption/apply(obj/item/organ/organ)
	..()
	var/obj/item/organ/lungs/slime/vacuole = organ
	vacuole.plasma_absorption_multiplier *= 1.2
	vacuole.safe_breath_min *= 1.15
	vacuole.gas_min = vacuole.gas_min.Copy()
	vacuole.gas_min[vacuole.breathing_class] = vacuole.safe_breath_min

/datum/organ_modification/weaving
	required_type = /obj/item/organ/spinneret
	var/nutrient_multiplier = 1
	var/time_multiplier = 1

/datum/organ_modification/weaving/apply(obj/item/organ/organ)
	..()
	var/obj/item/organ/spinneret/gland = organ
	gland.nutrient_cost_multiplier *= nutrient_multiplier
	gland.weaving_time_multiplier *= time_multiplier

/datum/organ_modification/weaving/economical
	id = "economical_weaving"
	label = "Экономичное плетение"
	description = "Расход питания на паутину и коконы ниже на 20%. Плетение и восстановление запаса паутины дольше на 25%."
	nutrient_multiplier = 0.8
	time_multiplier = 1.25

/datum/organ_modification/weaving/rapid
	id = "rapid_weaving"
	label = "Быстрое плетение"
	description = "Плетение и восстановление запаса паутины быстрее на 20%, но расход питания выше на 50%."
	cost = 2
	nutrient_multiplier = 1.5
	time_multiplier = 0.8

/proc/organ_modification_supported(obj/item/organ/organ_type, datum/organ_modification/modification_type)
	if(!ispath(organ_type, /obj/item/organ) || !ispath(modification_type, /datum/organ_modification) || !ispath(organ_type, initial(modification_type.required_type)))
		return FALSE
	if(ispath(organ_type, /obj/item/organ/brain) || initial(organ_type.maxHealth) <= 0)
		return FALSE
	if(initial(organ_type.maxHealth) == INFINITY && (initial(modification_type.finite_health_only) || initial(modification_type.health_multiplier) != 1))
		return FALSE
	if(initial(modification_type.organic_healing_only) && ((initial(organ_type.organ_flags) & ORGAN_SYNTHETIC) || initial(organ_type.healing_factor) <= 0))
		return FALSE
	if(initial(modification_type.filtration_only))
		var/obj/item/organ/liver/liver_type = organ_type
		if(!initial(liver_type.filterToxins))
			return FALSE
	if(initial(modification_type.light_filter_only))
		var/obj/item/organ/eyes/eyes_type = organ_type
		if(initial(eyes_type.flash_protect) >= 1)
			return FALSE
	return TRUE
