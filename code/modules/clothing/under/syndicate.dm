/obj/item/clothing/under/syndicate
	name = "tactical turtleneck"
	desc = "Невзрачная и немного подозрительно выглядящая водолазка и брюки-карго с цифровым камуфляжем."
	icon_state = "syndicate"
	item_state = "bl_suit"
	has_sensor = NO_SENSORS
	armor_type = /datum/armor/inteq_and_syndicate
	alt_covers_chest = TRUE

/obj/item/clothing/under/syndicate/skirt
	name = "tactical skirtleneck"
	desc = "Невзрачная и немного подозрительная на вид водолазка с юбкой."
	icon_state = "syndicate_skirt"
	item_state = "bl_suit"
	has_sensor = NO_SENSORS
	body_parts_covered = CHEST|GROIN|ARMS
	armor_type = /datum/armor/inteq_and_syndicate
	alt_covers_chest = TRUE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/syndicate/bloodred
	name = "blood-red sneaksuit"
	desc = "Коварный бронированный комбинезон, облицованный нановолокнами Синдиката и пластинами-прототипами, слегка устойчивый к большинству повреждений, но слишком громоздкий, чтобы к нему можно было что-нибудь прикрепить. Это по-прежнему считается скрытностью, если нет свидетелей."
	icon_state = "bloodred_pajamas"
	item_state = "bl_suit"
	armor_type = /datum/armor/tactical
	resistance_flags = FIRE_PROOF | ACID_PROOF
	can_adjust = FALSE

/obj/item/clothing/under/syndicate/bloodred/sleepytime
	name = "blood-red pajamas"
	desc = "Мечтают ли оперативники о ядерных овцах?"
	icon_state = "bloodred_pajamas"
	item_state = "bl_suit"
	resistance_flags = FIRE_PROOF | ACID_PROOF
	armor_type = /datum/armor/sleepytime

/obj/item/clothing/under/syndicate/tacticool
	name = "tacticool turtleneck"
	desc = "Один взгляд на этот наряд вызывает желание купить СКС, уйти в лес и -проводить операции-."
	icon_state = "tactifool"
	item_state = "bl_suit"
	has_sensor = HAS_SENSORS //BLUEMOON CHANGE красота не должна требовать жертв
	armor_type = /datum/armor/syndicate_civil

/obj/item/clothing/under/syndicate/tacticool/skirt
	name = "tacticool skirtleneck"
	desc = "Один взгляд на этот наряд вызывает желание купить СКС, уйти в лес и -проводить операции-."
	icon_state = "tactifool_skirt"
	item_state = "bl_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	armor_type = /datum/armor/syndicate_civil
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/syndicate/sniper
	name = "Tactical suit"
	desc = "Тактическая форма с двойными швами, замаскированная под гражданский шёлковый костюм. Для самого представительного оперативника. Воротник действительно острый."
	icon_state = "really_black_suit"
	item_state = "bl_suit"
	can_adjust = FALSE

/obj/item/clothing/under/syndicate/camo
	name = "camouflage fatigues"
	desc = "Зеленая военная камуфляжная форма."
	icon_state = "camogreen"
	item_state = "g_suit"
	can_adjust = FALSE

/obj/item/clothing/under/syndicate/camo/cosmetic
	armor_type = /datum/armor/none
	has_sensor = HAS_SENSORS //BLUEMOON CHANGE красота не должна требовать жертв


/obj/item/clothing/under/syndicate/soviet
	name = "Ratnik 5 tracksuit"
	desc = "Плохо переведённые ярлыки советуют стирать это в водке. Отлично подходит, чтобы сидеть на корточках."
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "trackpants"
	can_adjust = FALSE
	armor_type = /datum/armor/under_soviet
	resistance_flags = NONE

/obj/item/clothing/under/syndicate/combat
	name = "combat uniform"
	desc = "В костюме с таким количеством карманов вы готовы проводить операции."
	icon_state = "syndicate_combat"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|USE_SNEK_CLIP_MASK|USE_QUADRUPED_CLIP_MASK

/obj/item/clothing/under/syndicate/combat/ert
	has_sensor = 3

/obj/item/clothing/under/syndicate/rus_army
	name = "Military Tracksuit"
	desc = "Спортивные костюмы военного образца для сидения на корточках на передовой."
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "rus_under"
	can_adjust = FALSE
	armor_type = /datum/armor/enclave_and_russian_army
	resistance_flags = NONE
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/under/syndicate/rus_army_alt
	name = "Advanced Military Tracksuit"
	desc = "Усовершенствованные спортивные костюмы военного образца для сидения на корточках на передовой."
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "rus_under_alt"
	can_adjust = FALSE
	armor_type = /datum/armor/enclave_and_russian_army
	resistance_flags = NONE
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/under/syndicate/green_camo
	name = "green camouflage uniform"
	desc = "Военный костюм зеленого цвета, разработанный Bibis&Co. Обычно ассоциируется с CEHU и ЧВК LonoMith."
	icon_state = "russian_green_uniform"
	alternate_screams = RUSSIAN_SCREAMS

/obj/item/clothing/under/syndicate/enclave
	name = "neo american sergeant uniform"
	desc = "Среди звёзд ходят слухи о безумных учёных и злобных сержантах-инструкторах, о существах в чёрных как ночь доспехах под командованием мужчин и женщин в этой форме. Их объединяет одно — глубокая националистическая преданность мечте об Америке."
	icon_state = "enclave"
	armor_type = /datum/armor/enclave_and_russian_army
	resistance_flags = NONE
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/under/syndicate/enclave_alt
	name = "neo american officer uniform"
	desc = "Среди звёзд ходят слухи о безумных учёных и злобных сержантах-инструкторах, о существах в чёрных как ночь доспехах под командованием мужчин и женщин в этой форме. Их объединяет одно — глубокая националистическая преданность мечте об Америке."
	icon_state = "enclaveo"
	armor_type = /datum/armor/enclave_and_russian_army
	resistance_flags = NONE
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/under/syndicate/baseball
	name = "major league, number unknown"
	desc = "Форма высшей лиги с выцветшим номером на спине. Выглядит довольно надежно для простой игры..."
	icon_state = "syndicatebaseball"
	item_state = "syndicatebaseball"
	has_sensor = NO_SENSORS
	armor_type = /datum/armor/syndicate_under_baseball
	alt_covers_chest = TRUE
	mutantrace_variation = USE_TAUR_CLIP_MASK

/obj/item/clothing/under/syndicate/scrubs
	name = "tactical scrubs"
	desc = "Тёмно-бордовый хирургический костюм, тактически изготовленный по тактическим соображениям."
	icon = 'icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'icons/mob/clothing/uniform.dmi'
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'
	icon_state = "scrubswine"
	item_state = "scrubswine"
	can_adjust = TRUE
	armor_type = /datum/armor/command_and_syndicate_utility
