/obj/item/extra_arm
	name = "extra arm installer"
	desc = "Это современное синдикатное устройство, отдаленно связанное с технологией человеко-машинного интерфейса, адаптирует вашу нервную и кровеносную системы к наличию дополнительной конечности. Всего поддерживает до четырех рук."
	icon = 'modular_sand/icons/obj/device.dmi'
	icon_state = "extra_arm"

/obj/item/extra_arm/attack_self(mob/living/carbon/M)
	var/limbs = M.held_items.len
	if(limbs >= 4)
		M.balloon_alert(M, "достигнут предел рук")
		to_chat(M, span_warning("Вы не можете установить больше двух дополнительных рук: предел — четыре руки."))
		return
	M.change_number_of_hands(limbs + 1)
	M.visible_message("<span class='notice'>[M] presses a button on [src], and you hear a disgusting noise.</span>", "<span class='notice'>You feel a sharp sting as [src] plunges into your body.</span>")
	M.balloon_alert(M, "arm implanted")
	to_chat(M, "<span class='notice'>You feel more dexterous.</span>")
	playsound(get_turf(M), 'sound/misc/splort.ogg', 50, 1)
	qdel(src)
