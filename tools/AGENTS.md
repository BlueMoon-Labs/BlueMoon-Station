# Инструменты и сборка

Дополняет `/AGENTS.md`. Общая схема команд — `/docs/agent-workflow.md`. В каждом подинструменте сначала прочитай его README и существующие тесты: здесь несколько языков и независимых окружений.

## Точки входа

- `build/` — Juke/Node-сборка, обёртки Windows и Unix; версия runtime берётся из `/dependencies.sh`. Запускай цели из корня и следуй `build/README.md`.
- `bootstrap/` — закреплённые Node/Python и зависимости; Windows: `.bat` → PowerShell, Unix: shell-обёртка. Первый запуск может скачать runtime и пакеты. Не заменяй bootstrap системным интерпретатором без проверки версии и import paths.
- `ci/` — линтеры, аннотации, безопасность и отчёт о тестах; реальное использование — `.github/workflows/ci_suite.yml`.
- `mapmerge2/`, `maplint/`, `dmi/`, `asset_lint/`, `nanomaps/`, `jukebox_metadata/` — обработка и проверка игровых ресурсов. Команды Python вида `-m dmi.test` и `-m asset_lint` используют import path, настроенный bootstrap; при прямом Python нужно обеспечить доступность `tools/`.
- `loadout_crypto/` — runtime bridge Node crypto; `player_saves/` — проверки/конвертация копий сохранений. Их контракты описаны в собственных README.
- `WebhookProcessor/` — PHP/webhook; `LinuxOneShot/` — отдельный C#/.NET установщик и Docker/TGS-шаблоны; `minibot/`, `discordRoleScript/` и другие старые утилиты имеют собственные ограничения.

## Сборка и переносимость

- Не обходи запрет компилятора через build target или audit-скрипт. `dm`, `dm-test*`, `server`, player-save audit и другие цели могут косвенно запускать BYOND.
- `lint` без `--ci` запускает ESLint с `--fix`. Для проверки используй `--ci lint`; `clean`/`dist-clean` удаляют результаты и не являются стандартным способом диагностики.
- Уважай путь с пробелами/Unicode, регистр имён, Windows separators, exit codes и корректную передачу аргументов. Для запуска процесса предпочитай массив аргументов конкатенации shell-строки.
- Сохраняй проверку SHA-256, закрепление версии/коммита, атомарную установку и отказ при ошибке скачивания. Не добавляй молчаливое использование неподтверждённого исполняемого файла.
- При изменении кэширования проверь чистую копию, повторный запуск, потерю выхода, изменение входа, версию инструмента и сбой генерации. Кэш не должен скрывать устаревший результат.
- Правки генератора должны сопровождаться обновлением отслеживаемых результатов, когда они действительно изменились; игнорируемые кэши и приватные пути не добавляй в Git.

## Чувствительные контракты

- `loadout_crypto`: AES-256-GCM, формат `enc1:`, аутентификация и серверный ключ; не меняй формат/ключ как побочное исправление. При ошибке доступ закрывается. Настоящие secret/request/response-файлы не используй как фикстуры и не печатай.
- `player_saves`: работай с копиями. Сохраняй неизвестные поля, поколения, recovery и совместимость; audit может компилировать отдельный мир. Не запускай над живыми production-сейвами в обычной проверке.
- `WebhookProcessor`: сохраняй проверку подписи, авторизацию, ограничения пути и защиту от повторов. Тестируй на локальных синтетических payload.
- `LinuxOneShot`: не запускай установку/Compose против рабочего сервера ради проверки исходника. Сборка установщика и его security tests отделены от развёртывания.

## Выбор проверки

Бери существующий содержательный тест затронутого инструмента. Примеры из корня:

```text
node --test tools/loadout_crypto/crypto.test.cjs
node --test tools/nanomaps/ci.test.cjs
python -m unittest tools.maplint.source.test_baseline
python -m unittest tools.test_linux_build tools.midi2piano.test_settings tools.test_python_bootstrap
php tools/WebhookProcessor/test_security.php
python tools/WebhookProcessor/test_webhook.py
```

Для DMI/asset lint/mapmerge при настроенном bootstrap: `tools/bootstrap/python -m dmi.test`, `-m unittest asset_lint.tests`, `-m mapmerge2.dmm_test`. На Windows используй `tools\bootstrap\python.bat`.

Для C#-установщика CI выполняет `dotnet build tools/LinuxOneShot/SetupProgram/SetupProgram.csproj --configuration Release --warnaserror` и `python tools/LinuxOneShot/test_security.py`. Актуальную версию .NET проверь в CI и csproj.

Не добавляй тест, который только проверяет дословное наличие новой строки в документации. Для правок инструкций достаточно проверки структуры, ссылок и whitespace.
