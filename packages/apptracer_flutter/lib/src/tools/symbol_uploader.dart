import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'zip_writer.dart';

/// Where Tracer accepts symbols and source maps.
const String kSymbolEndpoint =
    'https://plugin-api.apptracer.ru/api/symbol/upload';

/// Where Tracer accepts web source maps.
const String kSourceMapEndpoint =
    'https://plugin-api.apptracer.ru/api/sourcemap/upload';

/// What an upload did, in a form a command can print and exit on.
class UploadResult {
  /// Creates a result.
  const UploadResult({
    required this.ok,
    required this.message,
    this.fileCount = 0,
    this.byteCount = 0,
  });

  /// Whether the server confirmed the upload.
  final bool ok;

  /// A line for the operator. Never contains the token.
  final String message;

  /// How many files went into the archive.
  final int fileCount;

  /// How large the archive was.
  final int byteCount;
}

/// Uploads the `.dSYM` bundles in [dsymDir].
///
/// Matches the vendor iOS uploader: `versionName` carries [appName] and
/// `versionCode` carries the marketing [version], not CFBundleVersion.
Future<UploadResult> uploadDsym({
  required String token,
  required Directory dsymDir,
  required String appName,
  required String version,
  String endpoint = kSymbolEndpoint,
  HttpClient? httpClient,
  String? buildId,
  bool printBuildId = false,
}) async {
  if (!dsymDir.existsSync()) {
    return UploadResult(
        ok: false, message: 'no such directory: ${dsymDir.path}');
  }

  var hasDwarf = false;
  final ZipWriter zip = ZipWriter()
    ..addDirectory(dsymDir, keep: (String path) {
      final parts = path.split('/');
      if (parts.length < 3 ||
          !parts.first.endsWith('.dSYM') ||
          parts[1] != 'Contents') {
        return false;
      }
      if (parts.length == 5 && parts[2] == 'Resources' && parts[3] == 'DWARF') {
        hasDwarf = true;
      }
      return true;
    });
  if (!hasDwarf) {
    return UploadResult(
      ok: false,
      message: 'no dSYM DWARF files under ${dsymDir.path}; nothing to upload',
    );
  }

  final Uint8List archive = zip.build();
  return _post(
    buildId: buildId,
    printBuildId: printBuildId,
    uri: Uri.parse(endpoint).replace(queryParameters: {'symbolToken': token}),
    fields: <String, String>{
      'versionName': appName,
      'versionCode': version,
    },
    archive: archive,
    filename: 'dsym.zip',
    fileCount: zip.length,
    httpClient: httpClient,
  );
}

/// Uploads the JavaScript and source maps in [buildDir].
///
/// The archive is built from paths relative to [buildDir], because Tracer
/// matches source maps by file path rather than by debug id: a path that does
/// not match the frames matches nothing at all.
Future<UploadResult> uploadSourceMaps({
  required String token,
  required Directory buildDir,
  required String versionName,
  String endpoint = kSourceMapEndpoint,
  HttpClient? httpClient,
  String? buildId,
  bool printBuildId = false,
}) async {
  if (!buildDir.existsSync()) {
    return UploadResult(
      ok: false,
      message: 'no such directory: ${buildDir.path}',
    );
  }

  var anyMaps = false;
  final ZipWriter zip = ZipWriter()
    ..addDirectory(buildDir, keep: (String path) {
      if (path.endsWith('.map')) {
        anyMaps = true;
        return true;
      }
      return path.endsWith('.js');
    });
  if (!anyMaps) {
    return UploadResult(
      ok: false,
      message: 'no .js or .map files under ${buildDir.path}; '
          'was the build made with --source-maps?',
    );
  }

  final Uint8List archive = zip.build();
  return _post(
    buildId: buildId,
    printBuildId: printBuildId,
    uri: Uri.parse(endpoint),
    fields: <String, String>{
      'sourcemapToken': token,
      'versionName': versionName,
    },
    archive: archive,
    filename: 'sourcemaps.zip',
    fileCount: zip.length,
    httpClient: httpClient,
  );
}

Future<UploadResult> _post({
  required String? buildId,
  required bool printBuildId,
  required Uri uri,
  required Map<String, String> fields,
  required Uint8List archive,
  required String filename,
  required int fileCount,
  HttpClient? httpClient,
}) async {
  if (printBuildId || buildId != null) {
    // Bind the exact staged bytes and release metadata. Credentials are excluded.
    final metadata =
        jsonEncode([filename, fields['versionName'], fields['versionCode']]);
    final digest = sha256.convert([
      ...utf8.encode(metadata),
      ...sha256.convert(archive).bytes
    ]).toString();
    if (printBuildId) return UploadResult(ok: true, message: digest);
    if (buildId != digest) {
      return const UploadResult(
          ok: false, message: 'build identifier mismatch');
    }
  }
  const String boundary = 'apptracerflutterboundary8f2c1d';
  final BytesBuilder body = BytesBuilder();
  fields.forEach((String name, String value) {
    body.add(utf8.encode(
      '--$boundary\r\n'
      'Content-Disposition: form-data; name="$name"\r\n\r\n'
      '$value\r\n',
    ));
  });
  body
    ..add(utf8.encode(
      '--$boundary\r\n'
      'Content-Disposition: form-data; name="file"; filename="$filename"\r\n'
      'Content-Type: application/zip\r\n\r\n',
    ))
    ..add(archive)
    ..add(utf8.encode('\r\n--$boundary--\r\n'));
  final Uint8List payload = body.toBytes();

  final HttpClient client = httpClient ?? HttpClient();
  try {
    final HttpClientRequest request = await client.postUrl(uri);
    request.followRedirects = false;
    request.headers.set(
      HttpHeaders.contentTypeHeader,
      'multipart/form-data; boundary=$boundary',
    );
    request.headers.set(HttpHeaders.contentLengthHeader, payload.length);
    request.add(payload);

    final HttpClientResponse response = await request.close();
    final String text = await response.transform(utf8.decoder).join();

    // The ingest answers 200 with `{"success":true}` and nothing else; a body
    // that does not say so is a refusal however encouraging the status code.
    var ok = false;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final body = jsonDecode(text);
        ok = body is Map && body['success'] == true;
      } on FormatException {
        // Never echo a response. It may contain credentials.
      }
    }
    return UploadResult(
      ok: ok,
      message: ok ? 'accepted' : 'rejected: HTTP ${response.statusCode}',
      fileCount: fileCount,
      byteCount: payload.length,
    );
  } on Object catch (error) {
    // The error can quote the request line, and the request line can carry the
    // token; report the type and nothing more.
    return UploadResult(
      ok: false,
      message: 'the request failed: ${error.runtimeType}',
      fileCount: fileCount,
      byteCount: payload.length,
    );
  } finally {
    if (httpClient == null) {
      client.close(force: true);
    }
  }
}
