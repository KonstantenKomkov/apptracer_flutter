// Uploads iOS dSYMs and web source maps to Tracer.
//
// Android needs none of this: the `ru.ok.tracer` Gradle plugin uploads
// mappings and native symbols during the build. On iOS the vendor's Fastlane
// plugin and Xcode Run Script phase do the same on archive, and this command is
// for builds that have neither. On web nothing else exists.
//
//   dart run apptracer_flutter:upload_symbols ios --app-name=Runner
//   dart run apptracer_flutter:upload_symbols web --token=…
//
// Exits non-zero unless the server confirmed the upload, so a release pipeline
// stops instead of shipping a build whose crashes cannot be read.
import 'dart:io';

import 'package:apptracer_flutter/src/tools/symbol_uploader.dart';

const String _usage = '''
Usage:
  dart run apptracer_flutter:upload_symbols ios [options]
  dart run apptracer_flutter:upload_symbols web [options]

Options:
  --print-build-id  Print the staged archive fingerprint without uploading.
  --build-id=…   Require the fingerprint recorded by the build before uploading.
  --token=…      Project's pluginToken. Defaults to TRACER_PLUGIN_TOKEN.
  --version=…    Version name. Defaults to the version in pubspec.yaml.
  --app-name=…   Required on iOS: app name (Xcode PRODUCT_NAME).
                 iOS sends this as versionName, --version as versionCode.
  --dir=…        Directory to upload. Defaults to
                 build/ios/archive/Runner.xcarchive/dSYMs for ios,
                 build/web for web.
  --endpoint=…   Overrides the ingest URL, for proxying setups.

The version has to match what the application reports, or the symbols attach to
a version nothing looks up. Upload before the release reaches users: Tracer
applies symbols only to events received afterwards and has no
re-symbolication.''';

Future<void> main(List<String> arguments) async {
  try {
    await _run(arguments);
  } on Object {
    stderr.writeln('Symbol preparation or upload failed.');
    exitCode = 1;
  }
}

Future<void> _run(List<String> arguments) async {
  final List<String> positional =
      arguments.where((String a) => !a.startsWith('--')).toList();
  final Map<String, String> options = <String, String>{};
  for (final String argument
      in arguments.where((String a) => a.startsWith('--'))) {
    final int eq = argument.indexOf('=');
    if (eq == -1) {
      options[argument.substring(2)] = '';
    } else {
      options[argument.substring(2, eq)] = argument.substring(eq + 1);
    }
  }

  if (positional.length != 1 || options.containsKey('help')) {
    stdout.writeln(_usage);
    exit(positional.isEmpty ? 64 : 0);
  }

  const allowed = {
    'token',
    'version',
    'app-name',
    'dir',
    'endpoint',
    'print-build-id',
    'build-id',
    'build'
  };
  if (options.keys.any((key) => !allowed.contains(key))) {
    stderr.writeln('Unknown option.');
    exit(64);
  }
  final String platform = positional.single;
  if (platform != 'ios' && platform != 'web') {
    stderr.writeln('Expected ios or web.');
    exit(64);
  }

  final String token =
      options['token'] ?? Platform.environment['TRACER_PLUGIN_TOKEN'] ?? '';
  final printBuildId = options.containsKey('print-build-id');
  final buildId = options['build-id'];
  if (printBuildId && buildId != null) {
    stderr.writeln('Choose either --print-build-id or --build-id.');
    exit(64);
  }
  if (!printBuildId && token.isEmpty) {
    stderr.writeln(
      'No token. Pass --token=… or set TRACER_PLUGIN_TOKEN. This is the '
      'pluginToken of the ${platform.toUpperCase()} project, not the appToken.',
    );
    exit(64);
  }

  final _PubspecVersion? fromPubspec = _readPubspecVersion();
  final String? versionName = options['version'] ?? fromPubspec?.name;
  if (versionName == null || versionName.isEmpty) {
    stderr.writeln(
      'No version. Pass --version=…, or run this where pubspec.yaml is.',
    );
    exit(64);
  }

  final UploadResult result;
  if (platform == 'ios') {
    final String appName = options['app-name'] ?? '';
    if (appName.isEmpty || options.containsKey('build')) {
      stderr.writeln('iOS requires --app-name (Xcode PRODUCT_NAME) and uses '
          '--version for the marketing version. --build is not supported.');
      exit(64);
    }
    result = await uploadDsym(
      token: token,
      printBuildId: printBuildId,
      buildId: buildId,
      dsymDir: Directory(
        options['dir'] ?? 'build/ios/archive/Runner.xcarchive/dSYMs',
      ),
      appName: appName,
      version: versionName,
      endpoint: options['endpoint'] ?? kSymbolEndpoint,
    );
  } else {
    result = await uploadSourceMaps(
      token: token,
      printBuildId: printBuildId,
      buildId: buildId,
      buildDir: Directory(options['dir'] ?? 'build/web'),
      versionName: versionName,
      endpoint: options['endpoint'] ?? kSourceMapEndpoint,
    );
  }

  if (printBuildId && result.ok) {
    stdout.writeln(result.message);
    return;
  }
  final String size =
      '${(result.byteCount / 1024 / 1024).toStringAsFixed(1)} MB';
  if (result.ok) {
    stdout.writeln(
      '$platform: ${result.fileCount} file(s), $size — '
      '${result.message}',
    );
    return;
  }

  stderr.writeln(token.isEmpty
      ? result.message
      : result.message.replaceAll(token, '[redacted]'));
  exit(1);
}

class _PubspecVersion {
  const _PubspecVersion(this.name);

  final String name;
}

/// Reads `version:` out of pubspec.yaml without a YAML dependency.
_PubspecVersion? _readPubspecVersion() {
  final File pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync()) {
    return null;
  }
  for (final String line in pubspec.readAsLinesSync()) {
    final Match? match = RegExp(r'^version:\s*([^\s#]+)').firstMatch(line);
    if (match == null) {
      continue;
    }
    final String value = match.group(1)!;
    final int plus = value.indexOf('+');
    if (plus == -1) {
      return _PubspecVersion(value);
    }
    return _PubspecVersion(value.substring(0, plus));
  }
  return null;
}
