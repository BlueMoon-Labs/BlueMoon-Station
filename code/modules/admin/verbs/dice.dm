/client/proc/roll_dices()
	set category = "Admin.Fun"
	set name = "Roll Dice"
	if(!check_rights(R_FUN))
		return

	var/sum = tgui_input_number(usr, "Сколько раз бросить кости?")
	if(isnull(sum))
		return
	var/side = tgui_input_number(usr, "Укажите количество граней.")
	if(isnull(side))
		return
	if(!side)
		side = 6
	if(!sum)
		sum = 2

	var/dice = num2text(sum) + "d" + num2text(side)

	if(tgui_alert(usr, "Сообщить всем о броске костей?", null, list("Yes", "No")) == "Yes")
		to_chat(world, "<h2 style=\"color:#A50400\">The dice have been rolled by Gods!</h2>")

	var/result = roll(dice)

	if(tgui_alert(usr, "Сообщить всем результат?", null, list("Yes", "No")) == "Yes")
		to_chat(world, "<h2 style=\"color:#A50400\">Gods rolled [dice], result is [result]</h2>")

	message_admins("[key_name_admin(src)] rolled dice [dice], result is [result]")
	log_admin("[key_name_admin(src)] rolled dice [dice], result is [result]")
