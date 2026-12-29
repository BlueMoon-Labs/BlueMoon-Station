GLOBAL_DATUM_INIT(fire_overlay, /mutable_appearance, mutable_appearance('icons/effects/fire.dmi', "fire"))
GLOBAL_DATUM_INIT(welding_sparks, /mutable_appearance, mutable_appearance('icons/effects/welding_effect.dmi', "welding_sparks", GASFIRE_LAYER, BYOND_LIGHTING_PLANE))

GLOBAL_VAR_INIT(rpg_loot_items, FALSE)
// if true, everyone item when created will have its name changed to be
// more... RPG-like.

GLOBAL_VAR_INIT(stickpocalypse, FALSE) // if true, all non-embeddable items will be able to harmlessly stick to people when thrown
GLOBAL_VAR_INIT(embedpocalypse, FALSE) // if true, all items will be able to embed in people, takes precedence over stickpocalypse

#define REACTION_ITEM_TAKE 1
#define REACTION_ITEM_TAKEOFF 2
#define REACTION_GUN_FIRE 3

/obj/item
	name = "item"
	icon = 'icons/obj/items_and_weapons.dmi'
	blocks_emissive = EMISSIVE_BLOCK_GENERIC
	blocks_exit_checks = FALSE // no item type overrides CheckExit() or Uncross()

	attack_hand_speed = 0
	attack_hand_is_action = FALSE
	attack_hand_unwieldlyness = 0

	//Bluemoon change. Ну чтобы оружие ближнего боя дрожать заставляло.
	var/jitteriness = 0
	var/jitter = 0
	var/dizzy = 0
	var/stuttering = 0
	/// Кэш иконки кровавого пятна: собирается один раз на предмет из его initial(icon_state)
	/// и лежит здесь, чтобы cut_overlay() снимал ровно тот оверлей, который добавили.
	/// Раньше стоял на /atom, то есть в каждом турфе мира, при трёх читателях - и все три тут.
	var/icon/blood_splatter_icon
	///icon state name for inhand overlays
	var/item_state = null
	//Название хвоста-картинки из tail_digi.dmi
	var/tail_state = ""
	///Icon file for left hand inhand overlays
	var/lefthand_file = 'icons/mob/inhands/items_lefthand.dmi'
	///Icon file for right inhand overlays
	var/righthand_file = 'icons/mob/inhands/items_righthand.dmi'
	// Тыльные части спрайтов в руках для направлений, где предмет должен скрываться за телом.
	var/lefthand_behind_file = null
	var/righthand_behind_file = null

	/// Угол иконки для колющих и режущих анимаций атаки, по часовой от спрайта, смотрящего на восток
	var/icon_angle = 0
	/// Файл альтернативной иконки для анимации атаки
	var/attack_icon
	/// Стейт альтернативной иконки для анимации атаки
	var/attack_icon_state

	///Icon file for mob worn overlays.
	///no var for state because it should *always* be the same as icon_state
	var/icon/mob_overlay_icon
	//Forced mob worn layer instead of the standard preferred size.
	var/alternate_worn_layer

	var/icon/anthro_mob_worn_overlay //Version of the above dedicated to muzzles/digitigrade
	var/icon/tail_suit_worn_overlay //Version of the above dedicated to muzzles/digitigrade
	var/icon/taur_mob_worn_overlay // Idem but for taurs. Currently only used by suits.

	var/list/alternate_screams = list() //REEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEE

	//Dimensions of the icon file used when this item is worn, eg: hats.dmi
	//eg: 32x32 sprite, 64x64 sprite, etc.
	//allows inhands/worn sprites to be of any size, but still centered on a mob properly
	var/worn_x_dimension = 32
	var/worn_y_dimension = 32
	//Same as above but for inhands, uses the lefthand_ and righthand_ file vars
	var/inhand_x_dimension = 32
	var/inhand_y_dimension = 32

	max_integrity = 200

	obj_flags = NONE
	///Item flags for the item
	var/item_flags = NONE

	///Sound played when you hit something with the item
	var/hitsound
	///Played when the item is used, for example tools
	var/usesound
	///Used when yate into a mob
	var/mob_throw_hit_sound
	///Sound used when equipping the item into a valid slot
	var/equip_sound
	///Sound uses when picking the item up (into your hands)
	var/pickup_sound
	///Sound uses when dropping the item, or when its thrown.
	var/drop_sound
	///Sound uses when the item lands after being thrown. Overrides drop_sound.
	var/throw_drop_sound
	///Whether or not we use stealthy audio levels for this item's attack sounds
	var/stealthy_audio = FALSE

	/// Weight class for how much storage capacity it uses and how big it physically is meaning storages can't hold it if their maximum weight class isn't as high as it.
	var/w_class = WEIGHT_CLASS_NORMAL
	/// Volume override for the item, otherwise automatically calculated from w_class.
	var/w_volume

	/// The amount of stamina it takes to swing an item in a normal melee attack do not lie to me and say it's for realism because it ain't. If null it will autocalculate from w_class.
	var/total_mass //Total mass in arbitrary pound-like values. If there's no balance reasons for an item to have otherwise, this var should be the item's weight in pounds.
	/// How long, in deciseconds, this staggers for, if null it will autocalculate from w_class and force. Unlike total mass this supports 0 and negatives.
	var/stagger_force

	var/slot_flags = 0		//This is used to determine on which slots an item can fit.
	var/current_equipped_slot
	pass_flags = PASSTABLE
	pressure_resistance = 4
	var/obj/item/master = null

	var/heat_protection = 0 //flags which determine which body parts are protected from heat. Use the HEAD, CHEST, GROIN, etc. flags. See setup.dm
	var/cold_protection = 0 //flags which determine which body parts are protected from cold. Use the HEAD, CHEST, GROIN, etc. flags. See setup.dm
	var/max_heat_protection_temperature //Set this variable to determine up to which temperature (IN KELVIN) the item protects against heat damage. Keep at null to disable protection. Only protects areas set by heat_protection flags
	var/min_cold_protection_temperature //Set this variable to determine down to which temperature (IN KELVIN) the item protects against cold damage. 0 is NOT an acceptable number due to if(varname) tests!! Keep at null to disable protection. Only protects areas set by cold_protection flags

	var/list/actions //list of /datum/action's that this item has.
	var/list/actions_types //list of paths of action datums to give to the item on New().

	//Since any item can now be a piece of clothing, this has to be put here so all items share it.
	var/flags_inv //This flag is used to determine when items in someone's inventory cover others. IE helmets making it so you can't see glasses, etc.

	var/interaction_flags_item = INTERACT_ITEM_ATTACK_HAND_PICKUP
	//Citadel Edit for digitigrade stuff
	var/mutantrace_variation = NONE //Are there special sprites for specific situations? Don't use this unless you need to.

	var/body_parts_covered = 0 //see setup.dm for appropriate bit flags
	var/gas_transfer_coefficient = 1 // for leaking gas from turf to mask and vice-versa (for masks right now, but at some point, i'd like to include space helmets)
	var/permeability_coefficient = 1 // for chemicals/diseases
	var/siemens_coefficient = 1 // for electrical admittance/conductance (electrocution checks and shit)
	var/slowdown = 0 // How much clothing is slowing you down. Negative values speeds you up
	var/armour_penetration = 0 //percentage of armour effectiveness to remove
	var/list/allowed = null //suit storage stuff.
	var/equip_delay_self = 0 //In deciseconds, how long an item takes to equip; counts only for normal clothing slots, not pockets etc.
	var/unequip_delay_self = 0 //In deciseconds, how long an item takes to equip; counts only for normal clothing slots, not pockets etc.
	var/equip_delay_other = 20 //In deciseconds, how long an item takes to put on another person
	var/strip_delay = 40 //In deciseconds, how long an item takes to remove from another person
	var/breakouttime = 0
	var/reskinned = FALSE

	var/list/attack_verb //Used in attackby() to say how something was attacked "[x] has been [z.attack_verb] by [y] with [z]"
	var/list/species_exception = null	// list() of species types, if a species cannot put items in a certain slot, but species type is in list, it will be able to wear that item

	///A weakref to the mob who threw the item
	var/datum/weakref/thrownby = null //I cannot verbally describe how much I hate this var

	mouse_drag_pointer = MOUSE_ACTIVE_POINTER //the icon to indicate this object is being dragged

	var/list/embedding

	var/flags_cover = 0 //for flags such as GLASSESCOVERSEYES
	var/heat = 0
	///All items with sharpness of SHARP_EDGED or higher will automatically get the butchering component.
	var/sharpness = SHARP_NONE
	var/can_dismember = TRUE

	var/tool_behaviour = NONE
	var/toolspeed = 1
	//Special multitools
	var/buffer = null
	var/show_wires = FALSE
	var/datum/integrated_io/selected_io = null  //functional for integrated circuits.
	//Special crowbar
	var/can_force_powered = FALSE

	var/reach = 1 //In tiles, how far this weapon can reach; 1 for adjacent, which is default

	//The list of slots by priority. equip_to_appropriate_slot() uses this list. Doesn't matter if a mob type doesn't have a slot.
	var/list/slot_equipment_priority = null // for default list, see /mob/proc/equip_to_appropriate_slot()

	// Needs to be in /obj/item because corgis can wear a lot of
	// non-clothing items
	var/datum/dog_fashion/dog_fashion = null

	//Tooltip vars
	///string form of an item's force. Edit this var only to set a custom force string
	var/force_string
	var/last_force_string_check = 0

	var/trigger_guard = TRIGGER_GUARD_NONE

	///Used as the dye color source in the washing machine only (at the moment). Can be a hex color or a key corresponding to a registry entry, see washing_machine.dm
	var/dye_color
	///Whether the item is unaffected by standard dying.
	var/undyeable = FALSE
	///What dye registry should be looked at when dying this item; see washing_machine.dm
	var/dying_key

	//Grinder vars
	var/list/grind_results //A reagent list containing the reagents this item produces when ground up in a grinder - this can be an empty list to allow for reagent transferring only
	var/list/juice_results //A reagent list containing blah blah... but when JUICED in a grinder!
	///If TRUE, the mortar and pestle (and the plumbing grinder) grind this item instead of juicing it, even when it has juice_results.
	var/prefer_grind = FALSE

	///Path to an atom this item turns into when fed into a recycler. When set, the item is consumed and the atom is spawned instead of any material sheets.
	var/recycle_result

	/* Our block parry data. Should be set in init, or something if you are using it.
	 * This won't be accessed without ITEM_CAN_BLOCK or ITEM_CAN_PARRY so do not set it unless you have to to save memory.
	 * If you decide it's a good idea to leave this unset while turning the flags on, you will runtime. Enjoy.
	 * If this is set to a path, it'll run get_block_parry_data(path). YOU MUST RUN [get_block_parry_data(this)] INSTEAD OF DIRECTLY ACCESSING!
	 */
	var/datum/block_parry_data/block_parry_data

	///Skills vars
	//list of skill PATHS exercised when using this item. An associated bitfield can be set to indicate additional ways the skill is used by this specific item.
	var/list/datum/skill/used_skills
	var/skill_difficulty = THRESHOLD_UNTRAINED //how difficult it's to use this item in general.
	var/skill_gain = DEF_SKILL_GAIN //base skill value gain from using this item.

	var/canMouseDown = FALSE

	///Used in [atom/proc/attackby] to say how something was attacked `"[x] has been [z.attack_verb] by [y] with [z]"`
	var/list/attack_verb_continuous
	var/list/attack_verb_simple

	/// Used if we want to have a custom verb text for throwing. "John Spaceman flicks the ciggerate" for example.
	var/throw_verb
	/// Whether a successful embed still inflicts the normal damage of the throw.
	var/throw_damage_on_embed = FALSE // Bluemoon ADD

/obj/item/Initialize(mapload)

	if(attack_verb)
		attack_verb = typelist("attack_verb", attack_verb)

	. = ..()
	for(var/path in actions_types)
		new path(src)
	actions_types = null

	if(force_string)
		item_flags |= FORCE_STRING_OVERRIDE

	if(istype(loc, /obj/item/storage))
		item_flags |= IN_STORAGE

	if(istype(loc, /obj/item/robot_module))
		item_flags |= IN_INVENTORY

	if(!hitsound)
		if(damtype == "fire")
			hitsound = 'sound/items/welder.ogg'
		if(damtype == "brute")
			hitsound = "swing_hit"

	if(used_skills)
		for(var/path in used_skills)
			var/datum/skill/S = GLOB.skill_datums[path]
			LAZYADD(used_skills[path], S.skill_traits)

/obj/item/Destroy()
	master = null
	item_flags &= ~DROPDEL	//prevent reqdels
	if(ismob(loc) && !QDELING(loc))
		var/mob/m = loc
		m.temporarilyRemoveItemFromInventory(src, TRUE)
	// QDEL_LIST, а не ручной цикл: /datum/action/Destroy() вычёркивает себя из actions, и
	// обход живого списка пропускал каждое второе действие. Плюс сам список обязан
	// обнулиться - иначе предмет держит ссылки на уже удалённые датумы действий.
	QDEL_LIST(actions)
	actions = null
	return ..()

/obj/item/ComponentInitialize()
	. = ..()

	// this proc says it's for initializing components, but we're initializing elements too because it's you and me against the world >:)
	if(!LAZYLEN(embedding))
		if(GLOB.embedpocalypse)
			embedding = EMBED_POINTY
			name = "pointy [name]"
		else if(GLOB.stickpocalypse)
			embedding = EMBED_HARMLESS
			name = "sticky [name]"

	updateEmbedding()

	if(GLOB.rpg_loot_items && !(item_flags & ABSTRACT))
		AddComponent(/datum/component/fantasy)

	if(sharpness && force > 5) //give sharp objects butchering functionality, for consistency
		AddComponent(/datum/component/butchering, 80 * toolspeed)

/obj/item/proc/check_allowed_items(atom/target, not_inside, target_self)
	if(((src in target) && !target_self) || (!isturf(target.loc) && !isturf(target) && not_inside))
		return FALSE
	else
		return TRUE

/obj/item/blob_act(obj/structure/blob/B)
	if(B && B.loc == loc)
		qdel(src)

//user: The mob that is suiciding
//damagetype: The type of damage the item will inflict on the user
//BRUTELOSS = 1
//FIRELOSS = 2
//TOXLOSS = 4
//OXYLOSS = 8
//Output a creative message and then return the damagetype done
/obj/item/proc/suicide_act(mob/user)
	return

/obj/item/verb/move_to_top()
	set name = "Move To Top"
	set category = "Object"
	set src in oview(1)

	var/mob/living/L = usr
	if(!istype(L) || !isturf(loc) || !CHECK_MOBILITY(L, MOBILITY_USE))
		return

	var/turf/T = loc
	loc = null
	loc = T

/obj/item/wave_ex_act(power, datum/wave_explosion/explosion, dir)
	. = ..()
	if(QDELETED(src))
		return
	if(!anchored)
		var/throw_dist = round(rand(3, max(3, 2.5 * sqrt(power))), 1)
		throw_speed = EXPLOSION_THROW_SPEED
		var/turf/target = get_ranged_target_turf(src, dir, throw_dist)
		throw_at(target, throw_dist, EXPLOSION_THROW_SPEED)

/obj/item/examine(mob/user) //This might be spammy. Remove?
	. = ..()
	var/is_plural = (gender == PLURAL)
	var/resistance_text
	if(resistance_flags)
		if(resistance_flags & INDESTRUCTIBLE)
			resistance_text = "Выгляд[is_plural ? "я" : "и"]т особенно прочным[is_plural ? "и" : ""]. Скорее всего, выдерж[is_plural ? "а" : "и"]т что угодно."
		else
			var/list/resistance_list = list()
			if(resistance_flags & LAVA_PROOF)
				resistance_list += "лаве"
			if(resistance_flags & (ACID_PROOF | UNACIDABLE))
				resistance_list += "кислоте"
			if(resistance_flags & FIRE_PROOF)
				resistance_list += "огню"
			if(resistance_flags & FREEZE_PROOF)
				resistance_list += "экстремальному холоду"

			if(length(resistance_list))
				resistance_text += "Устойчиво к [english_list(resistance_list)]."
	. += "[is_plural ? "Это вещи" : "Это предмет"] [weight_class_to_text(w_class)] размера\
	[resistance_text ? ", [is_plural ? "устойчивые" : "устойчивый"] к повреждениям [span_tooltip_fast(resistance_text)]" : ""]."

	if(item_flags & (ITEM_CAN_BLOCK | ITEM_CAN_PARRY))
		var/datum/block_parry_data/data = return_block_parry_datum(block_parry_data)
		. += "[src] имеет потеницал к блокированию и/или паррированию. <a href='?src=[REF(data)];name=[strip_html(name)];block=[item_flags & ITEM_CAN_BLOCK];parry=[item_flags & ITEM_CAN_PARRY];render=1'>\[Show Stats\]</a>"

	// BLUEMOON ADD START - выбор вещей из лодаута как family heirloom
	if(item_flags & FAMILY_HEIRLOOM)
		var/my_heirloom = FALSE
		if(istype(user, /mob/living))
			var/mob/living/examiner = user
			for(var/datum/quirk/Q in examiner.roundstart_quirks)
				if(istype(Q, /datum/quirk/family_heirloom))
					var/datum/quirk/family_heirloom/heirloom_quirk = Q
					if(src == heirloom_quirk.heirloom)
						my_heirloom = TRUE // МОЯ ПРЕЛЕСТЬ!
		if(my_heirloom)
			. += "<span class='boldnotice'>[src] - моя реликвия! Нужно её беречь!</span>"
		else
			. += "<span class='notice'>[src] выглядит очень ухоженно. Видимо, этот предмет кому-то ценен...</span>"
	// BLUEMOON ADD END

	if(!HAS_TRAIT(user, TRAIT_RESEARCH_SCANNER))
		return

	// Research prospects, including boostable nodes and point values.
	// Deliver to a console to know whether the boosts have already been used.
	var/list/research_msg = list("<font color='purple'>Перспективы исследований:</font> ")
	var/sep = ""
	var/list/boostable_nodes = techweb_item_boost_check(src)
	if (boostable_nodes)
		for(var/id in boostable_nodes)
			var/datum/techweb_node/node = SSresearch.techweb_node_by_id(id)
			if(!node)
				continue
			research_msg += sep
			research_msg += node.display_name
			sep = ", "
	var/list/points = techweb_item_point_check(src)
	if (length(points))
		sep = ", "
		research_msg += techweb_point_display_generic(points)

	if (!sep) // nothing was shown
		research_msg += "отсутствуют"

	// Extractable materials. Only shows the names, not the amounts.
	research_msg += ".<br><font color='purple'>Материалы для разбора:</font> "
	if (length(custom_materials))
		sep = ""
		for(var/mat in custom_materials)
			research_msg += sep
			research_msg += CallMaterialName_RuNominative(mat)
			sep = ", "
	else
		research_msg += "отсутствуют"
	research_msg += "."
	. += research_msg.Join()

/obj/item/interact(mob/user)
	add_fingerprint(user)
	ui_interact(user)

/obj/item/ui_act(action, params)
	add_fingerprint(usr)
	return ..()

/obj/item/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	. = ..()
	if(.)
		return
	if(!user)
		return
	if(ismob(user) && user.GetComponent(/datum/component/virtual_entity) && is_protected_bitrunning_objective(src, user))
		return
	if(anchored)
		return
	if(loc == user && current_equipped_slot && current_equipped_slot != ITEM_SLOT_HANDS)
		if(current_equipped_slot in user.check_obscured_slots())
			to_chat(user, "<span class='warning'>Вы не можете снять вещь, пока носите что-то поверх неё!</span>")
			return FALSE

	. = TRUE

	if(resistance_flags & ON_FIRE)
		var/mob/living/carbon/C = user
		var/can_handle_hot = FALSE
		if(!istype(C))
			can_handle_hot = TRUE
		else if(C.gloves && (C.gloves.max_heat_protection_temperature > 360))
			can_handle_hot = TRUE
		else if(HAS_TRAIT(C, TRAIT_RESISTHEAT) || HAS_TRAIT(C, TRAIT_RESISTHEATHANDS))
			can_handle_hot = TRUE

		if(can_handle_hot)
			extinguish()
			to_chat(user, "<span class='notice'>You put out the fire on [src].</span>")
		else
			to_chat(user, "<span class='warning'>You burn your hand on [src]!</span>")
			var/obj/item/bodypart/affecting = C.get_bodypart("[(user.active_hand_index % 2 == 0) ? "r" : "l" ]_arm")
			if(affecting && affecting.receive_damage( 0, 5 ))		// 5 burn damage
				C.update_damage_overlays()
			return

	if(!(interaction_flags_item & INTERACT_ITEM_ATTACK_HAND_PICKUP))		//See if we're supposed to auto pickup.
		return

	//Heavy gravity makes picking up things very slow.
	var/grav = user.has_gravity()
	if(grav > STANDARD_GRAVITY)
		var/grav_power = min(3,grav - STANDARD_GRAVITY)
		to_chat(user,"<span class='notice'>Вы начали поднимать [src]...</span>")
		if(!do_mob(user,src,30*grav_power))
			return


	//If the item is in a storage item, take it out
	SEND_SIGNAL(loc, COMSIG_TRY_STORAGE_TAKE, src, user.loc, TRUE)
	if(QDELETED(src)) //moving it out of the storage to the floor destroyed it.
		return

	if(throwing)
		throwing.finalize(FALSE)
	if(loc == user)
		if(!allow_attack_hand_drop(user) || !user.temporarilyRemoveItemFromInventory(I = src))
			return

	. = FALSE
	pickup(user)
	add_fingerprint(user)
	if(!user.put_in_active_hand(src, FALSE, FALSE))
		user.dropItemToGround(src)
		return TRUE

/obj/item/proc/allow_attack_hand_drop(mob/user)
	return TRUE

/obj/item/attack_paw(mob/user)
	if(!user)
		return
	if(ismob(user) && user.GetComponent(/datum/component/virtual_entity) && is_protected_bitrunning_objective(src, user))
		return
	if(anchored)
		return
	if(loc == user && current_equipped_slot && current_equipped_slot != ITEM_SLOT_HANDS)
		if(current_equipped_slot in user.check_obscured_slots())
			to_chat(user, "<span class='warning'>Вы не можете снять вещь, пока носите что-то поверх неё!</span>")
			return FALSE


	SEND_SIGNAL(loc, COMSIG_TRY_STORAGE_TAKE, src, user.loc, TRUE)

	if(throwing)
		throwing.finalize(FALSE)
	if(loc == user)
		if(!allow_attack_hand_drop(user) || !user.temporarilyRemoveItemFromInventory(I = src))
			return

	pickup(user)
	add_fingerprint(user)
	if(!user.put_in_active_hand(src, FALSE, FALSE))
		user.dropItemToGround(src)

/obj/item/attack_alien(mob/user)
	var/mob/living/carbon/alien/A = user

	if(!A.has_fine_manipulation)
		if(src in A.contents) // To stop Aliens having items stuck in their pockets
			A.dropItemToGround(src)
		to_chat(user, "<span class='warning'>Your claws aren't capable of such fine manipulation!</span>")
		return
	attack_paw(A)

/obj/item/attack_ai(mob/user)
	if(istype(src.loc, /obj/item/robot_module))
		//If the item is part of a cyborg module, equip it
		if(!iscyborg(user))
			return
		var/mob/living/silicon/robot/R = user
		if(!R.low_power_mode) //can't equip modules with an empty cell.
			R.activate_module(src)
			R.hud_used.update_robot_modules_display()

/obj/item/proc/GetDeconstructableContents()
	return GetAllContents() - src

// afterattack() and attack() prototypes moved to _onclick/item_attack.dm for consistency

/obj/item/proc/talk_into(mob/M, input, channel, spans, datum/language/language)
	return ITALICS | REDUCE_RANGE

/// Called when a mob drops an item.
/obj/item/proc/dropped(mob/user, silent = FALSE)
	SHOULD_CALL_PARENT(TRUE)
	if(SSreplay?.recording && user && (item_flags & IN_INVENTORY))
		SSreplay.event(user, "Drop", "Убрано из экипировки: [name]", src)
	for(var/X in actions)
		var/datum/action/A = X
		A.Remove(user)
	if(item_flags & DROPDEL)
		qdel(src)
	item_flags &= ~(IN_INVENTORY)
	item_flags &= ~(IN_STORAGE)
	if(SSreplay?.recording)
		SSreplay.capture(src, defer_sprite = TRUE)
	SEND_SIGNAL(src, COMSIG_ITEM_DROPPED,user)
	if(!silent)
		playsound(src, drop_sound, DROP_SOUND_VOLUME, ignore_walls = FALSE)
	user?.update_equipment_speed_mods()

	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(istype(H.wear_suit, /obj/item/clothing/suit))
			var/obj/item/clothing/suit/V = H.wear_suit
			V.attack_reaction(H, REACTION_ITEM_TAKEOFF)

// called just as an item is picked up (loc is not yet changed)
/obj/item/proc/pickup(mob/user)
	SHOULD_CALL_PARENT(TRUE)
	SEND_SIGNAL(src, COMSIG_ITEM_PICKUP, user)
	item_flags |= IN_INVENTORY
	if(item_flags & (ITEM_CAN_BLOCK | ITEM_CAN_PARRY) && user.client && !(type in user.client.block_parry_hinted))
		var/list/dat = list("<span class='boldnotice'>You have picked up an item that can be used to block and/or parry:</span>")
		// cit change - parry/block feedback
		var/datum/block_parry_data/data = return_block_parry_datum(block_parry_data)
		if(item_flags & ITEM_CAN_BLOCK)
			dat += "[src] can be used to block damage using directional block. Press your active block keybind to use it."
			if(data.block_automatic_enabled)
				dat += "[src] is also capable of automatically blocking damage, if you are facing the right direction (usually towards your attacker)!"
		if(item_flags & ITEM_CAN_PARRY)
			dat += "[src] can be used to parry damage using active parry. Pressed your active parry keybind to initiate a timed parry sequence."
			if(data?.parry_automatic_enabled)
				dat += "[src] is also capable of automatically parrying an incoming attack, if your mouse is over your attacker at the time if you being hit in a direct, melee attack."
		dat += "Examine [src] to get a full readout of its block/parry stats."
		to_chat(user, dat.Join("<br>"))
		user.client.block_parry_hinted |= type

	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(istype(H.wear_suit, /obj/item/clothing/suit))
			var/obj/item/clothing/suit/V = H.wear_suit
			V.attack_reaction(H, REACTION_ITEM_TAKE)

// called when "found" in pockets and storage items. Returns 1 if the search should end.
/obj/item/proc/on_found(mob/finder)
	return

/obj/item/MouseDrop(atom/over, src_location, over_location, src_control, over_control, params) //Copypaste of /atom/MouseDrop() since this requires code in a very specific spot
	if(!usr || !over)
		return
	if(SEND_SIGNAL(src, COMSIG_MOUSEDROP_ONTO, over, usr) & COMPONENT_NO_MOUSEDROP)	//Whatever is receiving will verify themselves for adjacency.
		return
	if(over == src)
		return usr.client.Click(src, src_location, src_control, params)
	//The direct-access check is what requires the copypaste. If it were after the adjacency check, then it'd be impossible
	//to use items in your inventory, among other things. If it were before the above checks, then trying to click on items
	//would act a little funky and signal overrides wouldn't work.
	if(SEND_SIGNAL(usr, COMSIG_COMBAT_MODE_CHECK, COMBAT_MODE_ACTIVE) && ((usr.CanReach(src) || usr.in_direct_access(src)) && (usr.CanReach(over) || usr.in_direct_access(over))))
		if(!usr.get_active_held_item())
			usr.UnarmedAttack(src, TRUE)
			if(usr.get_active_held_item() == src)
				melee_attack_chain(usr, over)
			usr.FlushCurrentAction()
			return TRUE //returning TRUE as a "is this overridden?" flag
	if(isrevenant(usr))
		if(RevenantThrow(over, usr, src))
			return
	// BlueMoon Edit Start: Qareens are supposed to have this too, apparently - Flauros
	if(isqareen(usr))
		if(QareenThrow(over, usr, src))
			return
	// BlueMoon Edit End

	if(!Adjacent(usr) || !over.Adjacent(usr))
		return // should stop you from dragging through windows

	over.MouseDrop_T(src,usr)
	return

/**
 * Called after an item is placed in an equipment slot.
 *
 * Note that hands count as slots.
 *
 * Arguments:
 * * user is mob that equipped it
 * * slot uses the slot_X defines found in setup.dm for items that can be placed in multiple slots
 * * Initial is used to indicate whether or not this is the initial equipment (job datums etc) or just a player doing it
 */
/obj/item/proc/equipped(mob/user, slot, initial = FALSE)
	SHOULD_CALL_PARENT(TRUE)
	var/signal_flags = SEND_SIGNAL(src, COMSIG_ITEM_EQUIPPED, user, slot)
	SEND_SIGNAL(user, COMSIG_MOB_EQUIPPED_ITEM, src, slot)
	current_equipped_slot = slot
	if(!(signal_flags & COMPONENT_NO_GRANT_ACTIONS))
		for(var/X in actions)
			var/datum/action/A = X
			if(item_action_slot_check(slot, user, A)) //some items only give their actions buttons when in a specific slot.
				A.Grant(user)
	item_flags |= IN_INVENTORY
	if(SSreplay?.recording)
		SSreplay.capture(src, defer_sprite = TRUE)
		if(user && !initial)
			SSreplay.event(user, "Equip", slot == ITEM_SLOT_HANDS ? "В руках: [name]" : "Экипировано: [name]", src)
		else
			SSreplay.mark(user)
	if((item_flags & IN_STORAGE)) // Left storage item but somehow has the bitfield active still.
		item_flags &= ~(IN_STORAGE)
	if(!initial)
		if(equip_sound && (slot_flags & slot))
			playsound(src, equip_sound, EQUIP_SOUND_VOLUME, TRUE, ignore_walls = FALSE)
		else if(slot & ITEM_SLOT_HANDS)
			playsound(src, pickup_sound, PICKUP_SOUND_VOLUME, ignore_walls = FALSE)
	user.update_equipment_speed_mods()


//Overlays for the worn overlay so you can overlay while you overlay
//eg: ammo counters, primed grenade flashing, etc.
//"icon_file" is used automatically for inhands etc. to make sure it gets the right inhand file
/obj/item/proc/worn_overlays(isinhands = FALSE, icon_file, used_state, style_flags = NONE)
	. = list()
	SEND_SIGNAL(src, COMSIG_ITEM_WORN_OVERLAYS, isinhands, icon_file, used_state, style_flags, .)

/obj/item/proc/get_s_store_overlay_layer(mob/living/carbon/human/wearer)
	return SUIT_STORE_LAYER

/obj/item/proc/s_store_overlay_layer_follows_dir()
	return FALSE

//sometimes we only want to grant the item's action if it's equipped in a specific slot.
/obj/item/proc/item_action_slot_check(slot, mob/user, datum/action/A)
	if(slot == ITEM_SLOT_BACKPACK || slot == ITEM_SLOT_LEGCUFFED) //these aren't true slots, so avoid granting actions there
		return FALSE
	return TRUE

//the mob M is attempting to equip this item into the slot passed through as 'slot'. return TRUE if it can do this and 0 if it can't.
//if this is being done by a mob other than M, it will include the mob equipper, who is trying to equip the item to mob M. equipper will be null otherwise.
//If you are making custom procs but would like to retain partial or complete functionality of this one, include a 'return ..()' to where you want this to happen.
//Set disable_warning to TRUE if you wish it to not give you outputs.
/obj/item/proc/mob_can_equip(mob/living/M, mob/living/equipper, slot, disable_warning = FALSE, bypass_equip_delay_self = FALSE, clothing_check = FALSE, list/return_warning)
	if(!M)
		return FALSE

	return M.can_equip(src, slot, disable_warning, bypass_equip_delay_self, clothing_check, return_warning)

/obj/item/verb/verb_pickup()
	set src in oview(1)
	set category = "Object"
	set name = "Pick up"

	if(iscyborg(usr))
		var/obj/item/gripper/gripper = usr.get_active_held_item(TRUE)
		if(istype(gripper) && !gripper.wrapped)
			usr.ClickOn(src)
		return

	if(usr.get_active_held_item() == null) // Let me know if this has any problems -Yota
		usr.ClickOn(src)

//This proc is executed when someone clicks the on-screen UI button.
//The default action is attack_self().
//Checks before we get to here are: mob is alive, mob is not restrained, stunned, asleep, resting, laying, item is on the mob.
/obj/item/proc/ui_action_click(mob/user, actiontype)
	attack_self(user)

/obj/item/proc/eyestab(mob/living/carbon/M, mob/living/carbon/user)
	if(HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, "<span class='warning'>You don't want to harm [M]!</span>")
		return
	if(HAS_TRAIT(user, TRAIT_CLUMSY) && prob(50))
		M = user
	var/is_human_victim = 0
	var/obj/item/bodypart/affecting = M.get_bodypart(BODY_ZONE_HEAD)
	if(ishuman(M))
		if(!affecting) //no head!
			return
		is_human_victim = 1
		var/mob/living/carbon/human/H = M
		if((H.head && H.head.flags_cover & HEADCOVERSEYES) || \
			(H.wear_mask && H.wear_mask.flags_cover & MASKCOVERSEYES) || \
			(H.glasses && H.glasses.flags_cover & GLASSESCOVERSEYES))
			// you can't stab someone in the eyes wearing a mask!
			to_chat(user, "<span class='danger'>You're going to need to remove that mask/helmet/glasses first!</span>")
			return

	if(ismonkey(M))
		var/mob/living/carbon/monkey/Mo = M
		if(Mo.wear_mask && Mo.wear_mask.flags_cover & MASKCOVERSEYES)
			// you can't stab someone in the eyes wearing a mask!
			to_chat(user, "<span class='danger'>You're going to need to remove that mask/helmet/glasses first!</span>")
			return

	if(isalien(M))//Aliens don't have eyes./N     slimes also don't have eyes!
		to_chat(user, "<span class='warning'>You cannot locate any eyes on this creature!</span>")
		return

	if(isbrain(M))
		to_chat(user, "<span class='danger'>You cannot locate any organic eyes on this brain!</span>")
		return

	if(IS_STAMCRIT(user) || !user.UseStaminaBuffer(STAMINA_COST_ITEM_EYESTAB, warn = TRUE))//CIT CHANGE - makes eyestabbing impossible if you're in stamina softcrit
		to_chat(user, "<span class='danger'>You're too exhausted for that.</span>")//CIT CHANGE - ditto
		return //CIT CHANGE - ditto

	src.add_fingerprint(user)

	playsound(loc, src.hitsound, 30, 1, -1)

	user.do_attack_animation(M)

	if(M != user)
		M.visible_message("<span class='danger'>[user] has stabbed [M] in the eye with [src]!</span>", \
							"<span class='userdanger'>[user] stabs you in the eye with [src]!</span>")
	else
		user.visible_message( \
			"<span class='danger'>[user] has stabbed себя in the eyes with [src]!</span>", \
			"<span class='userdanger'>You stab yourself in the eyes with [src]!</span>" \
		)
	if(is_human_victim)
		var/mob/living/carbon/human/U = M
		U.apply_damage(7, BRUTE, affecting)

	else
		M.take_bodypart_damage(7)

	SEND_SIGNAL(M, COMSIG_ADD_MOOD_EVENT, "eye_stab", /datum/mood_event/eye_stab)

	log_combat(user, M, "attacked", "[src.name]", "(INTENT: [uppertext(user.a_intent)])")
	SEND_SIGNAL(src, COMSIG_ITEM_MELEE_IMPACT, M, user)

	var/obj/item/organ/eyes/eyes = M.getorganslot(ORGAN_SLOT_EYES)
	if (!eyes)
		return
	M.adjust_blurriness(3)
	eyes.applyOrganDamage(rand(2,4))
	if(eyes.damage >= 10)
		M.adjust_blurriness(15)
		if(M.stat != DEAD)
			to_chat(M, "<span class='danger'>Your eyes start to bleed profusely!</span>")
		if(!(HAS_TRAIT(M, TRAIT_BLIND) || HAS_TRAIT(M, TRAIT_NEARSIGHT)))
			to_chat(M, "<span class='danger'>You become nearsighted!</span>")
		M.become_nearsighted(EYE_DAMAGE)
		if(prob(50))
			if(M.stat != DEAD)
				if(M.drop_all_held_items())
					to_chat(M, "<span class='danger'>You drop what you're holding and clutch at your eyes!</span>")
			M.adjust_blurriness(10)
			M.Unconscious(20)
			M.DefaultCombatKnockdown(40)
		if (prob(eyes.damage - 10 + 1))
			M.become_blind(EYE_DAMAGE)
			to_chat(M, "<span class='danger'>You go blind!</span>")
		// Bleeding eye puncture wound + overlay (r_eye / l_eye)
		if(affecting && is_human_victim && prob(eyes.damage - 10 + 1))
			var/picked_right = prob(50)
			to_chat(M, "<span class='userdanger'>Вы чувствуете жгучую боль в [picked_right ? "правом" : "левом"] глазу!</span>")
			var/datum/wound/pierce/severe/eye/eye_puncture = new
			eye_puncture.apply_wound(affecting, right_side = picked_right)
/obj/item/clean_blood()
	. = ..()
	// Quick fix for shoes being clean but the blood splatter was still on them, I suspect it is blood_dna on shoes were setting to null before the if (maybe it is a racing condition)
	if(. || blood_splatter_icon)
		cut_overlay(blood_splatter_icon)
		blood_splatter_icon = null

/obj/item/clothing/gloves/clean_blood()
	. = ..()
	if(.)
		transfer_blood = 0

/obj/item/singularity_pull(S, current_size)
	..()
	if(current_size >= STAGE_FOUR)
		throw_at(S,14,3, spin=0)
	else
		return

/obj/item/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	if(hit_atom && !QDELETED(hit_atom))
		if(SEND_SIGNAL(src, COMSIG_MOVABLE_IMPACT, hit_atom, throwingdatum) & COMPONENT_MOVABLE_IMPACT_NEVERMIND)
			return
		if(get_temperature() && isliving(hit_atom))
			var/mob/living/L = hit_atom
			L.IgniteMob()
		var/itempush = 1
		if(w_class < 4)
			itempush = 0 //too light to push anything
		if(isliving(hit_atom)) //Living mobs handle hit sounds differently.
			var/volume = get_volume_by_throwforce_and_or_w_class()
			if (throwforce > 0 || HAS_TRAIT(src, TRAIT_CUSTOM_TAP_SOUND))
				if (mob_throw_hit_sound)
					SSthrowing.playsound_capped(hit_atom, mob_throw_hit_sound, volume, TRUE, -1)
				else if(hitsound)
					SSthrowing.playsound_capped(hit_atom, hitsound, volume, TRUE, -1)
				else
					SSthrowing.playsound_capped(hit_atom, 'sound/weapons/genhit.ogg',volume, TRUE, -1)
			else
				SSthrowing.playsound_capped(hit_atom, 'sound/weapons/throwtap.ogg', 1, volume, -1)

		else if (throw_drop_sound || drop_sound)
			SSthrowing.playsound_capped(src, throw_drop_sound || drop_sound, YEET_SOUND_VOLUME, ignore_walls = FALSE)
		return hit_atom.hitby(src, 0, itempush, throwingdatum=throwingdatum)

/obj/item/throw_at(atom/target, range, speed, mob/thrower, spin=1, diagonals_first = 0, datum/callback/callback, force, messy_throw = TRUE, quickstart = TRUE)
	thrownby = WEAKREF(thrower)
	callback = CALLBACK(src, PROC_REF(after_throw), callback, (spin && messy_throw)) //replace their callback with our own
	. = ..(target, range, speed, thrower, spin, diagonals_first, callback, force)

/obj/item/proc/after_throw(datum/callback/callback, messy_throw)
	if (callback) //call the original callback
		. = callback.Invoke()
	throw_speed = initial(throw_speed) //explosions change this.
	item_flags &= ~IN_INVENTORY
	if(messy_throw)
		var/matrix/M = matrix(transform)
		M.Turn(rand(-170, 170))
		transform = M
		pixel_x = rand(-8, 8)
		pixel_y = rand(-8, 8)

/obj/item/proc/randomize_pixel_position(atom/movable/dropped_by)
	if(item_flags & NO_PIXEL_RANDOM_DROP)
		return
	pixel_x = clamp((base_pixel_x + dropped_by?.pixel_x + rand(-6, 6)), -16, 16)
	pixel_y = clamp((base_pixel_y + dropped_by?.pixel_y + rand(-6, 6)), -16, 16)

/obj/item/proc/remove_item_from_storage(atom/newLoc) //please use this if you're going to snowflake an item out of a obj/item/storage
	if(!newLoc)
		return FALSE
	if(SEND_SIGNAL(loc, COMSIG_CONTAINS_STORAGE))
		return SEND_SIGNAL(loc, COMSIG_TRY_STORAGE_TAKE, src, newLoc, TRUE)
	return FALSE

/obj/item/proc/get_belt_overlay() //Returns the icon used for overlaying the object on a belt
	return mutable_appearance('icons/obj/clothing/belt_overlays.dmi', icon_state)

/obj/item/proc/get_worn_belt_overlay(icon_file)
	return

/obj/item/proc/update_slot_icon()
	if(!ismob(loc))
		return
	var/mob/owner = loc
	var/flags = slot_flags
	if(flags & ITEM_SLOT_OCLOTHING)
		owner.update_inv_wear_suit()
	if(flags & ITEM_SLOT_ICLOTHING)
		owner.update_inv_w_uniform()
	//skyrat edit
	if(flags & ITEM_SLOT_UNDERWEAR)
		owner.update_inv_w_underwear()
	if(flags & ITEM_SLOT_SOCKS)
		owner.update_inv_w_socks()
	if(flags & ITEM_SLOT_SHIRT)
		owner.update_inv_w_shirt()
	if(flags & ITEM_SLOT_TOP)
		owner.update_inv_w_top()
	if(flags & ITEM_SLOT_EARS)
		owner.update_inv_ears_extra()
	if(flags & ITEM_SLOT_WRISTS)
		owner.update_inv_wrists()
	//
	if(flags & ITEM_SLOT_GLOVES)
		owner.update_inv_gloves()
	if(flags & ITEM_SLOT_EYES)
		owner.update_inv_glasses()
	if(flags & ITEM_SLOT_EARS)
		owner.update_inv_ears()
	if(flags & ITEM_SLOT_MASK)
		owner.update_inv_wear_mask()
	if(flags & ITEM_SLOT_HEAD)
		owner.update_inv_head()
	if(flags & ITEM_SLOT_FEET)
		owner.update_inv_shoes()
	if(flags & ITEM_SLOT_ID)
		owner.update_inv_wear_id()
	if(flags & ITEM_SLOT_BELT)
		owner.update_inv_belt()
	if(flags & ITEM_SLOT_BACK)
		owner.update_inv_back()
	if(flags & ITEM_SLOT_NECK)
		owner.update_inv_neck()

/obj/item/proc/get_temperature()
	return heat

/obj/item/proc/get_sharpness()
	return sharpness

/obj/item/proc/animate_attack(atom/movable/attacker, atom/attacked_atom, animation_type)
	var/list/image_override = list()
	var/list/animation_override = list()
	var/used_icon_angle = icon_angle
	var/list/angle_override = list()
	SEND_SIGNAL(src, COMSIG_ITEM_ATTACK_ANIMATION, attacker, attacked_atom, animation_type, image_override, animation_override, angle_override)
	var/image/attack_image = null
	if(!length(image_override))
		attack_image = isnull(attack_icon) ? image(icon = src) : image(icon = attack_icon, icon_state = attack_icon_state)
	else
		attack_image = image_override[1]

	if(length(animation_override))
		animation_type = animation_override[1]
	else if(!animation_type)
		switch(get_sharpness())
			if(SHARP_EDGED)
				animation_type = ATTACK_ANIMATION_SLASH
			if(SHARP_POINTY)
				animation_type = ATTACK_ANIMATION_PIERCE
			else
				animation_type = ATTACK_ANIMATION_BLUNT

	if(length(angle_override))
		used_icon_angle = angle_override[1]

	attack_image.plane = attacked_atom.plane + 1
	attack_image.pixel_w = attacker.base_pixel_x - attacked_atom.base_pixel_x
	attack_image.pixel_z = attacker.base_pixel_y - attacked_atom.base_pixel_y
	attack_image.transform *= 0.5
	attack_image.appearance_flags = APPEARANCE_UI

	var/atom/movable/flick_visual/attack = attacked_atom.flick_overlay_view(attack_image, 1 SECONDS)
	var/matrix/copy_transform = new(attacker.transform)
	var/x_sign = 0
	var/y_sign = 0
	var/direction = get_dir(attacker, attacked_atom)
	if(direction & NORTH)
		y_sign = -1
	else if(direction & SOUTH)
		y_sign = 1

	if(direction & EAST)
		x_sign = -1
	else if(direction & WEST)
		x_sign = 1

	if(!direction)
		y_sign = 1
		x_sign = 0.25 * (prob(50) ? 1 : -1)
		direction = SOUTH

	switch(animation_type)
		if(ATTACK_ANIMATION_BLUNT)
			attack.pixel_x = 14 * x_sign
			attack.pixel_y = 12 * y_sign
			if(SSreplay?.recording)
				SSreplay.record_effect(attacked_atom, attack_image, animation_type, list(attack.pixel_x, attack.pixel_y, 4 * x_sign, 3 * y_sign))
			animate(attack, alpha = 175, transform = copy_transform.Scale(0.75), pixel_x = 4 * x_sign, pixel_y = 3 * y_sign, time = 0.2 SECONDS)
			animate(time = 0.1 SECONDS)
			animate(alpha = 0, time = 0.1 SECONDS, easing = CIRCULAR_EASING|EASE_OUT)

		if(ATTACK_ANIMATION_PIERCE)
			var/attack_angle = dir2angle(direction) + rand(-7, 7)
			var/anim_angle = attack_angle - 90 - used_icon_angle
			var/angle_mult = 1
			if(x_sign && y_sign)
				angle_mult = 1.4
			attack.pixel_x = 22 * x_sign * angle_mult
			attack.pixel_y = 18 * y_sign * angle_mult
			attack.transform = attack.transform.Turn(anim_angle)
			copy_transform = copy_transform.Turn(anim_angle)
			if(SSreplay?.recording)
				SSreplay.record_effect(attacked_atom, attack_image, animation_type, list(attack.pixel_x, attack.pixel_y, \
					(22 * x_sign - 12 * sin(attack_angle)) * angle_mult, (18 * y_sign - 8 * cos(attack_angle)) * angle_mult, \
					(22 * x_sign + 26 * sin(attack_angle)) * angle_mult, (18 * y_sign + 22 * cos(attack_angle)) * angle_mult, \
					3 * (x_sign + sin(attack_angle)), 2 * (y_sign + cos(attack_angle)), anim_angle))
			animate(
				attack,
				pixel_x = (22 * x_sign - 12 * sin(attack_angle)) * angle_mult,
				pixel_y = (18 * y_sign - 8 * cos(attack_angle)) * angle_mult,
				time = 0.1 SECONDS,
				easing = CUBIC_EASING|EASE_IN,
			)
			animate(
				attack,
				alpha = 175,
				transform = copy_transform.Scale(0.75),
				pixel_x = (22 * x_sign + 26 * sin(attack_angle)) * angle_mult,
				pixel_y = (18 * y_sign + 22 * cos(attack_angle)) * angle_mult,
				time = 0.3 SECONDS,
				easing = CUBIC_EASING|EASE_OUT,
			)
			animate(
				alpha = 0,
				pixel_x = -3 * -(x_sign + sin(attack_angle)),
				pixel_y = -2 * -(y_sign + cos(attack_angle)),
				time = 0.1 SECONDS,
				easing = CIRCULAR_EASING|EASE_OUT
			)

		if(ATTACK_ANIMATION_SLASH)
			attack.pixel_x = 18 * x_sign
			attack.pixel_y = 14 * y_sign
			var/x_rot_sign = 0
			var/y_rot_sign = 0
			var/attack_dir = (prob(50) ? 1 : -1)
			var/anim_angle = dir2angle(direction) - 90 - used_icon_angle

			if(x_sign)
				y_rot_sign = attack_dir
			if(y_sign)
				x_rot_sign = attack_dir

			if(x_sign > 0 || y_sign < 0)
				attack_dir *= -1

			var/anim_dir = attack_dir
			if(x_sign && y_sign)
				if(attack_dir < 0)
					x_rot_sign = -x_sign * 1.4
					y_rot_sign = 0
				else
					x_rot_sign = 0
					y_rot_sign = -y_sign * 1.4

				if((x_sign < 0 && y_sign > 0) || (x_sign > 0 && y_sign < 0))
					anim_dir *= -1

			attack.pixel_x += 10 * x_rot_sign
			attack.pixel_y += 8 * y_rot_sign
			attack.transform = attack.transform.Turn(anim_angle - 45 * anim_dir)
			copy_transform = copy_transform.Scale(0.75)
			animate(attack, alpha = 175, time = 0.3 SECONDS, flags = ANIMATION_PARALLEL)
			animate(time = 0.1 SECONDS)
			animate(alpha = 0, time = 0.1 SECONDS, easing = CIRCULAR_EASING|EASE_OUT)

			animate(attack, transform = copy_transform.Turn(anim_angle + 45 * anim_dir), time = 0.3 SECONDS, flags = ANIMATION_PARALLEL)

			var/x_return = 10 * -x_rot_sign
			var/y_return = 8 * -y_rot_sign

			if(!x_rot_sign)
				x_return = 18 * x_sign
			if(!y_rot_sign)
				y_return = 14 * y_sign

			var/angle_mult = 1
			if(x_sign && y_sign)
				angle_mult = 1.4
				if(attack_dir > 0)
					x_return = 8 * x_sign
					y_return = 14 * y_sign
				else
					x_return = 18 * x_sign
					y_return = 6 * y_sign

			if(SSreplay?.recording)
				SSreplay.record_effect(attacked_atom, attack_image, animation_type, list(attack.pixel_x, attack.pixel_y, \
					4 * x_sign * angle_mult, 3 * y_sign * angle_mult, x_return, y_return, anim_angle - 45 * anim_dir, anim_angle + 45 * anim_dir))
			animate(attack, pixel_x = 4 * x_sign * angle_mult, time = 0.2 SECONDS, easing = CIRCULAR_EASING | EASE_IN, flags = ANIMATION_PARALLEL)
			animate(pixel_x = x_return, time = 0.2 SECONDS, easing = CIRCULAR_EASING | EASE_OUT)

			animate(attack, pixel_y = 3 * y_sign * angle_mult, time = 0.2 SECONDS, easing = CIRCULAR_EASING | EASE_IN, flags = ANIMATION_PARALLEL)
			animate(pixel_y = y_return, time = 0.2 SECONDS, easing = CIRCULAR_EASING | EASE_OUT)

/obj/item/proc/can_dismember()
	return can_dismember

/obj/item/proc/get_dismember_sound()
	if(damtype == BURN)
		. = 'sound/weapons/sear.ogg'
	else
		. = pick('sound/misc/desceration-01.ogg', 'sound/misc/desceration-02.ogg', 'sound/misc/desceration-03.ogg')

/obj/item/proc/open_flame(flame_heat=700)
	var/turf/location = loc
	if(ismob(location))
		var/mob/M = location
		var/success = FALSE
		if(src == M.get_item_by_slot(ITEM_SLOT_MASK))
			success = TRUE
		if(success)
			location = get_turf(M)
	if(isturf(location))
		location.hotspot_expose(flame_heat, 1)

/obj/item/proc/ignition_effect(atom/A, mob/user)
	if(get_temperature())
		. = "<span class='notice'>[user] lights [A] with [src].</span>"
	else
		. = ""

/obj/item/hitby(atom/movable/AM, skipcatch, hitpush, blocked, datum/thrownthing/throwingdatum)
	return SEND_SIGNAL(src, COMSIG_ATOM_HITBY, AM, skipcatch, hitpush, blocked, throwingdatum)

/obj/item/attack_hulk(mob/living/carbon/human/user)
	return FALSE

/obj/item/attack_animal(mob/living/simple_animal/M)
	if (obj_flags & CAN_BE_HIT)
		return ..()
	return FALSE

/obj/item/burn()
	if(!QDELETED(src))
		var/turf/T = get_turf(src)
		var/ash_type = /obj/effect/decal/cleanable/ash
		if(w_class == WEIGHT_CLASS_HUGE || w_class == WEIGHT_CLASS_GIGANTIC)
			ash_type = /obj/effect/decal/cleanable/ash/large
		var/obj/effect/decal/cleanable/ash/A = new ash_type(T)
		A.desc += "\nLooks like this used to be \an [name] some time ago."
		..()

/obj/item/acid_melt()
	if(!QDELETED(src))
		var/turf/T = get_turf(src)
		var/obj/effect/decal/cleanable/molten_object/MO = new(T)
		MO.pixel_x = rand(-16,16)
		MO.pixel_y = rand(-16,16)
		MO.desc = "Looks like this was \an [src] some time ago."
		..()

/obj/item/proc/microwave_act(obj/machinery/microwave/microwave_source, mob/microwaver, randomize_pixel_offset)
	SHOULD_CALL_PARENT(TRUE)

	return SEND_SIGNAL(src, COMSIG_ITEM_MICROWAVE_ACT, microwave_source, microwaver, randomize_pixel_offset)

/obj/item/proc/on_mob_death(mob/living/L, gibbed)

/obj/item/proc/grind_requirements(obj/machinery/reagentgrinder/R, silent = FALSE) //Used to check for extra requirements for grinding an object
	return TRUE

 //Called BEFORE the object is ground up - use this to change grind results based on conditions
 //Use "return -1" to prevent the grinding from occurring
/obj/item/proc/on_grind()
	SHOULD_CALL_PARENT(TRUE)

	return SEND_SIGNAL(src, COMSIG_ITEM_ON_GRIND)

/obj/item/proc/on_juice()
	SHOULD_CALL_PARENT(TRUE)

	return SEND_SIGNAL(src, COMSIG_ITEM_ON_JUICE)

/obj/item/proc/set_force_string()
	switch(force)
		if(0 to 4)
			force_string = "very low"
		if(4 to 7)
			force_string = "low"
		if(7 to 10)
			force_string = "medium"
		if(10 to 11)
			force_string = "high"
		if(11 to 20) //12 is the force of a toolbox
			force_string = "robust"
		if(20 to 25)
			force_string = "very robust"
		else
			force_string = "exceptionally robust"
	last_force_string_check = force

/obj/item/proc/openTip(location, control, params, user)
	if(last_force_string_check != force && !(item_flags & FORCE_STRING_OVERRIDE))
		set_force_string()
	if(!(item_flags & FORCE_STRING_OVERRIDE))
		openToolTip(user,src,params,title = name,content = "[desc]<br>[force ? "<b>Force:</b> [force_string]" : ""]",theme = "")
	else
		openToolTip(user,src,params,title = name,content = "[desc]<br><b>Force:</b> [force_string]",theme = "")

/obj/item/MouseEntered(location, control, params)
	. = ..()
	SEND_SIGNAL(src, COMSIG_ITEM_MOUSE_ENTER, location, control, params)
	if(get(src, /mob) == usr && !QDELETED(src))
		var/mob/living/L = usr
		var/in_open_storage = usr.active_storage?.parent == src.loc // tooltip browser panel overlaps storage items and intercepts mouse events, causing a flicker loop
		if(usr.client.prefs.enable_tips && !in_open_storage)
			var/timedelay = usr.client.prefs.tip_delay/100
			usr.client.tip_timer = addtimer(CALLBACK(src, PROC_REF(openTip), location, control, params, usr), timedelay, TIMER_STOPPABLE)//timer takes delay in deciseconds, but the pref is in milliseconds. dividing by 100 converts it.
		if(usr.client.prefs.outline_enabled)
			if(istype(L) && L.incapacitated())
				apply_outline(COLOR_RED_GRAY) //if they're dead or handcuffed, let's show the outline as red to indicate that they can't interact with that right now
			else
				apply_outline(usr.client.prefs.outline_color) //if the player's alive and well we send the command with no color set, so it uses the theme's color

/obj/item/MouseDrop(atom/over, src_location, over_location, src_control, over_control, params)
	. = ..()
	remove_filter(HOVER_OUTLINE_FILTER) //get rid of the hover effect in case the mouse exit isn't called if someone drags and drops an item and somthing goes wrong

/obj/item/MouseExited(location, control, params)
	SEND_SIGNAL(src, COMSIG_ITEM_MOUSE_EXIT, location, control, params)
	deltimer(usr.client.tip_timer) //delete any in-progress timer if the mouse is moved off the item before it finishes
	closeToolTip(usr)
	remove_filter(HOVER_OUTLINE_FILTER)

/obj/item/proc/apply_outline(outline_color = null)
	if(get(src, /mob) != usr || QDELETED(src) || isobserver(usr)) //cancel if the item isn't in an inventory, is being deleted, or if the person hovering is a ghost (so that people spectating you don't randomly make your items glow)
		return
	var/theme = lowertext(usr.client.prefs.UI_style)
	if(!outline_color) //if we weren't provided with a color, take the theme's color
		switch(theme) //yeah it kinda has to be this way
			if("midnight")
				outline_color = COLOR_THEME_MIDNIGHT
			if("plasmafire")
				outline_color = COLOR_THEME_PLASMAFIRE
			if("retro")
				outline_color = COLOR_THEME_RETRO //just as garish as the rest of this theme
			if("slimecore")
				outline_color = COLOR_THEME_SLIMECORE
			if("operative")
				outline_color = COLOR_THEME_OPERATIVE
			if("clockwork")
				outline_color = COLOR_THEME_CLOCKWORK //if you want free gbp go fix the fact that clockwork's tooltip css is glass'
			if("glass")
				outline_color = COLOR_THEME_GLASS
			if("trasen-knox")
				outline_color = COLOR_THEME_TRASENKNOX
			if("detective")
				outline_color = COLOR_THEME_DETECTIVE
			if("liteweb")
				outline_color = COLOR_THEME_LITEWEB
			if("corru")
				outline_color = COLOR_THEME_CORRU
			else //this should never happen, hopefully
				outline_color = COLOR_WHITE
	if(color)
		outline_color = COLOR_WHITE //if the item is recolored then the outline will be too, let's make the outline white so it becomes the same color instead of some ugly mix of the theme and the tint

	add_filter(HOVER_OUTLINE_FILTER, 1, list("type" = "outline", "size" = 1, "color" = outline_color))

// Called when a mob tries to use the item as a tool.
// Handles most checks.
/obj/item/proc/use_tool(atom/target, mob/living/user, delay, amount=0, volume=0, datum/callback/extra_checks, skill_gain_mult = STD_USE_TOOL_MULT)
	// No delay means there is no start message, and no reason to call tool_start_check before use_tool.
	// Run the start check here so we wouldn't have to call it manually.
	if(!delay && !tool_start_check(user, amount))
		return

	delay *= toolspeed

	// Play tool sound at the beginning of tool usage.
	play_tool_sound(target, volume)

	if(delay)
		if(user.mind && used_skills)
			delay = user.mind.item_action_skills_mod(src, delay, skill_difficulty, SKILL_USE_TOOL, null, FALSE)

		// Create a callback with checks that would be called every tick by do_after.
		var/datum/callback/tool_check = CALLBACK(src, PROC_REF(tool_check_callback), user, amount, extra_checks)

		if(ismob(target))
			if(!do_mob(user, target, delay, extra_checks=tool_check))
				return

		else
			if(!do_after(user, delay, target=target, extra_checks=tool_check))
				return
	else
		// Invoke the extra checks once, just in case.
		if(extra_checks && !extra_checks.Invoke())
			return

	// Use tool's fuel, stack sheets or charges if amount is set.
	if(amount && !use(amount))
		return

	// Play tool sound at the end of tool usage,
	// but only if the delay between the beginning and the end is not too small
	if(delay >= MIN_TOOL_SOUND_DELAY)
		play_tool_sound(target, volume)


	if(user.mind && used_skills && skill_gain_mult)
		var/gain = skill_gain + delay/SKILL_GAIN_DELAY_DIVISOR
		for(var/skill in used_skills)
			if(!(SKILL_TRAINING_TOOL in used_skills[skill]))
				continue
			var/datum/skill/S = GLOB.skill_datums[skill]
			user.mind.auto_gain_experience(skill, gain*skill_gain_mult*S.item_skill_gain_multi)

	return TRUE

// Called before use_tool if there is a delay, or by use_tool if there isn't.
// Only ever used by welding tools and stacks, so it's not added on any other use_tool checks.
/obj/item/proc/tool_start_check(mob/living/user, amount=0)
	return tool_use_check(user, amount)

// A check called by tool_start_check once, and by use_tool on every tick of delay.
/obj/item/proc/tool_use_check(mob/living/user, amount)
	return !amount

// Generic use proc. Depending on the item, it uses up fuel, charges, sheets, etc.
// Returns TRUE on success, FALSE on failure.
/obj/item/proc/use(used)
	return !used

// Plays item's usesound, if any.
/obj/item/proc/play_tool_sound(atom/target, volume=50)
	if(target && usesound && volume)
		var/played_sound = usesound

		if(islist(usesound))
			played_sound = pick(usesound)

		playsound(target, played_sound, volume, 1)

// Used in a callback that is passed by use_tool into do_after call. Do not override, do not call manually.
/obj/item/proc/tool_check_callback(mob/living/user, amount, datum/callback/extra_checks)
	return tool_use_check(user, amount) && (!extra_checks || extra_checks.Invoke())

// Returns a numeric value for sorting items used as parts in machines, so they can be replaced by the rped
/obj/item/proc/get_part_rating()
	return FALSE

//Can this item be given to people?
/obj/item/proc/can_give()
	return TRUE

/obj/item/doMove(atom/destination)
	if (ismob(loc))
		var/mob/M = loc
		var/hand_index = M.get_held_index_of_item(src)
		if(hand_index)
			M.held_items[hand_index] = null
			M.update_inv_hands()
			M.remove_from_hud_screens(src)
			layer = initial(layer)
			RESET_PLANE_EXPLICIT(src, destination)
			appearance_flags &= ~NO_CLIENT_COLOR
			dropped(M)
	return ..()

/obj/item/throw_at(atom/target, range, speed, mob/thrower, spin=TRUE, diagonals_first = FALSE, var/datum/callback/callback, quickstart = TRUE)
	if (HAS_TRAIT(src, TRAIT_NODROP))
		return
	return ..()

/// Get an item's volume that it uses when being stored.
/obj/item/proc/get_w_volume()
	// if w_volume is 0 you fucked up anyways lol
	return w_volume || AUTO_SCALE_VOLUME(w_class)

/obj/item/proc/embedded(atom/embedded_target)
	return

/obj/item/proc/unembedded()
	if(item_flags & DROPDEL)
		QDEL_NULL(src)
		return TRUE

/**
  * Sets our slowdown and updates equipment slowdown of any mob we're equipped on.
  */
/obj/item/proc/set_slowdown(new_slowdown)
	slowdown = new_slowdown
	if((item_flags & IN_INVENTORY))
		var/mob/living/L = loc
		if(istype(L))
			L.update_equipment_speed_mods()

/obj/item/vv_edit_var(var_name, var_value)
	. = ..()
	if(var_name == NAMEOF(src, slowdown))
		set_slowdown(var_value)			//don't care if it's a duplicate edit as slowdown'll be set, do it anyways to force normal behavior.

/obj/item/proc/canStrip(mob/stripper, mob/owner)
	SHOULD_BE_PURE(TRUE)
	return !HAS_TRAIT(src, TRAIT_NODROP) && !(item_flags & ABSTRACT)

/obj/item/proc/doStrip(mob/stripper, mob/owner)
	if(owner.dropItemToGround(src))
		if(stripper.can_hold_items())
			stripper.put_in_hands(src)
		return TRUE
	else
		return FALSE

/**
 * Does the current embedding var meet the criteria for being harmless? Namely, does it explicitly define the pain multiplier and jostle pain mult to be 0? If so, return true.
 *
 */
/obj/item/proc/isEmbedHarmless()
	if(embedding)
		return !isnull(embedding["pain_mult"]) && !isnull(embedding["jostle_pain_mult"]) && embedding["pain_mult"] == 0 && embedding["jostle_pain_mult"] == 0

///In case we want to do something special (like self delete) upon failing to embed in something, return true
/obj/item/proc/failedEmbed()
	if(item_flags & DROPDEL)
		QDEL_NULL(src)
		return TRUE

///Called by the carbon throw_item() proc. Returns null if the item negates the throw, or a reference to the thing to suffer the throw else.
/obj/item/proc/on_thrown(mob/living/carbon/user, atom/target)
	if((item_flags & ABSTRACT) || HAS_TRAIT(src, TRAIT_NODROP))
		return
	user.dropItemToGround(src, silent = TRUE)
	if(throwforce && HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, span_notice("Ты осторожно кладёшь [src] под себя."))
		return
	return src

/obj/item/proc/do_drop_animation(atom/moving_from)
	if(!istype(loc, /turf))
		return

	if(!istype(moving_from))
		return

	var/turf/current_turf = get_turf(src)
	var/direction = get_dir(moving_from, current_turf)
	var/from_x = moving_from.base_pixel_x
	var/from_y = moving_from.base_pixel_y

	if(direction & NORTH)
		from_y -= 32
	else if(direction & SOUTH)
		from_y += 32
	if(direction & EAST)
		from_x -= 32
	else if(direction & WEST)
		from_x += 32
	if(!direction)
		from_y += 10
		from_x += 6 * (prob(50) ? 1 : -1) //6 to the right or left, helps break up the straight upward move

	//We're moving from these coords to our current ones
	var/old_x = pixel_x
	var/old_y = pixel_y
	var/old_alpha = alpha
	var/matrix/old_transform = transform
	var/matrix/animation_matrix = new(old_transform)
	animation_matrix.Turn(pick(-30, 30))
	animation_matrix.Scale(0.7) // Shrink to start, end up normal sized

	pixel_x = from_x
	pixel_y = from_y
	alpha = 0
	transform = animation_matrix

	animate(src, alpha = old_alpha, pixel_x = old_x, pixel_y = old_y, transform = old_transform, time = 3, easing = CUBIC_EASING)


/**



  * tryEmbed() is for when you want to try embedding something without dealing with the damage + hit messages of calling hitby() on the item while targetting the target.



  *



  * Really, this is used mostly with projectiles with shrapnel payloads, from [/datum/element/embed/proc/checkEmbedProjectile], and called on said shrapnel. Mostly acts as an intermediate between different embed elements.



  *



  * Arguments:



  * * target- Either a body part, a carbon, or a closed turf. What are we hitting?



  * * forced- Do we want this to go through 100%?



  */



/obj/item/proc/tryEmbed(atom/target, forced=FALSE, silent=FALSE)



	if(!isbodypart(target) && !iscarbon(target) && !isclosedturf(target))



		return



	if(!forced && !LAZYLEN(embedding))



		return







	if(SEND_SIGNAL(src, COMSIG_EMBED_TRY_FORCE, target, forced, silent))



		return TRUE



	failedEmbed()







///For when you want to disable an item's embedding capabilities (like transforming weapons and such), this proc will detach any active embed elements from it.



/obj/item/proc/disableEmbedding()



	SEND_SIGNAL(src, COMSIG_ITEM_DISABLE_EMBED)



	return







///For when you want to add/update the embedding on an item. Uses the vars in [/obj/item/embedding], and defaults to config values for values that aren't set. Will automatically detach previous embed elements on this item.



/obj/item/proc/updateEmbedding()
	if(!LAZYLEN(embedding))
		return

	AddElement(/datum/element/embed,\
		embed_chance = (!isnull(embedding["embed_chance"]) ? embedding["embed_chance"] : EMBED_CHANCE),\
		fall_chance = (!isnull(embedding["fall_chance"]) ? embedding["fall_chance"] : EMBEDDED_ITEM_FALLOUT),\
		pain_chance = (!isnull(embedding["pain_chance"]) ? embedding["pain_chance"] : EMBEDDED_PAIN_CHANCE),\
		pain_mult = (!isnull(embedding["pain_mult"]) ? embedding["pain_mult"] : EMBEDDED_PAIN_MULTIPLIER),\
		remove_pain_mult = (!isnull(embedding["remove_pain_mult"]) ? embedding["remove_pain_mult"] : EMBEDDED_UNSAFE_REMOVAL_PAIN_MULTIPLIER),\
		rip_time = (!isnull(embedding["rip_time"]) ? embedding["rip_time"] : EMBEDDED_UNSAFE_REMOVAL_TIME),\
		ignore_throwspeed_threshold = (!isnull(embedding["ignore_throwspeed_threshold"]) ? embedding["ignore_throwspeed_threshold"] : FALSE),\
		impact_pain_mult = (!isnull(embedding["impact_pain_mult"]) ? embedding["impact_pain_mult"] : EMBEDDED_IMPACT_PAIN_MULTIPLIER),\
		jostle_chance = (!isnull(embedding["jostle_chance"]) ? embedding["jostle_chance"] : EMBEDDED_JOSTLE_CHANCE),\
		jostle_pain_mult = (!isnull(embedding["jostle_pain_mult"]) ? embedding["jostle_pain_mult"] : EMBEDDED_JOSTLE_PAIN_MULTIPLIER),\
		pain_stam_pct = (!isnull(embedding["pain_stam_pct"]) ? embedding["pain_stam_pct"] : EMBEDDED_PAIN_STAM_PCT),\
		embed_chance_turf_mod = (!isnull(embedding["embed_chance_turf_mod"]) ? embedding["embed_chance_turf_mod"] : EMBED_CHANCE_TURF_MOD))
	return TRUE


/**
 * * An interrupt for offering an item to other people, called mainly from [/mob/living/carbon/proc/give], in case you want to run your own offer behavior instead.
 *
 * * Return TRUE if you want to interrupt the offer.
 *
 * * Arguments:
 * * offerer - the person offering the item
 */
/obj/item/proc/on_offered(mob/living/carbon/offerer)
	if(SEND_SIGNAL(src, COMSIG_ITEM_OFFERING, offerer) & COMPONENT_OFFER_INTERRUPT)
		return TRUE

/**
 * * An interrupt for someone trying to accept an offered item, called mainly from [/mob/living/carbon/proc/take], in case you want to run your own take behavior instead.
 *
 * * Return TRUE if you want to interrupt the taking.
 *
 * * Arguments:
 * * offerer - the person offering the item
 * * taker - the person trying to accept the offer
 */
/obj/item/proc/on_offer_taken(mob/living/carbon/offerer, mob/living/carbon/taker)
	if(SEND_SIGNAL(src, COMSIG_ITEM_OFFER_TAKEN, offerer, taker) & COMPONENT_OFFER_INTERRUPT)
		return TRUE

/**
 * Updates all action buttons associated with this item
 *
 * Arguments:
 * * status_only - Update only current availability status of the buttons to show if they are ready or not to use
 * * force - Force buttons update even if the given button icon state has not changed
 */
/obj/item/proc/update_action_buttons(status_only = FALSE, force = FALSE)
	for(var/datum/action/current_action as anything in actions)
		current_action.UpdateButtons(status_only, force)

/// Special stuff you want to do when an outfit equips this item.
/obj/item/proc/on_outfit_equip(mob/living/carbon/human/outfit_wearer, visuals_only, item_slot)
	return

/obj/item/ammo_box/magazine/m9mm
	parent_type = /obj/item/ammo_box/magazine/uzim9mm

/obj/item/boulder
	parent_type = /obj/item/stack/ore/iron
	name = "boulder"
	icon = 'icons/obj/mining.dmi'
	icon_state = "boulder_large"
	item_state = "boulder_large"

/obj/item/clothing/gloves/latex
	parent_type = /obj/item/clothing/gloves/color/latex

/obj/item/food/cake/birthday
	parent_type = /obj/item/reagent_containers/food/snacks/store/cake/birthday

/obj/item/food/grown/banana/bunch
	parent_type = /obj/item/reagent_containers/food/snacks/grown/banana

/obj/item/food/grown/watermelon
	parent_type = /obj/item/reagent_containers/food/snacks/grown/watermelon

/obj/item/food/pizza/margherita
	parent_type = /obj/item/reagent_containers/food/snacks/pizza/margherita

/obj/item/gun/ballistic/rifle/boltaction
	parent_type = /obj/item/gun/ballistic/shotgun/boltaction

MAPPING_DIRECTIONAL_HELPERS(/obj/item/radio/intercom, 27)
MAPPING_DIRECTIONAL_HELPERS(/obj/item/radio/intercom/command, 27)

/obj/item/reagent_containers/cup/glass/coffee
	parent_type = /obj/item/reagent_containers/food/drinks/coffee

/obj/item/reagent_containers/cup/glass/drinkingglass/filled/pina_colada
	parent_type = /obj/item/reagent_containers/food/drinks/drinkingglass/filled
	name = "pina colada"
	list_reagents = list(/datum/reagent/consumable/ethanol/pina_colada = 50)

/obj/item/secateurs
	parent_type = /obj/item/cultivator

/obj/item/stack/cannonball/four

/obj/item/stack/package_wrap
	parent_type = /obj/item/stack/wrapping_paper

/obj/item/stack/sheet/iron
	parent_type = /obj/item/stack/sheet/metal

/obj/item/stack/sheet/iron/fifty
	parent_type = /obj/item/stack/sheet/metal/fifty

/obj/item/storage/backpack/duffelbag/syndie/c4

/obj/item/storage/belt/security/full

/obj/item/storage/belt/security/webbing

/obj/item/tank/internals/plasma/full

/obj/item/toy/plush/moth

/obj/item/clothing/neck/beads

/obj/structure/closet/secure_closet/bar/lavaland_bartender_clothes/PopulateContents()
	new /obj/item/clothing/neck/beads(src)
	new /obj/item/clothing/glasses/sunglasses/reagent(src)
	new /obj/item/clothing/suit/toggle/jacket/hawaiian(src)
	new /obj/item/clothing/shoes/sandal(src)
