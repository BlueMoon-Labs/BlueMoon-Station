/atom/movable/screen/human
	icon = 'icons/mob/screen_midnight.dmi'

/atom/movable/screen/human/toggle
	name = "Инвентарь"
	base_icon_state = "toggle"
	icon_state = "toggle"
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/human/toggle/Click()

	var/mob/targetmob = usr

	if(isobserver(usr))
		if(ishuman(usr.client.eye) && (usr.client.eye != usr))
			var/mob/M = usr.client.eye
			targetmob = M

	if(usr.hud_used.inventory_shown && targetmob.hud_used)
		usr.hud_used.inventory_shown = FALSE
		usr.client.screen -= targetmob.hud_used.toggleable_inventory
		// Sandstorm edit
		usr.client.screen -= targetmob.hud_used.extra_inventory
		// Sandstorm edit END
	else
		usr.hud_used.inventory_shown = TRUE
		usr.client.screen += targetmob.hud_used.toggleable_inventory
		// Sandstorm edit
		if(usr.hud_used.extra_shown)
			usr.client.screen += targetmob.hud_used.extra_inventory
		// Sandstorm edit END

	targetmob.hud_used.hidden_inventory_update(usr)
	// Sandstorm edit
	targetmob.hud_used.extra_inventory_update(usr)
	// Sandstorm edit END

	update_icon()

/atom/movable/screen/human/toggle/update_icon_state()
	. = ..()
	icon_state = check_on() ? "[base_icon_state]_on" : "[base_icon_state]"

/atom/movable/screen/human/toggle/proc/check_on()
	return hud.inventory_shown

// Sandstorm edit
/atom/movable/screen/human/toggle/extra
	name = "Дополнительно"
	base_icon_state = "toggle_extra"
	icon_state = "toggle_extra"

/atom/movable/screen/human/toggle/extra/Click()

	var/mob/targetmob = usr

	if(isobserver(usr))
		if(ishuman(usr.client.eye) && (usr.client.eye != usr))
			var/mob/M = usr.client.eye
			targetmob = M

	if(usr.hud_used.extra_shown && targetmob.hud_used)
		usr.hud_used.extra_shown = FALSE
		usr.client.screen -= targetmob.hud_used.extra_inventory
	else
		usr.hud_used.extra_shown = TRUE
		usr.client.screen += targetmob.hud_used.extra_inventory

	targetmob.hud_used.extra_inventory_update(usr)

	update_icon()
//

/atom/movable/screen/human/toggle/extra/check_on()
	return hud.extra_shown

/atom/movable/screen/human/equip
	name = "Экипировать"
	icon_state = "act_equip"
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/human/equip/Click()
	if(ismecha(usr.loc)) // stops inventory actions in a mech
		return TRUE
	var/mob/living/carbon/human/H = usr
	H.quick_equip()

/mob/living/carbon/human/set_hud_used(datum/hud/new_hud)
	. = ..()
	refresh_physiology_hud(src)

// Состав показателей меняется при подключении источника, смене вида или замене самого HUD.
/proc/refresh_physiology_hud(mob/living/carbon/body)
	if(QDELETED(body) || !istype(body.hud_used, /datum/hud/human))
		return
	var/datum/hud/human/display = body.hud_used
	var/indicators = SEND_SIGNAL(body, COMSIG_CARBON_PHYSIOLOGY_HUD)
	if(QDELETED(display) || QDELETED(body) || display != body.hud_used)
		return
	var/synth_health = (indicators & PHYSIOLOGY_HUD_SYNTH_HEALTH) && !(indicators & PHYSIOLOGY_HUD_HIDE_SYNTH_HEALTH)
	var/charge = (indicators & PHYSIOLOGY_HUD_CHARGE) && !(indicators & PHYSIOLOGY_HUD_HIDE_CHARGE)
	var/coolant = (indicators & PHYSIOLOGY_HUD_COOLANT) && !(indicators & PHYSIOLOGY_HUD_HIDE_COOLANT)
	if(display.hunger)
		display.hunger.invisibility = (indicators & PHYSIOLOGY_HUD_HIDE_HUNGER) ? INVISIBILITY_ABSTRACT : 0
	if(display.thirst)
		display.thirst.invisibility = (indicators & PHYSIOLOGY_HUD_HIDE_THIRST) ? INVISIBILITY_ABSTRACT : 0
	if(display.healths)
		display.healths.invisibility = synth_health ? INVISIBILITY_ABSTRACT : 0
	if(display.healths_synth)
		display.healths_synth.invisibility = synth_health ? 0 : INVISIBILITY_ABSTRACT
	if(display.charge)
		display.charge.invisibility = charge ? 0 : INVISIBILITY_ABSTRACT
	if(display.coolant_display)
		display.coolant_display.invisibility = coolant ? 0 : INVISIBILITY_ABSTRACT
	body.update_hunger_and_thirst_hud(TRUE, TRUE)

/datum/hud/human/New(mob/living/carbon/human/owner)
	..()

	var/widescreenlayout = FALSE //CIT CHANGE - adds support for different hud layouts depending on widescreen pref
	if(owner.client && owner.client.prefs && owner.client.prefs.widescreenpref) //CIT CHANGE - ditto
		widescreenlayout = TRUE // CIT CHANGE - ditto

	var/atom/movable/screen/using
	var/atom/movable/screen/inventory/inv_box

	using = new/atom/movable/screen/language_menu(null, src)
	using.icon = ui_style
	if(!widescreenlayout) // CIT CHANGE
		using.screen_loc = ui_boxlang // CIT CHANGE
	static_inventory += using

	using = new /atom/movable/screen/area_creator(null, src)
	using.icon = ui_style
	if(!widescreenlayout) // CIT CHANGE
		using.screen_loc = ui_boxarea // CIT CHANGE
	static_inventory += using

	using = new /atom/movable/screen/voretoggle(null, src) //We fancy Vore now
	using.icon = tg_ui_icon_to_cit_ui(ui_style)
	using.screen_loc = ui_voremode
	if(!widescreenlayout)
		using.screen_loc = ui_boxvore
	static_inventory += using

	action_intent = new /atom/movable/screen/act_intent/segmented(null, src)
	action_intent.icon = ui_style_modular(ui_style)
	action_intent.icon_state = "[action_intent.base_icon_state]_[mymob.a_intent]"
	static_inventory += action_intent

	assert_move_intent_ui(owner, TRUE)

	// clickdelay
	clickdelay = new(null, src)
	clickdelay.screen_loc = ui_clickdelay
	static_inventory += clickdelay

	// resistdelay
	resistdelay = new(null, src)
	resistdelay.screen_loc = ui_resistdelay
	static_inventory += resistdelay

	using = new /atom/movable/screen/drop(null, src)
	using.icon = ui_style
	using.screen_loc = ui_drop_throw
	static_inventory += using

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Униформа"
	inv_box.icon = ui_style
	inv_box.slot_id = ITEM_SLOT_ICLOTHING
	inv_box.icon_state = "uniform"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_iclothing
	toggleable_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Костюм"
	inv_box.icon = ui_style
	inv_box.slot_id = ITEM_SLOT_OCLOTHING
	inv_box.icon_state = "suit"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_oclothing
	toggleable_inventory += inv_box

	build_hand_slots()

	using = new /atom/movable/screen/swap_hand(null, src)
	using.icon = ui_style
	using.icon_state = "swap_1"
	using.screen_loc = ui_swaphand_position(owner,1)
	static_inventory += using

	using = new /atom/movable/screen/swap_hand(null, src)
	using.icon = ui_style
	using.icon_state = "swap_2"
	using.screen_loc = ui_swaphand_position(owner,2)
	static_inventory += using

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "ID-карта"
	inv_box.icon = ui_style
	inv_box.icon_state = "id"
	inv_box.icon_full = "template_small"
	inv_box.screen_loc = ui_id
	inv_box.slot_id = ITEM_SLOT_ID
	static_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Маска"
	inv_box.icon = ui_style
	inv_box.icon_state = "mask"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_mask
	inv_box.slot_id = ITEM_SLOT_MASK
	toggleable_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Шея"
	inv_box.icon = ui_style
	inv_box.icon_state = "neck"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_neck
	inv_box.slot_id = ITEM_SLOT_NECK
	toggleable_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Спина"
	inv_box.icon = ui_style
	inv_box.icon_state = "back"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_back
	inv_box.slot_id = ITEM_SLOT_BACK
	static_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Левый карман"
	inv_box.icon = ui_style
	inv_box.icon_state = "pocket"
	inv_box.icon_full = "template_small"
	inv_box.screen_loc = ui_storage1
	inv_box.slot_id = ITEM_SLOT_LPOCKET
	static_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Правый карман"
	inv_box.icon = ui_style
	inv_box.icon_state = "pocket"
	inv_box.icon_full = "template_small"
	inv_box.screen_loc = ui_storage2
	inv_box.slot_id = ITEM_SLOT_RPOCKET
	static_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Хранилище костюма"
	inv_box.icon = ui_style
	inv_box.icon_state = "suit_storage"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_sstore1
	inv_box.slot_id = ITEM_SLOT_SUITSTORE
	static_inventory += inv_box

	using = new /atom/movable/screen/resist(null, src)
	using.icon = ui_style
	using.screen_loc = ui_overridden_resist // CIT CHANGE - changes this to overridden resist
	hotkeybuttons += using

	rest_icon = new /atom/movable/screen/rest(null, src)
	rest_icon.icon = ui_style
	rest_icon.screen_loc = ui_pull_resist
	static_inventory += rest_icon
	//END OF CIT CHANGES

	using = new /atom/movable/screen/human/toggle(null, src)
	using.icon = ui_style
	using.screen_loc = ui_inventory
	static_inventory += using

	using = new /atom/movable/screen/human/equip(null, src)
	using.icon = ui_style
	using.screen_loc = ui_equip_position(mymob)
	static_inventory += using

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Перчатки"
	inv_box.icon = ui_style
	inv_box.icon_state = "gloves"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_gloves
	inv_box.slot_id = ITEM_SLOT_GLOVES
	toggleable_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Глаза"
	inv_box.icon = ui_style
	inv_box.icon_state = "glasses"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_glasses
	inv_box.slot_id = ITEM_SLOT_EYES
	toggleable_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Левое ухо" // Sandstorm edit
	inv_box.icon = ui_style
	inv_box.icon_state = "ears"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_ears
	inv_box.slot_id = ITEM_SLOT_EARS_LEFT // Sandstorm Edit
	toggleable_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Голова"
	inv_box.icon = ui_style
	inv_box.icon_state = "head"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_head
	inv_box.slot_id = ITEM_SLOT_HEAD
	toggleable_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Обувь"
	inv_box.icon = ui_style
	inv_box.icon_state = "shoes"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_shoes
	inv_box.slot_id = ITEM_SLOT_FEET
	toggleable_inventory += inv_box

	// Sandstorm edit
	using = new /atom/movable/screen/human/toggle/extra(null, src)
	using.icon = ui_style_modular(ui_style)
	using.screen_loc = ui_inventory_extra
	toggleable_inventory += using

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Нижнее бельё"
	inv_box.icon = ui_style_modular(ui_style)
	inv_box.icon_state = "underwear"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_boxers
	inv_box.slot_id = ITEM_SLOT_UNDERWEAR // Sandstorm edit
	extra_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Носки"
	inv_box.icon = ui_style_modular(ui_style)
	inv_box.icon_state = "socks"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_socks
	inv_box.slot_id = ITEM_SLOT_SOCKS // Sandstorm edit
	extra_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Футболка / рубашка"
	inv_box.icon = ui_style_modular(ui_style)
	inv_box.icon_state = "shirt"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_shirt
	inv_box.slot_id = ITEM_SLOT_SHIRT // Sandstorm edit
	extra_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Топ / бюстгальтер"
	inv_box.icon = ui_style_modular(ui_style)
	inv_box.icon_state = "shirt"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_top
	inv_box.slot_id = ITEM_SLOT_TOP
	extra_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Правое ухо"
	inv_box.icon = ui_style_modular(ui_style)
	inv_box.icon_state = "ears_extra"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_ears_extra
	inv_box.slot_id = ITEM_SLOT_EARS_RIGHT // Sandstorm edit
	extra_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Запястья"
	inv_box.icon = ui_style_modular(ui_style)
	inv_box.icon_state = "wrists"
	inv_box.icon_full = "template"
	inv_box.screen_loc = ui_wrists
	inv_box.slot_id = ITEM_SLOT_WRISTS
	extra_inventory += inv_box

	inv_box = new /atom/movable/screen/inventory(null, src)
	inv_box.name = "Пояс"
	inv_box.icon = ui_style
	inv_box.icon_state = "belt"
	inv_box.icon_full = "template_small"
	inv_box.screen_loc = ui_belt
	inv_box.slot_id = ITEM_SLOT_BELT
	static_inventory += inv_box

	throw_icon = new /atom/movable/screen/throw_catch(null, src)
	throw_icon.icon = ui_style
	throw_icon.screen_loc = ui_drop_throw
	hotkeybuttons += throw_icon

	charge = new /atom/movable/screen/hunger/robotic(null, src)
	infodisplay += charge

	hunger = new /atom/movable/screen/hunger(null, src)
	infodisplay += hunger

	thirst = new /atom/movable/screen/thirst(null, src)
	infodisplay += thirst

	healths = new /atom/movable/screen/healths(null, src)
	healths.icon = ui_style_modular(ui_style, "health")
	infodisplay += healths

	healths_synth = new /atom/movable/screen/healths/robot(null, src)
	infodisplay += healths_synth

	staminas = new /atom/movable/screen/staminas(null, src)
	staminas.icon = ui_style_modular(ui_style, "stamina")
	infodisplay += staminas

	if(!CONFIG_GET(flag/disable_stambuffer))
		staminabuffer = new /atom/movable/screen/staminabuffer(null, src)
		staminabuffer.icon = ui_style_modular(ui_style, "stamina")
		infodisplay += staminabuffer
	//END OF CIT CHANGES

	healthdoll = new /atom/movable/screen/healthdoll(null, src)
	healthdoll.icon = ui_style_modular(ui_style, "health")
	infodisplay += healthdoll

	pull_icon = new /atom/movable/screen/pull(null, src)
	pull_icon.icon = ui_style
	pull_icon.update_icon()
	pull_icon.screen_loc = ui_pull_resist
	static_inventory += pull_icon

	lingchemdisplay = new /atom/movable/screen/ling/chems(null, src)
	infodisplay += lingchemdisplay

	lingstingdisplay = new /atom/movable/screen/ling/sting(null, src)
	infodisplay += lingstingdisplay

	devilsouldisplay = new /atom/movable/screen/devil/soul_counter(null, src)
	infodisplay += devilsouldisplay

	blood_display = new /atom/movable/screen/bloodsucker/blood_counter(null, src)	// Blood Volume
	infodisplay += blood_display

	vamprank_display = new /atom/movable/screen/bloodsucker/rank_counter(null, src)	// Bloodsucker Rank
	infodisplay += vamprank_display

	sunlight_display = new /atom/movable/screen/bloodsucker/sunlight_counter(null, src)	// Sunlight
	infodisplay += sunlight_display

	coolant_display = new /atom/movable/screen/synth/coolant_counter(null, src)	//Coolant & cooling efficiency readouts for Synths.
	infodisplay += coolant_display

	zone_select =  new /atom/movable/screen/zone_sel(null, src)
	zone_select.icon = ui_style
	zone_select.overlay_icon = ui_style_modular(ui_style, "zone")
	zone_select.update_icon()
	static_inventory += zone_select

	combo_display = new /atom/movable/screen/combo(null, src)
	infodisplay += combo_display

	for(var/atom/movable/screen/inventory/inv in (static_inventory + toggleable_inventory + extra_inventory)) // Sandstorm edit
		if(inv.slot_id)
			inv_slots[TOBITSHIFT(inv.slot_id) + 1] = inv
			inv.update_icon()

	ammo_counter = new /atom/movable/screen/ammo_counter(null, src) //BLUEMOON EDIT ADDITION
	infodisplay += ammo_counter //BLUEMOON EDIT ADDITION

	update_locked_slots()

/datum/hud/human/proc/assert_move_intent_ui(mob/living/carbon/human/owner = mymob, on_new = FALSE)
	var/atom/movable/screen/using
	// delete old ones
	var/list/atom/movable/screen/victims = list()
	victims += locate(/atom/movable/screen/mov_intent) in static_inventory
	victims += locate(/atom/movable/screen/sprintbutton) in static_inventory
	victims += locate(/atom/movable/screen/sprint_buffer) in static_inventory
	if(victims)
		static_inventory -= victims
		if(mymob?.client)
			mymob.client.screen -= victims
		QDEL_LIST(victims)

	// make new ones
	// walk/run
	using = new /atom/movable/screen/mov_intent(null, src)
	using.icon = tg_ui_icon_to_cit_ui(ui_style) // CIT CHANGE - overrides mov intent icon
	using.screen_loc = ui_movi
	using.update_icon()
	static_inventory += using
	if(!on_new)
		owner?.client?.screen += using

	if(!CONFIG_GET(flag/sprint_enabled))
		return

	// sprint button
	using = new /atom/movable/screen/sprintbutton(null, src)
	using.icon = tg_ui_icon_to_cit_ui(ui_style)
	using.icon_state = ((owner.combat_flags & COMBAT_FLAG_SPRINT_ACTIVE) ? "act_sprint_on" : "act_sprint")
	using.screen_loc = ui_movi
	static_inventory += using
	if(!on_new)
		owner?.client?.screen += using

	// same as above but buffer.
	sprint_buffer = new /atom/movable/screen/sprint_buffer(null, src)
	sprint_buffer.screen_loc = ui_sprintbufferloc
	static_inventory += sprint_buffer
	if(!on_new)
		// sprint_buffer, а не using: копипаста из блока выше клала на экран кнопку спринта
		// ВТОРОЙ раз, а сам буфер не попадал туда никогда.
		owner?.client?.screen |= sprint_buffer

/datum/hud/human/update_locked_slots()
	if(!mymob)
		return
	var/mob/living/carbon/human/H = mymob
	if(!istype(H) || !H.dna.species)
		return
	var/datum/species/S = H.dna.species
	for(var/atom/movable/screen/inventory/inv in (static_inventory + toggleable_inventory + extra_inventory)) // Sandstorm edit
		if(inv.slot_id)
			if((inv.slot_id in S.no_equip) || ((inv.slot_id == ITEM_SLOT_FEET || inv.slot_id == ITEM_SLOT_SOCKS) && HAS_TRAIT(H, TRAIT_NAGA_ANATOMY)))
				inv.alpha = 128
			else
				inv.alpha = initial(inv.alpha)

/datum/hud/human/hidden_inventory_update(mob/viewer)
	if(!mymob)
		return
	var/mob/living/carbon/human/H = mymob

	var/mob/screenmob = viewer || H

	if(screenmob.hud_used.inventory_shown && screenmob.hud_used.hud_shown)
		if(H.shoes)
			H.shoes.screen_loc = ui_shoes
			screenmob.client.screen += H.shoes
		if(H.gloves)
			H.gloves.screen_loc = ui_gloves
			screenmob.client.screen += H.gloves
		if(H.ears)
			H.ears.screen_loc = ui_ears
			screenmob.client.screen += H.ears
		if(H.glasses)
			H.glasses.screen_loc = ui_glasses
			screenmob.client.screen += H.glasses
		if(H.w_uniform)
			H.w_uniform.screen_loc = ui_iclothing
			screenmob.client.screen += H.w_uniform
		if(H.wear_suit)
			H.wear_suit.screen_loc = ui_oclothing
			screenmob.client.screen += H.wear_suit
		if(H.wear_mask)
			H.wear_mask.screen_loc = ui_mask
			screenmob.client.screen += H.wear_mask
		if(H.wear_neck)
			H.wear_neck.screen_loc = ui_neck
			screenmob.client.screen += H.wear_neck
		if(H.head)
			H.head.screen_loc = ui_head
			screenmob.client.screen += H.head
	else
		if(H.shoes)
			screenmob.client.screen -= H.shoes
		if(H.gloves)
			screenmob.client.screen -= H.gloves
		if(H.ears)
			screenmob.client.screen -= H.ears
		if(H.glasses)
			screenmob.client.screen -= H.glasses
		if(H.w_uniform)
			screenmob.client.screen -= H.w_uniform
		if(H.wear_suit)
			screenmob.client.screen -= H.wear_suit
		if(H.wear_mask)
			screenmob.client.screen -= H.wear_mask
		if(H.wear_neck)
			screenmob.client.screen -= H.wear_neck
		if(H.head)
			screenmob.client.screen -= H.head


// Sandstorm edit
/datum/hud/human/extra_inventory_update(mob/viewer)
	if(!istype(mymob, /mob/living/carbon/human))
		return
	var/mob/living/carbon/human/H = mymob

	var/mob/screenmob = viewer || H

	if(screenmob.hud_used.extra_shown && screenmob.hud_used.inventory_shown && screenmob.hud_used.hud_shown)
		if(H.ears_extra)
			H.ears_extra.screen_loc = ui_ears_extra
			screenmob.client.screen += H.ears_extra
		if(H.w_underwear)
			H.w_underwear.screen_loc = ui_boxers
			screenmob.client.screen += H.w_underwear
		if(H.w_socks)
			H.w_socks.screen_loc = ui_socks
			screenmob.client.screen += H.w_socks
		if(H.w_shirt)
			H.w_shirt.screen_loc = ui_shirt
			screenmob.client.screen += H.w_shirt
		if(H.w_top)
			H.w_top.screen_loc = ui_top
			screenmob.client.screen += H.w_top
		if(H.wrists)
			H.wrists.screen_loc = ui_wrists
			screenmob.client.screen += H.wrists
	else
		if(H.ears_extra)
			screenmob.client.screen -= H.ears_extra
		if(H.w_underwear)
			screenmob.client.screen -= H.w_underwear
		if(H.w_socks)
			screenmob.client.screen -= H.w_socks
		if(H.w_shirt)
			screenmob.client.screen -= H.w_shirt
		if(H.w_top)
			screenmob.client.screen -= H.w_top
		if(H.wrists)
			screenmob.client.screen -= H.wrists
//

/datum/hud/human/persistent_inventory_update(mob/viewer)
	if(!mymob)
		return
	..()
	var/mob/living/carbon/human/H = mymob

	var/mob/screenmob = viewer || H

	if(screenmob.hud_used)
		if(screenmob.hud_used.hud_shown)
			if(H.s_store)
				H.s_store.screen_loc = ui_sstore1
				screenmob.client.screen += H.s_store
			if(H.wear_id)
				H.wear_id.screen_loc = ui_id
				screenmob.client.screen += H.wear_id
			if(H.belt)
				H.belt.screen_loc = ui_belt
				screenmob.client.screen += H.belt
			if(H.back)
				H.back.screen_loc = ui_back
				screenmob.client.screen += H.back
			if(H.l_store)
				H.l_store.screen_loc = ui_storage1
				screenmob.client.screen += H.l_store
			if(H.r_store)
				H.r_store.screen_loc = ui_storage2
				screenmob.client.screen += H.r_store
		else
			if(H.s_store)
				screenmob.client.screen -= H.s_store
			if(H.wear_id)
				screenmob.client.screen -= H.wear_id
			if(H.belt)
				screenmob.client.screen -= H.belt
			if(H.back)
				screenmob.client.screen -= H.back
			if(H.l_store)
				screenmob.client.screen -= H.l_store
			if(H.r_store)
				screenmob.client.screen -= H.r_store

	if(hud_version != HUD_STYLE_NOHUD)
		for(var/obj/item/I in H.held_items)
			I.screen_loc = ui_hand_position(H.get_held_index_of_item(I))
			screenmob.client.screen += I
	else
		for(var/obj/item/I in H.held_items)
			I.screen_loc = null
			screenmob.client.screen -= I


/mob/living/carbon/human/verb/toggle_hotkey_verbs()
	set category = "OOC"
	set name = "Toggle hotkey buttons"
	set desc = "This disables or enables the user interface buttons which can be used with hotkeys."

	if(hud_used.hotkey_ui_hidden)
		client.screen += hud_used.hotkeybuttons
		hud_used.hotkey_ui_hidden = FALSE
	else
		client.screen -= hud_used.hotkeybuttons
		hud_used.hotkey_ui_hidden = TRUE
