import 'package:apptracer_flutter_platform_interface/apptracer_flutter_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('nullable options distinguish preservation, replacement and removal',
      () {
    final original = TracerOptions(
      appToken: 'app',
      iosAppToken: 'ios',
      webAppToken: 'web',
      auroraAccountScope: 'account',
      dsn: 'dsn',
      environment: 'env',
      release: 'version',
      dist: 'dist',
      apiUrl: 'url',
      beforeSend: (e) => e,
      beforeBreadcrumb: (b) => b,
      deliveryListener: (_) {},
      debug: true,
    );
    final kept = original.copyWith(appToken: null, beforeSend: null);
    expect(kept.toMap(), original.toMap());
    expect(kept.beforeSend, same(original.beforeSend));
    expect(kept.iosAppToken, 'ios');
    expect(kept.webAppToken, 'web');
    final replaced = kept.copyWith(appToken: 'new', beforeSend: (_) => null);
    expect(replaced.appToken, 'new');
    expect(replaced.beforeSend, isNot(same(kept.beforeSend)));
    final cleared = replaced.copyWith(
      appToken: 'ignored',
      removeAppToken: true,
      removeIosAppToken: true,
      removeWebAppToken: true,
      removeAuroraAccountScope: true,
      removeDsn: true,
      removeEnvironment: true,
      removeRelease: true,
      removeDist: true,
      removeApiUrl: true,
      removeBeforeSend: true,
      removeBeforeBreadcrumb: true,
      removeDeliveryListener: true,
    );
    expect([
      cleared.appToken,
      cleared.iosAppToken,
      cleared.webAppToken,
      cleared.auroraAccountScope,
      cleared.dsn,
      cleared.environment,
      cleared.release,
      cleared.dist,
      cleared.apiUrl,
      cleared.beforeSend,
      cleared.beforeBreadcrumb,
      cleared.deliveryListener
    ], everyElement(isNull));
    expect(cleared.debug, isTrue);
    expect(original.appToken, 'app');
  });
}
