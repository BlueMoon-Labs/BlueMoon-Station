/** Открывает изготовление улучшенных нейропроцессоров. */
/datum/techweb_node/ai_cpu_advanced
	id = "ai_cpu_advanced"
	display_name = "Продвинутые нейропроцессоры"
	description = "Высокоэффективное производство значительно ускоряет нейропроцессоры ценой повышенного энергопотребления."
	design_ids = list("cpu_advanced")
	prereq_ids = list("high_efficiency", "ai_hardware")
	research_costs = list(TECHWEB_POINT_TYPE_AI = 80)
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)

/** Открывает изготовление экспериментальных нейропроцессоров. */
/datum/techweb_node/ai_cpu_experimental
	id = "ai_cpu_experimental"
	display_name = "Экспериментальные нейропроцессоры"
	description = "Небольшие изменения позволяют использовать ранее отбракованные нейропроцессоры. Они потребляют больше энергии, но лучше поддаются разгону."
	design_ids = list("cpu_experimental")
	prereq_ids = list("ai_cpu_advanced")
	research_costs = list(TECHWEB_POINT_TYPE_AI = 120)
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)

/** Открывает изготовление блюспейс-нейропроцессоров. */
/datum/techweb_node/ai_cpu_bluespace
	id = "ai_cpu_bluespace"
	display_name = "Блюспейс-нейропроцессоры"
	description = "Блюспейс-технологии позволяют производить сверхбыстрые нейропроцессоры с очень высоким энергопотреблением."
	design_ids = list("cpu_bluespace")
	prereq_ids = list("ai_cpu_advanced", "practical_bluespace")
	research_costs = list(TECHWEB_POINT_TYPE_AI = 200)
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)

/** Открывает изготовление RAM на 2 ТБ. */
/datum/techweb_node/ai_ram_high_cap
	id = "ai_ram_high_cap"
	display_name = "Модули памяти высокой ёмкости"
	description = "Улучшения производства памяти повышают плотность хранения данных."
	design_ids = list("ram2")
	prereq_ids = list("high_efficiency", "ai_hardware")
	research_costs = list(TECHWEB_POINT_TYPE_AI = 80)
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)

/** Открывает изготовление RAM на 3 ТБ. */
/datum/techweb_node/ai_ram_hyper
	id = "ai_ram_hyper"
	display_name = "Модули памяти сверхвысокой ёмкости"
	description = "Развитие технологии памяти обеспечивает ранее недостижимую плотность данных."
	design_ids = list("ram3")
	prereq_ids = list("ai_ram_high_cap")
	research_costs = list(TECHWEB_POINT_TYPE_AI = 120)
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)

/** Открывает изготовление RAM на 4 ТБ. */
/datum/techweb_node/ai_ram_bluespace
	id = "ai_ram_bluespace"
	display_name = "Блюспейс-модули памяти"
	description = "Микросхемы хранят данные в специальных блюспейс-карманах. Плотность данных значительно выше, но изготовление дороже."
	design_ids = list("ram4")
	prereq_ids = list("ai_ram_hyper", "practical_bluespace")
	research_costs = list(TECHWEB_POINT_TYPE_AI = 160)
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)

/** Открывает 2-й разъём CPU при изготовлении серверного модуля. */
/datum/techweb_node/ai_cpu_2
	id = "ai_cpu_2"
	display_name = "Дополнительные разъёмы CPU"
	description = "Развитие теории данных позволяет установить дополнительный CPU в каждый серверный модуль ИИ."
	design_ids = list("ai_cpu_2")
	prereq_ids = list("ai_hardware")
	research_costs = list(TECHWEB_POINT_TYPE_AI = 120)
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)

/** Открывает 3-й разъём CPU при изготовлении серверного модуля. */
/datum/techweb_node/ai_cpu_3
	id = "ai_cpu_3"
	display_name = "Продвинутые разъёмы CPU"
	description = "256-битные вычисления позволяют добавить ещё один CPU."
	design_ids = list("ai_cpu_3")
	prereq_ids = list("ai_architecture_256", "ai_cpu_2")
	research_costs = list(TECHWEB_POINT_TYPE_AI = 120)
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)

/** Открывает 4-й разъём CPU при изготовлении серверного модуля. */
/datum/techweb_node/ai_cpu_4
	id = "ai_cpu_4"
	display_name = "Блюспейс-разъёмы CPU"
	description = "Мгновенная передача данных между кэшами позволяет установить четвёртый CPU."
	design_ids = list("ai_cpu_4")
	prereq_ids = list("ai_architecture_bluespace", "ai_cpu_3")
	research_costs = list(TECHWEB_POINT_TYPE_AI = 200)
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)

/** Открывает 2-й разъём RAM при изготовлении серверного модуля. */
/datum/techweb_node/ai_ram_2
	id = "ai_ram_2"
	display_name = "Улучшенная шина памяти"
	description = "Открывает второй разъём RAM при ручной сборке серверного модуля. Шина не печатается отдельно: откройте корпус отвёрткой и вставьте дополнительную планку памяти."
	design_ids = list("ai_ram_2")
	prereq_ids = list("ai_hardware")
	research_costs = list(TECHWEB_POINT_TYPE_AI = 120)
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)

/** Открывает 3-й разъём RAM при изготовлении серверного модуля. */
/datum/techweb_node/ai_ram_3
	id = "ai_ram_3"
	display_name = "Продвинутая шина памяти"
	description = "Открывает третий разъём RAM при ручной сборке серверного модуля. Шина не печатается отдельно; ёмкость планок памяти исследуется отдельно."
	design_ids = list("ai_ram_3")
	prereq_ids = list("ai_architecture_256", "ai_ram_2")
	research_costs = list(TECHWEB_POINT_TYPE_AI = 120)
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)

/** Открывает 4-й разъём RAM при изготовлении серверного модуля. */
/datum/techweb_node/ai_ram_4
	id = "ai_ram_4"
	display_name = "Блюспейс-шина памяти"
	description = "Открывает четвёртый разъём RAM при ручной сборке серверного модуля. Шина применяется автоматически и не печатается отдельно."
	design_ids = list("ai_ram_4")
	prereq_ids = list("ai_ram_3", "ai_architecture_bluespace")
	research_costs = list(TECHWEB_POINT_TYPE_AI = 160)
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)

/** Продвигает архитектуру оборудования ИИ к следующему уровню исследований. */
/datum/techweb_node/ai_architecture_256
	id = "ai_architecture_256"
	display_name = "256-битные вычисления"
	description = "Опыт изготовления оборудования показывает необходимость дополнительных CPU и модулей памяти. Открывает доступ к этим технологиям."
	prereq_ids = list("ai_ram_2", "ai_cpu_2")
	research_costs = list(TECHWEB_POINT_TYPE_AI = 160)
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)

/** Открывает верхний уровень архитектуры оборудования ИИ. */
/datum/techweb_node/ai_architecture_bluespace
	id = "ai_architecture_bluespace"
	display_name = "Блюспейс-вычисления"
	description = "Мгновенная блюспейс-передача данных внутри серверного модуля открывает последний уровень вычислительных технологий."
	prereq_ids = list("ai_architecture_256", "practical_bluespace")
	research_costs = list(TECHWEB_POINT_TYPE_AI = 120)
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)
