# Голос Поли

Сервис запускается рядом с DreamDaemon в том же сетевом пространстве. Он слушает только `127.0.0.1:17843`. После загрузки модели синтез работает локально на двух потоках CPU. Для запуска под Linux нужны Python 3.11–3.13 с `venv` и `curl`. Команды выполняются из корня проекта.

```sh
mkdir -p tmp
python3 -m venv tmp/polly-venv
tmp/polly-venv/bin/python -m pip install torch==2.9.1 --index-url https://download.pytorch.org/whl/cpu
tmp/polly-venv/bin/python -m pip install numpy==2.3.5 soundfile==0.13.1
curl -fL https://models.silero.ai/models/tts/ru/v5_cis_base_nostress.jit -o tmp/v5_cis_base_nostress.jit
tmp/polly-venv/bin/python tools/polly_tts/server.py tmp/v5_cis_base_nostress.jit
```

Сервис сверяет SHA-256 перед загрузкой модели. Для постоянного запуска можно разместить окружение и модель вне каталога сборки. В рабочем каталоге DreamDaemon нужен доступный для записи `tmp/`.

Проверка из второго терминала после прогрева обоих голосов

```sh
curl -f -D - -H 'Content-Type: application/json' --data '{"voice":"ru_igor","text":"Поли хочет крекер!"}' http://127.0.0.1:17843/polly -o tmp/polly-example.ogg
```

Успешный ответ содержит Ogg Vorbis и длительность в `X-Duration-Ms`. Игра выбирает `ru_igor` для самца и `ru_ekaterina` для самки. Переключатель «Голосовые барки» (`SOUND_BARK`) и громкость этой категории управляют озвучкой и резервным барком для каждого слушателя отдельно. Отдельный переключатель «Синтез речи (TTS)» (`SOUND_TTS`) в настройках звука полностью отключает слышимость TTS-озвучки (и резервного барка Поли) для игрока, не затрагивая обычные барки. Звук слышен локально, в том числе при управлении Поли игроком. По рации передаётся текст.

При сбое или таймауте TTS Поли издаёт один барк банджо на каждую реплику, начиная с первой неудачной. Через 30 секунд игра снова попробует озвучить следующую реплику. Серверный флаг `ENABLE_GLOBAL_BARKS` управляет только резервным барком.

Сервис хранит в памяти до 128 последних комбинаций голоса и текста. Он произносит русскую часть реплики, пропускает цифры и латиницу. Ударения для частых слов заданы в `STRESS`. Лимиты составляют 160 символов и 10 секунд звука. При работающем сервисе неподходящая фраза или реплика во время синтеза и воспроизведения остаётся только в чате.

Модель [Silero V5 CIS Base](https://github.com/snakers4/silero-models#v5-cis-base-models), алфавит и номера дикторов из [примера Silero Team](https://github.com/snakers4/silero-models/blob/master/v5_cis_base_jit.ipynb). При распространении модели приложите [лицензию MIT Silero Team](https://github.com/snakers4/silero-models/blob/master/LICENSE_CIS).
