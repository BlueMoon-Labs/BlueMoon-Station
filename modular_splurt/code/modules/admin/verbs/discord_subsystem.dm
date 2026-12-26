/client/proc/discordnulls()
	set category = "Debug.3) Fixing"
	set name = "Delete Discord Nulls"
	set desc = "Удалите строки в базе данных, где discord_id имеет значение NULL."
	if(!SSdiscord)
		return
	SSdiscord.delete_nulls()
	message_admins("[key_name(usr)] has attempted to clear NULLs from the discord database")
	log_admin("[key_name(usr)] has attempted to clear NULLs from the discord database")
