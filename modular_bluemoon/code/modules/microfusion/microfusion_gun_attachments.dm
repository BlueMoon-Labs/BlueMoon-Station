/obj/item/microfusion_gun_attachment
	name = "microfusion gun attachment"
	icon = 'modular_bluemoon/code/modules/microfusion/icons/microfusion_gun_attachments.dmi'
	w_class = WEIGHT_CLASS_NORMAL
	var/slot = "unique"
	var/overlay_state
	var/list/incompatible_attachments
	var/heat_addition = 0
	var/power_usage = 0
	var/spread_adjust = 0
	var/recoil_adjust = 0
	var/cooling_bonus = 0

/obj/item/microfusion_gun_attachment/examine(mob/user)
	. = ..()
	. += span_notice("Compatible slot: [slot].")

/obj/item/microfusion_gun_attachment/proc/on_install(obj/item/gun/microfusion/gun)
	return

/obj/item/microfusion_gun_attachment/proc/on_remove(obj/item/gun/microfusion/gun)
	return

/obj/item/microfusion_gun_attachment/barrel
	slot = "barrel"
	var/projectile_override
	var/new_fire_sound
	var/delay_to_add = 0
	var/burst_to_add = 0
	var/pellets_to_add = 0
	var/variance_to_add = 0
	var/suppresses = FALSE

/obj/item/microfusion_gun_attachment/barrel/disabler
	name = "microfusion disabler module"
	desc = "Ствольный модуль, преобразующий лазер микрофузионной винтовки в нелетальный дизейблерный луч."
	icon_state = "attachment_disabler"
	overlay_state = "attachment_disabler"
	delay_to_add = 0.3 SECONDS
	projectile_override = /obj/item/projectile/beam/microfusion_disabler
	new_fire_sound = 'sound/weapons/taser2.ogg'

/obj/item/microfusion_gun_attachment/barrel/scatter
	name = "diffuser microfusion lens upgrade"
	desc = "Система рассеивающих линз, разделяющая один луч на три."
	icon_state = "attachment_scatter"
	overlay_state = "attachment_scatter"
	projectile_override = /obj/item/projectile/beam/laser/microfusion/scatter
	pellets_to_add = 2
	variance_to_add = 20

/obj/item/microfusion_gun_attachment/barrel/scatter/max
	name = "crystalline diffuser microfusion lens upgrade"
	desc = "Экспериментальная линза, разделяющая один луч на семь. Увеличивает отдачу и энергопотребление."
	icon_state = "attachment_scattermax"
	overlay_state = "attachment_scattermax"
	projectile_override = /obj/item/projectile/beam/laser/microfusion/scatter/max
	pellets_to_add = 6
	variance_to_add = 25
	recoil_adjust = 1
	spread_adjust = 15
	power_usage = 20

/obj/item/microfusion_gun_attachment/barrel/superheat
	name = "superheating phase emitter upgrade"
	desc = "Насадка для ствола, которая перегревает луч для поджигания целей."
	icon_state = "attachment_superheat"
	overlay_state = "attachment_superheat"
	heat_addition = 90
	projectile_override = /obj/item/projectile/beam/laser/microfusion/superheated
	new_fire_sound = 'modular_bluemoon/code/modules/modular_laser_rifle/sounds/vaporize.ogg'

/obj/item/microfusion_gun_attachment/barrel/hellfire
	name = "hellfire emitter upgrade"
	desc = "Насадка для ствола, выпускающая быстрые заряды адского пламени, способные наносить более тяжёлые раны."
	icon_state = "attachment_hellfire"
	overlay_state = "attachment_hellfire"
	heat_addition = 50
	power_usage = 20
	projectile_override = /obj/item/projectile/beam/laser/microfusion/hellfire
	new_fire_sound = 'modular_bluemoon/code/modules/modular_laser_rifle/sounds/melt.ogg'

/obj/item/microfusion_gun_attachment/barrel/repeater
	name = "repeating phase emitter upgrade"
	desc = "Выпускает два луча подряд ценой повышенного нагрева и отдачи."
	icon_state = "attachment_repeater"
	overlay_state = "attachment_repeater"
	heat_addition = 40
	spread_adjust = 15
	recoil_adjust = 1
	burst_to_add = 1
	delay_to_add = 0.5 SECONDS
	projectile_override = /obj/item/projectile/beam/laser/microfusion/repeater

/obj/item/microfusion_gun_attachment/barrel/repeater/penetrator
	name = "focused repeating phase emitter upgrade"
	desc = "Сфокусированный репитер, пробивающий броню за счет гораздо более высокого энергопотребления."
	icon_state = "attachment_penetrator"
	overlay_state = "attachment_penetrator"
	power_usage = 80
	projectile_override = /obj/item/projectile/beam/laser/microfusion/penetrator

/obj/item/microfusion_gun_attachment/barrel/xray
	name = "quantum phase inverter array"
	desc = "Переводит излучение в рентгеновский диапазон, позволяя лучу проходить сквозь твёрдые объекты. Потребляет много энергии и склонен к перегреву."
	icon_state = "attachment_xray"
	overlay_state = "attachment_xray"
	heat_addition = 90
	power_usage = 50
	projectile_override = /obj/item/projectile/beam/laser/microfusion/xray
	new_fire_sound = 'modular_bluemoon/code/modules/microfusion/sound/incinerate.ogg'

/obj/item/microfusion_gun_attachment/barrel/suppressor
	name = "laser suppressor"
	desc = "Насадка для ствола, приглушающая звук выстрела излучателя."
	icon_state = "attachment_suppressor"
	overlay_state = "attachment_suppressor"
	new_fire_sound = 'sound/weapons/heavy_shot_suppressed.ogg'
	suppresses = TRUE

/obj/item/microfusion_gun_attachment/barrel/suppressor/emag_act(mob/user)
	if(obj_flags & EMAGGED)
		return FALSE
	..()
	obj_flags |= EMAGGED
	icon_state = "attachment_suppressor_cat"
	overlay_state = icon_state
	new_fire_sound = 'modular_bluemoon/code/modules/microfusion/sound/suppressor_cat.ogg'
	update_appearance()
	var/obj/item/gun/microfusion/rifle = loc
	if(istype(rifle) && rifle.attachments.Find(src))
		rifle.update_attachments()
	balloon_alert(user, "мяу!")
	return TRUE

/obj/item/microfusion_gun_attachment/barrel/honk
	name = "bananium phase emitter upgrade"
	desc = "Хонкспериментальная насадка для ствола, делающая ваши лазеры веселее."
	icon_state = "attachment_honk"
	overlay_state = "attachment_honk"
	delay_to_add = 2 SECONDS
	new_fire_sound = 'sound/items/bikehorn.ogg'
	projectile_override = /obj/item/projectile/beam/laser/microfusion/honk

/obj/item/microfusion_gun_attachment/barrel/lance
	name = "lance induction carriage"
	desc = "Превращает MCR-01 в марксманскую винтовку с более быстрыми и мощными лучами, выделяющими много тепла."
	icon = 'modular_bluemoon/icons/obj/guns/gunkit.dmi'
	icon_state = "kitsuitcase"
	overlay_state = "attachment_lance"
	incompatible_attachments = list(/obj/item/microfusion_gun_attachment/camo)
	heat_addition = 150
	power_usage = 100
	delay_to_add = 2.5 SECONDS
	new_fire_sound = 'sound/weapons/lasercannonfire.ogg'
	projectile_override = /obj/item/projectile/beam/laser/microfusion/lance

/obj/item/microfusion_gun_attachment/barrel/pulse
	name = "pulse induction carriage"
	desc = "Экспериментальный блюспейс-конденсатор с линзой для стрельбы очередями боевых импульсных зарядов."
	icon_state = "attachment_pulse"
	overlay_state = "attachment_pulse"
	heat_addition = 150
	power_usage = 50
	projectile_override = /obj/item/projectile/beam/pulse
	burst_to_add = 2
	delay_to_add = 0.2 SECONDS

/obj/item/microfusion_gun_attachment/grip
	name = "grip attachment"
	desc = "Подствольная рукоятка, повышающая точность."
	icon_state = "attachment_grip"
	overlay_state = "attachment_grip"
	slot = "underbarrel"
	spread_adjust = -10
	recoil_adjust = -1

/obj/item/microfusion_gun_attachment/heatsink
	name = "phase emitter heatsink"
	desc = "Подствольный радиатор, значительно увеличивающий скорость охлаждения фазового излучателя."
	icon_state = "attachment_heatsink"
	overlay_state = "attachment_heatsink"
	slot = "underbarrel"
	cooling_bonus = 50

/obj/item/microfusion_gun_attachment/rgb
	name = "phase emitter spectrograph"
	desc = "Регулирует цвет лазерного луча винтовки. Используйте его в руке или через панель обслуживания винтовки."
	icon_state = "attachment_rgb"
	overlay_state = "attachment_rgb"
	var/beam_color = COLOR_MOSTLY_PURE_RED

/obj/item/microfusion_gun_attachment/rgb/attack_self(mob/user)
	select_color(user, src)

/obj/item/microfusion_gun_attachment/rgb/proc/select_color(mob/user, obj/item/held_item)
	var/new_color = input(user, "Select a new beam colour.", "Laser colour", beam_color) as null|color
	if(new_color && !QDELETED(src) && user.is_holding(held_item) && (held_item == src || loc == held_item))
		beam_color = new_color

/obj/item/microfusion_gun_attachment/rail
	name = "gun rail attachment"
	desc = "Планка, позволяющая установить на винтовку фонарик СБ и штык."
	icon_state = "attachment_rail"
	overlay_state = "attachment_rail"
	slot = "rail"

/obj/item/microfusion_gun_attachment/rail/on_install(obj/item/gun/microfusion/gun)
	gun.can_flashlight = TRUE
	gun.can_bayonet = TRUE

/obj/item/microfusion_gun_attachment/rail/on_remove(obj/item/gun/microfusion/gun)
	gun.can_flashlight = initial(gun.can_flashlight)
	gun.can_bayonet = initial(gun.can_bayonet)
	if(gun.gun_light)
		gun.clear_gunlight()
	if(gun.bayonet)
		gun.bayonet.forceMove(gun.drop_location())
		gun.clear_bayonet()

/obj/item/microfusion_gun_attachment/scope
	name = "scope attachment"
	desc = "Оптический прицел для стрельбы на дальние дистанции."
	icon_state = "attachment_scope"
	overlay_state = "attachment_scope"
	slot = "rail"

/obj/item/microfusion_gun_attachment/scope/on_install(obj/item/gun/microfusion/gun)
	gun.zoomable = TRUE
	gun.AddComponent(/datum/component/scope, range_modifier = 1.5, category = "scope_gun")
	gun.azoom = new(gun)
	var/mob/holder = gun.loc
	if(istype(holder) && holder.is_holding(gun))
		gun.azoom.Grant(holder)

/obj/item/microfusion_gun_attachment/scope/on_remove(obj/item/gun/microfusion/gun)
	gun.zoomable = FALSE
	QDEL_NULL(gun.azoom)
	var/datum/component/scope/scope = gun.GetComponent(/datum/component/scope)
	qdel(scope)

/obj/item/microfusion_gun_attachment/camo
	name = "black camo microfusion frame"
	desc = "Модификация корпуса, меняющая цвет MCR-01 на чёрный."
	icon_state = "attachment_black"
	overlay_state = "attachment_black"
	slot = "camo"

/obj/item/microfusion_gun_attachment/camo/honk
	name = "bananium microfusion frame"
	desc = "Модификация корпуса, покрывающая MCR-01 бананиумом."
	icon_state = "attachment_honk_camo"
	overlay_state = "attachment_honk_camo"

/obj/item/microfusion_gun_attachment/camo/syndicate
	name = "blood red camo microfusion frame"
	desc = "Модификация корпуса, меняющая цвет MCR-01 на кроваво-красный."
	icon_state = "attachment_syndi_camo"
	overlay_state = "attachment_syndi_camo"

/obj/item/microfusion_gun_attachment/camo/nanotrasen
	name = "\improper Nanotrasen brand microfusion frame"
	desc = "Модификация корпуса, меняющая цвет MCR-01 на фирменный синий НаноТрейзен."
	icon_state = "attachment_nt_camo"
	overlay_state = "attachment_nt_camo"
