
/obj/item/clothing/under/rank/cargo/qm
	name = "quartermaster's jumpsuit"
	desc = "Это комбинезон, который носит интендант. Он специально разработан для предотвращения травм спины, вызванных толканием бумаги."
	icon_state = "qm"
	item_state = "lb_suit"

/obj/item/clothing/under/rank/cargo/qm/skirt
	name = "quartermaster's jumpskirt"
	desc = "Это юбка-комбинезон интенданта. Он специально разработан для предотвращения травм спины, вызванных толканием бумаги."
	icon_state = "qm_skirt"
	item_state = "lb_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/cargo/bitrunner
	name = "bitrunner's jumpsuit"
	desc = "Это кожаный комбинезон, который носят битраннеры. Безвкусно, но удобно носить, если долго сидеть."
	icon_state = "bitrunner"
	item_state = "w_suit"

/obj/item/clothing/under/rank/cargo/tech
	name = "cargo technician's jumpsuit"
	desc = "Шоооортс! Они удобны и их легко носить!"
	icon_state = "cargo"
	item_state = "lb_suit"
	alt_covers_chest = TRUE
	unique_reskin = list(
		"Alt" = list("icon_state" = "cargo_alt")
	)

/obj/item/clothing/under/rank/cargo/util
	name = "cargo utility uniform"
	desc = "рабочая униформа для грузового персонала"
	icon_state = "utilsupply"
	item_state = "utilsupply"
	can_adjust = FALSE


/obj/item/clothing/under/rank/cargo/tech/skirt
	name = "cargo technician's jumpskirt"
	desc = "Скиииииртс! Они удобны и их легко носить"
	icon_state = "cargo_skirt"
	item_state = "lb_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/cargo/tech/long
	name = "cargo technician's jumpsuit (trousers)"
	desc = "Вариант униформы грузового техника с соответствующими брюками, подходящий для более холодного климата и скромных рабочих."
	icon_state = "cargo_long"
	item_state = "lb_suit"
	alt_covers_chest = TRUE

/obj/item/clothing/under/rank/cargo/miner
	name = "shaft miner's jumpsuit"
	desc = "Это удобный комбинезон с прочным комплектом комбинезона. Это очень грязно."
	armor_type = /datum/armor/miner
	icon_state = "miner"
	item_state = "miner"

/obj/item/clothing/under/rank/cargo/miner/lavaland
	desc = "Зеленая униформа для работы в опасных условиях."
	name = "shaft miner's jumpsuit"
	icon_state = "explorer"
	item_state = "explorer"
	can_adjust = FALSE
