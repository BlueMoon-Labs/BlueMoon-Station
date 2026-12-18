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
	// В MH spread=40 был в других единицах; здесь это пиксели разброса — 40 давало россыпь.
	spread = 8
	dual_wield_spread = 16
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

// В оригинале каждый выстрел был очередью из 4 — делаем BURST режимом по умолчанию,
// иначе BlueMoon gun/Initialize оставляет burst_size=1 и стреляет по одной.
/obj/item/gun/ballistic/automatic/smartgun/Initialize(mapload)
	. = ..()
	fire_select_index = 2 // SELECT_BURST_SHOT в списке [SEMI, BURST, AUTO]
	fire_select = SELECT_BURST_SHOT
	burst_size = initial(burst_size)
	if(firemode_action)
		firemode_action.button_icon_state = "fireselect_[fire_select]"
		firemode_action.UpdateButtons()

/obj/item/gun/ballistic/automatic/smartgun/before_firing(atom/target, mob/user)
	fire_sound = pick(firing_sound_list)
	. = ..()

// У automatic-железа update_icon_state лепит "-[max_ammo]"/"-e" суффиксы,
// которых нет в ballistic.dmi — без переопределения спрайт ломается.
/obj/item/gun/ballistic/automatic/smartgun/update_icon_state()
	icon_state = initial(icon_state)
