

/////////////////// Dough Ingredients ////////////////////////

/obj/item/reagent_containers/food/snacks/dough
	name = "dough"
	desc = "Кусок теста."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "dough"
	cooked_type = /obj/item/reagent_containers/food/snacks/store/bread/plain
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("dough" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/dough/make_processable()
	..()
	AddElement(/datum/element/processable, TOOL_ROLLINGPIN, /obj/item/reagent_containers/food/snacks/flatdough, 1, 3 SECONDS, table_required = TRUE, screentip_verb = "Раскатать", sound_to_play = SFX_ROLLING_PIN_ROLLING)

// sliceable into 3xdoughslices
/obj/item/reagent_containers/food/snacks/flatdough
	name = "flat dough"
	desc = "Раскатанное тесто."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "flat dough"
	slice_path = /obj/item/reagent_containers/food/snacks/doughslice
	slices_num = 3
	cooked_type = /obj/item/reagent_containers/food/snacks/pizzabread
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("dough" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/flatdough/make_processable()
	..()
	AddElement(/datum/element/processable, TOOL_UNROLLINGPIN, /obj/item/reagent_containers/food/snacks/dough, 1, 3 SECONDS, table_required = TRUE, screentip_verb = "Скатать обратно", sound_to_play = SFX_ROLLING_PIN_ROLLING)

/obj/item/reagent_containers/food/snacks/pizzabread
	name = "pizza bread"
	desc = "Добавьте ингредиенты, чтобы приготовить пиццу."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "pizzabread"
	custom_food_type = /obj/item/reagent_containers/food/snacks/customizable/pizza
	list_reagents = list(/datum/reagent/consumable/nutriment = 7)
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("bread" = 1)
	foodtype = GRAIN


/obj/item/reagent_containers/food/snacks/doughslice
	name = "dough slice"
	desc = "Кусочек теста. Из него можно испечь булочку. Или можно попробовать наступить и посыпать сахаром..."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "doughslice"
	cooked_type = /obj/item/reagent_containers/food/snacks/bun
	filling_color = "#CD853F"
	tastes = list("dough" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/doughslice/attack_self(mob/user)
	. = ..()
	if(.)
		return
	if(user.get_item_by_slot(ITEM_SLOT_FEET))
		to_chat(user, span_warning("Нельзя работать с едой в обуви! Надо сначала снять её"))
		return
	var/obj/item/reagent_containers/food/condiment/sugar/sugarpack
	for(var/obj/item/I in user.held_items)
		if(I == src)
			continue
		if(istype(I, /obj/item/reagent_containers/food/condiment/sugar))
			sugarpack = I
			break
	if(!sugarpack)
		to_chat(user, span_warning("Для формовки нужна пачка сахара во второй руке!"))
		return
	if(!sugarpack.reagents || sugarpack.reagents.get_reagent_amount(/datum/reagent/consumable/sugar) < 1)
		to_chat(user, span_warning("Пачка сахара пуста!"))
		return
	to_chat(user, span_notice("Ты прижимаешь ногу к тесту, придавая ему форму лапки..."))
	if(!do_after(user, 1 SECONDS, user))
		to_chat(user, span_warning("Ты сбился!"))
		return
	sugarpack.reagents.remove_reagent((/datum/reagent/consumable/sugar), 1)
	var/obj/item/reagent_containers/food/snacks/pawcookie_raw/form = new(get_turf(user))
	qdel(src)
	user.put_in_hands(form)
	to_chat(user, span_notice("Заготовка готова! Теперь её можно разогреть"))

/obj/item/reagent_containers/food/snacks/bun
	name = "bun"
	desc = "База для любого уважающего себя бургера."
	icon = 'icons/obj/food/burgerbread.dmi'
	icon_state = "bun"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1)
	custom_food_type = /obj/item/reagent_containers/food/snacks/customizable/burger
	filling_color = "#CD853F"
	tastes = list("bun" = 1) // the bun tastes of bun.
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/cakebatter
	name = "cake batter"
	desc = "Приготовьте его, чтобы получить торт."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "cakebatter"
	cooked_type = /obj/item/reagent_containers/food/snacks/store/cake/plain
	list_reagents = list(/datum/reagent/consumable/nutriment = 9)
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("batter" = 1)
	foodtype = GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/cakebatter/make_processable()
	..()
	AddElement(/datum/element/processable, TOOL_ROLLINGPIN, /obj/item/reagent_containers/food/snacks/piedough, 1, 3 SECONDS, table_required = TRUE, screentip_verb = "Раскатать", sound_to_play = SFX_ROLLING_PIN_ROLLING)

/obj/item/reagent_containers/food/snacks/piedough/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/kitchen/unrollingpin))
		if(isturf(loc))
			new /obj/item/reagent_containers/food/snacks/cakebatter(loc)
			to_chat(user, "<span class='notice'>You unflatten [src].</span>")
			qdel(src)
		else
			to_chat(user, "<span class='warning'>You need to put [src] on a surface to undo the rolling!</span>")
	else
		..()

/obj/item/reagent_containers/food/snacks/piedough/make_processable()
	..()
	AddElement(/datum/element/processable, TOOL_UNROLLINGPIN, /obj/item/reagent_containers/food/snacks/cakebatter, 1, 3 SECONDS, table_required = TRUE, screentip_verb = "Скатать обратно", sound_to_play = SFX_ROLLING_PIN_ROLLING)

/obj/item/reagent_containers/food/snacks/piedough
	name = "pie dough"
	desc = "Приготовьте его, чтобы получить пирог."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "piedough"
	slice_path = /obj/item/reagent_containers/food/snacks/rawpastrybase
	slices_num = 3
	cooked_type = /obj/item/reagent_containers/food/snacks/pie/plain
	list_reagents = list(/datum/reagent/consumable/nutriment = 9)
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("dough" = 1)
	foodtype = GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/rawpastrybase
	name = "raw pastry base"
	desc = "Перед употреблением необходимо приготовить"
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "rawpastrybase"
	cooked_type = /obj/item/reagent_containers/food/snacks/pastrybase
	filling_color = "#CD853F"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1)
	tastes = list("raw pastry" = 1)
	foodtype = GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/pastrybase
	name = "pastry base"
	desc = "Основа для любой уважающей себя выпечки."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "pastrybase"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1)
	filling_color = "#CD853F"
	tastes = list("pastry" = 1)
	foodtype = GRAIN | DAIRY
