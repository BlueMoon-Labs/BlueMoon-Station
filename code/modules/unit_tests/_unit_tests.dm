//include unit test files in this module in this ifdef
//Keep this sorted alphabetically

#if defined(UNIT_TESTS) || defined(SPACEMAN_DMM)

/// For advanced cases, fail unconditionally but don't return (so a test can return multiple results)
#define TEST_FAIL(reason) (Fail(reason || "No reason", __FILE__, __LINE__))

/// Asserts that a condition is true
/// If the condition is not true, fails the test
#define TEST_ASSERT(assertion, reason) if (!(assertion)) { return Fail("Assertion failed: [reason || "No reason"]", __FILE__, __LINE__) }

/// Asserts that a parameter is not null
#define TEST_ASSERT_NOTNULL(a, reason) if (isnull(a)) { return Fail("Expected non-null value: [reason || "No reason"]", __FILE__, __LINE__) }

/// Asserts that a parameter is null
#define TEST_ASSERT_NULL(a, reason) if (!isnull(a)) { return Fail("Expected null value but received [a]: [reason || "No reason"]", __FILE__, __LINE__) }

/// Asserts that the two parameters passed are equal, fails otherwise
/// Optionally allows an additional message in the case of a failure
#define TEST_ASSERT_EQUAL(a, b, message) do { \
	var/lhs = ##a; \
	var/rhs = ##b; \
	if (lhs != rhs) { \
		return Fail("Expected [isnull(lhs) ? "null" : lhs] to be equal to [isnull(rhs) ? "null" : rhs].[message ? " [message]" : ""]", __FILE__, __LINE__); \
	} \
} while (FALSE)

/// Asserts that the two parameters passed are not equal, fails otherwise
/// Optionally allows an additional message in the case of a failure
#define TEST_ASSERT_NOTEQUAL(a, b, message) do { \
	var/lhs = ##a; \
	var/rhs = ##b; \
	if (lhs == rhs) { \
		return Fail("Expected [isnull(lhs) ? "null" : lhs] to not be equal to [isnull(rhs) ? "null" : rhs].[message ? " [message]" : ""]", __FILE__, __LINE__); \
	} \
} while (FALSE)

/// *Only* run the test provided within the parentheses
/// This is useful for debugging when you want to reduce noise, but should never be pushed
/// Intended to be used in the manner of `TEST_FOCUS(/datum/unit_test/math)`
#define TEST_FOCUS(test_path) ##test_path { focus = TRUE; }

/// Constants indicating unit test completion status
#define UNIT_TEST_PASSED 0
#define UNIT_TEST_FAILED 1
#define UNIT_TEST_SKIPPED 2
/// Shard weight of a test with no recorded wall time, in seconds
#define UNIT_TEST_DEFAULT_WALL 0.1

#define TEST_PRE 0
#define TEST_DEFAULT 1
/// After most test steps, used for tests that run long so shorter issues can be noticed faster
#define TEST_LONGER 10
/// This must be the last test to run due to the inherent nature of the test iterating every single tangible atom in the game and qdeleting all of them (while taking long sleeps to make sure the garbage collector fires properly) taking a large amount of time.
#define TEST_CREATE_AND_DESTROY INFINITY

/// Change color to red on ANSI terminal output, if enabled with -DANSICOLORS.
#ifdef ANSICOLORS
#define TEST_OUTPUT_RED(text) "\x1B\x5B1;31m[text]\x1B\x5B0m"
#else
#define TEST_OUTPUT_RED(text) (text)
#endif
/// Change color to green on ANSI terminal output, if enabled with -DANSICOLORS.
#ifdef ANSICOLORS
#define TEST_OUTPUT_GREEN(text) "\x1B\x5B1;32m[text]\x1B\x5B0m"
#else
#define TEST_OUTPUT_GREEN(text) (text)
#endif

/// A trait source when adding traits through unit tests
#define TRAIT_SOURCE_UNIT_TESTS "unit_tests"

/// РљР°СЂС‚С‹, РїРµСЂРµРЅРµСЃС‘РЅРЅС‹Рµ РёР· tg Рё РµРіРѕ С„РѕСЂРєРѕРІ: РЅР° РЅРёС… РёРґСѓС‚ РїСЂРѕРІРµСЂРєРё СЃРЅР°СЂСЏР¶РµРЅРёСЏ BlueMoon
#define PORTED_STATION_MAPS list("Tramstation", "NorthStar", "Void Raptor", "Ice Box Station", "Blueshift", "NebulaStation", "Catwalk Station", "Wawastation", "Biodome", "Ouroboros", "Kilo Station")

#include "action_button_positions.dm"
#include "advanced_locator.dm"
#include "ai_aim_prediction.dm"
#include "ai_boss_cleanup.dm"
#include "ai_boss_flags.dm"
#include "ai_boss_sand.dm"
#include "ai_boss_tables.dm"
#include "ai_boss_tactics.dm"
#include "ai_controller_gc.dm"
#include "ai_hazard_avoidance.dm"
#include "ai_hit_and_run.dm"
#include "ai_law_rendering.dm"
#include "ai_pack_morale.dm"
#include "ai_path_savings.dm"
#include "ai_target_threat.dm"
#include "ambition_objectives.dm"
#include "anchored_mobs.dm"
#include "antag_frame_objective.dm"
#include "antag_hud_double_antag.dm"
#include "antag_opt_in.dm"
#include "antag_removal_without_body.dm"
#include "antag_team_members.dm"
#include "antag_training_abductor.dm"
#include "antag_training_binary.dm"
#include "antag_training_blob.dm"
#include "antag_training_bloodsucker.dm"
#include "antag_training_camera.dm"
#include "antag_training_changeling.dm"
#include "antag_training_clockcult.dm"
#include "antag_training_core.dm"
#include "antag_training_creatures.dm"
#include "antag_training_crews.dm"
#include "antag_training_cult.dm"
#include "antag_training_devil.dm"
#include "antag_training_disease.dm"
#include "antag_training_exercises.dm"
#include "antag_training_exercises_atmos.dm"
#include "antag_training_exercises_core.dm"
#include "antag_training_exercises_dark.dm"
#include "antag_training_exercises_engineering.dm"
#include "antag_training_exercises_eva.dm"
#include "antag_training_exercises_robotics.dm"
#include "antag_training_exercises_security.dm"
#include "antag_training_gang.dm"
#include "antag_training_ghost_chats.dm"
#include "antag_training_hardening.dm"
#include "antag_training_hatred.dm"
#include "antag_training_heretic_duel.dm"
#include "antag_training_hk47.dm"
#include "airalarm_mode_cutoff.dm"
#include "airalarm_thresholds.dm"
#include "antag_training_hub.dm"
#include "antag_training_hub_lobby.dm"
#include "antag_training_hub_pads.dm"
#include "antag_training_isolation.dm"
#include "antag_training_jaunt.dm"
#include "antag_training_malf.dm"
#include "antag_training_nightmare.dm"
#include "antag_training_ninja.dm"
#include "antag_training_nukeop.dm"
#include "antag_training_revenant.dm"
#include "antag_training_revolution.dm"
#include "antag_training_role.dm"
#include "antag_training_roles.dm"
#include "antag_training_scenario.dm"
#include "antag_training_sector_atmos.dm"
#include "antag_training_sector_dark.dm"
#include "antag_training_sector_engineering.dm"
#include "antag_training_sector_eva.dm"
#include "antag_training_sector_layout.dm"
#include "antag_training_sector_mechanics.dm"
#include "antag_training_sector_robotics.dm"
#include "antag_training_sector_station.dm"
#include "antag_training_sectors.dm"
#include "antag_training_slaughter.dm"
#include "antag_training_space_dragon.dm"
#include "antag_training_squad.dm"
#include "antag_training_stand.dm"
#include "antag_training_station_leaks.dm"
#include "antag_training_style.dm"
#include "antag_training_swarmer.dm"
#include "antag_training_targets.dm"
#include "antag_training_terror_spider.dm"
#include "antag_training_traitor.dm"
#include "antag_training_wizard.dm"
#include "antag_training_xeno.dm"
#include "antag_training_zombie.dm"
#include "arcade_prizes.dm"
#include "arcade_snake.dm"
#include "area_power_channel_filter.dm"
#include "armor_declarations.dm"
#include "atmos_breach_containment.dm"
#include "atmos_engineering_fixes.dm"
#include "atmos_exposure_consumers.dm"
#include "atmos_frozen_vapor_pin.dm"
#include "atmos_gas_propagation.dm"
#include "atmos_high_pressure_pile.dm"
#include "atmos_load_wakes.dm"
#include "atmos_lobby_settling.dm"
#include "atmos_miner_idle.dm"
#include "atmos_native.dm"
#include "atmos_pass_memos.dm"
#include "atmos_performance.dm"
#include "atmos_pipe_blind_wake.dm"
#include "atmos_superconduction.dm"
#include "atmos_planetary_churn.dm"
#include "atmos_saturation_valve.dm"
#include "atmos_sleeping_edges.dm"
#include "atmos_fire_gate.dm"
#include "atmos_speed_lever.dm"
#include "atmos_station_air_paths.dm"
#include "atmos_turf_phase_gates.dm"
#include "atmos_vector_reductions.dm"
#include "atmos_he_pipe_sleep.dm"
#include "atmos_idle_churn.dm"
#include "canister_valve.dm"
#include "atmos_zone_walk.dm"
#include "atmos_sprite_states.dm"
#include "atmos_pipe_paint.dm"
#include "atmos_pipenet_rebuild.dm"
#include "atmos_gas_balance.dm"
#include "atmos_handbook.dm"
#include "atom_colour_matrix_alpha.dm"
#include "atoms_initialize_overlap.dm"
#include "firelock_alarm.dm"
#include "rpd_fixes.dm"
#include "window_airbag.dm"
#include "bespoke_id.dm"
#include "binary_insert.dm"
#include "bitrunning.dm"
#include "bitrunning_avatar_disconnect.dm"
#include "blackmesa_hecu_sleeper_damage.dm"
#include "blob_multiz.dm"
#include "blood_brothers.dm"
#include "blood_brothers_bond.dm"
#include "blood_brothers_capstones.dm"
#include "blood_brothers_counterplay.dm"
#include "blood_brothers_oaths.dm"
#include "blood_brothers_oaths_a.dm"
#include "blood_brothers_oaths_b.dm"
#include "blood_brothers_oaths_c.dm"
#include "blood_brothers_training.dm"
#include "blood_brothers_ui.dm"
#include "blood_groups.dm"
#include "blood_mind_reference.dm"
#include "bodybag_open_sprite.dm"
// #include "bloody_footprints.dm"
// #include "breath.dm"
#include "bodypart_leg_layers.dm"
#include "brig_assistant_console.dm"
#include "buckle_refusal_and_hecu_visor.dm"
#include "bugreport_fixes_2026_10.dm"
#include "bugreports_2026_11.dm"
#include "byond_list_references.dm"
#include "byond_native_helpers.dm"
// #include "card_mismatch.dm"
#include "carbon_limb_cache_offset.dm"
#include "carry_throw.dm"
#include "centcom_roundstart_active_turfs.dm"
#include "chain_pull_through_space.dm"
#include "changelog_archive.dm"
#include "character_preview_bounds.dm"
#include "character_profile_performance.dm"
#include "chat_history_save_offer.dm"
#include "chat_legacy_output.dm"
#include "chat_member_badges.dm"
#include "chat_speech_fx.dm"
#include "chem_dispenser_payload.dm"
#include "client_connect_probe.dm"
#include "climbing_hook.dm"
#include "cloak_concealment.dm"
#include "connect_probe_attribution.dm"
#include "roundstart_handoff_probe.dm"
#include "title_splash_icon.dm"
#include "memory_jump_detector.dm"
#include "nondatum_ledger.dm"
#include "bank_transaction_history.dm"
// #include "combat.dm"
#include "component_tests.dm"
// #include "connect_loc.dm"
// #include "confusion.dm"
// #include "crayons.dm"
#include "context_menu.dm"
#include "context_menu_ghost.dm"
#include "create_and_destroy.dm"
#include "crew_manifest_heads.dm"
#include "cryo_objective_reselect.dm"
#include "custom_emote_panel.dm"
#include "custom_portal_station.dm"
#include "cybernetic_implants_balance.dm"
// #include "designs.dm"
#include "democracy.dm"
#include "director.dm"
#include "director_role_guards.dm"
// Bluemoon ADD
#include "donator_database.dm"
#include "doomsday_device.dm"
#include "door_timer_airlock.dm"
#include "dual_arm_implant.dm"
#include "dual_leg_implant.dm"
#include "gorilla_mauler_stack.dm"
#include "dynamic_ruleset_sanity.dm"
#include "echolocation.dm"
// #include "egg_glands.dm"
#include "organ_manipulation_replacement.dm"
// #include "dynamic_ruleset_sanity.dm"
#include "economy_admin.dm"
#include "economy_audit.dm"
#include "economy_cargo.dm"
#include "economy_catalog.dm"
#include "economy_conservation.dm"
#include "economy_contraband.dm"
#include "economy_contracts.dm"
#include "economy_contracts_audit.dm"
#include "economy_contracts_board.dm"
#include "economy_debt_quirk.dm"
#include "economy_departments.dm"
#include "economy_effects.dm"
#include "economy_engineering.dm"
#include "economy_events.dm"
#include "economy_exports.dm"
#include "economy_farm_caps.dm"
#include "economy_icons.dm"
#include "economy_insider.dm"
#include "economy_ledger.dm"
#include "economy_management.dm"
#include "economy_market.dm"
#include "economy_market_links.dm"
#include "economy_medical.dm"
#include "economy_news.dm"
#include "economy_objectives.dm"
#include "economy_offers.dm"
#include "economy_partners.dm"
#include "economy_payroll.dm"
#include "economy_perf.dm"
#include "economy_procurement.dm"
#include "economy_persistence.dm"
#include "economy_personal.dm"
#include "economy_register.dm"
#include "economy_relay.dm"
#include "economy_roomservice.dm"
#include "economy_science.dm"
#include "economy_security.dm"
#include "economy_service.dm"
#include "economy_settings.dm"
#include "economy_simulation.dm"
#include "economy_sinks.dm"
#include "economy_skimmer.dm"
#include "economy_sounds.dm"
#include "economy_stocks.dm"
#include "economy_texts.dm"
#include "economy_trading.dm"
#include "economy_ui_audit.dm"
#include "economy_ui_budget.dm"
#include "economy_ui_cargo.dm"
#include "economy_ui_machines.dm"
#include "economy_ui_stocks.dm"
#include "economy_ui_treasury.dm"
#include "economy_ui_wallet.dm"
#include "economy_vending.dm"
#include "economy_work.dm"
#include "emergency_shuttle_registration.dm"
#include "emissive_offset.dm"
// #include "emoting.dm"
#include "estrous_quirk_heat_tick.dm"
#include "event_ports.dm"
#include "eye_blur_filters.dm"
#include "eye_blur_ticks.dm"
#include "families.dm"
#include "fishing_throwbonus_windup.dm"
#include "flamethrower_fuel.dm"
#include "flat_icon_static.dm"
#include "foam_performance.dm"
#include "foam_spread_limits.dm"
// #include "food_edibility_check.dm"
#include "gas_mixture_parser.dm"
#include "gc_harddel_defer.dm"
#include "gc_rewrite.dm"
#include "ghost_follow_link_identity.dm"
#include "gun_canceled_fire.dm"
#include "hair_style_picker_cache.dm"
#include "healium_nerf.dm"
#include "harddel_round_10417.dm"
#include "harddel_round_9813.dm"
#include "harddel_round_9824.dm"
#include "harddel_round_9827.dm"
#include "harddel_round_9832.dm"
#include "harddel_round_9860.dm"
#include "heavy_callbacks_split.dm"
#include "heavy_stomp_weightless.dm"
#include "heretic_action_buttons.dm"
#include "heretic_ash_lantern.dm"
#include "heretic_comfort_tails.dm"
#include "heretic_core_ritual.dm"
#include "heretic_dusk.dm"
#include "heretic_dusk_flexibility.dm"
#include "heretic_dusk_hud_comfort.dm"
#include "heretic_dusk_play_comfort.dm"
#include "heretic_dusk_review_fix.dm"
#include "heretic_evolution.dm"
#include "heretic_hammer.dm"
#include "heretic_lead.dm"
#include "heretic_lead_drum_comfort.dm"
#include "heretic_lead_fx.dm"
#include "heretic_lead_review_fix.dm"
#include "heretic_lead_school_comfort.dm"
#include "heretic_path_lessons.dm"
#include "heretic_plague.dm"
#include "heretic_plague_abilities.dm"
#include "heretic_plague_ascension.dm"
#include "heretic_plague_fever_lure.dm"
#include "heretic_plague_lesson.dm"
#include "heretic_plague_powers.dm"
#include "heretic_plague_visuals.dm"
#include "heretic_rite_reservation.dm"
#include "heretic_robe_armor.dm"
#include "heretic_role_exit.dm"
#include "heretic_side_lore.dm"
#include "heretic_side_ranged.dm"
#include "heretic_sounds.dm"
#include "heretic_subpaths.dm"
#include "hilbert_room_slices.dm"
#include "hitscan_beam_effects.dm"
#include "hitscan_substep_skip.dm"
#include "hk_droids_chassis.dm"
#include "hk_droids_contracts.dm"
#include "hk_droids_emp.dm"
#include "hk_droids_factory.dm"
#include "hk_droids_hk47.dm"
#include "hk_droids_hk47_arsenal.dm"
#include "hk_droids_hk47_status.dm"
#include "hk_droids_hk50.dm"
#include "hk_droids_hk50_servant.dm"
#include "hk_droids_hk51.dm"
#include "hk_droids_loyalty.dm"
#include "hk_droids_rifle.dm"
#include "hk_droids_terminal.dm"
#include "hk_droids_voice.dm"
#include "holofan_charge.dm"
#include "hostile_ai_horde_perf.dm"
#include "hud_plane_group_show.dm"
#include "hud_sparse_images.dm"
#include "human_life_perf.dm"
#include "immovable_rod_cleanup.dm"
#include "implant_emp.dm"
// #include "greyscale_config.dm"
#include "heretic_knowledge.dm"
#include "antag_training.dm"
#include "heretic_metashop.dm"
#include "metashop_station_trait.dm"
#include "heretic_passives.dm"
#include "heretic_innates.dm"
#include "heretic_rituals.dm"
#include "heretic_ritual_rules.dm"
#include "heretic_crucible.dm"
#include "heretic_hunt_claim.dm"
#include "heretic_regressions.dm"
#include "heretic_review_echo_blood_glass.dm"
#include "heretic_review_oldpaths.dm"
#include "heretic_review_tide_lock_cosmic.dm"
#include "heretic_combat.dm"
#include "heretic_containment.dm"
#include "heretic_craft.dm"
#include "heretic_nonlethal.dm"
#include "heretic_gameplay.dm"
#include "heretic_engagement.dm"
#include "heretic_flesh.dm"
#include "heretic_blade.dm"
#include "heretic_ash.dm"
#include "heretic_void.dm"
#include "heretic_moon.dm"
#include "heretic_cosmic.dm"
#include "heretic_lock.dm"
#include "heretic_tide.dm"
#include "heretic_glass.dm"
#include "heretic_log_regressions.dm"
#include "heretic_blood.dm"
#include "heretic_echo.dm"
#include "heretic_sand.dm"
#include "heretic_sky.dm"
#include "heretic_spirit.dm"
#include "heretic_dance.dm"
#include "heretic_wax.dm"
#include "heretic_new_paths.dm"
#include "heretic_books.dm"
#include "heretic_codex.dm"
#include "heretic_progression.dm"
#include "heretic_mansus.dm"
#include "heretic_pocket.dm"
#include "heretic_oldpath_doors.dm"
#include "heretic_feedback.dm"
#include "heretic_fin_alerts.dm"
#include "heretic_fin_ascension.dm"
#include "heretic_fin_sets.dm"
#include "heretic_fin_mansus.dm"
#include "heretic_fin_sharedfx.dm"
#include "heretic_fin_actions.dm"
#include "heretic_capture_feedback.dm"
#include "heretic_antimagic.dm"
#include "heretic_rust.dm"
#include "heretic_rust_ascension.dm"
#include "heretic_preparation.dm"
#include "heretic_onboarding.dm"
#include "inducer_magazine.dm"
#include "integrated_circuit_list_refs.dm"
#include "interaction_contained_mobs.dm"
#include "interaction_menu_payload.dm"
#include "necropolis_curse.dm"
#include "heretic_visuals.dm"
#include "heretic_influence_schedule.dm"
#include "heretic_veil_crystal.dm"
#include "heretic_ascension.dm"
#include "heretic_ascension_vfx.dm"
#include "heretic_ascension_base.dm"
#include "heretic_deeds.dm"
#include "heretic_deeds_paths_a.dm"
#include "heretic_deeds_paths_b.dm"
#include "heretic_targeting.dm"
#include "heretic_deeds_paths_c.dm"
#include "heretic_deeds_paths_d.dm"
// #include "holidays.dm"
#include "hydroponics_breeding.dm"
// #include "hydroponics_harvest.dm"
#include "jetpack_thrust.dm"
// #include "keybinding_init.dm"
#include "join_render_cost.dm"
#include "jps_pathfinding.dm"
#include "keybindings_mouse_buttons.dm"
#include "keybindings_stuck_keys.dm"
#include "kinetic_accelerator_modkits.dm"
// #include "language_transfer.dm"
#include "latejoin_fallback.dm"
#include "lewd_summon.dm"
#include "library_tgui.dm"
#include "lighting.dm"
#include "lighting_build_scope.dm"
#include "lighting_deferred_destroy.dm"
#include "lighting_deferred_init.dm"
#include "lighting_matrix_grid.dm"
#include "lighting_object_var_diet.dm"
#include "lighting_teardown.dm"
#include "lighting_update_queue.dm"
#include "loadout_ckey_id.dm"
#include "loadout_polychromic_colors.dm"
#include "maptext_surface_budget.dm"
#include "icon_cache_ref_reuse.dm"
#include "light_range_cap.dm"
#include "airalarm_danger_read.dm"
#include "area_power_signal.dm"
#include "area_tracking.dm"
#include "cleanable_decal_turf_cap.dm"
#include "cleanable_decals_tracking.dm"
#include "clockwork_power.dm"
#include "login_path_async_audit.dm"
#include "logout_client_holders.dm"
#include "logs1006_fixes.dm"
#include "lighting_performance.dm"
#include "machine_disassembly.dm"
#include "machinery_idle_sleep.dm"
#include "machinery_optimization.dm"
#include "mail_gc.dm"
#include "mc_pacing.dm"
#include "mapload_space_verification.dm"	// BLUEMOON EDIT: Invalid Space Turfs
#include "mapping.dm"						// BLUEMOON EDIT: Invalid Space Turfs
#include "mc_state.dm"
#include "medical_wounds.dm"
#include "megafauna_drake_mech.dm"
#include "megafauna_multiz.dm"
#include "merge_type.dm"
// #include "metabolizing.dm"
#include "microfusion_disabler.dm"
#include "militech_optics_node.dm"
#include "minesweeper.dm"
#include "minimap_feature_cache.dm"
#include "minor_incidents_crew.dm"
#include "minor_incidents_engineering.dm"
#include "minor_incidents_outside.dm"
#include "minor_incidents_paperwork.dm"
#include "minor_incidents_service.dm"
#include "mob_elements.dm"
#include "mob_logout_signal.dm"
#include "multiz_ai_floor_controls.dm"
#include "multiz_camera_console_floors.dm"
#include "multiz_camera_popup_lighting.dm"
#include "multiz_crew_monitor.dm"
#include "multiz_eye_floor_filters.dm"
#include "multiz_hud_eye_signal.dm"
#include "multiz_item_plane.dm"
#include "multiz_look_vertically.dm"
#include "multiz_lower_floor_fullbright.dm"
#include "multiz_movement.dm"
#include "multiz_navigation.dm"
#include "multiz_new_level_planes.dm"
#include "multiz_ntnet_relay.dm"
#include "multiz_observer_eye.dm"
#include "multiz_popup_group.dm"
#include "multiz_radio_levels.dm"
#include "multiz_render_graph.dm"
#include "multiz_simplemob_climb.dm"
#include "multiz_station_transparent_space.dm"
#include "multiz_ventcrawl.dm"
#include "mod_suit_fixes.dm"
#include "nail_polish.dm"
#include "modular_map_loader.dm" //SPLURT EDIT
#include "monowire_garrote.dm"
#include "monowire_shield.dm"
#include "nightshift.dm"
#include "northstar.dm"
#include "ntnet_responses.dm"
// #include "ntnetwork_tests.dm"
// #include "outfit_sanity.dm"
#include "observer_from_lobby.dm"
#include "orbital_shuttle_console_ref.dm"
#include "outfit_stack_pockets.dm"
#include "outside_mc_tick_limit.dm"
#include "overlay_lighting_floor.dm"
// #include "pills.dm"
// #include "plantgrowth_tests.dm"
#include "perf_log_columns.dm"
#include "ping_diagnostics_rows.dm"
#include "plane_master_backdrop.dm"
#include "plant_dna_manipulator.dm"
#include "player_report_regressions.dm"
#include "plumbing_ducts.dm"
#include "pool_tile_placement.dm"
#include "pool_water_hazards.dm"
#include "portal_toys_cleanup.dm"
#include "preferences_persistent_scars.dm"
#include "preferences_preview_yield.dm"
#include "preferences_savefile_cost.dm"
#include "process_memory.dm"
#include "progressbar_deleted_target.dm"
#include "projectiles.dm"
#include "pull_layer_ordering.dm"
#include "qareen_chalk.dm"
#include "radio_job_classes.dm"
#include "weather.dm"
#include "weather_datum_lifecycle.dm"
#include "weather_multiz_areas.dm"
#include "weather_overlay_cache.dm"
// #include "rcd.dm"
#include "reagent_id_typos.dm"
// #include "reagent_mod_expose.dm"
// #include "reagent_mod_procs.dm"
#include "reagent_recipe_collisions.dm"
#include "recursive_hotpaths.dm"
#include "refactor_changeturf.dm"
#include "refactor_living.dm"
#include "refactor_linda.dm"
#include "refactor_turfside.dm"
#include "reinforced_plating.dm"
#include "resist.dm"
#include "resize_health_hud.dm"
#include "resource_host_probe.dm"
#include "riding_mount_and_vehicle_limits.dm"
#include "riot_shield_implant.dm"
#include "round_10458_10462_runtimes.dm"
#include "round_10463_10470_runtimes.dm"
#include "round_10466_runtimes.dm"
#include "round_10469_10474_fixes.dm"
#include "round_10471_runtimes.dm"
#include "round_10476_fixes.dm"
#include "round_10483_10486_fixes.dm"
#include "round_10543_10547_fixes.dm"
#include "roundtype_rotation.dm"
#include "runechat_display.dm"
#include "runechat_fx.dm"
#include "runechat_measure_refs.dm"
#include "runechat_sanity.dm"
#include "runtime_floods_2026_11.dm"
#include "runtime_null_guards.dm"
// #include "say.dm"
#include "runtimes_2026_11_22_misc.dm"
#include "say_input_encoding.dm"
#include "sandevistan.dm"
#include "sealed_vehicle_occupants.dm"
#include "secret_satchel_pool_cap.dm"
// #include "security_officer_distribution.dm"
// #include "serving_tray.dm"
#include "shared_list_diet.dm"
#include "shuttle_dock_state.dm"
#include "shuttle_move_atmos_exposure.dm"
#include "sight_equipment_recalc.dm"
#include "signal_teardown.dm"
// #include "siunit.dm"
#include "slippery_worn_items.dm"
#include "sort_tim.dm"
#include "sound_file_formats.dm"
#include "space_cleaner_gentle.dm"
#include "space_ruin_planetary_turfs.dm"
#include "space_wind_effect.dm"
#include "spatial_grid.dm"
#include "spawn_humans.dm"
#include "spawn_mobs.dm"
#include "spawners_menu.dm"
#include "species_worn_icons.dm"
#include "speech_manner.dm"
#include "spritesheet_asset_snapshot.dm"
#include "spritesheet_batched.dm"
#include "starlight_queue.dm"
#include "startup_bootstrap.dm"
#include "station_cave_generator_seal.dm"
#include "station_incidents.dm"
#include "station_map_equipment.dm"
#include "station_rock_meteors.dm"
#include "station_trait_hangover.dm"
// #include "species_whitelists.dm"
// #include "stomach.dm"
#include "statpanel_mc_tab.dm"
#include "storage_plane.dm"
// #include "strippable.dm"
#include "string_tree_anchors.dm"
#include "strippable_hands_gate.dm"
#include "subsystem_init.dm"
#include "surgeries.dm"
#include "supporting_tail.dm"
#include "synthcorrupt_emitter.dm"
#include "tank_idle_sleep.dm"
#include "teleporters.dm"
#include "terror_spider_venom.dm"
#include "tgui_create_message.dm"
#include "tgui_dev_asset_url.dm"
#include "tgui_input_open_failure.dm"
#include "tgui_oversized_payload.dm"
#include "tgui_partial_update_dedupe.dm"
#include "tgui_pool_silent_client.dm"
#include "tgui_preview_caches.dm"
#include "tgui_security.dm"
#include "tick_spike_sched_probe.dm"
#include "timer_sanity.dm"
#include "timestop_hud_restore.dm"
#include "turf_change_before_init.dm"
#include "turf_flags.dm"
#include "turf_reservation_flag.dm"
#include "ui_numeric_exploits.dm"
#include "unit_test.dm"
#include "vanguard_mission_remains.dm"
#include "vanguard_start_landmark.dm"
#include "vending_product_enumeration.dm"
#include "vending_stock_keys.dm"
#include "verb_manager.dm"
#include "verb_proc_ids.dm"
#include "viewport_fit_queue.dm"
#include "voidwalker.dm"
#include "world_topic_security.dm"
// #include "wizard.dm"

/// CIT TESTS
#include "character_saving.dm"

/// SANDSTORM TESTS
#include "interactions.dm" //No regrets

#ifdef REFERENCE_TRACKING_DEBUG //Don't try and parse this file if ref tracking isn't turned on. IE: don't parse ref tracking please mr linter
#include "find_reference_sanity.dm"
#endif

/// BLUEMOON TESTS
#include "admin_log_viewer.dm"
#include "staff_href_security.dm"
#include "staff_ban_security.dm"
#include "staff_sound_security.dm"
#include "player_ticket_security.dm"
#include "dependency_transport_security.dm"
#include "login_ban_security.dm"
#include "atom_hud_membership.dm"
#include "atom_hud_perf.dm"
#include "atom_hud_z_groups.dm"
#include "atmos_excited_group_lifecycle.dm"
#include "atmos_pump_solver.dm"
#include "atmos_vacuum_exception.dm"

#include "auto_cryo.dm"
#include "bad_defines_defined.dm"
#include "bot_path_hud.dm"
#include "bugfix_coverage.dm"
#include "bugreports_2026_07.dm"
#include "bugreports_2026_08.dm"
#include "camera_photo_probe.dm"
#include "can_inject_clothing.dm"
#include "director_beat_cost.dm"
#include "director_crew_relief.dm"
#include "director_vacancies.dm"
#include "disposal_bin.dm"
#include "disposal_holder.dm"
#include "drink_icon_states.dm"
#include "effect_system_cleanup.dm"
#include "fov_hearers.dm"
#include "gc_refcount.dm"
#include "pet_capsule_recall.dm"
#include "ghost_role_limbs.dm"
#include "gravity_deferred_update.dm"
#include "manifest_photo_deferred.dm"
#include "nameless_identity.dm"
#include "meteor_satellite_registry.dm"
#include "meteor_impact.dm"
#include "newscaster_alert_gate.dm"
#include "nutriment_health_update.dm"
#include "drunk_mood_event.dm"
#include "harddel_cleanup.dm"
#include "harddel_xenobio_10151.dm"
#include "harddel_round_10466.dm"
#include "harddel_round_10634.dm"
#include "dangling_reference_guards.dm"
#include "data_hud_offset_cache.dm"
#include "healthdoll_memo.dm"
#include "flick_view_animations.dm"
#include "heal_noop_updates.dm"
#include "id_card_examine_icon.dm"
#include "vitals_reader_redraw.dm"
#include "vote_custom_text.dm"
#include "vote_player_start.dm"
#include "vox_announcement_preload.dm"
#include "vox_balance.dm"
// Bluemoon ADD
#include "../../../modular_bluemoon/code/modules/food_and_drinks/food/vox_diet_tests.dm"
// Bluemoon ADD
#include "../../../modular_bluemoon/code/modules/mob/dead/new_player/sprite_accesories/vox_facial_hair_tests.dm"
// Bluemoon ADD
#include "../../../modular_bluemoon/code/modules/mob/living/carbon/human/vox_claw_tests.dm"
// Bluemoon ADD
#include "../../../modular_bluemoon/code/modules/mob/living/carbon/human/vox_emote_tests.dm"
// Bluemoon ADD
#include "../../../modular_bluemoon/code/modules/surgery/vox_tail_tests.dm"
#include "wizard_event_costs.dm"
#include "hud_screen_lifecycle.dm"
#include "icon_alloc_guard.dm"
#include "keybindings_idle_move_delay.dm"
#include "mob_population_perf.dm"
#include "mob_update_cascade.dm"
#include "moth_food.dm"
#include "movement_glide_math.dm"
#include "movement_fractional.dm"
#include "movement_probe_math.dm"
#include "movement_weight_slowdown.dm"
#include "turf_enter_checks.dm"
#include "turf_exit_checks.dm"
#include "objective_completion.dm"
#include "prod_round_9832.dm"
#include "round_9752_regressions.dm"
#include "round_10137_review_fixes.dm"
#include "round_10137_review_fixes_b.dm"
#include "round_10194_10199_fixes.dm"
#include "round_10342_10351_fixes.dm"
#include "round_10308_fixes.dm"
#include "round_10203_10208_fixes.dm"
#include "round_10211_fixes.dm"
#include "round_10150_regressions.dm"
#include "warnfail_context.dm"
#include "runtime_guards.dm"
#include "hallucination_stationmessage.dm"
#include "hilbert_hotel.dm"
#include "hilbert_hotel_lighting.dm"
#include "hilbert_abort_cleanup.dm"
#include "hilbert_sphere_release.dm"
#include "holodeck_copy_isolation.dm"
#include "memory_leak_limits.dm"
#include "human_mob_gc.dm"
#include "observer_reenter_race.dm"
#include "join_shift.dm"
#include "jukebox_catchup_offset.dm"
#include "jukebox_component_fixes.dm"
#include "jukebox_import.dm"
#include "jukebox_send_range.dm"
#include "personal_music_box.dm"
#include "stationroom_landmark.dm"
#include "latex_lockable.dm"
#include "mecha_leg_overload.dm"
#include "parallax_position.dm"
#include "parallax_profiles.dm"
#include "parallax_stack_scene.dm"
#include "perf_cross_ports.dm"
#include "perf_optimizations.dm"
#include "perf_pass_non_atmos.dm"
#include "ping_diagnostics_batch.dm"
#include "ping_diagnostics_datum.dm"
#include "ping_diagnostics_host.dm"
#include "ping_diagnostics_math.dm"
#include "ping_diagnostics_ui.dm"
#include "ping_diagnostics_wiring.dm"
#include "ping_measurement.dm"
#include "player_reports_2026_09_30.dm"
#include "player_reports_september.dm"
#include "playsound_no_listeners.dm"
#include "sound_echo_cache.dm"
#include "phobia_preference.dm"
#include "psychosis_pools.dm"
#include "player_save_json.dm"
#include "preferences_preview_performance.dm"
#include "preferences_render_caches.dm"
#include "preferences_test_fixture.dm"
#include "round_10294_profile_icon_benchmark.dm"
#include "preferences_save_deferral.dm"
#include "preferences_single_pref_coalescing.dm"
#include "preview_pooled_dummies.dm"
#include "image_leak_audit.dm"
#include "radiation_contamination.dm"
#include "radiation_storm_station.dm"
#include "round_10325_performance.dm"
#include "rtt_window.dm"
#include "screen_gc.dm"
#include "shapeshift_gc.dm"
#include "simple_animal_buckets.dm"
#include "simple_animal_icon_states.dm"
#include "simple_animal_nanotrasen_del_on_death.dm"
#include "astro_sensor.dm"
#include "space_sectors.dm"
#include "space_weather_effects.dm"
#include "space_weather_graveyard.dm"
#include "space_weather_phases.dm"
#include "species_prefs_lifecycle.dm"
#include "spirit_regressions.dm"
#include "statpanel_listedturf.dm"
#include "status_tab_suit_readouts.dm"
#include "ssmobs_optimization.dm"
#include "hostile_ai_baseline.dm"
#include "ai_behavior_scenarios.dm"
#include "ai_benchmark.dm"
#include "ai_mob_arena.dm"
#include "ai_controller_scheduler.dm"
#include "ai_adapter.dm"
#include "ai_blackboard_release.dm"
#include "ai_body_block.dm"
#include "ai_boss_selector.dm"
#include "ai_chokepoint_ambush.dm"
#include "ai_dead_pawn.dm"
#include "ai_legacy_clusters.dm"
#include "ai_legacy_finish.dm"
#include "ai_movement_hybrid.dm"
#include "ai_pack_encircle.dm"
#include "ai_spatial_targets.dm"
#include "ai_specialists.dm"
#include "ai_tactical_approach.dm"
#include "ai_tactics.dm"
#include "ai_targeting.dm"
#include "simple_animal_environment_gate.dm"
#include "singularity_containment.dm"
#include "slime_ai.dm"
#include "ssobj_idle_processing.dm"
#include "proximity_monitor.dm"
#include "sign_types.dm"
#include "sol_inspection.dm"
#include "sol_inspection_shuttle.dm"
#include "supermatter_gas_response.dm"
#include "tattoo_system.dm"
#include "techweb_copy.dm"
#include "techweb_machine_initialization.dm"
#include "theft_target_selection.dm"
#include "tick_spike_recorder.dm"
#include "tile_pipe_placement.dm"
#include "timestop_illusion.dm"
#include "transport.dm"
#include "turret_target_cache.dm"
#include "update_icon_short_circuit.dm"
#include "vent_label_numbering.dm"
#include "weeds_growth.dm"
#include "zclear_pool.dm"
#include "zclear_protections.dm"
#include "zclear_wipe_order.dm"


#ifdef AI_BEHAVIOR_SCENE_BENCH
TEST_FOCUS(/datum/unit_test/ai_behavior_scenes)
#endif

#ifdef AI_HEADLESS_BENCH
TEST_FOCUS(/datum/unit_test/ai_benchmark_baseline)
#endif

#ifdef AI_MOB_ARENA_BENCH
TEST_FOCUS(/datum/unit_test/ai_mob_arena_benchmark)
#endif

#ifdef AI_MOB_PERF_REGRESSION
TEST_FOCUS(/datum/unit_test/projectile_elapsed_time_catchup)
TEST_FOCUS(/datum/unit_test/projectile_pattern_overload_delay)
TEST_FOCUS(/datum/unit_test/hitby_signal_qdel_safe)
TEST_FOCUS(/datum/unit_test/projectile_scheduler_fair_admission)
TEST_FOCUS(/datum/unit_test/projectile_elapsed_catchup_collision)
TEST_FOCUS(/datum/unit_test/pellet_cloud_logs_one_projectile)
TEST_FOCUS(/datum/unit_test/projectile_destroy_releases_combat_refs)
TEST_FOCUS(/datum/unit_test/projectile_qdeleted_combat_refs_clear_while_queued)
TEST_FOCUS(/datum/unit_test/weather_population_scan_resumes)
TEST_FOCUS(/datum/unit_test/ai_adapter_qdeleted_target_clears_legacy_refs)
TEST_FOCUS(/datum/unit_test/ai_targeting_corner_pursuit_memory)
TEST_FOCUS(/datum/unit_test/ai_hostile_grudge_follows_mind_transfer)
TEST_FOCUS(/datum/unit_test/ai_hybrid_distant_open_target_starts_direct)
TEST_FOCUS(/datum/unit_test/ai_hybrid_direct_to_jps_switch)
TEST_FOCUS(/datum/unit_test/ai_hybrid_direct_retries_mob_blocker)
TEST_FOCUS(/datum/unit_test/ai_hybrid_congestion_retargets_relevant_enemy)
TEST_FOCUS(/datum/unit_test/ai_tactics_safe_firing_lane)
TEST_FOCUS(/datum/unit_test/ai_ranged_seated_corpse_blocks_lane)
TEST_FOCUS(/datum/unit_test/ai_ranged_diagonal_wall_lane)
TEST_FOCUS(/datum/unit_test/ai_nanotrasen_rechecks_friendly_fire)
TEST_FOCUS(/datum/unit_test/ai_ranged_rechecks_line_of_sight)
TEST_FOCUS(/datum/unit_test/ai_buckled_pawn_requests_unbuckle_on_cooldown)
TEST_FOCUS(/datum/unit_test/ai_body_block_clears_seated_corpse)
TEST_FOCUS(/datum/unit_test/ai_body_block_barricade_attempt_budget)
TEST_FOCUS(/datum/unit_test/ai_targets_occupied_mecha)
TEST_FOCUS(/datum/unit_test/ai_ignores_empty_mecha)
TEST_FOCUS(/datum/unit_test/ai_inteq_space_pathing_capability)
TEST_FOCUS(/datum/unit_test/ai_hybrid_controller_path_budget)
TEST_FOCUS(/datum/unit_test/ai_pirate_tactical_atmosphere_gate)
TEST_FOCUS(/datum/unit_test/ai_unreachable_route_releases_target)
TEST_FOCUS(/datum/unit_test/ai_watcher_can_pursue_across_lava)
TEST_FOCUS(/datum/unit_test/patient_machine_idle_sleep)
TEST_FOCUS(/datum/unit_test/cleanbot_combined_scan_keeps_category_priority)
TEST_FOCUS(/datum/unit_test/cleanbot_combined_scan_keeps_adjacent_priority)
TEST_FOCUS(/datum/unit_test/cleanbot_grid_ground_target_lifecycle)
TEST_FOCUS(/datum/unit_test/cleanbot_small_candidate_filter_preserves_view_los)
TEST_FOCUS(/datum/unit_test/cleanbot_indexed_view_filter_preserves_priority)
TEST_FOCUS(/datum/unit_test/cleanbot_failed_path_search_has_cooldown)
TEST_FOCUS(/datum/unit_test/floorbot_failed_path_search_has_cooldown)
#endif

#ifdef PLAYER_SAVE_TESTS
TEST_FOCUS(/datum/unit_test/preferences_save_deferral)
TEST_FOCUS(/datum/unit_test/species_prefs_load_reuses_matching_datum)
TEST_FOCUS(/datum/unit_test/player_save_json)
TEST_FOCUS(/datum/unit_test/preferences_save_character_flushes_single_prefs)
TEST_FOCUS(/datum/unit_test/preferences_single_pref_lazy_waits_for_flush)
TEST_FOCUS(/datum/unit_test/preferences_persistent_scars_save_only_on_change)
TEST_FOCUS(/datum/unit_test/character_saving)
TEST_FOCUS(/datum/unit_test/metadollar_refresh_recovers_legacy_balance)
TEST_FOCUS(/datum/unit_test/preferences_single_pref_absorb)
TEST_FOCUS(/datum/unit_test/preferences_single_pref_defer_decision)
TEST_FOCUS(/datum/unit_test/preferences_single_pref_deferral)
TEST_FOCUS(/datum/unit_test/preferences_single_pref_reuses_full_save_queue)
TEST_FOCUS(/datum/unit_test/preferences_single_pref_flush)
TEST_FOCUS(/datum/unit_test/preferences_single_pref_var_matches_full_save)
TEST_FOCUS(/datum/unit_test/preferences_single_pref_flush_migrates_stale_file)
TEST_FOCUS(/datum/unit_test/preferences_single_pref_var_reads_variable)
TEST_FOCUS(/datum/unit_test/preferences_single_pref_keys_match_full_save)
TEST_FOCUS(/datum/unit_test/preferences_slot_names_cache)
TEST_FOCUS(/datum/unit_test/shift_invites_pref_round_trip)
TEST_FOCUS(/datum/unit_test/antag_opt_in_pref_saving)
TEST_FOCUS(/datum/unit_test/echolocation_saved_name_migration)
TEST_FOCUS(/datum/unit_test/hk47_savefile_migration_enables_role)
TEST_FOCUS(/datum/unit_test/blood_brothers_savefile_migration_enables_role)
TEST_FOCUS(/datum/unit_test/insect_accessory_colors)
TEST_FOCUS(/datum/unit_test/preferences_version_migration_preserves_modular_settings)
TEST_FOCUS(/datum/unit_test/context_menu_mode_saving)
TEST_FOCUS(/datum/unit_test/context_menu_style_saving)
TEST_FOCUS(/datum/unit_test/supporting_tail/preferences_save)
#endif

#undef PORTED_STATION_MAPS
#undef TEST_ASSERT
#undef TEST_ASSERT_EQUAL
#undef TEST_ASSERT_NOTEQUAL
//#undef TEST_FOCUS - This define is used by vscode unit test extension to pick specific unit tests to run and appended later so needs to be used out of scope here

#ifdef ECHOLOCATION_TESTS
TEST_FOCUS(/datum/unit_test/echolocation_saved_name_migration)
TEST_FOCUS(/datum/unit_test/echolocation_value)
TEST_FOCUS(/datum/unit_test/echolocation_actions_and_blindness)
TEST_FOCUS(/datum/unit_test/echolocation_can_snap_gates)
TEST_FOCUS(/datum/unit_test/echolocation_restrained_action_fallbacks)
TEST_FOCUS(/datum/unit_test/echolocation_mouth_fallbacks_and_hearing)
TEST_FOCUS(/datum/unit_test/echolocation_manual_mouth_emotes)
TEST_FOCUS(/datum/unit_test/echolocation_remove_and_transfer)
TEST_FOCUS(/datum/unit_test/echolocation_emote_signal)
TEST_FOCUS(/datum/unit_test/echolocation_generated_icons)
TEST_FOCUS(/datum/unit_test/echolocation_hazard_surfaces)
TEST_FOCUS(/datum/unit_test/echolocation_hazard_contours)
TEST_FOCUS(/datum/unit_test/echolocation_echo_boundaries)
TEST_FOCUS(/datum/unit_test/echolocation_snapshot_is_static)
TEST_FOCUS(/datum/unit_test/echolocation_directional_shape_snapshots)
TEST_FOCUS(/datum/unit_test/echolocation_monochrome_shape_grouping)
TEST_FOCUS(/datum/unit_test/echolocation_lighting_shape_filtering)
TEST_FOCUS(/datum/unit_test/echolocation_lit_fixtures)
TEST_FOCUS(/datum/unit_test/echolocation_item_echo_visibility)
TEST_FOCUS(/datum/unit_test/echolocation_typing_echo_lifecycle)
TEST_FOCUS(/datum/unit_test/echolocation_batched_echo_removal)
#endif

#endif
