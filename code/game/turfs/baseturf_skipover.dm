// This is a typepath to just sit in baseturfs and act as a marker for other things.
/turf/baseturf_skipover
	name = "Baseturf skipover placeholder"
	desc = "Это не должно существовать"

/turf/baseturf_skipover/Initialize(mapload)
	. = ..()
	stack_trace("[src]([type]) was instanced which should never happen. Changing into the next baseturf down...")
	ScrapeAway()

/turf/baseturf_skipover/shuttle
	name = "Shuttle baseturf skipover"
	desc = "Действует как нижняя часть шаттла, если ее нет, то пол шаттла пробит."

/turf/baseturf_bottom
	name = "Z-level baseturf placeholder"
	desc = "Маркер базовой поверхности z-уровня, обычно разрешается в пространство."
	baseturfs = /turf/baseturf_bottom
