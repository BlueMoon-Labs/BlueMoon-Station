/// Throws a custom pie at the target
/datum/smite/custompie
	name = "Custom Pie"

/datum/smite/custompie/effect(client/user, mob/living/target)
	. = ..()
	var/obj/item/reagent_containers/food/snacks/pie/cream/nostun/A = new()
	if(!A.reagents)
		var/amount = tgui_input_number(usr, "Укажите вместимость реагентов для [A].", "Вместимость реагентов", 50)
		if(amount)
			A.create_reagents(amount)
	if(A.reagents)
		var/chosen_id = choose_reagent_id(usr)
		if(chosen_id)
			var/amount = tgui_input_number(usr, "Выберите количество для добавления.", "Количество", A.reagents.maximum_volume)
			if(amount)
				A.reagents.add_reagent(chosen_id, amount)
				A.splat(target)
