// stasdvrz T-51 sec hardsuit reskin
/obj/item/clothing/head/helmet/space/hardsuit/security/t51power
	name = "T-51 Power Armor Helmet"
	desc = "Шлем силовой брони еще со старых времён, разработанный с довольно герметичной для нулевого давления, имеет встроенный фонарь \
	и внутренний дисплей показателей состояние брони. Технология довольно устарела и модификации какие либо уже невозможны."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/head_muzzled.dmi'
	icon_state = "hardsuit0-sec_t51"
	item_state = "hardsuit0-sec_t51"
	hardsuit_type = "sec_t51"

/obj/item/clothing/head/helmet/space/hardsuit/security/t51power/reskin_obj(mob/user)
	if(current_skin == "T-60")
		hardsuit_type = "sec_t60"

/obj/item/clothing/suit/space/hardsuit/security/t51power
	name = "T-51 Power Armor"
	desc = "Силовая броня старого образца, довольно редко уже можно такой увидеть в рабочем состоянии однако те, что еще на ходу, \
	не уступают с современными моделями. Броня герметична и защищает от низкого давления и сохраняет температуру в оптимальном при \
	штатной работе в космосе, а ядерный блок что ранее питал экзоскелет брони, заменен на блюспейсовую батарею реакторного типа или же БСР. \
	Технология довольно устарела и модификации какие либо уже невозможны. "
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/suit_digi.dmi'
	taur_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/large-worn-icons/32x64/suit_taur.dmi'
	icon_state = "hardsuit-sec_t51"
	item_state = "hardsuit-sec_t51"
	tail_state = "syndicate-winter"
	hardsuit_type = "sec_t51"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/security/t51power
	unique_reskin = list(
		"T-60" = list(
			"name" = "T-60 Power Armor",
			RESKIN_ICON_STATE = "hardsuit-sec_t60",
			RESKIN_ITEM_STATE = "hardsuit-sec_t60",
		),
		"T-51" = list(
			RESKIN_ICON_STATE = "hardsuit-sec_t51",
			RESKIN_ITEM_STATE = "hardsuit-sec_t51",
		)
	)

/obj/item/clothing/suit/space/hardsuit/security/t51power/reskin_obj(mob/user)
	if(current_skin == "T-60")
		mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC
		tail_state = "hos"
		if(helmet)
			var/obj/item/clothing/head/helmet/space/hardsuit/Helm = helmet
			Helm.hardsuit_type = "sec_t60"
			Helm.name = "T-60 Power Armor Helmet"
			Helm.update_icon_state()

/obj/item/modkit/t51armor_kit
	name = "Old Power Armor Kit"
	desc = "Модкит для превращения скафандра охраны в Силовую броню Т-51."
	icon = 'icons/obj/device.dmi'
	icon_state = "modkit"
	product = /obj/item/clothing/suit/space/hardsuit/security/t51power
	fromitem = list(/obj/item/clothing/suit/space/hardsuit/security)

////////////////////////////////////////////////////////////////

/obj/item/clothing/head/helmet/space/hardsuit/engine/fluff_praxil_seven
	name = "Praxil-7 Mark II helm"
	desc = "Прочный современный скафандр, предназначенный для самолетов, работающих в опасных условиях. \
			Он оснащен усиленной броней, модульными инструментами для обслуживания и строительства, а также рамой \
			с усилителем, которая повышает силу и выносливость владельца. Костюм \
			идеально подходит для операций повышенного риска в космосе или промышленных зонах и обеспечивает защиту от экстремальных температур, радиации и мусора."
	icon_state = "hardsuit0-praxil_seven"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	hardsuit_type = "praxil_seven"
	mutantrace_variation = NONE

/obj/item/clothing/suit/space/hardsuit/engine/fluff_praxil_seven
	name = "Praxil-7 Mark II  suit"
	desc = "Шлем ariral имеет элегантный высокотехнологичный дизайн со встроенным козырьком, обеспечивающим обзор на 360 градусов, и усовершенствованным дисплеем HUD. \
			Оснащен системой фильтрации пригодного для дыхания воздуха в токсичной атмосфере, а также усиленной защитой от ударов и радиации. \
			Шлем совместим с системой связи для безопасной координации команды в режиме реального времени."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	tail_suit_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/tails_digi.dmi'
	icon_state = "praxil_seven_engi"
	tail_state = "praxil_seven_engi"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/engine/fluff_praxil_seven
	mutantrace_variation = NONE

/obj/item/modkit/fluff_praxil_seven_kit
	name = "Praxil-7 Mark II engi hardsuit Kit"
	desc = "Модкит для превращения инженерного скафандра в Praxil-7 Mark II."
	product = /obj/item/clothing/suit/space/hardsuit/engine/fluff_praxil_seven
	fromitem = list(/obj/item/clothing/suit/space/hardsuit/engine)

/obj/item/clothing/head/helmet/space/eva/paramedic/fluff_m_9922
	name = "M-9922 helmet"
	desc = "Шлем медицинского класса, разработанный с учетом уникальной физиологии арирала, сочетает в себе элегантный внешний вид и расширенную функциональность. \
			Его гладкий купол выполнен в сияющем белом цвете с тонкими акцентами холодного синего — цвета, который в культуре Арирал ассоциируется с чистотой и заботой. <br>\
			A Полупрозрачный козырек, мягко подсвеченный изнутри бледно-голубым свечением, адаптируется к изменяющимся условиям освещения и отображает биометрические показания \
			A непосредственно на его поверхности. Внутренние интегрированные интерфейсы отслеживают жизненно важные показатели и проецируют важные данные в поле зрения медика. <br>\
			Элегантные синие линии очерчивают боковые стороны шлема — это каналы охлаждения и пути распространения медицинских аэрозолей. В герметичном модуле \
			A в задней части размещены системы связи, передающие данные в реальном времени в центральный медицинский узел на борту корабля или станции."
	icon_state = "m_9922_medical"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	mutantrace_variation = NONE

/obj/item/modkit/fluff_m_9922_helmet_kit
	name = "M-9922 paramedic helmet Kit"
	desc = "Модкомплект для превращения фельдшерского шлема в М-9922."
	product = /obj/item/clothing/head/helmet/space/eva/paramedic/fluff_m_9922
	fromitem = list(/obj/item/clothing/head/helmet/space/eva/paramedic)

/obj/item/clothing/suit/space/eva/paramedic/fluff_m_9922
	name = "M-9922 space suit"
	desc = "Этот костюм, созданный для медиков Арирал, представляет собой идеальное сочетание защиты, мобильности и передовых систем поддержки. \
			Изящный силуэт повторяет элегантные контуры владельца, подчеркивая грацию и биомеханику телосложения Арирал. \
			Основной оттенок — стерильный белый с акцентом на переливающиеся синие вставки, прорисовывающие суставы, ребра и позвоночник."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	tail_suit_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/tails_digi.dmi'
	icon_state = "m_9922_medical"
	item_state = "m_9922_medical"
	tail_state = "m_9922_medical"
	mutantrace_variation = NONE

/obj/item/modkit/fluff_m_9922_suit_kit
	name = "M-9922 paramedic space suit Kit"
	desc = "Модкомплект для превращения скафандра фельдшера в М-9922."
	product = /obj/item/clothing/suit/space/eva/paramedic/fluff_m_9922
	fromitem = list(/obj/item/clothing/suit/space/eva/paramedic)

/obj/item/storage/box/fluff_m_9922_kit/PopulateContents()
	new /obj/item/modkit/fluff_m_9922_helmet_kit(src)
	new /obj/item/modkit/fluff_m_9922_suit_kit(src)

#define B56_AT_TAIL_STATES list( \
	"Cat" = "sec_b56_cat", \
	"Cat, Alt" = "sec_b56_cat", \
	"Cat, Big" = "sec_b56_cat", \
	"Leopard Tail" = "sec_b56_cat", \
	"Lynx" = "sec_b56_cat", \
	"Tiger" = "sec_b56_cat", \
	"Dark Tiger" = "sec_b56_cat", \
	"Light Tiger" = "sec_b56_cat", \
	"Large Cat (Plain)" = "sec_b56_cat", \
	"Large Cat (Painted Tip)" = "sec_b56_cat", \
	"Large Cat (Striped)" = "sec_b56_cat", \
	"Large Cat (Circles)" = "sec_b56_cat", \
	"Large Cat (Covered)" = "sec_b56_cat", \
	"Australian shepherd" = "sec_b56_vulp", \
	"Fennec" = "sec_b56_vulp", \
	"Fox" = "sec_b56_vulp", \
	"Fox (Alt 3)" = "sec_b56_vulp", \
	"Fox alt" = "sec_b56_vulp", \
	"Fox SoftTip" = "sec_b56_vulp", \
	"Husky" = "sec_b56_vulp", \
	"Lab" = "sec_b56_vulp", \
	"RadFox" = "sec_b56_vulp", \
	"Shepherd" = "sec_b56_vulp", \
	"Wolf" = "sec_b56_vulp", \
)

/obj/item/clothing/head/helmet/space/hardsuit/security/b56_at
	name = "Hardsuit B56-At Helmet"
	desc = "Шлем боевого скафандра B56-At со встроенным фонарём. Предназначен для боевых единиц Атараксии."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	icon_state = "hardsuit0-sec_b56"
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	hardsuit_type = "sec_b56"
	unique_reskin = null
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/clothing/head/helmet/space/hardsuit/security/b56_at)

/obj/item/clothing/suit/space/hardsuit/security/b56_at
	name = "Hardsuit B56-At"
	desc = "Боевой скафандр, оснащённый дополнительными бронепластинами. Предназначен для боевых единиц Атараксии."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	icon_state = "hardsuit-sec_b56"
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit_digi.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/suit_digi.dmi'
	tail_suit_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/tails_digi.dmi'
	tail_state = null
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/security/b56_at
	mutantrace_variation = STYLE_DIGITIGRADE
	unique_reskin = null
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/clothing/suit/space/hardsuit/security/b56_at)

/obj/item/clothing/suit/space/hardsuit/security/b56_at/worn_overlays(isinhands = FALSE, icon_file, used_state, style_flags = NONE)
	if(!isinhands && ishuman(loc))
		tail_state = get_tail_overlay_state(loc)
	return ..()

/obj/item/clothing/suit/space/hardsuit/security/b56_at/proc/get_tail_overlay_state(mob/living/carbon/human/wearer)
	var/static/list/tail_states = B56_AT_TAIL_STATES
	return tail_states[wearer.dna?.features["mam_tail"]]

/obj/item/clothing/head/helmet/space/hardsuit/blue_shield/b56_at
	name = "Hardsuit B56-At Helmet"
	desc = "Шлем боевого скафандра B56-At со встроенным фонарём. Предназначен для боевых единиц Атараксии."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/head.dmi'
	icon_state = "hardsuit0-sec_b56"
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/head.dmi'
	hardsuit_type = "sec_b56"
	unique_reskin = null
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/clothing/head/helmet/space/hardsuit/blue_shield/b56_at)

/obj/item/clothing/suit/space/hardsuit/blue_shield/b56_at
	name = "Hardsuit B56-At"
	desc = "Боевой скафандр, оснащённый дополнительными бронепластинами. Предназначен для боевых единиц Атараксии."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/suit.dmi'
	icon_state = "hardsuit-sec_b56"
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/suit_digi.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/suit_digi.dmi'
	tail_suit_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/tails_digi.dmi'
	tail_state = null
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/blue_shield/b56_at
	mutantrace_variation = STYLE_DIGITIGRADE
	unique_reskin = null
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/clothing/suit/space/hardsuit/blue_shield/b56_at)

/obj/item/clothing/suit/space/hardsuit/blue_shield/b56_at/worn_overlays(isinhands = FALSE, icon_file, used_state, style_flags = NONE)
	if(!isinhands && ishuman(loc))
		tail_state = get_tail_overlay_state(loc)
	return ..()

/obj/item/clothing/suit/space/hardsuit/blue_shield/b56_at/proc/get_tail_overlay_state(mob/living/carbon/human/wearer)
	var/static/list/tail_states = B56_AT_TAIL_STATES
	return tail_states[wearer.dna?.features["mam_tail"]]

#undef B56_AT_TAIL_STATES

/obj/item/modkit/b56_at
	name = "Hardsuit B56-At Modkit"
	desc = "Набор для переделки хардсьюта Службы безопасности или Синего Щита в Hardsuit B56-At."
	product = /obj/item/clothing/suit/space/hardsuit/security/b56_at
	fromitem = list(/obj/item/clothing/suit/space/hardsuit/security/*, /obj/item/clothing/suit/space/hardsuit/blue_shield*/)
/*
/obj/item/modkit/b56_at/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	if(istype(target, /obj/item/clothing/suit/space/hardsuit/blue_shield))
		product = /obj/item/clothing/suit/space/hardsuit/blue_shield/b56_at
	else
		product = /obj/item/clothing/suit/space/hardsuit/security/b56_at
	return ..()
*/
/obj/item/modkit/b56_at/on_item_replace(obj/old_item, obj/modified_item)
	var/obj/item/clothing/suit/space/hardsuit/old_suit = old_item
	var/obj/item/clothing/suit/space/hardsuit/new_suit = modified_item
	var/obj/item/tank/jetpack/suit/jetpack = old_suit.jetpack
	QDEL_NULL(new_suit.jetpack)
	if(jetpack)
		if(jetpack.on)
			jetpack.turn_off(jetpack.cur_user)
		for(var/datum/action/jetpack_action as anything in jetpack.actions)
			if(jetpack_action.owner)
				jetpack_action.Remove(jetpack_action.owner)
		old_suit.jetpack = null
		new_suit.jetpack = jetpack
		jetpack.forceMove(new_suit)
