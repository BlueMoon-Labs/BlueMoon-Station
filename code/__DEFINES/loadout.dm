//defines for loadout categories
//no category defines
#define LOADOUT_CATEGORY_NONE			"ERROR"
#define LOADOUT_SUBCATEGORY_NONE		"Miscellaneous"
#define LOADOUT_SUBCATEGORIES_NONE		list("Miscellaneous")

//accessory
#define LOADOUT_CATEGORY_ACCESSORY "Accessory"

//backpack
#define LOADOUT_CATEGORY_BACKPACK 				"In backpack"
#define LOADOUT_SUBCATEGORY_BACKPACK_GENERAL 	"General" //basically anything that there's not enough of to have its own subcategory
#define LOADOUT_SUBCATEGORY_BACKPACK_TOYS 		"Toys"
#define LOADOUT_SUBCATEGORY_BACKPACK_ACCESSORIES	"ACCESSORIES"

//neck
#define LOADOUT_CATEGORY_NECK "Neck"
#define LOADOUT_SUBCATEGORY_NECK_GENERAL 	"General"
#define LOADOUT_SUBCATEGORY_NECK_TIE 		"Ties"
#define LOADOUT_SUBCATEGORY_NECK_SCARVES 	"Scarves"

//mask
#define LOADOUT_CATEGORY_MASK "Mask"

//hands
#define LOADOUT_CATEGORY_HANDS 				"Hands"

//uniform
#define LOADOUT_CATEGORY_UNIFORM 			"Uniform" //there's so many types of uniform it's best to have lots of categories
#define LOADOUT_SUBCATEGORY_UNIFORM_GENERAL "General"
#define LOADOUT_SUBCATEGORY_UNIFORM_JOBS 	"Jobs"
#define LOADOUT_SUBCATEGORY_UNIFORM_SUITS	"Suits"
#define LOADOUT_SUBCATEGORY_UNIFORM_SKIRTS	"Skirts"
#define LOADOUT_SUBCATEGORY_UNIFORM_DRESSES	"Dresses"
#define LOADOUT_SUBCATEGORY_UNIFORM_SWEATERS	"Sweaters"
#define LOADOUT_SUBCATEGORY_UNIFORM_PANTS	"Pants"
#define LOADOUT_SUBCATEGORY_UNIFORM_SHORTS	"Shorts"

//suit
#define LOADOUT_CATEGORY_SUIT 				"Suit"
#define LOADOUT_SUBCATEGORY_SUIT_GENERAL 	"General"
#define LOADOUT_SUBCATEGORY_SUIT_COATS 		"Coats"
#define LOADOUT_SUBCATEGORY_SUIT_JACKETS 	"Jackets"
#define LOADOUT_SUBCATEGORY_SUIT_JOBS 		"Jobs"

//head
#define LOADOUT_CATEGORY_HEAD 				"Head"
#define LOADOUT_SUBCATEGORY_HEAD_GENERAL 	"General"
#define LOADOUT_SUBCATEGORY_HEAD_JOBS 		"Jobs"

//shoes
#define LOADOUT_CATEGORY_SHOES 		"Shoes"

//gloves
#define LOADOUT_CATEGORY_GLOVES		"Gloves"

//glasses
#define LOADOUT_CATEGORY_GLASSES	"Glasses"

//donator items
#define LOADOUT_CATEGORY_DONATOR	"Donator"

//unlockable items
#define LOADOUT_CATEGORY_UNLOCKABLE	"Unlockable"

//errors with your savefile
#define LOADOUT_CATEGORY_ERROR		"Errors"

//how many prosthetics can we have
#define MAXIMUM_LOADOUT_PROSTHETICS	4

//what limbs can be amputated or be prosthetic
#define LOADOUT_ALLOWED_LIMB_TARGETS	list(BODY_ZONE_L_ARM,BODY_ZONE_R_ARM,BODY_ZONE_L_LEG,BODY_ZONE_R_LEG)

//options for modifiying limbs
#define LOADOUT_LIMB_NORMAL			"Normal"
#define LOADOUT_LIMB_PROSTHETIC		"Prosthetic"
#define LOADOUT_LIMB_AMPUTATED		"Amputated"

#define LOADOUT_LIMBS		 		list(LOADOUT_LIMB_NORMAL,LOADOUT_LIMB_PROSTHETIC,LOADOUT_LIMB_AMPUTATED) //you can amputate your legs/arms though

//loadout saving/loading specific defines
#define MAXIMUM_LOADOUT_SAVES		10
// Отдельный рабочий комплект пресета, не занимающий один из десяти общих слотов.
#define LOADOUT_PRESET_SLOT 0
#define LOADOUT_ITEM				"loadout_item"
#define LOADOUT_COLOR				"loadout_color"
#define LOADOUT_COLOR_MODE			"loadout_color_mode"
#define LOADOUT_COLOR_HSV_DATA		"loadout_color_hsv_data"
#define LOADOUT_CUSTOM_NAME			"loadout_custom_name"
#define LOADOUT_CUSTOM_DESCRIPTION	"loadout_custom_description"
#define LOADOUT_IS_HEIRLOOM			"loadout_is_heirloom" // BLUEMOON ADD - выбор вещей из лодаута как family heirloom
#define LOADOUT_IS_DISALLOWED_HEIRLOOM 	list(/obj/item/clothing/underwear)

//loadout item flags
#define LOADOUT_CAN_NAME					(1<<0) //renaming items
#define LOADOUT_CAN_DESCRIPTION				(1<<1) //adding a custom description to items
#define LOADOUT_CAN_COLOR_POLYCHROMIC		(1<<2)

#define LOADOUT_CAN_NAME_DESC LOADOUT_CAN_NAME | LOADOUT_CAN_DESCRIPTION
#define LOADOUT_CAN_NAME_DESC_POLY LOADOUT_CAN_NAME_DESC | LOADOUT_CAN_COLOR_POLYCHROMIC

//subtabs for the character settings tab
#define GENERAL_CHAR_TAB		0
#define BACKGROUND_CHAR_TAB		1
#define APPEARANCE_CHAR_TAB		2
#define MARKINGS_CHAR_TAB		3
#define SPEECH_CHAR_TAB			4
#define LOADOUT_CHAR_TAB		5
#define QUIRKS_CHAR_TAB			6
#define MODIFICATIONS_CHAR_TAB	7
#define INNATE_CHAR_TAB 8
#define INNATE_NAGA_TAIL "naga_tail"
#define SPECIES_FEATURE_SLIME_FORM "slime_form"
#define SPECIES_FEATURE_SLIME_REGROWTH "slime_regrowth"
#define SPECIES_FEATURE_SLIME_WATER "slime_water"
#define SPECIES_FEATURE_SLIME_WASHING "slime_washing"
#define SPECIES_FEATURE_SLIME_GPS "slime_gps"
#define SPECIES_FEATURE_VOX_GRIP "vox_grip"
#define TRAIT_NAGA_ANATOMY "naga_anatomy"
#define TRAIT_NAGA_LOCOMOTION "naga_locomotion"
#define NAGA_TAIL_COVERAGE (CHEST | GROIN)

//subtabs for preferences tab
#define GAME_PREFS_TAB			0
#define OOC_PREFS_TAB			1
#define CONTENT_PREFS_TAB		2

//quirks
#define QUIRK_POSITIVE	"Positive"
#define QUIRK_NEGATIVE	"Negative"
#define QUIRK_NEUTRAL	"Neutral"
