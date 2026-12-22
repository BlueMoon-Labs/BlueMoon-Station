/obj/item/clothing/gloves/fingerless
	name = "fingerless gloves"
	desc = "Обычные черные перчатки без кончиков пальцев для тяжелой работы."
	icon_state = "fingerless"
	item_state = "fingerless"
	transfer_prints = TRUE
	strip_delay = 40
	equip_delay_other = 20
	cold_protection = HANDS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	heat_protection = HANDS
	max_heat_protection_temperature = COAT_MAX_TEMP_PROTECT
	strip_mod = 0.9
	custom_price = PRICE_ALMOST_CHEAP

/obj/item/clothing/gloves/fingerless/pugilist
	name = "armwraps"
	desc = "Серия нарукавников. Вам очень хочется начать бить людей."
	icon_state = "armwraps"
	item_state = "armwraps"
	body_parts_covered = ARMS
	cold_protection = ARMS
	strip_delay = 300 //you can't just yank them off
	obj_flags = UNIQUE_RENAME
	/// did you ever get around to wearing these or no
	var/wornonce = FALSE
	///Extra damage through the punch.
	var/enhancement = 0 //it's a +0 to your punches because it isn't magical
	///extra wound bonus through the punch (MAYBE DON'T BE GENEROUS WITH THIS)
	var/wound_enhancement = 0
	/// do we give the flavortext for wearing them
	var/silent = FALSE
	///Main trait added by the gloves to the user on wear.
	var/inherited_trait = TRAIT_NOGUNS //what are you, dishonoroable?
	///Secondary trait added by the gloves to the user on wear.
	var/secondary_trait = TRAIT_FEARLESS //what are you, a coward?

/obj/item/clothing/gloves/fingerless/pugilist/equipped(mob/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_GLOVES)
		wornonce = TRUE
		if((HAS_TRAIT(user, TRAIT_NOPUGILIST)))
			to_chat(user, "<span class='danger'>What purpose is there to don the weapons of pugilism if you're already well-practiced in martial arts? Mixing arts is blasphemous!</span>")
			return
		use_buffs(user, TRUE)

/obj/item/clothing/gloves/fingerless/pugilist/dropped(mob/user)
	. = ..()
	if(wornonce)
		wornonce = FALSE
		if((HAS_TRAIT(user, TRAIT_NOPUGILIST)))
			return
		use_buffs(user, FALSE)

/obj/item/clothing/gloves/fingerless/pugilist/proc/use_buffs(mob/user, buff)
	if(buff) // tarukaja
		if(ishuman(user))
			var/mob/living/carbon/human/H = user
			ADD_TRAIT(H, TRAIT_PUGILIST, GLOVE_TRAIT)
			ADD_TRAIT(H, inherited_trait, GLOVE_TRAIT)
			ADD_TRAIT(H, secondary_trait, GLOVE_TRAIT)
			H.dna.species.punchdamagehigh += enhancement
			H.dna.species.punchdamagelow += enhancement
			H.dna.species.punchwoundbonus += wound_enhancement
			if(!silent)
				to_chat(H, "<span class='notice'>With [src] on your arms, you feel ready to punch things.</span>")
	else // dekaja
		REMOVE_TRAIT(user, TRAIT_PUGILIST, GLOVE_TRAIT)
		REMOVE_TRAIT(user, inherited_trait, GLOVE_TRAIT)
		REMOVE_TRAIT(user, secondary_trait, GLOVE_TRAIT)
		if(ishuman(user))
			var/mob/living/carbon/human/H = user
			H.dna.species.punchdamagehigh -= enhancement
			H.dna.species.punchdamagelow -= enhancement
			H.dna.species.punchwoundbonus -= wound_enhancement
			H.dna?.species?.attack_sound_override = null
		if(!silent)
			to_chat(user, "<span class='warning'>With [src] off of your arms, you feel less ready to punch things.</span>")

/obj/item/clothing/gloves/fingerless/pugilist/crafted
	unique_reskin = list(
		"Short" = list("icon_state" = "armwraps"),
		"Extended" = list("icon_state" = "armwraps_extended")
	)

/obj/item/clothing/gloves/fingerless/pugilist/crafted/reskin_obj(mob/M)
	. = ..()
	if(!.)
		return
	switch(current_skin)
		if("Short")
			item_state = "armwraps"
		if("Extended")
			item_state = "armwraps_extended"

/obj/item/clothing/gloves/fingerless/pugilist/chaplain
	name = "armwraps of unyielding resolve"
	desc = "Ряд повязок, смоченных святой водой. Заставляет вас сильно хотеть поразить пользователей злой магии."
	resistance_flags = FIRE_PROOF | ACID_PROOF
	enhancement = 2 //It is not magic that makes you punch harder, but force of will. Trust me.
	// Чужая магия не проходит, свои молитвы священник читает.
	secondary_trait = TRAIT_ANTIMAGIC_NO_SELFBLOCK
	var/chaplain_spawnable = TRUE

/obj/item/clothing/gloves/fingerless/pugilist/chaplain/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/anti_magic, TRUE, TRUE, FALSE, null, null, FALSE)

/obj/item/clothing/gloves/fingerless/pugilist/magic
	name = "Armwraps of Mighty Fists"
	desc = "Серия нарукавников. Заставляет вас отправиться в путешествие и побить драконов."
	resistance_flags = FIRE_PROOF | ACID_PROOF //magic items are harder to damage with energy this is a dnd joke okay?
	enhancement = 1 //They're +1!

/obj/item/clothing/gloves/fingerless/pugilist/hungryghost
	name = "armwraps of the hungry ghost"
	desc = "Серия почерневших, окровавленных повязок, вышитых странными геометрическими символами. Заставляет вас совершать ужасные действия против живых посредством кровавой бойни."
	icon_state = "narsiearmwraps"
	item_state = "narsiearmwraps"
	resistance_flags = FIRE_PROOF | ACID_PROOF
	armor_type = /datum/armor/hungryghost
	enhancement = 3
	secondary_trait = TRAIT_KI_VAMPIRE

/obj/item/clothing/gloves/fingerless/pugilist/brassmountain
	name = "armbands of the brass mountain"
	desc = "Серия горячих латунных нарукавных повязок. Вызывает сильное желание принести свет непросвещенным посредством явного насилия."
	icon_state = "ratvararmwraps"
	item_state = "ratvararmwraps"
	resistance_flags = FIRE_PROOF | ACID_PROOF
	armor_type = /datum/armor/brassmountain
	enhancement = 4 //The artifice of Ratvar is unmatched except when it is.
	secondary_trait = TRAIT_STRONG_GRABBER

/obj/item/clothing/gloves/fingerless/pugilist/rapid
	name = "Bands of the North Star"
	desc = "Нарукавные повязки смертоносного мастера боевых искусств. Заставляет вас очень сильно хотеть положить конец злу чрезвычайно жестоким способом."
	icon_state = "rapid"
	item_state = "rapid"
	enhancement = 10 //omae wa mou shindeiru
	wound_enhancement = 10
	var/warcry = "AT"
	secondary_trait = TRAIT_NOSOFTCRIT //basically extra health

/obj/item/clothing/gloves/fingerless/pugilist/rapid/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, GLOVE_TRAIT)

/obj/item/clothing/gloves/fingerless/pugilist/rapid/Touch(atom/target, proximity = TRUE)
	if(!isliving(target))
		return

	var/mob/living/M = loc
	M.SetNextAction(CLICK_CD_RAPID)
	if(warcry)
		M.say("[warcry]", ignore_spam = TRUE, forced = TRUE)

	return NO_AUTO_CLICKDELAY_HANDLING | ATTACK_IGNORE_ACTION

/obj/item/clothing/gloves/fingerless/pugilist/rapid/AltClick(mob/user)
	var/input = stripped_input(user,"What do you want your battlecry to be? Max length of 6 characters.", ,"", 7)
	if(input)
		warcry = input

/obj/item/clothing/gloves/fingerless/pugilist/hug
	name = "Hugs of the North Star"
	desc = "Повязки скромного друга. Вам очень хочется пойти, чтобы все знали, как сильно вы их цените!"
	icon_state = "rapid"
	item_state = "rapid"
	enhancement = 0
	secondary_trait = TRAIT_PACIFISM //You are only here to hug and be friends!

/obj/item/clothing/gloves/fingerless/pugilist/hug/Touch(mob/target, proximity = TRUE)
	if(!isliving(target))
		return

	var/mob/living/M = loc

	if(M.a_intent != INTENT_HELP)
		return FALSE
	if(target.stat != CONSCIOUS) //Can't hug people who are dying/dead
		return FALSE
	else
		M.SetNextAction(CLICK_CD_RAPID)

	return NO_AUTO_CLICKDELAY_HANDLING | ATTACK_IGNORE_ACTION

/obj/item/clothing/gloves/fingerless/ablative
	name = "ablative armwraps"
	desc = "Нарукавники изготовлены из очень прочного светоотражающего металла. Имеет побочный эффект поглощения ударов."
	siemens_coefficient = 0
	icon_state = "ablative_armwraps"
	item_state = "ablative_armwraps"
	block_parry_data = /datum/block_parry_data/ablative_armwraps
	var/wornonce = FALSE

/obj/item/clothing/gloves/fingerless/ablative/proc/get_component_parry_data(datum/source, parrying_method, datum/parrying_item_mob_or_art, list/backup_items, list/override)
	if(parrying_method && !(parrying_method == UNARMED_PARRY))
		return
	override[src] = ITEM_PARRY

/obj/item/clothing/gloves/fingerless/ablative/equipped(mob/user, slot)
	. = ..()
	if(current_equipped_slot == ITEM_SLOT_GLOVES)
		RegisterSignal(user, COMSIG_LIVING_ACTIVE_PARRY_START, PROC_REF(get_component_parry_data))
		wornonce = TRUE

/obj/item/clothing/gloves/fingerless/ablative/dropped(mob/user)
	. = ..()
	if(wornonce)
		UnregisterSignal(user, COMSIG_LIVING_ACTIVE_PARRY_START)
		wornonce = FALSE

/obj/item/clothing/gloves/fingerless/ablative/can_active_parry(mob/user)
	var/mob/living/carbon/human/H = user
	if(!istype(H))
		return FALSE
	return src == H.gloves

/obj/item/clothing/gloves/fingerless/ablative/on_active_parry(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, list/block_return, parry_efficiency, parry_time)
	. = ..()
	if(parry_efficiency > 0)
		owner.visible_message("<span class='warning'>[owner] deflects \the [object] with their armwraps!</span>")

/datum/block_parry_data/ablative_armwraps
	parry_stamina_cost = 4
	parry_attack_types = ATTACK_TYPE_UNARMED | ATTACK_TYPE_PROJECTILE | ATTACK_TYPE_TACKLE | ATTACK_TYPE_THROWN | ATTACK_TYPE_MELEE
	parry_flags = NONE

	parry_time_windup = 0
	parry_time_spindown = 0
	parry_time_active = 7.5

	parry_time_perfect = 1
	parry_time_perfect_leeway = 7.5
	parry_imperfect_falloff_percent = 20
	parry_efficiency_perfect = 100
	parry_time_perfect_leeway_override = list(
		TEXT_ATTACK_TYPE_MELEE = 1
	)

	parry_efficiency_considered_successful = 0.01
	parry_efficiency_to_counterattack = INFINITY	// no auto counter
	parry_max_attacks = INFINITY
	parry_failed_cooldown_duration = 1.5 SECONDS
	parry_failed_stagger_duration = 1.5 SECONDS
	parry_cooldown = 0

/obj/item/clothing/gloves/fingerless/pugilist/mauler
	name = "mauler gauntlets"
	desc = "Пластитановые рукавицы, покрытые толстым углеродным материалом наноткани и имплантированные нанитовыми инжекторами, которые увеличивают силу владельца в шесть раз."
	icon_state = "mauler_gauntlets"
	item_state = "mauler_gauntlets"
	transfer_prints = FALSE
	body_parts_covered = ARMS|HANDS
	cold_protection = ARMS|HANDS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	max_heat_protection_temperature = GLOVES_MAX_TEMP_PROTECT
	armor_type = /datum/armor/mauler
	siemens_coefficient = 0
	permeability_coefficient = 0.05
	strip_delay = 80
	enhancement = 16 // same as the changeling gauntlets but without changeling utility
	wound_enhancement = 16
	silent = TRUE
	inherited_trait = TRAIT_CHUNKYFINGERS // your fingers are fat because the gloves are
	secondary_trait = TRAIT_MAULER // commit table slam
	var/nextnanitesloop
	var/list/not_allowed_list = list("Captain", "Blueshield", "Head of Security", "Warden", "Detective", "Security Officer", "Peacekeeper")

/obj/item/clothing/gloves/fingerless/pugilist/mauler/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, GLOVE_TRAIT)

/obj/item/clothing/gloves/fingerless/pugilist/mauler/equipped(mob/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_GLOVES)
		wornonce = TRUE
		if((HAS_TRAIT(user, TRAIT_NOPUGILIST)))
			return
		if(user.mind?.assigned_role in not_allowed_list)
			var/static/list/zones = list(BODY_ZONE_R_ARM, BODY_ZONE_L_ARM)
			var/mob/living/carbon/human/H = user
			for(var/zone in zones)
				var/obj/item/bodypart/BP = H.get_bodypart(zone)
				if(BP)
					BP.drop_limb()
					H.emote("realagony")
					SEND_SIGNAL(user, COMSIG_ADD_MOOD_EVENT, "dismembered", /datum/mood_event/dismembered)
			return
		use_mauls(user, TRUE)
		ADD_TRAIT(user, TRAIT_NOSOFTCRIT, GLOVE_TRAIT)
		RegisterSignal(user, COMSIG_LIVING_COMBAT_ENABLED, PROC_REF(injectnanites))

/obj/item/clothing/gloves/fingerless/pugilist/mauler/dropped(mob/user)
	. = ..()
	if(wornonce)
		wornonce = FALSE
		if((HAS_TRAIT(user, TRAIT_NOPUGILIST)))
			return
		use_mauls(user, FALSE)
	REMOVE_TRAIT(user, TRAIT_NOSOFTCRIT, GLOVE_TRAIT)
	UnregisterSignal(user, COMSIG_LIVING_COMBAT_ENABLED, PROC_REF(injectnanites))


/obj/item/clothing/gloves/fingerless/pugilist/mauler/proc/use_mauls(mob/user, maul)
	if(maul)
		if(ishuman(user))
			var/mob/living/carbon/human/H = user
			H.dna?.species?.attack_sound_override = 'sound/weapons/mauler_punch.ogg'
			if(silent)
				to_chat(H, "<span class='danger'>You feel prickles around your wrists as [src] cling to them - strength courses through your veins!</span>")

/obj/item/clothing/gloves/fingerless/pugilist/mauler/proc/injectnanites(mob/living/user, was_forced = FALSE)
	if(SEND_SIGNAL(user, COMSIG_COMBAT_MODE_CHECK, COMBAT_MODE_TOGGLED) && world.time >= nextnanitesloop)
		if(user.get_item_by_slot(ITEM_SLOT_GLOVES) != src)
			return
		nextnanitesloop = world.time + 5 MINUTES
		user.reagents.add_reagent(/datum/reagent/medicine/syndicate_nanites, 10)
		user.reagents.add_reagent(/datum/reagent/medicine/lesser_syndicate_nanites, 10)
		user.playsound_local(user, 'sound/misc/adrenalinject.ogg', 100, 0, pressure_affected = FALSE)

/obj/item/clothing/gloves/fingerless/pugilist/mauler/examine(mob/user)
	. = ..()
	if(user.get_item_by_slot(ITEM_SLOT_GLOVES) == src)
		if(world.time >= nextnanitesloop)
			. += "<span class='notice'>The built-in nanite injector is ready for use.</span>"
		else
			. += "<span class='notice'>[DisplayTimeText(nextnanitesloop - world.time)] left before the nanite injector can be used again."

/obj/item/clothing/gloves/botanic_leather
	name = "botanist's leather gloves"
	desc = "Эти кожаные перчатки защищают от шипов, зазубрин, колючек, шипов и других вредных предметов растительного происхождения.  Они также довольно теплые."
	icon_state = "leather"
	item_state = "ggloves"
	permeability_coefficient = 0.9
	cold_protection = HANDS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	heat_protection = HANDS
	max_heat_protection_temperature = GLOVES_MAX_TEMP_PROTECT
	resistance_flags = NONE
	armor_type = /datum/armor/leather_and_refills
	strip_mod = 0.9

/obj/item/clothing/gloves/combat
	name = "combat gloves"
	desc = "Эти тактические перчатки огнестойкие и ударопрочные."
	icon_state = "combat"
	item_state = "blackgloves"
	siemens_coefficient = 0
	permeability_coefficient = 0.05
	strip_delay = 80
	cold_protection = HANDS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	heat_protection = HANDS
	max_heat_protection_temperature = GLOVES_MAX_TEMP_PROTECT
	resistance_flags = NONE
	armor_type = /datum/armor/combat_and_martial_arts
	strip_mod = 1.5

/obj/item/clothing/gloves/combat/centcom
	name = "CentCom gloves"
	desc = "Экзотические зеленые перчатки с красивой золотой отделкой, изумрудным противоударным покрытием и встроенным термобарьером. Шикарный. Вручается командирам ЦентКома."
	icon_state = "centcom"
	item_state = "centcom"

/obj/item/clothing/gloves/bracer
	name = "bone bracers"
	desc = "Для тех случаев, когда ожидаешь, что тебя ударят по запястью. Обеспечивает скромную защиту ваших рук."
	icon_state = "bracers"
	item_state = "bracers"
	transfer_prints = TRUE
	strip_delay = 40
	equip_delay_other = 20
	body_parts_covered = ARMS
	cold_protection = ARMS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	max_heat_protection_temperature = GLOVES_MAX_TEMP_PROTECT
	resistance_flags = NONE
	armor_type = /datum/armor/bracer

/obj/item/clothing/gloves/thief
	name = "black gloves"
	desc = "Перчатки изготовлены из не подвергающейся трению изоляционной ткани, которую легче украсть у людей."
	icon_state = "thief"
	item_state = "sprayon"
	siemens_coefficient = 0
	permeability_coefficient = 0.05
	strip_delay = 80
	transfer_prints = FALSE
	strip_mod = 5
	strip_silence = TRUE

/obj/item/clothing/gloves/evening
	name = "evening gloves"
	desc = "Тонкие красивые перчатки, предназначенные для использования в царственном женском наряде. Бирка на подоле гласит, что они были «горничными» в Космическом Китае. Вероятно, они предназначались для использования в каком-то фетише горничных."
	icon_state = "evening"
	item_state = "evening"
	transfer_prints = TRUE
	cold_protection = HANDS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	heat_protection = HANDS
	max_heat_protection_temperature = COAT_MAX_TEMP_PROTECT
	strip_mod = 0.9

/obj/item/clothing/gloves/evening/black
	name = "midnight gloves"
	desc = "Тонкие красивые перчатки, предназначенные для использования в сексуальном женственном наряде. На бирке на подоле указано, что они отлично сочетаются с черными чулками."
	icon_state = "eveningblack"
	item_state = "eveningblack"

/obj/item/clothing/gloves/polymaid
	name = "polychromic maid gloves"
	desc = "Разноцветные перчатки горничной!"
	icon_state = "maid_arms"
	unique_reskin = list(
		"Purple" = list("icon_state" = "maid_arms_p")
	)

/obj/item/clothing/gloves/polymaid/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#333333", "#FFFFFF"), 2)
