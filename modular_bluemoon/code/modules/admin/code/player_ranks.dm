/client/proc/manage_player_ranks()
	set category = "Admin.Player Interaction"
	set name = "Manage Player Ranks"
	set desc = "Посмотреть рейтинг и изменить доступ к менторству по ckey."
	if(!check_rights(R_ADMIN) || IsAdminAdvancedProcCall())
		return
	var/player_key = ckey(tgui_input_text(src, "Введите ckey игрока, в том числе офлайн:", "Менторы"))
	if(!player_key || !check_rights_for(src, R_ADMIN) || !SSplayer_ranks.mentor_controller)
		return
	var/datum/player_rank_controller/mentor/controller = SSplayer_ranks.mentor_controller
	var/blocked = !!controller.blocked[player_key]
	var/action = blocked ? "Разрешить" : "Запретить"
	var/message = "Рейтинг: [controller.rating_text(player_key)]. Менторство [blocked ? "запрещено" : "разрешено"]."
	if(tgui_alert(src, message, player_key, list("Отмена", action)) == action)
		controller.set_blocked(src, player_key, !blocked)
