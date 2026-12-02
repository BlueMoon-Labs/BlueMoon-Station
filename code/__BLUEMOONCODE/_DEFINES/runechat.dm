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

/// Кнопка «Показать пример» в настройках графики
#define RUNECHAT_PREVIEW_COOLDOWN (1 SECONDS)
#define RUNECHAT_PREVIEW_TEXT "Так над головой выглядят ваши реплики!"
