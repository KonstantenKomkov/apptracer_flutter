# Changelog

All notable changes to this package are documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this package adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
While the version is below `1.0.0`, a breaking change bumps the minor version,
as pub.dev expects.

## 0.3.1 - 2026-12-15

- Expose pending event counts, byte totals and deadline-aware queue flushing.
- Cancel pending delivery on consent withdrawal and preserve retry deadlines.

## [0.3.0] - 2026-11-23

- Move delivery diagnostics to the shared platform-interface contract and add
  backend/operation metadata. `TracerOptions.deliveryListener` supersedes the legacy
  constructor listener without duplicate events. `recordError` now completes after
  queueing instead of awaiting the first HTTP response.
- Document automatic Web delivery, manual HTTP registration for custom integrations,
  and the separate optional adapter for supported desktop configurations.

## [0.2.1] - 2026-11-22

- Bound HTTP uploads by timeout, attempt count, queue size and age. Retry transient failures with jitter and support both forms of `Retry-After`.
- Support injectable queue storage and delivery diagnostics. Stop/clear serializes cleanup with pending writes and reports cleanup failures.

## [0.2.0] - 2026-10-03

### Added

- Support explicit start and stop-with-cleanup for HTTP/Web. Discard logs, keys,
  user ID and token at stop; reject diagnostics while off. Recreate an owned HTTP
  client at the next start so re-consent can send events again.

### Changed

- Normalize symbolic Dart debug/VM frames to JavaScript V8 syntax for the Tracer
  stack parser, retaining the original event trace.
- Require platform interface `^0.2.0` for the lifecycle contract. Native deferred
  lifecycle operations remain unsupported by this HTTP transport.

### Fixed

- Preserve anonymous release web frame coordinates in `JS_STACKTRACE` payloads.
- Log only the type of an upload failure to avoid exposing tokens in request URLs.

### Removed

- Direct dependency on `meta`; use Flutter's annotation exports.

## [0.1.0] - 2026-08-28

### Added

- The transport reads `resolvedEnvironment`, and takes `versionCode` from
  `dist` when it is set, so a real build number is reported rather than one
  derived from the version name — `1.2.3` and `1.2.3+7` were otherwise the
  same build.

- The transport reads `TracerOptions.resolvedAppToken`, so `webAppToken` is
  honoured where it is set.

- Initial release.
- `TracerHttpTracer`, a pure-Dart `TracerPlatform` that posts to Tracer's own
  ingest — `POST /api/crash/uploadBatch`, authenticated by the project's
  `appToken`. Used by web, and registered by hand on desktop and Aurora OS.
- `TracerClientFacts` with a browser implementation in `apptracer_flutter_web`
  and `PlatformClientFacts` elsewhere.
- A network failure never propagates into the host application.

- Breadcrumbs, custom keys and `userId`. Breadcrumbs travel in `logsFile` as
  base64 of `#<index> <epoch millis> | <text>` rows, capped at 64 000 bytes
  with the oldest dropped first — the format `LogsData` in `@apptracer/sdk`
  2.6.9 uses, and the one the console's log table insists on.
- `TracerLogBuffer`, holding that log, with the row format pinned by tests.

### Changed

- Custom keys are sent both as `uploadBean.properties` and as
  `uploadBean.tags`. The vendor's SDK sends only tags, but the console's data
  tab reads only properties; measured 2026-08-27 by sending one event each way.

### Note on the name

Released as `apptracer_flutter_http`. It was written as
`apptracer_flutter_sentry` and spoke the Sentry protocol, on the belief that
Tracer ingests that way on platforms without a native SDK. Measured against a
live project on 2026-08-26, no project is issued a DSN and the vendor's own SDKs
post to their own API, so both the name and the protocol were replaced before
the first release.

[Unreleased]: https://github.com/KonstantenKomkov/apptracer_flutter/compare/v1.3.0...HEAD
[0.2.0]: https://github.com/KonstantenKomkov/apptracer_flutter/compare/v0.1.3...v0.2.0
[0.1.0]: https://github.com/KonstantenKomkov/apptracer_flutter/releases/tag/v0.1.0
