/*
 * Job related
 */

//Botanist
/obj/item/clothing/suit/apron
	name = "apron"
	desc = "Базовый синий фартук."
	icon_state = "apron"
	item_state = "apron"
	blood_overlay_type = "armor"
	icon = 'icons/obj/clothing/suits/apron.dmi'
	mob_overlay_icon = 'icons/mob/clothing/suit/apron/apron.dmi'
	anthro_mob_worn_overlay = 'icons/mob/clothing/suit/apron/apron_digi.dmi'
	body_parts_covered = CHEST|GROIN
	allowed = list(/obj/item/reagent_containers/spray/plantbgone, /obj/item/plant_analyzer, /obj/item/seeds, /obj/item/reagent_containers/glass/bottle, /obj/item/reagent_containers/glass/beaker, /obj/item/cultivator, /obj/item/reagent_containers/spray/pestspray, /obj/item/hatchet, /obj/item/storage/bag/plants)


//Captain
/obj/item/clothing/suit/captunic
	name = "captain's parade tunic"
	desc = "Носится капитаном, чтобы показать свой класс."
	icon_state = "captunic"
	item_state = "bio_suit"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	flags_inv = HIDEJUMPSUIT
	allowed = list(/obj/item/disk, /obj/item/stamp, /obj/item/reagent_containers/food/drinks/flask, /obj/item/melee, /obj/item/storage/lockbox/medal, /obj/item/assembly/flash/handheld, /obj/item/storage/box/matches, /obj/item/lighter, /obj/item/clothing/mask/cigarette, /obj/item/storage/fancy/cigarettes, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman)

//Chaplain
/obj/item/clothing/suit/chaplain
	name = "chaplain suit"
	desc = "Предмет одежды, украшенный богами программирования. Никогда не должен существовать в этом мире смертных."
	allowed = list(/obj/item/storage/book/bible, HOLY_WEAPONS, /obj/item/reagent_containers/food/drinks/bottle/holywater, /obj/item/storage/fancy/candle_box, /obj/item/candle, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman)

//Unused and replaced by the uniform one. The only reason of this existing is splurtoid updates
/obj/item/clothing/suit/chaplain/nun
	//name = "nun robe"
	//desc = "Maximum piety in this star system."
	//icon = 'icons/obj/clothing/suits.dmi'
	//mob_overlay_icon = 'icons/mob/clothing/suit.dmi'
	//icon_state = "nun"
	//item_state = "nun"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS|HANDS
	flags_inv = HIDEJUMPSUIT
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/chaplain/studentuni
	name = "student robe"
	desc = "Форма ушедшего учебного заведения."
	icon_state = "studentuni"
	item_state = "studentuni"
	body_parts_covered = ARMS|CHEST

/obj/item/clothing/suit/chaplain/witchhunter
	name = "witchunter garb"
	desc = "Этот изношенный наряд в свое время нашел широкое применение."
	icon_state = "witchhunter"
	item_state = "witchhunter"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/chaplain/pharaoh
	name = "pharaoh tunic"
	desc = "Роскошная космическая гробница в комплект не входит."
	icon_state = "pharaoh"
	icon_state = "pharaoh"
	body_parts_covered = CHEST|GROIN
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/chaplain/holidaypriest
	name = "holiday priest"
	desc = "Это хороший праздник, сын мой."
	icon_state = "holidaypriest"
	item_state = "w_suit"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	flags_inv = HIDEJUMPSUIT
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON


//Chef
/obj/item/clothing/suit/toggle/chef
	name = "chef's apron"
	desc = "Фартук-пиджак, используемый поваром высокого класса."
	icon_state = "chef"
	item_state = "chef"
	gas_transfer_coefficient = 0.9
	permeability_coefficient = 0.5
	body_parts_covered = CHEST|GROIN|ARMS
	allowed = list(/obj/item/kitchen)
	togglename = "рукава"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

//Cook
/obj/item/clothing/suit/apron/chef
	name = "cook's apron"
	desc = "Простой, скучный белый фартук повара."
	icon_state = "chef"
	item_state = "apronchef"
	blood_overlay_type = "armor"
	body_parts_covered = CHEST|GROIN
	allowed = list(/obj/item/kitchen)

//Detective
/obj/item/clothing/suit/det_suit
	name = "trenchcoat"
	desc = "Универсальный плащ XVIII века. Тот, кто носит это, означает серьезное дело."
	icon_state = "detective"
	item_state = "det_suit"
	blood_overlay_type = "coat"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	armor_type = /datum/armor/curator_and_det_suit
	cold_protection = CHEST|GROIN|LEGS|ARMS
	heat_protection = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/det_suit/Initialize(mapload)
	. = ..()
	allowed = GLOB.detective_vest_allowed

/obj/item/clothing/suit/det_suit/grey
	name = "noir trenchcoat"
	desc = "Серый плащ крутого частного сыщика."
	icon_state = "greydet"
	item_state = "greydet"

/obj/item/clothing/suit/det_suit/forensicsred
	name = "red forensics coat"
	icon_state = "forensics_red"
	item_state = "forensics_red"

/obj/item/clothing/suit/det_suit/forensicsred/long
	name = "long red forensics coat"
	icon_state = "forensics_red_long"
	item_state = "forensics_red_long"

/obj/item/clothing/suit/det_suit/forensicsblue
	name = "blue forensics coat"
	icon_state = "forensics_blue"
	item_state = "forensics_blue"

/obj/item/clothing/suit/det_suit/forensicsblue/long
	name = "long blue forensics coat"
	icon_state = "forensics_blue_long"
	item_state = "forensics_blue_long"

//Engineering
/obj/item/clothing/suit/hazardvest
	name = "hazard vest"
	desc = "Жилет повышенной видимости, используемый в рабочих зонах."
	icon_state = "hazard"
	item_state = "hazard"
	blood_overlay_type = "armor"
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/oxygen, /obj/item/tank/internals/plasmaman, /obj/item/t_scanner, /obj/item/radio, /obj/item/device/cooler, /obj/item/construction/rcd, /obj/item/pipe_dispenser, /obj/item/spear) // BLUEMOON ADD - добавлен охладитель, RCD и RPD
	resistance_flags = NONE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

//Lawyer
/obj/item/clothing/suit/toggle/lawyer
	name = "blue suit jacket"
	desc = "Яркий пиджак."
	icon_state = "suitjacket_blue"
	item_state = "suitjacket_blue"
	blood_overlay_type = "coat"
	body_parts_covered = CHEST|ARMS
	togglename = "пуговицы"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/toggle/lawyer/purple
	name = "purple suit jacket"
	desc = "Пиджачный пиджак."
	icon_state = "suitjacket_purp"
	item_state = "suitjacket_purp"

/obj/item/clothing/suit/toggle/lawyer/black
	name = "black suit jacket"
	desc = "Профессиональный пиджак."
	icon_state = "suitjacket_black"
	item_state = "ro_suit"

/obj/item/clothing/suit/toggle/lawyer/black/syndie
	desc = "Яркий пиджак. Подозрительно не имеет тегов и фирменного оформления."
	armor_type = /datum/armor/syndie

//Mime
/obj/item/clothing/suit/suspenders
	name = "suspenders"
	desc = "Они приостанавливают иллюзию игры мимова."
	icon = 'icons/obj/clothing/belts.dmi'
	icon_state = "suspenders"
	blood_overlay_type = "armor" //it's the less thing that I can put here
	body_parts_covered = NONE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

//Surgeon
/obj/item/clothing/suit/apron/surgical
	name = "surgical apron"
	desc = "Стерильный синий хирургический фартук."
	icon_state = "surgical"
	allowed = list(/obj/item/scalpel, /obj/item/surgical_drapes, /obj/item/cautery, /obj/item/hemostat, /obj/item/retractor)

//Curator
/obj/item/clothing/suit/curator
	name = "treasure hunter's coat"
	desc = "Эта модная и легкая бронированная куртка пользуется популярностью у охотников за сокровищами по всей галактике."
	icon_state = "curator"
	item_state = "curator"
	blood_overlay_type = "coat"
	body_parts_covered = CHEST|ARMS
	allowed = list(/obj/item/tank/internals, /obj/item/melee/curator_whip)
	armor_type = /datum/armor/curator_and_det_suit
	cold_protection = CHEST|ARMS
	heat_protection = CHEST|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON


//Robotocist

/obj/item/clothing/suit/hooded/techpriest
	name = "techpriest robes"
	desc = "Для тех, кто ДЕЙСТВИТЕЛЬНО любит свои тостеры."
	icon_state = "techpriest"
	item_state = "techpriest"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	hoodtype = /obj/item/clothing/head/hooded/techpriest
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/head/hooded/techpriest
	name = "techpriest's hood"
	desc = "Вытяжка для тех, кто ДЕЙСТВИТЕЛЬНО любит свои тостеры."
	icon_state = "techpriesthood"
	item_state = "techpriesthood"
	body_parts_covered = HEAD
	flags_inv = HIDEHAIR|HIDEEARS
	mutantrace_variation = STYLE_MUZZLE


//Paramedic

/obj/item/clothing/suit/toggle/labcoat/paramedic
	name = "paramedic vest"
	desc = "Жилет темно-синего цвета со светоотражающими полосами для работников скорой медицинской помощи."
	icon_state = "labcoat_paramedic"
	item_state = "labcoat_paramedic"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	icon = 'modular_bluemoon/phenyamomota/icon/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_bluemoon/phenyamomota/icon/mob/clothing/suits.dmi'

/obj/item/clothing/suit/toggle/labcoat/emt
	name = "EMT vest"
	desc = "Жилет темно-синего цвета со светоотражающими полосами для работников скорой медицинской помощи."
	icon_state = "labcoat_emt"
	item_state = "labcoat_emt"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	icon = 'modular_bluemoon/phenyamomota/icon/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_bluemoon/phenyamomota/icon/mob/clothing/suits.dmi'

/obj/item/clothing/suit/toggle/labcoat/emt/red
	name = "red EMT vest"
	desc = "Жилет красный со светоотражающими полосами для работников скорой медицинской помощи."
	icon_state = "labcoat_emtred"
	item_state = "labcoat_emtred"
	icon = 'modular_bluemoon/phenyamomota/icon/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_bluemoon/phenyamomota/icon/mob/clothing/suits.dmi'

/obj/item/clothing/suit/toggle/labcoat/emt/highvis
	name = "high-visibility EMT vest"
	desc = "жилет повышенной видимости для специалистов скорой медицинской помощи."
	icon_state = "labcoat_highvis"
	item_state = "labcoat_highvis"
