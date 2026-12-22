//Exile implants will allow you to use the station gate, but not return home.
//This will allow security to exile badguys/for badguys to exile their kill targets

/obj/item/implant/exile
	name = "exile implant"
	desc = "Не позволяет вам вернуться с выездных миссий."
	activated = 0

/obj/item/implant/exile/get_data()
	var/dat = {"<b>Implant Specifications:</b><BR>
				<b>Name:</b> Nanotrasen Employee Exile Implant<BR>
				<b>Implant Details:</b> The onboard gateway system has been modified to reject entry by individuals containing this implant<BR>"}
	return dat

/obj/item/implanter/exile
	name = "Implanter (exile)"
	imp_type = /obj/item/implant/exile

/obj/item/implantcase/exile
	name = "implant case - 'Exile'"
	desc = "Стеклянный ящик с изгнанным имплантатом."
	imp_type = /obj/item/implant/exile
