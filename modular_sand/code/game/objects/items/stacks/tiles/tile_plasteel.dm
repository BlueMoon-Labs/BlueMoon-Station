/* BLUEMOON REWRITE переписано в modular_bluemoon\code\game\objects\items\stacks\tiles\tile_plasteel.dm
/obj/item/stack/tile/plasteel
	icon = 'modular_sand/icons/obj/tiles.dmi'
	icon_state = "tile_plasteel"
	tile_reskin_types = list(
		/obj/item/stack/tile/plasteel,
		/obj/item/stack/tile/plasteel/white,
		/obj/item/stack/tile/plasteel/dark,
		/obj/item/stack/tile/plasteel/shower,
		/obj/item/stack/tile/plasteel/freezer,
		/obj/item/stack/tile/plasteel/kitchen,
		/obj/item/stack/tile/plasteel/grimy,
		/obj/item/stack/tile/plasteel/solar_panel,
		/obj/item/stack/tile/plasteel/shower_drain,
		)
*/

/obj/item/stack/tile/plasteel/white
	name = "white floor tile"
	singular_name = "white floor tile"
	desc = "Белая металлическая напольная плитка."
	turf_type = /turf/open/floor/plasteel/white
//	icon = 'modular_sand/icons/obj/tiles.dmi'
	icon_state = "tile_white"

/obj/item/stack/tile/plasteel/dark
	name = "dark floor tile"
	singular_name = "dark floor tile"
	desc = "Тёмная металлическая напольная плитка."
	turf_type = /turf/open/floor/plasteel/dark
//	icon = 'modular_sand/icons/obj/tiles.dmi'
	icon_state = "tile_dark"

/obj/item/stack/tile/plasteel/shower
	name = "shower floor tile"
	singular_name = "shower floor tile"
	desc = "Плитка для душевых, ванных и влажных помещений."
	turf_type = /turf/open/floor/plasteel/showroomfloor
//	icon = 'modular_sand/icons/obj/tiles.dmi'
	icon_state = "tile_showroom"

/obj/item/stack/tile/plasteel/freezer
	name = "freezer floor tile"
	singular_name = "freezer floor tile"
	desc = "Напольное покрытие с высоким сцеплением для морозильных и холодильных камер."
	turf_type = /turf/open/floor/plasteel/freezer
//	icon = 'modular_sand/icons/obj/tiles.dmi'
	icon_state = "tile_freezer"

/obj/item/stack/tile/plasteel/cafeteria //BLUEMOON EDIT cafeteria чтобы сходилось с полом
	name = "kitchen floor tile"
	singular_name = "kitchen floor tile"
	desc = "Пласталевая плитка с шахматным узором."
	turf_type = /turf/open/floor/plasteel/cafeteria
//	icon = 'modular_sand/icons/obj/tiles.dmi'
	icon_state = "tile_kitchen"

/obj/item/stack/tile/plasteel/grimy
	name = "grimy floor tile"
	singular_name = "grimy floor tile"
	desc = "Я уверен, что где-нибудь это будет хорошо смотреться?"
	turf_type = /turf/open/floor/plasteel/grimy
//	icon = 'modular_sand/icons/obj/tiles.dmi'
	icon_state = "tile_grimy"

/obj/item/stack/tile/plasteel/solar_panel
	name = "solar panel floor tile"
	singular_name = "solar panel floor tile"
	desc = "Пол обычно размещают под солнечными батареями. Использование этого в помещении — межгалактическое модное преступление."
	turf_type = /turf/open/floor/plasteel/solarpanel
//	icon = 'modular_sand/icons/obj/tiles.dmi'
	icon_state = "tile_white"

/obj/item/stack/tile/plasteel/shower_drain
	name = "shower drain floor tile"
	singular_name = "shower drain floor tile"
	desc = "Плитка, которая красиво смотрится рядом с душем."
	turf_type = /turf/open/floor/plasteel/showroomfloor/shower
//	icon = 'modular_sand/icons/obj/tiles.dmi'
	icon_state = "tile_drain"
