/obj/item/clothing/under/pants
	gender = PLURAL
	body_parts_covered = GROIN|LEGS
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE //how do they show up on taurs otherwise?

/obj/item/clothing/under/pants/classicjeans
	name = "classic jeans"
	desc = "Ты уже чувствуешь себя прохладнее."
	icon_state = "jeansclassic"

/obj/item/clothing/under/pants/mustangjeans
	name = "Must Hang jeans"
	desc = "Сделано на лучшей фабрике космических джинсов по эту сторону Альфы Центавра."
	icon_state = "jeansmustang"
	custom_price = PRICE_ABOVE_NORMAL

/obj/item/clothing/under/pants/blackjeans
	name = "black jeans"
	desc = "Только для тех, кто сможет это осуществить."
	icon_state = "jeansblack"

/obj/item/clothing/under/pants/youngfolksjeans
	name = "Young Folks jeans"
	desc = "Для тех, кто устал от скучных старых джинсов. Оживите страсть своей юности!"
	icon_state = "jeansyoungfolks"

/obj/item/clothing/under/pants/white
	name = "white pants"
	desc = "Обычные белые брюки. Скучный."
	icon_state = "whitepants"

/obj/item/clothing/under/pants/red
	name = "red pants"
	desc = "Ярко-красные брюки. Переполненный индивидуальностью."
	icon_state = "redpants"

/obj/item/clothing/under/pants/black
	name = "black pants"
	desc = "Эти штаны темные, как твоя душа."
	icon_state = "blackpants"

/obj/item/clothing/under/pants/tan
	name = "tan pants"
	desc = "Немного коричневых брюк. В этом ты выглядишь как белый воротничок."
	icon_state = "tanpants"

/obj/item/clothing/under/pants/tactical
	name = "tactical pants"
	desc = "Пара тактических брюк, предназначенных для использования в военных целях."
	icon_state = "tactical_pants"
	item_state = "tactical_pants"

/obj/item/clothing/under/pants/polypants
	name = "polychromic pants"
	desc = "Несколько стильных брюк из полихрома."
	icon_state = "polypants"
	item_state = "polypants"
	var/list/poly_colors = list("#75634F", "#3D3D3D", "#575757")

/obj/item/clothing/under/pants/polypants/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 3)

/obj/item/clothing/under/pants/track
	name = "track pants"
	desc = "Пара спортивных штанов для занятий спортом."
	icon_state = "trackpants"

/obj/item/clothing/under/pants/jeans
	name = "jeans"
	desc = "Невзрачная пара грубых синих джинсов."
	icon_state = "jeans"

/obj/item/clothing/under/pants/khaki
	name = "khaki pants"
	desc = "Пара брюк пыльно-бежевого цвета цвета хаки."
	icon_state = "khaki"

/obj/item/clothing/under/pants/camo
	name = "camo pants"
	desc = "Пара штанов лесного камуфляжа. Вероятно, не лучший выбор для космической станции."
	icon_state = "camopants"

/obj/item/clothing/under/pants/jeanripped
	name = "ripped jeans"
	desc = "Если ты носишь это, ты бедняк или бунтарь."
	icon_state = "jean_ripped"

/obj/item/clothing/under/pants/jeanshort
	name = "jean shorts"
	desc = "На самом деле это просто джинсы, разрезанные пополам."
	icon_state = "jean_shorts"

/obj/item/clothing/under/pants/denimskirt
	name = "denim skirt"
	desc = "На самом деле это просто дырка от джинсовой штанины, вырезанная из пары."
	icon_state = "denim_skirt"
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/pants/chaps
	name = "black chaps"
	body_parts_covered = LEGS
	desc = "Йихау"
	icon_state = "chaps"

/obj/item/clothing/under/pants/yoga
	name = "yoga pants"
	desc = "Удобный!"
	icon_state = "yoga_pants"
