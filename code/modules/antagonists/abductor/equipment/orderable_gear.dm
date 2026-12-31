GLOBAL_LIST_INIT(abductor_gear, subtypesof(/datum/abductor_gear))

/datum/abductor_gear
	/// Name of the gear
	var/name = "Generic Abductor Gear"
	/// Description of the gear
	var/description = "Общее описание."
	/// Unique ID of the gear
	var/id = "abductor_generic"
	/// Credit cost of the gear
	var/cost = 1
	/// Build path of the gear itself
	var/build_path = null
	/// Category of the gear
	var/category = "Basic Gear"

/datum/abductor_gear/agent_helmet
	name = "Agent Helmet"
	description = "Похищайте со стилем — колючим стилем. Защищает от цифрового отслеживания."
	id = "agent_helmet"
	build_path = /obj/item/clothing/head/helmet/abductor

/datum/abductor_gear/agent_vest
	name = "Agent Vest"
	description = "Жилет с продвинутой системой маскировки. Имеет два режима: боевой и скрытный."
	id = "agent_vest"
	build_path = /obj/item/clothing/suit/armor/abductor/vest

/datum/abductor_gear/radio_silencer
	name = "Radio Silencer"
	description = "Компактное устройство для отключения средств связи."
	id = "radio_silencer"
	build_path = /obj/item/abductor/silencer

/datum/abductor_gear/science_tool
	name = "Science Tool"
	description = "Двухрежимный инструмент для захвата образцов и сканирования внешности. Сканировать можно через камеры."
	id = "science_tool"
	build_path = /obj/item/abductor/gizmo

/datum/abductor_gear/advanced_baton
	name = "Advanced Baton"
	description = "Четырёхрежимная дубинка для обездвиживания и сдерживания подопытных."
	id = "advanced_baton"
	cost = 2
	build_path = /obj/item/abductor/baton //does not exist?

/datum/abductor_gear/superlingual_matrix
	name = "Superlingual Matrix"
	description = "Загадочное устройство для мгновенной связи между пользователями. Впечатляет, пока вам не понадобится поесть."
	id = "superlingual_matrix"
	build_path = /obj/item/organ/tongue/abductor
	category = "Advanced Gear"

/datum/abductor_gear/mental_interface
	name = "Mental Interface Device"
	description = "Двухрежимное устройство для прямой связи с разумом. Позволяет отправить сообщение цели \
			или приказать подопытному с заряженной железой выполнить команду."
	id = "mental_interface"
	cost = 2
	build_path = /obj/item/abductor/mind_device
	category = "Advanced Gear"

/datum/abductor_gear/reagent_synthesizer
	name = "Reagent Synthesizer"
	description = "Синтезирует различные реагенты из протоматерии."
	id = "reagent_synthesizer"
	cost = 2
	build_path = /obj/item/abductor_machine_beacon/chem_dispenser
	category = "Advanced Gear"

/datum/abductor_gear/shrink_ray
	name = "Shrink Ray Blaster"
	description = "Жуткая инопланетная технология усиливает магнитное притяжение атомов в небольшой области и временно уменьшает предметы. \
			Или это просто космическая магия. Как бы то ни было, вещи становятся меньше."
	id = "shrink_ray"
	cost = 2
	build_path = /obj/item/gun/energy/shrink_ray
	category = "Advanced Gear"
