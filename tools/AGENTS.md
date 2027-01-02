# Инструменты и сборка

Дополняет `/AGENTS.md`. Общая схема команд — `/docs/agent-workflow.md`. В каждом подинструменте сначала прочитай его README и существующие тесты: здесь несколько языков и независимых окружений.

## Точки входа

- `build/` — Juke/Node-сборка, обёртки Windows и Unix; версия runtime берётся из `/dependencies.sh`. Запускай цели из корня и следуй `build/README.md`.
- `bootstrap/` — обёртки Node/Python и зависимостей; Windows: `.bat` → PowerShell, Unix: shell-обёртка. На Linux без `TG_BOOTSTRAP_NODE_LINUX` используется системный `node` без сверки версии с `dependencies.sh`; для выбора закреплённого Linux x64 Node задай `TG_BOOTSTRAP_NODE_LINUX=1`, например `TG_BOOTSTRAP_NODE_LINUX=1 tools/build/build --help`. Первый запуск может скачать runtime и пакеты. При системном интерпретаторе проверяй версию и import paths.
- `ci/` — линтеры, аннотации, безопасность и отчёт о тестах; реальное использование — `.github/workflows/ci_suite.yml`.
- `mapmerge2/`, `maplint/`, `dmi/`, `asset_lint/`, `nanomaps/`, `jukebox_metadata/` — обработка и проверка игровых ресурсов. Команды Python вида `-m dmi.test` и `-m asset_lint` используют import path, настроенный bootstrap; при прямом Python нужно обеспечить доступность `tools/`.
- `loadout_crypto/` — runtime bridge Node crypto; `player_saves/` — проверки/конвертация копий сохранений. Их контракты описаны в собственных README.
- `WebhookProcessor/` — PHP/webhook; `LinuxOneShot/` — отдельный C#/.NET установщик и Docker/TGS-шаблоны; `minibot/`, `discordRoleScript/` и другие старые утилиты имеют собственные ограничения.

## Сборка и переносимость

- Запускай сборку DM только в случаях, указанных в [общих правилах](../AGENTS.md#компиляция-и-тесты). Штатная команда из корня — `tools/build/build dm -DLOWMEMORYMODE` (Windows — `tools\build\build.bat dm -DLOWMEMORYMODE`). Цель `dm` вызывает DreamMaker через Node.js, если нужна пересборка. Цель `server` дополнительно запускает DreamDaemon.
- При успехе достаточно краткой сводки с результатом цели, числом ошибок и предупреждений. Сохраняй код возврата команды и диагностику при фильтрации вывода. При сбое изучи полный лог.
- Не добавляй `-DLOWMEMORYMODE` к командам CI и юнит-тестов. Для локального прогона DM-тестов используй [готовую сборку с `--prebuilt`](../code/modules/unit_tests/AGENTS.md). Цели, которые создают `tgstation.test.*`, для самостоятельной проверки не запускай.
- Не обходи запрет компилятора через build target или audit-скрипт. `dm`, `dm-test*`, `server`, player-save audit и другие цели могут косвенно запускать BYOND.
- `lint` без `--ci` запускает ESLint с `--fix`. Для проверки используй `--ci lint`; `clean`/`dist-clean` удаляют результаты и не являются стандартным способом диагностики.
- На Windows цели TGUI используют отдельный временный каталог в пользовательском `LocalLow` через `tools/build/lib/build-temp.js`. Это позволяет низкоцелостному esbuild работать с файлами системного Node. Сохраняй изоляцию окружения дочернего процесса и очистку собственного каталога; не меняй глобальные `TEMP`/`TMP` или метки доступа проекта. Проверка — `node --test tools/ci/build_temp.test.mjs`.
- Уважай путь с пробелами/Unicode, регистр имён, Windows separators, exit codes и корректную передачу аргументов. Для запуска процесса предпочитай массив аргументов конкатенации shell-строки.
- Сохраняй проверку SHA-256, закрепление версии/коммита, атомарную установку и отказ при ошибке скачивания. Не добавляй молчаливое использование неподтверждённого исполняемого файла.
- При изменении кэширования проверь повторный запуск, потерю выхода, изменение входа, версию инструмента и сбой генерации. Чистую сборку проверяй в CI. Кэш не должен скрывать устаревший результат.
- Правки генератора должны сопровождаться обновлением отслеживаемых результатов, когда они действительно изменились; игнорируемые кэши и приватные пути не добавляй в Git.

## Чувствительные контракты

- `loadout_crypto`: AES-256-GCM, формат `enc1:`, аутентификация и серверный ключ; не меняй формат/ключ как побочное исправление. При ошибке доступ закрывается. Настоящие secret/request/response-файлы не используй как фикстуры и не печатай.
- `player_saves`: работай с копиями. Сохраняй неизвестные поля, поколения, recovery и совместимость; audit может компилировать отдельный мир. Не запускай над живыми production-сейвами в обычной проверке.
- `WebhookProcessor`: сохраняй проверку подписи, авторизацию и ограничения пути. Защита от повторной обработки доставок не реализована: повторный подписанный `pull_request` может снова отправить уведомления. Учитывай это ограничение при изменениях; тестируй на локальных синтетических payload.
- `LinuxOneShot`: не запускай установку/Compose против рабочего сервера ради проверки исходника. Сборка установщика и его security tests отделены от развёртывания.

## Выбор проверки

Бери существующий содержательный тест затронутого инструмента. Примеры из корня:

```text
node --test tools/loadout_crypto/crypto.test.cjs
node --test tools/nanomaps/ci.test.cjs
tools/bootstrap/python -m unittest tools.maplint.source.test_baseline
tools/bootstrap/python -m unittest tools.test_linux_build tools.midi2piano.test_settings tools.test_python_bootstrap
php tools/WebhookProcessor/test_security.php
python tools/WebhookProcessor/test_webhook.py
```

Для DMI/asset lint/mapmerge при настроенном bootstrap: `tools/bootstrap/python -m dmi.test`, `-m unittest asset_lint.tests`, `-m mapmerge2.dmm_test`. На Windows используй `tools\bootstrap\python.bat`.

Для C#-установщика CI выполняет `dotnet build tools/LinuxOneShot/SetupProgram/SetupProgram.csproj --configuration Release --warnaserror` и `python tools/LinuxOneShot/test_security.py`. Актуальную версию .NET проверь в CI и csproj.

Не добавляй тест, который только проверяет дословное наличие новой строки в документации. Для правок инструкций достаточно проверки структуры, ссылок и whitespace.
