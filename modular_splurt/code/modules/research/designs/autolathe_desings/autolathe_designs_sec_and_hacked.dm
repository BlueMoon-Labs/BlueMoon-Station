/datum/design/rpd
	desc = "Инструмент, который может создавать и разбирать трубы на лету."
	build_type = AUTOLATHE | PROTOLATHE
	var/proto_category = list("Tool Designs")
	departmental_flags =  DEPARTMENTAL_FLAG_ENGINEERING | DEPARTMENTAL_FLAG_SCIENCE // Sci as well because toxins

/datum/design/rpd/New()
	LAZYADD(category, proto_category)
	..()
