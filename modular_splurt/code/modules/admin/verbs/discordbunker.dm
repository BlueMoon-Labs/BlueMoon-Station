/client/proc/discordbunker()
	set category = "Server"
	set name = "Toggle Discord Bunker"
	if(!SSdbcore.IsConnected())
		to_chat(usr, "<span class='adminnotice'>The Database is not connected/enabled!</span>")
		return

	var/new_dbun = !CONFIG_GET(flag/need_discord_to_join)
	CONFIG_SET(flag/need_discord_to_join, new_dbun)

	log_admin("[key_name(usr)] has toggled the Discord Bunker, it is now [new_dbun ? "on" : "off"]")
	message_admins("[key_name_admin(usr)] has toggled the Discord Bunker, it is now [new_dbun ? "enabled" : "disabled"].")
	SSblackbox.record_feedback("nested tally", "discord_toggle", 1, list("Toggle Discord Bunker", "[new_dbun ? "Enabled" : "Disabled"]"))
	send2adminchat("Discord Bunker", "[key_name(usr)] has toggled the Discord Bunker, it is now [new_dbun ? "enabled" : "disabled"].")

/client/proc/adddiscordbypass(ckeytobypass = null) // Обход проверки Discord для указанного игрока.
	set category = "Special Verbs"
	set name = "Add Discord Bypass"
	set desc = "Allows a given ckey to connect through the discord bunker for the round even if they haven't verified yet."
	if(!check_rights(0))
		return
	var/datum/admins/action_holder = holder
	if(isnull(ckeytobypass))
		ckeytobypass = tgui_input_text(src, "Укажите ckey для обхода проверки Discord.", "Разрешение обхода проверки Discord", trim_input = FALSE)
	if(!length(ckeytobypass) || !action_holder?.can_continue_admin_action(src, 0))
		return
	if(!SSdbcore.IsConnected())
		to_chat(usr, "<span class='adminnotice'>The Database is not connected!</span>")
		return
	if(!SSdiscord)
		to_chat(usr, "<span class='adminnotice'>The discord subsystem hasn't initialized yet!</span>")
		return
	if(!CONFIG_GET(flag/need_discord_to_join))
		to_chat(usr, "<span class='adminnotice'>The Discord Bunker is deactivated!</span>")
		return

	GLOB.discord_passthrough |= ckey(ckeytobypass)
	GLOB.discord_passthrough[ckey(ckeytobypass)] = world.realtime
	log_admin("[key_name(usr)] has added [ckeytobypass] to the current round's discord bypass list.")
	message_admins("[key_name_admin(usr)] has added [ckeytobypass] to the current round's discord bypass list.")
	send2adminchat("Discord Bunker", "[key_name(usr)] has added [ckeytobypass] to the current round's discord bypass list.")

/client/proc/revokediscordbypass(ckeytobypass = null) // Отзыв разрешения обходить проверку Discord.
	set category = "Special Verbs"
	set name = "Revoke Discord Bypass"
	set desc = "Revoke's a ckey's permission to bypass the discord bunker for a given round."
	if(!check_rights(0))
		return
	var/datum/admins/action_holder = holder
	if(isnull(ckeytobypass))
		ckeytobypass = tgui_input_text(src, "Укажите ckey, которому нужно запретить обход проверки Discord.", "Отзыв обхода проверки Discord", trim_input = FALSE)
	if(!length(ckeytobypass) || !action_holder?.can_continue_admin_action(src, 0))
		return
	if(!SSdbcore.IsConnected())
		to_chat(usr, "<span class='adminnotice'>The Database is not connected!</span>")
		return
	if(!SSdiscord)
		to_chat(usr, "<span class='adminnotice'>The discord subsystem hasn't initialized yet!</span>")
		return
	if(!CONFIG_GET(flag/need_discord_to_join))
		to_chat(usr, "<span class='adminnotice'>The Discord Bunker is deactivated!</span>")
		return

	GLOB.discord_passthrough -= ckey(ckeytobypass)
	log_admin("[key_name(usr)] has removed [ckeytobypass] from the current round's discord bypass list.")
	message_admins("[key_name_admin(usr)] has removed [ckeytobypass] from the current round's discord bypass list.")
	send2adminchat("Discord Bunker", "[key_name(usr)] has removed [ckeytobypass] from the current round's discord bypass list.")
