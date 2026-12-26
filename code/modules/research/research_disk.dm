
/obj/item/disk/tech_disk
	name = "technology disk"
	desc = "Диск для хранения технологических данных для дальнейших исследований."
	icon_state = "datadisk0"
	custom_materials = list(/datum/material/iron=300, /datum/material/glass=100)
	var/datum/techweb/stored_research

/obj/item/disk/tech_disk/Initialize(mapload)
	. = ..()
	pixel_x = rand(-5, 5)
	pixel_y = rand(-5, 5)
	stored_research = new /datum/techweb

/obj/item/disk/tech_disk/debug
	name = "\improper CentCom technology disk"
	desc = "Отладочный предмет для исследования"
	custom_materials = null

/obj/item/disk/tech_disk/debug/Initialize(mapload)
	. = ..()
	stored_research = new /datum/techweb/admin

/obj/item/disk/tech_disk/major
	name = "Reformatted technology disk"
	desc = "Диск, содержащий новую завершенную технологию из B.E.P.I.S. Загрузите диск в консоль исследований и разработок, чтобы активировать технологию."
	icon_state = "rndmajordisk"
	custom_materials = list(/datum/material/iron=300, /datum/material/glass=100)

/obj/item/disk/tech_disk/major/Initialize(mapload)
	. = ..()
	stored_research = new /datum/techweb/bepis

/obj/item/disk/tech_disk/illegal
	name = "Illegal technology disk"
	desc = "Технологический диск со схемами оборудования, созданного по образцу снаряжения Синдиката."
	custom_materials = null

/obj/item/disk/tech_disk/illegal/Initialize(mapload)
	. = ..()
	stored_research = new /datum/techweb/syndicate

/obj/item/disk/tech_disk/abductor
	name = "Gray technology disk"
	desc = "Кажется, он называется «Серым» вовсе не из-за своего цвета."
	custom_materials = null

/obj/item/disk/tech_disk/abductor/Initialize(mapload)
	. = ..()
	stored_research = new /datum/techweb/abductor

// Bluemoon add - добовляю диск с иследованиями для продвинутого оружия

/obj/item/disk/tech_disk/upgraded
	name = "NT upgraded weaponry disk"
	desc = "Технологический диск, содержащий схемы улучшенного оборудования NT."
	custom_materials = null

/obj/item/disk/tech_disk/upgraded/Initialize(mapload)
	. = ..()
	stored_research = new /datum/techweb/upgraded
