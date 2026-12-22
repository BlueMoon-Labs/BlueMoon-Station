/obj/item/clothing/mask/muzzle
	name = "muzzle"
	desc = "Чтобы остановить этот ужасный шум."
	icon_state = "muzzle"
	item_state = "blindfold"
	flags_cover = MASKCOVERSMOUTH
	w_class = WEIGHT_CLASS_SMALL
	gas_transfer_coefficient = 0.9
	equip_delay_other = 20
	equip_delay_self = 20
	mutantrace_variation = STYLE_MUZZLE
	var/mute = MUFFLE_MUTE

/obj/item/clothing/mask/muzzle/Initialize()
	. = ..()
	AddComponent(/datum/component/latex_lockable)

/obj/item/clothing/mask/muzzle/attack_self(mob/user)
	if(!user)
		return FALSE
	interact(user)
	return TRUE

/obj/item/clothing/mask/muzzle/interact(mob/user)
	return ui_interact(user)

/obj/item/clothing/mask/muzzle/ui_state(mob/user)
	return GLOB.hands_state

/obj/item/clothing/mask/muzzle/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "LewdDeprivation", name)
		ui.open()

/obj/item/clothing/mask/muzzle/ui_data(mob/user)
	var/list/data = list()
	data["mute"] = mute
	data["levels"] = list(
		list("value" = MUFFLE_NONE, "label" = "Свободно", "desc" = ""),
		list("value" = MUFFLE_LOW, "label" = "Мягкая", "desc" = ""),
		list("value" = MUFFLE_MEDIUM, "label" = "Средняя", "desc" = ""),
		list("value" = MUFFLE_HIGH, "label" = "Сильная", "desc" = ""),
		list("value" = MUFFLE_MUTE, "label" = "Мут", "desc" = "Никаких звуков вообще")
	)
	return data

/obj/item/clothing/mask/muzzle/ui_act(action, params)
	if(..())
		return
	switch(action)
		if("set_mute")
			mute = text2num(params["level"])
			. = TRUE

/obj/item/clothing/mask/muzzle/attack_paw(mob/user, act_intent, attackchain_flags)
    if(iscarbon(user))
        var/mob/living/carbon/C = user
        if(src == C.wear_mask)
            if(HAS_TRAIT(src, TRAIT_NODROP))
                to_chat(user, span_warning("You need help taking this off!"))
                return
            else
                if(!do_after(C, 60, target = src))
                    return
    ..()

/obj/item/clothing/mask/surgical
	name = "sterile mask"
	desc = "Стерильная маска, предназначенная для предотвращения распространения заболеваний."
	icon_state = "sterile"
	item_state = "sterile"
	w_class = WEIGHT_CLASS_TINY
	flags_inv = HIDEFACE
	flags_cover = MASKCOVERSMOUTH
	visor_flags_inv = HIDEFACE
	visor_flags_cover = MASKCOVERSMOUTH
	gas_transfer_coefficient = 0.9
	permeability_coefficient = 0.01
	armor_type = /datum/armor/bio100
	actions_types = list(/datum/action/item_action/adjust)
	mutantrace_variation = STYLE_MUZZLE

/obj/item/clothing/mask/surgical/aesthetic
	name = "aesthetic sterile mask"
	desc = "Стерильная маска, предназначенная для предотвращения распространения заболеваний. Почему-то кажется, что этот не так уж и много делает."
	flags_inv = null
	flags_cover = null
	visor_flags_inv = null
	visor_flags_cover = null
	permeability_coefficient = 1
	armor_type = /datum/armor/bio100

/obj/item/clothing/mask/surgical/attack_self(mob/user)
	adjustmask(user)

/obj/item/clothing/mask/fakemoustache
	name = "fake moustache"
	desc = "Внимание: усы искусственные."
	icon_state = "fake-moustache"
	flags_inv = HIDEFACE
	mutantrace_variation = STYLE_MUZZLE

/obj/item/clothing/mask/fakemoustache/italian
	name = "italian moustache"
	desc = "Изготовлен из настоящих итальянских волосков усов. Вызывает у владельца непреодолимое желание бурно жестикулировать."
	modifies_speech = TRUE

/obj/item/clothing/mask/fakemoustache/italian/handle_speech(datum/source, list/speech_args)
	var/message = speech_args[SPEECH_MESSAGE]
	if(message[1] != "*" && message[1] != "!")
		message = " [message]"
		var/list/italian_words = strings("italian_replacement.json", "italian")

		for(var/key in italian_words)
			var/value = italian_words[key]
			if(islist(value))
				value = pick(value)

			message = replacetextEx(message, " [uppertext(key)]", " [uppertext(value)]")
			message = replacetextEx(message, " [capitalize(key)]", " [capitalize(value)]")
			message = replacetextEx(message, " [key]", " [value]")

		if(prob(3))
			message += pick(" Ravioli, ravioli, give me the formuoli!"," Mamma-mia!"," Mamma-mia! That's a spicy meat-ball!", " La la la la la funiculi funicula!")
	speech_args[SPEECH_MESSAGE] = trim(message)

/obj/item/clothing/mask/joy
	name = "Emotional Mask"
	desc = "Выразите свое счастье или скройте свои печали с помощью этого модульного выреза."
	icon_state = "joy"
	clothing_flags = ALLOWINTERNALS
	mutantrace_variation = STYLE_MUZZLE
	actions_types = list(/datum/action/item_action/adjust)
	var/static/list/joymask_designs = list()


/obj/item/clothing/mask/joy/Initialize(mapload)
	. = ..()
	joymask_designs = list(
		"Joy" = image(icon = src.icon, icon_state = "joy"),
		"Flushed" = image(icon = src.icon, icon_state = "flushed"),
		"Pensive" = image(icon = src.icon, icon_state = "pensive"),
		"Angry" = image(icon = src.icon, icon_state = "angry"),
		)

/obj/item/clothing/mask/joy/ui_action_click(mob/user)
	if(!istype(user) || user.incapacitated())
		return

	var/static/list/options = list("Joy" = "joy", "Flushed" = "flushed", "Pensive" = "pensive","Angry" ="angry")

	var/choice = show_radial_menu(user, src, joymask_designs, custom_check = FALSE, radius = 36, require_near = TRUE)

	if(src && choice && !user.incapacitated() && in_range(user,src))
		icon_state = options[choice]
		user.update_inv_wear_mask()
		for(var/X in actions)
			var/datum/action/A = X
			A.UpdateButtons()
		to_chat(user, "<span class='notice'>Your Joy mask now has a [choice] Emotion!</span>")
		return TRUE

/obj/item/clothing/mask/kitsune
	name = "Kitsune Mask"
	desc = "Фарфоровая маска в восточном стиле."
	icon = 'icons/obj/clothing/masks/kitsune.dmi'
	mob_overlay_icon = 'icons/mob/clothing/mask/kitsune.dmi'
	icon_state = "kitsune"
	w_class = WEIGHT_CLASS_TINY
	flags_cover = MASKCOVERSMOUTH
	flags_inv = HIDEFACE|HIDEFACIALHAIR
	visor_flags_inv = HIDEFACE|HIDEFACIALHAIR
	visor_flags_cover = MASKCOVERSMOUTH
	var/list/poly_colors = list("#FFFFFF", "#CC0000", "#000000")

/obj/item/clothing/mask/kitsune/examine(mob/user)
	. = ..()
	. += span_notice("Alt-клик чтобы сдвинуть маску.")

/obj/item/clothing/mask/kitsune/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 3, names = list("Shell", "Ornament", "Eyes"))

/obj/item/clothing/mask/kitsune/AltClick(mob/user)
    . = ..()
    if(!user.canUseTopic(src, BE_CLOSE, ismonkey(user)))
        return
    adjustmask(user)
    return TRUE

/obj/item/clothing/mask/kitsune/black
	poly_colors = list("#333333", "#CC9933", "#000000")

/obj/item/clothing/mask/pig
	name = "pig mask"
	desc = "Резиновая маска свинки со встроенным голосовым модулятором."
	icon = 'icons/obj/clothing/masks/animal.dmi'
	icon_state = "pig"
	item_state = "pig"
	flags_inv = HIDEFACE|HIDEHAIR|HIDEFACIALHAIR
	clothing_flags = VOICEBOX_TOGGLABLE
	w_class = WEIGHT_CLASS_SMALL
	modifies_speech = TRUE

/obj/item/clothing/mask/pig/handle_speech(datum/source, list/speech_args)
	if(!(clothing_flags & VOICEBOX_DISABLED))
		speech_args[SPEECH_MESSAGE] = pick("Oink!","Squeeeeeeee!","Oink Oink!")

/obj/item/clothing/mask/pig/cursed //needs to be different otherwise you could turn the speedmodification off and on
	name = "Pig face"
	desc = "Это похоже на маску, но при ближайшем рассмотрении оказывается, что она слилась с лицом этого человека!" //It's only ever going to be attached to your face.
	flags_inv = HIDEFACIALHAIR
	clothing_flags = NONE

/obj/item/clothing/mask/pig/cursed/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CURSED_MASK_TRAIT)
	playsound(get_turf(src), 'sound/magic/pighead_curse.ogg', 50, 1)

///frog mask - reeee!!
/obj/item/clothing/mask/frog
	name = "frog mask"
	desc = "Древняя маска, вырезанная в форме лягушки.<br> Разум подобен гравитации: все, что ему нужно, — это толчок."
	icon = 'icons/obj/clothing/masks/animal.dmi'
	icon_state = "frog"
	item_state = "frog"
	flags_inv = HIDEFACE|HIDEHAIR|HIDEFACIALHAIR
	w_class = WEIGHT_CLASS_SMALL
	clothing_flags = VOICEBOX_TOGGLABLE
	modifies_speech = TRUE

/obj/item/clothing/mask/frog/handle_speech(datum/source, list/speech_args) //whenever you speak
	if(!(clothing_flags & VOICEBOX_DISABLED))
		if(prob(5)) //sometimes, the angry spirit finds others words to speak.
			speech_args[SPEECH_MESSAGE] = pick("HUUUUU!!","SMOOOOOKIN'!!","Hello my baby, hello my honey, hello my rag-time gal.", "Feels bad, man.", "GIT DIS GUY OFF ME!!" ,"SOMEBODY STOP ME!!", "NORMIES, GET OUT!!")
		else
			speech_args[SPEECH_MESSAGE] = pick("Ree!!", "Reee!!","REEE!!","REEEEE!!") //but its usually just angry gibberish,

/obj/item/clothing/mask/frog/cursed
	clothing_flags = NONE

/obj/item/clothing/mask/frog/cursed/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CURSED_MASK_TRAIT)

/obj/item/clothing/mask/frog/cursed/equipped(mob/user, slot)
	var/mob/living/carbon/C = user
	if(C.wear_mask == src && HAS_TRAIT_FROM(src, TRAIT_NODROP, CURSED_ITEM_TRAIT))
		to_chat(user, "<span class='userdanger'><B>[src] was cursed! Ree!!</B></span>")
	return ..()

/obj/item/clothing/mask/cowmask
	name = "Cow mask with a builtin voice modulator."
	desc = "Резиновая маска коровы,"
	icon_state = "cowmask"
	item_state = "cowmask"
	clothing_flags = VOICEBOX_TOGGLABLE
	flags_inv = HIDEFACE|HIDEHAIR|HIDEFACIALHAIR
	w_class = WEIGHT_CLASS_SMALL
	modifies_speech = TRUE

/obj/item/clothing/mask/cowmask/handle_speech(datum/source, list/speech_args)
	if(!(clothing_flags & VOICEBOX_DISABLED))
		speech_args[SPEECH_MESSAGE] = pick("Moooooooo!","Moo!","Moooo!")


/obj/item/clothing/mask/cowmask/cursed
	name = "cow face"
	desc = "Выглядит как маска коровы, но при ближайшем рассмотрении оказывается, что она слилась с лицом этого человека!"
	flags_inv = HIDEFACIALHAIR
	clothing_flags = NONE

/obj/item/clothing/mask/cowmask/cursed/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CURSED_MASK_TRAIT)
	playsound(get_turf(src), 'sound/magic/cowhead_curse.ogg', 50, 1)

/obj/item/clothing/mask/horsehead
	name = "horse head mask"
	desc = "Маска из мягкого винила и латекса, изображающая голову лошади."
	icon = 'icons/obj/clothing/masks/animal.dmi'
	icon_state = "horsehead"
	item_state = "horsehead"
	flags_inv = HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDEEYES|HIDEEARS
	w_class = WEIGHT_CLASS_SMALL
	clothing_flags = VOICEBOX_TOGGLABLE

/obj/item/clothing/mask/horsehead/handle_speech(datum/source, list/speech_args)
	if(!(clothing_flags & VOICEBOX_DISABLED))
		speech_args[SPEECH_MESSAGE] = pick("NEEIIGGGHHHH!", "NEEEIIIIGHH!", "NEIIIGGHH!", "HAAWWWWW!", "HAAAWWW!")


/obj/item/clothing/mask/horsehead/cursed
	name = "horse face"
	desc = "Первоначально оно выглядит как маска, но сливается с лицом бедняка."
	clothing_flags = NONE
	flags_inv = HIDEFACIALHAIR

/obj/item/clothing/mask/horsehead/cursed/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CURSED_MASK_TRAIT)
	playsound(get_turf(src), 'sound/magic/horsehead_curse.ogg', 50, 1)

/obj/item/clothing/mask/rat
	name = "rat mask"
	desc = "Маска из мягкого винила и латекса, изображающая голову крысы."
	icon = 'icons/obj/clothing/masks/animal.dmi'
	icon_state = "rat"
	flags_inv = HIDEFACE
	flags_cover = MASKCOVERSMOUTH

/obj/item/clothing/mask/rat/fox
	name = "fox mask"
	desc = "Маска из мягкого винила и латекса, изображающая голову лисы."
	icon = 'icons/obj/clothing/masks/animal.dmi'
	icon_state = "fox"

/obj/item/clothing/mask/rat/bee
	name = "bee mask"
	desc = "Маска из мягкого винила и латекса, изображающая голову пчелы."
	icon = 'icons/obj/clothing/masks/animal.dmi'
	icon_state = "bee"

/obj/item/clothing/mask/rat/bear
	name = "bear mask"
	desc = "Маска из мягкого винила и латекса, изображающая голову медведя."
	icon = 'icons/obj/clothing/masks/animal.dmi'
	icon_state = "bear"

/obj/item/clothing/mask/rat/bat
	name = "bat mask"
	desc = "Маска из мягкого винила и латекса, изображающая голову летучей мыши."
	icon = 'icons/obj/clothing/masks/animal.dmi'
	icon_state = "bat"

/obj/item/clothing/mask/rat/raven
	name = "raven mask"
	desc = "Маска из мягкого винила и латекса, изображающая голову ворона."
	icon = 'icons/obj/clothing/masks/animal.dmi'
	icon_state = "raven"

/obj/item/clothing/mask/rat/jackal
	name = "jackal mask"
	desc = "Маска из мягкого винила и латекса, изображающая голову шакала."
	icon = 'icons/obj/clothing/masks/animal.dmi'
	icon_state = "jackal"

/obj/item/clothing/mask/rat/tribal
	name = "tribal mask"
	desc = "Маска, вырезанная из дерева, тщательно детализированная вручную."
	icon_state = "bumba"
	item_state = "bumba"

/obj/item/clothing/mask/bandana
	name = "botany bandana"
	desc = "Изящная бандана с нанотехнологической подкладкой и рисунком гидропоники."
	w_class = WEIGHT_CLASS_TINY
	flags_cover = MASKCOVERSMOUTH
	flags_inv = HIDEFACE|HIDEFACIALHAIR
	visor_flags_inv = HIDEFACE|HIDEFACIALHAIR
	visor_flags_cover = MASKCOVERSMOUTH
	slot_flags = ITEM_SLOT_MASK
	adjusted_flags = ITEM_SLOT_HEAD
	icon_state = "bandbotany"
	mutantrace_variation = STYLE_MUZZLE

/obj/item/clothing/mask/bandana/attack_self(mob/user)
	adjustmask(user)

/obj/item/clothing/mask/bandana/AltClick(mob/user)
	. = ..()
	if(src.reinforced)
		to_chat(user, "<span class='warning'>Набор бронепластин сделал [src] слишком жёстким, чтобы изменить его стиль ношения.</span>")
		return FALSE
	if(iscarbon(user))
		var/mob/living/carbon/C = user
		if((C.get_item_by_slot(ITEM_SLOT_HEAD == src)) || (C.get_item_by_slot(ITEM_SLOT_MASK) == src))
			to_chat(user, "<span class='warning'>You can't tie [src] while wearing it!</span>")
			return
	if(slot_flags & ITEM_SLOT_HEAD)
		to_chat(user, "<span class='warning'>You must undo [src] before you can tie it into a neckerchief!</span>")
	else
		if(user.is_holding(src))
			var/obj/item/clothing/neck/neckerchief/nk = new(src)
			nk.name = "[name] neckerchief"
			nk.desc = "[desc] Он завязан как шейный платок."
			nk.icon_state = icon_state
			nk.sourceBandanaType = src.type
			var/currentHandIndex = user.get_held_index_of_item(src)
			user.transferItemToLoc(src, null)
			user.put_in_hand(nk, currentHandIndex)
			user.visible_message("<span class='notice'>You tie [src] up like a neckerchief.</span>", "<span class='notice'>[user] ties [src] up like a neckerchief.</span>")
			qdel(src)
		else
			to_chat(user, "<span class='warning'>You must be holding [src] in order to tie it!")

/obj/item/clothing/mask/bandana/red
	name = "red bandana"
	desc = "Тонкая красная бандана с подкладкой из нанотехнологий."
	icon_state = "bandred"

/obj/item/clothing/mask/bandana/blue
	name = "blue bandana"
	desc = "Тонкая синяя бандана с подкладкой из нанотехнологий."
	icon_state = "bandblue"

/obj/item/clothing/mask/bandana/green
	name = "green bandana"
	desc = "Прекрасная зеленая бандана с подкладкой из нанотехнологий."
	icon_state = "bandgreen"

/obj/item/clothing/mask/bandana/gold
	name = "gold bandana"
	desc = "Изысканная золотая бандана с подкладкой из нанотехнологий."
	icon_state = "bandgold"

/obj/item/clothing/mask/bandana/black
	name = "black bandana"
	desc = "Тонкая черная бандана с подкладкой из нанотехнологий."
	icon_state = "bandblack"

/obj/item/clothing/mask/bandana/skull
	name = "skull bandana"
	desc = "Прекрасная черная бандана с подкладкой из нанотехнологий и эмблемой в виде черепа."
	icon_state = "bandskull"

/obj/item/clothing/mask/mummy
	name = "mummy mask"
	desc = "Древние повязки."
	icon_state = "mummy_mask"
	item_state = "mummy_mask"
	flags_inv = HIDEFACE|HIDEHAIR|HIDEFACIALHAIR

/obj/item/clothing/mask/scarecrow
	name = "sack mask"
	desc = "Мешковинный мешок с отверстиями для глаз."
	icon_state = "scarecrow_sack"
	item_state = "scarecrow_sack"
	flags_inv = HIDEFACE|HIDEHAIR|HIDEFACIALHAIR

/obj/item/clothing/mask/gondola
	name = "gondola mask"
	desc = "Натуральный мех гондолы."
	icon = 'icons/obj/clothing/masks/animal.dmi'
	icon_state = "gondola"
	item_state = "gondola"
	flags_inv = HIDEFACE|HIDEHAIR|HIDEFACIALHAIR
	w_class = WEIGHT_CLASS_SMALL
	modifies_speech = TRUE

/obj/item/clothing/mask/gondola/handle_speech(datum/source, list/speech_args)
	var/message = speech_args[SPEECH_MESSAGE]
	if(message[1] != "*" && message[1] != "!")
		message = " [message]"
		var/list/spurdo_words = strings("spurdo_replacement.json", "spurdo")
		for(var/key in spurdo_words)
			var/value = spurdo_words[key]
			if(islist(value))
				value = pick(value)
			message = replacetextEx(message,regex(uppertext(key),"g"), "[uppertext(value)]")
			message = replacetextEx(message,regex(capitalize(key),"g"), "[capitalize(value)]")
			message = replacetextEx(message,regex(key,"g"), "[value]")
	speech_args[SPEECH_MESSAGE] = trim(message)

/obj/item/clothing/mask/bandana/durathread
	name = "durathread bandana"
	desc =  "Бандана из дюрнита, хотелось бы, чтобы она обеспечивала некоторую защиту своему владельцу, но она слишком тонкая..."
	icon_state = "banddurathread"

/obj/item/clothing/mask/paper
	name = "paper mask"
	desc = "Аккуратная круглая маска из бумаги."
	icon_state = "plainmask"
	icon = 'icons/obj/clothing/masks/paper_mask.dmi'
	flags_inv = HIDEFACE|HIDEFACIALHAIR
	resistance_flags = FLAMMABLE
	max_integrity = 100
	unique_reskin = list(
		"Blank" = list(RESKIN_ICON_STATE = "plainmask"),
		"Neutral" = list(RESKIN_ICON_STATE = "neutralmask"),
		"Eyes" = list(RESKIN_ICON_STATE = "eyemask"),
		"Sleeping" = list(RESKIN_ICON_STATE = "sleepingmask"),
		"Heart" = list(RESKIN_ICON_STATE = "heartmask"),
		"Core" = list(RESKIN_ICON_STATE = "coremask"),
		"Plus" = list(RESKIN_ICON_STATE = "plusmask"),
		"Square" = list(RESKIN_ICON_STATE = "squaremask"),
		"Bullseye" = list(RESKIN_ICON_STATE = "bullseyemask"),
		"Vertical" = list(RESKIN_ICON_STATE = "verticalmask"),
		"Horizontal" = list(RESKIN_ICON_STATE = "horizontalmask"),
		"X" = list(RESKIN_ICON_STATE = "xmask"),
		"Bugeyes" = list(RESKIN_ICON_STATE = "bugmask"),
		"Double" = list(RESKIN_ICON_STATE = "doublemask"),
		"Mark" = list(RESKIN_ICON_STATE = "markmask")
	)
