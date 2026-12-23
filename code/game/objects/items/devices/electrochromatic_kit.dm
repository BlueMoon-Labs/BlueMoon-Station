/obj/item/electronics/electrochromatic_kit
	name = "electrochromatic kit"
	desc = "Устанавливает электрохроматическую интеллектуальную тонировку на незакрепленные окна, внутренние оконные двери или шлюзы со стеклянными панелями. Используйте его в руке, чтобы установить его идентификатор в соответствии с каналом электрохроматической кнопки."
	/// Electrochromatic ID
	var/id

/obj/item/electronics/electrochromatic_kit/attack_self(mob/user)
	. = ..()
	if(.)
		return
	var/new_id = tgui_input_text(user, "Задайте электрохроматический идентификатор набора.", "Идентификатор", id, trim_input = FALSE)
	if(isnull(new_id))
		return
	id = new_id
