/obj/item/card/id/syndicate/slaver
	name = "\improper Slaver Trader ID"
	desc = "Дешевое удостоверение личности, используемое работорговцами."
	access = list(ACCESS_MAINT_TUNNELS, ACCESS_EXTERNAL_AIRLOCKS, ACCESS_SLAVER)
	anyone = TRUE

/obj/item/card/id/syndicate/slaver/leader
	name = "\improper Slaver Master ID"
	desc = "Дешевое удостоверение личности, используемое работорговцами. Кажется, этот парень заправляет всем."

/obj/item/card/id/away/hotel/splurt
	name = "Staff ID"
	assignment = "Hotel Staff"
	icon_state = "hotel"
	desc = "Идентификатор персонала, используемый для доступа к дверям отеля."
	access = list(ACCESS_AWAY_GENERAL, ACCESS_AWAY_MAINT, ACCESS_AWAY_ENGINE)

/obj/item/card/id/away/hotel/splurt/security
	name = "Officer ID"
	assignment = "Hotel Security"
	access = list(ACCESS_AWAY_GENERAL, ACCESS_AWAY_MAINT, ACCESS_AWAY_SEC, ACCESS_AWAY_ENGINE)

/obj/item/card/id/away/hotel/splurt/manager
	name = "Manager ID"
	assignment = "Hotel Manager"
	access = list(ACCESS_AWAY_GENERAL, ACCESS_AWAY_MAINT, ACCESS_AWAY_ENGINE, ACCESS_AWAY_SEC, ACCESS_AWAY_GENERIC1)

/obj/item/card/id/away/hotel/splurt/tourist
	name = "Tourist ID"
	assignment = "Hotel Tourist"
	desc = "Удостоверение туриста в отеле, которым пользуются богатые люди."
	access = list(ACCESS_AWAY_GENERAL)
