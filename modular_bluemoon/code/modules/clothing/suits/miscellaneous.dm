/obj/item/clothing/suit/bm
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_righthand.dmi'

// Бомберы из каталога SPLURT, спрайты на основе местного bomberalt.
/obj/item/clothing/suit/toggle/bomber/crew
	name = "three piece bomber jacket"
	desc = "Бомбер с контрастными рукавами, меховым воротником и широкими манжетами."
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	icon_state = "bomber_crew"
	item_state = "coatwinter"
	body_parts_covered = CHEST|ARMS

/obj/item/clothing/suit/toggle/bomber/crew/engineering
	name = "engineering bomber jacket"
	desc = "Инженерный бомбер с яркими жёлтыми полосами. Изоляцию проводки им лучше не проверять."
	icon_state = "bomber_engi"
	item_state = "coatengineer"

/obj/item/clothing/suit/toggle/bomber/crew/atmos
	name = "atmos technician bomber jacket"
	desc = "Бомбер атмосферного техника с голубой отделкой. Перед тушением пожара переоденьтесь в огнеупорный костюм."
	icon_state = "bomber_atmos"
	item_state = "coatatmos"

/obj/item/clothing/suit/toggle/bomber/crew/cargo
	name = "cargo bomber jacket"
	desc = "Бомбер отдела снабжения. На внутренней стороне воротника стоит штамп «Одобрено»."
	icon_state = "bomber_cargo"
	item_state = "coatcargo"

/obj/item/clothing/suit/toggle/bomber/crew/mining
	name = "mining bomber jacket"
	desc = "Шахтёрский бомбер с фиолетовой отделкой. В швах ещё осталась пыль Лаваленда."
	icon_state = "bomber_mining"
	item_state = "coatminer"

/obj/item/clothing/suit/toggle/bomber/crew/science
	name = "science bomber jacket"
	desc = "Бомбер научного отдела. Сиреневая отделка подобрана в тон плазме."
	icon_state = "bomber_sci"
	item_state = "coatscience"

/obj/item/clothing/suit/toggle/bomber/crew/robotics
	name = "roboticist bomber jacket"
	desc = "Тёмный бомбер робототехника с красными вставками. На такой ткани почти не заметны пятна машинного масла."
	icon_state = "bomber_robo"
	item_state = "coatscience"

/obj/item/clothing/suit/toggle/bomber/crew/medical
	name = "medical bomber jacket"
	desc = "Светлый бомбер медицинского отдела с бирюзовой отделкой. Для отдыха между дежурствами."
	icon_state = "bomber_med"
	item_state = "coatmedical"

/obj/item/clothing/suit/toggle/bomber/crew/chemistry
	name = "chemistry bomber jacket"
	desc = "Светлый бомбер химика с оранжевыми вставками. На бирке просят стирать его без участия химического раздатчика."
	icon_state = "bomber_chem"
	item_state = "coatmedical"

/obj/item/clothing/suit/toggle/bomber/crew/black
	name = "black bomber jacket"
	desc = "Угольно-чёрный бомбер с серебристой молнией и тёмным меховым воротником."
	icon_state = "bomber_black"

/obj/item/clothing/suit/toggle/bomber/crew/botany
	name = "botanical bomber blazer"
	desc = "Зелёный бомбер ботаника. К меху на воротнике то и дело цепляются семена."
	icon_state = "bomber_botany"
	item_state = "coathydro"

/obj/item/clothing/suit/toggle/bomber/crew/security
	name = "security bomber jacket"
	desc = "Форменный бомбер службы безопасности с красной отделкой. Бронепластин в нём нет."
	icon_state = "bomber_sec"
	item_state = "coatsecurity"

/obj/item/clothing/suit/bm/urban_puffer
	name = "urban puffer vest"
	desc = "Стёганый жилет с высоким воротником и яркой застёжкой. Оставляет руки свободными."
	icon_state = "urban_puffer"
	item_state = "coatwinter"
	lefthand_file = 'icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/clothing_righthand.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/toggle/uniform_parade
	name = "Officer's parade uniform"
	desc = "Славная и блестящая форма для благородных офицеров."
	icon = 'modular_bluemoon/icons/mob/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniforms.dmi'
	icon_state = "uniform_parade"
	item_state = "uniform_parade"
	body_parts_covered = CHEST|ARMS
	togglename = "пуговицы"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/garland_suit
	name = "garlands"
	desc = "Рождественские гирлянды"
	icon = 'modular_bluemoon/icons/obj/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "garland_shirt"
	item_state = "garland_shirt"

/obj/item/clothing/suit/bm/suit_corset
	name = "Corset"
	desc = "Поддерживающая одежда для придания туловищу желаемой формы — обычно более узкой талии или более объёмных ягодиц — и её закрепления в эстетических или медицинских целях, а также для поддержки груди."
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	icon_state = "suit_corset"
	item_state = "suit_corset"

/obj/item/clothing/suit/jacket/paratrench
	name = "trenchcoat"
	desc = "Тренч с логотипом TailorCo на бирке. Выглядит дорого."
	icon_state = "paratrench"
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'

/obj/item/clothing/suit/jacket/paratrench/black
	icon_state = "paratrench_black"
	unique_reskin = list(
		"Adjusted coat" = list("icon_state" = "paratrench_black_d")
	)

/obj/item/clothing/suit/toggle/warm_poncho
	name = "warm rainbow poncho"
	desc = "Теплое пончо из шерсти грубой вязки."
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_righthand.dmi'
	icon_state = "rainbow_warm_poncho"
	cold_protection = CHEST
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	togglename = "края"

/obj/item/clothing/suit/toggle/warm_poncho/green
	name = "warm green poncho"
	desc = "Теплое пончо из шерсти грубой вязки."
	icon_state = "green_warm_poncho"

/obj/item/clothing/suit/toggle/warm_poncho/red
	name = "warm red poncho"
	desc = "Теплое пончо из шерсти грубой вязки."
	icon_state = "red_warm_poncho"

/obj/item/clothing/suit/toggle/warm_poncho/blue
	name = "warm blue poncho"
	desc = "Теплое пончо из шерсти грубой вязки."
	icon_state = "blue_warm_poncho"

/obj/item/clothing/suit/toggle/polysuitjacket
	name = "polychromic suit jacket"
	desc = "Эффектный полихромный пиджак."
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	icon_state = "polysuitjacket"
	item_state = "polysuitjacket"
	blood_overlay_type = "coat"
	body_parts_covered = CHEST|ARMS
	togglename = "пуговицы"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/polyrobes
	name = "polychromic robes"
	desc = "Великолепный халат."
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	icon_state = "polyrobes"
	item_state = "polyrobes"
	blood_overlay_type = "coat"
	body_parts_covered = CHEST|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/toggle/poly_labcoat
	name = "polychromic labcoat"
	desc = "Костюм, защищающий от небольших разливов химических веществ."
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	icon_state = "poly_labcoat"
	item_state = "poly_labcoat"
	blood_overlay_type = "coat"
	body_parts_covered = CHEST|ARMS
	togglename = "пуговицы"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/hospitaller
	name = "hospitaller coat"
	desc = "Храни их жизни, Бог-Император!"
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	icon_state = "hospitaller"
	item_state = "hospitaller"
	blood_overlay_type = "coat"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/toggle/male2
	name = "fancy t'au robe"
	desc = "Прекрасная одежда из Империи Тау."
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	icon_state = "male2"
	item_state = "male2"
	blood_overlay_type = "coat"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/hooded/genetor
	name = "Adeptus Mechanicus fancy robe"
	desc = "Благослови Омниссию!"
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	icon_state = "genetor"
	item_state = "genetor"
	blood_overlay_type = "coat"
	no_t = TRUE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	hoodtype = /obj/item/clothing/head/hooded/genetor_hood

/obj/item/clothing/suit/hooded/genetor_follower
	name = "Adeptus Mechanicus follower robe"
	desc = "Благослови Омниссию!"
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	icon_state = "genetor"
	item_state = "genetor"
	no_t = TRUE
	blood_overlay_type = "coat"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	hoodtype = /obj/item/clothing/head/hooded/genetor_follower_hood

/obj/item/clothing/head/hooded/genetor_hood
	name = "Adeptus Mechanicus Hood"
	desc = "Благослови Омниссию в моей голове."
	icon = 'modular_bluemoon/icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/hats.dmi'
	icon_state = "techpriestnew"  // или "genetor_hood" — какой спрайт есть
	body_parts_covered = HEAD
	flags_inv = HIDEHAIR|HIDEFACE|HIDEEARS

/obj/item/clothing/head/hooded/genetor_follower_hood
	name = "Adeptus Mechanicus Follower Hood"
	desc = "Благослови Омниссию в моей голове."
	icon = 'modular_bluemoon/icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/hats.dmi'
	icon_state = "genetor"  // или "genetor_follower_hood"
	body_parts_covered = HEAD
	flags_inv = HIDEHAIR|HIDEFACE|HIDEEARS

/obj/item/clothing/suit/commissar
	name = "commissar coat"
	desc = "Отличный способ косплеить героя Империума!"
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	icon_state = "commissar"
	item_state = "commissar"
	blood_overlay_type = "coat"
	body_parts_covered = CHEST|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/bm/sergal_leather_cape
	name = "Sergal leather cape"
	icon_state = "leather_cape"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/bm/sergal_red_cape
	name = "Sergal red cape"
	icon_state = "red_cape"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/bm/sergal_red_armor
	name = "Sergal red armor"
	icon_state = "red_armor"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/bm/sergal_stylish_armor
	name = "Sergal stylish armor"
	icon_state = "stylish_armor"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/bm/sergal_knight_armor
	name = "Sergal knight's armor"
	icon_state = "knight_armor"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
