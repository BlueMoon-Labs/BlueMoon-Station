/obj/item/clothing/under/misc/pj/red
	name = "red pj's"
	desc = "Одежда для сна."
	icon_state = "red_pyjamas"
	item_state = "w_suit"
	can_adjust = FALSE

/obj/item/clothing/under/misc/pj/blue
	name = "blue pj's"
	desc = "Одежда для сна."
	icon_state = "blue_pyjamas"
	item_state = "w_suit"
	can_adjust = FALSE

/obj/item/clothing/under/misc/patriotsuit
	name = "Patriotic Suit"
	desc = "Мотоцикл в комплект не входит."
	icon_state = "ek"
	item_state = "ek"
	can_adjust = FALSE

/obj/item/clothing/under/rank/prisoner
	name = "prison jumpsuit"
	desc = "Это стандартизированная одежда заключенного НаноТрейзен. Датчики его костюма застряли в положении \"Fully On\"."
	icon_state = "prisoner"
	item_state = "prisoner"
	sensor_mode = SENSOR_COORDS
	sensor_flags = SENSOR_LOCKED

/obj/item/clothing/under/rank/prisoner/skirt
	name = "prison jumpskirt"
	desc = "Это стандартизированная одежда заключенного НаноТрейзен. Датчики его костюма застряли в положении \"Fully On\"."
	icon_state = "prisoner_skirt"
	item_state = "prisoner_skirt"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/prisoner/syndicate
	name = "syndicate prisoner jumpsuit"
	desc = "Малиново-красный комбинезон, который носят пленники синдиката. Его датчики закорочены."
	color = "#992300"
	has_sensor = FALSE

/obj/item/clothing/under/rank/prisoner/skirt/syndicate
	name = "syndicate prisoner jumpskirt"
	desc = "Малиново-красная юбка-комбинезон, которую носят пленники синдиката. Его датчики закорочены."
	color = "#992300"
	has_sensor = FALSE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/mailman
	name = "mailman's jumpsuit"
	desc = "<i>'Специальная доставка!'</i>"
	icon_state = "mailman"
	item_state = "b_suit"

/obj/item/clothing/under/misc/psyche
	name = "psychedelic jumpsuit"
	desc = "Круто!"
	icon_state = "psyche"
	item_state = "p_suit"

/obj/item/clothing/under/misc/vice_officer
	name = "vice officer's jumpsuit"
	desc = "Это стандартный наряд симпатичного мальчика, который можно увидеть в Holo-Vision."
	icon_state = "vice"
	item_state = "gy_suit"
	can_adjust = FALSE


/obj/item/clothing/under/misc/adminsuit
	name = "administrative cybernetic jumpsuit"
	icon_state = "syndicate"
	item_state = "bl_suit"
	desc = "Кибернетически усовершенствованный комбинезон, используемый для административных обязанностей."
	gas_transfer_coefficient = 0.01
	permeability_coefficient = 0.01
	body_parts_covered = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	armor_type = /datum/armor/adminsuit //wound defense at 100 wont stop wounds
	cold_protection = CHEST | GROIN | LEGS | FEET | ARMS | HANDS
	min_cold_protection_temperature = SPACE_SUIT_MIN_TEMP_PROTECT
	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = SPACE_SUIT_MAX_TEMP_PROTECT
	can_adjust = FALSE
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/under/misc/burial
	name = "burial garments"
	desc = "Традиционная погребальная одежда начала 22 века."
	icon_state = "burial"
	item_state = "burial"
	has_sensor = NO_SENSORS

/obj/item/clothing/under/misc/overalls
	name = "laborer's overalls"
	desc = "Комплект прочного комбинезона для выполнения работы."
	icon_state = "overalls"
	item_state = "lb_suit"
	can_adjust = FALSE

/obj/item/clothing/under/misc/assistantformal
	name = "assistant's formal uniform"
	desc = "Формальная одежда ассистента. Зачем ассистенту формальная одежда, пока неизвестно."
	icon_state = "assistant_formal"
	item_state = "gy_suit"
	can_adjust = FALSE

/obj/item/clothing/under/misc/staffassistant
	name = "staff assistant's jumpsuit"
	desc = "Это обычный серый комбинезон. Во всяком случае, примерно столько стоят помощники."
	icon = 'goon/icons/obj/item_js_rank.dmi'
	mob_overlay_icon = 'goon/icons/mob/worn_js_rank.dmi'
	icon_state = "assistant"
	item_state = "gy_suit"
	mutantrace_variation = USE_TAUR_CLIP_MASK

/obj/item/clothing/under/croptop
	name = "crop top"
	desc = "Мы сэкономили деньги, подарив вам половину рубашки!"
	icon_state = "croptop"
	body_parts_covered = CHEST|GROIN|ARMS
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE

/obj/item/clothing/under/plasmaman
	name = "plasma envirosuit"
	desc = "Специальный защитный костюм, который позволяет плазменным формам жизни безопасно существовать в насыщенной кислородом среде и автоматически тушит их в случае кризиса. Несмотря на герметичность, он не пригоден для размещения в космосе."
	icon_state = "plasmaman"
	item_state = "plasmaman"
	armor_type = /datum/armor/under_plasmaman
	body_parts_covered = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	mutantrace_variation = USE_TAUR_CLIP_MASK
	can_adjust = FALSE
	strip_delay = 80
	var/next_extinguish = 0
	var/extinguish_cooldown = 100
	var/extinguishes_left = 5

/obj/item/clothing/under/plasmaman/examine(mob/user)
	. = ..()
	. += "<span class='notice'>There are [extinguishes_left] extinguisher charges left in this suit.</span>"

/obj/item/clothing/under/plasmaman/proc/Extinguish(mob/living/carbon/human/H)
	if(!istype(H))
		return
	if(H.on_fire)
		if(extinguishes_left)
			if(next_extinguish > world.time)
				return
			next_extinguish = world.time + extinguish_cooldown
			extinguishes_left--
			H.visible_message("<span class='warning'>[H]'s suit automatically extinguishes [H.ru_na()]!</span>","<span class='warning'>Your suit automatically extinguishes you.</span>")
			H.ExtinguishMob()
			new /obj/effect/particle_effect/water(get_turf(H))
	return FALSE

/obj/item/clothing/under/plasmaman/attackby(obj/item/E, mob/user, params)
	..()
	if (istype(E, /obj/item/extinguisher_refill))
		if (extinguishes_left == 5)
			to_chat(user, "<span class='notice'>The inbuilt extinguisher is full.</span>")
			return
		else
			extinguishes_left = 5
			to_chat(user, "<span class='notice'>You refill the suit's built-in extinguisher, using up the cartridge.</span>")
			qdel(E)
			return
	return

/obj/item/extinguisher_refill
	name = "envirosuit extinguisher cartridge"
	desc = "Картридж со сжатой огнетушащей смесью, используемый для заправки автоматического огнетушителя в плазменных костюмах."
	icon_state = "plasmarefill"
	icon = 'icons/obj/device.dmi'

/obj/item/clothing/under/misc/gear_harness
	name = "Gear Harness"
	desc = "Простая, незаметная замена шлейки комбинезона."
	limb_integrity = 180
	icon_state = "gear_harness"
	item_state = "gear_harness"
	can_adjust = TRUE
	body_parts_covered = CHEST|GROIN

/obj/item/clothing/under/misc/gear_harness/examine(mob/user)
	. = ..()
	. += "<b>Alt-Click</b> to adjust coverage of your body."

/obj/item/clothing/under/misc/gear_harness/toggle_jumpsuit_adjust()
	if(!body_parts_covered)
		to_chat(usr, "<span class='notice'>Gear harness is now covering chest and groin.</span>")
		body_parts_covered = CHEST|GROIN
	else
		to_chat(usr, "<span class='notice'>Gear harness is no longer covering anything.</span>")
		body_parts_covered = NONE
	return TRUE

/obj/item/clothing/under/misc/durathread
	name = "durathread jumpsuit"
	desc = "Комбинезон изготовлен из дюратрида, его эластичные волокна обеспечивают некоторую защиту пользователю."
	icon_state = "durathread"
	item_state = "durathread"
	can_adjust = FALSE
	armor_type = /datum/armor/under_durathread

/obj/item/clothing/under/misc/durathread/skirt
	name = "durathread jumpskirt"
	desc = "Комбинезон изготовлен из дюратрида, его эластичные волокна обеспечивают некоторую защиту пользователю. Будучи короткой юбкой, она, естественно, не защищает ноги."
	icon_state = "duraskirt"
	item_state = "duraskirt"
	can_adjust = FALSE
	body_parts_covered = CHEST|GROIN|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/squatter
	name = "Slav Squatter Tracksuit"
	desc = "Цика блять."
	icon_state = "squatteroutfit"
	item_state = "squatteroutfit"
	alternate_screams = RUSSIAN_SCREAMS
	can_adjust = TRUE
	//mutantrace_variation = USE_TAUR_CLIP_MASK|STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/misc/squatter/pants
	name = "Slav Squatter Pants"
	icon_state = "squatterpants"
	item_state = "squatterpants"
	can_adjust = FALSE

/obj/item/clothing/under/misc/blue_camo
	name = "Russian Blue Camo"
	desc = "Брось и дай мне двадцатат!"
	icon_state = "russobluecamo"
	item_state = "russobluecamo"
	alternate_screams = RUSSIAN_SCREAMS
	can_adjust = TRUE
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/under/misc/keyholesweater
	name = "keyhole sweater"
	desc = "Какой вообще в этом смысл?"
	icon_state = "keyholesweater"
	item_state = "keyholesweater"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/under/misc/stripper
	name = "pink stripper outfit"
	icon_state = "stripper_p"
	item_state = "stripper_p"
	body_parts_covered = CHEST
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/misc/stripper/green
	name = "green stripper outfit"
	icon_state = "stripper_g"
	item_state = "stripper_g"

/obj/item/clothing/under/misc/stripper/mankini
	name = "pink mankini"
	icon_state = "mankini"
	item_state = "mankini"

/obj/item/clothing/under/misc/corporateuniform
	name = "corporate uniform"
	desc = "Удобный, плотно прилегающий комбинезон из материалов премиум-класса. Не космический."
	icon_state = "tssuit"
	item_state = "r_suit"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/under/misc/poly_shirt
	name = "polychromic button-up shirt"
	desc = "Модная рубашка на пуговицах, выполненная полихромными нитками."
	icon_state = "polysuit"
	item_state = "sl_suit"
	mutantrace_variation = NONE

/obj/item/clothing/under/misc/poly_shirt/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#FFFFFF", "#353535", "#353535"), 3)

/obj/item/clothing/under/misc/polyshorts
	name = "polychromic shorts"
	desc = "Для легкости движений и стиля."
	icon_state = "polyshorts"
	item_state = "rainbow"
	can_adjust = FALSE
	body_parts_covered = CHEST|GROIN|ARMS

/obj/item/clothing/under/misc/polyshorts/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#353535", "#808080", "#808080"), 3)

/obj/item/clothing/under/misc/polyjumpsuit
	name = "polychromic tri-tone jumpsuit"
	desc = "Оригинальный комбинезон, выполненный полихромными нитками."
	icon_state = "polyjump"
	item_state = "rainbow"
	can_adjust = FALSE
	mutantrace_variation = NONE

/obj/item/clothing/under/misc/polyjumpsuit/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#FFFFFF", "#808080", "#353535"), 3)

/obj/item/clothing/under/misc/poly_bottomless
	name = "polychromic bottomless shirt"
	desc = "Отлично подходит для демонстрации нижнего белья в сомнительном стиле."
	icon_state = "polybottomless"
	item_state = "rainbow"
	body_parts_covered = CHEST|ARMS	//Because there's no bottom included
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/misc/poly_bottomless/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#808080", "#FF3535"), 2)

/obj/item/clothing/under/misc/poly_tanktop
	name = "polychromic tank top"
	desc = "Для тех ленивых летних дней."
	icon_state = "polyshimatank"
	item_state = "rainbow"
	body_parts_covered = CHEST|GROIN
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	var/list/poly_states = 3
	var/list/poly_colors = list("#808080", "#FFFFFF", "#8CC6FF")

/obj/item/clothing/under/misc/poly_tanktop/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, poly_states)

/obj/item/clothing/under/misc/poly_tanktop/female
	name = "polychromic feminine tank top"
	desc = "Отлично подходит для стильной демонстрации груди. Не рекомендуется мужчинам."
	icon_state = "polyfemtankpantsu"
	poly_states = 2
	poly_colors = list("#808080", "#FF3535")

/obj/item/clothing/under/misc/black_dress
	name = "little black dress"
	desc = "Маленькое черное платье."
	icon_state = "littleblackdress_s"
	item_state = "littleblackdress_s"
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/pinktutu
	name = "pink tutu"
	desc = "Розовая пачка."
	icon_state = "pinktutu_s"
	item_state = "pinktutu_s"
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/bathrobe
	name = "bathrobe"
	desc = "Синий халат."
	icon_state = "bathrobe"
	item_state = "bathrobe"
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/misc/mechsuitred
	name = "red mech suit"
	desc = "Ты что, глупый?"
	icon_state = "red_mech_suit"
	item_state = "red_mech_suit"
	can_adjust = FALSE

/obj/item/clothing/under/misc/mechsuitwhite
	name = "white mech suit"
	desc = "...Мама?"
	icon_state = "white_mech_suit"
	item_state = "white_mech_suit"
	can_adjust = FALSE

/obj/item/clothing/under/misc/mechsuitblue
	name = "blue mech suit"
	desc = "Садитесь уже в чертового робота!"
	icon_state = "blue_mech_suit"
	item_state = "blue_mech_suit"
	can_adjust = FALSE

/obj/item/clothing/under/raccveralls_alt
	name = "Loose Overalls"
	desc = "Не очень тесный и определенно не сидящий по фигуре комбинезон."
	icon_state = "raccveralls_alt"
	item_state = "raccveralls_alt"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|USE_TAUR_CLIP_MASK

/obj/item/clothing/under/occult
	name = "Occult collector's outfit"
	desc = "Комплект одежды для щеголеватых людей, которые не боятся испачкаться."
	icon_state = "occultoutfit"
	body_parts_covered = CHEST|GROIN|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	can_adjust = FALSE
