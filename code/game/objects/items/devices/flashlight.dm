/obj/item/flashlight
	name = "flashlight"
	desc = "Ручной аварийный фонарь."
	custom_price = PRICE_REALLY_CHEAP
	icon = 'icons/obj/lighting.dmi'
	icon_state = "flashlight"
	item_state = "flashlight"
	lefthand_file = 'icons/mob/inhands/misc/devices_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/devices_righthand.dmi'
	w_class = WEIGHT_CLASS_SMALL
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BELT
	custom_materials = list(/datum/material/iron=50, /datum/material/glass=20)
	actions_types = list(/datum/action/item_action/toggle_light)
	// Оверлейный свет: движение с фонарём не гоняет корнер-систему (текстурный конус в underlays держателя)
	light_system = OVERLAY_LIGHT_DIRECTIONAL
	light_range = 4
	light_power = 0.8
	light_on = FALSE
	var/on = FALSE
	var/brightness_on = 4 //range of light when on
	var/flashlight_power = 0.8 //strength of the light when on
	var/cone_angle = LIGHTING_FLASHLIGHT_CONE_ANGLE // Ширина корнер-конуса; используется только сабтайпами на COMPLEX_LIGHT
	var/soundon = 'sound/weapons/magin.ogg'
	var/soundoff = 'sound/weapons/magout.ogg'
	var/electronic = TRUE // EMP sensetive 		// BLUEMOON ADD
	light_color = "#ffeecb"

/obj/item/flashlight/Initialize(mapload)
	. = ..()
	// BLUEMOON ADD START
	if(!electronic)
		AddElement(/datum/element/empprotection, EMP_PROTECT_SELF)
	// BLUEMOON ADD END
	if(icon_state == "[initial(icon_state)]-on")
		on = TRUE
	update_brightness()

/obj/item/flashlight/proc/update_brightness(mob/user = null)
	if(on)
		icon_state = "[initial(icon_state)]-on"
	else
		icon_state = initial(icon_state)
	if(light_system == COMPLEX_LIGHT)
		// Несконвертированные сабтайпы (eyelight, spotlight, flashdark): корнер-система с конусами.
		// l_on обязателен: update_light() культит источник при light_on=FALSE, а база фонарика
		// стартует с выключенным тумблером - без явного включения эти типы не светят вообще.
		if(on)
			var/use_cone = 0
			if(ismob(loc) && cone_angle > 0)
				use_cone = cone_angle
			if(flashlight_power)
				set_light(l_range = brightness_on, l_power = flashlight_power, l_cone_angle = use_cone, l_on = TRUE)
			else
				set_light(brightness_on, l_cone_angle = use_cone, l_on = TRUE)
		else
			set_light(0, l_cone_angle = 0, l_on = FALSE)
		return
	// Оверлейный путь: синкаем легаси-вары яркости в гранулярные сеттеры
	if(brightness_on != light_range)
		set_light_range(brightness_on)
	if(flashlight_power && flashlight_power != light_power)
		set_light_power(flashlight_power)
	set_light_on(on)

// BLUEMOON ADD START
/obj/item/flashlight/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	if(on)
		attack_self()
// BLUEMOON ADD END

/obj/item/flashlight/attack_self(mob/user)
	if(HAS_TRAIT(src, TRAIT_MOD_DISRUPTED))
		balloon_alert(user, "излучатель перегружен")
		return FALSE
	on = !on
	update_brightness(user)
	playsound(src, on ? soundon : soundoff, 40, TRUE) //BM Changes (soundon : soundoff)
	for(var/X in actions)
		var/datum/action/A = X
		A.UpdateButtons()
	return TRUE

/obj/item/flashlight/DoRevenantThrowEffects(atom/target)
	attack_self()

/obj/item/flashlight/suicide_act(mob/living/carbon/human/user)
	if (user.eye_blind)
		user.visible_message("<span class='suicide'>[user]  is putting [src] close to [user.p_their()] eyes and turning it on ... but [user.p_theyre()] blind!</span>")
		return SHAME
	user.visible_message("<span class='suicide'>[user] is putting [src] close to [user.p_their()] eyes and turning it on! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	return (FIRELOSS)

/obj/item/flashlight/attack(mob/living/carbon/M, mob/living/carbon/human/user)
	add_fingerprint(user)
	if(istype(M) && on && (user.zone_selected in list(BODY_ZONE_PRECISE_EYES, BODY_ZONE_PRECISE_MOUTH)))

		if((HAS_TRAIT(user, TRAIT_CLUMSY) || HAS_TRAIT(user, TRAIT_DUMB)) && prob(50))	//too dumb to use flashlight properly
			return ..()	//just hit them in the head

		if(!user.IsAdvancedToolUser())
			to_chat(user, "<span class='warning'>You don't have the dexterity to do this!</span>")
			return

		if(!M.get_bodypart(BODY_ZONE_HEAD))
			to_chat(user, "<span class='warning'>[M] doesn't have a head!</span>")
			return

		if(flashlight_power < 0.3)
			to_chat(user, "<span class='warning'>\The [src] isn't bright enough to see anything!</span> ")
			return

		switch(user.zone_selected)
			if(BODY_ZONE_PRECISE_EYES)
				if((M.head && M.head.flags_cover & HEADCOVERSEYES) || (M.wear_mask && M.wear_mask.flags_cover & MASKCOVERSEYES) || (M.glasses && M.glasses.flags_cover & GLASSESCOVERSEYES))
					to_chat(user, "<span class='notice'>You're going to need to remove that [(M.head && M.head.flags_cover & HEADCOVERSEYES) ? "helmet" : (M.wear_mask && M.wear_mask.flags_cover & MASKCOVERSEYES) ? "mask": "glasses"] first.</span>")
					return

				var/obj/item/organ/eyes/E = M.getorganslot(ORGAN_SLOT_EYES)
				if(!E)
					to_chat(user, "<span class='danger'>[M] doesn't have any eyes!</span>")
					return

				if(M == user)	//they're using it on themselves
					if(M.flash_act(visual = 1))
						M.visible_message("[M] directs [src] to [M.p_their()] eyes.", "<span class='notice'>You wave the light in front of your eyes! Trippy!</span>")
					else
						M.visible_message("[M] directs [src] to [M.p_their()] eyes.", "<span class='notice'>You wave the light in front of your eyes.</span>")
				else
					user.visible_message("<span class='warning'>[user] directs [src] to [M]'s eyes.</span>", \
										 "<span class='danger'>You direct [src] to [M]'s eyes.</span>")
					if(M.stat == DEAD || (HAS_TRAIT(M, TRAIT_BLIND)) || !M.flash_act(visual = 1)) //mob is dead or fully blind
						to_chat(user, "<span class='warning'>[M]'s pupils don't react to the light!</span>")
					else if(M.dna && M.dna.check_mutation(XRAY))	//mob has X-ray vision
						to_chat(user, "<span class='danger'>[M]'s pupils give an eerie glow!</span>")
					else //they're okay!
						to_chat(user, "<span class='notice'>[M]'s pupils narrow.</span>")

			if(BODY_ZONE_PRECISE_MOUTH)

				if(M.is_mouth_covered())
					to_chat(user, "<span class='notice'>You're going to need to remove that [(M.head && M.head.flags_cover & HEADCOVERSMOUTH) ? "helmet" : "mask"] first.</span>")
					return

				var/their = M.p_their()

				var/list/mouth_organs = new
				for(var/obj/item/organ/O in M.internal_organs)
					if(O.zone == BODY_ZONE_PRECISE_MOUTH)
						mouth_organs.Add(O)
				var/organ_list = ""
				var/organ_count = LAZYLEN(mouth_organs)
				if(organ_count)
					for(var/I in 1 to organ_count)
						if(I > 1)
							if(I == mouth_organs.len)
								organ_list += ", and "
							else
								organ_list += ", "
						var/obj/item/organ/O = mouth_organs[I]
						organ_list += (O.gender == "plural" ? O.name : "\an [O.name]")

				var/pill_count = 0
				for(var/datum/action/item_action/hands_free/activate_pill/AP in M.actions)
					pill_count++

				if(M == user)
					var/can_use_mirror = FALSE
					if(isturf(user.loc))
						var/obj/structure/mirror/mirror = locate(/obj/structure/mirror, user.loc)
						if(mirror)
							switch(user.dir)
								if(NORTH)
									can_use_mirror = mirror.pixel_y > 0
								if(SOUTH)
									can_use_mirror = mirror.pixel_y < 0
								if(EAST)
									can_use_mirror = mirror.pixel_x > 0
								if(WEST)
									can_use_mirror = mirror.pixel_x < 0

					M.visible_message("[M] directs [src] to [their] mouth.", \
					"<span class='notice'>You point [src] into your mouth.</span>")
					if(!can_use_mirror)
						to_chat(user, "<span class='notice'>You can't see anything without a mirror.</span>")
						return
					if(organ_count)
						to_chat(user, "<span class='notice'>Inside your mouth [organ_count > 1 ? "are" : "is"] [organ_list].</span>")
					else
						to_chat(user, "<span class='notice'>There's nothing inside your mouth.</span>")
					if(pill_count)
						to_chat(user, "<span class='notice'>You have [pill_count] implanted pill[pill_count > 1 ? "s" : ""].</span>")

				else
					user.visible_message("<span class='notice'>[user] directs [src] to [M]'s mouth.</span>",\
										 "<span class='notice'>You direct [src] to [M]'s mouth.</span>")
					if(organ_count)
						to_chat(user, "<span class='notice'>Inside [their] mouth [organ_count > 1 ? "are" : "is"] [organ_list].</span>")
					else
						to_chat(user, "<span class='notice'>[M] doesn't have any organs in [their] mouth.</span>")
					if(pill_count)
						to_chat(user, "<span class='notice'>[M] has [pill_count] pill[pill_count > 1 ? "s" : ""] implanted in [their] teeth.</span>")

	else
		return ..()

/obj/item/flashlight/pen
	name = "penlight"
	desc = "Фонарик размером с ручку, используемый медицинским персоналом. Его также можно использовать для создания голограммы, предупреждающей людей о поступающей медицинской помощи."
	icon_state = "penlight"
	item_state = ""
	brightness_on = 2
	light_range = 2
	light_color = "#FFDDCC"
	flashlight_power = 0.5
	light_power = 0.5
	cone_angle = LIGHTING_PENLIGHT_CONE_ANGLE
	slot_flags = ITEM_SLOT_BELT | ITEM_SLOT_EARS
	var/holo_cooldown = 0
	flags_1 = NONE // BLUEMOON ADD

/obj/item/flashlight/pen/afterattack(atom/target, mob/user, proximity_flag)
	. = ..()
	if(!proximity_flag)
		if(holo_cooldown > world.time)
			to_chat(user, "<span class='warning'>[src] is not ready yet!</span>")
			return
		var/T = get_turf(target)
		if(locate(/mob/living) in T)
			new /obj/effect/temp_visual/medical_holosign(T,user) //produce a holographic glow
			holo_cooldown = world.time + 10 SECONDS
			return

// see: [/datum/wound/burn/proc/uv()]
/obj/item/flashlight/pen/paramedic
	name = "paramedic penlight"
	desc = "Мощный УФ-ручной фонарик, предназначенный для предотвращения заражения пациентов с серьезными ожогами в полевых условиях. Наверное, действительно плохо смотреть."
	icon_state = "penlight_surgical"
	slot_flags = ITEM_SLOT_BELT | ITEM_SLOT_EARS
	/// Our current UV cooldown
	var/uv_cooldown = 0
	/// How long between UV fryings
	var/uv_cooldown_length = 1 MINUTES
	/// How much sanitization to apply to the burn wound
	var/uv_power = 1

/obj/effect/temp_visual/medical_holosign
	name = "medical holosign"
	desc = "Небольшое голографическое свечение, указывающее, что к пациенту приедет медик."
	icon_state = "medi_holo"
	duration = 30

/obj/effect/temp_visual/medical_holosign/Initialize(mapload, creator)
	. = ..()
	playsound(loc, 'sound/machines/ping.ogg', 50, 0) //make some noise!
	if(creator)
		visible_message("<span class='danger'>[creator] created a medical hologram!</span>")


/obj/item/flashlight/seclite
	name = "seclite"
	desc = "Прочный фонарик, используемый службой безопасности."
	icon_state = "seclite"
	item_state = "seclite"
	lefthand_file = 'icons/mob/inhands/equipment/security_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/security_righthand.dmi'
	force = 9 // Not as good as a stun baton.
	brightness_on = 5 // A little better than the standard flashlight.
	light_range = 5
	light_color = "#CDDDFF"
	flashlight_power = 0.9
	light_power = 0.9
	cone_angle = LIGHTING_SECLITE_CONE_ANGLE
	hitsound = 'sound/weapons/genhit1.ogg'
	custom_price = PRICE_ALMOST_CHEAP

// the desk lamps are a bit special
/obj/item/flashlight/lamp
	name = "desk lamp"
	desc = "Настольная лампа с регулируемым креплением."
	icon_state = "lamp"
	item_state = "lamp"
	lefthand_file = 'icons/mob/inhands/items_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/items_righthand.dmi'
	force = 10
	brightness_on = 5
	light_color = "#FFDDBB"
	w_class = WEIGHT_CLASS_BULKY
	custom_materials = null
	on = TRUE
	cone_angle = 0
	light_system = OVERLAY_LIGHT // настольная лампа светит во все стороны
	light_range = 5
	light_on = TRUE

// green-shaded desk lamp
/obj/item/flashlight/lamp/green
	desc = "Классическая настольная лампа зеленого цвета."
	icon_state = "lampgreen"
	item_state = "lampgreen"

/obj/item/flashlight/lamp/verb/toggle_light()
	set name = "Toggle light"
	set category = "Object"
	set src in oview(1)

	if(!usr.stat)
		attack_self(usr)

//Bananalamp
/obj/item/flashlight/lamp/bananalamp
	name = "banana lamp"
	desc = "Только клоуну придет в голову сделать лампу в форме банана из гетто. Даже есть дурацкий шнурок."
	icon_state = "bananalamp"
	item_state = "bananalamp"

// FLARES

/obj/item/flashlight/flare
	name = "flare"
	desc = "Красный НаноТрейзен выпустил сигнальную ракету. Сбоку есть инструкция: «Потяни за шнур, зажги свет»."
	w_class = WEIGHT_CLASS_SMALL
	brightness_on = 7 // Pretty bright.
	total_mass = 0.8
	light_color = "#FA421A"
	icon_state = "flare"
	item_state = "flare"
	soundon = 'sound/weapons/firelight.ogg'
	soundoff = 'sound/weapons/firesnuff.ogg'
	actions_types = list()
	cone_angle = 0
	light_system = OVERLAY_LIGHT // фаера бросают - всенаправленный оверлейный свет
	light_range = 7
	var/fuel = 0
	var/on_damage = 9
	var/produce_heat = 1500
	heat = 1000
	light_color = LIGHT_COLOR_FLARE
	grind_results = list(/datum/reagent/sulfur = 15)
	electronic = FALSE // BLUEMOON ADD
	flags_1 = NONE

/obj/item/flashlight/flare/New()
	fuel = rand(800, 1000) // Sorry for changing this so much but I keep under-estimating how long X number of ticks last in seconds.
	..()

/obj/item/flashlight/flare/process()
	open_flame(heat)
	fuel = max(fuel - 1, 0)
	if(!fuel || !on)
		turn_off()
		if(!fuel)
			icon_state = "[initial(icon_state)]-empty"
		STOP_PROCESSING(SSobj, src)

/obj/item/flashlight/flare/ignition_effect(atom/A, mob/user)
	if(fuel && on)
		. = "<span class='notice'>[user] lights [A] with [src] like a real \
			badass.</span>"
	else
		. = ""

/obj/item/flashlight/flare/proc/turn_off()
	on = FALSE
	force = initial(src.force)
	damtype = initial(src.damtype)
	if(ismob(loc))
		var/mob/U = loc
		update_brightness(U)
	else
		update_brightness(null)

/obj/item/flashlight/flare/update_brightness(mob/user = null)
	..()
	if(on)
		item_state = "[initial(item_state)]-on"
	else
		item_state = "[initial(item_state)]"

/obj/item/flashlight/flare/attack_self(mob/user)

	// Usual checks
	if(!fuel)
		to_chat(user, "<span class='warning'>[src] is out of fuel!</span>")
		return
	if(on)
		to_chat(user, "<span class='notice'>[src] is already on.</span>")
		return

	. = ..()
	// All good, turn it on.
	if(.)
		user.visible_message("<span class='notice'>[user] lights \the [src].</span>", "<span class='notice'>You light \the [src]!</span>")
		force = on_damage
		damtype = "fire"
		START_PROCESSING(SSobj, src)

/obj/item/flashlight/flare/get_temperature()
	return on * heat

/obj/item/flashlight/flare/torch
	name = "torch"
	desc = "Факел, сделанный из листьев и бревна."
	w_class = WEIGHT_CLASS_BULKY
	brightness_on = 6 //When on were like a lantern
	light_range = 6
	light_color = "#FAA44B"
	icon_state = "torch"
	item_state = "torch"
	lefthand_file = 'icons/mob/inhands/items_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/items_righthand.dmi'
	light_color = LIGHT_COLOR_ORANGE
	total_mass = TOTAL_MASS_NORMAL_ITEM
	on_damage = 12 //Its a log thats on fire
	slot_flags = null

/obj/item/flashlight/lantern
	name = "lantern"
	icon_state = "lantern"
	item_state = "lantern"
	lefthand_file = 'icons/mob/inhands/equipment/mining_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/mining_righthand.dmi'
	desc = "Шахтерский фонарь."
	brightness_on = 6	// luminosity when on
	light_color = "#FFAA44"
	flashlight_power = 0.8
	cone_angle = 0
	light_system = OVERLAY_LIGHT // фонарь-лампа, света конусом нет
	light_range = 6
	custom_price = PRICE_CHEAP
	electronic = FALSE // BLUEMOON ADD

/obj/item/flashlight/lantern/heirloom_moth
	name = "old lantern"
	desc = "Старый фонарь, много раз использовавшийся."
	light_range = 4

/obj/item/flashlight/lantern/jade
	name = "jade lantern"
	desc = "Богато украшенный зеленый фонарь."
	color = LIGHT_COLOR_GREEN
	light_color = LIGHT_COLOR_GREEN

/obj/item/flashlight/slime
	gender = PLURAL
	name = "glowing slime extract"
	desc = "Экстракт желтой слизи. При сжатии он излучает сильный свет."
	icon = 'icons/obj/lighting.dmi'
	icon_state = "slime"
	item_state = "slime"
	w_class = WEIGHT_CLASS_SMALL
	cone_angle = 0
	slot_flags = ITEM_SLOT_BELT
	custom_materials = null
	brightness_on = 6 //luminosity when on
	light_system = OVERLAY_LIGHT // светящийся экстракт, без конуса
	light_range = 6
	light_color = "#FFEEAA"
	flashlight_power = 0.6
	light_power = 0.6
	electronic = FALSE // BLUEMOON ADD
	flags_1 = NONE // BLUEMOON ADD

/obj/item/flashlight/emp
	var/emp_max_charges = 4
	var/emp_cur_charges = 4
	var/charge_tick = 0

/obj/item/flashlight/emp/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)

/obj/item/flashlight/emp/Destroy()
	STOP_PROCESSING(SSobj, src)
	. = ..()

/obj/item/flashlight/emp/process()
	charge_tick++
	if(charge_tick < 10)
		return FALSE
	charge_tick = 0
	emp_cur_charges = min(emp_cur_charges+1, emp_max_charges)
	return TRUE

/obj/item/flashlight/emp/attack(mob/living/M, mob/living/user)
	if(on && (user.zone_selected in list(BODY_ZONE_PRECISE_EYES, BODY_ZONE_PRECISE_MOUTH))) // call original attack when examining organs
		..()
	return

/obj/item/flashlight/emp/afterattack(atom/movable/A, mob/user, proximity)
	. = ..()
	if(!proximity)
		return

	if(emp_cur_charges > 0)
		emp_cur_charges -= 1

		if(ismob(A))
			var/mob/M = A
			log_combat(user, M, "attacked", "EMP-light")
			M.visible_message("<span class='danger'>[user] blinks \the [src] at \the [A].", \
								"<span class='userdanger'>[user] blinks \the [src] at you.")
		else
			A.visible_message("<span class='danger'>[user] blinks \the [src] at \the [A].")
		to_chat(user, "\The [src] now has [emp_cur_charges] charge\s.")
		A.emp_act(80)
	else
		to_chat(user, "<span class='warning'>\The [src] needs time to recharge!</span>")
	return

/obj/item/flashlight/emp/debug //for testing emp_act()
	name = "debug EMP flashlight"
	emp_max_charges = 100
	emp_cur_charges = 100

// Glowsticks, in the uncomfortable range of similar to flares,
// but not similar enough to make it worth a refactor
/obj/item/flashlight/glowstick
	name = "glowstick"
	desc = "Светящаяся палочка военного уровня."
	custom_price = PRICE_CHEAP_AS_FREE
	w_class = WEIGHT_CLASS_SMALL
	brightness_on = 4
	color = LIGHT_COLOR_GREEN
	icon_state = "glowstick"
	item_state = "glowstick"
	cone_angle = 0
	light_system = OVERLAY_LIGHT // глоустики бросают - всенаправленный оверлейный свет
	light_range = 4
	grind_results = list(/datum/reagent/phenol = 15, /datum/reagent/hydrogen = 10, /datum/reagent/oxygen = 5, /datum/reagent/luminescent_fluid = 15) //Meth-in-a-stick
	rad_flags = RAD_NO_CONTAMINATE
	electronic = FALSE // BLUEMOON ADD
	flags_1 = NONE // BLUEMOON ADD
	var/fuel = 0

/obj/item/flashlight/glowstick/Initialize(mapload)
	fuel = rand(1000, 1500)
	light_color = color
	. = ..()

/obj/item/flashlight/glowstick/Destroy()
	STOP_PROCESSING(SSobj, src)
	. = ..()

/obj/item/flashlight/glowstick/process()
	fuel = max(fuel - 1, 0)
	if(!fuel)
		turn_off()
		STOP_PROCESSING(SSobj, src)
		update_icon()

/obj/item/flashlight/glowstick/proc/turn_off()
	on = FALSE
	update_icon()

/obj/item/flashlight/glowstick/update_icon_state()
	item_state = "glowstick"
	cut_overlays()
	if(!fuel)
		icon_state = "glowstick-empty"
		cut_overlays()
		set_light_on(FALSE)
	else if(on)
		var/mutable_appearance/glowstick_overlay = mutable_appearance(icon, "glowstick-glow")
		glowstick_overlay.color = color
		add_overlay(glowstick_overlay)
		item_state = "glowstick-on"
		set_light_range(brightness_on)
		set_light_on(TRUE)
	else
		icon_state = "glowstick"
		cut_overlays()
		set_light_on(FALSE)

/obj/item/flashlight/glowstick/attack_self(mob/user)
	if(!fuel)
		to_chat(user, "<span class='notice'>[src] is spent.</span>")
		return
	if(on)
		to_chat(user, "<span class='notice'>[src] is already lit.</span>")
		return

	. = ..()
	if(.)
		user.visible_message("<span class='notice'>[user] cracks and shakes [src].</span>", "<span class='notice'>You crack and shake [src], turning it on!</span>")
		activate()

/obj/item/flashlight/glowstick/proc/activate()
	if(!on)
		on = TRUE
		START_PROCESSING(SSobj, src)

/obj/item/flashlight/glowstick/red
	name = "red glowstick"
	color = LIGHT_COLOR_RED
	grind_results = list(/datum/reagent/luminescent_fluid/red = 30)

/obj/item/flashlight/glowstick/blue
	name = "blue glowstick"
	color = LIGHT_COLOR_BLUE
	grind_results = list(/datum/reagent/luminescent_fluid/blue = 30)

/obj/item/flashlight/glowstick/cyan
	name = "cyan glowstick"
	color = LIGHT_COLOR_CYAN
	grind_results = list(/datum/reagent/luminescent_fluid/cyan = 30)

/obj/item/flashlight/glowstick/orange
	name = "orange glowstick"
	color = LIGHT_COLOR_ORANGE
	grind_results = list(/datum/reagent/luminescent_fluid/orange = 30)

/obj/item/flashlight/glowstick/yellow
	name = "yellow glowstick"
	color = LIGHT_COLOR_YELLOW
	grind_results = list(/datum/reagent/luminescent_fluid/yellow = 30)

/obj/item/flashlight/glowstick/pink
	name = "pink glowstick"
	color = LIGHT_COLOR_PINK
	grind_results = list(/datum/reagent/luminescent_fluid/pink = 30)

/obj/item/flashlight/spotlight //invisible lighting source
	name = "disco light"
	desc = "Круто..."
	icon_state = null
	light_system = COMPLEX_LIGHT // невидимый статический излучатель дискотеки, светом рулит джукбокс
	light_color = null
	brightness_on = 0
	flashlight_power = 1
	light_range = 0
	light_power = 10
	alpha = 0
	layer = 0
	on = TRUE
	anchored = TRUE
	cone_angle = 0
	var/range = null
	electronic = FALSE // BLUEMOON ADD
	flags_1 = NONE // BLUEMOON ADD
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF

/obj/item/flashlight/flashdark
	name = "flashdark"
	desc = "Странное устройство, изготовленное из загадочных элементов и каким-то образом излучающее тьму. А может быть, ему просто не хватает света? Никто не знает наверняка."
	icon_state = "flashdark"
	item_state = "flashdark"
	light_system = COMPLEX_LIGHT // негативный свет остаётся на корнер-системе (честное затемнение)
	// Пузырь темноты вокруг носителя, а НЕ конус вперёд: смысл фонарика в том,
	// чтобы затенить турф самого держателя (по нему считает /datum/element/photosynthesis).
	// С унаследованным от обычного фонарика конусом собственная клетка оставалась
	// освещённой, и "Отпрыск Ночного Кошмара" горел с фонариком в руках.
	cone_angle = 0
	// Дальность и силу трогать не стали: их сознательно занизили в #2396,
	// когда фонарик стал частью квирка. Это ручка баланса, а не баг.
	brightness_on = 1
	flashlight_power = -2

/obj/item/flashlight/eyelight
	name = "eyelight"
	desc = "Это не должно существовать вне чьей-то головы, как вы это видите?"
	light_system = COMPLEX_LIGHT // свет глаз: вторая волна конвертации, пока корнер-система
	brightness_on = 10
	item_flags = DROPDEL
	actions_types = list()
	cone_angle = 0

/obj/item/flashlight/eyelight/glow
	brightness_on = 4
	on = TRUE
