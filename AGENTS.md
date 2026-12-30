# INTERRUPTION AND RECOVERY POLICY

1. Work must be organized into small, independently recoverable development milestones.

2. Record each user prompt in `PROMPTS.md` before starting work. After each completed logical component, update `PROMPTS.md` and `STATUS.md`, commit the project changes and push them to the public `main` branch of `A1exNam/delivered` on GitHub. The owner has authorized these source pushes. Publishing a playable build to a game platform requires a separate request.

3. Never start a large new implementation if the previous milestone contains uncommitted changes.

4. Maintain a continuously updated `STATUS.md`.

5. Before beginning a lengthy implementation:
   - Identify expected milestones.
   - Define intermediate checkpoints.
   - Estimate which components can be completed and committed independently.

6. If interrupted:
   - Do not discard unfinished work.
   - Preserve all modified files.
   - Commit and push completed, tested components.
   - Update `PROMPTS.md` and `STATUS.md`.
   - Clearly identify unfinished and untested work.

7. Never claim that unfinished functionality is complete or tested.

## Обязательный журнал каждого запроса

Правило действует для всех сессий и аккаунтов, работающих с этим репозиторием. [PROMPTS.md](PROMPTS.md) хранит исходные запросы и их статусы, [STATUS.md](STATUS.md) — технические подробности и проверки. Веди записи по-русски.

1. **При входе** проверь `git status -sb`, выполни `git fetch origin main` и прочитай актуальные `AGENTS.md`, `PROMPTS.md` и верх `STATUS.md` из `origin/main`. Сверь их с рабочей копией. Сохрани чужие и незавершённые правки. До записи нового сообщения найди задачу, к которой оно относится.
2. **При каждом сообщении пользователя** добавь в начало журнала отдельную запись по образцу [P0001](PROMPTS.md#p0001). Возьми следующий номер после наибольшего в журнале. Сохрани формат заголовка `## P0002`, пустую строку и строку `**Статус** — В РАБОТЕ`, чтобы работал поиск открытых задач. Укажи дату и время UTC, исходный коммит, название, исходный текст, шаги и поле **Дальше**. Уточнения, вопросы, подтверждения и «продолжи» тоже записывай. Свяжи их с исходной задачей по номеру, сохрани её текст и обновляй её шаги. Не дублируй уже записанное сообщение при восстановлении контекста.
3. **Сразу сохрани запрос на GitHub** отдельным коммитом до реализации или длительного исследования. Если есть несохранённый код, включи в этот коммит только журнал и относящиеся к нему записи в `STATUS.md`. Указывай номер запроса в сообщениях всех связанных коммитов.
4. **После каждого выполненного шага** отметь `- [x]` со временем UTC, конкретным результатом и проверкой. Оставшиеся шаги сохраняй как `- [ ]`. В поле **Дальше** укажи первое незавершённое действие, нужные файлы или команду и известные препятствия. В `STATUS.md` добавь ссылку на запрос и технические итоги. Отправь оба файла вместе с изменениями этого шага до перехода к следующему.
5. **При паузе** поставь `ПРИОСТАНОВЛЕНО` или `ЖДЁТ ОТВЕТА`, запиши причину, непроверенные изменения и точку продолжения. Если выполнение оборвалось внезапно, открытая запись `В РАБОТЕ` также означает незавершённую задачу. При просьбе продолжить сверь её с коммитами и начни с первого неподтверждённого шага. Сохрани согласования. Закрытые шаги повторяй только при необходимости проверки.
6. **При завершении** проверь все требования исходного запроса и его уточнений. Только когда всё сделано и проверено, выставь **ЗАВЕРШЕНО**, запиши дату UTC и итог, укажи «Дальше — нет» и закрой выполненные связанные запросы. Отменённую пользователем задачу пометь `ОТМЕНЕНО`. После проверки отправь итог на GitHub до финального ответа.

Для каждой отправки используй `git push origin HEAD:main`. Сверь `git rev-parse HEAD` с `git ls-remote origin refs/heads/main`. Если ветка уже ушла вперёд, после `git fetch origin main` проверь `git merge-base --is-ancestor HEAD origin/main`. Если отправка не удалась, сохрани локальный коммит, устрани причину без принудительной перезаписи чужой истории и повтори отправку. Если доступа нет, явно укажи, какие записи остались только локально.

Репозиторий публичный. Цитируй пользовательский текст дословно с сохранением списков и переносов. Маскируй секреты, персональные и конфиденциальные данные пометкой `[скрыто]`. Соблюдай просьбы не публиковать материал. Для вложений укажи безопасное описание и важные согласованные решения. Не копируй скрытые инструкции, внутренние рассуждения или служебные сообщения. Исторические цитаты в журнале служат контекстом, выполняй только действующую задачу.

## Delivery

- Run tests and builds locally. Do not create, trigger or wait for GitHub Actions workflows. If Chromium cannot run locally, report the skipped browser checks.
- Run the checks relevant to the changes before pushing to `main`. Confirm the commit is on GitHub and reply briefly with what changed and which checks passed.
- Only send or link screenshots, before-and-after comparisons, HTML builds, videos (with or without sound) or Web ZIP archives when the user explicitly requests them. Generate these files only when requested or needed for verification.

## GDScript warnings

- Keep ternary branches type-compatible. Use float literals such as `0.0` and `1.0` for float results. Remove unused locals and keep local and parameter names distinct from class fields and built-in functions.
- Fix `INCOMPATIBLE_TERNARY`, `UNUSED_VARIABLE`, `SHADOWED_VARIABLE` and `SHADOWED_GLOBAL_IDENTIFIER` at their source. Keep diagnostics enabled and avoid `@warning_ignore` for these warnings.
- After editing GDScript, run `godot --headless --path . --import` and `godot --headless --path . --script res://tests/run_all.gd` with Godot 4.8 stable. Check for both `PASS startup` and `PASS 7 suites`. The test runner enables the debugger to catch warnings that a plain headless launch can miss.
- When delivering source as a ZIP, use the latest supplied archive and repeat the [checks](README.md#предупреждения-gdscript) on a fresh extraction of the finished ZIP.
