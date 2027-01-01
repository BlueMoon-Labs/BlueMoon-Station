/obj/item/bombcore/miniature/pizza
	name = "pizza bomb"
	desc = "Специальная доставка!"
	icon_state = "pizzabomb_inactive"
	item_state = "eshield0"
	lefthand_file = 'icons/mob/inhands/equipment/shields_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/shields_righthand.dmi'

/obj/item/pizzabox
	name = "pizza box"
	desc = "Коробка, подходящая для пиццы."
	icon = 'icons/obj/food/containers.dmi'
	icon_state = "pizzabox"
	item_state = "pizzabox"
	lefthand_file = 'icons/mob/inhands/misc/food_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/food_righthand.dmi'
	custom_materials = list(/datum/material/cardboard = MINERAL_MATERIAL_AMOUNT)

	var/open = FALSE
	var/can_open_on_fall = TRUE //if FALSE, this pizza box will never open if it falls from a stack
	/// Used so that you can not destroy the infinite pizza box
	var/foldable = TRUE
	var/boxtag = ""
	var/list/boxes = list()

	var/obj/item/reagent_containers/food/snacks/pizza/pizza

	var/obj/item/bombcore/miniature/pizza/bomb
	var/bomb_active = FALSE // If the bomb is counting down.
	var/bomb_defused = TRUE // If the bomb is inert.
	var/bomb_timer = 1 // How long before blowing the bomb.
	var/const/BOMB_TIMER_MIN = 1
	var/const/BOMB_TIMER_MAX = 10

/obj/item/pizzabox/Initialize(mapload)
	. = ..()
	update_icon()


/obj/item/pizzabox/Destroy()
	unprocess()
	return ..()

/obj/item/pizzabox/update_icon()
	// Description
	desc = initial(desc)
	if(open)
		if(pizza)
			desc = "[desc] Кажется, внутри находится \a [pizza]. Используйте другую руку, чтобы вынуть его."
		if(bomb)
			desc = "[desc] Подожди, что?! Внутри находится \a [bomb]!"
			if(bomb_defused)
				desc = "[desc] Бомба кажется инертной. Используйте другую руку, чтобы активировать её."
			if(bomb_active)
				desc = "[desc] Похоже, она вот-вот взорвётся!"
	else
		var/obj/item/pizzabox/box = boxes.len ? boxes[boxes.len] : src
		if(boxes.len)
			desc = "Стопка коробок для пиццы. Количество коробок в стопке: [boxes.len + 1]."
		if(box.boxtag != "")
			desc = "[desc] Надпись на [boxes.len ? "верхней коробке" : "коробке"]: [box.boxtag]."

	// Icon/Overlays
	cut_overlays()
	if(open)
		icon_state = "pizzabox_open"
		if(pizza)
			icon_state = "pizzabox_messy"
			var/mutable_appearance/pizza_overlay = mutable_appearance(pizza.icon, pizza.icon_state)
			pizza_overlay.pixel_y = -3
			add_overlay(pizza_overlay)
		if(bomb)
			bomb.icon_state = "pizzabomb_[bomb_active ? "active" : "inactive"]"
			var/mutable_appearance/bomb_overlay = mutable_appearance(bomb.icon, bomb.icon_state)
			bomb_overlay.pixel_y = 5
			add_overlay(bomb_overlay)
	else
		icon_state = "pizzabox"
		var/current_offset = 3
		for(var/V in boxes)
			var/obj/item/pizzabox/P = V
			var/mutable_appearance/box_overlay = mutable_appearance(P.icon, P.icon_state)
			box_overlay.pixel_y = current_offset
			add_overlay(box_overlay)
			current_offset += 3
		var/obj/item/pizzabox/box = boxes.len ? boxes[boxes.len] : src
		if(box.boxtag != "")
			var/mutable_appearance/tag_overlay = mutable_appearance(icon, "pizzabox_tag")
			tag_overlay.pixel_y = boxes.len * 3
			add_overlay(tag_overlay)

/obj/item/pizzabox/worn_overlays(isinhands, icon_file, used_state, style_flags = NONE)
	. = ..()
	var/current_offset = 2
	if(isinhands)
		for(var/V in boxes) //add EXTRA BOX per box
			var/mutable_appearance/M = mutable_appearance(icon_file, item_state)
			M.pixel_y = current_offset
			current_offset += 2
			. += M

/obj/item/pizzabox/attack_self(mob/user)
	if(boxes.len > 0)
		return
	open = !open
	if(open && !bomb_defused)
		audible_message(span_warning("[icon2html(src, hearers(src))] *beep*"))
		bomb_active = TRUE
		START_PROCESSING(SSobj, src)
	else if(!open && !pizza && !bomb && foldable)
		to_chat(user, span_notice("Складываю коробку из-под пиццы в картон."))
		var/obj/item/stack/sheet/cardboard/cardboard = new (user.drop_location())
		qdel(src)
		user.put_in_active_hand(cardboard)
		return
	update_icon()

/obj/item/pizzabox/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	if(user.get_inactive_held_item() != src)
		return ..()
	if(open)
		if(pizza)
			user.put_in_hands(pizza)
			to_chat(user, "<span class='notice'>You take [pizza] out of [src].</span>")
			pizza = null
			update_icon()
		else if(bomb)
			if(wires.is_all_cut() && bomb_defused)
				user.put_in_hands(bomb)
				to_chat(user, "<span class='notice'>You carefully remove the [bomb] from [src].</span>")
				bomb = null
				update_icon()
				return
			else
				var/new_bomb_timer = tgui_input_number(user, "Установите таймер [bomb] от [BOMB_TIMER_MIN] до [BOMB_TIMER_MAX].", bomb, bomb_timer)
				if(isnull(new_bomb_timer))
					return
				bomb_timer = clamp(CEILING(new_bomb_timer / 2, 1), BOMB_TIMER_MIN, BOMB_TIMER_MAX)
				bomb_defused = FALSE

				var/message = "[ADMIN_LOOKUPFLW(user)] has trapped a [src] with [bomb] set to [bomb_timer * 2] seconds."
				add_bomber_message(message)
				message_admins(message)
				log_grief("[key_name(user)] trapped a [src] with [bomb] set to [bomb_timer * 2] seconds at [AREACOORD(src)]")
				bomb.adminlog = "The [bomb.name] in [src.name] that [key_name(user)] activated has detonated!"

				to_chat(user, "<span class='warning'>You trap [src] with [bomb].</span>")
				update_icon()
	else if(boxes.len)
		var/obj/item/pizzabox/topbox = boxes[boxes.len]
		boxes -= topbox
		user.put_in_hands(topbox)
		to_chat(user, "<span class='notice'>You remove the topmost [name] from the stack.</span>")
		topbox.update_icon()
		update_icon()
		user.regenerate_icons()

/obj/item/pizzabox/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/pizzabox))
		var/obj/item/pizzabox/newbox = I
		if(!open && !newbox.open)
			var/list/add = list()
			add += newbox
			add += newbox.boxes
			if(!user.transferItemToLoc(newbox, src))
				return
			boxes += add
			newbox.boxes.Cut()
			to_chat(user, "<span class='notice'>You put [newbox] on top of [src]!</span>")
			newbox.update_icon()
			update_icon()
			user.regenerate_icons()
			if(boxes.len >= 5)
				if(prob(10 * boxes.len))
					to_chat(user, "<span class='danger'>You can't keep holding the stack!</span>")
					disperse_pizzas()
				else
					to_chat(user, "<span class='warning'>The stack is getting a little high...</span>")
			return
		else
			to_chat(user, "<span class='notice'>Close [open ? src : newbox] first!</span>")
	else if(istype(I, /obj/item/reagent_containers/food/snacks/pizza) || istype(I, /obj/item/reagent_containers/food/snacks/customizable/pizza))
		if(open)
			if(pizza)
				to_chat(user, "<span class='warning'>[src] already has \a [pizza.name]!</span>")
				return
			if(!user.transferItemToLoc(I, src))
				return
			pizza = I
			to_chat(user, "<span class='notice'>You put [I] in [src].</span>")
			update_icon()
			return
	else if(istype(I, /obj/item/bombcore/miniature/pizza))
		if(open && !bomb)
			if(!user.transferItemToLoc(I, src))
				return
			set_wires(new /datum/wires/explosive/pizza(src))
			bomb = I
			to_chat(user, "<span class='notice'>You put [I] in [src]. Sneeki breeki...</span>")
			update_icon()
			return
		else if(bomb)
			to_chat(user, "<span class='notice'>[src] already has a bomb in it!</span>")
	else if(istype(I, /obj/item/pen))
		if(!open)
			if(!user.can_write(I))
				to_chat(user, "<span class='notice'>You scribble illegibly on [src]!</span>")
				return
			var/obj/item/pizzabox/box = boxes.len ? boxes[boxes.len] : src
			box.boxtag += stripped_input(user, "Write on [box]'s tag:", box, "", 30)
			if(!user.canUseTopic(src, BE_CLOSE))
				return
			to_chat(user, "<span class='notice'>You write with [I] on [src].</span>")
			update_icon()
			return
	else if(is_wire_tool(I))
		if(wires && bomb)
			wires.interact(user)
	else if(istype(I, /obj/item/reagent_containers/food))
		to_chat(user, "<span class='warning'>That's not a pizza!</span>")
	..()

/obj/item/pizzabox/process()
	if(bomb_active && !bomb_defused && (bomb_timer > 0))
		playsound(loc, 'sound/items/timer.ogg', 50, 0)
		bomb_timer--
	if(bomb_active && !bomb_defused && (bomb_timer <= 0))
		if(bomb in src)
			bomb.detonate()
			unprocess()
			qdel(src)
	if(!bomb_active || bomb_defused)
		if(bomb_defused && (bomb in src))
			bomb.defuse()
			bomb_active = FALSE
			unprocess()
	return

/obj/item/pizzabox/attack(mob/living/target, mob/living/user, def_zone)
	. = ..()
	if(boxes.len >= 3 && prob(25 * boxes.len))
		disperse_pizzas()

/obj/item/pizzabox/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	if(boxes.len >= 2 && prob(20 * boxes.len))
		disperse_pizzas()

/obj/item/pizzabox/proc/disperse_pizzas()
	visible_message("<span class='warning'>The pizzas fall everywhere!</span>")
	for(var/V in boxes)
		var/obj/item/pizzabox/P = V
		var/fall_dir = pick(GLOB.alldirs)
		step(P, fall_dir)
		if(P.pizza && P.can_open_on_fall && prob(50)) //rip pizza
			P.open = TRUE
			P.pizza.forceMove(get_turf(P))
			fall_dir = pick(GLOB.alldirs)
			step(P.pizza, fall_dir)
			P.pizza = null
			P.update_icon()
		boxes -= P
	update_icon()
	if(isliving(loc))
		var/mob/living/L = loc
		L.regenerate_icons()

/obj/item/pizzabox/proc/unprocess()
	STOP_PROCESSING(SSobj, src)
	qdel(wires)
	wires = null
	update_icon()

/obj/item/pizzabox/bomb/Initialize(mapload)
	. = ..()
	var/randompizza = pick(subtypesof(/obj/item/reagent_containers/food/snacks/pizza))
	pizza = new randompizza(src)
	bomb = new(src)
	set_wires(new /datum/wires/explosive/pizza(src))

/obj/item/pizzabox/margherita/Initialize(mapload)
	. = ..()
	AddPizza()
	boxtag = "Margherita Deluxe"

/obj/item/pizzabox/margherita/proc/AddPizza()
	pizza = new /obj/item/reagent_containers/food/snacks/pizza/margherita(src)

/obj/item/pizzabox/margherita/robo/AddPizza()
	pizza = new /obj/item/reagent_containers/food/snacks/pizza/margherita/robo(src)

/obj/item/pizzabox/vegetable/Initialize(mapload)
	. = ..()
	pizza = new /obj/item/reagent_containers/food/snacks/pizza/vegetable(src)
	boxtag = "Gourmet Vegatable"

/obj/item/pizzabox/mushroom/Initialize(mapload)
	. = ..()
	pizza = new /obj/item/reagent_containers/food/snacks/pizza/mushroom(src)
	boxtag = "Mushroom Special"

/obj/item/pizzabox/meat/Initialize(mapload)
	. = ..()
	pizza = new /obj/item/reagent_containers/food/snacks/pizza/meat(src)
	boxtag = "Meatlover's Supreme"

/obj/item/pizzabox/pineapple/Initialize(mapload)
	. = ..()
	pizza = new /obj/item/reagent_containers/food/snacks/pizza/pineapple(src)
	boxtag = "Honolulu Chew"

//An anomalous pizza box that, when opened, produces the opener's favorite kind of pizza.
/obj/item/pizzabox/infinite
	resistance_flags = FIRE_PROOF | LAVA_PROOF | ACID_PROOF //hard to destroy
	can_open_on_fall = FALSE
	foldable = FALSE
	///List of pizzas this box can spawn. Weighted by chance to be someone's favorite.
	var/list/pizza_types = list(
		/obj/item/reagent_containers/food/snacks/pizza/meat = 10,
		/obj/item/reagent_containers/food/snacks/pizza/mushroom = 10,
		/obj/item/reagent_containers/food/snacks/pizza/margherita = 10,
		/obj/item/reagent_containers/food/snacks/pizza/sassysage = 8,
		/obj/item/reagent_containers/food/snacks/pizza/vegetable = 8,
		/obj/item/reagent_containers/food/snacks/pizza/pineapple = 5,
		/obj/item/reagent_containers/food/snacks/pizza/donkpocket = 3,
		/obj/item/reagent_containers/food/snacks/pizza/dank = 1,
	)
	///List of ckeys and their favourite pizzas. e.g. pizza_preferences[ckey] = /obj/item/food/pizza/meat
	var/static/list/pizza_preferences

/obj/item/pizzabox/infinite/Initialize(mapload)
	. = ..()
	if(!pizza_preferences)
		pizza_preferences = list()

/obj/item/pizzabox/infinite/examine(mob/user)
	. = ..()
	if(isobserver(user))
		. += span_deadsay("This pizza box is anomalous, and will produce infinite pizza.")

/obj/item/pizzabox/infinite/attack_self(mob/living/user)
	if(ishuman(user))
		attune_pizza(user)
	. = ..()

/obj/item/pizzabox/infinite/proc/attune_pizza(mob/living/carbon/human/nommer) //tonight on "proc names I never thought I'd type"
	if(!nommer.ckey)
		return
	//list our ckey and assign it a favourite pizza
	if(!pizza_preferences[nommer.ckey])
		if(nommer.has_quirk(/datum/quirk/pineapple_liker))
			pizza_preferences[nommer.ckey] = /obj/item/reagent_containers/food/snacks/pizza/pineapple
		else if(nommer.has_quirk(/datum/quirk/pineapple_hater))
			var/list/pineapple_pizza_liker = pizza_types.Copy()
			pineapple_pizza_liker -= /obj/item/reagent_containers/food/snacks/pizza/pineapple
			pizza_preferences[nommer.ckey] = pickweight(pineapple_pizza_liker)
		else if(nommer.mind && nommer.mind.assigned_role == "Botanist")
			pizza_preferences[nommer.ckey] = /obj/item/reagent_containers/food/snacks/pizza/dank
		else
			pizza_preferences[nommer.ckey] = pickweight(pizza_types)
	if(pizza)
		//if the pizza isn't our favourite, delete it
		if(pizza.type != pizza_preferences[nommer.ckey])
			QDEL_NULL(pizza)
		else
			pizza.foodtype = nommer.dna.species.liked_food //make sure it's our favourite
			return

	var/obj/item/pizza_type = pizza_preferences[nommer.ckey]
	pizza = new pizza_type (src)
	pizza.foodtype = nommer.dna.species.liked_food //it's our favorite!
	to_chat(nommer, span_notice("Another pizza immediately appears in the box, what the hell?"))
