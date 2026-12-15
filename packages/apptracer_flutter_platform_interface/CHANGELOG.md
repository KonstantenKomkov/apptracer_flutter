# Changelog

All notable changes to this package are documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this package adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
While the version is below `1.0.0`, a breaking change bumps the minor version,
as pub.dev expects.

## 0.3.2 - 2026-12-15

- Add rate limits, privacy filters, delivery outcomes and optional queue control.
- Support explicit removal of nullable options in `copyWith`.
- Handle a failing stack formatter without raising a second error.

## 0.3.1 - 2026-11-24

- Add the optional Dart-only `auroraAccountScope` option and a platform hook to
  invalidate a prepared native start on consent withdrawal.

## [0.3.0] - 2026-11-23

- Add shared `TracerDeliveryDiagnostic`, `TracerDeliveryState` and listener contract
  with backend/operation metadata. `TracerOptions.deliveryListener` remains Dart-only.
- Move negative-limit errors from `TracerOptions` constructor assertions to
  facade startup validation in debug and release. The constructor remains
  `const` and accepts the same named parameters.

- Add the source-compatible `TracerOptions.filterErrorPolicy` with
  `sendOriginal` compatibility default and fail-closed `drop` for Dart filters.
  The policy is not serialized to native adapters and does not filter native crashes.
- Correct current-platform guidance: stable desktop support uses optional
  `apptracer_flutter_desktop` and a Sentry DSN; Web uses appToken. The inert-platform
  warning no longer directs desktop users to the legacy manual HTTP transport.

## [0.2.3] - 2026-11-22

- Events snapshot custom keys, breadcrumbs and stack frames. Breadcrumbs
  snapshot their data. Edit these collections through `copyWith`.
- Use `copyWith(removeLibrary: true, removeContext: true)` to redact Flutter
  metadata before sending an event.

## [0.2.2] - 2026-11-22

- Add the generated Pigeon API and use the typed native channel when supported. Preserve the MethodChannel fallback for previously released native adapters.

## [0.2.1] - 2026-11-13

### Added

- Add source-compatible `pauseCollection()`, `resumeCollection()`,
  `runHeapDump(tag: ...)`, `runDiskUsage()` and `setHeapDumpEnabled(bool)` to
  `TracerPlatform`, with unsupported defaults for existing implementations.
- Add `TracerDiagnosticResult` and `TracerDiagnosticState` to distinguish
  `invoked`, `disabled`, `unsupported` and `error`. Invocation does not imply
  delivery of a diagnostic sample.

### Fixed

- Exclude test/build output and local development files from standalone
  publication archives.

- Guard method-channel lifecycle/diagnostic operations against stale
  completions after pause, stop or cleanup; keep revoked collection closed.

## [0.2.0] - 2026-10-03

### Added

- Native initialization mode, collection result/state models, and source-compatible
  lifecycle methods. Existing platform implementations report unsupported operations.

### Changed

- Parse browser debug compiler (DDC) stack frames and skip Dart runtime throw
  frames when deriving grouping keys.

### Fixed

- Preserve URL/line/column for anonymous V8 frames in minified web stacks, so
  source-map lookup receives real coordinates instead of `null:0:0`.

### Removed

- Direct dependency on `meta`; use Flutter's annotation exports.

## [0.1.0] - 2026-08-28

### Added

- `TracerOptions.resolvedEnvironment`, which falls back to `prod` in a release
  build and `dev` otherwise, so an application no longer passes `environment`
  for the ordinary case. `release` and `dist` became optional in the same
  spirit: Android and iOS read the version from the application bundle.

- `TracerOptions.iosAppToken` and `TracerOptions.webAppToken`, resolved by
  `TracerOptions.resolvedAppToken`. Every platform is a separate Tracer project
  with a token of its own, and an application shipping on both iOS and web had
  to pick between them by hand; now it passes both. `appToken` remains the
  fallback, and Android is absent on purpose — its SDK reads the token from a
  resource the Gradle plugin generates. Only the resolved token is serialized,
  so an unrelated project's token never crosses the channel.

- Initial release.
- `TracerPlatform` contract and the inert `UnsupportedTracerPlatform` default.
- `MethodChannelTracer`, shared by the Android and iOS implementations, which
  degrades to "disabled" on `MissingPluginException` or `PlatformException`
  instead of propagating.
- `DartStackTrace.parse`, covering JIT frames, obfuscated AOT frames together
  with the `build_id` header, `dart2js` frames in V8 and SpiderMonkey notation,
  and the `<asynchronous suspension>` marker. Unrecognised lines are preserved
  rather than dropped, and the verbatim text is always kept.
- `TracerOptions`, `TracerEvent`, `TracerBreadcrumb`, `TracerSeverity`.
- `DartStackTrace.limitFrames`, which caps the parsed frames while leaving the
  verbatim text whole — trimming that would destroy the only artefact an
  obfuscated trace can be decoded from.

### Fixed

- Grouping on Android. Measured against a live Tracer project on 2026-08-26,
  Tracer keys a group on the top frame's class and method alone: a `StateError`
  and a `TimeoutException` thrown from two closures inside one `build` landed in
  the same group. When the caller supplies no `issueKey`, one is now synthesised
  from the error type and the innermost named frame — the rule iOS already used,
  moved into Dart so both platforms share it. Neither file nor line goes into
  the key, so editing code does not scatter a group.

- The diagnostic `UnsupportedTracerPlatform` prints on an unsupported platform
  told the reader to register `TracerHttpTracer` "with `TracerOptions.dsn`
  set". That transport authenticates with `appToken`; `dsn` belongs to the
  Sentry one, and following the message would have left collection off.

[0.2.0]: https://github.com/KonstantenKomkov/apptracer_flutter/compare/v0.1.3...v0.2.0
[0.1.0]: https://github.com/KonstantenKomkov/apptracer_flutter/releases/tag/v0.1.0

[0.2.1]: https://github.com/KonstantenKomkov/apptracer_flutter/blob/main/docs/release-1.2.0.md
