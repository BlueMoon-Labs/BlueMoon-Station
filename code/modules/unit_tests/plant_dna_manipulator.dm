/datum/unit_test/plant_dna_manipulator/proc/act(obj/machinery/plantgenes/machine, datum/tgui/ui, action, list/params = list())
	var/mob/previous_usr = usr
	usr = ui.user
	. = machine.ui_act(action, params, ui)
	usr = previous_usr

/datum/unit_test/plant_dna_manipulator/Run()
	var/obj/machinery/plantgenes/machine = allocate(/obj/machinery/plantgenes)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/datum/tgui/ui = allocate(/datum/tgui, user, machine, "PlantDnaManipulator")
	var/obj/item/seeds/sample = allocate(/obj/item/seeds/tomato)
	sample.set_potency(100)
	machine.insert_seed(sample)
	machine.disk = allocate(/obj/item/disk/plantgene, machine)
	var/datum/plant_gene/core/potency = sample.get_gene(/datum/plant_gene/core/potency)

	act(machine, ui, "extract", list("gene" = REF(potency)))
	var/first_operation = machine.operation_id
	TEST_ASSERT_EQUAL(machine.seed, sample, "Requesting extraction must not destroy the sample before confirmation")
	var/list/data = machine.ui_data(user)
	TEST_ASSERT_EQUAL(data["operation"]["degraded_value"], machine.max_potency, "Extraction warning must match the machine's actual limit")
	act(machine, ui, "confirm", list("operation_id" = first_operation - 1))
	TEST_ASSERT_EQUAL(machine.seed, sample, "A stale confirmation must not run the pending operation")
	machine.disk.read_only = TRUE
	act(machine, ui, "confirm", list("operation_id" = first_operation))
	TEST_ASSERT_EQUAL(machine.seed, sample, "Confirmation must recheck write protection")
	TEST_ASSERT_NULL(machine.disk.gene, "A protected disk must not be written")
	data = machine.ui_data(user)
	TEST_ASSERT("operation" in data, "Every update must explicitly include the operation field")
	TEST_ASSERT_NULL(data["operation"], "A rejected confirmation must close the operation")
	TEST_ASSERT(findtext(data["operation_error"], "диск защищён от записи"), "A rejected confirmation must explain write protection")
	machine.disk.read_only = FALSE
	act(machine, ui, "extract", list("gene" = REF(potency)))
	machine.disk.read_only = TRUE
	data = machine.ui_data(user)
	TEST_ASSERT_NULL(data["operation"], "An invalid operation must close on an automatic update")
	TEST_ASSERT_NOTNULL(data["operation_error"], "An automatic cancellation must explain why the operation failed")

	machine.disk.read_only = FALSE
	act(machine, ui, "extract", list("gene" = REF(potency)))
	act(machine, ui, "confirm", list("operation_id" = machine.operation_id))
	TEST_ASSERT_NULL(machine.seed, "Confirmed extraction must destroy the sample")
	TEST_ASSERT_EQUAL(machine.disk.gene, potency, "Extraction must write the selected gene")
	TEST_ASSERT_EQUAL(potency.value, machine.max_potency, "Extracted potency must respect stock part limits")
	data = machine.ui_data(user)
	TEST_ASSERT_NULL(data["operation"], "Successful extraction must clear the confirmation")
	TEST_ASSERT_NULL(data["operation_error"], "A successful operation must clear the old failure")

	var/obj/item/seeds/recipient = allocate(/obj/item/seeds/tomato)
	machine.insert_seed(recipient)
	var/datum/plant_gene/core/recipient_potency = recipient.get_gene(/datum/plant_gene/core/potency)
	act(machine, ui, "replace", list("gene" = REF(recipient_potency)))
	act(machine, ui, "confirm", list("operation_id" = machine.operation_id))
	TEST_ASSERT_EQUAL(recipient.potency, potency.value, "Replacing a core gene must apply its value to the seed")
	TEST_ASSERT_NOTEQUAL(recipient.get_gene(/datum/plant_gene/core/potency), potency, "Replacement must copy the disk gene")

	var/datum/plant_gene/trait/fire_resistance/fire_gene = allocate(/datum/plant_gene/trait/fire_resistance)
	machine.disk.gene = fire_gene
	recipient.forbiddengenes += fire_gene.type
	TEST_ASSERT(!machine.can_perform_operation("insert"), "Forbidden traits must not be insertable")
	recipient.forbiddengenes -= fire_gene.type
	act(machine, ui, "insert")
	act(machine, ui, "abort", list("operation_id" = machine.operation_id))
	TEST_ASSERT_NULL(recipient.get_gene(fire_gene.type), "Cancelling must not insert a gene")
	data = machine.ui_data(user)
	TEST_ASSERT_NULL(data["operation"], "Aborting must explicitly clear the confirmation")
	act(machine, ui, "insert")
	act(machine, ui, "confirm", list("operation_id" = machine.operation_id))
	var/datum/plant_gene/trait/inserted_trait = recipient.get_gene(fire_gene.type)
	TEST_ASSERT_NOTNULL(inserted_trait, "Confirmed insertion must add the trait")
	TEST_ASSERT(recipient.resistance_flags & FIRE_PROOF, "Insertion must apply the trait's seed variables")
	TEST_ASSERT(!machine.can_perform_operation("insert"), "Duplicate traits must not be insertable")
	inserted_trait.mutability_flags = NONE
	TEST_ASSERT(!machine.can_perform_operation("remove", inserted_trait), "Immutable traits must not be removable")
	TEST_ASSERT(!machine.can_perform_operation("extract", inserted_trait), "Immutable traits must not be extractable")
	inserted_trait.mutability_flags = PLANT_GENE_REMOVABLE | PLANT_GENE_EXTRACTABLE
	act(machine, ui, "remove", list("gene" = REF(inserted_trait)))
	act(machine, ui, "confirm", list("operation_id" = machine.operation_id))
	TEST_ASSERT_NULL(recipient.get_gene(fire_gene.type), "Confirmed removal must remove the selected trait")
	TEST_ASSERT(!(recipient.resistance_flags & FIRE_PROOF), "Removing fire resistance must clear its effect on the seed")

	var/datum/plant_gene/reagent/reagent_gene = allocate(/datum/plant_gene/reagent, /datum/reagent/iron, 0.1)
	machine.disk.gene = reagent_gene
	act(machine, ui, "insert")
	act(machine, ui, "confirm", list("operation_id" = machine.operation_id))
	TEST_ASSERT_EQUAL(recipient.reagents_add[/datum/reagent/iron], 0.1, "Reagent insertion must update the plant's chemical production")
	var/datum/plant_gene/reagent/inserted_reagent
	for(var/datum/plant_gene/reagent/gene in recipient.genes)
		if(gene.reagent_id == /datum/reagent/iron)
			inserted_reagent = gene
	TEST_ASSERT_NOTNULL(inserted_reagent, "The inserted reagent gene must exist")
	act(machine, ui, "remove", list("gene" = REF(inserted_reagent)))
	act(machine, ui, "confirm", list("operation_id" = machine.operation_id))
	TEST_ASSERT_NULL(recipient.reagents_add[/datum/reagent/iron], "Reagent removal must update the plant's chemical production")

	var/obj/item/seeds/tomato/unit_test_fireproof/fireproof_seed = allocate(/obj/item/seeds/tomato/unit_test_fireproof)
	machine.seed = null
	machine.insert_seed(fireproof_seed)
	machine.disk.gene = fire_gene
	act(machine, ui, "insert")
	act(machine, ui, "confirm", list("operation_id" = machine.operation_id))
	var/datum/plant_gene/trait/intrinsic_fire_trait = fireproof_seed.get_gene(fire_gene.type)
	TEST_ASSERT_NOTNULL(intrinsic_fire_trait, "A fireproof seed must accept the fire resistance gene")
	act(machine, ui, "remove", list("gene" = REF(intrinsic_fire_trait)))
	act(machine, ui, "confirm", list("operation_id" = machine.operation_id))
	TEST_ASSERT_NULL(fireproof_seed.get_gene(fire_gene.type), "The fire resistance gene must be removed from a fireproof seed")
	TEST_ASSERT(fireproof_seed.resistance_flags & FIRE_PROOF, "Removing the gene must preserve the seed's intrinsic fire resistance")

/obj/item/seeds/tomato/unit_test_fireproof
	resistance_flags = FIRE_PROOF
