/obj/item/reagent_containers/food/snacks/meat
	var/subjectname = ""
	var/subjectjob = null
	custom_materials = list(/datum/material/meat = MINERAL_MATERIAL_AMOUNT * 4)

/obj/item/reagent_containers/food/snacks/meat/slab
	name = "meat"
	desc = "Кусок мяса."
	icon_state = "meat"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/cooking_oil = 2) //Meat has fats that a food processor can process into cooking oil
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/steak/plain
	slice_path = /obj/item/reagent_containers/food/snacks/meat/rawcutlet/plain
	slices_num = 3
	filling_color = "#FF0000"
	tastes = list("meat" = 1)
	foodtype = MEAT | RAW

/obj/item/reagent_containers/food/snacks/meat/slab/make_dryable()
	AddElement(/datum/element/dryable, /obj/item/reagent_containers/food/snacks/sosjerky/healthy)

/obj/item/reagent_containers/food/snacks/meat/rawcutlet/plain/OnCreatedFromProcessing(mob/living/user, obj/item/work_tool, list/chosen_option, obj/item/reagent_containers/food/snacks/meat/original_atom)
	..()
	if(!istype(original_atom))
		return
	var/mutable_appearance/filling = mutable_appearance(icon, "rawcutlet_coloration")
	filling.color = original_atom.filling_color
	add_overlay(filling)
	filling_color = original_atom.filling_color
	name = "raw [original_atom.name] cutlet"
	meat_type = original_atom.name

///////////////////////////////////// HUMAN MEATS //////////////////////////////////////////////////////


/obj/item/reagent_containers/food/snacks/meat/slab/human
	name = "meat"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/steak/plain/human
	slice_path = /obj/item/reagent_containers/food/snacks/meat/rawcutlet/plain/human
	tastes = list("tender meat" = 1)
	foodtype = MEAT | RAW | GROSS

/obj/item/reagent_containers/food/snacks/meat/rawcutlet/plain/human/OnCreatedFromProcessing(mob/living/user, obj/item/work_tool, list/chosen_option, obj/item/reagent_containers/food/snacks/meat/original_atom)
	..()
	if(!istype(original_atom))
		return
	subjectname = original_atom.subjectname
	subjectjob = original_atom.subjectjob
	if(original_atom.subjectname)
		name = "raw [original_atom.subjectname] cutlet"
	else if(original_atom.subjectjob)
		name = "raw [original_atom.subjectjob] cutlet"
	adjust_food_quality(original_atom.food_quality)

/obj/item/reagent_containers/food/snacks/meat/rawcrab
	name = "raw crab meat"
	desc = "Куча сырого крабового мяса."
	icon_state = "crabmeatraw"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/crab
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/cooking_oil = 3)
	filling_color = "#EAD079"
	tastes = list("raw crab" = 1)
	foodtype = RAW | MEAT | SEAFOOD

/obj/item/reagent_containers/food/snacks/meat/crab
	name = "crab meat"
	desc = "Немного вкусно приготовленного крабового мяса."
	icon_state = "crabmeat"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/consumable/cooking_oil = 2)
	filling_color = "#DFB73A"
	tastes = list("crab" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/meat/slab/chicken
	name = "chicken meat"
	desc = "Кусок сырой курицы. Не забывайте мыть руки!"
	icon_state = "chickenbreast"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/steak/chicken
	slice_path = /obj/item/reagent_containers/food/snacks/meat/rawcutlet/chicken
	tastes = list("chicken" = 1)

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/slime
	icon_state = "slimemeat"
	desc = "Потому что желе не было достаточно оскорбительным для веганов."
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/toxin/slimejelly = 3)
	filling_color = "#00FFFF"
	tastes = list("slime" = 1, "jelly" = 1)
	foodtype = MEAT | RAW | TOXIC

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/golem
	icon_state = "golemmeat"
	desc = "Съедобные камни, добро пожаловать в будущее."
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/iron = 3)
	filling_color = "#A9A9A9"
	tastes = list("rock" = 1)
	foodtype = MEAT | RAW | GROSS

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/golem/adamantine
	icon_state = "agolemmeat"
	desc = "Из загона для слаймов — к руне, а затем на кухню. Наука."
	filling_color = "#66CDAA"
	foodtype = MEAT | RAW | GROSS

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/lizard
	icon_state = "lizardmeat"
	desc = "Вкусные последствия расправы над динозавром."
	filling_color = "#6B8E23"
	tastes = list("meat" = 4, "scales" = 1)
	foodtype = MEAT | RAW

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/plant
	icon_state = "plantmeat"
	desc = "Все радости здорового питания и все удовольствия каннибализма."
	filling_color = "#E9967A"
	tastes = list("salad" = 1, "wood" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/shadow
	icon_state = "shadowmeat"
	desc = "Ой, какая мрачность."
	filling_color = "#202020"
	tastes = list("darkness" = 1, "meat" = 1)
	foodtype = MEAT | RAW

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/fly
	icon_state = "flymeat"
	desc = "Ничто так не возбуждает аппетит, как кишащая опарышами плоть радиоактивного мутанта."
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/uranium = 3)
	tastes = list("maggots" = 1, "the inside of a reactor" = 1)
	foodtype = MEAT | RAW | GROSS

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/insect
	icon_state = "mothmeat"
	desc = "Неприятно мучнистое и сухое. Хотя довольно красивое."
	filling_color = "#BF896B"
	tastes = list("dust" = 1, "powder" = 1, "meat" = 2)
	foodtype = MEAT | RAW

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/skeleton
	name = "bone"
	icon_state = "skeletonmeat"
	desc = "Есть момент, когда этому нужно положить конец, и мы явно его прошли."
	filling_color = "#F0F0F0"
	tastes = list("bone" = 1)
	slice_path = null  //can't slice a bone into cutlets
	foodtype = GROSS

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/zombie
	name = " meat (rotten)"
	icon_state = "rottenmeat"
	desc = "На полпути к тому, чтобы стать удобрением для вашего сада."
	filling_color = "#6B8E23"
	tastes = list("brains" = 1, "meat" = 1)
	foodtype = RAW | MEAT | TOXIC

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/ethereal
	icon_state = "etherealmeat"
	desc = "Так сияет, что кажется: съешь — и тоже засияешь"
	filling_color = "#97ee63"
	list_reagents = list(/datum/reagent/consumable/liquidelectricity = 3)
	tastes = list("pure electricity" = 2, "meat" = 1)
	foodtype = RAW | MEAT | TOXIC

/obj/item/reagent_containers/food/snacks/carpmeat/aquatic
	name = "fillet"
	desc = "Филе одного из местных водных обитателей."
	parasites = FALSE

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/ipc
	icon_state = "ipcmeat"
	desc = "Отвратительное мясо робота."
	filling_color = "#000000"
	tastes = list("metal" = 1)

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/avian
	desc = "На вкус как курица — потому что это она и есть!"
	icon_state = "birdmeat"
	filling_color = "#BF896B"
	tastes = list("chicken" = 1)

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/mammal
	desc = "На вкус сладкое... отдалённо напоминает курицу."
	filling_color = "#6B8E23"
	tastes = list("brains" = 1, "meat" = 1)



////////////////////////////////////// OTHER MEATS ////////////////////////////////////////////////////////


/obj/item/reagent_containers/food/snacks/meat/slab/synthmeat
	name = "synthmeat"
	desc = "Синтетический кусок мяса."
	foodtype = RAW | MEAT //hurr durr chemicals we're harmed in the production of this meat thus its non-vegan.

/obj/item/reagent_containers/food/snacks/meat/slab/meatproduct
	name = "meat product"
	desc = "Кусок мясного продукта из станционного вторсырья, прошедшего химическую обработку."
	foodtype = RAW | MEAT

/obj/item/reagent_containers/food/snacks/meat/slab/monkey
	name = "monkey meat"
	foodtype = RAW | MEAT

/obj/item/reagent_containers/food/snacks/meat/slab/corgi
	name = "corgi meat"
	desc = "На вкус как... ну, вы знаете..."
	tastes = list("meat" = 4, "a fondness for wearing hats" = 1)
	foodtype = RAW | MEAT | GROSS

/obj/item/reagent_containers/food/snacks/meat/slab/pug
	name = "pug meat"
	desc = "На вкус как... ну, вы знаете..."
	foodtype = RAW | MEAT | GROSS

/obj/item/reagent_containers/food/snacks/meat/slab/killertomato
	name = "killer tomato meat"
	desc = "Кусочек огромного помидора."
	icon_state = "tomatomeat"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	filling_color = "#FF0000"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/steak/killertomato
	slice_path = /obj/item/reagent_containers/food/snacks/meat/rawcutlet/killertomato
	tastes = list("tomato" = 1)
	foodtype = FRUIT

/obj/item/reagent_containers/food/snacks/meat/slab/bear
	name = "bear meat"
	desc = "Очень мужественный кусок мяса."
	icon_state = "bearmeat"
	list_reagents = list(/datum/reagent/consumable/nutriment = 12, /datum/reagent/medicine/morphine = 5, /datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/consumable/cooking_oil = 6)
	filling_color = "#FFB6C1"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/steak/bear
	slice_path = /obj/item/reagent_containers/food/snacks/meat/rawcutlet/bear
	tastes = list("meat" = 1, "salmon" = 1)
	foodtype = RAW | MEAT

/obj/item/reagent_containers/food/snacks/meat/slab/xeno
	name = "xeno meat"
	desc = "Кусок мяса."
	icon_state = "xenomeat"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 1)
	bitesize = 4
	filling_color = "#32CD32"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/steak/xeno
	slice_path = /obj/item/reagent_containers/food/snacks/meat/rawcutlet/xeno
	tastes = list("meat" = 1, "acid" = 1)
	foodtype = RAW | MEAT

/obj/item/reagent_containers/food/snacks/meat/slab/spider
	name = "spider meat"
	desc = "Кусок паучьего мяса."
	icon_state = "spidermeat"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/toxin = 3, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#7CFC00"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/steak/spider
	slice_path = /obj/item/reagent_containers/food/snacks/meat/rawcutlet/spider
	tastes = list("cobwebs" = 1)
	foodtype = RAW | MEAT | TOXIC

/obj/item/reagent_containers/food/snacks/meat/slab/goliath
	name = "goliath meat"
	desc = "Кусок мяса голиафа. Сейчас он не очень съедобен, но в лаве готовится отлично."
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/toxin = 5, /datum/reagent/consumable/cooking_oil = 3)
	icon_state = "goliathmeat"
	tastes = list("meat" = 1)
	foodtype = RAW | MEAT | TOXIC

/obj/item/reagent_containers/food/snacks/meat/slab/goliath/fire_act()
	. = ..()
	visible_message("[src] finishes cooking!")
	new /obj/item/reagent_containers/food/snacks/meat/steak/goliath(loc)
	qdel(src)

/obj/item/reagent_containers/food/snacks/meat/slab/dragon
	name = "ash drake meat"
	desc = "Мясо пепельного дракона. Вероятно, не стоит есть его сырым."
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/toxin = 5, /datum/reagent/consumable/cooking_oil = 3)
	icon_state = "goliathmeat"
	tastes = list("meat" = 1)
	foodtype = RAW | MEAT | TOXIC

/obj/item/reagent_containers/food/snacks/meat/slab/dragon/fire_act()
	. = ..()
	visible_message("[src] finishes cooking!")
	new /obj/item/reagent_containers/food/snacks/meat/steak/dragon(loc)
	qdel(src)

/obj/item/reagent_containers/food/snacks/meat/slab/meatwheat
	name = "meatwheat clump"
	desc = "На мясо не похоже, но ваши требования и так не <i>настолько</i> высоки."
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/consumable/cooking_oil = 1)
	filling_color = rgb(150, 0, 0)
	icon_state = "meatwheat_clump"
	bitesize = 4
	tastes = list("meat" = 1, "wheat" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/meat/slab/gorilla
	name = "gorilla meat"
	desc = "Гораздо мясистее, чем мясо обезьяны."
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 1, /datum/reagent/consumable/cooking_oil = 5) //Plenty of fat!

/obj/item/reagent_containers/food/snacks/meat/rawbacon
	name = "raw piece of bacon"
	desc = "Сырой кусок бекона."
	icon_state = "bacon"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/bacon
	bitesize = 2
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/cooking_oil = 3)
	filling_color = "#B22222"
	tastes = list("bacon" = 1)
	foodtype = RAW | MEAT

/obj/item/reagent_containers/food/snacks/meat/bacon
	name = "piece of bacon"
	desc = "Вкусный кусок бекона."
	icon_state = "baconcooked"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1, /datum/reagent/consumable/cooking_oil = 2)
	filling_color = "#854817"
	tastes = list("bacon" = 1)
	foodtype = MEAT | BREAKFAST

/obj/item/reagent_containers/food/snacks/meat/slab/gondola
	name = "gondola meat"
	desc = "Согласно древним легендам, употребление сырой плоти гондолы дарует внутренний покой."
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/tranquility = 5, /datum/reagent/consumable/cooking_oil = 3)
	tastes = list("meat" = 4, "tranquility" = 1)
	filling_color = "#9A6750"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/steak/gondola
	slice_path = /obj/item/reagent_containers/food/snacks/meat/rawcutlet/gondola
	foodtype = RAW | MEAT

/obj/item/reagent_containers/food/snacks/meat/slab/wisdomcow
	name = "wisdom cow meat"
	desc = "Мясо легендарного существа, известного как корова мудрости. Ты монстр."
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/medicine/liquid_wisdom = 5)
	tastes = list("meat" = 1, "wisdom" = 5)
	filling_color = "#18e3ca"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/steak/wisdomcow
	slice_path = /obj/item/reagent_containers/food/snacks/meat/rawcutlet/wisdomcow

////////////////////////////////////// MEAT STEAKS ///////////////////////////////////////////////////////////


/obj/item/reagent_containers/food/snacks/meat/steak
	name = "steak"
	desc = "Кусок острого пряного мяса."
	icon_state = "meatsteak"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 1)
	trash = /obj/item/trash/plate
	filling_color = "#B22222"
	foodtype = MEAT
	tastes = list("meat" = 1)

/obj/item/reagent_containers/food/snacks/meat/steak/on_microwave_cooked(datum/source, atom/source_item, cooking_efficiency = 1)
	. = ..()
	name = "[source_item.name] steak"

/obj/item/reagent_containers/food/snacks/meat/steak/chicken
	name = "chicken steak" //Can you have chicken steaks? Maybe this should be renamed once it gets new sprites.
	icon_state = "chickenbreast_cooked"
	tastes = list("chicken" = 1)

/obj/item/reagent_containers/food/snacks/meat/steak/fish
	name = "fish fillet"
	icon = 'modular_bluemoon/fishing/icons/obj/food.dmi'
	icon_state = "fishfry_carp"
	tastes = list("charred sushi" = 1)
	cooked_type = /obj/item/reagent_containers/food/snacks/dried_fish

/obj/item/reagent_containers/food/snacks/meat/steak/plain
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/meat/steak/plain/human
	tastes = list("tender meat" = 1)
	foodtype = MEAT | GROSS

/obj/item/reagent_containers/food/snacks/meat/steak/plain/human/on_microwave_cooked(datum/source, obj/item/reagent_containers/food/snacks/meat/slab/source_item, cooking_efficiency = 1)
	. = ..()
	if(!istype(source_item))
		return

	subjectname = source_item.subjectname
	subjectjob = source_item.subjectjob
	if(subjectname)
		name = "[source_item.subjectname] meatsteak"
	else if(subjectjob)
		name = "[source_item.subjectjob] meatsteak"

/obj/item/reagent_containers/food/snacks/meat/steak/plain/pig
	tastes = list("pig meat" = 1)
	foodtype = GROSS

/obj/item/reagent_containers/food/snacks/meat/steak/penguin
	name = "penguin steak"
	tastes = list("beef" = 1, "cod fish" = 1)

/obj/item/reagent_containers/food/snacks/meat/steak/killertomato
	name = "killer tomato steak"
	tastes = list("tomato" = 1)
	foodtype = FRUIT

/obj/item/reagent_containers/food/snacks/meat/steak/bear
	name = "bear steak"
	icon_state = "bearcook"
	tastes = list("meat" = 1, "salmon" = 1)

/obj/item/reagent_containers/food/snacks/meat/steak/xeno
	name = "xeno steak"
	tastes = list("meat" = 1, "acid" = 1)

/obj/item/reagent_containers/food/snacks/meat/steak/spider
	name = "spider steak"
	tastes = list("cobwebs" = 1)

/obj/item/reagent_containers/food/snacks/meat/steak/goliath
	name = "goliath steak"
	desc = "Вкусный стейк, приготовленный в лаве."
	resistance_flags = LAVA_PROOF | FIRE_PROOF
	icon_state = "goliathsteak"
	trash = null
	tastes = list("meat" = 1, "rock" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/meat/steak/dragon
	name = "dragon steak"
	desc = "Пряный."
	resistance_flags = LAVA_PROOF | FIRE_PROOF
	icon_state = "goliathsteak"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/capsaicin = 3)
	trash = null
	tastes = list("meat" = 1, "fire" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/meat/steak/gondola
	name = "gondola steak"
	tastes = list("meat" = 1, "tranquility" = 1)

/obj/item/reagent_containers/food/snacks/meat/steak/wisdomcow
	name = "wisdom cow steak"
	tastes = list("meat" = 1, "wisdom" = 5)

//////////////////////////////// MEAT CUTLETS ///////////////////////////////////////////////////////

//Raw cutlets

/obj/item/reagent_containers/food/snacks/meat/rawcutlet
	name = "raw cutlet"
	desc = "Котлета из сырого мяса."
	icon_state = "rawcutlet"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/cutlet/plain
	bitesize = 2
	list_reagents = list(/datum/reagent/consumable/nutriment = 1)
	filling_color = "#B22222"
	tastes = list("meat" = 1)
	var/meat_type = "meat"
	foodtype = MEAT | RAW

/obj/item/reagent_containers/food/snacks/meat/rawcutlet/plain
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/meat/rawcutlet/plain/human
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/cutlet/plain/human
	tastes = list("tender meat" = 1)
	foodtype = MEAT | RAW | GROSS

/obj/item/reagent_containers/food/snacks/meat/rawcutlet/chicken
	name = "raw chicken cutlet"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/cutlet/chicken
	tastes = list("chicken" = 1)

/obj/item/reagent_containers/food/snacks/meat/rawcutlet/killertomato
	name = "raw killer tomato cutlet"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/cutlet/killertomato
	tastes = list("tomato" = 1)
	foodtype = FRUIT

/obj/item/reagent_containers/food/snacks/meat/rawcutlet/bear
	name = "raw bear cutlet"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/cutlet/bear
	tastes = list("meat" = 1, "salmon" = 1)

/obj/item/reagent_containers/food/snacks/meat/rawcutlet/xeno
	name = "raw xeno cutlet"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/cutlet/xeno
	tastes = list("meat" = 1, "acid" = 1)

/obj/item/reagent_containers/food/snacks/meat/rawcutlet/spider
	name = "raw spider cutlet"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/cutlet/spider
	tastes = list("cobwebs" = 1)

/obj/item/reagent_containers/food/snacks/meat/rawcutlet/gondola
	name = "raw gondola cutlet"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/cutlet/gondola
	tastes = list("meat" = 1, "tranquility" = 1)

/obj/item/reagent_containers/food/snacks/meat/rawcutlet/wisdomcow
	name = "raw wisdom cow cutlet"
	cooked_type = /obj/item/reagent_containers/food/snacks/meat/cutlet/wisdomcow
	tastes = list("meat" = 1, "wisdom" = 5)

//Cooked cutlets

/obj/item/reagent_containers/food/snacks/meat/cutlet
	name = "cutlet"
	desc = "Приготовленная мясная котлета."
	icon_state = "cutlet"
	bitesize = 2
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#B22222"
	tastes = list("meat" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/meat/cutlet/plain

/obj/item/reagent_containers/food/snacks/meat/cutlet/plain/on_microwave_cooked(datum/source, obj/item/reagent_containers/food/snacks/meat/rawcutlet/source_item, cooking_efficiency = 1)
	. = ..()
	if(!istype(source_item))
		return

	name = "[source_item.meat_type] cutlet"

/obj/item/reagent_containers/food/snacks/meat/cutlet/plain/human
	tastes = list("tender meat" = 1)
	foodtype = MEAT | GROSS

/obj/item/reagent_containers/food/snacks/meat/cutlet/plain/human/on_microwave_cooked(datum/source, obj/item/reagent_containers/food/snacks/meat/slab/source_item, cooking_efficiency = 1)
	. = ..()
	if(!istype(source_item))
		return

	if(subjectname)
		name = "[source_item.subjectname] cutlet"
	else if(subjectjob)
		name = "[source_item.subjectjob] cutlet"

/obj/item/reagent_containers/food/snacks/meat/cutlet/killertomato
	name = "killer tomato cutlet"
	tastes = list("tomato" = 1)
	foodtype = FRUIT

/obj/item/reagent_containers/food/snacks/meat/cutlet/bear
	name = "bear cutlet"
	tastes = list("meat" = 1, "salmon" = 1)

/obj/item/reagent_containers/food/snacks/meat/cutlet/xeno
	name = "xeno cutlet"
	tastes = list("meat" = 1, "acid" = 1)

/obj/item/reagent_containers/food/snacks/meat/cutlet/spider
	name = "spider cutlet"
	tastes = list("cobwebs" = 1)

/obj/item/reagent_containers/food/snacks/meat/cutlet/gondola
	name = "gondola cutlet"
	tastes = list("meat" = 1, "tranquility" = 1)

/obj/item/reagent_containers/food/snacks/meat/cutlet/penguin
	name = "penguin cutlet"
	tastes = list("beef" = 1, "cod fish" = 1)

/obj/item/reagent_containers/food/snacks/meat/cutlet/chicken
	name = "chicken cutlet"
	tastes = list("chicken" = 1)

/obj/item/reagent_containers/food/snacks/meat/cutlet/wisdomcow
	name = "wisdom cow cutlet"
	tastes = list("meat" = 1, "wisdom" = 5)
