# Фильтрация и контекст событий

## Ручная отправка и ключи

```dart
try {
  await repository.load();
} catch (error, stackTrace) {
  await Tracer.recordError(
    error,
    stackTrace,
    severity: TracerSeverity.warning,
    issueKey: 'ORDERS-LOAD',
    customKeys: {'endpoint': '/orders'},
  );
}

Tracer.log('пользователь нажал «оформить»', category: 'ui');
await Tracer.setCustomKey(key: 'checkout_step', value: '3');
await Tracer.removeCustomKey('checkout_step');
```

Ключ события может переопределить постоянный ключ. Начиная с версии 0.4.2, Android-адаптер
восстанавливает нативный контекст после каждого Dart-отчёта.
[Область проверки и ограничения при конкурентных вызовах](android-event-context.md).

`issueKey` переопределяет группировку. Если он не задан, пакет синтезирует ключ
из типа ошибки и внутреннего именованного кадра, без имени файла и строки.

## beforeSend и beforeBreadcrumb

```dart
TracerOptions(
  filterErrorPolicy: TracerFilterErrorPolicy.drop,
  beforeSend: (event) => event.message.contains('@')
      ? event.copyWith(message: '<скрыто>')
      : event,
  beforeBreadcrumb: (crumb) => crumb.category == 'auth' ? null : crumb,
)
```

Верните `null`, чтобы отбросить событие или запись истории при любой политике.
Если `beforeSend` или `beforeBreadcrumb` выбрасывает исключение, фасад
применяет `TracerOptions.filterErrorPolicy`.

- `sendOriginal` действует по умолчанию и сохраняет исходное значение.
  Включённый `privacyFilter` затем применяет маскирование.
- `drop` отбрасывает значение без повторного вызова хука. Событие и его стек
  не передаются адаптеру. Отброшенная запись не попадает в историю и нативный лог.

При отладке выводится фиксированное сообщение без данных события и текста ошибки.
Политика охватывает только эти два Dart-хука. Отдельно проверяйте нативные
падения и данные, которые SDK уже записал.

С версии фасада 1.4.0 событие сохраняет снимок ключей, breadcrumbs и кадров стека.
Для удаления метаданных Flutter в `beforeSend` верните
`event.copyWith(removeLibrary: true, removeContext: true)`. Каждый флаг можно
применить отдельно.

## Управление отчётами в 2.1.0

Параметр `TracerOptions.rateLimit` задаёт лимиты за период для всех событий
и для одной группы. Счётчик `Tracer.rateLimitedEvents` показывает число
пропусков за сеанс. Для критических ошибок ограничения действуют при
`includeFatal: true`. Необязательный `TracerPrivacyFilter` маскирует данные
после пользовательских хуков, а также в прямых записях логов и ключей.

Вызов `await Tracer.checkConfiguration()` возвращает список недоступных
показателей в `unavailableOutcomes`. Поле `outcome` различает фильтрацию,
отклонение, потерю и отправку. Для промежуточных операций оно равно null.
С Web и HTTP 0.3.1 метод `Tracer.getQueueState()` показывает число событий
и объём очереди. Вызов `await Tracer.flush(timeout: const Duration(seconds: 5))`
ждёт опустошения очереди и соблюдает интервалы повторов. После таймаута
повторы продолжаются. Пустая очередь сама по себе не подтверждает доставку.

## Диагностика доставки и lifecycle

`TracerOptions.deliveryListener` сообщает typed transitions HTTP-очереди и ошибки
platform calls/lifecycle без чтения debug-логов:

```dart
TracerOptions(
  deliveryListener: (diagnostic) {
    myLogger.info(
      '${diagnostic.backend}:${diagnostic.operation}:${diagnostic.reason}',
    );
  },
)
```

Обработчик получает имя бэкенда, операцию, причину, состояние и номер попытки.
Встроенные адаптеры используют фиксированные коды, например
`recordError/platform_exception` и `stopCollection/operation_error`. В этих
полях нет содержимого отчёта, текста исключения, стека, DSN или токена.
Исключение обработчика или ошибка возвращённого им `Future` не прерывает сбор.
При повторной инициализации можно задать новый обработчик. Для HTTP обработчик
из `TracerOptions` имеет приоритет над обработчиком из конструктора транспорта.

В `TracerHttpTracer` и автоматически зарегистрированном веб-адаптере
`recordError` ждёт локальной обработки очереди, включая попытку записи в
хранилище. Событие может остаться в памяти или быть отброшено. Состояние
`sent` означает получение HTTP-ответа с кодом ниже 400. Проверить появление
отчёта можно в консоли Tracer. На Android, iOS и в десктопном SDK семантика
`Future` платформенного вызова сохраняется. Эти SDK не подтверждают доставку
через обработчик диагностики.

Метод `stopCollection` сохраняет тип `Future<void>`. Обработчик получает
обнаруженные ошибки остановки. Метод `stopAndClearCollection` запрашивает
удаление ожидающих отчётов и возвращает `TracerCollectionResult`. По результату
можно узнать, поддерживает ли платформа очистку и нужен ли перезапуск.

## Большие стектрейсы

Лимит 8 КиБ по умолчанию учитывает заголовок, название события и отметку об усечении.
Число разобранных кадров по умолчанию ограничено 128. Начало
трейса сохраняется, потому что там `build_id` и ближайшие к месту броска кадры.
Нулевой лимит сохраняет весь текст стека или все разобранные кадры.
При `maxBreadcrumbs: 0` Dart-буфер остаётся пустым. Фасад по-прежнему
передаёт записи в лог бэкендам, которые это запрашивают. Каждый бэкенд
управляет хранением записей самостоятельно.

Фасад проверяет лимиты при старте и в debug, и в release. Отрицательное
значение `maxBreadcrumbs`, `maxRawStackTraceLogBytes` или `maxStackFrames`
приводит к результату `error` от `Tracer.startCollection` с причиной
`invalid_max_breadcrumbs`, `invalid_max_raw_stack_trace_log_bytes` или
`invalid_max_stack_frames` соответственно. При отложенной инициализации
проверка действует при явном запуске. В обоих режимах `Tracer.initialize`
вызывает `appRunner` ровно один раз.

```dart
TracerOptions(
  maxRawStackTraceLogBytes: 32768, // 0 — без лимита
  maxStackFrames: 256,             // 0 — без лимита
)
```

Подробности данных и очистки — в [privacy.md](privacy.md), символизации — в
[symbolication.md](symbolication.md).
