/obj/item/tele_iv
	name = "telescopic IV drip"
	desc = "Внутривенная капельница с усовершенствованным инфузионным насосом, который может как откачивать кровь, так и вводить жидкости из прикрепленных контейнеров. Пакеты крови обрабатываются ускоренными темпами. Он телескопический, его можно поднимать и опускать."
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
