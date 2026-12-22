/obj/item/retractor
	name = "retractor"
	desc = "Убирает вещи."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "retractor"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	custom_materials = list(/datum/material/iron=6000, /datum/material/glass=3000)
	item_flags = SURGICAL_TOOL
	flags_1 = CONDUCT_1
	w_class = WEIGHT_CLASS_TINY
	tool_behaviour = TOOL_RETRACTOR
	toolspeed = 1

/obj/item/retractor/attack(mob/living/L, mob/user)
	if(user.a_intent == INTENT_HELP)
		to_chat(user, span_warning("You refrain from hitting [L] with [src], as you are in help intent."))
		return
	return ..()

/obj/item/retractor/advanced
	name = "advanced retractor"
	desc = "Агломерат стержней и шестерен."
	icon_state = "adv_retractor"
	toolspeed = 0.7

/obj/item/retractor/advanced/attack_self(mob/user)
	playsound(get_turf(user), 'sound/items/change_drill.ogg', 50, TRUE)
	if(tool_behaviour == TOOL_RETRACTOR)
		tool_behaviour = TOOL_HEMOSTAT
		to_chat(user, span_notice("You configure [src], it are now in hemostat mode."))
	else
		tool_behaviour = TOOL_RETRACTOR
		to_chat(user, span_notice("You configure [src], it are now in retractor mode."))
	update_icon(UPDATE_ICON_STATE)

/obj/item/retractor/advanced/update_icon_state()
	. = ..()
	icon_state = initial(icon_state)
	if(tool_behaviour == TOOL_HEMOSTAT)
		icon_state += "-hemostat"

/obj/item/retractor/advanced/examine(mob/living/user)
	. = ..()
	. += "<span class = 'notice> It resembles a [tool_behaviour == TOOL_RETRACTOR ? "retractor" : "hemostat"]. </span>"

/obj/item/retractor/augment
	name = "titanium retractor"
	desc = "Микромеханический манипулятор для втягивания вещей."
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	icon_state = "retractor_t2"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/equipment/tools_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/equipment/tools_righthand.dmi'
	item_state = "retractor_t2"
	custom_materials = list(/datum/material/iron=6000, /datum/material/glass=3000)
	flags_1 = CONDUCT_1
	w_class = WEIGHT_CLASS_TINY
	toolspeed = 0.5

/obj/item/retractor/ashwalker
	name = "bontractor"
	desc = "Чем-то похоже на куриную кость."
	icon = 'icons/obj/mining.dmi'
	icon_state = "retractor_bone"
	toolspeed = 0.85

/obj/item/hemostat
	name = "hemostat"
	desc = "Вы думаете, что видели это раньше."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "hemostat"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	custom_materials = list(/datum/material/iron=5000, /datum/material/glass=2500)
	item_flags = SURGICAL_TOOL
	flags_1 = CONDUCT_1
	w_class = WEIGHT_CLASS_TINY
	attack_verb = list("attacked", "pinched")
	tool_behaviour = TOOL_HEMOSTAT
	toolspeed = 1

/obj/item/hemostat/attack(mob/living/L, mob/user)
	if(user.a_intent == INTENT_HELP)
		to_chat(user, span_warning("You refrain from hitting [L] with [src], as you are in help intent."))
		return
	return ..()

/obj/item/hemostat/augment
	name = "silvered hemostat"
	desc = "Крошечные сервомоторы приводят в действие пару клещей, чтобы остановить кровотечение."
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	icon_state = "hemostat_t2"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/equipment/tools_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/equipment/tools_righthand.dmi'
	item_state = "hemostat_t2"
	custom_materials = list(/datum/material/iron=5000, /datum/material/glass=2500)
	flags_1 = CONDUCT_1
	w_class = WEIGHT_CLASS_TINY
	toolspeed = 0.5
	attack_verb = list("attacked", "pinched")

/obj/item/hemostat/ashwalker
	name = "femurstat"
	desc = "Кости, скрепленные сухожилиями. Используется для остановки кровотечения."
	icon = 'icons/obj/mining.dmi'
	icon_state = "hemostat_bone"
	toolspeed = 0.85


/obj/item/cautery
	name = "cautery"
	desc = "Это останавливает кровотечение."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "cautery"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	custom_materials = list(/datum/material/iron=2500, /datum/material/glass=750)
	item_flags = SURGICAL_TOOL
	flags_1 = CONDUCT_1
	w_class = WEIGHT_CLASS_TINY
	attack_verb = list("burnt")
	tool_behaviour = TOOL_CAUTERY
	toolspeed = 1
	heat = 3500

/obj/item/cautery/attack(mob/living/L, mob/user)
	if(user.a_intent == INTENT_HELP)
		to_chat(user, span_warning("You refrain from hitting [L] with [src], as you are in help intent."))
		return
	return ..()

/obj/item/cautery/augment
	name = "high heat cautery"
	desc = "Нагретый элемент, прижигающий раны."
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	icon_state = "cautery_t2"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/equipment/tools_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/equipment/tools_righthand.dmi'
	item_state = "cautery_t2"
	custom_materials = list(/datum/material/iron=2500, /datum/material/glass=750)
	flags_1 = CONDUCT_1
	w_class = WEIGHT_CLASS_TINY
	toolspeed = 0.5
	attack_verb = list("burnt")

/obj/item/cautery/ashwalker
	name = "coretery"
	desc = "Ядро легиона, привязанное к кости. Он может закрывать раны."
	icon = 'icons/obj/mining.dmi'
	icon_state = "cautery_bone"
	toolspeed = 0.85

/obj/item/surgicaldrill
	name = "surgical drill"
	desc = "Вы можете сверлить, используя этот предмет. Ты копаешь?"
	icon = 'icons/obj/surgery.dmi'
	icon_state = "drill"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	hitsound = 'sound/weapons/circsawhit.ogg'
	custom_materials = list(/datum/material/iron=10000, /datum/material/glass=6000)
	item_flags = SURGICAL_TOOL
	flags_1 = CONDUCT_1
	force = 15
	w_class = WEIGHT_CLASS_NORMAL
	attack_verb = list("drilled")
	tool_behaviour = TOOL_DRILL
	toolspeed = 1

/obj/item/surgicaldrill/attack(mob/living/L, mob/user)
	if(user.a_intent == INTENT_HELP)
		to_chat(user, span_warning("You refrain from hitting [L] with [src], as you are in help intent."))
		return
	return ..()

/obj/item/surgicaldrill/advanced
	name = "surgical laser drill"
	desc = "Он проектирует мощный лазер, используемый в медицинских целях."
	icon_state = "surgical_laser_drill"
	hitsound = 'sound/items/welder.ogg'
	w_class = WEIGHT_CLASS_TINY
	force = 10
	toolspeed = 0.7
	heat = 0 // BLUEMOON EDIT - чтобы прижигание не путали с дрелью

/obj/item/surgicaldrill/advanced/Initialize(mapload)
	. = ..()
	set_light(1)

/obj/item/surgicaldrill/advanced/attack_self(mob/user)
	playsound(get_turf(user), 'sound/weapons/tap.ogg', 50, TRUE)
	if(tool_behaviour == TOOL_DRILL)
		tool_behaviour = TOOL_CAUTERY
		to_chat(user, span_notice("You increase the power of [src], it is now in mending mode."))
		heat = 3500 // BLUEMOON ADD - чтобы прижигание не путали с дрелью
	else
		tool_behaviour = TOOL_DRILL
		to_chat(user, span_notice("You lower the power of [src], it is now in drilling mode."))
		heat = 0 // BLUEMOON ADD - чтобы прижигание не путали с дрелью
	update_icon(UPDATE_ICON_STATE)

/obj/item/surgicaldrill/advanced/update_icon_state()
	. = ..()
	icon_state = initial(icon_state)
	if(tool_behaviour == TOOL_CAUTERY)
		icon_state += "-cautery"

/obj/item/surgicaldrill/advanced/examine(mob/living/user)
	. = ..()
	. += "<span class = 'notice> It's set to [tool_behaviour == TOOL_DRILL ? "drilling" : "mending"] mode.</span>"

/obj/item/surgicaldrill/augment
	name = "surgical drill"
	desc = "По сути, это небольшая электрическая дрель, находящаяся внутри вашей руки, края которой притуплены, чтобы предотвратить повреждение тканей. Может или не может пронзить небеса."
	hitsound = 'sound/weapons/circsawhit.ogg'
	custom_materials = list(/datum/material/iron=10000, /datum/material/glass=6000)
	flags_1 = CONDUCT_1
	force = 10
	w_class = WEIGHT_CLASS_SMALL
	toolspeed = 0.5
	attack_verb = list("drilled")

/obj/item/scalpel
	name = "scalpel"
	desc = "Резать, резать и еще раз резать."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "scalpel"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	flags_1 = CONDUCT_1
	force = 10
	w_class = WEIGHT_CLASS_TINY
	throwforce = 5
	throw_speed = 3
	throw_range = 5
	custom_materials = list(/datum/material/iron=4000, /datum/material/glass=1000)
	item_flags = SURGICAL_TOOL
	attack_verb = list("attacked", "slashed", "stabbed", "sliced", "torn", "ripped", "diced", "cut")
	hitsound = 'sound/weapons/bladeslice.ogg'
	sharpness = SHARP_POINTY
	tool_behaviour = TOOL_SCALPEL
	toolspeed = 1
	bare_wound_bonus = 20

/obj/item/scalpel/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/butchering, 80 * toolspeed, 100, 0)

/obj/item/scalpel/attack(mob/living/L, mob/user)
	if(user.a_intent == INTENT_HELP)
		to_chat(user, span_warning("You refrain from hitting [L] with [src], as you are in help intent."))
		return
	return ..()

/obj/item/scalpel/advanced
	name = "laser scalpel"
	desc = "Усовершенствованный скальпель, в котором для резки используется лазерная технология."
	icon_state = "laser_scalpel"
	hitsound = 'sound/weapons/blade1.ogg'
	force = 16
	toolspeed = 0.7
	light_color = LIGHT_COLOR_BLUE
	sharpness = SHARP_POINTY
	heat = 3500

/obj/item/scalpel/advanced/Initialize(mapload)
	. = ..()
	set_light(1)

/obj/item/scalpel/advanced/attack_self(mob/user)
	playsound(get_turf(user), 'sound/machines/click.ogg', 50, TRUE)
	if(tool_behaviour == TOOL_SCALPEL)
		tool_behaviour = TOOL_SAW
		to_chat(user, span_notice("You increase the power of [src], now it can cut bones."))
		set_light(2)
		force += 1 //we don't want to ruin sharpened stuff
	else
		tool_behaviour = TOOL_SCALPEL
		to_chat(user, span_notice("You lower the power of [src], it can no longer cut bones."))
		set_light(1)
		force -= 1
	update_icon(UPDATE_ICON_STATE)

/obj/item/scalpel/advanced/update_icon_state()
	. = ..()
	icon_state = initial(icon_state)
	if(tool_behaviour == TOOL_SAW)
		icon_state += "-saw"

/obj/item/scalpel/advanced/examine(mob/living/user)
	. = ..()
	. += "<span class = 'notice> It's set to [tool_behaviour == TOOL_SCALPEL ? "scalpel" : "saw"] mode. </span>"

/obj/item/scalpel/augment
	name = "vibration scalpel"
	desc = "Сверхострое лезвие прикрепляется непосредственно к кости для максимальной точности."
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	icon_state = "scalpel_t2"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/equipment/tools_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/equipment/tools_righthand.dmi'
	item_state = "scalpel_t2"
	flags_1 = CONDUCT_1
	force = 10
	w_class = WEIGHT_CLASS_TINY
	throwforce = 5
	throw_speed = 3
	throw_range = 5
	custom_materials = list(/datum/material/iron=4000, /datum/material/glass=1000)
	attack_verb = list("attacked", "slashed", "stabbed", "sliced", "torn", "ripped", "diced", "cut")
	toolspeed = 0.5
	hitsound = 'sound/weapons/bladeslice.ogg'
	sharpness = SHARP_POINTY

/obj/item/scalpel/suicide_act(mob/user)
	user.visible_message(span_suicide("[user] is slitting [user.ru_ego()] [pick("wrists", "throat", "stomach")] with [src]! It looks like [user.p_theyre()] trying to commit suicide!"))
	return (BRUTELOSS)

/obj/item/scalpel/ashwalker
	name = "diamond scalpel"
	desc = "Кости и алмаз, связанные вместе, образуют скальпель."
	icon = 'icons/obj/mining.dmi'
	icon_state = "scalpel_bone"
	force = 12
	toolspeed = 0.85

/obj/item/circular_saw
	name = "circular saw"
	desc = "Для резки в тяжелых условиях."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "saw"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	hitsound = 'sound/weapons/circsawhit.ogg'
	mob_throw_hit_sound =  'sound/weapons/pierce.ogg'
	item_flags = SURGICAL_TOOL
	flags_1 = CONDUCT_1
	force = 15
	w_class = WEIGHT_CLASS_NORMAL
	throwforce = 9
	throw_speed = 2
	throw_range = 5
	custom_materials = list(/datum/material/iron=10000, /datum/material/glass=6000)
	attack_verb = list("attacked", "slashed", "sawed", "cut")
	sharpness = SHARP_EDGED
	tool_behaviour = TOOL_SAW
	toolspeed = 1
	wound_bonus = 8
	bare_wound_bonus = 10
	var/butchery_tool = TRUE

/obj/item/circular_saw/Initialize(mapload)
	. = ..()
	if(butchery_tool)
		AddComponent(/datum/component/butchering, 40 * toolspeed, 100, 5, 'sound/weapons/circsawhit.ogg') //saws are very accurate and fast at butchering

/obj/item/circular_saw/attack(mob/living/L, mob/user)
	if(user.a_intent == INTENT_HELP)
		to_chat(user, span_warning("You refrain from hitting [L] with [src], as you are in help intent."))
		return
	return ..()

/obj/item/circular_saw/augment
	name = "oscillating saw"
	desc = "Маленькая, но очень быстро вращающаяся пила. Края притуплены, чтобы предотвратить случайный порез внутри хирурга."
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	icon_state = "saw_t2"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/equipment/tools_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/equipment/tools_righthand.dmi'
	item_state = "saw_t2"
	hitsound = null
	mob_throw_hit_sound =  'sound/weapons/pierce.ogg'
	flags_1 = CONDUCT_1
	force = 10
	w_class = WEIGHT_CLASS_SMALL
	throwforce = 9
	throw_speed = 2
	throw_range = 5
	custom_materials = list(/datum/material/iron=10000, /datum/material/glass=6000)
	toolspeed = 0.5
	attack_verb = list("attacked", "slashed", "sawed", "cut")
	sharpness = SHARP_NONE

/obj/item/circular_saw/ashwalker
	name = "diamond bonesaw"
	desc = "Кости в форме черепа с алмазными зубцами, позволяющими прорезать кости."
	icon = 'icons/obj/mining.dmi'
	icon_state = "saw_bone"
	force = 12
	toolspeed = 0.85

/obj/item/surgical_drapes
	name = "surgical drapes"
	desc = "Хирургические простыни марки НаноТрейзен обеспечивают оптимальную безопасность и инфекционный контроль."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "surgical_drapes"
	w_class = WEIGHT_CLASS_TINY
	attack_verb = list("slapped")
	// BLUEMOON ADDITION AHEAD custom states IN HANDS
	item_state = "surgical_drapes"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/items/items_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/items/items_righthand.dmi'
	// BLUEMOON ADDITION END

/obj/item/surgical_drapes/Initialize(mapload)
	. = ..()
	register_item_context()

/obj/item/surgical_drapes/examine(mob/user)
	. = ..()
	if(user?.client?.prefs)
		. += span_notice("Alt click to [user.client.prefs.surgical_disable_radial ? "enable" : "disable"] surgical radial menu.")

/obj/item/surgical_drapes/add_item_context(obj/item/source, list/context, atom/target, mob/living/user)
	. = ..()
	if(iscarbon(target))
		LAZYSET(context[SCREENTIP_CONTEXT_LMB], INTENT_ANY, "Подготовить операцию")
		return CONTEXTUAL_SCREENTIP_SET

/obj/item/surgical_drapes/attack(mob/living/M, mob/user)
	if(attempt_initiate_surgery(src, M, user))
		return NO_AUTO_CLICKDELAY_HANDLING
	return ..()

/obj/item/surgical_drapes/AltClick(mob/user)
	. = ..()
	if(!isliving(user))
		return
	var/mob/living/M = user
	if(M.client?.prefs)
		M.client.prefs.surgical_disable_radial = !M.client.prefs.surgical_disable_radial
		M.balloon_alert(M, "Now use [M.client.prefs.surgical_disable_radial ? "list" : "radial"] menu")
		to_chat(M, span_notice("You will now use [M.client.prefs.surgical_disable_radial ? "list" : "radial"] menu."))
		return TRUE

/obj/item/surgical_drapes/advanced
	name = "smart surgical drapes"
	desc = "Умный набор покрывал с беспроводной синхронизацией с исследовательскими сетями станции и встроенным дисплеем, позволяющим пользователям выполнять сложные операции без помощи работающего компьютера."
	var/datum/techweb/linked_techweb
	// BLUEMOON ADDITION AHEAD custom states IN HANDS + ICON
	icon_state = "surgical_drapes_adv"
	item_state = "surgical_drapes_adv"
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/items/items_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/items/items_righthand.dmi'
	// BLUEMOON ADDITION END

/obj/item/surgical_drapes/advanced/Initialize(mapload)
	. = ..()
	linked_techweb = SSresearch.science_tech

/obj/item/surgical_drapes/advanced/proc/get_advanced_surgeries()
	. = list()
	if(!linked_techweb)
		return
	for(var/subtype in subtypesof(/datum/design/surgery))
		var/datum/design/surgery/prototype = subtype
		var/id = initial(prototype.id)
		if(id in linked_techweb.researched_designs)
			prototype = SSresearch.techweb_design_by_id(id)
			. |= prototype.surgery


/obj/item/surgical_drapes/goliath
	name = "goliath drapes"
	desc = "Наверное, не самое гигиеничное, но что еще вы собираетесь использовать?"
	icon = 'icons/obj/mining.dmi'
	icon_state = "surgical_drapes_goli"

/obj/item/organ_storage //allows medical cyborgs to manipulate organs without hands
	name = "organ storage bag"
	desc = "Контейнер для хранения частей тела."
	icon = 'icons/obj/storage.dmi'
	icon_state = "evidenceobj"
	item_flags = SURGICAL_TOOL

/obj/item/organ_storage/afterattack(obj/item/I, mob/user, proximity)
	. = ..()
	if(!proximity)
		return
	if(contents.len)
		to_chat(user, span_notice("[src] already has something inside it."))
		return
	if(!isorgan(I) && !isbodypart(I))
		to_chat(user, span_notice("[src] can only hold body parts!"))
		return

	user.visible_message("[user] puts [I] into [src].", span_notice("You put [I] inside [src]."))
	icon_state = "evidence"
	var/xx = I.pixel_x
	var/yy = I.pixel_y
	I.pixel_x = 0
	I.pixel_y = 0
	var/image/img = image("icon"=I, "layer"=FLOAT_LAYER)
	img.plane = FLOAT_PLANE
	I.pixel_x = xx
	I.pixel_y = yy
	add_overlay(img)
	add_overlay("evidence")
	desc = "Контейнер для хранения органов с [I]."
	I.forceMove(src)
	w_class = I.w_class

/obj/item/organ_storage/attack_self(mob/user)
	if(contents.len)
		var/obj/item/I = contents[1]
		user.visible_message("[user] dumps [I] from [src].", span_notice("You dump [I] from [src]."))
		cut_overlays()
		I.forceMove(get_turf(src))
		icon_state = "evidenceobj"
		desc = "Контейнер для хранения частей тела."
	else
		to_chat(user, "[src] is empty.")
	return

/obj/item/surgical_processor //allows medical cyborgs to scan and initiate advanced surgeries
	name = "\improper Surgical Processor"
	desc = "Устройство для сканирования и запуска операций с диска или работающего компьютера."
	icon = 'icons/obj/device.dmi'
	icon_state = "spectrometer"
	item_flags = NOBLUDGEON
	var/list/advanced_surgeries = list()

/obj/item/surgical_processor/afterattack(obj/item/O, mob/user, proximity)
	. = ..()
	if(!proximity)
		return
	if(istype(O, /obj/item/disk/surgery))
		to_chat(user, span_notice("You load the surgery protocol from [O] into [src]."))
		var/obj/item/disk/surgery/D = O
		if(do_after(user, 10, target = O))
			advanced_surgeries |= D.surgeries
		return TRUE
	if(istype(O, /obj/machinery/computer/operating))
		to_chat(user, span_notice("You copy surgery protocols from [O] into [src]."))
		var/obj/machinery/computer/operating/OC = O
		if(do_after(user, 10, target = O))
			advanced_surgeries |= OC.advanced_surgeries
		return TRUE
	return

/obj/item/bonesetter
	name = "bonesetter"
	desc = "За то, что всё исправил."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "bonesetter"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	custom_materials = list(/datum/material/iron=1000)
	flags_1 = CONDUCT_1
	item_flags = SURGICAL_TOOL
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("corrected", "properly set")
	tool_behaviour = TOOL_BONESET
	toolspeed = 1

/obj/item/bonesetter/attack(mob/living/L, mob/user)
	if(user.a_intent == INTENT_HELP)
		to_chat(user, span_warning("You refrain from hitting [L] with [src], as you are in help intent."))
		return
	return ..()

/obj/item/bonesetter/bone
	name = "bone bonesetter"
	desc = "Костоправ из костей... для скрепления костей с... костями?"
	icon = 'icons/obj/mining.dmi'
	icon_state = "bone setter_bone"
	toolspeed = 0.85

/obj/item/robotic_processor
	name = "\improper Robotic Processor"
	desc = "Устройство для сканирования и инициирования новых синтетических деталей, помогающее устранить неполадки даже неквалифицированному персоналу."
	icon = 'modular_bluemoon/icons/obj/device.dmi'
	icon_state = "roboscan"
	item_flags = NOBLUDGEON | SURGICAL_TOOL
	slot_flags = ITEM_SLOT_BELT
	var/const/tmp_qualification = TRAIT_GUIDED_ROBOTIC_MAINTER
	var/list/already_notified = list()         // для pickup
	var/list/dropped_notified = list()         // для dropped

/obj/item/robotic_processor/pickup(mob/user)
	. = ..()
	if(user?.mind && !HAS_TRAIT(user.mind, tmp_qualification))
		ADD_TRAIT(user.mind, tmp_qualification, src)
		if(!(user.mind in dropped_notified) && !HAS_TRAIT(user.mind, TRAIT_QUALIFIED_ROBOTIC_MAINTER))
			to_chat(user, span_warning("С помощью [src] вы можете пытаться обслуживать синтетиков со сложным техобслуживанием."))
			already_notified += user.mind

/obj/item/robotic_processor/dropped(mob/user)
	. = ..()
	if(user?.mind && HAS_TRAIT(user.mind, tmp_qualification))
		REMOVE_TRAIT(user.mind, tmp_qualification, src)
		if(!(user.mind in dropped_notified) && !HAS_TRAIT(user.mind, TRAIT_QUALIFIED_ROBOTIC_MAINTER))
			to_chat(user, span_warning("Без [src] вы больше не можете обслуживать синтетиков со сложным техобслуживанием."))
			dropped_notified += user.mind

/obj/item/blood_filter
	name = "blood filter"
	desc = "Для фильтрации крови."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "bloodfilter"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	custom_materials = list(/datum/material/iron = 3000, /datum/material/glass = 3000)
	item_flags = SURGICAL_TOOL
	w_class = WEIGHT_CLASS_SMALL
	attack_verb_continuous = list("pumps", "siphons")
	attack_verb_simple = list("pump", "siphon")
	tool_behaviour = TOOL_BLOODFILTER
	toolspeed = 1
	/// Assoc list of chem ids to names, used for deciding which chems to filter when used for surgery
	var/list/whitelist = list()

/obj/item/blood_filter/augment
	flags_1 = CONDUCT_1
	w_class = WEIGHT_CLASS_TINY
	toolspeed = 0.5

/obj/item/blood_filter/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "BloodFilter", name)
		ui.open()

/obj/item/blood_filter/ui_data(mob/user)
	. = list()

	.["whitelist"] = list()
	for(var/key in whitelist)
		.["whitelist"] += whitelist[key]

/obj/item/blood_filter/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	. = TRUE
	switch(action)
		if("add")
			var/selected_reagent = tgui_input_list(usr, "Select reagent to filter", "Whitelist reagent", GLOB.name2reagent)
			if(!selected_reagent)
				return FALSE

			var/datum/reagent/chem_id = GLOB.name2reagent[selected_reagent]
			if(!chem_id)
				return FALSE

			if(!(chem_id in whitelist))
				whitelist[chem_id] = selected_reagent

		if("remove")
			var/chem_name = params["reagent"]
			for(var/path in whitelist)
				if(whitelist[path] == chem_name)
					whitelist -= path
