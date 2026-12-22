/datum/reagent/blood/oil
	data = list("donor"=null,"viruses"=null,"blood_DNA"="REPLICATED", "bloodcolor" = BLOOD_COLOR_OIL, "bloodblend" = BLEND_MULTIPLY, "blood_type"="HF","resistances"=null,"trace_chem"=null,"mind"=null,"ckey"=null,"gender"=null,"real_name"=null,"cloneable"=null,"factions"=null)
	name = "Synthesized Hydraulic Liquid"
	description = "Hydraulic liquid for synthetic crewmembers."
	taste_description = "oil"
	color = BLOOD_COLOR_OIL
	value = REAGENT_VALUE_NONE

/datum/reagent/blood/fancy
	name = "High Quality Blood"
	description = "A noble virgin donor's blood."
	taste_description = "sweet innocence"
	glass_name = "glass of Vampire Delight"
	glass_desc = "To sate the fanged gentlemen and gentlewomen."

/datum/reagent/pax/catnip
	color = "#009900"

/// Админский реагент самосбора: без рецепта и без попадания в случайный пул химии.
/datum/reagent/samosbor
	parent_type = /datum/reagent/consumable/condensedcapsaicin
	name = "Samosbor Mist"
	description = "Аномальный фиолетовый туман с запахом сырого мяса. Раздражает лицо как перцовый баллончик. При вдыхании может заразить вирусом Самосбора."
	reagent_state = GAS
	color = "#9933CC"
	taste_description = "raw meat"
	can_synth = FALSE
	value = REAGENT_VALUE_NONE
	nutriment_factor = 0
	chemical_flags = REAGENT_ORGANIC_PROCESS | REAGENT_DONOTSPLIT

/// Вызывается только дымом после проверки защиты от вдыхания, а не при касании или инъекции.
/datum/reagent/samosbor/proc/infect_mob(mob/living/carbon/human/victim)
	if(!ishuman(victim) || victim.stat == DEAD || HAS_TRAIT(victim, TRAIT_NOBREATH) || HAS_TRAIT(victim, TRAIT_VIRUSIMMUNE))
		return FALSE
	// Повторные вдохи поддерживают перцовый эффект, но не выдают новый штамм каждый тик.
	for(var/datum/disease/disease as anything in victim.diseases)
		if(disease.strain_data["samosbor"])
			return FALSE
	// У созданного вручную тумана нет события, поэтому закрепляем штамм за самим реагентом.
	if(!LAZYACCESS(data, "samosbor_strain_id"))
		LAZYSET(data, "samosbor_strain_id", create_samosbor_strain_id())
	var/datum/disease/advance/strain = SSdisease.archive_diseases[data["samosbor_strain_id"]]
	if(QDELETED(strain) || !strain.strain_data["samosbor"])
		return FALSE
	return victim.ForceContractDisease(strain, make_copy = TRUE)

/datum/reagent/consumable/organicprecursor
	name = "Organic Precursor"
	description = "A very simple precursor-alike chemical that can be used in the creation of any specific liquids."
	color = "#FFFFFF" // rgb: 255, 255, 255
	taste_mult = 0 // oderless and tasteless

/datum/reagent/consumable/organicprecursor/xenochimeric
	name = "Xenochimeric Sub-Precursor"
	description = "This precursor can be used in creation of different xenochimeric 'organical' designs. You can use it almost as a sci-fi clay for organic life!"
	color = "#11002e" // rgb: 17, 0, 46
	taste_mult = 0 // oderless and tasteless.

/datum/reagent/consumable/organicprecursor/bionanites
	name = "Deactivated Printing Nanites"
	description = "A special batch for nanites that can be used in printing of several organic designs. Somewhat inactive."
	color = "#1c1a15" // rgb: 28, 26, 21
	taste_mult = 0 // oderless and tasteless. Why would you?

/datum/reagent/consumable/organicprecursor/advbionanites
	name = "Volatile Printing Nanites"
	description = "A special batch for nanites that can be used in printing of several organic designs. These ones are hyper-active and can detonate if provoked with a wrong command."
	color = "#332f22" // rgb: 51, 47, 34
	taste_mult = 0 // oderless and tasteless. Why would you?
