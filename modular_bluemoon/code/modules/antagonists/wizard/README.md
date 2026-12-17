# Final Master Spark

Порт спеллкарты из [ASSCENES/DarkParadise, коммит 7213335a726a667914cf175d150e4d3ef21feab1](https://github.com/ASSCENES/DarkParadise/commit/7213335a726a667914cf175d150e4d3ef21feab1), автор ASSCENES, соавтор Claude Opus 5.5. Код распространяется по AGPL-3.0 согласно лицензии исходного проекта.

Оригинальные ассеты перенесены без изменений:

- `icons/obj/master_spark_spellcard.dmi` → `modular_bluemoon/icons/obj/master_spark_spellcard.dmi`;
- `sound/weapons/touhou-8-master-spark.mp3` → `modular_bluemoon/sound/weapons/touhou-8-master-spark.mp3`;
- `sound/weapons/touhou-spellcard-warning-sfx.mp3` → `modular_bluemoon/sound/weapons/touhou-spellcard-warning-sfx.mp3`.

Для этих ассетов README исходного проекта указывает [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) как лицензию некодовых ресурсов. Отдельные авторы ассетов в исходном коммите не указаны.

В BlueMoon карта продаётся в книге мага за 3 очка, один раз на книгу. Адаптированы турфы, статусы, огонь и размеры иконок. Потеря карты, перемещение или удаление заклинателя и удаление луча освобождают обездвиживание; прерывание не сбрасывает откат. Пламя использует местные синие состояния `icons/effects/turf_fire.dmi`. Попадания луча и активации записываются в журналы.
