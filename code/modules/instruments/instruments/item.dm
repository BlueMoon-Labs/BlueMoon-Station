//copy pasta of the space piano, don't hurt me -Pete
/obj/item/instrument
	name = "generic instrument"
	force = 10
	max_integrity = 100
	resistance_flags = FLAMMABLE
	icon = 'icons/obj/musician.dmi'
	lefthand_file = 'icons/mob/inhands/equipment/instruments_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/instruments_righthand.dmi'
	var/datum/song/handheld/song
	var/list/allowed_instrument_ids
	var/tune_time_left = 0
	var/synth_instrument_category

/obj/item/instrument/Initialize(mapload)
	. = ..()
	var/list/song_instrument_ids
	if(islist(allowed_instrument_ids))
		song_instrument_ids = allowed_instrument_ids.Copy()
	else if(allowed_instrument_ids)
		song_instrument_ids = list(allowed_instrument_ids)
	if(synth_instrument_category)
		song_instrument_ids ||= list()
		song_instrument_ids |= get_allowed_instrument_ids_by_category(synth_instrument_category)
	song = new(src, song_instrument_ids)
	allowed_instrument_ids = null			//We don't need this clogging memory after it's used.

/obj/item/instrument/Destroy()
	QDEL_NULL(song)
	if(tune_time_left)
		STOP_PROCESSING(SSprocessing, src)
	return ..()

/obj/item/instrument/proc/should_stop_playing(mob/user)
	return !user.CanReach(src) || !user.canUseTopic(src, FALSE, TRUE, FALSE, FALSE)

/obj/item/instrument/process(wait)
	if(is_tuned())
		if (song.playing)
			for (var/mob/living/M in song.hearing_mobs)
				M.dizziness = max(0,M.dizziness-2)
				M.jitteriness = max(0,M.jitteriness-2)
				M.confused = max(M.confused-1)
				SEND_SIGNAL(M, COMSIG_ADD_MOOD_EVENT, "goodmusic", /datum/mood_event/goodmusic)
		tune_time_left -= wait
	else
		tune_time_left = 0
		if (song.playing)
			loc.visible_message("<span class='warning'>[src] starts sounding a little off...</span>")
		STOP_PROCESSING(SSprocessing, src)

/obj/item/instrument/suicide_act(mob/user)
	user.visible_message("<span class='suicide'>[user] begins to play 'Gloomy Sunday'! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	return (BRUTELOSS)

/obj/item/instrument/attack_self(mob/user)
	if(!user.IsAdvancedToolUser())
		to_chat(user, "<span class='warning'>You don't have the dexterity to do this!</span>")
		return TRUE
	interact(user)

/obj/item/instrument/attackby(obj/item/W, mob/user, params)
	if(istype(W, /obj/item/musicaltuner))
		var/mob/living/carbon/human/H = user
		if (HAS_TRAIT(H, TRAIT_MUSICIAN))
			if (!is_tuned())
				H.visible_message("[H] tunes the [src] to perfection!", "<span class='notice'>You tune the [src] to perfection!</span>")
				tune_time_left = 600 SECONDS
				START_PROCESSING(SSprocessing, src)
			else
				to_chat(H, "<span class='notice'>[src] is already well tuned!</span>")
		else
			to_chat(H, "<span class='warning'>You have no idea how to use this.</span>")

/obj/item/instrument/proc/is_tuned()
	return tune_time_left > 0

/obj/item/instrument/dropped(mob/user)
	. = ..()
	if((loc != user) && (user.machine == src))
		user.unset_machine()

/obj/item/instrument/interact(mob/user)
	ui_interact(user)

/obj/item/instrument/ui_interact(mob/living/user)
	if(!isliving(user) || user.stat || user.restrained())
		return

	user.set_machine(src)
	song.ui_interact(user)

/obj/item/instrument/violin
	name = "space violin"
	desc = "Деревянный музыкальный инструмент с четырьмя струнами и смычком. \"Дьявол спустился в космос — искал ассистента, над которым погриферить.\""
	icon_state = "violin"
	item_state = "violin"
	hitsound = "swing_hit"
	allowed_instrument_ids = "violin"
	synth_instrument_category = "Guitar"

/obj/item/instrument/violin/golden
	name = "golden violin"
	desc = "Золотой музыкальный инструмент с четырьмя струнами и смычком. \"Дьявол спустился в космос — искал ассистента, над которым погриферить.\""
	icon_state = "golden_violin"
	item_state = "golden_violin"
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/instrument/piano_synth
	name = "synthesizer"
	desc = "Усовершенствованный электронный синтезатор, который можно использовать в качестве различных инструментов."
	icon_state = "synth"
	item_state = "synth"
	allowed_instrument_ids = "piano"

/obj/item/instrument/piano_synth/Initialize(mapload)
	. = ..()
	song.allowed_instrument_ids = get_allowed_instrument_ids()

/obj/item/instrument/guitar
	name = "guitar"
	desc = "Он сделан из дерева и имеет бронзовые струны."
	icon_state = "guitar"
	item_state = "guitar"
	attack_verb = list("played metal on", "serenaded", "crashed", "smashed")
	hitsound = 'sound/weapons/stringsmash.ogg'
	allowed_instrument_ids = "guitar"
	synth_instrument_category = "Guitar"

/obj/item/instrument/eguitar
	name = "electric guitar"
	desc = "Позволяет исполнить любое виртуозное соло."
	icon_state = "eguitar"
	item_state = "eguitar"
	force = 12
	attack_verb = list("played metal on", "shredded", "crashed", "smashed")
	hitsound = 'sound/weapons/stringsmash.ogg'
	allowed_instrument_ids = "eguitar"
	synth_instrument_category = "Guitar"

/obj/item/instrument/glockenspiel
	name = "glockenspiel"
	desc = "Гладкие металлические прутья идеально подходят для любого марширующего оркестра."
	icon_state = "glockenspiel"
	item_state = "glockenspiel"
	allowed_instrument_ids = "glockenspiel"
	synth_instrument_category = "Chromatic percussion"

/obj/item/instrument/accordion
	name = "accordion"
	desc = "Пун-Пун в комплект не входит."
	icon_state = "accordion"
	item_state = "accordion"
	allowed_instrument_ids = "accordion"
	synth_instrument_category = "Organ"

/obj/item/instrument/trumpet
	name = "trumpet"
	desc = "Чтобы объявить о прибытии короля!"
	icon_state = "trumpet"
	item_state = "trombone"
	allowed_instrument_ids = "trombone"
	synth_instrument_category = "Brass"

/obj/item/instrument/trumpet/spectral
	name = "spectral trumpet"
	desc = "Ситуация станет жуткой!"
	icon_state = "trumpet"
	item_state = "trombone"
	force = 0
	attack_verb = list("played","jazzed","trumpeted","mourned","dooted","spooked")

/obj/item/instrument/trumpet/spectral/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/spooky)

/obj/item/instrument/trumpet/spectral/attack(mob/living/carbon/C, mob/user)
	playsound (loc, 'sound/instruments/trombone/En4.mid', 100,1,-1)
	..()

/obj/item/instrument/saxophone
	name = "saxophone"
	desc = "Этот успокаивающий звук обязательно заставит вашу аудиторию плакать."
	icon_state = "saxophone"
	item_state = "saxophone"
	allowed_instrument_ids = "saxophone"
	synth_instrument_category = "Brass"

/obj/item/instrument/saxophone/spectral
	name = "spectral saxophone"
	desc = "От этого жуткого звука от смертных наверняка останутся одни кости."
	icon_state = "saxophone"
	item_state = "saxophone"
	force = 0
	attack_verb = list("played","jazzed","saxxed","mourned","dooted","spooked")

/obj/item/instrument/saxophone/spectral/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/spooky)

/obj/item/instrument/saxophone/spectral/attack(mob/living/carbon/C, mob/user)
	playsound(loc, 'sound/instruments/saxophone/En4.mid', 100,1,-1)
	..()

/obj/item/instrument/trombone
	name = "trombone"
	desc = "Как может какой-либо бильярдный стол когда-либо надеяться конкурировать?"
	icon_state = "trombone"
	item_state = "trombone"
	allowed_instrument_ids = "trombone"
	synth_instrument_category = "Brass"

/obj/item/instrument/trombone/spectral
	name = "spectral trombone"
	desc = "Любимый инструмент скелета. Применяйте непосредственно к смертным."
	icon_state = "trombone"
	item_state = "trombone"
	force = 0
	attack_verb = list("played","jazzed","tromboned","mourned","dooted","spooked")

/obj/item/instrument/trombone/spectral/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/spooky)

/obj/item/instrument/trombone/spectral/attack(mob/living/carbon/C, mob/user)
	playsound (loc, 'sound/instruments/trombone/Cn4.mid', 100,1,-1)
	..()

/obj/item/instrument/recorder
	name = "recorder"
	desc = "Всё как в школе, включая умение играть."
	force = 5
	icon_state = "recorder"
	item_state = "recorder"
	allowed_instrument_ids = "recorder"
	synth_instrument_category = "Brass"

/obj/item/instrument/harmonica
	name = "harmonica"
	desc = "На случай тяжёлого приступа космической хандры."
	icon_state = "harmonica"
	item_state = "harmonica"
	allowed_instrument_ids = "harmonica"
	synth_instrument_category = "Organ"
	slot_flags = ITEM_SLOT_MASK
	force = 5
	w_class = WEIGHT_CLASS_SMALL
	actions_types = list(/datum/action/item_action/instrument)

/obj/item/instrument/harmonica/proc/handle_speech(datum/source, list/speech_args)
	if(song.playing && ismob(loc))
		to_chat(loc, "<span class='warning'>You stop playing the harmonica to talk...</span>")
		song.playing = FALSE

/obj/item/instrument/harmonica/equipped(mob/M, slot)
	. = ..()
	RegisterSignal(M, COMSIG_MOB_SAY, PROC_REF(handle_speech))

/obj/item/instrument/harmonica/dropped(mob/M)
	. = ..()
	UnregisterSignal(M, COMSIG_MOB_SAY)

/obj/item/instrument/bikehorn
	name = "gilded bike horn"
	desc = "Изящно украшенный велосипедный сигнал, способный издавать самые разные ноты."
	icon_state = "bike_horn"
	item_state = "bike_horn"
	lefthand_file = 'icons/mob/inhands/equipment/horns_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/horns_righthand.dmi'
	attack_verb = list("beautifully honks")
	allowed_instrument_ids = "bikehorn"
	synth_instrument_category = "Fun"
	w_class = WEIGHT_CLASS_TINY
	force = 0
	throw_speed = 3
	throw_range = 15
	hitsound = 'sound/items/bikehorn.ogg'

/obj/item/instrument/banjo
	name = "banjo"
	desc = "Банджо марки «Мура». По сути, это просто барабан с грифом и струнами."
	icon_state = "banjo"
	item_state = "banjo"
	attack_verb = list("scruggs-styled", "hum-diggitied", "shin-digged", "clawhammered")
	hitsound = 'sound/weapons/banjoslap.ogg'
	allowed_instrument_ids = "banjo"
	synth_instrument_category = "Guitar"

/obj/item/musicaltuner
	name = "musical tuner"
	desc = "Устройство для настройки как акустических, так и электронных музыкальных инструментов."
	icon = 'icons/obj/device.dmi'
	icon_state = "musicaltuner"
	slot_flags = ITEM_SLOT_BELT
	w_class = WEIGHT_CLASS_SMALL
	item_state = "electronic"
	lefthand_file = 'icons/mob/inhands/misc/devices_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/devices_righthand.dmi'

/obj/item/choice_beacon/music
	name = "instrument delivery beacon"
	desc = "Призовите свой инструмент искусства."
	icon_state = "gangtool-red"

/obj/item/choice_beacon/music/generate_display_names()
	var/static/list/instruments
	if(!instruments)
		instruments = list()
		var/list/templist = list(/obj/item/instrument/violin,
							/obj/item/instrument/piano_synth,
							/obj/item/instrument/guitar,
							/obj/item/instrument/eguitar,
							/obj/item/instrument/glockenspiel,
							/obj/item/instrument/accordion,
							/obj/item/instrument/trumpet,
							/obj/item/instrument/saxophone,
							/obj/item/instrument/trombone,
							/obj/item/instrument/recorder,
							/obj/item/instrument/harmonica
							)
		for(var/V in templist)
			var/atom/A = V
			instruments[initial(A.name)] = A
	return instruments
