// Events are sent to the program by the computer.
// Always include a parent call when overriding an event.

// Called when the ID card is removed from computer. ID is removed BEFORE this proc.
/datum/computer_file/program/proc/event_idremoved(is_background, obj/item/card/id/id_card, device_type)
	return

// Called when the ID card is insert to computer. ID is insert BEFORE this proc.
/datum/computer_file/program/proc/event_idinsert(is_background, obj/item/card/id/id_card, device_type)
	return

// Called when a paper is inserted into a document scanner module. Paper is inserted BEFORE this proc.
/datum/computer_file/program/proc/event_paperinsert(is_background, obj/item/paper/paper, device_type)
	return

// Called when a paper is removed from a document scanner module. Paper is removed BEFORE this proc.
/datum/computer_file/program/proc/event_paperremoved(is_background, obj/item/paper/paper, device_type)
	return

// Called when the computer fails due to power loss. Override when program wants to specifically react to power loss.
/datum/computer_file/program/proc/event_powerfailure(background)
	kill_program(forced = TRUE)

// Called when the network connectivity fails. Computer does necessary checks and only calls this when requires_ntnet_feature and similar variables are not met.
/datum/computer_file/program/proc/event_networkfailure(background)
	kill_program(forced = TRUE)
	if(background)
		computer.visible_message(span_danger("\The [computer]'s screen displays a \"Process [filename].[filetype] (PID [rand(100,999)]) terminated - Network Error\" error"))
	else
		computer.visible_message(span_danger("\The [computer]'s screen briefly freezes and then shows \"NETWORK ERROR - NTNet connection lost. Please retry. If problem persists contact your system administrator.\" error."))
