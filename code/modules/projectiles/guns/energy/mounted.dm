/obj/item/gun/energy/e_gun/advtaser/mounted
	name = "mounted taser"
	desc = "Установленное на руке двухрежимное оружие, стреляющее электродами и дизейблерными выстрелами."
	icon = 'icons/obj/items_cyborg.dmi'
	icon_state = "taser"
	item_state = "armcannonstun4"
	force = 5
	selfcharge = EGUN_SELFCHARGE
	can_flashlight = 0
	trigger_guard = TRIGGER_GUARD_ALLOW_ALL // Has no trigger at all, uses neural signals instead

/obj/item/gun/energy/laser/mounted
	name = "mounted laser"
	desc = "Установленная на руке пушка, стреляющая смертоносными лазерами."
	icon = 'icons/obj/items_cyborg.dmi'
	icon_state = "laser_cyborg"
	item_state = "armcannonlase"
	force = 5
	selfcharge = EGUN_SELFCHARGE
	trigger_guard = TRIGGER_GUARD_ALLOW_ALL
