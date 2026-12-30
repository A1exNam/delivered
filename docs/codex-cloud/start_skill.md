# Godot 4.8 stable · Web / CrazyGames

Каждая облачная задача уже изолирована. Работай с существующей копией /workspace/delivered. Не предлагай и не создавай Git worktree без явной просьбы пользователя. Проверь git status --short --branch, AGENTS.md и инструкции проекта. Не перезаписывай существующие файлы и правки.

## Восстановление работы

Сначала выполни `git fetch origin main` и прочитай из `origin/main` актуальные `AGENTS.md`, `PROMPTS.md` и начало `STATUS.md`. Для продолжения найди исходный запрос и его уточнения, проверь последний выполненный шаг по коммитам. Запиши новое сообщение в журнал и отправь его на GitHub до начала работы по правилам `AGENTS.md`. После каждого шага и по завершении задачи обновляй оба журнала в `main`.

## Инструменты
В начале работы в терминале:
```bash
cd /workspace/delivered
export PATH="/workspace/.godot-4.8/bin:$PATH"
godot --headless --version
cat /workspace/.godot-4.8/data/godot/export_templates/4.8.stable/version.txt
python3 tools/chromium_runner.py --install-only
export CHROMIUM="$(python3 tools/browser.py)"
```
Ожидаются 4.8.stable.official.6b1d9928d и 4.8.stable. Используй godot или godot4 из пользовательского PATH. Системный /usr/local/bin/godot имеет другую версию. Обёртка задаёт каталоги XDG только для Godot. Установка сохранена в /workspace/.godot-4.8. Постоянные службы не нужны. Для установки с нуля используй скрипт установки среды. Нужны HTTPS к github.com и release-assets.githubusercontent.com.

## Проверка проекта
Найди каталог с project.godot и перейди в него. Если проект ещё не создан, не запускай экспорт и не добавляй файлы игры без задачи на разработку. Запускай тесты проекта по его документации. Примеры для доверенного проекта из его корневого каталога:
```bash
godot --headless --path "$PWD" --import
godot --headless --path "$PWD" --check-only --script res://main.gd
godot --headless --path "$PWD" --quit-after 60
```
Укажи реальный путь к проверяемому GDScript. Последняя команда требует главной сцены. Проверь коды возврата и сообщения ERROR и SCRIPT ERROR. Проверяй содержимое сцены и ожидаемое поведение отдельно.

## Экспорт и упаковка
Проверь export_presets.cfg и используй фактическое имя профиля Web. Пример профиля вне репозитория в /workspace/.godot-4.8/Web.example.cfg. Для Web используй Compatibility (gl_compatibility), однопоточный режим variant/thread_support=false без зависимости от COOP/COEP, если проект не требует иного. Для vram_texture_compression/for_mobile=true нужен rendering/textures/vram_compression/import_etc2_astc=true до импорта. Не заменяй конфигурацию проекта примером.
```bash
set -e
out=$(mktemp -d /workspace/scratch/godot-web.XXXXXXXX)
mkdir -p "$out/debug" "$out/release"
godot --headless --path "$PWD" --export-debug Web "$out/debug/index.html"
godot --headless --path "$PWD" --export-release Web "$out/release/index.html"
for mode in debug release; do
  for ext in html wasm js pck; do test -s "$out/$mode/index.$ext"; done
done
(cd "$out/release" && zip -q -r "$out/crazygames.zip" .)
unzip -tq "$out/crazygames.zip"
echo "$out"
```
Убедись, что index.html в корне ZIP и все ресурсы включены. Для локальной проверки в отдельном терминале укажи фактический каталог сборки и свободный порт:
```bash
python3 -m http.server 8060 --bind 127.0.0.1 --directory "$out/release"
```
Проверь HTTP 200 для index.html, index.js, index.pck и index.wasm и тип application/wasm для WASM. Открывай через HTTP, не через file://. В Python Playwright используй путь из `CHROMIUM`, который можно получить командой `python3 tools/browser.py`, и аргументы `--use-angle=swiftshader` и `--disable-dev-shm-usage` для локальной проверки WebGL 2 без GPU. В ограниченном контейнере добавь `CHROMIUM_NO_SANDBOX=1`. Проверь запуск, консоль, отрисовку, ввод мышью и касанием, адаптацию к размеру iframe. Останови свой тестовый сервер по завершении. Не считай локальную проверку прохождением проверки CrazyGames.
