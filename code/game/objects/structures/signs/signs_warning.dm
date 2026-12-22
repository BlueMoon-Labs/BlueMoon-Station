/obj/structure/sign/warning
	name = "\improper WARNING"
	desc = "Предупреждающий знак."
	icon_state = "securearea"

/obj/structure/sign/warning/securearea
	name = "\improper SECURE AREA"
	desc = "Предупреждающий знак с надписью «БЕЗОПАСНАЯ ЗОНА»."
	is_editable = TRUE
	sign_change_name = "Secure Area"

/obj/structure/sign/warning/docking
	name = "\improper KEEP CLEAR: DOCKING AREA"
	desc = "Предупреждающий знак с надписью «ДЕРЖИТЕСЬ В стороне от зоны швартовки»."

/obj/structure/sign/warning/biohazard
	name = "\improper BIOHAZARD"
	desc = "Предупреждающий знак с надписью «БИОЛОГИЧЕСКАЯ ОПАСНОСТЬ»."
	icon_state = "bio"
	is_editable = TRUE
	sign_change_name = "Biohazard"

/obj/structure/sign/warning/electricshock
	name = "\improper HIGH VOLTAGE"
	desc = "Предупреждающий знак с надписью «ВЫСОКОЕ НАПРЯЖЕНИЕ»."
	icon_state = "shock"
	is_editable = TRUE
	sign_change_name = "High Voltage"

/obj/structure/sign/warning/vacuum
	name = "\improper HARD VACUUM AHEAD"
	desc = "Предупреждающий знак с надписью «ЖЕСТКИЙ ВАКУУМ ВПЕРЕДИ»."
	icon_state = "space"
	is_editable = TRUE
	sign_change_name = "Hard Vacuum Ahead"

/obj/structure/sign/warning/vacuum/external
	name = "\improper EXTERNAL AIRLOCK"
	desc = "Предупреждающий знак с надписью «ВНЕШНИЙ шлюз»."
	layer = MOB_LAYER
	is_editable = FALSE //имя досталось бы от родителя и затёрло бы его запись в реестре

/obj/structure/sign/warning/deathsposal
	name = "\improper DISPOSAL: LEADS TO SPACE"
	desc = "Предупреждающий знак с надписью «УТИЛИЗАЦИЯ: ВЕДЕТ В КОСМОС»."
	icon_state = "deathsposal"
	is_editable = TRUE
	sign_change_name = "Disposal: Leads To Space"

/obj/structure/sign/warning/pods
	name = "\improper ESCAPE PODS"
	desc = "Предупреждающий знак с надписью «Спасательные капсулы»."
	icon_state = "pods"

/obj/structure/sign/warning/fire
	name = "\improper DANGER: FIRE"
	desc = "Предупреждающий знак с надписью «ОПАСНО: ПОЖАР»."
	icon_state = "fire"
	is_editable = TRUE
	sign_change_name = "Danger: Fire"

/obj/structure/sign/warning/nosmoking
	name = "\improper NO SMOKING"
	desc = "Предупреждающий знак с надписью «КУРИТЬ ЗАПРЕЩЕНО»."
	icon_state = "nosmoking2"

/obj/structure/sign/warning/nosmoking/circle
	icon_state = "nosmoking"
	is_editable = TRUE
	sign_change_name = "No Smoking"

/obj/structure/sign/warning/radiation
	name = "\improper HAZARDOUS RADIATION"
	desc = "Предупреждающий знак, предупреждающий пользователя о потенциальной радиационной опасности."
	icon_state = "radiation"
	is_editable = TRUE
	sign_change_name = "Radiation"

/obj/structure/sign/warning/radiation/rad_area
	name = "\improper RADIOACTIVE AREA"
	desc = "Предупреждающий знак с надписью «РАДИОАКТИВНАЯ ЗОНА»."
	is_editable = FALSE //имя досталось бы от родителя и затёрло бы его запись в реестре

/obj/structure/sign/warning/xeno_mining
	name = "\improper DANGEROUS ALIEN LIFE"
	desc = "Знак, предупреждающий потенциальных путешественников о враждебной инопланетной жизни поблизости."
	icon = 'icons/obj/mining.dmi'
	icon_state = "xeno_warning"

/obj/structure/sign/warning/enginesafety
	name = "\improper ENGINEERING SAFETY"
	desc = "Табличка с подробным описанием различных протоколов безопасности при работе на месте для обеспечения безопасной смены."
	icon_state = "safety"

/obj/structure/sign/warning/explosives
	name = "\improper HIGH EXPLOSIVES sign"
	desc = "Предупреждающий знак с надписью «ВЗРЫВЧАТЫЕ ВЕЩЕСТВА»."
	icon_state = "explosives"
