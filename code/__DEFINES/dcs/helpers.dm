/// Used to trigger signals and call procs registered for that signal
/// The datum hosting the signal is automaticaly added as the first argument
/// Returns a bitfield gathered from all registered procs
/// Arguments given here are packaged in a list and given to _SendSignal
#define SEND_SIGNAL(target, sigtype, arguments...) ( !target.comp_lookup || !target.comp_lookup[sigtype] ? NONE : target._SendSignal(sigtype, list(target, ##arguments)) )

#define SEND_GLOBAL_SIGNAL(sigtype, arguments...) ( SEND_SIGNAL(SSdcs, sigtype, ##arguments) )

// Внутри Life не входим в диспетчер и не создаём список аргументов без подписчиков.
#define LIFE_FUNCTION_HANDLED(target, signal, seconds, tick) (target.comp_lookup?[signal] && target.dispatch_life_function(signal, seconds, tick))

// Ссылка на вид или ДНК может пережить qdel. Все стадии Life проверяют один и тот же снимок.
#define LIFE_ANATOMY_CHANGED(actual_dna, saved_dna, saved_species, saved_layout) ((actual_dna) != (saved_dna) \
	|| (saved_dna && (QDELING(saved_dna) || saved_dna.losing_species)) || saved_dna?.species != (saved_species) \
	|| (saved_species && QDELING(saved_species)) || saved_species?.organ_layout != (saved_layout))

// В горячем пути не вызываем valid() и has_dna() на каждом органе. Аргументы должны быть локальными ссылками.
#define BIOLOGICAL_TICK_VALID(tick, allow_dead) (!QDELETED(tick) && !QDELETED((tick).body) \
	&& ((allow_dead) || (tick).body.stat != DEAD) \
	&& !LIFE_ANATOMY_CHANGED((tick).carbon_body ? (tick).carbon_body.dna : (tick).body.has_dna(), (tick).dna, (tick).species, (tick).organ_layout))

// Обе ссылки уже проверены в текущем синхронном блоке. Между проверкой и макросом нет внешних вызовов.
#define ORGAN_PLACEMENT_MATCHES(organ, body) ((organ).owner == (body) \
	&& ((organ).limb_mount || !(organ).slot ? ((organ) in (body).internal_organs) : (body).internal_organs_slot?[(organ).slot] == (organ)))

// Общий контракт для внешнего installed_in(). Аргументы обоих макросов без побочных эффектов.
#define ORGAN_INSTALLED_IN(organ, body) (!QDELETED(organ) && !QDELETED(body) && ORGAN_PLACEMENT_MATCHES(organ, body))

/// Signifies that this proc is used to handle signals.
/// Every proc you pass to RegisterSignal must have this.
#define SIGNAL_HANDLER SHOULD_NOT_SLEEP(TRUE)

/// Signifies that this proc is used to handle signals, but also sleeps.
/// Do not use this for new work.
#define SIGNAL_HANDLER_DOES_SLEEP

/// A wrapper for _AddElement that allows us to pretend we're using normal named arguments
#define AddElement(arguments...) _AddElement(list(##arguments))
/// A wrapper for _RemoveElement that allows us to pretend we're using normal named arguments
#define RemoveElement(arguments...) _RemoveElement(list(##arguments))

/// A wrapper for _AddComponent that allows us to pretend we're using normal named arguments
#define AddComponent(arguments...) _AddComponent(list(##arguments))
