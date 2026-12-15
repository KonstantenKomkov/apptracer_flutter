# Итерация разработки v1 — apptracer_flutter

## Бэклог (по убыванию значимости)

**15 декабря 2026 года. Осталось задач — 5.** Следующий свободный номер — **53**.

**Один общий выпуск после завершения всех задач №38–52.** По отдельным задачам
версии пакетов не повышаем, релизные теги не создаём и пакеты не публикуем.
После завершения всего списка проводим общую проверку, выбираем версии с учётом
совместимости API и выпускаем изменённые пакеты в [порядке зависимостей](../publishing.md#order).

### Исправления и новые возможности

| № | Задача | Приоритет | Оценка | Что проверить при приёмке |
|---|---|---|---|---|
| 48 | Добавить измерения производительности в CI | P2 | M | Сохранять воспроизводимые измерения времени запуска, потребления памяти и обработки больших стеков для сравнения с базовым результатом. |

### Технический долг в том же выпуске

| № | Задача | Что проверить при приёмке |
|---|---|---|
| 49 | Разрешить явный сброс nullable-полей в `TracerOptions.copyWith()` | Различать сохранение, замену и очистку значений. Сохранить поведение существующих вызовов. |
| 50 | Актуализировать описание политики ошибок фильтров | В Dartdoc и руководствах RU/EN описать действующие `sendOriginal` и `drop`, убрать устаревшие ссылки на будущее решение для API 2.0. |
| 51 | Обновить проверки внешних приложений Windows и Linux | По умолчанию проверять опубликованный фасад 2.0.0 и desktop 2.0.0 без overrides. Сверить команды в документации и версии в lock-файлах. |
| 52 | Автоматизировать проверку обратной совместимости публичного API | Сравнивать API с последним опубликованным выпуском и проверять в CI примеры совместимого и несовместимого изменения до общей публикации. |

## Итоги предыдущего этапа

К 15 декабря 2026 года завершены задачи №1–37 и отдельный план Android.

[Архив результатов](development_completed_v1.md) ·
[Матрица платформ](../platform-matrix.md) ·
[Версии и проверка публикации](../publishing.md#release-verification-2026-12-15) ·
[История планирования и критерии приёмки](https://github.com/KonstantenKomkov/apptracer_flutter/blob/694944fc5fa815100bc7ae86b4ef6ca52ef6aad0/docs/tasks/development_v1.md)

## Завершённые задачи

- [№47. Упростить символизацию](development_completed_v1.md#task-47).

- [№46. Предоставить публичное управление очередью](development_completed_v1.md#task-46).

- [№45. Расширить диагностику доставки](development_completed_v1.md#task-45).

- [№44. Добавить самопроверку конфигурации Tracer](development_completed_v1.md#task-44).

- [№43. Автоматически записывать историю навигации Flutter](development_completed_v1.md#task-43).

- [№42. Добавить готовые фильтры конфиденциальных данных](development_completed_v1.md#task-42).

- [№41. Перехватывать ошибки фоновых Dart-изолятов](development_completed_v1.md#task-41).

- [№40. Ограничить частоту повторяющихся ошибок](development_completed_v1.md#task-40).

- [№39. Соблюдать лимит размера лога стека](development_completed_v1.md#task-39).

- [№38. Защитить обработчики от исключений в `toString()`](development_completed_v1.md#task-38).

<a id="task-11"></a>

- [№11. Сквозная приёмка Windows, macOS, Ubuntu и Авроры](development_completed_v1.md#task-11).
  [Расширенная проверка macOS](../macos-lifecycle-acceptance.md#task-11).

<a id="task-12"></a>

- [№12. Документация, выпуск 2.0.0 и проверка опубликованных пакетов](development_completed_v1.md#task-12).

### Платформы и жизненный цикл

<a id="task-1"></a>

- [№1. Версии, конфигурация проектов и ограничения SDK](development_completed_v1.md#task-1).

<a id="task-2"></a>

- [№2. Общий адаптер официального Sentry SDK](development_completed_v1.md#task-2).
- [№3. Windows](development_completed_v1.md#task-3) и [№4. macOS](development_completed_v1.md#task-4).

<a id="task-5"></a>

- [№5. Символизация Windows, macOS и Ubuntu/Linux](development_completed_v1.md#task-5).

<a id="task-6"></a>

- [№6. Нативный плагин Авроры](development_completed_v1.md#task-6) и
  [№7. Публичный Dart API](development_completed_v1.md#task-7).

<a id="task-8"></a>

- [№8. Управление сбором и отзыв согласия](development_completed_v1.md#task-8).

<a id="task-9"></a>

- [№9. Символизация установленного RPM](development_completed_v1.md#task-9).

<a id="task-10"></a>

- [№10. Примеры и проверки](development_completed_v1.md#task-10).

<a id="task-13"></a>

- [№13. Ubuntu/Linux](development_completed_v1.md#task-13).
- [Android №13–22. Tracer SDK 1.6.1](development_android_1.6.1.md).
  [Android №13](development_completed_v1.md#task-android-13) и №13 для Ubuntu имеют разные записи в архиве.

<a id="task-23"></a>

- [№23. Повторный сбор после logout/login и полнота API SDK](development_completed_v1.md#task-23).

### Надёжность и сопровождение

- [№24. Изоляция контекста Android-событий](development_completed_v1.md#task-24).
- [№25. Надёжность Web/HTTP-доставки](development_completed_v1.md#task-25).
- [№26. Матрица версий Flutter и немутирующие проверки CI](development_completed_v1.md#task-26).
- [№27. Типизированный канал Android/iOS](development_completed_v1.md#task-27).
- [№28. Единые локальные проверки и сводный coverage](development_completed_v1.md#task-28).
- [№29. Управляемые обновления desktop Sentry SDK](development_completed_v1.md#task-29).
- [№30. Навигация и актуальность документации](development_completed_v1.md#task-30).
- [№31. Закрепление GitHub Actions по SHA](development_completed_v1.md#task-31).
- [№32. Обработка ошибок фильтров](development_completed_v1.md#task-32).
- [№33. Миграция desktop на Sentry 10.x](development_completed_v1.md#task-33).
- [№34. Диагностика доставки](development_completed_v1.md#task-34).
- [№35. Проверка параметров во время выполнения](development_completed_v1.md#task-35).
- [№36. Согласованность документации](development_completed_v1.md#task-36).
- [№37. Покрытие критических сценариев](development_completed_v1.md#task-37).

## Правила итерации

1. Windows, macOS и Ubuntu отправляют данные в **Tracer** через официальный Sentry SDK
   и DSN из Tracer. На Авроре для нативных падений используется Tracer Native SDK,
   для Dart-ошибок — Sentry Dart и DSN того же проекта.
   Поддержка Ubuntu не означает поддержку всех дистрибутивов Linux.
2. Сохранить единый публичный `Tracer` API и федеративную архитектуру. Изменения общих
   моделей и зависимостей проверять также на Android, iOS и Web.
3. В desktop не включать одновременно старый ручной HTTP-транспорт и новый SDK.
   Ручной транспорт удалён. Для прежних Git- и path-потребителей сохранена
   [инструкция по переходу](../desktop-migration.md#moving-from-the-manual-transport).
4. Правила `appRunner` ровно один раз, сохранение чужих обработчиков ошибок, отсутствие
   дублей и безопасный отказ при ошибке инициализации сохраняются на новых платформах.
5. Выполнение кода, успешная сборка, доставка события и символизация — отдельные результаты.
   Нельзя закрывать платформенную приёмку только по тестам или HTTP-ответу приёмника.
6. Для каждой задачи выполнить ревью изменений, устранить найденные проблемы и записать
   проверки. Невыполненную внешнюю приёмку оставить открытой с конкретным блокером.
7. Рабочие DSN и токены не помещать в план и примеры. Plugin token нужен инструментам
   загрузки символов и не должен попадать в поставляемое приложение.
