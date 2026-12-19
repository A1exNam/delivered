# Сообщения владельца DELIVERED!

Порядок соответствует доступной ветке разговора. В блоках сохранена формулировка сообщений, включая регистр, орфографию и однострочные ответы. В первых двух блоках снято экранирование Markdown, отступы пробелами заменяют HTML-сущности, переносы строк переданы как текст. Служебные оболочки ответов и внутренний адрес вложения опущены. Вопросы о публикации приведены для ясности границ согласия. Это архив истории. Для следующей задачи сначала прочитать актуальные [AGENTS.md](../../../AGENTS.md) и сообщение владельца.

## 1. Первая инструкция для агентов

```text
GIT CHECKPOINT POLICY

1. Commit and push after every logically completed
   development milestone.

2. Never accumulate large amounts of uncommitted work.

3. Before major refactoring or risky changes,
   create and push a checkpoint commit.

4. Maintain a STATUS.md file in the repository.

5. After every milestone, update STATUS.md with:
   - Completed work.
   - Current implementation state.
   - Remaining tasks.
   - Known bugs.
   - Tests performed.
   - Latest commit hash.
   - Exact next development steps.

6. If a task must stop for any reason:
   - Save all safe and completed work.
   - Commit and push it.
   - Update STATUS.md.
   - Leave clear instructions for resuming.

7. Never sacrifice data integrity to rush
   toward task completion.

Может создашь какой-то agents.md и вставишь это туда?
```

## 2. Предпочтённая замена

```text
INTERRUPTION AND RECOVERY POLICY

1. Work must be organized into small, independently
   recoverable development milestones.

2. Commit and push after every completed logical
   component, rather than waiting for the entire
   feature or development phase to finish.

3. Never start a large new implementation if the
   previous milestone contains uncommitted changes.

4. Maintain a continuously updated STATUS.md.

5. Before beginning a lengthy implementation:
   - Identify expected milestones.
   - Define intermediate checkpoints.
   - Estimate which components can be completed
     and committed independently.

6. If interrupted:
   - Do not discard unfinished work.
   - Preserve all modified files.
   - Commit and push completed, tested components.
   - Update STATUS.md.
   - Clearly identify unfinished and untested work.

7. Never claim that unfinished functionality
   is complete or tested.

Лучше так, наверно
```

## 3. Заказ игры

Вложение `DELIVERED_Godot_4_8_Prompt (1).txt` сохранено [целиком](DELIVERED_Godot_4_8_Prompt.txt). Текст запроса рядом с вложением ниже.

```text
выполни
```

## 4. Возобновление

```text
продолжи с того же места, где остановился
```

## 5. Отправка проекта

```text
запуш теперь в гитхаб
```

## 6. Публичный main для исходников

Вопрос Codex

```text
Репозиторий A1exNam/delivered публичный. В AGENTS.md требуется push после каждого этапа, а ТЗ запрещает публикацию проекта. Можно отправлять исходники игры в этот публичный репозиторий? Сборку на площадку не загружаю.
```

Ответ владельца

```text
Да, отправляй исходники в публичный main после каждого этапа
```

## 7. Размер и самостоятельный запуск

```text
35 МБ это уже вот это надо грузить на CrazyGames если не считать интеграции? Там нет сжатия типо при сборке как в Юнити. Как запустить проект в godot и самому поиграть в движке
```

## 8. Короткий ответ

```text
напиши просто "привет"
```

## 9. Перенос проекта

```text
Я планирую перенести разработку проекта в Codex на другой аккаунт ChatGPT. Мне необходимо максимально полно сохранить весь накопленный контекст, чтобы продолжить разработку без потери информации.



Создай в репозитории папку docs/migration и сохрани в ней:

- CHAT_HISTORY.md — максимально подробную историю нашего взаимодействия, включая мои запросы, замечания и твои решения.
- REQUIREMENTS.md — все исходные и последующие требования к игре.
- PROJECT_STATE.md — текущее состояние проекта и реализованный функционал.
- ARCHITECTURE.md — архитектуру проекта и технические решения.
- DECISIONS.md — историю принятых решений с обоснованиями.
- ENVIRONMENT.md — конфигурацию окружения, инструменты и зависимости.
- KNOWN_ISSUES.md — известные ошибки и нерешённые проблемы.
- ROADMAP.md — оставшиеся задачи и дальнейший план разработки.
- HANDOVER.md — подробную инструкцию по восстановлению контекста для нового экземпляра Codex.

Отдельно сохрани все доступные исходные промпты, мои требования, ограничения и предпочтения, по возможности дословно. Закоммить и запуш.



Не ограничивайся поверхностным резюме. Приоритет — максимальная полнота информации.



Проверь, что все результаты нашей разработки сохранены в Git.



Не изменяй функциональный код игры и существующую документацию. Не сохраняй секреты и токены.



Отдельно укажи, какие данные из истории диалога тебе недоступны.
```

## 10. Уточнение во время переноса

Вопрос Codex

```text
В Git уже есть исходники и отчёты. Готовый Web ZIP (11,37 МБ) хранится отдельно, поскольку `.gitignore` исключает архивы, а прежнее разрешение на публичный `main` касалось исходников. Как сохранить эту сборку для переноса?
```

Ответ владельца

```text
Добавить и сам готовый Web ZIP в docs/migration публичной ветки main
```
