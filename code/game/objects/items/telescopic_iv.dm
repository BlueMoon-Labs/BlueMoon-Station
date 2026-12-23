/obj/item/tele_iv
	name = "telescopic IV drip"
	desc = "Капельница с усовершенствованным инфузионным насосом, который может как откачивать кровь в подключённые ёмкости, так и вводить жидкости из них. С пакетами крови работает быстрее. Телескопическую стойку можно сложить и взять с собой, а затем снова установить."
	icon = 'icons/obj/iv_drip.dmi'
	icon_state = "tele_iv"

/obj/item/tele_iv/attack_self(mob/user)
	deploy_iv(user, user.loc)

/obj/item/tele_iv/afterattack(atom/target, mob/user, proximity)
	. = ..()
	if(proximity && isopenturf(target) && user.CanReach(target))
		deploy_iv(user, target)

/obj/item/tele_iv/proc/deploy_iv(mob/user, atom/location)
	new /obj/machinery/iv_drip/telescopic(location)
	qdel(src)
