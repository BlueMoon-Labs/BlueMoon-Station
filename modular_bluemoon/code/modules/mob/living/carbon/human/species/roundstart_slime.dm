// Bubberstation de4d72a, jellypeople.dm и modular_zubbers/.../slimepeople.dm.
// Только стартовый вид. Ксенобиологические формы используют собственную физиологию.

/datum/species/jelly/roundstartslime/New()
	..()
	mutant_bodyparts["horns"] = "None"
	mutant_bodyparts["frills"] = "None"
	mutant_bodyparts["spines"] = "None"
	// В исходных спрайтах полупрозрачны сами пиксели тела. Не меняем общий DMI.
	var/static/icon/opaque_limbs
	if(!opaque_limbs)
		opaque_limbs = icon(DEFAULT_BODYPART_ICON_ORGANIC)
		opaque_limbs.ChangeOpacity(255)
	override_bp_icon = opaque_limbs

/datum/species/jelly/roundstartslime/on_species_gain(mob/living/carbon/slime, datum/species/old_species, pref_load)
	hair_color = slime.dna.features["slime_independent_hair"] ? null : initial(hair_color)
	. = ..()
	slime.AddElement(/datum/element/soft_landing)

/datum/species/jelly/roundstartslime/on_species_loss(mob/living/carbon/slime, datum/species/new_species, pref_load)
	slime.RemoveElement(/datum/element/soft_landing)
	return ..()

/datum/species/jelly/roundstartslime/Cannibalize_Body(mob/living/carbon/human/slime)
	// Дефицит желе вызывает гипоксию, но слайм должен по-прежнему вдыхать плазму.
	if(HAS_TRAIT(slime, TRAIT_NOBREATH))
		return
	if(slime.health >= slime.crit_threshold)
		slime.adjustOxyLoss(HUMAN_MAX_OXYLOSS)
	else if(!HAS_TRAIT(slime, TRAIT_NOCRITDAMAGE))
		slime.adjustOxyLoss(HUMAN_CRIT_MAX_OXYLOSS)

/obj/item/organ/tongue/jelly
	name = "jelly tongue"
	ru_name = "желейный язык"
	ru_name_capital = "Желейный язык"
	desc = "Эластичный язык слайма. Звучит совсем как осенняя космическая птица."
	say_mod = "chirps"
	say_mod_ru = "чирикает"

/datum/species/jelly/roundstartslime/get_species_description()
	return list(
		"Слаймы появились в результате многолетних ксенобиологических экспериментов Нанотрейзен. Их текучее тело по строению напоминает одну большую клетку. Слаймы чувствительны к холоду, а токсины помогают им восстановиться.",
		"Вместо крови у слаймов циркулирует желе. Оно позволяет отращивать утраченные конечности. При нехватке желе слайм начинает задыхаться. Вдыхая плазму, он восполняет запасы желе, но по-прежнему нуждается в кислороде.",
	)

/datum/species/jelly/roundstartslime/get_species_lore()
	return list(
		"В секторе C7 учёные Нанотрейзен наделили разумом выращенных в лаборатории слаймов. С тех пор небольшие общины слаймов появились по всей Вселенной, хотя большинство по-прежнему связано с корпорацией.",
		"Простые органы слайма сосредоточены в центре тела. У слаймов нет единого облика. Они могут менять цвет, отращивать уши и хвосты и даже принимать таврическую форму, хотя полностью сойти за представителя другого вида им трудно.",
		"Для общения слаймы придумали сложный язык жестов и танцев. Они меняют очертания тела и подсвечивают мембрану изнутри благодаря биолюминесценции. Известны случаи, когда человек буквально растворялся в слайме и сам становился слаймом, сохраняя разум. Некоторые исследователи Нанотрейзен добровольно прошли через это превращение.",
	)
