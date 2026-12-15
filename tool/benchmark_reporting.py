#!/usr/bin/env python3
"""Measure a release and the working tree with the same Flutter VM harness."""
import argparse
import json
from pathlib import Path
import shutil
from statistics import median
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = Path('packages/apptracer_flutter')
HARNESS = Path('benchmark/reporting_test.dart')


def run(root, output):
    package = root / PACKAGE
    subprocess.run(['flutter', 'pub', 'get', '--no-example'], cwd=package, check=True)
    subprocess.run(['flutter', 'test', '--no-pub', '--reporter=expanded',
                    f'--dart-define=BENCHMARK_OUTPUT={output}', str(HARNESS)],
                   cwd=package, check=True)
    return json.loads(output.read_text())


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--baseline', default='v2.0.0')
    args = parser.parse_args()
    output = ROOT / 'build' / 'performance'
    output.mkdir(parents=True, exist_ok=True)
    ref = subprocess.check_output(['git', 'rev-parse', '--verify', args.baseline + '^{commit}'],
                                  cwd=ROOT, text=True).strip()
    with tempfile.TemporaryDirectory() as tmp:
        base = Path(tmp)
        archive = base / 'release.zip'
        subprocess.run(['git', 'archive', '--format=zip', '-o', archive, ref, 'packages'],
                       cwd=ROOT, check=True)
        shutil.unpack_archive(archive, base)
        (base / PACKAGE / HARNESS.parent).mkdir(exist_ok=True)
        shutil.copyfile(ROOT / PACKAGE / HARNESS, base / PACKAGE / HARNESS)
        before = run(base, output / 'baseline.json')
    after = run(ROOT, output / 'current.json')
    summary = {'baseline': ref, 'current': subprocess.check_output(
        ['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip(),
        'flutter': json.loads(subprocess.check_output(['flutter', '--version', '--machine'])),
        'medians': {}}
    for metric, values in before['values'].items():
        old, new = median(values), median(after['values'][metric])
        summary['medians'][metric] = {'baseline': old, 'current': new,
                                      'delta_percent': round(100 * (new - old) / old, 2) if old else None}
    report = json.dumps(summary, indent=2)
    (output / 'comparison.json').write_text(report + '\n')
    print(report)


if __name__ == '__main__':
    main()
