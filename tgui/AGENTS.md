# TGUI: клиентские интерфейсы

Дополняет `/AGENTS.md`. Перед изменением серверного контракта прочитай `/code/AGENTS.md` и реализацию соответствующего `ui_*` в DM.

## Фактический стек

В этой ревизии используются **React 19**, React DOM, TypeScript/JavaScript, Sass, Vite 7 и Jest 30. Доказательства: `package.json`, `packages/tgui/renderer.js`, `vite.base.config.cjs`, `babel.config.js`. Упоминания Inferno в `.coderabbit.yaml` и `README.md` устарели. Не устанавливай Inferno и не откатывай React в рамках обычной задачи.

- Новые функциональные компоненты могут использовать React hooks, включая `useState`, `useEffect`, `useMemo`, `useCallback`. Мемоизация нужна при конкретной причине, а не по шаблону.
- `useBackend`, `useLocalState` и `useSharedState` из `backend.ts` — совместимые функции поверх глобального store, со своими контрактами; не приравнивай их к React hooks.
- Для обычного локального состояния нового функционального компонента предпочитай `useState`. `useLocalState` нужен для общего ключа нескольких компонентов, сохранения при remount или доступа из legacy-кода.
- Не вызывай setter, `act()` и другие побочные эффекты из render body. Setter `useLocalState` делает dispatch и перерисовывает дерево приложения; это может зациклить интерфейс. Начальное/производное отображение вычисляй без записи, реакцию на действие помещай в event handler, синхронизацию при необходимости — в корректный effect.

## Структура и стиль

- `packages/tgui/interfaces/` — игровые окна; `components/` — общие блоки; `layouts/` — оболочки; `styles/` — стили; `backend.ts` — обмен с DM; `routes.js` — обнаружение интерфейсов.
- `packages/tgui-panel/` — чат и правая панель; `packages/common/` — общие функции; `packages/tgui-dev-server/` — dev-сервер; `packages/tgfont/` — исходники/генератор иконочного шрифта.
- Два пробела, UTF-8, LF. Соблюдай `.editorconfig`, `.prettierrc.yml`, `.eslintrc.yml` и порядок импортов. В этом дереве используются и `.js` с JSX, и `.tsx`; не переименовывай соседние файлы массово.
- Используй имеющиеся `Button`, `Section`, `Stack`, `LabeledList`, `NoticeBox`, layouts и прочие компоненты. До изобретения свойства компонента проверь его объявление и существующие вызовы.
- Стили интерфейса добавляй по текущему способу импорта; избегай глобального селектора, меняющего все окна. Новую тему зарегистрируй в соответствующем entrypoint.
- Видимые игроку сообщения, labels, tooltips и описания — по-русски с исключениями из корневых правил. Идентификаторы интерфейсов/action/data и `icon_state` не переводятся.

## Данные и транспорт

- Название экспорта интерфейса должно совпадать с именем, переданным DM. Прочитай `routes.js`, прежде чем добавлять ручной registry: интерфейсы обнаруживаются через Vite.
- Меняя shape `data` или `act(action, payload)`, обнови обе стороны и типы. Нормализуй только данные, которые действительно могут отсутствовать; не скрывай нарушение контракта бесконечными fallback.
- `act()` передаёт запрос серверному `ui_act`; все проверки прав, диапазонов и состояния выполняются в DM. Не передавай длинные ID как JS Number: после JSON → DM точность уже потеряна.
- Сохраняй sequence/dedup и подтверждение oversized payload. Чанкование должно учитывать URL-кодирование, кириллицу и Unicode. Проверяй регрессии в `backend.test.ts` при изменении транспорта.
- Не включай секреты и закрытые данные в UI state. `useSharedState` может передавать состояние другим наблюдателям окна.
- Целевая среда — BYOND 516 WebView2, ES2020, Edge 109+. Используй существующий мост `Byond`/BYOND из проекта; не выдумывай browser API по имени из документации другой версии.
- Сборка намеренно создаёт единые IIFE bundles со встроенными ресурсами. Не включай code splitting или динамическую загрузку чанков, не проверив ограничения BYOND.

## Зависимости и команды

Версия Node закреплена в `/dependencies.sh`, Yarn — в `package.json` и `.yarnrc.yml` (сейчас `4.18.1`). Используй поставляемый Yarn, не `npm install` и не другой lockfile. `.yarn/releases`, SDK, кэш и `public/*.bundle.*` не редактируются вручную.

Из корня репозитория:

```text
tools/build/build --ci lint
tools/build/build tgui tg-font
```

На Windows замени executable на `tools\build\build.bat`. Цель `--ci lint` запускает ESLint, TypeScript и Jest; **без `--ci` ESLint-цель использует `--fix` и меняет исходники**. Не запускай исправления всего дерева для проверки одной задачи.

Точечные команды из каталога `tgui/`:

```text
node .yarn/releases/yarn-4.18.1.cjs install --immutable
node .yarn/releases/yarn-4.18.1.cjs exec eslint packages/tgui/interfaces/<file>.tsx
node .yarn/releases/yarn-4.18.1.cjs run tgui:tsc
node .yarn/releases/yarn-4.18.1.cjs exec jest --runInBand --watch=false --runTestsByPath packages/tgui/<file>.test.ts
node .yarn/releases/yarn-4.18.1.cjs run tgui:build
```

Подставляй существующий путь теста. Для проверки форматирования используй check-режим, а не массовый `--write`. При проблеме ESLint сначала проверь, как его запускает текущий build/CI; не мигрируй конфигурацию попутно.

## Подтверждение изменений

- Для TS/JS: затронутый ESLint, `tsc`, существующие связанные Jest-тесты; для интерфейса/стилей также production build. При обновлении зависимостей — тесты, оба bundles, `tgfont` и аудит зависимостей по CI.
- Тесты размещаются рядом: `*.test.*`, `*.spec.*`, либо `__tests__/`. Каркас — `jest.config.js`, `scripts/jest/`, `docs/writing-tests.md`.
- JSX-тесты запускаются в jsdom; `import.meta.glob` под Jest заменяется Babel-плагином. Успешный Jest не подтверждает обнаружение интерфейса в production: для этого нужна Vite-сборка.
- Для визуальной/игровой проверки открой окно, проверь действия, пустые/предельные данные, прокрутку и изменение размера. Не утверждай, что проверил UI в игре, если выполнялись только Jest/build.
- Dev-сервер: `bin/tgui --dev` или `bin\tgui.bat --dev` из этого каталога. Настройка `TGUI_DEV_SERVER_IP` относится к локальному серверу; не сохраняй её в production-шаблоне.
