/obj/item/choice_beacon
	name = "choice beacon"
	desc = "Эй, зачем ты это смотришь?!! Пожалуйста, сообщите ЦентКому об этом странном происшествии."
	icon = 'icons/obj/device.dmi'
	icon_state = "gangtool-blue"
	item_state = "radio"
	var/list/stored_options
	var/force_refresh = FALSE //if set to true, the beacon will recalculate its display options whenever opened
	var/radial_menu = FALSE // Показывать ли радиальное меню, вместо TGUI выбора

/obj/item/choice_beacon/attack_self(mob/user)
	if(canUseBeacon(user))
		generate_options(user)

/obj/item/choice_beacon/proc/generate_display_names() // return the list that will be used in the choice selection. entries should be in (type.name = type) fashion. see choice_beacon/hero for how this is done.
	return list()

/obj/item/choice_beacon/proc/canUseBeacon(mob/living/user)
	if(user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK))
		return TRUE
	else
		playsound(src, 'sound/machines/buzz-sigh.ogg', 40, 1)
		return FALSE

/obj/item/choice_beacon/proc/generate_options(mob/living/M, _radial_menu)
	if(isnull(_radial_menu))
		_radial_menu = radial_menu
	if(!stored_options || force_refresh)
		stored_options = generate_display_names()
	if(!stored_options.len)
		return
	// BLEMOON EDIT START
	var/choice
	if(stored_options.len == 1)
		choice = stored_options[1]
	else if(_radial_menu)
		var/list/stored_options_radial = list()
		for(var/listed in stored_options)
			stored_options_radial[listed] = new /mutable_appearance(stored_options[listed])
		var/radial_radius = 27 + clamp(stored_options_radial.len - 5, 0, 3) * 4 // 6 = 30, 7 = 33, 8+ = 36
		choice = stored_options_radial.len == 1 ? stored_options_radial[1] : show_radial_menu(M, src, stored_options_radial, radius = radial_radius, require_near = TRUE)
	else
		choice = tgui_input_list(M, "Select an item", "Which item would you like to order?", stored_options)
	// BLEMOON EDIT END
	if(!choice || !M.canUseTopic(src, BE_CLOSE, FALSE, NO_TK))
		return

	var/option_result = spawn_option(stored_options[choice], M)
	// Явный FALSE отменяет расход маяка; старые реализации могут успешно вернуть null.
	if(isnum(option_result) && option_result == FALSE)
		return
	qdel(src)

/obj/item/choice_beacon/proc/create_choice_atom(atom/choice, mob/owner)
	return new choice()

/obj/item/choice_beacon/proc/spawn_option(atom/choice,mob/living/M)
	var/obj/new_item = create_choice_atom(choice, M)
	var/area/pod_storage_area = locate(/area/centcom/supplypod/podStorage) in GLOB.sortedAreas
	var/obj/structure/closet/supplypod/bluespacepod/pod = new(pick(get_area_turfs(pod_storage_area))) //Lets just have it in the pod storage zone for a really short time because we don't want it in nullspace
	//pod.explosionSize = list(0,0,0,0)	// BLUEMOON CHANGE бспод теперь и так не взрывается
	new_item.forceMove(pod)
	var/msg = "<span class='danger'>Вы замечаете странную мишень на полу после выбора. Лучше отойти!</span>"
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		if(istype(H.ears, /obj/item/radio/headset))
			msg = "You hear something crackle in your ears for a moment before a voice speaks.  \"Please stand by for a message from Central Command.  Message as follows: <span class='bold'>Item request received. Your package is inbound, please stand back from the landing site.</span> Message ends.\""
	to_chat(M, msg)

	return new /obj/effect/pod_landingzone(get_turf(src), pod)

/obj/item/choice_beacon/ingredients
	name = "ingredient box delivery beacon"
	desc = "Призовите коробку с ингредиентами на выбор из широкого ассортимента!"
	icon_state = "gangtool-red"

/obj/item/choice_beacon/ingredients/generate_display_names()
	var/static/list/ingredientboxes
	if(!ingredientboxes)
		ingredientboxes = list()
		var/list/templist = subtypesof(/obj/item/storage/box/ingredients)
		for(var/V in templist)
			var/obj/item/storage/box/ingredients/A = V
			ingredientboxes[initial(A.theme_name)] = A
	return ingredientboxes

/obj/item/choice_beacon/hero
	name = "heroic beacon"
	desc = "Призвать героев из прошлого, чтобы защитить будущее."

/obj/item/choice_beacon/hero/generate_display_names()
	var/static/list/hero_item_list
	if(!hero_item_list)
		hero_item_list = list()
		var/list/templist = typesof(/obj/item/storage/box/hero) //we have to convert type = name to name = type, how lovely!
		for(var/V in templist)
			var/atom/A = V
			hero_item_list[initial(A.name)] = A
	return hero_item_list

/obj/item/storage/box/hero
	name = "Courageous Tomb Raider - 1940's."

/obj/item/storage/box/hero/PopulateContents()
	new /obj/item/clothing/head/fedora/curator(src)
	new /obj/item/clothing/suit/curator(src)
	new /obj/item/clothing/under/rank/civilian/curator/treasure_hunter(src)
	new /obj/item/clothing/shoes/workboots/mining(src)
	new /obj/item/melee/curator_whip(src)

/obj/item/storage/box/hero/astronaut
	name = "First Man on the Moon - 1960's."

/obj/item/storage/box/hero/astronaut/PopulateContents()
	new /obj/item/clothing/suit/space/nasavoid(src)
	new /obj/item/clothing/head/helmet/space/nasavoid(src)
	new /obj/item/tank/internals/emergency_oxygen/double(src)
	new /obj/item/gps(src)

/obj/item/storage/box/hero/scottish
	name = "Braveheart, the Scottish rebel - 1300's."

/obj/item/storage/box/hero/scottish/PopulateContents()
	new /obj/item/clothing/under/costume/kilt(src)
	new /obj/item/claymore/weak/ceremonial(src)
	new /obj/item/toy/crayon/spraycan(src)
	new /obj/item/clothing/shoes/sandal(src)

/obj/item/choice_beacon/hosgun
	name = "personal weapon beacon"
	desc = "Используйте, чтобы призвать личное огнестрельное оружие, выданное «Синему щиту»!"

/obj/item/choice_beacon/hosgun/generate_display_names()
	var/static/list/hos_gun_list
	if(!hos_gun_list)
		hos_gun_list = list()
		var/list/templist = subtypesof(/obj/item/storage/secure/briefcase/hos/) //we have to convert type = name to name = type, how lovely!
		for(var/V in templist)
			var/atom/A = V
			hos_gun_list[initial(A.name)] = A
	return hos_gun_list

/obj/item/choice_beacon/augments
	name = "augment beacon"
	desc = "Призывает аугментации."

/obj/item/choice_beacon/augments/generate_display_names()
	var/static/list/augment_list
	if(!augment_list)
		augment_list = list()
		var/list/templist = list(
		/obj/item/organ/cyberimp/brain/anti_drop,
		/obj/item/organ/cyberimp/arm/toolset,
		/obj/item/organ/cyberimp/arm/surgery,
		/obj/item/organ/cyberimp/chest/thrusters,
		/obj/item/organ/lungs/cybernetic/tier3,
		/obj/item/organ/liver/cybernetic/tier3) //cyberimplants range from a nice bonus to fucking broken bullshit so no subtypesof
		for(var/V in templist)
			var/atom/A = V
			augment_list[initial(A.name)] = A
	return augment_list

/obj/item/choice_beacon/augments/spawn_option(atom/choice,mob/living/M)
	new choice(get_turf(M))
	to_chat(M, "<span class='hear'>You hear something crackle from the beacon for a moment before a voice speaks. \"Please stand by for a message from S.E.L.F. Message as follows: <b>Item request received. Your package has been transported, use the autosurgeon supplied to apply the upgrade.</b> Message ends.\"</span>")

/obj/item/choice_beacon/pet //donator beacon that summons a small friendly animal
	name = "pet beacon"
	desc = "Прямо из космического зоомагазина к вашим ногам."
	var/list/pets = list("Crab" = /mob/living/simple_animal/crab,
		"Cat" = /mob/living/simple_animal/pet/cat,
		"Space cat" = /mob/living/simple_animal/pet/cat/space,
		"Kitten" = /mob/living/simple_animal/pet/cat/kitten,
		"Dog" = /mob/living/simple_animal/pet/dog,
		"Corgi" = /mob/living/simple_animal/pet/dog/corgi,
		"Pug" = /mob/living/simple_animal/pet/dog/pug,
		"Exotic Corgi" = /mob/living/simple_animal/pet/dog/corgi/exoticcorgi,
		"Fox" = /mob/living/simple_animal/pet/fox,
		"Red Panda" = /mob/living/simple_animal/pet/redpanda,
		"Possum" = /mob/living/simple_animal/opossum)
	var/pet_name
	var/allow_custom_pet_name = TRUE

/obj/item/choice_beacon/pet/generate_display_names()
	return pets

/obj/item/choice_beacon/pet/create_choice_atom(atom/choice, mob/owner)
	var/obj/item/pet_carrier/carrier = new()
	var/mob/living/simple_animal/new_choice = new choice(carrier)
	new_choice.mob_size = MOB_SIZE_TINY //yeah we're not letting you use this roundstart pet to hurt people / knock them down
	new_choice.pass_flags = PASSTABLE | PASSMOB //your pet is not a bullet/person shield
	new_choice.density = FALSE
	new_choice.blood_volume = 0 //your pet cannot be used to drain blood from for a bloodsucker
	new_choice.desc = "Ручн[new_choice.ru_aya_oy(FALSE)] [initial(choice.name)], принадлежащ[new_choice.ru_aya_iy(FALSE)] [owner]!"
	new_choice.can_have_ai = FALSE //no it cant be sentient damnit
	if(pet_name)
		new_choice.name = pet_name
		new_choice.unique_name = TRUE
	carrier.add_occupant(new_choice)
	return carrier

/obj/item/choice_beacon/pet/spawn_option(atom/choice,mob/living/M)
	if(allow_custom_pet_name)
		var/new_pet_name = tgui_input_text(M, "Как бы вы хотели назвать питомца? (оставьте пустым для имени по-умолчанию)", "Кличка Питомца", trim_input = FALSE)
		if(isnull(new_pet_name) || QDELETED(src) || QDELETED(M) || !M.canUseTopic(src, BE_CLOSE, FALSE, NO_TK))
			return FALSE
		pet_name = new_pet_name
	return ..()

//choice boxes (they just open in your hand instead of making a pod)
/obj/item/choice_beacon/box
	name = "choice box (default)"
	desc = "Подумайте хорошенько о том, чего вы хотите, а затем разорвите это!"
	icon = 'icons/obj/storage.dmi'
	icon_state = "deliverypackage3"
	item_state = "deliverypackage3"

/obj/item/choice_beacon/box/spawn_option(atom/choice,mob/living/M)
	var/choice_text = choice
	if(ispath(choice_text))
		choice_text = initial(choice.name)
	to_chat(M, "<span class='hear'>The box opens, revealing the [choice_text]!</span>")
	playsound(src.loc, 'sound/items/poster_ripped.ogg', 50, 1)
	M.temporarilyRemoveItemFromInventory(src, TRUE)
	M.put_in_hands(new choice)
	qdel(src)

/obj/item/choice_beacon/box/plushie/spawn_option(choice,mob/living/M)
	if(ispath(choice, /obj/item/toy/plush))
		return ..() //regular plush, spawn it naturally
	else
		//snowflake plush
		var/obj/item/toy/plush/snowflake_plushie = new(get_turf(M))
		snowflake_plushie.set_snowflake_from_config(choice)
		M.temporarilyRemoveItemFromInventory(src, TRUE)
		M.put_in_hands(new choice)
		qdel(src)

/obj/item/choice_beacon/box/carpet //donator carpet beacon
	name = "choice box (carpet)"
	desc = "Содержит 50 плиток выбранного коврового покрытия!"
	radial_menu = TRUE
	var/static/list/carpet_list = list(
		"Black Carpet" = /obj/item/stack/tile/carpet/black/fifty,
		"Black & Red Carpet" = /obj/item/stack/tile/carpet/blackred/fifty,
		"Monochrome Carpet" = /obj/item/stack/tile/carpet/monochrome/fifty,
		"Blue Carpet" = /obj/item/stack/tile/carpet/blue/fifty,
		"Cyan Carpet" = /obj/item/stack/tile/carpet/cyan/fifty,
		"Green Carpet" = /obj/item/stack/tile/carpet/green/fifty,
		"Orange Carpet" = /obj/item/stack/tile/carpet/orange/fifty,
		"Purple Carpet" = /obj/item/stack/tile/carpet/purple/fifty,
		"Red Carpet" = /obj/item/stack/tile/carpet/red/fifty,
		"Royal Black Carpet" = /obj/item/stack/tile/carpet/royalblack/fifty,
		"Royal Blue Carpet" = /obj/item/stack/tile/carpet/royalblue/fifty,
	)

/obj/item/choice_beacon/box/carpet/generate_display_names()
	return carpet_list

/obj/item/choice_beacon/box/plushie
	name = "choice box (plushie)"
	desc = "Благодаря квантовой запутанности эта коробка содержит все плюшевые игрушки разом — до самого момента открытия!"
	icon = 'icons/obj/plushes.dmi'
	lefthand_file = 'icons/mob/inhands/misc/plushes-lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/plushes-right.dmi'
	icon_state = "box"
	item_state = "box"

/obj/item/choice_beacon/box/plushie/generate_display_names()
	var/static/list/plushie_list = list()
	if(!length(plushie_list))
		//plushie set 1: just subtypes of /obj/item/toy/plush
		var/list/plushies_set_one = subtypesof(/obj/item/toy/plush)
		var/static/list/bad_plushies
		if(!bad_plushies)
			bad_plushies = get_bad_plushies()
		plushies_set_one -= bad_plushies
		for(var/V in plushies_set_one)
			var/atom/A = V
			plushie_list[initial(A.name)] = A
		//plushie set 2: snowflake plushies
		var/list/plushies_set_two = CONFIG_GET(keyed_list/snowflake_plushies)
		for(var/V in plushies_set_two)
			plushie_list[V] = V //easiest way to do this which works with how selecting options works, despite being snowflakey to have the key equal the value
	return plushie_list

// BLUEMOON ADD START
/obj/item/choice_beacon/box/plushie/AltClick(mob/user)
	. = ..()
	if(!user)
		return .
	if(user.get_active_held_item() == src && canUseBeacon(user))
		generate_options(user, TRUE)

/obj/item/choice_beacon/box/plushie/examine(mob/user)
	. = ..()
	. += span_notice("Alt-click in active hand to show radial menu.")
// BLUEMOON ADD END

/// Don't allow these special ones (you can still get narplush/hugbox)
/obj/item/choice_beacon/box/plushie/proc/get_bad_plushies()
	var/list/bad_plushies = list(
		/obj/item/toy/plush/narplush,
		/obj/item/toy/plush/awakenedplushie,
		/obj/item/toy/plush/random_snowflake,
		/obj/item/toy/plush/plushling,
		/obj/item/toy/plush/random,
		/obj/item/toy/plush/goatplushie,
		/obj/item/toy/plush/goatplushie/angry,
		/obj/item/toy/plush/goatplushie/angry/realgoat,
		/obj/item/toy/plush/realgoat,
		/obj/item/toy/plush/goatplushie/angry/kinggoat,
		/obj/item/toy/plush/goatplushie/angry/kinggoat/ascendedkinggoat,
		/obj/item/toy/plush/goatplushie/angry/guardgoat,
		/obj/item/toy/plush/goatplushie/angry/guardgoat/masterguardgoat,
		/obj/item/toy/plush/lizardplushie/saliith,
		/obj/item/toy/plush/carpplushie/dehy_carp,
	)

	bad_plushies += typesof(/obj/item/toy/plush/bm/shark) - /obj/item/toy/plush/bm/shark/box_reskinnable
	bad_plushies += typesof(/obj/item/toy/plush/mothplushie) - /obj/item/toy/plush/mothplushie/box_reskinnable

	return bad_plushies

/obj/item/skub
	desc = "Это скуб."
	name = "skub"
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "skub"
	w_class = WEIGHT_CLASS_BULKY
	attack_verb = list("skubbed")

/obj/item/choice_beacon/box/desk
	name = "choice box office toys"
	desc = "Содержит настольные игрушки. Всё просто!"
	var/static/list/toy_desk = list("Office toy" = /obj/item/toy/desk/officetoy,
		"Dipping bird toy" = /obj/item/toy/desk/dippingbird,
		"Newton's cradle" = /obj/item/toy/desk/newtoncradle,
		"Fan" = /obj/item/toy/desk/fan
	)

/obj/item/choice_beacon/box/desk/generate_display_names()
	return toy_desk

/obj/item/choice_beacon/departmental_protholate
	name = "Spare departmental protolathe circuitbords!"
	desc = "Для тех, кто нуждается в помощи, когда ваш станок украли или съели! Открывается при наличии доступа руководителя отдела. ВНИМАНИЕ: корпус сделан из чистого админиума и не поддается разрушению."

/obj/item/choice_beacon/departmental_protholate/generate_display_names()
	var/static/list/departmental_protholate_list
	if(!departmental_protholate_list)
		departmental_protholate_list = list()
		var/list/templist = subtypesof(/obj/item/storage/lockbox/departmental_lathe/) //we have to convert type = name to name = type, how lovely!
		for(var/V in templist)
			var/atom/A = V
			departmental_protholate_list[initial(A.name)] = A
	return departmental_protholate_list
