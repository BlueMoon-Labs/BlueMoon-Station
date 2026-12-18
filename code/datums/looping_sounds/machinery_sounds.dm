/datum/looping_sound/showering
	start_sound = 'sound/machines/shower/shower_start.ogg'
	start_length = 2
	mid_sounds = list('sound/machines/shower/shower_mid1.ogg'=1,'sound/machines/shower/shower_mid2.ogg'=1,'sound/machines/shower/shower_mid3.ogg'=1)
	mid_length = 10
	end_sound = 'sound/machines/shower/shower_end.ogg'
	falloff_exponent = SOUND_FALLOFF_EXPONENT / 2
	volume = 10

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

/datum/looping_sound/supermatter
	mid_sounds = list('sound/machines/sm/supermatter1.ogg'=1,'sound/machines/sm/supermatter2.ogg'=1,'sound/machines/sm/supermatter3.ogg'=1)
	mid_length = 10
	volume = 1
	extra_range = 25
	falloff_exponent = 10
	falloff_distance = 5
	vary = TRUE

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

/datum/looping_sound/destabilized_crystal
	mid_sounds = list('sound/machines/sm/loops/delamming.ogg' = 1)
	mid_length = 60
	volume = 55
	extra_range = 15
	vary = TRUE

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

/datum/looping_sound/hypertorus
	mid_sounds = list('sound/machines/sm/supermatter1.ogg'=1,'sound/machines/sm/supermatter2.ogg'=1,'sound/machines/sm/supermatter3.ogg'=1)
	mid_length = 10
	volume = 5
	extra_range = 15
	vary = TRUE

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

/datum/looping_sound/generator
	start_sound = 'sound/machines/generator/generator_start.ogg'
	start_length = 4
	mid_sounds = list('sound/machines/generator/generator_mid1.ogg'=1, 'sound/machines/generator/generator_mid2.ogg'=1, 'sound/machines/generator/generator_mid3.ogg'=1)
	mid_length = 4
	end_sound = 'sound/machines/generator/generator_end.ogg'
	volume = 40

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////


/datum/looping_sound/deep_fryer
	start_sound = 'sound/machines/fryer/deep_fryer_immerse.ogg' //my immersions
	start_length = 10
	mid_sounds = list('sound/machines/fryer/deep_fryer_1.ogg' = 1, 'sound/machines/fryer/deep_fryer_2.ogg' = 1)
	mid_length = 2
	end_sound = 'sound/machines/fryer/deep_fryer_emerge.ogg'
	volume = 15

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////


/datum/looping_sound/grill
	mid_sounds = list('sound/machines/grill/grillsizzle.ogg' = 1)
	mid_length = 18
	volume = 50

/datum/looping_sound/oven
	mid_sounds = list('sound/machines/grill/grillsizzle.ogg' = 1)
	mid_length = 1.8 SECONDS
	volume = 15

/datum/looping_sound/boiling
	mid_sounds = list('sound/effects/bubbles.ogg' = 1)
	mid_length = 2 SECONDS
	volume = 25

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

/datum/looping_sound/deep_fryer
	mid_length = 2
	mid_sounds = list('sound/machines/fryer/deep_fryer_1.ogg' = 1, 'sound/machines/fryer/deep_fryer_2.ogg' = 1)
	volume = 30

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

/datum/looping_sound/microwave
	start_sound = 'sound/machines/microwave/microwave-start.ogg'
	start_length = 10
	mid_sounds = list('sound/machines/microwave/microwave-mid1.ogg'=10, 'sound/machines/microwave/microwave-mid2.ogg'=1)
	mid_length = 10
	end_sound = 'sound/machines/microwave/microwave-end.ogg'
	volume = 90

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// /datum/looping_sound/jackpot
// 	mid_length = 11
// 	mid_sounds = list('sound/machines/roulettejackpot.ogg')
// 	volume = 85
// 	vary = TRUE

/*
/datum/looping_sound/server
	mid_sounds = list('sound/machines/tcomms/tcomms_mid1.ogg'=1,'sound/machines/tcomms/tcomms_mid2.ogg'=1,'sound/machines/tcomms/tcomms_mid3.ogg'=1,'sound/machines/tcomms/tcomms_mid4.ogg'=1,\
										'sound/machines/tcomms/tcomms_mid5.ogg'=1,'sound/machines/tcomms/tcomms_mid6.ogg'=1,'sound/machines/tcomms/tcomms_mid7.ogg'=1)
	mid_length = 1.8 SECONDS
	extra_range = -11
	falloff_distance = 1
	falloff_exponent = 5
	volume = 50
*/
/datum/looping_sound/computer
	start_sound = 'sound/machines/computer/computer_start.ogg'
	start_length = 7.2 SECONDS
	start_volume = 10
	mid_sounds = list('sound/machines/computer/computer_mid1.ogg'=1, 'sound/machines/computer/computer_mid2.ogg'=1)
	mid_length = 1.8 SECONDS
	end_sound = 'sound/machines/computer/computer_end.ogg'
	end_volume = 10
	volume = 2
	falloff_exponent = 5 //Ultra quiet very fast
	extra_range = -12
	falloff_distance = 1 //Instant falloff after initial tile

// /datum/looping_sound/gravgen
// 	mid_sounds = list('sound/machines/gravgen/gravgen_mid1.ogg'=1,'sound/machines/gravgen/gravgen_mid2.ogg'=1,'sound/machines/gravgen/gravgen_mid3.ogg'=1,'sound/machines/gravgen/gravgen_mid4.ogg'=1,)
// 	mid_length = 1.8 SECONDS
// 	extra_range = 10
// 	volume = 70
// 	falloff_distance = 5
// 	falloff_exponent = 20

/datum/looping_sound/rbmk_reactor
	mid_length = 16
	mid_sounds = list('sound/effects/rbmk/reactor_hum.ogg' = 10)
	volume = 10

/datum/looping_sound/machine_work
	mid_sounds = list('sound/machines/computer/computer_mid1.ogg'=1)
	mid_length = 16
	end_sound = 'sound/machines/computer/computer_end.ogg'
	volume = 50
	end_volume = 100
	falloff_distance = 0
	falloff_exponent = 4 // quiet
	extra_range = -13 // 3 tiles around
	vary = TRUE

/datum/looping_sound/warping
	mid_sounds = list(
					'sound/effects/warping/warp1.ogg',
					'sound/effects/warping/warp2.ogg',
					'sound/effects/warping/warp3.ogg',
					'sound/effects/warping/warp4.ogg',
					'sound/effects/warping/warp5.ogg',
					'sound/effects/warping/warp6.ogg',
					'sound/effects/warping/warp7.ogg',
				)
	mid_length = 3 SECONDS
	volume = 50
	falloff_distance = 0
	falloff_exponent = 4 // quiet
	extra_range = -13 // 3 tiles around
	vary = TRUE

/datum/looping_sound/computer_typing
	mid_sounds = list(
					'sound/machines/computer/keyboard_clicks_1.ogg',
					'sound/machines/computer/keyboard_clicks_2.ogg',
					'sound/machines/computer/keyboard_clicks_3.ogg',
					'sound/machines/computer/keyboard_clicks_4.ogg',
					'sound/machines/computer/keyboard_clicks_5.ogg',
					'sound/machines/computer/keyboard_clicks_6.ogg',
					'sound/machines/computer/keyboard_clicks_7.ogg',
				)
	mid_length = 14
	volume = 40
	chance = 70
	falloff_distance = 0
	falloff_exponent = 4 // quiet
	extra_range = -13 // 3 tiles around
	vary = FALSE
