# Выполненные задачи итерации v1

## Проверки задач №38–52

15 декабря 2026 года на macOS с Flutter 3.47.4 пройдены анализ, тесты VM и
Chrome, проверки Android на JVM и хранилища iOS на Swift. Критические участки
сохранили или увеличили покрытие относительно порогов репозитория. Тест
desktop SDK проверяет отдельные результаты для фильтрации в фасаде и ошибки SDK.
Полноценные запуски на Windows и Ubuntu, внешний приёмник и публикация
пакетов в эту локальную проверку не входят.

<a id="task-52"></a>

## №52. Автоматизировать проверку обратной совместимости публичного API

15 декабря 2026 года. Проверка tool/check_public_api.py сопоставила семь пакетов с последними стабильными версиями pub.dev. После выявления трёх несовместимых методов управление очередью вынесено в необязательный TracerQueueControl. Повторный запуск не выявил нарушений. Проверены совместимый и несовместимый примеры. CI сохраняет build/public-api.json. [Инструкция](../contributing.md#public-api-compatibility).

<a id="task-51"></a>

## №51. Обновить проверки внешних приложений Windows и Linux

15 декабря 2026 года. Версии по умолчанию и команды Windows и Linux согласованы. На macOS для двух внешних проектов подтверждены графы и pubspec.lock с hosted 2.0.0 из кеша pub.dev без overrides. Прошли восемь тестов test_consumer_packages.py. Сборку и запуск на других ОС повторно не проводили.

<a id="task-50"></a>

## №50. Актуализировать описание политики ошибок фильтров

15 декабря 2026 года. В Dartdoc и руководствах RU/EN уточнены возврат null, sendOriginal, drop и порядок маскирования. Удалено устаревшее ожидание решения API 2.0. Анализ и проверка ссылок в 99 документах прошли.

<a id="task-49"></a>

## №49. Разрешить явный сброс nullable-полей в `TracerOptions.copyWith()`

15 декабря 2026 года. Для всех nullable-полей copyWith добавлены флаги remove. Пропущенный аргумент и null сохраняют значение, сброс имеет приоритет над заменой. Анализ и тесты интерфейса прошли, включая options_copy_test.dart.

<a id="task-48"></a>

## №48. Добавить измерения производительности в CI

15 декабря 2026 года. В CI сохраняются исходные измерения и медианы после прогрева. Локальный прогон tool/benchmark_reporting.py против v2.0.0 с Flutter 3.47.4 проверил оба запуска и JSON. Анализ и проверка закреплённых действий прошли. Измеряется фасад с тестовым адаптером.

<a id="task-47"></a>

## №47. Упростить символизацию

15 декабря 2026 года. [Команда upload_symbols](../symbolication.md) сверяет SHA-256 архива и метаданных с отпечатком доверенной сборки до HTTP. Это проверка комплекта артефактов, UUID самого бинарника проверяется при сборке. Пройдены анализ, тесты с локальным приёмником и CLI с чужим идентификатором. Внешней загрузки не было.

<a id="task-46"></a>

## №46. Предоставить публичное управление очередью

15 декабря 2026 года. Добавлены Tracer.flush и getQueueState. У Web/HTTP ожидание сохраняет интервалы повторных попыток, при отзыве согласия прекращается синхронно инициированная отправка. Остальные активные адаптеры возвращают unsupported. Проверены таймаут, повтор, очистка и запрет после остановки в delivery_queue_test.dart и tracer_client_test.dart. Анализ и тесты трёх пакетов прошли.

<a id="task-45"></a>

## №45. Расширить диагностику доставки

15 декабря 2026 года. TracerDeliveryDiagnostic.outcome отделяет фильтрацию, отклонение и потерю от HTTP-подтверждения и промежуточных состояний. Недоступные результаты перечислены в unavailableOutcomes. Проверены локальные фильтры, лимиты и классификация HTTP в delivery_outcomes_test.dart. Анализ и тесты фасада и интерфейса прошли.

<a id="task-44"></a>

## №44. Добавить самопроверку конфигурации Tracer

15 декабря 2026 года. Tracer.checkConfiguration проверяет состояние платформы, настройки и возможности адаптера без запуска и тестовой отправки. Неизвестная доступность SDK обозначается null. Проверены скрытие секретов, ошибки и отключённая платформа в configuration_report_test.dart. Анализ и 141 тест прошли.

<a id="task-43"></a>

## №43. Автоматически записывать историю навигации Flutter

15 декабря 2026 года. Добавлен TracerNavigatorObserver с фильтрацией путей и примером go_router в README фасада. Виджетный тест проверяет push, replace, pop и отсутствие аргументов, query и фрагмента. Анализ и 139 тестов фасада прошли.

<a id="task-42"></a>

## №42. Добавить готовые фильтры конфиденциальных данных

15 декабря 2026 года. Опциональный TracerPrivacyFilter применяется после хуков и до передачи адаптеру. Описаны ограничения эвристик в [руководстве](../privacy.md). Анализ, тесты фасада и интерфейса прошли, включая privacy_test.dart.

<a id="task-41"></a>

## №41. Перехватывать ошибки фоновых Dart-изолятов

15 декабря 2026 года. Порт Tracer.isolateErrorPort подключается к Isolate.spawn через onError и закрывается при паузе, остановке или stopIsolateCapture. На Web возвращается null. Реальный Isolate.spawn в isolate_capture_test.dart подтвердил получение сообщения и стека один раз и отключение старых портов. Анализ и 136 тестов прошли.

<a id="task-40"></a>

## №40. Ограничить частоту повторяющихся ошибок

15 декабря 2026 года. Добавлены TracerRateLimit и счётчик Tracer.rateLimitedEvents. Фиксированные интервалы отсчитываются монотонно. По умолчанию лимиты отключены, для fatal требуется includeFatal. Проверены границы периода, фильтрация, группы и сброс в event_rate_limiter_test.dart. Анализ и тесты фасада и интерфейса прошли.

<a id="task-39"></a>

## №39. Соблюдать лимит размера лога стека

15 декабря 2026 года. Лимит учитывает весь лог. При малом бюджете сокращается отметка об усечении. В `tracer_client_test.dart` проверены кириллица, emoji, длинный заголовок, лимиты от одного байта и ноль без ограничения. Анализ и 133 теста фасада прошли.

<a id="task-38"></a>

## №38. Защитить обработчики от исключений в `toString()`

15 декабря 2026 года. При ошибке форматирования сохраняются тип и доступные части события. Проверены ручной вызов, Flutter, зона, диспетчер и однократный вызов прежнего обработчика в `error_formatting_test.dart`. Анализ и тесты фасада и интерфейса прошли.

<a id="task-12"></a>

## №12. Документация и выпуск пакетов

15 декабря 2026 после [общей приёмки](#task-11) сверены [матрица платформ](../platform-matrix.md),
инструкции для [desktop](../desktop-migration.md) и [Авроры](../aurora-release.md).
Фасад 2.0.0 и платформенный интерфейс 0.3.1 опубликованы 24 ноября из `v2.0.0`.
Повторные проверки `dart pub publish --dry-run` из чистых копий без overrides
прошли без предупреждений. Архивы семи пакетов с pub.dev совпали по SHA-256
с записью выпуска, все 358 файлов совпали с исходниками соответствующих версий.
[Состав и воспроизведение проверки](../publishing.md#release-verification-2026-12-15).

На macOS внешний потребитель фасада и desktop 2.0.0 прошёл release-сборку
и проверку доставки. Адаптер Авроры устанавливается из исходников тега.
Протоколы подготовки по платформам сохранены в [№12.macOS](#task-12-macos),
[№12.Windows](#task-12-windows), [№12.Ubuntu](#task-12-ubuntu) и
[№12.Аврора](#task-12-aurora).

<a id="task-11"></a>

## №11. Сквозная приёмка Windows, macOS, Ubuntu и Авроры в Tracer

15 декабря 2026 завершена проверка в пределах [матрицы платформ](../platform-matrix.md).
Для каждой платформы сохранены сведения о доставке в Tracer и отдельные
результаты проверок очереди, очистки, фильтров и дедупликации.

- [macOS arm64](../macos-lifecycle-acceptance.md#task-11). Сверены протоколы
  четырёх групп после очистки и трёх Dart-событий на Sentry 10.6.0.
  В декабре локально прошли четыре сценария запуска, 55 шагов lifecycle и
  два release-приложения с фасадом и desktop 2.0.0. Автоучёт сессий отключён.
  Серверная символизация Cocoa остаётся ограничением.
- [Windows 11 x64](#task-11-windows). Восемь событий, группировка, изоляция
  аккаунтов и внешние приложения. Windows 10 и ARM64 вне проверки.
- [Ubuntu 22.04.5 x64 VM](#task-11-ubuntu). [События и исходные кадры](#task-11-ubuntu-live),
  смена аккаунта и проверка на чистой VM.
- [Аврора 5.2.1.200 aarch64](#task-11-aurora). Подписанный RPM, отчёты Dart
  и нативного процесса, повторная отправка и смена аккаунта на эмуляторе.

<a id="task-12-aurora"></a>

## №12.Аврора. Подготовка версии 2.0.0

24 ноября 2026 внешний потребитель собрал подписанный RPM с фасадом 2.0.0,
исходным адаптером Авроры 2.0.0 и интерфейсом 0.3.1. Android, iOS, Web и HTTP
разрешились из hosted registry. В установленном RPM прошёл сценарий отзыва и
смены аккаунта. Подготовлены RU/EN инструкции, changelog, параметры поставки
лицензированного SDK и порядок публикации общих пакетов. Два dry-run чистых
экспортов прошли с нулём предупреждений. Реальная публикация и последующая
hosted-проверка выполняются отдельно. [Комплект выпуска](../aurora-release.md).

<a id="task-11-aurora"></a>

## №11.Аврора. Сквозная приёмка на Aurora 5.2.1.200 aarch64

24 ноября 2026 в Tracer подтверждены шесть Dart-событий из подписанного RPM,
исходные строки ручной, Flutter и async-ошибки, группировка 3/2 и 1/1,
фильтр, дедупликация и смена аккаунта. Нативные SIGABRT/SIGTRAP, символизация
runner, очистка и офлайн-повтор проверены в отдельных фазах. Зафиксированы
особенности консоли, включая номер Dart-сборки, виджет ОС и crash-free.
[Протокол и идентификаторы](../aurora-live-acceptance.md).

<a id="task-10"></a>

## №10. Примеры, команды сборки и CI

24 ноября 2026 пример Авроры получил экран управления фасадом, ручной ввод
параметров без сохранения на диск и подтверждение перед SIGABRT. В инструкции
приведены шаги от сборки и подписи до сверки в кабинете. Пример собран
Flutter Аврора 3.41.4 для Aurora 5.2.1.200 aarch64. Целевые тесты и сборка RPM
выполняются на подготовленной машине. GitHub Actions проверяет SDK и ABI
на Ubuntu. Регрессии фасада, Android, iOS и Web прошли в CI публичного API.
[Пример](../../aurora/apptracer_flutter_aurora/example/README.md),
[команды приёмки](../../tool/aurora/acceptance/README.md),
[CI](https://github.com/KonstantenKomkov/apptracer_flutter/actions/runs/45444468250).
Результаты остальных платформ сохранены в [№10.macOS](#task-10-macos),
[№10.Ubuntu](#task-10-ubuntu) и [№10.Windows](#task-10-windows).

<a id="task-9"></a>

## №9. Символы Flutter RPM для Авроры

24 ноября 2026 на Aurora 5.2.1.200 aarch64 проверены ELF до strip, подписанный
RPM, байты установленного runner и плагина, build-id обоих модулей в системном
минидампе и сгенерированные Breakpad-файлы. После загрузки символов карточка
SIGTRAP показала `AuroraAcceptanceCrash`, `main.cpp:45`. В отдельной
release-сборке CLI принял `--split-debug-info`, отдельный файл символов Dart
не появился. Обычный Dart AOT-стек сохранил функцию и номер строки.
[Команды, идентификаторы и границы поддержки](../aurora-symbols.md).

<a id="task-8"></a>

## №8. Управление сбором и отзыв согласия

24 ноября 2026 подписанный RPM прошёл проверку на Aurora 5.2.1.200 aarch64.
На удерживаемом запросе Dart локальный HTTP-сервер увидел закрытие сокета
после отзыва. У следующего пользователя проверен новый envelope с собственными
ID и ключом. Старые ID, ключ и breadcrumb отсутствовали. Повторный отложенный
bootstrap остановил действующий SDK. Явный старт после него и повторные stop
прошли в том же процессе. При нативной отправке подтверждены закрытие TLS-соединения,
отмена подготовленного старта и очистка после SIGABRT в период запрета.
Офлайн-очередь, обычный перезапуск и смена аккаунта проверены в [№6](#task-6).
[Протокол воспроизведения](../../tool/aurora/acceptance/README.md).
Результаты других платформ сохранены в [№8.macOS](#task-8-macos),
[№8.Ubuntu](#task-8-ubuntu) и [№8.Windows](#task-8-windows).

<a id="task-7"></a>

## №7. Публичный Dart API на Авроре

24 ноября 2026 подписанный release RPM прошёл штатный запуск на Aurora
5.2.1.200 aarch64. Автоматически зарегистрированный адаптер фасада 2.0.0
передал нативный SIGABRT, ключ и русский лог в Tracer. Через явно заданный
DSN в том же кабинете появился отдельный ERROR с типом `StateError`, сообщением
и исходной строкой функции `throwFacadeError`. Отложенный запуск вызвал
appRunner один раз. Проверены снятие userId, удаление ключа, повторные
вызовы и длинный Unicode-лог через канал Dart/native.
[Подключение](../../aurora/apptracer_flutter_aurora/README.md),
[воспроизводимые фазы](../../tool/aurora/acceptance/README.md).

<a id="task-6"></a>

## №6. Нативный плагин Tracer для Авроры

24 ноября 2026 на Flutter Аврора 3.41.4 и эмуляторе Aurora 5.2.1.200 aarch64
собран и установлен release RPM с Tracer Native 0.1.15. Рабочий процесс SDK
запускается из подписанного runner. `AuroraTracer.startCollection` принимает
app token, версию и область согласия аккаунта. После явного разрешения на replay
адаптер проверяет метку в закрытой копии дампа и импортирует её до инициализации
следующей сессии. SDK загружается из RPM по абсолютному пути.

В кабинете для сборки 2.0.0 (202) подтверждены SIGABRT, ключ и русский лог.
После отключения сети и повторного запуска с сетью в проверенной группе
появилось одно новое событие. На том же RPM прошли отзыв во время TLS handshake,
смена аккаунта с очередью offline, отмена незавершённого старта и падение
после отзыва. Для общего API Dart и символизации остаются №7 и №9.

[Пакет и runner](../../aurora/apptracer_flutter_aurora/README.md) ·
[Сценарии приёмки](../../tool/aurora/acceptance/README.md) ·
[PR №44](https://github.com/KonstantenKomkov/apptracer_flutter/pull/44).


Активный план: [development_v1.md](development_v1.md).

<a id="task-1"></a>

### П. 1. Проверить SDK, конфигурацию проектов и границы поддержки

24 ноября 2026 завершена сверка Авроры с ранее принятыми
[Windows](../windows-local-acceptance.md), [macOS](../macos-local-acceptance.md)
и [Ubuntu](../linux-preparation.md). Для Авроры подтверждены Flutter 3.41.4,
Dart 3.11.1, embedder 3.9.4, Build Tools и эмулятор 5.2.1.200 aarch64.
Верифицированы app token, plugin token и DSN одного C/C++ проекта.
В кабинете просмотрены нативные SIGABRT и отдельное Dart-событие с кадром
`auroraLiveFailure` в `main.dart:23`. Нативный ключ и UTF-8 лог присутствуют.

Tracer Native 0.1.15 собирает системные минидампы. Его функция nonfatal на
эмуляторе вернула управление без отчёта. Путь для Dart проверен отдельно
с `sentry` 9.30.1. Общий фасад и обычный Linux не регистрируют
Aurora-адаптер. Продуктовая интеграция относится к №6–7, отзыв согласия,
очистка и привязка символов — к №8–9.
[Матрица](../platform-matrix.md) · [Протокол](../aurora-preparation.md#emulator-audit) ·
[PR №43](https://github.com/KonstantenKomkov/apptracer_flutter/pull/43).

<a id="task-5"></a>

### П. 5. Символизация Windows, macOS и Ubuntu/Linux

Сверка 24 ноября 2026 по сохранённым release-протоколам:

| Проверенная среда | Что видно в Tracer и как восстановлен исходный кадр |
| --- | --- |
| Windows 11 x64 | Dart AOT и native кадры с файлами и строками получены через клиентские карты точной сборки. Проверяются ELF build ID для Dart и GUID/age PDB для native. [Live-приёмка](../windows-local-acceptance.md), [сверка minidump и PDB](../windows-symbols-acceptance.md). |
| Ubuntu 22.04.5 x64 VM | В трёх Dart-пробах и нативном падении Tracer показал исходные кадры после клиентской символизации по build ID. Загрузка символов на сервер сама по себе строк не дала. [Протокол и идентификаторы сборки](../linux-preparation.md). |
| macOS arm64 | В трёх обфусцированных Dart-карточках кадры показаны как неизвестные. По стеку из Context и совпадающему UUID команда `atos` восстановила, например, `_handled` в `main.dart:47`. Нативный стек также расшифрован локально по dSYM. Серверная native-символизация принята как ограничение проверенной интеграции. [Dart AOT и UUID](../macos-dart-symbols-acceptance.md#live-tracer-2026-11-22), [native и dSYM](../macos-symbols-acceptance.md). |

Сводка относится к сборкам и архитектурам из протоколов. Расширенная сквозная
приёмка macOS остаётся в [№11](development_v1.md#task-11), символизация Авроры —
в [№9](development_v1.md#task-9).

<a id="task-37"></a>

### П. 37. Risk-based coverage для desktop и lifecycle

`sentry_desktop_tracer.dart` сравнивается с отдельными Linux/macOS/Windows
baselines в обоих режимах reporter. CI реагирует на reporter/baseline-only diff,
публикует summary и LCOV даже при failure; failed process owner получил отдельный
behavioral regression test. Глобальный порог 100% не вводился.
[Задача и результат](task-37-risk-based-coverage.md), [PR №37](https://github.com/KonstantenKomkov/apptracer_flutter/pull/37).

<a id="task-36"></a>

### П. 36. Смысловая согласованность актуальной документации

RU/EN quick start, Dartdoc и package docs используют актуальные desktop DSN и
Web appToken; shared example не включает лишний manual HTTP fallback. Текущие
инструкции отделены от опубликованной 1.0.1 и исторических acceptance-протоколов.
[Задача и результат](task-36-current-docs-consistency.md), [PR №36](https://github.com/KonstantenKomkov/apptracer_flutter/pull/36).

<a id="task-34"></a>

### П. 34. Общая наблюдаемость доставки и lifecycle

Единый typed listener сообщает HTTP и platform/lifecycle outcomes без payload
и credentials; `recordError` не ждёт сеть, старые API сохранены. Codex-ревью
закрыло account/session races и разделило hosted production и staged candidate
consumer acceptance с проверкой registry, dependency sources и publish archives.
[Задача и результат](task-34-delivery-diagnostics.md), [PR №34](https://github.com/KonstantenKomkov/apptracer_flutter/pull/34).

<a id="task-35"></a>

### П. 35. Runtime-валидация параметров TracerOptions

Три отрицательных лимита получают стабильные typed errors и в release, включая
автоматический и явный запуск. Нулевые лимиты сохраняют прежний смысл, const API
не изменён; invalid repeat start не разрушает действующую сессию.
[Задача и результат](task-35-runtime-option-validation.md), [PR №35](https://github.com/KonstantenKomkov/apptracer_flutter/pull/35).

<a id="task-33"></a>

### П. 33. Миграция desktop на Sentry 10.x

Desktop 2.0.0 опубликован с Sentry Flutter 10.6.0. Пройдены платформенные
проверки, live smoke и установка из pub.dev в чистое macOS-приложение.
[Задача и результаты](task-33-sentry-10-migration.md).

<a id="task-32"></a>

### П. 32. Управляемое поведение privacy-фильтров при ошибках

`TracerFilterErrorPolicy.drop` не пропускает исходные Dart-данные после сбоя
фильтра; `sendOriginal` остаётся совместимым default. Ручные и automatic capture,
native mirror, reentrant callbacks и debug diagnostics покрыты тестами.
[Задача и результат](task-32-filter-error-policy.md), [PR №32](https://github.com/KonstantenKomkov/apptracer_flutter/pull/32).

<a id="task-31"></a>

### П. 31. Воспроизводимые GitHub Actions по commit SHA

Все 61 внешних `uses:` закреплены полными SHA с комментариями сохранённых версий.
YAML-checker и девять unit-тестов подключены к отдельному workflow-scoped CI;
локальные reusable workflows поддерживаются. Codex-ревью и 38 tool-тестов прошли.
[Задача и результат](task-31-github-actions-sha.md), [PR №31](https://github.com/KonstantenKomkov/apptracer_flutter/pull/31).

<a id="task-30"></a>

### П. 30. Навигация и актуальность документации

[Быстрый старт](../../packages/apptracer_flutter/README.md) ведёт от установки
пакета до тестового события. [Карта документации](../README.md) связывает
руководства с матрицей платформ и датированными протоколами. Markdown-ссылки
и якоря проверяет отдельный workflow. [Задача](task-30-documentation-navigation.md).

<a id="task-29"></a>

### П. 29. Управляемые обновления desktop Sentry SDK

CI выбирает точную версию и проверяет её в изолированных сборках для Linux,
macOS и Windows. Отчёт сохраняет результаты этапов и версии собранных SDK.
Для смены production pin предусмотрена отдельная приёмка.
[Задача](task-29-desktop-sentry-upgrades.md) и [порядок проверки](../desktop-sentry-dependencies.md).

<a id="task-28"></a>

### П. 28. Единые локальные проверки и сводный coverage

Каталог пакетов задаёт состав локальных проверок, матриц CI и publish dry-run.
Сводный отчёт показывает покрытие VM-тестами и изменение по четырём критичным файлам.
[Задача](task-28-unified-checks-coverage.md) и [команды](../contributing.md#commands).

<a id="task-27"></a>

### П. 27. Типизированный канал Android/iOS

Dart, Kotlin и Swift используют общую схему Pigeon. Для ранее выпущенных
адаптеров сохранён MethodChannel. Android release с SDK 1.6.2 на API 35
передал два отчёта в loopback-сценарии и завершил очистку. Проверены
два отчёта с нативным контекстом и остановка сбора на симуляторе iOS и физическом iPhone 16 Pro.
[Задача](task-27-typed-method-channel.md) и [генерация](../contributing.md#changing-the-native-contract).

<a id="task-26"></a>

### П. 26. Матрица версий Flutter и немутирующие проверки CI

Семь общих пакетов проходят анализ и unit-тесты на минимальном Flutter 3.22.0
и закреплённом 3.35.7. Canary запускает unit-тесты и при замечаниях анализатора.
Проверка дерева учитывает изменения исходников и новые файлы после команд.
[Задача](task-26-flutter-version-ci.md) и [порядок проверок](../contributing.md#flutter-compatibility).

<a id="task-25"></a>

### П. 25. Надёжность Web/HTTP-доставки

VM, Chrome и release loopback покрывают retry, лимиты очереди и очистку при
отзыве. 22.11.2026 в кабинете Tracer проверены три события с контекстом,
включая доставку после восстановления сети и полного перезапуска Chrome.
[Задача](task-25-web-delivery-reliability.md) и [live-протокол](../web-protocol.md#live-tracer-2026-11-22).

<a id="task-24"></a>

### П. 24. Изоляция контекста Android-событий

Проверены фильтрация свойств через `beforeSend`, восстановление постоянных
ключей и изоляция последовательных Dart-отчётов в Android SDK 1.6.2.
[Задача](task-24-android-event-context.md) и [протокол JVM и release/R8](../android-event-context.md).

## Стабильный выпуск 1.0.0, 24 октября 2026

PR #3 слит в main. Facade и optional desktop опубликованы на pub.dev как
стабильные **1.0.0**. Проверены контрольные суммы и все файлы архивов.
Новый Windows-потребитель установил оба пакета из pub.dev без overrides,
прошёл анализ, обфусцированную сборку и runtime-проверки. [Подробности](../publishing.md#stable-100--2026-10-24).
Старые записи ниже сохраняют версии кандидатов и состояние на момент приёмки.

## Windows — завершённый локальный объём, 24 октября 2026

Граница приёмки: Windows 11 x64 22631.7582, Flutter 3.35.5 / Dart 3.9.2,
MSVC 2022 17.14, Sentry Flutter 9.30.1 / native 0.16.6. Инструменты на D.
[Полный протокол](../windows-local-acceptance.md), [команды](../windows-preparation.md).
Чистая Windows 11 x64 VM без toolchain прошла 11 runtime/consumer-проверок;
Windows 10/ARM64 не проверены. Новый CI прошёл все 24 сценария
и независимую PDB/minidump-проверку; историческая приёмка предшествует выпуску 1.0.0 (см. [публикацию](../publishing.md)).

<a id="task-3"></a>

### П. 3. Подключить Windows

**Завершено в указанной области.** Автоматическая Dart/FFI-регистрация,
Windows runner, официальный native backend и app-local MSVC runtime.
Обфусцированный release перенесён вне checkout в путь с пробелами/кириллицей;
проверен read-only install. Handled/FlutterError/async и native crash доставлены
в существующий C/C++-проект по решению пользователя. Native exception
0xc0000005 имеет собственные minidump/PDB/source-line и Tracer-свидетельства.

<a id="task-1-windows"></a>

### П. 1.Windows. Среда и привязка проекта

**Завершено.** Toolchain установлен/проверен; Windows/VS в flutter doctor зелёные.
DSN существующего C/C++ Test использован по явному выбору пользователя.
Версии, пути, архитектура и ограничения закреплены в протоколе/матрице.
Рабочие credentials не добавлены в исходники или runtime bundle.

<a id="task-5-windows"></a>

### П. 5.Windows. Dart AOT и native исходные кадры

**Реализовано и проверено локально/live в описанной области.** Точная привязка
ELF build ID для Dart и PE/PDB GUID+age для native, компактные клиентские карты,
отрицательные missing/mismatch-сценарии. main.dart:45/55/64 и
ApptracerNativeCrashProbe:16 восстановлены в SDK events. Native, handled, FlutterError и async source frames непосредственно
сверены в консоли; точный объём проверки полей перечислен в протоколе. Серверная символизация не заявлена.

<a id="task-8-windows"></a>

### П. 8.Windows. Consent, очередь, stop/clear и retry

**Завершено.** 18-шаговый lifecycle, durable revoke, default discard,
native/Dart retry, 15-минутный retry без перезапуска, in-flight cancellation,
смена аккаунта, конкурентный владелец, junction protection и очистка
без повреждения чужого каталога прошли. Native init требует нового процесса
для возобновления; ошибки shutdown/cleanup не маскируются как disabled.

<a id="task-10-windows"></a>

### П. 10.Windows. Пример, команды и CI

**Реализация завершена.** Release/helper, inherited lifecycle pipes, exact-build
maps, 24 локальных release-сценария, сохранение PDB/DWARF/отчётов и новый workflow.
Команды проверены на Windows; текущая версия прошла GitHub Actions preparation
40104502715 / 40105473898 и полный runtime 40105339434. Все 24 сценария и
независимая проверка шести minidump по точному PDB прошли.

<a id="task-12-windows"></a>

### П. 12.Windows. Внешние потребители и документация

**Завершён подготовительный объём.** Два независимых consumer без overrides:
hosted facade 0.2.1 и staged 0.2.2, hosted interface/siblings, obfuscation,
перенос bundle с MSVC DLL, ограниченный runtime PATH, filtering/dedup/source/clear.
Dry-run desktop/facade прошёл; у desktop одно намеренное SDK-pin предупреждение.
Исправление FlutterError требует staged 0.2.2. Инструкции RU/EN, migration,
symbolication, статус и границы согласованы. Ничего не опубликовано.


<a id="task-1-ubuntu"></a>

## П. 1.Ubuntu. Среда, конфигурация и границы поддержки

**Завершено 24 октября 2026.** Зафиксированы Ubuntu 22.04.5 x86_64 VM,
glibc 2.35, GTK 3/X11, kernel 5.15, Flutter 3.47.4 / Dart 3.13.3,
Sentry Flutter 9.30.1 / native 0.16.6 и native envelope backend. DSN C/C++-проекта
и plugin token проверены без записи значений в документацию. Граница optional
пакета, регистрация, native/Dart API, consent, очередь и символы описаны по
фактическим результатам, включая отсутствующие server widgets и crash-free.
Обновлены [аудит](../desktop-aurora-sdk-audit.md),
[матрица](../platform-matrix.md) и [протокол](../linux-preparation.md).
Windows/Аврора остаются в общем №1; целевая среда Авроры не выводится из Ubuntu.

<a id="task-12-ubuntu"></a>

## П. 12.Ubuntu. Документация, внешний потребитель и подготовка выпуска

**Завершено 24 октября 2026.** Два новых внешних Ubuntu release-потребителя
без monorepo overrides: desktop path + hosted facade 0.2.1 и desktop path +
staged facade 0.2.2; все остальные siblings из pub.dev. Проверены CMake/native
handler, изолированная сборка с обфускацией, карты точной сборки, перенос bundle
и запуск обоих вариантов на чистой Ubuntu 22.04.5 x64 VM без build toolchain.
Фильтрация/дедупликация, поля, исходные кадры и stop/clear прошли.

Оба staged publish dry-run приняты: у facade 0 предупреждений, у desktop одно
документированное предупреждение точного SDK pin. Plugin token не найден в
проверенных bundle/экспортируемых исходниках. RU/EN README, инструкции внешней
установки, status/матрица, symbolication/privacy и аудит согласованы.
Добавлены воспроизводимый helper и отдельный Ubuntu consumer CI job;
команды прошли локально, новый hosted job отдельно не запускался.

**Свидетельства:** [полный протокол, SHA-256 и границы](../ubuntu-consumer-acceptance.md).
Стабильное имя обфусцированного FlutterError требует staged facade 0.2.2;
hosted 0.2.1 успешно доставляет события, но показывает обфусцированное имя.
Зафиксирован порядок будущего выпуска: facade 0.2.2 → desktop 0.1.0-dev.1.
Версии в рабочем дереве и `publish_to: none` сохранены до release commit.
Финальная публикация и проверка hosted desktop-пакета — отдельное действие,
не незавершённая Ubuntu-реализация. Общий №12 для остальных платформ открыт.

## Дополнительно выделенный выполненный объём — сверка 24 октября 2026

Следующие подзадачи выделены из общих №5/8/10/11 по существующим протоколам,
коду и сохранённым отчётам. Это не новые runtime/live-прогоны. Общие задачи
остаются в активном плане; номера и границы платформенной приёмки сохранены.

<a id="task-5-ubuntu"></a>

## П. 5.Ubuntu. Dart/native символизация и исходные кадры в Tracer

**Завершено 24 октября 2026 для Ubuntu 22.04.5 x64 VM в рамках №13.**
Сохранены ELF и символы точных release-сборок; helpers проверяют build ID
binary/symbols/stack/minidump. Локально восстановлены три обфусцированных
Dart AOT стека и native `apptracer_native_crash()`, `my_application.cc:21`,
с `trust=cfi`. Проверены отсутствующие и несовпадающие карты.

Native crash daemon восстанавливает кадры по точным Breakpad-картам;
Dart-адаптер — по компактной карте перед сериализацией SDK. В новых событиях
Tracer подтверждены `main.dart:45/55/64` и native `my_application.cc:21`.
Upload четырёх модулей через vendor tool успешен, но самостоятельное серверное
восстановление строк не заработало: принятый результат использует клиентские карты.

**Свидетельства:** [протокол, build ID, event IDs и команды](../linux-preparation.md),
`tool/symbolize_linux_{dart,native}.py`, `tool/prepare_linux*_symbols.py`,
`lib/src/linux_dart_symbols.dart` и `linux/native_symbols.cc` desktop-пакета.
Локальная расшифровка и негативные сценарии дополнительно прошли в
[CI 40093674274](https://github.com/KonstantenKomkov/apptracer_flutter/actions/runs/40093674274).

**Ограничения:** карты раскрывают имена/пути; для Dart предусмотрен opt-out.
Кадры без карт могут оставаться unknown. Серверная символизация и исправление
подписи `Stacktrace not available` не заявляются. Windows и macOS live Dart AOT
остаются в [№5](development_v1.md#task-5).

<a id="task-8-macos"></a>

## П. 8.macOS. Остановка, очистка и восстановление очереди

**Выполнено 23 октября 2026; выделено в архив 24 октября.** На macOS arm64
реализованы инертная регистрация, собственная native lifecycle integration
с публичными Cocoa API, отмена сети до close, сохранённый отзыв очереди,
удаление собственного cache/async.log. Пройдены 55 release-шагов: deferred,
повторные вызовы, offline/in-flight, разрешённое восстановление, default purge,
crash после stop и смена пользователя. SDK/Swift storage-проверки и четыре
runtime-регрессии прошли; проверки включены в macOS CI из №10.macOS.

**Свидетельства и границы:** [протокол](../macos-lifecycle-acceptance.md),
реализация `a373234`, [CI-приёмка](../macos-ci-consumer-acceptance.md).
После native init повторный старт требует нового процесса. Исторические cache,
проверенные версии ОС и границы очистки описаны в протоколе; Intel и минимальная
ОС не приняты. Общая [№8](development_v1.md#task-8) остаётся для Windows/Авроры.

<a id="task-8-ubuntu"></a>

## П. 8.Ubuntu. Consent, очистка, retry и изоляция аккаунтов

**Завершено 24 октября 2026 для Ubuntu 22.04.5 x64 VM в рамках №13.**
До согласия SDK/очередь/метаданные не запускаются. Собственная очередь имеет
блокировку и сохранённый маркер отзыва; clear удаляет данные и блокирует позднюю
запись. Native consent отзывается до close. Собственный `sentry-crash`
останавливается через pidfd с проверками UID и принадлежности очереди;
предусмотрена очистка прежнего Crashpad. Чужие процессы/очереди не затрагиваются.

**Приёмка:** 18-шаговый lifecycle, разрешённое восстановление Dart/native,
revoke/discard, in-flight cancellation, restart и изоляция аккаунтов.
15-минутный retry Dart без restart и отдельные native-сценарии прошли в Ubuntu CI.
После native init возвращается `restartRequired`; новый процесс не отправляет
отозванные данные даже при `preservePreviousReports:true`.

**Свидетельства:** [протокол](../linux-preparation.md),
`build/linux-final-acceptance/ci-evidence.json` и `acceptance-summary.json`,
[CI 40093674274](https://github.com/KonstantenKomkov/apptracer_flutter/actions/runs/40093674274).
Требуются Linux x64, kernel ≥5.3 и доступный `/proc`; уже принятые сервером
данные не отзываются. HTTP 5xx отбрасываются native SDK, проверенный retry
относится к сетевому обрыву. Windows/Аврора остаются в [№8](development_v1.md#task-8).

<a id="task-10-ubuntu"></a>

## П. 10.Ubuntu. Пример, release CI и артефакты

**Завершено 24 октября 2026 в рамках №13.**
[`linux.yml`](../../.github/workflows/linux.yml) собирает Ubuntu 22.04 x64 release
на Flutter 3.47.4, запускает перенесённый bundle под Xvfb, выполняет analyze,
unit/widget/Python-проверки и **21 release-сценарий**, включая 15-минутный retry,
consent/clear, grouping, native crash и отсутствующие/чужие карты символов.
Локальное восстановление Dart/native исходных строк — отдельные шаги CI.
Живые ingest/upload credentials не требуются.

**Свидетельства:** [успешный CI 40093674274](https://github.com/KonstantenKomkov/apptracer_flutter/actions/runs/40093674274)
на `04569a097380545a7f9a14aeee1e812c207d13c1`; сохранённые статусы и сценарии —
`build/linux-final-acceptance/ci-runs.json` / `ci-evidence.json`.
Артефакт `ubuntu-22.04-x64-preparation`, ID `12560780565`, содержит bundle,
символы, lockfile, toolchain и отчёты; срок хранения до 07.11.2026.
[Протокол](../linux-preparation.md) содержит локальные команды, результаты чистой
VM без toolchain и отдельные границы WSL2. Общий CI, Windows и два macOS workflow
на том же commit успешны по сохранённым результатам.

Windows lifecycle, Аврора и окончательная сверка общих инструкций остаются
в [№10](development_v1.md#task-10). Это не новая live-приёмка и не публикация.

<a id="task-11-ubuntu-live"></a>
<a id="task-11-ubuntu"></a>

## П. 11.Ubuntu-live. Проверенная live-серия в Tracer

**Завершено 24 октября 2026 для Ubuntu 22.04.5 x64 VM в рамках №13.**
Подзадача фиксирует проверенные live-сценарии, а не все общие критерии №11.
В трёх Dart-пробах подтверждены исходные строки `main.dart:45/55/64`, userId,
ключ запуска и breadcrumb. Native Flutter runner SIGSEGV доставлен с исходными
кадрами, в том числе `my_application.cc:21`; это отдельная crash-проба.

Финальная серия `linux-final-20261024-1223-a7e30a`: восемь неизменённых SDK
envelopes получили HTTP 200, без дублей и pending queue после успешной доставки.
В консоли проверены две группы с 3/1 событиями и 2/1 пользователями, новый
аккаунт после clear/restart, его Dart/native события и breadcrumb без старого
аккаунта. OS/device metadata видны в Other/Context. Native source frames и
пользовательские поля проверены в карточке события.

**Свидетельства:** [полный протокол и event IDs](../linux-preparation.md),
`build/linux-final-acceptance/acceptance-summary.json`, receipts/UIA-снимки
в том же каталоге и `build/tracer-console-audit/`.

**Дополнение после внешней приёмки:** release-фильтрация, отсутствие дублей
и лишних SDK telemetry items проверены на двух внешних потребителях, в том
числе на чистой VM. Обновлены `status.md` и `platform-matrix.md`; crash-free
не заявляется, unhandled Dart не выдаётся за падение процесса. Таким образом,
Ubuntu-объём №11 закрыт совокупностью live №13 и VM/CI/runtime-протоколов.
[Дополнительный протокол](../ubuntu-consumer-acceptance.md).

**Границы принятого результата:** offline/revoke/in-flight приняты отдельными VM/CI-пробами,
а не всеми сценариями через live endpoint. Crash-free не заявляется. Сервисные
OS/device widgets, Environment filter C/C++ и подпись `Stacktrace not available`
остаются ограничениями. Расширенные macOS-критерии и Windows/Аврора остаются
в [№11](development_v1.md#task-11).

<a id="task-5-windows-native"></a>

## П. 5.Windows-native. PDB и локальная символизация нативного падения

**Завершено 23 октября 2026.** Самостоятельная локальная подзадача №5.
Live-символизация в Tracer и Windows Dart AOT остаются открытыми.

**Критерий и результат:** точная Windows x64 release-сборка/PDB сопоставлена
с native minidump по GUID/age, сформировано локальное дерево Breakpad.
В двух сценариях (online и повторная отправка сохранённого дампа после HTTP 503)
верхний кадр восстановлен до `(anonymous namespace)::ApptracerNativeCrashProbe()`,
`flutter_window.cpp:16`. Кадр получен из crash context (`trust=context`), а не
сканированием стека. Тестовый runner теперь падает в собственной noinline-функции.

**Проверки:** 14 host Python-тестов; реальная Windows release-сборка и
disabled/deferred/smoke в [CI 40009549554](https://github.com/KonstantenKomkov/apptracer_flutter/actions/runs/40009549554);
crash/restart, offline-restart, проверка символов и сохранение полного артефакта
в [CI 40010387576](https://github.com/KonstantenKomkov/apptracer_flutter/actions/runs/40010387576).
Реализация: `1a0d6ab`, закрепление отдельных symbol tools — `d0c1ebf`,
источник crash context — `1657514`. Отдельное ревью и исправления выполнены.

**Артефакты и ограничения:** `windows-native-evidence` содержит minidumps только
собственных тестовых запусков, EXE/PDB, symbol tree и JSON стеков; хранение CI —
14 дней. Инструменты Mozilla dump_syms 2.3.9 / rust-minidump 0.27.0 загружаются
из официальных releases с проверкой SHA-256. Symbol servers и реальные Tracer
credentials не используются. Полная расшифровка системных/Flutter кадров не
заявляется. [Протокол и команды](../windows-symbols-acceptance.md).
Общий №5, Windows stop/clear №8 и сквозная приёмка №11 не закрыты.

<a id="task-5-macos-dart"></a>

## П. 5.macOS-Dart. Локальная символизация обфусцированного Dart AOT

**Завершено 23 октября 2026.** Самостоятельная локальная подзадача №5;
Windows и live AOT-приёмка в Tracer остаются открытыми.

**Критерий и результат:** отдельный obfuscated release отправил ровно три
handled/FlutterError/async события в loopback. Совпадение UUID исходного стека,
SDK debug image, `App.framework` и `.symbols` проверено; первые кадры
восстановлены до функций и `main.dart:45/55/64`. Добавлены инструмент
`tool/symbolize_macos_dart.py`, полный проверочный сценарий и отдельный CI.
Артефакт содержит исходные стеки, символы arm64/x86_64, ZIP точного приложения,
SHA-256/UUID и JSON отчёт. Runtime принят на macOS 27 arm64; x86_64 только собран.

**Проверки:** release build, реальный запуск после переноса приложения,
10 Python-тестов (включая новые проверки чужих/отсутствующих символов и
повреждённых адресов), отдельное ревью изменений. Значения DSN/токенов не нужны.
[Протокол и команды](../macos-dart-symbols-acceptance.md).
Реализация: `e76bf55`; [CI 40007734317](https://github.com/KonstantenKomkov/apptracer_flutter/actions/runs/40007734317)
также успешно прошёл сборку, расшифровку трёх реальных событий и сохранение
артефакта на macOS 15 arm64.

**Ограничение:** Flutter 3.47.4 / native_stack_traces 0.6.1 не расшифровал эти
стеки (`Cannot locate isolate instructions section in snapshot`); используется
проверенный `atos` по virtual PCs с предварительной проверкой UUID. Исходный
стек не переписывается. Новых проверок серверной native macOS символизации
не проводилось; принятое ограничение сохраняется. Общий №5 не закрыт.

<a id="task-2"></a>

## П. 2. Общий адаптер официального Sentry SDK для desktop

**Завершено 23 октября 2026.** Реализован отдельный optional пакет
[`apptracer_flutter_desktop`](../../packages/apptracer_flutter_desktop/README.md)
на официальных `sentry_flutter 9.30.1` / `sentry 9.30.1`. Основная реализация —
`dd26f96`; последующие lifecycle-проверки — `a373234`, Windows-регистрация и
защита default policy — `b6ccc5b`. Пакет экспериментальный и не опубликован.

**Результат:** единый владелец SDK, конфигурация DSN/release/environment/dist,
преобразование `TracerEvent`, severity/fatal, исходного Dart-стека, breadcrumbs,
ключей, userId и fingerprint/issueKey. `Tracer` сохраняет appRunner, зону и
Dart/Flutter-перехватчики; вторые перехватчики не устанавливаются. Фильтрованные
данные не восстанавливаются из Scope. Пустой/неверный DSN не запускает SDK,
ошибка native init не препятствует запуску приложения; чужой SDK не перехватывается.

Включён явный список необходимых integrations; автоматические sessions,
performance, profiling, replay, logs/metrics, screenshots и лишние breadcrumbs
отключены. Граница фильтрации native crash описана: Dart `beforeSend` не является
нативным фильтром. Старый `apptracer_flutter_sentry` сохранён отдельно, переход
на новый пакет документирован, одновременное использование запрещено.
Основной dependency graph Android/iOS/Web не изменён; пример desktop изолирован.

**Проверки и свидетельства:**

- Analyze, 10 тестов desktop-адаптера и тест примера; в исходной проверке №2/4 —
  80 регрессионных тестов основного пакета и сборка существующего iOS example
  для симулятора. [Протокол №4](../macos-local-acceptance.md).
- Тесты используют официальный SDK: сериализацию и Scope merge, redaction,
  отсутствие лишних обработчиков, invalid DSN, init/close failure, отмену старта,
  Unicode/AOT raw stack, удаление user/key и запрет записи при незавершённом init.
- В C/C++-проекте Test подтверждена live-доставка через SDK с DSN Tracer:
  две серии handled/FlutterError/async и два native SIGABRT, всего 8 новых событий
  без дублей/потерь. Агент самостоятельно сверил пары в консоли; подтверждены
  группировка и поля. [Протокол и event IDs](../macos-lifecycle-acceptance.md).
- Windows x64: [CI 39994523733](https://github.com/KonstantenKomkov/apptracer_flutter/actions/runs/39994523733)
  прошёл release build, disabled/deferred и три Dart-события в loopback;
  [native-протокол](../windows-native-acceptance.md) подтверждает minidump/restart
  и сохранение дампа после HTTP 503. Это дополнительная проверка общего адаптера,
  а не подтверждение live Tracer на Windows.

**Граница закрытия:** завершён общий адаптер SDK по критерию №2 ниже.
Первоначальная отметка «не архивируется» относилась к более раннему состоянию
проверок; macOS lifecycle и повторная live-серия с тех пор пройдены.
Платформенные stop/clear, очистка очереди и запрет replay остаются отдельной
[№8](development_v1.md#task-8); Windows пока возвращает `unsupported` для default
policy удаления старых отчётов и native purge. Полная приёмка всех платформ —
[№11](development_v1.md#task-11), символизация — [№5](development_v1.md#task-5),
совместимость минимальных SDK и выпуск — №10/12. Подключение optional пакета в
общий mobile/desktop consumer добавляет транзитивные Sentry-зависимости и требует
отдельной проверки; это не изменение основного mobile dependency graph.
Закрытие №2 не объявляет Windows/Аврору поддержанными и не закрывает №1 или №8.

**Контекст.** `apptracer_flutter_sentry` — собственная реализация протокола без зависимости
на официальный SDK. Нужен адаптер между `TracerPlatform` и SDK, с единым управлением ошибками.

**Исходный объём работ (выполнен).**

1. Реализовать адаптер официального SDK в согласованной в №1 структуре пакетов;
   определить судьбу старого транспорта и путь перехода для его git-потребителей.
2. Добавить явную конфигурацию Sentry DSN, release, environment и build/dist при необходимости.
   Не смешивать DSN с нативным app token; неверная или пустая конфигурация оставляет сбор выключенным.
3. Отобразить `TracerEvent`, severity/fatal, исходный Dart-стек, breadcrumbs, ключи,
   userId и issueKey в API SDK. Проверить группировку и отображение полей в №11.
4. Назначить одного владельца Dart-перехватчиков и зоны: исключить повторный `appRunner`,
   двойные события и обход `beforeSend`/`beforeBreadcrumb`. Для нативных событий отдельно
   определить доступную фильтрацию: Dart callback не гарантирован при падении процесса.
5. Не включать лишние автоматические интеграции SDK. Проверить отсутствие отправки
   диагностических событий в другой проект или endpoint при штатной конфигурации Tracer.
6. Проверить преобразование событий и отказ инициализации тестами через границу адаптера;
   не подменять проверку официального SDK тестами старого сборщика envelopes.

**Критерий приёмки.** Событие проходит через официальный SDK с DSN Tracer;
адаптер сохраняет публичные гарантии, обработчики не дублируются, ошибки запуска
не мешают приложению. Настройки сторонних платформ не меняются неявно.

<a id="task-4"></a>

## П. 4. Подключить macOS

**Завершено 23 октября 2026.** Проверен runner на macOS 27.0.1 arm64:
release `.app`, официальный Sentry SDK, sandbox network.client, запуск вне IDE
и checkout, включая путь с пробелами/кириллицей. Target — macOS 12.0;
запуск на 12.0 и x86_64 не проверялся и не объявляется поддержанным.

Реализация: `caa6def` (runner/регистрация/пример/приёмник), адаптер — `dd26f96`.
[Полный протокол](../macos-local-acceptance.md) содержит версии SDK, SHA-256
бинарника, команды, локальные event IDs и метки live-запусков.

**Исходная задача:** добавить runner и регистрацию, настроить Apple-зависимости,
минимальную ОС и sandbox, проверить Dart/Flutter/async/native ошибки и restart
без отладчика на заявленных архитектурах, сохранить существующую iOS-интеграцию.

**Критерий приёмки:** release-приложение macOS отправляет события в Tracer через SDK,
работает с принятой конфигурацией sandbox, а существующая iOS-интеграция собирается.
Нативный crash и символизация подтверждаются отдельно от Dart-событий.

**Проверки и результат:**

- Release build, анализ, 6 SDK-тестов, UI-тест native crash confirmation,
  80 регрессионных тестов основного пакета; локальные smoke/disabled/deferred/
  native-crash сценарии. Повторный обзор протокола и diff перед закрытием.
- Пользователь подтвердил три Dart/Flutter/async отчёта в Tracer версии 1.0.0,
  без дублей в первом запуске; все 17 кадров совпали с SDK envelopes.
- В FlutterError подтверждены userId, точный ключ запуска, исходный Context
  и breadcrumb с категорией, уровнем и данными.
- Нативный SIGABRT завершил процесс, последующий запуск успешно включил SDK;
  пользователь подтвердил отчёт `SIGABRT / Signal 6, Code 0` со стеком до `abort`.
- Существующий iOS example собран для симулятора без Sentry в его plugins/frameworks;
  автоматические миграции тулчейна не включены в изменения iOS-исходников.

**Ограничения:** закрыта задача подключения runner и доставки, а не вся поддержка
macOS. Native-файлы/строки в Tracer пока `<unknown>` (символизация №5); поля
native-карточки и расширенные сценарии — №11. Stop/purge/offline/account switch —
№8, до их приёмки пакет экспериментальный. Distribution signing, macOS x86_64,
минимальная ОС, release/runtime iOS не подтверждены. Windows/Аврора остаются
в активном плане. На момент приёмки №4 прогресс №2 ещё не был закрыт;
его самостоятельное завершение зафиксировано [выше](#task-2).

**Позднейшее уточнение конфигурации:** название первого проекта MacOS не означало
тип macOS; пользователь сообщил о вероятном выборе Android. Результат №4 относится
к runner и доказанной доставке через SDK. После создания C/C++-проекта `Test`
повторная live-приёмка ведётся в №5/11; результаты старого проекта на него
автоматически не переносятся.

<a id="task-10-macos"></a>

## П. 10.macOS. Пример, сборка, CI и общие регрессии

**Завершено 23 октября 2026.** Самостоятельная macOS-подзадача исходного №10;
общий пункт №10 продолжает учитывать Windows и Аврору.

**Объём и критерий приёмки:** воспроизводимая release-сборка macOS-примера,
анализ и тесты, реальные loopback/lifecycle-сценарии без рабочих credentials,
сохранение сборки/символов с идентификаторами и регрессии существующих пакетов.

**Результат:** добавлен отдельный
[`macos.yml`](../../.github/workflows/macos.yml): Flutter 3.47.4,
macOS 15 arm64, анализ/тесты адаптера и примера, Swift storage/session tests,
release build, четыре loopback-сценария и 55 lifecycle-шагов. Артефакт содержит
ZIP с исполняемыми файлами и dSYM, SHA-256/UUID, версии инструментов и JSON
проверок; живые ключи не нужны. Те же проверки локально прошли на macOS 27
arm64. [Hosted run 39994869570](https://github.com/KonstantenKomkov/apptracer_flutter/actions/runs/39994869570)
успешен, включая runtime и загрузку артефакта. Анализ/регрессии семи общих и
существующих платформенных пакетов прошли локально (175 passed, включая отдельный
запуск browser-only fixture в Chrome). [Подробный протокол](../macos-ci-consumer-acceptance.md).
Это не новая live-приёмка Tracer и не подтверждение Intel.

**Реализация и свидетельства:** `cc7fc12` — workflow; `ca23fc2` — код полной
проверки. [CI 40003260512](https://github.com/KonstantenKomkov/apptracer_flutter/actions/runs/40003260512)
завершился успешно, артефакт `macos-arm64-acceptance` сохранён на 14 дней.
[Протокол](../macos-ci-consumer-acceptance.md) содержит результаты и границы.

**Ограничения:** проверены macOS 15/27 arm64; это не приёмка Intel, всех старых
версий macOS или новая live-серия Tracer. Windows/Аврора и общая готовность примеров
остаются в [№10](development_v1.md#task-10), live-приёмка — в №11.

<a id="task-12-macos"></a>

## П. 12.macOS. Внешний потребитель, упаковка и миграция

**Завершено 23 октября 2026.** Самостоятельная macOS-подзадача исходного №12;
общий выпуск всех платформ этим результатом не закрывается.

**Объём и критерий приёмки:** изолированный внешний macOS-потребитель с
опубликованными общими зависимостями без монорепозиторных overrides; release
build и реальное событие через автоматически зарегистрированный адаптер;
проверка состава пакета и staged dry-run, документация установки, перехода,
данных SDK и ограничений lifecycle. Публикация в этот объём не входит.

**Результат:** внешний release-потребитель собран из
изолированного desktop export без overrides. Facade 0.2.1, interface 0.2.0 и
все публичные sibling-пакеты разрешены с pub.dev; одна локальная ошибка с
userId/key/breadcrumb подтверждает автоматическую регистрацию адаптера.
Добавлен воспроизводимый `tool/check_macos_consumer.py` и шаг CI.
Staged publish dry-run допускает только одно задокументированное предупреждение
о точном pin sentry_flutter 9.30.1; публикация не выполнялась, в репозитории
остаётся `publish_to: none`. Обновлены RU/EN README, privacy, publishing и
[миграция](../desktop-migration.md). Это path-consumer, не проверка опубликованной
desktop-версии.
Проверка внешнего consumer также прошла на macOS 15 arm64 hosted runner:
[CI 40003260512](https://github.com/KonstantenKomkov/apptracer_flutter/actions/runs/40003260512),
код `ca23fc2`.

**Реализация:** `0f12b71`; полный hosted workflow проверен на `ca23fc2`.
[Протокол](../macos-ci-consumer-acceptance.md) фиксирует версии зависимостей,
локальные/CI результаты, артефакты и команды повторения. [Publishing guide](../publishing.md)
разделяет подготовку кандидата и фактический выпуск.

**Ограничения:** desktop-пакет остаётся `0.1.0-dev.1`, `publish_to: none`.
Единственное разрешённое предупреждение dry-run относится к намеренному
точному pin SDK; это не результат «без предупреждений». Проверена установка
из изолированной path-копии, не опубликованной desktop-версии. Финальные версии,
общий комплект Windows/Авроры и прочие критерии остаются в
[№12](development_v1.md#task-12); публикация — отдельное действие.

<a id="task-13"></a>

## П. 13. Подключить Ubuntu/Linux

**Завершено 24 октября 2026 для Ubuntu 22.04.5 x86_64 VM.** Реализация и
приёмка выполнены самостоятельно по поручению пользователя. Общая поддержка
всех Linux-дистрибутивов, архитектур и графических окружений не заявляется.

**Результат:** optional desktop-адаптер регистрируется на Linux и использует
официальные Sentry Flutter 9.30.1 / native 0.16.6. Backend `native` отправляет
SDK envelope со стеком и minidump через поддерживаемый Tracer endpoint.
Очередь сохраняется вне установки; consent/stop/clear, restart-required,
отмена собственных uploader и изоляция аккаунтов проверены. До согласия
SDK/очередь/метаданные не запускаются. Пример работает вне checkout на VM
без Flutter, компилятора и Java.

Native-кадры восстанавливаются в crash daemon по точным Breakpad-картам;
Dart AOT — перед SDK-сериализацией по отдельной компактной карте с совпадающим
build ID. В Tracer подтверждены main.dart:45/55/64 и my_application.cc:21,
пользователь/ключи/логи. FlutterError сохраняет имя после обфускации.
Группировка реальных событий даёт 3/1 для двух fingerprint; поиск нового
аккаунта показывает только его Dart/native события. Linux OS/device metadata
передаются после согласия и видны в Other/Context.

**Проверки:** 82 facade, 22 desktop (+2 macOS skip), 1 widget, 22 Python;
14 сценариев чистой VM. На code commit `04569a097380545a7f9a14aeee1e812c207d13c1`
[Ubuntu CI 40093674274](https://github.com/KonstantenKomkov/apptracer_flutter/actions/runs/40093674274)
прошёл все 21 release-сценарий, включая 15-минутный online retry, негативные
карты и локальную символизацию. Общий CI, Windows и оба macOS workflows также
зелёные. Код доступен в [PR #2](https://github.com/KonstantenKomkov/apptracer_flutter/pull/2);
main не изменялась, пакеты не публиковались.

**Артефакты и ограничения:** точные SHA/build ID, восемь live HTTP 200 receipts,
консольные проверки и команды сохранены в [протоколе](../linux-preparation.md).
Компактная Dart-карта раскрывает имена/пути и ослабляет обфускацию; есть opt-out.
Кадры без карт остаются unknown. Tracer C/C++ сохраняет подпись
`Stacktrace not available` при наличии исходных кадров и не заполняет свои
OS/device widgets из этих contexts; Environment filter также не заявлен для
C/C++. Это открытые ограничения сервиса, а не исправленные возможности SDK.
Физический компьютер, Wayland, ARM64, другие дистрибутивы и Аврора не проверены.
Общие №5/8/10/11/12 и публикация остаются за рамками закрытия №13.

<a id="task-11-windows"></a>

## П. 11.Windows. Локальная и live-приёмка

**Завершено 24 октября 2026 в области Windows 11 x64.** Все 24 локальных
release-сценария прошли, включая offline/retry/revoke/in-flight и clear/restart.
Восемь событий серии windows-20261024-165633 приняты существующим C/C++ Test:
handled/FlutterError/async, native access violation, группировка и новая учётная
запись после очистки. В консоли проверены точные Dart/native исходные строки,
поля native/handled, run keys последних FlutterError/async, две группы 3/2 и 1/1.
Account isolation после clear дополнительно проверена по SDK envelopes и
локальному lifecycle. Два external consumer проверили фильтрацию/дедупликацию.

[Протокол](../windows-local-acceptance.md) разделяет live, локальный receiver,
client-side symbolication и ограничения Tracer UI. Crash-free/sessions не заявлены.
Текущий remote CI и чистая Windows 11 x64 VM без toolchain также прошли.
Другие версии/архитектуры
и публикация не выданы за выполненные проверки.

<a id="task-android-13"></a>

## Android П. 13. Аудит SDK и Gradle-плагина 1.6.1

**Завершено 10 ноября 2026.** Номер сохранён из Android-плана; это отдельная
задача от общего №13 Ubuntu. [Аудит](../android-sdk-1.6.1.md),
[48 артефактов с URL/SHA-256](../android-sdk-1.6.1-artifacts.json).

Проверены BOM (16 модулей), marker/implementation, Maven Central и
транзитивный граф crash/native/heap/disk; независимый Gradle resolver прошёл
с Google/Central, без VK. Минимальный Android assembleDebug прошёл на
Gradle 8.12 / AGP 8.9.1 / Kotlin 2.1.0 / JDK 21 / compileSdk 35, без загрузок.
JVM-проверки очередей, endpoint, буферов, fatal handler, файлов и reflection
прошли на 1.6.1 с адаптированными тестовыми копиями. Выполнено отдельное
ревью байткода, отчёта и контрольных сумм.

Решение: 1.6.1 допустим для точечного расширения allowlist в №14; 1.4.0/1.5.2
сохраняются. `enable()` только снимает runtime-флаг: после полного stop/clear
остаётся `restartRequired`. Build-time disable и deferred-инициализация
не обходятся. DSL — `uploadMapping`, builder — `HeapDumpConfiguration`;
heap runNow синхронно создаёт дамп и требует вызова вне UI. Предположение
№16 уточнено. Полный Flutter/R8, чистый кеш, device/live, ANR после enable
и конфигурационный кеш не объявлены проверенными.

**Исходный объём и приёмка:**

**Сделать.** Проверить состав BOM, координаты и POM SDK, plugin marker,
реализацию Gradle-плагина и транзитивные зависимости в Maven Central. Сверить
фактические сигнатуры новых API и DSL mappings с анонсом. Зафиксировать
совместимость с используемыми Gradle/AGP/Kotlin, minSdk и compileSdk.

Сравнить с аудитом 1.5.2 внутренние API, initializers, executors, очереди,
хранилища, fatal handler, ANR/tombstone и native writer, используемые адаптером.
Проверить, что именно восстанавливает `enable` после `disable`, и что остаётся
невосстановимым после нашей очистки. Определить политику поддержки 1.4.0/1.5.2.

**Приёмка.** Сохранён `docs/android-sdk-1.6.1.md` с координатами, контрольными
суммами проверенных артефактов, совместимостью и ограничениями. Есть решение,
какие сценарии поддерживают повторное включение. Расширение списка допустимых
версий обосновано аудитом, а не только номером релиза.

<a id="task-android-14"></a>

## Android П. 14. Обновление зависимостей и переход на Maven Central

**Завершено 10 ноября 2026.** `compileOnly`/тесты Android-пакета, BOM и
Gradle-плагин примера обновлены до 1.6.1. Удалены три объявления VK-репозитория.
Allowlist и проверочные хеши расширены по аудиту №13; 1.4.0/1.5.2 сохранены.
Consumer R8 rules проверены без добавления новых keep-директив. Опциональные
HeapDumps/DiskUsage не включены. [Протокол](../android-sdk-1.6.1.md#dependency-migration-android-14),
[toolchain, SHA-256 APK и состав](../android-sdk-1.6.1-builds.json).

Проверки: 24 Android JUnit и 2 Flutter channel-теста, analyze; JVM-скрипты
очередей/endpoint/буферов/fatal на всех трёх SDK; оптимизация R8 classfile с
reflection и без SDK. Две чистые release/R8 APK собраны в отдельном изначально
пустом Gradle Maven-кеше, без VK и живых загрузок. После исправления генерации
release-регистратора Flutter прогоны повторены в том же изолированном кеше.
В DEX с SDK — 60 классов Tracer; без SDK — 0, native-библиотека отсутствует.
Сохранены 12 проверенных reflection-имён. Задачи mappings/native upload SKIPPED.

Добавлен `tool/check_android_sdk161.sh --fresh-cache` и проверочный init script.
RU/EN Android README описывают Central и отдельную настройку legacy SDK.
Выполнено отдельное ревью изменений и артефактов; исправлена инлайнизация
версии SDK в тестовой fixture и порядок генерации release-регистратора.
Устройства, доставка, `enable`, новый выпуск и CI config-cache этим пунктом
не закрываются. Версии пакетов не повышены; публикация не выполнялась.

**Исходный объём и приёмка:**

**Сделать.** Обновить `compileOnly`/`testImplementation` Android-пакета,
BOM в `example/android/app/tracer.gradle` и версию плагина в
`example/android/settings.gradle.kts` до 1.6.1. Обновить проверки версии и
инструменты `tool/check_sdk140*` согласно №13; проверить consumer R8 rules.

Настроить Maven Central для SDK и разрешения Gradle-плагина. Убрать обязательный
репозиторий VK для 1.6.1 после проверки полного графа зависимостей. Если старым
поддерживаемым версиям нужен VK, описать отдельную настройку для них. Проверить
сборку с изолированным Gradle cache и без VK во всех конфигурациях репозиториев,
чтобы локально сохранённые артефакты не скрыли недостающую публикацию.

**Приёмка.** SDK, BOM, plugin marker, реализация плагина и транзитивные зависимости
разрешаются без VK; прочие репозитории Android/Flutter остаются по необходимости.
Проходят Android unit-тесты и release/R8-сборки с SDK и без него. Пакет сохраняет
`compileOnly`; старые поддерживаемые версии либо проверены, либо ограничение
совместимости явно включено в миграцию.

<a id="task-android-15"></a>

## Android П. 15. Повторное включение через Tracer.enable

**Завершено 10 ноября 2026.** `startCollection` восстанавливает обычную
runtime-паузу уже инициализированного SDK 1.6.1 в automatic/deferred, проверяя
фактическое состояние, build/configuration gates и версию. Устаревший Dart-кеш
больше не мешает возобновлению; конкурирующий stop отменяет start. Полный
управляемый stop/clear остаётся `restartRequired/native_runtime_retired`.
Очистка и её ошибки не обходятся. 1.4.0/1.5.2 не вызывают новый API.

[Протокол](../android-sdk-1.6.1.md#runtime-enable-implementation-android-15),
[SHA-256 APK и результаты](../android-sdk-1.6.1-runtime.json).
31 Android JUnit, 84 facade Flutter, 2 channel-теста, analyze, R8 с/без SDK
и проверки связывания со всеми тремя SDK прошли. На minified release/API 35
прошли cold deferred, два режима disable/enable, build-disabled, missing SDK,
ошибки первоначальной/последующей очистки, in-flight и account A → новый
процесс → account B. По одному handled-event до/после enable; событие во время
паузы отсутствует. После stop нет новых запросов; deferred-файлы удалены.
Данные A не появились у B вопреки `preservePreviousReports`.

Отдельное ревью исправило проверку конфигурации до enable и обработку ошибки
host logger; ошибки/очистка остаются fail-closed. Автоматические изменения
Flutter migrator исключены. Automatic legacy stop не заявлен как purge;
ANR/native recovery и Tracer live/symbolication остаются №21.

**Исходный объём и приёмка:**

**Сделать.** Связать новый нативный API с существующим `startCollection` там,
где аудит подтверждает восстановление SDK. Обновить определение фактического
состояния в automatic/deferred режимах и защитить вызов на старых SDK.
Не добавлять публичный Dart `enable` только ради копирования имени native API.

Проверить цикл disable → enable, повторные вызовы, конкурирующие start/stop,
запуск до завершения очистки и смену пользователя. Отдельно проверить полный
`stopCollection` с отзывом исполнителей и удалением данных: либо восстановить
все необходимые компоненты с доказанными гарантиями, либо сохранить
`restartRequired` с конкретной причиной. Ошибка очистки не разрешает сбор.

**Приёмка.** Для runtime disable восстановление подтверждено новыми событиями
без дублей. При build-time disable и отсутствии SDK не возникает ложного
`enabled` и не начинается инициализация. До разрешённого deferred-старта нет
сбора; после отзыва старые данные не отправляются при новом старте или рестарте.
JVM/channel-тесты и release-проверка на устройстве покрывают заявленные пути.

<a id="task-android-16"></a>

## Android П. 16. Проверка HeapDumps.runNow и DiskUsage.runNow

**Завершено 10 ноября 2026 с зафиксированными ограничениями SDK.** Добавлены
отдельный native flavor `diagnostics`, host-конфигурация и воспроизводимый
`tool/check_android_diagnostics.py`. Обычные зависимости и публичный Dart API
не расширены. Совмещение с deferred запрещено сборкой; production allowlist
initializers также не допускает эти модули.

[Протокол](../android-sdk-1.6.1-diagnostics.md),
[APK SHA-256 / WorkSpecs / HTTP evidence](../android-sdk-1.6.1-diagnostics.json).
На release/R8 API 35 без сети/зарядки выполнились два disk-задания и одна
heap/shrink-последовательность из двух одновременных запросов. Разовые задания,
включая upload, не требуют сети/зарядки. Периодический disk сохранил idle,
unmetered и battery-not-low. После восстановления сети новые samples доставлены
локальному sink: два DISK_USAGE и один HEAP_DUMP. Raw payloads не сохранены.

Обнаруженные ограничения: фоновый heap dump всё равно дал VM/UI-паузы
3934/4523 мс; отсутствие пауз не заявляется. Offline sample uploader удалил
файлы при сетевой ошибке и вернул SUCCEEDED — это не успешная доставка и не
гарантия retry. Проверено закрытие admission до разрешения/после отзыва, но
WorkManager cleanup/in-flight revocation не обеспечены; deferred явно исключён.
Выполнено отдельное ревью: приёмка проверяет HTTP тела/feature, а не только
WorkManager status; тестовый disk threshold снижен для гарантированного sample.
Обычная no-SDK release-сборка прошла; default SDK dependency graph не содержит
heap/disk/work-runtime; несовместимое сочетание флагов отклоняется. Mapping и
native upload при сборках SKIPPED. Tracer live остаётся №21.

**Исходный объём и приёмка:**

**Сделать.** Подготовить отдельную нативную конфигурацию примера для опциональных
модулей. Проверить оба `runNow` при отключённой зарядке и без сети: у создаваемых
воркеров нет требований сети/зарядки, постановка WorkManager асинхронная.
По аудиту №13 `HeapDumps.runNow(tag)` синхронно создаёт hprof: host-обёртка
должна вызывать его вне UI-потока; не обещать отсутствие VM-пауз при дампе.
Отделить выполнение диагностики от последующей доставки её результата.

Проверить отсутствие блокировки UI, поведение повторных запросов и запрет
диагностики до разрешения/после отзыва. Аудировать WorkManager-задачи этих
модулей: управляемые исполнители crash-модуля могут не контролировать их.
Не распространять изменение `runNow` на периодические задачи без проверки.

**Приёмка.** Для каждого метода есть проверка constraints и runtime-протокол
без зарядки/сети; доставка проверена отдельно после восстановления сети.
Нет обещания мгновенного или синхронного завершения: запуск зависит от Android.
Если отзыв/очистка этих модулей не обеспечены, они явно исключены из
поддерживаемого deferred-режима и не подключены к нему по умолчанию.

<a id="task-android-17"></a>

## Android П. 17. Ленивое включение HeapDumps

**Завершено 10 ноября 2026.** Опциональный host `HasTracerConfiguration`
использует `HeapDumpConfiguration.Builder.provideEnabled` с атомарным решением
и глобальным запретом SDK. Builder не вычисляет решение; переключение значения
не запускает диагностику. Default graph и поддержка deferred не расширены.

[Семантика и ограничения](../android-sdk-1.6.1-diagnostics.md#lazy-heap-decision-android-17),
[проверки и SHA-256](../android-sdk-1.6.1-provider.json).
Пять JVM-тестов реального SDK подтвердили момент/частоту чтения, поток,
false/true после создания builder, Exception/null → false, Error наружу,
приоритет последнего setter и независимость построенной конфигурации, владение
конфигурацией custom host и приоритет глобального запрета. Release/R8 API 35
в offline/online: 0 чтений до использования, 2 чтения на diagnostics-runNow,
1 dump из 2 вызовов. Локальная доставка двух disk и одного heap sample повторно
подтверждена. Отдельное ревью не выявило обхода общего admission или добавления
опциональных зависимостей по умолчанию. WorkManager purge и live остаются вне
этого результата; изменение провайдера не отменяет уже начатый dump/upload.

**Исходный объём и приёмка:**

**Сделать.** Добавить нативный пример `HeapDumpsConfiguration.Builder.provideEnabled`
в host-конфигурации опционального модуля. Проверить момент, поток и частоту
вызова провайдера, обработку исключений и совместимость с обычным `enabled`.
Не считать ленивый провайдер динамической подпиской на изменения значения.

Проверить false/true и решение, полученное после создания builder, но до
фактического чтения провайдера. Согласовать момент чтения с deferred-стартом;
провайдер не должен обходить общий запрет сбора. Проверить custom
`HasTracerConfiguration`, которому принадлежит конфигурация SDK.

**Приёмка.** Пример показывает отложенное решение без раннего вычисления;
тесты фиксируют фактическую семантику провайдера. Документированы границы
изменения значения после инициализации. HeapDumps остаётся опциональным.

<a id="task-android-18"></a>

## Android П. 18. Управление mappings и генерацией buildUuid

**Завершено 10 ноября 2026.** В примере независимые strict Boolean настройки
`tracer.uploadMapping` и `tracer.uploadNativeSymbols`, обе по умолчанию true.
App token обязателен при включённом SDK; plugin token не нужен, когда обе
загрузки явно выключены. `tool/check_android_sdk161.sh` использует этот путь.

[Протокол](../android-sdk-1.6.1-gradle.md),
[хеши APK/resources/mapping и графы задач](../android-sdk-1.6.1-mappings.json).
`tool/check_android_mapping_matrix.py` выполнил 7 чистых сборок: четыре R8 ×
mapping сочетания, default flags, native-only и повтор R8/mapping-off.
UUID совпадает в generated resource и APK; ненулевой только при R8 + mappings.
В остальных случаях присутствует нулевой UUID. Upload task отсутствует при
выключенных mappings/R8; native task независим. Mapping task использует файл
своего release и зависит от R8. Включённые upload tasks заблокированы guard.

Две чистые mapping-off сборки без plugin token имеют одинаковые resources и
mapping SHA-256, но разные APK SHA-256: полной воспроизводимости не заявляем.
Негативные проверки отсутствующих токенов/невалидных флагов прошли. Обновлённый
CI helper прошёл 31 Android JUnit и SDK/no-SDK release/R8 без plugin token.
Проведено отдельное ревью defaults, проверок и no-upload guard. Live upload и
символизация остаются №21; analytics variant/config-cache — №20/19.

**Исходный объём и приёмка:**

**Сделать.** Ввести явную настройку загрузки mappings в примере, используя
подтверждённое в №13 имя DSL. Разделить управление mapping и native symbols.
Требовать plugin token только для включённых операций, которым он нужен;
сохранить проверку app token для рабочего SDK.

Проверить матрицу R8-обфускация on/off × загрузка mappings on/off. Ожидаемое
по анонсу поведение: `buildUuid` создаётся и встраивается только при включённых
обфускации и загрузке mappings. Исследовать генерируемые ресурсы, APK и граф
задач; отключённая загрузка не должна выполнять upload-запросы.

**Приёмка.** Все четыре комбинации проверены, включая значение загрузки по
умолчанию отдельно от явного false. Две чистые одинаковые сборки с отключённой
загрузкой не отличаются из-за Tracer `buildUuid`; это не объявляется доказательством
полной побайтовой воспроизводимости APK. CI может собирать SDK без plugin token,
когда обе загрузки отключены. Продакшен-конфигурация сохраняет нужные загрузки.

<a id="task-android-20"></a>

## Android П. 20. Mappings в AnalyticsEnabledApplicationVariant

**Завершено 10 ноября 2026.** Реальная обёртка AGP 8.9.1 воспроизведена
штатным `android.enableProfileJson=true`; обычный Flutter пример выдаёт
ApplicationVariantImpl. Это локальное профилирование сборки, не аналитика
приложения. Ветка public ApplicationVariant в Tracer 1.6.1 подтверждена.

[Протокол](../android-sdk-1.6.1-gradle.md#analytics-enabled-variants-android-20),
[8 APK / types / UUID / mapping hashes / graphs](../android-sdk-1.6.1-variants.json).
Добавлены минимальная fixture `tool/fixtures/android-sdk161` и runner
`tool/check_android_variants.py`. Alpha/beta содержат разные Java/Kotlin
failure-классы, оба реально обфусцируются. Для release mappings-on каждый
upload input/UUID/applicationId принадлежит своему варианту и зависит от
своего R8; SHA-256 mappings различаются. Debug не имеет mapping/upload и
использует нулевой UUID. Mappings-off оставляет R8, но удаляет upload tasks и
использует нулевой UUID. Все варианты наблюдались как реальные analytics wrappers.

Upload tasks SKIPPED, native upload выключен, живые секреты не использованы.
Выполнено отдельное ревью изоляции вариантов, файлов/UUID и границ observer.
Символизация Java/Kotlin в Tracer остаётся №21; выводов о native/Dart AOT
символах из этого исправления не делаем.

**Исходный объём и приёмка:**

**Сделать.** По коду/артефактам Gradle-плагина уточнить исправленный сценарий
`AnalyticsEnabledApplicationVariant` и воспроизвести его на совместимом AGP.
Не трактовать название внутреннего класса как новую аналитику приложения.
Если текущий пример не достигает этой ветки, подготовить минимальную fixture.

Проверить minified release, неминифицированный вариант и два различимых
варианта приложения: задача выбирает mapping именно своей сборки, корректно
связана с R8 и пропускается при отключённой загрузке. Разделить Java/Kotlin
mapping, native symbols и Dart AOT symbols.

**Приёмка.** Есть reproducer исправленной ветки и результаты для используемого
AGP. Mapping и buildUuid соответствуют выбранному варианту; нет смешивания
файлов между вариантами и ошибок после R8. Символизация Java/Kotlin в Tracer
подтверждается в №21; поддержка Dart AOT из этого исправления не выводится.

<a id="task-android-19"></a>

## Android П. 19. Регрессия Gradle configuration cache

**Завершено 10 ноября 2026 в предусмотренном native fallback; полный Flutter
assemble остаётся открытым внешним блокером.** Добавлены
`tool/check_android_configuration_cache.py` и CI job с проверенной локально
комбинацией Flutter 3.47.4 / JDK 21. Все проверки используют
`--configuration-cache --configuration-cache-problems=fail`, без clean между
парными запусками. [Протокол](../android-sdk-1.6.1-gradle.md#configuration-cache-android-19),
[результаты / хеши логов](../android-sdk-1.6.1-cache.json).

Native SDK/no-SDK assemble сохраняют и повторно используют кеш. Изменение
флага mappings в gradle.properties при неизменной команде инвалидирует кеш,
меняет UUID и корректно добавляет отключённую guard-задачу upload; четвёртый
запуск повторно использует новую конфигурацию. В самом Flutter example задачи
генерации ресурсов/Tracer manifest проходят reuse и инвалидацию по app token
с проверкой обновлённого ресурса.

Полный Flutter assemble дважды с SDK и дважды без SDK падает одинаково:
FlutterPlugin assemble action захватывает ApkVariantOutputImpl → Project,
configuration/dependency containers и Kotlin build service. Кеш discarded,
полный reuse не заявлен. [Блокер сохранён отдельно](development_android_1.6.1.md#blocker-flutter-configuration-cache).
Runner принимает только эту конкретную сигнатуру fallback, неизвестные ошибки
проваливают gate; `--require-full-flutter` проваливает и известный блокер.
Выполнено отдельное ревью проверки reuse/выходов/инвалидации и no-upload guard.
Remote CI execution не подменяется локальным прогоном; живых загрузок не было.

**Исходный объём и приёмка:**

**Сделать.** Добавить воспроизводимую проверку: два запуска одной сборочной
команды с `--configuration-cache --configuration-cache-problems=fail`, без
очистки между ними. Проверять сборку с Tracer и контрольную без него.
В Tracer-конфигурации использовать отключённые внешние загрузки из №18.

После успешного повторного использования кеша изменить значимый вход
конфигурации, например флаг mappings, и проверить корректную инвалидацию.
Убедиться, что provider-based чтение настроек и новые ветки Gradle-скриптов
совместимы с кешем. Разделить ошибки Tracer и ограничения Flutter/AGP.

**Приёмка.** Второй запуск явно сообщает reuse configuration cache; изменение
входа приводит к пересчёту и корректному результату. Команды и версии записаны,
CI проверяет этот сценарий. Если полный Flutter build блокирует чужая задача,
есть минимальный Android reproducer и отдельный открытый блокер полной сборки.


<a id="task-android-21"></a>

## Android П. 21. Сквозная приёмка SDK 1.6.1 с известным ограничением

**Принято 13 ноября 2026 по согласованному изменению границ выпуска.**
Проверки выполнены 10 ноября; новые live-прогоны этим решением не заявляются.
[Полный протокол](../android-sdk-1.6.1-acceptance.md) и
[машиночитаемые результаты](../android-sdk-1.6.1-acceptance.json).

**Результат:** SDK/BOM/Gradle plugin 1.6.1 из Maven Central проверены с Flutter
3.47.4, AGP 8.9.1, R8 8.9.32, Kotlin 2.1.0 и JDK 21 на release/R8 arm64
эмуляторе API 35. Пройдены JVM/Dart/channel-тесты, SDK/no-SDK и build-disabled
сборки, automatic/deferred, runtime pause/enable, stop/clear, offline/in-flight,
изоляция аккаунтов, recovery JVM/native/ANR и отдельные tombstone-контроли.
Финальная live-серия подтверждает доставку, поля и отсутствие дублей; Java
восстанавливается до исходного файла и строки.

**Принятое исключение:** Kotlin-класс и метод восстанавливаются, но консоль
Tracer показывает неверные файл и строку; точный mapping и локальный Retrace
дают правильные `.kt:6`. Исправление внешнего обработчика не входит в принятый
объём №21 и больше не блокирует №22/публикацию. Оно остаётся
[отдельным открытым дефектом](development_android_1.6.1.md#blocker-kotlin-symbolication).
Не скрывать его изменением probes или ожидаемого результата; документировать
ограничение и локальный Retrace в выпуске.

**Остальные границы:** физическое устройство не проверялось, native/Dart
символизация этой приёмкой не сертифицируется, полный Flutter configuration
cache остаётся внешним ограничением. Полный stop/clear требует нового процесса;
automatic legacy stop не подтверждает purge. Опциональные diagnostic workers
могут терять offline samples, heap dump может приостановить VM/UI.

**Ревью:** сверены точные APK/mapping/buildUuid и результаты протокола;
машиночитаемый итог сохраняет прежний статус и дату нового решения. Исправление
Kotlin-символизации и фактическая публикация не объявлены выполненными.


<a id="task-android-22"></a>

## Android П. 22. Документация, подготовка и выпуск SDK 1.6.1

**Завершено 13 ноября 2026.** Опубликованы `apptracer_flutter_android 0.3.0`
и `apptracer_flutter 1.1.0` из `6db9e2f`, тег выпуска `v1.1.0`.
[Запись публикации](../publishing.md#android-sdk-161--published-2026-11-13) и
[машиночитаемая квитанция](../android-sdk-1.6.1-release.json).

**Изменения:** RU/EN README фасада и Android-пакета, пример, status, platform
matrix, lifecycle и symbolication согласованы с Maven Central и SDK/BOM/Gradle
plugin 1.6.1. Описаны runtime pause/enable, неизменность build-time disable,
новый процесс после полного stop/clear, optional runNow/provideEnabled и
раздельные uploadMapping/uploadNativeSymbols. Обновлены версии/changelog и
минимальная Android-зависимость фасада. Исторический аудит 1.5.2 сохранён.

**Принятые ограничения:** внешний дефект Kotlin file/line явно описан в обоих
языках и changelog; точный mapping сохраняется для локального Retrace. Полный
Flutter configuration cache и ограничения optional diagnostics также сохранены.
Новые гарантии native/Dart-символизации или physical-device acceptance не заявлены.

**Проверки:** 137 Dart-тестов, один widget-тест примера, 31 Android JUnit,
анализ/форматирование и clean release/R8 с SDK и без него. Чистый checkout
прошёл native cache reuse/invalidation и распознал известное ограничение
Flutter assemble. Исправлены два сбоя предыдущего CI: генерация отсутствующего
Gradle wrapper до native fixture и форматирование verification-примера.
Релизный CI прошёл все 11 задач.

**Внешний consumer:** сначала проверен изолированный Android-кандидат с hosted
интерфейсом без overrides; после публикации новое приложение разрешило фасад
1.1.0 и Android 0.3.0 только из pub.dev, без path/Git/overrides. Анализ и
arm64 release-сборка прошли на Flutter 3.47.4 / JDK 21.0.10 / AGP 8.9.1 /
Kotlin 2.1.0 / Gradle 8.12, без VK Nexus. Uploads выключены, использован
placeholder app token; новых live-отчётов этот consumer не отправлял.

**Публикация и ревью:** оба финальных dry-run прошли без предупреждений и hints.
Временный override фасада использовался только до публикации Android и удалён
перед окончательной проверкой. В архивах нет overrides, env-файлов и mapping;
SHA-256 совпадают с метаданными pub.dev, все 39/118 файлов пакетов побайтно
совпадают с релизным коммитом. Проверены версия зависимостей, паритет RU/EN,
границы утверждений, ссылки и отсутствие изменений runtime-кода в подготовке.


<a id="task-23"></a>

## П. 23. Повторный сбор после logout/login и полнота API SDK

**Завершено 13 ноября 2026 в согласованных границах.** Кандидаты: фасад 1.2.0,
Android 0.4.0, platform interface 0.2.1; SDK/BOM/Gradle plugin 1.6.1.
[Протокол, таблица API и воспроизведение](../task-23-collection-lifecycle.md),
[машиночитаемые результаты](../task-23-collection-lifecycle.json).

**Реализация:** public pause/resume сохраняют текущую разрешённую сессию;
полный stop/clear отзывает работу и очищает данные. Новый явный старт после
успешной deferred-очистки восстанавливает Android runtime: создаёт новые
исполнители и SDK-хранилища, session/device ID, fatal/native writer и watchdog.
Старые исполнители остаются закрытыми; ошибка очистки и поздние callbacks
не разрешают новый сбор. Восстановление ограничено проверенной реализацией
SDK 1.6.1 и защищено проверкой версии, структуры SDK, R8 keep rules и барьером
очереди main thread. Старые SDK и automatic-mode не получают этой гарантии.

**API SDK:** добавлены `runHeapDump(tag: ...)`, `runDiskUsage()` и
`setHeapDumpEnabled(bool)` с явным host provider; модули не устанавливаются
автоматически. Проверено официальное [объявление 1.6.1](https://t.me/tracer_changelog/185):
все runtime-изменения покрыты, buildUuid/uploadMapping, configuration cache и
AnalyticsEnabledApplicationVariant сопоставлены с отдельной Gradle-приёмкой.
Новые API при будущих обновлениях должны явно попадать в таблицу покрытия.

**Приёмка:** release/R8 на API 35 arm64 — четыре сессии в одном процессе,
тот же/другой аккаунт, положительная доставка, отсутствие старого контекста,
offline purge при preservePreviousReports, ошибки очистки, in-flight и несколько
engines. После полного восстановления проверены JVM/native/ANR-падения и
доставка их отчётов при recovery после самого тестового завершения процесса.
Публичные Dart heap/disk-вызовы реально отправили образцы 8 007 710/803 байт;
проверены default-false provider, true/false и запрет команд до старта,
при паузе и после остановки. Локальный приёмник не заменяет Tracer console acceptance.

**Farming:** исправлена гонка pending start между аккаунтами. Приложение использует
Git-ревизию `690850f17940b35ace815a36b82a3279dd09b3ea` и BOM/plugin 1.6.1.
Изолированный release APK с реальными repository/controller и SDK прошёл
4 цикла пользователей 1 → 1 → 2 → 2 с 4 upload в одном PID, ожидая нового
подтверждения согласия перед каждым стартом. Backend согласий синтетический;
ручной вход в реальный аккаунт не заявляется. Полный анализ и 2680 тестов
(3 skipped), повторные 64 теста с Git-зависимостями прошли.

**Регрессии и ревью:** 90 facade-, 47 interface-тестов, остальные платформенные
пакеты и Web/HTTP в Chrome; 35 Android JUnit и 5 host-provider tests, Swift storage/JVM executor checks,
release/R8 с SDK и без SDK. Проверены изоляция, ошибки, await полной остановки,
partial startup, main barrier, точные dependency floors и отсутствие optional
production dependencies. RU/EN README, changelog и lifecycle/privacy согласованы.

**Принятые ограничения:** пользователь прямо подтвердил 13 ноября 2026, что
восстановление на iOS не ожидается от текущего SDK; `restartRequired` на OKTracer
1.5.2 сохранён и не блокирует №23. Optional WorkManager-модули не входят в
managed deferred purge; `invoked` не означает доставку, heap может приостановить
VM. Существующие Kotlin file/line и Flutter full configuration-cache ограничения
относятся к отдельному Android-плану. Публикация кандидатов на pub.dev — отдельная
операция выпуска; farming уже использует проверенное исправление через Git.
