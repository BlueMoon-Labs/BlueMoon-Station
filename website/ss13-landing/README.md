# Сайт-визитка Bluemoon

Исходники [ss-13.ru](https://ss-13.ru/) находятся в `website/ss13-landing/`. Сайт работает независимо от сборки игры. `index.html` содержит текст и ссылки, `assets/styles.v2.css` отвечает за оформление и параллакс, `assets/controls.v2.js` управляет анимацией и музыкой. Если браузер блокирует автозапуск, музыка включается при первом клике или касании.

## Публикация

Команды выполняются из корня репозитория. Нужен Python 3.9+ без дополнительных пакетов. Скрипт публикует `index.html`, подключённые из HTML и CSS файлы и лицензию Manrope. Укажите каталог, который веб-сервер раздаёт как корень сайта. Для записи в него нужны соответствующие права.

### Linux

```sh
python3 website/ss13-landing/deploy.py --check
python3 website/ss13-landing/deploy.py --target /var/www/ss13-landing
```

### Windows (PowerShell)

```powershell
python website/ss13-landing/deploy.py --check
python website/ss13-landing/deploy.py --target "C:\inetpub\wwwroot\ss13-landing"
```

Для локального просмотра запустите `python -m http.server 8080 --bind 127.0.0.1 --directory "C:\inetpub\wwwroot\ss13-landing"` и откройте [localhost:8080](http://127.0.0.1:8080/). На Linux замените `python` на `python3` и укажите свой каталог.

### С Windows или Linux на Linux по SSH

На клиенте нужен OpenSSH, на сервере — `python3`, `tar` и `mktemp`. Используйте учётную запись с правами на запись в каталог сайта. Пример с псевдонимом из `~/.ssh/config` работает и с адресом вида `user@host`.

```sh
python3 website/ss13-landing/deploy.py --ssh bluemoon-web --target /var/www/ss13-landing
```

В PowerShell можно явно указать порт и ключ. Подставьте свои данные.

```powershell
python website/ss13-landing/deploy.py --ssh user@example.org -p 22 -i "$HOME\.ssh\id_ed25519" --target /var/www/ss13-landing
```

`--check` проверяет локальные ссылки и регистр имён без подключения к серверу. Скрипт пропускает одинаковые файлы и заменяет `index.html` последним, когда все ресурсы на месте. Старые файлы остаются доступны для открытых страниц. Для отката можно повторить публикацию из предыдущей версии исходников.

Nginx кеширует `assets/` на год. Если содержимое уже опубликованного файла изменилось, скрипт остановится до замены страницы. Дайте файлу новое имя, например `controls.v3.js`, и обновите ссылку в HTML. При замене картинки в CSS обновите также имя CSS и ссылку на него в HTML.

## Настройка веб-сервера

Скрипт работает с файлами сайта. Веб-сервер и TLS настраиваются отдельно. Для действующего `ss-13.ru` используются следующие пути.

| В репозитории | На сервере |
| --- | --- |
| `nginx-ss13.ru.conf` | `/etc/nginx/sites-enabled/moon-landing.conf` |
| `security-headers.conf` | `/etc/nginx/snippets/ss13-landing-security.conf` |
| Результат публикации | `/var/www/ss13-landing/` |

Конфигурация рассчитана на сертификат Certbot в `/etc/letsencrypt/live/ss-13.ru/`. Для другого домена измените `server_name`, пути к сертификату, `canonical` и `og:url`. После изменения конфигурации проверьте её командой `nginx -t` и перезагрузите конфигурацию Nginx. Для обычного обновления страницы достаточно запустить `deploy.py`.

## Лицензии и происхождение

- `assets/luna.v1.webp` — Луна, снимок NASA/JPL/USGS, производный файл с изменённой цветокоррекцией.
- `assets/manrope-*.woff2` — Manrope, SIL Open Font License 1.1; текст лицензии находится в `assets/OFL-Manrope.txt`.
- `assets/space-bg.webp`, `assets/stars-bg.webp`, `assets/specs-bg.webp` — слои [Space Station 13 Parallax – Space](https://steamcommunity.com/sharedfiles/filedetails/?id=2747763740) от NanoTrasen на основе спрайтов `/tg/station`.
- `assets/clown.wmv.ogg` — предоставленный для визитки файл `Clown.wmv.ogg` (Ogg Opus), переименован без перекодирования.
