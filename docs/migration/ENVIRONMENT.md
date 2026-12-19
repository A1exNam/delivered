# Окружение и воспроизведение

Точка сравнения — чистый клон `e2646a7`, проверенный при переносе. Все команды, кроме клонирования, выполняются из каталога с project.godot. Примеры терминала рассчитаны на Bash в Linux. На компьютере с Windows для игры в редакторе достаточно графического варианта ниже.

## Что требуется для разных задач

| Задача | Зависимости |
|---|---|
| Открыть готовую игру | [Готовый ZIP](DELIVERED-web.zip), распаковка, локальный HTTP-сервер, браузер с WebGL 2 и WebAssembly |
| Играть в редакторе | Godot 4.8 stable Standard и исходники. Проект на GDScript. Дополнительные плагины, C# и .NET не используются |
| Семь наборов и отдельный бросок | Тот же исполняемый файл Godot с возможностью создавать дочерние процессы. Сначала импортировать проект |
| Проверка окон и сравнение JSONL | Python 3 со стандартной библиотекой. Не включать оптимизацию `-O`, она выключает assert в windows.py |
| Проверка арта и управляемая сборка | Python, Pillow, Godot 4.8 stable и совпадающие экспортные шаблоны для Web |
| Браузерные инструменты | Python, Pillow, Playwright, установленный исполняемый Chromium. Часть инструментов также запускает Godot |
| История и контрольные суммы | Git с полной историей. Bash, sha256sum, gzip и cmp для примеров. Git LFS и подмодули не требуются |

## Какие версии использовались

| Компонент | Наблюдавшаяся версия или конфигурация |
|---|---|
| ОС | Debian GNU/Linux 13 trixie, Linux x86_64. Лимит CPU 200000/100000, то есть 2 CPU, память 8 589 934 592 байта (8 ГиБ) |
| Godot | `4.8.stable.official.6b1d9928d`. Файл Godot_v4.8-stable_linux.x86_64, SHA-256 `282e94c68452b889e85f8ce42bc08ddc3bab8fce0633c567ddd4856c02e1942a` |
| Шаблон | Набор 4.8.stable, `web_nothreads_release.zip`, SHA-256 `db4f4b1b66353f7e33e0f190dc2e608e50970a1995e8ad9628e8d2852e57105a` |
| Git, Python | Git 2.56.1, Python 3.12.14 |
| Пакеты Python | Pillow 13.0.0, Playwright 1.62.0. Это версии проверенной среды. Минимальные совместимые версии не исследованы |
| Браузер | Chromium 156.0.8078.79, headless WebGL 2 через SwiftShader. Скрипты по умолчанию ожидают /usr/bin/chromium |
| Дополнительно | Node.js v24.22.3 использовался только для отдельной оценки gzip и Brotli. В сборке игры не нужен |

Хеши установленных файлов даны для сравнения именно с этой Linux-средой. Для другого дистрибутива или платформы проверить происхождение загрузки у поставщика. Установки движка, шаблонов, Python, браузера и их кэши не являются частью Git. В старом окружении оболочка запуска задавала отдельные XDG_DATA_HOME, XDG_CONFIG_HOME и XDG_CACHE_HOME. На новой машине допустимы обычные пользовательские каталоги. Важно, чтобы Godot, запущенный из терминала, видел те же шаблоны, что и редактор.

## Самостоятельная игра в редакторе

1. Получить проект из [GitHub](https://github.com/A1exNam/delivered) командой clone или через Code → Download ZIP. При загрузке ZIP распаковать полностью в доступную для записи папку. Корень проекта определять по project.godot. Архив docs/migration/DELIVERED-web.zip уже экспортирован.
2. Установить [Godot 4.8 stable](https://godotengine.org/download/archive/4.8-stable/) Standard под свою ОС. На обычной Windows x86_64 выбрать стандартный 64-битный редактор. Через Project Manager → Import выбрать project.godot из корня и открыть. Дождаться первичного импорта картинок, шрифта, звуков и классов.
3. Нажать F5 для всего проекта. Основная сцена `res://main/Main.tscn` уже прописана. F6 запускает текущую открытую сцену. Для игры через F6 открыть Main.tscn. F8 останавливает запуск. На 01 нажать Space, отпустить и нажать ещё раз через примерно 2,5 с. Другие варианты ввода — мышь и касание.
4. Для исследования геометрии отдельно открыть `tests/Geometry.tscn`. При F6 доступна траектория модели. Тестовые сцены не выбираются как главная сцена при подготовке выпуска.
5. Для нового экспорта поставить официальные экспортные шаблоны той же версии через менеджер шаблонов редактора. В Linux типичный путь `${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/4.8.stable/`. Точный путь зависит от способа установки.

При прежних проверках импорт и оба варианта запуска выполнялись из CLI. Нажатия клавиш в графическом редакторе на компьютере владельца не проверялись.

## Подготовка командной строки

```bash
git clone --branch main https://github.com/A1exNam/delivered.git delivered
cd delivered
git status --short --branch
git rev-parse HEAD
git ls-remote origin refs/heads/main
godot --version
python3 --version
```

Для разработки удобен изолированный Python вне репозитория. При отсутствии пакетов и наличии доступа к их источнику можно воссоздать использованный набор.

```bash
python3 -m venv ../delivered-venv
source ../delivered-venv/bin/activate
python3 -m pip install Pillow==13.0.0 playwright==1.62.0
python3 -c 'from PIL import Image, ImageStat; from playwright.sync_api import sync_playwright'
export CHROMIUM="$(command -v chromium)"
"$CHROMIUM" --version
```

Если системный браузер называется иначе, задать CHROMIUM как абсолютный путь к исполняемому файлу Chromium. Альтернативно установить Chromium для текущей версии Playwright и указать его путь явно. В `tools/build.py` поддержан GODOT с путём к исполняемому файлу. В `tools/capture.py` запуск идёт по имени `godot`, поэтому проще сразу добавить нужный редактор в PATH. Не хранить данные аутентификации в переменных команд, записываемых в репозиторий.

## Локальные проверки без изменения эталонов

```bash
python3 tools/build.py
python3 tools/graphics.py --check
godot --headless --path . --import
godot --headless --path . --quit-after 3
godot --headless --path . res://main/Main.tscn --quit-after 3
godot --headless --path . --script res://tests/run_all.gd
godot --headless --path . --script res://tests/level_sweep.gd -- --level=01 --tick=150
git status --short
```

Без аргументов build.py проверяет соответствие принятой модели, таблиц и подсказок. Ожидается Validated 60 sets of hints. Для полного набора ожидается PASS 7 suites. Для 01 на 150 — 1 perfect, failures=0. В run_all каждый набор выполняется отдельным процессом. Отсутствие ожидаемого маркера, ERROR или WARNING тоже означает сбой.

Для полного перебора использовать новый внешний каталог. Результат с отсутствием тормоза имеет n=−1. Проверять обычным Python с включёнными утверждениями.

```bash
runs="$(mktemp -d)"
godot --headless --path . --script res://tests/level_sweep.gd -- --all --out="$runs/forward.jsonl"
godot --headless --path . --script res://tests/level_sweep.gd -- --all --reverse --out="$runs/reverse.jsonl"
python3 tools/windows.py "$runs/forward.jsonl" "$runs/reverse.jsonl"
gzip -dc reports/sweep/forward.jsonl.gz | cmp - "$runs/forward.jsonl"
gzip -dc reports/sweep/reverse.jsonl.gz | cmp - "$runs/reverse.jsonl"
```

При неизменной версии на том же движке оба cmp при успехе молчат. В другом окружении при отличиях сначала сверить конкретные строки, структуру результата, версию движка и отпечаток входов. Ожидаются 12 000 строк в каждом файле и PASS 12000 + 12000, including NO_BRAKE. Оба потока уже есть в Git. Проверить их без повторного запуска движка можно так.

```bash
saved="$(mktemp -d)"
gzip -dc reports/sweep/forward.jsonl.gz > "$saved/forward.jsonl"
gzip -dc reports/sweep/reverse.jsonl.gz > "$saved/reverse.jsonl"
python3 tools/windows.py "$saved/forward.jsonl" "$saved/reverse.jsonl"
```

## Сборка Web и локальная раздача

```bash
release="$(mktemp -d)"
python3 tools/build.py "$release"
cat "$release/sizes.json"
python3 -m http.server 8060 --bind 127.0.0.1 --directory "$release/web"
```

Перейти на http://127.0.0.1:8060/ и остановить сервер по Ctrl+C. Если нужен только уже проверенный ZIP, следовать [ARTIFACTS.md](ARTIFACTS.md). Прямой запуск с диска через file:// может нарушать загрузку WebAssembly.

Сборщику нужен пустой внешний каталог. Он запускает проверку графики, импорт, короткий старт, Main, семь наборов, контрольный 01 и экспорт. Отдельные логи, каталог web, файл DELIVERED-web.zip и sizes.json остаются рядом во внешнем каталоге. Он проверяет наличие четырёх основных ресурсов, непустые имена index.*, отсутствие путей разработчика в экспорте и PCK, границы 50 000 000 байт и 1 500 файлов, содержимое и CRC ZIP. Целевые 48 и 20 млн оценивать дополнительно.

[project.godot](../../project.godot) задаёт GL Compatibility, viewport 1280×720, canvas_items и keep, HiDPI выключен, 60 физических тактов, обе эмуляции ввода выключены, импорт ETC2/ASTC включён, запись логов приложения отключена. [Пресет Web](../../export_presets.cfg) включает текстуры desktop и mobile, canvas_resize_policy=2 и фокус при старте. Потоки, расширения и PWA отключены. Оболочка `res://tools/web.html` читается экспортёром. Из игровых ресурсов исключены tests, reports, tools, docs и Markdown. Файл [docs/.gdignore](../.gdignore) исключает документацию из импорта. Для проекта в подпапке iframe сохранять относительные адреса и MIME application/wasm.

## Повторение прежних испытаний Chromium

После сборки сохранить переменную release в том же терминале и остановить интерактивный HTTP-сервер. Утилиты первых трёх проверок сами создают локальные серверы. Для route_test нужен свободный порт 8060. Эти команды не перезаписывают прежние доказательства в reports.

```bash
checks="$(mktemp -d)"
python3 tools/web_test.py "$release/web" "$checks/iframe"
python3 tools/route_test.py "$release/web" "$checks/routes"
python3 tools/interaction_test.py "$release/web" "$checks/interaction"
python3 tools/capture.py "$checks/frames"
python3 tools/capture.py "$checks/replacement" --replace
```

Сверить browser.json, routes.json, interaction.json и снимки вручную. Для трёх проходов проверить финальную надпись Wedding Run 5/5 отдельно для каждого ввода. capture.py создаёт копию с Capture.tscn и меняет пресет только в ней. Каталоги snap-* остаются рядом с результатами. Во время проверок замены не редактировать исходный арт.

Для длительного теста снова запустить http.server на 127.0.0.1:8060 с каталогом собранной игры в другом терминале. Там подставить полный путь, полученный в первом через `echo "$release/web"`. В первом терминале выполнить

```bash
python3 -u tools/soak.py "$checks/long-session" > "$checks/soak.jsonl"
```

После прогона остановить сервер. Сохранить хеш проверенного архива, версии браузера, GPU и условия нагрузки. Программный SwiftShader не даёт результатов целевого аппаратного GPU.

## Действия, меняющие исходные файлы

| Инструмент | Последствия |
|---|---|
| `python3 tools/catalog.py` | Пересоздаёт .tres, Book и LEVELS.csv из данных и логики каталога |
| `python3 tools/graphics.py` | Создаёт недостающие PNG, обновляет каталог и манифест. Для проверки использовать --check. --restore проверяет исходный хеш и защищает пользовательскую подмену |
| `python3 tools/sound.py` | Синтезирует WAV и меняет каталог. Заранее сохранить авторские замены |
| `python3 tools/windows.py --accept ...` | Заменяет два CSV отчётов, regression_cases.json и content/hints.gd. Сначала осмотреть обе серии, треки и изменение окон в отдельной копии |

При обычном восстановлении ни один из этих четырёх режимов записи не нужен. Если импорт не находит классы, убедиться в версии Godot и повторить --import в чистой копии. При предупреждении о пропорциях PNG проверить холст и точки опоры. При несовпадении подсказок проверить ветку, состояние файлов и принятый отпечаток. Не принимать новые значения только ради зелёной сборки.
