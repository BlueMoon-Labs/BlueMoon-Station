/obj/item/clothing/under/donator/bm
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/under_digi.dmi'

/obj/item/clothing/under/donator/bm/gorka
	name = "combat uniform"
	desc = "A camouflage pattern designed for use in... well, everywhere, really, considering it's origin."
	icon_state = "omon"
	item_state = "omon"
	can_adjust = TRUE
	unique_reskin = list(
		"Olive" = list("icon_state" = "omon"),
		"SAARE" = list("icon_state" = "omonwd"),
		"Digital" = list("icon_state" = "omone")
	)

/obj/item/clothing/under/donator/bm/modern_suit
	name = "Modern Suit"
	desc = "A costume in red and black colors. It includes shorts, suspenders, and a tie. On the chest, you can see the inscription 'Epoque limited collection 2563, made specially for Tex'."
	icon_state = "modern_suit"
	item_state = "bl_suit"
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	can_adjust = TRUE

/obj/item/clothing/under/donator/bm/utilgen
	name = "GG-66"
	desc = "Aramid made uniform of a rising private defense company, with a purple planet(?) on the back and 6's on the shoulders"
	icon_state = "utilgen"
	item_state = "utilgen"
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/multicam
	name = "multicam combat uniform"
	desc = "A camouflage pattern designed for use in a wide range of environments and conditions which was specifically developed and is produced by SCG-originated company Crye Precision."
	icon_state = "multicam"
	item_state = "multicam"
	can_adjust = TRUE

/obj/item/clothing/under/plasmaman/security/reaper
	name = "Security Plasma Envirosuit"
	desc = "Plasmaman Envirosuit, retrofitted for combat exposure. There a purple planet on the back, with energy flowing in it."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	icon_state = "gg_envirosuit"

/obj/item/clothing/under/donator/bm/flektarn
	name = "flektarn combat uniform"
	desc = "Black turtleneck with -explosive- camouflaged combat pants."
	icon_state = "flektarn"
	item_state = "syndicate-black"
	can_adjust = TRUE

/obj/item/clothing/under/donator/bm/flektarn_casual
	name = "flektarn casual uniform"
	desc = "White tank top with -explosive- camouflaged combat pants."
	icon_state = "flektarn_casual"
	item_state = "syndicate-black"
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/nri_drg // civil variant of nri antagonist uniform
	name = "covert ops tactical uniform"
	desc = "A non-descript and slightly suspicious looking uniform."
	icon_state = "nri_drg"
	item_state = "nri_drg"
	icon = 'modular_bluemoon/kovac_shitcode/icons/rus/obj_drg.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/rus/mob_drg.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/kovac_shitcode/icons/rus/mob_drg_digi.dmi'
	can_adjust = FALSE
	unique_reskin = list(
		"Camo" = list("icon_state" = "nri_drg"),
		"Turtleneck" = list("icon_state" = "nri_drg_alt")
	)

/obj/item/clothing/under/donator/bm/battle_coat
	name = "battle coat"
	desc = "A Tatical uniform with hood."
	icon_state = "battle_coat"
	item_state = "bl_suit"

/obj/item/clothing/under/donator/bm/ellys_suit
	name = "Ellys Suit"
	desc = "A costume in white and black colors."
	icon_state = "ellys_uniform"
	item_state = "white_suit"
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/booma
	name = "Boomah Turtleneck"
	desc = "Водолазка выполненная под специальный заказ для служащих в группировке Бустеров. Выполнена в кремово-белом исполнении, с нанесенным характерным логотипом группировки."
	icon_state = "booma"
	item_state = "booma"
	can_adjust = TRUE

/obj/item/clothing/under/donator/bm/silky_body
	name = "Silky Body"
	desc = "A perfectly tailored bodysuit that fits the body and does not constrain you in any movements. Ties are visible on the sides so that you can adjust the force with which it fits your body."
	icon_state = "silky_body"
	item_state = "bl_suit"
	mutantrace_variation = STYLE_DIGITIGRADE
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/silky_body_alt
	name = "V-shaped Body"
	desc = "A perfectly tailored bodysuit that fits the body and does not constrain you in any movements."
	icon_state = "silky_body_alt"
	item_state = "bl_suit"
	mutantrace_variation = STYLE_DIGITIGRADE
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/Frieren_skirt
	name = "Frieren skirt"
	desc = "Изысканный эльфийский наряд, что выполнен из нежной ткани и украшен золотыми нитями."
	icon_state = "Elf_skirt"
	item_state = "Elf_skirt"
	fitted = FEMALE_UNIFORM_TOP

/obj/item/clothing/under/donator/bm/Prosecutor_suit
	name = "Prosecutor_suit"
	desc = "Невероятный фиолетовый костюм, что бросается в ваши глаза выглядит довольно качественным, на него явно было потрачено не одна сотня тысяч кредитов, присмотревшись вы видите на кайме пиджака аккуратно пришита именная бирка 'Berly Blight'."
	icon_state = "Prosecutor_suit"
	item_state = "Prosecutor_suit"

/obj/item/clothing/under/donator/bm/monolith_uniform
	name = "Granite M1 ''Monolith'' uniform"
	desc = "The jumpsuit of the stalker from the Monolith group, the manufacturer is unknown. We thank you for the boon bestowed upon your servants. The monolith has shown us the sacred path, the path of unity with the monolith. We are all united in our faith. As long as we are united, we are invincible, damn the infidels who reject his path, for they are blind in their desires. Strength is in the unity of our brothers, blessed be the eternal strength given to us by the monolith in fulfillment of his will. Let's establish eternal order in the zone, brothers and sisters, and may eternal unity with the monolith come. GLORY TO THE MONOLITH."
	icon_state = "monolith"
	item_state = "monolith"
	can_adjust = FALSE
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'

/obj/item/clothing/under/donator/bm/SATT_combat_uniform
	name = "SATT combat uniform"
	desc = "High-quality clothes made of a mixture of fleece and cotton. The logo in the form of an eagle and the caption of the Strategic Assault Tactical Team are visible on the tag. If you inhale the smell, you can smell the slices of a war crime."
	icon_state = "SATTcombat"
	item_state = "SATTcombat"
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/SATT_turtleneck
	name = "SATT turtleneck"
	desc = "High-quality clothes made of a mixture of fleece and cotton. The logo in the form of an eagle and the caption of the Strategic Assault Tactical Team are visible on the tag. If you inhale the smell, you can smell the slices of a war crime."
	icon_state = "SATTturtleneck"
	item_state = "SATTturtleneck"
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/SATT_vdv
	name = "SATT VDV uniform"
	desc = "High-quality clothes made of a mixture of fleece and cotton. The logo in the form of an eagle and the caption of the Strategic Assault Tactical Team are visible on the tag. If you inhale the smell, you can smell the slices of a war crime."
	icon_state = "SATTvdv"
	item_state = "SATTvdv"
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/aki_camo
	name = "Old Guard NRI uniform"
	desc = "A sample of the old uniform of the border special forces-troops of the NRI Guard. This one is adapted for anthropomorphs."
	icon_state = "adlercamo"
	item_state = "adlercamo"
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/aki_adler_camo
	name = "Adler Peacekeeper uniform"
	desc = "Peacekeeper uniforms are custom-made for corporations in the Taywar sector. Simulates all the features of Merenid biology to perfectly match any personality, as well as some types of low-quality races."
	icon_state = "adlerpk"
	item_state = "adlerpk"
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/aki_seu
	name = "Corporate S.E.U."
	desc = "Corporate Standardized Engineering Uniforms. The uniform of engineering workers used by several large corporations on Tayvar. It is equipped with additional gaskets to reduce the risk of injury and special signs to indicate the engineering level of access."
	icon_state = "seu"
	item_state = "seu"
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/laskaskirt
	name = "HoS cosplay skirt"
	desc = "Skirt that looks like HoS one, but without any armor."
	icon_state = "laskaskirt"
	item_state = "laskaskirt"
	can_adjust = TRUE
	fitted = FEMALE_UNIFORM_TOP

/obj/item/clothing/under/donator/bm/braskirt
	name = "Red bra and striped skirt"
	desc = "Red side-slit skirt with stripes! Comes with a matching two-tone bra."
	icon_state = "braskirt"
	item_state = "braskirt"
	can_adjust = TRUE
	fitted = FEMALE_UNIFORM_TOP

/obj/item/clothing/underwear/briefs/kladmen_panties
	name = "Panties"
	icon_state = "kladmen_panties"
	item_state = "kladmen_panties"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear.dmi'

/obj/item/clothing/underwear/shirt/bra/kladmen_bra
	name = "Bra - A bra"
	icon_state = "kladmen_bra"
	item_state = "kladmen_bra"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear.dmi'

/obj/item/clothing/underwear/shirt/bra/troubleneko_bra
	name = "Laced lingerie bra"
	icon_state = "troubleneko_bra"
	item_state = "troubleneko_bra"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear_anthro.dmi'

/obj/item/clothing/underwear/briefs/troubleneko_panties
	name = "Panties"
	icon_state = "troubleneko_panties"
	item_state = "troubleneko_panties"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear_anthro.dmi'

/obj/item/clothing/underwear/socks/thigh/troubleneko_socks
	name = "Socks"
	icon_state = "troubleneko_socks"
	item_state = "troubleneko_socks"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear_anthro.dmi'

/obj/item/clothing/underwear/shirt/toggle/savannah_sleepwear
	name = "sleepwear"
	desc = "A sleepshirt. Fancy?"
	icon_state = "savannah_sleepwear"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear.dmi'
	togglename = "пуговицы"
	body_parts_covered = CHEST | ARMS

/obj/item/clothing/under/donator/bm/urban_misteran
	name = "urban camouflage uniform"
	desc = "an urban painted military suit, developed the Bibis&Co. Usually associated with CEHU and LonoMith PMC's"
	icon_state = "urban_misteran"
	item_state = "urban_misteran"
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/archangel_turtleneck
	name = "Archangel Group turtleneck"
	desc = "Archangel group turtleneck for special missions. Black and Stylish."
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "arch_group_turtleneck"
	item_state = "arch_group_turtleneck"

/obj/item/clothing/under/donator/bm/tavern_skirt
	name = "Tavern skirt"
	desc = "The dress from the tavern for elves is made of lightweight material that softly fits the figure. This pale green dress highlights the grace and elegance of the Elven people."
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "tavern_skirt"
	fitted = FEMALE_UNIFORM_TOP

/obj/item/clothing/under/donator/bm/ElegantRedDress
	name = "Элегантное красное платье"
	desc = "Элегантное кроваво красное платье для вечеринок, принадлежащее одной адской гончей."
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "ElegantRedDress"

/obj/item/clothing/under/donator/bm/lotos_skirt
	name = "Lotos skirt"
	desc = "Black kitten`s black dress"
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	armor_type = /datum/armor/clothing_and_general_objects
	always_reskinnable = TRUE
	icon_state = "Lotos"
	unique_reskin = list(
		"Casual" = list("icon_state" = "Lotos"),
		"Lit" = list("icon_state" = "Lotos-Rykav"),
		"Strip" = list("icon_state" = "Lotos-Alt"),
	)
	fitted = FEMALE_UNIFORM_TOP

/obj/item/clothing/under/syndicate/tacticool/hahun_uniform
	name = "Irellian combat uniform"
	desc = "Black turtleneck with camouflaged combat pants"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/under_digi.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	icon_state = "hahununiform"
	item_state = "hahununiform"
	can_adjust = TRUE

/obj/item/clothing/under/donator/bm/srt_suit
	name = "SRT combat uniform"
	desc = "The Special reaction team forces’ uniforms characterized by a subdued and minimalist design, prioritizing functionality over flashy aesthetics. This approach allows the wearer to blend seamlessly into their surroundings and maintain a low profile during covert operations. SRTs uniform reflects the meticulous attention to detail and unwavering commitment that define this formidable force."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/under_digi.dmi'
	icon_state = "srt_suit"
	item_state = "srt_suit"
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/MI13_uniform
	name = "MI13 combat uniform"
	desc = "Black turtleneck with camouflaged combat pants, maded for MI13 agents in the field."
	icon_state = "MI13_uniform"
	can_adjust = FALSE
	mutantrace_variation = NONE

///////////////////////////////////////////////

/obj/item/clothing/under/donator/bm/inlaid_data_dress
	name = "Inlaid Data Dress"
	desc = "Съемный модуль для синтетика. Корпус изготовлен из легкого но прочного металла. \
			Два резервуара для хладагента на уровне груди покрытые титаном. \
			На обратной стороне изображен стеклянный цилиндр с синим космическим кристаллом внутри. \
			В юбку встроен радар внешнего обзора. Иногда происходит пространственное смещение... стоп ЧТО?!"
	icon_state = "InlaidDataDress_default"
	alternate_worn_layer = DRESS_LAYER
	actions_types = list(
		/datum/action/item_action/degree_distortion_effect,
		/datum/action/item_action/toggle_echo_effect_dress,
		/datum/action/item_action/toggle_particle_effect_dress,
		/datum/action/item_action/dress_summon_pod
	)
	can_adjust = TRUE
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	resistance_flags = FIRE_PROOF | ACID_PROOF
	always_reskinnable = TRUE
	repairable_by = /obj/item/stack/sheet/metal
	species_restricted = list("I.P.C.", "Synthetic Lizardperson", "Synthetic", "Military Synth", "Synthetic Anthropomorph", "Protean")
	unique_reskin = list(
		"Roselia" = list("icon_state" = "InlaidDataDress_default", "skin" = "default", "active_echo" = TRUE),
		"Rose-1" = list("icon_state" = "InlaidDataDress_battle", "skin" = "battle", "active_echo" = FALSE),
		"Rose-4" = list("icon_state" = "InlaidDataDress_lust", "skin" = "lust", "active_echo" = FALSE),
		"Protean" = list("icon_state" = "InlaidDataDress_protean", "skin" = "protean", "active_echo" = TRUE),
	)
	max_integrity = 380
	limb_integrity = 60
	has_sensor = NO_SENSORS
	var/equipped_slot = FALSE
	var/obj/effect/distortion_effect/filter_on_user
	var/obj/effect/dress_particle_holder/particle_effect_holder
	var/obj/echo
	var/active_echo = TRUE
	var/skin = "default"
	var/datum/component/ntnet_interface/net
	var/datum/component/neural_interface/neural_interface
	var/list/summon_pod_items = list(
		"AA-MOD plate" = /obj/item/mod/construction/armor/anomalous_archeotech,
		// "AA-MOD PROTOTYPE MODULE" = /obj/item/mod/module/kinesis,
		// "CELL :01" = /obj/item/stock_parts/cell/hyper,
		// "TOOLBELT" = /obj/item/storage/belt,
		// "COOLING UNIT" = /obj/item/device/cooler
	)
	var/processing_summon_pod = FALSE
	// null у закрытого платья. У открытого храним уцелевшие зоны, включая пустую маску NONE.
	var/closed_coverage

/obj/item/clothing/under/donator/bm/inlaid_data_dress/New()
	. = ..()

	echo = new(src)
	echo.plane = GAME_PLANE
	// Отделяем проекцию от KEEP_TOGETHER носителя, чей render_target она читает.
	echo.appearance_flags = KEEP_APART | RESET_COLOR | PIXEL_SCALE
	echo.layer = ABOVE_MOB_LAYER
	echo.color = list(0.25,0,0,0, 0,0.65,0,0, 0,0,0.7,0, 0,0,0,1, 0,0.35,0.4,0)
	echo.alpha = 0
	echo.mouse_opacity = MOUSE_OPACITY_TRANSPARENT

	filter_on_user = new(src)
	particle_effect_holder = new(src)
	net = LoadComponent(/datum/component/ntnet_interface)

	LAZYADD(vis_contents, particle_effect_holder)

	ADD_TRAIT(src, TRAIT_NODROP, CLOTHING_TRAIT)

/obj/item/clothing/under/donator/bm/inlaid_data_dress/Destroy()

	LAZYREMOVE(vis_contents, particle_effect_holder)

	QDEL_NULL(echo)
	QDEL_NULL(filter_on_user)
	QDEL_NULL(particle_effect_holder)
	QDEL_NULL(net)
	if(neural_interface)
		UnregisterSignal(neural_interface, COMSIG_PARENT_QDELETING)
		if(!QDELETED(neural_interface))
			neural_interface.RemoveSource("ROSELIA_DRESS")
		neural_interface = null

	. = ..()

/obj/item/clothing/under/donator/bm/inlaid_data_dress/on_mob_death(mob/living/L, gibbed)
	. = ..()
	if(gibbed)
		qdel(src)
		return TRUE

	SEND_SIGNAL(L, COMSIG_NEURAL_INTERFACE_WRITE_DATA, "HOST_STATUS", "HOST DEAD", 10 SECONDS)

	toggle_open_body(TRUE)
	var/mob/living/carbon/human/H = L
	if(istype(H))
		H.update_inv_w_uniform()
		H.update_body(TRUE)

/obj/item/clothing/under/donator/bm/inlaid_data_dress/equipped(mob/user, slot)
	. = ..()

	if(slot != ITEM_SLOT_ICLOTHING)
		return

	equipped_slot = TRUE
	LAZYADD(user.vis_contents, filter_on_user)
	LAZYADD(user.vis_contents, particle_effect_holder)
	LAZYADD(user.vis_contents, echo)

	user.render_target = user.render_target || ref(user)
	echo.render_source = user.render_target
	update_echo()
	update_distortion()
	var/list/monitors = list(
			/datum/neural_monitor/nt_net = list(src),
			/datum/neural_monitor/shock,
			/datum/neural_monitor/observers
		)

	if(HAS_TRAIT(user, TRAIT_SELF_AWARE))
		monitors += list(
			/datum/neural_monitor/health,
			/datum/neural_monitor/wound,
			/datum/neural_monitor/nanite
		)

	var/interface_source = "ROSELIA_DRESS"
	neural_interface = user.LoadComponent(/datum/component/neural_interface)
	//компонент общий на моба и самоудаляется, когда пустеет его список
	//источников - без сигнала вар вечно держал бы мёртвый компонент
	RegisterSignal(neural_interface, COMSIG_PARENT_QDELETING, PROC_REF(on_interface_qdel), override = TRUE)
	neural_interface.add_monitors_by_types(interface_source, monitors)

/obj/item/clothing/under/donator/bm/inlaid_data_dress/dropped(mob/user)

	if(!equipped_slot)
		return ..()

	equipped_slot = FALSE
	LAZYREMOVE(user.vis_contents, filter_on_user)
	LAZYREMOVE(user.vis_contents, particle_effect_holder)
	LAZYREMOVE(user.vis_contents, echo)

	echo?.render_source = null
	update_echo()
	update_distortion()

	if(neural_interface)
		var/datum/component/neural_interface/old_interface = neural_interface
		neural_interface = null
		UnregisterSignal(old_interface, COMSIG_PARENT_QDELETING)
		//сигнал может удалить компонент (последний источник) - вар уже отпущен
		SEND_SIGNAL(old_interface, COMSIG_NEURAL_INTERFACE_REMOVE_SOURCE, "ROSELIA_DRESS")
	. = ..()

/obj/item/clothing/under/donator/bm/inlaid_data_dress/proc/on_interface_qdel(datum/source)
	SIGNAL_HANDLER
	neural_interface = null

/obj/item/clothing/under/donator/bm/inlaid_data_dress/reskin_obj(mob/user)
	. = ..()
	// У протея контур уже подогнан под женскую фигуру, маска срезает панели в профиль.
	fitted = skin == "protean" ? NO_FEMALE_UNIFORM : initial(fitted)
	can_adjust = skin != "lust" && initial(can_adjust)
	exposed_genital_layer = skin == "lust" ? GENITALS_EXPOSED_LAYER : null
	toggle_open_body(skin == "lust")
	update_echo()
	refresh_worn_coverage()

/obj/item/clothing/under/donator/bm/inlaid_data_dress/repair(mob/user, params)
	. = ..()
	if(!isnull(closed_coverage))
		// Родитель уже восстановил зоны с учётом усиления.
		closed_coverage = body_parts_covered
		body_parts_covered = NONE
		return
	refresh_worn_coverage()

/obj/item/clothing/under/donator/bm/inlaid_data_dress/on_reinforcement(kit_flag, reinforced_to)
	. = ..()
	if(!.)
		return
	if(!isnull(closed_coverage))
		// Бронепластины добавляют зоны к прежнему покрытию, в том числе у открытого платья.
		closed_coverage |= body_parts_covered
		body_parts_covered = NONE
		return
	refresh_worn_coverage()

/obj/item/clothing/under/donator/bm/inlaid_data_dress/proc/refresh_worn_coverage()
	var/mob/living/carbon/human/wearer = loc
	if(istype(wearer) && wearer.w_uniform == src)
		wearer.update_genitals()

/obj/item/clothing/under/donator/bm/inlaid_data_dress/get_genital_mask(organ_slot, source_icon, source_state)
	if(skin != "lust" || (organ_slot != ORGAN_SLOT_BREASTS && organ_slot != ORGAN_SLOT_BUTT))
		return null
	if(!icon_exists(source_icon, source_state))
		return null

	// Ключ включает размер, вариант и слой. В одном стейте уже есть все направления.
	var/static/list/coatings = list()
	var/cache_key = "[source_icon]:[source_state]"
	if(coatings[cache_key])
		return coatings[cache_key]

	// Сохраняем светотень исходного спрайта под тёмным бирюзовым покрытием.
	var/icon/shape = icon(source_icon, source_state)
	var/icon/coating = icon(shape)
	coating.MapColors(
		0.36, 0, 0, 0,
		0, 1.04, 0, 0,
		0, 0, 0.97, 0,
		0, 0, 0, 1,
		-0.23, -0.635, -0.495, 0
	)
	// Инверсия сдвинутой альфы оставляет блик толщиной в пиксель по верхней кромке.
	var/icon/highlight = icon(shape)
	highlight.Shift(SOUTH, 1)
	highlight.MapColors(
		0, 0, 0, 0,
		0, 0, 0, 0,
		0, 0, 0, 0,
		0, 0, 0, -1,
		0.23, 0.7, 0.71, 1
	)
	coating.Blend(highlight, ICON_OVERLAY)
	coating.UseAlphaMask(shape)
	coating.ChangeOpacity(0.8)
	coatings[cache_key] = coating
	return coating

/obj/item/clothing/under/donator/bm/inlaid_data_dress/toggle_jumpsuit_adjust()
	if(!can_adjust)
		return FALSE
	return toggle_open_body(isnull(closed_coverage))

/obj/item/clothing/under/donator/bm/inlaid_data_dress/add_atom_colour(coloration, colour_priority)
	. = ..()
	// Цвет карты смещения кодирует направление сдвига, окрашиваем только видимые частицы.
	if(particle_effect_holder)
		particle_effect_holder.add_atom_colour(coloration, colour_priority)

/obj/item/clothing/under/donator/bm/inlaid_data_dress/remove_atom_colour(colour_priority, coloration)
	. = ..()
	if(particle_effect_holder)
		particle_effect_holder.remove_atom_colour(colour_priority, coloration)

/obj/item/clothing/under/donator/bm/inlaid_data_dress/proc/toggle_open_body(open)
	// Rose-4 открыт постоянно и использует основной спрайт без суффикса.
	open = open || skin == "lust"
	icon_state = "InlaidDataDress_[skin][open && skin != "lust" ? "_open" : ""]"
	item_state = icon_state
	if(open == !isnull(closed_coverage))
		return TRUE
	if(open)
		closed_coverage = body_parts_covered
		body_parts_covered = NONE
	else
		body_parts_covered = damaged_clothes == CLOTHING_SHREDDED ? NONE : closed_coverage
		closed_coverage = null
	if(neural_interface)
		SEND_SIGNAL(neural_interface, COMSIG_NEURAL_INTERFACE_WRITE_DATA, "COVERAGE", open ? "OPEN" : "CLOSED", 10 SECONDS)
	return TRUE

// Клиент проигрывает цикл целиком. Между импульсами силуэт остаётся чётким.
/obj/item/clothing/under/donator/bm/inlaid_data_dress/proc/update_echo()
	if(QDELETED(echo))
		return
	animate(echo, pixel_x = 0, alpha = 0, time = 0, flags = ANIMATION_END_NOW)
	if(!equipped_slot || !active_echo)
		return
	animate(echo, pixel_x = 3, alpha = 64, time = 0.3 SECONDS, easing = SINE_EASING, loop = -1)
	animate(pixel_x = 5, alpha = 24, time = 0.5 SECONDS, easing = SINE_EASING)
	animate(pixel_x = -3, alpha = 56, time = 0.2 SECONDS, easing = SINE_EASING)
	animate(pixel_x = -2, alpha = 28, time = 0.6 SECONDS, easing = SINE_EASING)

/obj/item/clothing/under/donator/bm/inlaid_data_dress/proc/update_distortion()
	if(QDELETED(filter_on_user))
		return
	// Поле захватывает весь силуэт и соседние тайлы. Период расширения отличается от цикла помех.
	var/matrix/rest = matrix().Scale(1.625, 1.375)
	animate(filter_on_user, transform = rest, time = 0, flags = ANIMATION_END_NOW)
	if(!equipped_slot || !filter_on_user.alpha)
		return
	animate(filter_on_user, transform = matrix().Scale(2, 1.75), time = 2.3 SECONDS, easing = SINE_EASING, loop = -1)
	animate(transform = rest, time = 2.3 SECONDS, easing = SINE_EASING)

/obj/effect/distortion_effect
	icon = 'modular_bluemoon/fluffs/icons/effects/32x32.dmi'
	icon_state = "dress_interference"
	alpha = 128
	plane = GRAVITY_PULSE_PLANE
	appearance_flags = PIXEL_SCALE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	vis_flags = VIS_INHERIT_LAYER

/datum/action/item_action/degree_distortion_effect
	name = "Adjust the degree of distortion"

/datum/action/item_action/degree_distortion_effect/Trigger()

	if(!..())
		return FALSE

	var/obj/item/clothing/under/donator/bm/inlaid_data_dress/T = target

	if(!T || !istype(T))
		return FALSE

	if(!T.filter_on_user)
		return FALSE

	var/mob/user = owner
	var/intensity = tgui_input_number(user, "Сила искажения корпуса и пространства вокруг него. Введите 0, чтобы отключить эффект.", "Искажение", T.filter_on_user.alpha, max_value = 255, min_value = 0, round_value = TRUE)
	if(isnull(intensity) || QDELETED(src) || QDELETED(T) || QDELETED(T.filter_on_user) || target != T || owner != user || !IsAvailable())
		return FALSE
	T.filter_on_user.alpha = intensity
	T.update_distortion()
	return TRUE

/datum/action/item_action/toggle_echo_effect_dress
	name = "Toggle Echo"

/datum/action/item_action/toggle_echo_effect_dress/Trigger()

	if(!..())
		return FALSE

	var/obj/item/clothing/under/donator/bm/inlaid_data_dress/T = target

	if(!T || !istype(T))
		return FALSE

	T.active_echo = !T.active_echo
	T.update_echo()
	return TRUE

/datum/action/item_action/toggle_particle_effect_dress
	name = "Toggle Particle"

/datum/action/item_action/toggle_particle_effect_dress/Trigger()

	if(!..())
		return FALSE

	var/obj/item/clothing/under/donator/bm/inlaid_data_dress/T = target

	if(!T || !istype(T))
		return FALSE

	if(!T.particle_effect_holder)
		return FALSE

	T.particle_effect_holder.alpha = T.particle_effect_holder.alpha ? 0 : initial(T.particle_effect_holder.alpha)
	return TRUE

/obj/effect/dress_particle_holder
	pixel_y = -10
	alpha = 120
	plane = GAME_PLANE
	appearance_flags = PIXEL_SCALE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	vis_flags = VIS_INHERIT_LAYER

/obj/effect/dress_particle_holder/New(loc, ...)
	. = ..()
	particles = new /particles/dress_particles()

/particles/dress_particles
	icon = 'modular_bluemoon/fluffs/icons/effects/32x32.dmi'
	icon_state = "dress_particle"
	width = 96
	height = 96
	count = 35
	spawning = 8
	lifespan = 4
	scale = list(0.75, 0.75)
	position = generator("box", list(-8, -2, 0), list(8, 2, 0))
	velocity = generator("box", list(-0.2, 0.2, 0), list(0.2, 0.65, 0))
	fade = 2

/datum/action/item_action/dress_summon_pod
	name = "Summon Pod"

/datum/action/item_action/dress_summon_pod/Trigger(trigger_flags)
	if(!..())
		return FALSE

	var/list/items = list()
	var/obj/item/clothing/under/donator/bm/inlaid_data_dress/T = target

	if(T.processing_summon_pod)
		return
	T.processing_summon_pod = TRUE

	for(var/name in T.summon_pod_items)
		items += name

	SEND_SIGNAL(owner, COMSIG_NEURAL_INTERFACE_WRITE_LOG, "DELIVERY: INITIATED", "INFO")
	var/list/selected_items = list()
	var/index_selected
	do
		index_selected = tgui_input_list(owner, "Запрашиваю поставку...","SELECT...", items)
		if(index_selected)
			selected_items += index_selected
			items -= index_selected
	while(index_selected)

	if(QDELETED(T))
		return FALSE

	if(LAZYLEN(selected_items) < 1)
		SEND_SIGNAL(owner, COMSIG_NEURAL_INTERFACE_WRITE_LOG, "DELIVERY: REJECTED", "INFO")
		T.processing_summon_pod = FALSE
		return

	var/area/pod_storage_area = locate(/area/centcom/supplypod/podStorage) in GLOB.sortedAreas
	var/obj/structure/closet/supplypod/bluespacepod/pod = new(pick(get_area_turfs(pod_storage_area)))

	for(var/item_name in selected_items)
		var/type = T.summon_pod_items[item_name]
		var/obj/item = new type()
		item.forceMove(pod)

	for(var/remove in selected_items)
		T.summon_pod_items -= remove

	SEND_SIGNAL(owner, COMSIG_NEURAL_INTERFACE_WRITE_LOG, "DELIVERY: PROCESSING", "INFO")

	T.processing_summon_pod = FALSE
	return new /obj/effect/pod_landingzone(get_turf(T), pod)


///////////////////////////////////////////////

/obj/item/clothing/under/donator/bm/saareuni
	name = "SAARE BDU G3"
	desc = "Standardized GEN3 BATTLE DRESS UNIFORM issued to each operator for all types of tasks performed on the job. Has characteristic SAARE forearm insignia."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/under_digi.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	icon_state = "saare"
	item_state = "saare"
	can_adjust = TRUE

// Спрайты принадлежат cnaperdodo
/obj/item/clothing/under/donator/bm/clf_uniform
	name = "Перекрашенный комплект ЧВК"
	desc = "Старый перекрашеный комплект ЧВК. По сути своей это когда то было универсальным нижним комплектов для тактических отрядов. А теперь это любят носить те, кто против закона."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/cnaperdodo_clf_uniform.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/cnaperdodo_clf_uniform.dmi'
	icon_state = "clf_uniform"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	item_state = "officer_jumpsuit"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/donator/bm/kladmen_dress
	name = "Gothic Dress"
	desc = " Long gothic dress decorated with lace patterns ."
	icon_state = "kladmen_dress"
	item_state = "kladmen_dress"
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/under_digi.dmi'

/obj/item/clothing/under/donator/bm/ranger_uniform
	name = "Ranger Uniform"
	desc = "The standard uniform of the Special Unit Rangers is designed for long-term and moderate wear, and the lightweight composite fabrics provide good mobility and lightness."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/under_digi.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	icon_state = "ranger_uniform"
	item_state = "ranger_uniform"
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/soviet_uniform
	name = "Soviet Black Uniform"
	desc = "The standard uniform of the Special Unit Rangers is designed for long-term and moderate wear, and the lightweight composite fabrics provide good mobility and lightness."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/under_digi.dmi'
	icon_state = "sovietblack"
	item_state = "syndicate-black"
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/mu88_swimsuit
	name = "M.U. 88 New hope swimsuit"
	desc = "Лёгкое и незамысловатое одеяние, похожее на женский купальник белого цвета, имеющее подобие корсета из двух чёрных ремешков у пояса. Сделано из гибрида синтетических волокон, делая носку приятной, а сам элемент одежды - прочным и износостойким. На внутренней части имеется небольшой логотип производителя в виде чёрной розы, а рядом надпись - Black Rose atelier."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/under_digi.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	icon_state = "mu88_swimsuit"
	item_state = "mu88_swimsuit"
	can_adjust = FALSE

///////////////////////////////////////////////

/obj/item/clothing/under/donator/bm/dm_pzgrnd_uniform
	name = "motorized infantry uniform"
	desc = "A comfortable, durable, and reliable form designed for long movements in harsh conditions. The label inside shows the inscription \"DM Arms\"."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/under_digi.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "pz_grenadieruniform"
	item_state = "pz_grenadieruniform"
	can_adjust = FALSE

///////////////////////////////////////////////

/obj/item/clothing/under/donator/bm/cesar_tunic

	name = "Fancy tunic"
	desc = "A comfortable tunic made of expensive fabrics and decorated with gold threads."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/under_digi.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "cesar_tunic"
	item_state = "cesar_tunic"
	can_adjust = FALSE
	unique_reskin = list(
		"Standart" = list("icon_state" = "cesar_tunic"),
		"half" = list("icon_state" = "cesar_tunic_alt")
	)

/obj/item/clothing/under/donator/bm/mk6_suit
	name = "MK-VII Tactical suit"
	desc = "Многофункциональный рабочий комплект, созданный для длительных миссий и путешествий. Он удобен, не стесняет движений и поддерживает стабильный комфорт в разных условиях."
	icon_state = "mk6_green"
	item_state = "mk6_green"
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	can_adjust = FALSE
	unique_reskin = list(
		"Red" = list("icon_state" = "mk6_red"),
		"Gray" = list("icon_state" = "mk6_gray")
	)

///////////////////////////////////////////////

/obj/item/clothing/under/dress/skirt/lskirt
	name = "Short skirt"
	desc = "A short pleated skirt."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	icon_state = "lskirt"
	item_state = "lskirt"
	body_parts_covered = GROIN
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE
	alternate_worn_layer = BELT_LAYER

///////////////////////////////////////////////

/obj/item/clothing/under/donator/bm/verdant
	name = "Verdant Tactical Suit"
	desc = "Комплект одежды в спокойной зелёной палитре с аккуратными усиленными элементами. \
	Сочетает плотные и мягкие материалы, создавая сбалансированный образ между защитой и комфортом. \
	Подходит для повседневного ношения в суровых условиях."
	icon_state = "verdant"
	item_state = "verdant"
	body_parts_covered = CHEST|ARMS|GROIN
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/under/donator/gestapo
	name = "Truth Enforcer Uniform"
	icon_state = "gestapo_uniform"
	item_state = "gestapo_uniform"
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniforms.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_righthand.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

///////////////////////////////////////////////

/obj/item/clothing/under/poly_maniac
	name = "Total Pants"
	desc = "Brought by Gosei, too lazy for digi version, suck it Catcrins!"
	icon_state = "poly_maniac"
	item_state = "poly_maniac"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	var/list/poly_colors = list("#FFFFFF", "#dbdbdb", "#dbdbdb", "#dbdbdb", "#dbdbdb")

/obj/item/clothing/under/poly_maniac/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#FFFFFF", "#dbdbdb", "#dbdbdb", "#dbdbdb", "#dbdbdb"), 5)

/obj/item/clothing/under/donator/opssrtclothes
	name = "OPS-SRT clothes"
	icon_state = "opssrtclothes"
	item_state = "opssrtclothes"
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniforms.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/uniforms_digi.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_righthand.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/under/donator/saibasan
	name = "Cybersun Surplus"
	icon_state = "saibasan"
	item_state = "saibasan"
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniforms.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_righthand.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	var/list/poly_colors = list("#FFFFFF", "#dbdbdb", "#dbdbdb",)

/obj/item/clothing/under/donator/saibasan/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#FFFFFF", "#dbdbdb", "#dbdbdb"), 3)

/obj/item/clothing/under/poly_unia
	name = "Poly Pants"
	desc = "Brought by Gosei, too lazy for digi version, suck it Catcrins!"
	icon_state = "poly_unia"
	item_state = "poly_unia"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	var/list/poly_colors = list("#FFFFFF", "#dbdbdb", "#dbdbdb", "#dbdbdb")

/obj/item/clothing/under/poly_unia/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#FFFFFF", "#dbdbdb", "#dbdbdb", "#dbdbdb"), 4)

/obj/item/clothing/under/poly_cargo
	name = "Poly Cargo"
	desc = "Brought by Gosei, too lazy for digi version, suck it Catcrins!"
	icon_state = "poly_cargo"
	item_state = "poly_cargo"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	var/list/poly_colors = list("#FFFFFF", "#dbdbdb", "#dbdbdb", "#dbdbdb", "#dbdbdb", "#dbdbdb", "#dbdbdb", "#dbdbdb", "#dbdbdb")

/obj/item/clothing/under/poly_cargo/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#FFFFFF", "#dbdbdb", "#dbdbdb", "#dbdbdb", "#FFFFFF", "#dbdbdb", "#dbdbdb", "#dbdbdb", "#dbdbdb"), 9)

/obj/item/clothing/under/rank/security/officer/sec_spo
	name = "SPO uniform"
	desc= "Standard SPO uniform. It features thermal padding and good ventilation."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	icon_state = "sec__uniform"
	item_state = "sec__uniform"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	can_adjust = FALSE

/obj/item/clothing/under/rank/security/officer/officer_jumpsuit
	name = "Officer’s uniform"
	desc= "Standard officer corps uniform. Show off your authority!"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	icon_state = "officer_jumpsuit"
	item_state = "officer_jumpsuit"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	can_adjust = FALSE

/obj/item/clothing/under/tshirt_w_br
	name = "Jeans and T‑shirt"
	desc= "A comfortable set consisting of a synthetic T‑shirt and cotton jeans! Issued only to the best employees!"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	icon_state = "tshirt_w_br"
	item_state = "tshirt_w_br"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	can_adjust = FALSE

/obj/item/clothing/under/tshirt_gray_blu
	name = "Jeans and gray T‑shirt"
	desc= "A comfortable set consisting of a synthetic T‑shirt and cotton jeans! Issued only to the best employees!"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	icon_state = "tshirt_gray_blu"
	item_state = "tshirt_gray_blu"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/sheya
	name = "Gothic dress"
	desc = "Готическое платье, почти не закрывающее спину"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	icon_state = "sheya_dress"
	item_state = "sheya_dress"
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/blood_suit
	name = "crimson aristocracy suit"
	desc = "A sophisticated suit, dyed in deep red tones. The jacket is complemented by gold thread and a loose white shirt."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/under_digi.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE
	icon_state = "blood_suit"
	item_state = "blood_suit"
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/concord
	name = "Modified Concord Uniform"
	desc = "Упрощённый вариант формы за авторством ЧВК \"Конкорд\", представляет из себя лёгкую дышащую синт-ткань, в несколько слоёв переплетённую с терморегуляционными трубками и мягкими подкладками. В боевой версии в ней в том числе присутствуют защитные элементы, но эта - лишь лёгкая униформа, что бы попа не потела."
	mutantrace_variation = STYLE_DIGITIGRADE
	icon_state = "concord"
	item_state = "concord"
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/under_digi.dmi'
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	can_adjust = TRUE
	fitted = NO_FEMALE_UNIFORM

/obj/item/clothing/under/donator/bm/concord/equipped(mob/user, slot) //оверрайдим этот прок, дабы у нас вызывалась обнова иконки в момент одевания
	. = ..()
	if(slot != ITEM_SLOT_ICLOTHING)
		return
	update_icon()

/obj/item/clothing/under/donator/bm/concord/update_icon_state()
	. = ..()
	icon_state = initial(icon_state)
	if(!istype(loc, /mob/living/carbon/human))
		return
	var/mob/living/carbon/human/wearer = loc
	if(adjusted || !(DIGITIGRADE in wearer.dna.species.species_traits))
		return
	var/obj/item/organ/genital/breasts/breast = wearer.getorganslot(ORGAN_SLOT_BREASTS)
	var/breast_size = clamp(round(breast?.size || 0), 0, 9)
	icon_state = "[initial(icon_state)]_[breast_size]"
	wearer.update_inv_w_uniform()
	wearer.update_body()

/obj/item/clothing/under/donator/bm/concord/toggle_jumpsuit_adjust()
	. = ..()
	if(.)
		update_icon()

/obj/item/clothing/under/donator/bm/h_pmc_jeans
	name = "PMC jeans"
	desc = "Некогда обычные джинсы адаптированные под нужды оперативника неизвестных наемнических структур."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	icon_state = "h_pmc_jeans"
	item_state = "h_pmc_jeans"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE

/obj/item/clothing/underwear/shirt/h_thin_tshirt
	name = "Thin T-shirt"
	desc = "Обычная облегающая майка настоящего мужчины."
	icon_state = "h_thin_tshirt"
	item_state = "h_thin_tshirt"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear_anthro.dmi'
	var/list/poly_colors = list("#FFFFFF")

/obj/item/clothing/underwear/shirt/h_thin_tshirt/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#FFFFFF"), 1)


/obj/item/clothing/underwear/briefs/h_thin_slim_tshirt
	name = "Slim T-shirt"
	desc = "Когда-то это было обычной майкой... Кто такое носить вообще будет?"
	icon_state = "h_slim_tshirt"
	item_state = "h_slim_tshirt"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear_anthro.dmi'
	body_parts_covered = CHEST|GROIN
	var/list/poly_colors = list("#FFFFFF")

/obj/item/clothing/underwear/briefs/h_thin_slim_tshirt/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#FFFFFF"), 1)


/obj/item/clothing/underwear/briefs/h_thin_eslim_tshirt
	name = "EXTRA Slim T-shirt"
	desc = "Ты совсем ебанутый?"
	icon_state = "h_eslim_tshirt"
	item_state = "h_eslim_tshirt"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear_anthro.dmi'
	body_parts_covered = CHEST|GROIN
	var/list/poly_colors = list("#FFFFFF")

/obj/item/clothing/underwear/briefs/h_thin_eslim_tshirt/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#FFFFFF"), 1)


/obj/item/clothing/under/donator/bm/renory_jumpsuit
	name = "Leather Jumpsuit"
	desc = "Облегающий угольно-черный комбинезон."
	icon_state = "renory_jumpsuit"
	item_state = "syndicate-black"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/underwear.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/ntrdrip
	name = "Nanotrasen Representative Uniform"
	desc = "Белые пиджачки чистят мусор"
	icon_state = "ntrdrip"
	item_state = "ntrdrip"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/under_digi.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/h_slim_body_and_shorts
	name = "Comfortable short bodysuit with athletic shorts"
	desc = "Read the name, dunno."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	icon_state = "slim_body_and_shorts"
	item_state = "slim_body_and_shorts"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/longshirt
	name = "Long Shirt"
	desc = "Just a long shirt, no more"
	icon_state = "longshirt_0"
	fitted = NO_FEMALE_UNIFORM
	body_parts_covered = CHEST|GROIN|ARMS
	always_reskinnable = TRUE
	can_adjust = FALSE
	unique_reskin = list(
		"Buttoned" = list("icon_state" = "longshirt_0"),
		"Decollete" = list("icon_state" = "longshirt_1"),
		"Unbuttoned" = list("icon_state" = "longshirt_2"),
		"Spread out" = list("icon_state" = "longshirt_3"),
	)

/obj/item/clothing/under/donator/bm/longshirt/reskin_obj(mob/user)
	switch(current_skin)
		if("Buttoned")
			body_parts_covered = CHEST|GROIN|ARMS
		if("Decollete")
			body_parts_covered = ARMS
		if("Unbuttoned")
			body_parts_covered = ARMS
		if("Spread out")
			body_parts_covered = ARMS
	user.update_inv_w_uniform()
	user.update_body(TRUE)

/obj/item/clothing/under/donator/bm/longshirt/set_to_maximum_sensor(user)
	return

/obj/item/clothing/under/donator/bm/longshirt/CtrlClick(mob/user)
	. = ..()
	if (!(item_flags & IN_INVENTORY))
		return

	if(!isliving(user) || !user.canUseTopic(src, BE_CLOSE, ismonkey(user)))
		return

	var/desired_layer = tgui_input_number(user, "Выставить слой одежды", "Слой отображения", UNIFORM_LAYER, UNDERWEAR_LAYER, HEAD_LAYER)
	if(!desired_layer)
		return
	alternate_worn_layer = desired_layer
	user.update_inv_w_uniform()

/obj/item/clothing/under/donator/bm/fulted_plate_armor
	name = "Fluted Plate Armor"
	desc = "A suit of ornate plate armor, noble in both presentation and protection. Such resplendent maille is traditionally reserved for the higher echelons of nobility; seasoned knights, venerated kings, and pot-bellied councilmen that wish to flaunt their opulence towards the unwashed masses."
	icon = 'icons/obj/clothing/suits.dmi'
	icon_state = "military"
	item_state = "military"
	mob_overlay_icon = 'icons/mob/clothing/suit.dmi'
	anthro_mob_worn_overlay = 'icons/mob/clothing/suit.dmi'

/obj/item/clothing/under/donator/bm/the_stylish_one_tracksuit
	name = "The stylish one's tracksuit"
	desc = "Dear guests have arrived."
	icon_state = "the_stylish_one_tracksuit"
	item_state = "the_stylish_one_tracksuit"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/melatonin_bodysuit
	name = "Lycanthrope's Form-Fitting Bodysuit"
	desc = "Практически новый темно-серый бодисьют в безупречном состоянии, без единого следа износа. Светлые эластичные вставки по бокам и плотные шорты туго облегают тело, выгодно подчеркивая каждый изгиб фигуры — грудь, бедра и ягодицы. Длинные рукава закрывают руки вплоть до самых кистей. Со стороны костюм выглядит настолько утягивающим, будто готов пережать всё что угодно, но на удивление он ощущается невероятно удобным и совершенно не сковывает движения. На левом бедре аккуратно вышит фирменный полумесяц."
	icon_state = "melatonin-uniform-0"
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	can_adjust = FALSE
	fitted = NO_FEMALE_UNIFORM

/obj/item/clothing/under/donator/bm/melatonin_bodysuit/equipped(mob/user, slot)
	. = ..()
	if(slot != ITEM_SLOT_ICLOTHING)
		return
	update_icon()

/obj/item/clothing/under/donator/bm/melatonin_bodysuit/update_icon_state()
	. = ..()
	icon_state = "melatonin-uniform-0"
	if(!istype(loc, /mob/living/carbon/human))
		return
	var/mob/living/carbon/human/wearer = loc
	var/obj/item/organ/genital/breasts/breast = wearer.getorganslot(ORGAN_SLOT_BREASTS)
	var/breast_size = clamp(round(breast?.size || 0), 0, 8)
	icon_state = "melatonin-uniform-[breast_size]"
	wearer.update_inv_w_uniform()
	wearer.update_body()

/obj/item/clothing/under/donator/bm/melatonin_disco
	name = "Lycanthrope Disco Shirt"
	desc = "Модная диско-майка и широкие рваные джинсы. Раньше верх этого наряда явно был чище и опрятнее. Если вы вдруг считаете, что Диско давно осталось в прошлом и мертво, то вы просто не достойны носить шмотки пьяной суперзвезды из Ревашоля. К слову, ткань на редкость удачно скроена — она крайне удобно обтягивает тело и надежно поддерживает вашу тяжеленную грудь."
	mutantrace_variation = STYLE_DIGITIGRADE
	icon_state = "melatonin_disco_0"
	item_state = "melatonin_disco_0"
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/under_digi.dmi'
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	can_adjust = TRUE
	fitted = NO_FEMALE_UNIFORM
	alt_covers_chest = FALSE

/obj/item/clothing/under/donator/bm/melatonin_disco/equipped(mob/user, slot) //оверрайдим этот прок, дабы у нас вызывалась обнова иконки в момент одевания
	. = ..()
	if(slot != ITEM_SLOT_ICLOTHING)
		return
	update_icon()

/obj/item/clothing/under/donator/bm/melatonin_disco/update_icon_state()
	. = ..()
	icon_state = initial(icon_state)
	if(!istype(loc, /mob/living/carbon/human))
		return
	var/mob/living/carbon/human/wearer = loc
	var/obj/item/organ/genital/breasts/breast = wearer.getorganslot(ORGAN_SLOT_BREASTS)
	var/breast_size = clamp(round(breast?.size || 0), 0, 9)
	icon_state = "melatonin_disco_[breast_size]"
	wearer.update_inv_w_uniform()
	wearer.update_body()

/obj/item/clothing/under/donator/bm/melatonin_disco/toggle_jumpsuit_adjust()
	. = ..()
	if(.)
		if(adjusted)
			desc = "Модная диско-майка и обтягивающие рваные шорты. Раньше верх этого наряда явно был чище и опрятнее. Если вы вдруг считаете, что Диско давно осталось в прошлом и мертво, то вы просто не достойны носить шмотки пьяной суперзвезды из Ревашоля. К слову, ткань на редкость удачно скроена — она крайне удобно обтягивает тело и надежно поддерживает вашу тяжеленную грудь."
		else
			desc = "Модная диско-майка и широкие рваные джинсы. Раньше верх этого наряда явно был чище и опрятнее. Если вы вдруг считаете, что Диско давно осталось в прошлом и мертво, то вы просто не достойны носить шмотки пьяной суперзвезды из Ревашоля. К слову, ткань на редкость удачно скроена — она крайне удобно обтягивает тело и надежно поддерживает вашу тяжеленную грудь."
		update_icon()

/obj/item/clothing/under/donator/bm/caligram
	name = "Caligram uniform"
	desc = "With a suit lined with this many pockets, you are ready to operate." //описание /obj/item/clothing/under/syndicate/combat
	mutantrace_variation = STYLE_DIGITIGRADE
	icon_state = "caligram_fatigues_tan"
	item_state = "caligram_fatigues_tan"
	can_adjust = TRUE
	unique_reskin = list(
		"blue" = list("icon_state" = "caligram_fatigues_blue"),
		"tan" = list("icon_state" = "caligram_fatigues_tan"),
	)

/obj/item/clothing/under/donator/bm/skeleton_suit
	name = "Skeleton suit"
	desc = "Tight black suit with bone like drawing"
	icon_state = "skeleton_suit"
	item_state = "skeleton_suit"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/under_digi.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE

	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/mall_cop_chic
	name = "Mall Cop Chic"
	desc = "Pants from a secondhand shop that someone resewed, added straps from an old backpack, and called it 'style.' Someone clearly wanted to look like an elite mercenary, but it turned out like a shopping mall security guard. They cover your ass. Thx for that."
	icon_state = "mall_cop_chic"
	item_state = "mall_cop_chic"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/crimson_dress
	name = "Crimson Dress"
	desc = "A crimson dress with black sleeves and a corset included. Upon closer inspection, one can tell that the garment was custom-made from expensive, high-quality materials. It carries the scent of roses, which its color brings to mind."
	icon_state = "crimson_dress"
	item_state = "crimson_dress"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	can_adjust = FALSE

/obj/item/clothing/under/donator/bm/br_pilotsuit_mk1
	name = "BLACKROSE© Mark.I Pilot Suit"
	desc = "Экземпляр старых наработок Ателье 'Black Rose' в виде пилотного костюма устаревшей модели из облегающего и плотного текстиля, состав которого до сих пор известен только им. По крайней мере костюм системы 'вторая кожа' всё ещё поддерживает свою функцию по облегчению нагрузок для носителя, помощь в терморегуляции и малой защите от механических повреждений."
	icon_state = "brpilotsuitmk1"
	item_state = "brpilotsuitmk1"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/under.dmi'
	can_adjust = FALSE
