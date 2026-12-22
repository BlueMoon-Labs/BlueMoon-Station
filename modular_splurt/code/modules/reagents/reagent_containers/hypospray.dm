/obj/item/reagent_containers/hypospray/medipen/crocin
	name = "Emergency aphrodisiac shot"
	desc = "Медикамент, созданный для лечения людей, страдающих низким либидо, ужасной болезнью, которую никто не должен терпеть."
	icon = 'modular_splurt/icons/obj/syringe.dmi'
	lefthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_righthand.dmi'
	icon_state = "crocinpen"
	item_state = "crocinpen"
	volume = 30
	amount_per_transfer_from_this = 30
	list_reagents = list(/datum/reagent/drug/aphrodisiac = 30)

/obj/item/reagent_containers/hypospray/medipen/crocin/plus
	name = "Shot of concentrated lust"
	desc = "Используйте это в случае, если низкое либидо невозможно вылечить обычными афродизиаками."
	icon = 'modular_splurt/icons/obj/syringe.dmi'
	lefthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_righthand.dmi'
	icon_state = "hcrocinpen"
	item_state = "hcrocinpen"
	list_reagents = list(/datum/reagent/drug/aphrodisiacplus = 30)

/obj/item/reagent_containers/hypospray/medipen/breastgrowth
	name = "Succubus milk autoinjector"
	desc = "Медицинский автоинъектор для быстрого создания стабильного источника молока. Побочные эффекты <b>обязательно</b> включают набухание молочных желёз."
	icon = 'modular_splurt/icons/obj/syringe.dmi'
	lefthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_righthand.dmi'
	icon_state = "succupen"
	item_state = "succupen"
	volume = 30
	amount_per_transfer_from_this = 30
	list_reagents = list(/datum/reagent/fermi/breast_enlarger = 30)

/obj/item/reagent_containers/hypospray/medipen/penisgrowth
	name = "Incubus draft autoinjector"
	desc = "Медицинская ручка, используемая для помощи в неотложных случаях \"маленького петуха\"."
	icon = 'modular_splurt/icons/obj/syringe.dmi'
	lefthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_righthand.dmi'
	icon_state = "incupen"
	item_state = "incupen"
	volume = 30
	amount_per_transfer_from_this = 30
	list_reagents = list(/datum/reagent/fermi/penis_enlarger = 30)

/obj/item/reagent_containers/hypospray/medipen/buttgrowth
	name = "Denbu Tincture autoinjector"
	desc = "Также известен как \"Аварийный раскладчик уютных погремушек \"."
	icon = 'modular_splurt/icons/obj/syringe.dmi'
	lefthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_righthand.dmi'
	icon_state = "denbupen"
	item_state = "denbupen"
	volume = 30
	amount_per_transfer_from_this = 30
	list_reagents = list(/datum/reagent/fermi/butt_enlarger = 30)

/obj/item/reagent_containers/hypospray/medipen/bellygrowth
	name = "Belladine nectar autoinjector"
	desc = "В просторечии известный как \"Экстренная обратная липосакция\" или \"Желудочная ветровая бомба\"."
	icon = 'modular_splurt/icons/obj/syringe.dmi'
	lefthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_righthand.dmi'
	icon_state = "bellypen"
	item_state = "bellypen"
	volume = 30
	amount_per_transfer_from_this = 30
	list_reagents = list(/datum/reagent/fermi/belly_inflator = 30)

/obj/item/reagent_containers/hypospray/medipen/prospacillin
	name = "Extra height shot"
	desc = "Создан для быстрого лечения людей из категории \"коротышек\", чтобы помочь им дотянуться до станционных полок."
	icon = 'modular_splurt/icons/obj/syringe.dmi'
	lefthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_righthand.dmi'
	icon_state = "prospen"
	item_state = "prospen"
	volume = 30
	amount_per_transfer_from_this = 30
	list_reagents = list(/datum/reagent/growthchem = 30)

/obj/item/reagent_containers/hypospray/medipen/prospacillin/Initialize(mapload, vol)
	. = ..()
	if(prob(50))
		desc = "Злейший враг ненавистников макросов"

/obj/item/reagent_containers/hypospray/medipen/lewdbomb
	name = "La Coom Bomb"
	desc = "Кто-то забыл, какой реагент должен был быть в этом, поэтому просто смешали в него все самое смешное... О боже..."
	icon = 'modular_splurt/icons/obj/syringe.dmi'
	lefthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_righthand.dmi'
	icon_state = "bombpen"
	item_state = "bombpen"
	volume = 60
	amount_per_transfer_from_this = 60
	list_reagents = list(
		/datum/reagent/drug/aphrodisiacplus = 10,
		/datum/reagent/fermi/breast_enlarger = 10,
		/datum/reagent/fermi/penis_enlarger = 10,
		/datum/reagent/fermi/butt_enlarger = 10,
		/datum/reagent/fermi/belly_inflator = 10,
		/datum/reagent/growthchem = 10
	)

/obj/item/reagent_containers/hypospray/medipen/bimbo
	name = "Bimbofication Injector"
	desc = "Медручка, усиливающая женственность и похоть, превращающая пользователя в проститутку. Он содержит смесь сильных афродизиаков и реагентов, увеличивающих тело."
	icon = 'modular_splurt/icons/obj/syringe.dmi'
	lefthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/equipment/medical_righthand.dmi'
	icon_state = "hcrocinpen"
	item_state = "hcrocinpen"
	reagent_flags = NO_REACT
	volume = 190
	amount_per_transfer_from_this = 190
	list_reagents = list(
		/datum/reagent/drug/aphrodisiacplus = 100,
		/datum/reagent/fermi/breast_enlarger = 30,
		/datum/reagent/fermi/butt_enlarger = 30,
		/datum/reagent/drug/genital_stimulator/anal_allure = 10,
		/datum/reagent/drug/genital_stimulator/breast_buzzer = 10,
		/datum/reagent/drug/genital_stimulator/vaginal_vigour = 10
	)
