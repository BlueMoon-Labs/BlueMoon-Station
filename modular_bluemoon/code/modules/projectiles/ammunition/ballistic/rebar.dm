/obj/item/ammo_casing/rebar
	name = "sharpened iron rod"
	desc = "Заостренный железный стержень. Это остро!"
	caliber = "rebar"
	icon = 'modular_bluemoon/icons/obj/guns/crossbowbolts.dmi'
	icon_state = "Sharpenedironrod"
	projectile_type = /obj/item/projectile/bullet/rebar
	heavy_metal = FALSE
	custom_materials = list(/datum/material/iron = 1000)

/obj/item/ammo_casing/rebar/update_icon_state()
	icon_state = initial(icon_state)

/obj/item/ammo_casing/rebar/syndie
	name = "jagged iron rod"
	desc = "Железный стержень с вырезанными на нем насечками. Вы действительно не хотите, чтобы это застряло в вас."
	icon_state = "Jagged iron rod"
	projectile_type = /obj/item/projectile/bullet/rebar/syndie

/obj/item/ammo_casing/rebar/zaukerite
	name = "zaukerite sliver"
	desc = "Осколок кристалла заукерита. Из-за неровных, зазубренных краев удаление застрявшей пластинки заукерита должно производиться только обученными хирургами."
	icon_state = "Zaukerite sliver"
	projectile_type = /obj/item/projectile/bullet/rebar/zaukerite

/obj/item/ammo_casing/rebar/hydrogen
	name = "metallic hydrogen bolt"
	desc = "Сверхострый стержень из чистого металлического водорода. Броня для него словно не существует."
	icon_state = "Metallic hydrogen bolt"
	projectile_type = /obj/item/projectile/bullet/rebar/hydrogen

/obj/item/ammo_casing/rebar/healium
	name = "healium crystal bolt"
	desc = "Кому вообще нужен шприц-пистолет?"
	icon_state = "Healium crystal bolt"
	projectile_type = /obj/item/projectile/bullet/rebar/healium
	custom_materials = null

/obj/item/ammo_casing/rebar/n2o
	name = "N2O crystal bolt"
	desc = "Стержень с наконечником кристаллизованной закиси азота. Один хороший удар, и они увидят звезды."
	icon_state = "N2O crystal bolt"
	projectile_type = /obj/item/projectile/bullet/rebar/n2o
	custom_materials = null

/obj/item/ammo_casing/rebar/hypernoblium
	name = "hypernoblium crystal bolt"
	desc = "Жезл, сплавленный с кристаллом гиперноблиума. При ударе впрыскивает защитный газ."
	icon_state = "Hypernoblium crystal bolt"
	projectile_type = /obj/item/projectile/bullet/rebar/hypernoblium
	custom_materials = null

/obj/item/ammo_casing/rebar/nitrium
	name = "nitrium crystal bolt"
	desc = "Болт с наконечником из кристалла Nitrium. При попадании вводит стимулятор, но также наносит колотую рану и может застрять в теле, причиняя боль."
	icon_state = "Nitrium crystal bolt"
	projectile_type = /obj/item/projectile/bullet/rebar/nitrium
	custom_materials = null

/obj/item/ammo_casing/rebar/proto_nitrate
	name = "proto nitrate crystal bolt"
	desc = "Стержень, пронизанный кристаллами протонитрата. Высокая радиоактивность при ударе."
	icon_state = "Proto nitrate crystal bolt"
	projectile_type = /obj/item/projectile/bullet/rebar/proto_nitrate
	custom_materials = null

/obj/item/ammo_casing/rebar/supermatter
	name = "supermatter bolt"
	desc = "Подождите, как лук способен стрелять из этого, не запылившись?"
	icon_state = "Supermatter bolt"
	projectile_type = /obj/item/projectile/bullet/rebar/supermatter

/obj/item/ammo_casing/rebar/paperball
	name = "paper ball"
	desc = "Дуинк!"
	icon_state = "paperball"
	projectile_type = /obj/item/projectile/bullet/paperball
	custom_materials = list(/datum/material/paper = 250)
