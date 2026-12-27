GLOBAL_VAR_INIT(midround_recorded, FALSE)

/datum/controller/subsystem/ticker/proc/midround_record_check()
	if(GLOB.midround_recorded)
		return
	SSpersistence.RecordMaps()
	SSpersistence.CollectRoundtype(FALSE)
	GLOB.midround_recorded = TRUE
	message_admins("Мидраундовая запись режима и карты произведена.")
