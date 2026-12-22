// Boatcloaks
/obj/item/clothing/neck/cloak/alt/boatcloak
	name = "boatcloak"
	desc = "Простой короткий плащ-лодочка."
	icon = 'modular_splurt/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/neck.dmi'
	icon_state = "boatcloak"
	body_parts_covered = CHEST|ARMS

/obj/item/clothing/neck/cloak/alt/boatcloak/command
	name = "command boatcloak"
	desc = "Плащ-лодочка с золотой лентой."
	icon_state = "boatcloak_com"
	body_parts_covered = CHEST|LEGS|ARMS

/obj/item/clothing/neck/cloak/alt/boatcloak/polychromic
	name = "polychromic boatcloak"
	desc = "Полихромный короткий плащ-лодочка."
	icon_state = "boatcloak"
	var/list/poly_colors = list("#FCFCFC", "#454F5C", "#CCCEE2")

/obj/item/clothing/neck/cloak/alt/boatcloak/polychromic/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 3)

/obj/item/clothing/neck/cloak/centcom
	name = "central command's cloak"
	desc = "Носит высокопоставленный персонал Центрального командования. Думаю, им тоже это было нужно."
	icon_state = "centcomcloak"
	icon = 'modular_splurt/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/neck.dmi'
	armor_type = /datum/armor/centcom_and_cybersun
	body_parts_covered = CHEST|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_SNEK_TAURIC //bluemoon add

/obj/item/clothing/neck/cloak/binary
	name = "Binary cloak"
	icon_state = "binarycloak"
	desc = "Пушистый темный плащ с шестиугольными золотыми узорами, покрывающими правую сторону."
	icon = 'modular_splurt/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/neck.dmi'

/* //doesn't work
/obj/item/clothing/neck/cloak/binary/equipped(mob/user, slot)
	if(slot != ITEM_SLOT_NECK || !isdullahan(user))
		icon_state = "binarycloak"
		return ..()

	icon_state = "binarycloak_dull"

	. = ..()
*/

/obj/item/clothing/neck/cloak/binary/alt
	icon_state = "binarycloak_alt"
	item_state = "trayson-meson"

// Standard Cloaks
/obj/item/clothing/neck/cloak/teshari
	name = "black cloak"
	desc = "Он накрывает плечи Тешари и закрывается на шее, а внутри удобно расположены карманы."
	icon = 'modular_splurt/icons/mob/clothing/species/teshari/tesh_items.dmi'
	icon_state = "tesh_cloak_bn"

/obj/item/clothing/neck/cloak/teshari/standard/black_red
	name = "black and red cloak"
	icon_state = "tesh_cloak_br"

/obj/item/clothing/neck/cloak/teshari/standard/black_orange
	name = "black and orange cloak"
	icon_state = "tesh_cloak_bo"

/obj/item/clothing/neck/cloak/teshari/standard/black_yellow
	name = "black and yellow cloak"
	icon_state = "tesh_cloak_by"

/obj/item/clothing/neck/cloak/teshari/standard/black_green
	name = "black and green cloak"
	icon_state = "tesh_cloak_bgr"

/obj/item/clothing/neck/cloak/teshari/standard/black_blue
	name = "black and blue cloak"
	icon_state = "tesh_cloak_bbl"

/obj/item/clothing/neck/cloak/teshari/standard/black_purple
	name = "black and purple cloak"
	icon_state = "tesh_cloak_bp"

/obj/item/clothing/neck/cloak/teshari/standard/black_pink
	name = "black and pink cloak"
	icon_state = "tesh_cloak_bpi"

/obj/item/clothing/neck/cloak/teshari/standard/black_brown
	name = "black and brown cloak"
	icon_state = "tesh_cloak_bbr"

/obj/item/clothing/neck/cloak/teshari/standard/black_grey
	name = "black and grey cloak"
	icon_state = "tesh_cloak_bg"

/obj/item/clothing/neck/cloak/teshari/standard/black_white
	name = "black and white cloak"
	icon_state = "tesh_cloak_bw"

/obj/item/clothing/neck/cloak/teshari/standard/white
	name = "white cloak"
	icon_state = "tesh_cloak_wn"

/obj/item/clothing/neck/cloak/teshari/standard/white_grey
	name = "white and grey cloak"
	icon_state = "tesh_cloak_wg"

/obj/item/clothing/neck/cloak/teshari/standard/red_grey
	name = "red and grey cloak"
	icon_state = "tesh_cloak_rg"

/obj/item/clothing/neck/cloak/teshari/standard/orange_grey
	name = "orange and grey cloak"
	icon_state = "tesh_cloak_og"

/obj/item/clothing/neck/cloak/teshari/standard/yellow_grey
	name = "yellow and grey cloak"
	icon_state = "tesh_cloak_yg"

/obj/item/clothing/neck/cloak/teshari/standard/green_grey
	name = "green and grey cloak"
	icon_state = "tesh_cloak_gg"

/obj/item/clothing/neck/cloak/teshari/standard/blue_grey
	name = "blue and grey cloak"
	icon_state = "tesh_cloak_blug"

/obj/item/clothing/neck/cloak/teshari/standard/purple_grey
	name = "purple and grey cloak"
	icon_state = "tesh_cloak_pg"

/obj/item/clothing/neck/cloak/teshari/standard/pink_grey
	name = "pink and grey cloak"
	icon_state = "tesh_cloak_pig"

/obj/item/clothing/neck/cloak/teshari/standard/brown_grey
	name = "brown and grey cloak"
	icon_state = "tesh_cloak_brg"

/obj/item/clothing/neck/cloak/teshari/standard/rainbow
	name = "rainbow cloak"
	icon_state = "tesh_cloak_rainbow"

/obj/item/clothing/neck/cloak/teshari/standard/orange
	name = "orange cloak"
	icon_state = "tesh_cloak_on"

/obj/item/clothing/neck/cloak/teshari/standard/dark_retrowave
	name = "dark aesthetic cloak"
	icon_state = "tesh_cloak_dretrowave"

/obj/item/clothing/neck/cloak/teshari/standard/cleanercloak
	name = "cleanercloak"
	desc = "За самые чистые тешари на станции"
	icon_state = "cleanercloak"

/obj/item/clothing/neck/cloak/teshari/standard/fishingcloak
	name = "fishingcloak"
	desc = "Для самых удачливых тешари, умеющих ловить рыбу даже в туалете"
	icon_state = "fishingcloak"

/obj/item/clothing/neck/cloak/teshari/standard/gamercloak
	name = "gamercloak"
	desc = "Для тешари, которые проводят время за играми"
	icon_state = "gamercloak"

/obj/item/clothing/neck/cloak/teshari/standard/minercloak
	name = "minercloak"
	desc = "Для большинства тешари Бадда, которые не боятся убивать Мегафауну."
	icon_state = "minercloak"

/obj/item/clothing/neck/cloak/teshari/standard/smithingcloak
	name = "smithingcloak"
	desc = "Для тешари, умеющих обращаться с молотком и сталью."
	icon_state = "smithingcloak"

/obj/item/clothing/neck/cloak/teshari/standard/productioncloak
	name = "productioncloak"
	desc = "Для самых продуктивных и быстрых работников тешари, которые знают, как справиться с любой проблемой."
	icon_state = "productioncloak"

/obj/item/clothing/neck/cloak/teshari/standard/playercloak
	name = "playercloak"
	desc = "Для самых стильных тшари и тех, кто хочет попробовать радугу"
	icon_state = "playercloak"

/obj/item/clothing/neck/cloak/teshari/standard/black_glow
	name = "black and glowing cloak"
	icon_state = "tesh_cloak_bglowing"


// Job Cloaks
/obj/item/clothing/neck/cloak/teshari/jobs/cap
	name = "site manager cloak"
	desc = "Мягкий плащ Тешари для капитана."
	icon_state = "tesh_cloak_cap"

//Cargo

/obj/item/clothing/neck/cloak/teshari/jobs/qm
	name = "quartermaster cloak"
	desc = "Мягкий плащ Тешари для интенданта."
	icon_state = "tesh_cloak_qm"

/obj/item/clothing/neck/cloak/teshari/jobs/cargo
	name = "cargo cloak"
	desc = "Мягкий плащ Тешари, пошитый для грузового отдела."
	icon_state = "tesh_cloak_car"

/obj/item/clothing/neck/cloak/teshari/jobs/mining
	name = "mining cloak"
	desc = "Мягкий плащ Тешари, созданный для горнодобывающей промышленности."
	icon_state = "tesh_cloak_mine"

//Engineering

/obj/item/clothing/neck/cloak/teshari/jobs/ce
	name = "cheif engineer cloak"
	desc = "Мягкий плащ Тешари сшил Главный инженер"
	icon_state = "tesh_cloak_ce"

/obj/item/clothing/neck/cloak/teshari/jobs/engineer
	name = "engineering cloak"
	desc = "Мягкий плащ Тешари, пошитый для Инженерного отдела."
	icon_state = "tesh_cloak_engie"

/obj/item/clothing/neck/cloak/teshari/jobs/atmos
	name = "atmospherics cloak"
	desc = "Мягкий плащ Тешари, созданный для атмосферного техника."
	icon_state = "tesh_cloak_atmos"

//Medical

/obj/item/clothing/neck/cloak/teshari/jobs/cmo
	name = "chief medical officer cloak"
	desc = "Мягкий плащ Тешари сшил главный врач"
	icon_state = "tesh_cloak_cmo"

/obj/item/clothing/neck/cloak/teshari/jobs/medical
	name = "medical cloak"
	desc = "Мягкий плащ Тешари для медицинского факультета."
	icon_state = "tesh_cloak_doc"

/obj/item/clothing/neck/cloak/teshari/jobs/chemistry
	name = "chemist cloak"
	desc = "Мягкий плащ Тешари для Химика."
	icon_state = "tesh_cloak_chem"

/obj/item/clothing/neck/cloak/teshari/jobs/viro
	name = "virologist cloak"
	desc = "Мягкий плащ Тешари для вирусолога."
	icon_state = "tesh_cloak_viro"

/obj/item/clothing/neck/cloak/teshari/jobs/para
	name = "paramedic cloak"
	desc = "Мягкий плащ Тешари для фельдшера."
	icon_state = "tesh_cloak_para"

/obj/item/clothing/neck/cloak/teshari/jobs/psych
	name = " psychiatrist cloak"
	desc = "Мягкий плащ Тешари для психиатра."
	icon_state = "tesh_cloak_psych"

//Science

/obj/item/clothing/neck/cloak/teshari/jobs/rd
	name = "research director cloak"
	desc = "Мягкий плащ Тешари, сделанный для директора по исследованиям."
	icon_state = "tesh_cloak_rd"

/obj/item/clothing/neck/cloak/teshari/jobs/sci
	name = "scientist cloak"
	desc = "Мягкий плащ Тешари, сделанный для факультета науки."
	icon_state = "tesh_cloak_sci"

/obj/item/clothing/neck/cloak/teshari/jobs/robo
	name = "roboticist cloak"
	desc = "Мягкий плащ Тешари, сделанный для робототехника."
	icon_state = "tesh_cloak_robo"

//Security

/obj/item/clothing/neck/cloak/teshari/jobs/hos
	name = "head of security cloak"
	desc = "Мягкий плащ Тешари для начальника службы безопасности."
	icon_state = "tesh_cloak_hos"

/obj/item/clothing/neck/cloak/teshari/jobs/sec
	name = "security cloak"
	desc = "Мягкий плащ Тешари пошит для Службы безопасности."
	icon_state = "tesh_cloak_sec"

/obj/item/clothing/neck/cloak/teshari/jobs/iaa
	name = "internal affairs cloak"
	desc = "Мягкий плащ Тешари для сотрудника внутренних дел."
	icon_state = "tesh_cloak_iaa"

//Service

/obj/item/clothing/neck/cloak/teshari/jobs/hop
	name = "head of personnel cloak"
	desc = "Мягкий плащ Тешари для начальника штаба."
	icon_state = "tesh_cloak_hop"

/obj/item/clothing/neck/cloak/teshari/jobs/service
	name = "service cloak"
	desc = "Мягкий плащ Тешари для Службы."
	icon_state = "tesh_cloak_serv"

//Misc

/obj/item/clothing/suit/hooded/toggle/labcoat/teshari
	name = "Teshari labcoat"
	desc = "Небольшой костюм, защищающий от небольших разливов химикатов. Этот хорошо подходит Тешари."
	icon = 'modular_splurt/icons/mob/clothing/species/teshari/tesh_items.dmi'
	icon_state = "tesh_labcoat"


/obj/item/clothing/suit/hooded/toggle/tesharicoat
	name = "small black coat"
	desc = "Пальто, которое кажется слишком маленьким для человека."
	icon = 'modular_splurt/icons/mob/clothing/species/teshari/tesh_items.dmi'
	icon_state = "tesharicoat"



/obj/item/clothing/suit/hooded/toggle/tesharicoatwhite
	name = "small coat"
	desc = "Пальто, которое кажется слишком маленьким для человека."
	icon = 'modular_splurt/icons/mob/clothing/species/teshari/tesh_items.dmi'
	icon_state = "tesharicoatwhite"



//Hooded teshari cloaks
/obj/item/clothing/suit/hooded/teshari
	name = "Hooded Teshari Cloak"
	desc = "Мягкий плащ-тешари с дополнительным капюшоном."
	icon = 'modular_splurt/icons/mob/clothing/species/teshari/tesh_items.dmi'
	icon_state = "tesh_hcloak_bo"




	hoodtype = /obj/item/clothing/head/hooded/tesh_hood


/obj/item/clothing/head/hooded/tesh_hood
	name = "Cloak Hood"
	desc = "Капюшон, прикрепленный к плащу тшари."
	icon = 'modular_splurt/icons/mob/clothing/species/teshari/tesh_items.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/species/teshari/suit.dmi'
	icon_state = "tesh_hood_bo"



	body_parts_covered = HEAD

/obj/item/clothing/suit/hooded/teshari/standard/black_orange
	name = "black and orange hooded cloak"
	icon_state = "tesh_hcloak_bo"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/black_orange

/obj/item/clothing/suit/hooded/teshari/standard/black_grey
	name = "black and grey hooded cloak"
	icon_state = "tesh_hcloak_bg"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/black_grey

/obj/item/clothing/suit/hooded/teshari/standard/black_midgrey
	name = "black and medium grey hooded cloak"
	icon_state = "tesh_hcloak_bmg"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/black_midgrey

/obj/item/clothing/suit/hooded/teshari/standard/black_lightgrey
	name = "black and light grey hooded cloak"
	icon_state = "tesh_hcloak_blg"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/black_lightgrey

/obj/item/clothing/suit/hooded/teshari/standard/black_white
	name = "black and white hooded cloak"
	icon_state = "tesh_hcloak_bw"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/black_white

/obj/item/clothing/suit/hooded/teshari/standard/black_red
	name = "black and red hooded cloak"
	icon_state = "tesh_hcloak_br"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/black_red

/obj/item/clothing/suit/hooded/teshari/standard/black
	name = "black hooded cloak"
	icon_state = "tesh_hcloak_bn"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/black

/obj/item/clothing/suit/hooded/teshari/standard/black_yellow
	name = "black and yellow hooded cloak"
	icon_state = "tesh_hcloak_by"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/black_yellow

/obj/item/clothing/suit/hooded/teshari/standard/black_green
	name = "black and green hooded cloak"
	icon_state = "tesh_hcloak_bgr"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/black_green

/obj/item/clothing/suit/hooded/teshari/standard/black_blue
	name = "black and blue hooded cloak"
	icon_state = "tesh_hcloak_bbl"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/black_blue

/obj/item/clothing/suit/hooded/teshari/standard/black_purple
	name = "black and purple hooded cloak"
	icon_state = "tesh_hcloak_bp"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/black_purple

/obj/item/clothing/suit/hooded/teshari/standard/black_pink
	name = "black and pink hooded cloak"
	icon_state = "tesh_hcloak_bpi"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/black_pink

/obj/item/clothing/suit/hooded/teshari/standard/black_brown
	name = "black and brown hooded cloak"
	icon_state = "tesh_hcloak_bbr"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/black_brown

/obj/item/clothing/suit/hooded/teshari/standard/orange_grey
	name = "orange and grey hooded cloak"
	icon_state = "tesh_hcloak_og"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/orange_grey

///obj/item/clothing/suit/hooded/teshari/standard/rainbow
//	name = "rainbow hooded cloak"
//	icon_state = "tesh_hcloak_rainbow"
//	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/rainbow

/obj/item/clothing/suit/hooded/teshari/standard/lightgrey_grey
	name = "light grey and grey hooded cloak"
	icon_state = "tesh_hcloak_lgg"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/lightgrey_grey

/obj/item/clothing/suit/hooded/teshari/standard/white_grey
	name = "white and grey hooded cloak"
	icon_state = "tesh_hcloak_wg"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/white_grey

/obj/item/clothing/suit/hooded/teshari/standard/red_grey
	name = "red and grey hooded cloak"
	icon_state = "tesh_hcloak_rg"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/red_grey

/obj/item/clothing/suit/hooded/teshari/standard/orange
	name = "orange hooded cloak"
	icon_state = "tesh_hcloak_on"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/orange

/obj/item/clothing/suit/hooded/teshari/standard/yellow_grey
	name = "yellow and grey hooded cloak"
	icon_state = "tesh_hcloak_yg"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/yellow_grey

/obj/item/clothing/suit/hooded/teshari/standard/green_grey
	name = "green and grey hooded cloak"
	icon_state = "tesh_hcloak_gg"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/green_grey

/obj/item/clothing/suit/hooded/teshari/standard/blue_grey
	name = "blue and grey hooded cloak"
	icon_state = "tesh_hcloak_blug"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/blue_grey

/obj/item/clothing/suit/hooded/teshari/standard/purple_grey
	name = "purple and grey hooded cloak"
	icon_state = "tesh_hcloak_pg"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/purple_grey

/obj/item/clothing/suit/hooded/teshari/standard/pink_grey
	name = "pink and grey hooded cloak"
	icon_state = "tesh_hcloak_pig"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/pink_grey

/obj/item/clothing/suit/hooded/teshari/standard/brown_grey
	name = "brown and grey hooded cloak"
	icon_state = "tesh_hcloak_brg"
	hoodtype = /obj/item/clothing/head/hooded/tesh_hood/standard/brown_grey

//The actual hoods
/obj/item/clothing/head/hooded/tesh_hood/standard/black_orange
	name = "black and orange cloak hood"
	icon_state = "tesh_hood_bo"

/obj/item/clothing/head/hooded/tesh_hood/standard/black_grey
	name = "black and grey cloak hood"
	icon_state = "tesh_hood_bg"

/obj/item/clothing/head/hooded/tesh_hood/standard/black_midgrey
	name = "black and medium grey cloak hood"
	icon_state = "tesh_hood_bmg"

/obj/item/clothing/head/hooded/tesh_hood/standard/black_lightgrey
	name = "black and light grey cloak hood"
	icon_state = "tesh_hood_blg"

/obj/item/clothing/head/hooded/tesh_hood/standard/black_white
	name = "black and white cloak hood"
	icon_state = "tesh_hood_bw"

/obj/item/clothing/head/hooded/tesh_hood/standard/black_red
	name = "black and red cloak hood"
	icon_state = "tesh_hood_br"

/obj/item/clothing/head/hooded/tesh_hood/standard/black
	name = "black cloak hood"
	icon_state = "tesh_hood_bn"

/obj/item/clothing/head/hooded/tesh_hood/standard/black_yellow
	name = "black and yellow cloak hood"
	icon_state = "tesh_hood_by"

/obj/item/clothing/head/hooded/tesh_hood/standard/black_green
	name = "black and green cloak hood"
	icon_state = "tesh_hood_bgr"

/obj/item/clothing/head/hooded/tesh_hood/standard/black_blue
	name = "black and blue cloak hood"
	icon_state = "tesh_hood_bbl"

/obj/item/clothing/head/hooded/tesh_hood/standard/black_purple
	name = "black and purple cloak hood"
	icon_state = "tesh_hood_bp"

/obj/item/clothing/head/hooded/tesh_hood/standard/black_pink
	name = "black and pink cloak hood"
	icon_state = "tesh_hood_bpi"

/obj/item/clothing/head/hooded/tesh_hood/standard/black_brown
	name = "black and brown cloak hood"
	icon_state = "tesh_hood_bbr"

/obj/item/clothing/head/hooded/tesh_hood/standard/orange_grey
	name = "orange and grey cloak hood"
	icon_state = "tesh_hood_og"

/obj/item/clothing/head/hooded/tesh_hood/standard/rainbow
	name = "rainbow cloak hood"
	icon_state = "tesh_hood_rainbow"

/obj/item/clothing/head/hooded/tesh_hood/standard/lightgrey_grey
	name = "light grey and grey cloak hood"
	icon_state = "tesh_hood_lgg"

/obj/item/clothing/head/hooded/tesh_hood/standard/white_grey
	name = "white and grey cloak hood"
	icon_state = "tesh_hood_wg"

/obj/item/clothing/head/hooded/tesh_hood/standard/red_grey
	name = "red and grey cloak hood"
	icon_state = "tesh_hood_rg"

/obj/item/clothing/head/hooded/tesh_hood/standard/orange
	name = "orange cloak hood"
	icon_state = "tesh_hood_on"

/obj/item/clothing/head/hooded/tesh_hood/standard/yellow_grey
	name = "yellow and grey cloak hood"
	icon_state = "tesh_hood_yg"

/obj/item/clothing/head/hooded/tesh_hood/standard/green_grey
	name = "green and grey cloak hood"
	icon_state = "tesh_hood_gg"

/obj/item/clothing/head/hooded/tesh_hood/standard/blue_grey
	name = "blue and grey cloak hood"
	icon_state = "tesh_hood_blug"

/obj/item/clothing/head/hooded/tesh_hood/standard/purple_grey
	name = "purple and grey cloak hood"
	icon_state = "tesh_hood_pg"

/obj/item/clothing/head/hooded/tesh_hood/standard/pink_grey
	name = "pink and grey cloak hood"
	icon_state = "tesh_hood_pig"

/obj/item/clothing/head/hooded/tesh_hood/standard/brown_grey
	name = "brown and grey cloak hood"
	icon_state = "tesh_hood_brg"

//Belted cloaks
/obj/item/clothing/suit/hooded/teshari/beltcloak
	name = "belted cloak"
	desc = "Более ребристый и стилизованный плащ Тешари."
	icon = 'modular_splurt/icons/mob/clothing/species/teshari/tesh_items.dmi'
	icon_state = "tesh_beltcloak_bo"
	body_parts_covered = CHEST|GROIN|ARMS
	alternate_worn_layer = MOB_UPPER_LAYER
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter,/obj/item/clothing/gloves/color/yellow)
	brc_mitigation_bonus = 0  // BLUEMOON ADD

/obj/item/clothing/suit/hooded/teshari/beltcloak/equipped(mob/user, slot)  // BLUEMOON ADD
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus
		brc_worn = TRUE

/obj/item/clothing/suit/hooded/teshari/beltcloak/dropped(mob/user)  // BLUEMOON ADD
	. = ..()
	if(brc_worn && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)
		brc_worn = FALSE



/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/black_orange
	name = "black belted cloak (orange)"
	icon_state = "tesh_beltcloak_bo"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/black_grey
	name = "black belted cloak"
	icon_state = "tesh_beltcloak_bg"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/black_midgrey
	name = "black belted cloak (medium grey)"
	icon_state = "tesh_beltcloak_bmg"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/black_lightgrey
	name = "black belted cloak (light grey)"
	icon_state = "tesh_beltcloak_blg"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/black_white
	name = "black belted cloak (white)"
	icon_state = "tesh_beltcloak_bw"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/black_red
	name = "black belted cloak (red)"
	icon_state = "tesh_beltcloak_br"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/black
	name = "black simple belted cloak"
	icon_state = "tesh_beltcloak_bn"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/black_yellow
	name = "black belted cloak (yellow)"
	icon_state = "tesh_beltcloak_by"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/black_green
	name = "black belted cloak (green)"
	icon_state = "tesh_beltcloak_bgr"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/black_blue
	name = "black belted cloak (blue)"
	icon_state = "tesh_beltcloak_bbl"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/black_purple
	name = "black belted cloak (purple)"
	icon_state = "tesh_beltcloak_bp"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/black_pink
	name = "black belted cloak (pink)"
	icon_state = "tesh_beltcloak_bpi"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/black_brown
	name = "black belted cloak (brown)"
	icon_state = "tesh_beltcloak_bbr"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/orange_grey
	name = "orange belted cloak"
	icon_state = "tesh_beltcloak_og"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/rainbow
	name = "rainbow belted cloak"
	icon_state = "tesh_beltcloak_rainbow"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/lightgrey_grey
	name = "light grey belted cloak"
	icon_state = "tesh_beltcloak_lgg"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/white_grey
	name = "white belted cloak"
	icon_state = "tesh_beltcloak_wg"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/red_grey
	name = "red belted cloak"
	icon_state = "tesh_beltcloak_rg"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/orange
	name = "orange simple belted cloak"
	icon_state = "tesh_beltcloak_on"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/yellow_grey
	name = "yellow belted cloak"
	icon_state = "tesh_beltcloak_yg"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/green_grey
	name = "green belted cloak"
	icon_state = "tesh_beltcloak_gg"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/blue_grey
	name = "blue belted cloak"
	icon_state = "tesh_beltcloak_blug"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/purple_grey
	name = "purple belted cloak"
	icon_state = "tesh_beltcloak_pg"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/pink_grey
	name = "pink belted cloak"
	icon_state = "tesh_beltcloak_pig"

/obj/item/clothing/suit/hooded/teshari/beltcloak/standard/brown_grey
	name = "brown belted cloak"
	icon_state = "tesh_beltcloak_brg"

//Belted job cloaks
/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/cargo
	name = "cargo belted cloak"
	desc = "Мягкий плащ Тешари, пошитый для грузового отдела."
	icon_state = "tesh_beltcloak_car"

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/mining
	name = "mining belted cloak"
	desc = "Утепленный плащ Тешари, созданный для горнодобывающей промышленности."
	icon_state = "tesh_beltcloak_mine"
	allowed = list(/obj/item/pickaxe, /obj/item/flashlight, /obj/item/tank/internals, /obj/item/resonator, /obj/item/mining_scanner, /obj/item/t_scanner/adv_mining_scanner, /obj/item/gun/energy/kinetic_accelerator, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter)
	armor_type = /datum/armor/suit_mining

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/command
	name = "command belted cloak"
	desc = "Плащ Тешари премиум-класса с подкладкой из брони, созданный для капитана."
	icon_state = "tesh_beltcloak_comm"
	armor_type = /datum/armor/command
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	allowed = list(/obj/item/tank/internals/emergency_oxygen, /obj/item/flashlight, /obj/item/analyzer, /obj/item/radio, /obj/item/gun, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/reagent_containers/hypospray, /obj/item/hypospray, /obj/item/healthanalyzer, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/glass/bottle/vial, /obj/item/reagent_containers/glass/beaker, /obj/item/storage/pill_bottle, /obj/item/taperecorder)

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/ce
	name = "chief engineer belted cloak"
	desc = "Мягкий плащ Тешари, изготовленный Главным Инженером из специального рад-огненного сплава."
	icon_state = "tesh_beltcloak_ce"
	armor_type = /datum/armor/ce_coats
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/t_scanner, /obj/item/construction/rcd, /obj/item/pipe_dispenser, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter, /obj/item/melee/baton)

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/engineer
	name = "engineering belted cloak"
	desc = "Мягкий плащ Тешари, сделанный для инженерного отдела из стандартного радиационного и огненного сплава."
	icon_state = "tesh_beltcloak_engie"
	armor_type = /datum/armor/rad20_fire30_acid45
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/t_scanner, /obj/item/construction/rcd, /obj/item/pipe_dispenser, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter)

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/engineer/atmos
	name = "atmospherics belted cloak"
	desc = "Мягкий плащ Тешари, сделанный для Атмосферного техника из стандартного радиационного и огненного сплава."
	icon_state = "tesh_beltcloak_atmos"

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/cmo
	name = "chief medical officer belted  cloak"
	desc = "Мягкий плащ Тешари сшил Главному медику"
	icon_state = "tesh_beltcloak_cmo"
	armor_type = /datum/armor/medical_coats
	allowed = list(/obj/item/analyzer, /obj/item/stack/medical, /obj/item/dnainjector, /obj/item/melee/baton, /obj/item/reagent_containers/dropper, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray, /obj/item/hypospray/mkii, /obj/item/healthanalyzer, /obj/item/flashlight/pen, /obj/item/reagent_containers/glass/bottle, /obj/item/reagent_containers/glass/beaker, /obj/item/reagent_containers/pill, /obj/item/storage/pill_bottle, /obj/item/paper, /obj/item/melee/classic_baton/telescopic, /obj/item/soap, /obj/item/sensor_device, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/gun/medbeam)

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/medical
	name = "medical belted cloak"
	desc = "Мягкий плащ Тешари для медицинского факультета."
	icon_state = "tesh_beltcloak_doc"
	armor_type = /datum/armor/medical_coats
	allowed = list(/obj/item/analyzer, /obj/item/stack/medical, /obj/item/dnainjector, /obj/item/reagent_containers/dropper, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray, /obj/item/hypospray/mkii, /obj/item/healthanalyzer, /obj/item/flashlight/pen, /obj/item/reagent_containers/glass/bottle, /obj/item/reagent_containers/glass/beaker, /obj/item/reagent_containers/pill, /obj/item/storage/pill_bottle, /obj/item/paper, /obj/item/melee/classic_baton/telescopic, /obj/item/soap, /obj/item/sensor_device, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/gun/medbeam)

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/medical/chemistry
	name = "chemist belted cloak"
	desc = "Мягкий плащ Тешари для Химика."
	icon_state = "tesh_beltcloak_chem"

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/medical/viro
	name = "virologist belted cloak"
	desc = "Мягкий плащ Тешари для вирусолога."
	icon_state = "tesh_beltcloak_viro"

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/medical/para
	name = "paramedic belted cloak"
	desc = "Мягкий плащ Тешари для фельдшера."
	icon_state = "tesh_beltcloak_para"

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/medical/sci
	name = "scientist belted cloak"
	desc = "Мягкий плащ Тешари, сделанный для факультета науки."
	icon_state = "tesh_beltcloak_sci"

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/medical/robo
	name = "roboticist belted cloak"
	desc = "Мягкий плащ Тешари, сделанный для робототехника."
	icon_state = "tesh_beltcloak_robo"

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/sec
	name = "security belted cloak"
	desc = "Бронеподбитый плащ Тешари, сделанный для отдела безопасности."
	icon_state = "tesh_beltcloak_sec"
	armor_type = /datum/armor/security_and_syndicate_basic
	brc_mitigation_bonus = 10  // BLUEMOON ADD
	allowed = list(/obj/item/tank/internals/emergency_oxygen, /obj/item/flashlight, /obj/item/analyzer, /obj/item/radio, /obj/item/gun, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/reagent_containers/hypospray, /obj/item/hypospray, /obj/item/healthanalyzer, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/glass/bottle/vial, /obj/item/reagent_containers/glass/beaker, /obj/item/storage/pill_bottle, /obj/item/taperecorder)

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/medical/qm
	name = "quartermaster belted cloak"
	desc = "Мягкий плащ Тешари для интенданта."
	icon_state = "tesh_beltcloak_qm"

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/service
	armor_type = /datum/armor/service_coats
	name = "service belted cloak"
	desc = "Мягкий плащ Тешари для Службы."
	icon_state = "tesh_beltcloak_serv"
	allowed = list(/obj/item/toy, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/storage/fancy/cigarettes, /obj/item/lighter,/obj/item/grenade/chem_grenade,/obj/item/lightreplacer,/obj/item/flashlight,/obj/item/reagent_containers/glass/beaker,/obj/item/reagent_containers/glass/bottle,/obj/item/reagent_containers/spray,/obj/item/soap,/obj/item/holosign_creator,/obj/item/key/janitor,/obj/item/melee/flyswatter,/obj/item/paint/paint_remover,/obj/item/storage/bag/trash,/obj/item/reagent_containers/glass/bucket,/obj/item/t_scanner/dirt_scanner)

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/iaa
	name = "internal affairs belted cloak"
	desc = "Мягкий плащ Тешари для сотрудника внутренних дел."
	icon_state = "tesh_beltcloak_iaa"

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/sec/wrdn
	name = "warden belted cloak"
	desc = "Подбитый доспехами плащ Тешари, сделанный для Стража."
	icon_state = "tesh_beltcloak_wrdn"

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/hos
	name = "security chief belted cloak"
	desc = "Плащ Тешари с твердой броней, сделанный для начальника службы безопасности."
	icon_state = "tesh_beltcloak_hos"
	armor_type = /datum/armor/hos_coats
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	allowed = list(/obj/item/tank/internals/emergency_oxygen, /obj/item/flashlight, /obj/item/analyzer, /obj/item/radio, /obj/item/gun, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/reagent_containers/hypospray, /obj/item/hypospray, /obj/item/healthanalyzer, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/glass/bottle/vial, /obj/item/reagent_containers/glass/beaker, /obj/item/storage/pill_bottle, /obj/item/taperecorder)

/obj/item/clothing/suit/hooded/teshari/beltcloak/jobs/service/jani
	name = "janitor belted cloak"
	desc = "Мягкий плащ Тешари для Дворника."
	icon_state = "tesh_beltcloak_jani"

