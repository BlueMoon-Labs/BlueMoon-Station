// Overhauled vore system
#define DM_HOLD "Hold"
#define DM_DIGEST "Digest"
#define DM_HEAL "Heal"
#define DM_NOISY "Noisy"
#define DM_DRAGON "Dragon"
#define DM_ABSORB "Absorb"
#define DM_UNABSORB "Un-absorb"

#define DIGESTABLE 		(1<<0)
#define DEVOURABLE		(1<<1)
#define FEEDING			(1<<2)
#define NO_VORE			(1<<3)
#define ABSORBED		(1<<4)
#define VORE_INIT		(1<<5)
#define VOREPREF_INIT	(1<<6)
#define LICKABLE		(1<<7)
/// Can be smelled?
#define SMELLABLE		(1<<8)
/// Can get absorbed?
#define ABSORBABLE		(1<<9)
/// Can get simplemob vored?
#define MOBVORE			(1<<10)
/// не хочет получать хил от нутра
#define NO_HEALBELLY	(1<<11)
/// не хочет получать урон от температуры нутра
#define NO_TEMPERATURE	(1<<12)
/// не хочет, чтобы его автоматически перемещали между нутрами
#define NO_AUTOTRANSFER	(1<<13)

/// не оставлять останки после переваривания
#define NO_REMAINS		(1<<14)
/// не позволять есть себя, пока игрок ссд
#define NO_AFK_PREY		(1<<15)
/// не позволять кормить себя, пока игрок ссд
#define NO_AFK_PRED		(1<<16)

/// Change this whenever you add a vore flag, must be largest vore flag*2-1
#define MAX_VORE_FLAG	(1<<17)-1

/// Типы нутра
GLOBAL_LIST_INIT(vore_type_options, list(
	"Oral Vore",
	"Anal Vore",
	"Cock Vore",
	"Sheath Vore",
	"Unbirth",
	"Breast Vore",
	"Tail Vore",
	"Absorption",
	"Soul Vore",
	"Hard Vore",
	"Other",
))

/// Дополнения режима нутра с реальными эффектами
GLOBAL_LIST_INIT(vore_addon_options, list(
	"TURBO MODE",
	"Leave Remains",
	"Absorbed Prey Can Devour",
	"Digest Bones"
))

/// Доступные жидкости для нутра
GLOBAL_LIST_INIT(vore_liquid_reagents, list(
	"Вода" = /datum/reagent/water,
	"Молоко" = /datum/reagent/consumable/milk,
	"Сливки" = /datum/reagent/consumable/cream,
	"Мёд" = /datum/reagent/consumable/honey,
))

GLOBAL_LIST_INIT(belly_vfx, list(
	"VBO_belly8",
	"VBO_belly9",
	"VBO_belly9_fluidless",
	"VBO_breast",
	"VBO_breast1",
	"VBO_coils",
	"VBO_coils1",
	"VBO_darkslit",
	"VBO_fleshs",
	"VBO_fleshs1",
	"VBO_foot",
	"VBO_gematically_angular",
	"VBO_intestines9",
	"VBO_intestines9_fluidless",
	"VBO_maw13",
	"VBO_maw14",
	"VBO_maw15",
	"VBO_maw16",
	"VBO_maw17",
	"VBO_maw18",
	"VBO_maw19",
	"VBO_maw20",
	"VBO_maw21",
	"VBO_maw22",
	"VBO_maw23",
	"VBO_maw24",
	"VBO_maw25",
	"VBO_maw26",
	"VBO_maw27",
	"VBO_notbelly",
	"VBO_paw",
	"VBO_synth1",
	"VBO_vines",
	"VBO_wriggly",
	"VBOanim_belly1",
	"VBOanim_belly2",
	"VBOanim_belly3",
	"VBOanim_belly4",
	"VBOanim_belly5",
	"VBOanim_belly6",
	"VBOanim_belly7",
	"VBOanim_belly8",
	"VBOanim_belly9",
	"VBOanim_belly10",
	"VBOanim_gullet1",
	"VBOanim_intestine1",
	"VBOanim_intestine2",
	"VBOanim_snakebelly1",
	"VBOanim_synthbelly1",
	"VBOanim_taurbelly1",
	"a_tumby",
	"another_tumby",
	"brown_internals",
	"brown_internals_hole",
	"da_tumby",
	"dark",
	"synth_flesh_mono",
	"synth_flesh_mono_hole",
))

#define isbelly(A) istype(A, /obj/belly)

#define QDEL_NULL_LIST(x) if(x) { for(var/y in x) { qdel(y) } ; x = null }
#define VORE_STRUGGLE_EMOTE_CHANCE 40

// Stance for hostile mobs to be in while devouring someone.
#define HOSTILE_STANCE_EATING	99

/* // removing sizeplay again
GLOBAL_LIST_INIT(player_sizes_list, list("Macro" = SIZESCALE_HUGE, "Big" = SIZESCALE_BIG, "Normal" = SIZESCALE_NORMAL, "Small" = SIZESCALE_SMALL, "Tiny" = SIZESCALE_TINY))
// Edited to make the new travis check go away
*/

//For the mechanic of leaving remains. Ones listed below are basically ones that got no bones or leave no trace after death.
GLOBAL_LIST_INIT(remainless_species, list(
		SPECIES_JELLY,
		SPECIES_NUCLEATION,
		SPECIES_POD,
		SPECIES_PROTEAN,
		SPECIES_XENOHYBRID,
		SPECIES_DIONA,
		SPECIES_DIONA_POD,
		SPECIES_ETHEREAL,
		SPECIES_GOLEM,
		SPECIES_SHADEKIN,	// Shadefluffers just poof away
		SPECIES_SHADOW,
		SPECIES_NIGHTMARE,
		SPECIES_XENOCHIMERA,
		SPECIES_MUSHROOM,
		))

GLOBAL_LIST_INIT(pred_vore_sounds, list(
		"Gulp" = 'sound/vore/pred/swallow_01.ogg',
		"Swallow" = 'sound/vore/pred/swallow_02.ogg',
		"Insertion1" = 'sound/vore/pred/insertion_01.ogg',
		"Insertion2" = 'sound/vore/pred/insertion_02.ogg',
		"Tauric Swallow" = 'sound/vore/pred/taurswallow.ogg',
		"Stomach Move"		= 'sound/vore/pred/stomachmove.ogg',
		"Schlorp" = 'sound/vore/pred/schlorp.ogg',
		"Squish1" = 'sound/vore/pred/squish_01.ogg',
		"Squish2" = 'sound/vore/pred/squish_02.ogg',
		"Squish3" = 'sound/vore/pred/squish_03.ogg',
		"Squish4" = 'sound/vore/pred/squish_04.ogg',
		"Rustle (cloth)" = 'sound/effects/rustle5.ogg',
		"Rustle 2 (cloth)"	= 'sound/effects/rustle2.ogg',
		"Rustle 3 (cloth)"	= 'sound/effects/rustle3.ogg',
		"Rustle 4 (cloth)"	= 'sound/effects/rustle4.ogg',
		"Rustle 5 (cloth)"	= 'sound/effects/rustle5.ogg',
		//Extreme SPLURT degeneracy starts here
		"Fart" = 'modular_splurt/sound/voice/farts/fart.ogg',
		"Fart 1" = 'modular_splurt/sound/voice/farts/fart1.ogg',
		"Fart 2" = 'modular_splurt/sound/voice/farts/fart2.ogg',
		"Fart 3" = 'modular_splurt/sound/voice/farts/fart3.ogg',
		"Fart 4" = 'modular_splurt/sound/voice/farts/fart4.ogg',
		"Fart 5" = 'modular_splurt/sound/voice/farts/fart5.ogg',
		"Fart 6" = 'modular_splurt/sound/voice/farts/fart6.ogg',
		"Fart 7" = 'modular_splurt/sound/voice/farts/fart7.ogg',
		"Burp 1" = 'modular_splurt/sound/voice/burps/belch1.ogg',
		"Burp 2" = 'modular_splurt/sound/voice/burps/belch2.ogg',
		"Burp 3" = 'modular_splurt/sound/voice/burps/belch3.ogg',
		"Burp 4" = 'modular_splurt/sound/voice/burps/belch4.ogg',
		"Burp 5" = 'modular_splurt/sound/voice/burps/belch5.ogg',
		"Burp 6" = 'modular_splurt/sound/voice/burps/belch6.ogg',
		"Burp 7" = 'modular_splurt/sound/voice/burps/belch7.ogg',
		"Burp 8" = 'modular_splurt/sound/voice/burps/belch8.ogg',
		"Burp 9" = 'modular_splurt/sound/voice/burps/belch9.ogg',
		"Burp 10" = 'modular_splurt/sound/voice/burps/belch10.ogg',
		"Burp 11" = 'modular_splurt/sound/voice/burps/belch11.ogg',
		"Burp 12" = 'modular_splurt/sound/voice/burps/belch12.ogg',
		"Burp 13" = 'modular_splurt/sound/voice/burps/belch13.ogg',
		"Burp 14" = 'modular_splurt/sound/voice/burps/belch14.ogg',
		"Burp 15" = 'modular_splurt/sound/voice/burps/belch15.ogg',
		"None" = null
		))

GLOBAL_LIST_INIT(prey_vore_sounds, list(
		"Gulp" = 'sound/vore/prey/swallow_01.ogg',
		"Swallow" = 'sound/vore/prey/swallow_02.ogg',
		"Insertion1" = 'sound/vore/prey/insertion_01.ogg',
		"Insertion2" = 'sound/vore/prey/insertion_02.ogg',
		"Tauric Swallow" = 'sound/vore/prey/taurswallow.ogg',
		"Stomach Move"		= 'sound/vore/prey/stomachmove.ogg',
		"Schlorp" = 'sound/vore/prey/schlorp.ogg',
		"Squish1" = 'sound/vore/prey/squish_01.ogg',
		"Squish2" = 'sound/vore/prey/squish_02.ogg',
		"Squish3" = 'sound/vore/prey/squish_03.ogg',
		"Squish4" = 'sound/vore/prey/squish_04.ogg',
		"Rustle (cloth)" = 'sound/effects/rustle5.ogg',
		"Rustle 2 (cloth)"	= 'sound/effects/rustle2.ogg',
		"Rustle 3 (cloth)"	= 'sound/effects/rustle3.ogg',
		"Rustle 4 (cloth)"	= 'sound/effects/rustle4.ogg',
		"Rustle 5 (cloth)"	= 'sound/effects/rustle5.ogg',
		//Extreme SPLURT degeneracy starts here
		"Fart" = 'modular_splurt/sound/voice/farts/fart.ogg',
		"Fart 1" = 'modular_splurt/sound/voice/farts/fart1.ogg',
		"Fart 2" = 'modular_splurt/sound/voice/farts/fart2.ogg',
		"Fart 3" = 'modular_splurt/sound/voice/farts/fart3.ogg',
		"Fart 4" = 'modular_splurt/sound/voice/farts/fart4.ogg',
		"Fart 5" = 'modular_splurt/sound/voice/farts/fart5.ogg',
		"Fart 6" = 'modular_splurt/sound/voice/farts/fart6.ogg',
		"Fart 7" = 'modular_splurt/sound/voice/farts/fart7.ogg',
		"Burp 1" = 'modular_splurt/sound/voice/burps/belch1.ogg',
		"Burp 2" = 'modular_splurt/sound/voice/burps/belch2.ogg',
		"Burp 3" = 'modular_splurt/sound/voice/burps/belch3.ogg',
		"Burp 4" = 'modular_splurt/sound/voice/burps/belch4.ogg',
		"Burp 5" = 'modular_splurt/sound/voice/burps/belch5.ogg',
		"Burp 6" = 'modular_splurt/sound/voice/burps/belch6.ogg',
		"Burp 7" = 'modular_splurt/sound/voice/burps/belch7.ogg',
		"Burp 8" = 'modular_splurt/sound/voice/burps/belch8.ogg',
		"Burp 9" = 'modular_splurt/sound/voice/burps/belch9.ogg',
		"Burp 10" = 'modular_splurt/sound/voice/burps/belch10.ogg',
		"Burp 11" = 'modular_splurt/sound/voice/burps/belch11.ogg',
		"Burp 12" = 'modular_splurt/sound/voice/burps/belch12.ogg',
		"Burp 13" = 'modular_splurt/sound/voice/burps/belch13.ogg',
		"Burp 14" = 'modular_splurt/sound/voice/burps/belch14.ogg',
		"Burp 15" = 'modular_splurt/sound/voice/burps/belch15.ogg',
		"None" = null
		))

GLOBAL_LIST_INIT(pred_release_sounds, list(
		"Rustle (cloth)" = 'sound/effects/rustle1.ogg',
		"Rustle 2 (cloth)" = 'sound/effects/rustle2.ogg',
		"Rustle 3 (cloth)" = 'sound/effects/rustle3.ogg',
		"Rustle 4 (cloth)" = 'sound/effects/rustle4.ogg',
		"Rustle 5 (cloth)" = 'sound/effects/rustle5.ogg',
		"Stomach Move" = 'sound/vore/pred/stomachmove.ogg',
		"Pred Escape" = 'sound/vore/pred/escape.ogg',
		"Splatter" = 'sound/effects/splat.ogg',
		//Extreme SPLURT degeneracy starts here
		"Fart" = 'modular_splurt/sound/voice/farts/fart.ogg',
		"Fart 1" = 'modular_splurt/sound/voice/farts/fart1.ogg',
		"Fart 2" = 'modular_splurt/sound/voice/farts/fart2.ogg',
		"Fart 3" = 'modular_splurt/sound/voice/farts/fart3.ogg',
		"Fart 4" = 'modular_splurt/sound/voice/farts/fart4.ogg',
		"Fart 5" = 'modular_splurt/sound/voice/farts/fart5.ogg',
		"Fart 6" = 'modular_splurt/sound/voice/farts/fart6.ogg',
		"Fart 7" = 'modular_splurt/sound/voice/farts/fart7.ogg',
		"Fart 8" = 'modular_splurt/sound/voice/farts/fart8.ogg',
		"Burp 1" = 'modular_splurt/sound/voice/burps/belch1.ogg',
		"Burp 2" = 'modular_splurt/sound/voice/burps/belch2.ogg',
		"Burp 3" = 'modular_splurt/sound/voice/burps/belch3.ogg',
		"Burp 4" = 'modular_splurt/sound/voice/burps/belch4.ogg',
		"Burp 5" = 'modular_splurt/sound/voice/burps/belch5.ogg',
		"Burp 6" = 'modular_splurt/sound/voice/burps/belch6.ogg',
		"Burp 7" = 'modular_splurt/sound/voice/burps/belch7.ogg',
		"Burp 8" = 'modular_splurt/sound/voice/burps/belch8.ogg',
		"Burp 9" = 'modular_splurt/sound/voice/burps/belch9.ogg',
		"Burp 10" = 'modular_splurt/sound/voice/burps/belch10.ogg',
		"Burp 11" = 'modular_splurt/sound/voice/burps/belch11.ogg',
		"Burp 12" = 'modular_splurt/sound/voice/burps/belch12.ogg',
		"Burp 13" = 'modular_splurt/sound/voice/burps/belch13.ogg',
		"Burp 14" = 'modular_splurt/sound/voice/burps/belch14.ogg',
		"Burp 15" = 'modular_splurt/sound/voice/burps/belch15.ogg',
		"None" = null
		))

GLOBAL_LIST_INIT(prey_release_sounds, list(
		"Rustle (cloth)" = 'sound/effects/rustle1.ogg',
		"Rustle 2 (cloth)" = 'sound/effects/rustle2.ogg',
		"Rustle 3 (cloth)" = 'sound/effects/rustle3.ogg',
		"Rustle 4 (cloth)" = 'sound/effects/rustle4.ogg',
		"Rustle 5 (cloth)" = 'sound/effects/rustle5.ogg',
		"Stomach Move" = 'sound/vore/prey/stomachmove.ogg',
		"Pred Escape" = 'sound/vore/prey/escape.ogg',
		"Splatter" = 'sound/effects/splat.ogg',
		//Extreme SPLURT degeneracy starts here
		"Fart" = 'modular_splurt/sound/voice/farts/fart.ogg',
		"Fart 1" = 'modular_splurt/sound/voice/farts/fart1.ogg',
		"Fart 2" = 'modular_splurt/sound/voice/farts/fart2.ogg',
		"Fart 3" = 'modular_splurt/sound/voice/farts/fart3.ogg',
		"Fart 4" = 'modular_splurt/sound/voice/farts/fart4.ogg',
		"Fart 5" = 'modular_splurt/sound/voice/farts/fart5.ogg',
		"Fart 6" = 'modular_splurt/sound/voice/farts/fart6.ogg',
		"Fart 7" = 'modular_splurt/sound/voice/farts/fart7.ogg',
		"Fart 8" = 'modular_splurt/sound/voice/farts/fart8.ogg',
		"Burp 1" = 'modular_splurt/sound/voice/burps/belch1.ogg',
		"Burp 2" = 'modular_splurt/sound/voice/burps/belch2.ogg',
		"Burp 3" = 'modular_splurt/sound/voice/burps/belch3.ogg',
		"Burp 4" = 'modular_splurt/sound/voice/burps/belch4.ogg',
		"Burp 5" = 'modular_splurt/sound/voice/burps/belch5.ogg',
		"Burp 6" = 'modular_splurt/sound/voice/burps/belch6.ogg',
		"Burp 7" = 'modular_splurt/sound/voice/burps/belch7.ogg',
		"Burp 8" = 'modular_splurt/sound/voice/burps/belch8.ogg',
		"Burp 9" = 'modular_splurt/sound/voice/burps/belch9.ogg',
		"Burp 10" = 'modular_splurt/sound/voice/burps/belch10.ogg',
		"Burp 11" = 'modular_splurt/sound/voice/burps/belch11.ogg',
		"Burp 12" = 'modular_splurt/sound/voice/burps/belch12.ogg',
		"Burp 13" = 'modular_splurt/sound/voice/burps/belch13.ogg',
		"Burp 14" = 'modular_splurt/sound/voice/burps/belch14.ogg',
		"Burp 15" = 'modular_splurt/sound/voice/burps/belch15.ogg',
		"None" = null
		))
