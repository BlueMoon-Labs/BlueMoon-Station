//departmental signs

/obj/structure/sign/departments/examroom
	name = "\improper EXAM ROOM"
	desc = "Указательный знак с надписью «ЭКЗАМЕННЫЙ КОМНАТ»."
	icon_state = "examroom"

/obj/structure/sign/departments/science			//These 3 have multiple types, just var-edit the icon_state to whatever one you want on the map
	name = "\improper SCIENCE"
	desc = "Знак, обозначающий территорию, где проводятся исследования и наука."
	icon_state = "science1"
	is_editable = TRUE
	sign_change_name = "Science"

/obj/structure/sign/departments/chemistry
	name = "\improper CHEMISTRY"
	desc = "Знак, обозначающий зону, где находится химическое оборудование."
	icon_state = "chemistry1"
	is_editable = TRUE
	sign_change_name = "Chemistry"

/obj/structure/sign/departments/botany
	name = "\improper HYDROPONICS"
	desc = "Знак, обозначающий территорию как место выращивания растений."
	icon_state = "hydro1"
	is_editable = TRUE
	sign_change_name = "Hydroponics"

/obj/structure/sign/departments/xenobio
	name = "\improper XENOBIOLOGY"
	desc = "Знак, обозначающий территорию как место исследования ксенобиологических объектов."
	icon_state = "xenobio"
	is_editable = TRUE
	sign_change_name = "Xenobiology"

/obj/structure/sign/departments/evac
	name = "\improper EVACUATION"
	desc = "Знак, обозначающий зону, где проводятся процедуры эвакуации."
	icon_state = "evac"

/obj/structure/sign/departments/custodian
	name = "\improper CUSTODIAN"
	desc = "Знак, обозначающий место, где работает сторож."
	icon_state = "custodian"

/obj/structure/sign/departments/engineering
	name = "\improper ENGINEERING"
	desc = "Знак, обозначающий участок, где работают инженеры."
	icon_state = "engine"

/obj/structure/sign/departments/cargo
	name = "\improper CARGO"
	desc = "Знак, обозначающий место стоянки грузовых судов."
	icon_state = "cargo"

/obj/structure/sign/departments/security
	name = "\improper SECURITY"
	desc = "Знак, обозначающий территорию, где закон есть закон."
	icon_state = "security"

/obj/structure/sign/departments/holy
	name = "\improper HOLY"
	desc = "Знак, обозначающий религиозную зону."
	icon_state = "holy"

/obj/structure/sign/departments/restroom
	name = "\improper RESTROOM"
	desc = "Табличка с надписью туалет."
	icon_state = "restroom"

/obj/structure/sign/departments/showers
	name ="\improper SHOWER"
	desc = "Табличка с надписью душ."
	icon_state = "showerroom"

/obj/structure/sign/departments/medbay
	name = "\improper MEDBAY"
	desc = "Межгалактический символ медицинских учреждений. Вероятно, вам здесь помогут."
	icon_state = "bluecross"

/obj/structure/sign/departments/medbay/alt
	icon_state = "bluecross2"
	is_editable = TRUE
	sign_change_name = "Medbay"
