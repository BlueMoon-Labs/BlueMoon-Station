///from base of atom/experience_pressure_difference(): (pressure_difference, direction, pressure_resistance_prob_delta)
#define COMSIG_MOVABLE_PRE_PRESSURE_PUSH "atom_pre_pressure_push"
	///prevents pressure movement
	#define COMSIG_MOVABLE_BLOCKS_PRESSURE (1<<0)

/// Вызывается, когда анимацию плавания нужно временно остановить и затем возобновить: (timer)
#define COMSIG_PAUSE_FLOATING_ANIM "pause_floating_anim"
/// От /datum/element/movetype_handler/on_movement_type_trait_gain: (flag, old_movement_type)
#define COMSIG_MOVETYPE_FLAG_ENABLED "movetype_flag_enabled"
/// От /datum/element/movetype_handler/on_movement_type_trait_loss: (flag, old_movement_type)
#define COMSIG_MOVETYPE_FLAG_DISABLED "movetype_flag_disabled"

#if defined(UNIT_TESTS) || defined(SPACEMAN_DMM)
/// После первого CHECK_TICK в pathfind.search(), только для тестов: (/datum/pathfind/search).
#define COMSIG_TEST_PATHFIND_AFTER_FIRST_TICK "test_pathfind_after_first_tick"
#endif
