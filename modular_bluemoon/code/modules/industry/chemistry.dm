
/datum/reagent/forge_stabilizer
	name = "кузнечный стабилизатор"
	description = "Редкий химический стабилизатор для изготовления особых кузнечных сплавов."
	reagent_state = LIQUID
	color = "#7bd6d0"

/datum/chemical_reaction/forge_stabilizer
	name = "Кузнечный стабилизатор"
	id = /datum/reagent/forge_stabilizer
	results = list(/datum/reagent/forge_stabilizer = 5)
	required_reagents = list(
		/datum/reagent/bluespace = 2,
		/datum/reagent/toxin/mutagen = 2,
		/datum/reagent/uranium = 1,
		/datum/reagent/consumable/ethanol = 1,
	)
	required_temp = 420
	mix_message = "Смесь стабилизируется, образуя мерцающий бирюзовый реагент."
