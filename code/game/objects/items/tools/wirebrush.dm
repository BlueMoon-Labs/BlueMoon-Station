/**
 * Wirebrush removes rust from walls and other rusty surfaces.
 */
/obj/item/wirebrush
	name = "wirebrush"
	desc = "Инструмент, используемый для тщательного удаления ржавчины со стен. Не для волос!"
	icon = 'modular_bluemoon/icons/obj/tools_wirebrush.dmi'
	icon_state = "wirebrush"
	tool_behaviour = TOOL_RUSTSCRAPER
	toolspeed = 1
	custom_materials = list(/datum/material/iron = 30)
