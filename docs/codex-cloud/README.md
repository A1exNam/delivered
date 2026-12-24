# Настройка Codex Cloud для DELIVERED!

Выберите репозиторий `A1exNam/delivered`, ветку `main` и каталог `/workspace/delivered`. Для установки нужны Linux x86_64, Bash, Git, curl, unzip, sha512sum, zip, Python 3 с Playwright, Chromium и доступ по HTTPS к `github.com` и `release-assets.githubusercontent.com`.

## Поля среды

Откройте каждый файл на GitHub в режиме **Raw** и скопируйте всё его содержимое в соответствующее поле. Для Start skill сохраните разметку Markdown вместе с блоками команд.

| Поле в Codex Cloud | Файл | Когда использовать |
| --- | --- | --- |
| Install script (`install_script`) | [install_script.sh](install_script.sh) | Один раз при подготовке среды с нуля. |
| Start skill (`start_skill`) | [start_skill.md](start_skill.md) | Инструкции для будущих задач. |

Выполните Install script при подготовке среды. Он устанавливает Godot и полный комплект шаблонов экспорта в `/workspace/.godot-4.8`, сверяет SHA-512 и проверяет Web-архивы. Системный Godot остаётся без изменений. Не добавляйте установщик в автозапуск.

После успешной установки обе команды `godot` и `godot4` из `/workspace/.godot-4.8/bin` должны показать версию `4.8.stable.official.6b1d9928d`. Версия шаблонов — `4.8.stable`. Сохраните настройки и опубликуйте среду в Codex Cloud для новых задач.

## Примеры из Start skill для этого проекта

- Для `--check-only` укажите `res://main/main.gd` вместо условного пути `res://main.gd`.
- Для основной кампании используйте профиль `Web`. Перед примером с `mktemp` создайте родительский каталог командой `mkdir -p /workspace/scratch`, если он отсутствует.
- Команды проверки и сборки проекта приведены в [разделе «Проверка и Web-экспорт»](../../README.md#проверка-и-web-экспорт).
