// This code handles different species in the game.

GLOBAL_LIST_EMPTY(roundstart_races)
GLOBAL_LIST_EMPTY(roundstart_race_names)

/**
 * # species datum
 *
 * Datum that handles different species in the game.
 *
 * This datum handles species in the game, such as lizardpeople, mothmen, zombies, skeletons, etc.
 * It is used in [carbon humans][mob/living/carbon/human] to determine various things about them, like their food preferences, if they have biological genders, their damage resistances, and more.
 *
 */
/datum/species
	///If the game needs to manually check your race to do something not included in a proc here, it will use this.
	var/id
	// Служебная форма выбирает конкретный путь до перестройки тела и не занимает ID в реестре.
	var/form_selector
	//This is used if you want to use a different species' limb sprites.
	var/limbs_id
	///This is the fluff name. They are displayed on health analyzers and in the character setup menu. Leave them generic for other servers to customize.
	var/name
	// Default color. If mutant colors are disabled, this is the color that will be used by that race.
	var/default_color = "#FFF"
	// Цвет подписи вида при осмотре и медицинском обследовании.
	var/examine_color = "#18d855"
	/// Show the body-size field in character setup even if mutant colors are not editable.
	var/allow_custom_body_size = FALSE // Bluemoon ADD

	///Whether or not the race has sexual characteristics (biological genders). At the moment this is only FALSE for skeletons and shadows
	var/sexes = TRUE
	var/has_field_of_vision = TRUE

	///Clothing offsets. If a species has a different body than other species, you can offset clothing so they look less weird.
	var/list/offset_features = list(
		OFFSET_UNIFORM = list(0,0),
		OFFSET_UNDERWEAR = list(0,0),
		OFFSET_SOCKS = list(0,0),
		OFFSET_SHIRT = list(0,0),
		OFFSET_ID = list(0,0),
		OFFSET_GLOVES = list(0,0),
		OFFSET_WRISTS = list(0,0),
		OFFSET_GLASSES = list(0,0),
		OFFSET_EARS = list(0,0),
		OFFSET_SHOES = list(0,0),
		OFFSET_S_STORE = list(0,0),
		OFFSET_FACEMASK = list(0,0),
		OFFSET_HEAD = list(0,0),
		OFFSET_EYES = list(0,0),
		OFFSET_LIPS = list(0,0),
		OFFSET_BELT = list(0,0),
		OFFSET_BACK = list(0,0),
		OFFSET_HAIR = list(0,0),
		OFFSET_FHAIR = list(0,0),
		OFFSET_SUIT = list(0,0),
		OFFSET_NECK = list(0,0),
		OFFSET_MUTPARTS = list(0,0)
		)

	///This allows races to have specific hair colors. If null, it uses the H's hair/facial hair colors. If "mutcolor", it uses the H's mutant_color. If "fixedmutcolor", it uses fixedmutcolor
	var/hair_color
	///The alpha used by the hair. 255 is completely solid, 0 is invisible.
	var/hair_alpha = 255
	///The gradient style used for the mob's hair.
	var/grad_style
	///The gradient color used to color the gradient.
	var/grad_color

	///Does the species use skintones or not? As of now only used by humans.
	var/use_skintones = FALSE
	///If your race bleeds something other than bog standard blood, change this to reagent id. For example, ethereals bleed liquid electricity.
	var/exotic_blood = ""
	/// Fixed blood type for species that do not use the regular ABO groups.
	var/exotic_bloodtype = ""
	/// Assume human as the default blood colour, override this default by species subtypes
	var/exotic_blood_color = BLOOD_COLOR_HUMAN
	/// Which blend mode should this species blood use?
	var/exotic_blood_blend_mode = BLEND_MULTIPLY
	///What the species drops when gibbed by a gibber machine.
	var/meat = /obj/item/reagent_containers/food/snacks/meat/slab/human //What the species drops on gibbing
	var/list/gib_types = list(/obj/effect/gibspawner/human, /obj/effect/gibspawner/human/bodypartless)
	///What skin the species drops when gibbed by a gibber machine.
	var/skinned_type
	///Bitfield for food types that the species likes, giving them a mood boost. Lizards like meat, for example.
	var/liked_food = NONE
	///Bitfield for food types that the species dislikes, giving them disgust. Humans hate raw food, for example.
	var/disliked_food = GROSS
	///Bitfield for food types that the species absolutely hates, giving them even more disgust than disliked food. Meat is "toxic" to moths, for example.
	var/toxic_food = TOXIC
	///Inventory slots the race can't equip stuff to. Golems cannot wear jumpsuits, for example.
	var/list/no_equip = list()
	/// Allows the species to equip items that normally require a jumpsuit without having one equipped. Used by golems.
	var/nojumpsuit = FALSE
	var/blacklisted = 0 //Flag to exclude from green slime core species.
	var/dangerous_existence //A flag for transformation spells that tells them "hey if you turn a person into one of these without preperation, they'll probably die!"
	///Affects the speech message, for example: Motharula flutters, "My speech message is flutters!"
	var/say_mod = "говорит"
	/// What languages this species can understand and say.
	/// Use a [language holder datum][/datum/language_holder] typepath in this var.
	/// Should never be null.
	var/datum/language_holder/species_language_holder = /datum/language_holder/human_basic
	/**
	  * Visible CURRENT bodyparts that are unique to a species.
	  * DO NOT USE THIS AS A LIST OF ALL POSSIBLE BODYPARTS AS IT WILL FUCK
	  * SHIT UP! Changes to this list for non-species specific bodyparts (ie
	  * cat ears and tails) should be assigned at organ level if possible.
	  * Assoc values are defaults for given bodyparts, also modified by aforementioned organs.
	  * They also allow for faster '[]' list access versus 'in'. Other than that, they are useless right now.
	  * Layer hiding is handled by [/datum/species/proc/handle_mutant_bodyparts] below.
	  */
	var/list/mutant_bodyparts = list()
	///Multiplier for the race's speed. Positive numbers make it move slower, negative numbers make it move faster.
	var/speedmod = 0
	///Percentage modifier for overall defense of the race, or less defense, if it's negative.
	var/armor = 0
	///multiplier for brute damage
	var/brutemod = 1
	///multiplier for burn damage
	var/burnmod = 1
	///multiplier for damage from cold temperature
	var/coldmod = 1
	///moves their safe minimum temp by this value.
	var/cold_offset = 0
	///moves their safe maximum temp by this value.
	var/hot_offset = 0
	///multiplier for damage from hot temperature
	var/heatmod = 1
	///multiplier for stun durations
	var/stunmod = 1
	///multiplier for money paid at payday
	var/payday_modifier = 1
	///Type of damage attack does. Ethereals attack with burn damage for example.
	var/attack_type = BRUTE	// multiplier for stun duration
	///Lowest possible punch damage this species can give. If this is set to 0, punches will always miss.
	var/punchdamagelow = 1
	///Highest possible punch damage this species can give.
	var/punchdamagehigh = 10
	///Damage at which punches from this race will stun
	var/punchstunthreshold = 10 //yes it should be to the attacked race but it's not useful that way even if it's logical
	var/punchwoundbonus = 0 // additional wound bonus. generally zero.
	/// Additional wound bonus from sharp unarmed attacks against a limb with no wound armor.
	var/punch_bare_wound_bonus = 0 // Bluemoon ADD
	///Base electrocution coefficient.  Basically a multiplier for damage from electrocutions.
	var/siemens_coeff = 1
	///What kind of damage overlays (if any) appear on our species when wounded? If this is "", does not add an overlay.
	var/damage_overlay_type = "human"
	///To use MUTCOLOR with a fixed color that's independent of the mcolor feature in DNA.
	var/fixed_mut_color = ""
	///Special mutation that can be found in the genepool exclusively in this species. Dont leave empty or changing species will be a headache
	var/inert_mutation = DWARFISM
	///Sounds to override barefeet walking
	var/list/special_step_sounds
	///Special sound for grabbing
	var/grab_sound
	/// A path to an outfit that is important for species life e.g. plasmaman outfit
	var/datum/outfit/outfit_important_for_life

	///Is this species a flying species? Used as an easy check for some things
	var/flying_species = FALSE
	///The actual flying ability given to flying species
	var/datum/action/innate/flight/fly
	///Current wings icon
	var/wings_icon = "Angel"
	//Dictates which wing icons are allowed for a given species. If count is >1 a radial menu is used to choose between all icons in list
	var/list/wings_icons = SPECIES_WINGS_ANGEL

	///Species-only traits. Can be found in [code/__DEFINES/DNA.dm]
	var/list/species_traits = list(HAS_FLESH,HAS_BONE) //by default they can scar and have bones/flesh unless set to something else
	///Generic traits tied to having the species.
	var/list/inherent_traits = list() //list(TRAIT_ADVANCEDTOOLUSER)
	var/list/inherent_factions
	// Описания для AddElement и только фактически подключённые элементы этой формы.
	var/list/inherent_elements
	var/tmp/list/species_elements
	/// List of biotypes the mob belongs to. Used by diseases.
	var/inherent_biotypes = MOB_ORGANIC|MOB_HUMANOID

	var/list/blacklisted_quirks = list() // Quirks that will be removed upon gaining this species, to be defined by species
	var/list/removed_quirks = list() // Quirks that got removed due to being blacklisted, and will be restored when on_species_loss() is called
	var/balance_point_values = FALSE	//If true, will balance point values on species gain after removing blacklisted quirks. Use this for roundstart species with blacklisted quirks that people may attempt to use to powergame trait points.

	///Punch-specific attack verb.
	var/attack_verb = "punch"
	///
	var/sound/attack_sound = 'sound/weapons/punch1.ogg'
	var/sound/miss_sound = 'sound/weapons/punchmiss.ogg'
	var/attack_sound_override = null

	var/list/mob/living/ignored_by = list()	// list of mobs that will ignore this species
	//Breathing!
	// Газ для предупреждений об удушье. Газообмен определяет установленный орган дыхания.
	var/breathid = "o2"

	// Предмет, выдаваемый в руки. В состав органов не входит.
	var/obj/item/mutanthands

	var/override_float = FALSE

	//Citadel snowflake
	var/fixed_mut_color2 = ""
	var/fixed_mut_color3 = ""
	var/whitelisted = 0 		//Is this species restricted to certain players?
	var/whitelist = list() 		//List the ckeys that can use this species, if it's whitelisted.: list("John Doe", "poopface666", "SeeALiggerPullTheTrigger") Spaces & capitalization can be included or ignored entirely for each key as it checks for both.
	var/icon_limbs //Overrides the icon used for the limbs of this species. Mainly for downstream, and also because hardcoded icons disgust me. Implemented and maintained as a favor in return for a downstream's implementation of synths.
	var/species_category

	var/tail_type //type of tail i.e. mam_tail
	var/wagging_type //type of wagging i.e. waggingtail_lizard

	/// Our default override for typing indicator state
	var/typing_indicator_state
	//SKYRAT SNOWFLAKE
	var/list/languagewhitelist = list()

	//the ids you can use for your species, if empty, it means default only and not changeable
	var/list/allowed_limb_ids

	//override for the icon path used when setting bodypart overlays. Intended for species that don't fit in the standard 32x32 files.
	var/override_bp_icon
	//the icon state of the eyes this species has
	var/eye_type = "normal"
	/// Стили моргания, доступные расе; null - все из GLOB.blink_styles.
	var/list/allowed_blink_styles
	/// Стиль моргания, который раса выбирает по умолчанию.
	var/default_blink_style = BLINK_STYLE_NORMAL

	///For custom overrides for species ass images
	var/icon/ass_image

	/// List of family heirlooms this species can get with the family heirloom quirk. List of types.
	var/list/family_heirlooms

	/// BLUEMOON ADD START - если брут или бёрн ниже этого порога, то урон не наносится
	var/minimal_damage_threshold = 0
	// BLUEMOON ADD END

	COOLDOWN_DECLARE(ass) // SPLURT ADDITION: ASS-SMACK COOLDOWN

	// Дерево: ID части тела → зоны доступа → роли с описаниями сокетов.
	// Изменения выполняются через set_organ_socket(), сохраняя неизменяемость общих ветвей.
	var/list/organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue),
			),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart),
			ORGAN_SLOT_LUNGS = new /datum/organ_socket/organ(/obj/item/organ/lungs),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach),
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_APPENDIX = new /datum/organ_socket/organ(/obj/item/organ/appendix),
			),
		),
	)
	// Замена всей схемы или дополнения к исходному набору моба. Ключом служит постоянный ID места.
	var/list/limb_layout
	var/list/limb_additions
	var/tmp/list/indexed_organ_layout
	var/tmp/list/organ_slot_index
	var/tmp/list/vital_organ_slots
	var/tmp/list/absent_organ_functions
	// Только простые действия этого экземпляра вида. При копировании ДНК они выдаются заново.
	var/tmp/list/species_actions
	// Тип заклинания → начальный заряд. Без значения сохраняется заряд самого заклинания.
	var/list/inherent_spells
	var/tmp/list/species_spells
	// Заменяемые функции вида используют те же запросы и подтверждения, что и органы.
	var/list/life_functions
	// Собственный вклад вида в коэффициенты тела; сторонние источники сохраняются при смене вида.
	var/list/physiology_modifiers
	// Специальный обработчик имеет приоритет над общей привязкой вида для того же сигнала.
	var/list/species_signals
	// Общие реакции действуют только между получением и потерей этого экземпляра вида.
	var/static/list/body_signal_handlers = list(
		COMSIG_HUMAN_BODY_FORM_CHANGED = PROC_REF(on_body_form_changed),
		COMSIG_CARBON_POST_ATTACH_LIMB = PROC_REF(on_limb_attached),
		COMSIG_CARBON_POST_REMOVE_LIMB = PROC_REF(on_limb_removed),
		COMSIG_CARBON_LIMB_DESTROYED = PROC_REF(on_limb_removed),
		COMSIG_MOB_EQUIPPED_ITEM = PROC_REF(on_clothing_changed),
		COMSIG_HUMAN_SLOT_CLEARED = PROC_REF(on_clothing_changed),
		COMSIG_CARBON_POST_BIOLOGY = PROC_REF(on_body_life),
		COMSIG_CARBON_STOMACH_DIGESTION = PROC_REF(on_stomach_digestion),
		COMSIG_CARBON_POST_DEATH = PROC_REF(on_body_death),
		COMSIG_CARBON_ENVIRONMENT = PROC_REF(on_body_environment),
		COMSIG_CARBON_FIRE = PROC_REF(on_body_fire),
		COMSIG_CARBON_RADIATION = PROC_REF(on_body_radiation),
		COMSIG_CARBON_PRE_BREATH = PROC_REF(on_body_breath),
		COMSIG_CARBON_PRE_IGNITE = PROC_REF(on_body_ignite),
		COMSIG_CARBON_PRE_EXTINGUISH = PROC_REF(on_body_extinguish),
	)

///////////
// PROCS //
///////////

// Любое изменение заменяет корень дерева. В Life и при поиске используется готовый индекс.
/datum/species/proc/organ_slots()
	RETURN_TYPE(/list)
	if(indexed_organ_layout == organ_layout && organ_slot_index)
		return organ_slot_index
	QDEL_LIST_ASSOC_VAL(organ_slot_index)
	organ_slot_index = list()
	vital_organ_slots = list()
	absent_organ_functions = list()
	indexed_organ_layout = organ_layout
	for(var/limb_id in organ_layout)
		if(!istext(limb_id) || !islist(organ_layout[limb_id]))
			CRASH("Схема [type] должна начинаться с ID части тела и списка её зон и сокетов.")
		var/datum/limb_slot/limb = limb_layout?[limb_id] || limb_additions?[limb_id]
		var/zone = limb?.zone || limb_id
		if(!(zone in BODY_ZONE_LIST_ALL) && zone != "abstract")
			CRASH("Неизвестная часть [limb_id] в схеме органов [type].")
		index_organ_branch(organ_layout[limb_id], limb_id, zone, list(organ_layout))
	return organ_slot_index

/datum/species/proc/index_organ_branch(list/branch, limb_id, zone, list/ancestors)
	if(branch in ancestors)
		CRASH("Циклическая схема органов [type].")
	ancestors += list(branch)
	for(var/key in branch)
		var/value = branch[key]
		if(islist(value))
			if(!(key in BODY_ZONE_LIST_ALL) || check_zone(key) != check_zone(zone))
				CRASH("Зона [key] не принадлежит части [limb_id] в схеме [type].")
			index_organ_branch(value, limb_id, key, ancestors)
			continue
		var/datum/organ_socket/socket = value
		if(!istext(key) || !istype(socket) || QDELETED(socket))
			CRASH("Роль [key] в схеме [type] должна содержать описание сокета.")
		if(organ_slot_index[key])
			CRASH("Роль [key] повторяется в схеме органов [type].")
		organ_slot_index[key] = new /datum/organ_slot(socket, limb_id, zone)
		if(istype(socket, /datum/organ_socket/organ))
			var/obj/item/organ/organ_type = socket.item_type
			if(initial(organ_type.organ_flags) & ORGAN_VITAL)
				vital_organ_slots[key] = organ_type
			var/stage = initial(organ_type.absence_stage)
			var/handler = initial(organ_type.absence_handler)
			if(!isnull(stage) || !isnull(handler))
				if(!istext(stage) || !length(stage) || !handler || istext(handler))
					CRASH("Для [organ_type] в сокете [key] вида [type] нужны и сигнал отсутствия, и абсолютный путь обработчика.")
				var/list/stage_functions = absent_organ_functions[stage]
				if(!stage_functions)
					stage_functions = list()
					absent_organ_functions[stage] = stage_functions
				stage_functions[key] = handler
	ancestors.Cut(length(ancestors), length(ancestors) + 1)

/datum/species/proc/resolve_organ_socket(slot)
	RETURN_TYPE(/datum/organ_slot)
	if(!istext(slot))
		return null
	var/list/slots = organ_slots()
	return slots[slot]

/datum/species/proc/resolve_consciousness_socket()
	RETURN_TYPE(/datum/organ_socket/consciousness)
	var/datum/organ_socket/consciousness/socket = resolve_organ_socket(ORGAN_SLOT_BRAIN)?.socket
	return istype(socket) ? socket : null

// Изменение индивидуальной анатомии одновременно инвалидирует все производные индексы.
/datum/species/proc/set_organ_socket(slot, datum/organ_socket/socket, limb_id, zone)
	var/datum/organ_slot/previous = resolve_organ_socket(slot)
	var/list/next = organ_layout_without_slot(organ_layout, slot)
	if(socket)
		if(!limb_id)
			limb_id = previous?.limb_id
		if(!zone && previous && previous.limb_id == limb_id)
			zone = previous.zone
		if(!limb_id && istype(socket, /datum/organ_socket/organ))
			var/obj/item/organ/organ_type = socket.item_type
			zone = initial(organ_type.zone)
			limb_id = check_zone(zone)
		var/datum/limb_slot/limb = limb_layout?[limb_id] || limb_additions?[limb_id]
		var/limb_zone = limb?.zone || limb_id
		if(!limb_id)
			CRASH("Для нового сокета [slot] в [type] требуется часть тела.")
		if(!zone)
			zone = limb_zone
		var/list/target = next[limb_id]
		if(!target)
			target = list()
			next[limb_id] = target
		if(zone != limb_zone)
			if(!target[zone])
				target[zone] = list()
			target = target[zone]
		target[slot] = socket
	organ_layout = next
	organ_slots()

/datum/species/New()

	if(!limbs_id)	//if we havent set a limbs id to use, just use our own id
		mutant_bodyparts["limbs_id"] = id //done this way to be non-intrusive to the existing system
	else
		mutant_bodyparts["limbs_id"] = limbs_id
	..()

	//update our mutant bodyparts to include unlocked ones
	mutant_bodyparts += GLOB.unlocked_mutant_parts

// Эталоны принадлежат реестру. Настройки и тела получают собственные экземпляры.
/proc/register_species_types()
	for(var/datum/species/species_type as anything in subtypesof(/datum/species))
		if(initial(species_type.form_selector))
			continue
		var/datum/species/species = new species_type
		if(!istext(species.id) || !length(trimtext(species.id)))
			stack_trace("Вид [species_type] без корректного ID пропущен. Проверьте путь модульного переопределения.")
			qdel(species)
			continue
		if(GLOB.species_list[species.id])
			stack_trace("ID [species.id] уже занят [GLOB.species_list[species.id]], пропущен [species_type].")
			qdel(species)
			continue
		GLOB.species_list[species.id] = species_type
		GLOB.species_datums[species.id] = species

// Выбор разрешается ровно один раз. Защищаем тело от вложенных и циклических селекторов.
/proc/resolve_species_form(datum/species/requested)
	if(!ispath(requested, /datum/species) && (!istype(requested) || QDELETED(requested)))
		return
	var/selector = initial(requested.form_selector)
	if(!selector)
		return requested
	var/datum/species/selected = call(selector)()
	if(ispath(selected, /datum/species) && !initial(selected.form_selector))
		return selected

/datum/species/proc/on_form_selected(mob/living/carbon/body)
	return

// Старые ID читаем только на границе сохранений. Меню принимает актуальные ID.
/proc/resolve_saved_species_type(species_id)
	if(!istext(species_id))
		return null
	switch(species_id)
		if("avian", "aquatic")
			species_id = SPECIES_MAMMAL
		if("moth")
			species_id = SPECIES_INSECT
	return GLOB.species_list[species_id]

/proc/generate_selectable_species()
	var/list/available_ids = list()
	var/list/labels = list()
	for(var/species_id in GLOB.species_datums)
		var/datum/species/species = GLOB.species_datums[species_id]
		if(!species.check_roundstart_eligible())
			continue
		available_ids += species_id
		var/label = species.name
		if(label in labels)
			label = "[label] ([species_id])"
		labels[label] = species_id
	if(!length(available_ids))
		var/datum/species/human_species = GLOB.species_datums[SPECIES_HUMAN]
		available_ids += SPECIES_HUMAN
		labels[human_species.name] = SPECIES_HUMAN
	GLOB.roundstart_races = available_ids
	GLOB.roundstart_race_names = sort_list(labels)

/datum/species/proc/has_species_access(client/player)
	if(!whitelisted || player?.holder)
		return TRUE
	return player && length(whitelist) && is_key_in_whitelist(player.ckey, whitelist)

/proc/can_select_species(species_id, client/player)
	if(!istext(species_id) || !(species_id in GLOB.roundstart_races))
		return FALSE
	var/datum/species/species = GLOB.species_datums[species_id]
	return species?.has_species_access(player)

// Вызывается из Initialize() мозга. Закрытые виды доступны только при явном выборе
// в редакторе, поскольку проверка персонального списка может приостановить выполнение.
/proc/new_roundstart_species()
	var/list/candidates = GLOB.roundstart_races
	while(length(candidates))
		var/species_id = pick(candidates)
		var/datum/species/species = GLOB.species_datums[species_id]
		if(species && !species.whitelisted)
			return new species.type
		// Копия нужна только при первом отказе. Общий список не меняем.
		if(candidates == GLOB.roundstart_races)
			candidates = candidates.Copy()
		candidates -= species_id
	return new /datum/species/human

/**
 * Checks if a species is eligible to be picked at roundstart.
 *
 * Checks the config to see if this species is allowed to be picked in the character setup menu.
 * Used by [/proc/generate_selectable_species].
 */
/datum/species/proc/check_roundstart_eligible()
	if(id in (CONFIG_GET(keyed_list/roundstart_races)))
		return TRUE
	return FALSE

/**
 * Короткое описание вида для панели профиля персонажа.
 * Возвращает список абзацев или null, если у вида нет описания.
 */
/datum/species/proc/get_species_description()
	return null

/**
 * Полный лор вида для панели профиля персонажа.
 * Возвращает список абзацев или null, если у вида нет лора.
 */
/datum/species/proc/get_species_lore()
	return null

/// Склеивает описание и лор вида в один текст для панели профиля.
/datum/species/proc/get_species_lore_text()
	var/list/parts = list()
	var/list/description = get_species_description()
	var/list/lore = get_species_lore()
	if(description)
		parts += description
	if(lore)
		parts += lore
	if(!length(parts))
		return ""
	return jointext(parts, "\n\n")

/**
 * Generates a random name for a carbon.
 *
 * This generates a random unique name based on a human's species and gender.
 * Arguments:
 * * gender - The gender that the name should adhere to. Use MALE for male names, use anything else for female names.
 * * unique - If true, ensures that this new name is not a duplicate of anyone else's name currently on the station.
 * * lastname - Does this species' naming system adhere to the last name system? Set to false if it doesn't.
 */
/datum/species/proc/random_name(gender,unique,lastname)
	if(unique)
		return random_unique_name(gender)

	var/randname
	if(gender == MALE)
		randname = pick(GLOB.first_names_male)
	else
		randname = pick(GLOB.first_names_female)

	if(lastname)
		randname += " [lastname]"
	else
		randname += " [pick(GLOB.last_names)]"

	return randname

/**
 * Copies some vars and properties over that should be kept when creating a copy of this species.
 *
 * Used by slimepeople to copy themselves, and by the DNA datum to hardset DNA to a species
 * Arguments:
 * * old_species - The species that the carbon used to be before copying
 */
/datum/species/proc/copy_properties_from(datum/species/old_species)
	mutant_bodyparts["limbs_id"] = old_species.mutant_bodyparts["limbs_id"]
	eye_type = old_species.eye_type
	organ_layout = deepCopyList(old_species.organ_layout)
	limb_layout = old_species.limb_layout?.Copy()
	limb_additions = old_species.limb_additions?.Copy()
	return

//Please override this locally if you want to define when what species qualifies for what rank if human authority is enforced.
/datum/species/proc/qualifies_for_rank(rank, list/features) //SPECIES JOB RESTRICTIONS
	//if(rank in GLOB.command_positions) Left as an example: The format qualifies for rank takes.
	//	return FALSE //It returns false when it runs the proc so they don't get jobs from the global list.
	return TRUE //It returns 1 to say they are a-okay to continue.

/// Only species with regular blood can use a blood group chosen in character setup.
/datum/species/proc/can_choose_blood_type()
	return !exotic_bloodtype && (!exotic_blood || exotic_blood == /datum/reagent/blood) \
		&& !(NOBLOOD in species_traits) && !(TRAIT_NOBLOOD in inherent_traits) && !(TRAIT_NOCLONE in inherent_traits) \
		&& !(inherent_biotypes & MOB_ROBOTIC) && !(TRAIT_ROBOTIC_ORGANISM in inherent_traits)

/**
 * Proc called when a carbon becomes this species.
 *
 * This sets up and adds/changes/removes things, qualities, abilities, and traits so that the transformation is as smooth and bugfree as possible.
 * Produces a [COMSIG_SPECIES_GAIN] signal.
 * Arguments:
 * * C - Carbon, this is whoever became the new species.
 * * old_species - The species that the carbon used to be before becoming this race, used for regenerating organs.
 * * pref_load - Preferences to be loaded from character setup, loads in preferred mutant things like bodyparts, digilegs, skin color, etc.
 */
/datum/species/proc/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	set waitfor = FALSE
	SHOULD_CALL_PARENT(TRUE)
	if(ishuman(C))
		var/mob/living/carbon/human/human = C
		if(length(physiology_modifiers))
			human.physiology.set_modifier(src, "species", physiology_modifiers)
		for(var/signal in body_signal_handlers)
			if(!species_signals?[signal] && !life_functions?[signal])
				RegisterSignal(C, signal, body_signal_handlers[signal])
		bind_reagent_reactions(C)
	for(var/signal in species_signals)
		if(!life_functions?[signal])
			RegisterSignal(C, signal, species_signals[signal])
	// Drop the items the new species can't wear
	for(var/slot_id in no_equip)
		var/obj/item/thing = C.get_item_by_slot(slot_id)
		if(thing && (!thing.species_exception || !is_type_in_list(src,thing.species_exception)))
			C.dropItemToGround(thing)

	C.mob_biotypes = inherent_biotypes

	if(!is_active_on(C))
		return
	// Новое место может появиться только при перестройке схемы. Без него сохраняем сам предмет с личностью.
	if(resolve_consciousness_socket() && C.consciousness_carrier && !C.limbs_by_id?[C.anatomy_limb_id(ORGAN_SLOT_BRAIN, resolve_organ_zone(ORGAN_SLOT_BRAIN))])
		C.consciousness_carrier.forceMove(C.drop_location())
		if(!is_active_on(C))
			return
	regenerate_organs(C, old_species)
	if(!is_active_on(C))
		return
	if(resolve_consciousness_socket() && !C.consciousness_carrier)
		// Повторное применение той же анатомии сохраняет пустой разъём.
		if(old_species?.resolve_consciousness_socket()?.item_type != resolve_consciousness_socket().item_type || !(C.flags_1 & INITIALIZED_1))
			C.create_consciousness_carrier()
			if(!is_active_on(C))
				return

	if(exotic_bloodtype && C.dna.blood_type != exotic_bloodtype)
		C.dna.blood_type = exotic_bloodtype

	if(old_species.mutanthands)
		for(var/obj/item/I in C.held_items)
			if(istype(I, old_species.mutanthands))
				qdel(I)

	if(mutanthands)
		// Drop items in hands
		// If you're lucky enough to have a TRAIT_NODROP item, then it stays.
		for(var/V in C.held_items)
			var/obj/item/I = V
			if(istype(I))
				C.dropItemToGround(I)
			else	//Entries in the list should only ever be items or null, so if it's not an item, we can assume it's an empty hand
				C.put_in_hands(new mutanthands())

	for(var/X in inherent_traits)
		ADD_TRAIT(C, X, SPECIES_TRAIT)
		if(!is_active_on(C))
			return

	for(var/slot in organ_slots())
		var/datum/organ_slot/place = resolve_organ_socket(slot)
		var/socket_type = place.socket.component_type
		if(!socket_type)
			continue
		var/datum/component/organ_socket/device = C.get_organ_socket(slot)
		if(device?.item && (!C.get_bodypart(place.limb_id) || !device.accepts(device.item)))
			var/obj/item/removed = device.disconnect()
			if(removed?.is_unclaimed_in(C))
				removed.forceMove(C.drop_location())
			if(!is_active_on(C))
				return
		if(!C.get_organ_socket(slot))
			C.AddComponent(socket_type, slot)
		if(!is_active_on(C))
			return

	if(C.hud_used)
		C.hud_used.update_locked_slots()
		refresh_physiology_hud(C)

	//lets remove those conflicting quirks
	remove_blacklisted_quirks(C)
	if(QDELETED(C) || C.dna?.species != src)
		return
	RegisterSignal(C, COMSIG_CARBON_QUIRK_ORGANS_CHANGED, PROC_REF(sync_quirk_organs))
	RegisterSignal(C, COMSIG_LIVING_MEDICAL_SCAN, PROC_REF(on_medical_scan))
	if(length(C.quirk_organ_grants) || length(C.roundstart_quirks))
		SEND_SIGNAL(C, COMSIG_CARBON_QUIRK_ORGANS_CHANGED)
		if(QDELETED(C) || C.dna?.species != src)
			return
	if(length(life_functions))
		register_life_functions(C, life_functions, PROC_REF(on_life_function))

	if(TRAIT_VIRUSIMMUNE in inherent_traits)
		for(var/datum/disease/A in C.diseases)
			A.cure(FALSE)

	if(flying_species)
		grant_flight_action(C)

	if(ishuman(C))
		var/mob/living/carbon/human/H = C
		if(NOGENITALS in H.dna.species.species_traits)
			H.give_genitals(TRUE) //call the clean up proc to delete anything on the mob then return.
		if(mutant_bodyparts["meat_type"]) //I can't believe it's come to the meat
			H.type_of_meat = GLOB.meat_types[H.dna.features["meat_type"]]

		if(H.client && has_field_of_vision && CONFIG_GET(flag/use_field_of_vision))
			H.LoadComponent(/datum/component/field_of_vision, H.field_of_vision_type)

	C.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/species, TRUE, multiplicative_slowdown = speedmod)

	if(ROBOTIC_LIMBS in species_traits)
		for(var/obj/item/bodypart/part as anything in C.bodyparts)
			if(part.native_limb && !C.extra_limb_slots?[part.limb_slot_id])
				part.change_bodypart_status(BODYPART_HYBRID, FALSE, TRUE)

	if(!is_active_on(C))
		return
	if(ishuman(C))
		if(!C.replace_species_languages(src) || !is_active_on(C))
			return
	else
		// У остальных углеродных тел собственный языковой шаблон сохраняется.
		var/datum/language_holder/gaining_holder = GLOB.prototype_language_holders[species_language_holder]
		C.copy_languages(gaining_holder, LANGUAGE_SPECIES)
		for(var/language in gaining_holder.blocked_languages)
			C.add_blocked_language(language, LANGUAGE_SPECIES)

	SEND_SIGNAL(C, COMSIG_SPECIES_GAIN, src, old_species)
	if(length(inherent_factions) && is_active_on(C))
		C.grant_factions(src, inherent_factions)
	if(length(inherent_elements))
		grant_species_elements(C)
	if(length(inherent_spells))
		grant_species_spells(C)

/datum/species/proc/update_species_slowdown(mob/living/carbon/human/H)
	H.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/species, TRUE, multiplicative_slowdown = speedmod)

// EDIT ENDS

/datum/species/proc/on_species_loss(mob/living/carbon/human/C, datum/species/new_species, pref_load)
	SHOULD_CALL_PARENT(TRUE)
	UnregisterSignal(C, list(COMSIG_CARBON_QUIRK_ORGANS_CHANGED, COMSIG_LIVING_MEDICAL_SCAN))
	if(ishuman(C))
		C.physiology?.remove_modifier(src, "species")
		UnregisterSignal(C, body_signal_handlers)
		UnregisterSignal(C, COMSIG_CARBON_REAGENT_METABOLISM)
	if(length(species_signals))
		UnregisterSignal(C, species_signals)
	for(var/slot in organ_slots())
		var/socket_type = resolve_organ_socket(slot).socket.component_type
		if(!socket_type)
			continue
		var/datum/organ_slot/new_place = new_species?.resolve_organ_socket(slot)
		if(socket_type != new_place?.socket.component_type)
			qdel(C.get_organ_socket(slot))
	if(length(life_functions))
		unregister_life_functions(C, life_functions)
	remove_species_actions()
	remove_species_spells()
	QDEL_NULL(glow)
	if(species_elements)
		remove_species_elements(C)
	if(resolve_consciousness_socket() && C.consciousness_carrier && !QDELETED(C))
		if(!new_species?.accepts_consciousness_carrier(C.consciousness_carrier))
			C.clear_consciousness_carrier()
	if(C.dna.species.exotic_bloodtype)
		if(!new_species?.exotic_bloodtype)
			C.dna.blood_type = random_blood_type()
		else
			C.dna.blood_type = new_species.exotic_bloodtype
	for(var/X in inherent_traits)
		REMOVE_TRAIT(C, X, SPECIES_TRAIT)

	// lets restore the quirks that got removed when gaining this species
	restore_quirks(C)

	C.remove_movespeed_modifier(/datum/movespeed_modifier/species)

	if(mutant_bodyparts["meat_type"])
		C.type_of_meat = GLOB.meat_types[C.dna.features["meat_type"]]
	else
		C.type_of_meat = initial(meat)

	//If their inert mutation is not the same, swap it out
	if(new_species && (inert_mutation != new_species.inert_mutation) && LAZYLEN(C.dna.mutation_index) && (inert_mutation in C.dna.mutation_index))
		C.dna.remove_mutation(inert_mutation)
		//keep it at the right spot, so we can't have people taking shortcuts
		var/location = C.dna.mutation_index.Find(inert_mutation)
		C.dna.mutation_index[location] = new_species.inert_mutation
		C.dna.default_mutation_genes[location] = C.dna.mutation_index[location]
		C.dna.mutation_index[new_species.inert_mutation] = create_sequence(new_species.inert_mutation)
		C.dna.default_mutation_genes[new_species.inert_mutation] = C.dna.mutation_index[new_species.inert_mutation]

	if(new_species && !new_species.has_field_of_vision && has_field_of_vision && ishuman(C) && CONFIG_GET(flag/use_field_of_vision))
		var/datum/component/field_of_vision/F = C.GetComponent(/datum/component/field_of_vision)
		if(F)
			qdel(F)

	if(flying_species)
		if(C.movement_type & FLYING)
			ToggleFlight(C)
		QDEL_NULL(fly)
	if(C.dna && C.dna.species && (C.dna.features["wings"] == wings_icon))
		if("wings" in C.dna.species.mutant_bodyparts)
			C.dna.species.mutant_bodyparts -= "wings"
		C.dna.features["wings"] = "None"
		C.update_body()

	if(ROBOTIC_LIMBS in species_traits)
		for(var/obj/item/bodypart/part as anything in C.bodyparts)
			if(part.native_limb && part.status == BODYPART_HYBRID && !C.extra_limb_slots?[part.limb_slot_id])
				part.change_bodypart_status(initial(part.status), FALSE, TRUE)

	SEND_SIGNAL(C, COMSIG_SPECIES_LOSS, src)

// shamelessly inspired by antag_datum.remove_blacklisted_quirks()
/datum/species/proc/remove_blacklisted_quirks(mob/living/carbon/C)
	. = 0
	if(istype(C))
		if(!balance_point_values)
			for(var/q in C.roundstart_quirks)
				var/datum/quirk/Q = q
				if(Q.type in blacklisted_quirks)
					removed_quirks += Q.type
					. += 1
					qdel(Q)
		else
			var/point_overhead = 0
			for(var/datum/quirk/Q as anything in C.roundstart_quirks)
				if(Q.type in blacklisted_quirks)
					point_overhead -= Q.value
					removed_quirks += Q.type
					. += 1
					qdel(Q)
			if(point_overhead)
				for(var/datum/quirk/Q as anything in C.roundstart_quirks)
					if(Q.value > 0)
						point_overhead -= Q.value
						removed_quirks += Q.type
						. += 1
						qdel(Q)
						if(!point_overhead)
							break

// restore any quirks that we removed
/datum/species/proc/restore_quirks(mob/living/carbon/C)
	var/mob/living/L = C.mind?.current
	if(istype(L))
		for(var/q in removed_quirks)
			L.add_quirk(q)

// Личная особенность меняет реакцию на еду, сохраняя исходную диету вида.
/datum/species/proc/dislikes_food(mob/living/carbon/human/body, food_types)
	return (food_types & disliked_food) && !HAS_TRAIT(body, TRAIT_BLUEMOON_DEVOURER)

/* TODO: Snowflake trail marks
// Impliments different trails for species depending on if they're wearing shoes.
/datum/species/proc/get_move_trail(var/mob/living/carbon/human/H)
	if(H.lying)
		return /obj/effect/decal/cleanable/blood/footprints/tracks/body
	if(H.shoes || (H.wear_suit && (H.wear_suit.body_parts_covered & FEET)))
		var/obj/item/clothing/shoes/shoes = (H.wear_suit && (H.wear_suit.body_parts_covered & FEET)) ? H.wear_suit : H.shoes // suits take priority over shoes
		return shoes.move_trail
	else
		return move_trail */

// Снимок рассылки может содержать уже сменившийся вид. Проверяем его до вызова override.
/datum/species/proc/is_active_on(mob/living/carbon/body)
	return !QDELETED(src) && !QDELETED(body) && !QDELETED(body.dna) && body.dna.species == src && !body.dna.losing_species

// Вид управляет запуском своей биологии, общий механизм сохраняет цикл тел без вида.
/datum/species/proc/run_biological_tick(mob/living/carbon/body, delta_time, times_fired, datum/biological_tick/tick)
	if(tick?.body != body || tick.species != src || !is_active_on(body))
		return FALSE
	return GLOB.default_carbon_biology.run_biological_tick(body, delta_time, times_fired, tick)

// Обработчик принадлежит типу ожидаемого органа и вызывается без физического экземпляра.
/datum/species/proc/process_absent_organs(mob/living/carbon/body, stage, delta_time, times_fired, datum/biological_tick/tick)
	// Для стадии без обработчика достаточно готового индекса. Изменившуюся схему надо сначала пересобрать.
	if(indexed_organ_layout == organ_layout && organ_slot_index && !absent_organ_functions?[stage])
		return FALSE
	if(!tick || tick.body != body || tick.species != src || !tick.valid())
		return FALSE
	var/list/slots = organ_slots()
	var/list/functions = absent_organ_functions
	var/list/stage_functions = functions[stage]
	. = FALSE
	for(var/slot in stage_functions)
		if(body.get_anatomy_item(slot))
			continue
		var/callback = stage_functions[slot]
		. = TRUE
		call(callback)(body, delta_time, times_fired, stage, tick)
		// Только обработчик мог подменить контекст или пересобрать индексы между слотами.
		if(!tick.valid() || organ_slot_index != slots || absent_organ_functions != functions)
			return

/datum/species/proc/on_styled_speech(mob/living/carbon/source, list/speech_args)
	SIGNAL_HANDLER
	if(is_active_on(source))
		style_speech(speech_args)

// Подражание воспроизводит только те особенности голоса, которые разрешены самим видом.
/datum/species/proc/style_speech(list/speech_args, imitated = FALSE)
	return

/datum/species/proc/on_life_function(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/life_function/request, datum/subject)
	SIGNAL_HANDLER
	if(is_active_on(body))
		request.offer(src, life_functions[function_signal], id, LIFE_PRIORITY_SPECIES, TYPE_PROC_REF(/datum, can_perform_life_function))

/datum/species/can_perform_life_function(mob/living/carbon/body, function_signal, datum/subject)
	return istext(id) && length(id) && is_active_on(body)

/datum/species/proc/on_body_life(mob/living/carbon/human/body, delta_time, times_fired)
	SIGNAL_HANDLER
	run_species_life(body)

// Внешний вход проверяет тело до любого видового обработчика, включая не вызывающие родителя.
/datum/species/proc/run_species_life(mob/living/carbon/human/body)
	SHOULD_NOT_OVERRIDE(TRUE)
	SHOULD_NOT_SLEEP(TRUE)
	if(!is_active_on(body) || body.stat == DEAD)
		return FALSE
	spec_life(body)
	return is_active_on(body) && body.stat != DEAD

/datum/species/proc/on_body_death(mob/living/carbon/human/body, gibbed)
	SIGNAL_HANDLER
	if(is_active_on(body))
		spec_death(gibbed, body)

/datum/species/proc/spec_life(mob/living/carbon/human/H)
	if(flying_species) //turns off flight automatically if they can't.
		HandleFlight(H)
		if(!is_active_on(H) || H.stat == DEAD)
			return FALSE
	if(HAS_TRAIT(H, TRAIT_NOBREATH))
		H.setOxyLoss(0)
		if(!is_active_on(H) || H.stat == DEAD)
			return FALSE
		H.losebreath = 0

		if(H.health < H.crit_threshold && !HAS_TRAIT(H, TRAIT_NOCRITDAMAGE))
			var/decline_handled = H.dispatch_life_function(COMSIG_CARBON_CRITICAL_DECLINE, 0, 0)
			if(!is_active_on(H) || H.stat == DEAD)
				return FALSE
			if(!decline_handled && !HAS_TRAIT(H, TRAIT_RESTORATIVE_METABOLISM))
				H.adjustBruteLoss(1)
				return is_active_on(H) && H.stat != DEAD
	return TRUE

// Сохраняем отдельные пересчёты здоровья; следующий канал не трогает уже сменившее форму тело.
/datum/species/proc/apply_species_regeneration(mob/living/carbon/body, brute = 0, burn = 0, toxin = 0, oxygen = 0, clone = 0)
	SHOULD_NOT_OVERRIDE(TRUE)
	SHOULD_NOT_SLEEP(TRUE)
	var/phase = BRUTE
	while(is_active_on(body) && body.stat != DEAD)
		switch(phase)
			if(BRUTE)
				if(brute || burn)
					body.heal_overall_damage(brute, burn)
				phase = TOX
			if(TOX)
				if(toxin)
					body.adjustToxLoss(-toxin)
				phase = OXY
			if(OXY)
				if(oxygen)
					body.adjustOxyLoss(-oxygen)
				phase = CLONE
			if(CLONE)
				if(clone)
					body.adjustCloneLoss(-clone)
				phase = null
			else
				return TRUE
	return FALSE

/datum/species/proc/spec_death(gibbed, mob/living/carbon/human/H)
	if(H)
		stop_wagging_tail(H)

/////////////
////LIFE////
////////////

/datum/species/proc/update_health_hud(mob/living/carbon/human/H)
	return FALSE

//////////////////
// ATTACK PROCS //
//////////////////

/datum/species/proc/spec_updatehealth(mob/living/carbon/human/H)
	return

/datum/species/proc/spec_fully_heal(mob/living/carbon/human/H)
	return

/**
  * The human species version of [/mob/living/carbon/proc/get_biological_state]. Depends on the HAS_FLESH and HAS_BONE species traits, having bones lets you have bone wounds, having flesh lets you have burn, slash, and piercing wounds
  */
/datum/species/proc/get_biological_state(mob/living/carbon/human/H)
	. = BIO_INORGANIC
	if(HAS_FLESH in species_traits)
		. |= BIO_JUST_FLESH
	if(HAS_BONE in species_traits)
		. |= BIO_JUST_BONE

/datum/species/Destroy(force)
	QDEL_LIST_ASSOC_VAL(organ_slot_index)
	indexed_organ_layout = null
	vital_organ_slots = null
	absent_organ_functions = null
	QDEL_NULL(glow)
	remove_species_actions()
	remove_species_spells()
	return ..()

// Ключ элемента зависит от полного набора аргументов. Снимаем именно тот экземпляр, который выдали.
/datum/species/proc/grant_species_elements(mob/living/carbon/body)
	if(species_elements || !is_active_on(body))
		return
	species_elements = list()
	for(var/list/definition as anything in inherent_elements)
		var/datum/element/granted = body._AddElement(definition.Copy())
		// Во время COMSIG_ELEMENT_ATTACH могло завершиться снятие вида.
		if(!is_active_on(body))
			if(!QDELETED(body))
				granted?.Detach(body)
			return
		if(granted)
			species_elements += granted

/datum/species/proc/remove_species_elements(mob/living/carbon/body)
	var/list/previous = species_elements
	species_elements = null
	for(var/datum/element/granted as anything in previous)
		if(QDELETED(body))
			return
		granted.Detach(body)

// Одно тело может знать несколько одинаковых заклинаний от независимых источников.
/datum/species/proc/grant_species_spells(mob/living/carbon/body)
	if(species_spells)
		return
	for(var/spell_type in inherent_spells)
		if(!is_active_on(body))
			return
		var/obj/effect/proc_holder/spell/granted = new spell_type
		if(QDELETED(granted) || !is_active_on(body))
			qdel(granted)
			return
		var/initial_charge = inherent_spells[spell_type]
		if(!isnull(initial_charge))
			granted.charge_counter = initial_charge
		LAZYADD(species_spells, granted)
		RegisterSignal(granted, COMSIG_PARENT_QDELETING, PROC_REF(on_species_spell_deleted))
		if(!body.AddSpell(granted))
			qdel(granted)

/datum/species/proc/on_species_spell_deleted(obj/effect/proc_holder/spell/source)
	SIGNAL_HANDLER
	LAZYREMOVE(species_spells, source)

/datum/species/proc/remove_species_spells()
	var/list/previous = species_spells
	species_spells = null
	for(var/obj/effect/proc_holder/spell/spell as anything in previous)
		if(QDELETED(spell))
			continue
		UnregisterSignal(spell, COMSIG_PARENT_QDELETING)
		spell.revoke()

// Цель действия участвует в сопоставлении закреплённых кнопок HUD и не определяет его источник.
/datum/species/proc/grant_species_action(mob/living/carbon/body, action_type, datum/action_target)
	if(QDELETED(src) || QDELETED(body) || QDELETED(body.dna) || body.dna.species != src || body.dna.losing_species || !ispath(action_type, /datum/action))
		return
	for(var/datum/action/existing as anything in species_actions)
		if(existing.type == action_type)
			return existing
	var/datum/action/granted = new action_type(action_target)
	LAZYADD(species_actions, granted)
	RegisterSignal(granted, COMSIG_PARENT_QDELETING, PROC_REF(on_species_action_deleted))
	granted.Grant(body)
	return granted

/datum/species/proc/on_species_action_deleted(datum/action/source)
	SIGNAL_HANDLER
	LAZYREMOVE(species_actions, source)

/datum/species/proc/remove_species_actions()
	QDEL_LAZYLIST(species_actions)
