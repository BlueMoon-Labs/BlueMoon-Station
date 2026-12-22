//Технологии ПАКТа

/datum/uplink_item/pact
	category = "Nanotrasen Technologies"
	surplus = 0
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/pact/pact_ninja_case
	name = "PACT Ninja Case"
	desc = "Хранит в себе специализированный боевой костюм с оружием ближнего боя"
	item = /obj/item/storage/toolbox/infiltrator/pact_ninja
	cost = 5

/datum/uplink_item/pact/alliance_case
	name = "Alliance Assassin suit"
	desc = "Комплект с практичным и удобным боевым костюмом белого цвета. Кажется, это женская модель."
	item = /obj/item/storage/toolbox/infiltrator/alliance
	cost = 3

/datum/uplink_item/pact/combat_rcd
	name = "Combat RCD"
	desc = "Устройство, используемое для быстрого строительства и разрушения. Перезаряжайте патронами из металла, пластика, стекла или сжатого материала."
	item = /obj/item/construction/rcd/combat
	cost = 4 //Дешёво, но не слишком, дабы не покупали все подряд

/datum/uplink_item/pact/enforcer_vector
	name = "MK60 Vector"
	desc = "Потомок пистолета Энфорсер, автоматический пистолет-пулемёт калибра .45, Вектор"
	item = /obj/item/gun/ballistic/automatic/mk60/vector
	cost = 6 //дороже стечкина на 1 ТК

//Аммуниция, патроны Nanotrasen

/datum/uplink_item/ammo/wt550
	name = "WT-550 Ammo"
	desc = "Стандартный магазин на 32 патрона для полуавтоматического пистолета WT-550 SMG"
	item = /obj/item/ammo_box/magazine/wt550m9
	cost = 1
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/ammo/wt550/rubber
	name = "WT-550 Ammo (Rubber bullets 4.6x30mm)"
	desc = "Стандартный магазин резиновых на 32 патрона для полуавтоматического пистолета WT-550 SMG"
	item = /obj/item/ammo_box/magazine/wt550m9/wtrubber
	cost = 1
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/ammo/wt550/inced
	name = "WT-550 Ammo (Incendiary 4.6x30mm)"
	desc = "Стандартный магазин зажигательных на 32 патрона для полуавтоматического пистолета WT-550 SMG"
	item = /obj/item/ammo_box/magazine/wt550m9/wtic
	cost = 2
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/ammo/wt550/ap
	name = "WT-550 Ammo (Armour Piercing 4.6x30mm)"
	desc = "Стандартный магазин бронебойных на 32 патрона для полуавтоматического пистолета WT-550 SMG"
	item = /obj/item/ammo_box/magazine/wt550m9/wtap
	cost = 3
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/ammo/enforcer_letal
	name = "Enforcer letal drum"
	desc = "Барабан на Энфорсер с летальными патронами"
	item = /obj/item/ammo_box/magazine/e45/e45_drum/lethal
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW
	cost = 3

/datum/uplink_item/ammo/enforcer_rubber
	name = "Enforcer rubber drum"
	desc = "Барабан на Энфорсер с резиновыми патронами"
	item = /obj/item/ammo_box/magazine/e45/e45_drum
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW
	cost = 1

/datum/uplink_item/ammo/enforcer_taser
	name = "Enforcer taser drum"
	desc = "Барабан на Энфорсер с тазерными патронами"
	item = /obj/item/ammo_box/magazine/e45/e45_drum/taser
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW
	cost = 2

/datum/uplink_item/ammo/enforcer_laser
	name = "Enforcer laser drum"
	desc = "Барабан на Энфорсер с лазерными патронами"
	item = /obj/item/ammo_box/magazine/e45/e45_drum/laser
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW
	cost = 2

//Взрывчатка

/datum/uplink_item/explosives/shredbang
	name = "Shredbang"
	desc = "Граната, работающая по принципу stingbang, но имеющая летальные поражающие элементы"
	item = /obj/item/grenade/stingbang/shred
	cost = 8
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/explosives/stingbang
	name = "Stingbang"
	desc = "Почти безвредная граната с резиновыми шариками. Часть дополнительного снаряжения офицеров СБ"
	item = /obj/item/grenade/stingbang
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW
	cost = 2

/datum/uplink_item/explosives/megastingbang
	name = "Megastingbang"
	desc = "Более сильная версия стингбанг, содержащая коллосальное количество резиновых шариков."
	item = /obj/item/grenade/stingbang/mega
	cost = 5
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW

//Импланты
/datum/uplink_item/implants/chem_implant
	name = "Corporate Chemical Implant"
	desc = "Химический имплант, работающий в зависимости от текущего уровня тревоги."
	item = /obj/item/autosurgeon/syndicate/corp_chem_implant
	cost = 4
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW

/obj/item/autosurgeon/syndicate/corp_chem_implant
	starting_organ = /obj/item/organ/cyberimp/chest/chem_implant/sec_level

/datum/uplink_item/implants/arm_shied
	name = "Corporate Arm Shield"
	desc = "Развертываемый щит, помогающий справиться с гражданскими беспорядками."
	item = /obj/item/autosurgeon/syndicate/corp_arm_shied
	cost = 3
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW

/obj/item/autosurgeon/syndicate/corp_arm_shied
	starting_organ = /obj/item/organ/cyberimp/arm/shield/sec_level

/datum/uplink_item/implants/nutriment_pump
	name = "Extreme Nutriment Pump"
	desc = "Этот имплант будет синтезировать и перекачивать в ваш кровоток небольшое количество питательных веществ, когда вы голодны. Эта версия насоса также обеспечивает правильную подачу воды."
	item = /obj/item/autosurgeon/syndicate/nutriment_pump
	cost = 2
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW

/obj/item/autosurgeon/syndicate/nutriment_pump
	starting_organ = /obj/item/organ/cyberimp/chest/nutrimentextreme

/datum/uplink_item/implants/internal_health_analyzer
	name = "Internal Health Analyzer"
	desc = "Усовершенствованный имплантат анализатора здоровья, предназначенный для прямого взаимодействия с телом хозяина и передачи информации от сканирования в мозг по команде."
	item = /obj/item/autosurgeon/syndicate/scanner
	cost = 1
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW

/obj/item/autosurgeon/syndicate/scanner
	starting_organ = /obj/item/organ/internal/cyberimp/chest/scanner

/datum/uplink_item/implants/thrusters
	name = "Implantable Thrusters Set"
	desc = "Имплантируемый набор портов двигателя. Они используют газ из окружающей среды или внутренних органов субъекта для движения в зонах невесомости. В отличие от обычных реактивных ранцев, это устройство не имеет системы стабилизации."
	item = /obj/item/autosurgeon/syndicate/thrusters
	cost = 3
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW

/obj/item/autosurgeon/syndicate/thrusters
	starting_organ = /obj/item/organ/cyberimp/chest/thrusters

/datum/uplink_item/implants/arm_taser
	name = "Arm-mounted Taser Implant"
	desc = "Вариант имплантата ручной пушки, стреляющий электродами и дизейблерными выстрелами. Пушка выходит из руки субъекта и остается внутри, когда не используется."
	item = /obj/item/autosurgeon/syndicate/arm_taser
	cost = 8
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW

/obj/item/autosurgeon/syndicate/arm_taser
	starting_organ = /obj/item/organ/cyberimp/arm/gun/taser

/datum/uplink_item/implants/high_intensity_photon_projector
	name = "Integrated High-Intensity Photon Projector"
	desc = "Встроенный проектор, закрепленный на руке пользователя, можно использовать в качестве мощной вспышки."
	item = /obj/item/autosurgeon/syndicate/high_intensity_photon_projector
	cost = 2
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW

/obj/item/autosurgeon/syndicate/high_intensity_photon_projector
	starting_organ = /obj/item/organ/cyberimp/arm/flash

/datum/uplink_item/implants/sandevistan
	name = "Sandevistan"
	desc = "Нейронный имплант, позволяющий ненадолго разогнать нервную систему, значительно увеличивая скорость и время реакции. Имеет длительное время восстановления."
	item = /obj/item/autosurgeon/syndicate/sandevistan
	cost = 12
	purchasable_from = UPLINK_SYNDICATE | UPLINK_SYNDICATE_PACT_CREW

/obj/item/autosurgeon/syndicate/sandevistan
	starting_organ = /obj/item/organ/cyberimp/brain/sandevistan

/datum/uplink_item/implants/sandevistan_military
	name = "Cybersun Sandevistan"
	desc = "Имплантат военного уровня для нейронного разгона. Пока он активен, он увеличивает скорость и позволяет вам уклоняться от летящих снарядов с вероятностью 45%. Имеет длительное время восстановления."
	item = /obj/item/autosurgeon/syndicate/sandevistan_military
	cost = 10
	purchasable_from = UPLINK_SYNDICATE | UPLINK_NUKE_OPS | UPLINK_TRAITORS

/obj/item/autosurgeon/syndicate/sandevistan_military
	starting_organ = /obj/item/organ/cyberimp/brain/sandevistan/military

/datum/uplink_item/implants/sandevistan_corp
	name = "Corporate Sandevistan"
	desc = "Корпоративный нейронный имплантат для разгона, настроенный для обеспечения безопасности. Обеспечивает сбалансированный прирост скорости с разумным временем восстановления."
	item = /obj/item/autosurgeon/syndicate/sandevistan_corp
	cost = 10
	purchasable_from = UPLINK_SYNDICATE_PACT_CREW

/obj/item/autosurgeon/syndicate/sandevistan_corp
	starting_organ = /obj/item/organ/cyberimp/brain/sandevistan/sec_level

/datum/uplink_item/stealthy_weapons/telescopic_baton
	name = "Telescopic Baton"
	desc = "Компактное, но надежное оружие индивидуальной защиты. Можно спрятать в сложенном виде."
	item = /obj/item/melee/classic_baton/telescopic
	purchasable_from = UPLINK_SYNDICATE | UPLINK_SYNDICATE | UPLINK_SYNDICATE_PACT_CREW
	cost = 5
