//Template Stuff
#define GHC_MISC "Misc"
#define GHC_APARTMENT "Apartment"
#define GHC_BEACH "Beach"
#define GHC_STATION "Station"
#define GHC_WINTER "Winter"
#define GHC_PERSONAL "Personal"
#define GHC_DONATOR "Donator"

/datum/map_template/hilbertshotel
	name = "Hotel Room"
	mappath = '_maps/templates/hilbertshotel/hilbertshotel.dmm'
	var/landingZoneRelativeX = 2
	var/landingZoneRelativeY = 8
	var/category = GHC_MISC //Room categorizing
	var/donator_tier = DONATOR_GROUP_NONE //For donator rooms
	var/list/ckeywhitelist = list() // Original keys, normalized ckeys and enc1 IDs; empty allows everyone.
	var/spawn_room_service_panel = TRUE

/datum/map_template/hilbertshotel/proc/is_allowed_for(user_key)
	return is_key_in_whitelist(user_key, ckeywhitelist)

/datum/map_template/hilbertshotel/lore
	name = "Doctor Hilbert's Deathbed"
	mappath = '_maps/templates/hilbertshotel/hilbertshotellore.dmm'

/datum/map_template/hilbertshotelstorage
	name = "Hilbert's Hotel Storage"
	mappath = '_maps/templates/hilbertshotel/hilbertshotelstorage.dmm'

/datum/map_template/hilbertshotel/apartment
	name = "Apartment"
	mappath = '_maps/templates/hilbertshotel/apartment.dmm'
	category = GHC_APARTMENT

/datum/map_template/hilbertshotel/apartment/one
	name = "Apartment-1"
	mappath = '_maps/templates/hilbertshotel/apartment_1.dmm'
	landingZoneRelativeX = 6
	landingZoneRelativeY = 2
	category = GHC_APARTMENT

/datum/map_template/hilbertshotel/apartment/two
	name = "Apartment-2"
	mappath = '_maps/templates/hilbertshotel/apartment_2.dmm'
	landingZoneRelativeX = 2
	landingZoneRelativeY = 10
	category = GHC_APARTMENT

/datum/map_template/hilbertshotel/apartment/three
	name = "Apartment-3"
	mappath = '_maps/templates/hilbertshotel/apartment_3.dmm'
	landingZoneRelativeX = 2
	landingZoneRelativeY = 11
	category = GHC_APARTMENT

/datum/map_template/hilbertshotel/apartment/bar
	name = "Apartment-Bar"
	mappath = '_maps/templates/hilbertshotel/apartment_bar.dmm'
	landingZoneRelativeX = 2
	landingZoneRelativeY = 7
	category = GHC_STATION

/datum/map_template/hilbertshotel/apartment/syndi
	name = "Apartment-Syndi"
	mappath = '_maps/templates/hilbertshotel/apartment_syndi.dmm'
	landingZoneRelativeX = 2
	landingZoneRelativeY = 9
	category = GHC_APARTMENT

/datum/map_template/hilbertshotel/apartment/dojo
	name = "Apartment-dojo"
	mappath = '_maps/templates/hilbertshotel/apartment_dojo.dmm'
	landingZoneRelativeX = 2
	landingZoneRelativeY = 11
	category = GHC_MISC

/datum/map_template/hilbertshotel/apartment/sauna
	name = "Apartment-Sauna"
	mappath = '_maps/templates/hilbertshotel/apartment_sauna.dmm'
	landingZoneRelativeX = 2
	landingZoneRelativeY = 11
	category = GHC_STATION

/datum/map_template/hilbertshotel/apartment/beach
	name = "Apartment-Beach"
	mappath = '_maps/templates/hilbertshotel/apartment_beach.dmm'
	landingZoneRelativeX = 5
	landingZoneRelativeY = 2
	category = GHC_BEACH

/datum/map_template/hilbertshotel/apartment/forest
	name = "Apartment-Forest"
	mappath = '_maps/templates/hilbertshotel/apartment_forest.dmm'
	landingZoneRelativeX = 7
	landingZoneRelativeY = 2
	category = GHC_MISC

/datum/map_template/hilbertshotel/apartment/jungle
	name = "Apartment-Jungle"
	mappath = '_maps/templates/hilbertshotel/apartment_jungle.dmm'
	landingZoneRelativeX = 2
	landingZoneRelativeY = 7
	category = GHC_APARTMENT

/datum/map_template/hilbertshotel/apartment/prison
	name = "Apartment-Prison"
	mappath = '_maps/templates/hilbertshotel/apartment_prison.dmm'
	landingZoneRelativeX = 2
	landingZoneRelativeY = 11
	category = GHC_MISC

/datum/map_template/hilbertshotel/apartment/winter
	name = "Apartment-Winter"
	mappath = '_maps/templates/hilbertshotel/apartment_winter.dmm'
	landingZoneRelativeX = 12
	landingZoneRelativeY = 2
	category = GHC_WINTER

/datum/map_template/hilbertshotel/apartment/sport
	name = "Apartment-GYM"
	mappath = '_maps/templates/hilbertshotel/apartment_sportzone.dmm'
	landingZoneRelativeX = 2
	landingZoneRelativeY = 11
	category = GHC_STATION

/datum/map_template/hilbertshotel/apartment/capsule
	name = "Apartment-Capsule"
	mappath = '_maps/templates/hilbertshotel/apartment_capsule.dmm'
	landingZoneRelativeX = 2
	landingZoneRelativeY = 9
	category = GHC_MISC

/datum/map_template/hilbertshotel/apartment/train
	name = "Apartment-Train"
	mappath = '_maps/templates/hilbertshotel/apartment_train.dmm'
	landingZoneRelativeX = 7
	landingZoneRelativeY = 2
	category = GHC_MISC

/datum/map_template/hilbertshotel/apartment/skyscraper
	name = "Apartment-Skyscraper"
	mappath = '_maps/templates/hilbertshotel/apartment_skyscraper.dmm'
	landingZoneRelativeX = 10
	landingZoneRelativeY = 2
	category = GHC_APARTMENT

/datum/map_template/hilbertshotel/apartment/mountains
	name = "Apartment-Mountains"
	mappath = '_maps/templates/hilbertshotel/apartment_mount.dmm'
	landingZoneRelativeX = 14
	landingZoneRelativeY = 3
	category = GHC_APARTMENT

/datum/map_template/hilbertshotel/apartment/stationside
	name = "Apartment-Stationside"
	mappath = '_maps/templates/hilbertshotel/stationside.dmm'
	landingZoneRelativeX = 2
	landingZoneRelativeY = 2
	category = GHC_STATION

/datum/map_template/hilbertshotel/apartment/donator_holiday
	name = "Donator-Holiday"
	mappath = '_maps/templates/hilbertshotel/apartment_donator_holiday.dmm'
	landingZoneRelativeX = 15
	landingZoneRelativeY = 2
	category = GHC_DONATOR
	donator_tier = DONATOR_GROUP_TIER_1

/datum/map_template/hilbertshotel/apartment/donator_cave
	name = "Donator-Cave"
	mappath = '_maps/templates/hilbertshotel/apartment_donator_cave.dmm'
	landingZoneRelativeX = 16
	landingZoneRelativeY = 29
	category = GHC_DONATOR
	donator_tier = DONATOR_GROUP_TIER_1

/datum/map_template/hilbertshotel/apartment/pomoyka
	name = "Donator-Pomoyka"
	mappath = '_maps/templates/hilbertshotel/apartment_donator_pomoyka.dmm'
	landingZoneRelativeX = 8
	landingZoneRelativeY = 2
	category = GHC_DONATOR
	donator_tier = DONATOR_GROUP_TIER_1

/datum/map_template/hilbertshotel/apartment/soviet_living_room
	name = "Gaia Room"
	mappath = '_maps/templates/hilbertshotel/apartament_personal_gaiaroom.dmm'
	landingZoneRelativeX = 2
	landingZoneRelativeY = 3
	category = GHC_PERSONAL
	spawn_room_service_panel = FALSE
	ckeywhitelist = list("ordinarylife", "na6eratop", "bautidy", "hatered_Soul", "pingva", "ninjapikachusker", "cupteazee")

#undef GHC_MISC
#undef GHC_APARTMENT
#undef GHC_BEACH
#undef GHC_STATION
#undef GHC_WINTER
#undef GHC_PERSONAL
#undef GHC_DONATOR
