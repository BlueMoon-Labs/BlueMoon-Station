// Одежда Кроликов

// Униформа
/obj/item/clothing/under/suit/lobotomy/rabbit
	name = "\improper r-corp uniform"
	desc = "Чёрная униформа с оранжевой полосой, которую носят наёмники корпорации R."
	armor_type = /datum/armor/rabbit
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniforms.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|USE_TAUR_CLIP_MASK|STYLE_NO_ANTHRO_ICON
	icon_state = "rabbit"

/obj/item/clothing/under/suit/lobotomy/rabbit/officer
	name = "\improper officer's uniform"
	desc = "Чёрная униформа с оранжевой полосой, которую носят лейтенанты корпорации R. Знаки различия на ней бронзовые."
	icon_state = "rabbitofficer"

// Шлем
/obj/item/clothing/head/rabbit_helmet //No armor since the ego-gears do it's job.
	name = "\improper rabbit team command helmet"
	desc = "Боевой шлем, который наёмники корпорации R носят в полевых условиях. Этот выглядит весьма необычно."
	armor_type = /datum/armor/rabbit_gear
	icon_state = "rabbit"
	icon = 'modular_bluemoon/icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/hats.dmi'
	flags_inv = HIDEFACIALHAIR | HIDEFACE | HIDEEYES | HIDEEARS | HIDEHAIR | HIDESNOUT
	visor_flags_inv = 0
	dynamic_hair_suffix = ""

/obj/item/clothing/head/rabbit_helmet/grunt
	name = "\improper rabbit team helmet"
	desc = "Боевой шлем, который наёмники корпорации R носят в полевых условиях."
	armor_type = /datum/armor/rabbit_gear
	icon_state = "rabbit"

/obj/item/clothing/head/rabbit_helmet/grunt/Initialize(mapload)
	. = ..()
	icon_state = pick("rabbit_grunt", "rabbit_grunt_one", "rabbit_grunt_two", "rabbit_grunt_three")
	if(prob(1))
		desc = "Я слушаю во все уши, честно."
		mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/large-worn-icons/32x64/head.dmi'
		icon_state = "rabbit_grunt_four"


// Верхняя одежда
/obj/item/clothing/suit/armor/ego_gear/rabbit
	name = "\improper rabbit team command suit"
	desc = "Бронированный боевой костюм командиров пехоты 4-й стаи корпорации R. Оранжевый плащ обозначает звание «капитан» и служит ориентиром для пехоты."
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	icon_state = "rabbit"
	armor_type = /datum/armor/rabbit_gear
	brc_mitigation_bonus = 15  // BLUEMOON ADD

/obj/item/clothing/suit/armor/ego_gear/rabbit/grunts
	name = "\improper rabbit suppressive suit"
	desc = "Бронированный боевой костюм штурмовиков лёгкой пехоты корпорации R. Плащ длинный, зато его материал хорошо задерживает осколки."
	icon_state = "rabbit_grunt"
	armor_type = /datum/armor/rabbit_gear
