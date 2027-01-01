/obj/item/projectile/bullet/reusable/arrow
	name = "wooden arrow"
	desc = "Вжух!"
	damage = 15
	armour_penetration = BULLET_BR0   // BLUEMOON ADD: дерево = BR0
	icon_state = "arrow"
	ammo_type = /obj/item/ammo_casing/caseless/arrow/wood

/obj/item/projectile/bullet/reusable/arrow/ash
	name = "ashen arrow"
	desc = "Стрела, закалённая огнём."
	damage = 25
	armour_penetration = BULLET_BR0   // BLUEMOON ADD
	ammo_type = /obj/item/ammo_casing/caseless/arrow/ash

/obj/item/projectile/bullet/reusable/arrow/bone //AP for ashwalkers
	name = "bone arrow"
	desc = "Стрела из кости и сухожилий."
	damage = 35
	armour_penetration = BULLET_BR7
	ammo_type = /obj/item/ammo_casing/caseless/arrow/bone

/obj/item/projectile/bullet/reusable/arrow/bronze //Just some AP shots
	name = "bronze arrow"
	desc = "Стрела с бронзовым наконечником."
	armour_penetration = BULLET_BR7
	ammo_type = /obj/item/ammo_casing/caseless/arrow/bronze
