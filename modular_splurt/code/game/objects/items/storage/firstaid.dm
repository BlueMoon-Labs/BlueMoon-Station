/obj/item/storage/pill_bottle/belly_inflation
	name = "Super Bubble Pills"
	desc = "Вы готовы стать дирижаблем?"

/obj/item/storage/pill_bottle/belly_inflation/PopulateContents()
	for(var/i in 1 to 10)
		new /obj/item/reagent_containers/pill/belly_inflation(src)

/obj/item/storage/hypospraykit/enlarge/PopulateContents()
	if(empty)
		return

	new /obj/item/reagent_containers/glass/bottle/vial/small/bellyreduction(src)
	new /obj/item/reagent_containers/glass/bottle/vial/small/bellyreduction(src)
	new /obj/item/reagent_containers/glass/bottle/vial/small/bellyreduction(src)

	. = ..()

/obj/item/storage/firstaid/tactical/slaver
	name = "advanced combat medical kit"

/obj/item/storage/firstaid/tactical/slaver/PopulateContents()
	if(empty)
		return
	new /obj/item/stack/medical/gauze(src)
	new /obj/item/defibrillator/compact/combat(src)
	new /obj/item/reagent_containers/hypospray/combat/nanites(src)
	new /obj/item/reagent_containers/medspray/styptic(src)
	new /obj/item/reagent_containers/medspray/silver_sulf(src)
	new /obj/item/healthanalyzer/advanced(src)
	new /obj/item/storage/pill_bottle/charcoal(src)
	new /obj/item/clothing/glasses/hud/health/night/syndicate(src)

/obj/item/storage/pill_bottle/happinesspsych
	name = "happiness pill bottle"
	desc = "Содержит таблетки, используемые в качестве крайнего средства для временной стабилизации депрессии и тревоги. ВНИМАНИЕ: побочные эффекты могут включать невнятную речь, слюнотечение и тяжелую зависимость."

/obj/item/storage/pill_bottle/happinesspsych/PopulateContents()
	for(var/i in 1 to 5)
		new /obj/item/reagent_containers/pill/happinesspsych(src)

/obj/item/storage/pill_bottle/lsdpsych
	name = "mindbreaker toxin pill bottle"
	desc = "!ТОЛЬКО ДЛЯ ТЕРАПЕВТИЧЕСКОГО ИСПОЛЬЗОВАНИЯ! Содержит таблетки, используемые для облегчения симптомов синдрома диссоциации реальности."

/obj/item/storage/pill_bottle/lsdpsych/PopulateContents()
	for(var/i in 1 to 5)
		new /obj/item/reagent_containers/pill/lsdpsych(src)

/obj/item/storage/pill_bottle/paxpsych
	name = "pacification pill bottle"
	desc = "Содержит таблетки, используемые для временного успокоения пациентов, которые считаются вредными для них самих или других."

/obj/item/storage/pill_bottle/paxpsych/PopulateContents()
	for(var/i in 1 to 5)
		new /obj/item/reagent_containers/pill/paxpsych(src)

/obj/item/storage/pill_bottle/anal_allure
	name = "anal allure pill bottle"
	desc = "Увеличьте удовольствие!"

/obj/item/storage/pill_bottle/anal_allure/PopulateContents()
	for(var/i in 1 to 10)
		new /obj/item/reagent_containers/pill/anal_allure(src)

/obj/item/storage/pill_bottle/breast_buzzer
	name = "breast buzzer pill bottle"
	desc = "Увеличьте удовольствие!"

/obj/item/storage/pill_bottle/breast_buzzer/PopulateContents()
	for(var/i in 1 to 10)
		new /obj/item/reagent_containers/pill/breast_buzzer(src)

/obj/item/storage/pill_bottle/vaginal_vigour
	name = "vaginal vigour pill bottle"
	desc = "Увеличьте удовольствие!"

/obj/item/storage/pill_bottle/vaginal_vigour/PopulateContents()
	for(var/i in 1 to 10)
		new /obj/item/reagent_containers/pill/vaginal_vigour(src)

/obj/item/storage/pill_bottle/peen_pop
	name = "peen pop pill bottle"
	desc = "Увеличьте удовольствие!"

/obj/item/storage/pill_bottle/peen_pop/PopulateContents()
	for(var/i in 1 to 10)
		new /obj/item/reagent_containers/pill/peen_pop(src)

/obj/item/storage/pill_bottle/PEsmaller
	name = "penis reduction pills"
	desc = "Вы хотите таблетки для уменьшения пениса?"

/obj/item/storage/pill_bottle/PEsmaller/PopulateContents()
	for(var/i in 1 to 10)
		new /obj/item/reagent_containers/pill/PEsmaller(src)

/obj/item/storage/pill_bottle/BEsmaller
	name = "breast reduction pills"
	desc = "Вы хотите таблетки для уменьшения груди?"

/obj/item/storage/pill_bottle/BEsmaller/PopulateContents()
	for(var/i in 1 to 10)
		new /obj/item/reagent_containers/pill/BEsmaller(src)
