# Changelog

All notable changes to this package are documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this package adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
While the version is below `1.0.0`, a breaking change bumps the minor version,
as pub.dev expects.

## 2.1.1 - 2026-12-21

- Require `apptracer_flutter_android ^0.5.1` for Tracer Android SDK 1.7.0.
- Update the Android example to Tracer SDK and Gradle plugin 1.7.0 from
  Maven Central. The example disables tombstones when using native minidumps
  to avoid duplicate reports.

## 2.1.0 - 2026-12-15

- Add opt-in rate limits, sensitive data masking, Flutter navigation breadcrumbs
  and an error port for background isolates.
- Expose configuration checks, delivery outcomes and HTTP queue controls.
- Preserve the application error handler when formatting fails and enforce
  the UTF-8 budget for the complete stack log.
- Verify symbol archive fingerprints before upload with `--build-id`
  and keep server response bodies out of the CLI output.

## 2.0.0 - 2026-11-24

- Support the optional source-distributed Flutter Aurora adapter with platform
  interface 0.3.1. It uses the native SDK for crashes and an explicit project
  DSN for Dart errors. A deferred bootstrap also stops a previous active session.

- **Breaking:** the facade removes the deprecated exports of `TracerClient`,
  `ErrorHandlerChain`, `ErrorHandlerBindings`, `ErrorNormalizer`,
  `EventDeduplicator` and `BreadcrumbBuffer`, plus the test-only `Tracer.client`
  getter and setter. Use `Tracer` for collection, error reporting and breadcrumbs.
  [Migration from 1.x](https://github.com/KonstantenKomkov/apptracer_flutter/blob/main/docs/release-history.md#migrating-the-facade-from-1x-to-20).

## [1.5.0] - 2026-11-23

- Add typed delivery/platform-lifecycle diagnostics through
  `TracerOptions.deliveryListener`, with stable metadata and no payload or exception
  text. Listener failures are isolated and reinitialization replaces the listener.
- Validate negative breadcrumb/raw-stack/frame limits before backend startup with
  stable `invalid_max_*` errors, including deferred starts and disabled assertions.
  Negative `BreadcrumbBuffer` limits now disable buffering instead of evicting from
  an empty queue. The `const TracerOptions` API is unchanged.

- Add `TracerFilterErrorPolicy`. The default `sendOriginal` preserves existing
  behavior; `drop` prevents original Dart events, raw stacks and breadcrumbs from
  reaching the platform when their filter throws. Filter debug messages no longer
  include callback exceptions or event titles. Revisit the default before API 2.0.

## [1.4.0] - 2026-11-22

- Events and breadcrumbs snapshot their input collections. In `beforeSend`,
  use `copyWith(removeLibrary: true, removeContext: true)` to redact Flutter metadata.
- Applications should call `Tracer`. The facade still exports `TracerClient`,
  `ErrorHandlerChain`, `ErrorHandlerBindings`, `ErrorNormalizer`,
  `EventDeduplicator` and `BreadcrumbBuffer` for compatibility. These exports
  are deprecated and scheduled for removal in 2.0.0.

## [1.3.0] - 2026-11-22

- Use the typed Android and iOS bridge, isolate Android event-specific context, and retry eligible Web reports across reconnects and browser restarts. The iOS example adopts the window scene lifecycle. The common packages support Flutter 3.22 / Dart 3.4.

## 1.2.1

- Require `apptracer_flutter_android ^0.4.1` for Tracer Android SDK 1.6.2.
  To get the upload fix on Android API 23 and below, update the host BOM and
  Gradle plugin to 1.6.2 and add VK Nexus to plugin and dependency repositories.

## [1.2.0] - 2026-11-13

### Added

- Add `Tracer.pauseCollection()` and `resumeCollection()` for temporary pauses
  of an authorized session, retaining context. Logout continues to use
  `stopAndClearCollection()` followed by a new authorized `startCollection()`.
- Expose `runHeapDump(tag: ...)`, `runDiskUsage()` and
  `setHeapDumpEnabled(bool)` with typed diagnostic results. Optional Android
  modules and a synchronous heap provider require explicit host installation;
  `invoked` confirms native invocation, not successful delivery.

### Changed

- Require `apptracer_flutter_android ^0.4.0` and
  `apptracer_flutter_platform_interface ^0.2.1` for the new lifecycle contract
  and Android SDK 1.6.1 deferred session recreation after full cleanup.

### Fixed

- Invalidate pending Dart work when collection is paused or revoked, so stale
  completions cannot reopen collection or restore a previous account's context.

### Known limitations

- Same-process restart after full cleanup requires Android SDK 1.6.1 deferred
  initialization. iOS SDK 1.5.2 still reports `restartRequired`.
- Optional heap/disk modules are outside managed deferred cleanup. Heap dumps
  can pause the VM/UI; offline diagnostic samples may be lost without retry.

## [1.1.0] - 2026-11-13

### Added

- Require Android adapter `^0.3.0` for Tracer SDK 1.6.1 runtime pause/enable
  support through the existing `startCollection` API. Full stop/clear still
  requires a new process; build-time disable cannot be undone at runtime.

### Changed

- Update Android setup and example to Maven Central, BOM/Gradle plugin 1.6.1,
  and separate mapping/native upload controls. iOS, Web and optional desktop
  retain their existing compatible implementations.

### Known limitations

- Tracer's Kotlin crash file/line recovery is incorrect in the accepted probe;
  use local Retrace with the exact full mapping. Delivery and class/method
  recovery passed. The external defect remains open.
- Full Flutter assemble configuration cache remains unsupported on the audited
  toolchain; optional heap/disk diagnostics retain VM-pause/offline-loss limits.

## [1.0.0] - 2026-10-24

### Added

- Stable desktop integration through the optional `apptracer_flutter_desktop`
  1.0.0 package for Windows, macOS and Ubuntu Linux. Existing Android, iOS and
  Web implementations keep their compatible published versions.
- Document hosted desktop installation and the tested platform scope.

### Fixed

- Preserve the `FlutterError` exception type name in obfuscated Dart AOT builds.
- Exclude generated test output and development overrides from standalone
  publication archives.

## [0.2.1] - 2026-10-16

### Changed

- Require `apptracer_flutter_android ^0.2.1` for Tracer Android SDK 1.5.2
  compatibility and opt-in tombstones on Android 12+.
- Update Android setup, vendor repositories and the example to SDK / Gradle
  plugin 1.5.2; enable tombstones in the native example configuration.
  Dart options and the other platform implementations are unchanged.

## [0.2.0] - 2026-10-03

### Added

- Explicit deferred collection start, lifecycle results, and stop with cleanup.
  Bootstrap invokes `appRunner` once; revocation immediately discards Dart
  diagnostics and rejects late start results.

### Changed

- Require the matching `^0.2.0` platform adapters and interface.
- Correct iOS symbol upload metadata to match the vendor: app name in
  `versionName`, marketing version in `versionCode`. The CLI now requires
  `--app-name` for iOS; the obsolete `--build` option is rejected.
- Upload only dSYM bundle contents from an iOS build directory and refuse
  uploads without DWARF files; exclude application binaries and other build files.

### Fixed

- Exclude the example's monorepo dependency overrides from the published archive.

## [0.1.2] - 2026-09-02

### Changed

- `apptracer_flutter_ios` is now required at `^0.1.2` rather than `^0.1.1`.
  On 2026-08-31 the vendor moved the `OKTracer` binaries to
  `nexus-external.vkteam.ru` and took the old host down, so every SDK release
  before 1.5.2 fails to download. `apptracer_flutter_ios` 0.1.2 is the version
  that requires `OKTracer >= 1.5.2`; with the looser constraint an application
  that upgraded this package would keep its locked 0.1.1, whose floor still
  admits the versions that no longer exist. See that package's changelog for
  the migration step (`pod update OKTracer`).
- `apptracer_flutter_android` is now required at `^0.1.1` rather than `^0.1.0`.
  0.1.1 is the version that stopped applying the Kotlin Gradle Plugin, and with
  the looser constraint an application that upgraded this package kept its
  locked 0.1.0 — and with it Flutter's "plugins that apply Kotlin Gradle Plugin
  (KGP)" warning naming `apptracer_flutter_android`.

### Removed

- The `meta` dependency, which nothing used. The only annotation in this
  package is `@visibleForTesting`, and it arrives through
  `package:flutter/foundation.dart`, which re-exports it — there is no
  `import 'package:meta/meta.dart'` anywhere here. Resolution is unaffected:
  `meta` stays in the lockfile as a transitive dependency of Flutter itself.
  What goes away is a `^1.12.0` constraint this package had no business
  stating.

## [0.1.1] - 2026-08-30

### Added

- `dart run apptracer_flutter:install_ios_dsym_phase`, which adds the dSYM
  upload build phase to `Runner.xcodeproj`. On CocoaPods the podspec does this
  at `pod install`; an application on Swift Package Manager evaluates no
  podspec, so the step has to be run once by hand. The command finds
  `apptracer_flutter_ios` through the package config and runs the script that
  ships there, so nobody has to dig a path out of the pub cache. Running it
  again refreshes the existing phase instead of adding a second one.

  It needs Ruby with the `xcodeproj` gem — the pair CocoaPods itself runs on —
  and says so when they are missing, along with the file to paste into Xcode
  instead.

### Changed

- Requires `apptracer_flutter_ios` `^0.1.1`, which is where the script the new
  command runs became runnable as a command. Under `^0.1.0` a resolution could
  pick 0.1.0, where that file only defines a method, and the command would
  report success having done nothing.

## [0.1.0] - 2026-08-28

### Added

- `dart run apptracer_flutter:upload_symbols ios|web`, which uploads iOS dSYMs
  and web source maps. Android needs none of it — the Gradle plugin does it
  during the build — and on iOS the vendor's Fastlane plugin does the same on
  archive; web had no tool at all. It reads the version from `pubspec.yaml`,
  takes the token from `--token` or `TRACER_PLUGIN_TOKEN`, and exits non-zero
  unless the server confirms, because an ingest that answers 200 to a body it
  did not understand cannot be trusted on the status code alone. No new
  dependency: the archive is built with `dart:io`'s raw deflate rather than
  `package:archive`, which would otherwise ship in every application.

- Initial release.
- `Tracer.initialize` runs the application inside a guarded zone and calls
  `appRunner` exactly once in every scenario, including disabled collection, a
  platform SDK that fails to start, and a platform with no implementation.
- Captures `FlutterError.onError`, `PlatformDispatcher.instance.onError` and
  guarded-zone errors, chaining to any handler that was already installed and
  restoring it on `stopCollection`.
- Deduplicates an error object that reaches the integration through more than
  one route.
- Breadcrumbs with a bounded buffer, mirrored into the native log buffer so that
  native crashes carry the trail too.
- `beforeSend` and `beforeBreadcrumb` hooks; a hook that throws is logged and
  ignored rather than losing the event.
- Custom keys, user id, and manual error reporting with `severity` and
  `issueKey`.
- `maxRawStackTraceLogBytes` and `maxStackFrames` bound what a pathological
  stack trace can do. Android's log buffer is circular and 64 KiB, so an
  unbounded trace would evict the whole breadcrumb trail; the verbatim text is
  truncated at a line boundary, keeping the `build_id` header and the frames
  nearest the throw.

### Changed

- Android setup no longer asks for a line of manifest. The non-fatal rate limit
  that `ru.apptracer.flutter.TracerApplication` used to carry is applied by
  `apptracer_flutter_android` itself, at process start, so an application
  without an `Application` class of its own gets 10 non-fatals per hour instead
  of the SDK's silent 8 per session with nothing to configure. Applications that
  do have one still override it, and still subclass `TracerApplication` to keep
  the limit.

### Fixed

- The verbatim stack trace now renders in Tracer's log table. The console
  scans the log for the next record marker in sequence — `#3` after `#2` — and
  expects `#0 timestamp | text` where it finds one; a Dart stack trace hands it
  frame numbers that look exactly like that, so the table view showed
  `Match line error` and nothing else. Frame numbers in a readable trace are
  now written `[0]`, `[1]`. An obfuscated AOT trace is untouched byte for byte,
  so `flutter symbolize` still accepts it, and the console never mistook its
  `#00`-style frames for records anyway.

- Grouping on Android. Measured against a live Tracer project on 2026-08-26,
  Tracer keys a group on the top frame's class and method alone: a `StateError`
  and a `TimeoutException` thrown from two closures inside one `build` landed in
  the same group. When the caller supplies no `issueKey`, one is now synthesised
  from the error type and the innermost named frame — the rule iOS already used,
  moved into Dart so both platforms share it. Neither file nor line goes into
  the key, so editing code does not scatter a group.

- The documentation said the package adds no device identifier of its own.
  That was never true of the web path: the implementation mints a UUID, keeps
  it in `localStorage` under `apptracer_flutter.deviceId` and sends it as
  `deviceId` on every event, together with the page host, screen metrics and
  visibility state. The README and `docs/privacy.md` now say what actually
  goes out, and name `deviceId` as the install identifier it is. Whether the
  ingest would take an event without it is left unclaimed — the server answers
  `200` to a malformed body, so its absence cannot be tested.

[1.0.0]: https://github.com/KonstantenKomkov/apptracer_flutter/compare/v0.2.1...v1.0.0
[0.2.1]: https://github.com/KonstantenKomkov/apptracer_flutter/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/KonstantenKomkov/apptracer_flutter/compare/v0.1.3...v0.2.0
[0.1.2]: https://github.com/KonstantenKomkov/apptracer_flutter/compare/v0.1.2...v0.1.3
[0.1.1]: https://github.com/KonstantenKomkov/apptracer_flutter/compare/v0.1.1...v0.1.2
[0.1.0]: https://github.com/KonstantenKomkov/apptracer_flutter/releases/tag/v0.1.0

[1.2.0]: https://github.com/KonstantenKomkov/apptracer_flutter/blob/main/docs/release-1.2.0.md
