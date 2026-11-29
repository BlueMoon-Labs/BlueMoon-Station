// Abielle Smart-SMG — порт из MyHornyHell (nukeop uplink "Surplus Smart-SMG").
// Без интеграции в станцию/антogonists: просто оружие + боеприпас + магазин.
// Иконки: modular_bluemoon/icons/obj/guns/ballistic.dmi (стейты smartgun*).
// Звуки: modular_bluemoon/sound/items/weapons/gun/smartgun/.

/obj/item/gun/ballistic/automatic/smartgun
	name = "\improper Abielle Smart-SMG"
	desc = "Старый эксперимент в области «умного» оружия: пули сами наводятся на цель, на которую был направлен ствол в момент выстрела. \
		Система наведения работала отлично, вот только у ствола практически нет нарезов — отсюда безумный разброс."
	icon = 'modular_bluemoon/icons/obj/guns/ballistic.dmi'
	icon_state = "smartgun"
	item_state = "smartgun"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/guns_righthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/smartgun
	burst_size = 4
	burst_shot_delay = 1
	spread = 40
	dual_wield_spread = 20
	can_suppress = FALSE
	casing_ejector = FALSE // патрон безгильзовый, гильзы не отлетают
	tactical_reload = FALSE
	automatic_burst_overlay = FALSE
	fire_sound = 'modular_bluemoon/sound/items/weapons/gun/smartgun/smartgun_shoot_1.ogg'
	/// Список возможных звуков выстрела (выбирается случайно на каждый выстрел)
	var/list/firing_sound_list = list(
		'modular_bluemoon/sound/items/weapons/gun/smartgun/smartgun_shoot_1.ogg',
		'modular_bluemoon/sound/items/weapons/gun/smartgun/smartgun_shoot_2.ogg',
		'modular_bluemoon/sound/items/weapons/gun/smartgun/smartgun_shoot_3.ogg',
	)

/obj/item/gun/ballistic/automatic/smartgun/before_firing(atom/target, mob/user)
	fire_sound = pick(firing_sound_list)
	. = ..()
