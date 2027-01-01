//Just some alt-uniforms themed around Star Trek - Pls don't sue, Mr Roddenberry ;_;


/obj/item/clothing/under/trek
	name = "Section 31 Uniform"
	desc = "Ооо... верно."
	item_state = ""
	can_adjust = FALSE	//to prevent you from "wearing it casually"


//TOS
/obj/item/clothing/under/trek/command
	name = "command uniform"
	desc = "Униформа, которую носили командиры середины 2260-х годов."
	icon_state = "trek_command"
	item_state = "y_suit"

/obj/item/clothing/under/trek/engsec
	name = "operations uniform"
	desc = "Униформа офицеров оперативной службы середины 2260-х годов. Один её вид вызывает странное чувство уязвимости..."
	icon_state = "trek_engsec"
	item_state = "r_suit"
	strip_delay = 50

/obj/item/clothing/under/trek/medsci
	name = "medsci uniform"
	desc = "Униформа офицеров медицинской и научной служб середины 2260-х годов."
	icon_state = "trek_medsci"
	item_state = "b_suit"
	permeability_coefficient = 0.50


//TNG
/obj/item/clothing/under/trek/command/next
	desc = "Униформа командиров. Эта — из середины 2360-х годов."
	icon_state = "trek_next_command"
	item_state = "r_suit"

/obj/item/clothing/under/trek/engsec/next
	desc = "Униформа офицеров оперативной службы. Эта — из середины 2360-х годов."
	icon_state = "trek_next_engsec"
	item_state = "y_suit"

/obj/item/clothing/under/trek/medsci/next
	desc = "Униформа офицеров медицинской и научной служб. Эта — из середины 2360-х годов."
	icon_state = "trek_next_medsci"
	item_state = "b_suit"


//ENT
/obj/item/clothing/under/trek/command/ent
	desc = "Униформа, которую носили командиры 2140-х годов."
	icon_state = "trek_ent_command"
	item_state = "bl_suit"

/obj/item/clothing/under/trek/engsec/ent
	desc = "Униформа офицеров оперативной службы 2140-х годов."
	icon_state = "trek_ent_engsec"
	item_state = "bl_suit"

/obj/item/clothing/under/trek/medsci/ent
	desc = "Униформа офицеров медицинской и научной служб 2140-х годов."
	icon_state = "trek_ent_medsci"
	item_state = "bl_suit"


//VOY
/obj/item/clothing/under/trek/command/voy
	desc = "Униформа командиров 2370-х годов."
	icon_state = "trek_voy_command"
	item_state = "r_suit"

/obj/item/clothing/under/trek/engsec/voy
	desc = "Униформа офицеров оперативной службы 2370-х годов."
	icon_state = "trek_voy_engsec"
	item_state = "y_suit"

/obj/item/clothing/under/trek/medsci/voy
	desc = "Униформа офицеров медицинской и научной служб 2370-х годов."
	icon_state = "trek_voy_medsci"
	item_state = "b_suit"


//DS9
/obj/item/clothing/under/trek/command/ds9
	desc = "Униформа, которую носили командиры 2380-х годов."
	icon_state = "trek_ds9_command"
	item_state = "r_suit"

/obj/item/clothing/under/trek/engsec/ds9
	desc = "Униформа офицеров оперативной службы 2380-х годов."
	icon_state = "trek_ds9_engsec"
	item_state = "y_suit"

/obj/item/clothing/under/trek/medsci/ds9
	desc = "Форменная нижняя рубашка офицеров медицинской и научной служб 2380-х годов."
	icon_state = "trek_ds9_medsci"
	item_state = "b_suit"

//Orvilike (Orville-inspired clothing with TOS-like color code)
/obj/item/clothing/under/trek/command/orv
	desc = "Униформа, которую носят командиры с 2420-х годов."
	icon_state = "orv_com"

/obj/item/clothing/under/trek/eng/orv
	desc = "Униформа офицеров оперативной службы с 2420-х годов."
	icon_state = "orv_eng"

/obj/item/clothing/under/trek/sec/orv
	desc = "Униформа, которую носят сотрудники службы безопасности с 2420-х годов."
	armor_type = /datum/armor/light_duty
	icon_state = "orv_sec"

/obj/item/clothing/under/trek/medsci/orv
	desc = "Униформа офицеров медицинской и научной служб с 2420-х годов."
	icon_state = "orv_medsci"

//Orvilike Extra (Ditto, but expands it for Civilian department with SS13 colors and gives specified command uniform)
//honestly no idea why i added specified comm. uniforms but w/e
/obj/item/clothing/under/trek/command/orv/captain
	name = "captain uniform"
	desc = "Униформа, которую носят капитаны и командиры с 2550-х годов."
	icon_state = "orv_com_capt"

/obj/item/clothing/under/trek/command/orv/eng
	name = "engineering command uniform"
	desc = "Униформа, которую носят главные инженеры с 2550-х годов."
	icon_state = "orv_com_eng"

/obj/item/clothing/under/trek/command/orv/sec
	name = "security command uniform"
	armor_type = /datum/armor/hos_and_orville_security
	desc = "Униформа, которую носят главы службы безопасности с 2550-х годов."
	icon_state = "orv_com_sec"


/obj/item/clothing/under/trek/command/orv/medsci
	name = "medsci command uniform"
	desc = "Униформа командного состава медицинской и научной служб с 2550-х годов."
	icon_state = "orv_com_medsci"

/obj/item/clothing/under/trek/orv
	name = "adjutant uniform"
	desc = "Униформа, которую носят адъютанты <i>(помощники)</i> с 2550-х годов."
	icon_state = "orv_ass"

/obj/item/clothing/under/trek/orv/service
	name = "service uniform"
	desc = "Униформа офицеров обслуживающей службы с 2550-х годов."
	icon_state = "orv_srv"

//The Motion Picture
/obj/item/clothing/under/trek/fedutil
	name = "federation utility uniform"
	desc = "Униформа рядового состава Объединённой Федерации образца 2285 года."
	icon_state = "trek_tmp_enlist"
	item_state = "r_suit"

/obj/item/clothing/under/trek/fedutil/trainee
	name = "federation trainee utility uniform"
	desc = "Униформа стажёров рядового состава Объединённой Федерации образца 2285 года."
	icon_state = "trek_tmp_trainee"

/obj/item/clothing/under/trek/fedutil/service
	name = "federation service uniform"
	desc = "Униформа рядового состава Объединённой Федерации для обслуживающих работ, образца 2285 года."
	icon_state = "trek_tmp_service"

//Q
/obj/item/clothing/under/trek/Q
	name = "french marshall's uniform"
	desc = "Что-то в этом чувствуется не так..."
	icon_state = "trek_Q"
	item_state = "r_suit"
