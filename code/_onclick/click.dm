/*
	Before anything else, defer these calls to a per-mobtype handler.  This allows us to
	remove istype() spaghetti code, but requires the addition of other handler procs to simplify it.

	Alternately, you could hardcode every mob's variation in a flat ClickOn() proc; however,
	that's a lot of code duplication and is hard to maintain.

	Note that this proc can be overridden, and is in the case of screen objects.
*/
/atom/Click(location,control,params)
	if(flags_1 & INITIALIZED_1)
		SEND_SIGNAL(src, COMSIG_CLICK, location, control, params, usr)
		usr.CommonClickOn(src, params)

/atom/DblClick(location,control,params)
	if(flags_1 & INITIALIZED_1)
		usr.DblClickOn(src,params)

/atom/MouseWheel(delta_x,delta_y,location,control,params)
	if(flags_1 & INITIALIZED_1)
		usr.MouseWheelOn(src, delta_x, delta_y, params)

/**
  * Common mob click code
  */
/mob/proc/CommonClickOn(atom/A, params)
	//SHOULD_NOT_SLEEP(TRUE)
	if(mob_transforming)
		return
	if(swallow_right_button_release(params))
		return
	// клик мимо открытого меню действий только закрывает его; клик, открывающий меню, сразу открывает новое; ЛКМ по цели меню - см. click_passes()
	if(active_context_menu)
		var/list/modifiers = params2list(params)
		var/reopen = right_click_opens_menu(modifiers, A)
		var/passes = reopen || active_context_menu.click_passes(A, modifiers)
		close_context_menu(reopen ? "reopen" : "click", A)
		if(!passes)
			return
	if(SEND_SIGNAL(src, COMSIG_MOB_CLICKON, A, params) & COMSIG_MOB_CANCEL_CLICKON)
		return
	. = ClickOn(A, params)
	if(!(. & DISCARD_LAST_ACTION))
		FlushCurrentAction()
	else
		DiscardCurrentAction()

/**
 * True when this click will be a Laser Eyes shot: the generic click cooldown gate
 * must then skip attack speed modifiers. Overridden for mutation carriers.
 */
/mob/proc/laser_eyes_click(atom/A)
	return FALSE

/*
	Standard mob ClickOn()
	Handles exceptions: Buildmode, middle click, modified clicks, mech actions

	After that, mostly just check your state, check whether you're holding an item,
	check whether you're adjacent to the target, then pass off the click to whoever
	is receiving it.
	The most common are:
	* mob/UnarmedAttack(atom,adjacent) - used here only when adjacent, with no item in hand; in the case of humans, checks gloves
	* atom/attackby(item,user) - used only when adjacent
	* item/afterattack(atom,user,adjacent,params) - used both ranged and adjacent
	* mob/RangedAttack(atom,params) - used only ranged, only used for tk and laser eyes but could be changed
*/
/mob/proc/ClickOn(atom/A, params)
	if(check_click_intercept(params,A))
		return

	var/list/modifiers = params2list(params)
	if(modifiers["shift"] && modifiers["middle"])
		return ShiftMiddleClickOn(A, params)
	if(modifiers["shift"] && modifiers["ctrl"])
		return CtrlShiftClickOn(A)
	if(modifiers["middle"])
		if(modifiers["ctrl"])
			return CtrlMiddleClickOn(A)
		else
			return MiddleClickOn(A)
	if(right_click_opens_menu(modifiers, A))
		open_context_menu(A, params)
		return
	if(shift_click_examines(modifiers))
		return ShiftClickOn(A)
	if(modifiers["alt"]) // alt and alt-gr (rightalt)
		return AltClickOn(A)
	if(modifiers["ctrl"] && modifiers["right"]) //CIT CHANGE - right click ctrl for a new form of dropping items
		return CtrlRightClickOn(A, params) //CIT CHANGE
	if(modifiers["ctrl"])
		return CtrlClickOn(A)

	if(modifiers["right"])
		return RightClickOn(A, params)

	if(incapacitated(ignore_restraints = 1))
		return

	if(A != src)
		face_atom(A)

	// Для выстрела лазерных глаз общий гейт не должен задавать модифицированный
	// интервал — скорострельность определяется только проверкой CLICK_CD_RANGE в LaserEyes().
	if(!CheckActionCooldown(immediate = TRUE, ignore_mod = laser_eyes_click(A)))
		return

	if(!modifiers["catcher"] && A.IsObscured())
		return

	if(restrained())
		DelayNextAction(CLICK_CD_HANDCUFFED)
		return RestrainedClickOn(A)

	if(throw_mode)
		throw_item(A)
		return

	var/obj/item/W = get_active_held_item()
	if(W && HAS_TRAIT(src, TRAIT_HANDS_BLOCKED))
		return

	if(W == A)
		W.attack_self(src)
		update_inv_hands()
		return

	//These are always reachable.
	//User itself, current loc, and user inventory
	if(in_direct_access(A))
		if(W)
			return W.melee_attack_chain(src, A, params)
		else
			. = UnarmedAttack(A, TRUE, a_intent)
			if(!(. & NO_AUTO_CLICKDELAY_HANDLING) && ismob(A))
				DelayNextAction(CLICK_CD_MELEE)
			return

	//Can't reach anything else in lockers or other weirdness
	if(!loc.AllowClick())
		return

	//Standard reach turf to turf or reaching inside storage
	if(CanReach(A,W))
		if(W)
			return W.melee_attack_chain(src, A, params)
		else
			. = UnarmedAttack(A, TRUE, a_intent)
			if(!(. & NO_AUTO_CLICKDELAY_HANDLING) && ismob(A))
				DelayNextAction(CLICK_CD_MELEE)
			return
	else
		if(W)
			return W.ranged_attack_chain(src, A, params)
		else
			return RangedAttack(A,params)

//Is the atom obscured by a PREVENT_CLICK_UNDER_1 object above it
/atom/proc/IsObscured()
	if(!isturf(loc)) //This only makes sense for things directly on turfs for now
		return FALSE
	var/turf/T = get_turf_pixel(src)
	if(!T)
		return FALSE
	for(var/atom/movable/AM in T)
		if(AM.flags_1 & PREVENT_CLICK_UNDER_1 && AM.density && AM.layer > layer)
			return TRUE
	return FALSE

/turf/IsObscured()
	for(var/atom/movable/AM in src)
		if(AM.flags_1 & PREVENT_CLICK_UNDER_1 && AM.density)
			return TRUE
	return FALSE

/atom/movable/proc/CanReach(atom/ultimate_target, obj/item/tool, view_only = FALSE)
	// A backwards depth-limited breadth-first-search to see if the target is
	// logically "in" anything adjacent to us.
	var/depth = 1 + (view_only ? STORAGE_VIEW_DEPTH : INVENTORY_DEPTH)

	var/list/closed = list()
	var/list/checking = list(ultimate_target)

	while(checking.len && depth)
		var/list/next = list()
		--depth

		for(var/atom/target in checking)  // will filter out nulls
			if(closed[target] || isarea(target))  // avoid infinity situations
				continue

			closed[target] = TRUE

			if(isturf(target) || isturf(target.loc) || in_direct_access(target)) // Directly accessible atoms
				// Adjacent or reaching attacks
				if(target.Adjacent(src) || (tool && CheckToolReach(src, target, tool.reach))) // BLUEMOON EDIT - ModernTG Wide Airlocks.
					return TRUE

			if(!target.loc)
				continue

			if(!(SEND_SIGNAL(target.loc, COMSIG_ATOM_CANREACH, next) & COMPONENT_BLOCK_REACH) && target.loc.canReachInto(src, ultimate_target, next, view_only, tool))
				next += target.loc

		checking = next

	return FALSE

/atom/movable/proc/DirectAccess()
	return list(src, loc)

/mob/DirectAccess(atom/target)
	return ..() + contents

/mob/living/DirectAccess(atom/target)
	return ..() + GetAllContents()

/**
 * Тот же вопрос, что `target in DirectAccess()`, но без сборки списка.
 *
 * У /mob/living DirectAccess() разворачивает всё дерево содержимого (рюкзак,
 * ящики в рюкзаке, всё внутри них), а спрашивают у него РОВНО членство - на
 * каждый клик и каждый MouseDrop. В проде это 12k полных обходов инвентаря за
 * 2.6 минуты, 1.2с чистого времени на построение списков под немедленный выброс.
 * Переопределения обязаны отвечать так же, как `in DirectAccess()`; это
 * закреплено юнит-тестом.
 */
/atom/movable/proc/in_direct_access(atom/target)
	return target == src || target == loc

/mob/in_direct_access(atom/target)
	return ..() || (target in contents)

/mob/living/in_direct_access(atom/target)
	// list(src, loc) + contents + GetAllContents() сводится к "это наш loc, мы
	// сами, или что-то вложенное в нас на любой глубине".
	return target == loc || contains_atom(target)

//This is called reach into but it's called on the deepest things first so uh, make sure to account for that!
/atom/proc/canReachInto(atom/user, atom/target, list/next, view_only, obj/item/tool)
	return TRUE

/atom/proc/AllowClick()
	return FALSE

/turf/AllowClick()
	return TRUE

/proc/CheckToolReach(atom/movable/here, atom/movable/there, reach)
	if(!here || !there)
		return
	switch(reach)
		if(0)
			return FALSE
		if(1)
			return FALSE //here.Adjacent(there)
		if(2 to INFINITY)
			var/obj/dummy = new(get_turf(here))
			dummy.pass_flags |= PASSTABLE
			dummy.invisibility = INVISIBILITY_ABSTRACT
			for(var/i in 1 to reach) //Limit it to that many tries
				var/turf/T = get_step(dummy, get_dir(dummy, there))
				if(dummy.CanReach(there))
					qdel(dummy)
					return TRUE
				if(!dummy.Move(T)) //we're blocked!
					qdel(dummy)
					return
			qdel(dummy)

// Default behavior: ignore double clicks (the second click that makes the doubleclick call already calls for a normal click)
/mob/proc/DblClickOn(atom/A, params)
	return


/*
	Translates into attack_hand, etc.

	Note: proximity_flag here is used to distinguish between normal usage (flag=1),
	and usage when clicking on things telekinetically (flag=0).  This proc will
	not be called at ranged except with telekinesis.

	proximity_flag is not currently passed to attack_hand, and is instead used
	in human click code to allow glove touches only at melee range.
*/
/mob/proc/UnarmedAttack(atom/A, proximity, intent = a_intent, flags = NONE)

/*
	Ranged unarmed attack:

	This currently is just a default for all mobs, involving
	laser eyes and telekinesis.  You could easily add exceptions
	for things like ranged glove touches, spitting alien acid/neurotoxin,
	animals lunging, etc.
*/
/mob/proc/RangedAttack(atom/A, params)
	SEND_SIGNAL(src, COMSIG_MOB_ATTACK_RANGED, A, params)
/*
	Restrained ClickOn

	Used when you are handcuffed and click things.
	Not currently used by anything but could easily be.
*/
/mob/proc/RestrainedClickOn(atom/A)
	return

/*
	Middle click
	Only used for swapping hands
*/
/mob/proc/MiddleClickOn(atom/A)
	return

/mob/living/carbon/MiddleClickOn(atom/A)
	if(!stat && mind && iscarbon(A) && A != src)
		var/datum/antagonist/changeling/C = mind.has_antag_datum(/datum/antagonist/changeling)
		if(C && C.chosen_sting)
			C.chosen_sting.try_to_sting(src,A)
			return
	swap_hand()

/mob/living/simple_animal/drone/MiddleClickOn(atom/A)
	swap_hand()

// In case of use break glass
/*
/atom/proc/MiddleClick(mob/M as mob)
	return
*/

/*
	Shift click
	For most mobs, examine.
	This is overridden in ai.dm
*/
/mob/proc/ShiftClickOn(atom/A)
	A.ShiftClick(src)
	return

/atom/proc/ShiftClick(mob/user)
	attempt_examinate(user)

/atom/proc/attempt_examinate(mob/user)
	var/flags = SEND_SIGNAL(src, COMSIG_CLICK_SHIFT, user) | SEND_SIGNAL(user, COMSIG_MOB_CLICKED_SHIFT_ON, src)
	if(flags & COMPONENT_DENY_EXAMINATE)
		return
	if(user.client && (user.client.eye == user || user.client.eye == user.loc || flags & COMPONENT_ALLOW_EXAMINATE))
		user.examinate(src)
	else if(user.client && ismob(src))
		// Deregulated fallback: a glow-enabled (emissive) character can still be examined in total
		// darkness, even though it's outside the normal view()/see_in_dark range that the base
		// examinate verb is restricted to. Normal dark tiles/atoms stay unclickable.
		var/mob/target = src
		if(target.has_active_emissive())
			user.examinate_glowing(src)

/*
	Ctrl + Right click
	Combat mode feature
	Drop item in hand at position.
*/
/atom/proc/CtrlRightClickOn(atom/A, params)
	if(isliving(src) && Adjacent(A)) //honestly only humans can do this given it's combat mode but if it's implemented for any other mobs...
		var/mob/living/L = src
		if(L.incapacitated())
			return
		var/obj/item/I = L.get_active_held_item()
		var/turf/T = get_turf(A)
		if(T)
			if(I) //drop item at cursor.
				var/obj/structure/table/table = locate(/obj/structure/table) in T.contents
				if(T.density) //no, you can't use your funny blue cube or red cube to clip into the fucking wall.
					return
				for(var/atom/C in T.contents) //nor can you clip into a window or a door/false wall that's not open.
					if(C.opacity || (((C.flags_1 & PREVENT_CLICK_UNDER_1) > 0) != (istype(C,/obj/machinery/door) && !C.density))) //XOR operation within because doors always have PREVENT_CLICK_UNDER_1 flag enabled. Dumb, I know.
						return
				if(L.transferItemToLoc(I, T, animated = FALSE))
					var/list/click_params = params2list(params)
					// Сохраняем базовое смещение предмета при размещении под курсором.
					if(click_params && click_params["icon-x"] && click_params["icon-y"])
						I.pixel_x = I.base_pixel_x + clamp(text2num(click_params["icon-x"]) - 16, -(world.icon_size/2), world.icon_size/2)
						I.pixel_y = I.base_pixel_y + clamp(text2num(click_params["icon-y"]) - 16, -(world.icon_size/2), world.icon_size/2)
					if(table)
						I.layer = max(I.layer, table.layer + 0.01)
					I.do_drop_animation(L)
					return TRUE
			else if(isitem(A) && L.has_active_hand()) //if they have an open hand they'll rotate the item instead.
				var/obj/item/I2 = A
				if(!I2.anchored)
					var/matrix/ntransform = matrix(I2.transform)
					ntransform.Turn(15)
					animate(I2, transform = ntransform, time = 2)
					return TRUE
			else
				A.CtrlClick(src)



/*
	Ctrl click
	For most objects, pull
*/

/mob/proc/CtrlClickOn(atom/A)
	return A.CtrlClick(src)

/atom/proc/CtrlClick(mob/user)
	SEND_SIGNAL(src, COMSIG_CLICK_CTRL, user)
	var/mob/living/ML = user
	if(istype(ML))
		INVOKE_ASYNC(ML, TYPE_VERB_REF(/mob/living, pulled), src)

/mob/living/carbon/human/CtrlClick(mob/user)
	if(ishuman(user) && Adjacent(user) && !user.incapacitated())
		if(buckled && (istype(buckled, /obj/structure/table/optable) || istype(buckled, /obj/machinery/stasis)))
			buckled.user_unbuckle_mob(src, user)
		if(!user.CheckActionCooldown())
			return FALSE
		var/mob/living/carbon/human/H = user
		H.dna.species.grab(H, src, H.mind.martial_art)
		if(H.mob_weight == MOB_WEIGHT_HEAVY_SUPER && H.pulling == src && H.a_intent != INTENT_HELP && H.a_intent != INTENT_DISARM)
			// Жёлтый интент сразу фиксирует цель; красный сначала фиксирует,
			// затем с обычной задержкой повышает захват до удушающего.
			src.grippedby(H, instant = TRUE)
			if(H.a_intent == INTENT_HARM && H.pulling == src)
				src.grippedby(H)
		H.DelayNextAction(CLICK_CD_MELEE)
		return TRUE
	else
		return ..()

/mob/proc/CtrlMiddleClickOn(atom/A)
	if(check_rights_for(client, R_ADMIN))
		client.toggle_tag_datum(A)
	else
		A.CtrlClick(src)
	return

/*
	Alt click
	Used as an alternate way to interact with things.
*/
/mob/proc/AltClickOn(atom/A)
	. = SEND_SIGNAL(src, COMSIG_MOB_ALTCLICKON, A)
	if(. & COMSIG_MOB_CANCEL_CLICKON)
		return
	A.AltClick(src)

/mob/living/carbon/AltClickOn(atom/A)
	if(!stat && mind && iscarbon(A) && A != src)
		var/datum/antagonist/changeling/C = mind.has_antag_datum(/datum/antagonist/changeling)
		if(C && C.chosen_sting)
			C.chosen_sting.try_to_sting(src,A)
			DelayNextAction(CLICK_CD_RANGE)
			return TRUE
	..()

/atom/proc/AltClick(mob/user)
	if(SEND_SIGNAL(src, COMSIG_CLICK_ALT, user) & COMPONENT_SKIP_LISTED_TURF)
		return
	var/turf/T = get_turf(src)
	if(T && (isturf(loc) || isturf(src)) && user.TurfAdjacent(T))
		if(user.client)
			user.client.list_turf_from_alt_click(T, src)
		else
			user.listed_turf = T

/// Use this instead of [/mob/proc/AltClickOn] where you only want turf content listing without additional atom alt-click interaction
/atom/proc/AltClickNoInteract(mob/user, atom/A)
	var/turf/T = get_turf(A)
	if(T && user.TurfAdjacent(T))
		if(user.client)
			user.client.list_turf_from_alt_click(T, A)
		else
			user.listed_turf = T

/mob/proc/TurfAdjacent(turf/T)
	return T.Adjacent(src)

/*
	Control+Shift click
	Unused except for AI
*/
/mob/proc/CtrlShiftClickOn(atom/A)
	. = SEND_SIGNAL(src, COMSIG_MOB_CTRLSHIFTCLICKON, A)
	if(. & COMSIG_MOB_CANCEL_CLICKON)
		return
	A.CtrlShiftClick(src)

/mob/proc/ShiftMiddleClickOn(atom/A, params)
	pointed(A, params)
	return

/atom/proc/CtrlShiftClick(mob/user)
	SEND_SIGNAL(src, COMSIG_CLICK_CTRL_SHIFT, user)
	return

/*
	Misc helpers

	Laser Eyes: as the name implies, handles this since nothing else does currently
	face_atom: turns the mob towards what you clicked on
*/
/mob/proc/LaserEyes(atom/A, params)
	return

/mob/living/LaserEyes(atom/A, params)
	// Лазерные глаза имеют фиксированную скорострельность: модификаторы скорости атаки
	// (берсеркер, стимуляторы, action_cooldown_adjust и т.п.) на них не действуют.
	if(!CheckActionCooldown(CLICK_CD_RANGE, ignore_mod = TRUE))
		return
	DelayNextAction(ignore_mod = TRUE)

	var/obj/item/projectile/beam/laser/mutation/LE = new /obj/item/projectile/beam/laser/mutation(loc)
	playsound(usr.loc, 'sound/weapons/taser2.ogg', 75, 1)

	LE.firer = src
	LE.def_zone = get_organ_target()
	LE.preparePixelProjectile(A, src, params)
	LE.fire()
	return TRUE

// Simple helper to face what you clicked on, in case it should be needed in more than one place
/mob/proc/face_atom(atom/A, ismousemovement = FALSE)
	if( buckled || stat != CONSCIOUS || !loc || !A || !A.x || !A.y )
		return
	var/atom/L = loc
	if(L.flags_1 & BLOCK_FACE_ATOM_1)
		return
	var/turf/T = get_turf(src)
	var/dx = A.x - T.x
	var/dy = A.y - T.y
	if(!dx && !dy) // Wall items are graphically shifted but on the floor
		if(A.pixel_y > 16)
			setDir(NORTH, ismousemovement)
		else if(A.pixel_y < -16)
			setDir(SOUTH, ismousemovement)
		else if(A.pixel_x > 16)
			setDir(EAST, ismousemovement)
		else if(A.pixel_x < -16)
			setDir(WEST, ismousemovement)
		return

	if(abs(dx) < abs(dy))
		if(dy > 0)
			setDir(NORTH, ismousemovement)
		else
			setDir(SOUTH, ismousemovement)
	else
		if(dx > 0)
			setDir(EAST, ismousemovement)
		else
			setDir(WEST, ismousemovement)

//debug
/atom/movable/screen/proc/scale_to(x1,y1)
	if(!y1)
		y1 = x1
	var/matrix/M = new
	M.Scale(x1,y1)
	transform = M

/atom/movable/screen/click_catcher
	icon = 'icons/mob/screen_gen.dmi'
	icon_state = "catcher"
	plane = CLICKCATCHER_PLANE
	mouse_opacity = MOUSE_OPACITY_OPAQUE
	screen_loc = "CENTER"

#define MAX_SAFE_BYOND_ICON_SCALE_TILES (MAX_SAFE_BYOND_ICON_SCALE_PX / world.icon_size)
#define MAX_SAFE_BYOND_ICON_SCALE_PX (33 * 32) //Not using world.icon_size on purpose.

/atom/movable/screen/click_catcher/proc/UpdateGreed(view_size_x = 15, view_size_y = 15, special_hud = FALSE)
	var/icon/newicon = icon('icons/mob/screen_gen.dmi', "catcher")
	var/ox = min(MAX_SAFE_BYOND_ICON_SCALE_TILES, view_size_x)
	var/oy = min(MAX_SAFE_BYOND_ICON_SCALE_TILES, view_size_y)
	var/px = view_size_x * world.icon_size
	var/py = view_size_y * world.icon_size
	var/sx = min(MAX_SAFE_BYOND_ICON_SCALE_PX, px)
	var/sy = min(MAX_SAFE_BYOND_ICON_SCALE_PX, py)
	newicon.Scale(sx, sy)
	icon = newicon
	if(special_hud)
		if(special_hud == 2)
			screen_loc = "bottom:LEFT,CENTER"
		else
			screen_loc = "hud:LEFT,CENTER"
	else
		screen_loc = "CENTER-[(ox-1)*0.5],CENTER-[(oy-1)*0.5]"
	var/matrix/M = new
	M.Scale(px/sx, py/sy)
	transform = M

/atom/movable/screen/click_catcher/Initialize(mapload)
	. = ..()
	RegisterSignal(SSmapping, COMSIG_PLANE_OFFSET_INCREASE, PROC_REF(offset_increased))
	offset_increased(SSmapping, 0, SSmapping.max_plane_offset)

// Draw to the lowest plane level offered
/atom/movable/screen/click_catcher/proc/offset_increased(datum/source, old_offset, new_offset)
	SIGNAL_HANDLER
	SET_PLANE_W_SCALAR(src, initial(plane), new_offset)

/atom/movable/screen/click_catcher/Click(location, control, params)
	var/list/modifiers = params2list(params)
	if(LAZYACCESS(modifiers, MIDDLE_CLICK) && iscarbon(usr))
		var/mob/living/carbon/C = usr
		C.swap_hand()
	else
		var/turf/click_turf = parse_caught_click_modifiers(modifiers, get_turf(usr.client ? usr.client.eye : usr), usr.client)
		if (click_turf)
			modifiers["catcher"] = TRUE
			click_turf.Click(click_turf, control, list2params(modifiers))
	. = 1

/* MouseWheelOn */

// На один источник приходится один обработчик; повторная регистрация заменяет его.
// Колбек получает (mob/user, atom/target, delta_x, delta_y, list/modifiers); TRUE останавливает цепочку.
/mob/proc/register_mousewheel_handler(datum/source, proctype, priority = MOUSEWHEEL_PRIORITY_DEFAULT)
	if(QDELETED(src) || QDELETED(source))
		return
	unregister_mousewheel_handler(source)
	var/datum/callback/mousewheel/handler = new(source, proctype, src)
	// Копируем только при изменении: текущий обход сохраняет свой список без Copy() на каждом событии.
	var/list/updated_handlers = mousewheel_handlers ? mousewheel_handlers.Copy() : list()
	updated_handlers[handler] = priority
	sortTim(updated_handlers, GLOBAL_PROC_REF(cmp_numeric_dsc), associative = TRUE)
	mousewheel_handlers = updated_handlers
	return handler

/mob/proc/unregister_mousewheel_handler(datum/source)
	for(var/datum/callback/mousewheel/handler as anything in mousewheel_handlers)
		if(handler.object == source)
			qdel(handler)
			return

/mob/proc/MouseWheelOn(atom/A, delta_x, delta_y, params)
	var/list/handlers = mousewheel_handlers
	if((!delta_x && !delta_y) || !length(handlers))
		return FALSE
	var/list/modifiers = params2list(params)
	for(var/datum/callback/mousewheel/handler as anything in handlers)
		if(QDELETED(handler) || QDELETED(handler.object))
			continue
		if(handler.Invoke(src, A, delta_x, delta_y, modifiers))
			return TRUE
	return FALSE

// Постоянный колбек сам снимает регистрацию при удалении источника или явном qdel.
/datum/callback/mousewheel
	var/mob/receiver

/datum/callback/mousewheel/New(datum/source, proctype, mob/receiver)
	..(source, proctype)
	src.receiver = receiver
	// Обработчик использует текущего игрока, а не usr, который выполнил регистрацию.
	user = null
	RegisterSignal(source, COMSIG_PARENT_QDELETING, PROC_REF(on_source_deleted))

/datum/callback/mousewheel/Destroy()
	if(receiver?.mousewheel_handlers && (src in receiver.mousewheel_handlers))
		var/list/updated_handlers = receiver.mousewheel_handlers.Copy()
		updated_handlers -= src
		receiver.mousewheel_handlers = length(updated_handlers) ? updated_handlers : null
	receiver = null
	UnregisterSignal(object, COMSIG_PARENT_QDELETING)
	return ..()

/datum/callback/mousewheel/proc/on_source_deleted(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/mob/proc/check_click_intercept(params,A)
	//Client level intercept
	if(client && client.click_intercept)
		if(call(client.click_intercept, "InterceptClickOn")(src, params, A))
			return TRUE

	//Mob level intercept
	if(click_intercept)
		if(call(click_intercept, "InterceptClickOn")(src, params, A))
			return TRUE

	return FALSE
