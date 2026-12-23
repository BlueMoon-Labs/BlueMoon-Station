/client/proc/panicbunker()
	set category = "Server"
	set name = "Toggle Panic Bunker"
	if (!CONFIG_GET(flag/sql_enabled))
		to_chat(usr, "<span class='adminnotice'>The Database is not enabled!</span>")
		return

	var/new_pb = !CONFIG_GET(flag/panic_bunker)
	CONFIG_SET(flag/panic_bunker, new_pb)

	log_admin("[key_name(usr)] has toggled the Panic Bunker, it is now [new_pb ? "on" : "off"]")
	message_admins("[key_name_admin(usr)] has toggled the Panic Bunker, it is now [new_pb ? "enabled" : "disabled"].")
	if (new_pb && !SSdbcore.Connect())
		message_admins("The Database is not connected! Panic bunker will not work until the connection is reestablished.")
	SSblackbox.record_feedback("nested tally", "admin_toggle", 1, list("Toggle Panic Bunker", "[new_pb ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
	send2adminchat("Panic Bunker", "[key_name(usr)] has toggled the Panic Bunker, it is now [new_pb ? "enabled" : "disabled"].")

/client/proc/addbunkerbypass(ckeytobypass = null)
	set category = "Special Verbs"
	set name = "Add PB Bypass"
	set desc = "Разрешает указанному ckey подключаться в обход панического бункера в этом раунде."
	if(!check_rights(0))
		return
	var/datum/admins/action_holder = holder
	if(isnull(ckeytobypass))
		ckeytobypass = tgui_input_text(src, "Укажите ckey для обхода паник-бункера.", "Разрешение обхода паник-бункера", trim_input = FALSE)
	if(!length(ckeytobypass) || !action_holder?.can_continue_admin_action(src, 0))
		return
	if(!CONFIG_GET(flag/sql_enabled))
		to_chat(usr, "<span class='adminnotice'>The Database is not enabled!</span>")
		return

	GLOB.bunker_passthrough |= ckey(ckeytobypass)
	GLOB.bunker_passthrough[ckey(ckeytobypass)] = world.realtime
	SSpersistence.SavePanicBunker() //we can do this every time, it's okay
	log_admin("[key_name(usr)] has added [ckeytobypass] to the current round's bunker bypass list.")
	message_admins("[key_name_admin(usr)] has added [ckeytobypass] to the current round's bunker bypass list.")
	send2adminchat("Panic Bunker", "[key_name(usr)] has added [ckeytobypass] to the current round's bunker bypass list.")

/client/proc/revokebunkerbypass(ckeytobypass = null)
	set category = "Special Verbs"
	set name = "Revoke PB Bypass"
	set desc = "Отзывает разрешение указанного ckey на обход панического бункера в этом раунде."
	if(!check_rights(0))
		return
	var/datum/admins/action_holder = holder
	if(isnull(ckeytobypass))
		ckeytobypass = tgui_input_text(src, "Укажите ckey, которому нужно запретить обход паник-бункера.", "Отзыв обхода паник-бункера", trim_input = FALSE)
	if(!length(ckeytobypass) || !action_holder?.can_continue_admin_action(src, 0))
		return
	if(!CONFIG_GET(flag/sql_enabled))
		to_chat(usr, "<span class='adminnotice'>The Database is not enabled!</span>")
		return

	GLOB.bunker_passthrough -= ckey(ckeytobypass)
	SSpersistence.SavePanicBunker()
	log_admin("[key_name(usr)] has removed [ckeytobypass] from the current round's bunker bypass list.")
	message_admins("[key_name_admin(usr)] has removed [ckeytobypass] from the current round's bunker bypass list.")
	send2adminchat("Panic Bunker", "[key_name(usr)] has removed [ckeytobypass] from the current round's bunker bypass list.")
