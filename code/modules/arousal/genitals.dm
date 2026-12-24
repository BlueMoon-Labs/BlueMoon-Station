/obj/item/organ/genital
	color = "#fcccb3"
	w_class = WEIGHT_CLASS_SMALL
	organ_flags = ORGAN_NO_DISMEMBERMENT|ORGAN_EDIBLE|HAS_EQUIPMENT //Maay edit it for other genitals later
	processes_on_life = FALSE //on_life() ниже - пустой return
	var/shape
	var/sensitivity = 1 // wow if this were ever used that'd be cool but it's not but i'm keeping it for my unshit code
	var/genital_flags //see citadel_defines.dm
	var/masturbation_verb = "стимулировать"
	var/orgasm_verb = "cumming" //present continous
	var/arousal_verb = "You feel aroused"
	var/unarousal_verb = "You no longer feel aroused"
	var/fluid_transfer_factor = 0 //How much would a partner get in them if they climax using this?
	var/size = 2 //can vary between num or text, just used in icon_state strings
	var/datum/reagent/fluid_id = null
	var/fluid_max_volume = 50
	var/fluid_efficiency = 1 // not being used. consider deleting or implementing it.
	var/fluid_rate = CUM_RATE
	var/fluid_mult = 1
	var/last_orgasmed = 0
	var/aroused_state = FALSE //Boolean used in icon_state strings
	var/obj/item/organ/genital/linked_organ
	var/linked_organ_slot //used for linking an apparatus' organ to its other half on update_link().
	var/layer_index = GENITAL_LAYER_INDEX //Order should be very important. FIRST vagina, THEN testicles, THEN penis, as this affects the order they are rendered in.

/obj/item/organ/genital/Initialize(mapload, do_update = TRUE)
	. = ..()
	if(do_update)
		update()

/obj/item/organ/genital/Destroy()
	if(linked_organ?.linked_organ == src)
		linked_organ.linked_organ = null
	linked_organ = null
	. = ..()

/obj/item/organ/genital/on_life()
	return

/obj/item/organ/genital/proc/set_aroused_state(new_state,cause = "manual toggle")
	if(!(genital_flags & GENITAL_CAN_AROUSE))
		return FALSE
	if(!((HAS_TRAIT(owner,TRAIT_PERMABONER) && !new_state) || HAS_TRAIT(owner,TRAIT_NEVERBONER) && new_state))
		aroused_state = new_state
	if(cause)
		owner.log_message("[src]'s arousal was [new_state ? "enabled" : "disabled"] due to [cause]", LOG_EMOTE)
	return aroused_state

/obj/item/organ/genital/proc/update()
	if(QDELETED(src))
		return
	update_size()
	update_appearance()
	if(genital_flags & UPDATE_OWNER_APPEARANCE && owner && ishuman(owner))
		var/mob/living/carbon/human/H = owner
		H.update_genitals()
	if(linked_organ_slot || (linked_organ && !owner))
		update_link()

//exposure and through-clothing code
/mob/living/carbon
	var/list/exposed_genitals = list() //Keeping track of them so we don't have to iterate through every genitalia and see if exposed

/obj/item/organ/genital/proc/is_exposed()
	if(!owner || genital_flags & (GENITAL_INTERNAL|GENITAL_HIDDEN))
		return FALSE
	/* skyrat edit
	if(genital_flags & GENITAL_UNDIES_HIDDEN && ishuman(owner))
		var/mob/living/carbon/human/H = owner
		if(!(NO_UNDERWEAR in H.dna.species.species_traits))
			var/datum/sprite_accessory/underwear/top/T = H.hidden_undershirt ? null : GLOB.undershirt_list[H.undershirt]
			var/datum/sprite_accessory/underwear/bottom/B = H.hidden_underwear ? null : GLOB.underwear_list[H.underwear]
			if(zone == BODY_ZONE_CHEST ? (T?.covers_chest || B?.covers_chest) : (T?.covers_groin || B?.covers_groin))
				return FALSE
	*/
	if(genital_flags & GENITAL_THROUGH_CLOTHES)
		return TRUE

	switch(zone) //update as more genitals are added
		if(BODY_ZONE_CHEST)
			return owner.is_chest_exposed()
		if(BODY_ZONE_PRECISE_GROIN)
			return owner.is_groin_exposed()

/obj/item/organ/genital/proc/toggle_visibility(visibility, update = TRUE)
	if(visibility != GEN_ALLOW_EGG_STUFFING)
		genital_flags &= ~(GENITAL_THROUGH_CLOTHES|GENITAL_HIDDEN|GENITAL_UNDIES_HIDDEN)
	if(owner)
		owner.exposed_genitals -= src
	// update = FALSE ставят исключительно вызовы из get_features(), то есть переприменение
	// уже сохранённых в ДНК настроек, а не действие игрока. Раньше и они писали в LOG_EMOTE:
	// в прод-раунде это дало 4217 строк из 14284 (29.5% game.log), причём все с "*no key*",
	// потому что писались они в основном на превью-манекенах.
	var/log_action = update && owner
	switch(visibility)
		if(GEN_VISIBLE_ALWAYS)
			genital_flags |= GENITAL_THROUGH_CLOTHES
			if(owner)
				if(log_action)
					owner.log_message("Exposed their [name]",LOG_EMOTE)
				owner.exposed_genitals += src
		if(GEN_VISIBLE_NO_CLOTHES)
			if(log_action)
				owner.log_message("Hid their [name] under clothes only",LOG_EMOTE)
		if(GEN_VISIBLE_NO_UNDIES)
			genital_flags |= GENITAL_UNDIES_HIDDEN
			if(log_action)
				owner.log_message("Hid their [name] under underwear",LOG_EMOTE)
		if(GEN_VISIBLE_NEVER)
			genital_flags |= GENITAL_HIDDEN
			if(log_action)
				owner.log_message("Hid their [name] completely",LOG_EMOTE)
		if(GEN_ALLOW_EGG_STUFFING)
			TOGGLE_BITFIELD(genital_flags, GENITAL_CAN_STUFF)
			if(log_action)
				owner.log_message("Allowed toys and egg stuffing in their [name]",LOG_EMOTE)

	if(update && owner && ishuman(owner)) //recast to use update genitals proc
		var/mob/living/carbon/human/H = owner
		H.update_genitals()

/obj/item/organ/genital/proc/pick_cum_overlay()
	var/result = pick(CUM_STATES_NEUTRAL)

	if(istype(src, /obj/item/organ/genital/penis) || istype(src, /obj/item/organ/genital/testicles))
		var/obj/item/organ/genital/testicles/balls
		if(istype(src, /obj/item/organ/genital/testicles))
			balls = src
		else if(istype(linked_organ, /obj/item/organ/genital/testicles))
			balls = linked_organ

		if(!balls)
			return result

		var/list/states = CUM_STATES
		for(var/i in 1 to states.len) // Делаем список с весом
			var/key = states[i]
			states -= key
			states[key] = 1

		var/const/state_large = "cum_large" // Подменяем вес у state_large в зависимости от размера (Такая оригинальная логика была)
		if(state_large in states)
			if(balls.size < BALLS_SIZE_3)
				states -= state_large
			else if(balls.size == BALLS_SIZE_3)
				states[state_large] = 4
			else
				states[state_large] = 10

		result = pickweight(states) // Выбираем state

	return result

/mob/living/carbon/verb/toggle_genitals()
	set category = "IC"
	set name = "Expose/Hide genitals"
	set desc = "Allows you to toggle which genitals should show through clothes or not."

	if(stat != CONSCIOUS)
		to_chat(usr, "<span class='warning'>You can toggle genitals visibility right now...</span>")
		return

	var/list/genital_list = list()
	for(var/obj/item/organ/genital/G in internal_organs)
		if(!(G.genital_flags & GENITAL_INTERNAL))
			genital_list += G
	if(!genital_list.len) //There is nothing to expose
		return
	//Full list of exposable genitals created
	var/obj/item/organ/genital/picked_organ
	picked_organ = tgui_input_list(src, "Выберите гениталии, которые нужно обнажить или скрыть.", "Видимость гениталий", (getorganslot(ORGAN_SLOT_ANUS) ? genital_list : genital_list + list("anus")), localize = list("anus"))
	if(picked_organ && (picked_organ in internal_organs))
		var/picked_visibility = tgui_input_list(src, "Выберите режим видимости.", "Видимость гениталий", GLOB.genitals_visibility_toggles)
		if(picked_visibility && picked_organ && (picked_organ in internal_organs))
			picked_organ.toggle_visibility(picked_visibility)

	if(picked_organ == "anus" && !getorganslot(ORGAN_SLOT_ANUS))
		var/picked_visibility = tgui_input_list(src, "Chose visibility setting", "Expose/Hide genitals", GLOB.genitals_visibility_toggles - list(GEN_VISIBLE_NO_CLOTHES))
		anus_toggle_visibility(picked_visibility)
	return

/mob/living/carbon/proc/anus_toggle_visibility(visibility)
	switch(visibility)
		if(GEN_VISIBLE_ALWAYS)
			anus_exposed = TRUE
			log_message("Exposed their anus", LOG_EMOTE)
		if(GEN_VISIBLE_NO_UNDIES)
			anus_exposed = FALSE
			log_message("Hid their anus under underwear", LOG_EMOTE)
		else
			anus_exposed = -1
			log_message("Hid their anus completely", LOG_EMOTE)

/mob/living/carbon/verb/toggle_arousal_state()
	set category = "IC"
	set name = "Toggle genital arousal"
	set desc = "Allows you to toggle which genitals are showing signs of arousal."
	var/list/genital_list = list()
	for(var/obj/item/organ/genital/G in internal_organs)
		if(G.genital_flags & GENITAL_CAN_AROUSE)
			genital_list += G
	if(!genital_list.len) //There's nothing that can show arousal
		return
	var/obj/item/organ/genital/picked_organ
	picked_organ = tgui_input_list(src, "Выберите гениталии для переключения возбуждения.", "Возбуждение гениталий", genital_list, null)
	if(picked_organ)
		if(istype(picked_organ, /obj/item/organ/genital/penis))
			//SPLURT edit
			if(CHECK_BITFIELD(picked_organ.genital_flags, GENITAL_CHASTENED))
				to_chat(src, "<span class='userlove'>Your [pick(GLOB.dick_nouns)] twitches against its cage!</span>")
				return
			if(CHECK_BITFIELD(picked_organ.genital_flags, GENITAL_IMPOTENT))
				to_chat(src, "<span class='userlove'>Your [pick(GLOB.dick_nouns)] simply won't go up!</span>")
				return
			//
		var/original_state = picked_organ.aroused_state
		picked_organ.set_aroused_state(!picked_organ.aroused_state)
		if(original_state != picked_organ.aroused_state)
			to_chat(src,"<span class='userlove'>[picked_organ.aroused_state ? picked_organ.arousal_verb : picked_organ.unarousal_verb].</span>")
		else
			to_chat(src,"<span class='userlove'>You can't make that genital [picked_organ.aroused_state ? "unaroused" : "aroused"]!</span>")
		picked_organ.update_appearance()
		if(ishuman(src))
			var/mob/living/carbon/human/human = src
			human.update_genitals()
	return


/obj/item/organ/genital/proc/modify_size(modifier, min = -INFINITY, max = INFINITY)
	fluid_max_volume += modifier*2.5
	fluid_rate += modifier/10
	return

/obj/item/organ/genital/proc/update_size()
	return

/obj/item/organ/genital/proc/update_appearance_genitals()
	if(!owner || owner.stat == DEAD)
		aroused_state = FALSE

/obj/item/organ/genital/proc/generate_fluid(datum/reagents/R)
	if(!R)
		return FALSE
	// Testicles own the finite reserve, even when the emitting organ is a penis.
	var/obj/item/organ/genital/testicles/producer
	if(istype(src, /obj/item/organ/genital/testicles))
		producer = src
	else if(istype(linked_organ, /obj/item/organ/genital/testicles))
		producer = linked_organ
	if(producer)
		R.clear_reagents()
		R.maximum_volume = max(0, producer.fluid_max_volume)
		return producer.transfer_ejaculate(R) > 0
	var/amount = get_fluid()
	R.clear_reagents()
	if(fluid_id)
		R.maximum_volume = fluid_max_volume
		R.add_reagent(fluid_id,amount, owner?.get_blood_data())
	else if(linked_organ?.fluid_id)
		R.maximum_volume = linked_organ.fluid_max_volume
		R.add_reagent(linked_organ.fluid_id,amount, owner?.get_blood_data())
	return TRUE

/obj/item/organ/genital/proc/update_link()
	if(owner)
		if(linked_organ)
			return FALSE
		linked_organ = owner.getorganslot(linked_organ_slot)
		if(linked_organ)
			linked_organ.linked_organ = src
			linked_organ.upon_link()
			upon_link()
			return TRUE
	if(linked_organ)
		linked_organ.linked_organ = null
		linked_organ = null
	return FALSE

//post organ duo making arrangements.
/obj/item/organ/genital/proc/upon_link()
	return

/obj/item/organ/genital/Insert(mob/living/carbon/M, special = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(.)
		update()
		RegisterSignal(owner, COMSIG_MOB_DEATH, PROC_REF(update_appearance_genitals))
		if(genital_flags & GENITAL_THROUGH_CLOTHES)
			owner.exposed_genitals += src

/obj/item/organ/genital/Remove(special = FALSE)
	. = ..()
	var/mob/living/carbon/C = .
	update()
	if(!C)
		return
	//чистим список и на удаляющемся владельце (QDEL_LIST органов в carbon/Destroy):
	//иначе зависший в GC моб вечно держит удалённый орган в exposed_genitals
	C.exposed_genitals -= src
	UnregisterSignal(C, COMSIG_MOB_DEATH)
	if(!QDELETED(C))
		if(genital_flags & UPDATE_OWNER_APPEARANCE && ishuman(C))
			var/mob/living/carbon/human/H = .
			H.update_genitals()

//proc to give a player their genitals and stuff when they log in
///Тип генитального органа -> признак ДНК, который его включает. Порядок важен:
///парные органы (вагина/матка, член/яйца, попа/анус) связываются через
///update_link() и рассчитывают на эту последовательность создания.
GLOBAL_LIST_INIT(genital_type_dna_features, list(
	/obj/item/organ/genital/vagina = "has_vag",
	/obj/item/organ/genital/womb = "has_womb",
	/obj/item/organ/genital/testicles = "has_balls",
	/obj/item/organ/genital/breasts = "has_breasts",
	/obj/item/organ/genital/penis = "has_cock",
	/obj/item/organ/genital/butt = "has_butt",
	/obj/item/organ/genital/belly = "has_belly",
	/obj/item/organ/genital/anus = "has_anus",
))

///То же соответствие, но по слоту органа - выводится из genital_type_dna_features.
GLOBAL_LIST_EMPTY(genital_slot_dna_features)

/proc/get_genital_slot_dna_features()
	if(!length(GLOB.genital_slot_dna_features))
		for(var/obj/item/organ/genital/genital_type as anything in GLOB.genital_type_dna_features)
			GLOB.genital_slot_dna_features[initial(genital_type.slot)] = GLOB.genital_type_dna_features[genital_type]
	return GLOB.genital_slot_dna_features

/mob/living/carbon/human/proc/give_genitals(clean = FALSE)//clean will remove all pre-existing genitals. proc will then give them any genitals that are enabled in their DNA
	var/no_genitals = (NOGENITALS in dna.species.species_traits)
	var/list/kept_genitals
	if(clean)
		// Раньше комплект безусловно сносился и создавался заново. Каждый Remove
		// и каждый Insert тянет за собой полный update_genitals(), то есть один
		// clean = до десяти перерисовок гениталий; на превью персонажа это
		// повторялось на КАЖДЫЙ клик в меню настройки (251 вызов за 10 минут =
		// 1261 создание и 1254 удаления органов). Сносим только то, чего по ДНК
		// быть не должно, уцелевшим подтягиваем признаки, а перерисовку делаем
		// один раз в конце.
		var/list/slot_features = get_genital_slot_dna_features()
		//обход по копии: qdel органа вычищает его из internal_organs, а правка
		//списка прямо в цикле по нему сдвигает хвост и пропускает следующий
		//элемент - и старый безусловный снос комплекта страдал тем же
		for(var/obj/item/organ/genital/genital in internal_organs.Copy())
			var/feature_key = slot_features[genital.slot]
			if(no_genitals || !feature_key || !dna.features[feature_key])
				qdel(genital)
				continue
			LAZYADD(kept_genitals, genital)
	if(no_genitals)
		return
	for(var/genital_type in GLOB.genital_type_dna_features)
		if(dna.features[GLOB.genital_type_dna_features[genital_type]])
			give_genital(genital_type)
	if(!LAZYLEN(kept_genitals))
		return
	for(var/obj/item/organ/genital/genital as anything in kept_genitals)
		genital.get_features(src)
		genital.update_size()
		genital.update_appearance()
		if(genital.linked_organ_slot)
			genital.update_link()
	update_genitals()

/mob/living/carbon/human/proc/give_genital(obj/item/organ/genital/G)
	if(!dna || (NOGENITALS in dna.species.species_traits) || getorganslot(initial(G.slot)))
		return FALSE
	G = new G(null, FALSE)
	G.get_features(src)
	G.Insert(src)
	return G

/obj/item/organ/genital/proc/get_features(mob/living/carbon/human/H)
	return

/obj/item/organ/genital/get_examine_string(mob/user, thats)
	. = desc
	if(contents.len)
		var/list/item_names = list()
		for(var/obj/item/I as anything in contents)
			if(istype(I))
				var/datum/component/genital_equipment/GE = I.GetComponent(/datum/component/genital_equipment)
				if(GE && !GE.hidden_inside_flag)
					item_names += I.name
		if(!isemptylist(item_names))
			var/tooltip_content = "[ru_name_capital] имеет: [item_names.Join(", ")]"
			. += " [span_tooltip(tooltip_content, "\[+\]", "", "bold", "color:#ff42a6")]"

// Справочники форм общие для отрисовки, редактора и загрузки рисунков.
/proc/genital_sprite_lists()
	var/static/list/shapes
	if(shapes)
		return shapes
	shapes = list(
		ORGAN_SLOT_PENIS = GLOB.cock_shapes_list,
		ORGAN_SLOT_TESTICLES = GLOB.balls_shapes_list,
		ORGAN_SLOT_VAGINA = GLOB.vagina_shapes_list,
		ORGAN_SLOT_BREASTS = GLOB.breasts_shapes_list,
		ORGAN_SLOT_BUTT = GLOB.butt_shapes_list,
		ORGAN_SLOT_BELLY = GLOB.belly_shapes_list,
		ORGAN_SLOT_ANUS = GLOB.anus_shapes_list,
	)
	return shapes

/mob/living/carbon/human/proc/update_genitals()
	render_genital_overlays()

/mob/living/carbon/human/proc/render_genital_overlays(obj/item/organ/genital/edit_organ, list/editable)
	if(QDELETED(src))
		return
	var/static/list/relevant_layers = list("[GENITALS_BEHIND_LAYER]" = "BEHIND", "[GENITALS_FRONT_LAYER]" = "FRONT")
	var/static/list/layers_num
	if(!layers_num)
		for(var/L in relevant_layers)
			LAZYSET(layers_num, L, text2num(L))
	for(var/L in relevant_layers) //Less hardcode
		remove_overlay(layers_num[L])
	remove_overlay(GENITALS_EXPOSED_LAYER)
	remove_overlay(GENITAL_EFFECT_LAYER)
	if(!LAZYLEN(internal_organs) || ((NOGENITALS in dna.species.species_traits) && !genital_override) || HAS_TRAIT(src, TRAIT_HUSK))
		return

	//start scanning for genitals

	var/list/gen_index[GENITAL_LAYER_INDEX_LENGTH]
	var/list/genitals_to_add
	var/list/fully_exposed
	var/obj/item/clothing/under/uniform = (wear_suit?.flags_inv & HIDEJUMPSUIT) ? null : astype(w_uniform, /obj/item/clothing/under)
	for(var/obj/item/organ/genital/G in internal_organs)
		//SPLURT edit
		if(CHECK_BITFIELD(G.genital_flags, GENITAL_CHASTENED)) //Checks if the genital's chastened
			continue
		if(G == edit_organ || G.is_exposed() || is_genital_forced_visible(G.slot))
			LAZYADD(gen_index[G.layer_index], G)
	if(has_strapon() == HAS_EXPOSED_GENITAL)
		LAZYADD(gen_index[PENIS_LAYER_INDEX], get_strapon())
	for(var/L in gen_index)
		if(L) //skip nulls
			LAZYADD(genitals_to_add, L)
	if(!genitals_to_add)
		return
	var/mutant_string
	var/forced_by_hardlight
	var/list/shapes = genital_sprite_lists()
	var/list/paintings = dna.features["appearance_paint"]
	//Now we added all genitals that aren't internal and should be rendered
	//start applying overlays
	for(var/layer in relevant_layers)
		var/list/standing = list()
		var/layertext = relevant_layers[layer]
		for(var/A in genitals_to_add)
			if(istype(A, /obj/item/clothing/underwear/briefs/strapon))
				var/obj/item/clothing/underwear/briefs/strapon/strapon = A
				if(!strapon.attached_dildo)
					continue
				//BLUEMOON EDIT START
				var/datum/sprite_accessory/S = GLOB.cock_shapes_list[GLOB.dildo_shape_to_cock_shape[strapon.attached_dildo.dildo_shape]]
				mutant_string = S.mutant_part_string
				forced_by_hardlight = is_genital_forced_visible(mutant_string)
				var/mutable_appearance/genital_overlay = mutable_appearance(S.icon, layer = -layer)
				genital_overlay.color = strapon.attached_dildo.color
				genital_overlay.icon_state = "[ORGAN_SLOT_PENIS]_[S.icon_state]_[strapon.attached_dildo.dildo_size]_[1]_[layertext]"
				genital_overlay.alpha = strapon.attached_dildo.alpha
				//BLUEMOON EDIT END
				// dirty fix to render the dildo above the strap
				if(strapon.is_exposed())
					genital_overlay.layer = -GENITALS_EXPOSED_LAYER
					dna.species.update_overlay_by_key(mutant_string, src, genital_overlay)
					LAZYADD(fully_exposed, genital_overlay)
				else
					genital_overlay.layer = -layers_num[layer]

					standing += genital_overlay
				continue

			var/obj/item/organ/genital/G = A
			var/datum/sprite_accessory/S = shapes[G.slot]?[G.shape]
			var/size = G.size_to_state()

			if(!S || S.icon_state == "none")
				continue

			// BLUEMOON ADD
			var/suffix = ""
			if(istype(G, /obj/item/organ/genital/breasts) \
				&& dna.features["breasts_sprite_variant"] == "Old" \
				&& S?.icon_state == "pair")
				suffix = "old_"
			// BLUEMOON ADD

			mutant_string = S.mutant_part_string
			forced_by_hardlight = is_genital_forced_visible(mutant_string)
			var/aroused_state = G.aroused_state && S.alt_aroused
			var/accessory_icon = S.icon
			var/do_center = S.center
			var/dim_x = S.dimension_x
			var/dim_y = S.dimension_y
			var/use_taur = S.taur_icon && S.uses_taur_icon(dna.features, (G.genital_flags & GENITAL_CAN_TAUR) && dna.species.mutant_bodyparts["taur"])
			if(use_taur)
				accessory_icon = S.taur_icon
				do_center = TRUE
				dim_x = S.taur_dimension_x
				dim_y = S.taur_dimension_y

			var/use_skintone = dna.species.use_skintones && !dna.skin_tone_override
			var/overlay_state
			// Ручной размер может иметь спрайт только для одного варианта окраски или слоя.
			if(G.type == /obj/item/organ/genital/penis && istext(size))
				var/datum/sprite_accessory/penis/penis_part = S
				overlay_state = penis_part.get_visible_sprite_state(size, use_taur, use_skintone, aroused_state, layertext)
				if(!overlay_state)
					continue
			else
				overlay_state = "[G.slot]_[S.icon_state]_[suffix][size][use_skintone ? "_s" : ""]_[aroused_state]_[layertext]"

			var/mutable_appearance/genital_overlay = mutable_appearance(accessory_icon, overlay_state, layer = -layers_num[layer])
			if(do_center)
				genital_overlay = center_image(genital_overlay, dim_x, dim_y)

			// Редактор всегда получает исходный спрайт, независимо от надетой формы.
			var/icon/uniform_mask = G != edit_organ ? uniform?.get_genital_mask(G.slot, accessory_icon, overlay_state) : null
			if(uniform_mask)
				genital_overlay.icon = uniform_mask
				genital_overlay.icon_state = ""
			else if(dna.species.use_skintones && dna.features["genitals_use_skintone"])
				genital_overlay.color = SKINTONE2HEX(skin_tone)
			else
				switch(S.color_src)
					if("cock_color")
						genital_overlay.color = "#[dna.features["cock_color"]]"
					if("balls_color")
						genital_overlay.color = "#[dna.features["balls_color"]]"
					if("breasts_color")
						genital_overlay.color = "#[dna.features["breasts_color"]]"
					if("vag_color")
						genital_overlay.color = "#[dna.features["vag_color"]]"
					if("butt_color")
						genital_overlay.color = "#[dna.features["butt_color"]]"
					if("belly_color")
						genital_overlay.color = "#[dna.features["belly_color"]]"
					if("anus_color")
						genital_overlay.color = "#[dna.features["anus_color"]]"

			// BLUEMOON ADD
			var/mutable_appearance/nipples_overlay
			if(!uniform_mask && istype(G, /obj/item/organ/genital/breasts) \
				&& dna.features["breasts_nipples"] \
				&& dna.features["breasts_sprite_variant"] != "Old" \
				&& S.icon_state == "pair" \
				&& size != "плоского")
				nipples_overlay = mutable_appearance(accessory_icon, layer = -layers_num[layer])
				if(do_center)
					nipples_overlay = center_image(nipples_overlay, dim_x, dim_y)
				nipples_overlay.color = "#[dna.features["breasts_nipples_color"]]"
				nipples_overlay.icon_state = "nipples_[S.icon_state]_[size]_[aroused_state]_[layertext]"

			// В редакторе отдаём исходные слои отдельно от фона, без рисунка и свечения.
			if(G == edit_organ)
				if(!icon_exists(accessory_icon, overlay_state))
					continue
				editable += genital_overlay
				if(nipples_overlay && icon_exists(accessory_icon, nipples_overlay.icon_state))
					editable += nipples_overlay
				continue
			if(!uniform_mask && length(paintings))
				var/list/paint = paintings[genital_paint_key(G.slot, aroused_state)]
				if(paint && appearance_paint_matches(paint, src, G.shape))
					apply_genital_paint(genital_overlay, nipples_overlay, paint)
			// BLUEMOON ADD

			// Check if the flag is on, or the genitals are exposed with no uniform on (except for gear harness)
			var/should_promote = (G.genital_flags & GENITAL_THROUGH_CLOTHES) || forced_by_hardlight || (G.is_exposed() && !(w_uniform && !istype(w_uniform, /obj/item/clothing/under/misc/gear_harness)))
			// Keep the genital rendered but hidden if player is wearing underwear that got a keep_genitals_below flag on a specific genital
			if(G.is_exposed() && !(G.genital_flags & GENITAL_THROUGH_CLOTHES))
				var/obj/item/clothing/under_check
				if(G.zone == BODY_ZONE_PRECISE_GROIN)
					if(w_shirt && (w_shirt.body_parts_covered | GROIN))	// Makes sure that exposed genitals aren't drawn on top of long shirts, such as sweaters
						under_check = (istype(w_shirt, /obj/item/clothing) ? w_shirt : null)
					else
						under_check = (istype(w_underwear, /obj/item/clothing) ? w_underwear : null)
				else if(G.zone == BODY_ZONE_CHEST)
					under_check = (istype(w_shirt, /obj/item/clothing) ? w_shirt : null)
					if(!under_check?.keep_genitals_below)
						under_check = astype(w_top, /obj/item/clothing)

				if(under_check && under_check.keep_genitals_below)
					should_promote = FALSE

			// If a genital is exposed, we give it GENITALS_EXPOSED_LAYER when these conditions are true:
			// Always GENITAL_THROUGH_CLOTHES flag is on AND/OR worn uniform and related underwear(if any) got the keep_genitals_underneath as FALSE (TRUE by default)
			// Otherwise we keep it on GENITALS_FRONT_LAYER (below clothes)
			// This way, if needed, genitals can still be rendered underneath uniform that doesn't cover them
			// Or underneath underwear that doesn't cover them and got the keep_genitals_below flag on
			// This makes sure that genitals, when they are TRULY exposed, are not covered by shoes and shit
			// While still keeping the option to render them underneath the clothing when needed
			if(layers_num[layer] == GENITALS_FRONT_LAYER && should_promote)
				genital_overlay.layer = -GENITALS_EXPOSED_LAYER
				if(G.slot == ORGAN_SLOT_BREASTS && show_bra_over_clothes())
					genital_overlay.layer = -EXPOSED_BREASTS_LAYER
				dna.species.update_overlay_by_key(mutant_string, src, genital_overlay)
				LAZYADD(fully_exposed, genital_overlay)
				if(has_emissive_part(dna.features, G.slot))
					var/mutable_appearance/genital_emissive = emissive_copy(genital_overlay, offset_spokesman = src)
					LAZYADD(fully_exposed, genital_emissive)
				// BLUEMOON ADD
				if(nipples_overlay)
					nipples_overlay.layer = genital_overlay.layer
					LAZYADD(fully_exposed, nipples_overlay)
					if(has_emissive_part(dna.features, G.slot))
						LAZYADD(fully_exposed, emissive_copy(nipples_overlay, offset_spokesman = src))
			else
				// Передняя часть покрытия лежит поверх формы, задняя остаётся за руками.
				genital_overlay.layer = (uniform_mask && layers_num[layer] == GENITALS_FRONT_LAYER) ? -DRESS_LAYER : -layers_num[layer]
				standing += genital_overlay
				if(has_emissive_part(dna.features, G.slot))
					var/mutable_appearance/genital_emissive = emissive_copy(genital_overlay, offset_spokesman = src)
					standing += genital_emissive
				// BLUEMOON ADD
				if(nipples_overlay)
					nipples_overlay.layer = -layers_num[layer]
					standing += nipples_overlay
					if(has_emissive_part(dna.features, G.slot))
						standing += emissive_copy(nipples_overlay, offset_spokesman = src)

		if(LAZYLEN(standing))
			overlays_standing[layers_num[layer]] = standing

	if(LAZYLEN(fully_exposed))
		overlays_standing[GENITALS_EXPOSED_LAYER] = fully_exposed
		apply_overlay(GENITALS_EXPOSED_LAYER)
		apply_overlay(GENITAL_EFFECT_LAYER)

	for(var/L in relevant_layers)
		apply_overlay(layers_num[L])

//Checks to see if organs are new on the mob, and changes their colours so that they don't get crazy colours.
/mob/living/carbon/human/proc/emergent_genital_call()
	if(!client.prefs.arousable)
		return FALSE

	var/organCheck = locate(/obj/item/organ/genital) in internal_organs
	var/breastCheck = getorganslot(ORGAN_SLOT_BREASTS)
	var/willyCheck = getorganslot(ORGAN_SLOT_PENIS)
	var/buttCheck = getorganslot(ORGAN_SLOT_BUTT)
	var/ballCheck = getorganslot(ORGAN_SLOT_TESTICLES)
	var/bellyCheck = getorganslot(ORGAN_SLOT_BELLY)
	var/anusCheck = getorganslot(ORGAN_SLOT_ANUS)

	if(organCheck == FALSE)
		if(ishuman(src) && dna.species.use_skintones)
			dna.features["genitals_use_skintone"] = TRUE
		if(dna.species.fixed_mut_color)
			dna.features["cock_color"] = "[dna.species.fixed_mut_color]"
			dna.features["breasts_color"] = "[dna.species.fixed_mut_color]"
			dna.features["butt_color"] = "[dna.species.fixed_mut_color]"
			dna.features["testicles_color"] = "[dna.species.fixed_mut_color]"
			dna.features["belly_color"] = "[dna.species.fixed_mut_color]"
			dna.features["anus_color"] = "[dna.species.fixed_mut_color]"
			return
		//So people who haven't set stuff up don't get rainbow surprises.
		dna.features["cock_color"] = "[dna.features["mcolor"]]"
		dna.features["breasts_color"] = "[dna.features["mcolor"]]"
		dna.features["butt_color"] = "[dna.features["mcolor"]]"
		dna.features["testicles_color"] = "[dna.features["mcolor"]]"
		dna.features["belly_color"] = "[dna.features["mcolor"]]"
		dna.features["anus_color"] = "[dna.features["mcolor"]]"
	else //If there's a new organ, make it the same colour.
		if(breastCheck == FALSE)
			dna.features["breasts_color"] = dna.features["cock_color"]
		else if (willyCheck == FALSE)
			dna.features["cock_color"] = dna.features["breasts_color"]
		else if (buttCheck == FALSE)
			dna.features["butt_color"] = dna.features["butt_color"]
		else if (ballCheck == FALSE)
			dna.features["testicles_color"] = dna.features["testicles_color"]
		else if (bellyCheck == FALSE)
			dna.features["belly_color"] = dna.features["belly_color"]
		else if (anusCheck)
			dna.features["anus_color"] = dna.features["butt_color"]
	return TRUE
