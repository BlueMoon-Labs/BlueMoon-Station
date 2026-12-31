//#define LOWMEMORYMODE //uncomment this to load centcom and runtime station and thats it.

//#define ABSOLUTE_MINIMUM_MODE //uncomment this to skip as many resource intensive ops as possible to load in for testing the fastest while preserving most gameplay features.

#ifdef ABSOLUTE_MINIMUM_MODE
#include "map_files\generic\CentCom_minimal.dmm"
#elif defined(UNIT_TEST_PROFILE_HERMETIC)
// Генерирует tools/build/build.js (CentComHermeticTarget)
#include "map_files\generic\CentCom_hermetic.dmm"
#else
#include "map_files\generic\CentCom.dmm"
#endif

#ifndef LOWMEMORYMODE
	// 516.1694 падает при записи всех 41 уровней в один DMB. Сборщик проверяет обе группы.
	#if defined(ALL_MAPS) && !defined(ALL_MAPS_SECOND_HALF)
		#include "map_files\Mining\Lavaland.dmm"
		#include "map_files\debug\runtimestation.dmm"
		#include "map_files\BoxStations\BoxStation.dmm"
		#include "map_files\BoxStations\SyndicateBoxStation.dmm"
		#include "map_files\Deltastation\DeltaStation2.dmm"
		#include "map_files\MetaStation\MetaStation.dmm"
		#include "map_files\OmegaStation\OmegaStation.dmm"
		#include "map_files\PubbyStation\PubbyStation.dmm"
		#include "map_files\CogStation\CogStation.dmm"
		#include "map_files\TauStation\TauStation.dmm"
		#include "map_files\bluemoon_maps\icemoonstation.dmm"
	#endif
	#if defined(ALL_MAPS) && !defined(ALL_MAPS_FIRST_HALF)
		#include "map_files\tramstation\tramstation.dmm"
		#include "map_files\NorthStar\north_star.dmm"
		#include "map_files\VoidRaptor\VoidRaptor.dmm"
		#include "map_files\IceBoxStation\IceBoxStation.dmm"
		#include "map_files\Blueshift\Blueshift.dmm"
		#include "map_files\NebulaStation\NebulaStation.dmm"
		#include "map_files\CatwalkStation\CatwalkStation_2023.dmm"
		#include "map_files\wawastation\wawastation.dmm"
		#include "map_files\biodome\biodome.dmm"
		#include "map_files\Ouroboros\Ouroboros.dmm"
		#include "map_files\KiloStation\KiloStation.dmm"
		// #include "modular_bluemoon\_maps\PrisonStation\PrisonStation.dmm"
	#endif
	#ifdef ALL_TEMPLATES
		#include "templates.dm"
	#endif
#endif

// ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
// ⣿⣿⣿⣿⣿⣿⣿⣿⡿⠿⠛⠛⠛⢻⡻⠿⣿⣿⣿⣿⣿⣿⣿⣿
// ⣿⣿⣿⣿⣿⣿⣟⣫⡾⠛⠛⠛⠛⠛⠛⠿⣾⣽⡻⣿⣿⣿⣿⣿
// ⣿⣿⣿⣿⣿⡟⣼⠏⠄⠄⠄⠄⠄⠄⣀⣀⡀⣙⣿⣎⢿⣿⣿⣿
// ⣿⣿⣿⣿⣿⢹⡟⠄⠄⠄⣰⡾⠟⠛⠛⠛⠛⠛⠛⠿⣮⡻⣿⣿
// ⣿⡿⢟⣻⣟⣽⠇⠄⠄⠄⣿⠄⠄⠄⠄⠄⠄⠄⠄⠄⠈⢿⡹⣿
// ⡟⣼⡟⠉⠉⣿⠄⠄⠄⠄⢿⡄⠄⠄⠄⠄⠄⠄⠄⠄⠄⣼⢟⣿
// ⣇⣿⠁⠄⠄⣿⠄⠄⠄⠄⠘⢿⣦⣄⣀⣀⣀⣀⣤⡴⣾⣏⣾⣿
// ⡇⣿⠄⠄⠄⣿⠄⠄⠄⠄⠄⠄⠈⠉⠛⠋⠉⠉⠄⠄⢻⣿⣿⣿
// ⢃⣿⠄⠄⠄⣿⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⢸⣧⣿⣿
// ⡻⣿⠄⠄⠄⣿⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⣸⣧⣿⣿
// ⡇⣿⠄⠄⠄⣿⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⣿⢹⣿⣿
// ⣿⡸⢷⣤⣤⣿⡀⠄⠄⠄⠄⢠⣤⣄⣀⣀⣀⠄⠄⢠⣿⣿⣿⣿
// ⣿⣿⣷⣿⣷⣿⡇⠄⠄⠄⠄⢸⡏⡍⣿⡏⠄⠄⠄⢸⡏⣿⣿⣿
// ⣿⣿⣿⣿⣿⢼⡇⠄⠄⠄⠄⣸⡇⣷⣻⣆⣀⣀⣀⣼⣻⣿⣿⣿
// ⣿⣿⣿⣿⣿⣜⠿⢦⣤⣤⡾⢟⣰⣿⣷⣭⣯⣭⣯⣥⣿⣿⣿⣿
// ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
