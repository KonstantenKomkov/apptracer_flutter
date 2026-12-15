/// Result of a queue observation or flush.
enum TracerQueueStatus {
  /// No events remain. Use delivery diagnostics to distinguish sends from drops.
  empty,

  /// Events are queued or in flight.
  pending,

  /// The deadline elapsed. Normal retries continue.
  timedOut,

  /// Collection is off or this session ended.
  disabled,

  /// The adapter exposes no queue API.
  unsupported,

  /// The adapter failed to service the request.
  failed,
}

/// Snapshot of the authorized session's queue without payloads.
class TracerQueueState {
  /// Counts are null if unavailable.
  const TracerQueueState(this.status, {this.pending, this.bytes});

  /// State of the operation.
  final TracerQueueStatus status;

  /// Number of events including any in flight.
  final int? pending;

  /// Total serialized payload size.
  final int? bytes;
}
