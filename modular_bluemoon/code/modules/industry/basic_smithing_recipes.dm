/// базовые рецепты старой наковальни

/datum/forge_recipe/basic/hammer
	id = "basic_hammer"
	name = "Кузнечный молот"
	desc = "Классический кузнечный молот. Годится и как инструмент, и как оружие."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/smith_hammer
	required_form = "billet"
	tier_label = "II"
	skill_required = 3
	stacks = list(/obj/item/stack/rods = 1)
	time = 24 SECONDS
	xp = 520
	difficulty = 2

/datum/forge_recipe/basic/coghead_club
	id = "basic_coghead_club"
	name = "Клюшка с шестернёй"
	desc = "Тяжёлая дубина с навершием в виде шестерни. Простое, но злое оружие."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/coghead_club
	required_form = "billet"
	tier_label = "II"
	skill_required = 4
	stacks = list(/obj/item/stack/rods = 1, /obj/item/stack/sheet/metal = 1)
	time = 28 SECONDS
	xp = 620
	difficulty = 3

/datum/forge_recipe/basic/javelin
	id = "basic_javelin"
	name = "Джавелин"
	desc = "Двуручное метательное копьё. Тяжёлое, но летит далеко."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/javelin
	required_form = "blade"
	tier_label = "III"
	skill_required = 5
	stacks = list(/obj/item/stack/rods = 2)
	time = 32 SECONDS
	xp = 760
	difficulty = 4

/datum/forge_recipe/basic/pike
	id = "basic_pike"
	name = "Пика"
	desc = "Очень длинное копьё с увеличенной дистанцией удара."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/pike
	required_form = "blade"
	tier_label = "III"
	skill_required = 5
	stacks = list(/obj/item/stack/rods = 3)
	time = 34 SECONDS
	xp = 800
	difficulty = 4

/datum/forge_recipe/basic/prospector
	id = "basic_prospector"
	name = "Шахтёрский проспектор"
	desc = "Кирка-сканер для поиска руды. Качество увеличивает радиус и скорость сканирования."
	category = FORGE_CATEGORY_TOOL
	product_type = /obj/item/mining_scanner/prospector
	required_form = "ingot"
	tier_label = "II"
	skill_required = 3
	stacks = list(/obj/item/stack/rods = 1, /obj/item/stack/sheet/glass = 1)
	time = 26 SECONDS
	xp = 480
	difficulty = 3

/datum/forge_recipe/basic/gladius
	id = "basic_gladius"
	name = "Гладиус"
	desc = "Короткий прямой меч. Быстрый и удобный в тесном бою."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/gladius
	required_form = "blade"
	tier_label = "II"
	skill_required = 3
	stacks = list(/obj/item/stack/rods = 1)
	time = 24 SECONDS
	xp = 560
	difficulty = 3

/datum/forge_recipe/basic/scimitar
	id = "basic_scimitar"
	name = "Скимитар"
	desc = "Изогнутый клинок с широкой режущей кромкой."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/scimitar
	required_form = "blade"
	tier_label = "III"
	skill_required = 4
	stacks = list(/obj/item/stack/rods = 1)
	time = 26 SECONDS
	xp = 620
	difficulty = 3

/datum/forge_recipe/basic/wakizashi
	id = "basic_wakizashi"
	name = "Вакидзаси"
	desc = "Короткий японский клинок с хорошим парированием."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/wakizashi
	required_form = "blade"
	tier_label = "III"
	skill_required = 4
	stacks = list(/obj/item/stack/rods = 1)
	time = 26 SECONDS
	xp = 640
	difficulty = 3

/datum/forge_recipe/basic/sabre
	id = "basic_sabre"
	name = "Сабля"
	desc = "Кавалерийская сабля с хорошим пробитием и парированием."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/sabre
	required_form = "blade"
	tier_label = "III"
	skill_required = 4
	stacks = list(/obj/item/stack/rods = 1)
	time = 26 SECONDS
	xp = 640
	difficulty = 3

/datum/forge_recipe/basic/dagger
	id = "basic_dagger"
	name = "Кинжал"
	desc = "Маленький кованый кинжал. Помещается на пояс и быстро бьёт."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/dagger
	required_form = "blade"
	tier_label = "I"
	skill_required = 2
	stacks = list(/obj/item/stack/rods = 1)
	time = 20 SECONDS
	xp = 340
	difficulty = 2

/datum/forge_recipe/basic/broadsword
	id = "basic_broadsword"
	name = "Палаш"
	desc = "Широкий двуручный меч. Тяжёлый, но сносит всё на пути."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/broadsword
	required_form = "blade"
	tier_label = "III"
	skill_required = 5
	stacks = list(/obj/item/stack/rods = 2)
	time = 32 SECONDS
	xp = 780
	difficulty = 4

/datum/forge_recipe/basic/zweihander
	id = "basic_zweihander"
	name = "Цвайхандер"
	desc = "Огромный двуручный меч. Медленный, но чудовищно сильный в двух руках."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/zweihander
	required_form = "blade"
	tier_label = "IV"
	skill_required = 6
	stacks = list(/obj/item/stack/rods = 3)
	time = 36 SECONDS
	xp = 900
	difficulty = 5

/datum/forge_recipe/basic/katana
	id = "basic_katana"
	name = "Нодати"
	desc = "Длинный двуручный японский клинок с хорошим парированием."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/nodachi
	required_form = "blade"
	tier_label = "III"
	skill_required = 5
	stacks = list(/obj/item/stack/rods = 2)
	time = 32 SECONDS
	xp = 800
	difficulty = 4

/datum/forge_recipe/basic/halberd
	id = "basic_halberd"
	name = "Алебарда"
	desc = "Древковое оружие с топором и крюком. Сильно в двух руках."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/halberd
	required_form = "billet"
	tier_label = "IV"
	skill_required = 6
	stacks = list(/obj/item/stack/rods = 3)
	time = 36 SECONDS
	xp = 900
	difficulty = 5

/datum/forge_recipe/basic/glaive
	id = "basic_glaive"
	name = "Глефа"
	desc = "Длинное древковое оружие с широким лезвием."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/forge/glaive
	required_form = "billet"
	tier_label = "IV"
	skill_required = 6
	stacks = list(/obj/item/stack/rods = 3)
	time = 36 SECONDS
	xp = 880
	difficulty = 5

/datum/forge_recipe/basic/stundildo
	id = "basic_stundildo"
	name = "Шок-дубина"
	desc = "Кованая дубина с электрошоком. Собирается вокруг старой шоковой дубины."
	category = FORGE_CATEGORY_WEAPON
	product_type = /obj/item/melee/baton/stunsword/smithed
	required_form = "billet"
	forbid_stamina_only = TRUE
	tier_label = "II"
	skill_required = 4
	stacks = list(/obj/item/stack/rods = 1, /obj/item/stack/sheet/metal = 1)
	components = list(/obj/item/melee/baton/cattleprod = 1)
	time = 30 SECONDS
	xp = 640
	difficulty = 4

/datum/forge_recipe/basic/coiled_sword
	id = "basic_coiled_sword"
	name = "Витой меч"
	desc = "Странный клинок из витого металла. Раскрывает силу в лаве и вулканическом пепле."
	category = FORGE_CATEGORY_UNIQUE
	product_type = /obj/item/melee/smith/coiled_sword
	required_form = "blade"
	forbid_stamina_only = TRUE
	tier_label = "IV"
	skill_required = 6
	ingot_cost = 2
	purity_required = FORGE_PURITY_MAX
	stacks = list(/obj/item/stack/ore/glass/basalt = 10)
	time = 40 SECONDS
	xp = 1800
	difficulty = 5
	unique = TRUE
