//учёные

/obj/effect/mob_spawn/human/black_mesa
	name = "Black mesa scientist"
	icon = 'icons/obj/machines/sleeper.dmi'
	icon_state = "sleeper_s"
	density = TRUE
	roundstart = FALSE
	death = FALSE
	uses = 1
	permanent = FALSE
	can_load_appearance = TRUE
	outfit = /datum/outfit/science_team
	short_desc = "Ты являешься одним из немногих выживших после инцидента в чёрной мезе"
	flavour_text = "Ты старший научный научный сотрудник сектора H. Недавно тебя повысили в должности, перенаправив в этот сектор, но что-то пошло не так. Исходя из оповещений BMAS, По всему сектору начались портальные штормы. По этому вы, засев в одном из кабинетов, ждёте помощи."
	important_info = "Не пытайся исследовать комплекс до прибытия экспедиционной группы. В случае, когда прошло 10 минут от начала раунда, а исследователи так и не пришли, ты можешь постепенно продвигаться по комплексу."
	category = "blackmesa"
	faction = list(FACTION_BLACKMESA)
	antagonist_type = /datum/antagonist/ghost_role/black_mesa
	color = "#9a74ac"
	var/restricted_species = "human" // Ограничение расы для этого спавнера. Если null - без ограничений

/obj/effect/mob_spawn/human/black_mesa/allow_spawn(mob/user, silent = FALSE)
	. = ..()
	if(!. || !restricted_species)
		return .
	if(!user?.client?.prefs)
		return .
	var/datum/preferences/prefs = user.client.prefs
	var/datum/species/conflict = incompatible_species(prefs)
	if(QDELETED(src) || QDELETED(user) || user.client?.prefs != prefs)
		return FALSE
	if(conflict)
		if(!silent)
			to_chat(user, span_warning("Для этой гостевой роли разрешён только вид [restricted_species]. При входе у вас будет вид [initial(conflict.name)]."))
		return FALSE
	return TRUE

// Сравниваем с ограничением роли тот вид, который получит тело при загрузке персонажа.
/obj/effect/mob_spawn/human/black_mesa/proc/incompatible_species(datum/preferences/prefs)
	if(!restricted_species)
		return null
	var/datum/species/body_species = prefs.resolve_roundstart_species()
	return species_is_allowed(body_species) ? null : body_species

// Раса допускается, если совпадает id вида или его категория (SPECIES_CATEGORY_BASIC = "human",
// поэтому дварфы и прочие человекоподобные раунтстарт-виды тоже проходят).
/obj/effect/mob_spawn/human/black_mesa/proc/species_is_allowed(datum/species/S)
	if(!S || !restricted_species)
		return FALSE
	return initial(S.id) == restricted_species || S.species_category == restricted_species

// При согласии на смену вида проверяем остальные условия входа как в обычной гостевой роли.
/obj/effect/mob_spawn/human/black_mesa/proc/ghost_role_allowed(mob/user, datum/preferences/prefs, selected_slot, datum/species/selected_species)
	if(QDELETED(src) || QDELETED(user) || !user.client || !SSticker.HasRoundStarted() || !loc || !ghost_usable)
		return FALSE
	if(jobban_isbanned(user, banType))
		to_chat(user, span_warning("Вам запрещён вход за эту роль."))
		return FALSE
	if(QDELETED(src) || QDELETED(user) || !loc || !ghost_usable || user.client?.prefs != prefs)
		return FALSE
	if(prefs.default_slot != selected_slot || prefs.pref_species != selected_species)
		return FALSE
	if(isobserver(user) && !skip_reentry_check)
		var/mob/dead/observer/O = user
		if(!O.can_reenter_round())
			return FALSE
	return TRUE

/obj/effect/mob_spawn/human/black_mesa/attack_ghost(mob/user, latejoinercalling)
	if(!user || !user.client || !user.client.prefs || !restricted_species)
		return ..()
	var/datum/preferences/prefs = user.client.prefs
	var/selected_slot = prefs.default_slot
	var/datum/species/selected_species = prefs.pref_species
	var/datum/species/conflict = incompatible_species(prefs)
	if(QDELETED(src) || QDELETED(user) || user.client?.prefs != prefs)
		return
	if(!conflict)
		return ..()
	if(!ghost_role_allowed(user, prefs, selected_slot, selected_species))
		return
	var/warning = tgui_alert(user, "Вид [initial(conflict.name)] не подходит для этой гостевой роли. Войти за своего персонажа в облике [restricted_species]?", "Ограничение расы", list("Да", "Нет"))
	if(warning != "Да" || !ghost_role_allowed(user, prefs, selected_slot, selected_species))
		return
	if(!uses)
		to_chat(user, span_warning("За эту роль больше нельзя войти."))
		return
	if(latejoinercalling)
		var/mob/dead/new_player/NP = user
		if(istype(NP))
			NP.close_spawn_windows()
			NP.stop_sound_channel(CHANNEL_LOBBYMUSIC)
	log_game("[key_name(user)] становится [name]!")
	// Загружаем выбранного персонажа. Ограничение роли применяется к телу после загрузки.
	create(ckey = user.ckey, load_character = TRUE)

/obj/effect/mob_spawn/human/black_mesa/special(mob/living/carbon/human/spawned_human)
	. = ..()
	if(!spawned_human)
		return
	spawned_human.grant_language(/datum/language/modular_sand/solcommon, source = LANGUAGE_MIND)
	spawned_human.remove_language(/datum/language/common)

// После загрузки внешности и квирков проверяем фактическое тело, в том числе у случайного персонажа.
/obj/effect/mob_spawn/human/black_mesa/special_post_appearance(mob/H)
	if(ishuman(H) && restricted_species)
		var/mob/living/carbon/human/Human = H
		if(Human.dna?.species && !species_is_allowed(Human.dna.species))
			Human.set_species(/datum/species/human)
	. = ..()

/datum/outfit/science_team
	name = "science team member"
	uniform = /obj/item/clothing/under/rank/rnd/scientist/halflife
	suit = /obj/item/clothing/suit/toggle/labcoat
	shoes = /obj/item/clothing/shoes/laceup
	back = /obj/item/storage/backpack/satchel/leather
	backpack_contents = list(/obj/item/radio, /obj/item/reagent_containers/glass/beaker, /obj/item/storage/wallet)
	id = /obj/item/card/id/away/mesasci

/obj/item/card/id/away/mesasci
	name = "Black mesa scientist"
	assignment = "Black mesa scientist"
	desc = "An access card designated for \"the science team\". You are forgotten basically immediately when it comes to the lab."
	access = list(ACCESS_ROBOTICS, ACCESS_AWAY_GENERAL, ACCESS_WEAPONS)

//охрана

/obj/effect/mob_spawn/human/black_mesa/guard
	name = "Black mesa guard"
	outfit = /datum/outfit/security_guard
	short_desc = "Ты являешься выжившим охранником чёрной мезы"
	flavour_text = "Ты один из охранников Чёрной Мезы, а конкретно Сектора H. Твоя работа была размеренной и спокойной, но что-то пошло не так. Теперь ты, оставшись со своим напарником, лежишь без сознания в чудом уцелевшем КПП охраны"
	color = "#656c8f"
	uses = 1
	permanent = FALSE
	restricted_species = "human"

/datum/outfit/security_guard
	name = "Black mesa guard"
	uniform = /obj/item/clothing/under/rank/security/officer/blueshirt
	head = /obj/item/clothing/head/helmet/blueshirt
	gloves = /obj/item/clothing/gloves/color/black
	suit = /obj/item/clothing/suit/armor/vest/blueshirt
	shoes = /obj/item/clothing/shoes/jackboots
	back = /obj/item/storage/backpack/satchel/blueshield/mesasec
	belt = /obj/item/storage/belt/security/blackmesa
	backpack_contents = list(/obj/item/radio, /obj/item/gun/ballistic/automatic/pistol/hl9mm, /obj/item/ammo_box/magazine/pistolm9mm, /obj/item/reagent_containers/food/snacks/donut/apple,)
	id = /obj/item/card/id/away/mesasec

/obj/item/card/id/away/mesasec
	name = "Black mesa security id card"
	assignment = "Black mesa security guard"
	desc = "An access card designated for \"security members\". Everyone wants your guns, partner. Yee-haw."
	access = list(ACCESS_AWAY_GENERAL, ACCESS_BRIG, ACCESS_WEAPONS, ACCESS_SEC_DOORS, ACCESS_SECURITY)

//одежда?

/obj/item/storage/belt/security/blackmesa/PopulateContents()
	new /obj/item/reagent_containers/spray/pepper(src)
	new /obj/item/restraints/handcuffs(src)
	new /obj/item/grenade/flashbang(src)
	new /obj/item/melee/classic_baton(src)
	update_icon()


/obj/item/storage/backpack/satchel/blueshield/mesasec
	name = "Black mesa security guard satchel"
	desc = "A robust satchel for security guard related needs."

/obj/item/clothing/under/rank/rnd/scientist/halflife
	name = "science team costume"
	desc = "Самый обычный костюм работника комплекса чёрной мезы"
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniforms.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/uniforms_digi.dmi'
	icon_state = "hl_scientist"
	item_state = "hl_scientist"
	can_adjust = FALSE

//директор

/obj/effect/mob_spawn/human/black_mesa/sectorhdirector
	name = "Black mesa sector H director"
	icon = 'icons/obj/machines/sleeper.dmi'
	icon_state = "sleeper_s"
	density = TRUE
	roundstart = FALSE
	death = FALSE
	uses = 1
	permanent = FALSE
	outfit = /datum/outfit/sectorhdirector
	short_desc = "Вы являетесь главным директором Сектора H"
	flavour_text = "Ты стоял на одной из высших должностей в Чёрной Мезе, пока в одном из секторов не случился каскадный резонанс с последующим портальным штормом. Ты инициировал эвакуацию большей части персонала. Но в последний момент, когда вы собирались покинуть свой кабинет, один из порталов отправил вас прямо в сердце сектора. Теперь же вам ничего не остаётся, кроме как ожидать помощи и попытаться привести в чувства оставшийся персонал"
	important_info = "Не пытайся исследовать комплекс до прибытия экспедиционной группы. В случае, когда прошло 10 минут от начала раунда, а исследователи так и не пришли, ты можешь постепенно продвигаться по комплексу."
	category = "blackmesa"
	antagonist_type = /datum/antagonist/ghost_role/black_mesa
	color = "#a2fcff"
	restricted_species = "human"

/datum/outfit/sectorhdirector
	name = "Sector H director"
	uniform = /obj/item/clothing/under/rank/rnd/research_director
	head = /obj/item/clothing/head/beret/sci
	suit = /obj/item/clothing/suit/toggle/labcoat
	shoes = /obj/item/clothing/shoes/laceup
	back = /obj/item/storage/backpack/satchel/leather
	belt = /obj/item/melee/classic_baton
	backpack_contents = list(/obj/item/radio, /obj/item/reagent_containers/glass/beaker, /obj/item/storage/wallet)
	id = /obj/item/card/id/away/mesadirector

/obj/item/card/id/away/mesadirector
	name = "Black mesa sector H director id card"
	assignment = "Black mesa sector H director"
	desc = "An access card designated for \"the sector H director\". The whole facility answers to you. Or at least it did."
	access = list(ACCESS_AWAY_GENERAL, ACCESS_SEC_DOORS, ACCESS_SECURITY, ACCESS_BRIG, ACCESS_ROBOTICS, ACCESS_AWAY_GENERAL, ACCESS_WEAPONS, ACCESS_RD)


// =============================================================================
// ХЕКУ
// =============================================================================

// Реестр всех спавнеров подтипа /hecu (гранаты, breachер, medic, engineer,
// leader, machinegunner, sniper, blackops, lost). Нужен маркеру
// hecu_retreat_marker для полной зачистки гост-ролей HECU. var/static
// недоступен по typepath из других типов - список живёт в GLOB, как
// GLOB.mesa_bombardment_strikes в mesa_trigger_zones.dm.
GLOBAL_VAR_INIT(mesa_hecu_role_spawners, list())

/obj/effect/mob_spawn/human/black_mesa/hecu
	name = "HECU grunt"
	outfit = /datum/outfit/hecu
	short_desc = "Ты являешься, скорее всего, одним из немногих обычных пехотинцев, оставшихся в секторе H без какой либо поддержки со стороны правительства."
	flavour_text = "Ваш отряд был направлен в Чёрную Мезу для оказания медицинской, инженерной и боевой помощи основным отрядам HECU. Но, к сожалению, с каждым часом ситуация становилась всё хуже. Ведь правительство, поняв, что посланные пехотинцы не справляются, решили их всех предательски убить. Всё, что вы смутно знаете о миссии, так это только то, что основная задача отрядов, которым вы помогали - устранять всех свидетелей? Но имеет ли это вес, когда вас бросили? Теперь ваша задача сейчас - окопаться в этом клятом лагере и или ждать помощи, или попытаться следовать приказу основных отрядов."
	important_info = "Используйте hecu command transceiver для объявления войны/перемирия. Не пытайтесь исследовать карту далее основного атриума, ангара с автобусами и вашего палаточного медицинского отдела ( не ломайте стены в комнаты, закрытые ключ картами). Вы можете покинуть гейт/исследовать его ТОЛЬКО В ТОМ СЛУЧАЕ, когда договоритесь с исследовательской командой. Если вы решили враждовать с исследователями, то вам после этого запрещено покидать гейт и как либо пытатся продвигатся далее по локации. После объявления перемирия HECU убийство игроков и персонала Сектора H строго запрещено правилами - нарушителей ждёт наказание администрации."
	roundstart = FALSE
	death = FALSE
	density = TRUE
	uses = 1
	permanent = FALSE
	category = "blackmesa"
	antagonist_type = /datum/antagonist/ghost_role/hecu
	faction = list(FACTION_HECU)
	restricted_species = "human"
	can_take_damage = TRUE
	obj_flags = CAN_BE_HIT
	resistance_flags = LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF | FREEZE_PROOF
	max_integrity = 80

/obj/effect/mob_spawn/human/black_mesa/hecu/Initialize(mapload)
	. = ..()
	GLOB.mesa_hecu_role_spawners += src

/obj/effect/mob_spawn/human/black_mesa/hecu/Destroy()
	GLOB.mesa_hecu_role_spawners -= src
	. = ..()

// 100-секундный кулдаун после смерти для боевых sleeper-ролей HECU и Black Ops.
// Дезертир (/hecu/lost, faction = null) и обычные роли Месы этот proc не
// наследуют или пропускают проверкой по фракции.
// Проверка стоит в attack_ghost, а не в allow_spawn: ветка black_mesa/attack_ghost
// для чужой расы вызывает create() напрямую, минуя allow_spawn.
/obj/effect/mob_spawn/human/black_mesa/hecu/attack_ghost(mob/user, latejoinercalling)
	if(user?.ckey && faction && ((FACTION_HECU in faction) || (FACTION_BLACKOPS in faction)) && SSblackmesa_events)
		var/cooldown = SSblackmesa_events.mesa_hecu_death_cooldown(user.ckey)
		if(cooldown > 0)
			var/secs = ceil(cooldown / 10)
			to_chat(user, span_warning("Вы недавно погибли - вход в эти гост-роли будет доступен через [secs] сек."))
			return
	return ..()

/obj/effect/mob_spawn/human/black_mesa/hecu/special(mob/living/carbon/human/spawned_human)
	. = ..()
	if(!spawned_human)
		return
	spawned_human.grant_language(/datum/language/modular_sand/solcommon, source = LANGUAGE_MIND)
	spawned_human.grant_language(/datum/language/old_codes, source = LANGUAGE_MIND)
	spawned_human.grant_language(/datum/language/signlanguage, source = LANGUAGE_MIND)
	spawned_human.remove_language(/datum/language/common)

/obj/effect/mob_spawn/human/black_mesa/hecu/breacher
	name = "HECU breacher"
	outfit = /datum/outfit/hecu_breacher

/obj/effect/mob_spawn/human/black_mesa/hecu/medic
	name = "HECU field medic"
	outfit = /datum/outfit/hecu_medic
	short_desc = "Ты являешься профессиональным полевым медиком небольшого отряда поддержки HECU."

/obj/effect/mob_spawn/human/black_mesa/hecu/engineer
	name = "HECU engineer"
	outfit = /datum/outfit/hecu_engineer
	short_desc = "Ты являешься профессиональным инженером небольшого отряда поддержки HECU."


/datum/outfit/hecu
	name = "HECU grunt"
	uniform = /obj/item/clothing/under/rank/security/officer/urban_camo
	mask = /obj/item/clothing/mask/gas/hecu
	head = /obj/item/clothing/head/helmet/hecu
	suit = /obj/item/clothing/suit/armor/hecu
	gloves = /obj/item/clothing/gloves/combat
	belt = /obj/item/storage/belt/military/assault/hecu
	shoes = /obj/item/clothing/shoes/combat
	l_pocket = /obj/item/reagent_containers/food/drinks/flask
	r_pocket = /obj/item/flashlight/flare
	r_hand = /obj/item/choice_beacon/mesagrunt
	back = /obj/item/storage/backpack/hecu
	backpack_contents = list(
		/obj/item/storage/box/survival/radio,
		/obj/item/storage/firstaid/emergency,
		/obj/item/kitchen/knife/combat,
	)

/datum/outfit/hecu_engineer
	name = "HECU engineer"
	uniform = /obj/item/clothing/under/rank/security/officer/urban_camo
	glasses = /obj/item/clothing/glasses/welding
	head = /obj/item/clothing/head/helmet/hecu
	suit = /obj/item/clothing/suit/armor/hecu
	gloves = /obj/item/clothing/gloves/combat
	belt = /obj/item/storage/belt/military/assault/hecu/engi
	shoes = /obj/item/clothing/shoes/combat
	l_pocket = /obj/item/reagent_containers/food/drinks/flask
	r_pocket = /obj/item/flashlight/flare
	r_hand = /obj/item/gun/ballistic/automatic/mp5
	back = /obj/item/storage/backpack/hecu
	backpack_contents = list(
		/obj/item/storage/box/survival/radio,
		/obj/item/storage/firstaid/emergency,
		/obj/item/kitchen/knife/combat,
		/obj/item/lighter/donator/bm/militaryzippo,
		/obj/item/storage/fancy/cigarettes/cigpack_robust,
		/obj/item/gun/ballistic/automatic/pistol/hl9mm,
		/obj/item/ammo_box/magazine/pistolm9mm,
		/obj/item/ammo_box/magazine/pistolm9mm,
		/obj/item/ammo_box/magazine/mp5,
	)

/datum/outfit/hecu_breacher
	name = "HECU breacher"
	uniform = /obj/item/clothing/under/rank/security/officer/urban_camo
	head = /obj/item/clothing/head/helmet/balaclava
	suit = /obj/item/clothing/suit/armor/hecu
	gloves = /obj/item/clothing/gloves/combat
	belt = /obj/item/storage/belt/bandolier
	shoes = /obj/item/clothing/shoes/combat
	l_pocket = /obj/item/reagent_containers/food/drinks/flask
	r_pocket = /obj/item/flashlight/flare
	r_hand = /obj/item/choice_beacon/mesabreacher
	back = /obj/item/storage/backpack/rucksack/green
	backpack_contents = list(
		/obj/item/storage/box/survival/radio,
		/obj/item/storage/firstaid/emergency,
		/obj/item/kitchen/knife/combat,
		/obj/item/gun/ballistic/automatic/pistol/hl9mm,
		/obj/item/ammo_box/magazine/pistolm9mm,
	)

/datum/outfit/hecu_medic
	name = "HECU medic"
	uniform = /obj/item/clothing/under/rank/security/officer/urban_camo
	glasses = /obj/item/clothing/glasses/hud/health/sunglasses/hecu
	head = /obj/item/clothing/head/helmet/hecu
	suit = /obj/item/clothing/suit/armor/hecu
	gloves = /obj/item/clothing/gloves/combat
	belt = /obj/item/storage/belt/military/assault/hecu
	shoes = /obj/item/clothing/shoes/combat
	l_pocket = /obj/item/reagent_containers/food/drinks/flask
	r_pocket = /obj/item/flashlight/flare
	r_hand = /obj/item/choice_beacon/mesamedic
	back = /obj/item/storage/backpack/hecu
	backpack_contents = list(
		/obj/item/storage/box/survival/radio,
		/obj/item/storage/firstaid/emergency,
		/obj/item/kitchen/knife/combat,
	)

/obj/effect/mob_spawn/human/black_mesa/hecu/leader
	name = "HECU squad leader"
	outfit = /datum/outfit/hecu_leader
	short_desc = "Ты являешься лидером небольшого отряда поддержки HECU"

/datum/outfit/hecu_leader
	name = "HECU squad leader"
	uniform = /obj/item/clothing/under/rank/security/officer/urban_camo
	head = /obj/item/clothing/head/beret/sec
	suit = /obj/item/clothing/suit/armor/hecu
	gloves = /obj/item/clothing/gloves/tackler/combat/insulated
	belt = /obj/item/storage/belt/military/russianweb
	shoes = /obj/item/clothing/shoes/combat
	l_pocket = /obj/item/grenade/smokebomb
	r_pocket = /obj/item/binoculars
	r_hand = /obj/item/gun/ballistic/automatic/m16a4/mesa
	back = /obj/item/storage/backpack/rucksack/green
	backpack_contents = list(
		/obj/item/storage/box/survival/radio,
		/obj/item/storage/firstaid/emergency,
		/obj/item/kitchen/knife/combat,
		/obj/item/book/granter/martial/cqc,
		/obj/item/gun/ballistic/automatic/pistol/deagle,
		/obj/item/ammo_box/magazine/m50,
		/obj/item/ammo_box/magazine/m16/mesa,
		/obj/item/ammo_box/magazine/m16/mesa,
		/obj/item/device/mesa_conflict_announcer,
	)


/obj/item/storage/belt/military/assault/hecu/engi/PopulateContents()
	new /obj/item/screwdriver/power(src)
	new /obj/item/crowbar/power(src)
	new /obj/item/weldingtool/experimental(src)
	new /obj/item/multitool/tricorder(src)
	new /obj/item/stack/cable_coil(src, 30, TRUE, pick("red","yellow","orange"))
	new /obj/item/extinguisher/mini(src)

/obj/effect/mob_spawn/human/black_mesa/hecu/lost
	name = "HECU deserter"
	outfit = /datum/outfit/losthecu
	faction = null
	short_desc = "Ты являешься дезертиром который отбился от своей группы в ходе выполнения миссии в Чёрной Мезе и отказался исполнять преступный приказ"
	flavour_text = "Вы являетесь обычным бойцом одного из многочисленных отрядов HECU, которые были направлены в мезу для зачисти свидетелей. Вместо исполнения приказа вы выждали подходящий момент и сбежали от своих напарников, которые были скоропостижно уничтожены инопланетными силами. Теперь вы находитесь в одной лодке с персоналом черной мезы, который также выжил после инцидента."
	important_info = "Вы НЕ можете убивать учёных и другой персонал черной мезы без веской причины (В первую очередь вы являетесь их СОЮЗНИКОМ). Не пытайся исследовать комплекс до прибытия экспедиционной группы. В случае, когда прошло 10 минут от начала раунда, а исследователи так и не пришли, ты можешь постепенно продвигаться по комплексу. "
	roundstart = FALSE
	death = FALSE
	density = TRUE
	uses = 1
	permanent = FALSE
	category = "blackmesa"
	antagonist_type = /datum/antagonist/ghost_role/losthecu
	restricted_species = "human"
	can_take_damage = FALSE
	obj_flags = 0
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF | FREEZE_PROOF

/obj/effect/mob_spawn/human/black_mesa/hecu/lost/special(mob/living/carbon/human/spawned_human)
	. = ..()
	if(!spawned_human)
		return
	spawned_human.grant_language(/datum/language/modular_sand/solcommon, source = LANGUAGE_MIND)
	spawned_human.grant_language(/datum/language/old_codes, source = LANGUAGE_MIND)
	spawned_human.grant_language(/datum/language/signlanguage, source = LANGUAGE_MIND)

/datum/outfit/losthecu
	name = "Lost HECU grunt"
	uniform = /obj/item/clothing/under/rank/security/officer/urban_camo
	mask = /obj/item/clothing/mask/gas/hecu
	head = /obj/item/clothing/head/helmet/nvg/hecu
	suit = /obj/item/clothing/suit/armor/hecu
	gloves = /obj/item/clothing/gloves/combat
	belt = /obj/item/storage/belt/military/assault/hecu
	shoes = /obj/item/clothing/shoes/combat
	l_pocket = /obj/item/reagent_containers/food/drinks/flask
	r_pocket = /obj/item/flashlight/flare
	r_hand = /obj/item/gun/ballistic/revolver/hltaurus
	back = /obj/item/storage/backpack/hecu
	backpack_contents = list(
		/obj/item/storage/box/survival/radio,
		/obj/item/storage/ifak,
		/obj/item/kitchen/knife/combat,
		/obj/item/ammo_box/a357,
		/obj/item/ammo_box/a357,
		/obj/item/ammo_box/a357,
	)

/obj/effect/mob_spawn/human/black_mesa/hecu/machinegunner
	name = "HECU heavy weapons specialist"
	outfit = /datum/outfit/machinegunner
	short_desc = "Ты являешься тяжёлым оружейником небольшого отряда поддержки HECU"
	flavour_text = "Вы являетесь элитным бойцом одного из многочисленных отрядов HECU, которые были направлены в мезу для зачисти свидетелей."
	important_info = "Вы являетесь боевой ролью, которая появляется только в случае объявления войны ХЕКУ. Вы можете убивать экспедиторов и учёных. Выход из гейта запрещён"
	roundstart = FALSE
	death = FALSE
	density = TRUE
	uses = 1
	permanent = FALSE
	category = "blackmesa"
	antagonist_type = /datum/antagonist/ghost_role/mesa_hecu_war
	restricted_species = "human"

/obj/effect/mob_spawn/human/black_mesa/hecu/machinegunner/special(mob/living/carbon/human/spawned_human)
	. = ..()
	if(!spawned_human)
		return
	spawned_human.grant_language(/datum/language/modular_sand/solcommon, source = LANGUAGE_MIND)
	spawned_human.grant_language(/datum/language/old_codes, source = LANGUAGE_MIND)
	spawned_human.grant_language(/datum/language/signlanguage, source = LANGUAGE_MIND)

/datum/outfit/machinegunner
	name = "HECU heavy weapons specialist"
	uniform = /obj/item/clothing/under/rank/security/officer/urban_camo
	head = /obj/item/clothing/head/machinegunner
	suit = /obj/item/clothing/suit/armor/hecu
	gloves = /obj/item/clothing/gloves/combat
	belt = /obj/item/storage/belt/bandolier
	shoes = /obj/item/clothing/shoes/combat
	l_pocket = /obj/item/reagent_containers/food/drinks/flask
	r_pocket = /obj/item/flashlight/flare
	r_hand = /obj/item/gun/ballistic/automatic/m249
	back = /obj/item/storage/backpack/hecu
	backpack_contents = list(
		/obj/item/storage/box/survival/radio,
		/obj/item/storage/ifak,
		/obj/item/kitchen/knife/combat,
		/obj/item/ammo_box/magazine/m249,
		/obj/item/ammo_box/magazine/m249,
		/obj/item/ammo_box/magazine/m249,
	)

/obj/effect/mob_spawn/human/black_mesa/hecu/sniper
	name = "HECU sniper"
	outfit = /datum/outfit/hecu_sniper
	short_desc = "Вы снайпер отряда HECU, прибывшего в Сектор H."
	flavour_text = "Вы получили приказ поддержать HECU в зачистке Сектора H."
	important_info = "Вы появляетесь только после объявления войны HECU. Ваша задача — уничтожить экспедиторов и учёных Чёрной Мезы, находившихся в Секторе H в момент объявления."
	roundstart = FALSE
	death = FALSE
	density = TRUE
	uses = 1
	permanent = FALSE
	category = "blackmesa"
	antagonist_type = /datum/antagonist/ghost_role/mesa_hecu_war
	restricted_species = "human"

/datum/outfit/hecu_sniper
	name = "HECU sniper"
	uniform = /obj/item/clothing/under/rank/security/officer/urban_camo
	head = /obj/item/clothing/head/slouch_hat
	suit = /obj/item/clothing/suit/armor/hecu
	gloves = /obj/item/clothing/gloves/combat
	belt = /obj/item/storage/belt/military/assault/hecu
	shoes = /obj/item/clothing/shoes/combat
	l_pocket = /obj/item/gun/ballistic/automatic/pistol/hl9mm/five_rounds
	r_pocket = /obj/item/flashlight/flare
	back = /obj/item/storage/backpack/hecu
	r_hand = /obj/item/gun/ballistic/automatic/sniper_rifle/m4oa1
	backpack_contents = list(
		/obj/item/storage/box/survival/radio,
		/obj/item/storage/ifak,
		/obj/item/kitchen/knife/combat,
		/obj/item/ammo_box/magazine/sniper_rounds/m4oa1,
		/obj/item/ammo_box/magazine/sniper_rounds/m4oa1,
		/obj/item/ammo_box/magazine/sniper_rounds/m4oa1,
	)


//трупы

/obj/effect/mob_spawn/human/hlscientist
	name = "black mesa scientist"
	outfit = /datum/outfit/science_team

/obj/effect/mob_spawn/human/hlguard
	name = "black mesa guard"
	outfit = /datum/outfit/security_guard

/obj/effect/mob_spawn/human/deadhecu
	name = "hecu grunt"
	outfit = /datum/outfit/hecudead

/datum/outfit/hecudead
	name = "dead hecu grunt"
	uniform = /obj/item/clothing/under/rank/security/officer/urban_camo
	mask = /obj/item/clothing/mask/gas/hecu
	head = /obj/item/clothing/head/helmet/hecu
	suit = /obj/item/clothing/suit/armor/hecu
	gloves = /obj/item/clothing/gloves/combat
	belt = /obj/item/storage/belt/military/assault/hecu
	shoes = /obj/item/clothing/shoes/combat
	l_pocket = /obj/item/reagent_containers/food/drinks/flask
	r_pocket = /obj/item/flashlight/flare
	back = /obj/item/storage/backpack/hecu
	backpack_contents = list(
		/obj/item/storage/box/survival/radio,
		/obj/item/storage/firstaid/emergency,
	)

//Чёрные оперативники

/obj/effect/mob_spawn/human/black_mesa/hecu/blackops
	name = "Black operative"
	icon = 'icons/obj/machines/sleeper.dmi'
	icon_state = "sleeper_s"
	density = TRUE
	roundstart = FALSE
	death = FALSE
	uses = 1
	permanent = FALSE
	faction = list(FACTION_BLACKOPS)
	outfit = /datum/outfit/blackops
	short_desc = "Ты являешься чудом попавшим в сектор H чёрным оперативником"
	flavour_text = "Ваш отряд был отправлен для зачистки оставшихся отрядов HECU, но в один момент почти все ваши напарники были устранены. Теперь вас только двое, и вы буквально виживаете среди всего того происходящего хаоса, что окружает этот клятый сектор. Вам в любом случае плевать на весь этот низший персонал, если они только не будут угрожать вашей жизни."
	important_info = "Не пытайтесь исследовать карту далее основного атриума, комнат с туррелями ( не ломайте стены в комнаты, закрытые ключ картами/заболтироваными дверьми ). Вы можете покинуть гейт/исследовать его ТОЛЬКО В ТОМ СЛУЧАЕ, когда договоритесь с исследовательской командой. Если вы решили враждовать с исследователями, то вам после этого запрещено покидать гейт и как либо пытатся продвигатся далее по локации"
	category = "blackmesa"
	antagonist_type = /datum/antagonist/ghost_role/black_mesa
	restricted_species = "human"

/obj/effect/mob_spawn/human/black_mesa/hecu/blackops/special(mob/living/carbon/human/spawned_human)
	. = ..()
	if(!spawned_human)
		return
	spawned_human.grant_language(/datum/language/modular_sand/solcommon, source = LANGUAGE_MIND)
	spawned_human.grant_language(/datum/language/old_codes, source = LANGUAGE_MIND)
	spawned_human.grant_language(/datum/language/signlanguage, source = LANGUAGE_MIND)
	spawned_human.remove_language(/datum/language/common)

/datum/outfit/blackops
	name = "male black operative"
	uniform = /obj/item/clothing/under/syndicate/combat
	mask = /obj/item/clothing/mask/balaclava/breath
	glasses = /obj/item/clothing/glasses/night/blackops
	suit = /obj/item/clothing/suit/blackops
	gloves = /obj/item/clothing/gloves/combat
	belt = /obj/item/storage/belt/military/assault/hecu/black/blackops
	shoes = /obj/item/clothing/shoes/combat
	l_pocket = /obj/item/reagent_containers/food/drinks/flask
	r_pocket = /obj/item/flashlight/flare
	back = /obj/item/gun/ballistic/automatic/m16a4
	r_hand = /obj/item/book/granter/martial/cqc

/obj/effect/mob_spawn/human/black_mesa/hecu/blackops/assault
	name = "Black Ops assault operative"
	short_desc = "Вы оперативник Black Ops, направленный для зачистки Сектора H."
	flavour_text = "Перемирие между HECU и персоналом Сектора H позволило вашей группе начать зачистку."
	important_info = "Уничтожьте всех, кто находится в пределах Сектора H. Не покидайте территорию гейта."
	antagonist_type = /datum/antagonist/ghost_role/mesa_blackops_assault

/obj/item/storage/belt/military/assault/hecu/black/blackops/PopulateContents()
	new /obj/item/ammo_box/magazine/m16/mesa(src)
	new /obj/item/ammo_box/magazine/m16/mesa(src)
	new /obj/item/ammo_box/magazine/m16/mesa(src)
	new /obj/item/reagent_containers/hypospray/combat/omnizine(src)
	new /obj/item/storage/box/survival/radio(src,30,pick("red","yellow","orange"))
	new /obj/item/kitchen/knife/combat(src)
