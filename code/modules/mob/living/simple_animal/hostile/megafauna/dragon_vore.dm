/mob/living/simple_animal/hostile/megafauna/dragon
	vore_active = TRUE
	isPredator = TRUE

/mob/living/simple_animal/hostile/megafauna/dragon/Initialize()
	// Create and register 'stomachs'
	var/obj/belly/megafauna/dragon/maw/maw = new(src)
	var/obj/belly/megafauna/dragon/gullet/gullet = new(src)
	var/obj/belly/megafauna/dragon/gut/gut = new(src)
	// Connect 'stomachs' together
	maw.transferlocation = gullet
	gullet.transferlocation = gut
	vore_selected = maw  // NPC eats into maw
	return ..()

/obj/belly/megafauna/dragon
	human_prey_swallow_time = 50 // maybe enough to switch targets if distracted
	nonhuman_prey_swallow_time = 50

/obj/belly/megafauna/dragon/maw
	name = "maw"
	desc = "Пасть ужасного пепельного дракона смыкается вокруг вас, погружая вас в невыносимо жаркую и отвратительную среду. Кислотная слюна покалывает ваше тело, а язык толкает вас дальше назад... к темному пищеводу."
	vore_verb = "scoop"
	vore_sound = "Stomach Move"
	swallow_time = 60
	escapechance = 25
	// From above, will transfer into gullet
	transferchance = 25
	autotransferchance = 90
	autotransferwait = 200

/obj/belly/megafauna/dragon/gullet
	name = "gullet"
	desc = "Волна мышечных сокращений и изгибающийся язык проталкивают вас вниз, словно любую другую пищу. Выбора нет — вас просто пожирают. Мрачный внешний мир сменяется сокращающейся влажной плотью. Единственный свет здесь — тот, что вы принесли с собой."
	swallow_time = 60  // costs extra time to eat directly to here
	escapechance = 5
	vore_sound = "Squish2"
	// From above, will transfer into gut
	transferchance = 25
	autotransferchance = 90
	autotransferwait = 200

/obj/belly/megafauna/dragon/gut
	name = "gut"
	vore_capacity = 5 //I doubt this many people will actually last in the gut, but...
	vore_sound = "Tauric Swallow"
	desc = "Вас приветствует поток жгучей сукровицы, и вы попадаете в желудок Дрейка. Морщинистые стены жадно трутся о вас, кислотная слизь проникает в ваше тело, а вы становитесь топливом и пищей для превосходящего хищника. Все, что осталось, — это готовность вашего тела противостоять своей судьбе."
	digest_mode = DM_DRAGON
	digest_burn = 2
	swallow_time = 100  // costs extra time to eat directly to here
	escapechance = 0
