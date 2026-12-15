#!/usr/bin/env python3
"""Compare exported Dart APIs against the latest stable packages on pub.dev."""
import json
from pathlib import Path
import shutil
import subprocess
import tempfile
from urllib.parse import unquote, urlparse

from package_catalog import ROOT, packages


def prepare(root, names, versions):
    hosted = root.name == 'old'
    dependencies = {}
    for name in names:
        if hosted:
            dependencies[name] = versions[name]
        else:
            source = ROOT / 'packages' / name
            shutil.copytree(source / 'lib', root / name / 'lib')
            shutil.copyfile(source / 'pubspec.yaml', root / name / 'pubspec.yaml')
            dependencies[name] = {'path': name}
    spec = {'name': 'api_consumer', 'publish_to': 'none', 'environment': {'sdk': '^3.13.0'},
            'dependencies': {'flutter': {'sdk': 'flutter'}, **dependencies}}
    if not hosted:
        spec['dependency_overrides'] = dependencies
    (root / 'pubspec.yaml').write_text(json.dumps(spec))
    subprocess.run(['flutter', 'pub', 'get', '--no-example'], cwd=root, check=True)
    if hosted:
        config = root / '.dart_tool/package_config.json'
        graph = json.loads(config.read_text())
        for entry in graph['packages']:
            name = entry['name']
            if name in names:
                source = Path(unquote(urlparse(entry['rootUri']).path))
                shutil.copytree(source / 'lib', root / name / 'lib')
                shutil.copyfile(source / 'pubspec.yaml', root / name / 'pubspec.yaml')
                entry['rootUri'] = (root / name).as_uri() + '/'
        config.write_text(json.dumps(graph))
    for fixture in ['compatible', 'incompatible']:
        target = root / fixture
        (target / 'lib').mkdir(parents=True)
        (target / 'pubspec.yaml').write_text(f'name: {fixture}\nversion: 1.0.0\n')
        args = 'int id'
        if not hosted:
            args += ', {String? tag}' if fixture == 'compatible' else ', {required String tag}'
        (target / 'lib/api.dart').write_text(f'int lookup({args}) => id;\n')


def main():
    names = [Path(row['path']).name for row in packages() if row['publishable'] == 'true']
    versions = {}
    for name in names:
        metadata = subprocess.check_output(['curl', '--fail', '--silent', '--show-error',
                                            '--retry', '3', '--max-time', '30',
                                            f'https://pub.dev/api/packages/{name}'])
        versions[name] = json.loads(metadata)['latest']['version']
    print('Published baseline', versions, flush=True)
    (ROOT / 'build').mkdir(exist_ok=True)
    tool = ROOT / 'tool/api'
    subprocess.run(['dart', 'pub', 'get', '--enforce-lockfile'], cwd=tool, check=True)
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp).resolve()
        (root / 'names').write_text('\n'.join(names))
        for mode in ('old', 'new'):
            (root / mode).mkdir()
            prepare(root / mode, names, versions)
        subprocess.run(['dart', 'run', 'check.dart', str(root)], cwd=tool, check=True)


if __name__ == '__main__':
    main()
