/obj/item/clothing/under/costume/roman
	name = "\improper Roman armor"
	desc = "Древнеримские доспехи. Изготовлен из металлических и кожаных ремешков."
	icon_state = "roman"
	item_state = "armor"
	can_adjust = FALSE
	strip_delay = 100
	resistance_flags = NONE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/costume/jabroni
	name = "Jabroni Outfit"
	desc = "Кожаный клуб находится двумя секторами ниже."
	icon_state = "darkholme"
	item_state = "darkholme"
	can_adjust = FALSE

/obj/item/clothing/under/costume/owl
	name = "owl uniform"
	desc = "Мягкий коричневый комбинезон из синтетического пера и прочного материала."
	icon_state = "owl"
	can_adjust = FALSE

/obj/item/clothing/under/costume/griffin
	name = "griffon uniform"
	desc = "Мягкий коричневый комбинезон с белым перьевым воротником из синтетических перьев и жаждой хаоса."
	icon_state = "griffin"
	can_adjust = FALSE

/obj/item/clothing/under/costume/schoolgirl
	name = "blue schoolgirl uniform"
	desc = "Это как одно из моих японских аниме!"
	icon_state = "schoolgirl"
	item_state = "schoolgirl"
	body_parts_covered = CHEST|GROIN|ARMS
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/costume/schoolgirl/red
	name = "red schoolgirl uniform"
	icon_state = "schoolgirlred"
	item_state = "schoolgirlred"

/obj/item/clothing/under/costume/schoolgirl/green
	name = "green schoolgirl uniform"
	icon_state = "schoolgirlgreen"
	item_state = "schoolgirlgreen"

/obj/item/clothing/under/costume/schoolgirl/orange
	name = "orange schoolgirl uniform"
	icon_state = "schoolgirlorange"
	item_state = "schoolgirlorange"

/obj/item/clothing/under/costume/pirate
	name = "Pirate outfit"
	desc = "Ярр."
	icon_state = "pirate"
	item_state = "pirate"
	can_adjust = FALSE

/obj/item/clothing/under/costume/soviet
	name = "soviet uniform"
	desc = "За Родину!"
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "soviet"
	item_state = "soviet"
	can_adjust = FALSE

/obj/item/clothing/under/costume/redcoat
	name = "redcoat uniform"
	desc = "Выглядит старым."
	icon_state = "redcoat"
	item_state = "redcoat"
	can_adjust = FALSE

/obj/item/clothing/under/costume/kilt
	name = "kilt"
	desc = "В комплект входят туфли и плед."
	icon_state = "kilt"
	item_state = "kilt"
	body_parts_covered = CHEST|GROIN|LEGS|FEET
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE

/obj/item/clothing/under/costume/kilt/highlander
	desc = "Ты единственный, кто достоин этого килта."

/obj/item/clothing/under/costume/kilt/highlander/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, HIGHLANDER)

/obj/item/clothing/under/costume/kilt/polychromic
	name = "polychromic kilt"
	desc = "Это не юбка!"
	icon_state = "polykilt"
	body_parts_covered = CHEST|GROIN|ARMS|LEGS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/costume/kilt/polychromic/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#FFFFFF", "#F08080"), 2)

/obj/item/clothing/under/costume/gladiator
	name = "gladiator uniform"
	desc = "Вас не развлекают? Разве не поэтому ты здесь?"
	icon_state = "gladiator"
	item_state = "gladiator"
	body_parts_covered = CHEST|GROIN|ARMS
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE
	resistance_flags = NONE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/costume/gladiator/ash_walker
	desc = "Эта форма гладиатора, кажется, покрыта пеплом и довольно устарела."
	armor_type = /datum/armor/ash_walker
	has_sensor = NO_SENSORS

/obj/item/clothing/under/costume/maid
	name = "maid costume"
	desc = "Горничная в Китае."
	icon_state = "maid"
	item_state = "maid"
	body_parts_covered = CHEST|GROIN
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/costume/maid/Initialize(mapload)
	. = ..()
	var/obj/item/clothing/accessory/maidapron/A = new (src)
	attach_accessory(A)

/obj/item/clothing/under/costume/singer
	desc = "Просто глядя на это, хочется петь."
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|GROIN|ARMS
	alternate_worn_layer = DRESS_LAYER
	can_adjust = FALSE

/obj/item/clothing/under/costume/singer/yellow
	name = "yellow performer's outfit"
	icon_state = "ysing"
	item_state = "ysing"
	body_parts_covered = CHEST|GROIN|ARMS
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE

/obj/item/clothing/under/costume/singer/blue
	name = "blue performer's outfit"
	icon_state = "bsing"
	item_state = "bsing"
	alternate_worn_layer = DRESS_LAYER
	fitted = FEMALE_UNIFORM_TOP

/obj/item/clothing/under/costume/geisha
	name = "geisha suit"
	desc = "Милый космический ниндзя-семпай в комплект не входит."
	icon_state = "geisha"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/costume/villain
	name = "villain suit"
	desc = "Смена гардероба необходима, если вы когда-нибудь захотите поймать настоящего супергероя."
	icon_state = "villain"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/under/costume/sailor
	name = "sailor suit"
	desc = "Шкипер в кают-компании пьет джин."
	icon_state = "sailor"
	item_state = "b_suit"
	can_adjust = FALSE

/obj/item/clothing/under/costume/russian_officer
	name = "\improper Russian officer's uniform"
	desc = "Новинки модной русской одежды."
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "hostanclothes"
	item_state = "hostanclothes"

/obj/item/clothing/under/costume/mummy
	name = "mummy wrapping"
	desc = "Верните плиту или потерпите мои устаревшие рекомендации."
	icon_state = "mummy"
	item_state = "mummy"
	body_parts_covered = CHEST|ARMS|LEGS
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE
	resistance_flags = NONE

/obj/item/clothing/under/costume/scarecrow
	name = "scarecrow clothes"
	desc = "Идеальный камуфляж для сокрытия в ботанике."
	icon_state = "scarecrow"
	item_state = "scarecrow"
	body_parts_covered = CHEST|GROIN|ARMS|LEGS
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE
	resistance_flags = NONE

/obj/item/clothing/under/costume/draculass
	name = "draculass coat"
	desc = "Платье, вдохновленное древней викторианской эпохой \"\"."
	icon_state = "draculass"
	item_state = "draculass"
	body_parts_covered = CHEST|GROIN|ARMS
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	mutantrace_variation = NONE

/obj/item/clothing/under/costume/drfreeze
	name = "doctor freeze's jumpsuit"
	desc = "Модифицированный комбинезон ученого, который выглядит очень круто."
	icon_state = "drfreeze"
	item_state = "drfreeze"
	can_adjust = FALSE
	mutantrace_variation = USE_TAUR_CLIP_MASK

/obj/item/clothing/under/costume/lobster
	name = "foam lobster suit"
	desc = "Кто обезглавил талисман колледжа?"
	icon_state = "lobster"
	item_state = "lobster"
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE
	mutantrace_variation = USE_TAUR_CLIP_MASK

/obj/item/clothing/under/costume/gondola
	name = "gondola hide suit"
	desc = "Теперь ты готовишь."
	icon_state = "gondola"
	item_state = "lb_suit"
	can_adjust = FALSE

/obj/item/clothing/under/costume/skeleton
	name = "skeleton jumpsuit"
	desc = "Черный комбинезон с принтом в виде белой кости. Жуткий!"
	icon_state = "skeleton"
	item_state = "skeleton"
	body_parts_covered = CHEST|ARMS|GROIN|LEGS
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE
	resistance_flags = NONE

//Christmas Clothes
/obj/item/clothing/under/costume/christmas
	name = "red christmas suit"
	desc = "Простой красный рождественский костюм, очень похожий на костюм Санты!"
	icon_state = "christmasmaler"
	item_state = "christmasmaler"
	can_adjust = FALSE
	mutantrace_variation = USE_TAUR_CLIP_MASK

/obj/item/clothing/under/costume/christmas/green
	name = "green christmas suit"
	desc = "Простой зеленый рождественский костюм. Пахнет мятой!"
	icon_state = "christmasmaleg"
	item_state = "christmasmaleg"

/obj/item/clothing/under/costume/christmas/croptop
	name = "red croptop christmas suit"
	desc = "Простой красный рождественский костюм, который не совсем похож на костюм миссис Клаус."
	icon_state = "christmasfemaler"
	item_state = "christmasfemaler"
	body_parts_covered = CHEST|GROIN
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON|USE_TAUR_CLIP_MASK

/obj/item/clothing/under/costume/christmas/croptop/green
	name = "green croptop christmas suit"
	desc = "Простой зеленый рождественский костюм. Пахнет мятой!"
	icon_state = "christmasfemaleg"
	item_state = "christmasfemaleg"

// Lunar Clothes
/obj/item/clothing/under/costume/qipao
	name = "Black Qipao"
	desc = "Ципао, которое женщины традиционно носили в древнем земном Китае во время светских мероприятий и лунного нового года. Этот черный."
	icon_state = "qipao"
	item_state = "qipao"
	body_parts_covered = CHEST|GROIN
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER


/obj/item/clothing/under/costume/qipao/white
	name = "White Qipao"
	desc = "Ципао, которое женщины традиционно носили в древнем земном Китае во время светских мероприятий и лунного нового года. Этот белый."
	icon_state = "qipao_white"
	item_state = "qipao_white"

/obj/item/clothing/under/costume/qipao/red
	name = "Red Qipao"
	desc = "Ципао, которое женщины традиционно носили в древнем земном Китае во время светских мероприятий и лунного нового года. Этот красный."
	icon_state = "qipao_red"
	item_state = "qipao_red"

/obj/item/clothing/under/costume/cheongsam
	name = "Black Cheongsam"
	desc = "Чхонсам, который в древнем Китае мужчины традиционно носили во время светских мероприятий и лунного нового года. Этот черный."
	icon_state = "cheong"
	item_state = "cheong"
	body_parts_covered = CHEST|GROIN
	can_adjust = FALSE
	mutantrace_variation = USE_TAUR_CLIP_MASK

/obj/item/clothing/under/costume/cheongsam/white
	name = "White Cheongsam"
	desc = "Чхонсам, который в древнем Китае мужчины традиционно носили во время светских мероприятий и лунного нового года. Этот белый."
	icon_state = "cheongw"
	item_state = "cheongw"
	body_parts_covered = CHEST|GROIN
	can_adjust = FALSE
	mutantrace_variation = NONE

/obj/item/clothing/under/costume/cheongsam/red
	name = "Red Cheongsam"
	desc = "Чхонсам, который в древнем Китае мужчины традиционно носили во время светских мероприятий и лунного нового года. Этот красный.."
	icon_state = "cheongr"
	item_state = "cheongr"
	body_parts_covered = CHEST|GROIN
	can_adjust = FALSE

/obj/item/clothing/under/costume/cloud
	name = "cloud"
	desc = "облако"
	icon_state = "cloud"
	can_adjust = FALSE

/obj/item/clothing/under/costume/kimono
	name = "Kimono"
	desc = "Традиционный предмет одежды из Японии."
	icon_state = "kimono"
	item_state = "kimono"
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/costume/kimono/black
	name = "Black Kimono"
	icon_state = "kimono_a"
	item_state = "kimono_a"

/obj/item/clothing/under/costume/kimono/kamishimo
	name = "Kamishimo"
	icon_state = "kamishimo"
	item_state = "kamishimo"

/obj/item/clothing/under/costume/kimono/fancy
	name = "Fancy Kimono"
	icon_state = "fancy_kimono"
	item_state = "fancy_kimono"

/obj/item/clothing/under/costume/kimono/sakura
	name = "Sakura Kimono'"
	icon_state = "sakura_kimono"
	item_state = "sakura_kimono"

/obj/item/clothing/under/costume/kimono/poly
	name = "Poly kimono"
	icon_state = "poly_kimono"
	item_state = "poly_kimono"
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniforms.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_righthand.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	var/list/poly_colors = list("#FFFFFF","#C5302D")

/obj/item/clothing/under/costume/kimono/poly/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#FFFFFF", "#C5302D"), 2)

/obj/item/clothing/under/costume/irs
	name = "internal revenue service outfit"
	icon_state = "irs_jumpsuit"
	item_state = "irs_jumpsuit"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/costume/osi
	name = "O.S.I. jumpsuit"
	icon_state = "osi_jumpsuit"
	item_state = "osi_jumpsuit"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/costume/tmc
	name = "Lost MC clothing"
	icon_state = "tmc_jumpsuit"
	item_state = "tmc_jumpsuit"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/costume/pg
	name = "powder ganger prison jumpsuit"
	icon_state = "pg_jumpsuit"
	item_state = "pg_jumpsuit"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/costume/driscoll
	name = "O'Driscoll outfit"
	icon_state = "driscoll_jumpsuit"
	item_state = "driscoll_jumpsuit"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/costume/deckers
	name = "deckers outfit"
	icon_state = "decker_jumpsuit"
	item_state = "decker_jumpsuit"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/costume/morningstar
	name = "Morningstar suit"
	icon_state = "morningstar_jumpsuit"
	item_state = "morningstar_jumpsuit"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/costume/saints
	name = "Saints outfit"
	icon_state = "saints_jumpsuit"
	item_state = "saints_jumpsuit"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/costume/phantom
	name = "Phantom Thief outfit"
	icon_state = "phantom_jumpsuit"
	item_state = "phantom_jumpsuit"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/costume/allies
	name = "allies tanktop"
	icon_state = "allies_uniform"
	item_state = "allies_uniform"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/costume/soviet_families
	name = "soviet conscript uniform"
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "soviet_uniform"
	item_state = "soviet_uniform"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/costume/yuri
	name = "yuri initiate jumpsuit"
	icon_state = "yuri_uniform"
	item_state = "yuri_uniform"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/costume/sybil_slickers
	name = "sybil slickers uniform"
	icon_state = "football_blue"
	item_state = "football_blue"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/costume/basil_boys
	name = "basil boys uniform"
	icon_state = "football_red"
	item_state = "football_red"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/costume/swagoutfit
	name = "Swag outfit"
	desc = "Почему бы тебе не пойти и не прихватить каких-нибудь сучек?"
	icon_state = "SwagOutfit"
	item_state = "SwagOutfit"
	can_adjust = FALSE

/obj/item/clothing/under/costume/jackbros
	name = "jack bros outfit"
	desc = "Когда придет время послушать какую-нибудь шлюху."
	icon_state = "JackFrostUniform"
	item_state = "JackFrostUniform"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/costume/yakuza
	name = "tojo clan pants"
	desc = "Для тех долгих ночей под транспортным конусом."
	icon_state = "MajimaPants"
	item_state = "MajimaPants"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/costume/dutch
	name = "dutch's suit"
	desc = "Вы можете почувствовать, как приближается чертов план <b></b>."
	icon_state = "DutchUniform"
	item_state = "DutchUniform"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'
