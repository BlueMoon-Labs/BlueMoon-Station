
/obj/item/melee/smith
	name = "base class obj/item/melee/smith" //tin. handles overlay and quality and shit.
	desc = "cringe"
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "claymore"
	material_flags = MATERIAL_COLOR | MATERIAL_AFFECT_STATISTICS
	total_mass = TOTAL_MASS_MEDIEVAL_WEAPON //yeah ok
	slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_SUITSTORE
	obj_flags = UNIQUE_RENAME
	w_class = WEIGHT_CLASS_NORMAL
	force = 6
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/forge_smith_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/forge_smith_righthand.dmi'
	lefthand_behind_file = 'modular_bluemoon/icons/mob/inhands/weapons/forge_smith_lefthand_behind.dmi'
	righthand_behind_file = 'modular_bluemoon/icons/mob/inhands/weapons/forge_smith_righthand_behind.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/forge_smith_back.dmi'
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	worn_x_dimension = 64
	worn_y_dimension = 64
	always_reskinnable = TRUE
	var/quality
	var/overlay_state = null
	var/wielded_mult = 1
	var/wield_force = 15
	var/legacy_state
	var/legacy_icon
	var/legacy_icon_state
	var/legacy_overlay_state

/obj/item/melee/smith/ComponentInitialize()
	if(legacy_state)
		unique_reskin = list(
			"Redmoon" = list(
				RESKIN_ICON_STATE_FILE = icon,
				RESKIN_ICON_STATE = icon_state,
				RESKIN_ITEM_STATE = item_state,
				"lefthand_file" = lefthand_file,
				"righthand_file" = righthand_file,
				"lefthand_behind_file" = lefthand_behind_file,
				"righthand_behind_file" = righthand_behind_file,
				RESKIN_WORN_STATE_FILE = mob_overlay_icon,
				"overlay_state" = null
			),
			"AnPrim" = list(
				RESKIN_ICON_STATE_FILE = legacy_icon,
				RESKIN_ICON_STATE = legacy_icon_state || icon_state,
				RESKIN_ITEM_STATE = legacy_state,
				"lefthand_file" = 'modular_bluemoon/icons/mob/inhands/weapons/legacy_forge_smith_lefthand.dmi',
				"righthand_file" = 'modular_bluemoon/icons/mob/inhands/weapons/legacy_forge_smith_righthand.dmi',
				"lefthand_behind_file" = 'modular_bluemoon/icons/mob/inhands/weapons/legacy_forge_smith_lefthand_behind.dmi',
				"righthand_behind_file" = 'modular_bluemoon/icons/mob/inhands/weapons/legacy_forge_smith_righthand_behind.dmi',
				RESKIN_WORN_STATE_FILE = 'modular_bluemoon/icons/mob/clothing/legacy_forge_smith_back.dmi',
				"overlay_state" = legacy_overlay_state
			)
		)
	return ..()

/obj/item/melee/smith/reskin_obj(mob/user)
	update_appearance()
	if(ishuman(loc))
		var/mob/living/carbon/human/human_owner = loc
		if(human_owner.get_item_by_slot(ITEM_SLOT_SUITSTORE) == src)
			human_owner.update_inv_s_store()
		human_owner.update_inv_hands()

/obj/item/melee/smith/get_s_store_overlay_layer(mob/living/carbon/human/wearer)
	if(wearer && wearer.dir != NORTH)
		return BODY_BEHIND_LAYER
	return ..()

/obj/item/melee/smith/s_store_overlay_layer_follows_dir()
	return TRUE

/obj/item/melee/smith/Initialize(mapload)
	. = ..()
	if(desc == "cringe")
		desc = "Ручная работа: [name]."
	if(force < 0)
		force = 0
	update_appearance(UPDATE_OVERLAYS)

/obj/item/melee/smith/update_overlays()
	. = ..()
	if(overlay_state)
		var/mutable_appearance/overlay = mutable_appearance(icon, overlay_state)
		overlay.appearance_flags = RESET_COLOR
		. += overlay

/obj/item/melee/smith/examine(mob/user)
	. = ..()
	. += span_notice(forge_weapon_damage_text(src))

/obj/item/melee/smith/get_belt_overlay()
	if(!is_type_in_typecache(src, GLOB.forge_sword_sheath_types))
		return ..()
	return mutable_appearance('icons/obj/clothing/belt_overlays.dmi', forge_sword_sheath_overlay_state(src))

/obj/item/melee/smith/get_worn_belt_overlay(icon_file)
	if(!is_type_in_typecache(src, GLOB.forge_sword_sheath_types))
		return ..()
	var/overlay_state = forge_sword_sheath_overlay_state(src)
	if(!icon_exists(icon_file, "-[overlay_state]"))
		overlay_state = "sabre"
	return mutable_appearance(icon_file, "-[overlay_state]")


/obj/item/melee/smith/twohand
	item_flags = NEEDS_PERMIT //it's a bigass sword/spear. beepsky is going to give you shit for it.
	sharpness = SHARP_EDGED
	material_flags = MATERIAL_COLOR | MATERIAL_AFFECT_STATISTICS
	force = 10
	wielded_mult = 1.75
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_SUITSTORE

/obj/item/melee/smith/twohand/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/butchering, 100, 70) //decent in a pinch, but pretty bad.
	AddElement(/datum/element/sword_point)



///////////////////////////
//        Mining         //
///////////////////////////
/obj/item/mining_scanner/prospector
	name = "prospector's pickaxe"
	desc = "Кирка, позволяющая простукивать породу для поиска залежей полезных ископаемых и предотвращать детонацию гибтонита."
	material_flags = MATERIAL_COLOR | MATERIAL_AFFECT_STATISTICS
	icon = 'icons/obj/smith.dmi'
	icon_state = "minipick" //todo:sprite
	sharpness = SHARP_POINTY//it doesnt have a blade it has a point

/obj/item/mining_scanner/prospector/Initialize(mapload)
	. = ..()
	var/mutable_appearance/overlay
	desc = "[name] ручной работы."
	overlay = mutable_appearance(icon, "minihandle")
	overlay.appearance_flags = RESET_COLOR
	add_overlay(overlay)
	if(force < 0)
		force = 0

/obj/item/pickaxe/smithed
	name = "pickaxe"
	desc = "Кирка."
	material_flags = MATERIAL_COLOR | MATERIAL_AFFECT_STATISTICS
	icon = 'icons/obj/smith.dmi'
	icon_state = "pickaxe"
	sharpness = SHARP_POINTY

/obj/item/pickaxe/smithed/Initialize(mapload)
	. = ..()
	desc = "[name] ручной работы."
	var/mutable_appearance/overlay
	overlay = mutable_appearance(icon, "stick")
	overlay.appearance_flags = RESET_COLOR
	add_overlay(overlay)
	if(force < 0)
		force = 0

/obj/item/pickaxe/smithed/attack_self(mob/user)
		to_chat(user, "<span class='notice'>Tool does not have a configureable dig range.</span>")

/obj/item/shovel/smithed
	name = "shovel"
	desc = "Лопата."
	icon = 'icons/obj/smith.dmi'
	material_flags = MATERIAL_COLOR | MATERIAL_AFFECT_STATISTICS
	icon_state = "shovel"
	sharpness = SHARP_EDGED //it cuts through the earth

/obj/item/shovel/smithed/Initialize(mapload)
	. = ..()
	desc = "[name] ручной работы."
	var/mutable_appearance/overlay
	overlay = mutable_appearance(icon, "shovelhandle")
	overlay.appearance_flags = RESET_COLOR
	add_overlay(overlay)
	if(force < 0)
		force = 0


///////////////////////////
//        Spears         //
///////////////////////////


/obj/item/melee/smith/twohand/halberd
	name = "halberd"
	icon_state = "halberd"
	legacy_state = "legacy_smith_halberd"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "spearhandle"
	w_class = WEIGHT_CLASS_HUGE
	slot_flags = ITEM_SLOT_SUITSTORE
	wielded_mult = 2.5

/obj/item/melee/smith/twohand/halberd/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/jousting)

/obj/item/melee/smith/twohand/javelin
	name = "javelin"
	icon_state = "javelin"
	legacy_state = "legacy_smith_javelin"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "longhandle"
	wielded_mult = 1.5
	slot_flags = ITEM_SLOT_SUITSTORE
	sharpness = SHARP_POINTY


/obj/item/melee/smith/twohand/javelin/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/jousting)

/obj/item/melee/smith/twohand/glaive
	name = "glaive"
	icon_state = "glaive"
	legacy_state = "legacy_smith_glaive"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "longhandle"
	slot_flags = ITEM_SLOT_SUITSTORE
	wielded_mult = 2

/obj/item/melee/smith/twohand/glaive/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/jousting)


/obj/item/melee/smith/twohand/pike
	name = "pike"
	icon_state = "pike"
	legacy_state = "legacy_smith_pike"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "longhandle"
	w_class = WEIGHT_CLASS_HUGE
	reach = 2 //yeah ok
	slot_flags = ITEM_SLOT_SUITSTORE
	sharpness = SHARP_POINTY

//////////////////////////
//      Other Melee     //
///////////////////////////


/obj/item/melee/smith/hammer//blacksmithing, not warhammer.
	name = "hammer"
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "hammer"
	legacy_state = "legacy_smith_hammer"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "hammerhandle"
	var/qualitymod = 0

/obj/item/scythe/smithed //we need to inherit scythecode, but that's about it.
	material_flags = MATERIAL_COLOR | MATERIAL_AFFECT_STATISTICS


/obj/item/melee/smith/cogheadclub
	name = "coghead club"
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "coghead"
	legacy_state = "legacy_smith_coghead"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "stick"
	item_flags = NEEDS_PERMIT

/obj/item/melee/smith/shortsword
	name = "gladius"
	force = 9
	item_flags = NEEDS_PERMIT
	sharpness = SHARP_EDGED
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "gladius"
	legacy_state = "legacy_smith_shortsword"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "gladiushilt"

/obj/item/melee/smith/shortsword/scimitar
	name = "scimitar"
	sharpness = SHARP_EDGED
	icon_state = "scimitar"
	legacy_state = "legacy_smith_scimitar"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "scimitarhilt"

/obj/item/melee/smith/wakizashi
	name = "wakizashi"
	sharpness = SHARP_EDGED
	force = 7
	item_flags = NEEDS_PERMIT | ITEM_CAN_PARRY
	obj_flags = UNIQUE_RENAME
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "waki"
	legacy_state = "legacy_smith_wakizashi"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "wakihilt"
	block_parry_data = /datum/block_parry_data/waki

/datum/block_parry_data/waki //like longbokken but worse reflect
	parry_stamina_cost = 6
	parry_time_windup = 0
	parry_time_active = 15 //decent window
	parry_time_spindown = 0
	parry_time_perfect = 2
	parry_time_perfect_leeway = 0.75
	parry_imperfect_falloff_percent = 7.5
	parry_efficiency_to_counterattack = INFINITY
	parry_efficiency_considered_successful = 80
	parry_efficiency_perfect = 120
	parry_failed_stagger_duration = 3 SECONDS
	parry_data = list(PARRY_COUNTERATTACK_MELEE_ATTACK_CHAIN = 1.9)

/obj/item/melee/smith/twohand/broadsword
	name = "broadsword"
	icon_state = "broadsword"
	legacy_state = "legacy_smith_broadsword"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "broadhilt"
	wielded_mult = 1.8

/obj/item/melee/smith/twohand/zweihander
	name = "zweihander"
	icon_state = "zwei"
	legacy_state = "legacy_smith_zweihander"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "zweihilt"
	total_mass = TOTAL_MASS_MEDIEVAL_WEAPON * 2
	force = 4
	wielded_mult = 3 //affected more by quality. a -1 is 25% less damage, a +1 is 25% more. These bonuses are tripled when wielded.
	w_class = WEIGHT_CLASS_HUGE

/obj/item/melee/smith/twohand/katana
	name = "katana"
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "katana-s"
	legacy_state = "legacy_smith_katana"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "katanahilt"
	force = 7
	wielded_mult = 2
	item_flags = ITEM_CAN_PARRY | NEEDS_PERMIT //want to name your katana "DEMON BLADE" or some shit? go ahead, idiot.
	obj_flags = UNIQUE_RENAME
	block_parry_data = /datum/block_parry_data/captain_saber //todo

/obj/item/melee/smith/sabre
	name = "sabre"
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "sabre"
	legacy_state = "legacy_smith_sabre"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "sabrehilt"
	sharpness = SHARP_EDGED
	armour_penetration = MELEE_AP_COMBAT
	force = 9
	hitsound = 'sound/weapons/rapierhit.ogg'
	item_flags = NEEDS_PERMIT | ITEM_CAN_PARRY
	block_parry_data = /datum/block_parry_data/captain_saber //yeah this is fine i guess

/obj/item/melee/smith/sabre/rapier
	name = "rapier"
	icon_state = "rapier"
	legacy_state = "legacy_smith_rapier"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "rapierhilt"
	sharpness = SHARP_EDGED
	force = 6 //less force, stronger parry
	sharpness = SHARP_POINTY
	armour_penetration = MELEE_AP_ANTAGONIST
	block_parry_data = /datum/block_parry_data/smithrapier

/datum/block_parry_data/smithrapier //parry into riposte. i am pretty sure this is going to be nearly fucking impossible to land.
	parry_stamina_cost = 12 //dont miss
	parry_time_active = 4
	parry_time_perfect = 2
	parry_time_perfect_leeway = 2
	parry_failed_stagger_duration = 3 SECONDS
	parry_time_windup = 0
	parry_time_spindown = 0
	parry_imperfect_falloff_percent = 0
	parry_efficiency_to_counterattack = INFINITY
	parry_efficiency_considered_successful = 120
	parry_efficiency_perfect = 120
	parry_data = list(PARRY_COUNTERATTACK_MELEE_ATTACK_CHAIN = 4)
	parry_automatic_enabled = TRUE
	autoparry_single_efficiency = 75

//unique hammers
/obj/item/melee/smith/hammer/toolbox
	name = "toolbox hammer"
	desc = "Ящик для инструментов, набитый металлом и насаженный на палку. Можно использовать как очень дерьмовый молоток."
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_SUITSTORE
	icon = 'icons/obj/smith.dmi'
	icon_state = "toolbox"
	overlay_state = "hammerhandle"
	legacy_state = null
	legacy_icon = null
	qualitymod = -2

/obj/item/melee/smith/hammer/narsie
	name = "runemetal hammer"
	custom_materials = list(/datum/material/runedmetal = 12000)
	desc = "Металлический молот, украшенный геометрическими рунами."
	qualitymod = 1

/obj/item/melee/smith/hammer/narsie/attack(mob/living/target, mob/living/carbon/human/user)
	if(!iscultist(user))
		user.DefaultCombatKnockdown(100)
		user.dropItemToGround(src, TRUE)
		user.visible_message("<span class='warning'>A powerful force shoves [user] away from [target]!</span>", \
							 "<span class='cultlarge'>\"You shouldn't be touching tools that aren't yours.\"</span>")
		if(ishuman(user))
			var/mob/living/carbon/human/H = user
			H.apply_damage(rand(force/2, force), BRUTE, pick(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM))
		else
			user.adjustBruteLoss(rand(force/2,force))
		return
	..()

/obj/item/melee/smith/hammer/ratvar
	name = "brass hammer"
	custom_materials = list(/datum/material/bronze = 12000)
	desc = "Латунный молот с... письменами? Вы не можете их прочитать."
	qualitymod = 1

/obj/item/melee/smith/hammer/ratvar/attack(mob/living/target, mob/living/carbon/human/user)
	if(!is_servant_of_ratvar(user))
		user.DefaultCombatKnockdown(100)
		user.dropItemToGround(src, TRUE)
		user.visible_message("<span class='warning'>A powerful force shoves [user] away from [target]!</span>", "<span class='neovgre'>\"You shouldn't be touching tools that aren't yours.\"</span>")
		if(ishuman(user))
			var/mob/living/carbon/human/H = user
			H.apply_damage(rand(force/2, force), BRUTE, pick(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM))
		else
			user.adjustBruteLoss(rand(force/2,force))
		return
	..()

/obj/item/melee/smith/hammer/debug
	name = "debugging hammer"
	desc = "ОТЛАДОЧНЫЙ МОЛОТОК!! ЭПИК!!."
	qualitymod = 10
