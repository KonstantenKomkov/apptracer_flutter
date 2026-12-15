# Verification status

> **Historical evidence:** entries below apply only to their named versions,
> dates and environments. See [current documentation map](README.md) and
> [platform matrix](platform-matrix.md) for current guidance.

On 2026-12-15 the macOS arm64 release example passed four launch scenarios
and 55 lifecycle steps on Cocoa 9.35.0. Both the hosted and staged 2.0.0
consumers delivered two expected events each after filtering and deduplication.
The [macOS report](macos-lifecycle-acceptance.md#task-11) identifies the earlier
Tracer events and the new local checks. Automatic session tracking is disabled.
[Task 11](tasks/development_completed_v1.md#task-11) records the accepted scope
for all four platforms.

On 2026-11-24 the optional Aurora adapter for facade 2.0.0 was exercised on
Aurora 5.2.1.200 aarch64. The Tracer project received handled Dart, FlutterError,
uncaught async and native reports from signed RPMs. The release matrix includes
source lines, grouping, account context, consent withdrawal and native replay.
[Acceptance and limitations](aurora-live-acceptance.md).

On 2026-11-18, `apptracer_flutter 1.2.1` and `apptracer_flutter_android 0.4.1`
were published with support for Tracer Android SDK 1.6.2 from VK Nexus. The
release APK includes the SDK’s bundled CA certificates. On-device upload on
API 23 and below remains unverified. [Publication record](publishing.md#android-sdk-162-release-2026-11-18).

Task 23 release, 2026-11-13: `apptracer_flutter` **1.2.0**,
`apptracer_flutter_android` **0.4.0** and
`apptracer_flutter_platform_interface` **0.2.1** are **published on pub.dev**.
All three downloaded archives match their metadata hashes and the release
source. Hosted example analysis/test and a fresh Android consumer release build
passed without overrides. Android SDK 1.6.1 deferred collection can restart
after full cleanup in the same process; iOS SDK 1.5.2 retains `restartRequired`.
[Release and verification record](release-1.2.0.md),
[task 23 acceptance](task-23-collection-lifecycle.md).

Android update, 2026-11-13: SDK/BOM/Gradle plugin 1.6.1 from Maven Central and
runtime pause/enable are accepted with an explicit Kotlin file/line limitation.
[Acceptance](android-sdk-1.6.1-acceptance.md) covers release/R8 on an arm64 API 35
emulator, delivery/fields/deduplication and consent lifecycle. Java source
recovery passed; Kotlin class/method recovery passed but console file/line are
wrong. Exact-build local Retrace is the workaround. The external defect remains
open and does not block this release. Full Flutter configuration cache remains
unsupported on the audited toolchain, including without Tracer. Optional
heap/disk diagnostics retain VM-pause and offline-loss limits.
Android adapter **0.3.0** and facade **1.1.0** are published. All 11 release CI
jobs passed; a fresh hosted Android consumer built without overrides. Archive
hashes and every packaged file match the release commit.
[Publication record](publishing.md#android-sdk-161--published-2026-11-13).
Historical evidence below retains its original SDK versions and scope.

An honest ledger of what has actually been exercised, so that nothing here is
mistaken for a guarantee.

Last updated: 2026-11-13.

**Stable 1.0.0 is published:** facade and optional desktop are both available on
pub.dev. A fresh Windows release consumer using hosted dependencies only passed
analysis, build, filtering/deduplication, source frames and stop/clear.
[Publication record and archive hashes](publishing.md#stable-100--2026-10-24).
Historical 0.2.2/staged references below identify pre-release evidence.

**Ubuntu 1.0.0:** Ubuntu 22.04.5 x86_64 was accepted on a clean
QEMU/KVM VM with X11/Xvfb and no Flutter/compiler/Java runtime installation.
The optional adapter uses Sentry Flutter 9.30.1 / sentry-native 0.16.6, backend
`native`: Tracer accepts its envelopes; the old Crashpad minidump endpoint
returned 404. Three Dart error kinds and a Flutter runner SIGSEGV are confirmed
in Tracer with user/key/breadcrumb and exact-build source frames. Native maps
are applied in the crash daemon and Dart maps before SDK serialization;
server-side symbolication is not claimed. Grouping and account isolation after
clear/restart passed. Consent, offline/retry/revocation and in-flight cancellation
have separate VM/loopback evidence; all 21 Ubuntu CI scenarios passed.
See [the dated platform record](linux-preparation.md).

The C/C++ service still leaves OS/device widgets blank and may display
`Stacktrace not available` above correctly displayed source frames. Metadata
is available in Other/Context. Crash-free, sessions, performance and replay are
not claimed. Other distros, ARM64, Wayland and physical hardware are outside the
accepted baseline. Stable 1.0.0 installation and release verification are described in [desktop-migration.md](desktop-migration.md).

**Ubuntu external consumers:** isolated desktop exports with hosted facade 0.2.1
and staged facade 0.2.2 both build obfuscated release and run on the clean VM
without Flutter/compiler/Java. Filtering, deduplication, source frames and
stop/clear passed. Staged facade restores the `FlutterError` name; hosted 0.2.1
still obfuscates it. Publish dry-runs passed with zero facade warnings and the
one intentional desktop SDK-pin warning. [Evidence and release boundaries](ubuntu-consumer-acceptance.md).

**macOS 1.0.0:** the optional `apptracer_flutter_desktop` now uses
sentry_flutter 9.30.1 / Cocoa 8.58.4. Release arm64 delivery was confirmed in
Tracer; local stop/clear/offline/restart acceptance passed 55 steps. After the
lifecycle changes, two new Dart series and two native crash/restarts were run in
Test; the user showed four expected issue groups and confirmed native userId,
breadcrumb, custom keys, macOS/arm64, release/build/UUID and unhandled signal metadata.
The agent then inspected the console directly: all 8 new events appear in four
stable groups, two per type, alongside one older event in each group. No missing
events or duplicates were found in this series; fresh Dart keys/logs/Context also
match. See the
[dated evidence and limits](macos-lifecycle-acceptance.md). Restart after stop
requires a new process; server native symbolication is unsupported in the tested
integration. Aurora has a separate acceptance record above; Windows evidence is recorded below.

**macOS automation and packaging:** the separate macOS 15 arm64 CI builds the
release example, runs real loopback/lifecycle checks and retains binaries,
symbols and reports. An isolated external macOS consumer resolves the facade
and interface from pub.dev without monorepo overrides. The staged publish
dry-run retains one documented warning for the exact Sentry SDK pin; no
publication was performed. See [CI and consumer evidence](macos-ci-consumer-acceptance.md)
and [migration instructions](desktop-migration.md).

**Windows 1.0.0:** Windows 11 x64 local release acceptance now covers
the official native backend, stop/clear, persistent replay revocation, in-flight
cancellation, offline Dart/native retry, account separation and exact-build
Dart/PDB source frames. All 24 release scenarios and two external consumers
passed. App-local MSVC DLLs are bundled; tools/caches are under D:\Tools.
Eight live events were accepted by the existing C/C++ Tracer project; handled
and native source frames, keys/users/logs and grouping counts were inspected
in the console. [Detailed evidence and limits](windows-local-acceptance.md).
The current Windows preparation and runtime workflows passed all 24 scenarios
and independent PDB/minidump checks; general CI also passed. Windows 10/ARM64
remain untested. A fresh Windows 11 x64 VM without build tools passed 11
runtime/consumer checks with an unelevated token. Stable facade and desktop 1.0.0
publication is tracked in [publishing.md](publishing.md).

**iOS revocation fix:** the adapter now pins OKTracer 1.5.2, persists revocation,
purges and seals its report paths, and requires explicit deferred consent in a
new process before starting again. Physical fatal-after-stop no longer produces
a report; automatic recovery is blocked; a new consent session does not replay
old reports. Both offline and in-flight retry tests pass, as do immediate/repeated stop and
re-consent with one fresh upload and no replay. Full release acceptance still has
other platform gates; see [current evidence](native-collection-consent.md#ios-revocation-remediation--2026-10-02-late-evening).

Physical iOS follow-up is complete for the tested OKTracer 1.5.2 build:
account separation, secondary engines, missing token and cleanup failures pass.
The user confirmed native Runner and Flutter source frames in incident
`74895A7E-E5DB-4822-802B-5DC2E4B2F8E6`; the verified Xcode 27 symbol recipe
uses the optional DWARF-4 override. See [symbolication](symbolication.md).
Android/Web follow-up results and remaining dashboard confirmations are recorded
in the lifecycle section below; publication remains a separate step.

## Verified

| Claim | How |
|---|---|
| Dart stack traces of every shape parse correctly — JIT, obfuscated AOT with header, dart2js V8 and SpiderMonkey, async markers, garbage input | unit tests in `apptracer_flutter_platform_interface` |
| The verbatim stack-trace text survives end to end | unit tests |
| `appRunner` runs exactly once on success, on disabled collection, on SDK start failure, and with no implementation registered | unit tests |
| A previously installed `FlutterError.onError` / `PlatformDispatcher.onError` keeps running | unit tests |
| `stopCollection` restores the previous handlers, and only when the installed handler is still ours | unit tests |
| Repeated `initialize` does not stack handlers | unit tests |
| The same error object arriving twice is reported once | unit tests |
| `beforeSend` / `beforeBreadcrumb` can drop, rewrite, and survive throwing | unit tests |
| A missing native implementation or a `PlatformException` disables collection instead of propagating | unit tests |
| Tracer's grouping ignores file names and line numbers, and `issueKey` overrides it for non-fatals | vendor documentation, "Символизация и группировка сбоев"; the iOS key and the Android frame mapping were both designed around it |
| A pathological stack trace cannot flush the breadcrumb trail out of the 64 KiB circular log buffer | unit tests, then confirmed live on 2026-08-26: after six verbatim traces including a 128-frame one, both breadcrumbs were still the first two entries in the event's log tab, and the trace carried the `truncated, 123 more line(s)` marker |
| The web payload matches the shape captured from the vendor's own SDK | unit tests in `apptracer_flutter_http`, written against the captured request |
| The former manual transport produced valid Sentry envelopes: byte-accurate item length, hex event id, frames oldest-first, `in_app` classification, 429 back-off | [manual transport tests at v1.5.0](https://github.com/KonstantenKomkov/apptracer_flutter/tree/v1.5.0/packages/apptracer_flutter_sentry/test) |
| Android SDK coordinates, minSdk, permissions, init mechanism, generated resource names, and the one-way nature of `Tracer.disable()` | inspection of the published AAR and Gradle plugin bytecode |
| iOS SDK API signatures, architectures, deployment target | the `.swiftinterface` shipped inside `OKTracer.xcframework` 1.5.1 |
| The Tracer Licence Agreement does not prohibit publishing this wrapper | read in full (edition 29 May 2025); clause-by-clause reading in `legal.md` |
| The Kotlin plugin compiles against the real `ru.ok.tracer` 1.4.0 artefacts | `compileReleaseKotlin` in the example's Android build |
| A minified release build of an app *without* the Tracer SDK succeeds | required adding consumer ProGuard rules; R8 failed before them |
| The Swift plugin compiles and links against the real `OKTracer` 1.5.1 xcframework, and since 2026-09-02 against 1.5.2, the first release served from `nexus-external.vkteam.ru` | `flutter build ios --simulator` on the example |
| The host `Podfile` needs `use_frameworks! :linkage => :static` | `pod install` failed without it |
| `app.android-arm64.symbols` and the shipped `libapp.so` carry the same GNU build id | measured on a real obfuscated release build |
| Tracer's own bundled `dump_syms` reads the Dart symbol file and emits 7 545 named `FUNC` entries, against 0 for the stripped `libapp.so`, under the same module id | ran the binary extracted from `tracer-plugin-1.4.0.jar` |
| The real values behind Tracer's limits: 8 non-fatals per session, 10/hour with the rate limit on, 32-character `issueKey`, 64 KiB log buffer, 4-hour TTL on undelivered crashes | `ru.ok.tracer.crash.report.BuildConfig` in the 1.4.0 AAR |
| The plugin grades symbol files `BROKEN` / `CFI_ONLY` / `FULL` and skips unusable ones, and describes `additionalLibrariesPath` as the way to override symbols for a packaged library | `ParsedSymbolFile.Quality` and the plugin's own warning text, both from the bytecode |
| An incremental build can produce a release APK with no regenerated symbol file | reproduced; `tool/verify_build_id.sh` exists because of it |
| Events arrive in a real Tracer project from Android and render as intended | live run, 2026-08-26, HUAWEI CLT-L29 / Android 10, release build; checks 1–6 and 18 of the live-verification plan |
| The synthetic `DartError` groups by the injected Dart frames, not by JNI: each group is titled by its own top Dart frame | same run |
| Grouping survives a code edit: the same throw at line 135 and at line 148 stayed in one group | same run; check 20 |
| The stack trace arrives as Dart frames with file and line — `_BrokenWidget.build(package:apptracer_flutter_example/main.dart:266)` — matching the source exactly | same run |
| `issueKey`, global and per-event `customKeys`, severity mapping, and breadcrumbs with category and data all arrive on Android | same run; `[EXAMPLE-PARSE]`, `checkout_step`, `endpoint`, `dart.exception_type`, `WARNING` vs `ERROR` |
| `stopCollection` really stops delivery on Android | same run; check 18, and re-confirmed from the device log: the error tapped after `stopCollection` produces no upload |
| Breadcrumbs reach an iOS event | live run, 2026-08-26: both `[info] ui | user tapped the breadcrumb button {screen=home}` entries, delivered through `TracerLogProviderProtocol` |
| The whole iOS path works in a **release build on a real device with no debugger attached** | live run, 2026-08-27, iPhone 16 Pro / iOS 26.6.1, installed with `flutter install` and launched through `devicectl` so that nothing was attached. Both errors arrived — `FormatException: could not parse the response` and `StateError: Bad state: synchronous Dart failure` — in separate groups, one placeholder frame `??? + 0`, the breadcrumb and both verbatim traces in the log, and frames readable down to `main.dart:212`. Titles: the event page reads cleanly (`StateError: Bad state: synchronous Dart failure`), while the issue list still prefixes them with its rendering of the top frame — `[d/ild.<anonymous closure>#5ef264] + 0 - StateError: …`. What the placeholder frame bought is the disappearance of `Missing Binary image with UUID = …`, not of the prefix itself. This mattered because everything before it was measured on a simulator, where a debugger is attached and the vendor documents different behaviour for `NON_FATAL` with `traceType == .custom` |
| iOS grouping survives a code edit | live run, 2026-08-27: the same `throw StateError('synchronous Dart failure')` moved from `main.dart:176` to `:219` — an accidental but honest edit, the warm-up function added above it — and both events sit in one issue, `[d/ild.<anonymous closure>#5ef264]`, count 2. This closes check 20 on iOS, which until now rested on the argument that the key is built without file or line rather than on a run |
| Reinstalling the app counts as a new device | same issue shows 2 events and **2 devices**, and both events came from the same iPhone with an uninstall between them. Probable rather than proven: the 2026-08-26 simulator run produced the same key, and the console's window is «1 день» |
| On iOS the whole event log arrives as one record | same run: breadcrumbs and the verbatim trace share record `0`, where Android splits them into `#0`, `#1`, `#2`. It renders correctly only because frame numbers are now written `[0]` — the console's record parser would have had even more to trip over here. Re-confirmed 2026-08-27 in a release build on a device. The two events of that run show what the record actually is: the first carries the breadcrumb and its own trace, the second carries the breadcrumb and *both* traces. So each event ships the session log as of its own moment, not the session in retrospect |
| The synthesised `issueKey` groups iOS events, and produces the same keys as Android | live run, 2026-08-26: three errors, three groups, keys `d/ild.<anonymous closure>#5ef264` and `d/_BrokenWidget.build#3fc341` — identical to the Android run, which is what moving the rule into Dart was for |
| An iOS event carries only a placeholder native frame, and its title is clean | 2026-08-26. Passing the real `Thread.callStackReturnAddresses` made delivery work but filled every report with twenty frames of UIKit, CoreFoundation and libdispatch, each rendered `Missing Binary image`, and put that complaint in the title — where it is visible in the issue list. Uploading the dSYM did not help (see above). A single placeholder address satisfies the SDK's non-empty requirement and leaves one `??? + 0` line; the title shortens from `Missing Binary image with UUID = … - FormatException: …` to `+ 0 - FormatException: …`. It does not become fully clean: the console always prefixes the title with its rendering of the top frame, and for a Dart error that frame is never meaningful. The readable Dart trace travels in the attached log either way | closed |
| An uploaded iOS dSYM **is** applied to fatal reports | live crash on a real iPhone, 2026-08-26, raised with the vendor's own `TracerFactory.raise(crash: .fatal)`: the report resolves our frames down to file and line — `AppDelegate.swift line 42`, `FlutterChannels.mm line 322`. Only Apple's own images (`libswiftCore`, `libdispatch`, `UIKitCore`) stay unresolved, which is expected |
| An uploaded iOS dSYM is **not** applied to non-fatal reports | measured 2026-08-26 twice: the simulator dSYM was uploaded (`{"success":true}`), and events produced afterwards still render every frame as `Missing Binary image with UUID = 5602aff4…` — the very UUID inside the uploaded archive. Re-uploading with the vendor's own metadata convention (`versionName=Runner`, `versionCode=1.0.0`, as their Run Script phase sends it) changed nothing. Whether a genuine native crash symbolicates is a separate question, untested |
| Tracer accepts an iOS dSYM upload | live upload, 2026-08-26, through `tool/upload_ios_dsym.sh`: `{"success":true}` for a 1.4 MB archive. The dSYM's `Runner.debug.dylib` UUID matched the one the console complained about |
| A native crash from a Flutter host reaches the iOS project | same run; the app has to be reopened for the report to upload, as on Android |
| iOS delivery works: the SDK accepts the non-fatal and uploads it | live run on a simulator, 2026-08-26, after the fix: `event ASSERT_REPORTER: ok <uuid>` → `POST /api/crash/upload?…&type=NON_FATAL` → `upload ASSERT_REPORTER: ok, attemptsCount: 0` |
| The iOS SDK reports nothing about a submitted non-fatal unless a delegate is attached | `send(nonFatal:)` returns `Void`; `TracerServiceDelegate` is the only channel, and `TracerLogDestination.console` the only way to see the SDK's own log. Both are now wired to `TracerOptions.debug`, which is what turned a silent failure into a one-line diagnosis |
| A synthesised `issueKey` reaches Tracer and creates its own group | live run, 2026-08-26, after the fix; the key computed independently matched the one the console shows |
| A native crash from a Flutter host reaches the project as its own `NATIVE` event, separate from `DartError` | live run, 2026-08-26; `SIGSEGV`, crash address, and a dump of all 39 threads with modules and offsets. Triggered with `Process.sendSignal`, so the crashed thread's stack is libc and ART rather than application code — arrival and readability are proven, application-code symbolication is not |
| Tracer's backend resolves modules against uploaded symbols and names the ones it could not resolve | same report: `No symbols found for these libs (2): base.apk, libtracernative.so` |
| ANR reporting is gated on API 30 in `tracer-crash-report` 1.4.0 | `AnrReporter.collect` opens with `SDK_INT < 30 -> emptyList()`, then reads `getHistoricalProcessExitReasons` filtered on `REASON_ANR`; read from the AAR bytecode, confirmed absent on an Android 10 device and present on an API 35 emulator |
| An ANR from a Flutter host reaches the project and the server accepts it | live run on an API 35 emulator, 2026-08-26: `Spotted ANR` → `Detected crash with type ANR` → `POST /api/crash/uploadAnr` → `{"success":true}`. The system records `REASON_ANR` only when it kills the process while the main thread is still stuck, so the block has to outlast the dialog |
| An ANR report names the code that blocked the main thread | the event's title is `MainActivity.configureFlutterEngine$lambda$1$lambda$0`, `MainActivity.kt` — the blocking lambda itself. The main-thread stack comes from the system's own ANR trace, not from the SDK's watchdog: the same report logged `No main snapshots to attach`, because `setExperimentalAnrSnapshotsEnabled` is off by default. That flag buys the *history* of the stall, not the stack at the end of it |
| Tracer accepts the staged Dart symbol files through `additionalLibrariesPath` | live upload, 2026-08-26: the plugin logged `Uploading libapp.so:<id>` for all three staged architectures, with build ids matching the files `prepare_dart_symbols.sh` produced, and the build succeeded |
| The staged `libapp.so` *replaces* the stripped one rather than joining it, raises no conflict warning, and needs no `forceUploadNativeSymbols` | `CollectSymbolsTask` bytecode, 2026-08-27: the second walk removes the matching (name, build id) entry before adding its own; `handleSameSymbols` treats `FULL` over `CFI_ONLY` as "assuming symbol upgrade" and does not set `libConflictFound`; the force flag gates the non-`FULL` drop first and `nativesymbol/exists` only after. Corrects an earlier reading: the `Uploading them anyway due to forced upload` line of the 2026-08-26 run belonged to the non-`FULL` drop, not to the exists check |
| `--split-debug-info` alone makes Dart stack traces address-only; `--obfuscate` has no effect on their shape | measured 2026-08-27, three release builds of one throwaway app on an Android 15 arm64 emulator. Plain release printed `#0 innermostProbeFunction (package:dwarf_probe/main.dart:5)`; both `--split-debug-info` builds printed the `build_id:` header and `_kDartIsolateSnapshotInstructions+0x…`. `flutter symbolize` decoded the unobfuscated one to file, line and column. Confirms the flag reading of `flutter_tools`, where `--dwarf-stack-traces` hangs on `--split-debug-info` alone. **This corrects two earlier statements in `symbolication.md`** that called the split-without-obfuscate build readable |
| `--split-debug-info` alone already keeps Dart function names out of the shipped `libapp.so` | same three builds: the probe function's name is present in the plain build's `libapp.so` and absent from both split builds, while both symbol files carry it. `--obfuscate` on top saved a further 65 KB |
| Tracer has no Dart symbolication of any kind | vendor answer, 2026-08-27, to sub-point «в» of question 1: «В Tracer нет поддержки стектрейсов на Dart и нет никакого способа накатить debug-файл dart на стектрейс». Neither half is about obfuscation: the backend does not read a Dart trace as a trace in any build, and the debug-file half only costs anything where `--split-debug-info` produced one |
| Tracer's backend matches uploaded symbols by the `.note.gnu.build-id`-derived module id, not by a hash of the file | vendor answer, 2026-08-27: «сопоставление как у minidump-stackwalk — по этим типаууидам от .note.gnu.build-id». `ParsedSymbolFile.originalLibHash` is a client-side SHA-1 used only by `handleSameSymbols` and never uploaded (bytecode) |
| Uploaded Dart symbols are **never applied**: the SDK's crash reporter records `libapp.so` with a zero build id and a base short by the code segment's file offset | live crash inside Dart AOT code, 2026-08-27, on an obfuscated release with the symbols already uploaded. Report: `libapp.so + 0xa5234`, id `000…0`, where the real address is `0x155234` and the id is `F99DCFDB6338…30`. The reporter identifies a module by the mapping the address falls in and reads the ELF identity from that mapping's start; `libapp.so` keeps its code at file offset `0xb0000`, so that mapping begins mid-file, with no ELF header and no `.note.gnu.build-id`. Same for `libflutter.so` (code at `0x454080`); the vendor's own `libtracernative.so`, code at `0x0`, is unaffected |
| No application-side workaround exists for it | measured 2026-08-27, three runs on one build id. `useLegacyPackaging = true` fixes only the module name (`base.apk` → `libapp.so`). Patching the shipped `libapp.so` so its first `PT_LOAD` is executable — which puts an ELF header at the start of the file's lowest executable mapping — produced an app that runs and a report identical to the byte: the reporter does not look at the file's other mappings |
| The whole loop works end to end on an obfuscated release: the verbatim trace the package writes into the event log feeds `flutter symbolize` and comes back with file, line and column | live run, 2026-08-26: `#0 _HomePageState.build.<anonymous closure> (.../example/lib/main.dart:184:21)`, decoded from the log entry with the symbol file of that build. No backend involvement — this is the fallback that makes an obfuscated release readable even if Tracer never applies Dart symbols |
| An obfuscated Dart error arrives address-only and stays grouped | live run on an obfuscated release, 2026-08-26: top frame `dart.obfuscated._kDartIsolateSnapshotInstructions+0x1db387` (that synthetic class is called `dart.unsymbolized` since the 2026-08-27 rename), and the caller-supplied `issueKey` held the group together. Without a key such builds would group on addresses, which move with every build |
| `maxStackFrames` truncation applies: a 130-frame Flutter build trace arrived cut to the 128-frame default | same run |

## Not verified

| Claim | Why not | Risk |
|---|---|---|
| ~~Events arrive in a Tracer project from **iOS and web**~~ | **Both done 2026-08-26** and recorded in the confirmed table: iOS on a simulator for the non-fatal path and on a real iPhone for a native crash, web from Chrome. The row's premise about web needing a DSN was itself wrong — see the Sentry row below | closed |
| ~~`TraceType.custom(callStackAddresses: [])` is accepted by the iOS SDK~~ | **It is not.** Measured 2026-08-26: the SDK answers its delegate with `callStackAddresses is empty` from `CrashReporterService.getThreadInfo` and drops the event before any network call, so nothing whatsoever reached the iOS project. Fixed by passing `Thread.callStackReturnAddresses`; the upload then succeeds | closed |
| ~~The synthesised iOS `issueKey` **survives a code edit**~~ | **Closed 2026-08-27** by a run on the device; see the confirmed table above | closed |
| Aurora has a native Tracer SDK, and it is C/C++ | vendor documentation, 2026-08-26: the project is created with the **C/C++** platform, integration is `libtracernative.so` and `tracer_init(app_key, storage_dir)`, and crashes arrive as minidumps from the system `crash-dumper`. None of that is reachable from Dart | Dart errors can travel over HTTP; native crashes on Aurora need the vendor's C/C++ SDK |
| Source maps resolve a minified web stack back to Dart | live run on a dart2js release build, 2026-08-26, after `tool/upload_web_sourcemaps.sh`: the event is labelled `minified` and its frames read `(../../../lib/main.dart:190:21) _HomePageState.build.<anonymous function>`. Paths arrive relative, which is how dart2js records them; matching worked regardless |
| Breadcrumbs, custom keys and `userId` now reach a web event | implemented and measured 2026-08-27. Until then `recordLog`, `setCustomKey`, `removeCustomKey` and `setUserId` in `TracerHttpTracer` were empty methods: on web none of it was sent at all. Breadcrumbs travel in `logsFile` as base64 of `#<index> <epoch millis> | <text>` rows, capped at 64 000 bytes — read from `LogsData` in `@apptracer/sdk` 2.6.9 and confirmed live, the console splitting the breadcrumb and the verbatim trace into records `#0` and `#1` |
| Custom keys have to be sent twice on web | measured 2026-08-27 by sending one event each way. The vendor's own SDK puts them in `uploadBean.tags` as `key=value`; the console's «Данные» tab reads `properties` and ignores `tags`. The event with keys only in `tags` showed none, the event carrying both showed `checkout_step: 3` and `endpoint: /orders` |
| A `200 {"success":true}` from the web ingest proves only that the token is valid | measured 2026-08-27: a body that is not JSON at all, and a JSON body of the wrong shape, both answered `200 {"success":true}`. Only a bad token answers `400 {"errorCode":"INVALID_PARAMETERS",…,"message":"Required app info is missing. Check used token."}`. So the response cannot tell a parsed payload from a discarded one, and only the console can |
| `trackSession` is not needed for events to be accepted | read from the SDK bundle, 2026-08-27: `SessionUploader` is a separate module posting `RUNNING`/`CRASH`/`BLANK`, unrelated to `/api/crash/uploadBatch`. It feeds the crash-free metric, which this package does not report |
| `stopCollection` stops delivery on web | live run 2026-08-27: after the button, an error that would have uploaded produced no request at all |
| `issueKey` groups web events | live run 2026-08-27: three events sent from three separate `flutter run` sessions with `issueKey: EXAMPLE-PARSE` landed in one issue, count 3. The key rides in `uploadBean.properties.issueKey`, and the console shows it in the issue title as `[EXAMPLE-PARSE]` |
| Debug web frames render after conversion to V8 syntax | Reconfirmed 2026-10-02 from the user's expanded `[dart/StateError/build]` event: runtime `throw_` is followed by `build (package:apptracer_flutter_example/main.dart:386:5)` and Flutter framework frames. The application frame matches the intentional throw in the current example. Older events still show `Stacktrace not available`; the original 2026-08-27 observation predates conversion of DDC frames. This confirms this debug event only; release/source-map verification remains open. See [web-protocol.md](web-protocol.md). |
| On web, one browser can count as several devices | same run: three events, three devices. `deviceId` lives in `localStorage` under `apptracer_flutter.deviceId`, so it is per origin, and `flutter run` serves each session from a fresh random port. Anything that clears site storage does the same. The same shape as the iOS reinstall observation above |
| Dart errors reach the project from a real browser | live run in Chrome, 2026-08-26, on the rewritten transport: the event arrives, the platform is recognised (`Chrome 151`, `Mac OS`), and under `flutter run -d chrome` the frames read straight against Dart sources — `package:apptracer_flutter_example/main.dart 190:21` — because DDC keeps that mapping at runtime. A release build compiles through dart2js and will need source maps instead |
| Tracer accepts the rewritten web payload | live probe into the real JS project, 2026-08-26: `200 {"success":true}`, and the event appears in the console. A second probe differing only in stack-trace shape showed that JavaScript-style frames (`at name (url:line:col)`) are parsed into a structured stack, while Dart VM frames (`#0 name (package:…)`) are only stored as text — which costs nothing, since `dart2js` produces the former |
| **The web half of the Sentry premise did not survive contact** (see [web-protocol.md](web-protocol.md)) | `design-decisions.md` claimed Tracer ingests over the Sentry protocol on every platform, citing nothing. Half of that is true — the vendor documents Sentry ingest for platforms with no Tracer SDK, with a DSN issued when the project is created through VK Cloud — but not for web, which has its own SDK and no DSN. Measured 2026-08-26: a JS project hands out no DSN, and the vendor's own `@apptracer/sdk` 2.6.9, unpacked from npm, posts to `sdk-api.apptracer.ru/api/crash/uploadBatch`, `/api/crash/trackSession` and `/api/perf/upload`, authenticating with the same `appToken` as Android and carrying `versionName`/`versionCode`. There is no Sentry anywhere in it | web delivery is not merely unverified: the route it was built for may not exist |
| Delivery from **desktop and Aurora OS** | Desktop 2.0.0 is published. Facade 2.0.0 adds the separate Aurora source adapter. Optional macOS and Ubuntu adapters have live delivery and lifecycle evidence; Ubuntu also has client-resolved Dart/native source frames, grouping and account isolation on the accepted x64 VM baseline. Windows 11 x64 local lifecycle, Dart/native source frames, live delivery and external consumers passed; a fresh Windows 11 x64 VM without build tools also passed 11 runtime/consumer checks; other Windows targets remain outside the evidence; Aurora has a separate signed RPM acceptance record above | [acceptance summary](tasks/development_completed_v1.md#task-11), [macOS evidence](macos-lifecycle-acceptance.md#task-11), [Ubuntu evidence](linux-preparation.md), [Aurora release](aurora-release.md) |
| ~~Clause 4.2.4 of the licence is not read as covering an integration wrapper~~ | **Answered 2026-08-27: the vendor does not object**, to the reading or to the name. This was the last thing blocking publication. Summarised rather than quoted — see [legal.md](legal.md) | closed |
| ~~Tracer's backend *applies* the staged Dart symbols~~ | **Measured 2026-08-27: it does not, and cannot.** This row used to say a native crash inside Dart AOT code «cannot be provoked» because `Process.sendSignal` lands in libc. It can: a store through a `dart:ffi` pointer to an unmapped address compiles to an instruction inside `_kDartIsolateSnapshotInstructions`, and the example has a button for it. The report that came back carries `libapp.so + 0xa5234` with a zero build id, against the real `0x155234` and id `F99DCFDB6338…30`, so nothing is matched. Cause in the confirmed table above | closed; `flutter symbolize` on the verbatim trace is the route, and check 15 closed it. Closed from the other end too: the vendor states there is no Dart symbolication at all, so this is not a scenario waiting on a fix |

## Open findings from the live run

Recorded so they are not lost between sessions. Dated 2026-08-26 unless stated.

| Finding | Detail | State |
|---|---|---|
| **Android grouping keys on the top frame's class and method alone** — fixed | Three events — `StateError: synchronous Dart failure` at two different lines, and `TimeoutException: unawaited future failure` at a third — landed in one group. Different types, different messages, different stacks below the top frame. The one thing they share is a top frame reading `_HomePageState.build.<anonymous closure>`. In a Flutter app most handlers are anonymous closures inside one `build`, so unrelated errors collapse together. | **check 4 failed**, then fixed and re-confirmed against the project the same day: an `issueKey` is now synthesised from the error type plus the innermost named frame whenever the caller supplies none. The rule iOS already used, moved into Dart (`SyntheticIssueKey`) so both native platforms share one implementation. A `StateError` and a `TimeoutException` from one call site now land in separate groups. Groups created before the fix stay merged — Tracer has no way to rewrite history |
| The console's log record format is `#N time | category | type | …` | the vendor documents it for Sentry-SDK users: breadcrumbs are rendered as that line. It is the same format whose parser choked on a multi-line stack trace, and it explains why: our trace carried `#N` of its own |
| The console's log table hunts for the next record number and finds Dart's frame numbers — fixed | The console looks for the *next* record marker in sequence — `#3` after `#2` — and expects `#0 timestamp | text` where it finds one; its own message is `Match line error, expected format: #0 timestamp | text`. A trace sitting in record `#2` hands it a `#3` of its own a few lines down. An obfuscated trace escapes by accident: Dart numbers those frames `#00`, `#01`, so a parser hunting for `#2` never matches. Two dead ends on the way: entry size (2651 bytes rendered, 3580 did not — coincidence), and indentation (a leading space changed nothing, the parser found `#3` anyway). | fixed and confirmed live the same day: `defuseFrameNumbers` rewrites frame numbers to `[0]`, `[1]` on readable traces only, and the table view now renders the whole entry with its breadcrumbs. An obfuscated trace still goes byte for byte, because `flutter symbolize` needs it and the console renders it correctly anyway |
| The vendor's list of collected device fields is a lower bound | The event also carries **free RAM**, which the vendor does not document. Everything else observed matched `privacy.md`. | `privacy.md` updated |
| The event title reads `DartError: <DartType>: <message>` | The JVM class of the wrapper is always `DartError`; the Dart type is prepended to the message on purpose, because the wrapper class says nothing useful. The plan expected the bare `<DartType>: <message>`. | by design; plan corrected |
| `System.getenv` in a Gradle build script reads the *daemon's* environment | The daemon is reused across builds, so tokens exported after it started stay invisible and the build fails with "no tokens" against a fully populated env file. | fixed: `providers.environmentVariable` in `tracer.gradle` and in every copyable snippet |
| `-Ptracer.enabled=true` is not optional for the example, and `--dart-define=TRACER_APP_TOKEN` does nothing on Android | Without the flag neither the SDK nor the `tracer_app_token` resource is present, and the plugin reports itself disabled. The Android token comes from the Gradle plugin. | fixed: `Makefile` targets, plan step 3.3, example README |

## How to close the gaps

Full checklist: [live-verification-plan.md](live-verification-plan.md). The short version:

1. Create a Tracer project per platform and export its pair of tokens; the
   example's README names the variables.
2. Run the example on a device: `make example-android` (release plus
   `-Ptracer.enabled=true`; on Android `--dart-define` does nothing, the token
   comes from the Gradle plugin).
3. `make example-live-check` drives the buttons on the device and prints what
   is left to confirm by eye. The available project tokens are ingest/upload credentials; console verification
   remains manual in this checkout: the event appears, the title reads
   `DartError: <DartType>: <message>`, the stack is readable, the breadcrumbs
   are in the log tab, and the custom keys are in the data tab.
4. Record what happened in this file and in `symbolication.md`.

Until step 4 is done for a platform, treat that platform as unproven and keep
the version below `1.0.0`.

## Native consent lifecycle — 2026-10-02

Android SDK 1.4.0 release/R8 on API 35 passed cold start, offline and held-response
revocation, account separation, three secondary engines, Activity recreation,
SIGSEGV/JVM/ANR after revocation, preserved re-consent without replay, missing
SDK/token and initial/stop cleanup failures. Authorized ANR, SIGSEGV and JVM
recovery are confirmed in Tracer. JVM/ANR names are readable; native minidump
symbolication remains partial (zero-ID modules and no full vendor symbols). The
optional-SDK APK build exposed and fixed a missing javax.inject.Provider R8 rule.
All 22 native Gradle tests pass. iOS physical acceptance for pinned OKTracer 1.5.2
is complete, including Runner/Flutter native source frames.

Web/HTTP clears account buffers, discards off-state diagnostics and recreates its
owned client after stop. VM/Chrome tests and the release live restart probe pass.
The user's release stack exposed an anonymous V8 parsing defect (URL treated as
member, null:0:0 serialized); parser and payload regressions now cover the fix.
The user confirmed the fresh anonymous frame resolves to
`integration_test/live_verification_test.dart` and `main.<anonymous function>`.
The displayed line 147 differs from the capture line 144; this confirms restored
source lookup, not exact coordinate fidelity for every optimized frame.
The tested collection/revocation acceptance is complete. See
[dated evidence and symbolication limits](native-collection-consent.md).
All six Android/iOS/Web packages were published to pub.dev as stable `0.2.0`
on 2026-10-03 from tag `v0.2.0`. Sentry remains unpublished, and downstream
applications have not been migrated.
