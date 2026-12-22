/*
 * Contains:
 *		Security
 *		Detective
 *		Navy uniforms
 */

/*
 * Security
 */
/obj/item/clothing/under/rank/security
	strip_delay = 50
	alt_covers_chest = TRUE
	sensor_mode = SENSOR_COORDS
	sensor_flags = NONE

/obj/item/clothing/under/rank/security/officer
	name = "security jumpsuit"
	desc = "Тактический охранный комбинезон для офицеров в комплекте с пряжкой ремня НаноТрейзен."
	icon_state = "rsecurity"
	item_state = "r_suit"
	armor_type = /datum/armor/light_duty
	unique_reskin = list(
		"Standart" = list("icon_state" = "rsecurity"),
		"Blue" = list("icon_state" = "security_black"),
		"White" = list("icon_state" = "security_white")
	)
	alt_covers_chest = FALSE

/obj/item/clothing/under/rank/security/officer/util
	name = "security utility uniform"
	desc = "серая униформа охранника"
	icon_state = "utilsec"
	item_state = "utilsec"
	can_adjust = FALSE

/obj/item/clothing/under/rank/security/officer/util/syndicate
	armor_type = /datum/armor/under_syndicate
	has_sensor = NO_SENSORS

/obj/item/clothing/under/rank/security/officer/grey
	name = "grey security jumpsuit"
	desc = "Тактический пережиток прошлых лет, когда НаноТрейзен не решил, что дешевле покрасить костюмы в красный цвет, чем смывать кровь."
	icon_state = "security"
	item_state = "gy_suit"
	alt_covers_chest = FALSE

/obj/item/clothing/under/rank/security/officer/skirt
	name = "security jumpskirt"
	desc = "\"Тактический\" комбинезон службы безопасности с юбкой вместо штанин."
	icon_state = "sectac_red" ///bluemoon change
	item_state = "sectac_red" ///bluemoon change
	body_parts_covered = CHEST|GROIN|ARMS
	alt_covers_chest = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	unique_reskin = list(
		"Blue" = list("icon_state" = "sectac_blue", "item_state" = "sectac_blue"),
		"Black" = list("icon_state" = "sectac_black", "item_state" = "sectac_black"),
		"Pink" = list("icon_state" = "sectac_pink", "item_state" = "sectac_pink"),
		"Maid red" = list("icon_state" = "secmaid_red", "item_state" = "secmaid_red"),
		"Maid blue" = list("icon_state" = "secmaid_blue", "item_state" = "secmaid_blue"),
	) ///bluemoon add
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/security/officer/skirt/no_armor // Donat stuff - Borisovych
	armor_type = /datum/armor/none

/obj/item/clothing/under/rank/security/stripper
	name = "secukini"
	icon_state = "secukini"
	item_state = "secukini"
	armor_type = /datum/armor/none //exchange powergame in order to be a whore what are you going to do about it
	body_parts_covered = CHEST|GROIN
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/rank/security/officer/formal
	name = "security officer's formal uniform"
	desc = "Новинки модной охранной экипировки."
	icon_state = "officerblueclothes"
	item_state = "officerblueclothes"
	alt_covers_chest = TRUE

/obj/item/clothing/under/rank/security/officer/blueshirt
	name = "blue shirt and tie"
	desc = "Я сейчас немного занят, Кэлхун."
	icon_state = "blueshift"
	item_state = "blueshift"
	can_adjust = FALSE

/obj/item/clothing/under/rank/security/officer/blueshirt/seccorp
	name = "corporate security uniform"
	desc = "Как позитивно душно."
	icon_state = "seccorp"
	item_state = "seccorp"
	can_adjust = FALSE

/obj/item/clothing/under/rank/security/officer/blueshirt/seccorp/wardencorp
	name = "corporate warden uniform"
	icon_state = "wardencorp"
	item_state = "wardencorp"

/obj/item/clothing/under/rank/security/officer/blueshirt/seccorp/hoscorp
	name = "corporate head of security's uniform"
	icon_state = "hoscorp"
	item_state = "hoscorp"

/obj/item/clothing/under/rank/security/officer/blueshirt/seccorp/deputysheriff
	name = "deputy sheriff's uniform"
	desc = "Пара черных брюк и темно-бежевая рубашка на пуговицах с черным галстуком; стандартная униформа для заместителей шерифа и их начальства, характерная для более урбанизированных колоний и напоминающая униформу, которую носят более традиционные полицейские силы на Земле."
	icon_state = "deputysheriff"
	item_state = "deputysheriff"
	can_adjust = TRUE
	unique_reskin = null

/obj/item/clothing/under/rank/security/officer/blueshirt/seccorp/undersheriff
	name = "undersheriff's uniform"
	desc = "Пара черных брюк и темно-бежевая рубашка на пуговицах с черным галстуком; стандартная униформа для заместителей шерифа и их начальства, характерная для более урбанизированных колоний и напоминающая униформу, которую носят более традиционные полицейские силы на Земле. На каждой стороне воротника имеется по одной золотой звезде, указывающей на то, что владелец является заместителем командира шерифа."
	icon_state = "undersheriff"
	item_state = "undersheriff"
	can_adjust = TRUE
	unique_reskin = null

/obj/item/clothing/under/rank/security/officer/blueshirt/seccorp/sheriff
	name = "sheriff's uniform"
	desc = "Пара черных брюк и темно-бежевая рубашка на пуговицах с черным галстуком; стандартная униформа для заместителей шерифа и их начальства, характерная для более урбанизированных колоний и напоминающая униформу, которую носят более традиционные полицейские силы на Земле. На каждой стороне воротника есть две золотые звезды, обозначающие, что владелец — настоящий и единственный шериф на участке."
	icon_state = "sheriff"
	item_state = "sheriff"
	can_adjust = TRUE
	unique_reskin = null

/obj/item/clothing/under/rank/security/officer/blueshirt/seccorp/detcorp
	name = "corporate detective's uniform"
	icon_state = "detcorp"
	item_state = "detcorp"

/obj/item/clothing/under/rank/security/officer/spacepol
	name = "police uniform"
	desc = "Космос, не контролируемый мегакорпорациями, планетами или пиратами, находится под юрисдикцией Spacepol."
	icon_state = "spacepol"
	item_state = "spacepol"
	can_adjust = FALSE

/*
 * Warden
 */

/obj/item/clothing/under/rank/security/warden
	name = "security suit"
	desc = "Официальный охранный костюм для офицеров в комплекте с пряжкой ремня НаноТрейзен."
	icon_state = "rwarden"
	item_state = "r_suit"
	armor_type = /datum/armor/light_duty
	alt_covers_chest = FALSE

/obj/item/clothing/under/rank/security/warden/grey
	name = "grey security suit"
	desc = "Формальный пережиток прошлых лет, когда НаноТрейзен не решил, что дешевле покрасить костюмы в красный цвет, чем смывать кровь."
	icon_state = "warden"
	item_state = "gy_suit"
	alt_covers_chest = FALSE

/obj/item/clothing/under/rank/security/warden/skirt
	name = "warden's suitskirt"
	desc = "Юбка формального охранного костюма для офицеров с пряжкой ремня НаноТрейзен."
	icon_state = "rwarden_skirt"
	item_state = "r_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alt_covers_chest = FALSE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/security/warden/formal
	desc = "Знак отличия на этой униформе говорит о том, что эта униформа принадлежит Смотрителю."
	name = "warden's formal uniform"
	icon_state = "wardenblueclothes"
	item_state = "wardenblueclothes"
	alt_covers_chest = TRUE

/*
 * Detective
 */

/obj/item/clothing/under/rank/security/detective
	name = "hard-worn suit"
	desc = "Тот, кто носит это, означает бизнес."
	icon_state = "detective"
	item_state = "det"
	armor_type = /datum/armor/light_duty

/obj/item/clothing/under/rank/security/detective/brown
	name = "dark boiled suit"
	icon_state = "detectivebrown"
	item_state = "detectivebrown"

/obj/item/clothing/under/rank/security/detective/brown/brown2
	name = "padded suit"
	icon_state = "detectivebrown2"
	item_state = "detectivebrown2"

/obj/item/clothing/under/rank/security/detective/skirt
	name = "detective's suitskirt"
	desc = "Тот, кто носит это, означает бизнес."
	icon_state = "detective_skirt"
	item_state = "det"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/security/detective/grey
	name = "noir suit"
	desc = "Серый костюм крутого частного детектива с зажимом для галстука."
	icon_state = "greydet"
	item_state = "greydet"

/obj/item/clothing/under/rank/security/detective/grey/skirt
	name = "noir suitskirt"
	desc = "Серая костюмная юбка крутого частного детектива с зажимом для галстука."
	icon_state = "greydet_skirt"
	item_state = "greydet"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/security/detective/grey/skirt/no_armor // Donat stuff - famas098
	armor_type = /datum/armor/none

/*
 * Head of Security
 */

/obj/item/clothing/under/rank/security/head_of_security
	name = "head of security's jumpsuit"
	desc = "Охранный комбинезон, предназначенный для тех немногих, кто стремится достичь должности начальника службы безопасности."
	icon_state = "rhos"
	item_state = "r_suit"
	armor_type = /datum/armor/hos_and_orville_security
	strip_delay = 60
	alt_covers_chest = FALSE

/obj/item/clothing/under/rank/security/head_of_security/skirt
	name = "head of security's jumpskirt"
	desc = "Охранная юбка-комбинезон, предназначенная для тех немногих, кто стремится достичь должности начальника службы безопасности."
	icon_state = "rhos_skirt"
	item_state = "r_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	alt_covers_chest = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER


/obj/item/clothing/under/rank/security/head_of_security/grey
	name = "head of security's grey jumpsuit"
	desc = "Есть старики, есть смелые люди, но стариков смелых очень мало."
	icon_state = "hos"
	item_state = "gy_suit"
	alt_covers_chest = FALSE

/obj/item/clothing/under/rank/security/head_of_security/alt
	name = "head of security's turtleneck"
	desc = "Стильная альтернатива обычному комбинезону руководителя охраны в комплекте с тактическими штанами."
	icon_state = "hosalt"
	item_state = "bl_suit"

/obj/item/clothing/under/rank/security/head_of_security/alt/skirt
	name = "head of security's turtleneck skirt"
	desc = "Стильная альтернатива обычному головному охранному комбинезону в комплекте с тактической юбкой."
	icon_state = "hosalt_skirt"
	item_state = "bl_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/security/head_of_security/formal
	desc = "Знак отличия на этой форме говорит о том, что эта форма принадлежит начальнику службы безопасности."
	name = "head of security's formal uniform"
	icon_state = "hosblueclothes"
	item_state = "hosblueclothes"

/obj/item/clothing/under/rank/security/head_of_security/parade
	name = "head of security's parade uniform"
	desc = "Роскошная одежда мужчины-начальника службы безопасности для особых случаев."
	icon_state = "hos_parade_male"
	item_state = "r_suit"
	can_adjust = FALSE

/obj/item/clothing/under/rank/security/head_of_security/parade/female
	name = "head of security's parade uniform"
	desc = "Роскошная одежда женщины-начальницы службы безопасности для особых случаев."
	icon_state = "hos_parade_fem"
	item_state = "r_suit"
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE
	alternate_worn_layer = DRESS_LAYER

/*
 *Spacepol
 */

/obj/item/clothing/under/rank/security/spacepol
	name = "police uniform"
	desc = "Космос, не контролируемый мегакорпорациями, планетами или пиратами, находится под юрисдикцией Spacepol."
	icon_state = "spacepol"
	item_state = "spacepol"
	can_adjust = FALSE

/obj/item/clothing/under/rank/security/officer/beatcop
	name = "space police uniform"
	desc = "Полицейскую форму часто можно встретить в очередях в магазинах, торгующих пончиками."
	icon_state = "spacepolice_families"
	item_state = "spacepolice_families"
	can_adjust = FALSE


//navyblue jacket

/obj/item/clothing/suit/armor/navyblue
	name = "security officer's jacket"
	desc = "Эта куртка предназначена для тех особых случаев, когда сотруднику службы безопасности не обязательно носить броню."
	icon_state = "officerbluejacket"
	item_state = "officerbluejacket"
	body_parts_covered = CHEST|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
