// Настройки рунчата в сейве игрока: значения пишутся в сейв, их не переставлять.

// prefs.runechat_anim - как появляется реплика
#define RUNECHAT_ANIM_NONE 0
#define RUNECHAT_ANIM_RISE 1
#define RUNECHAT_ANIM_TYPEWRITER 2
#define RUNECHAT_ANIM_POP 3
#define RUNECHAT_ANIM_SLIDE 4
#define RUNECHAT_ANIM_DROP 5
#define RUNECHAT_ANIM_FLASH 6
/// Каждой реплике своя анимация из перечисленных выше, кроме печатной машинки
#define RUNECHAT_ANIM_RANDOM 7
#define RUNECHAT_ANIM_LAST RUNECHAT_ANIM_RANDOM

// prefs.runechat_text_size
#define RUNECHAT_SIZE_SMALL 0
#define RUNECHAT_SIZE_NORMAL 1
#define RUNECHAT_SIZE_LARGE 2

// prefs.runechat_font - только шрифты с кириллицей
#define RUNECHAT_FONT_DEFAULT 0
#define RUNECHAT_FONT_TINY5 1

// prefs.runechat_lifespan_percent - длительность реплики в процентах от обычной
#define RUNECHAT_LIFESPAN_PERCENT_MIN 50
#define RUNECHAT_LIFESPAN_PERCENT_MAX 300

// prefs.runechat_backdrop - подложка под текстом
#define RUNECHAT_BACKDROP_NONE 0
#define RUNECHAT_BACKDROP_SHADOW 1
#define RUNECHAT_BACKDROP_PLATE 2

// prefs.runechat_outline - толщина обводки в пикселях, от нуля до этого
#define RUNECHAT_OUTLINE_MAX 2

// prefs.runechat_outline_color
#define RUNECHAT_OUTLINE_BLACK 0
#define RUNECHAT_OUTLINE_TONE 1
#define RUNECHAT_OUTLINE_WHITE 2

// prefs.runechat_opacity - непрозрачность реплик в процентах
#define RUNECHAT_OPACITY_MIN 40
#define RUNECHAT_OPACITY_MAX 100

// prefs.runechat_color_mode
#define RUNECHAT_COLOR_NAME 0
#define RUNECHAT_COLOR_CUSTOM 1
#define RUNECHAT_COLOR_MUTED 2

// prefs.runechat_width
#define RUNECHAT_WIDTH_NARROW 0
#define RUNECHAT_WIDTH_NORMAL 1
#define RUNECHAT_WIDTH_WIDE 2

// prefs.runechat_exit - как реплика уходит
#define RUNECHAT_EXIT_FADE 0
#define RUNECHAT_EXIT_FLOAT 1
#define RUNECHAT_EXIT_SHRINK 2
#define RUNECHAT_EXIT_DISPERSE 3
#define RUNECHAT_EXIT_LAST RUNECHAT_EXIT_DISPERSE

// prefs.runechat_stack_limit - сколько реплик держать над одной головой, 0 - без ограничения
#define RUNECHAT_STACK_UNLIMITED 0
#define RUNECHAT_STACK_MAX 5

/// Кнопка «Показать пример» в настройках графики
#define RUNECHAT_PREVIEW_COOLDOWN (1 SECONDS)
#define RUNECHAT_PREVIEW_TEXT "Так над головой выглядят ваши реплики!"
