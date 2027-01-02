# /tg/station build script

This build script is the recommended way to compile the game, including not only the DM code but also the JavaScript and any other dependencies.

- VSCode:
  a) Press `Ctrl+Shift+B` to build.
  b) Press `F5` to build and run with debugger attached.
- Windows: run `Build.bat` in the repository root or `tools/build/build.bat`.
  Both use the same launcher as the VS Code tasks.
- Linux:
  a) Run `tools/build/build` from the repository root.

If a previous build was run with `sudo`, `tools/loadout_crypto/node_path.txt`
may be owned by root and block later unprivileged builds. The build target
repairs ownership of that generated file with `sudo` when needed. Continue to
run builds without `sudo`.

The script will skip build steps whose inputs have not changed since the last run.

## Временные файлы TGUI на Windows

Цели `tgui`, `tgui-analyze` и `tgui-dev` запускают дочерние Yarn/Vite-процессы
с отдельным каталогом `LocalLow/MOLOT-BlueMoon-Station/tgui-*` в профиле
пользователя. Он нужен, когда `esbuild.exe` унаследовал низкий уровень целостности
Windows из checkout: такой процесс не может удалить временный файл, созданный
системным Node в обычном `Temp`. Обычных разрешений FullControl для этого
недостаточно. Права проекта и исполняемых файлов не изменяются.

Путь определяется через абсолютный `LOCALAPPDATA`; `TEMP` и `TMP` меняются
только у дочерних процессов TGUI. Каталог уникален для каждого запуска и
удаляется после завершения, включая отказ сборки и синхронный выход Juke при отмене. Если очистке мешает открытый
файл, сборщик сообщает оставшийся путь. На остальных платформах окружение
сохраняется. Прямой вызов Yarn из `tgui/` эту обёртку не использует; для обычной
локальной сборки запускайте `tools\build\build.bat -DLOWMEMORYMODE`.

## Unit tests

`dm-test` remains the compile-and-run entrypoint. Test compilation and execution
are also exposed separately so repeated focused runs can reuse the test DMB:

```
tools/build/build dm-test-build
tools/build/build dm-test-run
```

Use `--unit-test-profile=hermetic` for the LOWMEMORYMODE-compatible suite and
`--unit-test-profile=full-map` for tests explicitly marked as requiring the
production map. The default `all` profile runs every test on the production map.
For a faster world start, `hermetic` compiles CentCom without its empty event
z-levels (`CentCom_hermetic.dmm`, generated from `CentCom.dmm`) and builds the
batched spritesheets on first use instead of during SSassets init.
Compiled artifacts are separated by profile and define set, and are invalidated
when sources or the local BYOND compiler change.

`dm-test-run` can start several worlds side by side from one DMB:

- `--shards=N` splits the run into N worlds, balanced by the wall times of past
  runs in `data/unit_test_durations.json`.
- `--shard-group=J/M` makes this machine part J of M: its N worlds take their
  share of N*M shards, so several CI runners split one run.
- `--maps=a,b` starts one world per `_maps/<name>.json`, usually with
  `--unit-test-profile=full-map`.
- `--test-list=file` runs only the listed test types.
- `--prebuilt` runs the DMB that is already there instead of compiling it, and
  `--world-timeout=MINUTES` kills a hung world.
- `--retry-failed` retries one to ten failed tests in a fresh world only if the
  original process exited normally. All of those tests must pass together and
  the retry must produce `clean_run.lk` and exit normally. A timeout, signal or
  nonzero exit cannot be recovered by retrying individual tests.

`--warnings-as-errors` fails `dm` and `dm-test-build` on any DreamMaker warning,
as CI does. A build made without this option cannot satisfy a subsequent strict
check. Juke records successful strict checks under `data/` for each artifact.

The CI compile check `tools/build/build --ci dm-test-build -DCITESTING -DALL_MAPS --warnings-as-errors`
compiles two groups from `_maps/_basemap.dm`, each including CentCom. DreamMaker
516.1694 can crash while saving one DMB containing all 41 levels. Both groups
must finish successfully. Changes to map files or a missing output invalidate
the cached target. The group defines are internal to the builder. To run a
station use `--unit-test-profile=full-map --maps=metastation` instead.
Keep `ALL_TEMPLATES` in a separate compilation.

## Getting list of available targets

You can get a list of all targets that you can build by running the following command:

```
tools/build/build --help
```

## Dependencies

- On Windows, local builds use the first `node.exe` on `PATH` if it runs Node 26 or
  newer. This avoids a repeated BYOND data folder prompt observed when starting
  DreamMaker from the private Node 24 runtime. If this check fails, the launcher
  bootstraps the version pinned in `dependencies.sh`. Set `TG_BOOTSTRAP_NODE_WINDOWS=1`
  to force that version. TGS always uses the pinned version. A build failure never
  triggers a second build with a different Node.
- On Windows, the first build downloads the pinned `rust_g.dll`. The download comes from the
  official `tgstation/rust-g` release and is accepted only when its SHA-256 matches
  `RUST_G_DLL_SHA256` in `dependencies.sh`. Set `CBT_SKIP_RUST_G_DOWNLOAD=1` to skip it,
  for example when you use a custom build of rust-g.
- On Linux, install Node using your package manager or from <https://nodejs.org/en/download/>.
- On Linux , unless using tgs4 or later you will need to compile rust-g on the server and obtain a .so file, for instructions see https://github.com/tgstation/rust-g

## Why?

We used to include compiled versions of the tgui JavaScript code in the Git repository so that the project could be compiled using BYOND only. These pre-compiled files tended to have merge conflicts for no good reason. Using a build script lets us avoid this problem, while keeping builds convenient for people who are not modifying tgui.

This build script is based on [Juke Build](https://github.com/stylemistake/juke-build) - please follow the link and read the documentation for the project to understand how it works and how to contribute to this build script.
