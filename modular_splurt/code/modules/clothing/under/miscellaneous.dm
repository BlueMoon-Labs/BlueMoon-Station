/obj/item/clothing/under/tunic
	name = "tunic"
	desc = "Простая туника."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "tunic"
	can_adjust = FALSE
	mutantrace_variation = NONE
	fitted = FEMALE_UNIFORM_TOP
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/latex
	name = "full latex jumpsuit"
	desc = "Плотно прилегающий комбинезон из латекса."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	icon_state = "latex_full"
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/uniform_digi.dmi'
	can_adjust = FALSE

/obj/item/clothing/under/latex/Initialize()
	. = ..()
	AddComponent(/datum/component/latex_lockable)

/obj/item/clothing/under/latex/half
	name = "latex bodysuit"
	desc = "Облегающий костюм из латекса, закрывающий туловище пользователя."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	icon_state = "latex_half"
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/under/sexynursesuit
	name = "sexy nurse outfit"
	desc = "Очень откровенный наряд медсестры. Не очень гигиенично. Это вообще считается одеждой?"
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	icon_state = "sexynursesuit"
	mob_overlay_icon = 'modular_splurt/icons/mobs/suits.dmi'
	can_adjust = FALSE
	mutantrace_variation = NONE
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/lumberjack
	name = "lumberjack outfit"
	desc = "Я лесоруб, и со мной все в порядке, я сплю всю ночь и работаю весь день."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	icon_state = "lumberjack"
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	can_adjust = FALSE
	mutantrace_variation = NONE

/obj/item/clothing/under/bunnysuit
	name = "bunny outfit"
	desc = "Простой костюм черного зайчика."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "bunnysuit"
	can_adjust = TRUE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|GROIN
	unique_reskin = list(
		"Adjusted" = list("icon_state" = "bunnysuit_d"),
		"Red" = list("icon_state" = "bunnysuit_r"),
		"Blue" = list("icon_state" = "bunnysuit_b"),
		"White" = list("icon_state" = "bunnysuit_w")
	)

/obj/item/clothing/under/domina
	name = "Dominatrix Dress"
	desc = "В этом платье вам хочется встать на четвереньки и просить большего!"
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "bluedress"
	item_state = "bluedress"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|GROIN|LEGS // Это буквально платье для тонкоспрайтов с Бея. Оно не работает. Очередной наркоманский элемент папки modular_splurt. Заменил на спрайт синего платья как заглушку до того, как перерисуем.
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/bluedress
	name = "Blue Royal Dress"
	desc = "Это платье сшито из тонкого синего шелка, а также пахнет дорогими духами и маслами."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "bluedress"
	item_state = "bluedress"
	can_adjust = FALSE
	fitted = NO_FEMALE_UNIFORM // So it won't delete boobs
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|GROIN|LEGS
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/performer
	name = "Performers one piece"
	desc = "Этот наряд немного пахнет спермой и смазкой."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "performer"
	item_state = "performer"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST
	fitted = FEMALE_UNIFORM_TOP
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/blutigen_undergarment
	name = "Blutigen Undergarments"
	desc = "Оно едва прикрывает грудь и пах."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "blutigen_undergarment"
	item_state = "blutigen_undergarment"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST
	fitted = FEMALE_UNIFORM_TOP

/obj/item/clothing/under/bunnysuit/white
	name = "white bunny outfit"
	desc = "Простой наряд белого зайчика."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "whitebunnysuit"
	body_parts_covered = CHEST|GROIN|ARMS

/obj/item/clothing/under/lewdmaid
	name = "lewd maid outfit"
	desc = "Для всех твоих потребностей непристойной горничной."
	icon = 'modular_splurt/icons/mob/clothing/lewd_clothing/uniform/lewd_uniform.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/lewd_clothing/uniform/lewd_uniform.dmi'
	icon_state = "lewdmaid"
	item_state = "lewdmaid_obj"
	can_adjust = FALSE
	body_parts_covered = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/security/skirt/slut
	name = "slutty security jumpskirt"
	desc = "\"\"\"Тактический\"\"\" комбинезон службы безопасности с юбкой вместо штанин. Как ни подгоняй, он всегда кажется слишком маленьким."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	icon_state = "secslutskirt"
	item_state = "secslutskirt"
	body_parts_covered = CHEST|GROIN|ARMS
	armor_type = /datum/armor/light_duty
	can_adjust = FALSE
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	mutantrace_variation = NONE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/security/skirt/slut/pink
	desc = "\"\"\"Тактический\"\"\" комбинезон службы безопасности с юбкой вместо штанин. Как ни подгоняй, он всегда кажется слишком маленьким. У этого, похоже, экспериментальная расцветка."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	icon_state = "secslutskirtpink"
	item_state = "secslutskirtpink"
	can_adjust = FALSE
	body_parts_covered = CHEST|GROIN|ARMS
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	mutantrace_variation = NONE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/security/stripper
	name = "security stripper outfit"
	desc = "Это не может соответствовать дресс-коду, не так ли?"
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	icon_state = "secstripper"
	item_state = "secstripper"
	can_adjust = FALSE
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/rank/brigdoc
	name = "brig physician outfit"
	desc = "Униформа бригадного врача. Знай вред."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "brigphys"
	item_state = "brigphys"
	armor_type = /datum/armor/brigdoc
	can_adjust = FALSE
	strip_delay = 50
	alt_covers_chest = TRUE
	sensor_mode = SENSOR_COORDS
	sensor_flags = NONE
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/uniform_digi.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC

/obj/item/clothing/under/rank/brigdoc/skirt
	name = "brig physician skirt"
	desc = "Униформа бригадного врача. Знай вреда, с юбкой"
	icon_state = "brigphysf"
	item_state = "brigphysf"
	body_parts_covered = CHEST|GROIN|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP

/obj/item/clothing/under/rank/blueshield
	name = "blueshield outfit"
	desc = "Униформа Синего Щита. Это заставляет вас чувствовать себя защищенным"
	icon_state = "hosalt_blue"
	item_state = "hosalt_blue"
	armor_type = /datum/armor/under_blueshield
	can_adjust = TRUE
	strip_delay = 50
	alt_covers_chest = TRUE
	sensor_mode = SENSOR_COORDS
	sensor_flags = NONE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC

/obj/item/clothing/under/rank/blueshield/formal
	name = "blueshield formal outfit"
	desc = "Официальная форма Синего Щита. Это заставляет вас чувствовать себя защищенным и при этом отлично выглядеть."
	icon_state = "blueformal"
	item_state = "blueformal"
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/rank/blueshield/formal/skirt
	name = "blueshield formal skirt"
	desc = "Официальная форма Синего Щита. Это заставляет вас чувствовать себя защищенным и при этом отлично выглядеть. Это намного лучше, чем душные штаны."
	icon_state = "blueshieldskirt"
	item_state = "blueshieldskirt"
	body_parts_covered = CHEST|GROIN|ARMS
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/blueshield/skirt
	name = "blueshield skirt"
	desc = "Униформа Синего Щита. Это заставляет вас чувствовать себя защищенным, даже при небольшом ветре."
	icon_state = "hosalt_blue_skirt"
	item_state = "hosalt_blue_skirt"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/plasmaman/security/blueshield
	name = "blueshield plasma envirosuit"
	desc = "Гладкий черно-синий костюм для сдерживания плазмаменов, созданный для Синего Щита."
	icon_state = "bs_envirosuit"
	item_state = "bs_envirosuit"
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	armor_type = /datum/armor/under_blueshield

/obj/item/clothing/head/helmet/space/plasmaman/security/blueshield
	name = "blueshield plasma envirosuit helmet"
	desc = "Шлем сдерживания плазмаменов, разработанный для Синего Щита, грозный чёрный с синими полосами."
	icon_state = "bs_envirohelm"
	item_state = "bs_envirohelm"
	icon = 'modular_splurt/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/head.dmi'
	armor_type = /datum/armor/spacesuit_blueshield

/obj/item/clothing/under/cyberpunksleek
	name = "modern sweater"
	desc = "Свитер в современном стиле, который обычно носят на более городских планетах, выполнен на подкладке из неоламинированного волокна."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/uniform_digi.dmi'
	icon_state = "cyberpunksleek"
	item_state = "cyberpunksleek"
	body_parts_covered = CHEST|GROIN|ARMS|LEGS
	can_adjust = FALSE

/obj/item/clothing/under/costume/cyberpunksleek/long
	name = "long modern sweater"
	desc = "Длинный свитер в современном стиле, который обычно носят на более городских планетах, изготовлен на подкладке из неоламинированного волокна."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/uniform_digi.dmi'
	icon_state = "cyberpunksleek_long"
	item_state = "cyberpunksleek_long"
	body_parts_covered = CHEST|GROIN|ARMS|LEGS
	can_adjust = FALSE

/obj/item/clothing/under/pentatop
	name = "Pentagram Crop Top"
	desc = "Для тех девушек-готов, у которых есть большая грудь, которую можно показать."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/uniform_digi.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC
	icon_state = "pentatop"
	item_state = "pentatop"
	body_parts_covered = CHEST|GROIN
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	alternate_worn_layer = DRESS_LAYER

// GWTB-inspired stuff wooo
/obj/item/clothing/under/goner
	name = "trencher uniform"
	desc = "Утилитарная форма суровой войны. У этого есть корпоративные знаки отличия фиолетового цвета."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/uniform_digi.dmi'
	icon_state = "goner_uniform"
	can_adjust = FALSE
	armor_type = /datum/armor/under_goner // Security uniform's + BIO&RAD

/obj/item/clothing/under/goner/fake
	name = "trencher uniform replica"
	desc = "90% копия униформы No Man's Land."
	armor_type = /datum/armor/none

/obj/item/clothing/under/goner/fake/poly
	name = "polychromic trencher uniform"
	desc = "Утилитарная униформа с полихромными пятнами."
	var/list/poly_colors = list("#E6E6E6")

/obj/item/clothing/under/goner/fake/poly/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 1)

/obj/item/clothing/under/goner/red
	name = "red trencher uniform"
	desc = "Утилитарная форма суровой войны с красными знаками отличия."
	icon_state = "goner_uniform_r"

/obj/item/clothing/under/goner/green
	name = "green trencher uniform"
	desc = "Утилитарная форма суровой войны с зелеными знаками различия."
	icon_state = "goner_uniform_g"

/obj/item/clothing/under/goner/blue
	name = "blue trencher uniform"
	desc = "Утилитарная форма суровой войны с синими знаками различия."
	icon_state = "goner_uniform_b"

/obj/item/clothing/under/goner/yellow
	name = "yellow trencher uniform"
	desc = "Утилитарная униформа суровой войны с желтыми знаками отличия."
	icon_state = "goner_uniform_y"

/obj/item/clothing/under/misc/leia_outfit
	name = "space princess outfit"
	desc = "Цепочка для эротического удушения вашего Мастера в комплект не входит."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "leia"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/misc/leia_outfit/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#C61818", "#D4AF37"), 2)

/obj/item/clothing/under/performer/polychromic
	name = "polychromic performers one piece"
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "poly_performer"
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/performer/polychromic/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#ffffff"), 1)

/obj/item/clothing/under/rank/cargo/miner/lavaland/stripper
	name = "explorer stripper outfit"
	desc = "Это не может соответствовать дресс-коду, не так ли?"
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	icon_state = "explorerstripper"
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/misc/stripper/black
	name = "black stripper outfit"
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon= 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "syclothing"
	item_state = "syclothing"
	can_adjust = FALSE
	body_parts_covered = CHEST

/obj/item/clothing/under/misc/stripper/white
	name = "white stripper outfit"
	icon = 'modular_splurt/icons/mob/clothing/lewd_clothing/uniform/lewd_uniform.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/lewd_clothing/uniform/lewd_uniform.dmi'
	icon_state = "stripper_white"
	item_state = "stripper_white_obj"
	can_adjust = FALSE
	body_parts_covered = CHEST

// Prison Jumpsuit/Jumpskirt override to allow reskins
/obj/item/clothing/under/rank/prisoner
	reskin_binding = COMSIG_CLICK_CTRL
	unique_reskin = list(
		"max-sec"			= list("icon_state" = "maxprisoner", "icon" = 'modular_splurt/icons/obj/clothing/uniforms.dmi', "mob_overlay_icon" = 'modular_splurt/icons/mobs/clothing/uniform.dmi', "anthro_mob_worn_overlay" = 'modular_splurt/icons/mobs/clothing/uniform_digi.dmi'),
		"high-sec"			= list("icon_state" = "highprisoner", "icon" = 'modular_splurt/icons/obj/clothing/uniforms.dmi', "mob_overlay_icon" = 'modular_splurt/icons/mobs/clothing/uniform.dmi', "anthro_mob_worn_overlay" = 'modular_splurt/icons/mobs/clothing/uniform_digi.dmi'),
		"med-sec"			= list("icon_state" = "prisoner", "icon" = 'icons/obj/clothing/uniforms.dmi', "mob_overlay_icon" = null, "anthro_mob_worn_overlay" = null),
		"low-sec"			= list("icon_state" = "lowprisoner", "icon" = 'modular_splurt/icons/obj/clothing/uniforms.dmi', "mob_overlay_icon" = 'modular_splurt/icons/mobs/clothing/uniform.dmi', "anthro_mob_worn_overlay" = 'modular_splurt/icons/mobs/clothing/uniform_digi.dmi'),
		"prot-sec"			= list("icon_state" = "protprisoner", "icon" = 'modular_splurt/icons/obj/clothing/uniforms.dmi', "mob_overlay_icon" = 'modular_splurt/icons/mobs/clothing/uniform.dmi', "anthro_mob_worn_overlay" = 'modular_splurt/icons/mobs/clothing/uniform_digi.dmi'),
		"vampire"			= list("icon_state" = "blackprisoner", "icon" = 'modular_splurt/icons/obj/clothing/uniforms.dmi', "mob_overlay_icon" = 'modular_splurt/icons/mobs/clothing/uniform.dmi', "anthro_mob_worn_overlay" = 'modular_splurt/icons/mobs/clothing/uniform_digi.dmi')
	)

/obj/item/clothing/under/rank/prisoner/reskin_obj(mob/M)
	. = ..()
	name = "prison [current_skin] jumpsuit"

/obj/item/clothing/under/rank/prisoner/skirt
	unique_reskin = list(
		"max-sec"			= list("icon_state" = "maxprisoner_skirt", "icon" = 'modular_splurt/icons/obj/clothing/uniforms.dmi', "mob_overlay_icon" = 'modular_splurt/icons/mobs/clothing/uniform.dmi'),
		"high-sec"			= list("icon_state" = "highprisoner_skirt", "icon" = 'modular_splurt/icons/obj/clothing/uniforms.dmi', "mob_overlay_icon" = 'modular_splurt/icons/mobs/clothing/uniform.dmi'),
		"med-sec"			= list("icon_state" = "prisoner_skirt",  "icon" = 'icons/obj/clothing/uniforms.dmi', "mob_overlay_icon" = null),
		"low-sec"			= list("icon_state" = "lowprisoner_skirt", "icon" = 'modular_splurt/icons/obj/clothing/uniforms.dmi', "mob_overlay_icon" = 'modular_splurt/icons/mobs/clothing/uniform.dmi'),
		"prot-sec"			= list("icon_state" = "protprisoner_skirt", "icon" = 'modular_splurt/icons/obj/clothing/uniforms.dmi', "mob_overlay_icon" = 'modular_splurt/icons/mobs/clothing/uniform.dmi'),
		"vampire"			= list("icon_state" = "blackprisoner_skirt", "icon" = 'modular_splurt/icons/obj/clothing/uniforms.dmi', "mob_overlay_icon" = 'modular_splurt/icons/mobs/clothing/uniform.dmi')
	)

/obj/item/clothing/under/rank/prisoner/skirt/reskin_obj(mob/M)
	. = ..()
	name = "prison [current_skin] jumpskirt"

// Vore station import/improvement

/obj/item/clothing/under/misc/wench
	name = "Wench's Dress"
	desc = "Белое платье в стиле старой буфетчицы. Дерзко!"
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "wench"
	item_state = "wench"
	can_adjust = TRUE
	alt_covers_chest = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|GROIN|LEGS
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/wench/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#ffffff", "#242424", "96710f"), 3)
	if(adjusted)
		AddElement(/datum/element/polychromic)

/obj/item/clothing/under/misc/tian_dress
	name = "Tian Dress"
	desc= "Простое, облегающее фиолетовое платье."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "tian_dress"
	item_state = "tian_dress"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|GROIN|LEGS
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/tian_dress/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#7c1649", "#006cec"), 2)

/obj/item/clothing/under/misc/vneck
	name = "V-neck Dress"
	desc = "Черное платье с V-образным вырезом и объемным вырезом, покрытым прозрачной сеткой."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "vneckdress"
	item_state = "vneckdress"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|GROIN|LEGS
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/vneck/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#1c1c1c"), 1)

/obj/item/clothing/under/misc/revealingdress
	name = "Revealing Dress"
	desc = "Очень откровенное полихромное платье. Целесообразна ли эта работа?"
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "revealingdress"
	item_state = "revealingdress"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|GROIN|LEGS
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/revealingdress/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#211919", "#4ce2ff"), 2)

/obj/item/clothing/under/misc/rippedpunk
	name = "ripped punk jeans"
	desc = "Черные рваные джинсы и топ в сетку. Какой панк."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/uniform_digi.dmi'
	icon_state = "rippedpunk"
	item_state = "rippedpunk"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC
	body_parts_covered = CHEST|GROIN|ARMS|LEGS

/obj/item/clothing/under/misc/rippedpunk/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#211919", "#4ce2ff"), 2)

/obj/item/clothing/under/misc/gothic
	name = "gothic dress"
	desc = "Полихромное платье с прозрачной сеткой поверх него в стиле старой школьной готики."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "gothic"
	item_state = "gothic"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|GROIN|LEGS
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/gothic/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#232323", "#232323", "#232323", "#232323"), 4)

/obj/item/clothing/under/misc/pentagram
	name = "pentagram dress"
	desc = "Полихромное платье с бретелями на груди в форме пентаграммы."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "pentagram"
	item_state = "pentagram"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|GROIN|LEGS
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/pentagram/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#211919", "#232323"), 2)

/obj/item/clothing/under/misc/swoop
	name = "swooped dress"
	desc = "Полихромное платье, спадающее набок."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "swoop"
	item_state = "swoop"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|GROIN|LEGS
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/swoop/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#f2ce66", "#272525"), 2)

/obj/item/clothing/under/misc/asym
	name = "asymmetrical slit skirt"
	desc = "Футуристическая униформа с асимметричной юбкой с разрезом. Модно!"
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "asym"
	item_state = "asym"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|GROIN|LEGS
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/asym/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#8abe67", "#8abe67"), 2)

/obj/item/clothing/under/misc/sheer
	name = "sheer dress"
	desc = "Совершенно прозрачное платье. Лучше всего носить без ничего под ним!"
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "sheer"
	item_state = "sheer"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|GROIN|LEGS
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/sheer/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#3e769c"), 1)

/obj/item/clothing/under/misc/corsetdress
	name = "corset dress"
	desc = "Полихромное платье с корсетом действительно сделает девушку эффектной."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "corsetdress"
	item_state = "corsetdress"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|GROIN|LEGS
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/corsetdress/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#1e1b1e", "#f6efdb", "#4b6c5a", "#d4ccb3"), 4)

/obj/item/clothing/under/misc/miniskirt
	name = "fashionable miniskirt"
	desc = "Непрактично короткая мини-юбка, которая якобы произвела фурор в местной моде."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "miniskirt"
	item_state = "miniskirt"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = GROIN
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/miniskirt/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#0e0e0e"), 1)

/obj/item/clothing/under/misc/miniskirt_sheer
	name = "fashionable sheer miniskirt"
	desc = "Непрактично короткая мини-юбка, можно ли ее вообще назвать одеждой?"
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "miniskirt_sheer"
	item_state = "miniskirt_sheer"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = GROIN
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/miniskirt_sheer/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#0e0e0e"), 1)

/obj/item/clothing/under/latex_bodysuit
	name = "latex bodysuit"
	desc = "Что-то вроде мягкого латекса, созданного для прикрытия твоих глупых мыслей."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "latexbodysuit"
	item_state = "latexbodysuit"
	body_parts_covered = CHEST|ARMS|LEGS|GROIN

/obj/item/clothing/under/latex_bodysuit/Initialize()
	. = ..()
	AddComponent(/datum/component/latex_lockable)
