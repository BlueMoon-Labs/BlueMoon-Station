/**
 * # AI Donator Screens
 *
 * Этот файл содержит донаторские экраны для ИИ.
 *
 * Как добавить новый донаторский экран:
 *
 * 1. Добавьте спрайты в `icons/mob/AI_donator.dmi`:
 *    - `ai-<name>`      — живой стейт
 *    - `ai-<name>_dead` — мёртвый стейт
 *
 * 2. Создайте новый подтип датума:
 *
 *    /datum/ai_donator_screen/<name>
 *        name = "DisplayName"          // Название в радиальном меню
 *        icon_state = "ai-<name>"      // Стейт живого ИИ
 *        icon_state_dead = "ai-<name>_dead" // Стейт мёртвого ИИ
 *        ckey_whitelist = list("ckey") // Список ckey игроков с доступом
 *
 * 3. Добавьте new /datum/ai_donator_screen/<name> в GLOBAL_LIST_INIT_TYPED ниже.
 *
 * Примечания:
 *    - ckey_whitelist поддерживает исходные key, нормализованные ckey и enc1 ID от любого из этих вариантов
 *    - icon_state_dead можно не указывать, тогда при смерти ИИ
 *      будет использоваться стандартный мёртвый стейт из AI.dmi
 *    - Один экран может быть доступен нескольким игрокам:
 *      ckey_whitelist = list("ckey1", "ckey2")
 */

/datum/ai_donator_screen
	var/name = ""
	var/icon = 'icons/mob/AI_donator.dmi'
	var/icon_state = ""
	var/icon_state_dead = ""
	// Для полного корпуса указываем также состояние без питания.
	var/offline_state
	var/list/ckey_whitelist = list()

/datum/ai_donator_screen/proc/is_allowed_for(user_key)
	return length(ckey_whitelist) && is_key_in_whitelist(user_key, ckey_whitelist)

/datum/ai_donator_screen/parallax
	name = "Parallax"
	icon_state = "ai-parallax"
	icon_state_dead = "ai-parallax_dead"
	offline_state = "ai-parallax_offline"
	ckey_whitelist = list("pe4henika")

GLOBAL_LIST_INIT_TYPED(ai_donator_screens, /datum/ai_donator_screen, list(
	new /datum/ai_donator_screen/parallax
))
