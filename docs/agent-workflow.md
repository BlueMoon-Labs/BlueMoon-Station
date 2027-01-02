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

OpenCode объединяет инструкции без автоматического разрешения конфликтов. Для других утилит проверьте загрузку вложенных правил. Перед сборкой сверьтесь с `opencode.json` и активными разрешениями среды. Если вызов компилятора запрещён, это относится и к запуску через обёртки.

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
| Сохранения/whitelist | `tools/player_saves/README.md`, `tools/loadout_crypto/README.md`, `code/modules/client/player_save*`, `code/modules/client/preferences_savefile.dm` и модульные переопределения миграций |
| Внешний API/эксплуатация | `docs/external-topic-api.md`, `docs/server-recovery.md`, `tgstation-server/`, `tools/LinuxOneShot/README.md` |

## Известные расхождения

| Указание в старом источнике | Фактическое состояние и рабочее правило |
| --- | --- |
| `tgui/README.md` описывает Inferno | `tgui/package.json` содержит React 19, renderer использует `react-dom/client`. Доступны React hooks, включая `useMemo` и `useCallback` |
| Состояние TGUI описано как обычные hooks Inferno/React | `useBackend`/`useLocalState` в `backend.ts` работают через глобальный store; для нового локального состояния предпочтителен React `useState`. Запись в store при render по-прежнему опасна |
| `tgui/README.md`: собранный JS нужно хранить в Git | Bundles — результаты сборки. Проверять `.gitignore`/`git ls-files`; редактировать исходники и не добавлять игнорируемые bundles принудительно |
| Старое руководство DM-тестов предлагает включить define в `_compile_options.dm` | Для локального прогона готовой тестовой сборки используйте `dm-test-run --prebuilt`, нужный профиль и `--test-list`. Не сохраняйте локальные defines |
| Корневой README: `SQL/tgstation_schema_prefix.sql` | Файл называется `SQL/tgstation_schema_prefixed.sql` |
| `tools/ci/check_changelogs.sh` выглядит как обычная проверка | Он вызывает генерацию changelog и может менять файлы. После запуска нужен просмотр diff |

Правила локализации находятся в [AGENTS.md](../AGENTS.md) и применяются при ревью в `.coderabbit.yaml`. Новые и изменяемые тексты для игроков, включая `desc`, пишите по-русски. Сохраняйте исходный язык значений `name`, включая `set name`, если пользователь явно не попросил иное. Сохраняйте программные идентификаторы.

## Команды проверки

Все команды ниже, кроме явно отмеченных, выполняются **из корня репозитория**. Требуемые версии берите из `dependencies.sh`; на момент подготовки это BYOND 516.1694 (минимум компилятора 516.1688), Node 24.23.0, Python 3.14.10, SpacemanDMM suite-1.12 и rust-g 7.1.0. Yarn 4.18.1 поставляется в `tgui/.yarn/releases/`. На Linux Node-обёртка по умолчанию использует системный `node` без проверки версии; проверь её самостоятельно или задай `TG_BOOTSTRAP_NODE_LINUX=1` для закреплённого Linux x64 Node. Системный Python допустим для простого скрипта при совместимой версии и доступных зависимостях; для набора инструментов предусмотрен bootstrap.

| Цель | Windows PowerShell/CMD | Bash/Linux |
| --- | --- | --- |
| Справка build | `tools\build\build.bat --help` | `tools/build/build --help` |
| Статический анализ DM (DreamChecker в `PATH`) | `dreamchecker -e tgstation.dme` | `dreamchecker -e tgstation.dme` |
| [Сборка DM по общим правилам](../AGENTS.md#компиляция-и-тесты) (Runtime Station) | `tools\build\build.bat dm -DLOWMEMORYMODE` | `tools/build/build dm -DLOWMEMORYMODE` |
| Полная сборка по запросу, включая TGUI и шрифт | `tools\build\build.bat` | `tools/build/build` |
| Только TGUI и шрифт | `tools\build\build.bat tgui tg-font` | `tools/build/build tgui tg-font` |
| Frontend ESLint + tsc + Jest | `tools\build\build.bat --ci lint` | `tools/build/build --ci lint` |
| Выбранные тесты на готовой сборке | `tools\build\build.bat dm-test-run --prebuilt --unit-test-profile=hermetic --test-list=<file>` | `tools/build/build dm-test-run --prebuilt --unit-test-profile=hermetic --test-list=<file>` |
| Тесты станции на готовой сборке | `tools\build\build.bat dm-test-run --prebuilt --unit-test-profile=full-map --maps=metastation` | `tools/build/build dm-test-run --prebuilt --unit-test-profile=full-map --maps=metastation` |
| NanoMap | `tools\build\build.bat nanomaps` | `tools/build/build nanomaps` |
| Bootstrap Python | `tools\bootstrap\python.bat <args>` | `tools/bootstrap/python <args>` |

На Windows [штатные цели TGUI](../tools/build/README.md#временные-файлы-tgui-на-windows)
передают дочерним процессам отдельный `TEMP`/`TMP` в пользовательском `LocalLow`.
Это устраняет отказ удаления временного файла при разных уровнях целостности
системного Node и esbuild из checkout. Глобальное окружение и права файлов
не изменяются; прямой вызов Yarn из `tgui/` обёртку не использует.

### Проверка изменений DM

1. По ходу работы используйте DreamChecker для быстрой проверки. Он проверяет в том числе [аннотации SpacemanDMM](../code/__DEFINES/spaceman_dmm.dm), например `SHOULD_CALL_PARENT` и `SHOULD_NOT_SLEEP`.
2. После последней правки DM-кода или включений `tgstation.dme` запустите DreamChecker, если он ещё не проверял текущие исходники. По умолчанию ограничьтесь статическим анализом и другими проверками без компиляции игры. Если DreamChecker недоступен, выполните остальные доступные проверки и сообщите о пропуске. Исправив ошибки, повторите затронутые проверки.
3. По [общим правилам](../AGENTS.md#компиляция-и-тесты) компилируйте игру только по явному запросу пользователя на сборку или когда без компиляции невозможно выполнить нужную проверку или действие в работающей игре. Во втором случае сначала проверьте, подходит ли имеющаяся сборка.
4. При сборке DM по умолчанию используйте `-DLOWMEMORYMODE`. Этот флаг [выбирает Runtime Station](../code/_compile_options.dm). Если пользователь запросил другой профиль или полную сборку, сразу используйте запрошенный вариант. Оставьте `tgstation.dmb` и `tgstation.rsc` в корне проекта. Запускайте игровой сервер через `server` только по запросу пользователя.

[Цель `dm`](../tools/build/build.js) через Node.js [вызывает компилятор BYOND](../tools/build/lib/byond.js), когда нужна пересборка. При `Skipping 'dm' (up to date)` укажите, что сборщик использовал актуальные файлы. При успешной компиляции достаточно указать профиль, число ошибок и предупреждений. При сбое сохраните код возврата и изучите полный лог.

### Локальные тесты и другие проверки

Для локальных DM-тестов проверьте наличие и актуальность тестовой сборки нужного профиля. `--prebuilt` отключает пересборку, но не проверяет соответствие исходникам. Если подходящей сборки нет, укажите пропуск прогона и выполните доступные проверки. Подробности приведены в [правилах DM-тестов](../code/modules/unit_tests/AGENTS.md).

В тесты и CI не передавайте `-DLOWMEMORYMODE` вручную. Профиль `hermetic` включает его автоматически. В [CI](../.github/workflows/ci_suite.yml) используются `dm-test-build` и отдельные артефакты `tgstation.test.*`, в том числе для проверок `ALL_MAPS` и `ALL_TEMPLATES`. Не запускайте такие сборки ради самостоятельной локальной проверки.

Сборка и тесты могут скачивать зависимости, генерировать ресурсы и запускать BYOND. Для проверки документации достаточно проверки ссылок, команд по исходникам и `git diff --check`.

Простые независимые проверки:

```text
git diff --check
python tools/ci/check_dme_order.py tgstation.dme
python tools/ci/check_interaction_privacy.py
python -m tools.ci.check_native_prompts
python -m unittest tools.ci.test_native_prompts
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

В [CI](../.github/workflows/ci_suite.yml) закреплённая версия DreamChecker запускается из домашнего каталога. На чистом дереве для анализа могут потребоваться сгенерированные ресурсы. Если их не хватает, подготовьте их штатными целями без компиляции игры и повторите анализ.

## Достаточность проверки

SQL-схема 5.14 хранит `achievements.value` как `MEDIUMTEXT` для числовых
счётчиков и сериализованного прогресса рыбалки. При изменении запросов рекордов
сохраняйте числовую сортировку `CAST(value AS SIGNED)`; миграция находится в
`SQL/migrations/5.14-achievement-progress.sql`.

| Изменение | Что подтвердить |
| --- | --- |
| Инструкции/документация | Ссылки и пути существуют, примеры соответствуют скриптам, LF/UTF-8, нет лишних изменений; игровой мир не нужен |
| DM-поведение | Типы, переопределения, жизненный цикл, регистрация файла, связанные регрессионные тесты, [DreamChecker](#проверка-изменений-dm) |
| Подсистема/оптимизация | Дополнительно resume/yield, очистка участника, пустая очередь. Для заявления об ускорении нужны сопоставимые замеры в работающем мире |
| TGUI | ESLint для затронутых файлов, tsc, связанные тесты Jest и production-сборка клиента. Проверки DM нужны при изменении серверного кода. Визуальное и игровое поведение проверяется отдельно |
| Карта/ассеты | MapMerge/TGM, maplint или asset_lint, пути/состояния, JSON, актуальность NanoMap. Загрузку станции проверяйте по [правилам для карт](../_maps/AGENTS.md#проверки) |
| SQL | Обе начальные схемы в пустых временных БД и миграция копии старой БД; версии в DM/CI/installer |
| Инструмент/CI | Собственные тесты затронутого инструмента, переносимость, exit code; workflow и его доверительные границы |

Полный набор CI не требуется запускать для каждой текстовой правки. Доступность файла `.dmb` и успешный запуск старого сервера не доказывают корректность текущих исходников. Пропуск тестов из-за отсутствующего runtime, зависимости или разрешения следует сообщать отдельно от падения теста.

## Обновление инструкций

При изменении renderer, bootstrap, build targets, схемы SQL, тестовых профилей, путей генерации или правил локализации обновляйте ближайший `AGENTS.md` и эту таблицу источников/команд. Проверяйте адаптеры только на корректность подключения: основное содержание должно оставаться в общей иерархии. Не встраивайте в инструкции приватные серверные пути, токены и локальные результаты прогона как постоянные факты о проекте.
