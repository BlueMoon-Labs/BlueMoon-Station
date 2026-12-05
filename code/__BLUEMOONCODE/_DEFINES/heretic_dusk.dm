/// Выплеснутая святая вода жжёт падшего по объёму: ожогов за единицу, от HERETIC_DUSK_HOLY_SPLASH_MIN_BURN до HERETIC_DUSK_HOLY_SPLASH_BURN.
#define HERETIC_DUSK_HOLY_BURN_PER_UNIT 1.5
#define HERETIC_DUSK_HOLY_SPLASH_MIN_BURN 3
#define HERETIC_DUSK_HOLY_SPLASH_GAP (3 SECONDS)
/// Смена облика в «Обезоружить» бьёт только тех, кто бил еретика за это время или держит его.
#define HERETIC_DUSK_GRUDGE_TIME (10 SECONDS)
/// Хватка по цели на свету без отнятой, выжженной или гнилой тени держит короче.
#define HERETIC_DUSK_GRIP_LIT_TIME (5 SECONDS)
#define HERETIC_DUSK_GRIP_MISS_COOLDOWN (5 SECONDS)
/// Добивание срывает одно попадание от HERETIC_DUSK_DRAG_BREAK_DAMAGE урона или HERETIC_DUSK_DRAG_BREAK_HITS любых.
#define HERETIC_DUSK_DRAG_BREAK_DAMAGE 10
#define HERETIC_DUSK_DRAG_BREAK_HITS 2
#define HERETIC_DUSK_LAMP_NOTICE_GAP (1 MINUTES)
/// Лик на освещённой клетке добавляет ожог к каждому удару Пером.
#define HERETIC_DUSK_FACE_BURN 4
#define HERETIC_DUSK_ROT_QUILL_TOX 4
#define HERETIC_DUSK_QUILL_CALL_COOLDOWN (2 SECONDS)
/// Не в своей стихии облика Сумрак копится во столько раз медленнее.
#define HERETIC_DUSK_SLOW_GATHER 2
/// Свет в лицо Крылу даёт единицу Сумрака не чаще этого.
#define HERETIC_DUSK_TORCH_DRINK_GAP (10 SECONDS)
/// Хватка Мансуса в Крыле гасит переносной свет цели: фонарики, КПК и факелы не зажечь это время.
#define HERETIC_DUSK_GRASP_DOUSE (30 SECONDS)
/// Хватка по своей заговорённой лампе гасит её на это время.
#define HERETIC_DUSK_LAMP_SNUFF (60 SECONDS)
/// Без своей лампы Луч бьёт сам Лик на освещённой клетке: не дальше и слабее.
#define HERETIC_DUSK_SELF_BEAM_RANGE 3
#define HERETIC_DUSK_SELF_BEAM_DAMAGE 8
/// Набор звуков удара Пером: им же бьют перья Веера.
#define HERETIC_DUSK_HIT_SFX "heretic_dusk_hit"
