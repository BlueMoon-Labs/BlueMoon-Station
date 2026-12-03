
GLOBAL_LIST_INIT(forge_materials, init_forge_materials())

/proc/init_forge_materials()
	. = list()
	for(var/material_path in subtypesof(/datum/forge_material))
		if(material_path == /datum/forge_material)
			continue
		var/datum/forge_material/material = new material_path()
		if(material.id)
			.[material.id] = material

/proc/get_forge_material(material_id)
	return GLOB.forge_materials[material_id]

/proc/forge_quality_name(quality)
	switch(quality)
		if(-100 to -1)
			return "Дефектный"
		if(0)
			return "Обычный"
		if(1)
			return "Качественный"
		if(2)
			return "Отличный"
		if(3)
			return "Мастерский"
		else
			return "Легендарный"

/proc/forge_quality_item_name(quality)
	switch(quality)
		if(-100 to -1)
			return "Defective"
		if(0)
			return "Common"
		if(1)
			return "Quality"
		if(2)
			return "Excellent"
		if(3)
			return "Masterwork"
		else
			return "Legendary"

/proc/forge_quality_color(quality)
	switch(quality)
		if(-100 to -1)
			return "#ff6b6b"
		if(0)
			return "#c8c8c8"
		if(1)
			return "#8ee08e"
		if(2)
			return "#6fb7ff"
		if(3)
			return "#d59bff"
		else
			return "#ffd166"

/proc/forge_quality_cap(skill)
	if(skill >= 20)
		return 4
	if(skill >= 12)
		return 3
	if(skill >= 6)
		return 2
	return 1

/proc/forge_quality_cap_name(skill)
	return forge_quality_name(forge_quality_cap(skill))

/proc/forge_purity_name(purity)
	switch(clamp(purity, 0, FORGE_PURITY_MAX))
		if(0)
			return "сырой"
		if(1)
			return "очищенный"
		else
			return "дважды очищенный"

/proc/forge_purity_item_name(purity)
	switch(clamp(purity, 0, FORGE_PURITY_MAX))
		if(0)
			return "raw"
		if(1)
			return "refined"
		else
			return "double-refined"

/proc/forge_form_item_name(form)
	switch(form)
		if("billet")
			return "billet"
		if("blade")
			return "blade"
		else
			return "ingot"

/proc/forge_form_name(form)
	switch(form)
		if("billet")
			return "брусок"
		if("blade")
			return "клинок"
		else
			return "слиток"

/proc/forge_form_title(form)
	switch(form)
		if("billet")
			return "Брусок"
		if("blade")
			return "Клинок"
		else
			return "Слиток"

/proc/forge_product_quality(skill, blank_quality, stage_score, assembly_score, combo_bonus, quench_bonus)
	var/quality = round(blank_quality / 2) + stage_score + assembly_score + combo_bonus + quench_bonus
	return clamp(quality, FORGE_QUALITY_MIN, min(FORGE_QUALITY_MAX, forge_quality_cap(skill)))

/proc/forge_quality_from_pour(result)
	switch(result)
		if(2)
			return 2
		if(1)
			return 1
		if(0)
			return 0
		else
			return -1

/datum/forge_material
	var/id = ""
	var/name = "Неизвестный сплав"
	var/prefix = "Неизвестный"
	var/item_name = "Unknown Alloy"
	var/item_prefix = "Unknown"
	var/genitive = "неизвестного сплава"
	var/desc = ""
	var/tier = 0
	var/tier_label = "0"
	var/material_path = /datum/material/iron
	var/color = "#878687"

	var/damage_mult = 1
	var/armor_mult = 1
	var/penetration_mult = 1
	var/stamina_only = FALSE

	var/magic_armor = 0
	var/laser_armor = 0
	var/electric_weakness = 0

	var/radiation = 0
	var/glow_color
	var/glow_range = 0

	var/special = ""

/datum/forge_material/polymer
	id = "polymer"
	name = "Полимерный пластик"
	prefix = "Полимерный"
	item_name = "Polymer Plastic"
	item_prefix = "Polymer"
	genitive = "полимерного пластика"
	desc = "Плотно спрессованный брикет из переработанного или первичного пластика."
	tier = 0
	tier_label = "0"
	material_path = /datum/material/plastic
	color = "#d7dde2"
	damage_mult = 0.3
	stamina_only = TRUE
	special = "stamina"

/datum/forge_material/iron
	id = "iron"
	name = "Железо"
	prefix = "Железный"
	item_name = "Iron"
	item_prefix = "Iron"
	genitive = "железного"
	desc = "Грубый, пористый брусок тёмно-серого металла. Классика без особых преимуществ."
	tier = 0
	tier_label = "0"
	material_path = /datum/material/iron
	color = "#878687"
	damage_mult = 0.9

/datum/forge_material/plasteel
	id = "plasteel"
	name = "Пласталь"
	prefix = "Пласталевый"
	item_name = "Plasteel"
	item_prefix = "Plasteel"
	genitive = "пласталевого"
	desc = "Сверхплотный композитный слиток с аномальной прочностью и остротой."
	tier = 3
	tier_label = "III"
	material_path = /datum/material/alloy/plasteel
	color = "#706374"
	damage_mult = 1.2
	armor_mult = 1.2
	penetration_mult = 1.2

/datum/forge_material/silver
	id = "silver"
	name = "Серебро"
	prefix = "Серебряный"
	item_name = "Silver"
	item_prefix = "Silver"
	genitive = "серебряного"
	desc = "Холодный, жидкий блеск настоящего серебра. Хорошо защищает от магии."
	tier = 2
	tier_label = "II"
	material_path = /datum/material/silver
	color = "#d5d8e8"
	damage_mult = 1
	magic_armor = 10
	special = "silver"

/datum/forge_material/gold
	id = "gold"
	name = "Золото"
	prefix = "Золотой"
	item_name = "Gold"
	item_prefix = "Gold"
	genitive = "золотого"
	desc = "Универсальный эквивалент богатства и власти. Отлично проводит ток."
	tier = 1
	tier_label = "I"
	material_path = /datum/material/gold
	color = "#ffd34d"
	damage_mult = 1
	armor_mult = 1
	electric_weakness = 25
	special = "gold"

/datum/forge_material/argentai
	id = "argentai"
	name = "Аргентай"
	prefix = "Аргентайский"
	item_name = "Argentai"
	item_prefix = "Argentai"
	genitive = "аргентайского"
	desc = "Особый сплав Nanotrasen, тускло светящийся голубоватым светом. Лучший выбор для охоты на нечисть."
	tier = 5
	tier_label = "V"
	material_path = /datum/material/silver
	color = "#b8c8ff"
	damage_mult = 1.5
	armor_mult = 1.1
	penetration_mult = 1.2
	glow_color = "#8db7ff"
	glow_range = 1
	special = "occult"

/datum/forge_material/uranium
	id = "uranium"
	name = "Уран"
	prefix = "Урановый"
	item_name = "Uranium"
	item_prefix = "Uranium"
	genitive = "уранового"
	desc = "Тяжёлый, мутный брусок, постоянно излучающий радиацию. При ударе впрыскивает уран."
	tier = 1
	tier_label = "I"
	material_path = /datum/material/uranium
	color = "#30ed1a"
	damage_mult = 1
	radiation = 0.5
	glow_color = "#4cff38"
	glow_range = 1
	special = "uranium"

/datum/forge_material/titanographite
	id = "titanographite"
	name = "Титанографит"
	prefix = "Титанографитовый"
	item_name = "Titanographite"
	item_prefix = "Titanographite"
	genitive = "титанографитового"
	desc = "Неестественно холодный и лёгкий сплав. Обладает высокой термо- и лазерной стойкостью."
	tier = 5
	tier_label = "V"
	material_path = /datum/material/titanium
	color = "#1a1a1a"
	damage_mult = 1.1
	armor_mult = 1.2
	laser_armor = 10

/datum/forge_material/military_steel
	id = "military_steel"
	name = "Армейская сталь"
	prefix = "Армейский"
	item_name = "Military Steel"
	item_prefix = "Military Steel"
	genitive = "армейской стали"
	desc = "Суть утилитарной мощи. Лучший сплав для оружия, увеличивающий шанс тяжёлых травм."
	tier = 6
	tier_label = "VI"
	material_path = /datum/material/iron
	color = "#4a4a50"
	damage_mult = 1.3
	armor_mult = 1.1
	penetration_mult = 1.3
	special = "wounding"

/datum/forge_material/bananium
	id = "bananium"
	name = "Бананиум"
	prefix = "Бананиумный"
	item_name = "Bananium"
	item_prefix = "Bananium"
	genitive = "бананиумного"
	desc = "Оскорбление законам физики. При ударе роняет противника и оглушает."
	tier = 0
	tier_label = "0"
	material_path = /datum/material/bananium
	color = "#f0e000"
	damage_mult = 0.5
	armor_mult = 0.7
	special = "bananium"

/datum/forge_material/bluespace
	id = "bluespace"
	name = "Стабилизированный блюспейс"
	prefix = "Блюспейс"
	item_name = "Stabilized Bluespace"
	item_prefix = "Bluespace"
	genitive = "стабилизированного блюспейса"
	desc = "Дыра в кармане реальности, залатанная при помощи другой аномалии."
	tier = 6
	tier_label = "VI"
	material_path = /datum/material/bluespace
	color = "#77d9ff"
	damage_mult = 1.2
	armor_mult = 1
	penetration_mult = 1.2
	glow_color = "#77d9ff"
	glow_range = 1
	special = "bluespace"
