# Символизация

**Android SDK 1.6.1, решение выпуска 13 ноября 2026:** точные Java file/line
подтверждены в консоли. У Kotlin восстановлены класс и метод, но консоль
показывает `KotlinCrashProbe.java:14` вместо `KotlinCrashProbe.kt:6`.
Тот же исходный обфусцированный стек и загруженный mapping локально дают
правильный результат в R8 Retrace 8.9.32. Сохраняйте полный `mapping.txt`
точной minified-сборки для диагностики; Kotlin file/line в консоли не считайте
достоверными до исправления внешнего дефекта. Это принятое ограничение выпуска,
а не исправление. [Протокол](android-sdk-1.6.1-acceptance.md) и
[минимальный reproducer с командой Retrace](../tool/fixtures/android-sdk161/kotlin-symbolication/README.md).
Эта JVM-проверка не подтверждает native/Dart-символизацию. При
`uploadMapping=false` SDK 1.6.1 генерирует нулевой `buildUuid`; загрузка native
символов управляется независимым `uploadNativeSymbols`.


**Windows, 24 октября 2026:** optional adapter восстанавливает исходные кадры
на клиенте. Dart-карта: `data/apptracer-dart-symbols/<ELF-build-id>.json.gz`;
native: `symbols/<pdb-name>/<GUID+age>/<pdb-name>.sym`. Проверяется совпадение
stack/binary/map identity; отсутствующие/чужие карты не изменяют исходный отчёт.
Native mapping выполняется в crash daemon, Dart mapping — перед сериализацией
SDK с сохранением raw stack. Runtime symbol tools/plugin token не нужны.
Карты раскрывают имена/пути; их создание можно пропустить. PDB/DWARF хранятся
отдельно от приложения. [Команды](windows-preparation.md) и
[приёмка](windows-local-acceptance.md). Серверная обработка PDB/DWARF этим не доказана.

Что происходит со стектрейсом Dart в release-сборке, что Tracer с этим может и
чего не может, и что сделать, чтобы через полгода не остаться с крашем, который
невозможно прочитать.

Обновлено: 27.08.2026.

**Ubuntu, 24.10.2026:** optional desktop-пакет восстанавливает Dart AOT и native
кадры на клиенте по картам точной сборки. Файлы/строки трёх Dart-проб и native
падения подтверждены в Tracer на Ubuntu 22.04.5 x64 VM. Это отдельный путь от
Android и от серверного upload: загрузка совпадающих символов сама по себе
не восстановила строки. [Протокол и команды](linux-preparation.md),
[настройка внешнего приложения](desktop-migration.md#ubuntu-linux-consumer).
Без карт исходные события доставляются с доступными SDK-кадрами; Dart-карта
раскрывает имена/пути и может быть отключена.

**Дополнение desktop от 23.10.2026:** для optional desktop-пакета есть отдельная
[проверка macOS Dart AOT](macos-dart-symbols-acceptance.md): реальные обфусцированные
стеки восстанавливаются через `atos` с проверкой UUID точного `.symbols` и
`App.framework`. `flutter symbolize` 3.47.4 на проверенных macOS-стеках завершился
ошибкой; команды ниже описывают ранее проверенный Android-путь и не заменяют
этот desktop-протокол. Windows native PDB проверяется
[отдельно](windows-symbols-acceptance.md); live-символизация Tracer этим не подтверждается.

## Проблема

Соберите со `--split-debug-info` — с `--obfuscate` или без него — и стектрейсы
Dart перестанут быть текстом:

```
*** *** *** *** *** *** *** *** *** *** *** *** *** *** *** ***
pid: 12345, tid: 12371, name io.flutter.ui
os: android arch: arm64 comp: no sim: no
build_id: 'b71885097a7ebc4d1ab80642f606c4be'
isolate_dso_base: 7938750000, vm_dso_base: 7938750000
    #00 abs 0000007938a1c2f0 virt 00000000002cc2f0
    #01 abs 0000007938a1b114 virt 00000000002cb114
```

Расшифровать это может ровно одна вещь: файл `app.<платформа>-<арх>.symbols`,
который та же сборка положила в каталог `--split-debug-info`, поданный в
`flutter symbolize`. Потеряете этот файл — потеряете вместе с ним и трейс,
навсегда и для каждого пользователя, который когда-либо на этот краш наткнётся.

## Что гарантирует пакет

* **Дословный** трейс, вместе со строками заголовка, отправляется записью в лог,
  прикреплённый к событию (`TracerOptions.attachRawStackTraceAsLog`, включено по
  умолчанию). Парсер его не переписывает: переформатирование уничтожило бы
  ровно те байты, которые нужны `flutter symbolize`. Одно намеренное
  исключение, добавлено 26.08.2026: в **читаемом** трейсе номера кадров
  переписываются с `#0` на `[0]`, потому что консоль Tracer ищет в логе
  следующий маркер записи по порядку и спотыкается о трейс, который несёт
  собственные номера кадров (`Match line error, expected format: #0 timestamp |
  text`). Обфусцированный трейс не трогается побайтно: именно он обязан выжить
  дословно, а его кадры пронумерованы `#00`, `#01`, что консоль за записи не
  принимает.
* `dart.needs_symbolication` и `dart.build_id` выставляются кастомными ключами,
  так что с одного взгляда видно, какой файл символов нужен конкретному
  событию.
* У разобранных кадров сохраняется виртуальный адрес в `virtAddress` — то самое
  значение, которое разрешает `flutter symbolize`.

Чего пакет не может — загрузить файл символов за вас. Читайте дальше.

## Два правила, от которых зависит, работает ли всё это

Оба взяты со страницы самого Tracer «Символизация и группировка сбоев», и оба
беспощадны.

**1. Маппинги применяются только к событиям, полученным после их загрузки, и
принудительной пересимволизации нет.** Загрузите поздно — и каждый уже
собранный краш останется нечитаемым навсегда. Кнопки «исправить задним числом»
не существует. Поэтому скрипты загрузки здесь падают, а не предупреждают: релиз,
уехавший без пригодных символов, починить нельзя, можно только выпустить заново.

**2. `crashId` считается *после* применения маппингов.** Одна и та же ошибка,
пришедшая символизированной и несимволизированной, попадёт в две разные группы.
Сборка, у которой потерялись символы, не просто выглядит плохо — она отделяет
свои проблемы от проблем всех остальных сборок.

### Что это значит для сборки со `--split-debug-info` на Android

У DWARF-трейса нет имён, только адреса, и они меняются с каждой сборкой. Кадры,
переданные в Tracer, выглядят как
`dart.unsymbolized._kDartIsolateSnapshotInstructions+0x...`, поэтому
группировка **устойчива внутри сборки и неустойчива между сборками**: одна и та
же логическая ошибка открывает новую группу в каждом релизе.

Это свойство формата трейса, а не дефект пакета — группировать просто не по
чему, — но знать об этом стоит до того, как выбирать `--split-debug-info`. Два
выхода:

* Отказаться от `--split-debug-info` (см. «Как сохранить читаемые трейсы» ниже).
  Трейсы сохранят имена функций, группировка станет устойчивой между релизами, и
  никакой файл символов для чтения не понадобится.
* Передавать явный `issueKey` в `Tracer.recordError` в тех местах, которые вам
  важны. Это закрепляет группировку независимо от того, как выглядит стек.

Флаг, стоящий за всем этим, выставляется по тому, есть ли хоть один кадр только
с адресом — то есть нужен ли событию `flutter symbolize`. Поэтому он равен
`true` и для сборки со `--split-debug-info`, которую никогда не обфусцировали. До
27.08.2026 он назывался `dart.obfuscated`, и синтетический класс кадра тоже, —
это утверждало то, чего флаг не измеряет; оба переименованы в
`dart.needs_symbolication` и `dart.unsymbolized` до первой публикации.

Сузить флаг до по-настоящему обфусцированных сборок было бы ошибкой, и не из-за
отсутствия способа их различить. Трейс различить не позволяет (находка 4), а
рантайм — да: измерено 27.08.2026,
`_ObfuscationProbeClass().runtimeType` печатает `_ObfuscationProbeClass` в
сборке со `--split-debug-info` и `_Lp`, если сверху добавить `--obfuscate`.
Причина оставить флаг как есть — в том, зачем он нужен. Событию из
необфусцированной сборки со `--split-debug-info` архивный файл символов нужен
ровно так же, как обфусцированной, поэтому прятать флаг там значило бы убрать
подсказку именно там, где она нужна. Факт, который стоит нести, — «этому событию
нужен `flutter symbolize`», и именно его флаг и измеряет; а была ли сборка
действительно обфусцирована — это утверждение времени сборки, и его место рядом
с `tool/verify_build_id.sh`, а не на каждом событии.

## Каналы символов у Tracer

Tracer документирует три, и ни один из них не для Dart:

| Артефакт | Канал |
|---|---|
| Android `mapping.txt` (R8) | Gradle-плагин `ru.ok.tracer`, `uploadMapping` |
| Отладочная информация нативных `.so` под Android | тот же плагин, `uploadNativeSymbols` / `additionalLibrariesPath` |
| iOS `dSYM` | плагин Fastlane от Tracer или его bash-скрипт |
| Сорсмапы web | `POST https://plugin-api.apptracer.ru/api/sourcemap/upload` с `sourcemapToken` и `versionName` |

**Канала для Dart-файлов `--split-debug-info` нет — ни документированного,
никакого.** Это центральный факт документа, и поэтому расшифровка
обфусцированного Dart-трейса остаётся ручным шагом. Это же и позиция самого
вендора, высказанная 27.08.2026 в ответ на вопрос о Sentry-совместимом
`debug-files upload`:

> В Tracer нет поддержки стектрейсов на Dart и нет никакого способа накатить
> debug-файл dart на стектрейс.

Обратите внимание, насколько это широко. Первая половина — нет поддержки
стектрейсов Dart — к обфускации отношения не имеет: бэкенд Tracer не читает
Dart-трейс как трейс ни в какой сборке, и именно поэтому пакет разбирает его в
модель кадров Tracer на клиенте и несёт дословный текст в логе. Вторая половина,
про debug-файлы, чего-то стоит только тогда, когда есть debug-файл, который
можно применить, то есть когда включён `--split-debug-info`.

## Находки

### 1. Файл символов Dart и `libapp.so` несут один GNU build id — подтверждено

Собрал пример:

```sh
flutter clean
flutter build apk --release --target-platform android-arm64 \
  --obfuscate --split-debug-info=build/symbols
```

и сравнил GNU build-id ноту у `lib/arm64-v8a/libapp.so` внутри APK с нотой
`build/symbols/app.android-arm64.symbols`:

```
libapp.so                 build id: dbcf9df94217e8627e98f3eecfd3d7d7
app.android-arm64.symbols build id: dbcf9df94217e8627e98f3eecfd3d7d7
```

Одинаковые. Именно это заставляет работать `flutter symbolize` — и, как
показывает следующая находка, кое-что сверх того.

### 2. Собственный `dump_syms` от Tracer читает файл символов Dart — подтверждено, но символы не применяются

Половина с загрузкой работает, и её стоит понимать. Вторая половина — нет:
измерено 27.08.2026, нативный репортёр SDK записывает `libapp.so` с нулевым
build id, поэтому сопоставить с ним то, что лежит на бэкенде, невозможно.
Измерение и его причина — в конце этой находки; дочитайте до туда, прежде чем
что-то из неё применять.

Gradle-плагин `ru.ok.tracer` везёт с собой breakpad-бинарники `dump_syms` под
macOS, Linux и Windows внутри `tracer-plugin-1.4.0.jar`. Его
`ru.ok.tracer.nativesym.CollectSymbolsTask` обходит каждый файл под
`build/intermediates/merged_native_libs` — плюс всё, что лежит под
`additionalLibrariesPath`, чьи символы вендор документирует как *перекрывающие*
собранные из merged-либ, — прогоняет `dump_syms` над каждым и загружает
получившийся `.sym`. Проверено в байткоде: используется `Files.walk` с фильтром
«является файлом», а **не** по расширению.

Прогон того же самого бинарника над обоими файлами даёт:

| Вход | Результат |
|---|---|
| `app.android-arm64.symbols` | `MODULE Linux arm64 F99DCFDB174262E87E98F3EECFD3D7D70 app.android-arm64.symbols`, 36 324 строки, **7 545 записей `FUNC`** с настоящими именами Dart |
| stripped `libapp.so` из APK | `MODULE Linux arm64 F99DCFDB174262E87E98F3EECFD3D7D70 libapp.so`, 6 строк, **0 записей `FUNC`** |

Один и тот же id модуля — он выводится из GNU build id, и `INFO CODE_ID` несёт
build id дословно в обоих. Файл символов Dart разрешается прямо до кода
приложения:

```
FUNC 151fb8 8a4 0 _HomePageState.build
FUNC 153094 70  0 _HomePageState._report
FUNC 1543e4 88  0 _HomePageState.build.<anonymous closure>
FILE 201 .../example/lib/main.dart
```

Что это *предусмотренное* применение `additionalLibrariesPath`, а не
случайность, следует из самого плагина. Одно из его же предупреждений гласит:

> If you're using **additionalLibrariesPath to provide symbol overrides for
> libraries packaged into your application**, you can suppress "Multiple
> different copies..." warnings with `dontWarnAboutLibraryConflicts = true`

`libapp.so` — библиотека, упакованная в приложение, а лучшие символы для неё —
ровно перекрытие символов. Вендор подтвердил 27.08.2026, что ради этого фича и
делалась:

> да, можно положить libapp.so в папку, скормить ее в additionalLibrariesPath и
> оно возьмёт символы с бонусной папочной либы […] вообще все это делалось для
> сложных запросов вида «мы очень не хотим чтоб агп в принципе никогда не видел
> unstripped-либы, поэтому мы хотим способ перекрыть stripped-либы в билде
> unstripped-либами снаружи»

Это в точности наш случай, где файл символов Dart играет роль
неотстрипленной библиотеки.

Плагин ещё и оценивает то, что разобрал. У `ParsedSymbolFile.Quality` три
значения — `BROKEN`, `CFI_ONLY`, `FULL`, — и библиотеки без пригодных символов
пропускаются с сообщением «No usable symbols found for the following libraries,
stacktraces will be incomplete». Измерения выше ложатся на это ровно: stripped
`libapp.so`, где есть только записи `PUBLIC` и `STACK CFI`, — это `CFI_ONLY`;
файл символов Dart с 7 545 записями `FUNC` и таблицами строк — `FULL`.

То есть существующий у вендора канал нативных символов способен нести символы
Dart AOT. Дальше — как плагин на самом деле разбирается с коллизией, прочитано в
байткоде 1.4.0, потому что от этих деталей зависит, произойдёт ли загрузка
вообще.

**Подставной файл вытесняет настоящий, а не соседствует с ним.**
`CollectSymbolsTask.collect()` обходит сначала `merged_native_libs`, затем
`additionalLibrariesPath`, ключуя каждый разобранный файл парой (имя файла,
build id). Когда второй обход попадает в ключ, который уже дал первый, прежняя
запись удаляется из списка загрузки, а её место занимает новая, и её `.sym`
копируется поверх старого. На один build id загружается ровно один `libapp.so`,
и при включённом staging это файл символов Dart.

**Предупреждения о конфликте не будет, и `dontWarnOnLibraryConflicts` не нужен.**
Перед заменой `handleSameSymbols` сравнивает обоих: `FULL` поверх не-`FULL`
пишет в debug «assuming symbol upgrade» и выходит. Предупреждение «Multiple
different copies…» — только для двух копий, не упорядоченных по качеству; как
говорит вендор, «потому там варнинги на случай конфликтов только если ожни
символы не-очевидно-лучше других». И флаг никуда не пропадал, вопреки его
воспоминанию: `TracerConfig` и `MergedTracerConfig` в 1.4.0 оба несут
`dontWarnOnLibraryConflicts`. Расходится только текст предупреждения выше, где
он записан как `dontWarnAboutLibraryConflicts`, — это и есть опечатка, о которой
им сообщено.

**Имя модуля.** `dump_syms` берёт имя `MODULE` из имени файла, поэтому как есть
загрузка называлась бы `app.android-arm64.symbols`, а не `libapp.so`.
Копирование файла под именем `libapp.so` в каталог staging приводит в
соответствие и имя, и build id — подтверждено повторным прогоном `dump_syms` над
переименованной копией. `ParsedSymbolFile` отдаёт `moduleName`, `buildId` и
`isProperBuildId`, так что читаются и проверяются оба.

**`forceUploadNativeSymbols` не нужен.** Он гейтит в `collect()` две разные
вещи, в таком порядке:

1. Записи, чьё качество не `FULL`, собираются в список «no usable symbols». Без
   флага они удаляются из списка загрузки; с ним плагин пишет «Uploading them
   anyway due to forced upload» и оставляет их.
2. И только потом, и только если флаг выключен, `checkSymbolsExistAtApi`
   спрашивает `nativesymbol/exists` и выбрасывает то, что бэкенд уже держит.

Подставной `libapp.so` с символами Dart — `FULL`, поэтому шаг 1 его не трогает,
а на шаг 2 его пару (имя, build id) не несёт больше ничего: stripped-копию
вытеснил обход, а в сборке без staging шаг 1 всё равно бы её отбросил как
`CFI_ONLY`. Сборка без принуждения загружает символы Dart ровно один раз — что
советует и сам вендор:

> forceUpload лучше не включать, он отключает только проверку на наличие
> такихто символов на бекенде (оно по дефолту не загружает если уже есть либа с
> таким же именем и build id, ибо натив обычно нечасто пересобирают)

Это исправляет прежнее прочтение в этом документе. Живой прогон 26.08.2026 шёл с
принудительной загрузкой и напечатал «Uploading them anyway due to forced
upload», и эта строка была здесь принята за доказательство, что иначе
`nativesymbol/exists` пропустил бы символы Dart. Это не так: строка относится к
шагу 1 и касалась других библиотек сборки, у которых символов действительно нет.

Один случай флаг всё же требует — починка. Если под данным build id на бэкенд
уже уехал какой-то `libapp.so` — скажем, принудительный прогон отправил
stripped-копию, — проверка existence пропустит хорошие символы и ничего об этом
не скажет. Staging с первой же сборки этого build id избавляет от ситуации
целиком. А заменяет ли принудительная перезагрузка то, что бэкенд уже держит, со
стороны клиента не видно.

Staging делает `tool/prepare_dart_symbols.sh`, ключуя по build id, чтобы
многоархитектурная сборка не сталкивалась сама с собой:

```sh
flutter build apk --release --obfuscate --split-debug-info=build/symbols
tool/prepare_dart_symbols.sh build/symbols
# -> build/symbols/tracer-upload/<build-id>/libapp.so
```

и дальше указать на него Gradle-плагину:

```groovy
tracer {
    create('defaultConfig') {
        additionalLibrariesPath = "$projectDir/../build/symbols/tracer-upload"
    }
}
```

Родительского каталога достаточно для сборки под несколько архитектур: обход
рекурсивный, а записи ключуются парой (имя, build id), так что три подставленные
копии не путаются между собой.

Пример подключает это через переменную окружения:

```sh
DART_SPLIT_DEBUG_INFO=$PWD/build/symbols/tracer-upload \
flutter build apk --release -Ptracer.enabled=true \
  --obfuscate --split-debug-info=build/symbols
```

**Загрузка подтверждена 26.08.2026.** На живом проекте плагин написал
`Uploading libapp.so:<build-id>` для всех трёх подставленных архитектур, с id,
совпадающими с подставленными файлами, и сборка прошла успешно.

**Сопоставление идёт по build id — отвечено 27.08.2026.** Это был открытый
вопрос и самый вероятный способ провалиться молча: `ParsedSymbolFile` несёт
`originalLibHash`, а подставной файл — не поставляемая библиотека, поэтому хэш
отличается. Вендор:

> сопоставление как у minidump-stackwalk - по этим типаууидам от
> .note.gnu.build-id, сценарий должен сработать

Остальное закрывает байткод. `originalLibHash` — это SHA-1 файла, который читал
`dump_syms`, он вычисляется только внутри `handleSameSymbols`, чтобы решить,
одна и та же это копия или разные, и в загрузку не входит вовсе. До Tracer не
доходит ничего, выведенного из содержимого файла; идентичность — это id
`MODULE`, и оба файла несут его одинаковым, потому что оба несут один и тот же
`.note.gnu.build-id`.

**И всё равно они не применяются. Измерено 27.08.2026 — сценарий сегодня не
работает.** «Сценарий должен сработать» было обдуманным мнением вендора; вот
измерение, и оно с ним не сходится. Причина — на клиенте, в собственном
репортёре крашей SDK, и она делает весь канал непригодным для Dart, что бы туда
ни загрузили.

Для проверки нужен был краш, чья сбойная инструкция находится *внутри* кода Dart
AOT: `crashInsideDartCode` в примере пишет по указателю `dart:ffi` в
неотображённый адрес, что компилируется в обычную инструкцию внутри
`_kDartIsolateSnapshotInstructions`. Сигнал, поднятый из Kotlin, не годится: он
разматывается через libc и ART, и в его отчёте нет ни одного кадра `libapp.so`,
который можно было бы символизировать.

Три прогона, один build id, символы загружены до всех трёх:

| прогон | модуль в отчёте | смещение | debug id |
|---|---|---|---|
| упаковка по умолчанию | `base.apk` | `0xa5234` | `000…0` |
| `useLegacyPackaging = true` | `libapp.so` | `0xa5234` | `000…0` |
| то же плюс первый `PT_LOAD`, пропатченный в `r-x` | `libapp.so` | `0xa5234` | `000…0` |

Совпасть не может ни один: загрузка лежит под ключом `libapp.so` /
`F99DCFDB6338…30`. Упаковка чинит *имя* модуля и больше ничего.

У обоих симптомов одна причина. Репортёр Tracer опознаёт модуль по **маппингу, в
который попал сбойный адрес**, и читает ELF-идентичность с начала этого
маппинга. `libapp.so` отображается кусками, по одному на `PT_LOAD`, а код лежит
с файлового смещения `0xb0000`; поэтому маппинг, содержащий краш, начинается с
середины файла, где нет ни ELF-заголовка, ни `.note.gnu.build-id`. Отсюда
нулевой id, и отсюда же база модуля, укороченная ровно на смещение сегмента с
кодом: `0x155234 - 0xb0000 = 0xa5234` — то самое число из отчёта.

Program headers показывают, каких библиотек это касается:

| библиотека | код по файловому смещению | нота build-id |
|---|---|---|
| `libapp.so` | `0xb0000` | `0x1c8` — в другом маппинге |
| `libflutter.so` | `0x454080` | `0x270` — в другом маппинге |
| `libtracernative.so` | `0x0` | `0x238` — в том же маппинге, что и код |

Любая библиотека, чей код лежит не с нулевого файлового смещения, теряет
идентичность — поэтому в отчёте нулевой id получили именно `libapp.so` и
`libflutter.so`, а собственная `libtracernative.so` вендора в порядке.

**Обходного пути на стороне приложения нет, и это измерено, а не
предположено.** Очевидным кандидатом была раскладка сегментов: сделать первый
`PT_LOAD` исполняемым, чтобы самый нижний исполняемый маппинг файла начинался с
нулевого смещения и нёс ELF-заголовок. Патч `p_flags` с `r--` на `r-x` в
поставляемой `libapp.so`, пересборка zip и переподпись дали приложение, которое
работает нормально, — и отчёт, побайтно совпадающий с прежним, включая нули и
`0xa5234`. Репортёр на другие маппинги того же файла не смотрит вовсе. Upstream
breakpad решает это вычитанием файлового смещения маппинга перед чтением ELF;
то, из чего собран репортёр Tracer, — нет.

Так что и совпадающего id было бы мало: каждый адрес меньше на `0xb0000`, и
разрешились бы не те имена.

**Что это значит на практике.** Staging символов Dart не даёт ничего. Загрузка
работает, правило сопоставления у вендора верное, а клиент не производит того, с
чем можно сопоставлять, — поэтому `flutter symbolize` по архивному файлу
символов остаётся единственным способом прочитать обфусцированный Dart-трейс на
Android.

С другого конца вопрос закрыл вендор 27.08.2026: «В Tracer нет поддержки
стектрейсов на Dart и нет никакого способа накатить debug-файл dart на
стектрейс». Если читать это вместе с ответом того же дня про
`additionalLibrariesPath` («перекрывать/добавлять через такое можно, да»), видно,
что речь о разном: нативный загрузчик примет любой breakpad-`.sym`, а
символизации Dart в продукте нет — и измерение выше относится ко второму. То
есть это не сценарий, ожидающий починки.

Нулевой build id всё равно сообщён как дефект в
[questions-for-vendor.md](questions-for-vendor.md), потому что он не про Dart: он
стоит каждому Flutter-приложению кадров `libflutter.so`. Если его починят,
проверка 16 из [live-verification-plan.md](live-verification-plan.md)
перезапускается за минуты — остальное в цепочке доказано, — но пройденная
проверка 16 будет побочным эффектом той починки, а не поддерживаемым маршрутом.

Две оговорки, если вы всё же включаете staging:

* Даже если бы это работало, помогало бы оно **нативным** крашам и минидампам,
  чьи адреса попадают внутрь `libapp.so`. Ошибка Dart, отправленная через
  `TracerCrashReport.report`, несёт *текстовый* стектрейс, и привязывать
  загруженные нативные символы там не к чему. Ручные Dart-ошибки читаемыми это
  не сделает — для них остаётся дословный трейс плюс `flutter symbolize`.
* Файл символов содержит абсолютные пути со сборочной машины (например
  `/Users/<вы>/…/lib/main.dart`) и полный набор имён символов Dart. Загружая
  его, вы отправляете в Tracer и то, и другое. Если обфускация делалась ради
  того, чтобы этих имён на сервере не было, — обмен получается ровно обратный.

### 3. Инкрементальная сборка может молча уехать без символов — подтверждено

Эта кусается в CI.

`flutter build apk --obfuscate --split-debug-info=build/symbols` делегирует
работу Gradle. Когда Gradle-задача, выполняющая шаг Dart AOT, оказывается
`UP-TO-DATE`, шаг не выполняется, и **файл символов не перегенерируется** — хотя
release-APK получается, а команда завершается с кодом 0. Удалите каталог
символов между двумя сборками, и вторая спокойно выдаст APK, рядом с которым
файла символов нет.

На машине или CI-раннере с прогретым кэшем Gradle это релиз, чьи краши прочитать
уже никогда не удастся, и ничто в выводе об этом не скажет.

Защищайтесь. `tool/verify_build_id.sh` валит сборку, если файла символов нет
**или** его build id не совпадает с `libapp.so`, реально лежащим внутри APK:

```sh
flutter build apk --release --obfuscate --split-debug-info=build/symbols
tool/verify_build_id.sh
```

Он выполняется на каждой CI-сборке примера, и его стоит скопировать в свой
релизный пайплайн. Если хочется уверенности, а не проверки, — делайте
`flutter clean` перед релизной сборкой.

### 4. Адреса вместо имён даёт сам `--split-debug-info`, а не `--obfuscate` — подтверждено

Эта находка исправляет прежний текст документа, который в двух местах утверждал,
что сборка со `--split-debug-info`, но без `--obfuscate`, сохраняет читаемые
трейсы. Не сохраняет.

Флаг передаётся в `gen_snapshot` из `flutter_tools`, и две опции независимы —
`packages/flutter_tools/lib/src/base/build.dart`, Flutter 3.35.7:

```dart
genSnapshotArgs.addAll(<String>[
  if (shouldSplitDebugInfo) ...<String>[
    '--dwarf-stack-traces',
    '--resolve-dwarf-paths',
    '--save-debugging-info=...',
  ],
  if (dartObfuscation) '--obfuscate',
]);
```

Именно `--dwarf-stack-traces` перестаёт записывать имена функций в снапшот для
стектрейсов, и он висит на одном лишь `--split-debug-info`.

Измерено 27.08.2026: три release-сборки одного и того же одноразового приложения
на одном эмуляторе Android 15 arm64, каждая печатает стек пойманного
`StateError`, поднятого через три функции с `@pragma('vm:never-inline')`:

| сборка | первый кадр |
|---|---|
| `--release` | `#0 innermostProbeFunction (package:dwarf_probe/main.dart:5)` |
| `--release --split-debug-info` | `#00 abs 0000006ebd670993 virt 0000000000216993 _kDartIsolateSnapshotInstructions+0x160053` |
| `--release --obfuscate --split-debug-info` | `#00 abs 0000006f44b9e6ff virt 00000000002066ff _kDartIsolateSnapshotInstructions+0x15fdbf` |

Последние две — один и тот же формат, вместе с заголовком `build_id:`.
Обфускация меняет адреса, потому что меняет раскладку кода, и больше ничего из
того, что видно в трейсе.

`flutter symbolize` расшифровывает необфусцированный DWARF-трейс по файлу
символов той сборки ровно так же, как обфусцированный, вплоть до колонки:

```
#0      innermostProbeFunction (.../dwarf_probe/lib/main.dart:5:3)
#1      middleProbeFunction (.../dwarf_probe/lib/main.dart:9:31)
```

То есть правило «архивируйте файл символов» из этого документа относится к
**каждой** сборке со `--split-debug-info`, а не только к обфусцированным.

Те же три сборки заодно закрывают вопрос, что каждый флаг убирает из
поставляемой библиотеки. Поиск имени пробной функции в `libapp.so` внутри
каждого APK:

| сборка | `innermostProbeFunction` в `libapp.so` | размер |
|---|---|---|
| `--release` | есть | 2 753 456 |
| `--release --split-debug-info` | нет | 2 360 240 |
| `--release --obfuscate --split-debug-info` | нет | 2 294 704 |

Оба файла символов содержат настоящее имя — поэтому `flutter symbolize`
разрешает его в любой из сборок. То есть один только `--split-debug-info` уже
убирает имена функций Dart из бинарника; `--obfuscate` сверху переименовывает
то, что осталось, и экономит здесь ещё 65 КБ, и ни одна из этих разниц в
стектрейсе не видна.

## Порядок, который работает сегодня

1. **Соберите и проверьте.**

   ```sh
   flutter clean
   flutter build apk --release --obfuscate --split-debug-info=build/symbols
   tool/verify_build_id.sh
   ```

2. **Заархивируйте `build/symbols/` вместе с релизом.** Относитесь к нему как к
   артефакту подписи: по версиям, хранить хотя бы столько, сколько Tracer
   держит события (90 дней), а лучше дольше. CI-воркфлоу в этом репозитории
   выкладывает его артефактом сборки ровно поэтому.

3. **Расшифровывайте по требованию.** Откройте событие в Tracer, скопируйте
   дословный трейс из вкладки логов и:

   ```sh
   flutter symbolize -d build/symbols/app.android-arm64.symbols -i trace.txt
   ```

   Ключ `dart.build_id` на событии подсказывает, за каким архивным файлом
   символов тянуться.

4. **Оставьте включённой загрузку маппинга R8** (`uploadMapping = true`, это
   значение по умолчанию). Для кадров Dart она не делает ничего, но именно она
   делает читаемыми Kotlin- и Java-части нативного краша.

5. **Не подставляйте символы Dart для загрузки.** Канал их принимает (находка
   2), но репортёр крашей SDK записывает `libapp.so` с нулевым build id и
   сдвинутой базой, поэтому сопоставить с ними ничего не удаётся — измерено
   27.08.2026. Вендор прямо говорит, что символизации Dart в Tracer нет вовсе,
   так что это не та починка, которой стоит ждать.
   `tool/prepare_dart_symbols.sh` и обвязка вокруг него оставлены как
   доказательство для дефект-репорта и на случай, если ошибку с идентичностью
   модуля исправят; сегодня их запуск лишь отправляет на сервер ваши пути к
   исходникам и имена символов Dart без всякой отдачи.

## Как сохранить читаемые трейсы

Законный выбор, и его стоит сделать, если ручной шаг выше вашей команде не
подходит. Требование у него ровно одно, и не то, которое этот документ раньше
называл: **собирайте без `--split-debug-info`.**

Тогда стектрейсы Dart AOT сохранят имена функций и пути к файлам, и всё будет
приходить в Tracer читаемым вообще без файла символов. Цена — имена символов
Dart уезжают внутри `libapp.so`, а бинарник больше на размер отладочной
информации.

Один только `--split-debug-info`, без `--obfuscate`, читаемых трейсов вам
**не** даёт: это и есть тот флаг, который превращает их в адреса. См. находку 4.
Обфускация поверх него меняет то, что записывается в файл символов, а не то, как
выглядит трейс.

## iOS

Загрузка `dSYM` работает как задокументировано — через плагин Fastlane от Tracer
или его bash-скрипт — и покрывает нативные кадры. Скрипт вендора — это Run
Script фаза Xcode, ограниченная условием `ACTION == install && CONFIGURATION ==
Release`, поэтому срабатывает она только при архивации;
`tool/upload_ios_dsym.sh` делает ту же загрузку из командной строки и падает
закрыто, как и загрузка сорсмап для web. Приложению подключать вендорскую
оснастку не нужно: `apptracer_flutter_ios` прописывает равнозначную фазу в
`Runner.xcodeproj` при `pod install` (`ios/tracer_add_upload_phase.rb`), и она
зовёт `dart run apptracer_flutter:upload_symbols ios` на release-сборках. Подтверждено на живом эндпоинте
26.08.2026: `POST https://plugin-api.apptracer.ru/api/symbol/upload?symbolToken=…`
с `versionName`, `versionCode` и zip из `.dSYM`-бандлов ответил
`{"success":true}`. Кадров Dart это не касается: там та же история со
`--split-debug-info` и тот же ручной шаг `flutter symbolize`.

В собственной документации Tracer сказано, что `NON_FATAL`, отправленный с
`traceType == .custom`, использует переданные символы **только при подключённом
отладчике**. В release-сборке они игнорируются. Поэтому iOS-реализация кладёт
читаемый трейс Dart в прикреплённый лог и синтезирует `issueKey` для
группировки, а не полагается на массив символов.

## Web

Подтверждено 26.08.2026: `tool/upload_web_sourcemaps.sh` заливает сорсмапы
release-сборки, и Tracer применяет их к событиям, пришедшим **после** загрузки.
Минифицированный кадр `main.dart.js` превращается в
`(../../../lib/main.dart:190:21) _HomePageState.build.<anonymous function>` —
имя функции и строка восстанавливаются. Пути dart2js записывает относительными,
и сопоставлению это не мешает.

Сорсмапы работают, но с двумя правилами, в которых легко ошибиться:

* **Tracer сопоставляет сорсмапы по пути файла, а не по Debug ID.** Sentry — по
  Debug ID, Tracer — нет. Если пути внутри загруженного архива не совпадают с
  путями в кадрах, не применяется ничего, и никто вам об этом не скажет.
* `versionName` при загрузке обязан совпадать с `release`, о котором сообщает
  SDK. Учтите, что Tracer отрезает всё до последнего `@` включительно, так что
  `my_app@1.2.3` сохраняется как `1.2.3`.

```sh
flutter build web --release --source-maps
TRACER_PLUGIN_TOKEN=... tool/upload_web_sourcemaps.sh 1.0.0
```

`tool/upload_web_sourcemaps.sh` падает закрыто: пустой архив, отсутствующий
токен, неудавшийся запрос и ответ, отличный от `{"success":true}`, — всё это
даёт ненулевой код возврата, потому что релиз, молча уехавший без пригодных
сорсмап, выглядит нормально ровно до первого краша. Токен читается из окружения
и никогда не попадает в argv, так что остаётся вне списка процессов и логов CI.

Сорсмапы применяются только к ошибкам, полученным **после** загрузки, поэтому
загружайте до выкладки — и помните, что пересимволизации нет, так что всё
собранное в промежутке останется нечитаемым.


## iOS physical verification — 2026-10-02

For the physical iPhone release probe, all three dSYM UUIDs match the installed
binaries: Runner `F3347D74-E8D4-35F8-AC2D-7F7119410A5A`, Flutter
`4C4C445A-5555-3144-A141-95D0651E6A46`, App
`CC19E63B-C587-6340-D46F-6A2AF50002BC`. The Dart uploader accepted 8 symbol
files (38.6 MB multipart upload), using the iOS plugin token from local environment.
Log: `/tmp/apptracer-ios-symbol-upload.log`. Runner/App symbols were retained
locally under `/tmp/apptracer-ios-symbols-F3347D74` for comparison.

The uploader previously archived every file under its directory argument, which
is unsafe when Xcode passes its build-products directory. It now selects only
dSYM bundle contents and refuses an archive without DWARF files. Regression
tests verify app binaries, signing material and unrelated config are excluded.
All 10 uploader tests passed. This does not change Web upload behavior.

A new Swift fatal was generated **after** symbol upload at 23:41:47 Moscow time,
and its server upload succeeded at 23:42:38, event tag
`41F9C84B-C4D4-4430-8B9E-8FCDA38E8FBE`. Dashboard stack rendering is being checked
against that event; prior events cannot establish this upload's symbolication.
The vendor documents [dSYM-based iOS symbolication](https://apptracer.ru/doc/ios/symbolication/)
and [application of mappings only to new events](https://apptracer.ru/doc/intro/crashid/).


The user's exported report `41F9C84B…` confirms this upload did **not**
symbolicate Runner or Flutter: both say `Missing Binary image with UUID`.
`crash_entry_1` contains a file/line from Swift's fatal message, which is not
proof of symbolication. Local `atos` with the matching Runner dSYM resolves
`+18176` to the closure in `AppDelegate.swift:42`.

A mismatch with the vendor upload contract was found in our uploader:
[official Fastlane action](https://apptracer.ru/doc/ios/fastlane/) and
[Xcode script](https://apptracer.ru/doc/ios/bash/) send the product/app name as
`versionName`, and the marketing version as `versionCode`. We sent marketing
version/build number instead. Corrected the CLI to require `--app-name` for iOS
and use `--version` (or pubspec's version before `+`) for the marketing version.
The Xcode phase passes `PRODUCT_NAME` and `FLUTTER_BUILD_NAME` (fallback:
`MARKETING_VERSION`), with the token in the environment, not argv.

Corrected upload accepted: `/tmp/apptracer-ios-symbol-upload-fixed.log`.
Runner UUID for this build is `1EAF9447-742D-350F-AE51-58987459B958`.
The subsequent native fatal occurred at 23:55:13 and was uploaded at 23:55:47,
incident `53CE5F37-212C-4ABD-8D9C-79436A768571`. Dashboard symbolication for
this second incident remains pending user confirmation; an accepted upload
alone is not evidence that the backend applied the symbols.


The second exported report confirms Flutter now resolves to function names and
source lines (e.g. `FlutterChannels.mm:324`), while Runner UUID `1EAF9447…`
still says `Missing Binary image`. Local `atos` resolves Runner's `+20536` to
`AppDelegate.swift:75`, and `dwarfdump --verify` passes. Runner's dSYM contains
101 DWARF-4 and 93 DWARF-5 compilation units; Flutter contains 2772 DWARF-4
units. The DWARF-5 units are imported Clang modules produced by Xcode 27.

A control upload of Runner alone using a standard ZIP (with directory entries,
`application/octet-stream`) was accepted. A subsequent control event occurred
03.10 at 00:03:21, uploaded at 00:04:12, incident
`D37EC2A6-91CD-4642-8E66-D0498F5E8C8C`.

A separate diagnostic build with `OTHER_SWIFT_FLAGS = $(inherited)
-dwarf-version=4 -Xfrontend -no-clang-module-breadcrumbs` and
`OTHER_CFLAGS = $(inherited) -gdwarf-4` removed all DWARF-5 units. Runner's UUID
and locally symbolicated code location remained identical. The resulting
Runner-only symbols are in `/tmp/apptracer-ios-dwarf4-symbols`, upload log
`/tmp/apptracer-ios-symbol-upload-dwarf4.log`. This is a compatibility hypothesis
until a subsequent dashboard report verifies it; no application code or SDK
version was changed for the comparison.


Post-DWARF-4-upload event: crash at 03.10 00:06:11, delivery at 00:06:35,
incident `74895A7E-E5DB-4822-802B-5DC2E4B2F8E6`. Recovery completed stopped and
the phone was returned to the idle verification screen (SDK not initialized).
Dashboard comparison requested for this incident and the standard-ZIP control.


**Confirmed by the user's exported dashboard report, 2026-10-03:** incident
`74895A7E-E5DB-4822-802B-5DC2E4B2F8E6` resolves Runner frame 1 to
`closure #1 in AppDelegate.application(_:didFinishLaunchingWithOptions:)`,
`AppDelegate.swift:75:11`; Flutter frames resolve to `FlutterChannels.mm:324:3`
and `platform_message_handler_ios.mm:70:9`. Runner's crash-handler frames also
resolve. The native symbolication acceptance gate is closed for this build.
The standard-ZIP control report has not been inspected, so this establishes a
working DWARF-4 recipe rather than proving which backend parser rejects DWARF-5.

The reproducible compatibility settings are shipped in
[`tracer_dwarf4.xcconfig`](../packages/apptracer_flutter_ios/ios/tracer_dwarf4.xcconfig).
With Xcode 27, set `XCODE_XCCONFIG_FILE` to its absolute path **during the build**:

```sh
XCODE_XCCONFIG_FILE=/absolute/path/to/tracer_dwarf4.xcconfig flutter build ipa
# TRACER_PLUGIN_TOKEN must contain the iOS project's plugin token.
dart run apptracer_flutter:upload_symbols ios --app-name=Runner --version=1.0.0
```

The override applies to the application and its dependencies, not only Runner.
It preserves function names and source lines while omitting imported Clang module
debug types. It is opt-in and does not modify host project flags on installation.
The repository's iOS profile verification target uses it. Upload these symbols
before delivering crashes from the corresponding binary; retain matching UUIDs.
Uploader/ZIP tests: 16 passed. Analyzer, Swift storage checks, Xcode phase argument
check and shell uploader loopback check also passed. No direct `meta` dependency
was introduced.

## Проверяемая загрузка iOS и Web

При создании сборки сохраните отпечаток архива как отдельный артефакт CI.
Для Web сначала соберите приложение с `--source-maps`. Пример для каталога
приложения с версией в pubspec.yaml.

```sh
dart run apptracer_flutter:upload_symbols web --print-build-id > web.build-id
```

Во время выпуска получите файл из доверенной сборки и задайте секрет
`TRACER_PLUGIN_TOKEN` через окружение CI. Одна команда готовит ZIP, сверяет
отпечаток и только при совпадении отправляет ровно эти байты.

```sh
dart run apptracer_flutter:upload_symbols web --build-id="$(cat web.build-id)"
dart run apptracer_flutter:upload_symbols ios --app-name=Runner --build-id="$(cat ios.build-id)"
```

Для iOS получите `ios.build-id` той же командой с `--print-build-id` вместо
`--build-id`. SHA-256 учитывает содержимое ZIP, платформу, версию и имя
приложения для iOS. Используйте одинаковую версию инструмента и SDK.
Отпечаток подтверждает совпадение с сохранённым комплектом артефактов.
Проверяйте соответствие UUID dSYM исполняемому файлу при создании архива.
Без обоих флагов сохраняется прежний режим загрузки без сверки.
