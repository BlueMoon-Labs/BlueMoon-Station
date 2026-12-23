/obj/effect/proc_holder/spell/targeted/infinite_guns
	name = "Lesser Summon Guns"
	desc = "Зачем перезаряжать, если оружие бесконечно? Призывает нескончаемый поток винтовок с продольно-скользящим затвором. Для использования обе руки должны быть свободны. Изучение этого заклинания не позволит изучить Чародейский обстрел."
	invocation_type = "none"
	include_user = 1
	range = -1

	school = "conjuration"
	charge_max = 750
	cooldown_min = 10 //Gun wizard
	action_icon_state = "bolt_action"
	var/summon_path = /obj/item/gun/ballistic/shotgun/boltaction/enchanted

/obj/effect/proc_holder/spell/targeted/infinite_guns/cast(list/targets, mob/user = usr)
	for(var/mob/living/carbon/C in targets)
		C.drop_all_held_items()
		var/GUN = new summon_path
		C.put_in_hands(GUN)

/obj/effect/proc_holder/spell/targeted/infinite_guns/gun

/obj/effect/proc_holder/spell/targeted/infinite_guns/arcane_barrage
	name = "Arcane Barrage"
	desc = "Обрушьте на врагов поток магической энергии этим (мощным) заклинанием. Для использования обе руки должны быть свободны. Изучение этого заклинания не позволит изучить Малый призыв оружия."
	action_icon_state = "arcane_barrage"
	summon_path = /obj/item/gun/ballistic/shotgun/boltaction/enchanted/arcane_barrage
