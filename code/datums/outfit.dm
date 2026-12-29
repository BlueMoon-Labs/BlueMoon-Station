/**
 * # Outfit datums
 *
 * This is a clean system of applying outfits to mobs, if you need to equip someone in a uniform
 * this is the way to do it cleanly and properly.
 *
 * You can also specify an outfit datum on a job to have it auto equipped to the mob on join
 *
 * /mob/living/carbon/human/proc/equipOutfit(outfit) is the mob level proc to equip an outfit
 * and you pass it the relevant datum outfit
 *
 * outfits can also be saved as json blobs downloadable by a client and then can be uploaded
 * by that user to recreate the outfit, this is used by admins to allow for custom event outfits
 * that can be restored at a later date
 */
/datum/outfit
	///Name of the outfit (shows up in the equip admin verb)
	var/name = "Naked"

	/// Type path of item to go in the idcard slot
	var/id = null

	/// Type path of item to go in uniform slot
	var/uniform = null

	/// Type path of item to go in suit slot
	var/suit = null

	/**
	  * Type path of item to go in suit storage slot
	  *
	  * (make sure it's valid for that suit)
	  */
	var/suit_store = null

	/// Type path of item to go in back slot
	var/back = null

	/**
	  * list of items that should go in the backpack of the user
	  *
	  * Format of this list should be: list(path=count,otherpath=count)
	  */
	var/list/backpack_contents = null

	/// Type path of item to go in belt slot
	var/belt = null

	/// Type path of item to go in ears slot
	var/ears = null

	/// Type path of item to go in the glasses slot
	var/glasses = null

	/// Type path of item to go in gloves slot
	var/gloves = null

	/// Type path of item to go in head slot
	var/head = null

	/// Type path of item to go in mask slot
	var/mask = null

	/// Type path of item to go in neck slot
	var/neck = null

	/// Type path of item to go in shoes slot
	var/shoes = null

	/// Type path of item for left pocket slot
	var/l_pocket = null

	/// Type path of item for right pocket slot
	var/r_pocket = null

	///Type path of item to go in the right hand
	var/l_hand = null

	//Type path of item to go in left hand
	var/r_hand = null

	/// Any clothing accessory item path or list of types
	var/list/accessory = list()

	/// Internals box. Will be inserted at the start of backpack_contents
	var/box

	var/id_trim

	/**
	  * extra types for chameleon outfit changes, mostly guns
	  *
	  * Format of this list is (typepath, typepath, typepath)
	  *
	  * These are all added and returns in the list for get_chamelon_diguise_info proc
	  */
	var/list/chameleon_extras

	/**
	  * Any implants the mob should start implanted with
	  *
	  * Format of this list is (typepath, typepath, typepath)
	  */
	var/list/implants = null

	var/list/cybernetic_implants = null
	///ID of the slot containing a gas tank
	var/internals_slot = null

	//skyrat edit
	///Slot for underwear like boxers and panties
	var/underwear = null
	///Slot for socks, yes, the thing that usually goes before your shoes
	var/socks = null
	///Slot for shirts
	var/shirt = null
	///Slot for tops and bras
	var/top = null
	///Slot for the opposite ear.
	var/ears_extra = null
	///Slot for the part of your arms that isn't quite hands yet.
	var/wrists = null
	//

	/// Should the toggle helmet proc be called on the helmet during equip
	var/toggle_helmet = TRUE

	// Для ролей с выходом в космос тело запрашивает дополнительное снаряжение.
	var/space_support = FALSE

/**
 * Called at the start of the equip proc
 *
 * Override to change the value of the slots depending on client prefs, species and
 * other such sources of change
 *
 * Extra Arguments
 * * visualsOnly true if this is only for display (in the character setup screen)
 *
 * If visualsOnly is true, you can omit any work that doesn't visually appear on the character sprite
 */
/datum/outfit/proc/pre_equip(mob/living/carbon/human/H, visualsOnly = FALSE, client/preference_source)
	//to be overridden for customization depending on client prefs,species etc
	return

/**
 * Called after the equip proc has finished
 *
 * All items are on the mob at this point, use this proc to toggle internals
 * fiddle with id bindings and accesses etc
 *
 * Extra Arguments
 * * visualsOnly true if this is only for display (in the character setup screen)
 *
 * If visualsOnly is true, you can omit any work that doesn't visually appear on the character sprite
 */
/datum/outfit/proc/post_equip(mob/living/carbon/human/H, visualsOnly = FALSE, client/preference_source)
	//to be overridden for toggling internals, id binding, access etc
	return

/**
 * Equips all defined types and paths to the mob passed in
 *
 * Extra Arguments
 * * visualsOnly true if this is only for display (in the character setup screen)
 *
 * If visualsOnly is true, you can omit any work that doesn't visually appear on the character sprite
 */
/datum/outfit/proc/equip(mob/living/carbon/human/H, visualsOnly = FALSE, client/preference_source)
	var/already_equipping = H.equipping_outfit
	H.equipping_outfit = TRUE
	pre_equip(H, visualsOnly, preference_source)
	if(QDELETED(H))
		return FALSE
	if(QDELETED(src))
		H.equipping_outfit = already_equipping
		return FALSE

	//Start with uniform,suit,backpack for additional slots
	if(uniform)
		H.equip_to_slot_or_del(new uniform(H), ITEM_SLOT_ICLOTHING, TRUE)
	if(suit)
		H.equip_to_slot_or_del(new suit(H), ITEM_SLOT_OCLOTHING, TRUE)
	if(back)
		H.equip_to_slot_or_del(new back(H), ITEM_SLOT_BACK, TRUE)
	if(belt)
		H.equip_to_slot_or_del(new belt(H), ITEM_SLOT_BELT, TRUE)
	if(gloves)
		H.equip_to_slot_or_del(new gloves(H), ITEM_SLOT_GLOVES, TRUE)
	if(shoes)
		H.equip_to_slot_or_del(new shoes(H), ITEM_SLOT_FEET, TRUE)
	if(head)
		H.equip_to_slot_or_del(new head(H), ITEM_SLOT_HEAD, TRUE)
	var/mask_to_equip = survival_item_type(H, SURVIVAL_OUTFIT, /obj/item/clothing/mask, mask)
	if(QDELETED(H))
		return FALSE
	if(mask_to_equip)
		H.equip_to_slot_or_del(new mask_to_equip(H), ITEM_SLOT_MASK, TRUE)
	if(neck)
		H.equip_to_slot_or_del(new neck(H), ITEM_SLOT_NECK, TRUE)
	if(ears)
		H.equip_to_slot_or_del(new ears(H), ITEM_SLOT_EARS_LEFT, TRUE) // Sandstorm edit
	if(glasses)
		H.equip_to_slot_or_del(new glasses(H), ITEM_SLOT_EYES, TRUE)
	if(id)
		H.equip_to_slot_or_del(new id(H), ITEM_SLOT_ID, TRUE)
	if(suit_store)
		H.equip_to_slot_or_del(new suit_store(H), ITEM_SLOT_SUITSTORE, TRUE)
	// Sandstorm edit
	if(ears_extra)
		H.equip_to_slot_or_del(new ears_extra(H), ITEM_SLOT_EARS_RIGHT, TRUE)
	if(underwear)
		H.equip_to_slot_or_del(new underwear(H), ITEM_SLOT_UNDERWEAR, TRUE)
	if(socks)
		H.equip_to_slot_or_del(new socks(H), ITEM_SLOT_SOCKS, TRUE)
	if(shirt)
		var/obj/item/shirt_item = new shirt(H)
		H.equip_to_slot_or_del(shirt_item, (shirt_item.slot_flags & ITEM_SLOT_TOP) ? ITEM_SLOT_TOP : ITEM_SLOT_SHIRT, TRUE)
	if(top)
		H.equip_to_slot_or_del(new top(H), ITEM_SLOT_TOP, TRUE)
	if(wrists)
		H.equip_to_slot_or_del(new wrists(H), ITEM_SLOT_WRISTS, TRUE)
	//

	var/obj/item/issued_left
	if(!l_hand)
		var/tank_type = survival_item_type(H, SURVIVAL_OUTFIT, /obj/item/tank/internals)
		if(QDELETED(H))
			return FALSE
		issued_left = equip_held_item(H, tank_type, BODY_ZONE_L_ARM)

	if(islist(accessory) && accessory.len)
		for(var/accessory_type in accessory)
			var/obj/item/clothing/accessory/A = new accessory_type(H)
			if(!istype(A)) // why??
				H.equip_to_slot_or_del(A, ITEM_SLOT_BACKPACK, TRUE)
				continue

			var/obj/item/clothing/wear = H.get_item_by_slot(A.accessory_slot)
			if(!(wear && wear.attach_accessory(A, H)))
				H.equip_to_slot_or_del(A, ITEM_SLOT_BACKPACK, TRUE)

	if(l_hand)
		issued_left = equip_held_item(H, l_hand, BODY_ZONE_L_ARM)
	var/obj/item/issued_right = equip_held_item(H, r_hand, BODY_ZONE_R_ARM)

	if(!visualsOnly) // Items in pockets or backpack don't show up on mob's icon.
		if(l_pocket)
			H.equip_to_slot_or_del(new l_pocket(H), ITEM_SLOT_LPOCKET, TRUE)
		if(r_pocket)
			H.equip_to_slot_or_del(new r_pocket(H), ITEM_SLOT_RPOCKET, TRUE)

		if(box)
			if(!backpack_contents)
				backpack_contents = list()
			backpack_contents.Insert(1, box)
			backpack_contents[box] = 1

		if(backpack_contents)
			for(var/path in backpack_contents)
				var/number = backpack_contents[path]
				if(!isnum(number))//Default to 1
					number = 1
				for(var/i in 1 to number)
					H.equip_to_slot_or_del(new path(H), ITEM_SLOT_BACKPACK, TRUE)

	if(!H.head && toggle_helmet && istype(H.wear_suit, /obj/item/clothing/suit/space/hardsuit))
		var/obj/item/clothing/suit/space/hardsuit/HS = H.wear_suit
		HS.ToggleHelmet()

	if(space_support)
		var/extra_type = survival_item_type(H, SURVIVAL_SPACE, /obj/item)
		if(extra_type && !QDELETED(H))
			var/side
			if(!r_hand && H.get_empty_held_index_for_side(BODY_ZONE_R_ARM))
				side = BODY_ZONE_R_ARM
			else if(!l_hand && H.get_empty_held_index_for_side(BODY_ZONE_L_ARM))
				side = BODY_ZONE_L_ARM
			if(side)
				equip_held_item(H, extra_type, side, !visualsOnly)
			else if(!visualsOnly && H.drop_location())
				var/obj/item/extra = new extra_type(H.drop_location())
				if(!QDELETED(extra))
					to_chat(H, span_reallybig("Не забудьте забрать [extra] под собой."))

	if(QDELETED(H))
		return FALSE
	post_equip(H, visualsOnly, preference_source)
	if(QDELETED(H))
		return FALSE
	H.equipping_outfit = already_equipping
	if(QDELETED(src))
		return FALSE
	SEND_SIGNAL(H, COMSIG_CARBON_OUTFIT_EQUIPPED, src, visualsOnly, already_equipping, issued_left, issued_right)
	if(QDELETED(H) || QDELETED(src))
		return FALSE

	if(!visualsOnly)
		apply_fingerprints(H)
		if(internals_slot)
			//в слоте может лежать что угодно (кастомные админские аутфиты задают
			//internals_slot вручную) - в internal пускаем только баллон, иначе дыхание
			//каждый тик падает на remove_air_volume()
			//старый источник тоже сбрасываем: до этой проверки слот перезаписывался безусловно,
			//и аутфит, снявший с моба баллон, оставлял бы H.internal висеть на удалённом предмете
			H.internal = null
			var/obj/item/tank/internals_tank = H.get_item_by_slot(internals_slot)
			if(istype(internals_tank))
				H.internal = internals_tank
			H.update_action_buttons_icon()
		if(implants)
			for(var/implant_type in implants)
				var/obj/item/implant/I = new implant_type(H)
				I.implant(H, null, TRUE)

		if(cybernetic_implants)
			for (var/cybernetic_implant_type in cybernetic_implants)
				var/obj/item/organ/C = new cybernetic_implant_type()
				C.Insert(H, TRUE, FALSE)

		// Активируем пермиты
		if(istype(H.w_uniform, /obj/item/clothing/under))
			var/obj/item/clothing/under/U = H.w_uniform
			for(var/obj/item/clothing/accessory/permit/special/permit in U.accessories_attached)
				if(permit.first_inited)
					continue
				permit.bind_to_user(H, TRUE)

	H.update_body()
	return TRUE

// Запрос живёт только до конца сигнала. Несколько разных замен одного места несовместимы.
/proc/survival_item_type(atom/recipient, purpose, category, default_type)
	SHOULD_NOT_SLEEP(TRUE)
	if(recipient && QDELETED(recipient))
		return null
	if(!iscarbon(recipient) || !recipient.comp_lookup?[COMSIG_CARBON_SURVIVAL_ITEM])
		return default_type
	var/mob/living/carbon/body = recipient
	var/datum/species/form = body.dna?.species
	var/list/choices = list()
	var/flags = SEND_SIGNAL(body, COMSIG_CARBON_SURVIVAL_ITEM, purpose, category, default_type, choices)
	if((flags & COMPONENT_SKIP_SURVIVAL_ITEM) || QDELETED(body) || body.dna?.species != form || length(choices) > 1)
		return null
	if(length(choices))
		return ispath(choices[1], category) ? choices[1] : null
	return (flags & COMPONENT_NO_SURVIVAL_DEFAULT) ? null : default_type

// Сохраняем именно выданный предмет. Пустое место после ампутации не считается свободной рукой.
/datum/outfit/proc/equip_held_item(mob/living/carbon/human/body, item_type, side, drop_on_failure = FALSE)
	if(!item_type || QDELETED(body))
		return
	var/index = body.get_empty_held_index_for_side(side)
	if(!index)
		return
	var/obj/item/issued = new item_type(body)
	if(QDELETED(issued) || QDELETED(body) || issued.loc != body)
		return
	if(!body.put_in_hand(issued, index))
		if(!QDELETED(body) && !QDELETED(issued) && issued.loc == body && !body.is_holding(issued))
			if(drop_on_failure && body.drop_location())
				issued.forceMove(body.drop_location())
				to_chat(body, span_reallybig("Не забудьте забрать [issued] под собой."))
			else
				qdel(issued)
		return
	if(!QDELETED(body) && !QDELETED(issued) && issued.loc == body && body.get_item_for_held_index(index) == issued)
		return issued

/**
 * Apply a fingerprint from the passed in human to all items in the outfit
 *
 * Used for forensics setup when the mob is first equipped at roundstart
 * essentially calls add_fingerprint to every defined item on the human
 *
 */
/datum/outfit/proc/apply_fingerprints(mob/living/carbon/human/H)
	if(!istype(H))
		return
	if(H.back)
		H.back.add_fingerprint(H, ignoregloves = TRUE)
		for(var/obj/item/I in H.back.contents)
			I.add_fingerprint(H, ignoregloves = TRUE)
	if(H.wear_id)
		H.wear_id.add_fingerprint(H, ignoregloves = TRUE)
	if(H.w_uniform)
		H.w_uniform.add_fingerprint(H, ignoregloves = TRUE)
	if(H.wear_suit)
		H.wear_suit.add_fingerprint(H, ignoregloves = TRUE)
	if(H.wear_mask)
		H.wear_mask.add_fingerprint(H, ignoregloves = TRUE)
	if(H.wear_neck)
		H.wear_neck.add_fingerprint(H, ignoregloves = TRUE)
	if(H.head)
		H.head.add_fingerprint(H, ignoregloves = TRUE)
	if(H.shoes)
		H.shoes.add_fingerprint(H, ignoregloves = TRUE)
	if(H.gloves)
		H.gloves.add_fingerprint(H, ignoregloves = TRUE)
	//skyrat edit
	if(H.wrists)
		H.wrists.add_fingerprint(H, ignoregloves = TRUE)
	if(H.w_socks)
		H.w_socks.add_fingerprint(H, ignoregloves = TRUE)
	if(H.w_underwear)
		H.w_underwear.add_fingerprint(H, ignoregloves = TRUE)
	if(H.w_shirt)
		H.w_shirt.add_fingerprint(H, ignoregloves = TRUE)
	if(H.w_top)
		H.w_top.add_fingerprint(H, ignoregloves = TRUE)
	if(H.ears_extra)
		H.ears_extra.add_fingerprint(H, ignoregloves = TRUE)
	if(H.ears)
		H.ears.add_fingerprint(H, ignoregloves = TRUE)
	if(H.glasses)
		H.glasses.add_fingerprint(H, ignoregloves = TRUE)
	if(H.belt)
		H.belt.add_fingerprint(H, ignoregloves = TRUE)
		for(var/obj/item/I in H.belt.contents)
			I.add_fingerprint(H, ignoregloves = TRUE)
	if(H.s_store)
		H.s_store.add_fingerprint(H, ignoregloves = TRUE)
	if(H.l_store)
		H.l_store.add_fingerprint(H, ignoregloves = TRUE)
	if(H.r_store)
		H.r_store.add_fingerprint(H, ignoregloves = TRUE)
	for(var/obj/item/I in H.held_items)
		I.add_fingerprint(H, ignoregloves = TRUE)
	return TRUE

/// Return a list of all the types that are required to disguise as this outfit type
/datum/outfit/proc/get_chameleon_disguise_info()
	var/list/types = list(uniform, underwear, socks, shirt, ears_extra, suit, back, belt, gloves, wrists, shoes, head, mask, neck, ears, glasses, id, l_pocket, r_pocket, suit_store, r_hand, l_hand) //skyrat edit
	types += chameleon_extras
	listclearnulls(types)
	return types

/// Return a json list of this outfit
/datum/outfit/proc/get_json_data()
	. = list()
	.["outfit_type"] = type
	.["name"] = name
	.["uniform"] = uniform
	.["suit"] = suit
	.["toggle_helmet"] = toggle_helmet
	.["back"] = back
	.["belt"] = belt
	.["gloves"] = gloves
	.["shoes"] = shoes
	.["head"] = head
	.["mask"] = mask
	.["neck"] = neck
	.["ears"] = ears
	.["glasses"] = glasses
	.["id"] = id
	.["l_pocket"] = l_pocket
	.["r_pocket"] = r_pocket
	.["suit_store"] = suit_store
	.["r_hand"] = r_hand
	.["l_hand"] = l_hand
	.["internals_slot"] = internals_slot
	.["backpack_contents"] = backpack_contents
	.["box"] = box
	.["implants"] = implants
	.["accessory"] = accessory
	.["underwear"] = underwear
	.["socks"] = socks
	.["shirt"] = shirt
	.["top"] = top
	.["ears_extra"] = ears_extra
	.["wrists"] = wrists

/// Copy most vars from another outfit to this one
/datum/outfit/proc/copy_from(datum/outfit/target)
	name = target.name
	uniform = target.uniform
	suit = target.suit
	toggle_helmet = target.toggle_helmet
	back = target.back
	belt = target.belt
	gloves = target.gloves
	shoes = target.shoes
	head = target.head
	mask = target.mask
	neck = target.neck
	ears = target.ears
	glasses = target.glasses
	id = target.id
	l_pocket = target.l_pocket
	r_pocket = target.r_pocket
	suit_store = target.suit_store
	r_hand = target.r_hand
	l_hand = target.l_hand
	internals_slot = target.internals_slot
	backpack_contents = target.backpack_contents
	box = target.box
	implants = target.implants
	accessory = target.accessory
	underwear = target.underwear
	socks = target.socks
	shirt = target.shirt
	top = target.top
	ears_extra = target.ears_extra
	wrists = target.wrists

/// Prompt the passed in mob client to download this outfit as a json blob
/datum/outfit/proc/save_to_file(mob/admin)
	var/stored_data = get_json_data()
	var/json = json_encode(stored_data)
	//Kinda annoying but as far as i can tell you need to make actual file.
	var/f = file("data/TempOutfitUpload")
	fdel(f)
	WRITE_FILE(f,json)
	admin << ftp(f,"[name].json")

/// Create an outfit datum from a list of json data
/datum/outfit/proc/load_from(list/outfit_data)
	//This could probably use more strict validation
	name = outfit_data["name"]
	uniform = text2path(outfit_data["uniform"])
	suit = text2path(outfit_data["suit"])
	toggle_helmet = outfit_data["toggle_helmet"]
	back = text2path(outfit_data["back"])
	belt = text2path(outfit_data["belt"])
	gloves = text2path(outfit_data["gloves"])
	shoes = text2path(outfit_data["shoes"])
	head = text2path(outfit_data["head"])
	mask = text2path(outfit_data["mask"])
	neck = text2path(outfit_data["neck"])
	ears = text2path(outfit_data["ears"])
	glasses = text2path(outfit_data["glasses"])
	id = text2path(outfit_data["id"])
	l_pocket = text2path(outfit_data["l_pocket"])
	r_pocket = text2path(outfit_data["r_pocket"])
	suit_store = text2path(outfit_data["suit_store"])
	r_hand = text2path(outfit_data["r_hand"])
	l_hand = text2path(outfit_data["l_hand"])
	internals_slot = outfit_data["internals_slot"]
	underwear = outfit_data["underwear"]
	socks = outfit_data["socks"]
	shirt = outfit_data["shirt"]
	top = text2path(outfit_data["top"])
	ears_extra = outfit_data["ears_extra"]
	wrists = outfit_data["wrists"]
	var/list/backpack = outfit_data["backpack_contents"]
	backpack_contents = list()
	for(var/item in backpack)
		var/itype = text2path(item)
		if(itype)
			backpack_contents[itype] = backpack[item]
	box = text2path(outfit_data["box"])
	var/list/impl = outfit_data["implants"]
	implants = list()
	for(var/I in impl)
		var/imptype = text2path(I)
		if(imptype)
			implants += imptype
	accessory = text2path(outfit_data["accessory"])
	return TRUE

/datum/outfit/vv_get_dropdown()
	. = ..()
	VV_DROPDOWN_OPTION("", "---")
	VV_DROPDOWN_OPTION(VV_HK_TO_OUTFIT_EDITOR, "Outfit Editor")

/datum/outfit/vv_do_topic(list/href_list)
	. = ..()
	if(href_list[VV_HK_TO_OUTFIT_EDITOR])
		usr.client.open_outfit_editor(src)
