import 'package:apptracer_flutter_platform_interface/apptracer_flutter_platform_interface.dart';

/// Snapshot containing only public adapter identifiers and fixed diagnostic codes.
class TracerConfigurationReport {
  TracerConfigurationReport._(this.adapter, this.collection, this.dartEnabled,
      this.sdkAvailable, this.capabilities, this.issues);

  /// Built-in backend name, or custom for third-party adapters.
  final String adapter;

  /// Observed platform state, independent of Dart authorization.
  final TracerCollectionState collection;

  /// Whether this client can currently emit events.
  final bool dartEnabled;

  /// Null when the backend cannot confirm SDK availability.
  final bool? sdkAvailable;

  /// Features implemented by the adapter. Optional native modules may be absent.
  final Set<String> capabilities;

  /// Outcomes which this combination of facade and adapter cannot measure.
  Set<TracerDeliveryOutcome> get unavailableOutcomes => Set.unmodifiable({
        if (!capabilities.contains('http_delivery')) ...{
          TracerDeliveryOutcome.sent,
          TracerDeliveryOutcome.lost,
          TracerDeliveryOutcome.rejected,
        },
        if (!capabilities.contains('dart_events'))
          TracerDeliveryOutcome.filtered,
      });

  /// Machine-readable findings without platform exception details.
  final List<String> issues;

  /// Builds a snapshot without starting the SDK or sending a test event.
  static TracerConfigurationReport inspect(
      TracerPlatform platform,
      TracerCollectionState state,
      bool enabled,
      TracerOptions options,
      String? invalidLimit) {
    const adapters = {
      'unsupported',
      'android-native',
      'ios-native',
      'sentry-sdk',
      'aurora-native',
      'web-tracer-http',
      'tracer-http'
    };
    final name = adapters.contains(platform.backendName)
        ? platform.backendName
        : 'custom';
    final http = name == 'web-tracer-http' || name == 'tracer-http';
    final aurora = name == 'aurora-native';
    final unsupported =
        name == 'unsupported' || state == TracerCollectionState.unsupported;
    final issues = <String>[
      if (invalidLimit != null) invalidLimit,
      if (unsupported) 'adapter_unavailable',
      if (state == TracerCollectionState.error) 'platform_error',
      if (state == TracerCollectionState.restartRequired) 'restart_required',
      if ((http || aurora || name == 'ios-native') &&
          (options.resolvedAppToken ?? '').trim().isEmpty)
        'missing_app_token',
      if ((name == 'sentry-sdk' || aurora) && !_validDsn(options.dsn))
        'invalid_dsn',
      if (aurora &&
          options.preservePreviousReports &&
          (options.auroraAccountScope ?? '').trim().isEmpty)
        'missing_account_scope',
    ];
    return TracerConfigurationReport._(
        name,
        state,
        enabled,
        unsupported
            ? false
            : state == TracerCollectionState.enabled || http
                ? true
                : null,
        Set.unmodifiable({
          if (!unsupported) 'dart_events',
          if (http) 'http_delivery',
          if (platform.mirrorsBreadcrumbsToLog && !unsupported)
            'breadcrumb_log',
          if (name == 'android-native') ...[
            'pause_resume',
            'heap_dump',
            'disk_usage'
          ],
          if (name.endsWith('-native') || name == 'sentry-sdk')
            'native_crashes',
        }),
        List.unmodifiable(issues));
  }

  static bool _validDsn(String? value) {
    final uri = Uri.tryParse(value?.trim() ?? '');
    return uri != null &&
        uri.host.isNotEmpty &&
        uri.userInfo.isNotEmpty &&
        !uri.userInfo.contains(':') &&
        !uri.hasQuery &&
        !uri.hasFragment &&
        uri.pathSegments.isNotEmpty &&
        uri.pathSegments.last.isNotEmpty &&
        (uri.scheme == 'https' ||
            (uri.scheme == 'http' &&
                const ['localhost', '127.0.0.1', '::1'].contains(uri.host)));
  }

  @override
  String toString() =>
      'TracerConfigurationReport($adapter, ${collection.name}, '
      'dartEnabled=$dartEnabled, sdkAvailable=$sdkAvailable, $capabilities, $issues)';
}
