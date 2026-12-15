# Filtering and event context

## Manual reporting and keys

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

Tracer.log('user tapped checkout', category: 'ui');
await Tracer.setCustomKey(key: 'checkout_step', value: '3');
await Tracer.removeCustomKey('checkout_step');
```

Event keys can override persistent keys. Starting with version 0.4.2, the Android adapter
restores native scope after each Dart report. See the [verified scope and concurrency limits](android-event-context.md).

`issueKey` overrides grouping. Without it, the package derives a key from the
error type and innermost named frame, excluding file and line number.

## beforeSend and beforeBreadcrumb

```dart
TracerOptions(
  filterErrorPolicy: TracerFilterErrorPolicy.drop,
  beforeSend: (event) => event.message.contains('@')
      ? event.copyWith(message: '<redacted>')
      : event,
  beforeBreadcrumb: (crumb) => crumb.category == 'auth' ? null : crumb,
)
```

Returning `null` drops the event or breadcrumb under either policy. When
`beforeSend` or `beforeBreadcrumb` throws, the facade applies
`TracerOptions.filterErrorPolicy`.

- `sendOriginal` is the default and keeps the original value. An enabled
  `privacyFilter` then masks it.
- `drop` discards the value without retrying the hook. The event and raw stack
  never reach the adapter. A discarded breadcrumb stays out of both the Dart
  buffer and the native log.

Debug messages omit the exception text and event data. The policy covers
only these two Dart callbacks. Audit native crashes and data already recorded
by the SDK separately.

Starting with facade 1.4.0, events snapshot their custom keys, breadcrumbs and
stack frames. To clear Flutter metadata in `beforeSend`, return
`event.copyWith(removeLibrary: true, removeContext: true)`. Each flag can be
used independently.

## Reporting controls in 2.1.0

Enable `TracerOptions.rateLimit` for per-window and per-group caps.
`Tracer.rateLimitedEvents` counts suppressed reports in the current session.
Fatal events bypass the limits unless `includeFatal` is enabled. The optional
`TracerPrivacyFilter` runs after application hooks and also masks direct logs
and custom keys.

Use `await Tracer.checkConfiguration()` to inspect `unavailableOutcomes`.
The diagnostic `outcome` distinguishes filtered, rejected, lost and sent
events. Intermediate operations have no confirmed outcome. With Web and HTTP
0.3.1, `Tracer.getQueueState()` returns pending counts and bytes.
`await Tracer.flush(timeout: const Duration(seconds: 5))` waits for the queue
to drain while respecting retry delays. A timeout leaves retries active.
An empty queue alone cannot confirm successful delivery.

## Delivery and lifecycle diagnostics

`TracerOptions.deliveryListener` reports typed HTTP queue transitions and platform
call/lifecycle failures without requiring debug logs:

```dart
TracerOptions(
  deliveryListener: (diagnostic) {
    myLogger.info(
      '${diagnostic.backend}:${diagnostic.operation}:${diagnostic.reason}',
    );
  },
)
```

The listener receives the backend, operation, reason, state and attempt number.
The built-in adapters use fixed codes such as `recordError/platform_exception`
and `stopCollection/operation_error`. Payloads, exception messages, stacks and
credentials stay out of these fields. A throwing listener or a failed Future
returned by an async listener does not interrupt collection. A new initialization
selects the listener for subsequent events. On HTTP, the options listener takes
precedence over the optional transport constructor listener.

With `TracerHttpTracer` and the registered web adapter, `recordError` waits for
local queue processing, including the attempted storage write. An entry can be
dropped or retained in memory. `sent` records an HTTP response below 400. Only the
Tracer console can confirm that a report appeared there. Android, iOS and the
desktop SDK retain their platform-call Future semantics and provide no delivery
confirmation through this listener.

Legacy `stopCollection` returns `Future<void>` and reports observable stop
failures through the listener. `stopAndClearCollection` requests deletion of
pending reports and returns a `TracerCollectionResult` describing the platform
outcome, including unsupported cleanup and restart requirements.

## Large stack traces

The default 8 KiB limit includes the header, event title and truncation marker.
The default frame limit is 128. The
beginning is retained because it carries the `build_id` and frames nearest the
throw. A zero limit keeps all raw bytes or parsed frames. Setting
`maxBreadcrumbs` to zero disables Dart breadcrumb storage. The facade still
mirrors breadcrumbs to backends that request it. Each backend controls its own
retention.

The facade validates limits at startup in debug and release. A negative
`maxBreadcrumbs`, `maxRawStackTraceLogBytes` or `maxStackFrames` makes
`Tracer.startCollection` return `error` with reason `invalid_max_breadcrumbs`,
`invalid_max_raw_stack_trace_log_bytes` or `invalid_max_stack_frames`,
respectively. With deferred initialization the check applies to the explicit
start. In either mode `Tracer.initialize` still runs `appRunner` once.

```dart
TracerOptions(
  maxRawStackTraceLogBytes: 32768, // 0 = no limit
  maxStackFrames: 256,             // 0 = no limit
)
```

See [privacy.md](privacy.md) for data and cleanup and
[symbolication.md](symbolication.md) for exact-build symbols.
