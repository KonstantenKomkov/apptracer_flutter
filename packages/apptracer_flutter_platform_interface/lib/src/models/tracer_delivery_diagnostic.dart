/// Observable event outcomes, excluding intermediate attempts.
enum TracerDeliveryOutcome {
  /// HTTP accepted the request.
  sent,

  /// A local rule suppressed delivery.
  filtered,

  /// A server or a local size policy refused the event.
  rejected,

  /// An event was discarded without confirmation.
  lost,
}

/// Observable queue, request and platform-lifecycle transitions.
enum TracerDeliveryState {
  /// Event was accepted into the current-session queue.
  queued,

  /// An HTTP server returned a status below 400; this is not console confirmation.
  sent,

  /// Another delivery attempt is scheduled.
  retry,

  /// An event was permanently removed without a successful response.
  dropped,

  /// Storage, scheduling, a platform call or lifecycle operation failed.
  failed,
}

/// Personal-data-free diagnostic transition.
///
/// Contains no event payload, error message, stack trace, DSN or application token.
/// `sent` describes only the transport response, never appearance in Tracer.
class TracerDeliveryDiagnostic {
  /// Creates a diagnostic value.
  ///
  /// The default backend and operation preserve the original HTTP-only model.
  const TracerDeliveryDiagnostic(
    this.state, {
    this.attempt = 0,
    required this.reason,
    this.backend = 'tracer-http',
    this.operation = 'delivery',
  });

  /// Invokes an optional listener and isolates synchronous and asynchronous errors.
  void notify(TracerDeliveryListener? listener) {
    if (listener != null) Future<void>.sync(() => listener(this)).ignore();
  }

  /// Terminal classification. Pending work and operation failures have no
  /// confirmed outcome. A successful native method call cannot confirm upload.
  TracerDeliveryOutcome? get outcome {
    if (state == TracerDeliveryState.sent) return TracerDeliveryOutcome.sent;
    if (state != TracerDeliveryState.dropped) return null;
    if (const {'before_send', 'filter_error', 'duplicate', 'rate_limit'}
        .contains(reason)) {
      return TracerDeliveryOutcome.filtered;
    }
    if (reason.startsWith('http_') ||
        reason == 'event_too_large' ||
        reason == 'policy_limit') {
      return TracerDeliveryOutcome.rejected;
    }
    return TracerDeliveryOutcome.lost;
  }

  /// Transition kind.
  final TracerDeliveryState state;

  /// Attempt number, or zero for queue and lifecycle operations.
  final int attempt;

  /// Stable machine-readable reason without event or exception data.
  final String reason;

  /// Backend that emitted the transition, such as `android-native` or `sentry-sdk`.
  final String backend;

  /// Stable operation name, such as `delivery`, `recordError` or `stopCollection`.
  final String operation;
}

/// Receives optional delivery and lifecycle diagnostics.
typedef TracerDeliveryListener = void Function(
  TracerDeliveryDiagnostic diagnostic,
);
