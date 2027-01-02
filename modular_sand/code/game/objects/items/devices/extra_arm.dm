/obj/item/extra_arm
	name = "extra arm installer"
	desc = "Distantly related to the technology of the Man-Machine Interface, this state-of-the-art syndicate device adapts your nervous and circulatory system to the presence of an extra limb. Supports up to four arms in total."
	icon = 'modular_sand/icons/obj/device.dmi'
	icon_state = "extra_arm"

/obj/item/extra_arm/attack_self(mob/living/carbon/M)
	var/limbs = M.held_items.len
	if(limbs >= 4)
		M.balloon_alert(M, "достигнут предел рук")
		to_chat(M, span_warning("Вы не можете установить больше двух дополнительных рук: предел — четыре руки."))
		return
	M.change_number_of_hands(limbs + 1)
	if(length(M.held_items) != limbs + 1)
		M.balloon_alert(M, "не удалось установить руку")
		return
	M.visible_message(span_notice("[M] нажимает кнопку на [src]. Раздаётся неприятное хлюпанье."), span_notice("Вы чувствуете укол, когда [src] вонзается в тело."))
	M.balloon_alert(M, "рука установлена")
	to_chat(M, span_notice("Вы чувствуете себя ловчее."))
	playsound(get_turf(M), 'sound/misc/splort.ogg', 50, 1)
	qdel(src)
