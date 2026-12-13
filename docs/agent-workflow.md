# Работа агентных утилит с BlueMoon Station

## Подключение

Главный источник проектных инструкций — [AGENTS.md](../AGENTS.md). Правила по областям вынесены в ближайшие `AGENTS.md`; их перечень находится в корневом файле. Не копируйте общие правила в каждый адаптер: это создаёт несовместимые версии.

| Утилита | Входной файл | Применение |
| --- | --- | --- |
| OpenCode | `AGENTS.md` | Корневой файл загружается автоматически, вложенные — при исследовании соответствующей области |
| Codex и другие клиенты с AGENTS.md | `AGENTS.md` | Корневые и вложенные правила по поддерживаемой клиентом иерархии |
| Claude Code | `CLAUDE.md` | Импортирует корневой файл; перед правкой агент читает профильные инструкции из его таблицы |
| Gemini CLI | `GEMINI.md` | Импортирует корневой файл; профильные правила читаются по таблице областей |
| GitHub Copilot | `.github/copilot-instructions.md` | Подключает общий источник и требует чтения инструкций затронутой области |
| Cursor | `.cursor/rules/project.mdc` | Постоянное правило направляет к корневому и вложенным файлам |

OpenCode поддерживает этот способ без изменения `opencode.json`. Не загружайте все вложенные файлы через `instructions: ["**/AGENTS.md"]`: правила несвязанных областей попадут в каждый запрос. Не меняйте разрешения, провайдера, модель, MCP и CLI-настройки ради подключения документации. Текущий `opencode.json` сохранён.

OpenCode объединяет инструкции; они не являются системой автоматического разрешения конфликтов. Для утилит с иным поведением imports/вложенных файлов сначала убедитесь, что они прочитаны. Адаптеры не расширяют разрешения инструмента. В текущей конфигурации есть запреты вызова компилятора; вызов через обёртку не отменяет запрет.

Актуальное описание OpenCode V2: [Instructions](https://opencode.ai/docs/rules/). При изменении только вложенных правил в уже работающем сеансе учитывайте механизм обновления клиента: ранее загруженный вложенный файл OpenCode может требовать нового сеанса для применения новой редакции.

## Основание инструкций и границы анализа

При подготовке 12 декабря 2026 года выполнена инвентаризация всех **22 335 отслеживаемых путей**. Структурный проход прочитал **11 275 текстовых файлов**, около 208 МБ и 10,8 млн строк, включая все **8 375 `.dm`** и **927 `.dmm`**. Отдельно классифицированы 11 039 путей медиа/бинарных форматов, 8 прочих бинарных файлов и 13 поставляемых файлов инструментов `tgui/.yarn/`.

Семантически изучены точки входа, включения, конфигурации сборки, CI, основные API жизненного цикла/таймеров/SQL/TGUI, документация подсистем и инструменты ресурсов/сохранений/шифрования. Бинарные ассеты учитывались по назначению и месту использования, без попытки представить их как исходный текст. Это основание рабочих инструкций, а не утверждение о ручном ревью каждой строки или проверке каждой игровой механики. Неотслеживаемые приватные данные и результаты локальной сборки не входят в исходное дерево анализа. Числа описывают снимок до добавления самих агентных файлов.

## Источники, которые стоит открыть по задаче

| Задача | Источники |
| --- | --- |
| Сборка и версии | `dependencies.sh`, `tools/build/README.md`, `tools/build/build.js`, `code/__byond_version_compat.dm` |
| Команды CI и матрицы | `.github/workflows/ci_suite.yml`, `.github/guides/CI.md` |
| Включения DM | `tgstation.dme`, `tools/ci/check_dme_order.py`, `tools/ci/check_filedirs.sh` |
| GC и владение | `code/datums/datum.dm`, `code/__DEFINES/qdel.dm`, `code/__HELPERS/qdel.dm`, `code/controllers/subsystem/garbage.dm`, `.github/guides/HARDDELETES.md` |
| Планировщик и таймеры | `code/controllers/subsystem.dm`, `code/controllers/subsystem/timer.dm`, `code/__DEFINES/subsystems.dm`, `code/controllers/subsystem/machines.dm` |
| TGUI | `tgui/package.json`, `tgui/packages/tgui/renderer.js`, `tgui/packages/tgui/backend.ts`, `tgui/packages/tgui/routes.js`, `tgui/vite.base.config.cjs` |
| DM-тесты | `code/modules/unit_tests/_unit_tests.dm`, `code/modules/unit_tests/unit_test.dm`, `tools/build/README.md` |
| Карты и NanoMap | `tools/mapmerge2/README.md`, `tools/maplint/README.md`, `tools/nanomaps/README.md`, `_maps/_basemap.dm` |
| Модульные карты/секторы | `modular_splurt/code/modules/mapping/modular_map_loader/README.md`, `modular_bluemoon/code/modules/mapping/space_sectors/README.md`, `strings/modular_maps/` |
| Ассеты | `tools/asset_lint/__main__.py`, `tools/asset_lint/allowlist.txt`, `tools/dmi/`, `.gitattributes`, `goon/README.md` |
| SQL | `SQL/database_changelog.txt`, `SQL/tgstation_schema.sql`, `SQL/tgstation_schema_prefixed.sql`, `code/controllers/subsystem/dbcore.dm` |
| Сохранения/whitelist | `tools/player_saves/README.md`, `tools/loadout_crypto/README.md`, `code/modules/client/player_save*` |
| Внешний API/эксплуатация | `docs/external-topic-api.md`, `docs/server-recovery.md`, `tgstation-server/`, `tools/LinuxOneShot/README.md` |

## Известные расхождения

| Указание в старом источнике | Фактическое состояние и рабочее правило |
| --- | --- |
| `.coderabbit.yaml` и `tgui/README.md`: Inferno, запрет `useMemo`/`useCallback` | `package.json` содержит React 19, renderer использует `react-dom/client`, JSX компилируется для React. Использовать текущий React API; не переносить Inferno обратно |
| Состояние TGUI описано как обычные hooks Inferno/React | `useBackend`/`useLocalState` в `backend.ts` работают через глобальный store; для нового локального состояния предпочтителен React `useState`. Запись в store при render по-прежнему опасна |
| `.coderabbit.yaml`: `QDEL_IN` выбирает WEAKREF после пяти минут | Макрос сравнивает с `GC_FILTER_QUEUE`, сейчас это две минуты. Пользоваться константой и проверять её при задаче |
| `.coderabbit.yaml`: `QDEL_LIST_ASSOC` как общая очистка списка | Реализация удаляет и ключи, и значения; при владении только значениями нужен `QDEL_LIST_ASSOC_VAL`. Проверять модель владения |
| Список возможных GC hints ограничен несколькими значениями | В `qdel.dm` есть дополнительные hints и изменённые очереди; для обычного `Destroy()` возвращать родителя, специальные hints выбирать по реализации |
| `.coderabbit.yaml` объединяет `?.` и `?:` как null-safe возможности | Они не равны запрещённому `object:member`, но их точная DM-семантика не должна подменяться значением похожего оператора JS/C# |
| `.coderabbit.yaml`: `world.Profile()` может вернуть строку `"over"` | `"over"` — заголовок столбца плоского списка профиля proc. Вызов возвращает данные профиля или `null`; для числового сравнения сначала извлечь значение строки либо декодировать JSON и выбрать поле записи |
| `tgui/README.md`: собранный JS нужно хранить в Git | Bundles — результаты сборки. Проверять `.gitignore`/`git ls-files`; редактировать исходники и не добавлять игнорируемые bundles принудительно |
| Старое руководство DM-тестов: включить define в `_compile_options.dm` | Использовать текущие `dm-test-build`/`dm-test-run`, profiles и `--test-list`, не сохранять локальные defines |
| Корневой README: `SQL/tgstation_schema_prefix.sql` | Файл называется `SQL/tgstation_schema_prefixed.sql` |
| `tools/ci/check_changelogs.sh` выглядит как обычная проверка | Он вызывает генерацию changelog и может менять файлы. После запуска нужен просмотр diff |

Эти расхождения зафиксированы в инструкциях; сами `.coderabbit.yaml` и существующие README не изменялись. Правила русского текста, допустимых английских `name`/`desc` и взрослого контента сохранены. Не копируйте устаревшее техническое утверждение только потому, что оно находится в файле review-настроек.

## Команды проверки

Все команды ниже, кроме явно отмеченных, выполняются **из корня репозитория**. Требуемые версии берите из `dependencies.sh`; на момент подготовки это BYOND 516.1689 (минимум компилятора 516.1688), Node 24.23.0, Python 3.14.10, SpacemanDMM suite-1.12 и rust-g 7.1.0. Yarn 4.18.1 поставляется в `tgui/.yarn/releases/`. На Linux Node-обёртка по умолчанию использует системный `node` без проверки версии; проверь её самостоятельно или задай `TG_BOOTSTRAP_NODE_LINUX=1` для закреплённого Linux x64 Node. Системный Python допустим для простого скрипта при совместимой версии и доступных зависимостях; для набора инструментов предусмотрен bootstrap.

| Цель | Windows PowerShell/CMD | Bash/Linux |
| --- | --- | --- |
| Справка build | `tools\build\build.bat --help` | `tools/build/build --help` |
| Полная штатная сборка | `tools\build\build.bat` | `tools/build/build` |
| Только TGUI и шрифт | `tools\build\build.bat tgui tg-font` | `tools/build/build tgui tg-font` |
| Frontend ESLint + tsc + Jest | `tools\build\build.bat --ci lint` | `tools/build/build --ci lint` |
| DM test build | `tools\build\build.bat dm-test-build --unit-test-profile=hermetic --warnings-as-errors` | `tools/build/build dm-test-build --unit-test-profile=hermetic --warnings-as-errors` |
| Выбранные тесты | `tools\build\build.bat dm-test-run --unit-test-profile=hermetic --test-list=<file>` | `tools/build/build dm-test-run --unit-test-profile=hermetic --test-list=<file>` |
| Тесты станции | `tools\build\build.bat dm-test-run --unit-test-profile=full-map --maps=metastation` | `tools/build/build dm-test-run --unit-test-profile=full-map --maps=metastation` |
| Сборка всех карт | `tools\build\build.bat --ci dm-test-build -DCITESTING -DALL_MAPS --warnings-as-errors` | `tools/build/build --ci dm-test-build -DCITESTING -DALL_MAPS --warnings-as-errors` |
| Сборка всех шаблонов | Предыдущая команда с `-DALL_TEMPLATES` | Предыдущая команда с `-DALL_TEMPLATES` |
| NanoMap | `tools\build\build.bat nanomaps` | `tools/build/build nanomaps` |
| Bootstrap Python | `tools\bootstrap\python.bat <args>` | `tools/bootstrap/python <args>` |

Справка не компилирует игру, но сборка/test run может запустить компилятор, скачивание зависимостей, генерацию ресурсов и DreamDaemon. Не используйте эту таблицу как разрешение обходить активные запреты. Для проверки документации достаточно read-only команд, ссылок и `git diff --check`.

Простые независимые проверки:

```text
git diff --check
python tools/ci/check_dme_order.py tgstation.dme
python tools/ci/check_interaction_privacy.py
python tools/json_verifier.py <changed.json>
python -m tools.maplint.source --baseline tools/maplint/baseline.json <changed.dmm>
node --test tools/loadout_crypto/crypto.test.cjs
node --test tools/nanomaps/ci.test.cjs
```

Полный `asset_lint` и тесты Python-инструментов используют bootstrap:

```text
tools/bootstrap/python -m asset_lint
tools/bootstrap/python -m unittest asset_lint.tests
tools/bootstrap/python -m dmi.test
tools/bootstrap/python -m mapmerge2.dmm_test
tools/bootstrap/python -m unittest tools.maplint.source.test_baseline
```

На Windows используйте `.bat`-вариант. `--why <path>` помогает найти пользователя ассета; `--states` — эвристика, а не доказательство отсутствия динамического использования. Скрипты Bash `check_grep.sh`, `check_filedirs.sh` и `check_changelogs.sh` требуют Bash и соответствующих Unix-инструментов; PowerShell не является их интерпретатором.

Для DreamChecker CI устанавливает закреплённый инструмент и выполняет `dreamchecker -e tgstation.dme` (в CI бинарник находится в домашнем каталоге). Перед прямой DM-компиляцией/DreamChecker на чистом дереве могут потребоваться сгенерированные ресурсы; штатная сборка знает зависимости. Если разрешения не позволяют подготовку/компиляцию, укажите ограничение вместо изменения проекта ради обхода.

## Достаточность проверки

SQL-схема 5.14 хранит `achievements.value` как `MEDIUMTEXT` для числовых
счётчиков и сериализованного прогресса рыбалки. При изменении запросов рекордов
сохраняйте числовую сортировку `CAST(value AS SIGNED)`; миграция находится в
`SQL/migrations/5.14-achievement-progress.sql`.

| Изменение | Что подтвердить |
| --- | --- |
| Инструкции/документация | Ссылки и пути существуют, примеры соответствуют скриптам, LF/UTF-8, нет лишних изменений; игровой мир не нужен |
| DM-поведение | Типы/override/жизненный цикл, регистрация файла, связанные регрессионные тесты; compile/DreamChecker при доступности |
| Подсистема/оптимизация | Дополнительно resume/yield, очистка участника, пустая очередь, запуск мира; для заявления об ускорении — сопоставимые замеры |
| TGUI | Затронутый ESLint, tsc, связанные Jest, production build; визуальное/игровое поведение проверяется отдельно |
| Карта/ассеты | MapMerge/TGM, maplint или asset_lint, пути/состояния; JSON и загрузка станции, если затронута; актуальность NanoMap |
| SQL | Обе начальные схемы в пустых временных БД и миграция копии старой БД; версии в DM/CI/installer |
| Инструмент/CI | Собственные тесты затронутого инструмента, переносимость, exit code; workflow и его доверительные границы |

Полный набор CI не требуется запускать для каждой текстовой правки. Доступность файла `.dmb` и успешный запуск старого сервера не доказывают корректность текущих исходников. Пропуск тестов из-за отсутствующего runtime, зависимости или разрешения следует сообщать отдельно от падения теста.

## Обновление инструкций

При изменении renderer, bootstrap, build targets, схемы SQL, тестовых профилей, путей генерации или правил локализации обновляйте ближайший `AGENTS.md` и эту таблицу источников/команд. Проверяйте адаптеры только на корректность подключения: основное содержание должно оставаться в общей иерархии. Не встраивайте в инструкции приватные серверные пути, токены и локальные результаты прогона как постоянные факты о проекте.
