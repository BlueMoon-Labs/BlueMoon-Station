// Bluemoon ADD: Vox equipment adapted from ss220-space/Paradise. Sprites via Scrubby, CC BY-SA 3.0.

/obj/item/clothing/under/vox // Bluemoon ADD
	name = "ripped Vox jumpsuit"
	desc = "На этой форме видны следы от когтей. Её перекроили под вокса."
	icon = 'modular_bluemoon/icons/obj/clothing/vox/uniform.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/uniform.dmi'
	icon_state = "vgrey"
	item_state = "grey"
	species_restricted = list("Vox")
	mutantrace_variation = STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	has_sensor = 0
	can_adjust = FALSE

/obj/item/clothing/under/vox/jumpsuit // Bluemoon ADD
	name = "Vox work jumpsuit"
	desc = "Свободный рабочий комбинезон для экипажей кораблей-ковчегов."
	icon_state = "vox-jumpsuit"
	body_parts_covered = LEGS

/obj/item/clothing/under/vox/jumpsuit/red // Bluemoon ADD
	name = "red Vox work jumpsuit"
	icon_state = "vox-jumpsuit_red"

/obj/item/clothing/under/vox/jumpsuit/teal // Bluemoon ADD
	name = "teal Vox work jumpsuit"
	icon_state = "vox-jumpsuit_teal"

/obj/item/clothing/under/vox/jumpsuit/blue // Bluemoon ADD
	name = "blue Vox work jumpsuit"
	icon_state = "vox-jumpsuit_blue"

/obj/item/clothing/under/vox/jumpsuit/green // Bluemoon ADD
	name = "green Vox work jumpsuit"
	icon_state = "vox-jumpsuit_green"

/obj/item/clothing/under/vox/jumpsuit/yellow // Bluemoon ADD
	name = "yellow Vox work jumpsuit"
	icon_state = "vox-jumpsuit_yellow"

/obj/item/clothing/under/vox/jumpsuit/purple // Bluemoon ADD
	name = "purple Vox work jumpsuit"
	icon_state = "vox-jumpsuit_purple"

/obj/item/clothing/under/vox/vox_casual // Bluemoon ADD
	name = "Vox casual clothing"
	desc = "Повседневная одежда непривычного для большинства видов кроя."
	icon_state = "vox-casual-1"
	body_parts_covered = LEGS

/obj/item/clothing/under/vox/vox_robes // Bluemoon ADD
	name = "Vox robes"
	desc = "Свободные одеяния воксов."
	icon_state = "vox-casual-2"

/obj/item/clothing/gloves/vox // Bluemoon ADD
	name = "Vox gauntlets"
	desc = "Плотные рукавицы с отдельными накладками для когтей."
	icon = 'modular_bluemoon/icons/obj/clothing/vox/gloves.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/gloves.dmi'
	icon_state = "gloves-vox"
	item_state = "gloves-vox"
	species_restricted = list("Vox")
	strip_delay = 8 SECONDS
	cold_protection = HANDS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	heat_protection = HANDS
	max_heat_protection_temperature = GLOVES_MAX_TEMP_PROTECT

/obj/item/clothing/gloves/vox/insulated // Bluemoon ADD
	name = "insulated Vox gauntlets"
	desc = "Диэлектрические рукавицы, изготовленные под когти вокса."
	icon_state = "gloves-vox-insulated"
	item_state = "gloves-vox-insulated"
	siemens_coefficient = 0
	armor_type = /datum/armor/vox_gauntlets

/datum/armor/vox_gauntlets // Bluemoon ADD
	melee = 30
	laser = 25
	energy = 25
	fire = 100
	acid = 50

/obj/item/clothing/shoes/magboots/vox // Bluemoon ADD
	name = "Vox magclaws"
	desc = "Магнитные налапники для когтистых лап. Помогают не отрываться от покрытия в невесомости."
	icon = 'modular_bluemoon/icons/obj/clothing/vox/feet.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/feet.dmi'
	icon_state = "boots-vox0"
	magboot_state = "boots-vox"
	species_restricted = list("Vox")
	mutantrace_variation = STYLE_NO_ANTHRO_ICON
	slowdown_active = 1
	armor_type = /datum/armor/vox_magclaws

/obj/item/clothing/shoes/magboots/vox/combat // Bluemoon ADD
	name = "Vox combat magclaws"
	desc = "Боевые магнитные налапники с усиленным сцеплением."
	icon_state = "boots-vox-combat0"
	magboot_state = "boots-vox-combat"
	slowdown_active = SHOES_SLOWDOWN + 0.5
	armor_type = /datum/armor/vox_magclaws/combat

/obj/item/clothing/shoes/magboots/vox/scout // Bluemoon ADD
	name = "Vox scout magclaws"
	desc = "Облегчённые магнитные налапники вокса-разведчика."
	icon_state = "boots-vox-combat0"
	magboot_state = "boots-vox-combat"
	slowdown_active = SHOES_SLOWDOWN

/obj/item/clothing/shoes/magboots/vox/heavy // Bluemoon ADD
	name = "Vox heavy magclaws"
	desc = "Тяжёлые бронированные магнитные налапники."
	icon_state = "boots-vox-heavy0"
	magboot_state = "boots-vox-heavy"
	body_parts_covered = FEET | LEGS
	slowdown_active = SHOES_SLOWDOWN + 3
	strip_delay = 14 SECONDS
	armor_type = /datum/armor/vox_magclaws/heavy

/datum/armor/vox_magclaws // Bluemoon ADD
	melee = 15
	bullet = 15
	laser = 15
	energy = 15
	bomb = 50
	fire = 80
	acid = 50

/datum/armor/vox_magclaws/combat // Bluemoon ADD
	melee = 40
	bullet = 30
	laser = 30
	energy = 30
	bomb = 65
	fire = 100

/datum/armor/vox_magclaws/heavy // Bluemoon ADD
	melee = 70
	bullet = 45
	laser = 60
	energy = 50
	bomb = 90
	fire = 100
	acid = 100

/obj/item/clothing/mask/vox // Bluemoon ADD
	name = "Vox breath mask"
	desc = "Герметичная дыхательная маска под клюв вокса с разъёмом для подключения баллона. Клапан позволяет есть и пить, не снимая маску." // Bluemoon EDIT
	icon = 'modular_bluemoon/icons/obj/clothing/vox/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/mask.dmi'
	icon_state = "vox-breath-mask"
	item_state = "m_mask"
	clothing_flags = ALLOWINTERNALS
	flags_cover = MASKCOVERSMOUTH
	allows_food = TRUE // Bluemoon ADD
	gas_transfer_coefficient = 0.1
	permeability_coefficient = 0.01
	species_restricted = list("Vox")
	mutantrace_variation = STYLE_NO_ANTHRO_ICON

/obj/item/clothing/mask/vox/respirator // Bluemoon ADD
	name = "Vox respirator"
	desc = "Рейдерский респиратор воксов с разъёмом для азотного баллона. Для подачи газа откройте вентиль на баллоне." // Bluemoon EDIT
	icon_state = "vox-respirator"
	allows_food = TRUE // Bluemoon ADD: The raider respirator has no feeding port.

// Bluemoon ADD: Outer robe, hood and worn sandal sprites from the supplied SS220 pack (CC BY-SA 3.0).
/obj/item/clothing/suit/hooded/vox_mantle
	name = "Vox hooded mantle"
	desc = "Накидка воксов с высоким воротом и капюшоном, выкроенным под клюв."
	icon = 'modular_bluemoon/icons/obj/clothing/vox/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/suit.dmi'
	icon_state = "vox-mantle"
	item_state = "wcoat"
	body_parts_covered = CHEST | GROIN | ARMS | LEGS
	species_restricted = list("Vox")
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	tail_state = ""
	hoodtype = /obj/item/clothing/head/hooded/vox_mantle
	no_t = TRUE // The hood has its own overlay; raising it does not change the robe sprite.

/obj/item/clothing/head/hooded/vox_mantle
	name = "Vox mantle hood"
	desc = "Капюшон от накидки воксов."
	icon = 'modular_bluemoon/icons/obj/clothing/vox/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/vox/head.dmi'
	icon_state = "vox-mantle-hood"
	flags_inv = HIDEHAIR | HIDEEARS
	species_restricted = list("Vox")
	mutantrace_variation = STYLE_NO_ANTHRO_ICON

/// Bluemoon ADD: Keep the existing loadout item and use the pack's talon fit on Vox only.
/obj/item/clothing/shoes/sandals_fancy/build_worn_icon(default_layer = 0, default_icon_file = null, isinhands = FALSE, femaleuniform = NO_FEMALE_UNIFORM, override_state, style_flags = NONE, use_mob_overlay_icon = TRUE, alpha_mask)
	if(!isinhands && isvox(loc))
		return ..(default_layer, 'modular_bluemoon/icons/mob/clothing/vox/feet.dmi', isinhands, femaleuniform, override_state, style_flags & ~STYLE_DIGITIGRADE, FALSE, alpha_mask)
	return ..()
