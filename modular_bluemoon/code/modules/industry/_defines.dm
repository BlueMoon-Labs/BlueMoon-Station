#define FORGE_SKILL /datum/skill/level/dwarfy/blacksmithing

#define FORGE_QUALITY_MIN -1
#define FORGE_QUALITY_MAX 4
#define FORGE_QUALITY_MASTERWORK 3

#define FORGE_MAX_WEAPON_FORCE 55
#define FORGE_MAX_THROW_FORCE 35

#define FORGE_ITEM_MATERIAL_AMOUNT 12000

#define FORGE_CODEX_CRAFTS_FIRST 5
#define FORGE_CODEX_CRAFTS_APPRENTICE 15
#define FORGE_CODEX_MASTERWORKS 5
#define FORGE_CODEX_CRAFTS_RUNE 25

#define FORGE_CATEGORY_INGOT "ingot"
#define FORGE_CATEGORY_WEAPON "weapon"
#define FORGE_CATEGORY_ARMOR "armor"
#define FORGE_CATEGORY_TOOL "tool"
#define FORGE_CATEGORY_UNIQUE "unique"

#define FORGE_POUR_IDLE 0
#define FORGE_POUR_ACTIVE 1
#define FORGE_POUR_READY 2
#define FORGE_POUR_TIMEOUT 18 SECONDS
#define FORGE_FURNACE_COOLING 1.1
#define FORGE_FURNACE_IDLE_COOLING 6
#define FORGE_FURNACE_STABILIZED_IDLE_COOLING_MULT 0.5
#define FORGE_FURNACE_START_TEMPERATURE 250
#define FORGE_FURNACE_STABILIZED_START_TEMPERATURE 500
#define FORGE_FURNACE_STOKE_HEAT 24
#define FORGE_FURNACE_STABILIZED_STOKE_HEAT 48
#define FORGE_PIPE_GAS_CAP 300
#define FORGE_FRESH_OUTLINE_FILTER "forge_fresh_outline"
#define FORGE_FRESH_OUTLINE_COLOR "#ffffff"

#define FORGE_CNC_STAGES 3
#define FORGE_ASSEMBLY_STAGES 3
#define FORGE_PURITY_MAX 2

#define BLACKSMITHING_JOB (1<<17)
#define JOB_DISPLAY_ORDER_BLACKSMITH 46
#define FORGE_POUR_STAGES 1

#define FORGE_SFX_ANVIL_LIGHT 'sound/bluemoon/forge/anvil_light.ogg'
#define FORGE_SFX_ANVIL_HEAVY 'sound/bluemoon/forge/anvil_heavy.ogg'
#define FORGE_SFX_ANVIL_RING 'sound/bluemoon/forge/anvil_ring.ogg'
#define FORGE_SFX_ANVIL_MUTED 'sound/bluemoon/forge/anvil_muted.ogg'
#define FORGE_SFX_BELLOWS 'sound/bluemoon/forge/bellows.ogg'
#define FORGE_SFX_STOKE 'sound/bluemoon/forge/stoke.ogg'
#define FORGE_SFX_IGNITION 'sound/bluemoon/forge/ignition.ogg'
#define FORGE_SFX_FORGE_LOOP 'sound/bluemoon/forge/forge_loop.ogg'
#define FORGE_SFX_QUENCH 'sound/bluemoon/forge/quench.ogg'
#define FORGE_SFX_GRIND 'sound/bluemoon/forge/grind.ogg'
