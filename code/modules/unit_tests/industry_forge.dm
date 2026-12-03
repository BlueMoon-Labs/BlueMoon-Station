/datum/unit_test/industry_forge_registry

/datum/unit_test/industry_forge_registry/Run()
	var/ingot_recipe_count = 0
	var/product_recipe_count = 0
	var/blacksmith_listed_in_supply = FALSE
	for(var/job_title in GLOB.supply_positions)
		if(job_title == "Universal Machine Operator")
			blacksmith_listed_in_supply = TRUE
	TEST_ASSERT(blacksmith_listed_in_supply, "The blacksmith profession must appear in the Supply job list.")
	var/datum/job/blacksmith_job = SSjob.GetJob("Universal Machine Operator")
	TEST_ASSERT(blacksmith_job && (blacksmith_job.departments & DEPARTMENT_BITFLAG_SUPPLY), "The profession must be registered as a Supply job.")
	for(var/recipe_id in GLOB.forge_recipes)
		var/datum/forge_recipe/recipe = GLOB.forge_recipes[recipe_id]
		TEST_ASSERT(recipe.id == recipe_id, "Forge recipe registry key must match recipe id.")
		if(recipe.category == "ingot")
			ingot_recipe_count++
			TEST_ASSERT(get_forge_material(recipe.material_id), "Ingot recipe [recipe.id] references an unknown material.")
		else
			product_recipe_count++
			TEST_ASSERT(ispath(recipe.product_type, /obj/item), "Product recipe [recipe.id] has no valid output item.")
		for(var/stack_path in recipe.stacks)
			TEST_ASSERT(ispath(stack_path, /obj/item/stack), "Recipe [recipe.id] uses a non-stack material path.")
		for(var/component_path in recipe.components)
			TEST_ASSERT(ispath(component_path, /obj/item), "Recipe [recipe.id] uses a non-item component path.")

	TEST_ASSERT_EQUAL(11, ingot_recipe_count, "The agreed first phase contains eleven ingot recipes.")
	TEST_ASSERT(product_recipe_count >= 10, "Expected basic and unique CNC products to be registered.")
	var/affix_count = 0
	for(var/affix_id in GLOB.forge_affixes)
		var/datum/forge_affix/affix = GLOB.forge_affixes[affix_id]
		TEST_ASSERT(affix.id == affix_id, "Forge affix registry key must match affix id.")
		TEST_ASSERT(affix.kind == "weapon" || affix.kind == "armor", "Forge affix [affix_id] has an invalid kind.")
		affix_count++
	TEST_ASSERT(affix_count >= 6, "Expected at least six forge affixes to be registered.")
	for(var/recipe_id in GLOB.forge_recipes)
		var/datum/forge_recipe/recipe = GLOB.forge_recipes[recipe_id]
		if(recipe.tech_required)
			TEST_ASSERT(SSresearch.techweb_node_by_id(recipe.tech_required), "Forge recipe [recipe.id] references an unknown research node.")
	var/datum/forge_codex/codex = new /datum/forge_codex()
	codex.record_craft(get_forge_recipe("iron_ingot"), 3, null)
	TEST_ASSERT_EQUAL(1, codex.total_crafts, "The forge codex must record completed work.")
	TEST_ASSERT_EQUAL(1, codex.masterworks, "A quality three item must count as a masterwork.")
	TEST_ASSERT_EQUAL(3, codex.best_quality, "The codex must remember the best quality.")
	TEST_ASSERT(codex.forge_points > 0, "Completed forge work must award forge points.")
	var/earned_points = codex.forge_points
	TEST_ASSERT(codex.spend_points(earned_points), "Forge points must be spendable.")
	TEST_ASSERT_EQUAL(0, codex.forge_points, "Spending forge points must reduce the balance.")
	TEST_ASSERT(!codex.spend_points(1), "The codex must reject spending more points than it has.")
	TEST_ASSERT_EQUAL(2, forge_quality_from_pour(2), "A centered pour should grant the +2 ingot quality tier.")
	TEST_ASSERT_EQUAL(0, forge_quality_from_pour(0), "A near-miss pour should grant normal ingot quality.")
	TEST_ASSERT_EQUAL(-1, forge_quality_from_pour(-1), "A bad pour should produce a defective ingot.")
	var/datum/forge_recipe/blade_recipe = get_forge_recipe("bastard_sword")
	var/datum/forge_recipe/armor_recipe = get_forge_recipe("monoforged_helmet")
	var/datum/forge_recipe/tool_recipe = get_forge_recipe("forge_pickaxe")
	TEST_ASSERT_EQUAL("blade", blade_recipe.get_required_form(), "Bladed weapons must use blade blanks.")
	TEST_ASSERT_EQUAL("billet", armor_recipe.get_required_form(), "Armor must use billet blanks.")
	TEST_ASSERT_EQUAL("ingot", tool_recipe.get_required_form(), "Tools must use ingot blanks.")
	TEST_ASSERT_EQUAL(2, forge_quality_cap(6), "A level six smith must be capped at excellent quality.")
	TEST_ASSERT_EQUAL(3, forge_quality_cap(15), "Legendary quality must require max-level mastery.")
	TEST_ASSERT_EQUAL(4, forge_quality_cap(20), "A max-level smith must be able to reach legendary quality.")
	TEST_ASSERT_EQUAL(2, forge_product_quality(6, 2, 2, 2, 1, 1), "Perfect low-level work must still obey the skill quality cap.")
	TEST_ASSERT_EQUAL("дважды очищенный", forge_purity_name(2), "Purity names must describe the wash level.")
	TEST_ASSERT_EQUAL(6, length(forge_anvil_actions()), "The anvil sequence must expose six shaping actions.")
	var/datum/forge_recipe/unique_recipe = get_forge_recipe("star_breaker")
	TEST_ASSERT_EQUAL(2, unique_recipe.get_purity_required(), "Unique recipes must require fully cleaned ingots.")
	var/datum/forge_recipe/masterwork_gamble = get_forge_recipe("masterwork_gamble")
	TEST_ASSERT(masterwork_gamble, "The masterwork gamble recipe must be registered.")
	TEST_ASSERT(masterwork_gamble.random_product, "The masterwork gamble must roll a random product.")
	TEST_ASSERT(masterwork_gamble.random_products.len >= 5, "The masterwork gamble must have a varied product pool.")
	TEST_ASSERT_EQUAL(20, masterwork_gamble.skill_required, "The masterwork gamble must be limited to level twenty smiths.")
	TEST_ASSERT_EQUAL(2, masterwork_gamble.get_purity_required(), "The masterwork gamble must consume fully cleaned ingots.")
	var/datum/forge_recipe/speed_module = get_forge_recipe("forge_upgrade_speed")
	TEST_ASSERT(speed_module && ispath(speed_module.product_type, /obj/item/forge_upgrade), "Forge upgrade modules must be craftable.")
	TEST_ASSERT(ispath(/obj/item/forge_lootbox, /obj/item), "The forge lootbox must be a valid item.")
	TEST_ASSERT(ispath(/obj/item/forge_lootbox/trophy, /obj/item/forge_lootbox), "The trophy lootbox must be a lootbox subtype.")
	var/datum/forge_recipe/tool_module = get_forge_recipe("forge_module_tool")
	var/datum/forge_recipe/battery_module = get_forge_recipe("forge_module_battery")
	TEST_ASSERT(tool_module && ispath(tool_module.product_type, /obj/item/forge_module), "The tool acceleration module must be craftable.")
	TEST_ASSERT(battery_module && ispath(battery_module.product_type, /obj/item/forge_module), "The energy weapon recharge module must be craftable.")
	TEST_ASSERT(ispath(/obj/item/forge_component/broken_pickaxe_head, /obj/item), "The broken pickaxe head must be a valid component.")
	TEST_ASSERT(ispath(/obj/item/forge_component/broken_harpoon_tip, /obj/item), "The broken harpoon tip must be a valid component.")
	TEST_ASSERT(ispath(/obj/item/forge_component/lava_plate, /obj/item), "The lava plate must be a valid component.")
	var/obj/item/forge_component/head_type = /obj/item/forge_component/broken_pickaxe_head
	var/obj/item/melee/forge/harpoon_type = /obj/item/melee/forge/harpoon
	var/obj/item/melee/forge/sword_type = /obj/item/melee/forge/bastard_sword
	var/obj/item/melee/forge/star_breaker_type = /obj/item/melee/forge/star_breaker
	TEST_ASSERT_EQUAL("broken_pickaxe_head", initial(head_type.icon_state), "Broken mining trophies must use their dedicated sprite states.")
	TEST_ASSERT_EQUAL("restored_harpoon", initial(harpoon_type.icon_state), "The restored harpoon must use its dedicated sprite.")
	TEST_ASSERT_EQUAL("longsword", initial(sword_type.icon_state), "Ordinary forged swords must use the standard sprite set.")
	TEST_ASSERT_EQUAL("star_breaker", initial(star_breaker_type.icon_state), "Star Breaker must keep its unique sprite.")
	var/datum/forge_recipe/relic_pickaxe = get_forge_recipe("relic_pickaxe")
	var/datum/forge_recipe/relic_harpoon = get_forge_recipe("relic_harpoon")
	var/datum/forge_recipe/lava_chest = get_forge_recipe("lava_chest")
	TEST_ASSERT(relic_pickaxe && ispath(relic_pickaxe.product_type, /obj/item/pickaxe/forge/relic), "The relic pickaxe must be craftable.")
	TEST_ASSERT(relic_harpoon && ispath(relic_harpoon.product_type, /obj/item/melee/forge/harpoon), "The relic harpoon must be craftable.")
	TEST_ASSERT(lava_chest && ispath(lava_chest.product_type, /obj/item/clothing/suit/armor/forge/lava), "The lava chestplate must be craftable.")
	var/datum/forge_codex/blueprint_codex = new /datum/forge_codex()
	TEST_ASSERT(!blueprint_codex.knows_blueprint("star_breaker"), "Legendary blueprints must be unknown by default.")
	TEST_ASSERT(blueprint_codex.discover_blueprint("star_breaker"), "A blueprint must be discoverable.")
	TEST_ASSERT(blueprint_codex.knows_blueprint("star_breaker"), "The codex must remember discovered blueprints.")
	TEST_ASSERT(ispath(/obj/item/forge_blueprint, /obj/item), "The forge blueprint must be a valid item.")
	var/datum/forge_recipe/star_breaker = get_forge_recipe("star_breaker")
	TEST_ASSERT(star_breaker.blueprint_required, "Star Breaker must require a blueprint.")
