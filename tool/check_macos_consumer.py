#!/usr/bin/env python3
"""Check filtering, deduplication and limits in a macOS release consumer.

The default consumer resolves published packages from pub.dev. --candidate-facade
checks isolated worktree exports, including publish dry-runs. Never publishes.
"""
import argparse
import gzip
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

from consumer_packages import (PUB_DEV, SIBLINGS, check_candidates, check_consumer_graph,
                               consumer_dependencies, consumer_scope, is_sdk_pin_warning, write_overrides)
from check_macos_desktop import envelope_events, read_http_body
from sentry_candidate import cocoa_evidence


MAIN = r"""import 'dart:io';
import 'package:apptracer_flutter/apptracer_flutter.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  var runners = 0;
  await Tracer.initialize(
    options: TracerOptions(
      dsn: Platform.environment['TRACER_CONSUMER_DSN'],
      release: 'consumer-1',
      maxBreadcrumbs: 2,
      maxStackFrames: 1,
      initialCustomKeys: const {'private-key': 'private-value'},
      beforeBreadcrumb: (crumb) => crumb.message == 'private-crumb' ? null : crumb,
      beforeSend: (event) {
        if (event.message == 'drop-probe') return null;
        if (!event.message.contains('private-message')) return event;
        return event.copyWith(message: 'redacted', customKeys: {},
            removeBreadcrumbs: true, stackTrace: DartStackTrace.parse(''));
      },
    ),
    appRunner: () {
      runApp(const MaterialApp(home: Text('External consumer')));
      runners++;
    },
  );
  if (runners != 1 || !Tracer.isEnabled ||
      TracerPlatform.instance.backendName != 'sentry-sdk') {
    throw StateError('Desktop plugin did not register automatically');
  }
  await Tracer.setUserId('external-consumer-user');
  for (final message in ['expired-crumb', 'external consumer started',
                         'проверка', 'private-crumb']) {
    Tracer.addBreadcrumb(TracerBreadcrumb(message: message));
  }
  final error = StateError('private-message');
  final stack = StackTrace.current;
  await Tracer.recordError(error, stack);
  await Tracer.recordError(error, stack);
  await Tracer.recordError('drop-probe', StackTrace.current);
  await Tracer.removeCustomKey('private-key');
  await Tracer.setCustomKey(key: 'consumer', value: 'old-value');
  await Tracer.setCustomKey(key: 'consumer', value: 'external');
  final frames = StackTrace.fromString(
      '#0      inner (package:tracer_external_consumer/main.dart:42:7)\n'
      '#1      outer (package:tracer_external_consumer/main.dart:50:3)');
  await Tracer.recordError(StateError('external consumer probe'), frames);
  stdout.writeln('CONSUMER_OK');
}
"""


def check_events(events):
    assert len(events) == 2, f'Expected two events after filtering and deduplication, got {len(events)}'
    assert len({event['event_id'] for event in events}) == 2, 'Repeated event ID'
    wire = json.dumps(events)
    for token in ('private-key', 'private-value', 'private-message', 'private-crumb',
                  'expired-crumb', 'drop-probe', 'old-value'):
        assert token not in wire, f'Unexpected data in envelope: {token}'
    for event in events:
        assert event['user']['id'] == 'external-consumer-user'
    # Delivery order may differ from capture order.
    redacted, visible = events
    if visible['exception']['values'][0]['value'] == 'redacted':
        redacted, visible = visible, redacted
    error = redacted['exception']['values'][0]
    assert error['value'] == 'redacted' and not error.get('stacktrace')
    assert not redacted['contexts']['apptracer']['dart_stack_trace']
    assert not redacted.get('tags') and not redacted.get('breadcrumbs')
    probe = visible['exception']['values'][0]
    assert 'external consumer probe' in probe['value']
    assert visible['tags']['consumer'] == 'external'
    assert [crumb['message'] for crumb in visible['breadcrumbs']] == [
        'external consumer started', 'проверка']
    frames = probe['stacktrace']['frames']
    assert len(frames) == 1 and frames[0]['lineno'] == 42
    assert 'outer' in visible['contexts']['apptracer']['dart_stack_trace']


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, required=True)
    source = parser.add_mutually_exclusive_group()
    source.add_argument('--candidate-facade', action='store_true')
    source.add_argument('--hosted-desktop', choices=('1.0.1', '2.0.0'), default='2.0.0')
    args = parser.parse_args()
    uses_spm = args.candidate_facade or args.hosted_desktop == '2.0.0'
    facade_version = '2.0.0' if uses_spm else '1.4.0'
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    repo = Path(__file__).resolve().parent.parent
    report = {'scope': consumer_scope(args.candidate_facade),
              'revision': subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=repo, text=True).strip(),
              'source_dirty': bool(subprocess.check_output(
                  ['git', 'status', '--porcelain'], cwd=repo, text=True)),
              'success': False}
    env = {key: value for key, value in os.environ.items()
           if not key.startswith('TRACER_')}
    env['PUB_HOSTED_URL'] = PUB_DEV
    env.pop('GEM_HOME', None)
    env.pop('GEM_PATH', None)
    counter = 0

    def run(command, cwd, allow_sdk_pin_warning=False):
        nonlocal counter
        counter += 1
        log = output / f'{counter:02d}-{command[0]}-{command[1]}.log'
        print('Running: ' + ' '.join(command), flush=True)
        with log.open('w') as stream:
            result = subprocess.run(command, cwd=cwd, env=env, stdout=stream,
                                    stderr=subprocess.STDOUT, timeout=1200)
        content = log.read_text()
        if allow_sdk_pin_warning and is_sdk_pin_warning(result.returncode, content):
            report['publish_warning'] = 'Exact sentry_flutter 10.6.0 pin (intentional; SDK internals are version-specific)'
            print(report['publish_warning'], flush=True)
        elif result.returncode:
            raise RuntimeError(f'Command failed ({result.returncode}); see {log}')
        return content

    try:
        with tempfile.TemporaryDirectory(prefix='tracer external consumer ') as directory:
            root = Path(directory)
            if args.candidate_facade:
                check_candidates(repo, root, output, run, report)
            app = root / 'consumer'
            run(['flutter', 'create', '--platforms=macos', '--no-pub',
                 '--org', 'dev.apptracer.consumer', '--project-name',
                 'tracer_external_consumer', str(app)], root)
            sdk_constraints = "sdk: ^3.12.0\n  flutter: '>=3.44.0'" if uses_spm else "sdk: ^3.5.0"
            (app / 'pubspec.yaml').write_text(f"""name: tracer_external_consumer
publish_to: none
version: 1.0.0+1
environment:
  {sdk_constraints}
dependencies:
  flutter:
    sdk: flutter
{consumer_dependencies(args.candidate_facade, facade=facade_version, desktop=args.hosted_desktop)}flutter:
  uses-material-design: true
  config:
    enable-swift-package-manager: {str(uses_spm).lower()}
""")
            if args.candidate_facade:
                write_overrides(app, SIBLINGS)
            (app / 'lib/main.dart').write_text(MAIN)
            shutil.rmtree(app / 'test')
            (app / 'analysis_options.yaml').write_text('analyzer:\n  errors:\n    unused_import: error\n')
            project = app / 'macos/Runner.xcodeproj/project.pbxproj'
            project.write_text(project.read_text().replace('MACOSX_DEPLOYMENT_TARGET = 10.15;',
                                                          'MACOSX_DEPLOYMENT_TARGET = 12.0;'))
            # The generated runner needs network client entitlement in release.
            entitlement = app / 'macos/Runner/Release.entitlements'
            entitlement.write_text(entitlement.read_text().replace(
                '</dict>', '<key>com.apple.security.network.client</key><true/>\n</dict>'))
            run(['flutter', 'pub', 'get'], app)
            graph = json.loads(run(['dart', 'pub', 'deps', '--json'], app))
            check_consumer_graph(graph, root, app, args.candidate_facade, report, facade=facade_version, desktop=args.hosted_desktop)
            shutil.copy2(app / 'pubspec.lock', output / 'consumer.pubspec.lock')
            run(['flutter', 'analyze', '--no-pub', '--fatal-infos'], app)
            run(['flutter', 'build', 'macos', '--no-pub', '--release'], app)
            if uses_spm:
                report.update(cocoa_evidence(app))
                if report['sentryCocoa'] != '9.35.0':
                    raise ValueError('Expected Sentry Cocoa 9.35.0 for desktop 2.0.0')
                shutil.copy2(app / 'macos/Runner.xcworkspace/xcshareddata/swiftpm/Package.resolved',
                             output / 'consumer.Package.resolved')
            else:
                shutil.copy2(app / 'macos/Podfile.lock', output / 'consumer.Podfile.lock')
            events, failures = [], []

            class Receiver(BaseHTTPRequestHandler):
                def log_message(self, *unused):
                    pass

                def do_POST(self):
                    try:
                        assert self.path == '/api/42/envelope/'
                        data = read_http_body(self.rfile, self.headers)
                        if self.headers.get('Content-Encoding') == 'gzip':
                            data = gzip.decompress(data)
                        for kind, event in envelope_events(data):
                            assert kind == 'event', kind
                            events.append(event)
                        self.send_response(200)
                        self.send_header('Content-Length', '2')
                        self.end_headers()
                        self.wfile.write(b'{}')
                    except Exception as error:
                        failures.append(repr(error))
                        self.send_error(400)

            server = ThreadingHTTPServer(('127.0.0.1', 0), Receiver)
            thread = threading.Thread(target=server.serve_forever, daemon=True)
            thread.start()
            binary = app / 'build/macos/Build/Products/Release/tracer_external_consumer.app/Contents/MacOS/tracer_external_consumer'
            try:
                with (output / 'consumer-runtime.log').open('w') as log:
                    child = subprocess.Popen([str(binary)], cwd=binary.parent,
                        env=dict(env, TRACER_CONSUMER_DSN=f'http://consumer@127.0.0.1:{server.server_port}/42'),
                        stdout=log, stderr=subprocess.STDOUT)
                    try:
                        deadline = time.monotonic() + 30
                        while len(events) < 2 and child.poll() is None and time.monotonic() < deadline:
                            time.sleep(0.1)
                        time.sleep(2)
                        assert child.poll() is None, 'Consumer exited unexpectedly'
                    finally:
                        if child.poll() is None:
                            child.terminate()
                        try:
                            child.wait(timeout=5)
                        except subprocess.TimeoutExpired:
                            child.kill()
                            child.wait(timeout=5)
            finally:
                server.shutdown()
                server.server_close()
                thread.join(timeout=2)
            report['events'] = events
            assert not failures, failures
            assert 'CONSUMER_OK' in (output / 'consumer-runtime.log').read_text()
            check_events(events)
            report['success'] = True
    except Exception as error:
        report['error'] = str(error)
        raise
    finally:
        (output / 'report.json').write_text(json.dumps(report, indent=2) + '\n')
    print(f'External consumer passed: {output / "report.json"}')


if __name__ == '__main__':
    main()
