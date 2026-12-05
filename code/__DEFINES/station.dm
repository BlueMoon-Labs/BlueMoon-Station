#define STATION_TRAIT_POSITIVE 1
#define STATION_TRAIT_NEUTRAL 2
#define STATION_TRAIT_NEGATIVE 3


#define STATION_TRAIT_ABSTRACT (1<<0)
/// This trait cannot be added through the metashop once the lobby has opened.
#define STATION_TRAIT_NO_LOBBY_PURCHASE (1<<1)

/// Максимум купленных аспектов за смену; случайные и админские аспекты не занимают места.
#define METASHOP_ASPECT_ROUND_LIMIT 3

/// Файл с последними раундами покупки аспектов с межраундовым кулдауном.
#define METASHOP_ASPECT_COOLDOWNS_FILE "data/metashop_aspect_cooldowns.json"

/// The data file that future station traits are stored in
#define FUTURE_STATION_TRAITS_FILE "data/future_station_traits.json"

/// Станционный трейт дня рождения.
#define STATION_TRAIT_BIRTHDAY "station_trait_birthday"
/// Воздушные шарики для трейта ДР (не водяные и не синдикатские).
#define BIRTHDAY_STATION_BALLOON_TYPES list(\
	/obj/item/toy/balloon,\
	/obj/item/toy/balloon/long,\
	/obj/item/toy/balloon/heart,\
	/obj/item/toy/balloon/corgi,\
)
