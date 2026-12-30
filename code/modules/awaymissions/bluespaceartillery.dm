

/obj/machinery/artillerycontrol
	var/reload = 60
	var/reload_cooldown = 60
	var/explosiondev = 3
	var/explosionmed = 6
	var/explosionlight = 12
	name = "bluespace artillery control"
	icon_state = "control_boxp1"
	icon = 'icons/obj/machines/particle_accelerator.dmi'
	density = TRUE

/obj/machinery/artillerycontrol/process()
	if(reload < reload_cooldown)
		reload++

/obj/structure/artilleryplaceholder
	name = "artillery"
	icon = 'icons/obj/machines/artillery.dmi'
	anchored = TRUE
	density = TRUE

/obj/structure/artilleryplaceholder/decorative
	density = FALSE

/obj/machinery/artillerycontrol/ui_interact(mob/user, datum/tgui/ui)
	open_simple_menu(user, ui, "Блюспейс-артиллерия")

/obj/machinery/artillerycontrol/ui_data(mob/user)
	return list("sections" = list(tgui_menu_section("Управление огнём", list(
		tgui_menu_row("Заряд", "[reload] / [reload_cooldown]", list(tgui_menu_button("Открыть огонь", "fire", disabled = reload < reload_cooldown)))
	), "Применение одобрено флотским командованием Nanotrasen. Огонь по своим — основание для расторжения контракта и прекращения жизни.")))

/obj/machinery/artillerycontrol/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	if(action != "fire" || !can_interact(usr) || reload < reload_cooldown)
		return
	var/A
	A = tgui_input_list(usr, "Выберите область обстрела.", "Открыть огонь", GLOB.teleportlocs, A)
	if(isnull(A) || QDELETED(src) || !can_interact(usr) || !usr.canUseTopic(src))
		return
	var/area/thearea = GLOB.teleportlocs[A]
	if(QDELETED(thearea))
		return
	if(usr.stat || usr.restrained())
		return
	if(reload < reload_cooldown)
		return
	if(usr.contents.Find(src) || (in_range(src, usr) && isturf(loc)) || hasSiliconAccessInArea(usr))
		priority_announce("Обнаружена стрельба Артиллерийской Блюспейс-Установки. Приготовиться к удару.")
		message_admins("[ADMIN_LOOKUPFLW(usr)] has launched an artillery strike.")
		var/list/L = list()
		for(var/turf/T in get_area_turfs(thearea.type))
			L+=T
		if(!length(L))
			return
		var/loc = pick(L)
		explosion(loc,explosiondev,explosionmed,explosionlight)
		reload = 0
		return TRUE
