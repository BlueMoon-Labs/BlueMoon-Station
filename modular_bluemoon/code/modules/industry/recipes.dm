
GLOBAL_LIST_INIT(forge_recipes, init_forge_recipes())

/proc/init_forge_recipes()
	. = list()
	for(var/recipe_path in subtypesof(/datum/forge_recipe))
		if(recipe_path == /datum/forge_recipe)
			continue
		var/datum/forge_recipe/recipe = new recipe_path()
		if(recipe.id)
			.[recipe.id] = recipe

/proc/get_forge_recipe(recipe_id)
	return GLOB.forge_recipes[recipe_id]

/proc/forge_stack_name(stack_path)
	var/obj/item/stack/stack = stack_path
	return initial(stack.name)

/proc/forge_reagent_name(reagent_path)
	var/datum/reagent/reagent = GLOB.chemical_reagents_list[reagent_path]
	return reagent ? reagent.name : "неизвестный реагент"

/proc/forge_gas_name(gas_id)
	return GLOB.gas_data.names[gas_id] || gas_id

/proc/forge_stage_name(datum/forge_recipe/recipe, stage)
	if(recipe?.category == FORGE_CATEGORY_ARMOR)
		switch(stage)
			if(1)
				return "Посадка пластины"
			if(2)
				return "Сборка заклёпок"
			else
				return "Шлифовка кромок"
	if(recipe?.category == FORGE_CATEGORY_TOOL)
		switch(stage)
			if(1)
				return "Прокатка головки"
			if(2)
				return "Посадка рукояти"
			else
				return "Доводка кромки"
	if(recipe?.category == FORGE_CATEGORY_UNIQUE)
		switch(stage)
			if(1)
				return "Настройка заготовки"
			if(2)
				return "Сборка узла"
			else
				return "Стабилизация"
	switch(stage)
		if(1)
			return "Прокатка формы"
		if(2)
			return "Формовка кромки"
		else
			return "Чистовая заточка"

/proc/forge_anvil_actions()
	return list(
		list("id" = "draw", "name" = "РАСКАТ", "desc" = "Вытянуть металл"),
		list("id" = "fold", "name" = "СЛОЖИТЬ", "desc" = "Сложить слои"),
		list("id" = "shrink", "name" = "СЖАТЬ", "desc" = "Уплотнить кромку"),
		list("id" = "bend", "name" = "СОГНУТЬ", "desc" = "Задать изгиб"),
		list("id" = "punch", "name" = "ПРОБИТЬ", "desc" = "Пробить отверстие"),
		list("id" = "upset", "name" = "ОСАДИТЬ", "desc" = "Осадить торец"),
	)

/proc/forge_anvil_action(action_id)
	for(var/list/action in forge_anvil_actions())
		if(action["id"] == action_id)
			return action
	return null

/proc/forge_assembly_parts(datum/forge_recipe/recipe)
	if(recipe?.category == FORGE_CATEGORY_ARMOR)
		return list("ПЛАСТИНА", "ЗАКЛЁПКИ", "РЕМНИ")
	if(recipe?.category == FORGE_CATEGORY_TOOL)
		return list("ГОЛОВКА", "РУКОЯТЬ", "КРЕПЁЖ")
	if(recipe?.category == FORGE_CATEGORY_UNIQUE)
		return list("ОСНОВА", "СЕРДЕЧНИК", "ОБВЯЗКА")
	return list("КЛИНОК", "ГАРДА", "РУКОЯТЬ")

/datum/forge_recipe
	var/id = ""
	var/name = "Неизвестный рецепт"
	var/desc = ""
	var/category = FORGE_CATEGORY_INGOT
	var/tier_label = "0"
	var/skill_required = 0

	var/time = 15 SECONDS
	var/xp = 200
	var/difficulty = 1

	var/list/stacks = list()
	var/list/reagents = list()
	var/list/gases = list()
	var/list/components = list()

	var/fuel_type = "any"
	var/fuel_amount = 1

	var/material_id
	var/obj/item/product_type
	var/ingot_cost = 1
	var/required_material_id
	var/forbid_stamina_only = FALSE
	var/required_form
	var/unique = FALSE
	var/blueprint_required = FALSE
	var/purity_required = 0
	var/random_product = FALSE
	var/list/random_products = list()
	var/tech_required
	var/tech_label
	var/list/cached_requirements

/datum/forge_recipe/proc/get_item_name()
	if(random_product)
		return "masterwork gamble"
	if(product_type)
		return initial(product_type.name)
	return name

/datum/forge_recipe/proc/get_required_form()
	if(required_form)
		return required_form
	switch(id)
		if("hammer_axe", "supermatter_hammer", "dragon_thruster", "blob_helmet")
			return "billet"
		if("star_breaker", "living_sword", "komar_knife", "phase_blade")
			return "blade"
	switch(category)
		if(FORGE_CATEGORY_WEAPON)
			return "blade"
		if(FORGE_CATEGORY_ARMOR, FORGE_CATEGORY_UNIQUE)
			return "billet"
		if(FORGE_CATEGORY_TOOL)
			return "ingot"
	return null

/datum/forge_recipe/proc/get_requirement_lines()
	if(cached_requirements)
		return cached_requirements
	. = list()
	for(var/stack_path in stacks)
		. += "[stacks[stack_path]] x [forge_stack_name(stack_path)]"
	for(var/reagent_path in reagents)
		. += "[reagents[reagent_path]] ед. [forge_reagent_name(reagent_path)]"
	for(var/gas_id in gases)
		. += "[gases[gas_id]] моль [forge_gas_name(gas_id)]"
	for(var/component_path in components)
		var/obj/item/component_type = component_path
		. += "[components[component_path]] x [initial(component_type.name)]"
	if(fuel_type == "any")
		. += "Топливо: любое x[fuel_amount]"
	else if(fuel_type && fuel_type != "none")
		. += "Топливо: [forge_gas_name(fuel_type)] x[fuel_amount] моль"
	if(category != FORGE_CATEGORY_INGOT)
		. += "[ingot_cost] x слиток"
	var/purity_needed = get_purity_required()
	if(purity_needed > 0)
		. += "Очистка слитков: [purity_needed]/[FORGE_PURITY_MAX]"
	cached_requirements = .

/datum/forge_recipe/proc/get_cost_text()
	return ""

/datum/forge_recipe/proc/tech_unlocked()
	if(!tech_required)
		return TRUE
	if(!SSresearch?.science_tech)
		return FALSE
	return SSresearch.science_tech.isNodeResearchedID(tech_required)

/datum/forge_recipe/proc/get_purity_required()
	if(purity_required)
		return clamp(purity_required, 0, FORGE_PURITY_MAX)
	if(category == FORGE_CATEGORY_INGOT)
		return 0
	return unique ? FORGE_PURITY_MAX : 0


/datum/forge_recipe/ingot/polymer
	id = "polymer_ingot"
	name = "Полимерный слиток"
	desc = "Плотный брикет из пластика. Почти не годится для оружия, зато отлично подходит для станка."
	category = FORGE_CATEGORY_INGOT
	material_id = "polymer"
	tier_label = "0"
	skill_required = 0
	stacks = list(/obj/item/stack/sheet/plastic = 6)
	fuel_type = "any"
	time = 12 SECONDS
	xp = 180
	difficulty = 1

/datum/forge_recipe/ingot/iron
	id = "iron_ingot"
	name = "Железный слиток"
	desc = "Самая настоящая классика. Без особых преимуществ и без серьёзных минусов."
	category = FORGE_CATEGORY_INGOT
	material_id = "iron"
	tier_label = "0"
	skill_required = 0
	stacks = list(/obj/item/stack/sheet/metal = 6)
	fuel_type = "any"
	time = 12 SECONDS
	xp = 220
	difficulty = 1

/datum/forge_recipe/ingot/plasteel
	id = "plasteel_ingot"
	name = "Пласталевый слиток"
	desc = "Сверхплотный композитный слиток. Требует плазменного топлива."
	category = FORGE_CATEGORY_INGOT
	material_id = "plasteel"
	tier_label = "III"
	skill_required = 3
	stacks = list(
		/obj/item/stack/sheet/plasteel = 6,
		/obj/item/stack/sheet/mineral/diamond = 1,
	)
	fuel_type = GAS_PLASMA
	fuel_amount = 15
	time = 18 SECONDS
	xp = 420
	difficulty = 2

/datum/forge_recipe/ingot/silver
	id = "silver_ingot"
	name = "Серебряный слиток"
	desc = "Холодный блеск настоящего серебра. Даёт броне защиту от магии."
	category = FORGE_CATEGORY_INGOT
	material_id = "silver"
	tier_label = "II"
	skill_required = 2
	stacks = list(
		/obj/item/stack/sheet/mineral/silver = 6,
		/obj/item/stack/sheet/mineral/diamond = 1,
	)
	fuel_type = "any"
	time = 16 SECONDS
	xp = 340
	difficulty = 1

/datum/forge_recipe/ingot/gold
	id = "gold_ingot"
	name = "Золотой слиток"
	desc = "Универсальный эквивалент богатства и власти. Броня из золота хуже держит электричество."
	category = FORGE_CATEGORY_INGOT
	material_id = "gold"
	tier_label = "I"
	skill_required = 2
	stacks = list(
		/obj/item/stack/sheet/mineral/gold = 6,
		/obj/item/stack/sheet/mineral/diamond = 1,
	)
	fuel_type = "any"
	time = 16 SECONDS
	xp = 340
	difficulty = 1

/datum/forge_recipe/ingot/argentai
	id = "argentai_ingot"
	name = "Слиток «Аргентай»"
	desc = "Особый сплав Nanotrasen. Лучшее оружие против нечисти. Требует плазменного топлива."
	category = FORGE_CATEGORY_INGOT
	material_id = "argentai"
	tier_label = "V"
	skill_required = 5
	stacks = list(
		/obj/item/stack/sheet/mineral/silver = 3,
		/obj/item/stack/sheet/mineral/uranium = 3,
		/obj/item/stack/sheet/mineral/diamond = 1,
	)
	reagents = list(
		/datum/reagent/bluespace = 20,
		/datum/reagent/toxin/mutagen = 20,
	)
	fuel_type = GAS_PLASMA
	fuel_amount = 20
	time = 24 SECONDS
	xp = 650
	difficulty = 3

/datum/forge_recipe/ingot/uranium
	id = "uranium_ingot"
	name = "Урановый слиток"
	desc = "Тяжёлый радиоактивный брусок. При ударе впрыскивает в цель уран."
	category = FORGE_CATEGORY_INGOT
	material_id = "uranium"
	tier_label = "I"
	skill_required = 1
	stacks = list(/obj/item/stack/sheet/mineral/uranium = 6)
	reagents = list(/datum/reagent/toxin/mutagen = 20)
	fuel_type = "any"
	time = 16 SECONDS
	xp = 340
	difficulty = 2

/datum/forge_recipe/ingot/titanographite
	id = "titanographite_ingot"
	name = "Титанографитовый слиток"
	desc = "Холодный, лёгкий и невероятно стойкий сплав. Даёт броне защиту от лазеров."
	category = FORGE_CATEGORY_INGOT
	material_id = "titanographite"
	tier_label = "V"
	skill_required = 5
	stacks = list(
		/obj/item/stack/sheet/mineral/titanium = 6,
		/obj/item/stack/sheet/glass = 6,
		/obj/item/stack/sheet/mineral/plasma = 1,
	)
	reagents = list(/datum/reagent/carbon = 20)
	fuel_type = GAS_PLASMA
	fuel_amount = 20
	time = 24 SECONDS
	xp = 650
	difficulty = 3

/datum/forge_recipe/ingot/military_steel
	id = "military_steel_ingot"
	name = "Слиток армейской стали"
	desc = "Лучший сплав для оружия. Увеличивает шанс нанести тяжёлую травму."
	category = FORGE_CATEGORY_INGOT
	material_id = "military_steel"
	tier_label = "VI"
	skill_required = 6
	stacks = list(
		/obj/item/stack/sheet/mineral/titanium = 6,
		/obj/item/stack/sheet/glass = 6,
		/obj/item/stack/sheet/mineral/diamond = 1,
		/obj/item/stack/sheet/mineral/plasma = 1,
	)
	reagents = list(/datum/reagent/carbon = 20)
	fuel_type = GAS_PLASMA
	fuel_amount = 20
	time = 26 SECONDS
	xp = 760
	difficulty = 3

/datum/forge_recipe/ingot/bananium
	id = "bananium_ingot"
	name = "Бананиумный слиток"
	desc = "Тёплый, пружинистый и абсолютно несерьёзный слиток. Роняет и оглушает."
	category = FORGE_CATEGORY_INGOT
	material_id = "bananium"
	tier_label = "0"
	skill_required = 1
	stacks = list(/obj/item/stack/sheet/mineral/bananium = 6)
	fuel_type = "any"
	time = 14 SECONDS
	xp = 260
	difficulty = 1

/datum/forge_recipe/ingot/bluespace
	id = "bluespace_ingot"
	name = "Стабилизированный блюспейс-слиток"
	desc = "Дыра в кармане реальности, залатанная другой аномалией. Телепортирует цель при ударе."
	category = FORGE_CATEGORY_INGOT
	material_id = "bluespace"
	tier_label = "VI"
	skill_required = 6
	stacks = list(/obj/item/stack/sheet/bluespace_crystal = 10)
	reagents = list(/datum/reagent/bluespace = 200)
	components = list(/obj/item/assembly/signaler/anomaly/bluespace = 1)
	fuel_type = GAS_PLASMA
	fuel_amount = 30
	time = 30 SECONDS
	xp = 900
	difficulty = 4
	unique = TRUE


/datum/forge_recipe/weapon/bastard_sword
	id = "bastard_sword"
	name = "Полуторный меч"
	desc = "Идеальный баланс между смертоносностью и практичностью."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/bastard_sword
	tier_label = "I"
	skill_required = 1
	stacks = list(/obj/item/stack/rods = 1)
	time = 22 SECONDS
	xp = 480
	difficulty = 2

/datum/forge_recipe/weapon/falchion
	id = "falchion"
	name = "Фальчион"
	desc = "Широкий, массивный тесак. Им не фехтуют — им рубят."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/falchion
	tier_label = "II"
	skill_required = 2
	stacks = list(/obj/item/stack/rods = 1)
	time = 24 SECONDS
	xp = 520
	difficulty = 2

/datum/forge_recipe/weapon/telescopic_spear
	id = "telescopic_spear"
	name = "Телескопическое копьё"
	desc = "Складное копьё с усиленным наконечником."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/telescopic_spear
	tier_label = "III"
	skill_required = 3
	stacks = list(/obj/item/stack/rods = 2)
	time = 28 SECONDS
	xp = 600
	difficulty = 3

/datum/forge_recipe/weapon/hammer_axe
	id = "hammer_axe"
	name = "Молото-топор"
	desc = "Тяжёлый универсальный инструмент войны. Ломает и рубит."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/hammer_axe
	tier_label = "III"
	skill_required = 3
	stacks = list(/obj/item/stack/rods = 1)
	time = 28 SECONDS
	xp = 600
	difficulty = 3

/datum/forge_recipe/weapon/knife
	id = "forge_knife"
	name = "Кованый нож"
	desc = "Компактный нож, который можно сделать из любого слитка."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/knife
	tier_label = "0"
	skill_required = 0
	time = 14 SECONDS
	xp = 240
	difficulty = 1

/datum/forge_recipe/weapon/katana
	id = "forge_katana"
	name = "Кованая катана"
	desc = "Изогнутый клинок с длинной рукоятью. Быстрый, с высоким пробитием брони."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/katana
	required_form = "blade"
	tier_label = "III"
	tech_required = "industrial_smithing"
	skill_required = 4
	stacks = list(/obj/item/stack/rods = 1)
	time = 26 SECONDS
	xp = 680
	difficulty = 3

/datum/forge_recipe/weapon/rapier
	id = "forge_rapier"
	name = "Кованая рапира"
	desc = "Тонкий клинок для точных уколов. Лёгкий, с огромным пробитием брони."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/rapier
	required_form = "blade"
	tier_label = "III"
	tech_required = "industrial_smithing"
	skill_required = 4
	stacks = list(/obj/item/stack/rods = 1)
	time = 24 SECONDS
	xp = 640
	difficulty = 3

/datum/forge_recipe/weapon/maul
	id = "forge_maul"
	name = "Кованая кувалда"
	desc = "Тяжёлый двуручный молот. Дробит броню и кости."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/maul
	required_form = "billet"
	tier_label = "III"
	tech_required = "industrial_smithing"
	skill_required = 5
	stacks = list(/obj/item/stack/rods = 2, /obj/item/stack/sheet/metal = 1)
	time = 30 SECONDS
	xp = 760
	difficulty = 4

/datum/forge_recipe/weapon/scythe
	id = "forge_scythe"
	name = "Кованая боевая коса"
	desc = "Длинная коса с усиленным лезвием. В двух руках оставляет глубокие раны."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/scythe
	required_form = "blade"
	tier_label = "III"
	tech_required = "industrial_smithing"
	skill_required = 5
	stacks = list(/obj/item/stack/rods = 2, /obj/item/stack/sheet/cloth = 1)
	time = 30 SECONDS
	xp = 760
	difficulty = 4

/datum/forge_recipe/tool/forge_pickaxe
	id = "forge_pickaxe"
	name = "Кованая кирка"
	desc = "Шахтёрская кирка из выбранного сплава. Качество ускоряет работу."
	category = FORGE_CATEGORY_TOOL
	product_type = /obj/item/pickaxe/forge
	tier_label = "I"
	skill_required = 2
	stacks = list(/obj/item/stack/rods = 1)
	time = 22 SECONDS
	xp = 360
	difficulty = 2

/datum/forge_recipe/tool/forge_shovel
	id = "forge_shovel"
	name = "Кованая лопата"
	desc = "Прочная лопата из выбранного сплава."
	category = FORGE_CATEGORY_TOOL
	product_type = /obj/item/shovel/forge
	tier_label = "0"
	skill_required = 1
	stacks = list(/obj/item/stack/rods = 1)
	time = 18 SECONDS
	xp = 280
	difficulty = 1

/datum/forge_recipe/tool/forge_sheath
	id = "forge_sheath"
	name = "Универсальные ножны"
	desc = "Кованые ножны для мечей из выбранного сплава. Вмещают мечи до двуручных; крупное оружие крепится в слот хранения надетой брони, куртки или скафандра."
	category = FORGE_CATEGORY_TOOL
	product_type = /obj/item/storage/belt/sabre/forge
	tier_label = "II"
	skill_required = 3
	stacks = list(/obj/item/stack/rods = 1, /obj/item/stack/sheet/leather = 3)
	time = 22 SECONDS
	xp = 520
	difficulty = 2

/datum/forge_recipe/armor/monoforged_helmet
	id = "monoforged_helmet"
	name = "Монолитный шлем"
	desc = "Шлем из цельного листа. Наследует цвет и защитные свойства материала."
	category = FORGE_CATEGORY_ARMOR
	product_type = /obj/item/clothing/head/helmet/forge
	ingot_cost = 2
	tier_label = "II"
	skill_required = 2
	stacks = list(
		/obj/item/stack/sheet/leather = 1,
		/obj/item/stack/sheet/cloth = 1,
	)
	reagents = list(/datum/reagent/carbon = 30)
	time = 24 SECONDS
	xp = 520
	difficulty = 2

/datum/forge_recipe/armor/monoforged_chest
	id = "monoforged_chest"
	name = "Монолитный нагрудник"
	desc = "Основной элемент комплекта Monoforged. Требует три слитка одного материала."
	category = FORGE_CATEGORY_ARMOR
	product_type = /obj/item/clothing/suit/armor/forge
	ingot_cost = 3
	tier_label = "III"
	skill_required = 3
	stacks = list(
		/obj/item/stack/sheet/leather = 5,
		/obj/item/stack/sheet/cloth = 5,
	)
	reagents = list(/datum/reagent/carbon = 30)
	time = 32 SECONDS
	xp = 720
	difficulty = 3

/datum/forge_recipe/armor/monoforged_gloves
	id = "monoforged_gloves"
	name = "Монолитные перчатки"
	desc = "Усиленные перчатки. Могут сохранить часть свойств исходной пары."
	category = FORGE_CATEGORY_ARMOR
	product_type = /obj/item/clothing/gloves/forge
	ingot_cost = 2
	tier_label = "II"
	skill_required = 2
	stacks = list(
		/obj/item/stack/sheet/leather = 2,
		/obj/item/stack/sheet/cloth = 2,
	)
	reagents = list(/datum/reagent/carbon = 30)
	components = list(/obj/item/clothing/gloves = 1)
	time = 24 SECONDS
	xp = 520
	difficulty = 2

/datum/forge_recipe/armor/monoforged_boots
	id = "monoforged_boots"
	name = "Монолитные ботинки"
	desc = "Тяжёлые ботинки из материала слитка. Могут сохранить часть свойств исходной пары."
	category = FORGE_CATEGORY_ARMOR
	product_type = /obj/item/clothing/shoes/forge
	ingot_cost = 2
	tier_label = "II"
	skill_required = 2
	stacks = list(
		/obj/item/stack/sheet/leather = 2,
		/obj/item/stack/sheet/cloth = 2,
	)
	reagents = list(/datum/reagent/carbon = 30)
	components = list(/obj/item/clothing/shoes = 1)
	time = 24 SECONDS
	xp = 520
	difficulty = 2

/datum/forge_recipe/armor/crusader_helmet
	id = "crusader_helmet"
	name = "Шлем крестоносца"
	desc = "Тяжёлый кованый шлем с узкими прорезями. Высокая защита от ударов и пуль."
	category = FORGE_CATEGORY_ARMOR
	product_type = /obj/item/clothing/head/helmet/forge/crusader
	ingot_cost = 2
	tier_label = "IV"
	tech_required = "industrial_smithing"
	skill_required = 5
	stacks = list(
		/obj/item/stack/sheet/leather = 2,
		/obj/item/stack/sheet/cloth = 1,
		/obj/item/stack/sheet/metal = 1,
	)
	reagents = list(/datum/reagent/carbon = 20)
	time = 30 SECONDS
	xp = 780
	difficulty = 4

/datum/forge_recipe/armor/crusader_chest
	id = "crusader_chest"
	name = "Кираса крестоносца"
	desc = "Тяжёлая кованая кираса с наплечниками и длинной юбкой. Защищает почти всё тело."
	category = FORGE_CATEGORY_ARMOR
	product_type = /obj/item/clothing/suit/armor/forge/crusader
	ingot_cost = 3
	tier_label = "IV"
	tech_required = "industrial_smithing"
	skill_required = 6
	stacks = list(
		/obj/item/stack/sheet/leather = 4,
		/obj/item/stack/sheet/cloth = 3,
		/obj/item/stack/sheet/metal = 2,
	)
	reagents = list(/datum/reagent/carbon = 30)
	time = 38 SECONDS
	xp = 920
	difficulty = 4

/datum/forge_recipe/armor/crusader_gloves
	id = "crusader_gloves"
	name = "Рукавицы крестоносца"
	desc = "Тяжёлые кованые рукавицы. Хорошо держат удары и жар."
	category = FORGE_CATEGORY_ARMOR
	product_type = /obj/item/clothing/gloves/forge/crusader
	ingot_cost = 2
	tier_label = "IV"
	tech_required = "industrial_smithing"
	skill_required = 5
	stacks = list(
		/obj/item/stack/sheet/leather = 2,
		/obj/item/stack/sheet/cloth = 1,
	)
	reagents = list(/datum/reagent/carbon = 20)
	time = 26 SECONDS
	xp = 700
	difficulty = 3

/datum/forge_recipe/armor/crusader_boots
	id = "crusader_boots"
	name = "Сабатоны крестоносца"
	desc = "Тяжёлые кованые сабатоны. Замедляют, но надёжно закрывают ноги."
	category = FORGE_CATEGORY_ARMOR
	product_type = /obj/item/clothing/shoes/forge/crusader
	ingot_cost = 2
	tier_label = "IV"
	tech_required = "industrial_smithing"
	skill_required = 5
	stacks = list(
		/obj/item/stack/sheet/leather = 2,
		/obj/item/stack/sheet/cloth = 1,
		/obj/item/stack/sheet/metal = 1,
	)
	reagents = list(/datum/reagent/carbon = 20)
	time = 26 SECONDS
	xp = 700
	difficulty = 3

/datum/forge_recipe/armor/knight_helmet
	id = "knight_helmet"
	name = "Рыцарский шлем"
	desc = "Классический кованый шлем. Наследует цвет и защитные свойства материала."
	category = FORGE_CATEGORY_ARMOR
	product_type = /obj/item/clothing/head/helmet/forge/knight
	ingot_cost = 2
	tier_label = "III"
	tech_required = "industrial_smithing"
	skill_required = 4
	stacks = list(
		/obj/item/stack/sheet/leather = 1,
		/obj/item/stack/sheet/cloth = 1,
		/obj/item/stack/sheet/metal = 1,
	)
	reagents = list(/datum/reagent/carbon = 20)
	time = 28 SECONDS
	xp = 700
	difficulty = 3

/datum/forge_recipe/armor/knight_chest
	id = "knight_chest"
	name = "Рыцарская кираса"
	desc = "Классическая кованая кираса. Наследует цвет и защитные свойства материала."
	category = FORGE_CATEGORY_ARMOR
	product_type = /obj/item/clothing/suit/armor/forge/knight
	ingot_cost = 3
	tier_label = "III"
	tech_required = "industrial_smithing"
	skill_required = 5
	stacks = list(
		/obj/item/stack/sheet/leather = 3,
		/obj/item/stack/sheet/cloth = 2,
		/obj/item/stack/sheet/metal = 1,
	)
	reagents = list(/datum/reagent/carbon = 20)
	time = 34 SECONDS
	xp = 820
	difficulty = 4

/datum/forge_recipe/armor/knight_gloves
	id = "knight_gloves"
	name = "Рыцарские перчатки"
	desc = "Кованые рыцарские перчатки. Материал задаёт цвет и прочность."
	category = FORGE_CATEGORY_ARMOR
	product_type = /obj/item/clothing/gloves/forge/knight
	ingot_cost = 2
	tier_label = "III"
	tech_required = "industrial_smithing"
	skill_required = 4
	stacks = list(
		/obj/item/stack/sheet/leather = 1,
		/obj/item/stack/sheet/cloth = 1,
	)
	reagents = list(/datum/reagent/carbon = 20)
	time = 24 SECONDS
	xp = 640
	difficulty = 3

/datum/forge_recipe/armor/knight_boots
	id = "knight_boots"
	name = "Рыцарские сабатоны"
	desc = "Кованые рыцарские сабатоны. Материал задаёт цвет и прочность."
	category = FORGE_CATEGORY_ARMOR
	product_type = /obj/item/clothing/shoes/forge/knight
	ingot_cost = 2
	tier_label = "III"
	tech_required = "industrial_smithing"
	skill_required = 4
	stacks = list(
		/obj/item/stack/sheet/leather = 1,
		/obj/item/stack/sheet/cloth = 1,
		/obj/item/stack/sheet/metal = 1,
	)
	reagents = list(/datum/reagent/carbon = 20)
	time = 24 SECONDS
	xp = 640
	difficulty = 3


/datum/forge_recipe/unique/star_breaker
	id = "star_breaker"
	name = "Star Breaker"
	blueprint_required = TRUE
	desc = "Клинок бесконечности. Требует неактивированный кристалл Колосса, стабилизированное ядро блюспейс-аномалии и блюспейс-слиток."
	category = FORGE_CATEGORY_UNIQUE
	product_type = /obj/item/melee/forge/star_breaker
	required_material_id = "bluespace"
	tier_label = "VI"
	tech_required = "advanced_metallurgy"
	tech_label = "Продвинутая металлургия"
	skill_required = 8
	reagents = list(/datum/reagent/bluespace = 100)
	components = list(
		/obj/item/forge_component/colossus_crystal = 1,
		/obj/item/assembly/signaler/anomaly/bluespace = 1,
	)
	time = 45 SECONDS
	xp = 5000
	difficulty = 5
	unique = TRUE

/datum/forge_recipe/unique/blob_helmet
	id = "blob_helmet"
	name = "Спороносный шлем"
	desc = "Шлем, выращенный вокруг фрагмента ядра блоба. Распыляет лечебные споры при ношении."
	category = FORGE_CATEGORY_UNIQUE
	product_type = /obj/item/clothing/head/helmet/forge/blob
	tier_label = "IV"
	tech_required = "industrial_smithing"
	tech_label = "Промышленная кузнечная инженерия"
	skill_required = 6
	components = list(/obj/item/forge_component/blob_core = 1)
	time = 40 SECONDS
	xp = 3500
	difficulty = 4
	unique = TRUE

/datum/forge_recipe/unique/dragon_thruster
	id = "dragon_thruster"
	name = "Реактивный модуль «Крыло дракона»"
	desc = "Модуль MOD-костюма, чьи двигатели усилены чешуёй космического дракона."
	category = FORGE_CATEGORY_UNIQUE
	product_type = /obj/item/mod/module/jetpack/forge_dragon
	required_material_id = "titanographite"
	tier_label = "V"
	tech_required = "industrial_smithing"
	tech_label = "Промышленная кузнечная инженерия"
	skill_required = 7
	components = list(/obj/item/forge_component/dragon_scale = 2)
	reagents = list(/datum/reagent/bluespace = 20)
	time = 42 SECONDS
	xp = 4500
	difficulty = 5
	unique = TRUE

/datum/forge_recipe/unique/supermatter_hammer
	id = "supermatter_hammer"
	name = "Молот Повелителя СМ"
	desc = "Утилитарный тяжёлый молот с осколком суперматерии в сердцевине."
	category = FORGE_CATEGORY_UNIQUE
	product_type = /obj/item/melee/forge/supermatter_hammer
	required_material_id = "military_steel"
	tier_label = "VI"
	tech_required = "advanced_metallurgy"
	tech_label = "Продвинутая металлургия"
	skill_required = 8
	components = list(/obj/item/forge_component/sm_shard = 1)
	reagents = list(/datum/reagent/toxin/plasma = 20)
	time = 45 SECONDS
	xp = 5000
	difficulty = 5
	unique = TRUE

/datum/forge_recipe/unique/living_sword
	id = "living_sword"
	name = "Живой меч"
	blueprint_required = TRUE
	desc = "Клинок, выращенный из спор уничтоженного бутона разросшейся лозы."
	category = FORGE_CATEGORY_UNIQUE
	product_type = /obj/item/melee/forge/living_sword
	tier_label = "IV"
	tech_required = "industrial_smithing"
	tech_label = "Промышленная кузнечная инженерия"
	skill_required = 6
	components = list(/obj/item/forge_component/vine_spore = 1)
	reagents = list(/datum/reagent/forge_stabilizer = 10)
	time = 38 SECONDS
	xp = 4000
	difficulty = 4
	unique = TRUE

/datum/forge_recipe/unique/komar_knife
	id = "komar_knife"
	name = "Финка Комара"
	blueprint_required = TRUE
	desc = "Восстановленный клинок из сломанной финки НКВД."
	category = FORGE_CATEGORY_UNIQUE
	product_type = /obj/item/melee/forge/komar_knife
	required_material_id = "military_steel"
	tier_label = "VI"
	tech_required = "advanced_metallurgy"
	tech_label = "Продвинутая металлургия"
	skill_required = 7
	components = list(/obj/item/forge_component/broken_knife = 1)
	reagents = list(/datum/reagent/forge_stabilizer = 10)
	time = 40 SECONDS
	xp = 4500
	difficulty = 5
	unique = TRUE

/datum/forge_recipe/unique/phase_blade
	id = "phase_blade"
	name = "Клинок изменённой аномалией"
	desc = "Клинок, стабилизированный фрагментом аномалии, изменявшей окружающую среду."
	category = FORGE_CATEGORY_UNIQUE
	product_type = /obj/item/melee/forge/phase_blade
	required_material_id = "argentai"
	tier_label = "V"
	tech_required = "advanced_metallurgy"
	tech_label = "Продвинутая металлургия"
	skill_required = 7
	components = list(/obj/item/forge_component/anomaly_fragment = 1)
	reagents = list(/datum/reagent/bluespace = 20, /datum/reagent/forge_stabilizer = 10)
	time = 42 SECONDS
	xp = 4500
	difficulty = 5
	unique = TRUE

/datum/forge_recipe/unique/molot_maul
	id = "molot_maul"
	name = "Гравитационная кувалда «Молот»"
	blueprint_required = TRUE
	desc = "Кузнечный шедевр с осколком суперматерии. Отбрасывает цели и гнёт пространство."
	category = FORGE_CATEGORY_UNIQUE
	product_type = /obj/item/melee/forge/molot_maul
	required_material_id = "military_steel"
	required_form = "billet"
	tier_label = "VI"
	tech_required = "advanced_metallurgy"
	tech_label = "Продвинутая металлургия"
	skill_required = 8
	purity_required = 1
	components = list(/obj/item/forge_component/sm_shard = 1)
	reagents = list(/datum/reagent/bluespace = 20, /datum/reagent/forge_stabilizer = 10)
	time = 45 SECONDS
	xp = 5200
	difficulty = 5
	unique = TRUE


/datum/forge_recipe/masterwork_gamble
	id = "masterwork_gamble"
	name = "Мастерская лотерея"
	desc = "Закрытая форма мастера. Из очищенного слитка выплавляется случайное кованое изделие."
	category = FORGE_CATEGORY_UNIQUE
	product_type = /obj/item/melee/forge/knife
	required_form = "ingot"
	tier_label = "VI"
	tech_required = "advanced_metallurgy"
	tech_label = "Продвинутая металлургия"
	skill_required = 20
	purity_required = FORGE_PURITY_MAX
	ingot_cost = 1
	random_product = TRUE
	random_products = list(
		/obj/item/melee/forge/bastard_sword,
		/obj/item/melee/forge/falchion,
		/obj/item/melee/forge/knife,
		/obj/item/melee/forge/hammer_axe,
		/obj/item/melee/forge/telescopic_spear,
		/obj/item/clothing/head/helmet/forge,
		/obj/item/clothing/suit/armor/forge,
		/obj/item/clothing/gloves/forge,
		/obj/item/clothing/shoes/forge,
		/obj/item/pickaxe/forge,
		/obj/item/shovel/forge,
	)
	time = 26 SECONDS
	xp = 900
	difficulty = 4

/datum/forge_recipe/upgrade_speed
	id = "forge_upgrade_speed"
	name = "Модуль привода"
	desc = "Сменный привод для кузнечного оборудования. Ускоряет рабочий цикл."
	category = FORGE_CATEGORY_TOOL
	product_type = /obj/item/forge_upgrade/speed
	required_form = "ingot"
	tier_label = "II"
	tech_required = "industrial_smithing"
	tech_label = "Промышленная кузнечная инженерия"
	skill_required = 4
	ingot_cost = 1
	stacks = list(/obj/item/stack/sheet/metal = 2)
	components = list(/obj/item/stock_parts/manipulator = 1)
	time = 22 SECONDS
	xp = 600
	difficulty = 2

/datum/forge_recipe/upgrade_precision
	id = "forge_upgrade_precision"
	name = "Модуль стабилизатора"
	desc = "Стабилизатор рабочей зоны. Расширяет точные зоны и повышает качество обработки."
	category = FORGE_CATEGORY_TOOL
	product_type = /obj/item/forge_upgrade/precision
	required_form = "ingot"
	tier_label = "III"
	tech_required = "industrial_smithing"
	tech_label = "Промышленная кузнечная инженерия"
	skill_required = 5
	ingot_cost = 1
	stacks = list(/obj/item/stack/sheet/mineral/silver = 2)
	components = list(/obj/item/stock_parts/micro_laser = 1)
	time = 24 SECONDS
	xp = 700
	difficulty = 3

/datum/forge_recipe/upgrade_capacity
	id = "forge_upgrade_capacity"
	name = "Модуль резервуара"
	desc = "Дополнительный резервуар для кузнечного оборудования. Увеличивает запасы топлива, реагентов и воды."
	category = FORGE_CATEGORY_TOOL
	product_type = /obj/item/forge_upgrade/capacity
	required_form = "ingot"
	tier_label = "II"
	tech_required = "industrial_smithing"
	tech_label = "Промышленная кузнечная инженерия"
	skill_required = 4
	ingot_cost = 1
	stacks = list(/obj/item/stack/sheet/metal = 2)
	components = list(/obj/item/stock_parts/matter_bin = 1)
	time = 22 SECONDS
	xp = 600
	difficulty = 2

/datum/forge_recipe/upgrade_heating
	id = "forge_upgrade_heating"
	name = "Стабилизатор нагрева"
	desc = "Термостабилизатор печи. Запускает плавку с 500°C, усиливает поддув горна и замедляет остывание."
	category = FORGE_CATEGORY_TOOL
	product_type = /obj/item/forge_upgrade/heating
	required_form = "ingot"
	tier_label = "II"
	skill_required = 4
	ingot_cost = 1
	stacks = list(/obj/item/stack/sheet/metal = 2)
	components = list(/obj/item/stock_parts/capacitor = 1)
	time = 22 SECONDS
	xp = 600
	difficulty = 2

/datum/forge_recipe/unique/forge_module_tool
	id = "forge_module_tool"
	name = "Модуль ускорения инструмента"
	desc = "Тонкая кузнечная вставка для инструментов. Ускоряет работу джавсов, хирургических мультитулов и другого снаряжения на 33%."
	category = FORGE_CATEGORY_UNIQUE
	product_type = /obj/item/forge_module/tool_upgrade
	required_form = "ingot"
	tier_label = "V"
	tech_required = "advanced_metallurgy"
	tech_label = "Продвинутая металлургия"
	skill_required = 10
	ingot_cost = 1
	components = list(/obj/item/forge_component/anomaly_fragment = 1)
	reagents = list(/datum/reagent/forge_stabilizer = 10)
	time = 34 SECONDS
	xp = 2400
	difficulty = 4
	unique = TRUE

/datum/forge_recipe/unique/forge_module_battery
	id = "forge_module_battery"
	name = "Модуль подзарядки энергооружия"
	desc = "Кузнечная вставка для энергетического оружия. Медленно восстанавливает заряд ячейки, пока оружие находится при владельце."
	category = FORGE_CATEGORY_UNIQUE
	product_type = /obj/item/forge_module/battery
	required_form = "ingot"
	tier_label = "V"
	tech_required = "advanced_metallurgy"
	tech_label = "Продвинутая металлургия"
	skill_required = 10
	ingot_cost = 1
	components = list(/obj/item/forge_component/sm_shard = 1)
	reagents = list(/datum/reagent/bluespace = 20)
	time = 34 SECONDS
	xp = 2400
	difficulty = 4
	unique = TRUE

/datum/forge_recipe/relic_pickaxe
	id = "relic_pickaxe"
	name = "Реликтовая кирка"
	desc = "Расколотая головка кирки, найденная в породе, получает новую рукоять и вторую жизнь."
	category = FORGE_CATEGORY_UNIQUE
	product_type = /obj/item/pickaxe/forge/relic
	required_form = "ingot"
	tier_label = "III"
	tech_required = "industrial_smithing"
	tech_label = "Промышленная кузнечная инженерия"
	skill_required = 7
	purity_required = 1
	ingot_cost = 1
	stacks = list(/obj/item/stack/sheet/metal = 2)
	components = list(/obj/item/forge_component/broken_pickaxe_head = 1)
	time = 30 SECONDS
	xp = 1800
	difficulty = 3

/datum/forge_recipe/relic_shovel
	id = "relic_shovel"
	name = "Реликтовая лопата"
	desc = "Расколотое полотно старой лопаты можно заново посадить на рукоять и отковать кромку."
	category = FORGE_CATEGORY_UNIQUE
	product_type = /obj/item/shovel/forge/relic
	required_form = "ingot"
	tier_label = "III"
	tech_required = "industrial_smithing"
	tech_label = "Промышленная кузнечная инженерия"
	skill_required = 7
	purity_required = 1
	ingot_cost = 1
	stacks = list(/obj/item/stack/sheet/metal = 2)
	components = list(/obj/item/forge_component/broken_shovel_blade = 1)
	time = 30 SECONDS
	xp = 1800
	difficulty = 3

/datum/forge_recipe/relic_harpoon
	id = "relic_harpoon"
	name = "Восстановленный гарпун"
	desc = "Выловленный наконечник гарпуна насаживается на новое древко и превращается в метательное оружие."
	category = FORGE_CATEGORY_UNIQUE
	product_type = /obj/item/melee/forge/harpoon
	required_form = "ingot"
	tier_label = "III"
	tech_required = "industrial_smithing"
	tech_label = "Промышленная кузнечная инженерия"
	skill_required = 7
	purity_required = 1
	ingot_cost = 1
	stacks = list(/obj/item/stack/sheet/cloth = 2)
	components = list(/obj/item/forge_component/broken_harpoon_tip = 1)
	time = 30 SECONDS
	xp = 1800
	difficulty = 3

/datum/forge_recipe/lava_chest
	id = "lava_chest"
	name = "Лавовый нагрудник"
	desc = "Оплавленная пластина лавового демона становится основой тяжёлого жаропрочного нагрудника."
	category = FORGE_CATEGORY_UNIQUE
	product_type = /obj/item/clothing/suit/armor/forge/lava
	required_form = "ingot"
	tier_label = "V"
	tech_required = "advanced_metallurgy"
	tech_label = "Продвинутая металлургия"
	skill_required = 9
	purity_required = 1
	ingot_cost = 1
	stacks = list(/obj/item/stack/sheet/metal = 2, /obj/item/stack/sheet/mineral/silver = 1)
	components = list(/obj/item/forge_component/lava_plate = 1)
	time = 36 SECONDS
	xp = 2400
	difficulty = 4
