/obj/item/modular_computer/pda/cargo/blacksmith
	name = "blacksmith PDA"
	icon_state = "pda-blacksmith"

/obj/item/storage/backpack/industrial/blacksmith
	name = "blacksmith's backpack"
	desc = "Тяжёлый кожаный рюкзак с латунными заклёпками. Пахнет углём и горячим металлом."
	icon_state = "blacksmithpack"
	item_state = "engiepack"

/obj/item/clothing/under/rank/cargo/blacksmith
	name = "blacksmith's jumpsuit"
	desc = "Длинный рабочий комбинезон кузнеца. Плотная ткань и прочные брюки защищают ноги от жара и искр."
	icon_state = "blacksmith"
	item_state = "lb_suit"
	mob_overlay_icon = 'icons/mob/clothing/uniform.dmi'
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/suit/apron/blacksmith
	name = "blacksmith's leather apron"
	desc = "Тяжёлый кожаный фартук с латунной наковальней. Защищает от искр и горячей стружки."
	icon_state = "blacksmith_apron"
	item_state = "apron"
	allowed = list(/obj/item/melee/forge, /obj/item/melee/smith)

/obj/item/choice_beacon/forge_machine
	name = "forge machine delivery beacon"
	desc = "Орбитальный маячок доставки машинерии кузницы."
	icon_state = "gangtool-blue"
	item_state = "bomb_beacon"
	w_class = WEIGHT_CLASS_SMALL
	var/machine_type

/obj/item/choice_beacon/forge_machine/generate_options(mob/living/M, _radial_menu)
	if(!machine_type)
		return
	spawn_option(machine_type, M)
	qdel(src)

/obj/item/choice_beacon/forge_machine/forge_vendor
	name = "forge supply terminal delivery beacon"
	desc = "Вызывает складской терминал кузницы."
	machine_type = /obj/machinery/forge_vendor

/obj/item/choice_beacon/forge_machine/grindstone
	name = "pedal grindstone delivery beacon"
	desc = "Вызывает точильный станок."
	machine_type = /obj/structure/forge_grindstone

/obj/item/choice_beacon/forge_machine/universal_forge
	name = "universal forge delivery beacon"
	desc = "Вызывает универсальный кузнечный станок."
	machine_type = /obj/machinery/forge_machine/universal_forge

/obj/item/choice_beacon/forge_machine/wash_vat
	name = "forge wash vat delivery beacon"
	desc = "Вызывает промывочную ванну."
	machine_type = /obj/machinery/forge_machine/wash_vat

/obj/item/choice_beacon/forge_machine/forge_furnace
	name = "universal forge furnace delivery beacon"
	desc = "Вызывает плавильную печь."
	machine_type = /obj/machinery/forge_machine/forge_furnace
