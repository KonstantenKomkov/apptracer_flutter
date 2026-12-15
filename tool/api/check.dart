import 'dart:convert';
import 'dart:io';

import 'package:dart_apitool/api_tool.dart';

Future<PackageApi> inspect(Directory directory) async {
  final api = await PackageApiAnalyzer(
    packagePath: directory.absolute.path,
    doAnalyzePlatformConstraints: false,
    doConsiderNonSrcAsEntryPoints: true,
  ).analyze();
  if (api.interfaceDeclarations.isEmpty && api.executableDeclarations.isEmpty) {
    throw StateError('Empty public API for ${directory.path}');
  }
  return api;
}

Future<void> main(List<String> arguments) async {
  final root = Directory(arguments.single);
  final differ = PackageApiDiffer();
  final report = <String, Object>{};
  final packages = File('${root.path}/names').readAsLinesSync();
  for (final name in [...packages, 'compatible', 'incompatible']) {
    final oldApi = await inspect(Directory('${root.path}/old/$name'));
    final newApi = await inspect(Directory('${root.path}/new/$name'));
    final changes = differ.diff(oldApi: oldApi, newApi: newApi).apiChanges;
    final breaking = changes.where((c) => c.isBreaking);
    stdout.writeln(
      '$name ${oldApi.packageVersion} -> ${newApi.packageVersion}, '
      '${changes.length} changes, ${breaking.length} breaking',
    );
    for (final change in breaking) {
      stdout.writeln(change);
    }
    if (name == 'incompatible' ? breaking.isEmpty : breaking.isNotEmpty) {
      exitCode = 1;
    }
    if (name == 'compatible' && changes.isEmpty) {
      throw StateError('The compatible fixture was not analyzed');
    }
    report[name] = {
      'baseline': oldApi.packageVersion.toString(),
      'candidate': newApi.packageVersion.toString(),
      'changes': [
        for (final c in changes)
          {
            'breaking': c.isBreaking,
            'context': c.contextTrace.map((d) => d.name).toList(),
            'declaration': c.affectedDeclaration?.name,
            'description': c.changeDescription,
          },
      ],
    };
  }
  File('../../build/public-api.json')
      .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(report));
}
