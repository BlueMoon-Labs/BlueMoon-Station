//map and direction signs

/obj/structure/sign/map
	name = "station map"
	desc = "Фотография станции в рамке."
	max_integrity = 500

/obj/structure/sign/map/left
	icon_state = "map-left"

/obj/structure/sign/map/right
	icon_state = "map-right"

/obj/structure/sign/directions/science
	name = "science department"
	desc = "Указатель направления к научному отделу."
	icon_state = "direction_sci"

/obj/structure/sign/directions/engineering
	name = "engineering department"
	desc = "Указатель направления, указывающий, в какой стороне находится инженерный отдел."
	icon_state = "direction_eng"

/obj/structure/sign/directions/security
	name = "security department"
	desc = "Указатель направления, указывающий, в какой стороне находится отдел безопасности."
	icon_state = "direction_sec"

/obj/structure/sign/directions/medical
	name = "medical bay"
	desc = "Указатель направления, указывающий, в какой стороне находится медицинский отсек."
	icon_state = "direction_med"

/obj/structure/sign/directions/evac
	name = "escape arm"
	desc = "Указатель направления, указывающий, в каком направлении находится причал спасательного шаттла."
	icon_state = "direction_evac"

/obj/structure/sign/directions/supply
	name = "cargo bay"
	desc = "Указатель направления, указывающий, в каком направлении находится грузовой отсек."
	icon_state = "direction_supply"

/obj/structure/sign/directions/command
	name = "command department"
	desc = "Указатель направления, указывающий, в какой стороне находится командный пункт."
	icon_state = "direction_bridge"

/obj/structure/sign/directions/bar
	name = "bar"
	desc = "Указатель направления, указывающий, в какой стороне находится бар."
	icon_state = "direction_bar"

/obj/structure/sign/directions/cafe
	name = "cafe"
	desc = "Указатель направления, указывающий, в какой стороне находится кафе."
	icon_state = "direction_cafe"

/obj/structure/sign/directions/rooms
	name = "room"
	desc = "Номера комнат помогают другим найти вас!"
	icon_state = "roomnum"

/obj/structure/sign/directions/dorms
	name = "dorm"
	desc = "Номера спален помогают другим найти вас, а вам — найти других."
	icon = 'icons/obj/decals.dmi'
	icon_state = "dormnum"

/obj/structure/sign/directions/cells
	name = "room"
	desc = "Чтобы менее удачливые из нас знали, где им предстоит остановиться."
	icon = 'icons/obj/decals.dmi'
	icon_state = "cellnum"
