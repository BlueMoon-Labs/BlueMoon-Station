/obj/item/ammo_casing/caseless/magnetic
	desc = "Большая ферромагнитная пуля, предназначенная для запуска из совместимого оружия."
	caliber = "mag"
	icon_state = "mag-casing-live"
	click_cooldown_override = 2.5
	delay = 3
	var/energy_cost = 200

/obj/item/ammo_casing/caseless/magnetic
	projectile_type = /obj/item/projectile/bullet/magnetic

/obj/item/ammo_casing/caseless/magnetic/disabler
	desc = "Большая специализированная ферромагнитная пуля с менее чем смертоносной полезной нагрузкой."
	projectile_type = /obj/item/projectile/bullet/magnetic/disabler

/obj/item/ammo_casing/caseless/magnetic/weak
	desc = "Ферромагнитная пуля, предназначенная для запуска из совместимого оружия."
	projectile_type = /obj/item/projectile/bullet/magnetic/weak
	energy_cost = 125

/obj/item/ammo_casing/caseless/magnetic/weak/disabler
	desc = "Специализированная ферромагнитная пуля с менее чем смертоносной полезной нагрузкой."
	projectile_type = /obj/item/projectile/bullet/magnetic/weak/disabler
	energy_cost = 125

/obj/item/ammo_casing/caseless/magnetic/hyper
	desc = "Большой блок специального ферромагнитного материала, предназначенный для стрельбы из экспериментальной винтовки Hyper-Burst."
	caliber = "hypermag"
	icon_state = "hyper-casing-live"
	projectile_type = /obj/item/projectile/bullet/magnetic/hyper
	pellets = 8
	variance = 30
	energy_cost = 1500

/obj/item/ammo_casing/caseless/magnetic/hyper/inferno
	projectile_type = /obj/item/projectile/bullet/incendiary/mag_inferno
	pellets = 1
	variance = 0

