/obj/machinery/computer/shuttle/labor
	name = "labor shuttle console"
	desc = "Используется для вызова и отправки шаттла трудового лагеря."
	circuit = /obj/item/circuitboard/computer/labor_shuttle
	shuttleId = "laborcamp"
	possible_destinations = "laborcamp_home;laborcamp_away"
	req_access = list(ACCESS_BRIG)

/obj/machinery/computer/shuttle/labor/one_way
	name = "prisoner shuttle console"
	desc = "Консоль шаттла с односторонним движением, используемая для вызова шаттла в трудовой лагерь."
	possible_destinations = "laborcamp_away"
	circuit = /obj/item/circuitboard/computer/labor_shuttle/one_way
	req_access = list( )

/obj/machinery/computer/shuttle/labor/one_way/ui_act(action, params)
	if(!allowed(usr))
		to_chat(usr, "<span class='danger'>Доступ запрещён.</span>")
		return

	switch(action)
		if("move")
			var/obj/docking_port/mobile/M = SSshuttle.getShuttle("laborcamp")
			if(!M)
				to_chat(usr, "<span class='warning'>Cannot locate shuttle!</span>")
				return
			var/obj/docking_port/stationary/S = M.get_docked()
			if(S?.name == "laborcamp_away")
				to_chat(usr, "<span class='warning'>Shuttle is already at the outpost!</span>")
				return
	return ..()
