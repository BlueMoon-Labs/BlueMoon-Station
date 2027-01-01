/obj/item/stack/cannonball
	name = "cannonballs"
	desc = "Стопка тяжелых пластальных ядер. Артиллерийское дело космической эры!"
	icon = 'modular_splurt/icons/obj/stack_objects.dmi'
	icon_state = "cannonballs"
	max_amount = 14
	singular_name = "cannonball"
	merge_type = /obj/item/stack/cannonball
	throwforce = 10
	flags_1 = CONDUCT_1
	custom_materials = list(/datum/material/iron=MINERAL_MATERIAL_AMOUNT, /datum/material/plasma=MINERAL_MATERIAL_AMOUNT)
	resistance_flags = FIRE_PROOF
	throw_speed = 5
	throw_range = 3
	///the type of projectile this type of cannonball item turns into.
	var/obj/item/projectile/projectile_type = /obj/item/projectile/bullet/cannonball

/obj/item/stack/cannonball/update_icon_state()
	. = ..()
	icon_state = (amount == 1) ? "[initial(icon_state)]" : "[initial(icon_state)]_[min(amount, 14)]"

/obj/item/stack/cannonball/fourteen
	amount = 14

/obj/item/stack/cannonball/shellball
	name = "explosive shellballs"
	singular_name = "explosive shellball"
	desc = "Разрывное пушечное ядро для поражения техники и контрбатарейной стрельбы. Отлично разносит стены, позволяя легко попасть внутрь."
	color = "#FF0000"
	merge_type = /obj/item/stack/cannonball/shellball
	projectile_type = /obj/item/projectile/bullet/cannonball/explosive

/obj/item/stack/cannonball/shellball/seven
	amount = 7

/obj/item/stack/cannonball/shellball/fourteen
	amount = 14

/obj/item/stack/cannonball/emp
	name = "malfunction shots"
	singular_name = "malfunction shot"
	icon_state = "emp_cannonballs"
	desc = "Снаряд с двумя камерами, содержимое которых смешивается при ударе, создавая химический ЭМИ. Что всё это значит? Кто знает. С этими новомодными штуками современное пиратство совсем потеряло душу."
	max_amount = 4
	merge_type = /obj/item/stack/cannonball/emp
	projectile_type = /obj/item/projectile/bullet/cannonball/emp

/obj/item/stack/cannonball/the_big_one
	name = "\"The Biggest Ones\""
	singular_name = "\"The Biggest One\""
	desc = "Безумное количество взрывчатки, запихнутое в массивное пушечное ядро. Последнее ядро, которым вы выстрелите в бою, главным образом потому, что после этого стрелять будет не во что."
	max_amount = 5
	icon_state = "biggest_cannonballs"
	merge_type = /obj/item/stack/cannonball/the_big_one
	projectile_type = /obj/item/projectile/bullet/cannonball/biggest_one

/obj/item/stack/cannonball/the_big_one/five
	amount = 5

/obj/item/stack/cannonball/trashball
	name = "trashballs"
	singular_name = "trashball"
	desc = "Кучка плотно упакованного мусора. Он будет работать как пушечное ядро, но помещать его в настоящую пушку может быть вредно для здоровья."
	max_amount = 4
	icon_state = "trashballs"
	merge_type = /obj/item/stack/cannonball/trashball
	projectile_type = /obj/item/projectile/bullet/cannonball/trashball

/obj/item/stack/cannonball/trashball/four
	amount = 4
