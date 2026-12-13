#define _DONATE_ITEM_TOOLTIP(name, highrisk) span_tooltip_fast("This is [span_italics(name)][highrisk ? ". Highrisk item!" : ""]")

//#define _DONATE_ITEM_TOOLTIP_PATH(original_item_path, highrisk) _DONATE_ITEM_TOOLTIP(original_item_path::name, highrisk)
//#define DONATE_ITEM_TOOLTIP(original_item_path) _DONATE_ITEM_TOOLTIP_PATH(original_item_path, FALSE)
//#define DONATE_ITEM_TOOLTIP_HIGHRISK(original_item_path) _DONATE_ITEM_TOOLTIP_PATH(original_item_path, TRUE)

#define _DONATE_ITEM_TOOLTIP_PARENT(path, highrisk) \
	##path/get_examine_name(mob/user) { \
		. = ..(); \
		var/obj/tooltip_path = parent_type; \
		. += _DONATE_ITEM_TOOLTIP(initial(tooltip_path.name), highrisk); \
	}

#define DONATE_ITEM_TOOLTIP_PARENT(path) _DONATE_ITEM_TOOLTIP_PARENT(path, FALSE)
#define DONATE_ITEM_TOOLTIP_PARENT_HIGHRISK(path) _DONATE_ITEM_TOOLTIP_PARENT(path, TRUE)

// Название временных файлов для /proc/gear_crypto
#define LOADOUT_CRYPTO_TMP_FILENAME "loadout_crypto"
#define LOADOUT_CRYPTO_REQUEST_ID_BYTES 16
#define LOADOUT_CRYPTO_REQUEST_ID_HEX_LENGTH (LOADOUT_CRYPTO_REQUEST_ID_BYTES * 2)


// Группы сикеев для общих вещей игроков
#define DONATE_CKEYS_SHIZA_LRP "shizalrp", "krasler101", "kingdeaths", "vlonger", "breadman39", "ingvarr3313"
#define DONATE_CKEYS_SOMEOLDVG "someoldvg", "enigma418", "flippingtable", "allazarius", "trora", "siamant", "mihana964", "wangig", "omantis", "sc1de", "kladmenuwu", "manafluff", "hardbass228", "flaffug", "shizalrp", "breadman39"
