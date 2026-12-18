/mob/living/carbon/human/examine(mob/user, silent = FALSE)
//this is very slightly better than it was because you can use it more places. still can't do \his[src] though.
	var/shown_name = examine_shown_name(user)
	var/anonymous = is_gender_obscured(user)
	var/t_on = anonymous ? "Он" : ru_who(TRUE)
	var/t_ego = anonymous ? "его" : ru_ego()
	var/t_nego = anonymous ? "него" : ru_nego()
	var/t_emu = anonymous ? "Ему" : ru_emu(TRUE)
	var/t_a = anonymous ? "" : ru_a()

	var/list/special_lines = list() // сведения вампиров и вассалов
	var/list/equip_slots = list()
	var/list/body_lines = list()
	var/list/trait_lines = list() // common_trait_examine
	var/list/lewd_lines = list() // интимные описания
	var/list/hud_lines = list()
	var/list/hud_hidden_lines = list() // вторичное, уходит под спойлер

	var/skipface = (wear_mask && (wear_mask.flags_inv & HIDEFACE)) || (head && (head.flags_inv & HIDEFACE))

	var/vampDesc = ReturnVampExamine(user) // Vamps recognize the names of other vamps.
	var/vassDesc = ReturnVassalExamine(user) // Vassals recognize each other's marks.
	if (vampDesc != "") // If we don't do it this way, we add a blank space to the string...something to do with this -->  . += ""
		special_lines += vampDesc
	if (vassDesc != "")
		special_lines += vassDesc

	var/collar_tagname = ""
	if(istype(wear_neck, /obj/item/clothing/neck/petcollar))
		var/obj/item/clothing/neck/petcollar/collar = wear_neck
		if(collar.tagname)
			collar_tagname = " \[[html_encode(collar.tagname)]\]"
	var/id_card_callsign_name = ""
	if(istype(wear_id?.GetID(), /obj/item/card/id/callsign))
		var/obj/item/card/id/callsign/callsign_id = wear_id?.GetID()
		if(callsign_id.callsign)
			id_card_callsign_name = " \[[html_encode(callsign_id.callsign)]\]"
	var/identity_hidden = examine_identity_hidden(user)
	var/name_html = "<b>[html_encode(shown_name)][collar_tagname][id_card_callsign_name]</b>"
	var/race_html
	if(identity_hidden)
		race_html = "<span class='examine_unknown_species'>Вы не можете разобрать, кто перед вами.</span>"
	else
		var/species_name = html_encode(dna?.custom_species ? dna.custom_species : dna.species?.name)
		race_html = "<span class='examine_species' title='[species_name]'>[capitalize(t_ego)] вид – [spec_trait_examine_font()][species_name]</font></span>"
	if(user?.stat == CONSCIOUS && ishuman(user) && !silent)
		var/target_name = shown_name
		if(shown_name == "Неизвестный")
			target_name = "Неизвестного"
		else if(shown_name == "Неизвестная")
			target_name = "Неизвестную"
		user.visible_message(span_small("<b>[user]</b> смотрит на <b>[target_name]</b>.") , span_small("Смотрю на <b>[target_name]</b>.") , null, COMBAT_MESSAGE_RANGE)
	var/list/obscured = check_obscured_slots()

	//Underwear
	var/shirt_hidden = undershirt_hidden()
	var/undies_hidden = underwear_hidden()
	var/socks_hidden = socks_hidden()
	if(w_underwear && !undies_hidden)
		equip_slots["Бельё"] = w_underwear.get_examine_string(user)
	if(w_socks && !socks_hidden)
		equip_slots["Носки"] = w_socks.get_examine_string(user)
	if(w_shirt && !shirt_hidden)
		equip_slots["Рубашка"] = w_shirt.get_examine_string(user)
	if(w_top && !top_hidden())
		equip_slots["Топ"] = w_top.get_examine_string(user)
	//Wrist slot because you're epic
	if(wrists && !(ITEM_SLOT_WRISTS in obscured))
		equip_slots["На запястьях"] = wrists.get_examine_string(user)
	//End of skyrat changes

	//uniform
	if(w_uniform && !(ITEM_SLOT_ICLOTHING in obscured))
		// BLUEMOON EDIT START - тут нагородили какую-то херобору, поэтому я это переписал
		if(istype(w_uniform, /obj/item/clothing/under))
			var/obj/item/clothing/under/U = w_uniform
			// Аксессуары
			var/accessory_msg
			var/list/metioned_accessories_list = visible_uniform_accessories(U)
			if(length(metioned_accessories_list) >= EXAMINE_ACCESSORY_ICONS_MIN)
				var/list/accessory_icons = list()
				for(var/obj/item/clothing/accessory/icon_accessory as anything in metioned_accessories_list)
					accessory_icons += "<a href='?src=[REF(src)];examine_accessory=[REF(icon_accessory)]'>[span_tooltip(html_encode(icon_accessory.name), icon2html(icon_accessory, user), "", "", "")]</a>"
				accessory_msg = " ([accessory_icons.Join(", ")]) <a href='?src=[REF(src)];examine_accessories=1'>\[Список\]</a>"
			else if(length(metioned_accessories_list))
				var/obj/item/clothing/accessory/single_accessory = metioned_accessories_list[1]
				accessory_msg = " с [examine_accessory_string(src, single_accessory, user)]"
			// BLUEMOON EDIT END
			equip_slots["На теле"] = "[w_uniform.get_examine_string(user)][accessory_msg]"
	//head
	if(head && !(head.obj_flags & EXAMINE_SKIP))
		equip_slots["На голове"] = head.get_examine_string(user)

	//suit/armor
	if(wear_suit && !(wear_suit.item_flags & EXAMINE_SKIP))
		//suit/armor storage
		if(s_store && !(ITEM_SLOT_SUITSTORE in obscured))
			equip_slots["&#8627; В слоте"] = s_store.get_examine_string(user)
		equip_slots["Поверх тела"] = wear_suit.get_examine_string(user)

	//back
	if(back && !(back.item_flags & EXAMINE_SKIP))
		equip_slots["На спине"] = back.get_examine_string(user)

	//Hands
	for(var/obj/item/I in held_items)
		if(!(I.item_flags & ABSTRACT))
			equip_slots["В [get_held_index_name(get_held_index_of_item(I))]"] = I.get_examine_string(user)

	//gloves
	if(gloves && !(ITEM_SLOT_GLOVES in obscured))
		//accessory
		var/accessory_msg
		if(istype(gloves, /obj/item/clothing/gloves))
			var/obj/item/clothing/gloves/worn_thing = gloves
			if(!CHECK_BITFIELD(worn_thing.flags_inv, HIDEACCESSORY))
				var/list/accessory_preparation
				for(var/obj/item/clothing/accessory/ring/attached_accessory as anything in worn_thing.accessories_attached)
					if(CHECK_BITFIELD(attached_accessory.flags_inv, HIDEACCESSORY))
						continue
					LAZYADD(accessory_preparation, "[icon2html(attached_accessory, user)] [attached_accessory]")
				if(length(accessory_preparation))
					accessory_msg = " c [english_list(accessory_preparation)] на кончиках пальцев"

		equip_slots["На руках"] = "[gloves.get_examine_string(user)][accessory_msg]"
	else if(length(blood_DNA))
		var/hand_number = get_num_arms(FALSE)
		if(hand_number)
			body_lines += span_warning("[capitalize(t_ego)] рук[hand_number > 1 ? "и" : "а"] в крови!")

	//handcuffed?
	if(handcuffed)
		if(istype(handcuffed, /obj/item/restraints/handcuffs/cable))
			body_lines += span_warning("[t_on] [icon2html(handcuffed, user)] связан[t_a]!")
		else
			body_lines += span_warning("[t_on] [icon2html(handcuffed, user)] в наручниках!")

	//mask
	if(wear_mask && !(ITEM_SLOT_MASK in obscured))
		equip_slots["На лице"] = wear_mask.get_examine_string(user)

	if(wear_neck && !(ITEM_SLOT_NECK in obscured))
		equip_slots["На шее"] = wear_neck.get_examine_string(user)

	//belt
	if(belt && !(belt.item_flags & EXAMINE_SKIP))
		equip_slots["На поясе"] = belt.get_examine_string(user)

	//shoes
	if(shoes && !(ITEM_SLOT_FEET in obscured))
		equip_slots["Обувь"] = shoes.get_examine_string(user)

	//eyes
	if(!(ITEM_SLOT_EYES in obscured))
		if(glasses)
			equip_slots["Глаза"] = glasses.get_examine_string(user)
		else if(HAS_TRAIT(src, TRAIT_UNNATURAL_RED_GLOWY_EYES))
			body_lines += span_warning("<B>[capitalize(t_ego)] глаза горят неестественным красным свечением!</B>")
		else if((left_eye_color == BLOODCULT_EYE || right_eye_color == BLOODCULT_EYE) && iscultist(src) && HAS_TRAIT(src, TRAIT_CULT_EYES))
			body_lines += span_warning("<B>[capitalize(t_ego)] глаза ярко-красные и они горят!</B>")
		else if(HAS_TRAIT(src, TRAIT_HIJACKER))
			var/obj/item/implant/hijack/H = user.getImplant(/obj/item/implant/hijack)
			if (H && !H.stealthmode && H.toggled)
				body_lines += "<b><font color=orange>[capitalize(t_ego)] глаза ярко-жёлтые и они горят!!</font></b>"

	//ears
	if(ears && !(ITEM_SLOT_EARS_LEFT in obscured))
		equip_slots["Левое ухо"] = ears.get_examine_string(user)
	if(ears_extra && !(ITEM_SLOT_EARS_RIGHT in obscured))
		equip_slots["Правое ухо"] = ears_extra.get_examine_string(user)
	// //wearing two ear items makes you look like an idiot
	// if((istype(ears, /obj/item/radio/headset) && !(ITEM_SLOT_EARS_LEFT in obscured)) && (istype(ears_extra, /obj/item/radio/headset) && !(ITEM_SLOT_EARS_RIGHT in obscured)))
	// 	. += span_warning("[t_on] выглядит очень глупо ввиду того, что на [t_ego] голове находятся \an [ears.name] и \an [ears_extra.name] одновременно.")

	//ID
	if(wear_id && !(wear_id.item_flags & EXAMINE_SKIP))
		equip_slots["ID-карта"] = wear_id.get_examine_string(user)
	//Status effects
	var/list/status_examines = status_effect_examines(t_on)
	if (length(status_examines))
		body_lines += status_examines
	//Approximate character height based on current sprite scale
	var/height_cm = round(180*get_size(src)) // выводится в карточке
	if(has_status_effect(/datum/status_effect/pregnancy))
		body_lines += "<b>[t_on] имеет выступающую часть на уровне живота. Кажется, это беременность.\n</b>"
	//CIT CHANGES START HERE - adds genital details to examine text
	if(LAZYLEN(internal_organs) && (user.client?.prefs.cit_toggles & GENITAL_EXAMINE))
		for(var/obj/item/organ/genital/dicc in internal_organs)
			if(istype(dicc) && dicc.is_exposed())
				lewd_lines += dicc.get_examine_string(user)
				if((src == user || HAS_TRAIT(user, TRAIT_GFLUID_DETECT)) && ((dicc?.genital_flags & GENITAL_FUID_PRODUCTION) || ((dicc?.linked_organ?.genital_flags & GENITAL_FUID_PRODUCTION) && !dicc?.linked_organ?.is_exposed())))
					var/datum/reagent/cummies = find_reagent_object_from_type(dicc?.get_fluid_id())
					if(cummies)
						lewd_lines += "Вы чувствуете, как от [t_ego] тела пахнет <b>'<span style='color:[cummies.color]';>[cummies.name]</span>'</b>..."
	if(user.client?.prefs.cit_toggles & VORE_EXAMINE)
		var/cursed_stuff = attempt_vr(src,"examine_bellies",args) //vore Code
		if(cursed_stuff)
			lewd_lines += cursed_stuff
	//END OF CIT CHANGES
	//Jitters
	switch(jitteriness)
		if(300 to INFINITY)
			body_lines += span_warning("<B>[t_on] бьётся в судорогах!</B>\n")
		if(200 to 300)
			body_lines += span_warning("[t_on] нервно дёргается.\n")
		if(100 to 200)
			body_lines += span_warning("[t_on] дрожит.\n")

	//belly riding
	if(ishuman(buckled))
		var/mob/living/carbon/human/H = buckled
		var/datum/component/riding/human/riding_comp = H.GetComponent(/datum/component/riding/human)
		if(RIDING_IS_BELLY(riding_comp?.buckle_type))
			lewd_lines += span_lewd("[t_on] удерживается ремнями, на животе [H].")

	var/datum/component/riding/human/riding_comp = GetComponent(/datum/component/riding/human)
	if(RIDING_IS_BELLY(riding_comp?.buckle_type) && has_buckled_mobs())
		lewd_lines += span_lewd("На [t_ego] животе, ремнями удерживается [english_list(buckled_mobs)].")

	var/appears_dead = FALSE
	var/just_sleeping = FALSE
	if(stat == DEAD || (HAS_TRAIT(src, TRAIT_FAKEDEATH)))
		appears_dead = TRUE
		if(isliving(user) && HAS_TRAIT(user, TRAIT_NAIVE))
			just_sleeping = TRUE
		if(!just_sleeping)
			if(suiciding)
				body_lines += span_warning("[t_on] выглядит как суицидник... [t_ego] уже невозможно спасти.\n")
			if(hellbound)
				body_lines += span_warning("[capitalize(t_ego)] душа выглядит вырванной из [t_ego] тела. Воскрешение невозможно.")
			else
				body_lines += span_deadsay("[t_on] ни на что не реагирует; нет никаких признаков жизни...")

	if(get_bodypart(BODY_ZONE_HEAD) && !getorgan(/obj/item/organ/brain))
		body_lines += "<span class='deadsay'>Похоже, что у [t_nego] нет мозга...</span>\n"

	var/list/msg = list()

/* BLUEMOON - mechanical_erp_verbs_examine - REMOVAL START
	if(client && client.prefs)
		if(client.prefs.toggles & VERB_CONSENT)
			body_lines += "<b>Игрок разрешил непристойные действия по отношению к его персонажу.</b>"
		else
			body_lines += "<b>Игрок НЕ разрешил непристойные действия по отношению к его персонажу.</b>"
BLUEMOON - mechanical_erp_verbs_examine - REMOVAL END*/
	//SPLURT edit
	for(var/obj/item/organ/genital/G in internal_organs)
		if(istype(G) && G.is_exposed())
			if(CHECK_BITFIELD(G.genital_flags, GENITAL_CHASTENED))
				var/obj/item/genital_equipment/chastity_cage/cage = locate(/obj/item/genital_equipment/chastity_cage) in G.contents
				lewd_lines += span_lewd("[t_on] носит <b>[cage?.name || "БДСМ-клетку"]</b>. БДСМ-клетка покрывает [G.name].")
	//
	if(covered_in_cum)
		lewd_lines += "<span style='color:["#FFFFFF"]';>[t_on] измазан[t_a] свежими половыми выделениями...</span>" //"Вы чувствуете, как от [t_ego] тела пахнет <b>'<span style='color:[cummies.color]';>[cummies.name]</span>'</b>..."

	var/list/missing = list(BODY_ZONE_HEAD, BODY_ZONE_CHEST, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	var/naga_anatomy = HAS_TRAIT(src, TRAIT_NAGA_ANATOMY)
	if(naga_anatomy)
		missing -= BODY_ZONE_R_LEG
		if(get_bodypart(BODY_ZONE_L_LEG))
			msg += span_info("У [t_nego] вместо ног опорный хвост.\n")
	var/list/disabled = list()
//	var/list/writing = list() - BLUEMOON REMOVAL (не используется, заменено на show_written_on_bodypart_text)

	// BLUEMOON ADD START - отображение написанного на части тела только в случае, если она видима
	var/show_written_on_bodypart_text = ""

	var/list/items_on_target = list()
	items_on_target = get_equipped_items()
	// BLUEMOON ADD END

	for(var/X in bodyparts)
		var/obj/item/bodypart/BP = X
		if(BP.disabled)
			disabled += BP

		if(BP.writtentext != "") // BLUEMOON EDIT - добавлено != ""
//			writing += BP - BLUEMOON REMOVAL START - (не используется, заменено на show_written_on_bodypart_text)

			// BLUEMOON ADD START - отображение написанного на части тела только в случае, если она видима
			var/covered_area
			covered_area = zone2body_parts_covered_complicated(BP.body_zone)

			if(!covered_area) // если в будущем введутся новые органы, чтобы этот момент не забыли
				to_chat(user, span_danger("DEV: При осмотре обнаружен неизвестный орган, сообщите разработчикам!"))
				covered_area = CHEST

			var/show_text = TRUE
			for(var/obj/item/worn_clothes in items_on_target)
				if(worn_clothes.body_parts_covered & covered_area)
					show_text = FALSE
					break

			if(show_text)
				show_written_on_bodypart_text += span_warning("На [t_ego] [BP.ru_name_v] написано: \"[html_encode(BP.writtentext)]\".\n")
			// BLUEMOON ADD END
		missing -= BP.body_zone
		for(var/obj/item/I in BP.embedded_objects)
			var/datum/component/embedded/embed = get_embedded_component(src, I, BP)
			if(I.isEmbedHarmless())
				msg += "<B>Из [t_ego] [BP.name] торчит [icon2html(I, user)] [I]!</B>"
			else
				msg += "<B>У [t_nego] застрял [icon2html(I, user)] [I] в [BP.name]!</B>"
			// BLUEMOON ADD - любой стоящий рядом может вытащить застрявший предмет прямо из осмотра
			if(embed?.can_be_ripped_by(user))
				msg += " <a href='?src=[REF(src)];embedded_object=[REF(I)];embedded_limb=[REF(BP)]' class='warning'>[I.isEmbedHarmless() ? "Вы можете снять [I]!" : "Вы можете вырвать [I]!"]</a>"
			msg += "\n"
		for(var/i in BP.wounds)
			var/datum/wound/iter_wound = i
			msg += "[iter_wound.get_examine_description(user, anonymous)]\n"

	for(var/X in disabled)
		var/obj/item/bodypart/body_part = X
		var/damage_text
		if(HAS_TRAIT(body_part, TRAIT_DISABLED_BY_WOUND))
			continue // skip if it's disabled by a wound (cuz we'll be able to see the bone sticking out!)
		if(!(body_part.get_damage(include_stamina = FALSE) >= body_part.max_damage)) //we don't care if it's stamcritted
			damage_text = "[body_part.is_robotic_limb() ? "висит и болтается" : "обвисла и побледнела"]" // BLUEMOON EDIT - добавлена проверка на роботизированные конечности
		else
			damage_text = (body_part.brute_dam >= body_part.burn_dam) ? body_part.heavy_brute_msg : body_part.heavy_burn_msg
		msg += "<B>[capitalize(t_ego)] [body_part.ru_name] [damage_text]!</B>\n"

	var/obj/item/organ/vocal_cords/Vc = user.getorganslot(ORGAN_SLOT_VOICE)
	if(Vc)
		if(istype(Vc, /obj/item/organ/vocal_cords/velvet))
			if(client?.prefs.cit_toggles & HYPNO)
				msg += "<span class='velvet'><i>Вы чувствуете, как резонируют ваши голосовые связки при взгляде на [t_nego].</i></span>\n"

	//stores missing limbs
	var/l_limbs_missing = 0
	var/r_limbs_missing = 0
	for(var/t in missing)
		if(naga_anatomy && t == BODY_ZONE_L_LEG)
			msg += span_boldwarning("[capitalize(t_ego)] опорный хвост оторван!") + "\n"
			continue
		if(t==BODY_ZONE_HEAD)
			msg += span_deadsay("<B>[capitalize(t_ego)] [ru_exam_parse_zone(ru_parse_zone(t))] отсутствует!</B>\n")
			continue
		if(t == BODY_ZONE_L_ARM || t == BODY_ZONE_L_LEG)
			l_limbs_missing++
		else if(t == BODY_ZONE_R_ARM || t == BODY_ZONE_R_LEG)
			r_limbs_missing++

		msg += span_warning("<B>[capitalize(t_ego)] [ru_exam_parse_zone(ru_parse_zone(t))] отсутствует!</B>\n")

	if(!naga_anatomy && l_limbs_missing >= 2 && r_limbs_missing == 0)
		msg += "[t_on] стоит на правой ножке.\n"
	else if(!naga_anatomy && l_limbs_missing == 0 && r_limbs_missing >= 2)
		msg += "[t_on] стоит на левой ножке.\n"
	else if(l_limbs_missing >= 2 && r_limbs_missing >= 2)
		msg += "[t_on] выглядит как котлетка.\n"

	if(!(user == src && src.hal_screwyhud == SCREWYHUD_HEALTHY)) //fake healthy
		var/temp
		if(user == src && src.hal_screwyhud == SCREWYHUD_CRIT)//fake damage
			temp = 50
		else
			temp = getBruteLoss()
		if(temp)
			if(temp < maxHealth*0.25) // BLUEMOON CHANGES, was if(temp < 25) - добавляем скаллирование от максимального ХП
				msg += "[t_on] имеет незначительные ушибы.\n"
			else if(temp < maxHealth*0.5) // BLUEMOON CHANGES, was if(temp < 50) - добавляем скаллирование от максимального ХП
				msg += "[t_on] [span_warning("<b>тяжело</b>")] ранен[t_a]!\n"
			else if(temp < maxHealth*0.75) // BLUEMOON ADD START
				msg += "[t_on] [span_warning("<b>очень тяжело</b>")] ранен[t_a]!\n" // BLUEMOON ADD END
			else
				msg += "<B>[t_on] [span_danger("смертельно")] ранен[t_a]!</B>\n"

		temp = getFireLoss()
		if(temp)
			if(temp < maxHealth*0.25) // BLUEMOON CHANGES, was if(temp < 25) - добавляем скаллирование от максимального ХП
				msg += "[t_on] немного подгорел[t_a].\n"
			else if(temp < maxHealth*0.5) // BLUEMOON CHANGES, was if(temp < 50) - добавляем скаллирование от максимального ХП
				msg += "У [t_nego] [span_warning("<b>серьёзные</b>")] ожоги!\n"
			else if(temp < maxHealth*0.75) // BLUEMOON ADD START
				msg += "[t_ego] тело покрыто [span_warning("<b>очень серьёзными</b>")] ожогами!\n" // BLUEMOON ADD END
			else
				msg += "<B>[t_on] имеет [span_danger("смертельно опасные")] ожоги!</B>\n"

		temp = getCloneLoss()
		if(temp)
			if(temp < 25)
				msg += "У [t_nego] незначительные подтёки на теле.\n"
			else if(temp < 50)
				msg += "[t_ego] кожа [span_warning("<b>обвисла</b>")] на большей части тела!\n"
			else
				msg += "<b>У [t_nego] тело, состоящее из кусков свисающей плоти!</b>\n"


	if(fire_stacks > 0)
		msg += "[t_on] в чем-то горючем.\n"
	if(fire_stacks < 0)
		msg += "[t_on] выглядит мокро.\n"


	if(pulledby?.grab_state)
		msg += "[t_on] удерживается в захвате <b>[pulledby]</b>.\n"

	if(nutrition < NUTRITION_LEVEL_STARVING - 50)
		msg += "[t_on] выглядит смертельно истощённо.\n"
	else if(nutrition >= NUTRITION_LEVEL_FAT)
		if(!HAS_TRAIT(src, TRAIT_SUCCUBUS) || !HAS_TRAIT(src, TRAIT_INCUBUS))	//Imagine getting fat from hot load - Gardelin0
			if(user.nutrition < NUTRITION_LEVEL_STARVING - 50)
				msg += "[t_on] выглядит довольно толстенько, словно какой-то поросёнок. Очень вкусный поросёнок.\n"
			else
				msg += "[t_on] выглядит довольно плотно.\n"

	if(isrobotic(src))
		msg += "Техническая панель батареи [battery_panel_open ? span_warning("открыта") : "закрыта"].\n"
		if(synth_radio)
			msg += "Техническая панель связи на голове [synth_head_panel_open ? span_warning("открыта") : "закрыта"].\n"
		if(battery_panel_open)
			if(synth_battery)
				msg += span_info("Батарея: [synth_battery.name], [round(synth_battery.percent())]% заряда.\n")
			else
				msg += span_danger("Батарея не установлена!\n")
		if(synth_head_panel_open && synth_radio)
			if(length(synth_radio.keyslots))
				var/list/key_names = list()
				for(var/obj/item/encryptionkey/K in synth_radio.keyslots)
					var/list/tokens = list()
					for(var/ch in K.channels)
						var/token = GLOB.channel_tokens[ch]
						if(token)
							tokens += token
					if(K.translate_binary && GLOB.channel_tokens[MODE_BINARY])
						tokens += GLOB.channel_tokens[MODE_BINARY]
					key_names += "[K.name][length(tokens) ? " ([tokens.Join(", ")])" : ""]"
				msg += span_info("Ключи шифрования ([length(synth_radio.keyslots)]): [key_names.Join(", ")].\n")
			else
				msg += span_info("Ключи шифрования не установлены.\n")

	switch(disgust)
		if(DISGUST_LEVEL_GROSS to DISGUST_LEVEL_VERYGROSS)	//Не он отвратительный, а ему отвратительно.
			msg += "[t_emu] слегка неприятно.\n"	//a bit grossed out
		if(DISGUST_LEVEL_VERYGROSS to DISGUST_LEVEL_DISGUSTED)
			msg += "[t_emu] заметно тошно.\n"	//really grossed out
		if(DISGUST_LEVEL_DISGUSTED to INFINITY)
			msg += "[capitalize(t_ego)] физиономия демонстрирует абсолютное отвращение.\n"	//extremely disgusted

	if(!HAS_TRAIT(src, TRAIT_ROBOTIC_ORGANISM))
		var/apparent_blood_volume = blood_volume
		if(dna?.species?.use_skintones && skin_tone == "albino")
			apparent_blood_volume -= 150 // enough to knock you down one tier
		switch(apparent_blood_volume)
			if(BLOOD_VOLUME_OKAY to BLOOD_VOLUME_SAFE)
				msg += "[capitalize(t_ego)] кожа бледная.\n"
			if(BLOOD_VOLUME_BAD to BLOOD_VOLUME_OKAY)
				msg += "<b>Выглядит ужасно бледно.</b>\n"
			if(-INFINITY to BLOOD_VOLUME_BAD)
				msg += span_deadsay("<b>[t_on] напоминает раздавленный пакет от сока из-за абсолютно бледного цвета кожи.</b>\n")

	if(is_bleeding())
		var/list/obj/item/bodypart/bleeding_limbs = list()
		var/list/obj/item/bodypart/grasped_limbs = list()

		for(var/i in bodyparts)
			var/obj/item/bodypart/BP = i
			if(BP.get_bleed_rate())
				bleeding_limbs += BP

		var/num_bleeds = LAZYLEN(bleeding_limbs)

		var/list/bleed_text
		if(appears_dead)
			bleed_text = list("<span class='deadsay'><B>Кровь брызгает струйками из [t_ego] конечности -")
		else
			bleed_text = list("<B>У [t_nego] кровотечение в области")

		switch(num_bleeds)
			if(1 to 2)
				bleed_text += " [ru_otkuda_zone(bleeding_limbs[1].ru_name)][num_bleeds == 2 ? " и [ru_otkuda_zone(bleeding_limbs[2].ru_name)]" : ""]"
			if(3 to INFINITY)
				for(var/i in 1 to (num_bleeds - 1))
					var/obj/item/bodypart/body_part = bleeding_limbs[i]
					bleed_text += " [ru_otkuda_zone(body_part.ru_name)],"
				bleed_text += " и [ru_otkuda_zone(bleeding_limbs[num_bleeds].ru_name)]"

		if(appears_dead)
			bleed_text += ", но очень медленно.</span></B>\n"
		else
			if(reagents.has_reagent(/datum/reagent/toxin/heparin))
				bleed_text += " невероятно быстро"

			bleed_text += "!</B>\n"

		for(var/i in grasped_limbs)
			var/obj/item/bodypart/grasped_part = i
			bleed_text += "[t_on] сжимает свою конечность - [grasped_part.ru_name] -, пока из той течёт кровь!\n"

		msg += bleed_text.Join()

	if(reagents.has_reagent(/datum/reagent/teslium))
		msg += "[t_on] испускает нежное голубое свечение!\n"

	if(islist(stun_absorption))
		for(var/i in stun_absorption)
			if(stun_absorption[i]["end_time"] > world.time && stun_absorption[i]["examine_message"])
				msg += "[t_on] [stun_absorption[i]["examine_message"]]\n"

	if(just_sleeping)
		msg += "[t_on] спит. Гы.\n"

	// BLUEMOON ADD START - телесные метки (татуировки, надписи) видны, пока персонаж действительно не умер,
	// даже если он выглядит мёртвым (TRAIT_FAKEDEATH: квирк "Не-мёртвый", вампиры и т.п.).
	if(!appears_dead || stat != DEAD)
		var/tattoo_examine_text = get_tattoo_examine_text(anonymous)
		if(tattoo_examine_text)
			msg += tattoo_examine_text
		// Отображение надписей на теле, если они видимы и есть
		if(show_written_on_bodypart_text != "")
			msg += show_written_on_bodypart_text
		if(user?.client?.prefs.cit_toggles & GENITAL_EXAMINE)
			for(var/obj/item/organ/genital/G in internal_organs)
				if(length(G.writtentext) && istype(G) && G.is_exposed())
					lewd_lines += span_warning("На [t_ego] [G.ru_name_v] написано: \"[html_encode(G.writtentext)]\".")
	// BLUEMOON ADD END

	if(!appears_dead)
		if(drunkenness && !skipface) //Drunkenness
			// BLUEMOON EDIT START - опьянение для роботов
			if(!isrobotic(src))
				switch(drunkenness)
					if(11 to 21)
						msg += "[t_on] немного пьян[t_a].\n"
					if(21.01 to 41) //.01s are used in case drunkenness ends up to be a small decimal
						msg += "[t_on] пьян[t_a].\n"
					if(41.01 to 51)
						msg += "[t_on] довольно пьян[t_a] и от [t_nego] чувствуется запах алкоголя.\n"
					if(51.01 to 61)
						msg += "Очень пьян[t_a] и от [t_nego] несёт перегаром.\n"
					if(61.01 to 91)
						msg += "[t_on] в стельку.\n"
					if(91.01 to INFINITY)
						msg += "[t_on] в говно!\n"
			else
				switch(drunkenness)
					if(11 to 21)
						msg += "[t_on] показывает лёгкие признаки употребления синтанола.\n"
					if(21.01 to 41)
						msg += "[t_on] изредка вздрагивает под воздействием употреблённых жидкостей.\n"
					if(41.01 to 61)
						msg += "От [t_nego] очень сильно пахнет машинным маслом, а [t_ego] движения кажутся \"пьяными\".\n"
					if(61.01 to 91)
						msg += "[t_on] выдаёт множественные ошибки, постоянно зависая.\n"
					if(91.01 to INFINITY)
						msg += "[t_on], судя по всему, вот-вот отключится..\n"
			// BLUEMOON EDIT END

		if(reagents.has_reagent(/datum/reagent/fermi/astral))
			if(mind)
				msg += "[t_on] имеет дикие, космические глаза, которые в свою очередь имеют странный, исключительно ненормальный вид.\n"
			else
				msg += "[t_on] имеет дикие, космические глаза, которые в свою очередь имеют странный, абсолютно ненормальный вид.\n"

		/* BLUEMON REMOVAL START - заменено show_written_on_bodypart_text
		for(var/X in writing)
			if(!w_uniform)
				var/obj/item/bodypart/BP = X
				msg += span_warning("На [t_ego] [BP.name] написано: \"[html_encode(BP.writtentext)]\".\n")
		/ BLUEMOON REMOVAL END */
		if(src != user)
			if (a_intent != INTENT_HELP)
				msg += "[t_on] выглядит наготове.\n"
			if (getOxyLoss() >= 10)
				msg += "[t_on] жадно глотает воздух.\n"
			if (getToxLoss() >= 10)
				msg += "[t_on] выглядит болезненно.\n"
			if (HAS_TRAIT(src, TRAIT_BLIND))
				msg += "[t_on] смотрит в пустоту.\n"
			if (HAS_TRAIT(src, TRAIT_DEAF))
				msg += "[t_on] не реагирует на шум.\n"
			var/datum/component/mood/mood = src.GetComponent(/datum/component/mood)
			if(mood)
				if(mood.sanity <= SANITY_DISTURBED)
					msg += "[t_on] выглядит расстроено.\n"
					SEND_SIGNAL(user, COMSIG_ADD_MOOD_EVENT, "empath", /datum/mood_event/sad_empath, src)
				if(mood.shown_mood >= 6) //So roundstart people aren't all "happy" and that antags don't show their true happiness.
					msg += "[t_on] выглядит счастливо.\n"
					SEND_SIGNAL(user, COMSIG_ADD_MOOD_EVENT, "empathH", /datum/mood_event/happy_empath, src)

		switch(stat)
			if(UNCONSCIOUS)
				msg += "<span class='deadsay'>[t_on] не реагирует на происходящее вокруг.</span>\n"
			if(SOFT_CRIT)
				msg += "<span class='deadsay'>[t_on] едва в сознании.</span>\n"
			if(CONSCIOUS)
				if(HAS_TRAIT(src, TRAIT_DUMB) && !HAS_TRAIT(src, TRAIT_ROBOTIC_ORGANISM)) // BLUEMOON EDIT - добавлена проверка на роботов
					msg += "[t_on] имеет глупое выражение лица.\n"
		if(getorgan(/obj/item/organ/brain))
			if(ai_controller?.ai_status == AI_STATUS_ON)
				msg += "<span class='deadsay'>[t_on] выглядит не очень разумно.</span>\n"
			if(!key)
				msg += span_warning("[t_on] кататоник. Стресс от жизни в глубоком космосе сильно повлиял на [t_nego]. Восстановление маловероятно.\n")
			else if(!client)
				msg += span_warning("<B>Не стоит [t_ego] трогать.</B> [t_on] имеет пустой, рассеянный взгляд и кажется совершенно не реагирующим ни на что. \
				В этом состоянии [t_on] находится [round(((world.time - lastclienttime) / (1 MINUTES)), 1)] минут. [t_on] может выйти из этого состояни в ближайшее время.\n")

	var/trait_exam = common_trait_examine(anonymous, user)
	if (!isnull(trait_exam))
		trait_lines += trait_exam

	var/scar_severity = 0
	for(var/i in all_scars)
		var/datum/scar/S = i
		if(S.is_visible(user))
			scar_severity += S.severity

	switch(scar_severity)
		if(1 to 4)
			msg += span_smallnoticeital("[t_on], похоже, имеет шрамы... стоит присмотреться, чтобы разглядеть ещё.")
		if(5 to 8)
			msg += span_notice("<i>[t_on] имеет несколько серьёзных шрамов... стоит присмотреться, чтобы разглядеть ещё.</i>")
		if(9 to 11)
			msg += span_notice("<b><i>[t_on] имеет множество ужасных шрамов... стоит присмотреться, чтобы разглядеть ещё.</i></b>")
		if(12 to INFINITY)
			msg += span_notice("<b><i>[t_on] имеет разорванное в хлам тело, состоящее из шрамов... стоит присмотреться, чтобы разглядеть ещё?</i></b>")

	var/status_html = ""
	if(length(msg))
		status_html = trim("[msg.Join("")]")

	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		var/obj/item/organ/cyberimp/eyes/hud/CIH = H.getorgan(/obj/item/organ/cyberimp/eyes/hud)
		if(istype(H.glasses, /obj/item/clothing/glasses/hud) || CIH)
			var/perpname = get_face_name(get_id_name(""))
			if(perpname)
				var/traits_link = examine_traits_link(src, user, EXAMINE_TRAITS_MODE_MEDHUD, "Особенности пациента")
				var/photo_links = ""
				var/datum/data/record/R = antag_training_station_record(GLOB.data_core.general_by_name, perpname, src)
				if(R)
					var/rank_tooltip = ""
					if(R.fields["real_rank"] && R.fields["rank"] != R.fields["real_rank"])
						rank_tooltip = " [span_tooltip_fast(html_encode(R.fields["real_rank"]))]"
					hud_lines += "<span class='deptradio'>Должность:</span> [R.fields["rank"]][rank_tooltip]"
					if(has_medical_examine_hud(user) || hasHUD(user, DATA_HUD_SECURITY_ADVANCED))
						photo_links = "<span class='deptradio'>Фото:</span> <a href='?src=[REF(src)];hud=1;photo_front=1'>\[Анфас\]</a> <a href='?src=[REF(src)];hud=1;photo_side=1'>\[Сбоку\]</a>"
				var/list/patient_line = list()
				if(length(traits_link))
					patient_line += traits_link
				if(length(photo_links))
					patient_line += photo_links
				if(length(patient_line))
					hud_hidden_lines += patient_line.Join(" · ")
				if(has_medical_examine_hud(user))
					var/cyberimp_detect
					for(var/obj/item/organ/cyberimp/CI in internal_organs)
						if(CI.status == ORGAN_ROBOTIC && !CI.syndicate_implant)
							cyberimp_detect += "[name] модифицирован[t_a] [CI.name]."
					if(cyberimp_detect)
						hud_hidden_lines += "Обнаружены кибернетические модификации:"
						hud_hidden_lines += cyberimp_detect
					if(R)
						// Физический и психический статус в один ряд
						hud_lines += "<span class='deptradio'>Физ. статус:</span> <a href='?src=[REF(src)];medical=1'>\[[R.fields["p_stat"]]\]</a> <span class='deptradio'>Псих. статус:</span> <a href='?src=[REF(src)];medical_mental=1'>\[[R.fields["m_stat"]]\]</a>"
					R = antag_training_station_record(GLOB.data_core.medical_by_name, perpname, src)
					if(R)
						hud_hidden_lines += "<a href='?src=[REF(src)];medrecord=1'>\[Медицинские записи\]</a>"

				if(istype(H.glasses, /obj/item/clothing/glasses/hud/security) || istype(CIH, /obj/item/organ/cyberimp/eyes/hud/security))
					if(!user.stat && user != src)
					//|| !user.canmove || user.restrained()) Fluff: Sechuds have eye-tracking technology and sets 'arrest' to people that the wearer looks and blinks at.
						var/criminal = SEC_RECORD_STATUS_NONE

						R = antag_training_station_record(GLOB.data_core.security_by_name, perpname, src)
						if(R)
							criminal = R.fields["criminal"]

						hud_lines += "<span class='deptradio'>Криминальный Статус:</span> <a href='?src=[REF(src)];hud=s;status=1'>\[[criminal]\]</a>"
						hud_hidden_lines += jointext(list("<span class='deptradio'>База Данных:</span> <a href='?src=[REF(src)];hud=s;view=1'>\[Сводка\]</a>",
							"<a href='?src=[REF(src)];hud=s;add_crime=1'>\[Добавить нарушение\]</a>",
							"<a href='?src=[REF(src)];hud=s;view_comment=1'>\[Комментарии\]</a>",
							"<a href='?src=[REF(src)];hud=s;add_comment=1'>\[Добавить комментарий\]</a>"), " ")
	else if(isobserver(user))
		var/observer_traits_link = examine_traits_link(src, user, EXAMINE_TRAITS_MODE_OBSERVER)
		if(length(observer_traits_link))
			hud_lines += "<b>Особенности:</b> [observer_traits_link]"

	var/list/headshots = list()
	var/list/naked_headshots = list()
	var/placeholder_html = ""
	if(user?.client?.prefs?.examine_headshots)
		if(user.is_blind() || HAS_TRAIT(user, TRAIT_PROSOPAGNOSIA))
			var/datum/asset/placeholders = get_asset_datum(/datum/asset/simple/examine_placeholders)
			placeholders.send(user)
			var/list/placeholder_urls = placeholders.get_url_mappings()
			placeholder_html = "<img class='examine_placeholder examine_placeholder_dark' src='[html_encode(placeholder_urls["noheadshot_dark.png"])]' width='128' height='128' alt=''><img class='examine_placeholder examine_placeholder_light' src='[html_encode(placeholder_urls["noheadshot_light.png"])]' width='128' height='128' alt=''>"
		else
			if(!identity_hidden && length(dna?.headshot_links))
				headshots = dna.headshot_links
			naked_headshots = examine_naked_headshots(user, identity_hidden)

	var/profile_link = "<a href='?src=\ref[src];character_profile=1'>\[Осмотреть\]</a>"
	var/card_html = examine_card(name_html, race_html, height_cm, profile_link, headshots, naked_headshots, !identity_hidden ? dna?.flavor_text : "", placeholder_html)

	var/list/flavor_lines = list()
	if(tempflavor) // BLUEMOON ADD - темпфлавор теперь захардкожен, увы
		flavor_lines += span_notice(tempflavor)

	var/state_html = body_lines.Join("\n")
	if(length(status_html))
		state_html = length(state_html) ? "[state_html]\n[status_html]" : status_html
	state_html = trim(state_html)

	// Внутри "Состояния" группы разделены отступом: здоровье, затем common_trait_examine, затем НСФВ
	var/list/state_groups = list()
	if(length(state_html))
		state_groups += state_html
	var/trait_html = trim(trait_lines.Join(""))
	if(length(trait_html))
		state_groups += trait_html
	var/lewd_html = trim(lewd_lines.Join("\n"))
	if(length(lewd_html))
		state_groups += lewd_html
	state_html = ""
	for(var/i in 1 to length(state_groups))
		state_html += "<div>[state_groups[i]]</div>"

	if(length(hud_hidden_lines))
		hud_lines += examine_spoiler("Записи визора", hud_hidden_lines.Join("\n"))

	var/list/layout = list()
	if(length(special_lines))
		layout += "<div>[special_lines.Join("\n")]</div>"
	layout += card_html
	if(length(flavor_lines))
		layout += "<div class='examine_note'>[flavor_lines.Join("\n")]</div>"
	layout += examine_box("Снаряжение", examine_equipment(equip_slots), FALSE)
	if(length(state_html))
		layout += examine_box("Состояние", "<div class='examine_state'>[state_html]</div>", FALSE)
	if(length(hud_lines))
		layout += examine_box("Данные", "<div>[hud_lines.Join("\n")]</div>", FALSE)
	if(activity)
		var/activity_html = span_nicegreen("<b>Деятельность:</b> [activity]")
		layout += "<div class='examine_note'>[activity_html]</div>"

	// Один элемент без переводов строк между блоками: чат превращает "\n" в <br>, внутри таблиц это ломает вёрстку
	. = list(layout.Join(""))
	// Обработчики получают собранный результат и могут изменять или дополнять его.
	SEND_SIGNAL(src, COMSIG_PARENT_EXAMINE, user, ., anonymous)

/mob/living/proc/status_effect_examines(pronoun_replacement) //You can include this in any mob's examine() to show the examine texts of status effects!
	var/list/dat = list()
	if(!pronoun_replacement)
		pronoun_replacement = ru_who(TRUE)
	for(var/V in status_effects)
		var/datum/status_effect/E = V
		if(E.examine_text)
			var/new_text = replacetext_char(E.examine_text, "SUBJECTPRONOUN", pronoun_replacement)
			dat += "[new_text]\n" //dat.Join("\n") doesn't work here, for some reason
	if(dat.len)
		return dat.Join()
