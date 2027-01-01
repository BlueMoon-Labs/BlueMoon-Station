// Повседневная одежда из лодаута SPLURT, адаптированная под местные модели персонажей.
/obj/item/clothing/under/bm/akula_wetsuit
	name = "Shoredress wetsuit"
	desc = "Облегающий гидрокостюм фасона «Шордресс», популярного у акул. Контрастные полосы на груди и ногах помогают заметить пловца в воде."
	icon_state = "akula_wetsuit"
	item_state = "bl_suit"
	can_adjust = FALSE

/obj/item/clothing/under/bm/streetwear
	name = "casual streetwear"
	desc = "Свободная футболка с геометрическим принтом и потёртые синие джинсы."
	icon_state = "streetwear"
	item_state = "b_suit"
	can_adjust = FALSE

/obj/item/clothing/under/bm/striped_turtleneck
	name = "striped turtleneck"
	desc = "Мягкая водолазка в поперечную полоску и тёмные брюки с ремнём."
	icon_state = "striped_turtleneck"
	item_state = "gy_suit"
	can_adjust = FALSE

/obj/item/clothing/under/bm/striped_turtleneck/skirt
	name = "striped skirtleneck"
	desc = "Полосатая водолазка с высоким воротом и расклешённая чёрная юбка."
	icon_state = "striped_skirtleneck"
	item_state = "blackskirt"
	body_parts_covered = CHEST|GROIN|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON|USE_TAUR_CLIP_MASK

/obj/item/clothing/under/pants/high_waisted_jeans
	name = "high waisted jeans"
	desc = "Светлые джинсы с высокой талией, широким поясом и медной пуговицей."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniforms.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/uniforms_digi.dmi'
	icon_state = "high_waisted_jeans"
	item_state = "b_suit"

/obj/item/clothing/under/bm/gift_ribbon
	name = "Gift ribbon"
	desc = "Ты знаешь, как этим пользоваться, верно? Знаешь... да?"
	icon_state = "gift_ribbon"
	mutantrace_variation = STYLE_DIGITIGRADE|USE_TAUR_CLIP_MASK|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/bm/sigu
	name = "SIGU"
	desc = "Тактическая форма подразделения особо специального назначения."
	icon_state = "sigu"
	item_state = "coatsecurity"
	body_parts_covered = CHEST|ARMS
	armor_type = /datum/armor/sigu

/obj/item/clothing/under/bm/regaloutfit
	name = "Regal-Looking Feminine Outfit"
	desc = "Эротический топ и трусики под юбкой. Повсюду, на складках, видны золотые вставки — какое богатство!"
	icon_state = "regal"
	item_state = "capspacehelmet"
	body_parts_covered = CHEST|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	armor_type = /datum/armor/light_duty
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/bm/utility
	name = "green utility uniform"
	desc = "Зелёная служебная униформа, подозрительно похожая на ту, что носят терраны."
	icon_state = "utilgreen"

/obj/item/clothing/under/bm/utility/navy
	name = "navy utility uniform"
	desc = "Тёмно-синяя служебная униформа, которую чаще всего носит флот Солнечного правительства."
	icon_state = "utilnavy"

/obj/item/clothing/under/bm/utility/tan
	name = "tan utility uniform"
	desc = "Песочная рабочая униформа. Теперь вам нужна только СРАНАЯ АВИАПОДДЕРЖКА!"
	icon_state = "utiltan"

/obj/item/clothing/under/bm/chronos
	name = "new mecca uniform"
	desc = "В этом костюме твой дедушка трахал кромага."
	icon_state = "torch_uniform"
	mutantrace_variation = STYLE_DIGITIGRADE|USE_TAUR_CLIP_MASK|STYLE_NO_ANTHRO_ICON
	can_adjust = FALSE
	body_parts_covered = CHEST|GROIN|LEGS|FEET|ARMS
	flags_inv = HIDEGLOVES|HIDESHOES
	alt_covers_chest = FALSE

/obj/item/clothing/under/dress/white
	name = "white dress"
	desc = "Облегающее белое платье"
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "dress_white"
	item_state = "dress_white"
	body_parts_covered = CHEST|GROIN
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE

/obj/item/clothing/under/dress/skirt/blackjumpskirt
	name = "black jumpskirt"
	desc = "Черная юбка-комбинезон, с розовой майкой."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "blackjumpskirt"
	item_state = "blackjumpskirt"
	body_parts_covered = CHEST|GROIN|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE

/obj/item/clothing/under/dress/gown
	name = "silk gown"
	desc = "Длинное шелковистое платье без рукавов с расклешенным подолом."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "gowndress"
	item_state = "gowndress"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE
	flags_inv = HIDESHOES

/obj/item/clothing/under/dress/longdress
	name = "maxi dress"
	desc = "Платье без рукавов, доходящее до щиколоток."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "longdress"
	item_state = "longdress"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE
	flags_inv = HIDESHOES

/obj/item/clothing/under/dress/skirt/nightie
	name = "transparent nightie"
	desc = "Знаменитая девичья ночная рубашка. Сквозь неё всё видно!"
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "nightie"
	item_state = "nightie"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE

/obj/item/clothing/under/dress/skirt/shortdress
	name = "short dress"
	desc = "Короткое простое платье без рукавов."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "shortdress"
	item_state = "shortdress"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE

/obj/item/clothing/under/dress/skirt/minidress
	name = "mini dress"
	desc = "Очень короткое простое платье без рукавов. Оно почти ничего не прикрывает!"
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "minidress"
	item_state = "minidress"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE

/obj/item/clothing/under/dress/skirt/tightevening
	name = "tight evening dress"
	desc = "Модное короткое однотонное платье без рукавов. Оно действительно тесное!"
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "tightevening"
	item_state = "tightevening"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE

/obj/item/clothing/under/dress/skirt/leather
	name = "leather skirt"
	desc = "Короткая кожаная юбка."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "skirt_leather"
	item_state = "skirt_leather"
	body_parts_covered = GROIN
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE

/obj/item/clothing/under/dress/skirt/short
	name = "short skirt"
	desc = "Короткая юбка из какого-то полуглянцевого материала."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "skirt_short"
	item_state = "skirt_short"
	body_parts_covered = GROIN
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE

/obj/item/clothing/under/dress/skirt/long
	name = "long skirt"
	desc = "Длинная юбка из полуглянцевого материала, доходящая до щиколоток."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "skirt_long"
	item_state = "skirt_long"
	body_parts_covered = GROIN|LEGS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE
	flags_inv = HIDESHOES

/obj/item/clothing/under/dress/skirt/pleatedmedium
	name = "pleated skirt"
	desc = "Плиссированная юбка из полуглянцевого материала."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "skirt_pleated"
	item_state = "skirt_pleated"
	body_parts_covered = GROIN
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE

/obj/item/clothing/under/dress/skirt/pleatedshort
	name = "short pleated skirt"
	desc = "Короткая плиссированная юбка из полуглянцевого материала."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "skirt_pleatedshort"
	item_state = "skirt_pleatedshort"
	body_parts_covered = GROIN
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE

/obj/item/clothing/under/dress/vintage
	name = "vintage dress"
	desc = "Вызывает желание танцевать!"
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "vintage_dress"
	item_state = "vintage_dress"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE

/obj/item/clothing/under/dress/polychromic/evening
	name = "fancy evening dress"
	desc = "Вечернее платье из тончайшего шёлка."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "evening"
	item_state = "evening"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = GROIN|CHEST|ARMS
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE
	var/list/poly_colors = list("#391D2B", "#F96C72")

/obj/item/clothing/under/dress/polychromic/evening/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 2)

/obj/item/clothing/under/dress/party
	name = "party dress"
	desc = "Необычно и со стилем!"
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "party_dress"
	item_state = "party_dress"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE

/obj/item/clothing/under/dress/skirt/transparent
	name = "transparent skirt"
	desc = "Прозрачная юбка для наложниц и исполнительниц танца живота!"
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "skirt_transparent"
	item_state = "skirt_transparent"
	body_parts_covered = GROIN
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE

/obj/item/clothing/under/dress/skirt/toga
	name = "half-shoulder white toga"
	desc = "Короткая простая тога из ткани, закрывающая лишь одно плечо. На ней красивая шарообразная золотая пуговица."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "toga"
	item_state = "toga"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE

/obj/item/clothing/under/dress/skirt/lustymaid
	name = "Revealing Maid Uniform"
	desc = "Сексуальная униформа горничной с глубоким вырезом спереди, открывающим грудь или бюстгальтер, и короткой юбкой, обнажающей бёдра."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "maid_revealing"
	item_state = "maid_revealing"
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/dress/skirt/maidsexy
	name = "Sexy Maid Uniform"
	desc = "Сексуальная униформа горничной, открывающая всё."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "sexymaid"
	item_state = "sexymaid"
	body_parts_covered = CHEST|GROIN
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE	// Yeah, this flag isn't exactly working properly here. I'll still use toggle_jumpsuit_adjust() override for clarity though
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/dress/skirt/maidsexy/toggle_jumpsuit_adjust()
	if(!body_parts_covered)
		to_chat(usr, "<span class='notice'>Вы поправили [src], теперь она полностью закрывает ваше тело.</span>")
		body_parts_covered = CHEST|GROIN
	else
		to_chat(usr, "<span class='notice'>Вы приспустили [src], частично оголив ваши формы.</span>")
		body_parts_covered = NONE
	return TRUE

/obj/item/clothing/under/dress/skirt/maidsexy/examine(mob/user)
	. = ..()
	if(!body_parts_covered)
		. += "Alt-click для нормального стиля ношения."
	else
		. += "Alt-click для повседневного стиля ношения."

/obj/item/clothing/under/dress/turtledress
	name = "Turtleneck dress"
	desc = "Оно движется вместе с телом и выгодно подчёркивает внешность, привлекая внимание к лицу и зрительно вытягивая силуэт."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "turtledress"
	item_state = "turtledress"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE

/obj/item/clothing/under/commissar
	name = "Commissar Uniform"
	desc = "Отличный способ косплеить героя Империума!"
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/uniform_digi.dmi'
	icon_state = "commissar"
	item_state = "commissar"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC

/obj/item/clothing/under/poly_sweater
	name = "polychromic sweater"
	desc = "Полихромный свитер."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "poly_sweater"
	item_state = "poly_sweater"
	body_parts_covered = CHEST | ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE

/obj/item/clothing/under/bm/hunterhide
	name = "Hunter's drips"
	desc = "Дряхлые обноски"
	icon_state = "hunterhide_uniform"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	alt_covers_chest = TRUE

/obj/item/clothing/under/poly_sweater/verb/worn_layer()
	set name = "Change worn layer"
	set category = "Object"
	set src in usr
	if(iscarbon(usr) && usr.get_item_by_slot(ITEM_SLOT_SHIRT) == src)
		to_chat(span_notice("You must take it off first!"))
		return
	else
		var/choice = tgui_alert(usr, "Select worn layer.", "Layer", list("Accessory", "Undershirt",  "Uniform"))
		switch(choice)
			if("Accessory")
				new /obj/item/clothing/accessory/poly_sweater(usr.loc)
				for(var/obj/item/clothing/accessory/poly_sweater/C in usr.loc)
					C.color = src.color
					C.name = src.name
					C.desc = src.desc
				to_chat(usr, span_notice("Now wearing as undershirt!"))
				qdel(src)
			if("Undershirt")
				new /obj/item/clothing/underwear/shirt/poly_sweater(usr.loc)
				for(var/obj/item/clothing/underwear/shirt/poly_sweater/A in usr.loc)
					A.color = src.color
					A.name = src.name
					A.desc = src.desc
				to_chat(usr, span_notice("Now wearing as undershirt!"))
				qdel(src)
			if("Uniform")
				new /obj/item/clothing/under/poly_sweater(usr.loc)
				for(var/obj/item/clothing/under/poly_sweater/U in usr.loc)
					U.color = src.color
					U.name = src.name
					U.desc = src.desc
				to_chat(usr, span_notice("Now wearing as uniform!"))
				qdel(src)

/obj/item/clothing/under/poly_sweater_shoulderless
	name = "shoulderless polychromic sweater"
	desc = "Полихромный свитер для девушек, которые любят оголять плечи."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "poly_sweater_shoulderless"
	item_state = "poly_sweater_shoulderless"
	body_parts_covered = CHEST | ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE

/obj/item/clothing/under/poly_sweater_shoulderless/verb/worn_layer()
	set name = "Change worn layer"
	set category = "Object"
	set src in usr
	if(iscarbon(usr) && usr.get_item_by_slot(ITEM_SLOT_SHIRT) == src)
		to_chat(span_notice("You must take it off first!"))
		return
	else
		var/choice = tgui_alert(usr, "Select worn layer.", "Layer", list("Accessory", "Undershirt",  "Uniform"))
		switch(choice)
			if("Accessory")
				new /obj/item/clothing/accessory/poly_sweater_shoulderless(usr.loc)
				for(var/obj/item/clothing/accessory/poly_sweater_shoulderless/C in usr.loc)
					C.color = src.color
					C.name = src.name
					C.desc = src.desc
				to_chat(usr, span_notice("Now wearing as undershirt!"))
				qdel(src)
			if("Undershirt")
				new /obj/item/clothing/underwear/shirt/poly_sweater_shoulderless(usr.loc)
				for(var/obj/item/clothing/underwear/shirt/poly_sweater_shoulderless/A in usr.loc)
					A.color = src.color
					A.name = src.name
					A.desc = src.desc
				to_chat(usr, span_notice("Now wearing as undershirt!"))
				qdel(src)
			if("Uniform")
				new /obj/item/clothing/under/poly_sweater_shoulderless(usr.loc)
				for(var/obj/item/clothing/under/poly_sweater_shoulderless/U in usr.loc)
					U.color = src.color
					U.name = src.name
					U.desc = src.desc
				to_chat(usr, span_notice("Now wearing as uniform!"))
				qdel(src)

/obj/item/clothing/under/poly_sweater_shoulderlessalt
	name = "shoulderless polychromic sweater alt"
	desc = "Полихромный свитер для девушек, которые любят оголять плечи."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "poly_sweater_shoulderlessalt"
	item_state = "poly_sweater_shoulderlessalt"
	body_parts_covered = CHEST | ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE

/obj/item/clothing/under/poly_sweater_shoulderlessalt/verb/worn_layer()
	set name = "Change worn layer"
	set category = "Object"
	set src in usr
	if(iscarbon(usr) && usr.get_item_by_slot(ITEM_SLOT_SHIRT) == src)
		to_chat(span_notice("You must take it off first!"))
		return
	else
		var/choice = tgui_alert(usr, "Select worn layer.", "Layer", list("Accessory", "Undershirt",  "Uniform"))
		switch(choice)
			if("Accessory")
				new /obj/item/clothing/accessory/poly_sweater_shoulderlessalt(usr.loc)
				for(var/obj/item/clothing/accessory/poly_sweater_shoulderlessalt/C in usr.loc)
					C.color = src.color
					C.name = src.name
					C.desc = src.desc
				to_chat(usr, span_notice("Now wearing as undershirt!"))
				qdel(src)
			if("Undershirt")
				new /obj/item/clothing/underwear/shirt/poly_sweater_shoulderlessalt(usr.loc)
				for(var/obj/item/clothing/underwear/shirt/poly_sweater_shoulderlessalt/A in usr.loc)
					A.color = src.color
					A.name = src.name
					A.desc = src.desc
				to_chat(usr, span_notice("Now wearing as undershirt!"))
				qdel(src)
			if("Uniform")
				new /obj/item/clothing/under/poly_sweater_shoulderlessalt(usr.loc)
				for(var/obj/item/clothing/under/poly_sweater_shoulderlessalt/U in usr.loc)
					U.color = src.color
					U.name = src.name
					U.desc = src.desc
				to_chat(usr, span_notice("Now wearing as uniform!"))
				qdel(src)

/obj/item/clothing/under/poly_keyholesweater
	name = "polychromic keyhole sweater"
	desc = "Какой вообще в этом смысл?"
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniform.dmi'
	icon_state = "poly_keyholesweater"
	item_state = "poly_keyholesweater"
	body_parts_covered = CHEST | ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE

/obj/item/clothing/under/poly_keyholesweater/verb/worn_layer()
	set name = "Change worn layer"
	set category = "Object"
	set src in usr
	if(iscarbon(usr) && usr.get_item_by_slot(ITEM_SLOT_SHIRT) == src)
		to_chat(span_notice("You must take it off first!"))
		return
	else
		var/choice = tgui_alert(usr, "Select worn layer.", "Layer", list("Accessory", "Undershirt",  "Uniform"))
		switch(choice)
			if("Accessory")
				new /obj/item/clothing/accessory/poly_keyholesweater(usr.loc)
				for(var/obj/item/clothing/accessory/poly_keyholesweater/C in usr.loc)
					C.color = src.color
					C.name = src.name
					C.desc = src.desc
				to_chat(usr, span_notice("Now wearing as undershirt!"))
				qdel(src)
			if("Undershirt")
				new /obj/item/clothing/underwear/shirt/poly_keyholesweater(usr.loc)
				for(var/obj/item/clothing/underwear/shirt/poly_keyholesweater/A in usr.loc)
					A.color = src.color
					A.name = src.name
					A.desc = src.desc
				to_chat(usr, span_notice("Now wearing as undershirt!"))
				qdel(src)
			if("Uniform")
				new /obj/item/clothing/under/poly_keyholesweater(usr.loc)
				for(var/obj/item/clothing/under/poly_keyholesweater/U in usr.loc)
					U.color = src.color
					U.name = src.name
					U.desc = src.desc
				to_chat(usr, span_notice("Now wearing as uniform!"))
				qdel(src)

/obj/item/clothing/under/bm/sergal_stylish_uniform
	name = "Sergal stylish uniform"
	icon_state = "stylish_uniform"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP

/obj/item/clothing/under/bm/sergal_stylish_dress
	name = "Sergal stylish dress"
	icon_state = "stylish_dress"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/bm/sergal_brown_bib
	name = "Sergal brown bib"
	icon_state = "brown_bib"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/bm/sergal_blue_clothing
	name = "Sergal blue clothing"
	icon_state = "blue_clothing"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/bm/sergal_green_uniform
	name = "Sergal green uniform"
	icon_state = "green_uniform"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/bm/sergal_body_chain
	name = "Sergal body chain"
	icon_state = "body_chain"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/bm/sergal_gray_uniform
	name = "Shigu clan kimono"
	icon_state = "gray_uniform"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/bm/aristocratic_uniform
	name = "Aristocratic Uniform"
	icon_state = "aristocratic_uniform"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	always_reskinnable = TRUE
	can_adjust = FALSE
	unique_reskin = list("Parade" = list(RESKIN_ICON_STATE = "aristocratic_uniform_parade"),
						"Base" = list(RESKIN_ICON_STATE = "aristocratic_uniform"))

/obj/item/clothing/under/bm/yun_outfit
	name = "strange chinese clothing"
	desc = "Готовьтесь к битве, готовьтесь к войне, готовьтесь к настоящей КРОВАВОЙ ВОЙНЕ STREET FIGHTER!"
	icon = 'modular_bluemoon/icons/mob/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniforms.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/uniforms_digi.dmi'
	icon_state = "yun"
	item_state = "yun"
	mutantrace_variation = STYLE_DIGITIGRADE
	can_adjust = FALSE
