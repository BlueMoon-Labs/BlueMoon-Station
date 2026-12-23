# Ремастер снаряжения генокрада

Собственные пиксельные рисунки BlueMoon Station, декабрь 2026 года, подготовлены
в OpenCode. Визуальные ориентиры — предоставленные пользователем изображения
брони из Prototype: чёрные заострённые пластины и багровая мышечная ткань между
ними. Текстуры, модели и игровые спрайты Prototype не извлекались и не включались.

Лицензия изображений — [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/),
как у остальных изображений проекта согласно `README.md`. Подложки закрытых частей
тела используют альфа-маски `icons/mob/human_parts_greyscale.dmi` из BlueMoon Station;
остальные формы и грани заданы заново в исходнике рисунков.

## Исходник и воспроизведение

`tools/dmi/remaster_changeling.py` содержит палитру, контуры, привязки к рукам,
видовые варианты и анимацию. Требуется Pillow. Из корня репозитория:

```text
python -m tools.dmi.remaster_changeling --preview <каталог-превью>
python -m tools.dmi.remaster_changeling --write
```

Первая команда создаёт PNG с направлениями, контактный лист фаз, проверку на двух
фонах при масштабе 1:1 и анимированный GIF, не меняя DMI.
Вторая заменяет только перечисленные в исходнике состояния существующих DMI;
перед повторной генерацией следует проверить локальные изменения этих состояний.

Кадр — 32×32; на теле и в руках — четыре направления, у предметов — одно.
Анимация — 12 кадров по 2,5 децисекунды, бесконечный трёхсекундный цикл.
Тёмная обводка сохранена внутри рисунка между пластинами, но убрана по внешнему
силуэту. В сочленениях и зазорах проложены насыщенные багрово-красные волокна.
Пластины и силуэт неподвижны; малоконтрастная волна проходит сверху вниз только
по плоти в зазорах. У сегментов щупальца период волны согласован с высотой тайла.
Обновление не требует серверных таймеров, обработки объектов или свечения.

Боковые ракурсы закрыты перекрывающимися щитками плеч, рёбер, предплечий,
таза и голеней; плоть видна только в сочленениях. У антропоморфных персонажей
используется отдельный сегментированный хитиновый хвост с гребнями и острым
наконечником. Спереди корень скрыт за телом; сбоку оставлен видимый тазовый
шарнир ниже кисти, а со спины — стык с крестцовыми пластинами.
На востоке хвост направлен влево за спину,
на западе — вправо.

Хвосты `lingarmor` и `lingspacesuit` подключены существующими `tail_state`
костюмов через `code/modules/clothing/suits/_suits.dm`. Сохраняются штатная
настройка персонажа `hardsuit_with_tail` и ограничения для эффектов тела;
новый рисунок не включает хвост насильно у персонажей без этой настройки.
Превью `changeling-tail.png` и `changeling-tail.gif` показывают отдельный
хвост и его совмещение с обычной, дигитиградной и космической бронёй.

## Заменённые состояния

| DMI | Состояния |
| --- | --- |
| `icons/mob/clothing/suit.dmi` | `lingarmor`, `lingspacesuit`, `lingspacesuit_t` |
| `icons/mob/clothing/suit_digi.dmi` | `lingarmor`, `lingspacesuit` |
| `icons/mob/clothing/head.dmi`, `head_muzzled.dmi`, `head_vox.dmi` | `lingarmorhelmet`, `lingspacehelmet`, `ling_hivehead` |
| `icons/obj/clothing/suits.dmi` | `lingarmor`, `lingspacesuit`, `lingspacesuit_t` |
| `icons/obj/clothing/hats.dmi` | `lingarmorhelmet`, `lingspacehelmet`, `ling_hivehead` |
| `icons/obj/clothing/gloves.dmi`, `icons/mob/clothing/hands.dmi` | `ling_gauntlets`, `ling_claws` |
| `icons/obj/items_and_weapons.dmi` | `arm_blade`, `ling_shield`, `tentacle` |
| `icons/mob/inhands/antag/changeling_lefthand.dmi`, `changeling_righthand.dmi` | `arm_blade`, `ling_shield`, `tentacle`, `lingarmor`, `lingspacesuit`, `lingarmorhelmet`, `lingspacehelmet`, `ling_hivehead`, `ling_gauntlets`, `ling_claws` |
| `icons/effects/beam.dmi` | `ling_tentacle` |
| `icons/obj/projectiles.dmi` | `ling_tentacle_end` |
| `modular_bluemoon/icons/obj/items_and_weapons.dmi` | `arm_tentacle` |
| `modular_bluemoon/icons/mob/inhands/weapons/arm_tentacle_lefthand.dmi`, `arm_tentacle_righthand.dmi` | `arm_tentacle` |
| `modular_bluemoon/icons/mob/clothing/tails_digi.dmi` | `lingarmor`, `lingspacesuit` |

Остальные состояния этих файлов не относятся к ремастеру и сохраняются.
