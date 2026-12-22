/obj/item/clothing/head/plaguedoctorhat/plague
	name = "plague doctor's hat"
	armor_type = /datum/armor/bio100

/obj/item/clothing/mask/facescarf
	name = "facescarf"
	desc = "Закройте лицо, как в ковбойских фильмах. У него также есть дыхательная трубка, поэтому вы можете носить его повсюду!"
	icon = 'modular_bluemoon/icons/bitrunning/gimmick_items.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/bitrunning/gimmick_worn.dmi'
	lefthand_file = 'modular_bluemoon/icons/bitrunning/gimmick_clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/bitrunning/gimmick_clothing_righthand.dmi'
	icon_state = "facescarf"
	item_state = "facescarf"
	w_class = WEIGHT_CLASS_SMALL
	adjusted_flags = ITEM_SLOT_HEAD
	clothing_flags = BLOCK_GAS_SMOKE_EFFECT|ALLOWINTERNALS
	flags_inv = HIDEFACE|HIDEFACIALHAIR|HIDESNOUT
	visor_flags = BLOCK_GAS_SMOKE_EFFECT|ALLOWINTERNALS
	visor_flags_inv = HIDEFACE|HIDEFACIALHAIR|HIDESNOUT
	flags_cover = MASKCOVERSMOUTH
	visor_flags_cover = MASKCOVERSMOUTH
	mutantrace_variation = NONE

/obj/item/clothing/mask/facescarf/attack_self(mob/user)
	adjustmask(user)

/obj/item/clothing/mask/facescarf/rogue
	name = "cloth of DOOM"
	icon_state = "facescarf_rogue"
	item_state = "facescarf_rogue"

/obj/item/clothing/glasses/cover/eyepatch/rogue
	name = "eyepatch of SEALING"

/obj/item/storage/belt/fannypack/black/rogue
	name = "fannypack of ULTIMATE DESPAIR"

/obj/item/storage/belt/fannypack/black/rogue/PopulateContents()
	new /obj/item/food/drug/saturnx(src)
	new /obj/item/reagent_containers/cup/blastoff_ampoule(src)
	new /obj/item/reagent_containers/hypospray/medipen/methamphetamine(src)

/obj/structure/closet/secure_closet/tac/bitrunning
	name = "armory tac locker"

/obj/structure/closet/secure_closet/tac/bitrunning/PopulateContents()
	new /obj/item/gun/ballistic/automatic/wt550/standart(src)
	new /obj/item/clothing/head/helmet/alt(src)
	new /obj/item/clothing/mask/gas/sechailer(src)
	new /obj/item/clothing/suit/armor/bulletproof(src)

/obj/item/knife/combat/survival
	parent_type = /obj/item/kitchen/knife/combat/survival
	name = "survival knife"

/obj/item/storage/medkit/surgery
	parent_type = /obj/item/storage/firstaid/surgery
	name = "surgical medkit"
	desc = "Аптечка большой емкости для врачей, полная медикаментов и основного хирургического оборудования."
	icon_state = "firstaid-surgery"
	item_state = "medkit-surgical"

/obj/item/storage/medkit/surgery/ComponentInitialize()
	. = ..()
	var/datum/component/storage/kit = GetComponent(/datum/component/storage)
	kit.max_items = 12
	kit.max_w_class = WEIGHT_CLASS_NORMAL
	kit.max_combined_w_class = 40

// Набор расширен до содержимого SPLURT-овской хирургической аптечки.
/obj/item/storage/medkit/surgery/PopulateContents()
	. = ..()
	new /obj/item/healthanalyzer(src)
	new /obj/item/stack/medical/gauze(src)
	new /obj/item/stack/medical/suture(src)
	new /obj/item/stack/medical/mesh(src)
	new /obj/item/reagent_containers/hypospray/medipen(src)

/obj/item/emergency_bed
	parent_type = /obj/item/roller
	name = "roller bed"

/obj/item/food/canned/larvae
	parent_type = /obj/item/reagent_containers/food/snacks/cannedpeaches
	name = "canned bee larva"
	desc = "Банка пчелиной личинки, упакованная в мед. Наверное, кому-то аппетитно."
	icon = 'modular_bluemoon/icons/bitrunning/gimmick_items.dmi'
	icon_state = "larvae"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/consumable/honey = 2,
	)
	tastes = list("sweet bugs" = 1)
	foodtype = MEAT | GROSS

/obj/item/clothing/glasses/cover/eyepatch/medical/chuuni
	name = "medical eyepatch"
	desc = "Используется космическими детенышами, чтобы притвориться, что их глаза нет, и членами экипажа, которые на самом деле потеряли глаз, чтобы притвориться, что их глаз там."
	icon_state = "medeyepatch"
	base_icon_state = "medeyepatch"
	resistance_flags = FIRE_PROOF | ACID_PROOF

/datum/martial_art/boxing/evil
	name = "Evil Boxing"
	id = "evil_boxing"
	pacifism_check = FALSE
	pugilist = TRUE

/datum/martial_art/boxing/evil/disarm_act(mob/living/carbon/human/A, mob/living/carbon/human/D)
	return FALSE

/datum/martial_art/boxing/evil/grab_act(mob/living/carbon/human/A, mob/living/carbon/human/D)
	return FALSE

/datum/martial_art/boxing/evil/harm_act(mob/living/carbon/human/A, mob/living/carbon/human/D)
	A.do_attack_animation(D, ATTACK_EFFECT_PUNCH)

	var/atk_verb = pick("левый хук", "правый хук", "прямой удар")
	var/extra_damage = damage_roll(A, D)
	if(extra_damage == A.dna.species.punchdamagelow)
		playsound(D.loc, A.dna.species.miss_sound, 25, TRUE, -1)
		D.visible_message(span_warning("[A] пытается нанести [atk_verb] по [D]!"), \
			span_userdanger("[A] пытается нанести [atk_verb] по [D]!"), null, COMBAT_MESSAGE_RANGE)
		log_combat(A, D, "attempted to hit", atk_verb)
		return TRUE

	var/obj/item/bodypart/affecting = D.get_bodypart(ran_zone(A.zone_selected))
	var/armor_block = D.run_armor_check(affecting, MELEE)

	playsound(D.loc, A.dna.species.attack_sound, 25, TRUE, -1)
	D.visible_message(span_danger("[A] наносит [atk_verb] по [D]!"), \
		span_userdanger("[A] наносит [atk_verb] по [D]!"), null, COMBAT_MESSAGE_RANGE)
	D.apply_damage(rand(5, 9) + extra_damage, BRUTE, affecting, armor_block)
	D.apply_damage(rand(8, 12), STAMINA, affecting, armor_block)
	log_combat(A, D, "punched (evil boxing) ")
	return TRUE

/obj/item/clothing/gloves/boxing/evil
	name = "evil boxing gloves"
	desc = "Эти странные перчатки излучают необычайно злую ауру."
	icon = 'modular_bluemoon/icons/bitrunning/gimmick_items.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/bitrunning/gimmick_worn.dmi'
	lefthand_file = 'modular_bluemoon/icons/bitrunning/gimmick_clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/bitrunning/gimmick_clothing_righthand.dmi'
	icon_state = "evilboxing"
	item_state = "evilboxing"
	style = new /datum/martial_art/boxing/evil

/obj/item/clothing/suit/costume/wellworn_shirt/graphic
	name = "well-worn graphic shirt"
	desc = "Изношенная, на удивление удобная футболка с изображением ласки Фаника спереди. Это напоминает времена, когда сериал был еще хорош; еще в 2500 году."
	icon = 'modular_bluemoon/icons/bitrunning/gimmick_items.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/bitrunning/gimmick_worn.dmi'
	icon_state = "graphic_shirt"
	item_state = "graphic_shirt"
	body_parts_covered = CHEST|GROIN
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/shoes/sandal/alt
	name = "black sandals"
	desc = "Пара блестящих черных деревянных сандалий."
	icon = 'modular_bluemoon/icons/bitrunning/gimmick_items.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/bitrunning/gimmick_worn.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/bitrunning/gimmick_worn.dmi'
	lefthand_file = 'modular_bluemoon/icons/bitrunning/gimmick_clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/bitrunning/gimmick_clothing_righthand.dmi'
	icon_state = "blacksandals"
	item_state = "blacksandals"

/obj/item/storage/belt/quiver/full
	name = "full quiver"

/obj/item/storage/bag/quiver/endless
	parent_type = /obj/item/storage/belt/quiver/full
	name = "endless quiver"
	desc = "Держит стрелы для вашего лука. Внутри находится глубокая цифровая пустота."

/obj/item/storage/bag/quiver/endless/ComponentInitialize()
	. = ..()
	var/datum/component/storage/quiver = GetComponent(/datum/component/storage)
	quiver.max_items = 1
	RegisterSignal(src, COMSIG_ATOM_EXITED, PROC_REF(refill))

/obj/item/storage/bag/quiver/endless/proc/refill(datum/source, atom/movable/gone)
	SIGNAL_HANDLER

	if(QDELING(src) || !istype(gone, /obj/item/ammo_casing/caseless/arrow))
		return
	new /obj/item/ammo_casing/caseless/arrow(src)

/obj/item/storage/bag/quiver/endless/PopulateContents()
	new /obj/item/ammo_casing/caseless/arrow(src)

/obj/item/gun/ballistic/bow/longbow
	name = "longbow"

/obj/item/ammo_casing/arrow/holy/blazing
	parent_type = /obj/item/ammo_casing/caseless/arrow/ash
	name = "blazing star arrow"
	desc = "Святой ныряльщик, ищущий свою цель, благословленный огнем. Воспламеняется при попадании, уничтожая стрелу. А вот если попасть в уже зажженную мишень...?"
	icon = 'modular_bluemoon/icons/bitrunning/gimmick_items.dmi'
	icon_state = "flaming_arrow"
	item_state = "flaming_arrow"
	projectile_type = /obj/item/projectile/bullet/arrow/blazing

/obj/item/projectile/bullet/arrow/blazing
	name = "blazing arrow"
	desc = "НЕПРЕВЗОЙДЕННАЯ СИЛА СОЛНЦА"
	icon = 'modular_bluemoon/icons/bitrunning/gimmick_items.dmi'
	icon_state = "flaming_arrow_projectile"
	damage = 25
	damage_type = BURN
	embedding = null

/obj/item/projectile/bullet/arrow/blazing/on_hit(atom/target, blocked = FALSE, pierce_hit)
	. = ..()
	if(blocked >= 100 || pierce_hit || !ishuman(target))
		return
	var/mob/living/carbon/human/human_target = target
	if(!human_target.on_fire)
		to_chat(human_target, span_danger("[src] вспыхивает пламенем, которое быстро охватывает вас!"))
		human_target.adjust_fire_stacks(2)
		human_target.IgniteMob()
		return
	to_chat(human_target, span_danger("[src] реагирует с охватившим вас пламенем! Вот дерьмо!"))
	explosion(src, light_impact_range = 1, flame_range = 2)

/obj/item/storage/toolbox/fishing/small
	parent_type = /obj/item/storage/toolbox/mechanical
	name = "compact fishing toolbox"
	desc = "Содержит все необходимое для рыбалки. Кроме наживки."
	icon = 'modular_bluemoon/icons/bitrunning/gimmick_items.dmi'
	icon_state = "teal"
	item_state = "toolbox_teal"
	lefthand_file = 'modular_bluemoon/icons/bitrunning/gimmick_toolbox_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/bitrunning/gimmick_toolbox_righthand.dmi'
	w_class = WEIGHT_CLASS_NORMAL
	force = 5
	throwforce = 5

/obj/item/storage/toolbox/fishing/small/ComponentInitialize()
	. = ..()
	var/datum/component/storage/toolbox = GetComponent(/datum/component/storage)
	toolbox.max_w_class = WEIGHT_CLASS_HUGE
	toolbox.max_items = 10

/obj/item/storage/toolbox/fishing/small/PopulateContents()
	new /obj/item/fishing_rod(src)
	new /obj/item/fishing_hook(src)
	new /obj/item/fishing_line(src)

/obj/item/grenade/iedcasing/spawned
	name = "improvised firebomb"

/obj/item/modular_computer/laptop/gamer
	parent_type = /obj/item/modular_computer/laptop/preset/gamer
	name = "gamer laptop"

// ---- Рогин фаннипак: saturnX, bLaSToFF и meth-медипен из SPLURT ----

/obj/item/food/drug/saturnx
	parent_type = /obj/item/reagent_containers/food/snacks
	name = "saturnX glob"
	desc = "Застывший шарик чистого СатурнаX.\nЭто соединение было впервые обнаружено в зачаточном состоянии технологии маскировки и в то время считалось многообещающим кандидатом в агенты. Он был снят с рассмотрения после того, как исследователи обнаружили множество связанных с ним проблем с безопасностью, включая расстройства мышления и гепатоксичность. \nС тех пор он приобрел некоторую ограниченную популярность в качестве уличного наркотика."
	icon = 'modular_bluemoon/icons/bitrunning/gimmick_items.dmi'
	icon_state = "saturnx_glob"
	list_reagents = list(/datum/reagent/drug/saturnx = 10)
	w_class = WEIGHT_CLASS_TINY
	foodtype = GROSS
	tastes = list("metallic bitterness" = 2, "chemicals" = 1)

/datum/reagent/drug/saturnx
	name = "Saturn-X"
	description = "This compound was first discovered during the infancy of cloaking technology and at the time thought to be a promising candidate agent. It was withdrawn for consideration after the researchers discovered a slew of associated safety issues including thought disorders and hepatoxicity."
	taste_description = "metallic bitterness"
	color = "#638b9b"
	overdose_threshold = 25
	addiction_threshold = 10
	pH = 10
	value = REAGENT_VALUE_UNCOMMON
	var/previous_alpha = 255
	var/applied_alpha = 60

/datum/reagent/drug/saturnx/on_mob_life(mob/living/carbon/invisible_man, delta_time, times_fired)
	. = ..()
	invisible_man.adjustOrganLoss(ORGAN_SLOT_LIVER, 0.3 * REM * delta_time)
	. = TRUE

/datum/reagent/drug/saturnx/on_mob_metabolize(mob/living/invisible_man)
	. = ..()
	previous_alpha = invisible_man.alpha
	playsound(invisible_man, 'sound/effects/chemistry/saturnx_fade.ogg', 40)
	to_chat(invisible_man, span_nicegreen("Вы чувствуете покалывание по всей коже, и ваше тело внезапно становится прозрачным!"))
	invisible_man.alpha = applied_alpha
	ADD_TRAIT(invisible_man, TRAIT_WEAK_INVISIBILITY, type)

/datum/reagent/drug/saturnx/on_mob_end_metabolize(mob/living/invisible_man)
	. = ..()
	if(invisible_man.alpha == applied_alpha)
		invisible_man.alpha = previous_alpha
	REMOVE_TRAIT(invisible_man, TRAIT_WEAK_INVISIBILITY, type)
	to_chat(invisible_man, span_notice("Когда действие наркотика заканчивается, ваша плоть снова становится непрозрачной."))

/datum/reagent/drug/saturnx/overdose_process(mob/living/invisible_man, delta_time, times_fired)
	. = ..()
	if(DT_PROB(7.5, delta_time))
		invisible_man.emote(pick("giggle", "laugh"))
	invisible_man.adjustOrganLoss(ORGAN_SLOT_LIVER, 0.2 * REM * delta_time)
	. = TRUE

/obj/item/reagent_containers/cup/blastoff_ampoule
	parent_type = /obj/item/reagent_containers/food/drinks
	name = "bLaSToFF ampoule"
	desc = "Маленькая ампула. Кажется, что жидкость внутри бурно кипит. \nВы подозреваете, что она содержит bLasSToFF; препарат считается причиной печально известного инцидента с массовыми жертвами в ночном клубе «Луна»."
	icon = 'modular_bluemoon/icons/bitrunning/gimmick_items.dmi'
	icon_state = "blastoff_ampoule"
	base_icon_state = "blastoff_ampoule"
	volume = 20
	gulp_size = 10
	spillable = TRUE
	reagent_flags = TRANSPARENT
	list_reagents = list(/datum/reagent/drug/blastoff = 10)

/obj/item/reagent_containers/cup/blastoff_ampoule/update_icon_state()
	. = ..()
	if(!reagents.total_volume)
		icon_state = "[base_icon_state]_empty"
	else if(is_open_container())
		icon_state = "[base_icon_state]_open"
	else
		icon_state = base_icon_state

/obj/item/reagent_containers/cup/blastoff_ampoule/attack_self(mob/user)
	if(!user.canUseTopic(src, BE_CLOSE, NO_DEXTERY) || is_open_container())
		return ..()
	reagents.reagents_holder_flags |= OPENCONTAINER
	reagent_flags |= OPENCONTAINER
	playsound(src, 'sound/items/ampoule_snap.ogg', 40)
	to_chat(user, span_notice("Вы вскрываете ампулу."))
	update_icon()

#define BLASTOFF_DANCE_MOVE_CHANCE_PER_UNIT 3
#define BLASTOFF_DANCE_MOVES_PER_SUPER_MOVE 3

/datum/reagent/drug/blastoff
	name = "bLaStOoF"
	description = "A drug for the hardcore party crowd said to enhance one's abilities on the dance floor.\nMost old heads refuse to touch this stuff, perhaps because memories of the luna discotheque incident are seared into their brains."
	taste_description = "holodisk cleaner"
	color = "#9015a9"
	pH = 5
	overdose_threshold = 30
	addiction_threshold = 10
	value = REAGENT_VALUE_UNCOMMON
	var/flip_count = 0
	var/spin_count = 0

/datum/reagent/drug/blastoff/on_mob_metabolize(mob/living/carbon/dancer)
	. = ..()
	SEND_SIGNAL(dancer, COMSIG_ADD_MOOD_EVENT, "vibing", /datum/mood_event/high)
	RegisterSignal(dancer, COMSIG_MOB_EMOTE, PROC_REF(on_emote))
	dancer.sound_environment_override = SOUND_ENVIRONMENT_PSYCHOTIC

	if(!dancer.hud_used)
		return
	var/atom/movable/plane_master_controller/game_plane_master_controller = dancer.hud_used.plane_master_controllers[PLANE_MASTERS_GAME]
	if(!game_plane_master_controller)
		return

	var/list/col_filter_shift_twice = list(0,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1, 0.764,0,0,0)
	var/list/col_filter_mid = list(0,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1, 0.832,0,0,0)
	var/list/col_filter_reset = list(0,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1, 0.900,0,0,0)

	game_plane_master_controller.add_filter("blastoff_filter", 10, color_matrix_filter(col_filter_mid))
	game_plane_master_controller.add_filter("blastoff_wave", 1, list("type" = "wave", "x" = 32, "y" = 32))

	for(var/filter in game_plane_master_controller.get_filters("blastoff_filter"))
		animate(filter, color = col_filter_shift_twice, time = 3 SECONDS, loop = -1, flags = ANIMATION_PARALLEL)
		animate(color = col_filter_mid, time = 3 SECONDS)
		animate(color = col_filter_reset, time = 3 SECONDS)
		animate(color = col_filter_mid, time = 3 SECONDS)

	for(var/filter in game_plane_master_controller.get_filters("blastoff_wave"))
		animate(filter, time = 32 SECONDS, loop = -1, easing = LINEAR_EASING, offset = 32, flags = ANIMATION_PARALLEL)

/datum/reagent/drug/blastoff/on_mob_end_metabolize(mob/living/carbon/dancer)
	. = ..()
	SEND_SIGNAL(dancer, COMSIG_CLEAR_MOOD_EVENT, "vibing")
	UnregisterSignal(dancer, COMSIG_MOB_EMOTE)
	dancer.sound_environment_override = SOUND_ENVIRONMENT_NONE

	if(!dancer.hud_used)
		return
	var/atom/movable/plane_master_controller/game_plane_master_controller = dancer.hud_used.plane_master_controllers[PLANE_MASTERS_GAME]
	if(!game_plane_master_controller)
		return

	game_plane_master_controller.remove_filter("blastoff_filter")
	game_plane_master_controller.remove_filter("blastoff_wave")

/datum/reagent/drug/blastoff/on_mob_life(mob/living/carbon/dancer, delta_time, times_fired)
	. = ..()
	dancer.adjustOrganLoss(ORGAN_SLOT_LUNGS, 0.3 * REM * delta_time)
	dancer.AdjustKnockdown(-20 * REM * delta_time)

	if(SPT_PROB(BLASTOFF_DANCE_MOVE_CHANCE_PER_UNIT * volume, delta_time))
		dancer.emote("flip")
	. = TRUE

/datum/reagent/drug/blastoff/overdose_process(mob/living/carbon/dancer, delta_time, times_fired)
	. = ..()
	dancer.adjustOrganLoss(ORGAN_SLOT_LUNGS, 0.3 * REM * delta_time)
	if(SPT_PROB(BLASTOFF_DANCE_MOVE_CHANCE_PER_UNIT * volume, delta_time))
		dancer.emote("spin")
	. = TRUE

/datum/reagent/drug/blastoff/proc/on_emote(datum/source, datum/emote/emote)
	SIGNAL_HANDLER

	if(emote.type == /datum/emote/flip)
		on_flip()
	else if(emote.type == /datum/emote/spin)
		on_spin()

/datum/reagent/drug/blastoff/proc/on_flip()
	if(!iscarbon(holder.my_atom))
		return
	var/mob/living/carbon/dancer = holder.my_atom

	flip_count++
	if(flip_count < BLASTOFF_DANCE_MOVES_PER_SUPER_MOVE)
		return
	flip_count = 0
	var/atom/throw_target = get_edge_target_turf(dancer, dancer.dir)
	dancer.SpinAnimation(speed = 3, loops = 3)
	dancer.visible_message(span_notice("[dancer] делает экстравагантное сальто!"), span_nicegreen("Вы делаете экстравагантное сальто!"))
	dancer.throw_at(throw_target, range = 6, speed = overdosed ? 4 : 1)

/datum/reagent/drug/blastoff/proc/on_spin()
	if(!iscarbon(holder.my_atom))
		return
	var/mob/living/carbon/dancer = holder.my_atom

	spin_count++
	if(spin_count < BLASTOFF_DANCE_MOVES_PER_SUPER_MOVE)
		return
	spin_count = 0
	dancer.visible_message(span_danger("[dancer] яростно кружится!"), span_danger("Вы яростно кружитесь!"))
	dancer.spin(30, 2)
	if(dancer.disgust < 40)
		dancer.adjust_disgust(10)
	if(!dancer.pulledby)
		return
	var/dancer_turf = get_turf(dancer)
	var/atom/movable/dance_partner = dancer.pulledby
	dance_partner.visible_message(span_danger("[dance_partner] пытается удержаться за [dancer], но срывается!"), span_danger("Вы пытаетесь удержаться за [dancer], но срываетесь!"), null, COMBAT_MESSAGE_RANGE)
	var/throwtarget = get_edge_target_turf(dancer_turf, get_dir(dancer_turf, get_step_away(dance_partner, dancer_turf)))
	dance_partner.throw_at(throwtarget, range = overdosed ? 7 : 4, speed = overdosed ? 4 : 1)

#undef BLASTOFF_DANCE_MOVE_CHANCE_PER_UNIT
#undef BLASTOFF_DANCE_MOVES_PER_SUPER_MOVE

/obj/item/reagent_containers/hypospray/medipen/methamphetamine
	parent_type = /obj/item/reagent_containers/hypospray/medipen
	name = "methamphetamine medipen"
	desc = "Содержит относительно безопасное количество метамфетамина, а также маннита, чтобы свести к минимуму повреждение головного мозга."
	volume = 24
	amount_per_transfer_from_this = 24
	list_reagents = list(
		/datum/reagent/drug/methamphetamine = 10,
		/datum/reagent/medicine/mannitol = 14,
	)
