# apptracer_flutter_platform_interface

Общий интерфейс платформы для [`apptracer_flutter`](https://github.com/KonstantenKomkov/apptracer_flutter) — неофициальной
интеграции Flutter с [Tracer](https://apptracer.ru).

> Не связан с VK и OK.TECH, не одобрен и не поддерживается ими.

English version: [README.en.md](README.en.md).

**Код приложения должен зависеть от `apptracer_flutter`, а не от этого пакета.**
Он существует ради того, чтобы реализации под платформы и пакет, обращённый к
приложению, версионировались независимо.

Здесь лежит:

* `TracerPlatform` — контракт, который расширяет каждая реализация, и
  `UnsupportedTracerPlatform`: инертная заглушка, благодаря которой платформа
  без реализации остаётся безобидной, а не фатальной.
* `MethodChannelTracer` — общий для реализаций под Android и iOS.
* `DartStackTrace.parse` — парсер всех форм стектрейса, которые способно выдать
  Flutter-приложение: кадры JIT, обфусцированные кадры AOT с заголовком
  `build_id`, кадры `dart2js` в нотациях V8 и SpiderMonkey, асинхронные
  маркеры. Исходный текст сохраняется всегда: обфусцированный трейс
  расшифровывается только через `flutter symbolize`, а тому нужны исходные
  байты.
* `SyntheticIssueKey` — синтез `issueKey` из типа ошибки и внутреннего
  именованного кадра, для бэкендов, чья группировка не различает две ошибки
  Dart. Обеими нативными реализациями используется один и тот же.
* Модели данных: `TracerOptions`, `TracerEvent`, `TracerBreadcrumb`,
  `TracerSeverity`, `DartStackFrame`, `TracerCollectionResult`,
  `TracerCollectionState`, `TracerDiagnosticResult`, `TracerDiagnosticState`.

Версия 0.2.1 добавляет `pauseCollection()`, `resumeCollection()`,
`runHeapDump(tag: ...)`, `runDiskUsage()` и `setHeapDumpEnabled(bool)`.
Базовые реализации возвращают `unsupported`. Диагностический результат
различает `invoked`, `disabled`, `unsupported` и `error`; `invoked` означает
вызов нативного метода, а не подтверждение доставки. Method channel защищён
от устаревших завершений после паузы или отзыва разрешения на сбор.

## Как реализовать платформу

Расширяйте `TracerPlatform`, а не имплементируйте — тогда новые члены можно
добавлять без ломающего изменения, — и регистрируйте реализацию в
`registerWith`.

См. [матрицу платформ](https://github.com/KonstantenKomkov/apptracer_flutter/blob/main/docs/platform-matrix.md).

## Поддержка очереди

В версии 0.3.2 добавлены `TracerRateLimit`, `TracerPrivacyFilter` и
`TracerDeliveryOutcome`. Адаптеры могут реализовать `TracerQueueControl`
для чтения состояния очереди, ожидания отправки и отмены.
