//Main code edits
/obj/item/reagent_containers/pill/breast_enlargement
	icon = 'modular_splurt/icons/obj/chemical.dmi'
	icon_state = "pill_lewd"

/obj/item/reagent_containers/pill/butt_enlargement
	icon = 'modular_splurt/icons/obj/chemical.dmi'
	icon_state = "pill_lewd"

//Own stuff
/obj/item/reagent_containers/pill/lsdpsych
	name = "antipsychotic pill"
	desc = "Немедленно обратитесь к своему лечащему врачу, если галлюцинации ухудшатся или появятся новые."
	icon_state = "pill14"
	list_reagents = list(/datum/reagent/toxin/mindbreaker = 5)

/obj/item/reagent_containers/pill/happinesspsych
	name = "mood stabilizer pill"
	desc = "Используется для временного облегчения тревоги и депрессии, принимайте только по назначению."
	icon_state = "pill_happy"
	list_reagents = list(/datum/reagent/drug/happiness = 5)

/obj/item/reagent_containers/pill/paxpsych
	name = "pacification pill"
	desc = "Используется для временного подавления агрессивного, убийственного или суицидального поведения у пациентов."
	list_reagents = list(/datum/reagent/pax = 5)
	icon_state = "pill12"

/obj/item/reagent_containers/pill/anal_allure
	name = "anal allure pill"
	desc = "Значительно увеличивает усиление возбуждения от стимуляции ануса пользователя."
	list_reagents = list(/datum/reagent/drug/genital_stimulator/anal_allure = 5)
	icon_state = "pill15"

/obj/item/reagent_containers/pill/breast_buzzer
	name = "breast buzzer pill"
	desc = "Значительно увеличивает усиление возбуждения от стимуляции груди пользователя."
	list_reagents = list(/datum/reagent/drug/genital_stimulator/breast_buzzer = 5)
	icon_state = "pill15"

/obj/item/reagent_containers/pill/vaginal_vigour
	name = "vaginal vigour pill"
	desc = "Значительно увеличивает усиление возбуждения от стимуляции влагалища пользователя."
	list_reagents = list(/datum/reagent/drug/genital_stimulator/vaginal_vigour = 5)
	icon_state = "pill15"

/obj/item/reagent_containers/pill/peen_pop
	name = "peen pop pill"
	desc = "Значительно увеличивает усиление возбуждения от стимуляции пениса пользователя."
	list_reagents = list(/datum/reagent/drug/genital_stimulator/peen_pop = 5)
	icon_state = "pill15"

/obj/item/reagent_containers/pill/PEsmaller
	name = "penis reduction pill"
	desc = "Вызывает атрофию полового члена."
	list_reagents = list(/datum/reagent/fermi/PEsmaller = 5)
	icon_state = "pill19"

/obj/item/reagent_containers/pill/BEsmaller
	name = "breast reduction pill"
	desc = "Вызывает атрофию молочных желез."
	list_reagents = list(/datum/reagent/fermi/BEsmaller = 5)
	icon_state = "pill19"
