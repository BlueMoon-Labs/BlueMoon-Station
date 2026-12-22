
/obj/structure/closet/body_bag
	name = "body bag"
	desc = "Пластиковый мешок для хранения и транспортировки кадавров."
	icon = 'icons/obj/bodybag.dmi'
	icon_state = "bodybag"
	density = FALSE
	mob_storage_capacity = 2
	open_sound = 'sound/items/zip.ogg'
	close_sound = 'sound/items/zip.ogg'
	integrity_failure = 0
	material_drop = /obj/item/stack/sheet/cloth
	delivery_icon = null //unwrappable
	anchorable = FALSE
	// В bodybag.dmi нет ни одного стейта _door/_back/welded: у мешка нет двери,
	// его состояние целиком живёт в icon_state.
	has_door_icon = FALSE
	door_anim_time = 0
	var/foldedbag_path = /obj/item/bodybag
	var/tagged = 0 // so closet code knows to put the tag overlay back
	var/obj/item/attached_note

/// Суффикс базового стейта для закрытого мешка (у транспортного - застёгнутость).
/obj/structure/closet/body_bag/proc/bag_icon_suffix()
	return ""

/obj/structure/closet/body_bag/update_icon_state()
	. = ..()
	// Стейт "_open" в bodybag.dmi - это ТОЛЬКО расстёгнутый зев, без корпуса мешка:
	// он кладётся оверлеем поверх закрытого мешка штатной схемой шкафа. Если подставить
	// его прямо в icon_state, на полу остаётся одна чёрная клякса без мешка вокруг,
	// поэтому базовый стейт всегда закрытый мешок, а открытость показывает оверлей.
	icon_state = "[initial(icon_state)][bag_icon_suffix()]"

/obj/structure/closet/body_bag/attackby(obj/item/I, mob/user, params)
	if (istype(I, /obj/item/pen) || istype(I, /obj/item/toy/crayon))
		if(!user.can_write(I))
			to_chat(user, span_notice("Вы написали тарабарщину на [src]!"))
			return
		var/t = stripped_input(user, "Какой должна быть бирка?", name, null, 53)
		if(user.get_active_held_item() != I)
			return
		if(!user.canUseTopic(src, BE_CLOSE))
			return
		if(t)
			name = "body bag - [t]"
			tagged = 1
			update_icon()
		else
			name = "body bag"
		return
	else if(I.tool_behaviour == TOOL_WIRECUTTER)
		if(attached_note)
			remove_attached_note(user)
			return
		if(!tagged)
			to_chat(user, span_notice("На [src] нет ни бирки, ни листка."))
			return
		to_chat(user, span_notice("Вы отрезали бирку у [src]."))
		name = "body bag"
		tagged = 0
		update_icon()
		return
	else if(istype(I, /obj/item/paper) || istype(I, /obj/item/photo))
		if(attached_note)
			to_chat(user, span_warning("К [src] уже прикреплён [attached_note]! Снимите его перед тем, как крепить новый."))
			return
		if(!user.transferItemToLoc(I, src))
			to_chat(user, span_warning("Вы не можете прикрепить [I] к [src]!"))
			return
		set_attached_note(I)
		user.visible_message(span_notice("[user] прикрепляет [I] к [src]."), span_notice("Вы прикрепляете [I] к [src]."))
		playsound(src, 'sound/items/poster_ripped.ogg', 30, TRUE)
		return

/obj/structure/closet/body_bag/proc/set_attached_note(obj/item/new_note)
	if(attached_note == new_note)
		return
	if(attached_note)
		UnregisterSignal(attached_note, COMSIG_PARENT_QDELETING)
	attached_note = new_note
	if(attached_note)
		RegisterSignal(attached_note, COMSIG_PARENT_QDELETING, PROC_REF(on_attached_note_deleted))
	update_icon()

/obj/structure/closet/body_bag/proc/on_attached_note_deleted(datum/source)
	SIGNAL_HANDLER
	attached_note = null
	update_icon()

/obj/structure/closet/body_bag/proc/remove_attached_note(mob/user)
	if(!attached_note)
		return null
	var/obj/item/torn_note = attached_note
	set_attached_note(null)
	torn_note.forceMove(drop_location())
	if(user && ishuman(user))
		user.put_in_hands(torn_note)
	if(user)
		user.visible_message(span_notice("[user] снимает [torn_note] с [src]."), span_notice("Вы снимаете [torn_note] с [src]."))
		playsound(src, 'sound/items/poster_ripped.ogg', 30, TRUE)
	else
		playsound(src, 'sound/items/poster_ripped.ogg', 30, TRUE)
	update_icon()
	return torn_note

/obj/structure/closet/body_bag/examine(mob/user)
	. = ..()
	if(attached_note)
		if(!in_range(user, src))
			. += span_notice("К [src] прикреплён [attached_note.name], но отсюда его не прочитать.")
		else
			. += span_notice("К [src] прикреплён [attached_note.name]:")
			. += attached_note.examine(user)

/obj/structure/closet/body_bag/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	if(attached_note && user.a_intent == INTENT_GRAB)
		add_fingerprint(user)
		remove_attached_note(user)
		return
	return ..()

/obj/structure/closet/body_bag/dump_contents(override = TRUE)
	if(!attached_note)
		return ..()
	var/obj/item/pinned = attached_note
	pinned.moveToNullspace()
	. = ..()
	if(!QDELETED(pinned))
		pinned.forceMove(src)

/obj/structure/closet/body_bag/Destroy()
	if(attached_note)
		var/obj/item/pinned = attached_note
		set_attached_note(null)
		pinned.forceMove(drop_location())
	return ..()

/obj/structure/closet/body_bag/update_overlays()
	. = ..()
	if(tagged || attached_note)
		. += "bodybag_label"

/obj/structure/closet/body_bag/AltClick(mob/user)
	if(attached_note && user.canUseTopic(src, BE_CLOSE))
		add_fingerprint(user)
		remove_attached_note(user)
		return TRUE
	return ..()

/obj/structure/closet/body_bag/close()
	if(..())
		density = FALSE
		return TRUE
	return FALSE

/obj/structure/closet/body_bag/handle_lock_addition()
	return

/obj/structure/closet/body_bag/handle_lock_removal()
	return

/obj/structure/closet/body_bag/MouseDrop(over_object, src_location, over_location)
	. = ..()
	if(over_object == usr && Adjacent(usr) && (in_range(src, usr) || usr.contents.Find(src)))
		if(!ishuman(usr))
			return FALSE
		if(attached_note)
			to_chat(usr, span_warning("Снимите [attached_note] с [src] перед складыванием!"))
			return FALSE
		if(contents.len)
			return FALSE
		visible_message(span_notice("[usr] складывает [src]."))
		var/obj/item/bodybag/B = new foldedbag_path(get_turf(src))
		usr.put_in_hands(B)
		qdel(src)

/obj/structure/closet/body_bag/bluespace
	name = "bluespace body bag"
	desc = "Мешок для тел, использующий блюспейс-технологии для хранения и транспортировки кадавров."
	icon = 'icons/obj/bodybag.dmi'
	icon_state = "bluebodybag"
	foldedbag_path = /obj/item/bodybag/bluespace
	mob_storage_capacity = 15
	max_mob_size = MOB_SIZE_LARGE

/obj/structure/closet/body_bag/bluespace/close(mob/living/user)
	if(!..())
		return FALSE
	for(var/obj/item/storage/backpack/holding/boh in contents)
		boh.teleport_damage(rand(25, 75), FALSE)
	return TRUE

/obj/structure/closet/body_bag/bluespace/MouseDrop(over_object, src_location, over_location)
	. = ..()
	if(QDELETED(src)) // родитель уже сложил пустой мешок и удалил src - второй складывать нечего
		return .
	if(over_object == usr && Adjacent(usr) && (in_range(src, usr) || usr.contents.Find(src)))
		if(!ishuman(usr))
			return FALSE
		if(attached_note)
			to_chat(usr, span_warning("Снимите [attached_note] с [src] перед складыванием!"))
			return FALSE
		if(contents.len >= mob_storage_capacity / 2)
			to_chat(usr, span_warning("Для складывания [src] внутри находится слишком много вещей!"))
			return FALSE
		for(var/obj/item/bodybag/bluespace/B in src)
			to_chat(usr, span_warning("Вы не можете рекурсивно складывать блюспейс мешки для тел!"))
			return FALSE
		visible_message(span_notice("[usr] складывает [src]."))
		var/obj/item/bodybag/B = new foldedbag_path(get_turf(src))
		usr.put_in_hands(B)
		for(var/atom/movable/A in contents)
			A.forceMove(B)
			if(isliving(A))
				to_chat(A, span_userdanger("Вас внезапно запихнуло в маленькое, сжатое пространство!"))
		qdel(src)

/obj/structure/closet/body_bag/containment
	name = "containment body bag"
	desc = "Тяжёлый мешок для тел, спроектированный для хранения и транспортировки кадавров с высоким облучением."
	icon = 'icons/obj/bodybag.dmi'
	icon_state = "radbodybag"
	mob_storage_capacity = 1
	foldedbag_path = /obj/item/bodybag/containment
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE
	/// The list of weathers we protect from.
	var/list/weather_protection = list(TRAIT_ASHSTORM_IMMUNE, TRAIT_RADSTORM_IMMUNE, TRAIT_SNOWSTORM_IMMUNE, TRAIT_VOIDSTORM_IMMUNE) // Does not protect against lava or the The Floor Is Lava spell.
	/// The contents of the gas to be distributed to an occupant. Set in Initialize()
	var/datum/gas_mixture/air_contents = null

/obj/structure/closet/body_bag/containment/nanotrasen
	name = "elite containment protection bag"
	desc = "Тяжёлый, усиленный и изолированный мешок, способный полностью оградить содержимое от внешних факторов."
	icon = 'icons/obj/bodybag.dmi'
	icon_state = "ntenvirobag"
	foldedbag_path = /obj/item/bodybag/containment/nanotrasen
	weather_protection = list(TRAIT_WEATHER_IMMUNE)

/// Securable enviro. bags

/obj/structure/closet/body_bag/containment/prisoner
	name = "prisoner transport bag"
	desc = "Эта защитная сумка, предназначенная для перевозки заключенных в опасных условиях, снабжена ремнями, обеспечивающими безопасность находящегося в ней человека."
	icon = 'icons/obj/bodybag.dmi'
	icon_state = "prisonerenvirobag"
	foldedbag_path = /obj/item/bodybag/containment/prisoner
	breakout_time = 4 MINUTES // because it's probably about as hard to get out of this as it is to get out of a straightjacket.
	/// How long it takes to sinch the bag.
	var/sinch_time = 10 SECONDS
	/// Whether or not the bag is sinched. Starts unsinched.
	var/sinched = FALSE
	/// The sound that plays when the bag is done sinching.
	var/sinch_sound = 'sound/items/equip/toolbelt_equip.ogg'

/obj/structure/closet/body_bag/containment/prisoner/MouseDrop(mob/living/carbon/human/the_folder)
	if(sinched)
		to_chat(the_folder, span_warning("You wrestle with [src], but it won't fold while its straps are fastened."))
	return ..()

/obj/structure/closet/body_bag/containment/prisoner/bag_icon_suffix()
	return sinched ? "_sinched" : ""

/obj/structure/closet/body_bag/containment/prisoner/Entered(atom/movable/AM, atom/oldLoc)
	. = ..()
	if(isliving(AM))
		ADD_TRAIT(AM, TRAIT_RESISTHIGHPRESSURE, REF(src))
		ADD_TRAIT(AM, TRAIT_RESISTLOWPRESSURE, REF(src))
		ADD_TRAIT(AM, TRAIT_RESISTHEAT, REF(src))
		ADD_TRAIT(AM, TRAIT_RESISTCOLD, REF(src))
		ADD_TRAIT(AM, TRAIT_NOBREATH, REF(src))

/obj/structure/closet/body_bag/containment/prisoner/Exited(atom/movable/AM, atom/newLoc)
	. = ..()
	if(isliving(AM))
		REMOVE_TRAITS_IN(AM, REF(src))

/obj/structure/closet/body_bag/containment/prisoner/open(mob/living/user, force = FALSE)
	if(sinched && !force)
		to_chat(user, span_danger("The buckles on [src] are sinched down, preventing it from opening."))
		return TRUE
	if(opened)
		return FALSE
	sinched = FALSE
	playsound(loc, open_sound, 15, TRUE)
	opened = TRUE
	dump_contents()
	update_appearance()
	after_open(user, force)
	return TRUE

/obj/structure/closet/body_bag/containment/prisoner/container_resist_act(mob/living/user)
	/// copy-pasted with changes because flavor text as well as some other misc stuff
	if(opened)
		return
	if(ismovable(loc))
		user.changeNext_move(CLICK_CD_BREAKOUT)
		user.last_special = world.time + CLICK_CD_BREAKOUT
		var/atom/movable/location = loc
		location.relay_container_resist(user, src)
		return
	if(!sinched)
		open()
		return

	user.changeNext_move(CLICK_CD_BREAKOUT)
	user.last_special = world.time + CLICK_CD_BREAKOUT
	user.visible_message(span_warning("Someone in [src] begins to wriggle!"), \
		span_notice("You start wriggling, attempting to loosen [src]'s buckles... (this will take about [DisplayTimeText(breakout_time)].)"), \
		span_hear("You hear straining cloth from [src]."))
	if(do_after(user,(breakout_time), target = src))
		if(!user || user.stat != CONSCIOUS || user.loc != src || opened || !sinched )
			return
		//we check after a while whether there is a point of resisting anymore and whether the user is capable of resisting
		user.visible_message(span_danger("[user] successfully broke out of [src]!"),
							span_notice("You successfully break out of [src]!"))
		bust_open()
	else
		if(user.loc == src) //so we don't get the message if we resisted multiple times and succeeded.
			to_chat(user, span_warning("You fail to break out of [src]!"))


/obj/structure/closet/body_bag/containment/prisoner/bust_open()
	sinched = FALSE
	// We don't break the bag, because the buckles were backed out as opposed to fully broken.
	open()

/obj/structure/closet/body_bag/containment/prisoner/togglelock(mob/living/user, silent)
	if(opened)
		to_chat(user, span_warning("You can't close the buckles while [src] is unzipped!"))
		return
	if(user in contents)
		to_chat(user, span_warning("You can't reach the buckles from here!"))
		return
	if(iscarbon(user))
		add_fingerprint(user)
	if(!sinched)
		for(var/mob/living/target in contents)
			to_chat(target, span_userdanger("You feel the lining of [src] tighten around you! Soon, you won't be able to escape!"))
		user.visible_message(span_notice("[user] begins sinching down the buckles on [src]."))
		if(!(do_after(user,(sinch_time),target = src)))
			return
	sinched = !sinched
	if(sinched)
		playsound(loc, sinch_sound, 15, TRUE, -2)
	user.visible_message(span_notice("[user] [sinched ? null : "un"]sinches [src]."),
							span_notice("You [sinched ? null : "un"]sinch [src]."),
							span_hear("You hear stretching followed by metal clicking from [src]."))
	user.log_message("[sinched ? "sinched":"unsinched"] secure containment bag [src]", LOG_GAME)
	update_appearance()

/obj/structure/closet/body_bag/containment/prisoner/syndicate
	name = "syndicate prisoner transport bag"
	desc = "Модификация защитной сумки НаноТрейзена, которая использовалась при нескольких громких похищениях. Предназначен для сохранения пострадавшего без сознания, живым и безопасным во время транспортировки."
	icon = 'icons/obj/bodybag.dmi'
	icon_state = "syndieenvirobag"
	foldedbag_path = /obj/item/bodybag/containment/prisoner/syndicate
	weather_protection = list(TRAIT_WEATHER_IMMUNE)
	breakout_time = 8 MINUTES
	sinch_time = 20 SECONDS
