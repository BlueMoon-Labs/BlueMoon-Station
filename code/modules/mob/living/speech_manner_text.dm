#define SPEECH_MANNER_LOWER_CYR "абвгдеёжзийклмнопрстуфхцчшщъыьэюя"
#define SPEECH_MANNER_UPPER_CYR "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"
#define SPEECH_MANNER_LATIN "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
#define SPEECH_MANNER_VOWELS "аеёиоуыэюяАЕЁИОУЫЭЮЯaeiouyAEIOUY"
#define SPEECH_MANNER_ENTITY_MAX_LEN 10

/// Буква ли один символ (кириллица или латиница).
/proc/speech_manner_is_letter(unit)
	if(length_char(unit) != 1)
		return FALSE
	return findtext(SPEECH_MANNER_LOWER_CYR, unit) || findtext(SPEECH_MANNER_UPPER_CYR, unit) || findtext(SPEECH_MANNER_LATIN, unit)

/proc/speech_manner_is_vowel(unit)
	return length_char(unit) == 1 && findtextEx(SPEECH_MANNER_VOWELS, unit)

/proc/speech_manner_is_lower(unit)
	return speech_manner_is_letter(unit) && lowertext(unit) == unit

/// Слово капсом: в нём хотя бы две буквы и ни одной строчной.
/proc/speech_manner_is_caps(list/units)
	var/letters = 0
	for(var/unit in units)
		if(!speech_manner_is_letter(unit))
			continue
		if(speech_manner_is_lower(unit))
			return FALSE
		letters++
	return letters > 1

/// Строка с первой буквой в нижнем регистре.
/proc/speech_manner_lowercase_first(text)
	if(!length(text))
		return text
	return lowertext(copytext_char(text, 1, 2)) + copytext_char(text, 2)

/**
 * Делит строку на слова по пробелам; слово - список единиц. Единица - один символ,
 * html-сущность (&#39;) или тег целиком, чтобы фильтры их не резали.
 */
/proc/speech_manner_words(message)
	var/list/words = list()
	var/list/word = list()
	var/static/regex/entity = regex(@"^&#?[a-zA-Z0-9]+;")
	var/text_len = length(message)
	var/index = 1
	while(index <= text_len)
		var/char = message[index]
		var/unit_end = 0
		if(char == "&" && entity.Find(copytext(message, index, index + SPEECH_MANNER_ENTITY_MAX_LEN)))
			unit_end = index + length(entity.match) - 1
		else if(char == "<")
			unit_end = findtext(message, ">", index)
		if(unit_end)
			word += copytext(message, index, unit_end + 1)
			index = unit_end + 1
			continue
		index += length(char)
		if(char == " ")
			words += list(word)
			word = list()
			continue
		word += char
	words += list(word)
	return words

/// Слово, которое фильтр не трогает: ссылка или слово без букв.
/proc/speech_manner_word_is_fixed(list/units)
	var/joined = jointext(units, "")
	if(findtext(joined, "://"))
		return TRUE
	// Адрес может стоять после открывающей скобки или кавычки.
	var/first_letter = 1
	while(first_letter <= length(units) && !speech_manner_is_letter(units[first_letter]))
		first_letter++
	if(first_letter <= length(units) && findtext(jointext(units.Copy(first_letter), ""), "www.") == 1)
		return TRUE
	for(var/unit in units)
		if(speech_manner_is_letter(unit))
			return FALSE
	return TRUE

/// Добавляет обрыв к концу слова; запятую и точку обрыв заменяет, после ! и ? не ставится.
/proc/speech_manner_trail(list/units, suffix = "...")
	var/list/result = units.Copy()
	var/last = length(result) ? result[length(result)] : null
	if(last == "!" || last == "?")
		return result
	if(last == "." && length(result) > 1 && result[length(result) - 1] == ".")
		return result
	if(last == "," || last == "." || last == ";" || last == ":")
		result.Cut(length(result))
	result += suffix
	return result

/// Индексы букв слова.
/proc/speech_manner_letter_indexes(list/units)
	. = list()
	for(var/index in 1 to length(units))
		if(speech_manner_is_letter(units[index]))
			. += index

/// Заикание на первой букве: "П-привет", с repeats повторами.
/proc/speech_manner_stammer(list/units, repeats = 1)
	var/list/letters = speech_manner_letter_indexes(units)
	if(!length(letters))
		return units
	var/list/result = units.Copy()
	var/first_index = letters[1]
	var/first = result[first_index]
	var/echo = first
	if(length(letters) > 1 && speech_manner_is_lower(units[letters[2]]))
		echo = lowertext(first)
		result[first_index] = echo
	var/prefix = first
	for(var/i in 2 to repeats)
		prefix += "-[echo]"
	result.Insert(first_index, "[prefix]-")
	return result

/// Растягивает случайную гласную слова, с pick_last - последнюю.
/proc/speech_manner_stretch(list/units, pick_last = FALSE, times = 2)
	var/list/vowels = list()
	for(var/index in 1 to length(units))
		if(speech_manner_is_vowel(units[index]))
			vowels += index
	if(!length(vowels))
		return units
	var/list/result = units.Copy()
	var/vowel_index = pick_last ? vowels[length(vowels)] : pick(vowels)
	var/vowel = result[vowel_index]
	var/echo = speech_manner_is_caps(units) ? uppertext(vowel) : lowertext(vowel)
	var/tail = ""
	for(var/i in 1 to times)
		tail += echo
	result[vowel_index] = vowel + tail
	return result

/// Меняет местами две соседние буквы в середине длинного слова.
/proc/speech_manner_swap_letters(list/units)
	var/list/letters = speech_manner_letter_indexes(units)
	var/list/pairs = list()
	for(var/i in 2 to length(letters) - 2)
		if(letters[i + 1] == letters[i] + 1)
			pairs += letters[i]
	if(!length(pairs))
		return units
	var/list/result = units.Copy()
	var/index = pick(pairs)
	result.Swap(index, index + 1)
	return result

/// Обрыв посреди длинного слова: "пере...дать".
/proc/speech_manner_break_word(list/units, min_letters = 7)
	var/list/letters = speech_manner_letter_indexes(units)
	if(length(letters) < min_letters)
		return units
	var/list/result = units.Copy()
	var/break_after = letters[round(length(letters) / 2)]
	result.Insert(break_after + 1, "...")
	return result

#undef SPEECH_MANNER_LOWER_CYR
#undef SPEECH_MANNER_UPPER_CYR
#undef SPEECH_MANNER_LATIN
#undef SPEECH_MANNER_VOWELS
#undef SPEECH_MANNER_ENTITY_MAX_LEN
