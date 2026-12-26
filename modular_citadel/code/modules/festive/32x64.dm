//Festive Light Poles

/obj/structure/streetdecor/lamp
	name = "lamp pole"
	desc = "Металлический столб с фонарем. Очень эффективен для освещения холодных улиц в ветреную ночь."
	layer = 4
	density = TRUE
	anchored = TRUE
	light_power = 1.4
	light_range = 15
	light_color = "#ffffdd"
	light_flags = LIGHT_NO_RANGE_CAP // статичный уличный фонарь: дальность выше базового капа
	icon = 'modular_citadel/code/modules/festive/32x64icons.dmi'
	icon_state = "lamp_post"
	max_integrity = 9999999

/obj/structure/streetdecor/lampfestive
	name = "festive lamp pole"
	desc = "Металлический столб с фонариком и рождественскими украшениями. Очень эффективен для поднятия настроения людей."
	layer = 4
	density = TRUE
	anchored = TRUE
	light_power = 1.6
	light_range = 15
	light_color = "#ffffdd"
	light_flags = LIGHT_NO_RANGE_CAP // статичный уличный фонарь: дальность выше базового капа
	icon = 'modular_citadel/code/modules/festive/32x64icons.dmi'
	icon_state = "lamp_post_festive"
	max_integrity = 9999999

/obj/structure/streetdecor/wreathpole
	name = "wreath pole"
	desc = "Металлический шест с причудливым венком."
	layer = 4
	density = TRUE
	anchored = TRUE

	icon = 'modular_citadel/code/modules/festive/32x64icons.dmi'
	icon_state = "wreath_post"

/obj/structure/streetdecor/welcomesign
	name = "Welcome sign"
	desc = "Тартановая вывеска, приветствующая вас в Новой Эдине."
	layer = 4
	density = TRUE
	anchored = TRUE

	icon = 'modular_citadel/code/modules/festive/city_sign.dmi'
	icon_state = "sign"

/obj/structure/streetdecor/bigtree
	name = "Big festive tree"
	desc = "Большое дерево. Черт возьми. Большое праздничное настроение!"
	layer = 4
	density = TRUE
	anchored = TRUE
	light_power = 2
	light_range = 30
	light_color = "#ffeeab"
	light_flags = LIGHT_NO_RANGE_CAP // статичная праздничная ёлка: большой радиус выше базового капа
	icon = 'modular_citadel/code/modules/festive/bigtree.dmi'
	icon_state = "bigtree"
	max_integrity = 9999999
